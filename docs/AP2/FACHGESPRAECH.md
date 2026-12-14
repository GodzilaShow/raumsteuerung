# Fachgespräch – wahrscheinliche Fragen mit Stichpunkten zum Üben

Stand: 01.12.2026. Stichpunkte, **keine Antworten zum Auswendiglernen**. Ziel: jede Frage in 1–2 Minuten in
eigenen Worten beantworten. Zu jeder Frage steht, wo die Details im Repo stehen. Tipp: mit jemandem üben, der
nachfragt („Warum?“, „Was wäre die Alternative?“, „Was passiert, wenn …?“).

## A. Architektur und Entscheidungen

**1. Erklären Sie den Aufbau der Raumsteuerung in einem Satz – und dann im Detail.**
- Tablet (Browser) → Companion (Zentrale, HTTP-API) → Geräte (OBS, Yamaha RM-CR, Displays, Matrix, Kamera).
- Teams wird separat über `teams-steuerung.ps1` (UI Automation) bedient, Zustand über Companion-Variablen `r5_*`.
- `Raumsteuerung.exe` startet und überwacht Webserver und Teams-Steuerung.
- → `TECHNIK.md` (Bild oben)

**2. Warum keine Teams-API / Microsoft Graph?**
- Graph kann die Teams-App auf einem PC nicht fernbedienen (Mikro, Kamera, Teilen); dafür gibt es Teams Rooms
  (Lizenz, zertifizierte Hardware). [[Vor der Prüfung in der Microsoft-Doku nachlesen und Quelle notieren]]
- Admin-Freigaben in Entra ID nötig, Datenschutz-/Freigabeprozess.
- UI Automation: lokal, keine Rechte, keine Cloud. Nachteil: hängt an der Oberfläche (Teams-Updates).
- → `TECHNIK.md` „Warum so gebaut“, `docs/WARTUNG-UND-RISIKEN.md`

**3. Warum nicht einfach Microsoft Teams Rooms kaufen? (Make-or-Buy)**
- [[FEHLT: Preise Teams Rooms-Lizenz + zertifiziertes System aus Angeboten]]
- Vorhandene Yamaha-Hardware weiter nutzen, keine zusätzliche Lizenz.
- Nachteil Eigenbau: Wartung (Teams-Updates) → Selbsttest als Gegenmaßnahme.

**4. Was ist Bitfocus Companion und warum als Zentrale?**
- Software für Bedienoberflächen (ursprünglich Stream Deck), viele Gerätemodule (OBS, Generic TCP, …).
- Tablet drückt nur Companion-Tasten → Logik an einer Stelle, Stream Deck geht zusätzlich.
- Konfiguration als Code erzeugt (`tools/companion_config.py`) → reproduzierbar, versioniert.

**5. Warum eine Webseite statt einer App auf dem Tablet?**
- Läuft in jedem Browser, keine Installation, Update = Datei tauschen.
- Kiosk-App (`android-kiosk/`) nur, damit das Tablet im Vollbild bleibt.

**6. Wie kommt das Kamerabild in Teams? Wie die Präsentation?**
- Kamera → OBS (Szenen „Nur Redner“, „Diskussion“, „Pausenbild“) → OBS Virtuelle Kamera → Teams-Kamera.
- Präsentation: Teams teilt einen echten Bildschirm („Präsentation zeigen“) – zwei Kanäle, Folien scharf.
- Laptop per HDMI / Kabellos (EZCast) geht nur auf die Displays im Raum, nicht in Teams (keine Capture-Karte).
- → Commits 20.10. „Teams in zwei Kanälen“

## B. Netzwerk

**7. Warum ein eigenes AV-Netz?**
- Companion-API und RM-CR (RCP, Port 49280) haben keine Anmeldung → Schutz nur über das Netz.
- Dante: Multicast und PTP (Uhr-Synchronisation) – stört im Verwaltungsnetz und wird von dort gestört.
- → `docs/NETZPLAN.md`, `SICHERHEIT.md` Risiko 2, 4, 8

