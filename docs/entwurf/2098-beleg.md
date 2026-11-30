# 2098 Beleg (Elke, 30.11., 19:35)

Zweig `claude/kampf-2098-heimweg`, Spitze 7bd36443d2 (von `origin/main` ec0e0d9574). Am Rechner mit Kaufmodellen
(`bau_am_rechner.py --cache --laden`, dann `--import`), Befehle wie `godot.yml`. Beleglauf: Lauf 628 (Run 46485725644, 7bd36443d2,
Messlauf `bild=nein`, Ergebnis „failure“ wie Lauf 610 durch die übrigen roten Prüfsätze), Zahlen unten.

## (1) Rot an main und Stelle

`WEGE=GRABHUNDE WEGE_LOG=1 godot --headless --path godot --fixed-fps 30 -s res://tests/wege_15894.gd` an ec0e0d9574 mit Kaufmodellen:

```
  GRABHUNDE  19.7 s hound1 stur: setzt sich ab, Gehen, gang zurück, (-0.698311, 0.0, -4.189035) -> (-0.719938, 0.0, -3.95628)
WEGE15894 1 Kämpfe, ... "stur": 1 ..., 1 FEHLER
```

Mit einer Zeile Ausgabe an jeder Stelle, die `gang = "zurück"` setzt (nicht committet):

```
DBG absetzen_rasch hound1 (-0.719938, 0.0, -3.95628) -> (-0.664428, 0.0, -4.553706)
```

**Befund: Es ist keiner der Rückwege aus Feld 2.** Der Grabhund stand auf seinem Platz ((−0,72, −3,96) ist `home`) und **wich aus**:
`dodge()` (figur.gd :4730, 593 „jedes dritte Ausweichen rückwärts“) → `_absetzen_rasch()` (:4982): 0,6 m rückwärts im Gang
„Gehen“, gang „zurück“. `_absetzen_rasch` prüft den Zielpunkt mit `_im_bild`; bei AUFZUG 1,0 lag er außerhalb (false, anderes
Ausweichen), seit dfb4a2eda9 (AUFZUG 1,65) im Bild. `wege_15894` nimmt beim „stur“ nur Bewegungen „Ausweichen…“ aus, nicht
diesen Rückschritt im Gang.

Nach der ersten Behebung kam an derselben Stelle (19,5 s) der zweite Rückweg im Gang: `_ausweichen_rueckwaerts()` (:5008, 717/1589.4,
1,0 m rückwärts, auch mit `_im_bild`): „hound1 stur: setzt sich ab, Gehen, gang , (−1,14, −4,25) → (−0,72, −3,96)“, quer 120°.

## (2) Behebung

`figur.gd` `_stur_2098()` (neu): Monster mit `Arena.setzt_ab` false (skeleton, zombie, ghoul, Krogg). `_absetzen_rasch` und
`_ausweichen_rueckwaerts` geben für sie false; sie weichen dann mit ihrem Satz („Ausweichen…“) oder am Ort und drehen sich in
`_nach_ausweichen` zum Gegner (`_turn_home`). Regel: DESIGN-GEGNER.md 2 („Stur: weicht nie“), 5 („Untote setzen sich nicht ab,
bleiben stehen und drücken nach … Krogg setzt sich nicht ab“). Rudel, Tiere, Helden unberührt (`_stur_2098` nur bei setzt_ab false).
`git diff origin/main.. -- godot/tests godot/kampf/kampfort.gd`: leer. AUFZUG, `_im_bild`, `IM_BILD_DP`, `DREH_MAX`, Seeds unverändert.

Wo die Sperre greift (WEGE=SKELETONS,WIEDERGAENGER3,GRABHUNDE,KROGG, Kaufmodelle, Zählzeile nicht committet):
hound1 3 (1 × `_absetzen_rasch`, 2 × `_ausweichen_rueckwaerts`), skel2 3, zombie1 2, zombie2 1, krogg 1 — alle vier Sturen.

## (3) wege_15894 je Kampf

