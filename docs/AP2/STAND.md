# AP2 – Stand der Projektdokumentation

Stand: 01.12.2026.

## Zuerst (blockiert alles andere)

1. **Projektantrag aus PAO** (Text und Zeitplan) ins Repo legen: `docs/AP2/Projektantrag.pdf` oder als Text.
   Ohne ihn ist unklar, welcher Teil des Repos die 40-Stunden-Projektleistung ist.
2. **KI-Nutzung mit der IHK klären** (Niklas Frütel, 0541 353-446): 187 von 191 Commits sind mit Claude
   entstanden. Frage: Wie offenlegen, was zählt als Eigenleistung? → `docs/AP2/KI-NUTZUNG.md`

## Kapitel

| Kapitel | Stand | Material im Repo | Offen |
|---|---|---|---|
| 0 Deckblatt, Verzeichnisse | fehlt | – | Prüfungsnummer, Ausbilder |
| 1 Einleitung | Gliederung + Stichpunkte | `UEBERGABE.md` (Ausgangslage) | genehmigter Antrag (Titel, Ziel, Abgrenzung) |
| 2 Projektplanung | fehlt | `docs/AP2/ZEITLEISTE.md` (16 Arbeitstage, Planänderungen mit Datum) | Stunden-Soll aus dem Antrag |
| 3 Analyse | fehlt | `docs/AP2/FACHGESPRAECH.md` Fragen 3, 20 | Ticketzahlen, Personalkostensatz, Angebote AN26-0893/0926 |
| 4 Entwurf / Entscheidungen | Material | `docs/NETZPLAN.md`, `SICHERHEIT.md`, `TECHNIK.md` „Warum so gebaut“, `docs/AP2/NUTZWERTANALYSE-PTZ.md` (Vorlage mit Fakten) | Gewichte/Punkte der Nutzwertanalyse |
| 5 Umsetzung | Material | `TECHNIK.md`, `docs/KONTEXT-Raum-PC.md` | Auswahl der wichtigsten Schritte |
| 6 Qualitätssicherung | **Material fertig** | `docs/AP2/TESTPROTOKOLL.md` (T1–T8, Auswertung 22.10.–01.12.) | Hardware-Tests H1–H6 |
| 7 Einführung / Übergabe | Material | `ANLEITUNG.txt`, Kurzanleitung (PDF), `docs/WARTUNG-UND-RISIKEN.md` | Einweisung durchführen |
| 8 Fazit | fehlt | `docs/AP2/TESTPROTOKOLL.md` Abschnitt 3, `docs/AP2/ZEITLEISTE.md` (Planänderungen) | Ist-Stunden |
| Anhang | Material | Netzplan, Testprotokoll, KI-Tabelle, `docs/screenshots/` (9 Tablet-Screenshots), `docs/grafiken/` (Systemübersicht, Netzplan als SVG/PNG) | Auswahl |

## Vorbereitung Fachgespräch

`docs/AP2/FACHGESPRAECH.md`: 25 Fragen mit Stichpunkten und Fundstellen, Übungsplan.

## Technischer Stand (01.12.2026)

- Teams-Steuerung nach Teams-Update repariert, Selbsttest nach Updates, Sperr-Hinweis am Tablet.
- Tests (04.12.2026): Companion-Konfiguration 55/55, Tablet-Seite 93/93, Chaos 19/19 (Playwright mit Edge).
  Automatische Tests am 14.12.2026 entfernt (Commit `8343286`); Prüfung von Hand am 14.12.: Raum starten und Ton OK,
  Teams-Meeting nicht geprüft (Teams nicht angemeldet), siehe `TESTPROTOKOLL.md` M1–M6.
- Offen (Hardware): Displays, Matrix, PTZ, AV-Netz 192.168.55.0/24, Kiosk am echten Tablet.

Dokument (Gerüst mit Leitfragen): https://claude.ai/artifact/8xyc9nko2rwYG1Jpyn27Z6
