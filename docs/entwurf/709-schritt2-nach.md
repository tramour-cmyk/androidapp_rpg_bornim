# 709 Schritt 2, Nachbesserung nach Entscheid Sokrates 15:50 (Kampf/Paula, 01.12., 16:40)

Zweig `claude/kampf-709b`, Code unverändert **27de87cade** (kein neuer Spielcode-Commit). Kaufmodelle am Rechner
(`bau_am_rechner.py --cache --laden`, Exit 0, Cache-Treffer aller Blöcke). Halt: Frage an Sokrates (unten).

## (2) `wege_15894` rot: 709 deckt auf, schafft nicht

Ohne Kaufmodelle, `--fixed-fps 30`, `WEGE_LOG=1`:

| Stand | GRAK | SPIDER | Summe |
|---|---|---|---|
| origin/main | 0 Befunde, „kein Angriff“ | 0 Befunde | 0 Fehler |
| 27de87cade | durch 1 (14,3 s merc in hero, Mitte 0,00 m) | rücken 3 (14,8 / 16,2 / 17,2 s, ±92°) | 2 Fehler |
| origin/main, Test beantwortet offenen Ring mit „gut“ (nur Messlauf, nicht im Code) | **durch 1** (14,3 s, gleiche Stelle (-1,27; -1,40)) | **rücken 3** (14,5 / 15,9 / 16,9 s, ±92°) | 2 Fehler |

Ursache des Unterschieds: an origin/main steht der Regelfaden schon bei Bild 0 am Ring (`mars.gd` `_foe_turn` → `_ring`,
`kampfort.gd:1219` Takt `ring`), bevor der Test die Gruppe auf `auto` setzt (`wege_15894.gd:88–91`); keiner tippt, der Kampf
steht (Takt-Ausgabe: Ring GRAK bei Engine-Bild 425 gestellt, beantwortet erst bei 846 nach Ende des Kampfs im Test). An 27de87cade wartet der Regelfaden
vorher auf die Frage nach dem Treffpunkt (`mars.gd:2012`); bis das Bild antwortet, ist `auto` gesetzt, der Ring entfällt
(`_piloted(t) or t.auto` → GOOD), der Kampf läuft weiter. Die Fehler selbst entstehen ohne 709 genauso: **aufgedeckt, kein Bau**.
Offen außerhalb 709: der Test beantwortet keinen Ring (Lücke im Test, Wege 1589.4).

## (1) Tiere ohne Treffpunkt: Ursache je Art (Datei:Zeile an 27de87cade)

Gemessen mit Kaufmodellen, Plan geradeaus gegen FIGHTER (Schild, Klinge), `hieb_plan` [Stand, t, Zähne erreichen ab, Körper frei ab]:

| Art | Ursache | Datei:Zeile |
|---|---|---|
| Riesenegel | Knochen heißen `Bone003 … Bone008`, keiner passt zu `BISS_TEILE` → Mund leer, Zähne erreichen nie (0,00) | `figur.gd:4015`, `:4060–4069` |
| Riesenspinne | Kiefer heißen `chelicere_*`, `mandibul_*` (nicht in `BISS_TEILE`) → Mund leer; mit Kiefer: die Vorderbeine (`leg_R_0_c/d`) liegen beim Zahnkontakt 0,06 m im Helden (Zähne 0,75, Körper frei erst 0,90) | `figur.gd:4015`, `:4070`, `:4321` |
| Hundertfüßer | Mund = Fühler (`CATHeadLA/RA`, „head“); das vorderste Beinpaar (`CATHub9RLeg3`) liegt beim Zahnkontakt 0,08 m im Helden (0,79 gegen 0,89) | `figur.gd:4070`, `:4321` |
| Fledermaus | kein „Gehen“ → Ausfall (`:3226`); beim Zahnkontakt hat die Brust 0,02 m Luft, verlangt `BISS_LUFT` 0,05 (Zähne 0,41, Körper frei 0,46; mit Schild 0,96); Flügel 0,00 | `figur.gd:3295`, `:4321`, `:4254` |
| Säureschnecke | Zunge muss vor Schild und Klinge bleiben (Waffe gegen Hindernis), obwohl sie nach 595 darüber an den Leib schnellt (mit FIGHTER 2,19 gegen 2,49) | `figur.gd:4321`, `:2419`, `:3226` |
| Jungwolf | Plan geradeaus passt (0,86/0,86); der Bissplatz scheitert am Umriss: der ganze Umriss (mit Kopf) liegt 0,34 m im Umriss des Ziels, weil der Jungwolf mit 0,83 m über `BISS_KLEIN_M` 0,7 liegt und nicht als klein zählt | `figur.gd:2597`, `:3298`, `:2623` |
| Grabhund | Vorderbeine (`UpperArm`) beim Zahnkontakt 0,04 m (< 0,05); mit Schild geradeaus Körper frei erst 1,91 gegen Zähne 1,16 (7 Treffer statt 81) | `figur.gd:4070`, `:4321` |
| Riesenegel (nach Mund) | mit Mund aus den vordersten Knochen: Plan geradeaus 0,48/0,48, Bissplatz scheitert wie Jungwolf (Umriss −0,16 m, Heimweg −0,06 m) | `figur.gd:2597`, `:4120` |

Versuch (nicht committet, Patch nur am Rechner): Mund = Knochen nach Namen (dazu `mandib`, `chelicer`), sonst die vordersten;
Glieder (nicht auf dem Weg Wurzel → Mund) dürfen berühren, nicht eindringen; Zunge über Schild (595). Seed 7, vier Klassen,
Treffer je Angreifer: Schnecke 9, Schnecke B 3 (vorher 0); Fledermaus, Egel, Hundertfüßer, Spinne, Jungwolf, Grabhund weiter 0.
Allein die Zunge (595) ist eine vorhandene Regel; alles Übrige ändert Grenzen des Plans (`BISS_LUFT`, Umriss, Glieder).

## Zu entscheiden (Frage an Sokrates)

1. Glieder: dürfen Beine und Flügel beim Biss in den Körper des Ziels fahren (Spinne 0,06 m, Hundertfüßer 0,08 m, Grabhund-Bein
   0,04 statt 0,05 Luft, Fledermaus-Brust 0,02 statt 0,05)? Ohne das finden diese Arten geradeaus keinen Treffpunkt.
2. Umriss: zählt beim Bissplatz kleiner und niedriger Tiere (Egel, Jungwolf) der Kreis des Ziels oder sein Körper (Beine)?
3. Nur die Zunge (595) bauen? Behebt Schnecke, keine der übrigen fünf Arten.

Nicht hier (Entscheid 15:50 (3), (4)): Heldenhieb (Schritt 3), Schild bei Parade, ohnewaffe SKELETONS CLERIC.
