# Daten an einer Stelle: Bestandsaufnahme, Feldliste, Rat (Ökonom, 13.12.)

Auftrag: Chef 13.12., 11:53 „Prüf die Feldliste, lass es gegenprüfen, schau, wo die Lücken sind. … Wo ziehen wir bisher die Werte her? Für Kämpfe, Animationen, Sounddateien, sonst was. Das muss sich alles aus meiner Sicht da wiederfinden. Wenn du sagst, es ist keine schlaue Idee, es zentral an einer Stelle zu haben, dann ist jetzt deine Zeit, Widerspruch zu erheben.“ Nur lesen und berichten, nichts am Spiel geändert.

Stand: main 17c5e52 (13.12., 12:03), Kampfzweig Theodor `claude/project-thread-99ydu5` (Stand 6e297e1, 13.12., 12:01). Belege sind Datei:Zeile oder Datei mit JSON-Schlüssel; alles andere steht als „Vermutung“ da.

## Kurz

1. **Das Spiel liest den Figurenkatalog nicht.** `daten/figuren.json` wird im Bau erzeugt (godot.yml:117), gelesen nur von `regeln/figurenkatalog.gd` und den Tests; kein Spielskript ruft `FigurenKatalog` auf (grep, 13.12.). Der Katalog ist heute eine **Ansicht**, keine Quelle. Wer etwas ändern will, ändert weiter an den alten Stellen.
2. **Eine Figur hat heute bis zu drei Schlüssel.** In `werte.json` steht der Wolf als `wolf` (kennungen, monsterregeln), als `Wolf` (monster, arena, wirtschaft) und in arena auch als `held:FIGHTER:longsword` oder `Skelett:schild`. Preise stehen sogar unter dem deutschen Anzeigenamen („Heiltrank“), Zerlegen-Teile ebenso („Fell klein“).
3. **Viele Werte stehen doppelt, einige widersprechen sich.** Beispiele mit Beleg in 1.4: verschiedene Namen für Heiltränke und Brandflasche in Katalog und Spieltexten; Beute im Spiel anders als in der Simulation; Maße im Code und in `werte.json` doppelt.
4. **Hunderte Zahlen und viele Spieltexte stehen im Code** (625 Zahlkonstanten in Spielskripten, 109 davon in `kampf/figur.gd`), dazu Listen je Monsterart, Ladenbestände und Itemnamen.
5. **Gemessene Werte stehen von Hand gepflegt neben Regelwerten.** Kapsel, Körperform, Höhe, Gang und Reichweite werden am Modell gemessen und mit einem Werkzeug in `werte.json` eingetragen (`arena._form_je_art`). Ändert sich ein Modell (Statur, neue Goblins), veraltet der Wert, ohne dass es jemand merkt.

**Rat:** Ja zu „alles an einer Stelle“. Gemeint ist: **jeder Wert hat genau eine Heimat**, und das ist für alles „je Figur“ und „je Gegenstand“ der Katalog, mit einem Eintrag je Kennung. Keine Riesendatei, keine Dateiflut: je Bereich eine Katalogdatei (Figuren, Gegenstände; letztere gibt es schon), ein Feld je Zeile; Modelle, Klänge, Bewegungen nur als Verweis; gemessene Werte in eigener Datei, nur vom Werkzeug, mit Herkunft; Regeln für alle bleiben in `werte.json`. Ab sofort keine neue Dopplung; umgestellt wird nach „Kampf fertig“, Gegenstände zuerst. Einzelheiten in Teil 3, Fragen in Teil 4.

---

## 1. Bestandsaufnahme: woher das Spiel heute jeden Wert holt

### 1.1 Die Quellen

