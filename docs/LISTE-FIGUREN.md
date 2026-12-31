# Figuren

Nachschlagen (70.5, Nutzer 14.10.): wie wiederkehrende Leute und einmalige Monster aussehen, damit man sie auf der Karte, im Kampf und in Zwischenbildern wiedererkennt. **Die einzige Quelle fürs Aussehen**; Code-Kommentare beschreiben die Umsetzung, der Storyplan nur Rolle und Handlung. Gewöhnliche Monster (je drei Varianten) nur mit ihrer Abnahmeliste (348.11, unten).

- **Merkmal** = woran man die Figur auch von hinten oder als Schattenriss erkennt (70.2, `DESIGN-STIL.md` „Zwischensequenzen“). Es bleibt in jedem Bild gleich. Waffen nur in Worten, bei kämpfenden Figuren; Kampfwerte stehen in `core` (146).
- **Charakter** = ein bis zwei Wörter; Dialoge und Gesten folgen ihm.
- **Schlüssel** = je Figur eins: die Geste zum goldenen Zeichen (134.2, im Spiel seit Build 23) oder, wo der Held die Figur nicht trifft, ein Satz aus freigegebenen Texten. Gesten: **Hand** (kurz heben), **Winken** (zweimal heran), **Nicken** (zweimal), **Merkmal** (das gehaltene Ding kurz anheben), je etwa eine Sekunde; wer keine hat, hebt die Hand. Nicken nur bei ruhigen Figuren, auf dem Handy zählt der Umriss.
- Einmalige Monster gibt es nur in einer Form (`DESIGN-STIL.md`, Ausnahme einmalige Monster).
- Neue Figur oder Änderung: Vorschlag an den Berater (Grundsatzfrage Aussehen), Eintrag hier nach Ja des Nutzers. „neu“ = beschlossen, im Spiel noch nicht gebaut.

## Kapitel 1: Bornim und Wald

| Figur | Umriss, Statur | Merkmal | Kleidung, Farben | Charakter | Schlüssel | Klang, Handlung | Ort |
|---|---|---|---|---|---|---|---|
| Ältester Aldric | alt, hager, langer weißer Bart | Stab quer auf der Schulter | Robe Pflaume, dunkler Umhang | würdevoll, besorgt | Merkmal: Stab von der Schulter heben | – | Ältestenhaus |
| Rowena | kräftig, Ärmel hochgekrempelt | helle Schürze; neu: Krug in der Hand | braune Wolle | herzlich, resolut | Merkmal: Krug heben, prostet zu | Wischen, Einschenken | Gasthaus |
| Schwester Lyra | schlank | Stirnreif | weiße Robe | ernst, ahnungsvoll | Nicken | – | Tempel (vorher Höhle) |
| Bruder Osric | mittel, kahl | Sonne auf der Brust; in Szenen eine Kerze | ungefärbte Wolle | sanft, fürsorglich | Hand, offen wie zum Segen | – | Tempel |
| Wache Jorin | kräftig, Kettenhemd, Helm | Speer auf der Schulter, blauer Wappenrock | Dorfblau | pflichtbewusst | Winken, knapp | – | Schlagbaum |
| Thessa | mittel, wohlhabend | Reiseumhang | Rost und Ocker | geschäftstüchtig | Winken, lockt Kundschaft | – | Kramladen |
| Borin | Zwerg, kräftig | Hammer auf der Schulter | Schmiedeleder | brummig, besserwisserisch | Merkmal: Becher heben | Becher, Stuhl, Husten | Gasthaus, am Tisch |
| Jäger Garrick | breit, kurzer Vollbart | Kapuze, Langbogen quer über dem Rücken | dunkles Oliv, dunkles Leder | wortkarg, unterstützend | Nicken | – | Lagerfeuer im Wald |
| Kräuterfrau Morwen | alt, schlank, graues Haar | Kapuze; neu: Kräuterbündel am Gürtel | Moosgrün | wissend, verschlossen | Winken, langsam | – | Tiefer Flüsterwald |
| Gwenna | mittel, Fischerin | neu: Tobins Ring an einer Schnur um den Hals | schlammiges Grün, Schal | trauernd, misstrauisch | Hand, zögernd | – | Dorf |
| Pim | Kind, klein | zu großer Kittel | Graublau | neugierig, schwärmerisch | Hand, schnell hin und her | – | Dorf |
| Bauer Bram | breit, sonnenverbrannt, Bart | grobes Leinenhemd | Leinen, Erdbraun | bodenständig | Hand | – | Dorf |
| Liska | schlank, Magd | Kopftuch | verblichenes Rot | scheu, klatschfreudig | Nicken | – | Dorf |
| Der alte Kael | sehr alt, gebeugt | Wolldecke um die Schultern, angesengte Laterne; Familienzeichen Raute mit Balken (alte Hausmarke; dasselbe Zeichen über der Tür seines Elternhauses in Aschfurt, 6d); in Kapitel 1 steht die Laterne auf einem kniehohen Steinsockel neben seiner Tür, Zeichen in den Sockel gemeißelt, nachts schwach bernsteinfarben brennend (80, 80a) | Wolldecke | verbittert, wissend | Merkmal: Laterne heben (80) | Husten, Stock auf Holz; sitzt nach der Tempelszene vor dem Haus, dreht die Laterne, schaut nach Süden | eigenes Haus |

Noch ohne Aussehen: Bäcker Edrik (verängstigt; Schlüssel `[73b.edrik]` „Ich mach nicht auf. Für niemanden.“). Schmied Dorran entfällt (Chef 09.12., 22:22): Borin ist der einzige Schmied, bei 30/13 steht seine ausgebrannte Schmiede.

**Einmalige Monster**

| Figur | Umriss, Statur | Merkmal | Farben | Charakter | Schlüssel | Ort |
|---|---|---|---|---|---|---|
| Krogg der Grobian (Bärenschrat) | über 2 m, zottig, schwer, lange Arme, gebeugte Schultern | Morgenstern, schwarz von altem Blut; Schlüssel am Gürtel | Fell lohfarben bis rostbraun, dunkle Mähne | dumpf, hörig | „Schlüssel gehört Krogg! Grak sagt: niemand kommt durch!“ | Höhle, Ostflügel |
| Hauptmann Grak (Hobgoblin) | größer und breiter als ein Mensch, aufrecht und gedrillt | Kriegsaxt in beiden Händen, roter Hauptmannsumhang, barhäuptig mit Haarknoten und Kriegsbemalung | Haut dunkelorange bis rotbraun, Halbplatte | grausam, gerissen | „Der Prophet zahlt in Gold für jede Seele, die ich ihm bringe.“ | Höhle, Halle im Norden |
| Grimmzahn (Leitwolf) | Wolf, ein Fünftel größer | Narbe übers Auge, eingerissenes Ohr, rot glühende Augen | fast schwarz | herrisch | `[24.gegner.grimmzahn.2]` „Das Rudel verstummt. Grimmzahn tritt vor.“ | Tiefer Flüsterwald, Norden |
| Der Graue Prophet | nie zu sehen | Siegel: offenes graues Auge | Grau | offen (Storyplan) | „Der Tag der Asche naht.“ (Brief) | – |

## Kapitel 2: Südstraße, Schilfrode, Graumoor, Aschfurt

Leute aus Schilfrode tragen einen **Ölhaut-Umhang**; daran erkennt man sie auch als Opfer wieder. Gesten sind Vorschlag Homer (noch nicht gebaut); Schlüsselsätze kommen mit den Texten Kapitel 2 (41).

