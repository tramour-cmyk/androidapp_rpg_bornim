# Daten an einer Stelle: Bestandsaufnahme, Feldliste, Rat (Ökonom, 13.12.)

Auftrag: Chef 13.12., 11:53 „Prüf die Feldliste, lass es gegenprüfen, schau, wo die Lücken sind. … Wo ziehen wir bisher die Werte her? Für Kämpfe, Animationen, Sounddateien, sonst was. Das muss sich alles aus meiner Sicht da wiederfinden. Wenn du sagst, es ist keine schlaue Idee, es zentral an einer Stelle zu haben, dann ist jetzt deine Zeit, Widerspruch zu erheben.“ Nur lesen und berichten, nichts am Spiel geändert.

Stand: main 6332343 (13.12.), Kampfzweig Theodor `claude/project-thread-99ydu5` (Stand 13.12., 10:58). Belege sind Datei:Zeile oder Datei mit JSON-Schlüssel; alles andere steht als „Vermutung“ da.

## Kurz

1. **Das Spiel liest den Figurenkatalog nicht.** `daten/figuren.json` wird im Bau erzeugt (godot.yml:117), gelesen nur von `regeln/figurenkatalog.gd` und den Tests; kein Spielskript ruft `FigurenKatalog` auf (grep, 13.12.). Der Katalog ist heute eine **Ansicht**, keine Quelle. Wer etwas ändern will, ändert weiter an den alten Stellen.
2. **Eine Figur hat heute bis zu drei Schlüssel.** In `werte.json` steht der Wolf als `wolf` (kennungen, monsterregeln), als `Wolf` (monster, arena, wirtschaft) und in arena auch als `held:FIGHTER:longsword` oder `Skelett:schild`. Preise und Zerlegen stehen sogar unter dem deutschen Anzeigenamen („Heiltrank“, „Fell klein“).
3. **Viele Werte stehen doppelt, einige widersprechen sich.** Beispiele mit Beleg in 1.4: drei verschiedene Namen für Heiltränke und Brandflasche; Beute im Spiel anders als in der Simulation; Maße im Code und in `werte.json` doppelt.
4. **Hunderte Zahlen und viele Spieltexte stehen im Code** (625 Zahlkonstanten in Spielskripten, 109 davon in `kampf/figur.gd`), dazu Listen je Monsterart, Ladenbestände und Itemnamen.
5. **Gemessene Werte stehen von Hand gepflegt neben Regelwerten.** Kapsel, Körperform, Höhe, Gang und Reichweite werden am Modell gemessen und mit einem Werkzeug in `werte.json` eingetragen (`arena._form_je_art`). Ändert sich ein Modell (Statur, neue Goblins), veraltet der Wert, ohne dass es jemand merkt.

**Rat:** Ja zu „alles an einer Stelle“, aber nicht als eine Riesendatei. Je Figur und je Gegenstand **ein Eintrag als Quelle** (eigene kleine Datei), mit einem Schlüssel; Modelle, Klänge und Bewegungen nur als Verweis; gemessene Werte nur vom Werkzeug, mit Herkunft; Regeln (Formeln, Kampfzahlen, die für alle gelten) bleiben in `werte.json`. Umstellen erst nach „Kampf fertig“, Schritt für Schritt, Gegenstände zuerst. Einzelheiten in Teil 3, Fragen in Teil 4.

---

## 1. Bestandsaufnahme: woher das Spiel heute jeden Wert holt

### 1.1 Die Quellen

