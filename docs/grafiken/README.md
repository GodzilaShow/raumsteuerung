# Grafiken für Doku und Präsentation (Stand 08.12.2026)

| Datei | Inhalt | passt zu |
|---|---|---|
| `systemuebersicht.svg/.png` | Wer spricht mit wem: Tablet, Companion, Webserver, Teams-Steuerung, OBS, Teams, Geräte, Ports | Kapitel 4/5, Folie „Lösung“ |
| `netzplan.svg/.png` | Geplantes AV-Netz 192.168.55.0/24: Switch-Ports, IPs, PoE, Einstellungen für Dante | Kapitel 4, Anhang, Folie „Netz“ |

SVG = verlustfrei (Word: Einfügen → Bilder; PowerPoint ebenso). PNG neu erzeugen mit Edge:
`msedge --headless=new --window-size=1800,1000 --screenshot=netzplan.png file:///C:/Raum5/docs/grafiken/netzplan.svg`

Inhalte stammen aus `TECHNIK.md`, `SICHERHEIT.md`, `docs/NETZPLAN.md` und der Companion-Konfiguration. Ändert sich
etwas (z. B. Netz-Umstellung umgesetzt, PTZ-Modell gewählt), hier mit anpassen.
