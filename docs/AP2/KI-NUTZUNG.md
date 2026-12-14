# Verwendete KI-Werkzeuge – Entwurf für den Anhang

Stand: 01.12.2026. **Entwurf aus der Git-Historie** – Arsenij prüft, ergänzt die eigene Leistung und stimmt die
Form mit der IHK Osnabrück ab (Prüfungsabteilung IT, Niklas Frütel, 0541 353-446). Mehrere IHKs werten fehlende
Angaben zur KI-Nutzung als Täuschungsversuch (`docs/AP2/VORGABEN.md`). Lieber zu genau als zu knapp.

## Warum diese Datei wichtig ist

- Die Git-Historie ist der Beleg: **191 Commits, davon 187 mit „Co-Authored-By: Claude“** (12.10.–01.12.2026).
  Wer das Repo sieht, sieht das. Die Doku muss dazu passen.
- Bewertet wird die **eigene Leistung**: Planung, Entscheidungen, Aufbau, Tests, Abnahme – und dass Arsenij im
  Fachgespräch jede Stelle erklären kann (`docs/AP2/FACHGESPRAECH.md`).

## Werkzeuge

| Werkzeug | Anbieter | Wofür | Zeitraum |
|---|---|---|---|
| Claude Code (Desktop-App, Modelle Claude Opus) | Anthropic | Programmieren, Fehlersuche am Raum-PC, Tests, technische Doku im Repo | 12.10.–14.12.2026 |
| Claude (claude.ai, Projekt „sintzuf: сборка ПК и камеры“) | Anthropic | Kurzanleitung (PDF) gestalten, Recherche Hardware | [[FEHLT: Zeitraum]] |
| [[FEHLT: weitere? z. B. Übersetzer, Rechtschreibprüfung]] | | | |

## Was die KI gemacht hat (aus `git log`)

| Bereich | Dateien | Anteil KI | Beispiele (Commits) |
|---|---|---|---|
| Tablet-Oberfläche | `Raumsteuerung/raumsteuerung.html` | Code fast vollständig von der KI nach Vorgaben von Arsenij | Redesign 21.10., Nutzertest-Korrekturen 30.11., Sperr-Hinweis 01.12. |
| Teams-Steuerung | `Raumsteuerung/teams-steuerung.ps1` | Code von der KI; Fehlerbilder und Tests am Raum-PC gemeinsam | UI Automation 13.10., Teilen 20.10., Teams-Update-Korrektur 01.12. (446380c) |
| Programm im Infobereich | `tools/RaumsteuerungTray/*.cs` | Code von der KI | Raumsteuerung.exe 1.0–1.7 (22.–23.10.) |
| Companion-Konfiguration | `tools/companion_config.py`, `*-companion.py` | Generator von der KI; Geräte-Werte (IPs, Kanäle) von Arsenij | 12.10., 23.10. |
| Installation | `installieren.ps1`, `tools/Raum5_einrichten.ps1` | Code von der KI | 22.10., 30.11. |
| Desktop des Raumkontos | `tools/desktop-einrichten.ps1` | Code von der KI; am 14.12. hat die KI das Skript am Raum-PC ausgeführt, geprüft (Bildschirmfotos, Registry), Fehler behoben und eine Sicherheitsprüfung gemacht. Entscheidungen (Symbole gelöscht lassen, kein BitLocker, Rechte entfernen) von Arsenij | 7e94edc, af1ec29 (14.12.) |
| Tests | `test/*` | von der KI; automatische Tests am 14.12. entfernt, Geräte-Mocks bleiben | 12.10., 20.10., 01.12., 14.12. (8343286) |
| Technische Doku | `UEBERGABE.md`, `ANLEITUNG.txt`, `TECHNIK.md`, `SICHERHEIT.md`, `docs/*.md` | Text überwiegend von der KI, Inhalte/Entscheidungen aus der Arbeit mit Arsenij | laufend |
| Nutzertest-Simulation | Hilfe- und Starttexte | KI hat einen Nutzertest „55-jähriger Mitarbeiter“ durchgespielt, Arsenij hat entschieden, was geändert wird | 30.11. |

## Was Arsenij selbst gemacht hat – [[FEHLT: von Arsenij ausfüllen]]

Stichpunkte als Gedankenstütze (nur behalten, was stimmt):

- [ ] Anforderungen beim Auftraggeber aufgenommen (wer, wann, was wurde gewünscht?)
- [ ] Hardware ausgewählt / Angebote eingeholt (Datatech AN26-0893, AN26-0926)
- [ ] Geräte aufgebaut und verkabelt (RM-CR, RM-TT, VXL1-16P, Kamera, Raum-PC)
- [ ] Geräte konfiguriert: RM-CR-Weboberfläche, Dante Controller (feste IPs 15.10.), Teams-Raumkonto, OBS-Szenen
- [ ] Netzplan erstellt (`docs/NETZPLAN.md`) und mit der IT abgestimmt
- [ ] Entscheidungen getroffen: UI Automation statt Teams-API, Companion als Zentrale, Bildschirm teilen statt
      virtueller Kamera (20.10.), festes Raum-Meeting → neues Meeting pro Besprechung (Datenschutz)
- [ ] Tests am Raum-PC durchgeführt und Fehler gemeldet
- [ ] Nutzer eingewiesen, Kurzanleitung verteilt
- [ ] Doku und Präsentation selbst geschrieben

## Formulierungsvorschlag für die Doku (anpassen)

> Bei der Umsetzung habe ich den KI-Assistenten Claude (Anthropic) eingesetzt. Er hat nach meinen Vorgaben
> große Teile des Programmcodes und der technischen Betriebsdokumentation erstellt. Anforderungen, Auswahl der
> Hardware, Aufbau, Konfiguration der Geräte, Entscheidungen und Tests am Raum-PC habe ich selbst durchgeführt.
> Diese Projektdokumentation habe ich selbst geschrieben. Eine Übersicht steht in Anhang [[X]].

**Vorher klären:** Zählt KI-erstellter Code als Eigenleistung im Sinne des Antrags? Was steht im genehmigten
Antrag als Leistung? Das entscheidet, wie die Kapitel 5 (Umsetzung) und 8 (Fazit) gewichtet werden.