| Datei | was | von Hand / im Bau | Schlüssel | Leser im Spiel |
|---|---|---|---|---|
| `tools/sim444/werte.json` → Bau kopiert nach `daten/werte.json` (godot.yml:115) | Regeln **und** Werte je Figur: monster (295), arena (319) mit kapsel/form/höhe/gang/reichweite, wirtschaft (443), kampftasche (665), monsterregeln (840), kennungen (862), fx (884), absichten (610), waffen (184), tragkraft (817), gegenstaende (729) | Hand; arena-Messwerte per Werkzeug (`tools/sim444/form_eintragen.py`) | gemischt: `wolf`, `Wolf`, `held:KLASSE:waffe`, `Art:kit`, deutsche Namen | `regeln/brs.gd:9`, `regeln/brs_held.gd:17`; auch 21 Werkzeuge in `tools/` (u. a. Simulation `sim444/sim.py`) |
| `tools/figuren.py --katalog` → `daten/figuren.json` (godot.yml:117) | Figurenkatalog (Monster 18, Leute 13, Dorftiere 3), zusammengesetzt aus den anderen Quellen, liest auch Konstanten aus `figur.gd`, `aufruf.gd`, `mars.gd` per Muster (figuren.py:38–40, 51) | Bau | Kennung | nur Tests (`figurenkatalog_442.gd`, `figurenbilder_442.gd:122`) |
| `tools/figuren/figuren.json` | was nur dort steht: Hintergrund, Vorsicht, Anzeigetexte, Dorftiernamen | Hand | Kennung | über den Katalog (also nicht) |
| `tools/gegenstaende/gegenstaende.json` → `daten/gegenstaende.json` (godot.yml:120) | 102 Gegenstände: Name, Art, Platz, Stufe, Preis, Netz, Modell, Bezug, Text | Hand | id | `skripte/katalog.gd:7` (Preis, Stufe, Last, Zustand) |
| `godot/daten/held.json` | Völker (Haut, Haar), Rüstungsarten, Grundformen der Ausrüstung mit Regelflags (finesse, fern, zweihändig …), Seltenheiten, Affixe, Namen | Hand | id | `regeln/brs_held.gd:18` |
| `godot/daten/texte.json` | Oberfläche, Dinge (24, mit Name, Preis, Art), Einzelstücke, Rezepte, Aufträge, Kerben | Hand | id | `skripte/sprache.gd:104` |
| `tools/blender348/v3/leute.json` → Bau nach `daten/leute/leute.json` (godot.yml:414) | Aussehen der Leute (Gesicht, Kleidung, Farben, Größe, Statur, Gang, Ruhe, `traegt`) | Hand | Kennung | `skripte/ruf.gd:14`, `skripte/heldfigur.gd:2162`; Blender-Bau (`kauf_cache.py:68`) |
| `godot/daten/karten.json`, `kartenblatt.json` | Auftritt der Leute (Ort, Blick, Runde), Tagesablauf, Tätigkeiten, Begegnungen, Klopftexte; Namen und Rollen der Leute | Hand | Kennung | `karte.gd:50`, `kartenreiter.gd:39` u. a. |
| `godot/daten/klang/kampfklang.json` | Stimme je Monster, Trefferart je Monster (`monster_fx`), Klang je Treffer, Ruhelaut je Geste | Hand | Kennung | `klang/klang.gd:107` |
| `godot/daten/klang/sfx/*` (468 Dateien), `music`, `raum` | Klangdateien, gefunden **über den Dateinamen** (`<stimme>_angriff_1…3`, `idle_<stimme>_1…3`) | eingecheckt; Herkunft `tools/klang/QUELLEN.md` | Name | `klang.gd:461–477` |
| `godot/daten/ruhe.json`, `faust_*.json`, `regeln/halt.json` | Ruhe der Leute; Faustgriffe; Griffmaße je Waffe | Hand / gemessen | Kennung bzw. Waffe | `leute.gd:774`, `tragen.gd:501–507`, `halt.gd` |
| Modelle `kampf/daten/*.bin`, `daten/waffen/*.bin`, `daten/leute/*.bin`, `daten/held_*.bin`, `daten/dorftiere/*`, dazu `*-info.json` (Felle, Kits) | Körper, Varianten, Bewegungen | **Bau** aus `tools/blender348/*.py` und Kaufrepo (godot.yml:289–496) | Dateiname | `figur.gd:388–408`, `leute.gd:99–215`, `heldfigur.gd:178–1925` |
| `daten/kampf-bewegungen.bin/.json`, `bewegungen.bin`, `held-klassen.json` | Bewegungen und Maße des Helden | Bau (`held_kampf.py`, `held_klassen.py`) | Name | `figur.gd:449–452`, `heldfigur.gd:14` |
| `daten/ding-*.bild`, `stueck-*.bild` | Bilder der Gegenstände | erzeugt (`tools/dinge/dingbilder.py`), eingecheckt | id | Inventar, Laden |
| **Code** (siehe 1.5) | Varianten, Größen, Listen je Art, Ladenbestände, Waffengruppen, Itemnamen, Animationsnamen | Hand | gemischt | überall |

Auf Theodors Zweig kommen drei neue Datendateien dazu: `godot/regeln/klinge.json`, `sturz.json`, `sturz_frei.json` (git diff origin/main...99ydu5, 13.12.). Das sind Regeln, keine Werte je Figur.

### 1.2 Je Figur (Monster, Leute, Dorftiere, Held, Söldner)

