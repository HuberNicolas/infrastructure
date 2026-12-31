# VPN

WireGuard runs directly on the server, set up by [`bootstrap/setup.sh`](../bootstrap/setup.sh). It keeps working when
Docker or Coolify is down. Only UDP port 51820 is open for it, and WireGuard does not answer packets without a valid
key.

## Add a device

1. Install the WireGuard app: <https://www.wireguard.com/install/>
2. Run this in your own terminal. The output contains the private key of the device, so keep it out of chats and logs:

   ```bash
   ssh -t root@<server-ip> vpn-client add phone
   ```

3. Scan the QR codes, or save the text as a `.conf` file and import it. There are two profiles; switch on one at a time:

| Profile | What goes through the VPN | Use |
|---|---|---|
| admin | only this server (`10.100.0.1`) | Coolify at <http://10.100.0.1:8000>, SSH to `root@10.100.0.1` |
| all traffic | everything, with DNS from Quad9 | untrusted Wi-Fi |

Use a separate name for every device, because two devices cannot share a key.

## Manage devices

```bash
ssh root@<server-ip> vpn-client list
ssh root@<server-ip> vpn-client remove phone
```

## Limits

- The VPN does not make you anonymous: websites see the address of the server.
- IPv6 does not leave the server. In the profile for all traffic, IPv6 goes into the tunnel and stops there, so nothing
  bypasses the VPN.
- Networks that block UDP block the VPN. SSH on port 22 stays open as the way in.
- A firewall in the panel of the provider must allow UDP 51820.