| Figur | Umriss, Statur | Merkmal | Kleidung, Farben | Charakter | Schlüssel | Klang, Handlung | Ort |
|---|---|---|---|---|---|---|---|
| Fuhrmann Jorrit | stämmig, mittleres Alter | breitkrempiger Hut, Peitsche am Gürtel, verbundener Unterarm | Ölhaut | ängstlich, redlich | Winken, hastig, hinter dem Wagen hervor | Seufzer; duckt sich hinter den Wagen, späht die Straße hinunter | Südstraße, dann Schilfrode/Bornim |
| Tobin | abgemagert, Bart verwildert, nie ganz aufrecht | reibt den leeren Ringfinger, grauer Stofffetzen ums Handgelenk | – | gebrochen | Nicken, kaum | sitzt zu Hause still neben Gwenna (oder bei Merle, 5e) | Kultlager, dann Bornim oder Schilfrode |
| Fährmann Ansel | hager | langer Stakstock (senkrecht, viel länger als Stab und Speer) | Ölhaut | still, beharrlich | Merkmal: Stakstock heben | Wasser gegen den Kahn, Seil knarrt; flickt bei Tag ein Seil | Fähranleger |
| Merle | – | Kopftuch, Korb mit Schilf | Ölhaut | wartend, zäh | Hand | schaut die Straße nach Norden hinunter, später flicht sie Schilfmatten | Schilfrode, Dorfrand |
| Fenn, Sohn von Merle und Ansel | jung | graue Kutte über Ölhaut | Grau | verblendet | – | Wache am Steg des Kultlagers (5a) | Kultlager |
| Händler Wendel | – | Stand unter Schilfdach | – | geschäftig | Winken | wischt den Tresen, ordnet Kisten | Schilfrode |

**Einmalige Gegner**

| Figur | Umriss, Statur | Merkmal | Farben | Charakter | Ort |
|---|---|---|---|---|---|
| Hauptmann Vesk | ehemaliger Zöllner | schwarze Rabenfedern am Helm, Säbel, Silberbeutel (klirrt bei jedem Schritt) | verblichenes Zöllnerwams über Kettenhemd, langer Mantel | gierig, verschlagen | Rabenschanze |
| Rask, Aufseher der Grauen (Aussehen offen) | – | – | graue Kutte | hart | Kultlager |
| Der Aschenpriester | – | Räuchergefäß mit Glut an einer Kette, offenes graues Auge auf der Brust, Gesicht mit Asche geweißt | graue Robe mit verkohltem Saum | fanatisch | Aschfurt, Kapelle |
| Gruft-Unhold | ausgezehrt, lange Klauen | Reste eines Ölhaut-Umhangs | graue Haut, tote Augen | – | Aschfurt, Kapelle |

<!-- figuren.py: Anfang (erzeugt, nicht von Hand ändern; python3 tools/figuren.py) -->

## Monster im Spiel (erzeugt, 649.2)

Erzeugt von `tools/figuren.py` aus den Quellen, die das Spiel liest (Kopf des Werkzeugs); ändern dort, nicht hier. Klänge: Zahl der Fassungen je Anlass (Ziel drei). Bewegungen im Kampf stehen erst nach dem Kampfbau fest (`--modelle`); hier die der Kartenmodelle.

| Kennung | Name | Gruppe | Stufe, Leben, Schutz, Angriff/Abwehr, Schaden | Art, Schwäche | Handlungen | Sonderregel, Beute | Auftritt | Kampfgruppe |
|---|---|---|---|---|---|---|---|---|
| `giant_rat` | Riesenratte / Giant Rat | Tier | 1, 20, 1, 10/5, 3 | nah, feuer ×1,5 | bite | NONE, stich; potion 8 %, raw_meat 30 % | forest Tag 22 %, cave Tag 6 % | RATTE: 1 × giant_rat |
| `kobold` | Kobold / Kobold | Kobold | 1, 24, 1, 10/5, 3 | nah | stab | NONE, stich; potion 12 %, alchemist_fire 4 % | forest Tag 10 %, forest Nacht 10 %, deep_forest Tag 14 %, deep_forest Nacht 10 % | KOBOLDS: 3 × kobold |
| `stirge` | Riesenegel / Giant Leech | Tier | 1, 18, 2, 15/9, 3 | nah, feuer ×1,5 | sucker | BLOOD_DRAIN, stich; potion 6 % | forest Tag 6 %, forest Nacht 10 %, deep_forest Tag 8 %, deep_forest Nacht 8 % | LEECHES: 1 × stirge |
| `wolf` | Wolf / Wolf | Tier | 2, 25, 1, 15/12, 6 | nah, feuer ×1,5 | pounce, circle | KNOCKDOWN, stich; potion 12 %, raw_meat 60 %, wolf_pelt 45 % | forest Tag 20 %, forest Nacht 24 %, deep_forest Tag 22 %, deep_forest Nacht 22 % | RUDEL: Leitwolf mit 1–2 Jungwolf |
| `boar` | Wildschwein / Boar | Tier | 2, 29, 0, 10/8, 3 | nah, stich ×1,5, schnitt ×0,5 | tusks | NONE, schnitt; potion 8 %, raw_meat 80 %, boar_tusk 50 % | forest Tag 10 %, deep_forest Tag 14 % | BOARS: 1 × boar |
| `giant_centipede` | Riesen-Hundertfüßer / Giant Centipede | Tier | 2, 22, 1, 15/12, 3 | nah, wucht ×1,5, stich ×0,5 | poison_claws | POISON, stich; potion 10 % | forest Tag 7 %, deep_forest Tag 8 % | CENTIPEDES: 1 × giant_centipede |
| `goblin` | Goblin / Goblin | Goblin | 2, 18, 2, 15/16, 5 | nah | slash, flank | NONE, schnitt; potion 15 %, alchemist_fire 6 % | forest Tag 17 %, forest Nacht 10 %, deep_forest Tag 12 %, cave Tag 23 % | GOBLINS: 3 × goblin |
| `goblin_archer` | Goblin-Späher / Goblin Scout | Goblin | 2, 22, 1, 15/12, 5 | fern | aim, shadow | NONE, stich; potion 15 %, alchemist_fire 5 % | forest Tag 8 %, deep_forest Tag 8 %, cave Tag 12 % | SCOUTS: 3 × goblin_archer |
| `skeleton` | Skelett / Skeleton | Untoter | 2, 36, 1, 15/12, 5 | nah, wucht ×1,5, stich ×0,5, gift ×0 | stab | NONE, stich; potion 8 %, holy_water 4 % | forest Nacht 18 %, deep_forest Nacht 16 %, cave Tag 14 % | SKELETT: 1 × skeleton |
| `zombie` | Wiedergänger / Revenant | Untoter | 2, 44, 0, 10/2, 3 | nah, feuer ×1,5, gift ×0 | claw | UNDEAD_FORTITUDE, wucht; potion 10 %, holy_water 6 % | forest Nacht 14 %, deep_forest Nacht 12 %, cave Tag 9 % | WIEDERGAENGER: 1 × zombie |
| `giant_bat` | Riesenfledermaus / Giant Bat | Tier | 3, 46, 1, 20/17, 5 | nah, stich ×1,5 | bite | EVASIVE, stich; potion 10 %, bat_wing 60 % | forest Nacht 14 %, deep_forest Nacht 16 %, cave Tag 12 % | FLEDERMAUS: 1 × giant_bat |
| `goblin_shaman` | Goblin-Schamane / Goblin Shaman | Goblin | 3, 29, 1, 15/15, 4 | zauber, stich ×1,5, feuer ×0,5 | slash, flank (wie goblin) | SHAMAN, wucht; potion 25 %, greater_potion 6 % | deep_forest Tag 6 %, cave Tag 8 % | SHAMANS: 3 × goblin_shaman |
| `giant_spider` | Riesenspinne / Giant Spider | Tier | 4, 43, 2, 25/24, 7 | nah, feuer ×1,5, gift ×0,5 | venom, web | POISON, stich; greater_potion 15 %, spider_gland 60 %, spider_silk 50 % | deep_forest Tag 2 %, deep_forest Nacht 2 %, cave Tag 5 % | SPINNE: 1 × giant_spider |
| `great_spider` | Tiefwaldspinne / Deepwood Spider | Tier | 5, 56, 2, 28/27, 8 | nah, feuer ×1,5, gift ×0,5 | venom, web (wie giant_spider) | POISON, stich; greater_potion 15 %, spider_gland 60 %, spider_silk 50 % | deep_forest Tag 6 %, deep_forest Nacht 8 % | SPINNE2: 1 × great_spider |
| `ghoul` | Grabhund / Grave Hound | Untoter | 4, 37, 1, 25/20, 6 | nah, licht ×1,5, gift ×0 | bite | PARALYZE, schnitt; greater_potion 15 %, holy_water 6 % | deep_forest Nacht 6 %, cave Tag 6 % | GRABHUND: 1 × ghoul |
| `ochre_jelly` | Säureschnecke / Acid Slug | Tier | 5, 44, 0, 30/17, 5 | nah, feuer ×1,5, saeure ×0 | tongue | ACID, wucht; greater_potion 20 % | cave Tag 3 % | SLUGS: 1 × ochre_jelly |
| `bugbear` | Krogg der Grobian / Krogg the Brute | Bärenschrat | 4, 55, 2, 20/28, 7 | nah | morningstar, paw | SURPRISE_ATTACK, stich; rusty_key 100 % | – | KROGG: 1 × bugbear |
| `dire_wolf` | Grimmzahn, der Leitwolf / Grimfang, the Pack Leader | Tier | 5, 55, 2, 22/29, 7 | nah | pounce, circle (wie wolf) | KNOCKDOWN, stich; greater_potion 50 %, wolf_pelt 100 %, raw_meat 100 % | – | GRIMM: mit Leibwache: 2 × Wolf |
| `hobgoblin_captain` | Hauptmann Grak / Captain Grak | Goblin-Hauptmann | 6, 60, 2, 25/38, 7 | nah | heavy, breakthrough, call, gather | NONE, schnitt; sun_amulet 100 %, prophet_letter 100 %, grak_key 100 % | – | GRAK: 1 × hobgoblin_captain |

