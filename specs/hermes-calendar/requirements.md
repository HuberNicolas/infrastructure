# Hermes trägt Termine ein (Kalender und ÖV)

> **Überholt (2026-12-31):** Davis ist entfernt. Der Kalender kommt zu einem Anbieter (siehe
> [`kalender-automation.md`](../kalender-automation.md)). Vor T-4 sind Adresse, Benutzer und Passwort-Variable hier
> anzupassen.

## Ziel
Nicolas schreibt Hermes in Telegram einen Termin (Text, Screenshot, weitergeleitete Mail, Zugverbindung). Hermes
schlägt einen Eintrag vor, bei Bedarf mit Reiseblock, und schreibt erst nach einem Ja in den Kalender (CalDAV).

## Nicht-Ziele
- Kein Löschen von Terminen durch Hermes.
- Kein Zugriff auf Proton Mail oder Proton Calendar.
- Kein Ticketkauf, höchstens ein Link auf sbb.ch.
- Kein Morgen-Briefing (eigene Spec später).

## Nutzer und Szenarien
- Nicolas: „Do 14:00 Termin in Bern, Zug ab Zürich HB“ → zwei Vorschläge (Termin in „Termine“, Reiseblock in
  „Reisen“) → „ja“ → beide eingetragen → Hermes fragt nach der Rückfahrt.
- Nicolas: „Wann habe ich nächste Woche zwei Stunden frei für einen langen Lauf?“ → Hermes liest den Kalender und nennt Lücken.

## Funktionale Anforderungen
- **FR-1** Das Hermes-Image enthält den CalDAV-MCP `@ni-c/caldav-mcp` in fester Version (0.2.2), global installiert.
- **FR-2** Hermes spricht über den CalDAV-MCP mit jedem CalDAV-Server (Beispiel: Infomaniak). Konfiguration:
  `CALDAV_ALLOW_TOOLS=essential` (kein `delete_*`, kein `move_event`), `trust: untrusted`, `CALDAV_TIMEZONE=Europe/Zurich`;
  `CALDAV_URL`, `CALDAV_USERNAME` und `CALDAV_PASSWORD` kommen aus `/opt/data/.env`. Nur HTTPS, ohne
  `CALDAV_ALLOW_PLAINTEXT`.
  - *Abgelöst am 31.12.2026:* `CALDAV_URL=http://davis:9000/dav/`, `CALDAV_USERNAME=hermes`,
    `CALDAV_ALLOW_PLAINTEXT=true` (nur Stack-Netz). Grund: Davis ist ausser Betrieb (`specs/davis-caldav`).
- **FR-3** Das Image enthält ein eigenes ÖV-Werkzeug `oev` (Python-Standardbibliothek), das Verbindungen über
  `https://transport.opendata.ch/v1/connections` sucht und kompakt als JSON und Text ausgibt.
- **FR-4** Ein Hermes-Skill `kalender` beschreibt den Ablauf: Termin erkennen, Kalender wählen, Reiseblock
  vorschlagen, auf Bestätigung warten, schreiben, nach Rückfahrt fragen.
- **FR-5** Eine Vorlage `SOUL.kalender.md` im Repo enthält Platzhalter für Startbahnhof, Puffer, Halbtax/GA und die
  Kalenderliste mit Bedeutung. Die echte Fassung liegt nur im Volume.
- **FR-6** Die Doku beschreibt Einrichtung (Passwort für `hermes` hinterlegen, `config.yaml`-Eintrag), Test und
  Grenzen.

## Nicht-funktionale Anforderungen
- **NFR-1** Keine MCP-Installation zur Laufzeit (`npx` ohne Version ist verboten); alles im Image, Version gepinnt.
- **NFR-2** Das CalDAV-App-Passwort steht nur im Volume (`/opt/data/.env`, Rechte 600), nie im Repo oder Image. Es ist
  eigens für Hermes, widerrufbar und kein Mail-Passwort.
- **NFR-3** Höchstens zwei zusätzliche Werkzeugquellen (ein MCP, ein Skript), damit der Kontext klein bleibt.
- **NFR-4** `oev` bricht nach 10 s ab und gibt bei Fehlern eine Zeile auf stderr und Exit-Code 1.

## Akzeptanzkriterien
- **AC-1** (FR-1, NFR-1) Gegeben der Image-Build, wenn er läuft, dann gibt `caldav-mcp --version` (oder der
  Paket-Check im Dockerfile) `0.2.2` aus. Prüfung: Build-Log der Action „Images“.
- **AC-2** (FR-3, NFR-4) Gegeben `oev "Zürich HB" "Bern" --an 2027-01-14T14:00`, dann gibt es höchstens 3
  Verbindungen mit Abfahrt, Ankunft, Gleis, Umstiegen, Dauer aus. Prüfung: `python3 images/hermes-agent/bin/oev_test.py`
  (Tests mit aufgezeichneter Antwort, ohne Netz).
- **AC-3** (FR-3) Gegeben keine Netzverbindung, dann Exit-Code 1 und eine Fehlerzeile. Prüfung: Test in `oev_test.py`.
- **AC-4** (FR-2) Gegeben Hermes läuft, wenn Nicolas „Welche Kalender siehst du?“ schreibt, dann nennt Hermes die
  Kalender des Kontos und kein Werkzeug `delete_event`. Prüfung: Telegram, Ergebnis in log.md.
  - *Abgelöst am 31.12.2026:* „die freigegebenen Davis-Kalender“.
- **AC-5** (FR-4) Gegeben das Szenario „Do 14:00 Bern, Zug ab Zürich HB“, dann schlägt Hermes zwei Einträge vor und
  schreibt erst nach „ja“. Ein „nein“ schreibt nichts. Prüfung: Telegram + iPhone-Kalender, log.md.
- **AC-6** (FR-4) Gegeben ein Screenshot einer Terminbestätigung, dann erkennt Hermes Datum, Zeit, Ort und schlägt
  einen Eintrag vor. Prüfung: Telegram, log.md.
- **AC-7** (FR-5, NFR-2) `grep -rn -i 'password\|passwort' images/hermes-agent docs/hermes-calendar.md` findet keine
  echten Werte.

## Offene Fragen
- **Q-1** Fahrplan über MCP oder Skript? Befund: `swiss-rail-mcp` ist ein Alias von `swisstrip-mcp`, proprietär
  lizenziert, und leitet alle Abfragen an `mcp.swisstrip.app` weiter (nicht an transport.opendata.ch).
  `swiss-transport-mcp` gibt es auf npm nicht. Empfehlung: **eigenes Skript `oev`** + Skill; kein fremder Server,
  kein Key. Später optional OJP (opentransportdata.swiss) für Echtzeit. Bis zur Antwort geplant mit: Skript.
- **Q-2** Format von `mcp_servers` in `config.yaml` bei Hermes v0.21.6. Geplant mit: `command`, `args`, `env` pro
  Server (wie im Ausgangsplan). T-4 prüft es mit `hermes mcp --help` bzw. der Hermes-Doku am Server.
- **Q-3** Wohin kommt der Skill? Empfehlung: Datei im Repo (`images/hermes-agent/skills/kalender/SKILL.md`), beim
  Setup ins Volume kopiert, wie die Claude-Skills. Bis zur Antwort geplant mit: so.
- **Q-4** Modell: reicht Claude Haiku 5.5 für Screenshots und den Bestätigungsablauf? Geplant mit: ja, AC-5/AC-6
  zeigen es; sonst Sonnet für diesen Skill.