| Datei | was | von Hand / im Bau | Schlüssel | Leser im Spiel |
|---|---|---|---|---|
| `tools/sim444/werte.json` → Bau kopiert nach `daten/werte.json` (godot.yml:115) | Regeln **und** Werte je Figur: monster (295), arena (319) mit kapsel/form/höhe/gang/reichweite, wirtschaft (443), kampftasche (665), monsterregeln (840), kennungen (862), fx (884), absichten (610), waffen (184), tragkraft (817), gegenstaende (729) | Hand; arena-Messwerte per Werkzeug (`tools/sim444/form_eintragen.py`) | gemischt: `wolf`, `Wolf`, `held:KLASSE:waffe`, `Art:kit`, deutsche Namen | `regeln/brs.gd:9`, `regeln/brs_held.gd:17`; auch 21 Werkzeuge in `tools/` (u. a. Simulation `sim444/sim.py`) |
| `tools/figuren.py --katalog` → `daten/figuren.json` (godot.yml:117) | Figurenkatalog (Monster 18, Leute 13, Dorftiere 3), zusammengesetzt aus den anderen Quellen, liest auch Konstanten aus `figur.gd`, `aufruf.gd`, `mars.gd` per Muster (figuren.py:47–51) | Bau | Kennung | nur Tests (`figurenkatalog_442`, `katalog_kampf_2188`) |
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
| Bewegungen | in den Modellen; Namen und Zuordnung im Code: `figur.gd:104` ALIAS, `:144` BITE, `:1463` RUHE, `:5812` ABWEHR; Ruhe auf der Karte kennungen.ruhe/sitz | leute.json ruhe/geh, `ruhe.json` | im Modell | `heldfigur.gd:53–61` SCHLEIFEN, RICHTUNG; `figur.gd:445–446` KAMPF_SCHLEIFEN |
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
| Gewicht, Last | `werte.json` tragkraft.last_art, last_ruestung (817), gelesen über `tragkraft.gd:18` |
| Kampftasche, Wirkung | `werte.json` kampftasche (665), kampftraenke, welt.heilung; **und** `spiel.gd:733` KAMPF_TASCHE (Code, gleiche Liste) |
| Läden, Rezepte | `geschichte.gd:61–63` SHOP_STOCK, OSRIC_STOCK, HERBALIST_STOCK (Code; das Spiel nimmt diese); **und** `gegenstaende.json` bezug (gleicher Inhalt, geprüft); Rezepte `texte.json` rezepte |
| Modell | Waffen: `tools/blender348/waffen.py` (Form im Python-Code, KINDS Zeile 466), Bau godot.yml:400–482; Kleidung: `gegenstaende.json` netz/teil (Kaufpaket); Kutte, Kopfteile, Rückenlage im Code `heldfigur.gd:733–765, 1053`; 52 von 102 Einträgen ohne Modell, darunter 14 Waffen (mace, spear, rapier, battleaxe, morningstar, warhammer, wand, greatsword, greataxe, maul, halberd, staff, longbow, light_crossbow) |
| Griff, Lage in der Hand | `regeln/halt.json` (gemessen), `daten/faust_*.json`, `figur.gd:584–590` OFF_HAND, SCHILD_LAGE (Code) |
| Bild | `daten/ding-*.bild`, `stueck-*.bild` (`tools/dinge/dingbilder.py`) |
| Klang, Effekt | Klang über Schadensart/Gruppe (`klang.gd:489`); Effekt `werte.json` fx.waffengruppe |
| Zerlegen (Tierteile) | `werte.json` wirtschaft.zerlegen.teile nach **deutschen Namen** („Fell klein“, „Zähne“); keine Kennung im Katalog; Bilder ohne Katalogeintrag: acid, bone, chitin_plates, gold, hide, small_pelt, teeth, venom_gland. Zerlegen ist im Spiel nicht eingebaut (grep „zerlegen“: nur ein Text, `erschaffung_brs.gd:145`) |

### 1.4 Doppelt oder widersprüchlich (je mit Beleg)

**Widersprüche (Spieler oder Rechnung sieht Verschiedenes):**
1. **Itemnamen dreifach.** Heiltrank EN: „Healing Potion“ (`texte.json`, `sprache.gd:76`) gegen „Potion of Healing“ (`gegenstaende.json:2577`). `superior_potion`: „Kostbarer Heiltrank“ gegen „Überragender Heiltrank“. `alchemist_fire`: „Brandflasche“ gegen „Alchemistenfeuer“ (dazu „Alchemistenfeuer“ in `werte.json` kampftasche/wirtschaft). Vermutung: Laden und Inventar zeigen den einen, Einzelstück-Meldungen den anderen Namen (`sprache.gd:68` nimmt den Katalognamen nur für Einzelstücke).
2. **Beute: Spiel und Simulation rechnen verschieden.** Das Spiel lässt Fleisch und Felle fallen (`monsterregeln.wolf.beute`: raw_meat 0,6, wolf_pelt 0,45; gelesen `tabellen.gd:44`). Die Simulation liest `wirtschaft.beute` (`sim444/sim.py:850`), dort nur Heiltrank, mit dem Satz „Tierteile … nur noch über Zerlegen“ (`wirtschaft.beute._quelle`). Gleich bei Wildschwein, Fledermaus, Spinne, Ratte.
3. **Drüsen verwechselt (Vermutung).** `werte.json` wirtschaft.preise kennt „Spinnendrüse“ 30 und „Giftdrüse“ 20; der Katalog hat nur `spider_gland` mit dem Namen „Giftdrüse“ und Preis 30.
4. **Katalog zeigt ein anderes Modell als der Kampf (Vermutung, nicht nachgeprüft):** figuren.json nennt für den Wolf `kaufwolf-<fell>.bin`; `figur.gd:400` lädt `wolf-<fell>.bin`, außer `aufruf.gd:82` setzt kaufwolf. Das hängt von der Probe ab; zu prüfen bei der Umstellung.

