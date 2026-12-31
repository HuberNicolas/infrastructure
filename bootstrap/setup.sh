#!/usr/bin/env bash
# Prepares a fresh Ubuntu 24.04 server for Coolify: updates, SSH hardening, firewall, swap, automatic security
# updates, Coolify. Safe to run again; every step checks its current state first.
#
#   ssh root@<server-ip> 'bash -s' < bootstrap/setup.sh
#
# Optional: limit SSH to your network
#   ssh root@<server-ip> 'ADMIN_CIDR=203.0.113.10/32 bash -s' < bootstrap/setup.sh

set -euo pipefail

ADMIN_CIDR="${ADMIN_CIDR:-any}"
SWAP_SIZE="${SWAP_SIZE:-4G}"
# Ports Coolify publishes on all interfaces: dashboard, realtime, terminal. They stay reachable over an SSH tunnel
COOLIFY_PORTS=(8000 6001 6002)
VPN_PORT=51820

log() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

[[ $EUID -eq 0 ]] || { echo "Run as root." >&2; exit 1; }
grep -q 'VERSION_ID="24.04"' /etc/os-release || echo "Warning: tested on Ubuntu 24.04 only." >&2

# Key-only login would lock us out without a key
if [[ ! -s /root/.ssh/authorized_keys ]]; then
  echo "No SSH key in /root/.ssh/authorized_keys. First run on your machine: ssh-copy-id root@<server-ip>" >&2
  exit 1
fi

log "Updating packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get upgrade -yq
apt-get install -yq unattended-upgrades fail2ban ufw curl wireguard-tools qrencode

log "Hardening SSH (key only; root keeps key login because Coolify manages the server as root)"
cat > /etc/ssh/sshd_config.d/10-hardening.conf <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin prohibit-password
EOF
sshd -t
systemctl reload ssh

log "Enabling automatic security updates and fail2ban"
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF
systemctl enable --now fail2ban

log "Swap ($SWAP_SIZE)"
if ! swapon --show | grep -q /swapfile; then
  fallocate -l "$SWAP_SIZE" /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi
echo 'vm.swappiness = 10' > /etc/sysctl.d/90-swap.conf
sysctl -q --system

log "Firewall: SSH from $ADMIN_CIDR, HTTP and HTTPS from everywhere"
ufw default deny incoming
ufw default allow outgoing
if [[ "$ADMIN_CIDR" == any ]]; then
  ufw allow 22/tcp
else
  ufw allow from "$ADMIN_CIDR" to any port 22 proto tcp
fi
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 443/udp
ufw --force enable

# Docker publishes container ports through its own iptables chains, past ufw. DOCKER-USER is the hook Docker leaves
# for this: drop new outside connections to the Coolify ports there. A unit reapplies the rules after every start
log "Closing the Coolify ports to the outside (Docker bypasses ufw)"
cat > /usr/local/sbin/coolify-port-guard <<EOF
#!/usr/bin/env bash
set -euo pipefail
iface=\$(ip route show default | awk '{print \$5; exit}')
# Docker publishes the ports over IPv6 too, with rules of its own
for ipt in iptables ip6tables; do
  "\$ipt" -N DOCKER-USER 2>/dev/null || true
  for port in ${COOLIFY_PORTS[*]}; do
    rule=(DOCKER-USER -i "\$iface" -p tcp -m conntrack --ctstate NEW --ctorigdstport "\$port" -j DROP)
    "\$ipt" -C "\${rule[@]}" 2>/dev/null || "\$ipt" -I "\${rule[@]}"
  done
done
EOF
chmod 755 /usr/local/sbin/coolify-port-guard
cat > /etc/systemd/system/coolify-port-guard.service <<'EOF'
[Unit]
Description=Drop outside connections to the Coolify ports
After=docker.service
PartOf=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/sbin/coolify-port-guard

[Install]
WantedBy=docker.service
EOF
# Containers labelled infrastructure.egress=internet-only (Hermes Agent) may reach the internet, but not this server
# (SSH, the Coolify ports) and no private network (other containers, published ports, which Docker translates to
# container addresses). Their addresses change on every deployment, so a watcher rebuilds the rules whenever such a
# container starts or stops, and a timer repeats it in case a firewall reload removed the jumps.
#
# Containers on the same Docker network talk through a Linux bridge, which bypasses iptables unless the br_netfilter
# module is loaded. Without it the guard did not stop Hermes from reaching containers in its own stack (tested in
# December 2026), so the module is loaded at boot. Docker accepts traffic inside a bridge anyway (DOCKER-FORWARD
# "-i br-… -j ACCEPT"), so for every other container nothing changes.
#
# One exception, for sidecars the agent needs (Davis, its calendar server): a container labelled
# infrastructure.egress.allow-from=<name> and infrastructure.egress.allow-port=<port> accepts new TCP connections on
# that one port from the internet-only container labelled infrastructure.egress.name=<name>, and only if both share a
# Docker network. Everything else, including the sidecar's database in the same stack, stays blocked
log "Loading br_netfilter, so the firewall also sees traffic inside a Docker network"
echo br_netfilter > /etc/modules-load.d/br_netfilter.conf
modprobe br_netfilter
cat > /etc/sysctl.d/90-bridge-nf.conf <<'EOF'
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF
sysctl -q -p /etc/sysctl.d/90-bridge-nf.conf

