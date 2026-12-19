# Log: Hermes trägt Termine ein (Kalender und ÖV)

## T-1: ÖV-Skript `oev` mit Tests, erledigt

- Geändert: `images/hermes-agent/bin/oev`, `images/hermes-agent/tests/oev_test.py`, `images/hermes-agent/tests/fixtures/oev_zh_bern.json`
- Prüfungen: `python3 images/hermes-agent/tests/oev_test.py` → 11 Tests OK; manueller Lauf gegen die Live-API ok
- Abweichungen von der Spezifikation: keine (Fixture ist die aufgezeichnete Antwort vom 2026-12-19; der Test lädt `oev` aus `../bin/oev` oder `/usr/local/bin/oev`, damit er im Image-Build laufen kann)
- Offene Punkte: keine