**Doppelt, heute gleich (jede Änderung muss an zwei bis drei Stellen):**
5. `arena.gd:15–22` und `kampfort.gd:27–49`: FRONT_M, BACK_M, HALF_M, FOE_HALF_M, NEAR_M, ALONE_HERO_B, FOE_LEFT_* mit denselben Zahlen.
6. `figur.gd:12–13` HERO_R/HERO_REACH gegen `werte.json` arena.umriss_mensch/reichweite_mensch.
7. Kits/Felle: `figur.gd:31–91`, godot.yml:475–486, `<art>-info.json`, dazu kennungen.felle.
8. Jäger, Lauerer, Kartengruppe, Vierbeiner, Größe, Kopf, Schatten: Code (`streuner.gd`, `figur.gd`, `kampfort.gd`) und Spiegel in `werte.json` kennungen; `tools/figurenpruefung.py` hält beide gleich (heute 0 neue Befunde, 7 behobene, `--stand` fällig; Lauf 13.12.).
9. Ruhelaut: `figur.gd:1469` und `kampfklang.json` ruhelaut.
10. Kampftasche: `spiel.gd:733` und `werte.json` kampftasche.
11. Ladenbestände: `geschichte.gd:61–63` und `gegenstaende.json` bezug.
12. Preis/Stufe der Grundformen: `held.json` und `gegenstaende.json` (zur Laufzeit überschrieben).
13. Begleiterwerte: `aufruf.gd:131–137` als Ersatz, wenn `werte.json` merkmale.rudel fehlt.

### 1.5 Zahlen und Texte im Code (Verstoß gegen „Zahlen in den Datendateien“, LEITFADEN.md:46)

- 625 Zahlkonstanten (`const NAME := Zahl`) in Spielskripten ohne Tests (Zählung 13.12.): `kampf/figur.gd` 109, `kampf/kampfort.gd` 45, `klang/klang.gd` 38, `skripte/leute.gd` 30, `kampf/kampf_ui.gd` 21, `skripte/licht.gd` 20, `kampf/ragdoll.gd` 19, `regeln/arena.gd` 14. Nicht jede ist eine Spielzahl (manche sind Rechengenauigkeit, so gekennzeichnet in `arena.gd:23`, `ebene.gd:11`), aber die meisten sind es (Tempo, Abstände, Zeiten, Pegel).
- Dazu Tabellen je Art im Code: Größe (`kampfort.gd:54`, `figur.gd:64`), Felle und Kits (`figur.gd:31–91`), Tierlaute (`klang.gd:1062`), Dorftiere (`leute.gd:152–166`), Waffengruppen (`brs_held.gd:488`), Schildlage (`figur.gd:590`).
- Spieltexte im Code: `geschichte.gd` (75 Einträge {de, en}, dazu Sprechernamen doppelt, Fund vom 10.12.), `laden.gd:28–50`, `sprache.gd:75` DINGE, `mars.gd`/`mars_texte.gd`, `aufruf.gd:130–137`, `kampfort.gd:287`.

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

Ja zu einer Stelle. Das Bild heute ist genau das, was der Chef befürchtet: ein Heiltrank hat drei Namen, eine Ratte drei Schlüssel, und eine Liste von Kits steht in Code, Bau und Info-Datei. Das kostet bei jeder Änderung Zeit und erzeugt Fehler, die erst im Build auffallen. Mein Widerspruch gilt nicht dem Ziel, sondern drei naheliegenden Wegen dahin:

