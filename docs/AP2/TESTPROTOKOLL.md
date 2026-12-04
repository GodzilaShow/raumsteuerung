# Testprotokoll – Material für Kapitel 6 (Qualitätssicherung) und Anhang

Stand: 01.12.2026. **Nur Tests, die wirklich gelaufen sind**, mit Beleg (Protokolldatei oder Commit).
Geplante Tests mit Hardware, die noch fehlt, stehen getrennt unten. Alles hier ist Rohmaterial: Auswahl,
Formulierung und Bewertung in der Doku macht Arsenij.

Belege:
- `C:\Raumsteuerung\teams-steuerung.log` auf dem Raum-PC (Protokoll der Teams-Steuerung seit 22.10.2026)
- Git-Historie im Repo (`git log`)
- `bash test/alle-tests.sh` (automatische Tests)

## 1. Automatische Tests (ohne Hardware)

| Nr. | Test | Werkzeug | Datum | Ergebnis |
|---|---|---|---|---|
| A1 | Companion-Konfiguration passt zur Tablet-Seite (40 Tablet-Buttons vorhanden und belegt, Variablen, kein Passwort im Paket) | `test/check-companion-config.py` | 01.12.2026 | **55 bestanden, 0 fehlgeschlagen** |
| A2 | Funktionstest der Tablet-Seite gegen nachgebautes Companion (Mock): Start, Szenen, Lautstärke, Ton aus, Mikrofone, Displays, Kamera, Hilfe, Verbindungsabbruch, Teams-Zustände, Pause, Ausschalten, Auto-Aus | `test/functional.js` (Playwright, Edge) | 04.12.2026 | **93 bestanden, 0 fehlgeschlagen** (vorher Tests an die neue Oberfläche angepasst) |
| A3 | Chaos-Test: Störungen (Verbindungsabbruch, hängendes Companion, langsame Antworten) + 500 zufällige Bedienschritte | `test/chaos.js` | 04.12.2026 | **19 bestanden, 0 fehlgeschlagen** |

## 2. Funktionstests am Raum-PC (echte Teams-App, echtes Companion)

| Nr. | Testfall | Erwartung | Datum, Uhrzeit | Ergebnis | Beleg |
|---|---|---|---|---|---|
| T1 | „Neues Teams-Meeting“ (r5_tcmd = neu) | Meeting startet, Raum ist drin, Kamera an | 01.12.2026 14:56 | **Fehler**: „Knopf ‚Jetzt besprechen‘ nicht gefunden“ (Teams-Update) | Log 14:56:47 |
| T1b | wie T1 nach Korrektur | wie T1 | 01.12.2026 15:01 | **OK** nach 9 s | Log 15:01:48–15:01:57, Commit 446380c |
| T2 | „Einladen“: Meeting-Link für den QR-Code holen | Link in `teams-info.json` | 01.12.2026 15:04 | **OK** (vorher Fehler, Knopf „Personen“ geändert) | Log 15:04:11–12 |
| T3 | „Präsentation zeigen“ (share_on) | Bildschirm wird in Teams geteilt | 01.12.2026 15:04 | **OK** | Log 15:04:38 |
| T4 | Präsentation beenden (share_off) | Teilen endet, Meeting läuft weiter | 01.12.2026 15:04 | **OK** | Log 15:04:56 |
| T5 | „Verlassen“ (leave) | Raum verlässt das Meeting, Kamera-Szene → Pausenbild | 01.12.2026 15:05 | **OK** | Log 15:05:10–17 |
| T6 | PC sperren (Win+L) | Steuerung erkennt die Sperre | 01.12.2026 12:33 / 14:24 | **OK** („Raum-PC gesperrt/entsperrt“) | Log 12:33:37, 14:24:06 |
| T6b | Tablet bei gesperrtem PC | Hinweis „Raum-PC ist gesperrt“, verschwindet nach Anmeldung | 01.12.2026 | OK im Test mit Mock; **am echten Tablet [[FEHLT: prüfen]]** | Commit b8b4bcf |
| T7 | Selbsttest von Hand (r5_tcmd = selbsttest) | Ablauf T1–T5 automatisch, Ergebnis „OK“ | 01.12.2026 15:35 | **OK** nach 40 s | Log 15:35:41–15:36:21 |
| T8 | Selbsttest bei Raum an (automatisch) | Test bricht ab, nichts bleibt offen | 01.12.2026 15:34 | **OK** (abgebrochen, Meeting verlassen) | Log 15:34:25 |
| T9 | Raumsteuerung.exe neu starten (installieren.ps1) während OBS läuft | OBS läuft weiter (Kamera fällt nicht aus) | 04.12.2026 14:11 | **OK**: OBS-PID 13248 vor und nach dem Neustart gleich (vorher endete OBS jedes Mal) | raumsteuerung.log 14:11:50, Commit d120984 |

