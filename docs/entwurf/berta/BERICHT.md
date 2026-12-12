# Warum Kleidung und Ausrüstung nur am Normalkörper sitzen

**Berta** [12.12., 20:33] · Ursachenanalyse nach Auftrag `sokrates/berta-auftrag.md` · nur gemessen, nichts behoben · Zweig `claude/project-thread-21iw66`

Gemessen am grünen Stand von Cäsar (Lauf 48999907991; Blöcke figur 5a194b37, klassen 6e26b3d1, leute 42e7ca6b, kampf aece2360, dorf e15722b8; Dateien per Prüfsumme gegen den Zweig geprüft). Messwerkzeug: `godot/tests/passform_mess.gd` (ein Werkzeug für alle Familien, kein Test). Jede Zahl steht in einem Protokoll unter `docs/entwurf/berta/`.

## Das Ergebnis in sechs Sätzen

1. **Es gibt keinen gemeinsamen Bezug zwischen Körper und Kleid.** Ein Stück kommt auf fünf getrennten Wegen an den Körper, jeder mit eigenen festen Metern. Dasselbe Stück sitzt je Weg anders, und jeder Flicken an einem Weg verschiebt die anderen.
2. **Andere Völker bekommen kein angepasstes Kleid, sondern ein gedehntes.** Das Kettenhemd des Zwergs ist das Menschenhemd, 1,41-fach quer und 0,84-fach längs gezogen.
3. **Die Statur verformt jedes Netz für sich um seine eigenen Knochen.** Ärmel und Umhang wandern dabei gegeneinander; Rechnungen im Spiel (Rückenschild) kennen die Statur gar nicht.
4. **Starre Teile werden in einer einzigen Haltung angelegt.** Der Rückenschild sitzt im Stehen und steckt beim Rennen bis 12,8 cm im Körper.
5. **Lose Teile folgen dem Körper nicht in der Bewegung.** Der Umhang folgt dem Arm absichtlich nicht; der Ärmel schwingt hinein. Das ist der größte Einzelposten in jeder Figur.
6. **Geprüft wird nur der Mensch in Normalstatur in Ruhe.** Alle anderen Körper und Bewegungen hat kein Test je gesehen.

Der Rat in einem Satz: **Ein Bezugskörper, eine Bindung, alles im Bau gebacken**, so wie es MakeHuman, Roblox, Unreal, BodySlide und Daz tun (Abschnitt Recherche). Das kostet am Handy keine Rechenzeit, weil zur Laufzeit nur fertige Netze laufen.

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

Folge: Es gibt **fünf getrennte Wege**, auf denen ein Kleid an einen Körper kommt, jeder mit eigenen festen Metern: (1) eigene Kleidung auf den Kaufkörper (`kauf_kleid.py`), (2) Volk über Knochenmaße (`held_voelker.py`, `volk_tracht.py`), (3) Statur-Formschlüssel (`held_klassen.py` statur), (4) Schrankteile über die Knochenabbildung im Spiel, (5) MakeHuman-Stücke (`kleid_mh.py`). Dazu kommen die Halterungen in Godot. Kein Weg kennt die Ergebnisse der anderen.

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

Protokolle: `docs/entwurf/berta/neu/wanderer_*.txt`, `wache_*.txt`; Auswertung `tab.py`, `paare.py`.

![Rückenschild](tafel_schild.jpg)
![Umhang und Ärmel](tafel_umhang.jpg)
![Kettenhemd je Volk, Kapuze](tafel_kette.jpg)

### Ursache 1: Kein gemeinsamer Bezug, fünf getrennte Wege (Familie Umhang)

**Satz:** Dasselbe Stück wird je nach Herkunft auf einem anderen Weg an den Körper gebracht; die Wege kennen einander nicht.

**Beleg (gemessen):** Derselbe Umhang am Zwerg ist in der Wachtracht 0,878 m breit (Weg „Volk über Knochenmaße“ mit Nachziehen loser Teile, `held_voelker.py:88, :101`), als Gegenstand aus dem Schrank 0,989 m (Weg „Knochenabbildung im Spiel“). Hügelvolk 0,471 gegen 0,533 m.
**Gegenprobe:** Beim Menschen, wo beide Wege nichts umformen, ist der Umhang auf beiden Wegen gleich: 0,704 m. Beim Orkstämmigen 0,833 gegen 0,833 m (Nachziehen greift dort kaum). Der Unterschied entsteht also allein durch den Weg. (`neu/dehnung_*.txt`, Bild oben: Zwerg links Wachtracht, rechts Gegenstand)