- **Nicht eine Riesendatei.** `werte.json` zeigt schon, was dann passiert: 140 KB, Zeilen bis 4 363 Zeichen (eine Zeile je Art in form_je_art), von mehreren Zweigen zugleich geändert (offen: 99ydu5 Theodor, Stand 13.12.; qed38c, Stand 11.12.). `leute.json` hat eine Zeile je Person; zwei Threads an derselben Person ergeben sicher einen Konflikt. Eine Datei für alles wäre die Engstelle aller Threads.
- **Nicht nur eine weitere Ansicht.** Der heutige Katalog wird aus den alten Stellen erzeugt. Das ist sauber zum Nachschlagen, ändert aber nichts daran, dass man an vielen Stellen ändern muss (Chef 10.12., 12:59: „wir können an einer Stelle ändern“).
- **Nicht Gemessenes von Hand pflegen.** Kapsel, Form, Höhe, Gang, Griff entstehen aus dem Modell. Stehen sie als Quelle neben Regelwerten, veralten sie still, sobald ein Modell neu gebaut wird.

### 3.2 Was ich für richtig halte

1. **Ein Eintrag je Figur und je Gegenstand ist die Quelle**, als eigene kleine Datei, z. B. `godot/daten/figuren/wolf.json`, `godot/daten/gegenstaende/potion.json`. Von Hand gepflegt, ein Thread ändert seine Figur, ohne andere zu stören. Der Bau setzt sie wie heute zu einer Datei für das Spiel zusammen (schnelles Laden, ein Leser).
2. **Ein Schlüssel**: die Kennung (`wolf`). Kits als `wolf:grau`, Held als `held:<volk>`, `held:<herkunft>`. Deutsche Anzeigenamen nie als Schlüssel.
3. **Verweisen statt kopieren**: Modell = Bauskript plus Parameter plus Datei; Klang = Dateinamen; Bewegungen = Name im Modell je Anlass; Texte = Textmarke. Große Binärdaten bleiben, wo sie sind (Kaufrepo, Bau).
4. **Gemessenes getrennt und nur vom Werkzeug**: `godot/daten/gemessen/<kennung>.json` mit Herkunft (Modell, Prüfsumme, Werkzeug, Datum). Ein Test wird rot, wenn das Modell sich geändert hat und der Wert nicht neu gemessen ist.
5. **Regeln bleiben in `werte.json`**: alles, was für alle gilt (Formeln, Trefferchance, Kerben, Welt, Tragkraft-Regel). Nur was „je Figur“ oder „je Gegenstand“ ist, zieht um. Die Simulation liest dieselben Einträge, damit Spiel und Rechnung nicht mehr auseinanderlaufen (Beute, 1.4 Nr. 2).
6. **Ein Leser**: `FigurenKatalog` und `Katalog`; der Code fragt nur sie. Jede Liste je Art im Code fällt weg, nicht gespiegelt. `figurenpruefung.py` wird zur Sperre: keine Kennung, keine Zahl je Art außerhalb des Katalogs.

### 3.3 Für und Wider

| Für | Wider |
|---|---|
| Eine Änderung an einer Stelle; Widersprüche wie bei Tränken und Beute fallen weg | Großer Umbau: 203 Testdateien und 21 Werkzeuge lesen `werte.json` (grep 13.12.); jeder Schritt muss beweisen, dass das Spiel gleich bleibt |
| Kleine Dateien je Figur: kaum Konflikte zwischen Threads | Der Umbau selbst berührt `figur.gd` (6 616 Zeilen) und `ebene.gd`, also genau Theodors Gebiet; darum erst nach „Kampf fertig“ |
| Neue Völker, Gegner, Kapitel 2: eine Datei anlegen statt an zehn Stellen (Chef 12.12., 20:51 „nicht jedes Mal bei 0 anfangen“) | Gemessene Werte bleiben vom Bau abhängig (Modelle entstehen im Bau, voller Lauf mit Cache etwa 26–29 min laut laufzeiten.md); die Trennung „Quelle / gemessen“ muss streng sein |
| Bestiarium, Figurenbilder und Prüfungen lesen dieselbe Quelle | Der Blender-Bau liest heute `leute.json` und hängt den Cache daran (`kauf_cache.py:68`); der Bau muss mit umgestellt werden, sonst baut er alles neu |
| Zahlen kommen aus dem Code heraus, wie LEITFADEN.md:46 verlangt | Mehr Dateien: wer etwas über alle Monster wissen will, braucht die erzeugte Gesamtansicht (gibt es schon) |

