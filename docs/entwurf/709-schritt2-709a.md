# 709 Schritt 2, Nachbesserung nach 709 A „Glieder beim Biss bis 8 cm“ (Kampf/Silke, 01.12., 20:55)

Zweig `claude/kampf-709b`, Code **780c9a90fc** (8e79a64160 + Ohren nur „_ear“/„ohr“; auf 27de87cade), Kaufmodelle am Rechner (`bau_am_rechner.py --cache --laden`,
Exit 0, Kaufrepo 0010f9a). Vergleich: origin/main 067808e9f6 (Arbeitsbaum mit denselben Kaufmodellen). `godot/regeln` unverändert
(`git diff 27de87cade 780c9a90fc -- godot/regeln` leer), nur `godot/kampf/figur.gd`.

## Gebaut (Chefsache 709 A, 17:16)

| Regel | Stelle (8e79a64160) |
|---|---|
| Maul nach Namen (`BISS_TEILE` + `kiefer`, `chelicer`, `mandib`), sonst die vordersten Knochen (Mitte bis `MUND_SPANNE` 5 cm hinter der vordersten; Egel: Bone006–008) | `figur.gd:4046`, `_ist_mund` `:4055` |
| Beine, Flügel, Brust (`GLIEDER`) beim Biss bis `GLIED_TIEF` 0,08 m in den Körper des Ziels, nicht in Schild und Klinge; Zähne und übriger Körper bei `BISS_LUFT` | `:4049–4051`, `hieb_plan` `:4391–4392` |
| Ohren folgen dem Kopf wie der Hals (Fledermaus `ohrL` lag sonst beim Zahnkontakt im Ziel) | `_hieb_bahn` (Filter Körper) |
| Zunge der Schnecke über Schild und Klinge (595, `ZUNGE`) | `:4142` |
| Jungwolf am Bissplatz: Abstand zum Körper des Ziels (Kapseln) statt zum Umriss | `_bissplatz_frei` `:2602`, `_rumpf_koerper_luft` `:2671` |
| Hand-Weg (Skelett, Wiedergänger) und Held unverändert | Glieder nur bei `BISS_TEILE`, Index 3/4 nur bei Tieren |

## Messung: 276 Kämpfe je Stand (23 Arten × 4 Klassen × Seeds 7, 1, 2), alle gelaufen

| | 19:12 | 08:28 | 15:18 (27de87cade) | neu (780c9a90fc) |
|---|---|---|---|---|
| Treffer | 1787 | 1770 | 1274 | 1393 |
| Luft | 719 | 722 | 232 | 246 |
| zu tief | 35 | 24 | 25 | 26 |
| ruhe | 104 | 502 | 5 | 38 |
| platz ohne Reichweite | 299 | 143 | 157 | 153 |
| am Schild | 71 | 2 | 3 | 4 |
| blick | 85 | 28 | 33 | 17 |
| ohnewaffe | 159 | 47 | 34 | 34 |
| Luft Biss / Tierausfall | 254 | 319 | 21 | **52** |
| Luft Heldenhieb | 274 | 225 | 174 | 157 |
| Luft Gegnerhieb | 190 | 178 | 37 | 37 |

**Halt-Rechnung:** Biss 52 ≤ 127: halbiert ja. Heldenhieb 157 > 137: nein (gilt nach Entscheid 15:50 (3) erst nach Schritt 3).

## Prüffrage: Treffer je Art, origin/main gegen neu (276 Kämpfe je Stand)

| Art | main | neu | Luft main | Luft neu | ruhe neu | ≥ Hälfte |
|---|---|---|---|---|---|---|
| Fledermaus (mit BATS) | 143 | 83 | 69 | 30 | 30 | ja |
| Säureschnecke | 31 | 28 | 14 | 0 | 0 | ja |
| Säureschnecke B | 18 | 15 | 18 | 0 | 0 | ja |
| Jungwolf | 4 | 4 | 4 | 0 | 0 | ja |
| Riesenspinne | 18 | 6 | 18 | 1 | 0 | **nein** |
| Hundertfüßer | 5 | 1 | 5 | 0 | 1 | **nein** |
| Riesenegel | 4 | 0 | 4 | 0 | 0 | **nein** |
| Grabhund | 84 | 7 | 76 | 0 | 0 | nein |
| Wolf | 138 | 114 | 16 | 6 | 2 | ja |

