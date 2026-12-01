# 709 Schritt 1: Treffpunkt je Angriff, Beleg (Kampf/Lena, 01.12., 08:25)

Zweig `claude/kampf-709b`, Code-Commit **56fbcab5d1** (Messung, Gruppentests und alte Tests an diesem Stand; `treffen_709.gd`
gleich 5857abb14b, Diff leer: Grenzen `LUFT_M` 0,05, `TIEF_M` −0,06, Fenster 3, Seeds unverändert). Kaufmodelle am Rechner
(`bau_am_rechner.py --cache --laden`, Kaufrepo 0010f9a3, Exit 0).

**Urteil: Halt.** blick + platz + am Schild sinken von 455 auf 173 (−62 %), aber die Luftschläge bei Biss (254 → 319) und
Heldenhieb (274 → 225) sind nicht halbiert. Grund: ohne Treffpunkt wartet die Figur (Auftrag 5 b), die Regeln würfeln den Treffer
trotzdem (Gruppe ruhe 104 → 502; Schritt 2). Greift die Figur wirklich an, fällt Luft beim Biss von 223 auf 22 (−90 %), beim
Heldenhieb nur von 201 auf 149 (−26 %).

## (a) Wege und Platzsuchen in `godot/kampf/figur.gd` an 56fbcab5d1

| Weg | Treffpunkt | Datei:Zeile |
|---|---|---|
| Biss mit Weg der Schnauze (`_bite_plan`) | ja, Prüfung `_bissplatz_frei` | `figur.gd:2431`, `:2585` |
| Biss ohne Weg der Schnauze (Sprungbiss, fester Stand) | ja | `figur.gd:2471` |
| Gegnerhieb (`_hieb`), ohne Waffe die Hand (`_hieb_bahn`, `HAND_TEILE` `:3934`) | ja, sonst gerader Platz (`_gasse`) | `figur.gd:2749`, `:2752` |
| Held ohne Kaufmodell (`strike`) | ja, Prüfung `_heldplatz_frei` | `figur.gd:3091` |
| Tierausfall (`strike`) | ja; ohne Treffpunkt so weit heran wie frei, dort warten | `figur.gd:3113`, `:3118` |
| Held mit Kaufmodell (`_held_schlag`) mit / ohne Weg der Klinge | ja | `figur.gd:3333`, `:3349` |
| Treffpunkt selbst | – | `figur.gd:4167` |

Keine Platzschleife um das Ziel übrig (`for w` in `figur.gd` nur noch `:2233` beiseite treten, `:4860` Ausweichen, `:5033`
Seitschritt). Neu in dieser Sitzung: Tierausfall ohne Treffpunkt geht wie an main so weit heran, wie es frei ist (wege_15894 stur:
das Skelett blieb sonst daheim und glitt mit dem Reihentausch zurück).

## (d) Messung: 276 Kämpfe (Seeds 7, 1, 2 je 92), neu gegen 19:12

Summe **1770 Treffer, 722 Luft, 24 zu tief** (19:12: 1787 / 719 / 35). Ende 150 gewonnen, 23 verloren, 103 offen.

| Gruppe | 19:12 | neu |
|---|---|---|
| ruhe (wartet, Treffer fällt trotzdem) | 104 | 502 |
| platz ohne Reichweite | 299 | 143 |
| am Schild | 71 | 2 |
| blick | 85 | 28 |
| ohnewaffe | 159 | 47 |
| zu tief | 35 | 24 |

| Weg | Luft 19:12 | Luft neu | ohne ruhe 19:12 | ohne ruhe neu |
|---|---|---|---|---|
| Biss / Tierausfall | 254 | 319 | 223 | 22 |
| Heldenhieb (Held + Söldner) | 274 | 225 | 201 | 149 |
| Gegnerhieb | 190 | 178 | 190 | 49 |

Je Angreifer (neu; 19:12 in `709-beleg.md`):