| Kampf | Lauf 610 | main ec0e0d9574, Rechner, Kauf | neu, Rechner, Kauf | neu, Rechner, ohne Kauf | Lauf 628 |
|---|---|---|---|---|---|
| SKELETONS | 0 | – | 0 | 0 | 0 |
| WIEDERGAENGER3 | 0 | – | 0 | 0 | 0 |
| **GRABHUNDE** | **stur 1** | **stur 1** (19,7 s hound1) | **0** | 0 | **0** |
| KROGG | 0 | – | 0 | 0 | 0 |
| übrige 15 | je 0 | – | je 0 | je 0 | je 0 |
| Summe | 1 FEHLER | – | 0 Fehler, 13 Rudeltiere (hinten 33, weicht 5) | 0 Fehler, 13 Rudeltiere (hinten 43, weicht 0) | **0 Fehler**, 13 Rudeltiere (hinten 33, weicht 5) |

## (4) Testliste gegen Lauf 610 (Run 46375170991, 21e1b12c69)

| Test | Lauf 610 | neu, Rechner, Kauf | Lauf 628 |
|---|---|---|---|
| rand_2071 | 0 Fehler, 82 Figuren | 0 Fehler, 82 Figuren | 0 Fehler, 82 Figuren |
| tausch_1041 | 0 Fehler | 0 Fehler | 0 Fehler |
| tausch_2071 | 0 von 32, 0,60 m | 0 von 32, 0,60 m | 0 von 32, 0,60 m |
| ausweichen_546 | 1 Fehler (wolf1 ohne Satz) | 0 Fehler | 0 Fehler |
| wolf_mess_438 | Befunde 0 | Befunde 1 (wolf3→CLERIC Unterarm 66,8 s, 0,05 m); **an main am Rechner gleich** (Befunde 1, dieselbe Zeile) | **Befunde 1** (dieselbe Zeile); siehe unten |
| biss_2071 | 0 Fehler (Auskunft SPIDER 1 Bild, BATS 7 Bilder 0,123 m) | 0 Fehler (Auskunft SPIDER 1 Bild, BATS 5 Bilder 0,116 m) | 0 Fehler (Auskunft SPIDER 1 Bild, BATS 5 Bilder 0,116 m) |
| biss_1284 Seed 7/9/13 | 0/0/0 | 0/0/0 | 0/0/0 |
| stehen_973 | 0 | 0 | 0 |
| ausholen_1000 | gut | gut | gut |
| dreh_2065 | 1 bei 177 (GRAK grak 118°) | 1 (GRAK grak 118°, dieselbe Zeile) | 1 bei 177 (dieselbe Zeile) |
| dreh_1072 F/7/9 | 0/2/3 | 0/2/3 (dieselben Zeilen) | 0/2/3 |
| reihe_1305 Seed 7/9 | 1/0 | 1/0 (dieselbe Zeile) | 1/0 |
| tools/t logik | – (2071: 194 gut, 1 rot) | 197 gut, 0 rot (ohne Kauf, 19:32) | – (nur am Rechner) |

## wolf_mess_438: Befunde 0 → 1 kommt nicht aus 2098

Am Rechner mit Kaufmodellen, `wolf_mess_438.gd` wie godot.yml, nur `godot/` auf den Stand gesetzt:

| Stand | Befunde |
|---|---|
| 21e1b12c69 (Lauf 610, Zweig 2071) | 0 |
| a303afdc38 (2071 in main) | 1: CLERIC/wolf3→CLERIC/hero Unterarm, 66,8 s, 1 Bild, 0,05 m |
| ec0e0d9574 (origin/main, Abzweig 2098) | 1, dieselbe Zeile |
| 7bd36443d2 (2098) | 1, dieselbe Zeile; Lauf 628 ebenso |

Der Befund entsteht mit dem Zusammenführen von 2071 in main (a303afdc38), vor 2098; `_stur_2098` greift nur bei Sturen, im Kampf
WOLVES nie. Fund außerhalb des Auftrags, nicht behoben.
