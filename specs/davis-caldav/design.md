# Design: Davis CalDAV-Server

## Ausgangslage
- Repo `infrastructure`: Coolify deployt `stacks/<app>/compose.yaml` direkt aus GitHub (`main`).
  Images aus GHCR; Upstream-Images werden im Stack referenziert und gepinnt (`docs/deploying-an-app.md`).
- `stacks/hermes-agent/compose.yaml`: ein Dienst `hermes`, Label `infrastructure.egress=internet-only`,
  keine Domain, Volume `hermes-data`.
- `bootstrap/setup.sh`, Zeilen 102–175: `egress-guard` schreibt pro Container mit dem Label DROP-Regeln in
  `EGRESS-GUARD-FWD` (für alle privaten Netze) und `EGRESS-GUARD-IN`. Wird bei jedem Start/Stopp eines
  gelabelten Containers und alle 5 Minuten neu gebaut.
- Domains: `SERVICE_URL_<SERVICE>_<PORT>` im Compose, Domain in Coolify gesetzt; Let's Encrypt über Traefik.
- Prüfbefehle: `docker compose -f <datei> config`, `bash -n bootstrap/setup.sh`, `shellcheck bootstrap/setup.sh`
  (falls installiert). Es gibt keine Testsuite für die Stacks.

## Entscheidungen
| Thema | Entscheidung | Begründung |
|---|---|---|
| Image | `ghcr.io/tchapi/davis-standalone:5.6.4` | Bringt Caddy mit, lauscht auf 9000; neueste Version (04.12.2026) |
| Datenbank | `mariadb:11.4` (LTS) | Von Davis empfohlen (MySQL/MariaDB); 11.4 ist LTS bis 2029. `serverVersion=mariadb-11.4.0` im `DATABASE_URL` |
| Ort | Im Stack `hermes-agent` (Q-2, entschieden) | Gleiches Netz wie Hermes ohne Coolify-Netz-Tricks |
| Netz-Ausnahme | `br_netfilter` laden + Label auf Davis, ACCEPT-Regel vor DROP (Q-1, entschieden) | Ohne das Modul greift die Sperre im eigenen Netz gar nicht (Test 2026-12-19) |
| Migrationen | Einmalig von Hand, danach bei Updates | Davis migriert nicht beim Start; Befehl in `docs/davis.md` |
| Admin-Schutz | Router für `/dav` + `/.well-known` (Priorität 2000, Rate-Limit); Router für den Rest des Hosts (Priorität 1000) mit `ipallowlist 127.0.0.1/32` → 403. Dashboard nur per SSH-Tunnel | Davis hat keine 2FA; Coolify setzt `${VAR}` in Labels nicht ein (Basic Auth scheiterte, Test 2026-12-19) |
| Rate-Limit | Traefik-Middleware `ratelimit` (average 10, burst 20) auf dem ganzen Host | Davis hat keine Sperre bei Fehlversuchen |
| Benutzer | `nicolas`, `hermes`, `skripte` (Basic Auth, Passwörter 32+ Zeichen in Proton Pass) | Getrennte Rechte, getrennt widerrufbar |
| Protokolle | `CALDAV_ENABLED=true`, `CARDDAV_ENABLED=false`, `WEBDAV_ENABLED=false`, `PUBLIC_CALENDARS_ENABLED=true` | Nur, was gebraucht wird |
| Mail | `INVITE_FROM_ADDRESS` leer, kein `MAILER_DSN` | Keine Einladungs-Mails |
| Zeitzone | `APP_TIMEZONE=Europe/Zurich` | |
| Backup | Zurückgestellt (Q-3). Später: Sidecar `davis-backup` mit restic, Cron 03:30 | Vorerst nur automatische, wiederherstellbare Termine in Davis |

## Struktur
```
stacks/hermes-agent/compose.yaml     ändern: Dienste davis, davis-db; Volume davis-db
bootstrap/setup.sh                   ändern: egress-guard mit ACCEPT-Ausnahme für allow-from-Label
docs/davis.md                        neu: Einrichtung, Benutzer, Freigaben, öffentliche URLs, Update, Hinweis „kein Backup“
docs/hermes-agent.md                 ändern: Konzeptbild + Tabelle „Network“ um Davis ergänzen, Link auf davis.md
README.md                            ändern: Stack-Liste um Davis
```

## Datenmodell und Schnittstellen

