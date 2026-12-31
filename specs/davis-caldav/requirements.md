# Davis CalDAV-Server im Hermes-Stack

> **Ausser Betrieb seit 2026-12-31 (Entscheid Nicolas).** Der Kalender kommt von einem Anbieter mit CalDAV, sehr
> wahrscheinlich Infomaniak. Diese Spec bleibt als Idee und Rückfallebene erhalten. Der lauffähige Stack steht in Commit
> `087a15f`, Datei `stacks/hermes-agent/compose.yaml`.

## Ziel
Ein eigener CalDAV-Server (Davis) auf dem VPS ist die gemeinsame Quelle für alle automatischen Termine.
Hermes schreibt nach Bestätigung hinein, das iPhone liest und bearbeitet live per CalDAV, Proton abonniert
ausgewählte Kalender als ICS. Private Termine bleiben in Proton.

## Nicht-Ziele
- Keine sensiblen Termine (Arzt, Gesundheit, Persönliches) in Davis.
- Kein CardDAV, kein WebDAV, keine Einladungs-Mails.
- Kein Zugriff von Hermes auf andere Container oder auf den Host.
- Keine eigene Domain in dieser Spec (Start auf `sslip.io`).
- Die MCP-Server für Hermes: eigene Spec `hermes-calendar`.

## Nutzer und Szenarien
- Nicolas (iPhone): sieht und bearbeitet alle Davis-Kalender per CalDAV-Account.
- Hermes: liest und schreibt Termine in freigegebenen Kalendern, über das interne Netz.
- Proton Calendar: abonniert die öffentlich geschalteten Kalender per URL, nur lesend.
- Lokale Skripte (ikmail-sort, später asvz-kalender): schreiben über HTTPS mit eigenem Benutzer.

## Funktionale Anforderungen
- **FR-1** Der Stack `hermes-agent` enthält zusätzlich die Dienste `davis` (`ghcr.io/tchapi/davis-standalone`,
  Version gepinnt) und `davis-db` (MariaDB, Version gepinnt).
- **FR-2** Davis ist von aussen über HTTPS unter einer Traefik-Route erreichbar (Start: `cal.169.58.124.58.sslip.io`).
- **FR-3** Hermes erreicht Davis über das Stack-Netz auf genau einem Port (9000). Alle anderen Sperren des
  `egress-guard` gelten für Hermes weiter.
- **FR-4** Die Datenbank hat keine Route nach aussen und keinen veröffentlichten Port.
- **FR-5** Von aussen sind nur `/dav` und `/.well-known` erreichbar. Alles andere (Status-Seite, `/login`,
  `/dashboard`, `/api`) antwortet von aussen mit 403; das Dashboard erreicht Nicolas nur über einen SSH-Tunnel.
  (Geändert 2026-12-19: zuerst Basic Auth geplant; Coolify setzt Variablen in Labels nicht ein, und `/login` lag
  ausserhalb von `/dashboard`.)
- **FR-6** Logins auf `/dav` sind in Traefik pro IP rate-limitiert.
- **FR-7** Es gibt die Benutzer `nicolas`, `hermes` und `skripte`. `hermes` und `skripte` haben keine eigenen
  Kalender und schreiben nur in freigegebene Kalender von `nicolas`.
- **FR-8** Kalender (Startsatz): Reisen, Freizeit, Termine, Sport, Fristen, Training. Kalender, die Proton braucht,
  sind öffentlich und haben einen Namen mit Zufallsanteil (z.B. `fristen-k8f3q2`).
- **FR-9** ~~Ein tägliches Backup sichert einen Datenbank-Dump verschlüsselt ausserhalb des Servers.~~
  Zurückgestellt (Q-3, Entscheid 2026-12-19): vorerst kein Backup.
- **FR-10** Die Doku `docs/davis.md` beschreibt Einrichtung, Benutzer, Freigaben, öffentliche URLs, Backup und Restore.

## Nicht-funktionale Anforderungen
- **NFR-1** Speicher: Davis ≤ 256 MB, MariaDB ≤ 384 MB (Limits im Compose).
- **NFR-2** `APP_ENV=prod`, eigenes `APP_SECRET`, keine Standard-Passwörter (`admin/test`).
- **NFR-3** Alle Geheimnisse kommen aus Coolify (`SERVICE_PASSWORD_*`, `SERVICE_BASE64_*`), keine im Repo.
- **NFR-4** Ein Neustart von Hermes oder Davis darf keine Daten verlieren (benannte Volumes).
- **NFR-5** Die `egress-guard`-Ausnahme ist an ein Label gebunden und gilt nur für das Paar Hermes → Davis:9000.

