# Raumsteuerung Sitzungszimmer 5 – Sicherheit und Netzwerk

Stand 13.10.2026, Netz-Teil an `docs/NETZPLAN.md` (26.10.) angepasst, Teams-Teil und Risiken 6/9/10 am 01.12.2026. Für IT und Projektleitung: wer mit wem spricht, über welche Ports, mit welchen Rechten,
welche Risiken bestehen und was vor dem Echtbetrieb zu tun ist.

## Kurzfassung

- Die Raumsteuerung selbst meldet sich **bei keinem Konto** an. Ein Microsoft-Konto hat nur Teams (Raumkonto).
- **Keine Komponente hat eine Anmeldung** (Tablet-Seite, Companion-API, RM-CR-RCP). Schutz entsteht
  ausschließlich über das Netzwerk → Raum-PC, Tablet und AV-Geräte gehören in ein **eigenes AV-Netz**.
- Im Repository liegen **keine Passwörter oder Tokens** (Test „kein Passwort im Paket“).
- Wichtigste Maßnahmen: Companion-Admin-Passwort setzen, AV-Netz trennen, Firewall auf das AV-Netz einschränken,
  Windows-Internetfreigabe (ICS) im Raum nicht verwenden.

## Komponenten und Verbindungen

```
Tablet ──HTTP 8080──► Webserver (server.ps1)            liefert nur die Seite aus
Tablet ──HTTP 8000──► Companion (HTTP-API)              Buttons drücken, Variablen lesen/setzen
                         │
                         ├─WebSocket 4455 (localhost, Passwort)──► OBS ──Virtual Camera──► Teams
                         ├─TCP 49280 (RCP, ohne Anmeldung)───────► Yamaha RM-CR (Lautstärke, Mute)
                         │
teams-steuerung.ps1 ──UI Automation (lokal, kein Netz)──► Teams-Fenster ──HTTP 8000──► Companion (Zustand)
Teams ──Internet──► Microsoft 365 (Raumkonto)
```

| Verbindung | Port | Schutz | Was ein Angreifer im selben Netz damit kann |
|---|---|---|---|
| Tablet → Webserver | TCP 8080 | keiner | nur die Seite abrufen (statische Dateien, kein Schreiben) |
| Tablet → Companion-API | TCP 8000 | keiner | jeden Companion-Button drücken, Custom Variables setzen |
| Browser → Companion-Weboberfläche | TCP 8000 | optional Admin-Passwort | **gesamte Konfiguration ändern**, Verbindungen, Import/Export |
| Companion → OBS | TCP 4455, nur 127.0.0.1 | WebSocket-Passwort | – (nicht von außen erreichbar) |
| Companion / Automatik → RM-CR | TCP 49280 | keiner (RCP hat kein Login) | alle Parameter des Prozessors (Pegel, Mute, …) |
| teams-steuerung → Teams | kein Netz | Windows-Benutzerrechte | – |
| Teams → Microsoft 365 | HTTPS | Raumkonto | normales Teams |

## Konten und Rechte

| Teil | Läuft als | Konto / Anmeldung |
|---|---|---|
| Teams | angemeldeter Windows-Benutzer | **Microsoft-Raumkonto** (einziges Cloud-Konto) |
| teams-steuerung.ps1 | angemeldeter Benutzer (Aufgabe „bei Anmeldung“, Gruppe Benutzer, eingeschränkt) | keins – drückt nur Buttons im offenen Teams-Fenster, kennt keine Passwörter/Tokens |
| server.ps1, teams-steuerung.ps1 | angemeldeter Benutzer (über Raumsteuerung.exe) | keins |
| Companion | angemeldeter Benutzer | keins; Weboberfläche ohne Passwort, bis eins gesetzt ist |
| OBS | angemeldeter Benutzer | keins; WebSocket-Passwort lokal in OBS |
| RM-CR | – | RCP ohne Login; Weboberfläche des Geräts mit eigenem Login |

