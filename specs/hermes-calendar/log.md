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