## 3. Auswertung des Protokolls 22.10.–01.12.2026

Gezählt aus `teams-steuerung.log` (53 Starts der Teams-Steuerung im Zeitraum):

| Ereignis | Anzahl | Bemerkung |
|---|---|---|
| Meeting erfolgreich beigetreten/gestartet | 25 | |
| Beitritt fehlgeschlagen (kein Meetingfenster) | 6 | 22.10. (1), 23.10. (2), 05.11. (2), 01.12. (1) |
| Knopf „Jetzt besprechen“ nicht gefunden | 3 | 06.11., 09.11., 01.12. – Teams-Update, behoben am 01.12. |
| Präsentation geteilt / beendet | 20 / 19 | kein Fehler „Teilen-Menü geht nicht auf“ |
| Meeting verlassen | 18 | |
| OBS neu gestartet (Wächter) | 46 | davon 36 Mal Absturz-Abfrage automatisch weggeklickt |
| Companion kurz nicht erreichbar | 12 | meist beim Hochfahren des PCs |

Hinweise zur Deutung (für das Fazit):
- 25 von 31 Beitritten (ca. 81 %) gingen im ersten Versuch. Die Fehlschläge hängen mit Teams-Updates und dem
  Aufwachen aus dem Standby zusammen (siehe Kommentare in `teams-steuerung.ps1`, Commits vom 23.10.).
- Die Zahlen stammen aus der Test- und Einrichtungsphase, nicht aus dem Echtbetrieb.
- Der Fehler vom 06.11./09.11. zeigt, dass das Update schon früher kam – mit dem Selbsttest (seit 01.12.) wäre er
  sofort aufgefallen.

## 4. Noch offen (Hardware fehlt oder nicht getestet)

| Nr. | Testfall | Voraussetzung | Status |
|---|---|---|---|
| H1 | Displays ein/aus (ViewSonic per LAN) | Displays montiert | [[FEHLT]] |
| H2 | HDMI-Matrix: Quelle Raum-PC / Laptop / Kabellos | Matrix eingebaut | [[FEHLT]] |
| H3 | Redner-Kamera (PTZ) Presets | PTZ-Kamera | [[FEHLT]] |
| H4 | Tablet im Kiosk-Modus im AV-Netz 192.168.55.x | Netz-Umstellung (`docs/NETZPLAN.md`) | [[FEHLT]] |
| H5 | Nutzertest mit echten Mitarbeitern (Ablauf Kurzanleitung) | Raum fertig | [[FEHLT]] |
| H6 | Abnahme durch Auftraggeber (Abnahmeprotokoll mit Unterschrift) | alles oben | [[FEHLT]] |

## 5. Vorlage für eigene Tests (Hardware, Abnahme)

| Nr. | Testfall | Schritte | Erwartung | Datum | Ergebnis | Prüfer |
|---|---|---|---|---|---|---|
| | | | | | OK / Fehler | |
