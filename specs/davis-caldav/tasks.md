# Aufgaben: Davis CalDAV-Server

Status: `- [ ]` offen, `- [x]` erledigt, `- [!]` blockiert (Grund in log.md).

## T-1: Davis und MariaDB im Compose
- [x] Status
- **Ziel:** `davis` und `davis-db` stehen im Stack `hermes-agent` gemäss design.md.
- **Abhängig von:** keine
- **Dateien:** `stacks/hermes-agent/compose.yaml` (ändern)
- **Schritte:**
  1. Dienste `davis` und `davis-db` und Volume `davis-db` exakt nach der Skizze in design.md einfügen.
  2. Hermes das Label `infrastructure.egress.name=hermes-agent` geben.
  3. Traefik-Labels für `davis`: Middleware `davis-ratelimit` (average 10, burst 20, period 1s) auf dem Router;
     zweiter Router mit `PathPrefix(`/dashboard`)` und Middleware `davis-dashboard-auth` (basicauth, Benutzer aus
     Variable `DAVIS_DASHBOARD_HTPASSWD`, in Coolify gesetzt).
  4. Kopfkommentar der Datei um zwei Sätze zu Davis ergänzen (Zweck, Link `docs/davis.md`).
- **Nicht tun:** `bootstrap/setup.sh` ändern; Backup-Dienst anlegen; Hermes-Einstellungen ändern.
- **Fertig, wenn:** `docker compose -f stacks/hermes-agent/compose.yaml config >/dev/null` läuft grün; erfüllt AC-1.
- **Modell:** günstig
- **Annahme:** Q-1 (Q-2 entschieden: Hermes-Stack)

## T-2: egress-guard-Ausnahme
- [x] Status — im Repo umgesetzt 2026-12-19 (Agent, stark); Einspielen auf dem Server offen, siehe log.md
- **Ziel:** Hermes erreicht Davis auf Port 9000, sonst bleibt alles gesperrt.
- **Abhängig von:** T-1
- **Dateien:** `bootstrap/setup.sh` (ändern, Abschnitt egress-guard Zeilen 102–175)
- **Schritte:**
  1. Im Heredoc von `/usr/local/sbin/egress-guard` vor der DROP-Schleife die ACCEPT-Logik nach design.md
     „egress-guard (neues Verhalten)“ einfügen. Gemeinsame Netze über
     `docker inspect -f '{{range $k,$v := .NetworkSettings.Networks}}{{$k}}={{$v.IPAddress}} {{end}}'` ermitteln.
  2. Den Watcher in `egress-guard.service` so ändern, dass er auch bei Start/Stopp von Containern mit
     `infrastructure.egress.allow-from` neu baut.
  3. Den Kommentar über dem Abschnitt um die Ausnahme ergänzen (ein Absatz).
- **Nicht tun:** Die privaten Netze oder die DROP-Regeln ändern; andere Teile von `setup.sh` ändern.
- **Fertig, wenn:** `bash -n bootstrap/setup.sh` grün; `shellcheck` ohne neue Warnungen (falls vorhanden);
  Trockenlauf: das Heredoc-Skript in eine Datei schreiben und mit einem `docker`-Stub (Funktion, die feste Werte
  ausgibt) und einem `iptables`-Stub (echo) laufen lassen; die Ausgabe zeigt genau eine ACCEPT-Zeile pro Paar vor
  den DROP-Zeilen. Auf dem Server: AC-3.
- **Modell:** stark
- **Annahme:** Q-1

## T-3: Erstes Deployment und Migration (von Hand, mit Nicolas)
- [x] Status — 2026-12-19
- **Ziel:** Davis läuft, Schema ist angelegt, Domain antwortet.
- **Abhängig von:** T-1, T-2
- **Dateien:** keine (Betrieb); Ergebnis in `log.md`
- **Schritte:**
  1. Nicolas pusht, führt `bootstrap/setup.sh` erneut auf dem Server aus, setzt in Coolify die Domain
     `https://cal.169.58.124.58.sslip.io` für `davis` und `DAVIS_DASHBOARD_HTPASSWD`, deployt.
  2. `docker exec $(docker ps -qf name=^davis-) sh -c "APP_ENV=prod bin/console doctrine:migrations:migrate --no-interaction"`
  3. AC-2, AC-3, AC-4, AC-5 prüfen und Ergebnisse loggen.