**Wurzelbehebung:** Jedes Stück genau einmal an einen Bezugskörper binden (Lage jeder Kleid-Ecke relativ zur Körperoberfläche). Volk und Statur sind Formen dieses einen Körpers; das Kleid wird aus der Bindung für jede Form neu ausgerechnet und im Bau gebacken. Tracht und Schrankteil nehmen denselben Weg. Rechenkosten am A56: keine zur Laufzeit (fertige Netze wie heute); Bauzeit länger.

**Wird überflüssig:** `held_voelker.py:88–` (LOSE_R, lose_nachziehen), `volk_tracht.py:35–44` (SITZ, LAGE, DECKT, NAH), die Knochenabbildung für Schrankteile im Spiel (`heldfigur.gd` kleide, „voelker“ in held-klassen.json), `held_klassen.py:1210–1220` (umhang_weiten mit Höhen in festen Metern 0,90 bis 1,60, passt nur zum Menschen).

### Ursache 2: Dehnen statt Anpassen (Familie Kettenhemd, alle Stücke je Volk)

**Satz:** Für andere Völker wird das Menschenstück über die Knochenmaße gezogen; es behält seine Form nicht.

**Beleg (gemessen, Streckung der Dreiecke Mensch → Volk, größte × kleinste Richtung):**

| Stück | Zwerg | Hügelvolk | Orkstämmiger |
|---|---|---|---|
| Kettenhemd | 1,41 × 0,84 (Verhältnis 1,68) | 0,68 × 0,59 (1,15) | 1,15–1,24 × 1,03 (1,11–1,20) |
| Hose | 1,41 × 0,46–0,52 (2,7–3,1) | 1,33–1,35 | 1,13–1,26 |
| Stiefel | 1,41 × 0,53 (2,6) | 1,32 | 1,12 |
| Umhang | 1,42–1,45 | 1,19–1,22 | 1,13 |
| Kapuze | 1,02 | 1,01 | 1,01 |

**Gegenprobe:** Die Kapuze hängt am Kopf, der gleichmäßig skaliert wird; sie bleibt unverzerrt (1,01–1,02) und ist das einzige Stück, das an allen Völkern gleich aussieht. Am Körper des Zwergs (Haut) ist das Verhältnis ebenfalls 1,00: Nur die Kleidung wird verzerrt, weil sie ungleichmäßig skalierten Knochen folgt. Im Bild (Zwerg): Ringe des Kettenhemds quer gezogen.

**Wurzelbehebung:** wie Ursache 1; dazu je Stück entscheiden, ab welcher Verzerrung ein eigener Schnitt nötig ist (siehe „Schnitte“). Rechenkosten Laufzeit: keine.

**Wird überflüssig:** die Dehnung über `voelker.py` mass/knochen_formen für Kleidung (für den Körper bleibt sie).

### Ursache 3: Statur verformt jedes Netz für sich (Familien Umhang, Schild, alle Lagen)

**Satz:** Der Statur-Schlüssel streckt jede Ecke quer zu ihren eigenen Knochen (`held_klassen.py:512–570`): der Ärmel wächst um den Armknochen, der Umhang um die Wirbelsäule, „die Arme hängen am selben Platz“. Die Lagen verschieben sich gegeneinander. Was das Spiel danach selbst rechnet, kennt die Statur nicht.

**Beleg (gemessen):** Mensch, Summe durch: normal 3704, kräftig 4906 (+32 %); Wachtracht 4125 → 5250. Paar Ärmel-durch-Umhang im Stehen mit Armen in Ruhelage: normal 5 Ecken, kräftig 37. Bei Zwerg und Hügelvolk in der Wachtracht ist es umgekehrt (schlank schlechter als kräftig): Die Statur wirkt je Volk anders, weil sie auf schon gedehnte Netze trifft.
**Gegenprobe Schild:** Der Rückenschild wird an Punkten angelegt, die ohne Formschlüssel gelesen werden (`heldfigur.gd:1739` haut_punkte). Mensch kräftig im Stehen: 36 Ecken bis 4,1 cm im Schild. Mit den Schlüsseln eingerechnet (Probe `--schildformen=1`, sonst nichts geändert): 5 Ecken, 1,3 cm. Schlank: vorher 0,2 cm Luft, mit Schlüsseln 2,0 cm Eindruck, genau das Soll aus `werte.json` (rueckenschild.luft −0,02). (`neu/probe_schild_*.txt`)

**Wurzelbehebung:** Statur als Form des Bezugskörpers; die Kleidung bekommt sie aus der Bindung (wie BodySlide „Conform“, Daz „Auto-Follow“). Damit sind auch Zwischenwerte (Regler dick/dünn, groß/klein) möglich, ohne neue Fehler. Halterungen rechnen am verformten Netz. Rechenkosten A56: gebacken je Figur einmal beim Ankleiden (Godot kann die gemischte Form in ein festes Netz backen); im Bild danach keine. Nicht am Gerät gemessen.

