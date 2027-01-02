# Gegenstände (erzeugt, nicht von Hand ändern)

Aus `tools/gegenstaende/gegenstaende.json` mit `python3 tools/gegenstaende.py` (458). Ändern nur in der Datendatei, dann das Werkzeug laufen lassen und beides committen. Werte „alt“ stammen aus der alten Fassung (SRD) und gelten nicht für das Bornimer Rollenspielsystem; „–“ heißt noch offen. Wer füllt: Jerry Stufe, Preis, Zustand, Beute (458.2); Tom Netz, Modell, Läden (458.3); Homer Namen und Texte (458.4).

**Stand:** 135 Gegenstände, davon 118 vollständig; Waffen 22, Schilde 3, Rüstung 40, Schmuck 4, Zauberfokus 3, Licht 1, Einzelstücke 16, Tränke 8, Wurfgeschosse 2, Munition 10, Nahrung 1, Rohstoffe 14, Werkzeug 3, Handlungsgegenstände 8.

**Güte** (je Fundstück, nicht je Gegenstand): Normal: Wirkung × 1, Preis × 1; Gut: Wirkung × 1,15, Preis × 1,5; Meisterhaft: Wirkung × 1,3, Preis × 2,5. Händler verkaufen Normal; in Kapitel 1 bringt gewöhnliche Beute höchstens Gut. Einzelstücke haben ihre feste Güte.

## Nach Art

### Waffen (22)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `dagger` | Dolch | haupthand | 1 | 2 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `shortsword` | Kurzschwert | haupthand | 1 | 10 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `scimitar` | Krummsäbel | haupthand | 1 | 25 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `handaxe` | Handbeil | haupthand | 1 | 5 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `mace` | Streitkolben | haupthand | 1 | 5 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `spear` | Speer | haupthand | 1 | 1 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `quarterstaff` | Kampfstab | haupthand | 1 | 1 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `rapier` | Rapier | haupthand | 2 | 25 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `longsword` | Langschwert | haupthand | 1 | 15 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `battleaxe` | Streitaxt | haupthand | 1 | 10 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `morningstar` | Morgenstern | haupthand | 3 | 15 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `warhammer` | Kriegshammer | haupthand | 2 | 15 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `wand` | Zauberstab | haupthand | 2 | 30 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `greatsword` | Zweihänder | beide_haende | 3 | 50 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `greataxe` | Großaxt | beide_haende | 3 | 30 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `maul` | Zweihandhammer | beide_haende | 4 | 10 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `halberd` | Hellebarde | beide_haende | 2 | 20 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `staff` | Magierstab | beide_haende | 2 | 40 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `shortbow` | Kurzbogen | beide_haende | 1 | 25 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `longbow` | Langbogen | beide_haende | 3 | 50 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `light_crossbow` | Armbrust | beide_haende | 2 | 25 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `throwing_knife` | Wurfmesser | haupthand | 1 | 2 | Eigenbau (Gemini, docs/gemini/waffen/modelle/waffen_wurfmesser.glb) | Laden Thessa | text |

### Schilde (3)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `shield` | Schild | nebenhand | 1 | 10 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `round_shield` | Rundschild | nebenhand | 1 | 10 | unser Netz (waffen.py, Jerry) | Laden Thessa; Beute | – |
| `tower_shield` | Turmschild | nebenhand | 5 | 60 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |

### Rüstung (40)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `hood` | Kapuze | kopf | 1 | 2 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `circlet` | Stirnreif | kopf | 2 | 15 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `leather_cap` | Lederkappe | kopf | 1 | 5 | Eigenbau (tools/blender348/v3/lederkappe_k1_032/, K1-032) | Laden Thessa; Beute | – |
| `helmet` | Helm | kopf | 2 | 15 | MakeHuman hats02 templar_knight_helmet (javherre, CC0; godot/figuren/QUELLE.txt), 2029 | Laden Thessa; Beute | – |
| `great_helm` | Topfhelm | kopf | 4 | 40 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `robe` | Robe | oberkoerper | 1 | 5 | unser Netz auf dem Kaufkörper (held3.py, kauf_kleid.py; 376.1) | Laden Thessa; Beute | – |
| `leather` | Lederrüstung | oberkoerper | 1 | 10 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `novice_habit` | Novizenkutte | oberkoerper | 1 | 10 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Fund Startausrüstung Klosterschüler (431h A, Werte wie Lederrüstung) | – |
| `forager_shirt` | Sammlerhemd | oberkoerper | 1 | 10 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Fund Startausrüstung Kräutersammler (431h A, Werte wie Lederrüstung) | – |
| `smith_shirt` | Schmiedehemd | oberkoerper | 1 | 10 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Fund Startausrüstung Schmiedelehrling (431h A, Werte wie Lederrüstung) | – |
| `wayfarer_shirt` | Wanderhemd | oberkoerper | 1 | 10 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Fund Startausrüstung Wanderer (431h A, Werte wie Lederrüstung) | – |
| `studded_leather` | Nietenleder | oberkoerper | 2 | 45 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `noble_doublet` | Wams | oberkoerper | 2 | 15 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `mage_jacket` | Magierjacke | oberkoerper | 2 | 12 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `chain_shirt` | Kettenhemd | oberkoerper | 1 | 50 | Eigenbau auf dem Kaufkörper (tools/blender348/v3/ruestungen_k1_029/, K1-029) | Laden Thessa; Beute | – |
| `scale_mail` | Schuppenpanzer | oberkoerper | 2 | 50 | Eigenbau auf dem Kaufkörper (tools/blender348/v3/ruestungen_k1_029/, K1-029) | Laden Thessa; Beute | – |
| `breastplate` | Brustplatte | oberkoerper | 4 | 400 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `half_plate` | Halbplatte | oberkoerper | 6 | 750 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `chain_mail` | Kettenpanzer | oberkoerper | 2 | 75 | Eigenbau auf dem Kaufkörper (tools/blender348/v3/ruestungen_k1_029/, K1-029) | Laden Thessa; Beute | – |
| `splint` | Schienenpanzer | oberkoerper | 4 | 200 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `plate` | Plattenpanzer | oberkoerper | 7 | 1500 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `wraps` | Armwickel | arme | 1 | 2 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `cuffed_sleeves` | Stulpenärmel | arme | 2 | 10 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `wide_sleeves` | Weite Ärmel | arme | 1 | 3 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `gloves` | Lederhandschuhe | arme | 1 | 5 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `bracers` | Armschienen | arme | 2 | 20 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `gauntlets` | Panzerhandschuhe | arme | 3 | 40 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `leggings` | Beinkleider | beine | 1 | 2 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `riding_breeches` | Reithose | beine | 1 | 8 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `scholars_trousers` | Gelehrtenhose | beine | 1 | 4 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `pilgrims_trousers` | Pilgerhose | beine | 1 | 3 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `boots` | Lederstiefel | beine | 1 | 5 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `chain_leggings` | Kettenbeinlinge | beine | 2 | 20 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0) mit Eigenbau-Textur (K1-029) | Laden Thessa; Beute | – |
| `greaves` | Beinschienen | beine | 3 | 40 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Laden Thessa; Beute | – |
| `cloak` | Umhang | umhang | 1 | 5 | unser Netz auf dem Kaufkörper (held3.py, kauf_kleid.py; 376.1) | Laden Thessa; Beute | – |
| `mantle` | Mantel | umhang | 3 | 30 | Eigenbau, fehlt (LISTE-NETZE.md) | Laden Thessa; Beute | – |
| `travel_cloak` | Reiseumhang | umhang | 1 | 35 | Eigenbau (tools/blender348/v3/umhang_schnitt.py, K1-031) | Laden Thessa; Beute | – |
| `mercenary_cloak` | Söldnerumhang | umhang | 2 | 35 | Eigenbau (tools/blender348/v3/umhang_schnitt.py, K1-031) | Laden Thessa; Beute | – |
| `scout_cloak` | Späherumhang | umhang | 2 | 35 | Eigenbau (tools/blender348/v3/umhang_schnitt.py, K1-031) | Laden Thessa; Beute | – |
| `ashen_mantle` | Aschenmantel | umhang | 4 | 110 | Eigenbau (tools/blender348/v3/umhang_schnitt.py, K1-031) | Beute | – |

### Schmuck (4)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `amulet` | Amulett | hals | 1 | 25 | keins: nur Bild im Inventar (455) | Laden Thessa; Beute | – |
| `talisman` | Talisman | hals | 3 | 60 | keins: nur Bild im Inventar (455) | Laden Thessa; Beute | – |
| `ring` | Ring | finger | 1 | 25 | keins: nur Bild im Inventar (455) | Laden Thessa; Beute | – |
| `signet` | Siegelring | finger | 3 | 60 | keins: nur Bild im Inventar (455) | Laden Thessa; Beute | – |

