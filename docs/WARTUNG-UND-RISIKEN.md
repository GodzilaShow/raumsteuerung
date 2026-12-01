# Wartung und Risiken – Raumsteuerung Sitzungszimmer 5

Stand: 01.12.2026

Die Raumsteuerung bedient Microsoft Teams über die Windows-Bedienungshilfe (UI Automation): Das Skript
`teams-steuerung.ps1` sucht Knöpfe wie „Jetzt besprechen“, „Teilen“ oder „Verlassen“ und drückt sie – so wie
ein Mensch. Das ist ohne Teams-Lizenz für Raumsysteme möglich, macht die Anlage aber abhängig davon, wie
Microsoft die Teams-Oberfläche benennt.

## Risiken

| Risiko | Wahrscheinlichkeit | Auswirkung | Maßnahme |
|---|---|---|---|
| **Teams-Update ändert Knopfnamen oder -art** | hoch (mehrmals im Jahr, automatisch) | „Neues Teams-Meeting“, „Einladen“ oder „Präsentation zeigen“ gehen nicht | Suche nach mehreren Namen und Kennungen, automatischer Selbsttest nach jedem Update, Diagnose-Datei, Ersatzweg auf dem Tablet (siehe unten) |
| Raum-PC gesperrt (Sperrbildschirm) | mittel | Teams lässt sich nicht bedienen | Tablet zeigt „Raum-PC ist gesperrt“ und geht nach der Anmeldung von selbst weiter |
| OBS-Update-Fenster / Absturz-Abfrage | mittel | Virtuelle Kamera fehlt, Fenster verdeckt die Bedienung | `installieren.ps1` schaltet die OBS-Update-Prüfung ab; Wächter startet OBS neu und klickt die Abfrage weg |
| Teams abgemeldet (Kennwort, Lizenz) | niedrig | Kein Meeting möglich | Tablet zeigt „Teams ist abgemeldet – IT-Service 2020“ |
| Companion / Netzwerk nicht erreichbar | niedrig | Tablet ohne Funktion | Tablet zeigt „Keine Verbindung zum Raum-PC“ mit IT-Nummer |

## Maßnahmen gegen Teams-Updates

1. **Robuste Suche.** Knöpfe werden über ihre feste Kennung (z. B. `hangup-button`, `share-button`) und über
   mehrere Namen (deutsch/englisch, alt/neu) gesucht. Klappmenü-Knöpfe und normale Knöpfe werden beide
   unterstützt (`Invoke-Knopf`).
2. **Diagnose-Datei.** Findet ein Schritt seinen Knopf nicht, schreibt das Skript alle Bedienelemente der
   Teams-Fenster (Name, Kennung, Bedienart) und die Teams-Version nach
   `C:\Raumsteuerung\teams-diagnose.txt`. Die Ursache ist so ohne Nachstellen sichtbar.
3. **Teams-Version im Protokoll.** Jeder Start von `teams-steuerung.ps1` schreibt die Teams-Version ins
   Protokoll. Wechselt sie kurz vor einem Fehler, war es ein Update.
4. **Selbsttest nach jedem Teams-Update.** Ändert sich die Teams-Version, prüft die Steuerung selbst den
   ganzen Ablauf: Neues Meeting → Meeting-Link für „Einladen“ → Präsentation zeigen/beenden → Verlassen
   (ca. 40 s). Nur wenn der Raum seit 15 Minuten aus ist, der PC nicht gesperrt ist und kein Meeting läuft;
   schaltet jemand den Raum ein, bricht der Test ab und wird später wiederholt.
   - **Alles in Ordnung:** nur ein Eintrag im Protokoll – niemand muss etwas prüfen.
   - **Fehler:** Das Tablet zeigt auf der Startseite einen gelben Hinweis für die IT (mit dem gescheiterten
     Schritt), `teams-diagnose.txt` enthält die neuen Knopfnamen. Nach 24 h und nach jedem Neustart der
     Steuerung (z. B. nach dem Einspielen der Korrektur) wird erneut getestet; ist er grün, verschwindet der
     Hinweis von selbst.
   - **Von Hand starten:** Companion-Variable `r5_tcmd` auf `selbsttest` setzen.
   - Ergebnis: `C:\Raumsteuerung\teams-selbsttest.txt` (Version | ok/fehler | Zeit | Schritt).
5. **Ersatzweg für die Nutzer.** Schlägt der Start fehl, zeigt das Tablet: „Erneut oben tippen – oder am
   Rednerplatz in Teams „Jetzt besprechen“ klicken, das Tablet übernimmt.“ Ein von Hand gestartetes Meeting
   erkennt die Steuerung automatisch (Kamera, Mikrofone, Einladen, Verlassen funktionieren weiter).
   Ebenso bei „Präsentation zeigen“: „Am Rednerplatz in Teams „Teilen“ tippen“.

## Vorgehen nach einem Fehler

Auslöser: gelber Hinweis auf dem Tablet (Selbsttest) oder Meldung der Nutzer.

1. `C:\Raumsteuerung\teams-steuerung.log` öffnen – die letzten Zeilen nennen den Schritt
   (z. B. `Knopf "Jetzt besprechen" nicht gefunden`).
2. `C:\Raumsteuerung\teams-diagnose.txt` öffnen und den neuen Namen bzw. die neue Bedienart des Knopfes suchen.
3. Muster in `teams-steuerung.ps1` ergänzen (alten Namen behalten), `installieren.ps1` ausführen.
4. Selbsttest von Hand starten (`r5_tcmd` = `selbsttest`) und im Protokoll auf „Selbsttest OK“ achten.

## Beispiel: Teams-Update vom Dezember 2026

| Symptom | Ursache | Lösung |
|---|---|---|
| Tablet: „Teams-Start fehlgeschlagen“ | Knopf „Jetzt besprechen“ heißt für die Bedienungshilfe jetzt „Starten Sie sofort eine Teams-Besprechung.“ | Beide Namen suchen |
| Meeting läuft, Tablet erkennt es nicht | Neues Fenster „Andere einladen“ verdeckt den Auflegen-Knopf | Fenster beim Beitritt automatisch schließen |
| Kein QR-Code bei „Einladen“, „Präsentation zeigen“ gefährdet | „Personen“ und „Teilen“ sind jetzt Klappmenüs statt Knöpfe | Helfer `Invoke-Knopf` für beide Arten |

Behoben und am Raum-PC getestet am 01.12.2026 (Commit 446380c), Dauer der Fehlersuche ca. 30 Minuten.
Mit der Diagnose-Datei wäre die Ursache sofort sichtbar gewesen.

## Regelmäßige Wartung

- **Teams-Updates:** keine Handarbeit nötig – der Selbsttest läuft automatisch, Fehler meldet das Tablet.
- **Updates von OBS und Companion** nur bewusst und mit anschließendem Kurztest einspielen.
- **Protokolle** liegen in `C:\Raumsteuerung\*.log` (`teams-steuerung.log`: Teams, OBS, Sperre).
