extends SceneTree
# 2152 Bild (Auftrag 5d): Arena von oben, je Fall Punkte, Umrisse und kerbe.gd spur (Wegstücke, Stellen der Antworten) als JSON;
# gezeichnet von tools/godot/bild_kerbe_2152.py. Fälle: Wachsoldat gegen zwei Wölfe mit Gegenschlag (ein Wolf fern, einer anderthalb
# Felder über nah), dasselbe mit Bogen und Wachschuss (Wölfe zweieinhalb Felder über nah, also jenseits der Schussweite), Kobold lauert.
# Jede Antwort an der Grenze der Reichweite bzw. Schussweite, das Wegstück dort geteilt (Sokrates 01.12., 03:45). Würfel: kein Treffer
# (Trefferchance 0), damit jeder Weg ganz zu sehen ist.
# Run: AUS=/tmp/kerbe_2152.json godot --headless --path godot -s res://tests/bild_kerbe_2152.gd

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
const Brs = preload("res://regeln/brs.gd")

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0
var ringe := 0
var ring_antwort := Mars.NONE
var K0 := {}


func _initialize() -> void:
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	K0 = (Brs.lade()["kampf"] as Dictionary).duplicate()
	_treffer(0)
	var faelle := []
	# 1: Gegenschlag
	var h := _held({"werte": {"kraft": 5, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4}})
	var m := _kampf(h, ["wolf", "wolf"], {"nur_einrichten": true})
	_setze(m, h, m.all[2], 1.5)
	var vor := _figuren(m)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
	for g in m.gk.gegner():
		_plan(g, false)
	m.gk.gegner_zug()
	faelle.append({"titel": "Wachsoldat (Schwert, Gegenschlag 3) gegen zwei Wölfe", "vor": vor, "nach": _figuren(m), "spur": _spur_json(m)})
	# 2: Wachschuss
	h = _held({"waffe": "Bogen", "fert": {"Bogen": 10, "Ausweichen": 10}})
	m = _kampf(h, ["wolf", "wolf"], {"nur_einrichten": true})
	for g in m.gk.gegner():
		_setze(m, h, g, 2.5)
	vor = _figuren(m)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WACHSCHUSS})
	for g in m.gk.gegner():
		_plan(g, false)
	m.gk.gegner_zug()
	faelle.append({"titel": "Wachsoldat (Bogen, Wachschuss 3) gegen zwei Wölfe, 2,5 Felder über nah", "vor": vor, "nach": _figuren(m), "spur": _spur_json(m)})
	# 3: Lauern
	h = _held()
	m = _kampf(h, ["kobold"], {"nur_einrichten": true})
	var k = m.all[1]
	k.gl.lauert = 1
	k.gl.kerben_bereit = 1
	vor = _figuren(m)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": k.id, "haltung": Kerbe.GEGENSCHLAG})
	faelle.append({"titel": "Kobold lauert, der Held geht zu ihm", "vor": vor, "nach": _figuren(m), "spur": _spur_json(m)})
	var aus := OS.get_environment("AUS") if OS.get_environment("AUS") != "" else "/tmp/kerbe_2152.json"
	var fa := FileAccess.open(aus, FileAccess.WRITE)
	fa.store_string(JSON.stringify({"feld_m": Kerbe.feld_m(), "nah_m": Arena.w().reichweite_mensch, "schuss_felder": Kerbe.w().schuss_felder, "faelle": faelle}))
	fa.close()
	print("BILD2152 %d Fälle nach %s" % [faelle.size(), aus])
	quit(0)


## Stellt [g] auf [felder] Felder über nah zum Helden [h], in der Richtung seines Punkts (wie tests/kerbe_arena_2152.gd)
func _setze(m: Mars, h, g, felder: float) -> void:
	var d := (Arena.punkt(m, g) - Arena.punkt(m, h)).normalized()
	m.arena_punkte[g.id] = Arena.punkt(m, h) + d * (float(Arena.kapsel_figur(h)["vorn"]) + float(Arena.kapsel_figur(g)["vorn"]) + m.gk.nah_m(h, g) + felder * m.gk.feld_m())


func _v(p: Vector2) -> Array:
	return [snappedf(p.x, 0.001), snappedf(p.y, 0.001)]


func _figuren(m: Mars) -> Array:
	return m.all.map(func(f): return {"id": f.id, "seite": f.side, "name": f.name(m.lang), "p": _v(Arena.punkt(m, f)), "r": Arena.umriss(f), "steht": f.standing()})


func _spur_json(m: Mars) -> Array:
	var out := []
	for e in m.gk.spur:
		var d := {}
		for key in e:
			d[key] = _v(e[key]) if e[key] is Vector2 else e[key]
		out.append(d)
	return out


func ok(regel: String, bed: bool, was: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [regel, was])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [regel, was])


## Trefferchance: 1 immer, 0 nie, -1 wie werte.json
func _treffer(a: int) -> void:
	var k: Dictionary = Brs.lade()["kampf"]
	k.trefferchance_min = K0.trefferchance_min if a < 0 else (100 if a == 1 else 0)
	k.trefferchance_max = K0.trefferchance_max if a < 0 else (100 if a == 1 else 0)


func _react() -> Callable:
	return func(_t, _i) -> String:
		ringe += 1
		return ring_antwort


func _held(o := {}) -> Mars.Fighter:
	var waffe: String = o.get("waffe", "Einhänder")
	var W := Brs.lade()
	var k := {"stufe": int(o.get("stufe", 2)), "werte": o.get("werte", {"kraft": 5, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4}),
		"fert": o.get("fert", {waffe: 10, "Ausweichen": 10}), "herkunft": "Wachsoldat", "ruestung": {"art": o.get("ruestung", "keine")},
		"schild": {}, "faehigkeiten": o.get("zauber", []), "waffe": {"gruppe": waffe, "art": W.waffen[waffe].art}, "leben": int(o.get("leben", 500)),
		"mana": 40, "volk": "Mensch"}
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": "x", "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": W.waffen[waffe].art == "fern", "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = k.stufe
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = k
	return Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, k.leben, null, skills)


## Ein Kampf im Kerbensystem mit dem Helden [h] gegen [ids] (Kennungen; Leben hoch, damit keiner fällt, außer [leben])
func _kampf(h, ids: Array, o := {}) -> Mars:
	var foes := []
	for i in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), mo, 1))
	var m := Mars.new([h], foes, tab, Wuerfel.new(int(o.get("seed", 7))), Wuerfel.new(8), 0, false, String(o.get("opening", "NORMAL")))
	m.kerbe = true
	ringe = 0
	ring_antwort = String(o.get("ring", Mars.NONE))
	if bool(o.get("nur_einrichten", false)):
		m.gk = Kerbe.new(m)
		m.gk.react = _react()
		m.gk._einrichten()
		m.gk.runde = 1
	else:
		m.start(_react())
	for f in foes:
		f.max_hp = int(o.get("leben", 999))
		f.hp = f.max_hp
	return m


func _zug(m: Mars, h) -> void:
	m.gk.zug_beginnen(h)


func _plan(g, gross: bool, art := "schlag") -> void:
	g.gl.plan = {"gross": gross, "art": art, "zeigt_gross": gross, "ziel": "hero"}


func _cues(m: Mars) -> Array:
	return m._take_log().map(func(e): return e.cue if e.cue != null else "")



