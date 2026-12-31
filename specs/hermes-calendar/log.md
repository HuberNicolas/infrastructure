# Log: Hermes trägt Termine ein (Kalender und ÖV)

## T-1: ÖV-Skript `oev` mit Tests, erledigt

- Geändert: `images/hermes-agent/bin/oev`, `images/hermes-agent/tests/oev_test.py`, `images/hermes-agent/tests/fixtures/oev_zh_bern.json`
- Prüfungen: `python3 images/hermes-agent/tests/oev_test.py` → 11 Tests OK; manueller Lauf gegen die Live-API ok
- Abweichungen von der Spezifikation: keine (Fixture ist die aufgezeichnete Antwort vom 2026-12-19; der Test lädt `oev` aus `../bin/oev` oder `/usr/local/bin/oev`, damit er im Image-Build laufen kann)
- Offene Punkte: keine

## T-2: Dockerfile: CalDAV-MCP und `oev`, erledigt

- Geändert: `images/hermes-agent/Dockerfile`
- Prüfungen: `docker build images/hermes-agent` → grün (oev-Tests 11 OK im Build, `npm ls` zeigt `@ni-c/caldav-mcp@0.2.2`, `oev --help` ok); lokal nur mit `/Applications/Docker.app/Contents/Resources/bin` im PATH (Credential-Helper)
- Abweichungen von der Spezifikation: keine
- Offene Punkte: keine

## T-3: Skill und SOUL-Vorlage, erledigt

- Geändert: `images/hermes-agent/skills/kalender/SKILL.md`, `images/hermes-agent/skills/kalender/SOUL.kalender.md`
- Prüfungen: `grep -c '<' images/hermes-agent/skills/kalender/SOUL.kalender.md` → 3; beide Dateien vorhanden; kein Passwort-Treffer ausserhalb der Tests
- Abweichungen von der Spezifikation: keine (Kalendernamen klein geschrieben wie in der Aufgabe; design.md nennt im Beispiel „Termine“ und „Reisen“, Namen in Davis bei T-4 abgleichen)
- Offene Punkte: keine

## HK-1: anbieterneutral und Doku, erledigt (31.12.2026)

Ersetzt T-5. Davis ist ausser Betrieb; Entscheide in requirements.md und design.md mit Datum abgelöst.

- Geändert: Skill `kalender`, `SOUL.kalender.md`, `docs/hermes-calendar.md` (neu), `docs/hermes-agent.md`, diese Spec
- Im Test gezeigt (Image `nousresearch/hermes-agent:v0.21.6`, `caldav-mcp` 0.2.2, Radicale 3.9.4 mit TLS, erfundene Daten,
  Tastendruck der Freigabe simuliert):
  - `${NAME}` in `env` wird aus `/opt/data/.env` ersetzt.
  - `hermes mcp test caldav`: 7 Werkzeuge, kein `delete_event`. Der Test gelingt auch ohne Passwort.
  - `trust: untrusted`: `create_event` fragt bei `smart`, `manual`, `off` und im YOLO-Modus; „once“, „session“ und
    „always“ erlauben nur diesen einen Aufruf. Im Cron-Kontext wird ohne Frage abgelehnt. Ohne `trust` keine Frage.
- Ungetestet: Infomaniak, Telegram-Knöpfe, Ablauf mit Modell (T-4), Freigabe im CLI
