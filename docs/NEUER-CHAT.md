# Weitermachen in einem neuen Chat – Raumsteuerung Sitzungszimmer 5 (Stand 01.12.2026)

Alles unter der Linie in einen neuen Claude-Code-Chat mit dem Repo **GodzilaShow/raumsteuerung** einfügen.

---

Wir machen am Projekt **Raumsteuerung Sitzungszimmer 5** (Landkreis Emsland, KH II) weiter.
**Antworte mir auf Russisch, kurz.** Code, Kommentare, Commits auf Deutsch (Betreff ohne Umlaute).
Branch **`claude/modest-mayer-tbnbre`** – nur dort arbeiten, vorher immer `git pull`, nie force-push.
Lies bei Bedarf: `UEBERGABE.md` (ausführliche Chronik, Abschnitte „Stand …“ am Ende sind am aktuellsten),
`ANLEITUNG.txt` (Companion-Buttons), `docs/NETZPLAN.md`, `docs/MIKROFONE-UND-BEDIENUNG.md`, `SICHERHEIT.md`.
Bestätige kurz, was du verstanden hast, und warte dann auf meine Aufgabe.

## Was das ist
Hybrider Teams-Raum. **Tablet** (Galaxy Tab A9+, Kiosk-App) → Webseite `Raumsteuerung/raumsteuerung.html`
(Vanilla JS) → **Bitfocus Companion** HTTP-API :8000 auf dem Raum-PC → steuert **OBS** (Kamera-Ansichten, Virtuelle
Kamera für Teams), **Yamaha RM-CR** (Ton, RCP TCP 49280), später Matrix/Displays/PTZ. **Teams** wird per Windows
UI Automation gesteuert (`teams-steuerung.ps1`). **`Raumsteuerung.exe`** (Tray, C# .NET 4.8, nur **C# 5**) startet
Webserver + Teams-Steuerung, zeigt Status, Einstellungen, Pausenbild.

## Dateien
- `Raumsteuerung/raumsteuerung.html` – Tablet-Seite. Keine automatischen Tests mehr: nach Änderungen von Hand
  am Raum-PC mit dem echten Companion prüfen (ohne Raum-PC: Mock `test/mock-companion.js`).
- `Raumsteuerung/teams-steuerung.ps1` – Teams: neues Meeting („Jetzt besprechen“), Link öffnen (Just Social),
  Mikro/Kamera, Bildschirm teilen, Teams-Fenster auf den Teams-Bildschirm, Einladen-Dialog mit QR, Abmelde-Erkennung.
  Einstellungen in `mikro-automatik.json` (Name historisch). `.ps1` = UTF-8 mit BOM + CRLF beibehalten.
- `tools/RaumsteuerungTray/*.cs` → `Raumsteuerung/Raumsteuerung.exe` (Version 1.8, Status zeigt Teams-Selbsttest). Bauen: `build.sh` (Mono, Linux)
  oder `build.ps1` (Windows csc). Exe wird mit committet; Version in `Program.cs` erhöhen.
- `android-kiosk/` – Kiosk-App (Build per GitHub Actions), URL derzeit `http://192.168.137.1:8080`.
- `Raum5_Companion.companionconfig` + `tools/*-companion.py` (erzeugen Buttons/Variablen), `tools/raumkonto-einrichten.ps1`.
- `installieren.ps1` (Admin) kopiert nach `C:\Raumsteuerung`, Firewall, Autostart. `pruefen.ps1` = Anlagen-Check.

## Bedienung (Tablet) – aktueller Stand
- Start: „Raum starten“. Ohne Meeting: „Neues Teams-Meeting“ und „Mit Einladung beitreten“ (Just Social, Edge InPrivate).
- Im Meeting: große Knöpfe **Kamera · Präsentation zeigen** (Teams teilt einen echten Bildschirm), Verlassen klein oben.
- Kamera-Ansichten: Nur Redner / Diskussion + Kachel **Pause** (Teams-Pausenbild + Saal-Pausenbild `pause.png` +
  Mikrofone stumm; Beenden stellt alles wieder her).
- Zeile **Mikrofone | Lautsprecher**: Alle sprechen · Nur Redner · Alle stumm (`r5_mic_mode`, Buttons 1/4/1–3;
  Headset = `RM:ExtMic_Fader`, RM-TT = `RM:MicMute`) und „− 60 % + Ton aus“ (bei aus steht groß AUS).
- Teams-Fehler nur 10 s rot; „Teams ist abgemeldet“ → IT-Service 2020.
- PC gesperrt → Tablet „Raum-PC ist gesperrt“ (teams-info.json `locked`). Selbsttest nach Teams-Updates
  (`teams-selbsttest.txt`, von Hand `r5_tcmd = selbsttest`), Fehler → gelber IT-Hinweis auf der Startseite,
  `teams-diagnose.txt` mit allen Knopfnamen. Teams-Update 12/2026: „Jetzt besprechen“ heißt für UI Automation
  „Starten Sie sofort eine Teams-Besprechung.“, Personen/Teilen sind ExpandCollapse (`Invoke-Knopf`).
- AP2-Material: `docs/AP2/` (STAND, TESTPROTOKOLL, KI-NUTZUNG, FACHGESPRAECH). Doku schreibt Arsenij selbst.
- Kamera-Seite: Redner-Kamera (PTZ, 3 Presets, VISCA vorbereitet). Publikum-Kamera fest, keine Steuerung.
- Wünsche des Nutzers: wenige große Knöpfe mit kleinen Symbolen, keine Balken, nichts Überladenes.

## Hardware
Yamaha RM-CR + 4× RM-TT + 2× VXL1B-16P (Dante, PoE am Yamaha SWR2311P-10G), Sennheiser EW-D Headset (XLR → RM-CR
MIC IN 1; nur nach Teams, nicht in den Saal – sonst Rückkopplung), 2× ViewSonic CDE98G3-1C (LFD TCP 5000, ungetestet),
HDMI-Matrix TESmart HMA404-E23, EZCast, PTZ-Kamera (Modell offen), Saal-Kamera USB fest.
Netz heute: 192.168.137.0/24 (PC Ethernet statisch, RM-CR .185 / Dante .253, RM-TT .31 / Dante .17).
Geplant: `docs/NETZPLAN.md` (192.168.55.0/24, feste IPs, Zusatz-Switch TL-SG108E, Tablet per USB-C-LAN, kein AP).

## Am PC (Windows)
- Repo `C:\Raum5`, installiert `C:\Raumsteuerung`. Git nicht im PATH. Update (Admin-PowerShell):
  ```powershell
  cd C:\Raum5
  & "C:\Program Files\Git\cmd\git.exe" pull origin claude/modest-mayer-tbnbre
  powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Raum5\Raumsteuerung\installieren.ps1" -OhneWarten
  ```
- Claude lokal: `& "$env:USERPROFILE\.local\bin\claude.exe" --dangerously-skip-permissions`, Auftrag
  `docs/PROMPT-LOKAL-TEST.md` („teste, Raum ist frei“ = ohne Rückfragen).
- Raumkonto `Sitzungszimmer5` (Autologon, kein Abmelden). Admin: Strg+Alt+Entf → Benutzer wechseln.

## Sonstiges
- Raumplan-Artefakt (Geräte, Kabel, Längen, PTZ-Kegel drehbar): https://claude.ai/artifact/9YnAMbALNAxYghGx7v6xu3
- Sprechertisch: Steh-Sitz 220 × 80 cm, 3× 27″ am Dreifach-Arm (`docs/sprechertisch-3d.html`).

## Offen
1. „Neues Teams-Meeting“ mit echtem Teams testen.
2. Netz nach `docs/NETZPLAN.md` umstellen (inkl. Kiosk-URL, Firewall-Regeln nur AV-Subnetz). Mobile Hotspot
   belegt sonst 192.168.137.1 → Hotspot auf anderes Netz legen.
3. Restliche RM-TT (…8D:E5 + 2 neue) feste IPs .32–.34, im RM-CR registrieren; Headset-Empfänger AF OUT ~0 dB.
4. Hardware: PTZ höchstens 550 € → TONGVEO 20× NDI (~459 €) oder FoMaKo FMK20UH NDI (VISCA 5678 laut Handbuch) –
   `docs/Recherche-PTZ-Kamera-2026-12-08.docx`; Publikum-Kamera entfällt; kabellos zeigen (ClickShare/RoomCast/EZCast), ViewSonic-Befehle testen.
5. Start-Mikro-Modus in Raumsteuerung.exe-Einstellungen (heute Skript-Parameter).
