# 2154 Beleg: dreh_2065 GRAK und SLUGS (Ulrike, 01.12., 18:05)

Am Rechner mit Kaufmodellen (`bau_am_rechner.py --cache --laden`, Import), `dreh_2065.gd` unverändert.

## 1. Rot

| Stand | Seed 7 | Seed 9 |
|---|---|---|
| 7bd36443d (2098-heimweg) | 1 Fehler bei 177: GRAK grak +60°, Rumpf 118° neben merc (Rand 2,88 m, nach „setzt ein“) | 0 bei 175 |
| 3580295f3 (2077-kopf) | 2 bei 177: GRAK wie oben; SLUGS slug −90°, Rumpf 52° neben hero (Rand 0,61 m, nach „setzt ein“) | 0 bei 175 |
| origin/main 261d62f84 | 1 bei 177: GRAK wie oben | 0 bei 175 |

SLUGS ist an 7bd36443d auch rot, wenn die Schnecke allein läuft (`GEGNER=SLUGS` oder `GRAK,SLUGS`): 1 Fehler bei 8, Rumpf 52°.

Je Art (7bd36443d, Seed 7 / Seed 9, Fehler/Stellungen): GRAK grak 1/7, 0/8; alle 22 übrigen Probekämpfe 0
(WOLVES, RUDEL, SPIDER ×2, SCOUT, RATS, GRIMM ×2, GOBLINS, SCOUTS, SHAMANS, KOBOLDS, BOARS, CENTIPEDES, KROGG, LEECHES, SLUGS,
RATTE, SPINNE, SKELETONS, WIEDERGAENGER3, GRABHUNDE; Fledermaus nicht gemessen, Testregel).

## 2. Bisect (erster grüner b17ab9764, je Art allein, Seed 7, `--first-parent` auf der 2071-Kette bis 97572c4c3)

- GRAK: erster roter **92765c871** (Revert „Arena endet am sichtbaren Boden“, 30.11., 01:13; `kampfort.gd`, `arena.gd`).
- SLUGS: erster roter **dfb4a2eda** (AUFZUG 1,0 → 1,65, `kampfort.gd:25`).
- Beide ändern nur, wo die Figuren stehen, nicht das Drehen. Seitenast main vor dem Merge (97b3495f2) hat den Test nicht.

## 3. Ursache (Spur je Bild, Testlauf mit Ausgabe, nicht committet)

**GRAK, Frage 2 des Auftrags:** Grak steht nicht am Gegner, er ist nach „setzt ein“ noch auf dem Heimweg: vorwärts, Rumpf zum Weg
(74°), 2,5 m von (−1,82; −3,65) nach Hause (0,64; −2,94), kommt bei Bild 189 an. Am Wegende ruft `_gerade` (`figur.gd:1870–1871`)
`_turn_home`; dieser rechnet die Drehung zu merc (Ziel −44°), kürzt sie aber auf **k = 0**, weil der Rumpf schon 0,054 m im Helden
steckt (`g0` `figur.gd:2133`) und jede Lage der Drehung tiefer hineinführt (`figur.gd:2137–2139`). Grak bleibt mit dem Rumpf zum
Weg stehen. Ein Bild nach der Messung springt er an anderer Stelle in einem Bild 117° zu merc (siehe Fund).

**SLUGS:** Die Schnecke steht still, der Held tritt bis 0,62 m an sie heran. Sie dreht in Ruhe (`_face_sanft`) zu ihm, bleibt bei 52°
stehen: die weitere Drehung führte ihre Kapsel 0,053 m (halb: 0,127 m) in den Helden, jetzt Luft 0,208 m; `figur.gd:1568` verweigert.
Erst ihr eigener Anlauf dreht sie weiter.

**Gemeinsam:** Die Drehung zum Ziel unterbleibt, weil sie den Rumpf in eine andere Figur führt, hier in den Helden. GRAK liegt damit am
Wegende (2065: Zurückdrehen am Ziel), beide in der Drehung in den Nachbarn (1588). Laut Auftrag Beachte 3: Frage, nicht gebaut.

**Alle Fälle derselben Art** (Spur am Rechner, alle 23 Probekämpfe): Heimdrehungen `_turn_home` Seed 7: 1719, davon 19 gekürzt
(gob1 7, grak 3, wolf2 2, je 1 wolf3, grimm, gob3, boar, slugb, slug, hound3); Seed 9: 1954, 15 gekürzt (gob1 6, wolf1 2, gob3 2,
je 1 grak, wolf2, wolf3, boar, skel3). In Ruhe verweigert (`figur.gd:1568`, Bilder): Seed 7 boar 141; Seed 9 wolf1 429, boar 133,
grimm 12, cub2 6, wolf2 1. Der Test misst davon nur die Bilder bei seiner Messung; rot wird er, wenn eine Kürzung dort liegt.