**Wird überflüssig:** `held_klassen.py:512–570` (statur_faktor, statur mit eigener Glättung über 12 Nachbarn).

### Ursache 4: Starres Teil, in einer Haltung angelegt (Familie Rückenschild)

**Satz:** Der Schild hängt starr an einem Knochen (spine_02) und wird nur in der Haltung „Stehen“ angelegt (`heldfigur.gd:961`); in jeder anderen Haltung wandert der Körper in ihn hinein oder von ihm weg.

**Beleg (gemessen):** Mensch normal: Stehen 10 Ecken bis 1,5 cm im Schild, Rennen 1142 Ecken bis 12,8 cm. Zwerg: Stehen 5 Ecken, Rennen 258 bis 7,2 cm. In 43 von 43 Bewegungen steckt Körper oder Kleid im Schild (Mensch, Zwerg, Hügelvolk, normal und kräftig).
**Gegenprobe:** Nur die Anlege-Haltung geändert (`--schildpose=Rennen`): Mensch Rennen 220 Ecken (statt 1142), dafür im Stehen 5,2 cm Luft. Zwerg Rennen 3 Ecken (statt 258). Eine einzige Haltung kann nie für alle passen.

**Wurzelbehebung:** Halterung als Datensatz je Volk × Statur (Lage am Knochen), im Bau über alle Bewegungen geprüft und so gelegt, dass sie in keiner eindringt; am Knochen, der den Rücken in der Bewegung trägt (oberer Rücken statt Lende, zu prüfen). So machen es Sockets in Unreal. Rechenkosten Laufzeit: keine (heute wird beim Ankleiden gerechnet, das entfällt).

**Wird überflüssig:** die Rechnung in `heldfigur.gd:923–1000` (bewaffne: feste Meter 0,63; 0,10; 0,05; 0,53; 0,03; 0,29; 0,10), `:1845` SCHULTER_MENSCH, `:1846–1900` (rueckenschild_mass, schild_spalt, anlegen_ruecken); `halt.gd:158` KORREKTUR (17 Einträge je Volk × Tracht × Geschlecht, 0,3 bis 5,0 cm für den Schild am Unterarm) wird zu ebensolchen Daten, aber aus dem Bau gemessen statt von Hand.

### Ursache 5: Lose Teile folgen dem Körper nicht (Familie Umhang und Ärmel)

**Satz:** Der Umhang hängt seit Punkt 656 absichtlich nur am Rumpf; jeder Arm, der sich bewegt, schwingt in ihn hinein.

**Beleg (gemessen):** Das Paar Ärmel-durch-Umhang ist in jeder Figur der größte Posten: Mensch normal 1508 von 3704 (Wanderer), in der Wachtracht 2188 von 4125; Hügelvolk 2420 von 4571.
**Gegenprobe:** Nur die Arme in die Ruhelage gestellt (`--armruhe=1`), alles andere läuft: Mensch Stehen 53 → 5 Ecken, Gehen 24 → 5, Rennen 47 → unter 3; Zwerg Stehen 51 → 14. Andere Paare unverändert. (`neu/probe_arm_*.txt`; Bild: Ärmel sticht hinten durch den Umhang)

**Wurzelbehebung (zwei Wege, Entscheidung des Chefs nach Bild):** (a) Umhang als bewegtes Tuch mit Kollision gegen Arme und Rücken (Godot SpringBoneSimulator3D mit Kollisionskörpern): sieht am besten aus, kostet Rechenzeit je Bild; am A56 nicht gemessen, vor einer Entscheidung zu messen. (b) Umhang im Bau so schneiden, dass die Arme frei bleiben (Schlitze oder kürzer an den Seiten), und den Ärmel unter dem Umhang ausblenden, wo er verdeckt wäre: kostet nichts.

**Wird überflüssig:** `kauf_kleid.py:421–424` (FOLGT), `:478` (ARM_LUFT-Versuche, 463), `held_klassen.py:1065–1076` (umhang_unter mit fünf festen Metern), `:593` vorrang_marke und der Tiefentrick in `shader/toon.gdshader:38–40, 140–142` (ist ohnehin abgeschaltet: `heldfigur.gd:241` NACH 0).

### Ursache 6: Die Lagenordnung steht nicht als Daten da (Familien Kettenhemd, Hemd, Kapuze)

**Satz:** Was unter was liegt, wird über Abstände in Metern gesucht und das Untere „eingezogen“, statt es auszublenden.