### Klang, Aussehen, Bewegungen

| Kennung | Stimme | Angriff | Treffer | Tod | Stimme (Ruhe) | Trefferklang | Aussehen | Ruhe auf der Karte | Bewegungen (Karte) |
|---|---|---|---|---|---|---|---|---|---|
| `giant_rat` | giant_rat | 3 | 3 | 3 | 3 | bite | braun, grau, schwarz | Lefzen | Stehen, Gehen, Hocke, Biss, Sprung, Treffer, Ausweichen, Tod, Lefzen, Drohen |
| `kobold` | kobold | 3 | 3 | 3 | 3 | hit_pierce | kappe, schild, fell | – | – |
| `stirge` | stirge | 3 | 3 | 3 | 3 | hit_pierce | Kaufhäute (erst im Kampfbau) | Umsehen | – |
| `wolf` | wolf | 3 | 3 | 3 | 3 | bite | grau, dunkel, rost, asche | Lefzen, UmsehenL, UmsehenR, Scharren, Hecheln, Knurren, HockeUmsehenL, HockeUmsehenR, HockeHecheln, HockeKnurren | Stehen, Gehen, Hocke, Sprung, Biss, Treffer, Ausweichen, Tod, Heulen, Lefzen, Scharren, ScharrenR |
| `boar` | boar | 3 | 3 | 3 | 3 | hit_smash | dunkel, grau, rost | Fressen | Stehen, Gehen, Hocke, Hauer, Ansturm, Treffer, Ausweichen, Tod, Schnauben, Scharren, ScharrenR, Drohen |
| `giant_centipede` | giant_centipede | 3 | 3 | 3 | 3 | bite | Kaufhäute (erst im Kampfbau) | – | – |
| `goblin` | goblin | 3 | 3 | 3 | 3 | hit_slash | leder, kappe, helm | – | – |
| `goblin_archer` | goblin | 3 | 3 | 3 | 3 | arrow | kapuze, kappe, fell | – | – |
| `skeleton` | skeleton | 3 | 3 | 3 | 3 | hit_pierce | schwert, schild, speer | – | – |
| `zombie` | zombie | 3 | 3 | 3 | 3 | hit_smash | lumpen, hemd, kette | Lauern | – |
| `giant_bat` | giant_bat | 3 | 3 | 3 | 3 | bite | braun, schwarz, grau | Lefzen | – |
| `goblin_shaman` | goblin | 3 | 3 | 3 | 3 | hit_smash | robe, fell, beides | – | – |
| `giant_spider` | giant_spider | 3 | 3 | 3 | 3 | bite | Kaufhäute (erst im Kampfbau) | Lefzen | – |
| `great_spider` | giant_spider | 3 | 3 | 3 | 3 | bite | Kaufhäute (erst im Kampfbau) | Lefzen | – |
| `ghoul` | ghoul | 3 | 3 | 3 | 3 | hit_slash | Kaufhäute (erst im Kampfbau) | Lefzen, Umsehen | – |
| `ochre_jelly` | ochre_jelly | 3 | 3 | 3 | 3 | hit_smash | Kaufhäute (erst im Kampfbau) | Umsehen | – |
| `bugbear` | bugbear | 3 | 3 | 3 | 3 | hit_smash | krogg | – | – |
| `dire_wolf` | wolf | 3 | 3 | 3 | 3 | bite | Kaufhäute (erst im Kampfbau) | Lefzen, UmsehenL, UmsehenR, Scharren, Hecheln, Knurren, HockeUmsehenL, HockeUmsehenR, HockeHecheln, HockeKnurren | Stehen, Gehen, Hocke, Sprung, Biss, Treffer, Ausweichen, Tod, Heulen, Lefzen, Scharren, ScharrenR |
| `hobgoblin_captain` | hobgoblin_captain | 3 | 3 | 3 | 3 | hit_slash | hauptmann | – | – |

### Kampf (2188.1, Regelseite 2188)

Aus `werte.json` „arena“ (Chef 02.12., 12:30, 13:14). Schlüssel wie `kapsel_je_art`; Reichweite ab der eigenen Vorderkante; Schussweite ab dem eigenen Punkt.