| Bereich | Monster | Leute | Dorftiere | Held / Söldner |
|---|---|---|---|---|
| Kampfwerte | `werte.json` monster (nach Art), monsterregeln (nach Kennung: Sonder, Typ, Immun, Beute), kennungen; Begleiter `merkmale.rudel`, dazu Ersatzwerte im Code `aufruf.gd:131–137` (JUNGWOLF, LEIBWACHE) | – | `figuren.json` „kampf: false“ | `werte.json` held, herkuenfte, erschaffung, ruestungen, waffen; Söldner = wie Held aus Herkunft, nur im Probekampf (`testmodus.gd:278`), Namen im Code (`testmodus.gd:270`). Gefährten: keine Daten, nicht gebaut |
| Form, Kapsel, Höhe, Reichweite, Gang | `werte.json` arena.kapsel_je_art (341), form_je_art (393), hoehe_je_art (371), gang_je_art, reichweite_je_figur, angriffe_je_art, startabstand; gemessen, per Werkzeug eingetragen | leute.json `groesse` (Faktor) | – | arena.hoehe_volk, frau_faktor; `figur.gd:12–13` HERO_R 0,3 / HERO_REACH 0,75 **doppelt** zu arena.umriss_mensch / reichweite_mensch (werte.json:321) |
| Größe im Bild | `kampfort.gd:54` ART_SIZE, `figur.gd:64` ART_GROESSE, `figur.gd:39–40` Kopf und Schatten; gespiegelt in kennungen (groesse_kampfort, groesse_modell, kopf, schatten), Code liest die Spiegel nicht (kennungen._quelle) | leute.json | – | `hauptmenue_helden.gd`, `heldfigur.gd` |
| Modell und Varianten | Datei aus Kennung und Fell/Kit: `figur.gd:388–408`; Kits `figur.gd:31–91` (WOLF_COATS, GOBLIN_KITS …); dieselben Listen noch einmal im Bau godot.yml:475–486 und in `<art>-info.json` | `daten/leute/<id>.bin` (godot.yml:393), Aussehen leute.json | `leute.gd:214` kauf_<tier>-<fell>.bin | `heldfigur.gd:178–343` held_<klasse>.bin; Kopfteile, Kutte, Zopf im Code `heldfigur.gd:733–765` |
| Bewegungen | in den Modellen; Namen und Zuordnung im Code: `figur.gd:104` ALIAS, `:144` BITE, `:1463` RUHE, `:5812` ABWEHR; Ruhe auf der Karte kennungen.ruhe/sitz | leute.json ruhe/geh, `ruhe.json` | im Modell | `heldfigur.gd:53–61` SCHLEIFEN, RICHTUNG; `figur.gd:450` KAMPF_SCHLEIFEN |
| Klang | Dateiname aus `kampfklang.json` stimme; Trefferklang monster_fx → fx_klang; Ruhelaut kampfklang.json `ruhelaut` (78) **und** `figur.gd:1469` RUHE_LAUT (gleiche Zahlen, doppelt) | Ruf aus leute.json `sex`/`kind` (`ruf.gd`) | `klang.gd:1062` TIERLAUT (nur im Code) | pant_man/woman, haltung_*, swing; schwere Waffen `klang.gd:489` SCHWER (Code) |
| Texte | Namen kennungen de/en; Kampfmeldungen `mars.gd`, `mars_texte.gd`, Leitwolf/Jungwolf `aufruf.gd:130–132`; Hintergrund tools/figuren/figuren.json | Namen kartenblatt.json; Gespräche in `geschichte.gd` (75 Einträge {de, en} im Code) | figuren.json | Erschaffungstexte `erschaffung_brs.gd` |
| Verhalten | absichten.je_art (610), monster.denkweise/wachsamkeit; Jäger/Lauerer/Kartengruppe `streuner.gd:17–23` und gespiegelt in kennungen; STUR `arena.gd:431`; VIERBEINER `figur.gd:47` | karten.json tagesablauf, taetigkeiten; Drehen, Folgen `leute.gd:9–93` | `leute.gd:152–166` DORFTIERE, TIERPAUSE, FLIEHEN, FLUCHT_* (nur Code) | – |
| Beute, Gold | Dinge: monsterregeln.beute (`tabellen.gd:44`); Gold: wirtschaft.beute nach Art (`tabellen.gd:37`) | Laden: `geschichte.gd:61–63` | – | Startgold wirtschaft |

### 1.3 Je Gegenstand (Waffen, Rüstung, Schilde, Vorrat, Questdinge)