### Zauberfokus (3)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `orb` | Zauberkugel | nebenhand | 1 | 20 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `tome` | Foliant | nebenhand | 2 | 25 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |
| `holy_symbol` | Heiligensymbol | nebenhand | 1 | 5 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Laden Thessa; Beute | – |

### Licht (1)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `torch` | Fackel | nebenhand | 1 | 2 | – | Laden Thessa; Beute | netz, modell |

### Einzelstücke (16)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `ring_protection` | Ring des Ältesten (ring) | finger | 6 | 0 | keins: nur Bild im Inventar (455) | Handlung | – |
| `gauntlets_ogre` | Kroggs Pranken (gloves) | arme | 4 | 0 | Quaternius Modular Character Outfits – Fantasy (gekauft, CC0; LISTE-BESTAND.md Figuren) | Beute Krogg | – |
| `greataxe_grak` | Graks Kriegsaxt (greataxe) | beide_haende | 6 | 0 | unser Netz (waffen.py, Jerry) | Beute Grak | – |
| `longsword_oakford` | Klinge von Bornim (longsword) | haupthand | 3 | 0 | unser Netz (waffen.py, Jerry) | Fund | – |
| `staff_of_embers` | Glutstab (staff) | beide_haende | 3 | 0 | unser Netz (waffen.py, Jerry) | Fund | – |
| `rapier_whisper` | Flüsterklinge (dagger) | haupthand | 3 | 0 | unser Netz (waffen.py, Jerry) | Fund | – |
| `mace_of_dawn` | Morgenröte (mace) | haupthand | 3 | 0 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Fund | – |
| `greatsword_nameless` | Die Namenlose (greatsword) | beide_haende | 3 | 0 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Fund Truhe in der Blutzahnhöhle (cave_3, 870.14) | – |
| `spear_wolf` | Wolfsspieß (spear) | haupthand | 3 | 0 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Fund Truhe in der Blutzahnhöhle (cave_3, 870.14) | – |
| `longbow_blackyew` | Schwarzeibe (longbow) | beide_haende | 3 | 0 | unser Netz (waffen.py, Jerry) | Fund Truhe in der Blutzahnhöhle (cave_3, 870.14) | – |
| `throwing_knife_magpies` | Elstern (throwing_knife) | haupthand | 3 | 0 | Eigenbau (Gemini, docs/gemini/waffen/modelle/waffen_elstern_einzel.glb) | Fund Truhe in der Blutzahnhöhle (cave_3, 870.14) | – |
| `crossbow_nightwatch` | Nachtwache (light_crossbow) | beide_haende | 3 | 0 | Eigenbau Gemini (docs/gemini/waffen, keine Kaufware) | Fund Truhe in der Blutzahnhöhle (cave_3, 870.14) | – |
| `amulet_grimfang` | Grimmzahns Fang (amulet) | hals | 5 | 0 | keins: nur Bild im Inventar (455) | Beute Grimmzahn | – |
| `cloak_protection` | Wehrmantel (cloak) | umhang | 4 | 0 | unser Netz auf dem Kaufkörper (held3.py, kauf_kleid.py; 376.1) | Beute Riesenspinne | – |
| `cloak_thessa` | Thessas Pelzumhang (cloak) | umhang | 1 | 0 | unser Netz auf dem Kaufkörper (held3.py, kauf_kleid.py; 376.1) | Handlung Thessa, Auftrag Felle für den Winter (356.2) | text |
| `dagger_borin` | Borins Hauerdolch (dagger) | haupthand | 1 | 0 | unser Netz (waffen.py, Jerry) | Handlung Borin, Auftrag Hauer für den Schmied (356.2) | text |

