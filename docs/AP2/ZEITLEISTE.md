# Zeitleiste aus der Git-Historie – Material für Kapitel 2 (Planung) und 8 (Fazit, Soll-Ist)

Stand: 01.12.2026. Aus `git log` erzeugt. **Achtung:** Commit-Zeiten sind keine Arbeitszeiten. Sie zeigen nur,
an welchen Tagen woran gearbeitet wurde. Die echten Ist-Stunden (nur Arsenijs Projektarbeit, höchstens 40 h laut
IHK) trägt Arsenij selbst ein. Arbeit ohne Commit (Aufbau, Verkabelung, Gespräche, Geräte-Webseiten) fehlt hier.

| Datum | Commits | erster–letzter | Schwerpunkt | Phase (Vorschlag) | Ist-Stunden Arsenij |
|---|---|---|---|---|---|
| 12.10.2026 | 11 | 09:29–16:08 | Ausgangsstand übernommen, Tablet-Seite robuster, Companion-Konfiguration, Tests | Umsetzung | [[FEHLT]] |
| 13.10.2026 | 11 | 08:11–14:05 | Teams-Steuerung per UI Automation (statt API), Teams-Leiste am Tablet, SICHERHEIT.md | Entwurf/Umsetzung | [[FEHLT]] |
| 15.10.2026 | 3 | 10:11–17:01 | feste Dante-Adressen (RM-TT, VXL1-16P), Teams-Autostart | Umsetzung (Hardware) | [[FEHLT]] |
| 16.10.2026 | 16 | 08:04–12:03 | ehrliche Live-Anzeige, Ton aus, OBS-Wächter, Auto-Aus abends, TECHNIK.md | Umsetzung | [[FEHLT]] |
| 20.10.2026 | 19 | 08:46–15:12 | Präsentation per Bildschirm teilen (zwei Kanäle), Chaos-Test | Umsetzung, Test | [[FEHLT]] |
| 21.10.2026 | 8 | 06:58–14:06 | Redesign Steuerung (drei große Teams-Knöpfe) | Umsetzung | [[FEHLT]] |
| 22.10.2026 | 30 | 06:45–14:37 | Raumsteuerung.exe (Infobereich statt Aufgabenplanung), Einrichtungsskript | Umsetzung | [[FEHLT]] |
| 23.10.2026 | 17 | 06:04–10:44 | lokaler Test am Raum-PC, Displays/Matrix/PTZ in Companion vorbereitet | Test, Umsetzung | [[FEHLT]] |
| 26.10.2026 | 26 | 10:29–16:02 | Android-Kiosk-App, Netzplan, 3D-Modell Sprechertisch | Entwurf | [[FEHLT]] |
| 27.10.2026 | 13 | 07:56–16:35 | 3D-Raummodell, AP2-Vorgaben, Saal-Mikrofone am Tablet | Entwurf, Doku | [[FEHLT]] |
| 30.10.2026 | 3 | 13:32–13:49 | Lautstärke beide Kanäle, feste IPs RM-CR/RM-TT, Rückkopplung | Umsetzung (Hardware) | [[FEHLT]] |
| 05.11.2026 | 9 | 12:42–13:57 | Neues Meeting statt fester Raum-Besprechung, Einladen mit QR-Code, Pause, Raumkonto | Umsetzung | [[FEHLT]] |
| 06.11.2026 | 11 | 07:53–08:43 | Just Social, Teams abgemeldet erkennen | Umsetzung | [[FEHLT]] |
| 09.11.2026 | 1 | 06:46 | Headset bei „Alle stumm“ | Umsetzung | [[FEHLT]] |
| 30.11.2026 | 8 | 09:19–14:00 | Nutzertest-Korrekturen, OBS-Update-Fenster, Aufräumen | Test, Einführung | [[FEHLT]] |
| 01.12.2026 | 8+ | ab 12:28 | Teams-Update repariert, Selbsttest, Sperr-Hinweis, Testprotokoll, Screenshots | Test, Wartung, Doku | [[FEHLT]] |

Summe: 16 Tage mit Commits zwischen 12.10. und 01.12.2026, 194 Commits (Stand 01.12.2026, 16 Uhr).

## Für die Doku

- **Soll** (aus dem Projektantrag) neben **Ist** stellen. Liegt das Ist über 40 h, erklären, welcher Teil zum
  Projekt gehört und welcher außerhalb (z. B. 3D-Raummodell, Kiosk-App, spätere Wartung).
- Größere Planänderungen mit Datum (gut für „Probleme und Lösungen“ im Fazit):
  - 13.10.: Teams-API nicht nutzbar → UI Automation (27.10. bestätigt: auch mit Landkreis-Konto keine API)
  - 20.10.: Präsentation als echter geteilter Bildschirm statt nur über die virtuelle Kamera (Schärfe)
  - 22.10.: Aufgabenplanung → ein Programm im Infobereich (Raumsteuerung.exe)
  - 22.10.: Publikum-Kamera fest statt Mikrofon-Automatik
  - 05.11.: neues Meeting pro Besprechung statt festem Raum-Meeting (Datenschutz)
  - 01.12.: Teams-Update → Selbsttest als dauerhafte Maßnahme
  - 14.12.: automatische Tests entfernt → Prüfung nur noch von Hand am Raum-PC mit dem echten Companion