Außerhalb der sechs, nicht durch 709 A (Hand- und Waffenweg unverändert): Wiedergänger 76 → 0, Skelett 84 → 35, Krogg 54 → 24
(an main jeweils fast nur Luft: 76, 84, 14).

## Ursache je verbleibender Art (Fragen nein: SCHAU_709, 24 Kämpfe je Art, Seeds 7, 1, 2)

| Art | Fragen ja / nein | Ursache | Datei:Zeile |
|---|---|---|---|
| Riesenegel | 0 / 18 | Rumpf `Bone003` gleich hinter dem Maul liegt beim Zahnkontakt 0,01 m im Ziel, verlangt `BISS_LUFT` 0,05; der Egel hat keine Glieder | `figur.gd:4391`, `:3326` |
| Hundertfüßer | 5 / 14 | vorderstes Bein `CATHub9RLeg3`/`LLeg3` beim Zahnkontakt 0,08–0,10 m im Ziel, über `GLIED_TIEF` 0,08 | `figur.gd:4392`, `:4051` |
| Riesenspinne | 14 Bisse ja (dazu 30 Netz) / 17 | Plan trifft (0°, Stand 0,84, Bein 0,16 m frei); Bissplatz scheitert am Heimweg durch den Umriss des Ziels (heim −0,24 … −0,26) bzw. Rumpf; 14 Bisse, davon 6 Treffer (Würfel) | `figur.gd:2627` |
| Grabhund | – | Bissplatz: Rumpf am Umriss des Ziels −0,14 m (wie Jungwolf, aber 709 A nennt nur ihn); gegen FIGHTER Schulter/Oberarm bis 0,08 m im Schild | `figur.gd:2602`, `:4391` |
| Fledermaus ruhe 30 | – | Frage und Schlag sehen verschiedene Plätze: die Frage stellt den Tauschenden schon an seinen neuen Platz (863), beim Schlag ist er noch unterwegs und sperrt den Weg (BATS/CLERIC S7 B1325 wolf3: Frage frei, Schlag `_arena_biss` nein, wolf1 −0,25 m); der Wurf ist schon gefallen, Treffer im Stand (Luft 1,5–1,9 m). Plätze und Bewegungen ruhen bis 1589.4 | `kampfort.gd:1253`, `figur.gd:3265` |

## Tests (beide Stände, mit Kaufmodellen, außer `tools/t logik`)

| Test | origin/main 067808e9f6 | neu 780c9a90fc |
|---|---|---|
| `wolf_mess_438` | Befunde 0 | Befunde 1: Wolf im Schild 2 (wolf3 round_shield ab 13,6 s 0,14 m, Parade, offen seit Schritt 1; wolf1 Hocke 27,7 s 0,07 m, der Held schlägt mit SS_SwordAttack3 in den hockenden Wolf, Zielhaltung im Hieb = Schritt 3); Würfelzeile ohne Biss 0 |
| `wege_15894` | 1 Fehler (GRABHUNDE stur 1) | 1 Fehler (GRAK quer 1), WOLVES hinten 0 |
| `dreh_1072` (F/7/9) | 0 / 2 / 3 | 0 / 1 / 0 |
| `sollbild_784` STRENG=1 | exit 20 | exit 14 |
| `GRUPPE=ruhe GEGNER=GRABHUNDE KLASSEN=FIGHTER SEED=2`, Gegenprobe `RATTE ROGUE 1` | – | exit 0, exit 0 |
| `GRUPPE=blick GOBLINS WIZARD 1`, `GRUPPE=platz GRABHUNDE FIGHTER 2` | – | exit 0, exit 0 |
| `GRUPPE=ohnewaffe SKELETONS CLERIC 1` (offen) | – | exit 1, 5 Befunde 0,06–0,08 m |
| `kerbe_930` | – | 67 gut, 0 falsch |
| `kerbe_rechnung_930` | – | nicht gelaufen: `godot/regeln` gleich 27de87cade (dort zeilengleich mit main) |
| `tools/t logik` ohne Kaufmodelle | – | 197 gut, 1 rot: `wege_15894` GRAK durch 1, SPIDER rücken 3 (aufgedeckt, Beleg 16:40) |

`treffen_709.gd` gleich 5857abb14b (Grenzen, Fenster, Seeds unverändert).

Messung und Tests oben am selben Commit 780c9a90fc (zweiter Lauf nach der Ohren-Berichtigung; der erste an 8e79a64160 wich um höchstens 5 je Zeile ab). Heldenhieb ohne ruhe 152: platz 129+, blick (Gruppen wie 15:18, Ursache Schritt 3).