### 3.4 Umstellweg in Schritten

Keiner der Schritte 1–5 läuft vor „Kampf fertig“ (Chef 13.12., 11:06). Schritt 0 ist nur Doku.

0. **Jetzt, nur Doku:** Chef entscheidet Form und Namen (Teil 4). Feldliste wird zur Spalte „Quelle heute → Feld im Katalog“ (diese Bestandsaufnahme).
1. **Gegenstände** (kollidiert nicht mit Theodor: er ändert keine dieser Dateien, geprüft am Diff 13.12.): `gegenstaende.json`, `held.json` grundformen, `texte.json` dinge, `sprache.gd` DINGE, `geschichte.gd` Läden, `brs_held.gd` WAFFE_GRUPPE, `spiel.gd` KAMPF_TASCHE, `halt.json` → je Gegenstand ein Eintrag; Namen auf eine Fassung.
2. **Leute und Dorftiere:** `leute.json`, `kartenblatt.json` leute, karten.json-Auftritt als Verweis, `leute.gd` DORFTIERE/TIERPAUSE, `klang.gd` TIERLAUT; Bau-Cache auf die neuen Dateien. Vorher mit den Kleider-Threads abstimmen (heldfigur.gd ändern gerade vier Zweige, 13.12.).
3. **Monster, Regelteil:** kennungen, monster, monsterregeln, absichten, kampfklang, Listen aus `streuner.gd`/`figur.gd`/`kampfort.gd`/`aufruf.gd` → je Monster ein Eintrag; die Simulation liest mit.
4. **Gemessenes:** arena kapsel/form/hoehe/gang/reichweite, `halt.json` → `gemessen/` mit Herkunft; `ebene.gd` und `figur.gd` lesen über den Katalog. Das ist Theodors Kern, darum zuletzt.
5. **Held:** Volk, Herkunft, Statur, Geschlecht als eigene Einträge; zusammen mit dem Passform-Ziel planen, nicht daneben.
6. **Aufräumen:** alte Stellen sind in jedem Schritt sofort gelöscht, nicht gespiegelt; am Ende fällt die Spiegelprüfung weg, die Sperre bleibt.

Jeder Schritt: vorher und nachher dieselben Testergebnisse (Kerntest, Ebene mit gleichem Seed), keine Spieländerung.

## 4. Fragen an den Chef

1. **Ja zur Form?** Je Figur und je Gegenstand eine eigene kleine Datei als einzige Quelle, ein Schlüssel (die Kennung), Modelle/Klänge/Bewegungen nur als Verweis, gemessene Werte nur vom Werkzeug mit Herkunft, Regeln bleiben in `werte.json`. **Rat: Ja.** Grund: an einer Stelle ändern, ohne dass alle Threads an derselben Datei hängen.
2. **Ja zur Reihenfolge nach „Kampf fertig“: Gegenstände, Leute, Monster, Gemessenes, Held?** **Rat: Ja.** Gegenstände zuerst, weil sie nicht mit dem Kampf kollidieren und dort die meisten Widersprüche liegen.
3. **Welche Namen gelten?** Heiltrank EN „Healing Potion“ oder „Potion of Healing“; „Kostbarer“ oder „Überragender Heiltrank“; „Brandflasche“ oder „Alchemistenfeuer“. **Rat:** die Fassung aus `sprache.gd`/`texte.json` (Homer, Marke 870.15: Healing Potion, Kostbarer Heiltrank, Brandflasche); der Katalog übernimmt sie.
4. **Tierteile als Beute oder nur übers Zerlegen?** Das Spiel lässt Fleisch und Felle fallen, die Simulation nicht. **Rat:** das klärt der Regel-Thread bei Schritt 3; bis dahin nur als Fund im Projektplan, weil Zerlegen ohnehin nicht eingebaut ist.

## Geprüft

Inhaltlich gegengeprüft von: (wird nach den zwei Prüfern eingetragen)
