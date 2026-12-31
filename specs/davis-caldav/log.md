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

## T-1: Davis und MariaDB im Compose, erledigt

- Geändert: `stacks/hermes-agent/compose.yaml`, `specs/davis-caldav/tasks.md`
- Prüfungen: `docker compose -f stacks/hermes-agent/compose.yaml config` → grün (nur Warnungen für in Coolify zu setzende Variablen); `grep -n latest` → nur `IMAGE_TAG:-latest` von Hermes.
- Abweichungen von der Spezifikation: keine. Handwerklich: Die Traefik-Labels definieren zwei eigene Router (`davis`, `davis-dashboard`) mit fester Host-Regel `cal.169.58.124.58.sslip.io`, Entrypoint `https`, `certresolver=letsencrypt`, Service-Port 9000. Diese Namen (Entrypoint, Resolver) entsprechen der üblichen Coolify-Konfiguration und sind nicht gegen den Server geprüft.
- Offene Punkte: In T-3 prüfen, ob Coolifys eigene Labels für `SERVICE_URL_DAVIS_9000` mit den eigenen Routern kollidieren (doppelter Router ohne Rate-Limit), und ob Entrypoint-/Resolver-Namen stimmen. `DAVIS_DASHBOARD_HTPASSWD` muss in Coolify gesetzt werden.

## 2026-12-19 Review T-1 (Planer)
- Router `davis` und `davis-dashboard` haben feste Prioritäten (1000, 2000), damit der von Coolify erzeugte Router mit gleicher Host-Regel (ohne Rate-Limit und ohne Dashboard-Auth) nie gewinnt. Bei T-3 prüfen: `curl -sI https://cal.169.58.124.58.sslip.io/dashboard` → 401.
- Davis startet erst bei gesunder DB (`depends_on: condition: service_healthy`).
- Kalendernamen in Davis klein schreiben wie im Skill (`reisen-<rnd>`, `termine-<rnd>` …).

## 2026-12-19 T-3 Deployment
- Coolify: Projekt `portfolio`, Umgebung `tools`, Ressource `infrastructuremain-0k1fizpp78ovd64axxojkwju`
  (nicht `private`/`production` wie in docs/hermes-agent.md). Domain `https://cal.169.58.124.58.sslip.io`.
- Migration ausgeführt (25 Migrationen); vorher war der Container wegen HTTP 500 „unhealthy“ und Traefik routete nicht.
- Basic Auth vor `/dashboard` verworfen: Coolify setzt `${DAVIS_DASHBOARD_HTPASSWD}` in Labels wörtlich ein
  (Traefik: `error parsing BasicUser`), und `/login` lag ausserhalb von `/dashboard`. Ersetzt durch: öffentlich nur
  `/dav` und `/.well-known`, Rest 403, Dashboard per SSH-Tunnel (getestet). Variable in Coolify löschen.
- Coolify hängt eigene Middlewares an seinen Router für die Domain; der ist durch die Prioritäten 1000/2000 ohne Wirkung.
- Prüfungen nach Redeploy (Image `5dd09a2` für Hermes):
  - AC-2: `/.well-known/caldav` → 301 `/dav/` ✓; `/dav/` → 401 ✓
  - AC-3: Hermes → `davis:9000/dav/` 401 ✓, → `davis-db:3306` gesperrt ✓, → Internet 200 ✓, genau 1 ACCEPT-Regel ✓
  - AC-4 (neu): `/`, `/login`, `/dashboard`, `/api` → 403 ✓; über Tunnel `/login` 200 ✓
  - AC-5: 40 Fehl-Logins parallel → 21× 401, 19× 429 ✓
- Nebenbefund: Images-Workflow scheiterte, weil `SOURCE_REPOS_TOKEN` ungültig war; neues Token gesetzt, öffentliche
  Images bauen wieder, private noch 403 (Token-Zugriff auf die drei privaten Repos prüfen).

## 2026-12-31 Ausser Betrieb
- Entscheid Nicolas: Davis wird nicht gebraucht, nur die Idee bleibt.
- Vor dem Entfernen geprüft: 0 Benutzer, 0 Kalender, 0 Termine in der Datenbank.
- Geändert: `davis`, `davis-db` und das Volume aus `stacks/hermes-agent/compose.yaml` entfernt. T-4 bis T-6 entfallen.
- Bleibt: `br_netfilter` und die Ausnahme-Mechanik im `egress-guard`. Zurzeit nutzt sie kein Container.