## Akzeptanzkriterien
- **AC-1** (FR-1, FR-4, NFR-1) Gegeben die Compose-Datei, wenn sie geprüft wird, dann hat `davis` und `davis-db`
  je ein Memory-Limit, gepinnte Tags (kein `latest`) und `davis-db` kein `ports`/keine Domain.
  Prüfung: `docker compose -f stacks/hermes-agent/compose.yaml config` läuft ohne Fehler; `grep -n 'latest' stacks/hermes-agent/compose.yaml` zeigt nur `IMAGE_TAG:-latest` von Hermes.
- **AC-2** (FR-2) Gegeben der deployte Stack, wenn `curl -sI https://cal.169.58.124.58.sslip.io/.well-known/caldav`,
  dann Antwort 301/302 auf `/dav`. Prüfung: Befehl von aussen.
- **AC-3** (FR-3, NFR-5) Gegeben Hermes läuft, wenn im Container `curl -s -o /dev/null -w '%{http_code}' http://davis:9000/dav/`,
  dann `401`. Wenn `curl -m 5 http://davis-db:3306` oder ein anderer Container, dann Timeout.
  Prüfung: `docker exec` in den Hermes-Container.
- **AC-4** (FR-5) Gegeben ein Client von aussen, wenn `GET /`, `/login` oder `/dashboard`, dann `403`; `/dav/`
  liefert `401`. Über den SSH-Tunnel liefert `/login` die Login-Seite.
- **AC-5** (FR-6) Gegeben 30 fehlerhafte Logins in 10 s, dann antwortet Traefik mit `429`.
- **AC-6** (FR-7, FR-8) Gegeben Benutzer `hermes`, wenn er per CalDAV in `reisen-*` schreibt, dann `201`; wenn er
  in einen nicht freigegebenen Kalender schreibt, dann `403`.
- **AC-7** (FR-8) Gegeben ein öffentlicher Kalender, wenn ohne Login die öffentliche URL abgerufen wird, dann
  liefert sie gültiges iCalendar (`BEGIN:VCALENDAR`). Ein privater Kalender liefert ohne Login `401`.
- **AC-8** (FR-9, zurückgestellt) Gegeben das Backup lief, wenn der Dump in eine leere MariaDB zurückgespielt wird, dann sind alle
  Kalender und Termine da. Prüfung: Restore-Test laut `docs/davis.md`.
- **AC-9** (FR-10) `docs/davis.md` existiert und ist in `README.md` und `docs/hermes-agent.md` verlinkt.

## Offene Fragen
- **Q-1** ~~Wie erlaubt der `egress-guard` Hermes → Davis?~~ **Entschieden (Nicolas und Agent, 2026-12-19):**
  Test auf dem Server: Ohne `br_netfilter` sieht iptables den Verkehr innerhalb eines Docker-Netzes nicht. Hermes
  erreichte darum jeden Container im eigenen Netz, fremde Netze nicht. Lösung: `br_netfilter` fest laden (Sperre
  gilt dann auch im eigenen Netz) und Ausnahme per Label (`allow-from`, `allow-port`, `egress.name`), nur bei
  gemeinsamem Netz. MariaDB im gleichen Stack bleibt damit für Hermes gesperrt.
- **Q-2** ~~Davis im Hermes-Stack oder als eigener Stack?~~ **Entschieden (Nicolas, 2026-12-19): im Hermes-Stack.**
  Grund: Hermes erreicht `davis:9000` ohne Netz zwischen Coolify-Ressourcen; ein Neustart bei Hermes-Updates ist
  harmlos, weil die Daten im Volume liegen.
- **Q-3** ~~Wohin geht das Backup?~~ **Entschieden (Nicolas, 2026-12-19): vorerst kein Backup.** In Davis liegen nur
  automatische Termine, die sich neu erzeugen lassen. T-6 bleibt `[!]`. Erneut prüfen, sobald Hermes von Hand
  bestätigte Termine schreibt (hermes-calendar ist live) oder ein Off-Site-Ziel für den ganzen Server kommt.
- **Q-4** Wie werden Kalender öffentlich und wie lautet die Abo-URL? Das README von Davis dokumentiert es nicht.
  Geplant mit: T-4 prüft es am laufenden Server und schreibt das Ergebnis in `docs/davis.md`. Fallback: Sidecar,
  der `?export` mit Login abruft und unter Token-URL ausliefert.
- **Q-5** Wie bekommt `hermes` Schreibrecht auf Kalender von `nicolas`? Davis kann Kalender teilen; ob mit
  Lese-/Schreibrecht, ist nicht dokumentiert. Geplant mit: Freigabe im Dashboard, geprüft in T-4.
  Fallback: Kalender gehören `hermes`, `nicolas` bekommt sie geteilt.
- **Q-6** Eigene Domain? Empfehlung: später; `sslip.io` reicht, der Umzug ändert nur die Traefik-Route und die
  Abos in Proton und iPhone.