| Bereich | Quelle(n) |
|---|---|
| Name, Text | `gegenstaende.json` name/text; **und** `held.json` grundformen de/en; **und** `texte.json` dinge (325 ff.); **und** `sprache.gd:75` DINGE im Code, der `texte.json` beim Laden überschreibt (`sprache.gd:94–108`); Einzelstücke `texte.json` einzelstuecke |
| Preis, Stufe | `gegenstaende.json` (Quelle, `katalog.gd`); `held.json` grundformen preis/ab_stufe werden beim Laden überschrieben (`brs_held.gd:56–57`), stehen also nur noch als Doppel da (heute gleich, geprüft); `texte.json` dinge preis; `werte.json` wirtschaft.preise nach deutschem Namen (nur Simulation, im Spiel kein Leser gefunden) |
| Regelwerte | Grundform-Flags `held.json`; Waffe → Waffengruppe `brs_held.gd:488` WAFFE_GRUPPE (Code); Schaden je Gruppe `werte.json` waffen (184); Rüstung aus Gewichtsklasse `brs_held.gd` ruestung_von (Code-Tabelle) und werte.json ruestungen; Seltenheit, Affixe `held.json` und werte.json gegenstaende (729) |
| Gewicht, Last | `werte.json` tragkraft.last_art, last_ruestung (817), gelesen über `tragkraft.gd:7` (`t()`) |
| Kampftasche, Wirkung | `werte.json` kampftasche (665), kampftraenke, welt.heilung; **und** `spiel.gd:733` KAMPF_TASCHE (Code, gleiche Liste) |
| Läden, Rezepte | `geschichte.gd:61–63` SHOP_STOCK, OSRIC_STOCK, HERBALIST_STOCK (Code; das Spiel nimmt diese); **und** `gegenstaende.json` bezug (gleicher Inhalt, geprüft); Rezepte `texte.json` rezepte |
| Modell | Waffen: `tools/blender348/waffen.py` (Form im Python-Code, KINDS Zeile 466), Bau godot.yml:400–482; Kleidung: `gegenstaende.json` netz/teil (Kaufpaket); Kutte, Kopfteile, Rückenlage im Code `heldfigur.gd:733–765, 1053`; 52 von 102 Einträgen ohne Modell, darunter 14 Waffen (mace, spear, rapier, battleaxe, morningstar, warhammer, wand, greatsword, greataxe, maul, halberd, staff, longbow, light_crossbow) |
| Griff, Lage in der Hand | `regeln/halt.json` (gemessen), `daten/faust_*.json`, `figur.gd:584–590` OFF_HAND, SCHILD_LAGE (Code) |
| Bild | `daten/ding-*.bild`, `stueck-*.bild` (`tools/dinge/dingbilder.py`) |
| Klang, Effekt | Klang über Schadensart/Gruppe (`klang.gd:489`); Effekt `werte.json` fx.waffengruppe |
| Zerlegen (Tierteile) | `werte.json` wirtschaft.zerlegen.teile nach **deutschen Namen** („Fell klein“, „Zähne“); keine Kennung im Katalog; Bilder ohne Katalogeintrag: acid, bone, chitin_plates, gold, hide, small_pelt, teeth, venom_gland. Zerlegen ist im Spiel nicht eingebaut (grep „zerlegen“: nur ein Text, `erschaffung_brs.gd:145`) |

### 1.4 Doppelt oder widersprüchlich (je mit Beleg)

**Widersprüche (Spieler oder Rechnung sieht Verschiedenes):**
1. **Itemnamen dreifach.** Heiltrank EN: „Healing Potion“ (`texte.json`, `sprache.gd:76`) gegen „Potion of Healing“ (`gegenstaende.json:2580`). `superior_potion`: „Kostbarer Heiltrank“ gegen „Überragender Heiltrank“. `alchemist_fire`: „Brandflasche“ gegen „Alchemistenfeuer“ (dazu „Alchemistenfeuer“ in `werte.json` kampftasche/wirtschaft). Auf dem Bildschirm sieht der Spieler überall die Fassung aus `texte.json`/`sprache.gd`, denn der Katalogname wird nur für Einzelstücke gelesen (`sprache.gd:68`) und diese drei sind keine. Der Widerspruch steckt in den Daten: wer den Katalog ändert, ändert nichts im Spiel.
2. **Beute: Spiel und Simulation rechnen verschieden.** Das Spiel lässt Fleisch und Felle fallen (`monsterregeln.wolf.beute`: raw_meat 0,6, wolf_pelt 0,45; gelesen `tabellen.gd:44`). Die Simulation liest `wirtschaft.beute` (`sim444/sim.py:850`), dort nur Heiltrank, mit dem Satz „Tierteile … nur noch über Zerlegen“ (`wirtschaft.beute._quelle`). Gleich bei Wildschwein, Fledermaus, Spinne, Ratte.
3. **Drüsen verwechselt (Vermutung).** `werte.json` wirtschaft.preise kennt „Spinnendrüse“ 30 und „Giftdrüse“ 20; der Katalog hat nur `spider_gland` mit dem Namen „Giftdrüse“ und Preis 30.
4. **Wolfmodell an zwei Stellen entschieden:** figuren.json nennt `kaufwolf-<fell>.bin`; `figur.gd:400` lädt `wolf-<fell>.bin`, außer `aufruf.gd:82` setzt kaufwolf, was in jedem Bau mit Kaufmodellen geschieht. Vermutung: im echten Build kein Widerspruch, aber die Entscheidung steht im Code, nicht in den Daten.

**Doppelt, heute gleich (jede Änderung muss an zwei bis drei Stellen):**
5. `arena.gd:14–21` und `kampfort.gd:27–49`: FRONT_M, BACK_M, HALF_M, FOE_HALF_M, NEAR_M, ALONE_HERO_B, FOE_LEFT_* mit denselben Zahlen.
6. `figur.gd:12–13` HERO_R/HERO_REACH gegen `werte.json` arena.umriss_mensch/reichweite_mensch.
7. Kits/Felle: `figur.gd:31–91`, godot.yml:475–486, `<art>-info.json`, dazu kennungen.felle.
8. Jäger, Lauerer, Kartengruppe, Vierbeiner, Größe, Kopf, Schatten: Code (`streuner.gd`, `figur.gd`, `kampfort.gd`) und Spiegel in `werte.json` kennungen; `tools/figurenpruefung.py` hält beide gleich (heute 0 neue Befunde, 7 behobene, `--stand` fällig; Lauf 13.12.).
9. Ruhelaut teilweise doppelt: die 4 Einträge in `figur.gd:1469` stehen gleich auch in `kampfklang.json` ruhelaut (dort 9).
10. Kampftasche: `spiel.gd:733` und `werte.json` kampftasche.
11. Ladenbestände (Vorräte): `geschichte.gd:61–63` und `gegenstaende.json` bezug, Vorräte gleich; die Ausrüstung bei Thessa steht nur im Katalog.
12. Preis/Stufe der Grundformen: `held.json` und `gegenstaende.json` (zur Laufzeit überschrieben).
13. Begleiter: `chance` aus `werte.json` merkmale.rudel mit Ersatz im Code (`aufruf.gd:102, 150`); Name, Größe (`scale`) und Fluchttexte von Jungwolf und Leibwache nur im Code (`aufruf.gd:131–137`).

