# Kalender-Automation: Übersicht über alle Repos

Stand 2026-12-19. Quelle: „Automatisierung Kalender, Mail & Hermes – Plan“ (14.12.2026).
Diese Datei ist die Landkarte. Die Details für die Umsetzung stehen pro Repo in `specs/<slug>/`
(requirements, design, tasks, log). Gebaut wird mit `/spec-build` (günstiges Modell), erst nach Freigabe.

## Korrekturen zum Ausgangsplan

| Im Plan | Tatsächlich | Folge |
|---|---|---|
| Server bei Hetzner | Contabo Cloud VPS 6, `169.58.124.58`, Coolify | Nur Namen ändern |
| Etappe 1: Repos pushen, Pages aktivieren | Erledigt: alle drei Repos auf GitHub, Pages läuft, Workflow 2× täglich grün, Feed antwortet mit HTTP 200 | Offen bleiben nur `ASVZ_FACILITIES` (keine Variable gesetzt) und das Abo in Proton (von Hand) |
| Fahrplan: `swiss-rail-mcp` (kein Key, transport.opendata.ch) | `swiss-rail-mcp` ist ein Alias von `swisstrip-mcp`: proprietäre Lizenz, jede Abfrage geht an `mcp.swisstrip.app`. `swiss-transport-mcp` gibt es auf npm nicht | Eigenes kleines Skript `oev` direkt gegen transport.opendata.ch (hermes-calendar, Q-1) |
| CalDAV-MCP `@ni-c/caldav-mcp` | Passt: MIT, 0.2.2, `essential` = 7 Werkzeuge ohne Löschen. | Im Image gepinnt statt `npx` |

## Was wohin gehört

| Repo | Sichtbarkeit | Spec | Inhalt | Etappe |
|---|---|---|---|---|
| `infrastructure` | öffentlich | [`specs/hermes-calendar`](hermes-calendar/) | CalDAV-MCP (gepinnt) und eigenes ÖV-Skript `oev` im Hermes-Image, Skill `kalender`, `SOUL`-Vorlage, Ablauf mit Bestätigung | 3 |
| `ikmail-sort` | privat | `specs/ordner-schema` | Aufbewahrung `keep_days`, Befehl `expire`, Sieve-`expire` für Proton, Beispiel-Schema, erste Tests | sofort möglich |
| `ikmail-sort` | privat | `specs/mail-termine` | **Entwurf:** Termine aus Bestätigungsmails (ICS/JSON-LD zuerst, sonst LLM nach Wahl, Cloud erlaubt) → Kalender; Mac und Ubuntu | 4 |
| `asvz-kalender` | öffentlich | – (noch keine) | ASVZ per CalDAV in den Kalender: nur, wenn G-1 = ja | offen |
| `budgeting` | privat | – (eigener Plan) | `docs/implementation-plan.md` (M8) gilt; Punkte aus dem Plan (Revolut `Started Date`, TWINT, Sparquote) dort ergänzen, wenn M8 fertig ist | unabhängig |
| `llm-costs` | öffentlich | – | Wochenbericht per Telegram: erst nach Etappe 3, noch keine Spec | später |

**Nicht in Repos:** Proton-Einstellungen (Abos, Kalender, Feiertage, Geburtstage), iPhone-CalDAV-Account,
Papier-Jahresplaner, Rituale. Diese Schritte stehen als Checkliste unten.

## Reihenfolge und Abhängigkeiten

```mermaid
flowchart LR
    e1["Etappe 1<br/>ASVZ-Feed<br/><sub>fast fertig</sub>"]
    os["ikmail-sort<br/>ordner-schema"]
    her["infrastructure<br/>hermes-calendar"]
    mt["ikmail-sort<br/>mail-termine<br/><sub>Entwurf</sub>"]
    cal["CalDAV beim Anbieter"]
    e1 --> cal --> her
    cal --> mt
    os --> mt
```

