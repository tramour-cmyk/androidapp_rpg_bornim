# Deckung zur Form des Ziels (Bello 25.12.; Bericht ergebnisse/grimmzahn-festgefahren, Lage 2): Die Deckung ((7) Teil A, ebene.gd
# _deckung_in) rechnete auf der Linie Punkt zu Punkt. Grimmzahn ist 2,61 m lang: sein Kopf stand 0,70 m frei vor dem Helden, sein
# Punkt hinter dem Stamm. Volle Deckung, 0 % Trefferchance, 60 Runden lang. Jetzt geht die Linie zum nächsten Punkt der Form.
#  1. Gemessene Lage: Held und Grimmzahn nah, der Stamm deckt Grimmzahn nicht mehr, die Trefferchance ist über 0.
#     Auch die Gegenrichtung (Freigabe Gemini 25.12.): die Linie geht von der Form des Angreifers aus, Grimmzahns Biss auf den
#     Helden ist in dieser Lage nicht mehr gedeckt.
#  2. Stamm wirklich zwischen den Figuren: die Deckung bleibt voll, die Trefferchance 0 (Chef 11.12., 10:57), in beiden
#     Richtungen, mit dem Wolf und mit dem langen Grimmzahn.
#  3. Die Deckung hängt nicht vom Blick ab, den der Angreifer vorher hat (Bello 25.12.): gemessene Stellung eines Zaubers, dessen
#     Linie den Stamm streift; mit drei Blicken des Helden dieselbe Deckung.
# Gegenprobe: DECKUNG_FORM_GEGENPROBE=1 rechnet wie früher zum Punkt des Ziels (ebene.gd deckung_zur_form), =2 nur wie zuvor vom
# Punkt des Angreifers (deckung_von_form), =3 mit dem Blick, den der Angreifer gerade hat (deckung_blick_zum_ziel); der Test muss
# jedes Mal rot sein.
# Run: godot --headless --path godot -s res://tests/deckung_form.gd   (Exit 0 = alles gut)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const Weg = preload("res://regeln/weg.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const EPS := 0.01     # Rechengenauigkeit in Metern, keine Spielzahl
const ORT_FALL := "wald:lichtung"
const WAFFE := "quarterstaff"     # der gemessene Held trug den Stab (Form held:WIZARD:quarterstaff)
# gemessene Lage 2 (laeufe/zwei-311.log, Runde 13): Punkt, Blick in Grad
const LAGE := {"hero": [Vector2(-6.078751, -1.982008), -18.0], "g0": [Vector2(-3.95, -0.10), 187.0]}
const SEITE := Vector2(-5.696068, -1.058129)     # gemessen: ein Feld zur Seite, zum Vergleich in der Ausgabe
# Stamm wirklich dazwischen: Held westlich, Wolf östlich des Stamms (-4,83, -1,38), auf einer Linie, Kopf zum Helden
# gemessene Stellung eines Zaubers (behebung/deckmess2.txt): die Linie vom Helden zu Grimmzahns Kopf streift den Stamm
const STREIF_HELD := Vector2(-6.023112, -2.153099)
const STREIF_ZIEL := [Vector2(-2.439466, 2.199406), -129.0]
const STREIF_BLICKE := [72.0, -90.0, 180.0]
const DAHINTER := {"hero": [Vector2(-6.2, -1.38), 0.0], "g0": [Vector2(-2.0, -1.38), 180.0]}

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0