### 1.5 Zahlen und Texte im Code (Verstoß gegen „Zahlen in den Datendateien“, LEITFADEN.md:46)

- Mindestens 625 Zahlkonstanten in Spielskripten (Muster `^const NAME := Zahl`, oberste Ebene, ohne `tests/` und `probe/`; eingerückt 26 mehr; Zählung 13.12.): `kampf/figur.gd` 109, `kampf/kampfort.gd` 45, `klang/klang.gd` 38, `skripte/leute.gd` 30, `kampf/kampf_ui.gd` 21, `skripte/licht.gd` 20, `kampf/ragdoll.gd` 19, je 14 `regeln/arena.gd`, `regeln/spuren.gd`, `skripte/streuner.gd`. Nicht jede ist eine Spielzahl (manche sind Rechengenauigkeit, so gekennzeichnet in `arena.gd:23`, `ebene.gd:11`), aber die meisten sind es (Tempo, Abstände, Zeiten, Pegel).
- Dazu Tabellen je Art im Code: Größe (`kampfort.gd:54`, `figur.gd:64`), Felle und Kits (`figur.gd:31–91`), Tierlaute (`klang.gd:1062`), Dorftiere (`leute.gd:152–166`), Waffengruppen (`brs_held.gd:488`), Schildlage (`figur.gd:590`).
- Spieltexte im Code: `geschichte.gd` (75 Einträge {de, en}, dazu Sprechernamen doppelt, Fund vom 10.12.), `laden.gd:28–50`, `sprache.gd:75` DINGE, `mars.gd`/`mars_texte.gd`, `aufruf.gd:130–137`, `kampfort.gd:287`.

### 1.6 Nachträge der Prüfer (13.12., gelesen und bestätigt, wo vermerkt)

- **Widerspruch Held (bestätigt):** Ein Schurke ohne Herkunft bekommt im Bild „Herumtreiber“ (`kampf/figur.gd:4755`), in den Regeln „Jägerkind“ (`regeln/brs_kampf.gd:20`). Vermutung: er sieht aus wie ein Herumtreiber und kämpft wie ein Jägerkind.
- **Aufstellung je Kampfgruppe und Körper je Gruppe** im Code: `kampf/aufruf.gd:24–79, 96–121`.
- **Sonderwirkungen je Art** im Code: `regeln/mars.gd:2974–3004` (Wolf flieht vor Feuer, Seide verbrennt, Keiler rasend, Gallerte teilt sich); Text „Vorsicht“ doppelt: im Spiel `mars.gd:2900` WISSEN_GEGEN, im Katalog `tools/figuren/figuren.json` vorsicht (nur wo WISSEN_GEGEN fehlt).
- **Weitere Texte je Figur:** Kampfblende je Gegner `godot/daten/intro.json` kampfblende.gegner; Absichten des Bosses `kampf/marstips.gd:23`; Gesprächsvarianten `skripte/varianten.gd` (erzeugt von `tools/varianten504.py`); Klopfstimme, Markt, Ruf `geschichte.gd:444, 478, 587`.
- **Weitere Tabellen je Art/Person im Code:** `figur.gd:1464` RUHE_DAZU, `:2509` TURN_DPS_ART, `streuner.gd:45, 50` RUHE_KARTE, SITZ_KARTE, `heldfigur.gd:2201` RUHE_JE, `heldfigur.gd:20, 50, 125` FRAU_FRISUR, HAUT_EICHUNG_VOLK, VOLK_KOPF, `figur.gd:4754` KNICK_GRAD, `mars.gd:758` VOLK_ALT.
- **Aussehen je Variante steht in den Bauskripten:** `tools/blender348/goblin.py:23–99` (Kits, Arten), `kaufgrabhund.py:42–55`, `kaufskelett.py:44–51` (Häute, Statur, Augen), `fledermaus.py:54–82` (Felle, Größe), Bewegungsnamen `kaufratte.py:111`, `kaufskelett.py:41`. Ein neues Kit heißt heute „Python ändern“.
- **Söldnernamen dreifach:** `testmodus.gd:270`, `tabellen.gd:17`, `kampf/probe.gd:13`.
- **Gegenstände:** Tragart und Lage je Waffe `skripte/tragen.gd:14, 16`; Wirkungstexte `skripte/ladenschirm.gd:565`; Einzelstück je Waffengruppe `geschichte.gd:34`; Schadensart-Texte doppelt `beute.gd:15` („Slash“) und `mars.gd:32` („slash“); Liste der gebauten Waffen `godot.yml:402–406`.
- **Dorftiere:** Bau und `leute.gd:156` kennen auch das Rind, Katalog nicht; laut `leute.gd:150` ist das Rind „vorerst ganz weg“, wird aber gebaut (godot.yml:436).
- **Theodors neue Dateien** `regeln/klinge.json`, `sturz.json` enthalten auch Listen je Waffe und Schild; „nur Regeln“ in 1.1 stimmt also nur zum Teil.

