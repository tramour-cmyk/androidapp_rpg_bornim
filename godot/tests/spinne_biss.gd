# Riesenspinne bei etwa 2,11 m (Testbuild 334.7; Lösung nach claude/gemini-spinne-fix 697b46b441): Das Netz zieht den Helden nur so weit
# heran, bis er die Spinne erreicht. Ihr Biss reicht kürzer, also blieb sie stehen, warf jede Runde ein Netz ohne Zug und biss nie.
#  1. Der Held erreicht die Spinne, sie ihn nicht: sie sagt kein Netz an, rückt nach und beißt (Wurf auf den Helden aus der Nähe).
#  2. Beide erreichen sich nicht: sie sagt weiter das Netz an.
#  3. Ganzer Kampf, der Held wartet in Wehr: keine Ansage „Netz“, solange er sie erreicht, und sie beißt in jedem Lauf.
# Gegenprobe: SPINNE_BISS_GEGENPROBE=1 stellt die Bedingung ab (kerbe.gd spinne_biss), der Test muss rot sein.
# Aufruf: godot --headless --path godot -s res://tests/spinne_biss.gd   (Exit 0 = alles gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")
const LEBEN := 500                          # der Held überlebt jede Lage
const NAH_HELD := Vector2(0.994, 0.117)     # gemessener Haltepunkt des Netzes (ergebnisse/spinne_netz/bericht.md), Abstand 2,11 m
const RUNDEN := 14

var gut := 0
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
	else:
		fehler += 1
	print("%s %s: %s" % ["gut" if bed else "FALSCH", was, wie])


static func _ring(_t: Variant, _i: Variant) -> String:
	return Mars.NONE


func _baue(keim: int) -> Mars:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for s in tab.skills:
		skills[s.id] = s
	var monsters := {}
	for mo in tab.monsters:
		monsters[mo.id] = mo
	var dice := Wuerfel.new(keim)
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	var blatt: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, LEBEN, blatt.second, skills)
	Mars.test_kerbe = true
	var m := Mars.new([held], Aufruf.gegner("SPINNE", monsters, dice), tab, dice, Wuerfel.new(keim + 999), 0, false, "NORMAL")
	m.kerbe = true
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.start(_ring)
	held.max_hp = LEBEN     # erst nach dem Beginn: start() setzt das Leben nach dem Regelwerk
	held.hp = LEBEN
	return m


static func _spinne(m: Mars) -> Mars.Fighter:
	return m.all.filter(func(f: Mars.Fighter) -> bool: return f.monster != null)[0]


static func _warten() -> Array:
	return ["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}]


## Würfe der Spinne auf den Helden mit dem Biss (nicht das Netz) in den Meldungen eines Zugs
static func _bisse(evs: Array, art: String) -> int:
	return 0 if art == "netz" else evs.filter(func(e: Dictionary) -> bool: return e.actor == "spider" and e.target == "hero" and e.roll != null).size()


func _lagen() -> void:
	var m := _baue(8)
	var sp := _spinne(m)
	var h: Mars.Fighter = m.by_id("hero")
	m.gk.planen()
	ok("fern", m.gk.ab(sp, h) > Kerbe.NAH and m.gk.ab(h, sp) > Kerbe.NAH and String(sp.gl.plan.art) == "netz", "Abstand %.2f, Ansage %s" % [Arena.punkt(m, h).distance_to(Arena.punkt(m, sp)), sp.gl.plan.art])
	m.arena_punkte["hero"] = NAH_HELD
	m.gk.planen()
	ok("Lage", m.gk.ab(sp, h) > Kerbe.NAH and m.gk.ab(h, sp) == Kerbe.NAH, "Abstand %.2f: der Held erreicht sie, sie ihn nicht" % NAH_HELD.distance_to(Arena.punkt(m, sp)))
	var art := String(sp.gl.plan.art)
	ok("kein Netz", art != "netz", "Ansage %s" % art)
	var evs: Array = m.act(_warten(), _ring)
	ok("rückt nach", m.gk.ab(sp, h) == Kerbe.NAH, "Abstand danach %.2f" % Arena.punkt(m, h).distance_to(Arena.punkt(m, sp)))
	ok("beißt", _bisse(evs, art) > 0, "%d Würfe" % _bisse(evs, art))


func _kaempfe() -> void:
	for keim: int in [2, 8, 22, 40, 61]:
		var m := _baue(keim)
		var sp := _spinne(m)
		var h: Mars.Fighter = m.by_id("hero")
		var netz_nah := 0
		var bisse := 0
		var runden := 0
		while m.outcome == "ONGOING" and runden < RUNDEN:
			runden += 1
			var art := String(sp.gl.plan.get("art", ""))
			if art == "netz" and m.gk.ab(h, sp) == Kerbe.NAH:
				netz_nah += 1
			bisse += _bisse(m.act(_warten(), _ring), art)
		ok("Kampf %d" % keim, netz_nah == 0 and bisse > 0, "%d Runden, %d Bisse, %d Netze trotz Nähe" % [runden, bisse, netz_nah])


func _lauf() -> void:
	Kerbe.spinne_biss = OS.get_environment("SPINNE_BISS_GEGENPROBE") != "1"
	_lagen()
	_kaempfe()
	print("SPINNEBISS %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)
