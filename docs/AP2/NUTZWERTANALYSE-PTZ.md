# Nutzwertanalyse Redner-Kamera (PTZ) – Vorlage für Kapitel 4

Stand: 08.12.2026. **Vorgabe des Auftraggebers: höchstens 550 € für die Kamera.** Die Publikum-Kamera entfällt.
Fakten aus `docs/Recherche-PTZ-Kamera-2026-12-08.docx` (Quellen dort); teurere Modelle (PTZOptics Move SE ~1 420 €,
OBSBOT Tail 2 ~1 400 €, Lumens VC-TR61N > 2 500 €) aus `docs/Recherche-Kameras-2026-12-04.docx` scheiden am Budget aus –
das gehört als Satz in die Doku („Alternativen außerhalb des Budgets geprüft und verworfen“).

**Vorlage, keine fertige Entscheidung. Gewichte und Punkte legt Arsenij fest** und begründet sie in eigenen Worten –
im Fachgespräch wird genau danach gefragt („Warum ist Ihnen X so wichtig?“).

## Vorgehen (Standard-Nutzwertanalyse)

1. Muss-Kriterien prüfen: wer eines nicht erfüllt, fällt raus.
2. Bewertungskriterien gewichten, Summe 100 %.
3. Jede Kamera je Kriterium mit 1–10 Punkten bewerten (10 = beste).
4. Punkte × Gewicht = Teilnutzen; Summe = Nutzwert. Höchster Nutzwert gewinnt.
5. Kritisch prüfen (Sensitivität): Bleibt der Sieger, wenn ein Gewicht um 10 % verschoben wird?

## Muss-Kriterien (K.-o.)

| Muss-Kriterium | Grund | TONGVEO 20× NDI | FoMaKo FMK20UH NDI | TONGVEO 4K (ohne NDI) + USB | OBSBOT Tail Air NDI |
|---|---|---|---|---|---|
| Preis ≤ 550 € | Vorgabe Auftraggeber | ja (~459 €) | ja (~300–370 €) | ja (309 € + ~60–100 € Kabel) | **grenzwertig** (507–717 € + PoE-Adapter) |
| PoE ≤ 25,5 W | `docs/NETZPLAN.md`, Port 8 | ja | ja | ja | nur mit Adapter |
| Bild mit wenig Verzögerung (NDI\|HX oder USB) | lippensynchron zum Ton | ja (NDI, USB 3.0) | ja (NDI HX3, USB 3.0) | ja (USB 3.0) | ja (NDI) |
| Steuerung per VISCA over IP | Companion `kamera_r` | Port beim Verkäufer bestätigen | ja, Port 5678 laut Handbuch | Port bestätigen | ja |
| Optischer Zoom für 5–7 m | Redner formatfüllend | 20× | 20× | 20× | **nein** (4× digital) |
| In DE mit Rechnung bestellbar | Beschaffung Landkreis | ja (Amazon) | **unklar** | ja (Amazon) | ja |

→ Realistisch bleiben **TONGVEO 20× NDI**, **FoMaKo FMK20UH NDI** (falls in DE bestellbar) und **TONGVEO 4K + USB**.

## Bewertungskriterien – Vorschlag

| Kriterium | Gewicht (Vorschlag) | Was zählt | TONGVEO 20× NDI | FoMaKo FMK20UH NDI | TONGVEO 4K + USB |
|---|---|---|---|---|---|
| Preis | [[25 %]] | brutto inkl. Kabel/Halterung | ~459 € | ~300–370 € + Versand | ~370–410 € |
| Passt zur vorhandenen Steuerung | [[20 %]] | VISCA 5678, Companion fertig | wahrscheinlich, bestätigen | bestätigt (Handbuch) | bestätigen |
| Einbau / Verkabelung | [[15 %]] | ein Netzkabel (PoE + Bild) vs. zusätzliches USB-Kabel | 1 Kabel | 1 Kabel | 2 Kabel (LAN + 10 m USB) |
| Bildübertragung | [[10 %]] | Verzögerung, Stabilität | NDI (oder USB) | NDI HX3 (oder USB) | USB, keine Netzlast |
| Redner-Verfolgung | [[10 %]] | folgt ohne Bedienung | KI-Tracking | KI-Tracking Gen 3 | KI-Tracking |
| Beschaffung, Garantie | [[10 %]] | Rechnung, Rückgabe, EU-Garantie | Amazon DE | unklar (US-Shop?) | Amazon DE |
| Bildqualität | [[10 %]] | Teams überträgt meist 1080p | 1080p60 | 1080p60 | 4K (für Teams egal) |
| **Summe** | **100 %** | | | | |

## Rechentabelle (Punkte 1–10, von Arsenij auszufüllen)

| Kriterium | Gewicht | TONGVEO 20× NDI | FoMaKo FMK20UH NDI | TONGVEO 4K + USB |
|---|---|---|---|---|
| Preis | | | | |
| Passt zur Steuerung | | | | |
| Einbau / Verkabelung | | | | |
| Bildübertragung | | | | |
| Tracking | | | | |
| Beschaffung | | | | |
| Bildqualität | | | | |
| **Nutzwert (Σ Punkte × Gewicht)** | 100 % | | | |

## Hinweise für die Doku

- Budget als Rahmenbedingung nennen (wer hat es festgelegt, wann) – das erklärt, warum keine Markenkamera.
- Eine Grafik (Balken je Kamera) spart Text in der Doku und auf der Folie.
- Risiko ehrlich nennen: günstige Kameras ohne deutschen Fachhändler → Port und NDI vorher schriftlich bestätigen
  lassen, Rückgabe innerhalb 30 Tagen einplanen (erst testen, dann montieren).
