# 709 Schritt 2: kein Treffer ohne Treffpunkt, Beleg (Kampf/Ida, 01.12., 15:10)

Zweig `claude/kampf-709b`, Code-Commit **27de87cade** (Messung, Gruppentests und alte Tests an diesem Stand; `treffen_709.gd`
gleich 5857abb14b, Diff leer). Kaufmodelle am Rechner (`bau_am_rechner.py --cache --laden`, Kaufrepo 0010f9a, Exit 0).
Auswertung: `docs/entwurf/709-auswertung.py` (Zählweise wie 08:28; Summen 08:28 damit nachgerechnet: Luft 722 = 502+143+2+28+47).

**Urteil: Halt (nicht halbiert).** Luft beim Biss 254 → 21 (Marke 127: halbiert ja), beim Heldenhieb 274 → 174 (Marke 137:
halbiert nein). Dazu greifen Fledermaus, Riesenegel, Hundertfüßer, Säureschnecke, Spinne und Jungwolf in 276 Kämpfen nie oder
fast nie an (Befund 3).

## (a) Würfelstellen eines Nahtreffers in `godot/regeln/` (4)

| Stelle | Angreifer | fragt |
|---|---|---|
| `mars.gd:2716` `_brs_waffe` (BrsKampf.schlag) | Held, Söldner (Angriff, Kampfhandlungen, Gegenstoß Auf Abstand, Gegenschlag nach perfektem Ring) | ja, `:2704` (nur nah) |
| `mars.gd:2938` `_brs_auf_held`, nur aus `_strike` | jeder Gegner: Biss, Hieb, Tierausfall, Sprung, Einkreisen, Durchbrechen, Flanke | ja: `_strike` `:2104` (Schildwall-Ziel `:2111`), vor dem Ring `_foe_turn` `:2012`, `_lineup_attack` `:2067`, `:2095` |
| `kerbe.gd:738` `held_schlag` | Held, Söldner (Kerben, im Spiel aus) | ja, `:727` (ohne Funkenpfeil, ohne Fernwaffe) |
| `kerbe.gd:797` `auf_held` | Gegner (Kerben) | ja, `:772` |

`mars.gd:1132`, `:1156` sind Schätzungen der Automatik (kein Wurf), `:2758` ist der Zauber.

## (b) Die eine Frage

`mars.gd:2032` `_trifft(f, t)`: ohne Bild (`treffpunkt_frage` leer) oder im Schnellkampf ja, sonst fragt sie das Bild; nein: kein
Wurf, Zeile „wartet“ (`MSG72_WAITS`, vorhandene Zeile von „Warten“). Der Nahkämpfer der Gegner, der von hinten nach vorn tauscht
(863), wird mit den Plätzen danach gefragt. `kampfort.gd:1231` `_frage_treffpunkt`: Takt in `beats` wie der Ring, Semaphor,
Antwort `:1243`, wenn alle früheren Takte gespielt sind. `figur.gd:2990` `treffpunkt_da`: derselbe Weg wie `strike`
(Kaufheld `_held_schlag`, Gegnerhieb `_hieb`, Biss `_biss_frage` `:3018`, Ausfall `_ausfall` `:3175`, aus `strike` gelöst), nur
geplant, kein Zufall; ja nur, wenn Treffer- und Fehlwurfplatz da sind (sonst Würfelzeile ohne Biss nach Fehlwurf, wolf_mess_438).
`waited` wird nicht gesetzt (kein Ducken wie beim Warten).

Wie andere Spiele: Unreal-Gemeinschaftsanleitung „Melee Trace – Unreal Engine 5.5“ (Forum Epic, 01.12.2024,
forums.unrealengine.com/t/2161333): Treffer zählen nur, wenn die Waffe im Zeitfenster eines Animations-Ereignisses das Ziel
berührt. Passt: entschieden wird am Bild, nicht vorher; hier fragt die Regel das Bild vor dem Wurf statt den Wurf zu verwerfen.