| Figur | Form von oben | Höhe | Sichtfeld | Nahangriffe (Form, Reichweite) | Fernangriff (Schussweite) |
|---|---|---|---|---|---|
| `held:CLERIC:quarterstaff` | Kapsel r 0,31 m, Länge 0,12 m, quer, vorn 0,4 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Stab (Bogen −60° bis +60°, Treffer am Anfang, 0,77 m ab Vorderkante) | – |
| `held:FIGHTER:greataxe` | Kapsel r 0,36 m, Länge 0,16 m, laengs, vorn 0,41 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | große Waffe (Bogen −90° bis +90°, Treffer am Ende, 1,37 m ab Vorderkante) | – |
| `held:FIGHTER:greatsword` | Kapsel r 0,36 m, Länge 0,16 m, laengs, vorn 0,41 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | große Waffe (Bogen −90° bis +90°, Treffer am Ende, 1,58 m ab Vorderkante) | – |
| `held:FIGHTER:longsword` | Kapsel r 0,45 m, Länge 0,16 m, laengs, vorn 0,68 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Schwerthieb (Bogen −60° bis +60°, Treffer am Anfang, 0,6 m ab Vorderkante); Stich (Linie, 0,8 m ab Vorderkante) | – |
| `held:FIGHTER:maul` | Kapsel r 0,36 m, Länge 0,16 m, laengs, vorn 0,41 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | große Waffe (Bogen −90° bis +90°, Treffer am Ende, 1,23 m ab Vorderkante) | – |
| `held:FIGHTER:rapier` | Kapsel r 0,45 m, Länge 0,16 m, laengs, vorn 0,68 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Schwerthieb (Bogen −60° bis +60°, Treffer am Anfang, 0,6 m ab Vorderkante); Stich (Linie, 0,8 m ab Vorderkante) | – |
| `held:FIGHTER:spear` | Kapsel r 0,45 m, Länge 0,16 m, laengs, vorn 0,68 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Stich (Linie, 1,34 m ab Vorderkante); Speer (Linie, 1,5 m ab Vorderkante) | – |
| `held:ROGUE:dagger` | Kapsel r 0,31 m, Länge 0,1 m, quer, vorn 0,37 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Dolch (Linie, 0,5 m ab Vorderkante) | – |
| `held:ROGUE:shortbow` | Kapsel r 0,31 m, Länge 0,14 m, laengs, vorn 0,54 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | – | shortbow 18 m |
| `held:WIZARD:quarterstaff` | Kapsel r 0,35 m, Länge 0,01 m, quer, vorn 0,49 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Stab (Bogen −60° bis +60°, Treffer am Anfang, 0,69 m ab Vorderkante) | – |
| `soeldner:CLERIC:quarterstaff` | Kapsel r 0,31 m, Länge 0,12 m, quer, vorn 0,4 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Stab (Bogen −60° bis +60°, Treffer am Anfang, 0,77 m ab Vorderkante) | – |
| `soeldner:FIGHTER:longsword` | Kapsel r 0,45 m, Länge 0,16 m, laengs, vorn 0,68 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Schwerthieb (Bogen −60° bis +60°, Treffer am Anfang, 0,6 m ab Vorderkante); Stich (Linie, 0,8 m ab Vorderkante) | – |
| `soeldner:ROGUE:shortbow` | Kapsel r 0,31 m, Länge 0,14 m, laengs, vorn 0,54 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | – | shortbow 18 m |
| `soeldner:WIZARD:quarterstaff` | Kapsel r 0,35 m, Länge 0,01 m, quer, vorn 0,49 m | nach Volk (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen × 0,93) | 120°, Kopf drehen +90° | Stab (Bogen −60° bis +60°, Treffer am Anfang, 0,69 m ab Vorderkante) | – |
| `Goblin` | Kapsel r 0,41 m, Länge 0,03 m, quer, vorn 0,49 m | 1,45 m | 120°, Kopf drehen +90° | Schwerthieb (Bogen −60° bis +60°, Treffer am Anfang, 0,4 m ab Vorderkante) | – |
| `Goblin-Schamane` | Kapsel r 0,32 m, Länge 0,14 m, laengs, vorn 0,54 m | 1,35 m | 120°, Kopf drehen +90° | Stab (Bogen −60° bis +60°, Treffer am Anfang, 0,89 m ab Vorderkante) | goblin_shaman 18 m |
| `Goblin-Späher` | Kapsel r 0,3 m, Länge 0,13 m, quer, vorn 0,36 m | 1,4 m | 120°, Kopf drehen +90° | – | goblin_archer 18 m |
| `Grabhund` | Kapsel r 0,34 m, Länge 0,94 m, laengs, vorn 1,17 m | 1,35 m | 120°, Kopf drehen +90° | Biss (Linie, 0,1 m ab Vorderkante) | – |
| `Grak` | Kapsel r 0,58 m, Länge 0,06 m, quer, vorn 0,53 m | 2,4 m | 120°, Kopf drehen +90° | große Waffe (Bogen −90° bis +90°, Treffer am Ende, 1,67 m ab Vorderkante) | – |
| `Grimmzahn` | Kapsel r 0,67 m, Länge 2,61 m, laengs, vorn 2,45 m | 2,45 m | 120°, Kopf drehen +90° | Biss (Linie, 0,31 m ab Vorderkante) | – |
| `Kobold` | Kapsel r 0,29 m, Länge 0,12 m, laengs, vorn 0,37 m | 1 m | 120°, Kopf drehen +90° | Speer (Linie, 0,8 m ab Vorderkante) | – |
| `Kobold:fell` | Kapsel r 0,29 m, Länge 0,12 m, laengs, vorn 0,37 m | 1 m | 120°, Kopf drehen +90° | Dolch (Linie, 0,6 m ab Vorderkante) | – |
| `Krogg` | Kapsel r 0,58 m, Länge 1,04 m, quer, vorn 0,56 m | 2,75 m | 120°, Kopf drehen +90° | große Waffe (Bogen −90° bis +90°, Treffer am Ende, 1,91 m ab Vorderkante) | – |
| `Riesen-Hundertfüßer` | Kapsel r 0,37 m, Länge 0,83 m, laengs, vorn 0,78 m | 0,35 m | 120°, Kopf drehen +90° | Biss (Linie, 0 m ab Vorderkante) | – |
| `Riesenegel` | Kapsel r 0,3 m, Länge 0,43 m, laengs, vorn 0,53 m | 0,3 m | 120°, Kopf drehen +90° | Biss (Linie, 0 m ab Vorderkante) | – |
| `Riesenfledermaus` | Kapsel r 0,26 m, Länge 1,17 m, quer, vorn 0,35 m | 0,95 m | 120°, Kopf drehen +90° | Biss (Linie, 0 m ab Vorderkante) | – |
| `Riesenratte` | Kapsel r 0,37 m, Länge 0,69 m, laengs, vorn 1,03 m | 0,55 m | 120°, Kopf drehen +90° | Biss (Linie, 0 m ab Vorderkante) | – |
| `Riesenspinne` | Kapsel r 0,81 m, Länge 0,09 m, quer, vorn 0,9 m | 0,45 m | 120°, Kopf drehen +90° | Biss (Linie, 0 m ab Vorderkante) | giant_spider_netz 6 m |
| `Skelett:schild` | Kapsel r 0,22 m, Länge 0,25 m, quer, vorn 0,35 m | 2,3 m | 120°, Kopf drehen +90° | Schwerthieb (Bogen −60° bis +60°, Treffer am Anfang, 1,26 m ab Vorderkante) | – |
| `Skelett:schwert` | Kapsel r 0,21 m, Länge 0,27 m, quer, vorn 0,21 m | 2,35 m | 120°, Kopf drehen +90° | Schwerthieb (Bogen −60° bis +60°, Treffer am Anfang, 1,31 m ab Vorderkante) | – |
| `Skelett:speer` | Kapsel r 0,2 m, Länge 0,47 m, quer, vorn 0,2 m | 2,4 m | 120°, Kopf drehen +90° | Speer (Linie, 1,45 m ab Vorderkante) | – |
| `Säureschnecke` | Kapsel r 0,32 m, Länge 2,34 m, laengs, vorn 1,78 m | 0,7 m | 120°, Kopf drehen +90° | Biss (Linie, 0,07 m ab Vorderkante) | ochre_jelly_saeure 4 m |
| `Tiefwaldspinne` | Kapsel r 1,09 m, Länge 0,12 m, quer, vorn 1,22 m | 0,61 m | 120°, Kopf drehen +90° | Biss (Linie, 0 m ab Vorderkante) | great_spider_netz 6 m |
| `Wiedergänger:hemd` | Kapsel r 0,66 m, Länge 0,02 m, laengs, vorn 0,6 m | 2,1 m | 120°, Kopf drehen +90° | Klaue (Bogen −45° bis +45°, Treffer am Anfang, 1,12 m ab Vorderkante) | – |
| `Wiedergänger:kette` | Kapsel r 0,64 m, Länge 0,03 m, laengs, vorn 0,6 m | 2,05 m | 120°, Kopf drehen +90° | Klaue (Bogen −45° bis +45°, Treffer am Anfang, 1,08 m ab Vorderkante) | – |
| `Wiedergänger:lumpen` | Kapsel r 0,67 m, Länge 0,01 m, laengs, vorn 0,62 m | 2,15 m | 120°, Kopf drehen +90° | Klaue (Bogen −45° bis +45°, Treffer am Anfang, 1,16 m ab Vorderkante) | – |
| `Wildschwein` | Kapsel r 0,33 m, Länge 0,98 m, laengs, vorn 0,86 m | 0,95 m | 120°, Kopf drehen +90° | Hauer (Bogen −30° bis +30°, Treffer am Anfang, 0 m ab Vorderkante) | – |
| `Wolf` | Kapsel r 0,38 m, Länge 1,49 m, laengs, vorn 1,4 m | 1,55 m | 120°, Kopf drehen +90° | Biss (Linie, 0,18 m ab Vorderkante) | – |