| Angreifer | Treffer | Luft | zu tief | größte Lücke m | Bild |
|---|---|---|---|---|---|
| merc | 533 | 146 | 0 | 8.55 | SLUGS/FIGHTER merc→slug B2220 |
| wolf | 249 | 124 | 0 | 5.12 | BATS/CLERIC wolf3→hero B314 |
| hero | 307 | 79 | 0 | 5.80 | LEECHES/ROGUE hero→leech B845 |
| skel | 82 | 76 | 0 | 4.24 | SKELETONS/FIGHTER skel1→hero B322 |
| zombie | 76 | 76 | 0 | 4.02 | WIEDERGAENGER3/CLERIC zombie1→hero B1160 |
| hound | 81 | 72 | 0 | 6.61 | GRABHUNDE/CLERIC hound3→hero B1429 |
| bat | 34 | 34 | 0 | 0.33 | FLEDERMAUS/FIGHTER bat→hero B77 |
| krogg | 54 | 19 | 1 | 2.96 | KROGG/FIGHTER krogg→hero B1642 |
| spider | 18 | 18 | 0 | 5.27 | SPIDER/CLERIC spider→hero B2115 |
| slugb | 18 | 18 | 0 | 5.57 | SLUGS/CLERIC slugb→merc B2428 |
| boar | 15 | 15 | 0 | 0.51 | BOARS/FIGHTER boar→hero B518 |
| grimm | 22 | 14 | 0 | 7.06 | GRIMM/FIGHTER grimm→hero B1532 |
| slug | 31 | 11 | 0 | 6.19 | SLUGS/FIGHTER slug→hero B2124 |
| gob | 217 | 5 | 23 | 4.04 | SHAMANS/FIGHTER gob1→hero B906 |
| centipede | 5 | 5 | 0 | 4.64 | CENTIPEDES/CLERIC centipede→hero B640 |
| cub | 4 | 4 | 0 | 0.94 | RUDEL/CLERIC cub1→merc B519 |
| leech | 4 | 4 | 0 | 2.55 | LEECHES/CLERIC leech→hero B106 |
| grak | 17 | 2 | 0 | 0.38 | GRAK/FIGHTER grak→merc B1607 |
| rat | 3 | 0 | 0 | – |  |

## (c) Gruppentests an 56fbcab5d1 (Kaufmodelle)

- `GRUPPE=blick GEGNER=GOBLINS KLASSEN=WIZARD SEED=1`: exit 0, 0 Treffer der Gruppe (vorher rot 1).
- `GRUPPE=platz GEGNER=GRABHUNDE KLASSEN=FIGHTER SEED=2`: exit 0, 0 Treffer der Gruppe (vorher rot 5); die Grabhunde greifen nicht
  mehr an, `GRUPPE=ruhe` dort exit 1, 6 Befunde (vorher 1).
- `GRUPPE=ohnewaffe GEGNER=SKELETONS KLASSEN=CLERIC SEED=1`: **exit 1, 6 Befunde** (vorher 9, bis 1,05 m); jetzt 0,07–0,08 m: die
  Hand kommt zur geplanten Zeit am nächsten (`SPUR709`), bleibt aber 9 cm weiter als geplant (−0,02 m). Ursache offen.
- Gegenproben: `GRUPPE=ruhe|blick|platz GEGNER=RATTE KLASSEN=ROGUE SEED=1` exit 0 (0/1/2 Treffer), `GRUPPE=ohnewaffe GEGNER=GOBLINS
  KLASSEN=WIZARD SEED=1` exit 0.

## Alte Tests, beide Stände mit Kaufmodellen (main = `figur.gd` aus origin/main 9c17ce07bb, Rest gleich)

| Test | origin/main | 56fbcab5d1 |
|---|---|---|
| `tools/t logik` ohne Kaufmodelle | – | 198 gut, 0 rot |
| `wege_15894` | 1 Fehler (GRABHUNDE stur 1) | **2 Fehler** (GRABHUNDE stur 1, WOLVES hinten 1) |
| `dreh_1072` | exit 3 (3 Fehler bei 14 Ansagen) | exit 0 (0 bei 15) |
| `wolf_mess_438` | 1 Befund (CLERIC wolf3 im Unterarm 0,05 m, 66,8 s; Fall 2148) | **2 Befunde**: Fall 2148 weg; neu FIGHTER wolf3 0,13 m im round_shield ab 15,2 s (Sprungbiss daneben, Held pariert, Treffpunkt 0° Stand 2,10 statt 2,61, `am_schild` ohne `ABWEHR_VOR`); 7 Würfelzeilen eines Wolfs ohne Biss (wartet, Treffer gewürfelt: Schritt 2) |

Versuch `ABWEHR_VOR` auch am Schild bei Abwehr: schlechter (0,14 m, 27 Bilder), zurückgenommen.

## Offen für die Entscheidung

1. Ohne Schritt 2 (kein Würfeln ohne Treffpunkt) steigt ruhe und Luft bei Biss; mit ihm fiele die Luft des Bisses von 254 auf 22.
2. Heldenhieb: platz ohne Reichweite bleibt 121 (Held/Söldner); vermutlich schnelle Hiebe zwischen zwei Bildern (Schritt 3), nicht belegt.
3. ohnewaffe 9 cm Versatz Hand, wolf_mess_438 Schild, wege_15894 hinten: ungelöst.