## (f) Messung: 276 Kämpfe (Seeds 7, 1, 2 je 92), alle gelaufen

Ende 149 gewonnen, 9 verloren, 118 offen (08:28: 150/23/103).

| | 19:12 | 08:28 | neu |
|---|---|---|---|
| Treffer | 1787 | 1770 | 1274 |
| Luft | 719 | 722 | 232 |
| zu tief | 35 | 24 | 25 |
| ruhe | 104 | 502 | 5 |
| platz ohne Reichweite | 299 | 143 | 157 |
| am Schild | 71 | 2 | 3 |
| blick | 85 | 28 | 33 |
| ohnewaffe | 159 | 47 | 34 |

| Weg (Luft) | 19:12 | 08:28 | neu | ohne ruhe 19:12 / 08:28 / neu |
|---|---|---|---|---|
| Biss / Tierausfall | 254 | 319 | **21** | 223 / 22 / 19 |
| Heldenhieb (Held + Söldner) | 274 | 225 | **174** | 201 / 149 / 172 |
| Gegnerhieb | 190 | 178 | 37 | 190 / 49 / 36 |

Test selbst: 415 + 419 + 440 Treffer, 88 + 84 + 88 Befunde (Luft und zu tief; Auswertung 257, Rundung mm).

**Halt-Rechnung:** Biss 21 ≤ 127: halbiert ja. Heldenhieb 174 > 137: halbiert nein.

Je Angreifer (neu): merc 467/114, hero 322/60, skel 35/34, boar 15/15, wolf 116/6, grak 21/2, gob 237/1 (23 zu tief), grimm 12,
krogg 24, slug 15, hound 7, rat 3 ohne Luft. Ohne Treffer: bat (08:28: 34), spider (18), slugb (18), centipede (5), cub (4),
leech (4); hound 81 → 7.

## (e) Heldenhieb ohne ruhe nach Gruppe (172)

| Gruppe | Zahl | Ursache (Datei:Zeile an 27de87cade) |
|---|---|---|
| platz ohne Reichweite | 136 (Ziele: Wolf 49, Wiedergänger 17, Fledermaus 17, Goblin 12, Grimmzahn 11, übrige 30; Lücke Median 0,11 m, größte 0,32) | Beispiel WOLVES/CLERIC S7 B667 merc → wolf2 0,17 m: die Frage plante SS_SwordAttack1 (Stand 2,96), der Hieb würfelt SS_SwordAttack3 (Stand 2,54, Aufschlag 0,95 s, `figur.gd:3335` `randi`); der Plan gilt für das stehende Ziel, beim Aufschlag liegt der Wolf in „Hocke“ (Ansage Anspringen), Plan `_hieb_plan_merk` `figur.gd:4270`. Nicht zwischen zwei Bildern: mit 120 Bildern/s ist die Lücke 0,30 m. Zielhaltung im Hieb: nicht Schritt 2 |
| blick | 33 (Spinne 11, Egel 9, Schnecke 5, Hundertfüßer 5, übrige 3) | gegen niedrige Ziele tritt der Held seitlich, damit die Klinge die Mitte trifft (595, `figur.gd:3361`, `:3401`); der Blick weicht dabei über 10° ab |
| am Schild | 3 (Goblins, SS_SwordAttack2, 0,06–0,07 m) | nicht untersucht |
| zu tief | 0 | – |

## (c, d) Tests am Commit 27de87cade

