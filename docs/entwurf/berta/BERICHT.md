# Warum Kleidung und Ausrüstung nur am Normalkörper sitzen

**Berta** [12.12., 21:35] · Fassung 3 mit Textrunde und Nachtrag Frau und Elf, nach drei unabhängigen Prüfungen und den Chefworten vom 12.12., 21:05, 21:09 und 21:10 · Ursachenanalyse nach Auftrag `sokrates/berta-auftrag.md` · nur gemessen, nichts behoben · Zweig `claude/project-thread-21iw66`

Gemessen am grünen Stand von Cäsar (Lauf 48999907991; Blöcke figur 5a194b37, klassen 6e26b3d1, leute 42e7ca6b, kampf aece2360, dorf e15722b8; Dateien per Prüfsumme gegen den Zweig geprüft). Messwerkzeug: `godot/tests/passform_mess.gd` (ein Werkzeug für alle Familien, kein Test). Jede Zahl steht in einem Protokoll unter `docs/entwurf/berta/`.

## Das Ergebnis in sechs Sätzen

1. **Es gibt keinen gemeinsamen Bezug zwischen Körper und Kleid.** Ein Stück kommt über zwei Ketten und drei Einzelwege an den Körper (Stufe 1), jeder Schritt mit eigenen festen Metern. Dasselbe Stück sitzt je Weg anders, und jeder Flicken an einem Weg verschiebt die anderen.
2. **Andere Völker bekommen kein angepasstes Kleid, sondern ein gedehntes.** Das Kettenhemd des Zwergs ist das Menschenhemd, 1,41-fach quer und 0,84-fach längs gezogen.
3. **Die Statur verschlechtert den Sitz messbar, der Mechanismus ist nur zum Teil geklärt.** Belegt ist: Rechnungen im Spiel (Rückenschild) kennen die Statur gar nicht. Warum Ärmel und Umhang bei „kräftig“ stärker ineinander geraten, ist offen (eine Vermutung geprüft, sie erklärt nur einen kleinen Teil).
4. **Der Rückenschild sitzt in der Bahn des Ellbogens.** Beim Rennen stecken beim Menschen 1142 Ecken bis 12,8 cm im Schild, beim Menschen rund 95 % davon vom Arm (Hügelvolk 84 %). Angelegt wird er nur im Stehen.
5. **Der Umhang folgt dem Arm nicht; der Ärmel schwingt hinein.** Das ist in jeder Figur der größte Einzelposten (Mensch 1523 von 3704).
6. **Geprüft wird nur der Mensch in Normalstatur in Ruhe.** Alle anderen Körper und Bewegungen hat kein Test je gesehen.

Der Rat in einem Satz: **Für den Helden eine einzige Kette (ein Bezugskörper, eine Bindung, Lagen und Halterungen als Daten, alles im Bau gebacken), in Stufen, bei denen jede Stufe bleibt; für NPCs und Monster nur einmal bauen und mit einem Prüflauf über alle Bewegungen abnehmen** (Abschnitte „Der eine Weg für den Helden“ und „Neue Gegner und NPCs“). Am Handy kostet das keine Rechenzeit, weil zur Laufzeit nur fertige Netze laufen.

Grenze der Messung: Gezählt werden Ecken, die zwischen 0,5 und 3 cm durch die Lage darüber stechen (`durchstich_1631.gd:17–18`). Tiefere Durchstiche zählt „durch“ nicht; sie stecken zum Teil in „Zug“ (gezogene Dreiecke) und bei starren Teilen in der Tiefe in cm. Die Summen sind also eher zu klein als zu groß. Seit Fassung 3 zählt das Werkzeug zusätzlich „tiefer“ (3 bis 10 cm); diese Zahl ist eine obere Schranke, weil der Strahl bei dünnen Teilen die Gegenseite treffen kann (die größte Tiefe ist immer genau die Grenze von 10 cm).

Kennzeichnung im ganzen Bericht: **gemessen** (Zahl mit Protokoll), **gelesen** (Datei:Zeile), **gefolgert** (Schluss daraus), **offen** (nicht belegt).
## Stufe 1: Bauzeit oder Spielzeit?

**Alles wird im Bau vorgerechnet. Das Spiel verformt zur Laufzeit nichts frei.** (gelesen und am gebauten Modell geprüft)

| Was variiert | Wie | Wo |
|---|---|---|
| Volk | Je Volk × Tracht × Geschlecht eine eigene Datei `held_<VOLK>_<TRACHT>_<G>.bin`. Der Körper des Menschen wird über Knochenmaße umgebaut, die Kleidung wird mitgezogen. Ziele: Mensch 1,75 m; Zwerg 1,35 m, 1,35-fach breit; Hügelvolk 1,05 m, 1,15-fach; Orkstämmiger 1,85 m, 1,12-fach. | `tools/blender348/v3/held_voelker.py`, `voelker.py` (ZIELE) |
| Statur | Zwei Formschlüssel an jedem Netz: `statur_schlank` (0,85) und `statur_kraeftig` (1,2). Das Spiel setzt sie nur auf 0 oder 1, also drei Stufen. Jeder Zwischenwert wäre technisch möglich, einen Regler gibt es nicht. | `held_klassen.py:69, :522`; `godot/skripte/heldfigur.gd:23, :569–580` |
| Größe der Leute | gleichmäßiges Skalieren der ganzen Figur; Statur der Leute fest im Bau (0,84 / 1,0 / 1,2 / Zwerg 1,5) | `heldfigur.gd:2237`; `held3.py` (BW) |
| Schrankteile (Kettenhemd, Umhang, Kapuze als Gegenstand), Haare | für den Menschen gebaut, im Spiel je Knochen mit einer Abbildung an den Volkskörper gebunden | `held-klassen.json` „voelker“; `heldfigur.gd` kleide |
| Schild, Waffen | starr an einem Knochen; Lage wird beim Anlegen einmal gerechnet | `heldfigur.gd:923` bewaffne; `halt.gd`; `kampf/figur.gd:905` |

Folge: Ein Kleid kommt über **zwei Ketten und drei Einzelwege** an den Körper. Die Schritte einer Kette laufen hintereinander, die Ketten und Einzelwege kennen einander nicht:

- **Kette Tracht:** Kauftracht am Menschen → `statur()` rechnet die Statur-Schlüssel (`held_klassen.py:736`, ein Aufruf für alle Netze der Tracht, Gewichte gemeinsam geglättet) → für jedes Volk wird das Ergebnis samt Schlüsseln über Knochenmaße umgebaut (`held_voelker.py:206–255`: knochen_formen, lose Teile nachziehen, auf Größe, `volk_tracht.sitz`). Die Statur wird für das Volk nicht neu gerechnet; nur der Orkkörper bekommt einen eigenen Aufruf für Kopf und Leib (`:193`), ohne die Kleidung.
- **Kette Schrankteil (Gegenstand):** eigener Bau am Menschen mit eigenem `statur()`-Aufruf (`held_klassen.py:1297`, andere Nachbarn beim Glätten als in der Tracht) → im Spiel je Knochen über eine Abbildung an den Volkskörper gebunden. Diese Kette kennt das Nachziehen loser Teile und den Sitz der Volkskette nicht.
- **Einzelweg Leute:** eigene Kleidung aus held3 auf den Kaufkörper (`kauf_kleid.py`).
- **Einzelweg MakeHuman-Stück** (`kleid_mh.py`).
- **Einzelweg Halterungen** in Godot (Schild, Waffe).

Was geprüft wird: `godot/tests/durchstich_1631.gd` misst den Helden nur als Menschen, Statur normal, nur in Ruhebewegungen (Zeile 49–65). Für Zwerg, Hügelvolk, Orkstämmigen, schlank und kräftig, Gehen und Rennen gibt es keinen Durchstich-Test. Die Fehler dort hat bisher nur der Chef am Handy gesehen.
## Stufe 2: Baut der Bau gleichbleibend?

Jeder Schritt lief zweimal auf derselben Eingabe am Rechner (Blender 5.2.3 als Modul), Vergleich Byte für Byte (`cmp`), Protokolle in `docs/entwurf/berta/` (`stufeA.sh`, `stufeB.sh`, `hash*.txt`, `abst.py`).

