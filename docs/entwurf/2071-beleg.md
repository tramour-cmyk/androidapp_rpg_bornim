# 2071 Beleg (Britta, 29.11., 09:40)

Am Rechner mit Kaufmodellen (`bau_am_rechner.py --cache --laden`), Befehle wie `godot.yml` :728, :762, :772.
`godot/` auf `origin/main` (53b233784) ist gleich dem Abzweig b1723ca1e; Bisect `--first-parent` b1723ca1e (gut) → 8ee50d7f2 (rot).

## Zahlen je Test

| Test | main 53b233784 | Spitze 8ee50d7f2 | Behebung e2d2adce2 |
|---|---|---|---|
| tausch_1041 | 0,70 m, 0 Fehler | 0,56 m, 1 Fehler (merc an Bild 199, im Fenster nicht angekommen) | 0,60 m, 0 Fehler (merc an Bild 144) |
| tausch_2071 (neu, ganzes Fenster, 32 Fälle) | – | 32 von 32 FEHLER, 0,56 m | 0 Fehler, 0,60 m, alle angekommen (2,2–6,1 s) |
| ausweichen_546 | 0 Fehler (wolf3 1,31 m) | 1 Fehler (wolf3 0,00 m) | 1 Fehler (wolf3 0,00 m), gleich Spitze |
| wolf_mess_438 | Befunde 0 | Befunde 4: Kopf 1 Paar, Körper/Klinge 2, Klinge ohne Treffer 5 Bilder, Bildrand 5 | Befunde 4, gleich Spitze |

Brittas Zahl 21:33 (main wolf2 0,77 m) nicht nachgestellt: main heute wolf1–3 je 1,31 m, 0 Fehler (wie Fritz 23:24).

## Bisect (erster roter Commit, Ursache)

1. **tausch_1041** (Spitzentest über jeden Commit): c95da5943 (1589.4 Schritt 2, `_wechsel_gehen` neu). Ursache `regeln/arena.gd`
   `seitlich` (:350): der Wartende tritt 0,60 m quer; der Kommende steht danach auf seinem alten Platz, der gerade Weg von der Seite
   nach vorn geht 0,6 × 1,5 / √(0,6² + 1,5²) = 0,557 m an ihm vorbei. `figur.gd _wechsel_gehen` :1666 findet ihn nie frei und
   geht nach WARTE_MAX × 2 (4 s) trotzdem. Bildprotokoll: Seitschritt Bild 1–49, Held geht Bild 57–79 (Abstand 0,600),
   Söldner geht ab Bild ~180, kleinster Abstand Bild 189 0,557 m, an Bild 259.
   Behoben e2d2adce2 (rot 1b1b79a3c): kleinster Seitschritt, nach dem dieser Weg frei ist (Halbierung).
2. **ausweichen_546**: d34b3fce9 (1589.4 Rudel: Wartende an ihrem Angriffsplatz um das Ziel). Ursache: wolf3 steht am Rudelplatz
   schon außerhalb des Bilds (`_im_bild` am Platz falsch, Lauf mit Ausgabe), jeder Satz zurück (0°, ±35°, ±60°) scheitert an
   `figur.gd _ausweichen_rueckwaerts` `_im_bild` (Spitze :4975), er weicht am Ort aus. Bildrand → Kamera 1402, Frage.
3. **wolf_mess_438** (je Commit der eigene Test; Kopf, Körper, Klinge misst er seit main gleich, c3460d2d9 ändert nur Wolf↔Wolf):
   - Körper/Klinge und Klinge ohne Treffer: 8a48e3e0e (1589.2 Ziel je Denkweise; vorher 842219956 0). Ursache `figur.gd
     _bite_plan` :2376 `var hind := other.schild_kapseln()`: der Bissplatz weicht nur dem Schild aus, nicht der Klinge in der Hand
     (auf main gleich, :2779; dort biss kein Wolf in die Klinge). Alle Fälle: Kiefer oder Schädel des Wolfs bis 0,07 m im
     Langschwert (SCHAU_SCHILD), danach fährt dieselbe Klinge ohne Treffer durch ihn (CLERIC merc→wolf2 27,1 s, 27,6 s).
   - Kopf im Getroffenen: baacb4180 (1589.4 Schritt 9, geradewegs). FIGHTER wolf1→hero Bild 2002 bzw. 2658, 1 Bild, −0,028 m, in
     SS_GetHitLightFront des Helden (Trefferbewegung bringt das Becken an den Kiefer).
   - Bildrand 5 → 1402.

## Systemfrage

- Platztausch: `_wechsel_gehen` gilt nur für Menschen (`fighter.monster == null`): Held und Söldner, 4 Klassen (probe.gd CLASSES),
  16 Paare × Held vorn/hinten = 32 Fälle, `tausch_2071`. Vorher 32 rot, nachher 0.
- Biss in die Klinge: `_bite_plan` gilt für jeden Beißer gegen jeden Menschen mit Klinge. Eine Messung über alle Arten gibt es
  nicht (wolf_mess_438 nur Wölfe); nicht gebaut, Frage.
- Ausweichen am Bildrand: `_im_bild` in jedem Ausweichen; Rudelplätze für Wolf, Kobold, Ratten zu dritt. Frage an 1402.

## Probe Klinge als Hindernis (nicht committet)

`hind = other.schild_kapseln() + other.klingen_kapseln()` (Klingen nach `klinge_halt`): wolf_mess_438 Befunde 4 → 3 (Klinge ohne
Treffer 5 → 0, Körper/Klinge 2 → 1: wolf2 im Langschwert 0,043 m, 1 Bild, in SS_GetHitLightFront des Söldners; Kopf 1 bleibt),
ausweichen_546 dann wolf2 statt wolf3 ohne Satz (Kampf anders). Ohne Messung über alle Beißer nicht eingebaut.

## Liste Beachte 4 (Spitze 8ee50d7f2 gegen Behebung e2d2adce2)

| Test | Spitze | Behebung |
|---|---|---|
| reihe_1305 Seed 7, 9 | 0, 0 | 0, 0 |
| dreh_1072 F, 7, 9 | 0, 1 (wolf3 121°), 0 | 0, 1 (wolf3 121°), 0 |
| dreh_2065 | 2 Fehler bei 176 (GRAK, SLUGS) | 2 Fehler bei 176 (GRAK, SLUGS) |
| wege_15894 | 19 Kämpfe, 0 Fehler | 19 Kämpfe, 0 Fehler |
| stehen_973 | 0 | 0 |
| ausholen_1000 | gut | gut |
| tools/t logik | 194 gut, 1 rot (wolf_mess_438) | 194 gut, 1 rot (wolf_mess_438) |

Kein Test, keine Grenze, kein Seed geändert: `git diff 8ee50d7f2 e2d2adce2 --stat` nur `regeln/arena.gd`, neuer Test
`tests/tausch_2071.gd`, eine Zeile `godot.yml`. Beleglauf noch nicht verbraucht.
