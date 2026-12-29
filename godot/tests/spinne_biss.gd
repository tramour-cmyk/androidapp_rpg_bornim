# Riesenspinne bei etwa 2,11 m (Testbuild 334.7; Lösung nach claude/gemini-spinne-fix 697b46b441): Das Netz zieht den Helden nur so weit
# heran, bis er die Spinne erreicht. Ihr Biss reicht kürzer, also blieb sie stehen, warf jede Runde ein Netz ohne Zug und biss nie.
#  1. Der Held erreicht die Spinne, sie ihn nicht: sie sagt kein Netz an, rückt nach und beißt (Wurf auf den Helden aus der Nähe).
#  2. Beide erreichen sich nicht: sie sagt weiter das Netz an.
#  4. Brachte ihr letztes Netz ihn nicht näher (hier: perfekter Ring), geht sie auf freier Bahn heran und beißt statt wieder zu werfen (Chef
#     29.12.: „Weil wenn sie mich nicht näher ranziehen kann, was bringt das Ganze?“).
#  7. Nach dem Fehlwurf ist das Netz nicht für den ganzen Kampf aus: geht der Held weg oder hat sie gebissen, wirft sie aus fern wieder.
#  5. Hindernis: der Held steht am Baum und erreicht sie, sie ihn nicht: sie kommt heran und beißt, kein Netz.
#  8. Reihe (Nacharbeit 29.12.): der Held wartet an einem zufälligen freien Platz, allein, mit Söldner und jedem Netz ausweichend, in Wald und
#     Höhle: nie mehr als HOECHSTENS Netze hintereinander, ohne dass sich jemand bewegt, und nie zwei Runden ohne jede Tat. Vorher auf der
#     Lichtung 4, 5 und 14 von 60: die Ebene kannte rund um den Helden keinen Platz für ihren Biss (kerbe.gd _schaut_an, _sucht_herum).
#  6. Söldner als Ziel: dasselbe wie 1. gegen den Gefährten.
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
const AM_BAUM := [Vector2(-5.855, -2.41), Vector2(-3.805, -2.41)]     # Held und Spinne neben dem Stamm der Lichtung, beide Plätze frei (ergebnisse/spinne_biss/hindernis.gd)
const RUNDEN := 14
const HOECHSTENS := 2                       # so viele Netze ohne Bewegung (Bello 29.12.)
## [Ort, Fall, von, bis]: Fall „allein“, „soeldner“, „ausweichen“ (der Ring hält jedes Netz ab), Keime von bis bis (ausschließlich)
const REIHE := [["wald:lichtung", "allein", 0, 60], ["wald:lichtung", "soeldner", 0, 60], ["wald:lichtung", "ausweichen", 0, 60],
		["wald:felsen", "ausweichen", 36, 37], ["hoehle:eingang", "allein", 0, 40], ["hoehle:gang", "allein", 0, 40],
		["hoehle:halle", "allein", 0, 40], ["hoehle:lager", "allein", 0, 40]]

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


func _baue(keim: int, mit_soeldner := false, ort := "wald:lichtung", ring := _ring) -> Mars:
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
	var gruppe := [held]
	if mit_soeldner:
		gruppe.append(Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.FRONT, 1), blatt.duplicate(true), LEBEN, null, skills))
	var m := Mars.new(gruppe, Aufruf.gegner("SPINNE", monsters, dice), tab, dice, Wuerfel.new(keim + 999), 0, false, "NORMAL")
	m.kerbe = true
	m.kampfort = ort
	m.arena_an = true
	m.start(ring)
	held.max_hp = LEBEN     # erst nach dem Beginn: start() setzt das Leben nach dem Regelwerk
	held.hp = LEBEN
	return m


static func _spinne(m: Mars) -> Mars.Fighter:
	return m.all.filter(func(f: Mars.Fighter) -> bool: return f.monster != null)[0]