- **Nicht tun:** Benutzer anlegen (T-4).
- **Fertig, wenn:** AC-2 bis AC-5 erfüllt.
- **Modell:** günstig (Anleitung), Ausführung Nicolas
- **Annahme:** keine

## T-4: Benutzer, Kalender, Freigaben, öffentliche URLs klären
- [ ] Status
- **Ziel:** Benutzer und Kalender existieren; Q-4 und Q-5 sind beantwortet.
- **Abhängig von:** T-3
- **Dateien:** `specs/davis-caldav/log.md` (Befunde)
- **Schritte:**
  1. Im Dashboard Benutzer `nicolas`, `hermes`, `skripte` anlegen.
  2. Für `nicolas` Kalender anlegen: `reisen-<rnd>`, `freizeit-<rnd>`, `termine-<rnd>`, `sport-<rnd>`,
     `fristen-<rnd>`, `training-<rnd>` (`<rnd>` = 6 Zeichen aus `openssl rand -hex 3`). Öffentlich: nur die, die
     Proton braucht (Start: fristen, sport, training, reisen).
  3. Kalender an `hermes` (alle sechs) und `skripte` (reisen, fristen, sport) mit Schreibrecht teilen.
  4. Prüfen und loggen: öffentliche URL eines Kalenders (ohne Login), Antwort eines privaten ohne Login,
     Schreibtest als `hermes` per `curl -X PUT` mit kleinem VEVENT in erlaubten und verbotenen Kalender.
- **Nicht tun:** Fallback-Sidecar bauen; falls nötig, als neue Aufgabe vorschlagen.
- **Fertig, wenn:** AC-6 und AC-7 erfüllt oder Abweichung in log.md mit Vorschlag.
- **Modell:** günstig (mit Nicolas)
- **Annahme:** Q-4, Q-5

## T-5: Doku
- [ ] Status
- **Ziel:** Betrieb von Davis ist ohne diese Spec nachvollziehbar.
- **Abhängig von:** T-4
- **Dateien:** `docs/davis.md` (neu), `docs/hermes-agent.md` (ändern), `README.md` (ändern)
- **Schritte:**
  1. `docs/davis.md`: Zweck, Konzept (Mermaid wie in hermes-agent.md), Einrichtung (T-3), Benutzer und Freigaben,
     öffentliche URLs (Befund aus T-4), iPhone-Account, Proton-Abo, Update (Tag erhöhen, Migration mit
     `--allow-no-migration`), Abschnitt „Backups“: bewusst keine; nur wiederherstellbare Termine, vor riskanten
     Änderungen Contabo-Snapshot; Troubleshooting.
  2. `docs/hermes-agent.md`: Concept-Diagramm um Davis ergänzen; in „Layers“ die Ausnahme beschreiben; in
     „What remains“: Hermes kann Termine in freigegebenen Kalendern schreiben und ändern.
  3. `README.md`: Davis in der Stack-Übersicht.
- **Nicht tun:** Persönliche Kalendernamen mit Zufallsanteil in die Doku schreiben (öffentliches Repo).
- **Fertig, wenn:** AC-9 erfüllt; `grep -n 'davis.md' README.md docs/hermes-agent.md` findet beide Links.
- **Modell:** günstig
- **Annahme:** keine

## T-6: Backup mit restic
- [!] Status — zurückgestellt (Q-3: vorerst kein Backup, Entscheid 2026-12-19)
- **Ziel:** Täglicher verschlüsselter Dump ausserhalb des Servers, Restore getestet.
- **Abhängig von:** T-3, Q-3
- **Dateien:** `stacks/hermes-agent/compose.yaml` (ändern), `docs/davis.md` (ändern)
- **Schritte:**
  1. Dienst `davis-backup` (Image gepinnt, Memory 128M) mit Cron 03:30 Europe/Zurich:
     `mariadb-dump --single-transaction davis | restic backup --stdin --stdin-filename davis.sql`,
     danach `restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune`.
  2. Variablen `RESTIC_REPOSITORY`, `RESTIC_PASSWORD` (Coolify) und Zugang zum Ziel.
  3. Restore-Anleitung in `docs/davis.md`, Restore einmal in eine Wegwerf-MariaDB testen.
- **Nicht tun:** Hermes-Volume sichern (eigenes Thema).
- **Fertig, wenn:** AC-8 erfüllt.
- **Modell:** günstig
- **Annahme:** Q-3