`ordner-schema` hängt von nichts ab und kann sofort laufen. Bei `hermes-calendar` können T-1 (`oev`) und T-3
(Skill) schon vor dem Kalender beim Anbieter gebaut werden.

## Modellwahl für den Bau

| Spec | Günstig (Sonnet/Haiku) | Stark nötig |
|---|---|---|
| hermes-calendar | alles (`oev`, Dockerfile, Skill, Doku) | – |
| ordner-schema | alles | – |
| mail-termine | Parser, CLI | design.md schreiben (Prompt, Extraktions-Schema) |

Schritte mit „Ausführung Nicolas“ (Deployment, Coolify, Dashboard, Telegram-Test) kann kein Modell allein machen.

## Von Hand (kein Code)

- [ ] `ASVZ_FACILITIES` als Repo-Variable in `asvz-kalender` setzen (oder bewusst leer lassen)
- [ ] Proton: `https://hubernicolas.github.io/asvz-kalender/asvz.ics` über *Add calendar from URL* abonnieren
- [ ] Proton: Kalender gemäss Tabelle „ein Kalender pro Lebensbereich“ anlegen, Feiertage Schweiz hinzufügen
- [ ] Proton: Benachrichtigungen für Mail aus, feste Mail-Zeiten
- [ ] Kalender beim Anbieter einrichten, danach den CalDAV-Account auf dem iPhone
- [ ] Geburtstage: vCard-Export → ICS (kleines lokales Skript, eigene Spec bei Bedarf)

## Bewusst noch nicht geplant

Brainstorm-Teil des Ausgangsplans (Morgen-Briefing, Wohnungs-Pipeline mit changedetection.io, intervals.icu,
OpenERZ, Krankenkassen-Check, QR-Rechnungen, Monica, Lern-Coach). Grund: Etappen 2 und 3 sind die Basis
(Kalender beim Anbieter, Hermes mit Kalender). Danach je eine eigene Spec, vermutlich in einem neuen privaten Repo
`hermes-jobs` für Skripte plus Cron, damit `infrastructure` schlank bleibt.

## Entscheide

| Datum | Frage | Entscheid |
|---|---|---|
| 2026-12-19 | Ordnernamen im Beispiel von ikmail-sort (ordner-schema Q-1) | Englisch; private `rules.json` deutsch |
| 2026-12-19 | LLM für Proton-Mails (mail-termine Q-1) | Cloud erlaubt; backend-agnostisch, empfohlen OpenRouter mit ZDR; läuft auf Mac und Ubuntu |
| 2026-12-31 | Davis oder Kalender beim Anbieter | CalDAV beim Anbieter, sehr wahrscheinlich Infomaniak. Davis ist vom Server und aus dem Repo entfernt, samt Spec (nur noch in der Git-History) |
| 2026-12-31 | Davis als Idee | Davis (eigener CalDAV-Server) nicht im Betrieb. Idee, Stack und Spec vollständig in Commit `087a15f`; Rückfallebene, falls kein Anbieter mit CalDAV passt |

## Offene Fragen über alle Repos

- **G-1** Soll ASVZ überhaupt in den CalDAV-Kalender? Proton kann den Pages-Feed direkt abonnieren. Empfehlung: **nein vorerst**;
  CalDAV nur für Quellen ohne fertigen Link. Hermes liest den Pages-Feed bei Bedarf über HTTP. `caldav-sync` bleibt
  als optionale Spec liegen.
- **G-2** Die Specs in `infrastructure` liegen in einem öffentlichen Repo. Sie enthalten nur Technik (keine
  persönlichen Termine). Empfehlung: so lassen; Persönliches (Kalendernamen, Startbahnhof) kommt nur in
  `SOUL.md` im Hermes-Volume.
- **G-3** Lumo-API: kein Planwechsel, daher nicht Teil dieser Specs. Hermes bleibt auf OpenRouter; ikmail-sort
  ist backend-agnostisch (Cloud erlaubt, auch für Proton), ein Lumo-Backend wäre später nur ein `base_url`.