## 2. Feldliste gegen den Bestand

Grundlage: `/mnt/project-files/friedrich/feldliste-figurenkatalog.md` (10.12.). Der Katalog ist seither gewachsen: Monster haben jetzt auch verhalten, masse, beruhigbar, zerlegen, erfahrung_basis, stimme_tempo, merkmale, fx; Leute koerper, kleidung, laden, taetigkeiten, auftritt (figuren.json, erzeugt 13.12.). Mehrere ✗ der Feldliste sind damit im Katalog, aber das Spiel liest sie dort nicht.

**Felder, die fehlen (im Spiel genutzt, nicht in der Feldliste):**
1. **Schlüssel und Körper:** die eine Kennung je Figur; Kit als `kennung:kit`; welcher Körper gezeigt wird (`kaufwolf`, `kauf_*`, `grimm`; `aufruf.gd:82`, `figur.gd:388–408`).
2. **Maße im Bild:** Größe im Kampfort, Kopfhöhe (Lebensbalken), Bodenschatten, Schnauze/Pfotenfleck (`figur.gd:39–40, 152–156`, `kampfort.gd:54`). Die Feldliste nennt nur die Maße der Ebene.
3. **Bewegung im Kampf:** Tempo Gehen/Rennen (gang_je_art), Startabstand, Startplatz, Drehen.
4. **Animationsnamen je Anlass** mit Herkunft: Zuordnung heute im Code (ALIAS, BITE, ABWEHR, RUHE). Die Feldliste fordert sie, sagt aber nicht, dass die Zuordnung aus dem Code heraus muss.
5. **Ruhelaut je Geste** und Trefferart (`kampfklang.json` ruhelaut, monster_fx).
6. **Kartenverhalten:** Jäger/Lauerer, Sichtweite (`leute.gd:93`), Kartengruppe; bei Dorftieren Pause, Flucht, Leine (`leute.gd:156–166`).
7. **Bauangabe:** welches Bauskript das Modell baut, mit welchen Parametern (godot.yml `ART=…`, Variantenliste), damit Katalog und Bau dieselbe Liste haben.
8. **Herkunft je gemessenem Wert:** Modelldatei und Prüfsumme, Werkzeug, Datum.
9. **Held:** Volk (Farben `held.json`, Modell `heldfigur.gd:41`, Höhe arena.hoehe_volk, Gang werte.json gang_volk), Herkunft (Start, Kopf `heldfigur.gd:30–40`), Statur, Geschlecht, Bewegungen, Klang. Der Held ist anders als alle anderen: frei kombiniert (fakten.md), also kein Eintrag „je Figur“, sondern je Volk, je Herkunft, je Statur.
10. **Söldner/Gefährte:** heute nur Namen (`testmodus.gd:270`); Garrick als Gefährte ab Kapitel 2 hat keine Kampfdaten.

**Überflüssig oder falsch eingeordnet:**
- „Bestiarium-Speicher“ (Spielstand, nicht Katalog; steht dort schon so).
- „Zählung unter drei“ ist ein Werkzeug, kein Feld.
- Lange Texte (Sprüche, Hörensagen, Gespräche) gehören als **Verweis auf die Textmarke** in den Katalog, nicht als Kopie; die Texte bleiben in der Textquelle (Story).

**Was die Gegenstände brauchen (Felder je Gegenstand):** Kennung; Name und Text (eine Fassung); Art, Platz; Stufe, Preis; Regelwerte (Gruppe, Schadensart, Flags, Rüstungswert, Schild); Last; Seltenheit/Affixe erlaubt; Zustand/Abnutzung; Wirkung (Heilung, Wurf, Kampftasche ja/nein); Bezug (Laden je Person, Beute, Rezept, Zerlegen); Modell (Bauskript oder Kaufteil, Datei), Griff/Lage (gemessen, mit Herkunft), Rücken; Bild; Klang; Effekt. Heute verteilt auf 9 Stellen (1.3).

## 3. Rat

### 3.1 Meine Meinung

Ja zu einer Stelle. Ein Heiltrank hat heute drei Namen, eine Ratte drei Schlüssel, eine Kit-Liste steht in Code, Bau und Info-Datei, ein Schurke hat zwei Herkünfte. Das kostet bei jeder Änderung Zeit und erzeugt Fehler, die erst im Build auffallen. Widerspruch erhebe ich gegen drei Wege dahin:

- **Keine Riesendatei für alles.** `werte.json` (140 KB, Zeilen bis 4 363 Zeichen, `arena.reichweite_je_angriff` werte.json:343) zeigt das Problem: Konflikte entstehen in Zeilen, und lange Zeilen bündeln viele Werte. Abhilfe ist das Format (ein Feld je Zeile), nicht zwingend eine Datei je Figur.
- **Keine Datei je Figur.** Das war mein erster Entwurf; ein Prüfer hat ihn zu Recht angegriffen: Kampf- und Messänderungen gehen quer über alle Arten (Theodor ändert form_je_art für rund 20 Arten in einem Zug), Ausgleich von Leben und Schaden über alle Monster müsste 18 Dateien anfassen. Ein Eintrag je Figur in einer Datei je Bereich hat dieselben Vorteile ohne diese Nachteile.
- **Keine reine Ansicht.** Der heutige Katalog wird aus den alten Stellen erzeugt. Zum Nachschlagen gut, aber geändert wird weiter an vielen Stellen (Chef 10.12., 12:59: „wir können an einer Stelle ändern“).

### 3.2 Was ich für richtig halte

1. **Eine Heimat je Wert.** Was je Figur gilt, steht im Figurenkatalog als Quelle (von Hand, ein Eintrag je Kennung, z. B. `godot/daten/figuren.json` als Quelle statt als Bauergebnis); was je Gegenstand gilt, in `gegenstaende.json` (gibt es schon). Ein Feld je Zeile, damit parallele Threads selten auf dieselbe Zeile treffen.
2. **Ein Schlüssel**: die Kennung (`wolf`). Varianten als `wolf:grau`; Held und Söldner als Kombination wie heute bei den Messwerten (`held:FIGHTER:longsword`), aber nur dort, wo der Wert wirklich von der Kombination abhängt; sonst je Volk, Herkunft, Statur. Deutsche Anzeigenamen nie als Schlüssel.
3. **Verweisen statt kopieren**: Modell = Bauskript, Parameter, Datei; Klang = Dateinamen; Bewegungen = Name im Modell je Anlass; Texte = Textmarke. Auch die Aussehen-Parameter aus den Bauskripten (Kits, Felle, Statur, Größe) gehören in den Katalog, der Bau liest sie dort. Große Binärdaten bleiben im Kaufrepo und im Bau.
4. **Gemessenes getrennt, nur vom Werkzeug**: eine Datei `gemessen` je Bereich mit Herkunft je Wert (Modell, Werkzeug, Datum, Prüfsumme soweit die Bauausgabe gleich bleibt; das ist laut Cäsars UV-Arbeit nicht sicher, dann Datum und Bau-Nummer). Speichern statt im Bau messen, weil Messen Godot mit allen Modellen braucht und den Bau verlängert.
5. **Regeln bleiben in `werte.json`**: was für alle gilt (Formeln, Trefferchance, Kerben, Welt, Tragkraft-Regel, Schaden je Waffengruppe). Grenzfälle (absichten je Art, Begleiter, Sonderwirkungen in `mars.gd`) zählen als „je Figur“. Die Simulation liest dieselbe Quelle, damit Spiel und Rechnung nicht auseinanderlaufen (Beute, 1.4 Nr. 2).
6. **Ein Leser, eine Sperre**: `FigurenKatalog` und `Katalog`; der Code fragt nur sie. Listen je Art im Code fallen weg, nicht gespiegelt. `figurenpruefung.py` wird zur Sperre gegen neue Dopplungen.
7. **Ab sofort**: Neue Werte je Figur oder Gegenstand nur an ihrer künftigen Heimat oder, solange die fehlt, an genau einer bestehenden Stelle, nie zusätzlich im Code. Das bremst Theodor nicht.

### 3.3 Für und Wider

| Für | Wider |
|---|---|
| Eine Änderung an einer Stelle; Widersprüche wie Tränke, Beute, Herkunft fallen weg | Großer Umbau: rund 200 Testdateien hängen an `werte.json`, rund 21 Werkzeuge lesen sie; jeder Schritt muss zeigen, dass das Spiel gleich bleibt |
| Alles zu einer Figur in einem Eintrag lesbar und änderbar, auch für neue Gegner in Kapitel 2 (Chef 12.12., 20:51 „nicht jedes Mal bei 0 anfangen“) | Der Umbau berührt `figur.gd` (6 616 Zeilen), `ebene.gd`, `mars.gd`: Theodors Gebiet; darum nach „Kampf fertig“ |
| Ausgleich über alle Figuren bleibt in einer Datei möglich | Gemessenes hängt am Bau (voller Lauf mit Cache etwa 26–29 min, laufzeiten.md); die Trennung Quelle/gemessen muss streng sein |
| Zahlen kommen aus dem Code (LEITFADEN.md:46) | Der Blender-Bau hängt seinen Cache an `leute.json` (`kauf_cache.py:68`); Cäsars Zweige ändern gerade `kauf_cache.py` und godot.yml |
| Simulation und Spiel lesen dasselbe | Bauskripte müssen Aussehen-Parameter aus dem Katalog lesen statt aus eigenem Code |

**Andere Wege, verworfen:** A Datei je Figur (Ausgleich mühsam, mehr Zusammenbau, siehe 3.1); C so lassen und nur prüfen (die Spiegelprüfung gibt es seit 1385, die Widersprüche sind trotzdem da).