**Beleg (gemessen):** Beinteil des Kettenhemds gegen Hose: Mensch 755, Zwerg 552, Hügelvolk 582 Ecken. Hemdärmel durch Kettenhemd: Zwerg 199–272. Kapuzenkragen gegen Umhang: Zwerg 139–294. Im Bild: braune und weiße Splitter an den Schultern des Kettenhemds bei Mensch und Zwerg. Für den Körper selbst gibt es die Lösung schon: Körperteile (`Leib_*`) werden je Stück über eine Liste ausgeblendet (`heldfigur.gd:637–680`), dort misst das Werkzeug fast nichts.
**Gegenprobe:** nicht gemessen; blendet man das untere Netz aus, ist das Paar per Aufbau null.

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

## Schnitte je Körpergröße (Empfehlung, gefolgert aus der Dehnung)

- **Ein Schnitt reicht** für Mensch, Elf, Orkstämmigen und Hügelvolk: Verzerrung des Kettenhemds 1,11 bis 1,20, im Bild nicht störend (Hügelvolk im Bild oben). Voraussetzung ist die Bindung aus Ursache 1.
- **Eigener Schnitt „klein und breit“ für den Zwerg**: Kettenhemd 1,68, Hose und Stiefel 2,6 bis 3,1. Das lässt sich nicht wegrechnen, die Ringe und Stiefelschäfte sind sichtbar gestaucht. Mindestens Hose, Stiefel und Kettenhemd.
- Kapuzen, Helme: ein Schnitt für alle; für den Orkkopf eine eigene Bindung.
- Ob das Hügelvolk bei Hose und Stiefeln (1,32 bis 1,35) einen eigenen Schnitt braucht, sollte der Chef am Bild entscheiden (**offen**).

## Tabelle über alle Familien

| Familie | Ursache | Beleg | Gegenprobe | Ausblenden reicht? | Stand |
|---|---|---|---|---|---|
| Rückenschild | 4 eine Haltung; 3 Statur nicht eingerechnet | 1142 Ecken, 12,8 cm (Rennen) | ja, beide | nein | belegt |
| Umhang (Breite je Weg) | 1 fünf Wege | Zwerg 0,878 gegen 0,989 m | ja (Mensch gleich) | nein | belegt |
| Umhang und Ärmel | 5 folgt dem Arm nicht; 3 Statur | 1508 von 3704 | ja (53 → 5) | nein | belegt |
| Kettenhemd | 2 gedehnt; 6 Lagen | 1,41 × 0,84; 755 Ecken gegen Hose | Kapuze als Vergleich; Lagen per Aufbau | für die Lagen ja | belegt, Lagen-Gegenprobe nicht gemessen |
| Hemd und Achsel (Leute) | 7 Haltung beim Anpassen | Zacharias’ Zahlen | offen | nein | gelesen |
| Kapuze | 8 fünf Flicken; Orkkopf | 6 / 10 / 20 Ecken | ja (Kopf getauscht) | Kragen ja | Held belegt, Garrick offen |
| Waffe in der Hand | offen | 82–144 Ecken, bis 1,9 cm | offen | nein | gemessen, Ursache offen |
| Waffe und Schild im Kampf, GOB_* | Regeln und Faktoren im Code | gelesen | offen | nein | gelesen |
| Statur allgemein | 3 | +32 % beim Menschen | zum Teil (Schild) | nein | belegt |

## Offen und Funde

- Kleiderbau nicht byte-gleich (Stufe 2), Stelle nicht eingegrenzt. An Cäsar.
- Orkstämmiger: je Figur 224 Fehler „Index out of bounds“ in `heldfigur.gd:2059/2061` (gleich_takten ändert Schlüsselzeiten in der Schleife). Nicht behoben.
- `schrank_M_KETTE` trug am alten Stand die Statur-Schlüssel doppelt (statur_schlank.001); am neuen Stand nicht nachgeprüft.
- Frauenkörper, Elf, die Leute (Garrick) und der Kampf sind nicht gemessen; das Werkzeug kann Frau und Elf (`--g=w`, `--volk=ELF`), die Läufe fehlen.
- Rechenkosten am A56 sind durchweg abgeleitet, nicht am Gerät gemessen. Sicher ist nur: Was im Bau gebacken wird, kostet zur Laufzeit nichts. Für ein bewegtes Tuch (Ursache 5a) braucht es eine Messung vor der Entscheidung.
- Die Bilder sind Belegbilder mit eigener Kamera und Mittagslicht, keine Vorlage nach der Signatur.

Geprüft an: 24 Messläufen der Matrix, 9 Gegenproben, Dateiprüfsummen gegen Cäsars Zweig, drei Bildtafeln selbst gesichtet (Schild steckt beim Rennen in Arm und Umhang; Zwergenumhang als Gegenstand breiter und an den Seiten gezackt; Ärmel sticht durch den Umhang; Kettenhemd des Zwergs quer gezogen, Splitter an den Schultern).