### Tränke (8)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `potion` | Heiltrank | – | 1 | 25 | – | Laden Thessa; Laden Morwen; Herstellen Morwen (2× Heilkräuter, 5 Gold); Beute Riesenratte; Beute Wolf; Beute Wildschwein; Beute Riesen-Hundertfüßer; Beute Riesenfledermaus; Beute Riesenegel; Beute Goblin; Beute Goblin-Späher; Beute Goblin-Schamane; Beute Kobold; Beute Skelett; Beute Wiedergänger | – |
| `greater_potion` | Großer Heiltrank | – | 1 | 75 | – | Laden Thessa; Laden Morwen; Herstellen Morwen (3× Heilkräuter, 1× Fledermausflügel, 15 Gold); Beute Riesenspinne; Beute Goblin-Schamane; Beute Grabhund; Beute Säureschnecke; Beute Grimmzahn | – |
| `superior_potion` | Kostbarer Heiltrank | – | 1 | 200 | – | Laden Thessa | – |
| `remedy` | Kräutertrank | – | 1 | 20 | – | Laden Thessa; Laden Morwen; Herstellen Morwen (2× Heilkräuter, 2 Gold) | – |
| `stamina_potion` | Ausdauertrank | – | 1 | 25 | – | Laden Thessa; Laden Morwen | – |
| `spark_potion` | Leuchtfunke | – | 1 | 25 | – | Laden Thessa | – |
| `stoneskin_potion` | Felshaut | – | 1 | 40 | – | Laden Morwen | – |
| `berserker_potion` | Berserkertrank | – | 1 | 40 | – | Laden Morwen | – |

### Wurfgeschosse (2)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `alchemist_fire` | Brandflasche | – | 1 | 30 | – | Laden Thessa; Herstellen Morwen (1× Spinnendrüse, 5 Gold); Beute Goblin; Beute Goblin-Späher; Beute Kobold | – |
| `holy_water` | Weihwasser | – | 1 | 25 | – | Laden Thessa; Laden Morwen; Beute Skelett; Beute Wiedergänger; Beute Grabhund | – |

### Munition (10)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `arrow_whittled` | Geschnitzter Pfeil | – | 1 | 0 | – | Herstellen Lagerfeuer | text |
| `arrow_wood` | Holzpfeil | – | 1 | 10 | – | Laden Thessa; Beute Goblin-Späher | text |
| `arrow_steel` | Pfeil mit Stahlspitze | – | 1 | 15 | – | Laden Thessa | text |
| `arrow_poison` | Giftpfeil | – | 1 | 20 | – | Laden Thessa | text |
| `arrow_fire` | Brandpfeil | – | 1 | 25 | – | Laden Thessa | text |
| `bolt_whittled` | Geschnitzter Bolzen | – | 1 | 0 | – | Herstellen Lagerfeuer | text |
| `bolt_wood` | Holzbolzen | – | 1 | 10 | – | Laden Thessa; Beute Goblin | text |
| `bolt_steel` | Bolzen mit Stahlspitze | – | 1 | 15 | – | Laden Thessa | text |
| `bolt_poison` | Giftbolzen | – | 1 | 20 | – | Laden Thessa | text |
| `bolt_fire` | Brandbolzen | – | 1 | 25 | – | Laden Thessa | text |

### Nahrung (1)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `roast_meat` | Gebratenes Fleisch | – | 1 | 16 | – | Herstellen Lagerfeuer (1× Rohes Fleisch) | – |

### Rohstoffe (14)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `raw_meat` | Rohes Fleisch | – | 1 | 6 | – | Beute Riesenratte; Beute Wolf; Beute Wildschwein; Beute Grimmzahn | – |
| `herbs` | Heilkräuter | – | 1 | 8 | – | Sammeln | – |
| `wolf_pelt` | Wolfsfell | – | 1 | 24 | – | Beute Wolf; Beute Grimmzahn | – |
| `boar_tusk` | Keilerhauer | – | 1 | 20 | – | Beute Wildschwein | – |
| `spider_gland` | Spinnendrüse | – | 1 | 30 | – | Beute Riesenspinne | – |
| `spider_silk` | Spinnseide | – | 1 | 20 | – | Beute Riesenspinne (870.6; Feuer verbrennt sie, LISTE-BESTIARIUM.md) | – |
| `bat_wing` | Fledermausflügel | – | 1 | 16 | – | Beute Riesenfledermaus | – |
| `small_pelt` | Fell, klein | – | 1 | 8 | – | Zerlegen Riesenratte | – |
| `teeth` | Wolfszähne | – | 1 | 10 | – | Zerlegen Wolf | – |
| `bone` | Knochen | – | 1 | 4 | – | Zerlegen Skelett | – |
| `hide` | Schwarte | – | 1 | 12 | – | Zerlegen Wildschwein | – |
| `chitin_plates` | Panzerplatten | – | 1 | 10 | – | Zerlegen Riesen-Hundertfüßer | – |
| `acid` | Säure | – | 1 | 20 | – | Zerlegen Säureschnecke | – |
| `venom_gland` | Giftdrüse | – | 1 | 20 | – | Zerlegen Riesen-Hundertfüßer | – |