Was teams-steuerung **kann** (Stand 01.12.2026): ein neues Meeting starten („Jetzt besprechen“), einem Link
beitreten, Mikro und Kamera des Raums umschalten, den Bildschirm teilen, Wartende zulassen, den Meeting-Link über
die Zwischenablage holen (für den QR-Code „Einladen“), Meeting verlassen. Dazu ein Selbsttest nach Teams-Updates.
Was es **nicht kann**: zuhören/zusehen, Chats lesen, andere Teilnehmer steuern, Anmeldedaten lesen.

## Risiken und Maßnahmen

| # | Risiko | Maßnahme | Status |
|---|---|---|---|
| 1 | Companion-Weboberfläche ohne Passwort über Netz erreichbar → Konfiguration manipulierbar | Companion → Settings → **Admin-Passwort** setzen (HTTP-API für Tablet/Automatik bleibt nutzbar – am 13.10. getestet: Weboberfläche „locked“, API und Teams-Steuerung laufen weiter) | Test-PC: gesetzt (Testpasswort). Raum-PC: eigenes, starkes Passwort |
| 2 | Tablet-Seite und Companion-API ohne Anmeldung → jeder im Netz kann den Raum bedienen | **Eigenes AV-Netz** 192.168.55.0/24 nur für Raum-PC (Karte 2), Tablet (am Kabel, kein WLAN-AP) und AV-Geräte – `docs/NETZPLAN.md` | offen (Hardware) |
| 3 | Firewall-Regeln 8080/8000 gelten für alle Adressen der Profile Privat/Domäne | Regeln auf das AV-Subnetz beschränken: `Set-NetFirewallRule -DisplayName 'Raumsteuerung Port *' -Profile Any -RemoteAddress 192.168.55.0/24`. Achtung: heute auch aus dem Landkreis-Netz (Profil Domain) erreichbar | offen |
| 4 | RM-CR per RCP ohne Login steuerbar | RM-CR nur im AV-Netz (Ether1, keine 3. Netzwerkkarte nötig – `docs/NETZPLAN.md`), nie im Verwaltungsnetz | offen (Hardware) |
| 5 | (erledigt 22.10.2026) Dienste liefen als SYSTEM – laufen jetzt als angemeldeter Benutzer über Raumsteuerung.exe | – | erledigt |
| 6 | teams-steuerung braucht einen angemeldeten, **entsperrten** Benutzer → automatische Anmeldung des Raumkontos | Raumkonto mit minimalen Rechten, keine Laufwerke/Freigaben. Ist der PC gesperrt, zeigt das Tablet „Raum-PC ist gesperrt“ und sperrt die Bedienung, bis jemand sich anmeldet (seit 01.12.2026). Automatische Sperre nach Leerlauf mit der IT abstimmen | teilweise |
| 7 | **Windows-Internetfreigabe (ICS)** auf dem Test-Laptop (Ethernet 192.168.137.1 = ICS-Standard): Laptop verteilt im RM-CR-Netz IP-Adressen (DHCP) und routet ins Internet. Bei Verbindung mit dem Verwaltungsnetz → fremder DHCP-Server | Im Raum **kein ICS**. RM-CR, RM-TT und Raum-PC mit festen Adressen bzw. DHCP-Reservierung im AV-Netz | prüfen |
| 8 | Dante/RM-Netz (RM-CR ↔ RM-TT) erzeugt Multicast- und PTP-Verkehr | Eigenes VLAN/Switch; bei Managed Switch IGMP-Snooping an, Energy Efficient Ethernet (EEE) aus | offen (Hardware) |
| 9 | Teams-Updates können Button-Kennungen ändern → Tablet-Leiste wirkungslos (kein Sicherheitsrisiko) | Automatischer Selbsttest nach jedem Teams-Update, Diagnose-Datei, Hinweis auf dem Tablet – `docs/WARTUNG-UND-RISIKEN.md` | erledigt (01.12.2026) |
| 10 | `teams-info.json` (Port 8080, ohne Anmeldung) enthält den Link des laufenden Meetings → wer im selben Netz ist, kann ihn lesen | Wie Risiko 2: eigenes AV-Netz. Die Datei wird beim Meeting-Ende geleert. Ob Externe im Wartebereich landen, regelt die Teams-Richtlinie des Landkreises (mit IT klären) | offen (Hardware) |
| 11 | Raumkonto hatte **Vollzugriff auf `C:\Users\Admin`** → jeder am Raum-PC konnte Dateien des Admins lesen und Skripte/Autostart des Admins verändern (Weg zu Administratorrechten) | Berechtigung entfernt (`icacls … /remove:g Sitzungszimmer5 /T`), Profil hat wieder Standardrechte (SYSTEM, Administratoren, Admin). Sicherung der alten Rechte: `C:\Users\Admin\acl-sicherung-vor-sz5-entfernen.txt` | erledigt (14.12.2026) |
| 12 | Claude-Desktop-App und Browser-Anmeldungen (claude.ai, persönliche Konten) liefen im **Raumkonto**; Claude Code führte Befehle mit Admin-Rechten aus → Raumnutzer hätten darüber Zugriff auf persönliche Daten und Admin-Rechte | Im Raumkonto von Claude und allen persönlichen Konten abmelden, App entfernen. Wartung nur noch im Admin-Konto | offen (von Hand) |
| 13 | Konto **Admin** ohne Pflicht-Passwort (`PasswordRequired = False`) → bei leerem Passwort kann jeder die UAC-Abfrage bestätigen | Starkes Passwort für Admin setzen | prüfen |
| 14 | Windows-Benachrichtigungen beim Bildschirm-Teilen für alle sichtbar | Im Raumkonto abgeschaltet (`desktop-einrichten.ps1`) | erledigt (14.12.2026) |
| 15 | Festplatte nicht verschlüsselt (BitLocker aus) → bei Diebstahl des PCs Daten lesbar | Bewusst nicht umgesetzt: auf dem Raum-PC sollen keine schützenswerten Daten liegen; Dokumente aus dem Admin-Profil werden entfernt | akzeptiert (14.12.2026) |