| Schritt | zweimal gleich? | Befund |
|---|---|---|
| tex.py | ja | Bilder byte-gleich |
| held3.py | **nein** | UV-Kugeln (Sphere bis Sphere.010, Buckel, Schließe): gleiche Ecken, andere Flächenreihenfolge und UV je Lauf. Bekannt (Zacharias cff486b, nicht auf main; Cäsar). |
| rig.py / geruest.py | ja | auf demselben held3-Ergebnis: held.glb, held-albedo.png, teile.json, held-info.json, gelenke.json byte-gleich |
| held_klassen.py mit kauf_kleid.py (Wachtracht Mann) | **nein** | auf demselben rig-Ergebnis: `held_WACHE_M.glb` drei Läufe, drei Dateien (7 560 788, 7 558 208, 7 563 968 Byte). Nur das Netz „Kleid“ weicht ab: gleiche Zahl Ecken und Flächen, andere Reihenfolge, Abweichung höchstens eine Ecke um 0,3 mm (Schulter, Höhe 1,52 m). Körper, Stiefel, Augen, Haare gleich. Die Form ist also praktisch gleich, die Datei nicht. |
| held_voelker.py (Zwerg, Hügelvolk) | ja | auf demselben Menschenmodell byte-gleich |
| Messung in Godot (passform_mess.gd) | ja | drei Läufe, identische Zeilen |

Folgen (gefolgert): Der Heldenbau ist an zwei Stellen nicht gleichbleibend, held3 (bekannt) und der Kleiderbau (neu, klein). Solange das so ist, kippt jeder knappe Test zufällig; eine Messung „vorher/nachher“ über zwei Bauten ist nur über der Streuung des Baus belastbar. Wo im Kleiderbau die Reihenfolge entsteht, ist nicht eingegrenzt (offen, an Cäsar).

Wackeltests (nur gezählt, nicht einzeln geprüft): 594 Testskripte, davon 72 mit `create_timer`, 81 mit `get_ticks`, 5 mit Zufall ohne festen Startwert. Frisch geladene Quellen im Bau: sechs Quaternius-Pakete (cc0_laden.sh), numpy und pillow ohne feste Fassung, mesa per apt (gemeldet 12.12., Cäsar legt fest).
## Stufe 3: Wie andere es lösen (Recherche 12.12.; Quellen als Links, selbst gelesen)