### Werkzeug (3)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `bandage` | Verband | – | 1 | 8 | – | Laden Osric; Laden Thessa | netz, modell |
| `repair_kit` | Reparaturset | – | 1 | 10 | – | Laden Thessa | netz, modell |
| `lockpick` | Dietrich | – | 1 | 5 | – | Laden Thessa | netz, modell |

### Handlungsgegenstände (8)

| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |
|---|---|---|---|---|---|---|---|
| `gwenna_ring` | Gwennas Ring | – | 1 | 0 | – | Handlung | – |
| `grey_rag` | Grauer Fetzen | – | 1 | 0 | – | Handlung | – |
| `bottomless_bag` | Nimmersatt-Beutel | – | 1 | 0 | – | Beute Grimmzahn | – |
| `smoke_bundle` | Rauchbündel | – | 1 | 0 | – | Handlung | – |
| `rusty_key` | Rostiger Schlüssel | – | 1 | 0 | – | Beute Krogg | – |
| `grak_key` | Graks Schlüssel | – | 1 | 0 | – | Beute Grak | – |
| `sun_amulet` | Sonnenamulett | – | 1 | 0 | – | Beute Grak | – |
| `prophet_letter` | Versiegelter Brief | – | 1 | 0 | – | Beute Grak | – |

## Nach Bezugsweg

### Laden

- **Thessa:** Kapuze, Stirnreif, Lederkappe, Helm, Topfhelm, Robe, Lederrüstung, Nietenleder, Wams, Magierjacke, Kettenhemd, Schuppenpanzer, Brustplatte, Halbplatte, Kettenpanzer, Schienenpanzer, Plattenpanzer, Armwickel, Stulpenärmel, Weite Ärmel, Lederhandschuhe, Armschienen, Panzerhandschuhe, Beinkleider, Reithose, Gelehrtenhose, Pilgerhose, Lederstiefel, Kettenbeinlinge, Beinschienen, Umhang, Mantel, Dolch, Kurzschwert, Krummsäbel, Handbeil, Streitkolben, Speer, Kampfstab, Rapier, Langschwert, Streitaxt, Morgenstern, Kriegshammer, Zauberstab, Zweihänder, Großaxt, Zweihandhammer, Hellebarde, Magierstab, Kurzbogen, Langbogen, Armbrust, Wurfmesser, Reiseumhang, Söldnerumhang, Späherumhang, Amulett, Talisman, Ring, Siegelring, Schild, Rundschild, Turmschild, Fackel, Zauberkugel, Foliant, Heiligensymbol, Heiltrank, Großer Heiltrank, Kostbarer Heiltrank, Kräutertrank, Verband, Ausdauertrank, Leuchtfunke, Brandflasche, Weihwasser, Reparaturset, Dietrich, Holzpfeil, Pfeil mit Stahlspitze, Giftpfeil, Brandpfeil, Holzbolzen, Bolzen mit Stahlspitze, Giftbolzen, Brandbolzen
- **Morwen:** Heiltrank, Großer Heiltrank, Kräutertrank, Ausdauertrank, Weihwasser, Felshaut, Berserkertrank
- **Osric:** Verband

### Beute