## Fund außerhalb des Auftrags

Grak dreht nach dem Heimweg in einem Bild von 74° auf −43° (117°), Seed 7 GRAK +60°, Bild 190 → 191. Drehtempo-Regel (weich,
Chef 26.11., 16:30) dort gebrochen; Stelle nicht gesucht.

# 2154 Behebung (Elke, 02.12., 05:55), Basis claude/kampf-testbuild 102e06c512

Am Rechner mit Kaufmodellen (`bau_am_rechner.py --cache --laden`, Import), Tests unverändert.

## Rot an 102e06c512

- `GEGNER=GRAK SEED=7 dreh_2065`: „FEHLER 2065 Dreh: GRAK grak () +60° neben der Achse: Rumpf 117° neben merc (Rand 2.87 m,
  nach „setzt ein“, Ziel merc)“, DREH2065 1 Fehler bei 7 Stellungen (dreimal gleich).
- Ganzer Lauf (alle 23 Probekämpfe) diesmal 0 bei 173 (Seed 7) und 0 bei 174 (Seed 9); Benno fand dort 1 bei 173 (GRAK). Ob der
  Grak in der Messung am Wegende steht, hängt im ganzen Lauf von der Last ab: Wiederholrot. Allein läuft er jedes Mal rot.
- SLUGS an 102e06c512 grün (Tritt beiseite aus 1588 in `_face_sanft`).

## Ursache und Stelle

`figur.gd` `_turn_home` (an 102e06c512 Z. 2271–2275): am Ende des Heimwegs wird die Drehung zum Ziel gekürzt, solange eine Lage
den Rumpf tiefer in eine Figur führt; Grak: k = 0, er bleibt mit der Flanke zu merc. Gemessen: die Endlage zu merc ist frei
(Luft 0,44 m), nur der Schwenk streift mit dem breiten Rumpf den Helden (bis 0,31 m). Ein Tritt während der Drehung (wie 1588)
reicht nicht (bis 0,32 m × 1,32: noch 0,26 m tief), weil die Drehung schon im ersten Viertel anstößt; zudem war der Grak schon am
Platz nicht ganz im Bild, so verbot `_im_bild` jeden Tritt.

## Behebung (Entscheid Sokrates 01.12., 20:33)

`_turn_home`: wird gekürzt, sucht `_dreh_tritt` den kleinsten Tritt weg vom Feind, mit dem jede Lage frei bleibt, erst während der
Drehung, sonst ganz vor der Drehung (`erst`); dann dreht er ganz zum Ziel, Drehtempo `_turn_dps()` wie `_turn`, Platz geht mit.
`_dreh_tritt`: Bildprüfung nur, wenn die Drehung ohne Tritt im Bild wäre (nicht schlechter); am Heimweg-Ende auch 0,02/0,03 × Größe.
Aus dem Lauf in den Stand wie `_turn` (wolf_mess_438: im „Rennen“ ragte der Wolf beim Tritt 0,07 m in den Nachbarn).
`DREH_MAX`, `KONTAKT_M`, Drehtempo, Tests, Seeds unverändert.

## Danach (Spitze dieses Zweigs)

- `GEGNER=GRAK SEED=7 dreh_2065`: „DREH grak heim gekürzt k 0.000, Tritt beiseite: 0.37 m erst“, 0 Fehler bei 7.
- `dreh_2065` alle 23 Probekämpfe, 23 Figurarten: Seed 7 0 Fehler bei 173, Seed 9 0 bei 175.
- Gekürzte Heimdrehungen (SCHAU_DREH): Seed 7 28 (gob1 7, gob2 2, gob3, hound3, krogg 10, wolf1 4, wolf2, wolf3 2), alle mit Tritt;
  Seed 9 25 (boar, gob1 5, gob2 7, gob3 2, grak, krogg 2, skel3, wolf1 4, wolf2 2), 4 ohne Tritt (gob2, k 0 bzw. 0,25): offen.
- Liste Beachte 4, alt (102e06c512) | neu: dreh_1072 F 0|0, Seed 7 0|0, Seed 9 1|1 (SLUGS 88°, bekannt); wege_15894 0|0;
  drehen_15894 11|11 FEHLER; reihe_1305 0/0|0/0; tausch_1041 0|0; rand_2071 0|0; biss_2071 0|0;
  wolf_mess_438 Befunde 1|2: neu dazu „439 Bild 2100: FIGHTER/wolf3 rückt 0.82 m nach einem Tod ohne neuen Platz“.
  Diesen Gang macht wolf3 an 102e06c512 genauso (Spur Bild 2100–2128, Platz (1, 0) unverändert); dort zählt der Test ihn nicht,
  weil der Platz seit Bild 1987 als offen gilt; neu schließt ein Tritt von 0,03 m bei Bild 2020 den offenen Platz.