| Test | origin/main a3bc823607 | 27de87cade |
|---|---|---|
| `GRUPPE=ruhe GEGNER=GRABHUNDE KLASSEN=FIGHTER SEED=2` | – | exit 0, 0 Treffer der Gruppe (08:28 rot, 6) |
| Gegenprobe `GRUPPE=ruhe GEGNER=RATTE KLASSEN=ROGUE SEED=1` | – | exit 0 |
| `GRUPPE=blick GEGNER=GOBLINS KLASSEN=WIZARD SEED=1`, `GRUPPE=platz GEGNER=GRABHUNDE KLASSEN=FIGHTER SEED=2` | – | exit 0, exit 0 (2 Treffer, 0 Luft) |
| Gegenproben `blick`, `platz` RATTE ROGUE 1 | – | exit 0, exit 0 |
| `GRUPPE=ohnewaffe GEGNER=SKELETONS KLASSEN=CLERIC SEED=1` (offen aus Schritt 1) | – | exit 1, 5 Befunde, 0,06–0,08 m |
| `wolf_mess_438` | 1 Befund (CLERIC wolf3 Unterarm 0,05 m, 66,8 s); 0 Würfelzeilen ohne Biss | 1 Befund: FIGHTER wolf3 round_shield 0,14 m ab 13,6 s (Schild im Wolf), Durchdringung Biss 0,14 m ab Bild 408; CLERIC wolf3 Unterarm 0,04 m; **0 Würfelzeilen ohne Biss** |
| `wege_15894` | 1 Fehler (GRABHUNDE stur 1); GRAK „kein Angriff“ | 1 Fehler (GRAK quer 1); **WOLVES hinten 0**; GRABHUNDE „kein Angriff“ |
| `dreh_1072` Flanke / Seed 7 / Seed 9 | exit 0 / 2 / 3 | exit 0 / 1 / 0 |
| `kerbe_930` | – | 67 gut, 0 falsch |
| `kerbe_rechnung_930` (glut2 N=1000) | exit 1, 53 Abweichungen | exit 1, 53 Abweichungen, Ausgabe zeilengleich (ohne Bild würfelt alles wie origin/main) |
| `tools/t logik` ohne Kaufmodelle | – (Schritt 1: 198 gut) | 197 gut, 1 rot: `wege_15894` GRAK durch 1, SPIDER rücken 3 (Befund 1) |

**Wölfe hinten:** an 27de87cade 0 (vorher 1 an 56fbcab5d1); kein eigener roter Commit, die Frage hat es mit behoben.

**Schild im Wolf (rot, Ursache):** an 27de87cade rot (`wolf_mess_438`, Ausgabe oben). Ursache: Fehlwurf am Kämpfer, der Held pariert
(`kampfort.gd:1562`, SS_ParryLeft, 406.2), der Plan des Bisses hält nur BISS_LUFT vor dem ruhenden Schild und lässt am Schild
ABWEHR_VOR weg (`figur.gd:2429`, Variante a 25.11.: „der Schild fährt beim Treffer nicht vor“); die Parade schiebt den Schild
0,14 m in den Kopf. Versuch ABWEHR_VOR beim Fehlwurf auch am Schild: 0,12 m, nicht behoben, zurückgenommen. Ursache liegt im Weg
der Parade (Abwehr 1627), nicht in Treffpunkt und Würfeln: Frage.

## Befunde außerhalb des Auftrags (nicht behoben)

1. Ohne die Frage hielt der Kampf in `wege_15894` GRAK und SPIDER nach dem ersten Ring an (Meldungen enden bei 4,9 s bzw. 12,3 s,
   „kein Angriff“). Mit der Frage läuft er weiter und zeigt neue Fehler: ohne Kaufmodelle GRAK durch 1 (Held und Söldner tauschen
   bei „bricht durch und stößt … nach hinten“ die Reihe durch einander, Bild 16,3 s, beide an derselben Stelle) und SPIDER rücken 3
   (Spinne geht nach dem Netz zurück, 92° vom Helden weg); mit Kaufmodellen GRAK quer 1.
2. `tools/t logik` dauert am Rechner 13 min, nicht 2 min.
3. Wer nie einen Treffpunkt findet, greift nie an (Plan Treffer schon leer, `SCHAU_709`): Fledermaus und Egel in jeder Frage nein.