func _initialize() -> void:
	Ebene.deckung_zur_form = OS.get_environment("DECKUNG_FORM_GEGENPROBE") != "1"
	Ebene.deckung_von_form = OS.get_environment("DECKUNG_FORM_GEGENPROBE") != "2"
	Ebene.deckung_blick_zum_ziel = OS.get_environment("DECKUNG_FORM_GEGENPROBE") != "3"
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	_gemessen()
	_dahinter("wolf")
	_dahinter("dire_wolf")
	_blick()
	print("DECKUNGFORM %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [was, wie])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, wie])


## [waffe]: Kennung der Waffe; sie bestimmt die Form der Figur in der Ebene (arena.gd modell)
func _figur(id: String, platz: Vector2i, waffe := WAFFE) -> Mars.Fighter:
	var W := Brs.lade()
	var k := {"stufe": 2, "werte": {"kraft": 6, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4},
		"fert": {"Einhänder": 10, "Ausweichen": 10}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": "Einhänder", "art": W.waffen["Einhänder"].art}, "leben": 500, "mana": 40, "volk": "Mensch"}
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": waffe, "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": false, "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = 2
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = k
	return Mars.hero_fighter(id, "PARTY", platz, sheet, 500, null, skills)


## Kampf am Ort mit Kerben; [lage] Kennung → [Punkt, Blick in Grad]
func _kampf(h: Mars.Fighter, ids: Array, lage: Dictionary, ort: String) -> Mars:
	var foes := []
	for i in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), mo, 999))
	var m := Mars.new([h], foes, tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	m.kampfort = ort
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = func(_t, _i) -> String: return Mars.NONE
	m.gk._einrichten()
	m.gk.runde = 1
	var e: Ebene = m._ebene()
	for id: String in lage:
		m.arena_punkte[id] = lage[id][0]
		e.blicke[id] = deg_to_rad(float(lage[id][1]))
	for f: Variant in e.figuren:     # _sync nimmt den Blick der stehenden Figur, nicht den der Liste
		if lage.has(f.id):
			f.blick = deg_to_rad(float(lage[f.id][1]))
	return m


## 1. die gemessene Lage
func _gemessen() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf(h, ["dire_wolf"], LAGE, ORT_FALL)
	m.gk.zug_beginnen(h)
	var e: Ebene = m._ebene()
	var g: Variant = m.by_id("g0")
	var wie := 0
	e._sync()
	for x: Variant in e.figuren:
		if x.p.distance_to(LAGE[x.id][0]) < EPS:
			wie += 1
		print("  Figur %s %s: Punkt %s, Blick %.0f°, Form %s" % [x.id, x.modell, x.p, rad_to_deg(x.blick), e.kapsel(x)])
	var d: Dictionary = e.deckung(h, g)
	var v: Dictionary = m.gk.treffer_vorschau(h, g, Kerbe.WAFFE)
	var vs: Dictionary = m.gk.treffer_vorschau(h, g, Kerbe.WAFFE, SEITE)
	ok("Lage wie gemessen", wie == LAGE.size() and e.nah(h, g), "%d von %d Figuren am Punkt der Messung, Grimmzahn ist für den Helden nah: %s" % [wie, LAGE.size(), e.nah(h, g)])
	ok("Kopf frei, keine Deckung", d.is_empty(), "Deckung des Helden auf Grimmzahn: %s" % [d])
	ok("Trefferchance über 0", int(v["chance"]) > 0 and not bool(v["deckung"]), "am Platz %d %%, ein Feld zur Seite %d %% (dort war sie schon früher frei)" % [int(v["chance"]), int(vs["chance"])])
	var biss: Dictionary = e.deckung(g, h)
	ok("Biss nicht gedeckt", e.nah(g, h) and biss.is_empty(), "Deckung von Grimmzahn auf den Helden: %s" % [biss])


## 2. der Stamm wirklich dazwischen
func _dahinter(art: String) -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf(h, [art], DAHINTER, ORT_FALL)
	m.gk.zug_beginnen(h)
	var e: Ebene = m._ebene()
	var g: Variant = m.by_id("g0")
	e._sync()
	for x: Variant in e.figuren:
		print("  Figur %s %s: Punkt %s, Blick %.0f°, Form %s" % [x.id, x.modell, x.p, rad_to_deg(x.blick), e.kapsel(x)])
	var d: Dictionary = e.deckung(h, g)
	var v: Dictionary = m.gk.treffer_vorschau(h, g, Kerbe.WAFFE)
	var r: Dictionary = e.deckung(g, h)
	ok("Stamm dazwischen deckt (%s)" % art, not d.is_empty() and bool(d.get("voll", false)) and int(v["chance"]) == 0, "Deckung %s, Trefferchance %d %%" % [d.get("name", "keine"), int(v["chance"])])
	ok("auch in der Gegenrichtung (%s)" % art, not r.is_empty() and bool(r.get("voll", false)), "Deckung des Gegners auf den Helden: %s" % [r.get("name", "keine")])


## 3. dieselbe Stellung, drei Blicke des Angreifers: dieselbe Deckung
func _blick() -> void:
	var erg := []
	for b: float in STREIF_BLICKE:
		var h := _figur("hero", Vector2i(Mars.FRONT, 0))
		var m := _kampf(h, ["dire_wolf"], {"hero": [STREIF_HELD, b], "g0": STREIF_ZIEL}, ORT_FALL)
		m.gk.zug_beginnen(h)
		var e: Ebene = m._ebene()
		e._sync()
		var d: Dictionary = e.deckung(h, m.by_id("g0"))
		erg.append("keine" if d.is_empty() else ("voll" if bool(d["voll"]) else "teil"))
		print("  Blick %.0f°: Form des Helden %s, Deckung %s" % [b, e.kapsel(e.finde("hero")), erg[erg.size() - 1]])
	ok("Deckung ohne Blick", erg.all(func(x: String) -> bool: return x == erg[0]), "Blicke %s: Deckung %s" % [STREIF_BLICKE, erg])