### Compose (Skizze, Builder hält sich an Namen und Werte)
```yaml
  davis:
    image: ghcr.io/tchapi/davis-standalone:5.6.4
    restart: unless-stopped
    expose: ["9000"]
    depends_on: [davis-db]
    environment:
      - SERVICE_URL_DAVIS_9000
      - APP_ENV=prod
      - APP_SECRET=${SERVICE_BASE64_64_DAVISSECRET}
      - APP_TIMEZONE=Europe/Zurich
      - DATABASE_DRIVER=mysql
      - DATABASE_URL=mysql://davis:${SERVICE_PASSWORD_DAVISDB}@davis-db:3306/davis?serverVersion=mariadb-11.4.0&charset=utf8mb4
      - ADMIN_LOGIN=admin
      - ADMIN_PASSWORD=${SERVICE_PASSWORD_DAVISADMIN}
      - AUTH_METHOD=Basic
      - AUTH_REALM=SabreDAV
      - CALDAV_ENABLED=true
      - CARDDAV_ENABLED=false
      - WEBDAV_ENABLED=false
      - PUBLIC_CALENDARS_ENABLED=true
      - SYMFONY_TRUSTED_PROXIES=REMOTE_ADDR
    labels:
      - infrastructure.egress.allow-from=hermes-agent
      - infrastructure.egress.allow-port=9000
      # Traefik-Middlewares: ratelimit (ganzer Host), basicauth (nur /dashboard)
    deploy: { resources: { limits: { memory: 256M } } }
  davis-db:
    image: mariadb:11.4
    restart: unless-stopped
    environment:
      - MARIADB_DATABASE=davis
      - MARIADB_USER=davis
      - MARIADB_PASSWORD=${SERVICE_PASSWORD_DAVISDB}
      - MARIADB_ROOT_PASSWORD=${SERVICE_PASSWORD_DAVISDBROOT}
    volumes: [davis-db:/var/lib/mysql]
    healthcheck: { test: ["CMD", "healthcheck.sh", "--connect", "--innodb_initialized"], interval: 30s }
    deploy: { resources: { limits: { memory: 384M } } }
```
Hermes bekommt das zusätzliche Label `infrastructure.egress.name=hermes-agent`.

### egress-guard (neues Verhalten)
1. Für jeden Container mit `infrastructure.egress=internet-only` die IPs ermitteln (wie bisher).
2. **Neu, vor den DROP-Regeln:** Für jeden laufenden Container `T` mit Label `infrastructure.egress.allow-from=<name>`:
   wenn ein Container `S` mit `internet-only` und `infrastructure.egress.name=<name>` existiert **und** `S` und `T`
   ein gemeinsames Docker-Netz haben, dann pro gemeinsamer IP-Paarung:
   `iptables -A EGRESS-GUARD-FWD -s <S-ip> -d <T-ip> -p tcp --dport <allow-port> -m conntrack --ctstate NEW -j ACCEPT`.
3. Dann die bisherigen DROP-Regeln.
4. Der Watcher reagiert auf Start/Stopp jedes Containers (mehrere `label`-Filter bei `docker events` gelten als UND).
6. `setup.sh` lädt `br_netfilter` beim Boot (`/etc/modules-load.d/br_netfilter.conf`) und setzt
   `net.bridge.bridge-nf-call-iptables=1` (`/etc/sysctl.d/90-bridge-nf.conf`).
5. Fehlt `allow-port` oder ist er keine Zahl 1–65535: keine ACCEPT-Regel, Warnung über `logger`.

### Öffentliche Kalender und Freigaben
Format wird in T-4 am laufenden Server bestimmt (Q-4, Q-5) und in `docs/davis.md` eingetragen.

## Konventionen
- Kommentare in Compose und Skript auf Englisch, im Stil der bestehenden Dateien (erklären das Warum).
- Jeder Dienst hat ein Memory-Limit, keinen `ports:`-Eintrag.
- Keine Geheimnisse im Repo; nur `${SERVICE_*}`-Platzhalter.
- Doku auf Englisch wie die übrigen `docs/*.md`, mit Tabellen statt Fliesstext.
- Commits ohne Claude-Co-Autor, nicht pushen ohne Auftrag.

## Risiken
- `egress-guard`-Fehler sperrt Hermes aus oder öffnet zu viel: T-2 nur mit starkem Modell, Test auf dem Server mit
  `iptables -S EGRESS-GUARD-FWD` vor und nach; Rücknahme = altes Skript erneut ausführen.
- Davis-Port oder Healthcheck anders als angenommen: T-3 prüft `curl http://localhost:9000/` im Container.
- Öffentliche Kalender in Davis funktionieren nicht wie erwartet: Fallback-Sidecar (Q-4), eigene Aufgabe.
- Proton lädt Abos nur alle 8–16 h: kein Fehler, steht in der Doku.
- Subdomain erscheint in Zertifikats-Logs: hingenommen (nur Existenz, keine Inhalte).