- Kapuze, Stirnreif, Lederkappe, Helm, Topfhelm, Robe, Lederrüstung, Nietenleder, Wams, Magierjacke, Kettenhemd, Schuppenpanzer, Brustplatte, Halbplatte, Kettenpanzer, Schienenpanzer, Plattenpanzer, Armwickel, Stulpenärmel, Weite Ärmel, Lederhandschuhe, Armschienen, Panzerhandschuhe, Beinkleider, Reithose, Gelehrtenhose, Pilgerhose, Lederstiefel, Kettenbeinlinge, Beinschienen, Umhang, Mantel, Dolch, Kurzschwert, Krummsäbel, Handbeil, Streitkolben, Speer, Kampfstab, Rapier, Langschwert, Streitaxt, Morgenstern, Kriegshammer, Zauberstab, Zweihänder, Großaxt, Zweihandhammer, Hellebarde, Magierstab, Kurzbogen, Langbogen, Armbrust, Reiseumhang, Söldnerumhang, Späherumhang, Aschenmantel, Amulett, Talisman, Ring, Siegelring, Schild, Rundschild, Turmschild, Fackel, Zauberkugel, Foliant, Heiligensymbol
- **Krogg:** Kroggs Pranken, Rostiger Schlüssel
- **Grak:** Graks Kriegsaxt, Graks Schlüssel, Sonnenamulett, Versiegelter Brief
- **Grimmzahn:** Grimmzahns Fang, Großer Heiltrank, Rohes Fleisch, Wolfsfell, Nimmersatt-Beutel
- **Riesenspinne:** Wehrmantel, Großer Heiltrank, Spinnendrüse
- **Riesenratte:** Heiltrank, Rohes Fleisch
- **Wolf:** Heiltrank, Rohes Fleisch, Wolfsfell
- **Wildschwein:** Heiltrank, Rohes Fleisch, Keilerhauer
- **Riesen-Hundertfüßer:** Heiltrank
- **Riesenfledermaus:** Heiltrank, Fledermausflügel
- **Riesenegel:** Heiltrank
- **Goblin:** Heiltrank, Brandflasche, Holzbolzen
- **Goblin-Späher:** Heiltrank, Brandflasche, Holzpfeil
- **Goblin-Schamane:** Heiltrank, Großer Heiltrank
- **Kobold:** Heiltrank, Brandflasche
- **Skelett:** Heiltrank, Weihwasser
- **Wiedergänger:** Heiltrank, Weihwasser
- **Grabhund:** Großer Heiltrank, Weihwasser
- **Säureschnecke:** Großer Heiltrank
- **Riesenspinne (870.6; Feuer verbrennt sie, LISTE-BESTIARIUM.md):** Spinnseide

### Herstellen

- **Morwen:** Heiltrank, Großer Heiltrank, Kräutertrank, Brandflasche
- **Lagerfeuer:** Gebratenes Fleisch, Geschnitzter Pfeil, Geschnitzter Bolzen

### Sammeln

- Heilkräuter

### Fund

- **Startausrüstung Klosterschüler (431h A, Werte wie Lederrüstung):** Novizenkutte
- **Startausrüstung Kräutersammler (431h A, Werte wie Lederrüstung):** Sammlerhemd
- **Startausrüstung Schmiedelehrling (431h A, Werte wie Lederrüstung):** Schmiedehemd
- **Startausrüstung Wanderer (431h A, Werte wie Lederrüstung):** Wanderhemd
- Klinge von Bornim, Glutstab, Flüsterklinge, Morgenröte
- **Truhe in der Blutzahnhöhle (cave_3, 870.14):** Die Namenlose, Wolfsspieß, Schwarzeibe, Elstern, Nachtwache

### Handlung

- Ring des Ältesten, Gwennas Ring, Grauer Fetzen, Rauchbündel
- **Thessa, Auftrag Felle für den Winter (356.2):** Thessas Pelzumhang
- **Borin, Auftrag Hauer für den Schmied (356.2):** Borins Hauerdolch

### Zerlegen

- **Riesenratte:** Fell, klein
- **Wolf:** Wolfszähne
- **Skelett:** Knochen
- **Wildschwein:** Schwarte
- **Riesen-Hundertfüßer:** Panzerplatten, Giftdrüse
- **Säureschnecke:** Säure

## Spalten der Datendatei