**8. Warum feste IPs und kein DHCP?**
- Wenige Geräte, die sich nie ändern; Companion und Raumsteuerung.exe sprechen Geräte per IP an.
- Kein DHCP-Server = kein fremder DHCP im Verwaltungsnetz, falls jemand falsch steckt (Problem ICS im Test).

**9. Was ist Dante? Was ist IGMP-Snooping, warum Green Ethernet/EEE aus?**
- Audio über Ethernet (Audinate), Multicast + PTP.
- IGMP-Snooping: Multicast nur an Ports, die ihn wollen (sonst Flut auf 100-Mbit-Ports der Displays).
- EEE / Green Ethernet: Energiesparmodus verzögert Pakete → PTP/Audio-Aussetzer.

**10. Rechnen Sie das PoE-Budget vor.**
- Switch Yamaha SWR2311P-10G: 240 W gesamt, 30 W pro Port, PoE+ auf 1–8.
- Nach Klasse ≤ 181,6 W < 192 W (240 W − 20 % Reserve), real ca. 60 W.
- RM-CR ≤ 15 W, RM-TT je ≤ 4,5 W (802.3af), VXL je ≤ 15 W, PTZ ≤ 25,5 W (PoE+).
- Kein Port frei → Tablet/Displays am Zusatz-Switch ohne PoE.
- → `docs/NETZPLAN.md` „Portbelegung“

**11. Warum hat der Raum-PC zwei Netzwerkkarten? Routet er?**
- Karte 1 Landkreis (Internet für Teams), Karte 2 AV-Netz. Kein Routing, kein ICS.

**12. Was war das Problem mit der Windows-Internetfreigabe (ICS)?**
- ICS macht den PC zum DHCP-Server und Router (192.168.137.1). Im Test praktisch, im Haus gefährlich
  (fremder DHCP). Dante-Geräte bekamen DHCP-Adressen → feste Adressen gesetzt (15.10.).

## C. Sicherheit und Datenschutz

**13. Kann jemand im Netz den Raum fernsteuern?**
- Ja, heute im Testnetz (keine Anmeldung). Deshalb: AV-Netz, Firewall nur AV-Subnetz, Companion-Admin-Passwort.
- Offene Punkte ehrlich benennen → `SICHERHEIT.md` Risiken 2, 3, 10.

**14. Welche personenbezogenen Daten fallen an?**
- Keine Ton-/Bildaufzeichnung. Protokolle nur Zeit + Befehl.
- Pro Besprechung ein neues Meeting statt festem Raum-Meeting → Chats verschiedener Gruppen nicht gemischt.
- Meeting-Link liegt während des Meetings in `teams-info.json` (nur im AV-Netz lesbar), danach gelöscht.

**15. Warum läuft die Steuerung als normaler Benutzer und nicht als SYSTEM?**
- UI Automation braucht die Sitzung, in der Teams läuft. Weniger Rechte = weniger Risiko (bis 22.10. lief es
  noch als SYSTEM, umgestellt). → `SICHERHEIT.md` Risiko 5

**16. Was passiert, wenn der PC gesperrt ist?**
- UI Automation kann Teams nicht bedienen. Steuerung erkennt das (LogonUI in der eigenen Sitzung), Tablet zeigt
  „Raum-PC ist gesperrt“ und sperrt die Bedienung bis zur Anmeldung.

## D. Betrieb, Qualität, Wirtschaftlichkeit

**17. Wie haben Sie getestet?**
- Automatisch (bis 13.12.2026): Konfigurationsprüfung (55 Prüfungen), Funktionstest + Chaos-Test der Seite gegen
  Mocks. Am 14.12. entfernt; seitdem nur von Hand mit dem echten Companion. Begründung: werden nicht mehr benötigt.