| Wer | Wie das Kleid zum Körper kommt | Was mit dem Darunter geschieht | Quelle |
|---|---|---|---|
| MakeHuman / MPFB | Jede Ecke des Kleids ist an 1 oder 3 Ecken des Grundkörpers gebunden (Lage im Dreieck plus Abstand, dazu Maßstab je Achse aus Körpermaßen). Ändert sich der Körper, wird das Kleid neu ausgerechnet, nicht gedehnt. | Jedes Kleid bringt eine Liste von Körperflächen mit, die unter ihm wegfallen („Delete-Gruppen“). | [Kleider, Haare, Körperteile](https://static.makehumancommunity.org/mpfb/docs/assets/concept_clothes_hair_bodyparts.html), [Delete-Gruppen](https://static.makehumancommunity.org/assets/creatingassets/makeclothes/makeclothes_deletegroups.html), [Dateiformate](https://static.makehumancommunity.org/oldsite/documentation/file_formats_and_extensions.html) |
| Roblox, geschichtete Kleidung | Jedes Kleid hat einen inneren und einen äußeren Käfig mit der festen Netzordnung des Körpers. Der innere Käfig wird auf den Körper (oder den äußeren Käfig der Lage darunter) gelegt, das Kleid folgt. So passen beliebige Kleider auf beliebige Körper, auch in Lagen. | Lagen stapeln sich über die Käfige; Durchstiche bleiben möglich und werden dort offen als Schwäche diskutiert. | [Geschichtete Kleidung](https://create.roblox.com/docs/avatar/layered-accessories), [Käfige](https://create.roblox.com/docs/art/accessories/caging-best-practices), [Technik-Beitrag](https://blog.roblox.com/?p=41047) |
| Unreal: Mutable und MetaHuman-Kleidung | Kleid wird an einem Quellkörper gebaut; beim Zusammensetzen wird es über das Paar Quellkörper und Zielkörper umgeformt („Reshape“, Größenanpassung der Outfit-Assets). Alles wird je Figur einmal gebacken, zur Laufzeit läuft nur das fertige Netz. | Verdeckte Körperteile werden beim Backen entfernt (Masken oder „Remove unseen“), sichtbare Ränder mit Clip-Formen beschnitten. | [Mutable und MetaHuman](https://dev.epicgames.com/documentation/unreal-engine/using-mutable-and-metahumans-in-unreal-engine), [Verdecktes entfernen](https://forums.unrealengine.com/t/tutorial-mutable-remove-unseen-mesh-parts/2135684), [Parametrische Kleidung](https://dev.epicgames.com/documentation/unreal-engine/getting-started-with-parametric-clothing), [Größenanpassung](https://forums.unrealengine.com/t/tutorial-chaos-cloth-outfit-asset-resizing-addendum/2647376) |
| BodySlide / Outfit Studio (Skyrim, Fallout) | Der Referenzkörper trägt alle Regler als Formen; „Conform“ überträgt jede Form vom Körper auf das Kleid. Das Kleid bekommt also dieselben Regler wie der Körper und wird einmal je Einstellung gebacken. | Körper unter dem Kleid wird je Outfit gelöscht oder per Maske ausgeblendet. | [Umbau-Anleitung](https://github.com/ousnius/BodySlide-and-Outfit-Studio/wiki/Making-a-new-conversion-reference-%28external-tools%29), [Schritte](https://www.nexusmods.com/fallout4/articles/282) |
| Daz Studio | „Auto-Follow“: Jede Körperform wird beim Laden auf das Kleid projiziert; Problemstellen bekommen handgemachte Korrekturformen. | Körperflächen unter dem Kleid werden ausgeblendet. | [Autogenerierte Formen anpassen](https://docs.daz3d.com/public/publishing/adjust_autogen_morphs/start) |
| World of Warcraft | Wenige Körperbauten; Rüstung je Volk angepasst, teils automatisch, teils von Hand; Körperteile werden in festen Gruppen ein- und ausgeschaltet (Geosets). | Ausblenden in Gruppen statt Formanpassung. | [Blizzard Watch](https://blizzardwatch.com/2023/11/06/hair-under-helmets-ai/) |
| Baldur’s Gate 3 | Rüstung je Körperbau als eigenes Netz; | Körper trägt Maskenfarben je Zone, die Rüstung schaltet die verdeckten Zonen ab. | [VertexColorMaskSlots](https://new.bg3.wiki/wiki/Modding:VertexColorMaskSlots), [Larian zu Rüstungen](https://pcgamer.com/larians-art-director-on-the-outfits-of-baldurs-gate-3-and-why-making-them-fit-matters-but-the-main-thing-is-looking-cool) |
| Blender (Werkzeug für den Bau) | „Surface Deform“ bindet ein Netz an die Oberfläche eines anderen; verformt sich der Körper (auch über Formschlüssel), folgt das Kleid. Das Ergebnis lässt sich als Formschlüssel sichern. | – | [Surface Deform](https://docs.blender.org/manual/en/dev/modeling/modifiers/deform/surface_deform.html) |
| Halterungen (Unreal) | Waffe und Schild hängen an benannten Haltepunkten am Skelett; der Versatz je Körper und je Waffe steht als Datensatz daneben, nicht im Code. Für beidhändige Griffe wird die zweite Hand per IK an die Waffe geführt. | – | [Sockets](https://dev.epicgames.com/documentation/unreal-engine/skeletal-mesh-sockets-in-unreal-engine), [Sockets je Körper](https://forums.unrealengine.com/t/what-is-the-best-way-to-go-about-adding-sockets-that-vary-by-player-model/2718684), [Hand-IK](https://dev.epicgames.com/documentation/unreal-engine/animation-blueprint-hand-ik-retargeting-in-unreal-engine) |
| Godot | Lose Teile (Umhang) über `SpringBoneSimulator3D` mit Kollisionskörpern am Skelett; Formschlüssel kosten Speicher je Netz und Schlüssel. | – | [Kollision](https://docs.godotengine.org/de/4.x/classes/class_springbonecollision3d.html), [Formschlüssel und Speicher](https://forum.godotengine.org/t/extreme-vram-use-for-meshes-with-blendshapes/128808) |

Gemeinsamer Kern aller Lösungen (gefolgert):
1. **Ein Bezugskörper, eine Bindung.** Das Kleid wird einmal an die Oberfläche eines Bezugskörpers gebunden. Jeder andere Körper (Volk, Statur) ist derselbe Körper in anderer Form; das Kleid wird aus der Bindung neu ausgerechnet. Niemand passt dasselbe Stück auf mehreren getrennten Wegen an.
2. **Körper und Kleid bekommen dieselben Formen.** Was den Körper verändert (dick, dünn, Volk), wird auf das Kleid übertragen, nicht getrennt nachgebaut.
3. **Was verdeckt ist, wird ausgeblendet**, als Daten je Kleid (Liste oder Maske), nicht über Abstände in Metern gesucht.
4. **Gebacken wird vorher, zur Laufzeit läuft das fertige Netz.** Das kostet am Handy nichts.
5. **Halterungen sind Daten je Körper und Waffe**, starre Teile hängen am Knochen, der sie in der Bewegung trägt.
## Stufe 4 und 5: Die Ursachen

Messmatrix: 4 Völker × 3 Staturen × 43 Bewegungen, Mann, einmal als Wanderer mit den vier Prüfstücken als Gegenständen (Kapuze, schweres Kettenhemd, Umhang, Rückenschild), einmal in der Wachtracht mit Schild. „durch“ zählt Ecken, die durch die Lage darüber stechen, summiert über alle 43 Bewegungen. Die Völker untereinander sind nur grob vergleichbar (verschiedene Körper); belastbar sind die Vergleiche innerhalb eines Volks und die Gegenproben.

| durch, Summe | Wanderer + 4 Stücke: schlank / normal / kräftig | Wachtracht + Schild: schlank / normal / kräftig |
|---|---|---|
| Mensch | 3419 / 3704 / 4906 | 3529 / 4125 / 5250 |
| Zwerg | 4661 / 4739 / 5778 | 5675 / 5682 / 5554 |
| Hügelvolk | 4577 / 4571 / 4590 | 4826 / 4504 / 4020 |
| Orkstämmiger | 2918 / 3516 / 4606 | 3144 / 3617 / 3960 |

**Hauptmaß je Paar** (Summe über 43 Bewegungen, Statur schlank / normal / kräftig; „A durch B“ heißt: Ecken von A, die in Ruhe unter B liegen, stechen durch B):

| Wanderer mit Gegenständen | Mensch | Zwerg | Hügelvolk | Orkstämmiger |
|---|---|---|---|---|
| Kettenhemd durch Umhang (Netz als Ganzes; dass es der Ärmel ist, ist aus der Gegenprobe mit ruhenden Armen gefolgert) | 1118 / 1523 / 2140 | 1678 / 1589 / 1509 | 2552 / 2427 / 1817 | 823 / 1008 / 1721 |
| Kettenhemd (Beinteil) durch Hose | 917 / 814 / 805 | 806 / 756 / 757 | 619 / 605 / 483 | 257 / 468 / 606 |
| Hemdärmel durch Kettenhemd | – / – / 180 | 505 / 659 / 924 | – / 144 / 632 | – |
| Kapuze durch Umhang | – / 73 / – | 156 / 220 / 406 | – | – / – / 204 |
| Kopf durch Kapuze | – | 204 / 216 / – | – | 180 / 267 / 256 |
| zusätzlich tiefer als 3 cm (obere Schranke) | 18692 / 17526 / 14431 | 14186 / 12278 / 12404 | 11105 / 12061 / 14012 | 11601 / 11228 / 10168 |

| Wachtracht | Mensch | Zwerg | Hügelvolk | Orkstämmiger |
|---|---|---|---|---|
| Kleid durch Umhang (Ärmel gefolgert, wie oben) | 1588 / 2188 / 2822 | 3136 / 2533 / 2162 | 3487 / 3249 / 2921 | 1088 / 1558 / 2218 |
| Hand durch Ärmel | 537 / 664 / 938 | 769 / 859 / 930 | – | 99 / 109 / – |
| Stiefel in sich und gegen Hose | 678 / 713 / 749 | 868 / 1467 / 1645 | 795 / 651 / 578 | 1063 / 1105 / 860 |
| zusätzlich tiefer als 3 cm (obere Schranke) | 7373 / 6473 / 5734 | 5055 / 4910 / 4978 | 7630 / 7081 / 4919 | 5884 / 6203 / 6372 |

„–“ heißt: nicht unter den sechs größten Paaren der Figur. Stiefelzeile: Summe der Paare mit Stiefeln unter den sechs größten.

**Rangfolge aus den Zahlen (Maß „durch“, je Paar):** 1. Kettenhemd oder Kleid gegen Umhang: in jeder Figur der größte Posten, 28 % (Orkstämmiger schlank und normal) bis 72 % (Hügelvolk Wachtracht) der Summe. 2. Stiefel am Zwerg in der Wachtracht (1467 und 1645). 3. Kettenhemd gegen Hose und Hemd (Lagen). 4. Kapuze.
**Getrennt, anderes Maß (Ecken im starren Teil):** der Rückenschild beim Rennen, Mensch 1142, Hügelvolk 589, Orkstämmiger 394, Zwerg 258. Diese Zahl lässt sich nicht mit „durch“ verrechnen; nach Tiefe (bis 12,9 cm) ist es der gröbste sichtbare Fehler.

Protokolle: `docs/entwurf/berta/neu3/wanderer_*.txt`, `wache_*.txt` (mit Paaren und „tiefer“); `neu/` (Stand Fassung 1 und 2, gleiche Summen).

![Rückenschild](tafel_schild.jpg)
![Umhang und Ärmel](tafel_umhang.jpg)
![Kettenhemd je Volk, Kapuze](tafel_kette.jpg)

### Ursache 1: Kein gemeinsamer Bezug, zwei Ketten für dasselbe Stück (Familie Umhang)

**Satz:** Dasselbe Stück wird je nach Herkunft auf einem anderen Weg an den Körper gebracht; die Wege kennen einander nicht.

**Beleg (gemessen):** Derselbe Umhang am Zwerg ist in der Wachtracht 0,878 m breit (Kette Tracht: Volk über Knochenmaße mit Nachziehen loser Teile, `held_voelker.py:88, :101`), als Gegenstand aus dem Schrank 0,989 m (Kette Schrankteil: Knochenabbildung im Spiel). Hügelvolk 0,471 gegen 0,533 m.
**Gegenprobe:** Beim Menschen, wo beide Wege nichts umformen, ist der Umhang auf beiden Wegen gleich: 0,704 m. Beim Orkstämmigen 0,833 gegen 0,833 m. Der Unterschied entsteht also allein durch den Weg.
**Zweite Gegenprobe (Fassung 3, eigener Bau):** Zwerg in der Wachtracht, einmal wie im Bau, einmal ohne das Nachziehen loser Teile (Messprobe `LOSE_AUS`, Vorgabe unverändert): 0,878 m gegen 0,989 m. Ohne Nachziehen ist der Umhang der Tracht also genau so breit wie der Gegenstand. Die 11 cm macht dieser eine Schritt. Für den Orkstämmigen ist das Nachziehen im Code ausgeschaltet (`held_voelker.py:221`, gelesen), darum dort gleich. (`neu3/umhang_vb.txt`, `umhang_vl.txt`) (`neu/dehnung_*.txt`, Bild oben: Zwerg links Wachtracht, rechts Gegenstand)

**Wurzelbehebung:** Jedes Stück genau einmal an einen Bezugskörper binden (Lage jeder Kleid-Ecke relativ zur Körperoberfläche). Volk und Statur sind Formen dieses einen Körpers; das Kleid wird aus der Bindung für jede Form neu ausgerechnet und im Bau gebacken. Tracht und Schrankteil nehmen denselben Weg. Rechenkosten am A56: keine zur Laufzeit (fertige Netze wie heute); Bauzeit länger.

**Wird überflüssig:** `held_voelker.py:88–` (LOSE_R, lose_nachziehen), `volk_tracht.py:35–44` (SITZ, LAGE, DECKT, NAH), die Knochenabbildung für Schrankteile im Spiel (`heldfigur.gd` kleide, „voelker“ in held-klassen.json), `held_klassen.py:1210–1220` (umhang_weiten mit Höhen in festen Metern 0,90 bis 1,60, passt nur zum Menschen).

### Ursache 2: Dehnen statt Anpassen (Familie Kettenhemd, alle Stücke je Volk)

**Satz:** Für andere Völker wird das Menschenstück über die Knochenmaße gezogen; es behält seine Form nicht.

**Beleg (gemessen, Streckung der Dreiecke Mensch → Volk, größte × kleinste Richtung):**

| Stück | Zwerg | Hügelvolk | Orkstämmiger |
|---|---|---|---|
| Kettenhemd | 1,41 × 0,84 (Verhältnis 1,68) | 0,68 × 0,59 (1,15) | 1,15–1,24 × 1,03 (1,11–1,20) |
| Hose | 1,41 × 0,46–0,52 (2,7–3,1) | 1,33–1,35 | 1,13–1,26 |
| Stiefel (Reihenfolge unbelegt) | 1,41 × 0,53 (2,6) | 1,32 | 1,12 |
| Umhang | 1,42–1,45 | 1,19–1,22 | 1,13 |
| Kapuze | 1,02 | 1,01 | 1,01 |

**Beleg der Reihenfolge (Prüfer):** Die Rechnung vergleicht Dreieck für Dreieck; das Werkzeug prüft jetzt, ob beide Dateien dieselben Eckennummern je Dreieck haben (Zeile `PASSREIHE`). Das belegt die gleiche Netzordnung (Topologie), also dass dieselben Dreiecke verglichen werden; die Lage der Ecken ist ja gerade das Gemessene. Für die Schrankteile stimmt die Ordnung vollständig: Kettenhemd 8436 von 8436, Umhang 3748 von 3748, Kapuze 2136 von 2136, Hose 1112 von 1112; Wachtracht-Hose 3318 von 3318. Für das Kleid der Wachtracht (786 von 8436) und die Stiefel (2101 von 9172) sind die Nummern verschoben, dort ist die Reihenfolge **nicht belegt**; die Tabelle nennt darum für Kettenhemd, Umhang und Hose die Werte der belegten Netze. Die Stiefelzeile ist unbelegt.

Lesehilfe: Der Zwerg soll kürzer sein, 0,84 längs ist zum großen Teil gewollt. Aussagekräftig ist das Verhältnis quer zu längs: Bei 1,00 wäre das Stück nur kleiner, bei 1,68 ist es verzerrt.

**Gegenprobe:** Die Kapuze hängt am Kopf, der gleichmäßig skaliert wird; sie bleibt unverzerrt (1,01–1,02) und ist das einzige Stück, das an allen Völkern gleich aussieht. Auch Kopf, Hände und Hemdärmel des Zwergs bleiben bei 1,00: Verzerrt wird, was an ungleichmäßig skalierten Knochen hängt (Rumpf, Beine). Im Bild (Zwerg): Ringe des Kettenhemds quer gezogen.

**Wurzelbehebung:** wie Ursache 1; dazu je Stück entscheiden, ab welcher Verzerrung ein eigener Schnitt nötig ist (siehe „Schnitte“). Rechenkosten Laufzeit: keine.

**Wird überflüssig:** die Dehnung über `voelker.py` mass/knochen_formen für Kleidung (für den Körper bleibt sie).

### Ursache 3: Statur (Familien Schild, Umhang; Mechanismus zum Teil offen)

**Berichtigung:** In Fassung 1 stand, die Statur verforme „jedes Netz für sich“. Das ist am Code widerlegt (Prüfer): `statur()` glättet die Gewichte gemeinsam über alle Netze eines Aufrufs (`held_klassen.py:524–548`, 12 nächste Ecken aller Netze), damit Lagen an derselben Stelle gleich mitgehen. Richtig ist:

**3a, belegt: Das Spiel rechnet die Statur beim Anlegen des Schilds nicht ein.** Der Rückenschild wird an Punkten angelegt, die ohne Formschlüssel gelesen werden (`heldfigur.gd:1739` haut_punkte). Mensch kräftig im Stehen: 36 Ecken bis 4,1 cm im Schild. Gegenprobe, nur die Schlüssel eingerechnet (`--schildformen=1`): 5 Ecken, 1,3 cm. Schlank: vorher 0,2 cm Luft, mit Schlüsseln 2,0 cm Eindruck, genau das Soll aus `werte.json` (rueckenschild.luft −0,02). (`neu/probe_schild_*.txt`)

**3b, gemessen, Ursache zum Teil geklärt: „kräftig“ bringt Ärmel und Umhang ineinander.** Am Stand von Cäsar (Wanderer mit Gegenständen): Mensch, Summe durch normal 3704, kräftig 4906 (+32 %); Wachtracht 4125 → 5250.
Geprüfte Vermutung des Prüfers: Der Rumpf wird quer nur zu 60 % gestreckt (`held_klassen.py:563`), der Umhang hängt am Rumpf, der Ärmel am Arm. **Gegenprobe mit zwei eigenen Bauten** auf demselben Eingang (Wachtracht Mann, einmal 0,6, einmal 1,0 über die Messprobe `STATUR_QUER`, Vorgabe unverändert), 16 Bewegungen (Stehen, Gehen, Rennen, Hocken mit allen Fassungen):

| mein Bau, Mensch Wachtracht, Summe durch | normal | kräftig bei 0,6 | kräftig bei 1,0 | Zuwachs durch Statur |
|---|---|---|---|---|
| mit Bewegung | 1458 | 1876 | 1709 | 418 → 251 (−40 %) |
| Arme in Ruhe | 882 | 1437 | 1211 | 555 → 329 (−41 %) |

Die 60-%-Regel erklärt also **rund 40 % des Statur-Zuwachses**, in Bewegung wie in Ruhe. (In Fassung 2 stand „keine Wirkung“, 470 gegen 466; das war nur die Teilmenge der vier Grundbewegungen und ist gestrichen.) Die übrigen 60 % sind **offen**. Vermutung (nicht belegt): Der Ärmel wächst um den Armknochen, der Umhang um die Wirbelsäule; die gemeinsame Glättung gleicht das nur über wenige Zentimeter aus. (`neu/statur_klb*.txt`, `statur_klq*.txt`)

Zur Zahl „Ärmel im Umhang mit ruhenden Armen, Stehen“: am Stand von Cäsar (Wanderer, Gegenstände) normal 5, kräftig 37; in meinem Bau (Wachtracht) normal 6, kräftig 38, bei 1,0 quer 25. Beide Stände zeigen dasselbe, die Zahlen gehören aber zu verschiedenen Figuren.

**3c, Vermutung: Umkehr bei Zwerg und Hügelvolk.** In der Wachtracht ist dort schlank schlechter als kräftig (Zwerg 5675 / 5682 / 5554; Hügelvolk 4826 / 4504 / 4020), beim Menschen und Orkstämmigen umgekehrt. Gelesen ist nur: Die Statur-Schlüssel werden am Menschen gerechnet und für das Volk mit umgebaut, nicht neu gerechnet (`held_voelker.py:206–255`). Dass das die Umkehr erklärt, ist **nicht belegt**.

**Streuung:** Drei Bauten desselben Eingangs (Stufe 2, Dateien verschieden) geben in der Messung zeilengleiche Ergebnisse (`neu/streu_kl1..3.txt`). Die Streuung ist an meinem Bau gemessen (Wachtracht ohne Schrankteile), nicht an Cäsars Stand. Dass die Unterschiede zwischen den Staturen dort ebenfalls nicht in der Streuung des Baus liegen, ist **gefolgert**. Zwischen meinem Bau und Cäsars Stand weichen die Zahlen ab (anderes held3-Ergebnis); Vergleiche gelten nur innerhalb eines Stands.

**Wurzelbehebung:** für 3a: Stufe 2 im Weg für den Helden (die Rechnung im Spiel entfällt). Für 3b: im Weg für den Helden (Stufe 3) entfiele `statur()` ganz, weil die Kleidung die Form des Körpers aus der Bindung bekäme (wie BodySlide „Conform“, Daz „Auto-Follow“), dann wären auch Zwischenwerte (Regler) möglich. Rechenkosten A56: gebacken, keine zur Laufzeit; nicht am Gerät gemessen.

### Ursache 4: Der Schild sitzt, wo der Arm hinschwingt, und wird nur im Stehen angelegt (Familie Rückenschild)

**Berichtigung (Fassung 3):** In Fassung 1 und 2 stand, der Körper wandere beim Rennen in den Schild. Die eigene Messung zeigt etwas anderes: Der größte Teil kommt vom **Arm**, nicht vom Rumpf. Das Werkzeug nennt jetzt je Bild, von welchem Netz die Ecken im Schild stammen.

**Satz:** Der Schild hängt starr an einem Rückenknochen (spine_02) und wird nur in der Haltung „Stehen“ angelegt (`heldfigur.gd:961`). Beim Rennen schwingt der Ellbogen nach hinten in den Schild; dazu kippt der Rumpf, ein kleinerer Teil.

**Beleg und Gegenproben (gemessen, Statur normal, Ecken im Schild beim Rennen; `neu3/schild_*.txt`):**

| | wie im Spiel | Arme in Ruhe | in „Rennen“ angelegt | beides |
|---|---|---|---|---|
| Mensch | 1142 (bis 12,8 cm) | 63 (4,8 cm) | 220 | 0 |
| Zwerg | 258 (7,2 cm) | 16 | 3 | 2 |
| Hügelvolk | 589 (5,6 cm) | 97 | 56 | 0 |
| Orkstämmiger | 394 (12,9 cm) | 30 | 3 | 0 |

Herkunft der 1142 Ecken beim Menschen (gemessen je Netz): Kettenhemd 771, Hemdärmel 341, Umhang 26, Rest 4. Das Werkzeug trennt am Kettenhemd Ärmel und Rumpf nicht; dass die 771 fast ganz vom Ärmel kommen, ist **gefolgert** aus der Gegenprobe: Mit ruhenden Armen bleiben 63 (Kettenhemd 30, Umhang 26). Armanteil also beim **Menschen rund 95 %**, Zwerg 94 %, Orkstämmiger 92 %, Hügelvolk 84 %. Die Spalte „in Rennen angelegt“ gilt für die Bewegung „Rennen“ selbst. In anderen Lauf-Fassungen wird es dadurch zum Teil schlechter, Mensch: Rennen_bogen 336 → 479, Rennen_einhand 55 → 205 (Rennen_axt 435 → 0, Rennen_schild 147 → 0). Eine Haltung zum Anlegen hilft also nur der Bewegung, in der angelegt wurde. In „Rennen“ angelegt ist der Rumpfanteil weg, der Schild steht dann aber im Stehen ab: Mensch 5,2 cm, Hügelvolk 3,4 cm, Orkstämmiger 6,9 cm, Zwerg 0,4 cm. Im Stehen und Gehen steckt nur der Umhang im Schild (Mensch 10 und 18 Ecken, bis 2,1 cm; gewollt sind 2 cm Eindruck).

**Wurzelbehebung:** (a) Der Schild muss aus der Bahn des Ellbogens: höher, schmaler am Rücken oder schräg, als Datensatz je Volk × Statur, im Bau über alle Bewegungen gegen Arm und Rumpf geprüft. (b) Statur einrechnen (Ursache 3a). Ob ein anderer Knochen (oberer Rücken) besser trägt, ist **nicht gemessen** (Vermutung). Rechenkosten Laufzeit: keine.

**Wird überflüssig:** die Rechnung in `heldfigur.gd:923–1000` (bewaffne: feste Meter 0,63; 0,10; 0,05; 0,53; 0,03; 0,29; 0,10), `:1845` SCHULTER_MENSCH, `:1846–1900` (rueckenschild_mass, schild_spalt, anlegen_ruecken).

### Ursache 5: Lose Teile folgen dem Körper nicht (Familie Umhang und Ärmel)

**Satz:** Der Umhang hängt seit Punkt 656 absichtlich nur am Rumpf; jeder Arm, der sich bewegt, schwingt in ihn hinein.

**Beleg (gemessen):** Das Paar Ärmel-durch-Umhang ist in jeder Figur der größte Posten: Mensch normal 1523 von 3704 (Wanderer), in der Wachtracht 2188 von 4125; Hügelvolk 2427 von 4571.
**Gegenprobe:** Nur die Arme in die Ruhelage gestellt (`--armruhe=1`), alles andere läuft: Mensch Stehen 53 → 5 Ecken, Gehen 24 → 5, Rennen 47 → unter 3; Zwerg Stehen 51 → 14. Die Paare gegen Hose und Hemd bleiben gleich; der Eindruck im Rückenschild fällt mit (Ursache 4), die Summe durch über 16 Bewegungen sinkt beim Menschen von 1470 auf 898, beim Zwerg von 1857 auf 1233. (`neu/probe_arm_*.txt`; Bild: Ärmel sticht hinten durch den Umhang)

**Wurzelbehebung (zwei Wege, Entscheidung des Chefs nach Bild):** (a) Umhang als bewegtes Tuch mit Kollision gegen Arme und Rücken (Godot SpringBoneSimulator3D mit Kollisionskörpern): sieht am besten aus, kostet Rechenzeit je Bild; am A56 nicht gemessen, vor einer Entscheidung zu messen. (b) Umhang im Bau so schneiden, dass die Arme frei bleiben (Schlitze oder kürzer an den Seiten), und den Ärmel unter dem Umhang ausblenden, wo er verdeckt wäre: kostet nichts. Weg (b) ist **nicht gemessen**; die Messung mit ruhenden Armen zeigt nur, wie viel höchstens zu holen ist. Vor einer Entscheidung wäre (b) als Probe zu bauen und zu messen.

**Wird überflüssig:** `kauf_kleid.py:421–424` (FOLGT), `:478` (ARM_LUFT-Versuche, 463), `held_klassen.py:1065–1076` (umhang_unter mit fünf festen Metern), `:593` vorrang_marke und der Tiefentrick in `shader/toon.gdshader:38–40, 140–142` (ist ohnehin abgeschaltet: `heldfigur.gd:241` NACH 0).

### Ursache 6: Die Lagenordnung steht nicht als Daten da (Familien Kettenhemd, Hemd, Kapuze)

**Satz:** Was unter was liegt, wird über Abstände in Metern gesucht und das Untere „eingezogen“, statt es auszublenden.

**Beleg (gemessen):** Beinteil des Kettenhemds gegen Hose: Mensch 814, Zwerg 756, Hügelvolk 605 Ecken. Hemdärmel durch Kettenhemd: Zwerg 505 bis 924. Kapuzenkragen gegen Umhang: Zwerg 156 bis 406. Im Bild: braune und weiße Splitter an den Schultern des Kettenhemds bei Mensch und Zwerg. Für den Körper selbst gibt es die Lösung schon: Körperteile (`Leib_*`) werden je Stück über eine Liste ausgeblendet (`heldfigur.gd:637–680`).
**Gegenprobe (gemessen, `--weg=Male_Peasant_Legs,Male_Peasant_Arms`, sonst nichts geändert, 16 Bewegungen):** Die Paare gegen Hose und Hemdärmel verschwinden wie erwartet. Die Summe sinkt aber nur mäßig, über alle 16 Bewegungen des Laufs: Mensch 1470 → 1309 (−11 %), Zwerg 1857 → 1274 (−31 %). Grund: Ein Teil der Ecken, die vorher gegen die Hose zählten, zählt danach gegen den Umhang (Ärmel-durch-Umhang im Stehen 53 → 67). Ausblenden heilt also die Splitter an Schultern und Beinen, nicht die Summe. (`neu/probe_lagen_weg.txt`)

**Wurzelbehebung (Chef 12.12.: „einfach auszublenden, was drunter liegt“):** Jedes Stück bringt eine Liste mit, welche Flächen der Lagen darunter es verdeckt (wie MakeHuman-Delete-Gruppen, Masken in Baldur’s Gate 3). Reicht für: Hemd unter Kettenhemd, Hose unter Kettenhemd, Kragen unter Kapuze, Kapuzenkragen unter Umhang. **Reicht nicht** für: Ärmel gegen Umhang (beide sichtbar, Ursache 5), Schild und Waffe (Ursache 4), Verzerrung (Ursache 2). Rechenkosten: keine, eher weniger Dreiecke.

**Wird überflüssig:** `kauf_kleid.py:40` VERDECKT 0,06, `:273` SCHALE_R, `:373` NAH; `held_klassen.py:240` kragen_unter_kapuze; die „unter_<PLATZ>“-Formschlüssel.

### Ursache 7: Anpassen in der Haltung mit hängenden Armen (Familie Hemd und Achsel, Leute)

**Satz:** `kauf_kleid.py` passt die Kleidung in der Haltung mit hängenden Armen an (Zeile 3–5); dort berühren sich Arm und Flanke, die „nächste Stelle am Körper“ ist unter der Achsel mehrdeutig.

**Beleg:** gelesen, dazu die Zahlen von Zacharias (Zweig `claude/project-thread-1k3613`, bcd52a7; Gedächtnis zacharias-achsel-varianten): Ohne Naht blieb der Rumpf 5 bis 8 cm zu breit (Ballon). Acht Varianten der Naht (A bis H), keine heilt alle Personen: Lyra braucht die Ärmel im Feld, Gwenna verträgt sie nicht, Osric verträgt kein gemeinsames Feld.
**Gegenprobe:** offen. Mein Werkzeug misst Helden, nicht die Leute; ein Bau mit abgespreizten Armen wäre die Probe.

**Wurzelbehebung:** Binden in einer Haltung, in der sich nichts berührt (Arme abgespreizt, wie die Ruhelage des Kaufkörpers), mit fester Zuordnung Rumpf oder Arm je Ecke aus der Bindung statt aus dem Abstand. Kosten Laufzeit: keine.

**Wird überflüssig:** `kauf_kleid.py:609` (ACHSEL_*), die Naht auf Zacharias’ Zweig, Feld und „Hinaus“ (RAND 0,004, Zeile 39) in der heutigen Form.

### Ursache 8: Kapuze, fünf Flicken hintereinander (Familie Kapuze)

**Satz:** Die Kaufkapuze ist für einen Kopf mit Haarvolumen gebaut (Kopf 12 cm tief, Kapuze 32 cm, `held_klassen.py:177–181`) und wird in fünf Schritten nachgeschoben, jeder mit festen Millimetern.

**Beleg:** gelesen: kopfsitz (6 mm über der Haut, `:103`), kapuze_am_kopf (`:162`), kapuze_eng (`:185`), kopfsitz_geformt (`:210`, weil das Spiel das Gesicht der Person erst danach formt), kragen_unter_kapuze (`:240`). Gemessen am Helden, nur Kapuze: Kopf durch Kapuze Mensch 6 Ecken, Zwerg 10, Orkstämmiger 20, in jeder Bewegung gleich (also Sitz, nicht Bewegung). Die Kapuze selbst ist an den Helden die gesündeste Familie.
**Gegenprobe:** Gleiche Kapuze, nur der Kopf anders (Ork hat ein eigenes Kopfnetz): 6 → 20. Für Garrick (Leute) nicht gemessen, offen.

**Wurzelbehebung:** Kapuze an den Bezugskopf binden; Gesichtsformen des Kopfs gehen über die Bindung mit. Kosten: keine.

### Halterungen: Waffe (Stufe 5, zum Teil offen)

Gemessen (Wanderer, Kurzschwert in der Hand, Handflächen ausgenommen): in 43 von 43 Bewegungen liegen Ecken des Körpers zwischen den Wänden der Klinge, Mensch 82 Ecken bis 1,3 cm, Zwerg bis 1,9 cm, Orkstämmiger 144 Ecken. Ursache nicht eingegrenzt (**offen**). Gelesen: Im Kampf entscheidet eine Regelkette je Figurentyp und Waffe über die Lage (`kampf/figur.gd:905–1035`, SCHILD_LAGE `:590`, KNICK_GRAD je Tracht `:4754`); Goblins bekommen Menschenwaffen mit festen Faktoren im Code (GOB_WAFFE 0,8; GOB_SCHILD 0,65; GOB_BOGEN, `:96–103`). Kein Test misst den Helden je Volk mit Waffe im Kampf. Die Wurzelbehebung ist dieselbe wie beim Schild: Griff und Versatz als Daten je Körper und Waffe.

## Der eine Weg für den Helden

**Maßstab des Chefs (12.12., 21:10):** „nicht im Wochentakt mit diesem Problem beschäftigen, sondern dass wir es halt jetzt mal gebacken kriegen. Und das größte Problem ist immer noch der Held.“ Darum hier keine Zwischenflicken, sondern ein Weg in Stufen, bei dem jede Stufe bleibt.

**Der Weg in einem Satz:** Der Held bekommt **eine** Kette: Jedes Stück wird einmal an den Menschenkörper gebunden; Volk und Statur sind Formen dieses Körpers, das Kleid folgt ihnen über die Bindung; Lagen, Halterungen und Schnitte stehen als Daten am Stück; alles wird im Bau gebacken und von einem Prüflauf über alle Völker, Staturen, Geschlechter und Bewegungen abgenommen.

| Stufe | Was | Löst | Aufwand (Schätzung) | Risiko |
|---|---|---|---|---|
| 0 Prüflauf als Abnahme | Die Messmatrix dieses Berichts (Volk × Statur × Geschlecht × alle Bewegungen, je Paar) wird der feste Maßstab; der Bau muss dafür gleichbleibend sein (Cäsar) | macht jede weitere Stufe belegbar; ohne sie sieht Fehler wieder zuerst der Chef | klein, Werkzeug liegt vor; Frau und Elf fehlen noch als Läufe | gering; Grenzen legt der Chef am Bild fest |
| 1 Lagen als Daten | Jedes Stück nennt die Flächen der Lagen darunter, die es verdeckt; sie werden ausgeblendet statt eingezogen | Splitter an Schultern und Beinen (Ursache 6); gemessen −11 % (Mensch) bis −31 % (Zwerg) | klein bis mittel | gering; Listen müssen je Stück stimmen, der Prüflauf zeigt Lücken |
| 2 Halterungen als Daten | Lage von Schild und Waffe je Volk × Statur im Bau gerechnet und über alle Bewegungen gegen Arm und Rumpf geprüft; der Schild kommt aus der Bahn des Ellbogens; die Rechnung im Spiel entfällt | Rückenschild (Ursachen 3a, 4): heute 1142 Ecken beim Rennen | mittel | mittel: Die Lage, die in allen Bewegungen frei ist, kann anders aussehen als heute (höher, schräger); das Bild entscheidet der Chef |
| 3 Eine Bindung, eine Kette (der Kern) | Kleid an den Menschenkörper binden (Arme abgespreizt); Volk und Statur am Körper rechnen, Kleid folgt; Tracht und Schrankteil nehmen denselben Schritt; Schrankteile je Volk fertig gebacken statt im Spiel über Knochen gebunden | Ursachen 1, 3b, 3c, 7, 8; Umhang 0,88 gegen 0,99 m; macht Regler dick/dünn möglich | groß: Umbau von `held_klassen.py` und `held_voelker.py`; alle Grenzen der Heldentests neu messen | hoch: main ist währenddessen für den Heldenbau gesperrt; lose Teile (Umhang) und Achseln sind die bekannten Schwachstellen jeder Bindung. Darum zuerst als Probe an einem Stück und am Zwerg, mit dem Prüflauf als Urteil |
| 4 Eigener Schnitt für den Zwerg | Kettenhemd, Hose, Stiefel in „klein und breit“ | Ursache 2 (Verzerrung 1,68 bis 3,1), die keine Rechnung heilt | hängt an Modellen: kaufen oder bauen (Geldfrage, Chef) | mittel |
| 5 Umhang und Ärmel | Entscheidung am Bild: Umhang mit Armschlitzen und Ärmel darunter ausgeblendet (kostet nichts), oder bewegtes Tuch mit Kollision (kostet Rechenzeit, vorher am A56 messen) | Ursache 5, der größte Einzelposten jeder Figur, dazu der Armanteil am Schild | klein (Schlitze) bis mittel (Tuch) | Aussehen; beim Tuch die Leistung |

**Reihenfolge und Begründung:** 0 zuerst, weil sonst nichts belegbar ist. Dann 5 und 2, weil sie nach den Zahlen am meisten bringen (Kleid gegen Umhang ist in jeder Figur der größte Posten, der Arm macht 84 bis 95 % des Schildfehlers) und von Stufe 3 unabhängig sind. Dann 1. Dann 3 als Probe und, wenn die Probe hält, ganz. 4 parallel, sobald über Modelle entschieden ist.

**Was ich nicht empfehle:** die Statur nur im Spiel in die Schildrechnung einzurechnen (in Fassung 2 „K1“) oder den Schild über mehrere Haltungen zu mitteln („K2“). Beides wirkt gemessen, wäre aber ein Flicken an einer Rechnung, die in Stufe 2 ganz entfällt.

**Was der Weg nicht löst oder offen lässt:** die Ursache der Waffe in der Hand (gemessen, nicht eingegrenzt); der Kampf des Helden (nicht gemessen); die Kosten am A56 für ein bewegtes Tuch (nicht gemessen). Die Stufen 0 bis 2 und 5 sind sicher nützlich; ob die Bindung in Stufe 3 hält, weiß man erst nach der Probe. Das ist ein Urteil aus der Recherche (alle großen Systeme machen es so) und aus den Messungen hier, kein Beleg am eigenen Spiel.

## Neue Gegner und NPCs ohne Neuanfang (Kapitel 2)

**Eingrenzung des Chefs (12.12., 21:05 und 21:09):** Nur der Held kombiniert Volk, Statur, Geschlecht und beliebige Ausrüstung. NPCs und Monster tragen immer dasselbe, auch Waffe und Schild: „trotzdem ist es halt einmal dran“. Daraus folgt: Das große System (Bezugskörper, Bindung) braucht **nur der Held**. Für NPCs und Monster ist alles **einmal je Figur**: bauen, anlegen, und mit einem Prüflauf über alle Bewegungen abnehmen. **Pflicht ist dabei nur der Prüflauf.** Ein gemeinsamer Halteweg ist eine Hilfe, damit das Anlegen einer neuen Figur schnell geht, keine Bedingung.

### Was heute da ist (gelesen und an den Dateien geprüft)

`godot/skripte/halt.gd` (Punkt 653) ist schon das richtige Fundament: ein Griff je Gegenstand als Daten (`regeln/halt.json`, 12 Gegenstände, aus dem Modell gemessen), eine Halterung je Körper aus dem Skelett, **eine** Anlegefunktion. Es wird aber nur vom Helden benutzt (`heldfigur.gd:917`). Der Kampf hat daneben eine eigene Regelkette je Figurentyp (`kampf/figur.gd:905–1035`) mit Faktoren im Code (GOB_WAFFE 0,8; GOB_SCHILD 0,65; GOB_BOGEN, `:96–103`).

`halt.gd` findet die Faust über vier Knochennamen (hand_r, index_01_r, pinky_01_r, middle_01_r, `:125–128`). Geprüft an allen Kampfmodellen (Knochenliste aus den Dateien gelesen):

| Gerüst | Figuren | hat die vier Namen? |
|---|---|---|
| Kaufkörper | Held, Leute, Krogg, Hobgoblin-Hauptmann, Wiedergänger | ja, 4 von 4 |
| eigenes Gerüst | Goblin, Späher, Schamane, Kobold | nein, 1 von 4: dieselben Knochen heißen `hand_index_01_r`, `hand_middle_01_r`, `hand_pinky_01_r` |
| Kaufskelett | Skelett | nein: `SkeletonKnight_ R Hand`, `… Finger0` bis `Finger4` |
| Ghul / Grabhund | | nein, keine Finger; trägt nichts |
| Tiere | Wolf, Ratte, Spinne, Keiler und andere | keine Hände, tragen nichts |

Dazu: Die Korrekturen je Körper stehen als 17 Einträge im Code (`halt.gd:158`), und der Halt-Test (`tests/halt_653.gd`) prüft nur die Haltung „Stehen“. Meine Schildmessung zeigt, dass genau das nicht reicht.

### Rat (nicht umgesetzt)

**Pflicht:**
1. **Ein Prüflauf je Figur als Fertig-Bedingung.** Das Messwerkzeug dieses Berichts misst heute nur Helden. Es müsste Leute und Kampffiguren laden können (die Messung selbst ist dieselbe). Fertig ist eine Figur, wenn über **alle** ihre Bewegungen gilt: nichts im Schild, Waffe in der Faust, Durchstich unter der Grenze, die der Chef am Bild gebilligt hat. Für Leute misst `durchstich_1631.gd` schon heute (nur Ruhebewegungen), für Goblins `hieb_844.gd`. Wie die Waffe an die Figur kam, ist dem Prüflauf gleich.
2. **Feste Ausstattung einmal bauen.** Kleidung, Waffe und Schild kommen im Bau oder beim Anlegen einmal an die Figur, wie heute. Kein Bindungssystem, keine Schnitte je Körperfamilie.

**Hilfe, damit neue Figuren schnell gehen (lohnt ab dem zweiten neuen Gegner je Gerüst):**
3. **Ein Datensatz je Figur** (Erweiterung der vorhandenen `<art>-info.json`): Gerüst, Größe, Maßstab für Waffen, Lage von Waffe und Schild, feste Ausstattung. Die GOB_*-Faktoren und die 17 Korrekturen aus `halt.gd` wandern dorthin. Das erfüllt auch die Projektregel „Zahlen stehen in den Datendateien“.
4. **Knochennamen je Gerüst als Daten**, damit `halt.gd` die Faust auch bei Goblin, Kobold und Skelett findet (bei Goblin und Kobold eine reine Umbenennung). Dann rechnet `Halt.anlegen` die Startlage, und der Prüflauf sagt, ob eine Korrektur nötig ist.
5. **Kampf nimmt dieselbe Anlegefunktion** statt der Regelkette in `kampf/figur.gd:905–1035`. Das ist der teuerste Punkt und nur sinnvoll, wenn Kapitel 2 viele bewaffnete Zweibeiner bringt.

**Ablauf „neuer Gegner“ in fünf Schritten:**
1. Modell bauen oder kaufen (mit seiner festen Kleidung).
2. Datensatz anlegen: Größe, Waffe, Schild, Maßstab.
3. Waffe und Schild anlegen: bei bekanntem Gerüst rechnet es die Anlegefunktion, sonst einmal von Hand.
4. Prüflauf über alle Bewegungen; Zahlen und ein Bild je Befund; Korrektur im Datensatz, bis er besteht.
5. Bild oder Film an den Chef.

**Für:** Punkte 1 und 2 sind klein und sofort nützlich; 3 bis 5 führen Vorhandenes (`halt.gd`, `halt.json`, info.json) zu Ende; neue Gegner kosten Daten statt Code; die Prüfung über alle Bewegungen hätte den Schildfehler vor dem Chef gefunden.
**Wider:** Der Kampf ist empfindlich (viele Tests hängen an `_hold`); die Umstellung ändert Lagen um Millimeter und macht Grenzen neu nötig. Körper ohne Fingerknochen (Ghul) brauchen einen Handpunkt von Hand. Der Prüflauf kostet Bauzeit je Körper. Tiere und Kriechtiere sind davon nicht berührt.
**Reihenfolge, wenn es gemacht wird:** zuerst der Prüflauf für Leute und Kampffiguren. Die Hilfen danach je Gerüst schneiden: Kaufkörper (passt schon), dann eigenes Gerüst (Goblin, Kobold: GOB_* fällt weg), dann Kaufskelett; Punkt 5 zuletzt und nur bei Bedarf.

## Schnitte je Körpergröße (Empfehlung, gefolgert aus der Dehnung)

- **Ein Schnitt reicht** für Mensch, Elf, Orkstämmigen und Hügelvolk: Verzerrung des Kettenhemds 1,11 bis 1,20, im Bild nicht störend (Hügelvolk im Bild oben). Voraussetzung ist die Bindung aus Ursache 1.
- **Eigener Schnitt „klein und breit“ für den Zwerg**: Kettenhemd 1,68, Hose und Stiefel 2,6 bis 3,1. Das lässt sich nicht wegrechnen, die Ringe und Stiefelschäfte sind sichtbar gestaucht. Mindestens Hose, Stiefel und Kettenhemd.
- Kapuzen, Helme: ein Schnitt für alle; für den Orkkopf eine eigene Bindung.
- Ob das Hügelvolk bei Hose und Stiefeln (1,32 bis 1,35) einen eigenen Schnitt braucht, sollte der Chef am Bild entscheiden (**offen**).

## Tabelle über alle Familien

| Familie | Ursache | Beleg | Gegenprobe | Ausblenden reicht? | Stand |
|---|---|---|---|---|---|
| Rückenschild | 4 in der Bahn des Ellbogens (Armanteil Mensch 95 %, Hügelvolk 84 %), nur im Stehen angelegt; 3a Statur nicht eingerechnet | 1142 Ecken, 12,8 cm (Rennen) | ja: Arme in Ruhe 63, in Rennen angelegt 220, beides 0 | nein | belegt |
| Umhang (Breite je Kette) | 1 zwei Ketten | Zwerg 0,878 gegen 0,989 m | ja (Mensch gleich; ohne Nachziehen 0,989) | nein | belegt |
| Umhang und Ärmel | 5 folgt dem Arm nicht; 3b Statur (zu 40 % geklärt) | 1523 von 3704 | ja (53 → 5) | nein | belegt |
| Kettenhemd | 2 gedehnt; 6 Lagen | Verhältnis 1,68 (Netzordnung belegt); 814 Ecken gegen Hose | Kapuze als Vergleich; Lagen gemessen (−11 bis −31 %) | für die Splitter ja | belegt |
| Hemd und Achsel (Leute) | 7 Haltung beim Anpassen | Zacharias’ Zahlen | offen | nein | gelesen |
| Kapuze | 8 fünf Flicken; Orkkopf | 6 / 10 / 20 Ecken je Bild; Zwerg und Ork 200 bis 270 über alle Bewegungen | ja (Kopf getauscht) | Kragen ja | Held belegt, Garrick offen |
| Waffe in der Hand | offen | 82–144 Ecken, bis 1,9 cm | offen | nein | gemessen, Ursache offen |
| Waffe und Schild im Kampf, GOB_* | Regeln und Faktoren im Code | gelesen | offen | nein | gelesen |
| Statur allgemein | 3a belegt; 3b zu 40 % geklärt; 3c Vermutung | +32 % beim Menschen | Schild ja; 60-%-Regel erklärt rund 40 % des Zuwachses | nein | zum Teil offen |

## Nachtrag: Prüflauf Frau und Elf (12.12., 22:58)

Gemessen wie die Matrix oben (43 Bewegungen, gleicher Stand, gleiche Stücke), zwölf Läufe: Frau in fünf Völkern, Elf als Mann, je Wanderer und Wachtracht. Protokolle: `docs/entwurf/berta/neu4/`, Skript `neu4.sh`. Nur gemessen, ein Lauf, keine Gegenproben.

**Summe „durch“ (schlank / normal / kräftig):**

| Figur | Wanderer (Schrankteile) | Wachtracht |
|---|---|---|
| Mensch Frau | 4046 / 4832 / 4494 | 2873 / 3468 / 3896 |
| Zwergin | 4851 / 5687 / 6715 | 4135 / 5107 / 5906 |
| Hügelvolk Frau | 3728 / 3949 / 4155 | 4793 / 5172 / 4804 |
| Orkstämmige | 3056 / 3629 / 3959 | 3086 / 3209 / 3561 |
| Elfin | 3366 / 4054 / 3319 | 3561 / 3724 / 3732 |
| Elf Mann | 4504 / 4303 / 3800 | 3395 / 3267 / 4240 |

**Was sich bestätigt (gemessen):**
- Kettenhemd oder Kleid gegen Umhang ist auch bei Frau und Elf in jeder Figur der größte Posten. Am stärksten beim Hügelvolk: Frau Wanderer normal 2990 von 3949 (76 %), Wachtracht 4034 von 5172 (78 %).
- Die Zwergin ist wie der Zwerg die schlechteste Figur (bis 6715). Stiefel in der Wachtracht 577 / 909 / 1051.
- Der Rückenschild steckt beim Rennen im Arm, im Stehen fast nicht (9 bis 22 Ecken, bis 2,4 cm; Elf Mann Wanderer 58).

**Was neu ist (gemessen):**
1. **Der Schild ist bei der Frau schlimmer als beim Mann.** Mensch Frau Wanderer, Rennen: 2389 Ecken bis 10,8 cm (Mann 1142). Davon Hemdärmel 1325, Kettenhemd 1036. Elfin 1812, Orkstämmige 760, Hügelvolk 372, Zwergin 321. Elf Mann 1222 bis 12,3 cm.
2. **Der Zopf der Zwergin steckt im Körper,** schon im Stehen: 1254 Ecken bis 11,8 cm (Körper 906, Kleid 296, Umhang 52), beim Rennen 1437 bis 12,3 cm. Das ist ein starres Haarteil und damit dieselbe Familie wie der Schild (Halterungen). Andere Haarteile hat der Lauf nicht als starr erfasst; ob sie ebenso sitzen, ist **nicht gemessen**.
3. **Bei der Frau am Wanderer ist „tiefer“ etwa doppelt so hoch wie beim Mann:** Mensch Frau 33 000 bis 36 000, Zwergin 27 000 bis 34 000 (Männer 10 000 bis 18 000). „tiefer“ ist eine obere Schranke; woher der Unterschied kommt, ist **nicht eingegrenzt**.
4. **Umhang durch Kapuze** ist beim Elf (Mann) ein eigener Posten: 681 / 592 / 785; Mensch Frau 360 / 391 / 400.
5. **Hand durch Kleid** in der Wachtracht bei „normal“ und „kräftig“: Zwergin 737 / 746, Elf Mann kräftig 420, Mensch Frau kräftig 347, Orkstämmige kräftig 360.
6. **Die Statur wirkt nicht einheitlich:** Am Wanderer ist „kräftig“ besser als „normal“ bei Mensch Frau (4832 → 4494), Elfin (4054 → 3319) und Elf Mann (4303 → 3800), schlechter bei Zwergin, Hügelvolk Frau und Orkstämmiger. In der Wachtracht ist „kräftig“ fast überall schlechter (Ausnahme Hügelvolk Frau 5172 → 4804). Das stützt Ursache 3: Der Mechanismus ist nicht geklärt.
7. **Die 224 Fehler „Index out of bounds“ treten nur beim Orkstämmigen Mann auf,** bei der Frau null (gemessen in allen zwölf Läufen: null).

**Folge für den Prüflauf (gefolgert):** Frau und Elf gehören fest in die Abnahme; sie zeigen Fehler, die der Mann nicht zeigt (Schild doppelt, Zopf). Haarteile müssen als starre Teile mitgeprüft werden.

## Offen und Funde

- Kleiderbau nicht byte-gleich (Stufe 2), Stelle nicht eingegrenzt. An Cäsar.
- Orkstämmiger: je Figur 224 Fehler „Index out of bounds“ in `heldfigur.gd:2059/2061` (gleich_takten ändert Schlüsselzeiten in der Schleife). Nicht behoben.
- `schrank_M_KETTE` trug am alten Stand die Statur-Schlüssel doppelt (statur_schlank.001); am neuen Stand nicht nachgeprüft.
- Die Leute (Garrick) und der Kampf sind nicht gemessen. Frau und Elf: siehe Nachtrag (ein Lauf, ohne Gegenproben).
- Ursache 3b ist zu rund 40 % geklärt, der Rest offen; 3c (Umkehr bei Zwerg und Hügelvolk) ist eine Vermutung.
- Nicht gemessen: Umhang mit Schlitzen oder ausgeblendetem Ärmel; ein anderer Knochen für den Schild; die Bindung selbst (Stufe 3). Das sind Erwartungen, keine Belege.
- Zwei Messproben stehen als Schalter im Bau (`STATUR_QUER` in held_klassen.py, `LOSE_AUS` in held_voelker.py, Vorgaben unverändert). Sie ändern die Cache-Kennung „klassen“ und dürfen so nicht nach main.
- Rechenkosten am A56 sind durchweg abgeleitet, nicht am Gerät gemessen. Sicher ist nur: Was im Bau gebacken wird, kostet zur Laufzeit nichts. Für ein bewegtes Tuch (Ursache 5a) braucht es eine Messung vor der Entscheidung.
- Die Bilder sind Belegbilder mit eigener Kamera und Mittagslicht, keine Vorlage nach der Signatur.

Geprüft an: 24 Messläufen der Matrix (zweimal, Summen gleich), über 15 Gegenproben (davon zwei mit eigenen Bauten), Streuung über drei Bauten, Knochenlisten aller Kampfmodelle, Dateiprüfsummen gegen Cäsars Zweig, drei Bildtafeln selbst gesichtet (Schild steckt beim Rennen in Arm und Umhang; Zwergenumhang als Gegenstand breiter und an den Seiten gezackt; Ärmel sticht durch den Umhang; Kettenhemd des Zwergs quer gezogen, Splitter an den Schultern).
