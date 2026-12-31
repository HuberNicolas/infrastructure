# Aufgaben: Hermes trägt Termine ein

> **Überholt (2026-12-31):** Davis ist entfernt. Der Kalender kommt zu einem Anbieter (siehe
> [`kalender-automation.md`](../kalender-automation.md)). Vor T-4 sind Adresse, Benutzer und Passwort-Variable hier
> anzupassen.

Status: `- [ ]` offen, `- [x]` erledigt, `- [!]` blockiert (Grund in log.md).

## T-1: ÖV-Skript `oev` mit Tests
- [x] Status
- **Ziel:** `oev` sucht Verbindungen und ist ohne Netz getestet.
- **Abhängig von:** keine
- **Dateien:** `images/hermes-agent/bin/oev` (neu), `images/hermes-agent/tests/oev_test.py` (neu),
  `images/hermes-agent/tests/fixtures/oev_zh_bern.json` (neu)
- **Schritte:**
  1. Fixture einmal aufzeichnen: `curl -s 'https://transport.opendata.ch/v1/connections?from=Z%C3%BCrich%20HB&to=Bern&limit=3' > …/oev_zh_bern.json`.
  2. `oev` nach design.md „`oev`“ schreiben (Shebang `#!/usr/bin/env python3`, ausführbar).
  3. `oev_test.py` mit `unittest`: `parse` auf Fixture (Felder, Umstiege, Dauer), `fmt` (Zeilenformat),
     `build_url` (`--an` setzt `isArrivalTime=1`, Umlaute kodiert), `main` bei Timeout (gepatcht) → 1.
- **Nicht tun:** Dockerfile ändern; Abhängigkeiten ausser stdlib.
- **Fertig, wenn:** `python3 images/hermes-agent/tests/oev_test.py` grün; erfüllt AC-2, AC-3.
- **Modell:** günstig
- **Annahme:** Q-1

## T-2: Dockerfile: CalDAV-MCP und `oev`
- [x] Status
- **Ziel:** Das Image enthält `caldav-mcp` 0.2.2 und `oev`; der `oev`-Test läuft im Build.
- **Abhängig von:** T-1
- **Dateien:** `images/hermes-agent/Dockerfile` (ändern)
- **Schritte:**
  1. `ARG CALDAV_MCP_VERSION=0.2.2` zu den anderen ARGs.
  2. Nach der Claude-Code-Installation: `RUN npm install -g --prefix /usr/local --ignore-scripts "@ni-c/caldav-mcp@${CALDAV_MCP_VERSION}" && npm cache clean --force`, mit Kommentar (warum gepinnt, warum im Image).
  3. Test wie beim Git-Guard: `COPY tests/ /tmp/oev-tests/`, im Prüf-`RUN` ausführen, danach löschen.
  4. Im letzten Prüf-`RUN` ergänzen: `test -x /usr/local/bin/caldav-mcp && npm ls -g --prefix /usr/local @ni-c/caldav-mcp | grep 0.2.2 && oev --help >/dev/null`.
  5. Den Kopfkommentar um einen Satz ergänzen (Kalender-Werkzeuge, Link `docs/hermes-calendar.md`).
- **Nicht tun:** Basis-Image oder andere Versionen ändern; `skills/` ins Image kopieren.
- **Fertig, wenn:** `docker build images/hermes-agent` läuft lokal durch (falls Docker da) oder `hadolint` ohne neue
  Fehler; im CI grün; erfüllt AC-1.
- **Modell:** günstig
- **Annahme:** keine

## T-3: Skill und SOUL-Vorlage
- [x] Status
- **Ziel:** Hermes kennt den Ablauf mit Bestätigung.
- **Abhängig von:** keine
- **Dateien:** `images/hermes-agent/skills/kalender/SKILL.md` (neu), `images/hermes-agent/skills/kalender/SOUL.kalender.md` (neu)
- **Schritte:**
  1. `SKILL.md` nach design.md „Skill `kalender`“, Deutsch, STE-Stil (kurze Sätze, eine Anweisung pro Satz),
     Frontmatter `name: kalender`, `description:` ein Satz, wann der Skill gilt. Zwei Beispiele (Text, Screenshot).
  2. `SOUL.kalender.md`: Abschnitt „Kalender“ mit Platzhaltern `<STARTBAHNHOF>`, `<PUFFER_MIN>`, `<ABO: Halbtax|GA|keins>`
     und Tabelle Kalender → Bedeutung (reisen, freizeit, termine, sport, fristen, training) ohne Zufallsanteile.
- **Nicht tun:** Echte persönliche Werte eintragen.
- **Fertig, wenn:** beide Dateien existieren; `grep -c '<' images/hermes-agent/skills/kalender/SOUL.kalender.md` ≥ 3;
  erfüllt AC-7 teilweise.
- **Modell:** günstig
- **Annahme:** Q-3

## T-4: Einrichtung am Server und Abnahme (mit Nicolas)
- [ ] Status
- **Ziel:** Hermes nutzt Kalender und ÖV im echten Betrieb.
- **Abhängig von:** T-2, T-3 (*31.12.2026:* nicht mehr von davis-caldav T-4)
- **Dateien:** `specs/hermes-calendar/log.md`
- **Schritte:**
  1. Nicolas: neues Image deployen; Einrichtung nach `docs/hermes-calendar.md` (App-Passwort, `.env`, `config.yaml`,
     Skill und ausgefüllte SOUL-Teile ins Volume).
  2. `hermes mcp test caldav` ausführen; Abweichung loggen.
  3. Neustart; AC-4, AC-5, AC-6 in Telegram durchspielen; Ergebnisse loggen.
- **Nicht tun:** Hermes-Modell oder approvals ändern ohne Rückfrage.
- **Fertig, wenn:** AC-4 bis AC-6 erfüllt.
- **Modell:** günstig (Anleitung), Ausführung Nicolas
- **Annahme:** Q-2, Q-4

## T-5: Doku
- [ ] Status
- *Abgelöst am 31.12.2026* durch HK-1 (anbieterneutral, ohne Abhängigkeit von T-4): `docs/hermes-calendar.md`,
  siehe log.md. Die Schritte unten bleiben zur Nachvollziehbarkeit.
- **Ziel:** Einrichtung und Grenzen sind beschrieben.
- **Abhängig von:** T-4
- **Dateien:** `docs/hermes-calendar.md` (neu), `docs/hermes-agent.md` (ändern)
- **Schritte:**
  1. `docs/hermes-calendar.md`: Zweck, Werkzeuge (Tabelle mit Version und Rechten), `config.yaml`-Eintrag (bestätigtes
     Format aus T-4), Skill und SOUL einrichten, Update-Ablauf (Version von Hand prüfen: `npm view @ni-c/caldav-mcp version`),
     Grenzen (Momentaufnahme, keine Tickets, kein Löschen).
  2. `docs/hermes-agent.md`: kurzer Abschnitt „Calendar“ mit Link; „What remains“ um Kalender-Schreibrecht ergänzen.
- **Nicht tun:** Passwörter oder Kalendernamen mit Zufallsanteil.
- **Fertig, wenn:** AC-7 erfüllt; Link in `docs/hermes-agent.md` vorhanden.
- **Modell:** günstig
- **Annahme:** keine