Stand am Raum-PC 14.12.2026 (geprüft): Raumkonto ist Standardbenutzer, UAC an (sicherer Desktop), Defender an und
aktuell, Remotedesktop aus, Gast und eingebauter Administrator deaktiviert, Windows-Updates aktuell. Firewall-Regeln
8080/8000: Profil „Alle“, nur von 192.168.137.0/24 (Risiko 3 teilweise – Zielnetz laut Netzplan 192.168.55.0/24).
WLAN-Profil „Öffentlich“. Automatische Anmeldung des Raumkontos war **nicht** aktiv (`AutoAdminLogon = 0`).

## Daten und Protokolle

- Keine personenbezogenen Daten. Protokolle unter `C:\Raumsteuerung\*.log` enthalten nur Zeitstempel,
  Befehle (z. B. „Befehl mute“), keine Namen, keine Audiodaten.
- Die Tablet-Seite speichert im Browser nur Bedienzustand (Szene, Lautstärke) und die Companion-Adresse.

## Checkliste vor dem Echtbetrieb

- [ ] AV-Netz/-VLAN eingerichtet; Raum-PC, Tablet, RM-CR, RM-TT, Matrix, Displays darin; kein Übergang ins Verwaltungsnetz außer Raum-PC → Internet (Teams)
- [ ] Feste IPs / DHCP-Reservierungen für Raum-PC und AV-Geräte; **kein ICS**
- [ ] Companion Admin-Passwort gesetzt, Companion „Run at login“
- [ ] Firewall-Regeln 8080/8000 auf das AV-Subnetz eingeschränkt
- [ ] OBS-WebSocket-Passwort gesetzt (nur localhost)
- [ ] Raumkonto: minimale Rechte, automatische Anmeldung, Teams-Autostart
- [x] Raumkonto ohne Zugriff auf das Admin-Profil (14.12.2026)
- [ ] Im Raumkonto keine persönlichen Anmeldungen (Claude, Browser), Claude-App entfernt
- [ ] Admin-Konto mit starkem Passwort
- [ ] `pruefen.cmd`: alles grün
- [ ] Test-Checkliste ANLEITUNG Abschnitt 6 und 9
