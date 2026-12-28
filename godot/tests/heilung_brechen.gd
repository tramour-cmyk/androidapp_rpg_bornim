# Regel 19 für die Heilung (Probe zum Chefentscheid, Auftrag Bello 28.12., 15:13): verliert Grak nach „Kraft sammeln“ oder der
# Schamane nach dem Wundsegen taumeln_anteil seines Lebens, bleibt die Heilung aus und der Bericht sagt „Kraft sammeln vereitelt“;
# darunter heilt er; Hilfe rufen und der kleine Schlag brechen nie; der große Schlag bricht wie bisher.
# Aufruf: godot --headless --path godot -s res://tests/heilung_brechen.gd
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const X = preload("res://regeln/mars_texte.gd")
const LEBEN := 500

var fehler := 0
var tab: Dictionary = {}


func _initialize() -> void:
	_lauf.call_deferred()


func _ok(b: bool, was: String) -> void:
	if not b:
		fehler += 1
	print(("gut    " if b else "FEHLER ") + was)


func _kampf(gruppe: String) -> Mars:
	var skills := {}
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	var monsters := {}
	for mo: Dictionary in tab.monsters:
		monsters[mo.id] = mo
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	var hb: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
	var hf: Mars.Fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hb, LEBEN, hb.second, skills)
	hf.max_hp = LEBEN
	hf.hp = LEBEN
	Mars.test_kerbe = true
	var m := Mars.new([hf], Aufruf.gegner(gruppe, monsters, Wuerfel.new(3)), tab, Wuerfel.new(4), Wuerfel.new(5), 0, false, "NORMAL")
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.start(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	for g: Mars.Fighter in m.gk.gegner():
		g.max_hp = 100
		g.hp = 40
		g.gl.plan = {"gross": false, "art": "schlag", "zeigt_gross": false, "ziel": "hero"}
	return m


## [art] ansagen, [schaden] nehmen, Gegnerzug: [Leben des Geheilten vor und nach dem Zug, Art des Plans, Zeilen]
func _zug(gruppe: String, art: String, schaden: int, gross := false) -> Dictionary:
	var m := _kampf(gruppe)
	var g: Mars.Fighter = m.gk.gegner()[0]
	g.gl.plan = {"gross": gross, "art": art, "zeigt_gross": gross, "ziel": "hero"}
	g.gl.verlust_seit_ansage = 0
	m._log.clear()
	m._hurt(g, schaden, "hero", "x")
	var bruch: Array = m._log.map(func(e: Dictionary) -> String: return String(e.text))
	var plan := String(g.gl.plan.art)
	m._log.clear()
	m.gk.gegner_zug()
	return {"plan": plan, "bruch": bruch, "heilt": m._log.any(func(e: Dictionary) -> bool: return str(e.cue) in ["GATHER", "HEAL"]),
		"name": g.name(0), "zahl": m.all.size()}


func _sagt(r: Dictionary, was: String) -> bool:
	return X.MSG72_BROKEN.any(func(v: Array) -> bool: return String(v[0]).format([r.name, was]) in r.bruch)


func _lauf() -> void:
	tab = Tabellen.lade()
	var grenze := roundi(100.0 * float(Brs.lade()["kerbe"]["taumeln_anteil"])) if (Brs.lade()["kerbe"] as Dictionary).has("taumeln_anteil") else 20
	for f: Array in [["GRAK", "sammeln", "Grak, Kraft sammeln"], ["SHAMANS", "heilen", "Schamane, Wundsegen"]]:
		var heil := _zug(f[0], f[1], grenze - 1)
		_ok(heil.plan == f[1] and heil.heilt and not _sagt(heil, "Kraft sammeln"), "%s: %d von 100 Leben genügen nicht, er heilt" % [f[2], grenze - 1])
		var bricht := _zug(f[0], f[1], grenze)
		_ok(bricht.plan == "gebrochen" and not bricht.heilt, "%s: %d von 100 brechen, die Heilung bleibt aus" % [f[2], grenze])
		_ok(_sagt(bricht, "Kraft sammeln"), "%s: Zeile „Kraft sammeln vereitelt“" % f[2])
	var ruf := _zug("GRAK", "rufen", grenze)
	_ok(ruf.plan == "rufen" and ruf.zahl == 3, "Hilfe rufen bricht nicht")
	_ok(_zug("GRAK", "schlag", grenze).plan == "schlag", "kleiner Schlag bricht nicht")
	var gross := _zug("GRAK", "schlag", grenze, true)
	_ok(gross.plan == "gebrochen" and _sagt(gross, "Schwerer Hieb"), "großer Schlag bricht wie bisher, Zeile „Schwerer Hieb vereitelt“")
	print("HEILUNGBRECHEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
