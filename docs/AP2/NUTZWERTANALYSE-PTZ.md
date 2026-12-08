# Nutzwertanalyse Redner-Kamera (PTZ) – Vorlage für Kapitel 4

Stand: 04.12.2026, **Budget-Vorgabe ab 08.12.2026: höchstens 550 €** (Auftraggeber). Damit fallen Move SE, Tail 2 und
Lumens beim Muss-Kriterium Budget heraus; neue Kandidaten unter 550 €: TONGVEO 20× NDI (~459 €), FoMaKo FMK20UH NDI
(~300–370 €), TONGVEO 4K ohne NDI (309 € + USB-Kabel) – Fakten in `docs/Recherche-PTZ-Kamera-2026-12-08.docx`.
**Vorlage, keine fertige Entscheidung.** Ältere Fakten aus `docs/Recherche-Kameras-2026-12-04.docx` (Quellen dort). **Gewichte und Punkte legt Arsenij fest** und begründet sie in
eigenen Worten – im Fachgespräch wird genau danach gefragt („Warum ist Ihnen X so wichtig?“).

## Vorgehen (Standard-Nutzwertanalyse)

1. Kriterien aus den Anforderungen ableiten (Muss-Kriterien vorher prüfen: wer sie nicht erfüllt, fällt raus).
2. Gewichte vergeben, Summe 100 %.
3. Jede Kamera je Kriterium mit 1–10 Punkten bewerten (10 = beste).
4. Punkte × Gewicht = Teilnutzen; Summe = Nutzwert. Höchster Nutzwert gewinnt.
5. Ergebnis kritisch prüfen (Sensitivität): Ändert sich der Sieger, wenn ein Gewicht um 10 % verschoben wird?

## Muss-Kriterien (K.-o.)

| Muss-Kriterium | Grund | Move SE 20X | OBSBOT Tail 2 NDI | FoMaKo FMK20UH | AIDA PTZ-NDI3-X20 | Lumens VC-TR61N |
|---|---|---|---|---|---|---|
| PoE ≤ 25,5 W (Port 8, kein PoE++) | `docs/NETZPLAN.md` | ja (af, ~12 W) | prüfen (PoE+) | unklar | ja (PoE+) | ja (PoE+) |
| Video über LAN mit wenig Verzögerung (NDI\|HX) | Lippensynchron zum Ton | ja (HX3 beim Händler bestätigen) | ja (NDI-Edition) | ja | ja | ja |
| Steuerung per VISCA over IP | Companion `kamera_r` | ja (Port 5678 bestätigen) | ja | ja | ja | ja |
| in Deutschland mit Rechnung bestellbar | Beschaffung Landkreis | ja (Teltec) | ja | **unklar** | **unklar** | ja (Distributor) |
| Budget ≤ 550 € (Vorgabe 08.12.2026) | Auftraggeber | **nein** | **nein** | ja | **nein** | **nein** |

## Bewertungskriterien – Vorschlag

| Kriterium | Gewicht (Vorschlag) | Was zählt | Fakten Move SE 20X | Fakten Tail 2 NDI | Fakten FoMaKo | Fakten AIDA | Fakten Lumens |
|---|---|---|---|---|---|---|---|
| Preis | [[25 %]] | brutto, inkl. Halterung | ~1 420 € | ~1 340–1 600 € | ~389 $ (USA) | ~1 195–1 660 $ | > 2 500 € |
| Passt zur vorhandenen Steuerung | [[20 %]] | VISCA-Port 5678, Companion fertig | genau passend | VISCA-IP, Port prüfen | Port prüfen | Port prüfen | Port prüfen |
| Bildausschnitt / Zoom | [[15 %]] | Redner in 5–7 m formatfüllend | 20× | 5× (knapp?) | 20× | 20× | 30× |
| Redner-Verfolgung (Tracking) | [[10 %]] | folgt dem Redner ohne Bedienung | Presenter-Lock | sehr gut (KI) | KI | keins | sehr gut (2. Linse) |
| Energie / PoE-Reserve | [[10 %]] | Switch hat keinen Port frei, Budget 192 W | ~12 W | bis ~25 W | unklar | PoE+ | PoE+ |
| Händler, Garantie, Support in DE | [[10 %]] | Ersatz, Firmware, Rechnung | Teltec, bekannte Marke | Fachhandel | kein DE-Händler gefunden | kein DE-Händler gefunden | Distributor UK |
| Bildqualität | [[10 %]] | Teams überträgt meist 1080p | 1080p60 | 4K60, große Blende | 1080p60 | 1080p | 4K |
| **Summe** | **100 %** | | | | | | |

## Rechentabelle (Punkte 1–10, von Arsenij auszufüllen)

| Kriterium | Gewicht | Move SE | Tail 2 | FoMaKo | AIDA | Lumens |
|---|---|---|---|---|---|---|
| Preis | | | | | | |
| Passt zur Steuerung | | | | | | |
| Zoom | | | | | | |
| Tracking | | | | | | |
| Energie | | | | | | |
| Händler/Support | | | | | | |
| Bildqualität | | | | | | |
| **Nutzwert (Σ Punkte × Gewicht)** | 100 % | | | | | |

## Hinweise für die Doku

- Muss-Kriterien zuerst – FoMaKo und AIDA scheitern evtl. schon an „in DE bestellbar“, Lumens am Budget.
  Dann bleiben realistisch zwei Kandidaten; die Nutzwertanalyse begründet die Wahl zwischen ihnen.
- Eine Grafik (Balken je Kamera) spart Text in der Doku und auf der Folie.
- Gleiches Schema passt für die Publikum-Kamera (AVer CAM130 / Jabra PanaCast 20 / UVC30 Room – Kriterium Bildwinkel
  ist dort Muss: ≥ 110° horizontal).
