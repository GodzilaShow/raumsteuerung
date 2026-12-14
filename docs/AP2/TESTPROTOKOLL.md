# Testprotokoll – Material für Kapitel 6 (Qualitätssicherung) und Anhang

Stand: 14.12.2026. **Nur Tests, die wirklich gelaufen sind**, mit Beleg (Protokolldatei oder Commit).
Geplante Tests mit Hardware, die noch fehlt, stehen getrennt unten. Alles hier ist Rohmaterial: Auswahl,
Formulierung und Bewertung in der Doku macht Arsenij.

Belege:
- `C:\Raumsteuerung\teams-steuerung.log` auf dem Raum-PC (Protokoll der Teams-Steuerung seit 22.10.2026)
- Git-Historie im Repo (`git log`)
- Automatische Tests bis 13.12.2026: Skripte im Repo bis Commit `80f4850` (`test/alle-tests.sh`), seit Commit
  `8343286` (14.12.2026) entfernt

## 1. Automatische Tests (ohne Hardware) – bis 13.12.2026

Die Skripte wurden am 14.12.2026 aus dem Repo entfernt (Commit `8343286`); seitdem wird nur noch von Hand am
Raum-PC mit dem echten Companion geprüft (Abschnitt 2). Die Ergebnisse unten sind die letzten Läufe vor dem
Entfernen. Die Skripte lassen sich mit `git checkout 80f4850 -- test/` wiederherstellen.
Begründung für das Entfernen: Die automatischen Tests werden nicht mehr benötigt (Entscheidung vom 14.12.2026).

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

### Desktop des Raumkontos (`tools/desktop-einrichten.ps1`), 14.12.2026

Ablauf: `git pull`, `installieren.ps1 -OhneWarten` (Hintergrundbild fehlte in `C:\Raumsteuerung`), dann
`desktop-einrichten.ps1` als Sitzungszimmer5. Prüfung per Bildschirmfoto (lokal unter `backup\screens\`, nicht im Repo)
und Registry des Raumkontos.

| Nr. | Testfall | Erwartung | Ergebnis | Beleg |
|---|---|---|---|---|
| D1 | Skript als Admin gestartet, Raumkonto an der Konsole angemeldet | nur das Raumkonto wird eingerichtet | **Fehler**: Skript richtete das Admin-Profil ein (Registry HKCU, Desktop-Dateien in Sicherung verschoben) und beendete per `Stop-Process` auch den Explorer des Raumkontos. Admin-Profil mit `-Zurueck` wiederhergestellt | Commit 7e94edc |
| D1b | wie D1 nach Korrektur | Abbruch mit Hinweis, nichts geändert | **OK**: Exit 2, Explorer des Raumkontos unverändert | Commit 7e94edc |
| D2 | `-Zurueck` | alter Zustand wieder da | **Fehler**: Abbruch bei `TaskbarDa` (Windows-Treiber UCPD sperrt den Wert); nach Korrektur **OK** (11 Dateien zurück, Hintergrund, Suche) | Commit 7e94edc |
| D3 | Hintergrund | Bild „Sitzungszimmer 5“ | **OK**. Text auf dem Bild: „Displays, Kameras, Ton und Teams werden am Tablet bedient.“ | |
| D4 | Verknüpfungen | nur Teams, Meeting-Link (Just Social), USB-Stick und Dateien | **OK**; Symbole korrigiert (Teams zeigte Ordnersymbol, USB-Stick ein Zahnrad) | Commit af1ec29 |
| D5 | Verknüpfung „USB-Stick und Dateien“ öffnen/schließen | „Dieser PC“ | **OK** | |
| D6 | Verknüpfung „Meeting-Link (Just Social)“ | Edge InPrivate, Anmeldeseite Just Social | **OK** | |
| D7 | Verknüpfung „Microsoft Teams“ | Teams öffnet, Raumkonto angemeldet | **Fehler**: Teams öffnet, zeigt aber „Anmelden“ – Raumkonto in Teams nicht angemeldet (passt zum fehlgeschlagenen Teams-Selbsttest) | von Hand anmelden |
| D8 | Taskleiste ohne Suche, Aktive Anwendungen, Chat, Copilot | ausgeblendet | **OK** | |
| D9 | Taskleiste ohne Widgets | ausgeblendet | **Fehler**: `TaskbarDa` per Skript nicht setzbar (UCPD) → von Hand: Einstellungen → Personalisierung → Taskleiste | |
| D10 | Papierkorb ausgeblendet | nicht sichtbar | **Fehler**: Registry-Wert gesetzt, Symbol bleibt sichtbar → von Hand: Designs → Desktopsymboleinstellungen | |
| D11 | Windows-Benachrichtigungen aus | `ToastEnabled = 0` | **OK** | |
| D12 | Fremde Symbole aus `C:\Users\Public\Desktop` | keine | Companion, Edge, OBS, RM Device Finder wurden am 14.12. vom Admin-Konto gelöscht (Entscheidung: bleiben gelöscht); Google Chrome bleibt | |

### Prüfung von Hand mit dem echten Companion, 14.12.2026

Stand des Codes: Commit `80f4850`. Tablet-Seite im Browser am Raum-PC (`http://localhost:8080/raumsteuerung.html`,
von `C:\Raumsteuerung\server.ps1`), Companion auf Port 8000. Kontrolle über die Companion-Variablen (`/api/custom-variable/…`).

| Nr. | Testfall | Erwartung | Uhrzeit | Ergebnis | Beleg |
|---|---|---|---|---|---|
| M1 | „Raum starten“ | Steuerseite mit großem Knopf „Neues Teams-Meeting“ | ca. 11:25 | **OK** | Bildschirmfoto |
| M2 | Lautsprecher „Lauter“ | Anzeige 30 % → 40 %, `r5_vol_db` −2600 → −2100 | ca. 11:26 | **OK** | Companion-Variable |
| M3 | Lautsprecher „Leiser“ | Anzeige 40 % → 30 %, `r5_vol_db` −2100 → −2600 | ca. 11:26 | **OK** | Companion-Variable |
| M4 | „Ton aus“ / „Ton an“ | Anzeige „AUS“, `r5_spk_mute` = 1, Pegel bleibt; danach wieder 0 | ca. 11:26 | **OK** | Companion-Variable |
| M5 | „Neues Teams-Meeting“ | Meeting startet, Tablet zeigt Meeting-Knöpfe | 11:26 | **Fehler**: „Jetzt besprechen“ gedrückt, Teams blieb im Dialog „Besprechung beginnen“; Teams war **nicht angemeldet** (Hinweis „Sie müssen sich erneut anmelden“). Tablet blieb bei „Teams-Meeting startet …“ | Log 11:26:09–11:26:10, Bildschirmfoto |
| M6 | Im Meeting: Mikro, Kamera, Präsentation, „Verlassen“ | Knöpfe wirken | – | **nicht geprüft** (wegen M5) – [[FEHLT: nach Anmeldung in Teams wiederholen]] | |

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