- Am Raum-PC: Testfälle T1–T8 mit Protokoll, Auswertung 22.10.–01.12. (25 von 31 Beitritten im 1. Versuch);
  Prüfung von Hand M1–M6 am 14.12.
- Nutzertest (Texte für ältere Nutzer verständlicher).
- → `docs/AP2/TESTPROTOKOLL.md`

**18. Was machen Sie, wenn Microsoft Teams sich ändert?**
- Beispiel 01.12.2026: drei Änderungen auf einmal (Knopfname, neues Fenster, Klappmenüs).
- Selbsttest nach jedem Update, Diagnose-Datei, Ersatzweg auf dem Tablet.
- → `docs/WARTUNG-UND-RISIKEN.md`

**19. Was passiert, wenn OBS abstürzt / Companion nicht läuft / das Netz weg ist?**
- OBS: Wächter startet neu, klickt die Absturz-Abfrage weg (46 Neustarts im Protokoll).
- Companion weg: Tablet zeigt „Keine Verbindung zum Raum-PC … IT-Service 2020“.
- → `teams-steuerung.ps1` `Ensure-Obs`, `raumsteuerung.html` `MSG_NOCONN`

**20. Hat sich das Projekt gelohnt? (Wirtschaftlichkeit)**
- [[FEHLT: Kosten Hardware aus Angeboten AN26-0893 / AN26-0926, Personalkosten Stundensatz × Stunden]]
- [[FEHLT: Nutzen – z. B. weniger IT-Einsätze pro Besprechung (Ticketzahlen), Zeit pro Meeting-Start]]
- Vergleich mit Teams Rooms (Frage 3).

**21. Was würden Sie heute anders machen?**
- Ideen: früher mit der IT das AV-Netz klären; Selbsttest von Anfang an; früher Nutzertest mit echten Personen.

**22. Wie geht es weiter? (Ausblick)**
- Restliche Hardware (Displays, Matrix, PTZ), Netz-Umstellung auf 192.168.55.0/24, Abnahme, weitere Säle.

## E. Fragen zum Code (jede Stelle muss erklärbar sein)

**23. Zeigen Sie, wie „Neues Teams-Meeting“ technisch abläuft.**
- Tablet setzt Companion-Variable `r5_tcmd = neu` → `teams-steuerung.ps1` liest sie alle 250 ms →
  `Join-Teams -Neu` → `Start-MeetNow` (Kalender → „Jetzt besprechen“) → Beitrittsfenster: Kamera an,
  „Jetzt teilnehmen“ → wartet auf den Auflegen-Knopf → meldet `r5_t_in = 1`.

**24. Was ist UI Automation? Was ist ein „Pattern“?**
- Windows-Schnittstelle für Bedienungshilfen (Screenreader). Jedes Element hat Name, Kennung (AutomationId),
  Typ und „Patterns“ = was man damit tun kann: Invoke (drücken), Toggle (umschalten), ExpandCollapse (aufklappen).
- Teams-Update 12/2026: „Teilen“ und „Personen“ wechselten von Invoke zu ExpandCollapse → `Invoke-Knopf`.

**25. Warum fragt das Tablet Companion ab (Polling) statt Push?**
- Einfach, robust (Webseite ohne Bibliotheken), die genutzte Companion-HTTP-API liefert nur auf Anfrage. Zeitlimits und
  „verlorene Antworten ändern den Zustand nicht“ (Chaos-Test).

## Übungsplan

- [ ] Jede Frage einmal laut beantworten, Zeit messen (max. 2 min).
- [ ] Fragen 2, 7, 10, 18, 23 und 24 besonders sicher können – die kommen fast sicher.
- [ ] `[[FEHLT: …]]`-Stellen mit echten Zahlen füllen (Angebote, Stunden, Ticketzahlen).
- [ ] Code-Stellen zu 23/24 einmal selbst im Editor öffnen und durchgehen.