log "Limiting labelled containers to the internet"
cat > /usr/local/sbin/egress-guard <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
private=(10.0.0.0/8 172.16.0.0/12 192.168.0.0/16 100.64.0.0/10 169.254.0.0/16 127.0.0.0/8)
for chain in EGRESS-GUARD-FWD EGRESS-GUARD-IN; do
  iptables -N "$chain" 2>/dev/null || iptables -F "$chain"
done
iptables -N DOCKER-USER 2>/dev/null || true
iptables -C DOCKER-USER -j EGRESS-GUARD-FWD 2>/dev/null || iptables -I DOCKER-USER -j EGRESS-GUARD-FWD
iptables -C INPUT -j EGRESS-GUARD-IN 2>/dev/null || iptables -I INPUT -j EGRESS-GUARD-IN
# "network=ip" pairs of a container, one per line
networks() { docker inspect -f '{{range $n, $v := .NetworkSettings.Networks}}{{$n}}={{$v.IPAddress}}{{"\n"}}{{end}}' "$1"; }
sources=$(docker ps -q --filter label=infrastructure.egress=internet-only)
# Exceptions first: ACCEPT rules must come before the DROP rules below
for target in $(docker ps -q --filter label=infrastructure.egress.allow-from); do
  from=$(docker inspect -f '{{index .Config.Labels "infrastructure.egress.allow-from"}}' "$target")
  port=$(docker inspect -f '{{index .Config.Labels "infrastructure.egress.allow-port"}}' "$target")
  if ! [[ "$port" =~ ^[0-9]+$ ]] || (( port < 1 || port > 65535 )); then
    logger -t egress-guard "container $target: allow-port '$port' is not a port, no exception"
    continue
  fi
  for src in $sources; do
    [[ "$(docker inspect -f '{{index .Config.Labels "infrastructure.egress.name"}}' "$src")" == "$from" ]] || continue
    while IFS== read -r snet sip; do
      while IFS== read -r tnet tip; do
        [[ -n "$sip" && -n "$tip" && "$snet" == "$tnet" ]] || continue
        iptables -A EGRESS-GUARD-FWD -s "$sip" -d "$tip" -p tcp --dport "$port" -m conntrack --ctstate NEW -j ACCEPT
      done <<< "$(networks "$target")"
    done <<< "$(networks "$src")"
  done
done
for id in $sources; do
  for ip in $(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}} {{end}}' "$id"); do
    for net in "${private[@]}"; do
      iptables -A EGRESS-GUARD-FWD -s "$ip" -d "$net" -m conntrack --ctstate NEW -j DROP
    done
    iptables -A EGRESS-GUARD-IN -s "$ip" -m conntrack --ctstate NEW -j DROP
  done
done
EOF
chmod 755 /usr/local/sbin/egress-guard
cat > /etc/systemd/system/egress-guard.service <<'EOF'
[Unit]
Description=Limit labelled containers to the internet (rebuilt on container start and stop)
After=docker.service coolify-port-guard.service
PartOf=docker.service

[Service]
ExecStartPre=/usr/local/sbin/egress-guard
# Several label filters would all have to match, so the watcher reacts to every container start and stop: an exception
# depends on two containers, and a rebuild takes well under a second
ExecStart=/bin/sh -c 'docker events --filter type=container --filter event=start --filter event=die --format x | while read -r _; do /usr/local/sbin/egress-guard; done'
Restart=always

[Install]
WantedBy=docker.service
EOF
cat > /etc/systemd/system/egress-guard-refresh.service <<'EOF'
[Unit]
Description=Reapply the egress guard rules

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/egress-guard
EOF
cat > /etc/systemd/system/egress-guard-refresh.timer <<'EOF'
[Unit]
Description=Reapply the egress guard rules every 5 minutes

[Timer]
OnBootSec=2min
OnUnitActiveSec=5min