### 3.4 Umstellweg in Schritten

Schritt 0 jetzt (nur Doku und die Regel „keine neue Dopplung“); Schritte 1–6 nach „Kampf fertig“ (Chef 13.12., 11:06: Kampf hat oberste Priorität).

1. **Gegenstände**: `gegenstaende.json` wird die Heimat für Namen, Texte, Regelflags (`held.json` grundformen), Waffengruppe (`brs_held.gd:488`), Läden (`geschichte.gd:34, 61–63`), Kampftasche (`spiel.gd:733`, werte.json kampftasche), Last (werte.json tragkraft.last_art), Wirkungstexte (`ladenschirm.gd:565`, `sprache.gd:75`), Tragart (`tragen.gd:14, 16`), Zerlegen-Teile mit Kennung. Kein Zweig der letzten drei Tage ändert diese Dateien außer `werte.json` (Theodor nur arena, andere Zeilen) und `spiel.gd` (andere Stellen); geprüft 13.12.
2. **Leute und Dorftiere**: `leute.json`, `kartenblatt.json` leute, Auftritt als Verweis auf karten.json, `leute.gd` DORFTIERE/TIERPAUSE, `klang.gd` TIERLAUT, RUHE_JE, Klopfstimmen; Bau-Cache mit Cäsar abstimmen (`kauf_cache.py`), heldfigur.gd mit den Kleider-Threads (vier offene Zweige, 13.12.).
3. **Monster, Regelteil**: kennungen, monster, monsterregeln, absichten, kampfklang, Listen aus `streuner.gd`, `figur.gd`, `kampfort.gd`, `aufruf.gd`, Sonderwirkungen und WISSEN_GEGEN aus `mars.gd`, Aussehen-Parameter aus den Bauskripten; Simulation liest mit.
4. **Gemessenes**: arena kapsel/form/höhe/gang/reichweite, `halt.json` → `gemessen` mit Herkunft; `ebene.gd`, `figur.gd` lesen über den Katalog. Theodors Kern, darum zuletzt im Kampfteil.
5. **Held und Söldner**: Volk, Herkunft, Statur, Geschlecht; zusammen mit dem Passform-Ziel planen; Herkunft-Widerspruch (1.6) dabei auflösen.
6. **Aufräumen**: alte Stellen in jedem Schritt sofort gelöscht; Spiegelprüfung fällt weg, Sperre bleibt.

Jeder Schritt: vorher und nachher dieselben Testergebnisse (Kerntest, Ebene mit gleichem Seed), keine Spieländerung.

## 4. Fragen an den Chef

1. **Welche Form für „an einer Stelle“?**
   A: eine Datei je Figur und je Gegenstand.
   B: ein Katalog je Bereich (Figuren, Gegenstände) mit einem Eintrag je Figur bzw. Gegenstand als einzige Heimat; Gemessenes getrennt mit Herkunft; Regeln bleiben in `werte.json`.
   C: so lassen, nur Widersprüche beheben.
   **Rat: B.** Alles zu einer Figur steht beisammen und wird dort geändert, Ausgleich über alle bleibt einfach, und es ist weniger Umbau als A. C löst das Grundproblem nicht.
2. **Ja zu „ab sofort keine neue Dopplung“** (neue Werte je Figur oder Gegenstand nie zusätzlich im Code)? **Rat: Ja.** Kostet nichts und verhindert, dass der Berg bis zur Umstellung wächst.
3. **Gegenstände (Schritt 1) schon vor „Kampf fertig“?** Sie kollidieren nicht mit dem Kampf (geprüft am Diff). **Rat: Nein**, erst nach „Kampf fertig“: Kampf hat Vorrang, und Budget und Testläufe sind knapp (nur ein Testbuild zur Zeit).

## 5. Funde (an Story und Regel, keine Chef-Frage)

- Itemnamen: Textquelle ist Homers Fassung (Marke 870.15: Healing Potion, Kostbarer Heiltrank, Brandflasche; im Spiel sichtbar); der Katalog muss sie übernehmen.
- Tierteile: Spiel lässt Fleisch und Felle fallen, Simulation nicht (1.4 Nr. 2); klärt der Regel-Thread spätestens bei Schritt 3.
- Schurke ohne Herkunft: Bild „Herumtreiber“, Regeln „Jägerkind“ (1.6).
- Rind wird gebaut, aber nicht genutzt (1.6).
- `figurenpruefung.py --stand` fällig (7 behobene Befunde).

## Geprüft

Inhaltlich gegengeprüft von: Prüfer A (alle Belege gegen das Repo; 3 Fehler, 10 Ungenauigkeiten, berichtigt) und Prüfer B (offene Frage „Was fehlt, was widerspricht sich?“; übersehene Quellen in 1.6 nachgetragen, Rat von „Datei je Figur“ auf „ein Eintrag je Figur, eine Heimat je Wert“ geändert, Fragen neu gestellt), 13.12. Die geänderte Fassung ist nicht noch einmal geprüft.