### Lücken (11)

- `giant_rat`: nur eine Handlung (bite; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `kobold`: nur eine Handlung (stab; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `stirge`: nur eine Handlung (sucker; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `boar`: nur eine Handlung (tusks; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `giant_centipede`: nur eine Handlung (poison_claws; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `giant_centipede`: ohne Ruhebewegung auf der Karte („ruhe“)
- `skeleton`: nur eine Handlung (stab; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `zombie`: nur eine Handlung (claw; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `giant_bat`: nur eine Handlung (bite; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `ghoul`: nur eine Handlung (bite; Chef 08.11. „mehr als eine Handlung je Monsterart“)
- `ochre_jelly`: nur eine Handlung (tongue; Chef 08.11. „mehr als eine Handlung je Monsterart“)

<!-- figuren.py: Ende -->
<!-- figuren.py: Ende -->

## Abnahmelisten der Modelle (348.11)

Je Modell fünf prüfbare Punkte (Größe, Umriss, Merkmal, Farbe, Haltung), aus der bisherigen gezeichneten Fassung im Code; vor Entwurfsrunde 1 von Homer, einmal vom Chef gebilligt. Helfer, Homer, Diogenes prüfen nur diese Punkte, je Punkt Ja oder Nein mit einem Satz; alles andere kommt auf die Liste für den Feinschliff (`LISTE-UMZUG-348.md` „Arbeitsteilung“ 7). „Bisher“ = die Fassung, die heute im Spiel ist.

Gebilligt (Chef 25.10., 22:00):

**Goblin** (Jerry; ab Entwurfsrunde 5; gilt für den Nahkämpfer; Späher und Schamane bekommen eigene Listen)
1. **Größe:** 108 cm, reicht dem Helden (175 cm) bis zur Brust; je Goblin 91–109 %.
2. **Umriss:** großer Kopf auf kleinem, drahtigem Körper (der Kopf ist ein Viertel der Körperhöhe, beim Menschen ein Siebtel), lange Arme, große Hände und Füße.
3. **Merkmal Kopf:** Ohren seitlich hoch und spitz nach hinten; tiefer Brauenwulst; breiter Kiefer mit Unterbiss und zwei Hauern über der Oberlippe; lange Nase mit Haken an der Spitze; schmale gelbe Augen im Schatten der Brauen; gefletschtes Maul mit krummen gelben Zähnen; alte Narbe über dem linken Auge.
4. **Farbe und Ausrüstung:** dunkles Oliv, nie heller als bisher; drei Ausrüstungen auf einen Blick verschieden: Lederwams, Schild aus rohen Brettern und räudiges Fell; Lederkappe, Beil und Fell; Helm, nackter Oberkörper, Säbel und Dolch. Klingen rostig.
5. **Haltung:** geduckt, Knie gebeugt, Rumpf vorgebeugt.

**Wildschwein** (Jerry; ab Entwurfsrunde 4)
1. **Größe:** etwa 85 cm Schulterhöhe (je Tier 75–94 cm), Schulter etwa auf Hüfthöhe des Helden.
2. **Umriss:** vorn tief und hoch, hinten schmaler, Kopf ein langer Keil, schlanke Beine auf gespaltenen Hufen.
3. **Merkmal:** gebogene Hauer aus beiden Kiefern (unten lang, oben kurz), flache Rüsselscheibe, zottige Backen, Borstenkamm auf dem Rücken, kleine spitze Ohren (beim Angriff angelegt), dünner Schwanz mit Quaste.
4. **Farbe:** drei Felle auf einen Blick verschieden: fast schwarz; grau gesprenkelt mit Narben; rostbraun mit Narben und eingerissenem Ohr. Kleine rote Augen, die nicht leuchten.
5. **Haltung:** Kopf tief, Kamm aufgestellt.

**Held** (Tom; ab Entwurfsrunde 6)
1. **Größe:** nach Volk wie bisher (Mensch 175, Elf 172, Zwerg 135, Halbling 105, Halbork 185 cm; Frauen 7 % kleiner); Maßstab für alle anderen Modelle.
2. **Umriss:** Volk und Körperbau am Umriss erkennbar (Zwerg breit und gedrungen, Elf schlank, Halbork massig).
3. **Merkmal:** jede angelegte Ausrüstung sichtbar und erkennbar (Waffe, Schild, Rüstung, Helm, Umhang); Klasse ohne Text erkennbar.
4. **Farbe:** Haut, Haar und Stoffe wie in der Charaktererstellung gewählt; nie heller als bisher.
5. **Haltung und Gesicht:** aufrecht, bereit, Waffe in der Hand; Augen, Brauen, Mund wie bisher.

**Leute** (Tom; ab Entwurfsrunde 5; Merkmale und Farben je Person in der Tabelle oben)
1. **Größe:** wie der Held nach Volk und Geschlecht; Kinder kleiner.
2. **Umriss:** jede Person an Umriss oder Gerät erkennbar (Aldrics Stab, Speer der Wache, Borins Hammer, Garricks Bogen); keine zwei gleich.
3. **Merkmal:** die Merkmale aus der Beschreibung je Person (z. B. Rowena Schürze und hochgekrempelte Ärmel, Aldric weißer Bart, Osric kahl, Lyra Stirnreif, Bram Bart und Leinenhemd).
4. **Farbe:** Kleidung je Person in der Farbe wie bisher (z. B. Lyra weiße Robe, Jorin das Blau des Dorfes, Thessa Rost-Ocker); nie heller als bisher.
5. **Haltung und Gesicht:** jede steht oder sitzt anders (Borin am Tisch); Augen, Brauen, Mund wie bisher.

**Völker** (Homer 01.11., 430; gebilligt Chef 01.11., 09:09; für Tom 431). Gelten für Held, Leute und Söldner eines Volkes, Mensch = Liste „Held“; Namen und Werte nach `DESIGN-BRS.md` (E 24, E 72). Maße aus `Doll.kt` :64–92, :515–583, Hauttöne aus `Appearance.kt`; Frauen 7 % kleiner. „Neu“ = bisher nicht so gezeichnet. Für alle: am Schattenriss ohne Ausrüstung erkennbar, welches Volk; Kleidung und Ausrüstung wie beim Menschen.

**Elf**
1. **Größe:** 172 cm, fast so groß wie der Mensch.
2. **Umriss:** schlank und lang: Kopf ein Achtel der Körperhöhe, Beine länger als beim Menschen (gut die Hälfte der Höhe), schmale Schultern und Hüften, feine Hände und Füße.
3. **Merkmal:** lange spitze Ohren, schräg nach hinten oben, über den Scheitel hinaus sichtbar; schmales Gesicht mit schmalem Kinn und feiner Nase; langes Haar auch bei Männern (bis über die Schultern), nie Bart.
4. **Farbe:** Haut blass, hell, kupfer oder bronze; Haar silberblond, kupfer, schwarz oder weißgrau; Augen grün.
5. **Haltung:** aufrecht, leicht und ruhig, Kopf hoch.

**Zwerg**
1. **Größe:** 135 cm, reicht dem Menschen bis knapp unter die Schulter.
2. **Umriss:** breit und gedrungen: Kopf ein Fünftel der Körperhöhe, kurze Beine (gut ein Drittel der Höhe), Schultern breiter als beim Menschen, kurzer Hals, Kopf tief zwischen den Schultern, große Hände.
3. **Merkmal:** Männer voller Bart über Kinn und Brust bis auf das Brustbein, mit Schnauzbart; Frauen zwei Zöpfe von den Schläfen bis auf die Brust, kein Bart (Bart bei Frauen nur auf Wunsch des Chefs); breite, kräftige Nase, schwere Brauen, breiter Kiefer.
4. **Farbe:** Haut rosig, gebräunt, braun oder dunkel; Haar rot, braun, schwarz oder grau; Augen braun.
5. **Haltung:** breitbeinig, standfest, Gewicht tief (neu).

**Hügelvolk**
1. **Größe:** 105 cm, reicht dem Menschen etwa bis zum Gürtel; kleinstes Volk.
2. **Umriss:** wie ein kleiner Erwachsener, nie wie ein Kind: Kopf ein Sechstel der Körperhöhe (Kind und Goblin größer), Beine knapp die Hälfte der Höhe, rundlich, nicht breit wie der Zwerg; große Füße.
3. **Merkmal:** kleine, kurz zugespitzte Ohren (halb so lang wie beim Elf); große Füße; rundes, erwachsenes Gesicht; Männer höchstens kurzer Bart.
4. **Farbe:** Haut hell, rotwangig, gebräunt oder dunkel; Haar braun, blond, schwarz oder rot; nie grünlich (Unterschied zum Goblin bei gleicher Größe).
5. **Haltung:** aufrecht, locker, nie geduckt (Unterschied zum Goblin).

**Orkblütiger**
1. **Größe:** 185 cm, größtes Volk, gut eine Handbreit über dem Menschen.
2. **Umriss:** massig: Rumpf breiter und tiefer als beim Menschen, breite Schultern, kurzer, dicker Hals, große Hände; Kopf wie beim Menschen ein Siebtel der Körperhöhe.
3. **Merkmal:** zwei kurze Hauer aus dem Unterkiefer über die Oberlippe; schwerer Brauenwulst; breiter, eckiger Kiefer; breite, flache Nase; kurz zugespitzte Ohren; Augen bernsteinbraun, nie gelb leuchtend.
4. **Farbe:** Haut graugrün, oliv, aschgrau oder moosgrün, nie hellgrün und nie rot (Unterschied zu Goblin und Hobgoblin); Haar schwarz, dunkelbraun, grau oder rostbraun.
5. **Haltung:** aufrecht, Schultern leicht vorgeschoben (neu); kein Raubtier, kein Monster.

**Aschgeborener**
1. **Größe:** wie der Mensch, 175 cm.
2. **Umriss:** wie der Mensch. **Ausnahme** von „am Schattenriss erkennbar“: Das Volk erkennt man nur an Haar und Augen, nicht am Umriss (Modell ist der Mensch, Archiv 432).
3. **Merkmal:** eine aschgraue Strähne, etwa zwei Finger breit, von der Stirn zurück, bei jeder Frisur sichtbar, unter Helm und Kapuze verborgen. Ein schmaler goldener Ring um die Iris, Gold wie in der Signatur, **nie leuchtend**. Der Ring ist bei der Erschaffung und im Heldenblatt zu sehen, auf Gebietskarte und Grundriss nur die Strähne.
4. **Farbe:** Haut, Haar und Augen wählbar wie beim Menschen; dazu die Strähne, auch bei jungen Figuren aschgrau, nie weiß.
5. **Haltung:** wie der Mensch; nichts Fremdes, nichts Unheimliches.

Aschgeborener: entschieden 432.3 (Chef 02.11., 22:05, Vorgangsarchiv); gebaut wird nach dem Meilenstein.

Gebilligt (Chef 25.10., 23:33, 348.11 b): übrige Monster aus Kapitel 1. Für alle gilt:
- **Eine Größe je Tier** (587 A, Chef 05.11.; 587a, Chef 06.11.; ersetzt „Echte Größe“ 348.11 b): auf Gebietskarte und im Kampfort dieselbe Größe, Gegner 1,3-fach der Maße hier, wie alt und wie die Wölfe (1,32, 438c), Bosse 1,5-fach; wächst nicht nach Kapitel.
- **Leuchten** nur, wo eine sichtbare Quelle ist: Schamane (Fluch) und Skelett (Untod), dazu Grimmzahn (Faden der Geschichte); alle anderen Augen matt, grelle Farben gedämpft.
- **Kits am Umriss verschieden** (Kapuze, Fellkragen, Helm), nicht nur an der Farbe.
- Jeder Goblin, Kobold, Untote ist zufällig schlank, mittel oder kräftig.
- **Gekaufte Modelle** (348.12c, Chef 26.10., 20:32): Größe nach diesen Listen, nicht nach dem Modell; Augen matt, auch wo das Modell leuchtet (nur das Skelett behält seinen Glutpunkt); Rolle des Vorgängers bleibt, Werte nach dem Modell.

**Goblin-Späher**
1. **Größe:** wie der Goblin, 98–118 cm.
2. **Umriss:** wie der Goblin: großer Kopf, kurze Beine, sehniger Körper, lange Arme, große Hände und Füße.
3. **Merkmal:** Kopf wie der Goblin; Kurzbogen.
4. **Farbe und Ausrüstung:** Haut wie der Goblin; drei Kits am Umriss verschieden: Lederwams und Kapuze; Lederkappe und Fellumhang; Lederwams und Fellumhang.
5. **Haltung:** geduckt wie der Goblin, Bogen in Ruhehaltung.

**Goblin-Schamane**
1. **Größe:** wie der Goblin.
2. **Umriss:** wie der Goblin, Stab aufgestellt, gehörnter Tierschädel als Kappe.
3. **Merkmal:** Gesicht bemalt wie ein Totenschädel, Augenhöhlen rußschwarz, Blutstreifen über die Nase; Kette aus Knochen und Zähnen; Stab mit Schädel oben. Augen brennen grün, der Schädel am Stab glimmt (sein Fluch).
4. **Farbe und Ausrüstung:** Haut wie der Goblin; drei Kits am Umriss verschieden: rußschwarze Robe; Fellumhang; beides.
5. **Haltung:** Stab aufgestellt, die freie Hand mit gekrümmten Fingern vorgestreckt.

**Kobold** (nach der Sage, gekaufter Körper; Chef 10.12., 14:23 und 21:48; Maße und Farben aus `tools/blender348/kobold_gestalt.py` `KITS`)
1. **Größe:** 78–89 cm, reicht dem Helden bis knapp unter die Hüfte.
2. **Umriss:** großer Kopf, kurze Beine, lange Arme, große Hände; kein Schwanz.
3. **Merkmal:** altes, hageres Menschengesicht mit großer Nase und großen Ohren, Bart (je Kit Vollbart, Backenbart oder Schnurrbart); Augen bernstein mit Schlitz, matt.
4. **Farbe und Ausrüstung:** Haut steingrau bis oliv, Bart grau bis graubraun, dunkle, zerlumpte Bauerntracht; drei Kits: Speer und Kapuze; Speer und Schild, Haarkranz; Dolch, kahler Kopf (Kennung `fell`).
5. **Haltung:** gebückt, je Kit verschieden stark.

**Skelett**
1. **Größe:** 160–185 cm, etwa wie der Held.
2. **Umriss:** menschlich, nur Knochen, sehr dünn.
3. **Merkmal:** Totenschädel mit leicht offenem Kiefer und Zahnreihen, schwarze Augenhöhlen mit je einem schwachen Glutpunkt, Nasenkerbe.
4. **Farbe und Ausrüstung:** vergilbter, fleckiger Knochen; drei Kits, alles rostig: Kurzschwert und Helm; Kurzschwert und Schild; Speer und Helm.
5. **Haltung:** aufrecht und steif, Kopf leicht gedreht.

**Wiedergänger** (gekauft, Evil Undead; ersetzt den Zombie, 348.12c)
1. **Größe:** 160–185 cm, etwa wie der Held; jeder zufällig schlank, mittel oder kräftig.
2. **Umriss:** menschlich, ausgemergelt, überlange Arme mit langen Fingern und schwarzen Nägeln; kriecht und richtet sich auf.
3. **Merkmal:** Gesicht wie ein Totenschädel, Grinsen ohne Lippen, Rippen frei; Augen matt, auch wo das Modell leuchtet; Erde an Haut und Lumpen.
4. **Farbe und Ausrüstung:** Haut grabgrau, fahl oder erdbraun, nicht plastikglänzend; Fleischreste gedämpft, kein Gedärm; drei Kits am Umriss verschieden (Lumpen; Leichenhemd; rostiges Kettenhemd), immer Krallen statt Waffe.
5. **Haltung:** vorgebeugt, Arme hängen bis zu den Knien, Kopf vorgestoßen.

**Grabhund** (gekauft, Barghest; ersetzt den Ghul, 348.12c)
1. **Größe:** Schulter 90–100 cm, groß wie ein Kalb; Rücken etwa auf Hüfthöhe des Helden; jeder zufällig schlank, mittel oder kräftig.
2. **Umriss:** Riesenhund auf vier Beinen, tiefe Brust, schmale Hüften, schwere Mähne über Hals und Schultern.
3. **Merkmal:** schwarze Mähne über nackter fahler Haut; langer Fang mit gebleckten Zähnen; Krallen, die sich in den Boden graben; Augen matt, auch wo das Modell leuchtet.
4. **Farbe:** Haut leichenfahl, grabgrau oder graublau, Mähne schwarz; drei Tiere auf einen Blick verschieden (Mähne lang, kurz oder zerrupft, Narben).
5. **Haltung:** Kopf gesenkt, lautlos, lauernd.

**Krogg** (einmalig, Tabelle oben)
1. **Größe:** 212 cm, gut einen Kopf größer als der Held.
2. **Umriss:** massig, breite Schultern, lange Arme, große Hände, kurzer Hals.
3. **Merkmal:** Bärenkopf mit kurzer schwerer Schnauze, breite schwarze Nase, runde hohe Ohren, Mähne bis zu den Schultern, Bart, große Hauer, kleine Augen (gedämpft rot, nicht grell), drei Krallennarben über der Schnauze; Schlüssel am Gürtel (neu).
4. **Farbe und Ausrüstung:** zottiges Fell lohfarben, dunkelbraun, rost oder falb, dunkle Mähne; Morgenstern aus dunklem Eisen, schwarz von altem Blut (neu), Fellumhang, Lendenschurz, kein Schild.
5. **Haltung:** Schultern hochgezogen, leicht geduckt.

**Grak** (einmalig, Tabelle oben)
1. **Größe:** 186 cm, etwas größer als der Held.
2. **Umriss:** größer und breiter als ein Mensch.
3. **Merkmal:** breites flaches Gesicht, schwere Stirn, platte Nase, spitze Ohren, lange Hauer, geschoren bis auf einen Kriegerzopf, bernsteinfarbene Augen, schwarze Kriegsbemalung über den Augen, Narbe.
4. **Farbe und Ausrüstung:** Haut dunkelorange bis rotbraun; Halbplatte über dunkelrotem Steppmantel, roter Hauptmannsumhang, Großaxt in beiden Händen, kein Helm.
5. **Haltung:** aufrecht und gedrillt; beim angekündigten schweren Schlag die Axt über dem Kopf.

**Riesenratte**
1. **Größe:** Schulter 44–56 cm (die größte etwa ein Fünftel größer als die kleinste); Rumpf mit Kopf 1,1–1,4 m, Schwanz etwa drei Viertel davon.
2. **Umriss:** buckliger Vierbeiner mit langem, spitzem Kopf.
3. **Merkmal:** lange orange Nagezähne, immer sichtbar, Maul beim Angriff weit offen; räudige, verschorfte kahle Stellen; nackter, geringelter Schwanz am Boden; runde nackte Ohren; Krallenhände; Augen matt; Nase und Hände gedämpft, nicht rosa.
4. **Farbe:** braun; grau mit mehr Räude und Narbe; schwarz mit eingerissenem Ohr; Fell mit Struktur, nicht glatt.
5. **Haltung:** geduckt, schnuppernd, Schwanz pendelt.

**Riesenspinne**
1. **Größe:** Körper 40–55 cm hoch; Beine von Spitze zu Spitze 1,5–1,7 m, etwa so breit wie der Held groß.
2. **Umriss:** Vorderteil, Taille, großer schräger Hinterleib; acht Beine mit hohen Knien.
3. **Merkmal:** acht Augen, zwei davon groß, matt; behaarte Kieferklauen mit gebogenen Giftzähnen und gedämpften Gifttropfen (nicht grell grün); Taster.
4. **Farbe:** schwarz mit blutroter Sanduhr; braun mit hellen Streifen und Beinringen; blassgrau mit Winkelmustern und Narben.
5. **Haltung:** Vorderbeine leicht erhoben und wippend, Giftzähne halb offen.

**Riesen-Hundertfüßer**
1. **Größe:** 1,4–1,6 m lang; Kopf in Ruhe auf Wadenhöhe.
2. **Umriss:** flach, 26 Panzerglieder in S-Form, Vorderende aufgerichtet.
3. **Merkmal:** zwölf Beinpaare, lange Fühler, sichelförmige Giftklauen, zwei nachgezogene Hinterbeine.
4. **Farbe:** rostrot mit gelben Beinen; blauschwarz mit roten Beinen; ocker und schwarz gebändert.
5. **Haltung:** nie still: Körper wellt sich, Kopf hebt und senkt sich, Klauen gehen auf und zu.

**Riesenfledermaus**
1. **Größe:** schwebt, Ohrspitzen etwa auf Hüfthöhe des Helden; Spannweite 1,5–1,8 m.
2. **Umriss:** aufrecht hängender Rumpf, ausgebreitete Hautflügel mit Fingerknochen.
3. **Merkmal:** hohe, eingekerbte Ohren; Nasenblatt; aufgerissenes Maul mit Fangzähnen und Geiferfaden; Hakenkrallen; Augen matt.
4. **Farbe:** braun; schwarz mit eingerissenem Flügel; grau mit Narben; Braun und Schwarz auf einen Blick verschieden (bisher beide fast schwarz).
5. **Haltung:** schwebt, schlägt ruhig mit den Flügeln, wippt, das Maul arbeitet.

**Riesenegel** (gekauft, Mobile Leeches; ersetzt die Stirge, 348.12c)
1. **Größe:** 0,8–1,2 m lang, dick wie ein Unterarm; aufgerichtet etwa kniehoch.
2. **Umriss:** Wurm aus Ringen ohne Beine, kriecht, richtet das Vorderende auf; fliegt nicht.
3. **Merkmal:** runder Saugmund voller Zähnchen, kein Auge; prall vom Blut des letzten Opfers.
4. **Farbe:** nur dunkle Häute: braun, grau, ocker; nie türkis, nie glühend rot, keine leuchtenden Ringe; nass glänzend, sonst matt.
5. **Haltung:** windet sich, tastet mit dem Vorderende, schnellt beim Angriff vor.

**Säureschnecke** (gekauft, Giant Slug; ersetzt die Ockergallerte, 348.12c)
1. **Größe:** lang wie ein Pferd (2,0–2,4 m), Kopf aufgerichtet etwa auf Brusthöhe des Helden.
2. **Umriss:** Nacktschnecke ohne Haus, flach hinten, Kopf vorn aufgerichtet.
3. **Merkmal:** Stielaugen, die nach dem Ziel tasten; Zahnmaul mit langer Zunge; zischende Schleimspur.
4. **Farbe:** schlammbraun, kränklich gelbgrau oder dunkel ocker; nirgends rosa (Beulen auf dem Rücken und Perlen an der Zunge in Hautfarbe übermalt); Schleim nass, nicht grell.
5. **Haltung:** sehr langsam, hebt den Kopf, bevor sie zustößt; schwer verwundet flacher.

**Dorftiere, gekauft (387)** (Homer 28.10. nach Diogenes 374; schreibt den Stand fest, den der Chef abgenommen hat: „passen … ist alles gut so“, 28.10., 10:51, Vorgangsarchiv 387; Keiler gilt als Wildschwein, Hundertfüßer oben; Schwein und Gans nicht genommen). Gebilligt (Chef 28.10., 21:5x). Für alle: Augen matt; Tusche nach Licht wie die Monster (Chef 10:51); laufen nie durch Büsche, Häuser, Leute.

**Rind**
1. **Größe:** wie abgenommen (Kauf, Runde 5); größtes Tier im Dorf, Rücken über der Hüfte des Helden.
2. **Umriss:** altes, kleines Hausrind: tiefer Rumpf, gerader Rücken, kurze Hörner.
3. **Merkmal:** Hörner, Euter, Schwanz mit Quaste.
4. **Farbe:** Fell des Kaufs (ein Fell).
5. **Haltung:** steht ruhig oder frisst, Kopf meist unten.

**Ziege**
1. **Größe:** wie abgenommen; Rücken etwa auf Kniehöhe bis Oberschenkel des Helden.
2. **Umriss:** schlank, hochbeinig, Kopf hoch getragen.
3. **Merkmal:** nach hinten gebogene Hörner, Bart, kurzer aufgestellter Schwanz.
4. **Farbe:** Fell des Kaufs (ein Fell).
5. **Haltung:** wach, wechselt zwischen Stehen, Umsehen und Fressen.

**Huhn**
1. **Größe:** 0,71 m bis zum Kamm (1,2-fach, Chef 28.10., 08:09 „etwas größer“); bewusst größer als echt.
2. **Umriss:** runder Rumpf, Schwanz hoch, kleiner Kopf auf kurzem Hals.
3. **Merkmal:** roter Kamm und Kehllappen von vorn und von der Seite sichtbar, gelber Schnabel; von vorn als Huhn erkennbar (nie wie eine Katze).
4. **Farbe:** drei Gefieder auf einen Blick verschieden: kräftig braun, hell, schwarz; nie blass beige.
5. **Haltung:** pickt, scharrt, sieht auf; läuft weg, wenn der Held nahe kommt (wie bisher `MapHen.kt`).

**Kaninchen**
1. **Größe:** sitzend etwa 0,2 m bis zum Kopf, kleinstes Tier im Dorf.
2. **Umriss:** rund, geduckt, lange Ohren.
3. **Merkmal:** lange Ohren, große Hinterläufe, heller Bauch und weißer Schwanz.
4. **Farbe:** drei Wildfelle: graubraun, braun, grau, je mit hellem Bauch; nie fast schwarz.
5. **Haltung:** sitzt und frisst; bewegt sich nur hoppelnd (Hinterläufe stoßen gemeinsam ab), nie gleitend.

Wolf und Grimmzahn ohne Liste: sie stehen nach Wort des Chefs. Wiedergänger, Grabhund, Riesenegel, Säureschnecke: Homer 26.10. nach Chefsache 34812c-monsterwahl (Git, `6d3ffeb9b^`), gebilligt (Chef 27.10., 10:04, Vorgangsarchiv 348.12c Listen; beim ersten Standbild zuerst Größe prüfen). Neue Monster (ab Kapitel 2) bekommen ihre Liste vor Entwurfsrunde 1 (Homer).

Fundstellen übrige Monster: Chefsache 34811b-monsterlisten (Git, `929f19051^`). Fundstellen: Goblin: `Doll.kt` :65–70, :102, :879–935; `FoeArt.kt` :86; `MonsterKit.kt` :14–16, :33–38. Wildschwein: `Beast.kt` :267–368; `BeastArt.kt` :36–45, :213. Held: `Doll.kt` :65–70, :724–725. Leute: `MapFolk.kt` :40–98.

## Verwechslungsgefahr

Lange Stangen tragen Aldric (quer auf der Schulter), Jorin (Speer mit Spitze), Ansel (senkrecht, viel länger) und Kael (Stock, gebeugt, mit Decke und Laterne). Am ersten Standbild prüfen; reicht es nicht, bekommt Ansel statt des Stakstocks eine Reuse.

Hügelvolk und Goblin (105 und 108 cm): Kopfgröße, Hautfarbe, Haltung am ersten gemeinsamen Standbild prüfen (430).

Vierbeiner im nächtlichen Wald: Wolf, Grimmzahn (fast schwarz, Narbe) und Grabhund (größer, schwarze Mähne über fahler nackter Haut) am ersten gemeinsamen Standbild prüfen.