[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload

# WireGuard runs on the host and not in a container, so it keeps working when Docker or Coolify is down. Devices are
# managed with vpn-client on the server; each one is a file in /etc/wireguard/peers
log "WireGuard VPN (UDP $VPN_PORT)"
install -d -m 700 /etc/wireguard /etc/wireguard/peers
if [[ ! -s /etc/wireguard/server.key ]]; then
  (umask 077; wg genkey > /etc/wireguard/server.key)
fi
cat > /usr/local/sbin/vpn-client <<'EOF'
#!/usr/bin/env bash
# Manages the devices of the WireGuard VPN: vpn-client add <name> | remove <name> | list | sync
set -euo pipefail
umask 077
peers=/etc/wireguard/peers

usage() { echo "Usage: vpn-client add <name> | remove <name> | list | sync" >&2; exit 1; }
check_name() { [[ "$1" =~ ^[a-z0-9][a-z0-9-]*$ ]] || { echo "Name: only a-z, 0-9 and -" >&2; exit 1; }; }

# Makes the running interface match the peer files, without dropping the other connections
sync_peers() {
  local conf
  conf=$(mktemp)
  { wg-quick strip wg0; find "$peers" -name '*.conf' -exec cat {} +; } > "$conf"
  wg syncconf wg0 "$conf"
  rm -f "$conf"
}

# <title> <client key> <host number> <allowed IPs> [<DNS server>]
show_profile() {
  local conf
  conf="[Interface]
PrivateKey = $2
Address = 10.100.0.$3/32, fd10:100::$3/128
${5:+DNS = $5
}
[Peer]
PublicKey = $(wg pubkey < /etc/wireguard/server.key)
Endpoint = $(ip -4 route get 1.1.1.1 | sed -n 's/.* src \([0-9.]*\).*/\1/p'):$(wg show wg0 listen-port)
AllowedIPs = $4
PersistentKeepalive = 25"
  printf '\n===== %s =====\n%s\n\n' "$1" "$conf"
  qrencode -t ansiutf8 <<< "$conf"
}

case "${1:-}" in
  add)
    [[ $# -eq 2 ]] || usage
    check_name "$2"
    file="$peers/$2.conf"
    [[ ! -e "$file" ]] || { echo "$2 exists already; remove it first." >&2; exit 1; }
    host=2
    while grep -qsF "AllowedIPs = 10.100.0.$host/32" "$peers"/*.conf; do host=$((host + 1)); done
    (( host <= 254 )) || { echo "No address left." >&2; exit 1; }
    key=$(wg genkey)
    cat > "$file" <<PEER
[Peer]
PublicKey = $(wg pubkey <<< "$key")
AllowedIPs = 10.100.0.$host/32, fd10:100::$host/128
PEER
    sync_peers
    echo "The private key is shown only now and not stored on the server."
    show_profile "$2, admin: only this server" "$key" "$host" "10.100.0.1/32"
    # ::/0 goes into the tunnel as well and ends at the server, so IPv6 cannot bypass the VPN
    show_profile "$2, all traffic" "$key" "$host" "0.0.0.0/0, ::/0" "9.9.9.9"
    ;;
  remove)
    [[ $# -eq 2 ]] || usage
    check_name "$2"
    [[ -e "$peers/$2.conf" ]] || { echo "Unknown device: $2" >&2; exit 1; }
    rm "$peers/$2.conf"
    sync_peers
    ;;
  list)
    find "$peers" -name '*.conf' -printf '%f\n' | sed 's/\.conf$//' | sort
    wg show wg0
    ;;
  sync) sync_peers ;;
  *) usage ;;
esac
EOF
chmod 755 /usr/local/sbin/vpn-client
iface=$(ip route show default | awk '{print $5; exit}')
(umask 077; cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
PrivateKey = $(cat /etc/wireguard/server.key)
Address = 10.100.0.1/24, fd10:100::1/64
ListenPort = $VPN_PORT
PostUp = /usr/local/sbin/vpn-client sync
PostUp = iptables -t nat -A POSTROUTING -s 10.100.0.0/24 -o $iface -j MASQUERADE
PostDown = iptables -t nat -D POSTROUTING -s 10.100.0.0/24 -o $iface -j MASQUERADE
EOF
)
echo 'net.ipv4.ip_forward = 1' > /etc/sysctl.d/90-vpn.conf
sysctl -q -p /etc/sysctl.d/90-vpn.conf
ufw allow "$VPN_PORT/udp"
ufw allow in on wg0 to any port 22 proto tcp
ufw route allow in on wg0 out on "$iface" from 10.100.0.0/24
systemctl enable wg-quick@wg0
systemctl restart wg-quick@wg0

log "Installing Coolify"
if [[ -f /data/coolify/source/.env ]]; then
  echo "Coolify is already installed; update it from its dashboard."
else
  # https://coolify.io/docs/get-started/installation
  curl -fsSL https://cdn.coollabs.io/coolify/install.sh | bash
fi

systemctl enable coolify-port-guard.service
systemctl restart coolify-port-guard.service
systemctl enable egress-guard.service egress-guard-refresh.timer
systemctl restart egress-guard.service egress-guard-refresh.timer

log "Done"
cat <<'EOF'
Open the Coolify dashboard through an SSH tunnel (the port is closed to the outside):

  ssh -N -L 8000:localhost:8000 -L 6001:localhost:6001 -L 6002:localhost:6002 root@<server-ip>

then visit http://localhost:8000 and create the admin account.

Add a device to the VPN (prints its configuration and QR codes):

  ssh -t root@<server-ip> vpn-client add <name>
EOF