static func _warten() -> Array:
	return ["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}]


## Würfe der Spinne auf [ziel] mit dem Biss (nicht das Netz) in den Meldungen eines Zugs
static func _bisse(evs: Array, art: String, ziel := "hero") -> int:
	return 0 if art == "netz" else evs.filter(func(e: Dictionary) -> bool: return e.actor == "spider" and e.target == ziel and e.roll != null).size()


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


func _netz_ohne_zug() -> void:
	var m := _baue(8)
	var sp := _spinne(m)
	m.gk.react = func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT     # der Ring hält das Netz ab
	var arten := PackedStringArray()
	var bisse := 0
	for i in 5:
		arten.append(String(sp.gl.plan.art))
		bisse += _bisse(m.act(_warten(), m.gk.react), arten[i])
	ok("Netz ohne Zug", arten[0] == "netz" and not "netz" in arten.slice(1) and bisse > 0, "Ansagen %s, %d Bisse" % [arten, bisse])


func _netz_wieder() -> void:
	var m := _baue(8)
	var sp := _spinne(m)
	var h: Mars.Fighter = m.by_id("hero")
	var platz := Arena.punkt(m, sp)
	var held := Arena.punkt(m, h)
	m.gk.react = func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT
	m.act(_warten(), m.gk.react)     # Fehlwurf
	ok("nach Fehlwurf", String(sp.gl.plan.art) != "netz", "der Held steht noch: Ansage %s" % sp.gl.plan.art)
	m.arena_punkte["hero"] = held + Vector2(0.0, 1.0)
	m.gk.planen()
	ok("Held wechselt den Platz", m.gk.ab(h, sp) > Kerbe.NAH and String(sp.gl.plan.art) == "netz", "ohne Biss: Ansage %s" % sp.gl.plan.art)
	m.arena_punkte["hero"] = held
	m.gk.planen()
	var bisse := 0
	for i in 5:
		if bisse == 0:
			bisse = _bisse(m.act(_warten(), m.gk.react), String(sp.gl.plan.art))
	m.arena_punkte["hero"] = held     # beide wieder an den Plätzen des Fehlwurfs: nur der Biss gibt das Netz frei
	m.arena_punkte["spider"] = platz
	m.gk.planen()
	var art := String(sp.gl.plan.art)
	var netz: bool = m.act(_warten(), m.gk.react).any(func(e: Dictionary) -> bool: return e.actor == "spider" and e.roll != null)
	ok("nach dem Biss weit weg", bisse > 0 and art == "netz" and netz, "%d Bisse, Ansage %s, geworfen %s" % [bisse, art, netz])


func _hindernis() -> void:
	var m := _baue(8)
	var sp := _spinne(m)
	var h: Mars.Fighter = m.by_id("hero")
	m.arena_punkte["hero"] = AM_BAUM[0]
	m.arena_punkte["spider"] = AM_BAUM[1]
	m.gk.planen()
	ok("Lage am Baum", m.gk.ab(sp, h) > Kerbe.NAH and m.gk.ab(h, sp) == Kerbe.NAH, "der Held erreicht sie, sie ihn nicht")
	var folge := ""
	for i in 6:
		var art := String(sp.gl.plan.art)
		var wurf: bool = m.act(_warten(), _ring).any(func(e: Dictionary) -> bool: return e.actor == "spider" and e.roll != null)
		folge += ("N" if art == "netz" else "B") if wurf else "0"
	ok("am Baum", "B" in folge and not "N" in folge and not "00" in folge, "Runden %s (0 nichts, N Netz, B Biss)" % folge)


func _soeldner() -> void:
	var m := _baue(8, true)
	var sp := _spinne(m)
	var s: Mars.Fighter = m.by_id("merc")
	m.arena_punkte["hero"] = Vector2(-5.5, 3.0)
	m.arena_punkte["merc"] = NAH_HELD
	m.arena_ziel["spider"] = "merc"
	m.gk.planen()
	ok("Lage Söldner", String(sp.gl.plan.ziel) == "merc" and m.gk.ab(sp, s) > Kerbe.NAH and m.gk.ab(s, sp) == Kerbe.NAH, "Ziel %s, er erreicht sie, sie ihn nicht" % sp.gl.plan.ziel)
	var art := String(sp.gl.plan.art)
	var bisse := 0
	var runden := 0
	while runden < 4 and m.outcome == "ONGOING":     # der Autopilot des Söldners greift nicht ein: beide warten
		bisse += _bisse(m.act(_warten(), _ring), String(sp.gl.plan.art) if runden > 0 else art, "merc")
		runden += 1
	ok("Söldner gebissen", art != "netz" and bisse > 0, "Ansage %s, %d Bisse in %d Zügen" % [art, bisse, runden])


## ein zufälliger freier Platz für den Helden, von dem ein Weg hinausführt
func _platz(m: Mars, keim: int) -> Vector2:
	var e: RefCounted = m._ebene()
	var f: Variant = e.finde("hero")
	var kasten := Rect2(e.rand[0], Vector2.ZERO)
	for q: Vector2 in e.rand:
		kasten = kasten.expand(q)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + keim
	for i in 400:
		var q := kasten.position + Vector2(rng.randf() * kasten.size.x, rng.randf() * kasten.size.y)
		if e.stellung_frei(f, q, f.blick) and e._angebunden(f, q):
			return q
	return f.p


func _reihe() -> void:
	for r: Array in REIHE:
		var mit: bool = r[1] == "soeldner"
		var ring := func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT if r[1] == "ausweichen" else Mars.NONE
		var schlecht := PackedStringArray()
		var bisse := 0
		for keim in range(int(r[2]), int(r[3])):
			var m := _baue(1000 + keim, mit, r[0], ring)
			m.arena_punkte["hero"] = _platz(m, keim)
			m.gk.planen()
			var wer: Array = [m.by_id("hero"), _spinne(m)] + ([m.by_id("merc")] if mit else [])
			var folge := ""
			while folge.length() < RUNDEN and m.outcome == "ONGOING":
				var art := String(_spinne(m).gl.plan.get("art", ""))
				var vor := wer.map(func(x: Mars.Fighter) -> Vector2: return Arena.punkt(m, x))
				var evs: Array = m.act(_warten(), ring)
				if mit:
					evs += m.act(_warten(), ring)
				var bewegt := false
				for i in wer.size():
					bewegt = bewegt or Arena.punkt(m, wer[i]).distance_to(vor[i]) > Arena.GLEICH
				var wurf := evs.any(func(e: Dictionary) -> bool: return e.actor == "spider" and e.roll != null)
				folge += "g" if bewegt else ("0" if not wurf else ("N" if art == "netz" else "B"))
				bisse += 1 if wurf and art != "netz" else 0
			if "N".repeat(HOECHSTENS + 1) in folge or "00" in folge:
				schlecht.append("%d:%s" % [keim, folge])
		ok("Reihe %s %s" % [r[0], r[1]], schlecht.is_empty() and bisse > 0, "%d von %d Kämpfen schlecht, %d Bisse %s" % [schlecht.size(), int(r[3]) - int(r[2]), bisse, " ".join(schlecht)])


func _lauf() -> void:
	Kerbe.spinne_biss = OS.get_environment("SPINNE_BISS_GEGENPROBE") != "1"
	_lagen()
	_kaempfe()
	_netz_ohne_zug()
	_netz_wieder()
	_hindernis()
	_soeldner()
	_reihe()
	print("SPINNEBISS %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)
