# Log: Davis CalDAV-Server im Hermes-Stack

## 2026-12-19 Entscheide
- Q-2: Davis im Hermes-Stack (Nicolas).
- Q-3: vorerst kein Backup; T-6 zurückgestellt (Nicolas).

## 2026-12-19 T-2 egress-guard
- Test auf dem Server mit Wegwerf-Containern (`egtest-*`, danach entfernt): Container mit `internet-only` erreichte
  einen Container im **gleichen** Netz (HTTP 404 = verbunden), einen in einem anderen Netz nicht (Timeout),
  Internet offen. Ursache: `br_netfilter` nicht geladen, Bridge-Verkehr umgeht iptables.
- Geändert: `bootstrap/setup.sh` lädt `br_netfilter`, `egress-guard` setzt ACCEPT-Regeln für Label-Paare vor die
  DROP-Regeln, Watcher reagiert auf alle Container-Starts/-Stopps.
- Geprüft: `bash -n` grün; Trockenlauf mit Stubs (docker, iptables, logger): genau eine ACCEPT-Regel für das
  passende Paar vor den DROP-Regeln; ungültiger Port → Log, keine Regel; falscher Name → keine Regel.
- Server-Ausgangslage vor dem Einspielen: alle Apps 200 (threat-radar 401 Login), Hermes → Telegram 302, OpenRouter 200.
- Eingespielt auf dem Server (2026-12-19, von Nicolas freigegeben): `br_netfilter` geladen und beim Boot fest,
  neues `/usr/local/sbin/egress-guard` und `egress-guard.service`. Sicherung: `/root/egress-guard.bak`,
  `/root/egress-guard.service.bak`, `/root/egress-guard-rules.bak`.
- Nachher geprüft: alle Apps unverändert (200, threat-radar 401), Hermes → Telegram 302, OpenRouter 200.
  Wegwerf-Test (`egtest-*`, danach entfernt): Quelle mit Label → Ziel-Port 9000 mit Freigabe OFFEN, Port 9001 am
  gleichen Ziel GESPERRT, Container ohne Freigabe im gleichen Netz GESPERRT, unmarkierter Nachbar → Container OFFEN,
  Internet OFFEN. Nach dem Aufräumen 0 ACCEPT-Regeln. AC-3 ist damit für die Mechanik belegt; mit Davis selbst nach T-3.
- Rücknahme: `install -m 755 /root/egress-guard.bak /usr/local/sbin/egress-guard`, ebenso die Unit,
  `systemctl daemon-reload && systemctl restart egress-guard`; Modul: `/etc/modules-load.d/br_netfilter.conf`
  löschen, `modprobe -r br_netfilter`.
- Hinweis: Der Server läuft jetzt mit dem Stand aus `bootstrap/setup.sh`, der noch nicht committet ist.