- tools/t logik: alt 199 gut, 3 rot (nur lyra_635 gesichert); neu 201 gut, 1 rot (wolf_mess_438, s. o.).
- Bild: `docs/entwurf/2154-grak-alt-neu.png` (alt 102e06c512, neu a9531fe4b5, Spielcode wie 96a82b2226; Grak +60° Seed 7, Spielkamera 540 × 1170, Ring um Grak; der im Test verborgene Söldner nur fürs Bild sichtbar). Einzeln 2154-grak-alt.png, 2154-grak-neu.png. Bildlauf neu: BILD2154 und DREH2065 0 Fehler bei 7.

## Nachtrag nach nein Fritz 06:10 (Elke, 02.12., 06:15)

Jede Art allein (`GEGNER=<Art>`, Seed 7 und 9, 46 Läufe je Stand, mit Kaufmodellen):
- 102e06c512: 4 Fehler: GRAK 7 (117° neben merc), GOBLINS 9 gob1 (61° neben hero, Rand −0,05 m), SCOUTS 9 gob1 (138° neben merc,
  Rand 2,33 m), SLUGS 7 slug (52° neben hero, Rand 0,61 m).
- 754ee9d578: 3 Fehler: GOBLINS 9, SCOUTS 9, SLUGS 7 wie oben; GRAK behoben. Im Lauf aller Arten zusammen tauchen sie nicht auf.
- Heimdrehungen ohne Tritt (neu): GOBLINS 9 gob1 k 0,125; SLUGS 7 slug k 0,5; KOBOLDS 9 gob2 viermal (k 0; 0; 0; 0,25).
  Gründe je Richtung (SCHAU_TRITT, nicht committet): gob2 steckt schon 0,38–0,43 m (zweimal) bzw. 0,08 m in einer Figur, jeder Tritt
  weg vom Feind bleibt tiefer als jetzt, die übrigen Richtungen gehen näher an den Feind; slug: Luft unter PLATZ_LUFT 0,10 m
  oder näher am Feind oder nicht im Bild. SCOUTS 9 hat keine gekürzte Heimdrehung: andere Ursache, nicht gesucht.

## Nachtrag Grak-Sprung neu (Dana, 02.12., 08:25), nach „Beleg fehlt“ Fritz 07:47

Am Rechner mit Kaufmodellen an der Spitze 0b6fa147b8 (Spielcode wie Lauf 635), kein neuer Code, kein Lauf. Spur je Bild:
`GEGNER=GRAK SEED=7 SCHAU_DREH=1`, `dreh_2065.gd` plus Ausgabe des Gierwinkels je Bild, nach der Messung +60° 1,5 s Halt
(Spurskript nicht committet). Auszug Bild 505–574: `docs/entwurf/2154-spur-grak.txt`.

- Ankunft am Heimweg-Ende Bild 511 („DREH grak Bild 511 heim gekürzt k 0.000, Tritt beiseite: 0.37 m erst“).
- Bild 512–521 Tritt beiseite, Rumpf bleibt 74°; Bild 522–529 Drehung 74° → −44,3° in 8 Bildern, je Bild 15,0° (zuletzt 13,4°).
- Bild 530 zurück auf −37,1° (7,2°), dann Ruhe bis 565, Bild 566–574 je 0,6–0,8° weiter zu −43,7°.
- Größter Schritt je Bild von Ankunft bis 1 s danach (511–541): 15,0° bei Bild 522; über den ganzen Lauf (7 Stellungen) 15,0°.
  Das ist `_turn_dps()` = `TURN_DPS` 450°/s bei 30 Bildern/s (`figur.gd:2126`, unverändert). Alt: 117° in einem Bild (Bild 190 → 191).
- Messung dabei: „GRAK grak +60°: Rumpf 1° neben merc (Rand 2.55 m, nach „setzt ein“)“, DREH2065 0 Fehler bei 7.
- Seed 9 zum Vergleich: 0 Fehler bei 8, größter Schritt 15,0° (Bild 957, Heimdrehung k 0,75 mit Tritt 0,11 m).

Fund außerhalb (nur Auskunft): Bild 529 → 530 dreht der Grak nach dem Ende der Drehung 7,2° zurück und erst ab Bild 566 langsam
wieder hin (Ruhedrehung). Ursache nicht gesucht.