| Spalte | Pflicht | Bedeutung |
|---|---|---|
| `id` | ja | feste Kennung, klein mit Unterstrich, nie aendern (Spielstaende) |
| `name` | ja | {de, en} |
| `art` | ja | eine aus ARTEN |
| `gruppe` | nein | nur Waffen: Waffengruppe des BRS (werte.json „waffen“), liest BrsHeld.WAFFE_GRUPPE (161 Schritt 1) |
| `kampftasche` | nein | im Kampf aus der Tasche (161 Schritt 1, früher werte.json kampftasche und spiel.gd KAMPF_TASCHE): {folge, art trinken/werfen/licht, heilt_zustaende, regel = Eintrag in werte.json kampftraenke} |
| `ding` | nein | Ding im Beutel (161 Schritt 1, früher texte.json dinge und sprache.gd DINGE): {folge, art POTION/BOMB/KEY/…, seltenheit, kurz, heilt_leiden}; Name und Text aus name/text |
| `form` | nein | Ausrüstung als Grundform des BRS (161 Schritt 1, früher held.json grundformen und grundform_reihe): {folge, geschlecht, slot, art, gewicht, schadensart, finesse, fern, zweihaendig, fokus, vielseitig, reichweite, schaden, ruestung; wuerfe = Zahl im Kampf bei Waffen, die man wirft (Bündel), nach einem Sieg alle wieder da, nach Niederlage oder Flucht fehlen die geworfenen; beute: false = nicht in zufälliger Beute; zusatz = feste Zusatzeigenschaften [[Kennung, Wert]], die jedes Stück hat (beute.gd mit_fest)}; Name aus name, Preis/Stufe aus preis/stufe |
| `wirkung` | nein | Kurzzeile der Wirkung im Laden {de, en}, {0} = Zahl aus den Regeln (161 Schritt 1, früher ladenschirm.gd KURZ) |
| `tragart` | nein | wie die Waffe unterwegs getragen wird: stab, schulter, bogen, armbrust; Fokus in der linken Hand: buch, symbol (161 Schritt 1, früher tragen.gd ARTEN) |
| `platz` | nein | eine aus PLAETZE oder null (nicht anlegbar) |
| `grip_l_lokal` | nein | nur Waffen, die der Held beidhändig führt: Griffpunkt der linken Hand [x, y, z] in m ab der rechten Faust, y zur Spitze (K1-037, K1-038); Haltung, Gang und Hiebe für alle gemeinsam in werte.json zweihand_haltung |
| `stufe` | nein | Heldenstufe ab der erhaeltlich (BRS); null = offen |
| `preis` | nein | Grundpreis in Gold (BRS, vor Ruf); 0 = unverkaeuflich; null = offen |
| `netz` | nein | Modellnetz (455), z. B. Datei im Kaufrepo |
| `teil` | nein | 431h Stufe 2: Teile im Kleiderschrank (held_klassen.py SCHRANK_TEILE), Liste; leer = das Teil der eigenen Tracht (1569) |
| `cape_schnitt` | nein | K1-031: nur Umhänge: Schnitt aus godot/daten/umhang.json „schnitte“ (reise, soeldner, dieb, asche); ohne = der heutige Umhang |
| `cape_textur` | nein | K1-031: nur Umhänge: Stoff, wenn er vom Schnitt abweicht (Name des Bilds godot/daten/<name>.bild) |
| `material` | nein | Material des Netzes (455); bei Sammelgut und Nahrung die Stoffart fuer die Last (werte.json tragkraft last_stoff, 2.9) |
| `zeichen` | nein | Zeichnung/Tusche des Netzes (455) |
| `modell` | nein | Quelle und Lizenz des Modells (LISTE-BESTAND.md) |
| `bezug` | ja | Liste von {weg, wo?, rezept?, gold?, immer?}; weg aus WEGE; gold = Lohn des Herstellers; immer: true = Ausrüstung liegt in jeder Ware (beute.gd ladenware) |
| `last` | nein | 2.9: Last dieses Stuecks, nur wenn sie vom Grundwert seiner Art abweicht (werte.json tragkraft) |
| `zustand` | nein | true = nutzt sich ab (Abnutzung, Reparatur); null = offen |
| `text` | nein | {de, en}, ein Satz (Homer) |
| `grundform` | nein | bei Einzelstuecken: id der Grundform |
| `einzel` | nein | bei Einzelstuecken: Werte nach dem BRS {seltenheit, guete, zusatz} (161 Schritt 1, frueher werte.json gegenstaende.einzelstuecke) |
| `alt` | nein | Werte der alten Fassung (SRD), gelten nicht; Hilfe beim Uebertragen, faellt mit Stufe 6 |

Arten: waffe, schild, ruestung, schmuck, fokus, licht, einzelstueck, trank, wurf, munition, nahrung, rohstoff, werkzeug, handlung. Plätze: arme, beide_haende, beine, finger, hals, haupthand, kopf, nebenhand, oberkoerper, umhang. Bezugswege: laden, beute, herstellen, sammeln, fund, handlung, zerlegen.
