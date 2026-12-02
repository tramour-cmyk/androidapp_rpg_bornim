extends SceneTree
# 2152 (DESIGN-GLUT.md 3–4, DESIGN-GEGNER.md 1; Chef 30.11., 22:26, Votum A Schritt 3; Zahlen Sokrates 01.12., 03:10, 2152-Ü5): Kerben in der
# Arena. Je Regel 2, 3, 4, 7, 13, 17 ein Kerntest: Weg in Metern (Feld = Lücke vom Stellplatz bis nah, kerbe.gd feld_m), Abstand nur aus
# arena.gd (kein Zähler gl.ab), Antwort im Weg: Gegenschlag, Wachschuss und Lauern lösen an der Grenze der Reichweite bzw. Schussweite
# aus, das Wegstück wird dort geteilt (Sokrates 01.12., 03:45); tötet die Antwort oder lässt sie taumeln, bricht der Angriff ab, auch
# der eines schon nahen Gegners (Regel 8).
# Stellen jeder Antwort und jedes Wegstücks liest der Test aus kerbe.gd spur (dieselbe Spur zeichnet tests/bild_kerbe_2152.gd).
# Run: godot --headless --path godot -s res://tests/kerbe_arena_2152.gd   (Exit 0 = alle gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
const Brs = preload("res://regeln/brs.gd")
const EPS := 0.01     # Rechengenauigkeit in Metern, keine Spielzahl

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
	var kann: Array = (Kerbe as Script).get_script_method_list().map(func(x): return String(x.name))
	var hat: Array = (Kerbe as Script).get_script_property_list().map(func(x): return String(x.name))
	if not ("ab" in kann and "stelle" in kann and "feld_m" in kann and "spur" in hat):
		ok("2152", false, "kerbe.gd kennt die Arena nicht (kein ab(), keine spur): Abstand ist noch der Zähler gl.ab")
	else:
		for t in [_r2, _r3, _r4, _r7, _r13, _r17]:
			_treffer(-1)
			t.call()
	_treffer(-1)
	print("KERBE2152 %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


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



# ---------------------------------------------------------------- Hilfen der Arena

func _p(m: Mars, f) -> Vector2:
	return Arena.punkt(m, f)


func _nah_m(h, g) -> float:
	return maxf(Arena.reichweite_nah(h), Arena.reichweite_nah(g))


func _spur(m: Mars, art: String) -> Array:
	return (m.gk.spur as Array).filter(func(e): return String(e.art) == art)


## Lücke über nah zwischen Held [h] und Gegner [g] an der Stelle der Antwort [e] (0 = Grenze der Reichweite)
func _ueber_nah(e: Dictionary, h, g) -> float:
	return snappedf(e.gegner.distance_to(e.held) - Arena.umriss(h) - Arena.umriss(g) - _nah_m(h, g), 0.01)


## Stellt [g] auf [felder] Felder über nah zum Helden [h], in der Richtung seines Punkts
func _setze(m: Mars, h, g, felder: float) -> void:
	var d := (_p(m, g) - _p(m, h)).normalized()
	m.arena_punkte[g.id] = _p(m, h) + d * (Arena.umriss(h) + Arena.umriss(g) + _nah_m(h, g) + felder * m.gk.feld_m())


# ---------------------------------------------------------------- Regeln in der Arena

## Regel 2: freier Schritt nach Tempo und jedes weitere Feld in Metern der Arena; der Abstand danach kommt aus arena.gd
func _r2() -> void:
	_treffer(0)
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	var F: float = m.gk.feld_m()
	var a := _p(m, h)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.GEGENSCHLAG})
	var weg := a.distance_to(_p(m, h))
	ok("Regel 2", Arena.abstand(m, h, g) == "nah" and weg > 0.5 and weg <= F + EPS and int(h.gl.bereit) == 2 and not (g.gl as Dictionary).has("ab"),
		"freier Schritt (normal 1 Feld = %.2f m): %.2f m gegangen, danach nah in der Arena, Rest 2, kein Zähler gl.ab" % [F, weg])
	m = _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	h = m.all[0]
	g = m.all[1]
	m.gk.stelle(g, Kerbe.WEIT)
	a = _p(m, h)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.GEGENSCHLAG})
	var stuecke := _spur(m, "weg").filter(func(e): return e.wer == h.id)
	weg = a.distance_to(_p(m, h))
	ok("Regel 2", Arena.abstand(m, h, g) == "nah" and stuecke.size() == 2 and absf(weg - 2.0 * F) < EPS and int(h.gl.bereit) == 1,
		"zwei Felder (weit): freier Schritt und eine Kerbe, %d Stücke, %.2f m (Soll %.2f), Rest %d" % [stuecke.size(), weg, 2.0 * F, int(h.gl.bereit)])


## Regel 3: Lösen geht in der Arena aus der Reichweite; ein schneller naher Gegner setzt nach, außer in Wehr
func _r3() -> void:
	_treffer(0)
	var h := _held()
	var m := _kampf(h, ["zombie"], {"nur_einrichten": true})
	var g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	var a := _p(m, h)
	var pg := _p(m, g)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "loesen": true, "haltung": Kerbe.WEHR})
	ok("Regel 3", Arena.abstand(m, h, g) != "nah" and absf(a.distance_to(_p(m, h)) - m.gk.feld_m()) < EPS and _p(m, g) == pg and int(h.gl.bereit) == 2,
		"Lösen: der Held geht ein Feld (%.2f m) aus der Reichweite, der Langsame bleibt stehen, Rest 2" % a.distance_to(_p(m, h)))
	_treffer(1)
	for wehr in [false, true]:
		h = _held()
		m = _kampf(h, ["wolf"], {"nur_einrichten": true})
		g = m.all[1]
		m.gk.stelle(g, Kerbe.NAH)
		var hp := h.hp
		_zug(m, h)
		m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "loesen": true, "haltung": Kerbe.WEHR if wehr else Kerbe.GEGENSCHLAG})
		ok("Regel 3", (h.hp == hp) == wehr and Arena.abstand(m, h, g) != "nah", "Lösen vom schnellen Wolf %s: %s" % ["in Wehr" if wehr else "ohne Wehr", "kein Nachsetzen" if h.hp == hp else "setzt nach"])


## Regel 4: Beginn fern, Späher weit, Überfall nah, alles als Lücke in Metern; der Abstand ist abgeleitet, nicht gesetzt
func _r4() -> void:
	var h := _held()
	var m := _kampf(h, ["goblin", "goblin_archer"], {"nur_einrichten": true})
	var F: float = m.gk.feld_m()
	# Übergang bis 2170 (c): Lücke mit Kreisen wie Kerbe (Sokrates 09:49, 2170-Ü17)
	var l1 := Arena.luecke_alt(m, h, m.all[1]) - _nah_m(h, m.all[1])
	var l2 := Arena.luecke_alt(m, h, m.all[2]) - _nah_m(h, m.all[2])
	ok("Regel 4", absf(l1 - F) < EPS and absf(l2 - 2.0 * F) < EPS and m.gk.ab(m.all[1]) == Kerbe.FERN and m.gk.ab(m.all[2]) == Kerbe.WEIT,
		"Beginn: Goblin %.2f m über nah (1 Feld), Späher %.2f m (2 Felder, die letzte Stufe)" % [l1, l2])
	m = _kampf(_held(), ["bugbear"], {"nur_einrichten": true, "opening": "AMBUSHED"})
	ok("Regel 4", Arena.abstand(m, m.all[0], m.all[1]) == "nah" and m.gk.ab(m.all[1]) == Kerbe.NAH, "überrascht: nah in der Arena")
	m = _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	h = m.all[0]
	var g = m.all[1]
	m.arena_punkte[g.id] = _p(m, h) + Vector2(Arena.umriss(h) + Arena.umriss(g) + 0.2, 0.0)
	ok("Regel 4", m.gk.ab(g) == Kerbe.NAH and not (g.gl as Dictionary).has("ab"), "abgeleitet: Punkt in der Arena versetzt, Abstand nah ohne Zähler")


## Regel 7 (mit 8): Wachschuss vor jedem Feld in Schussweite, je Kerbe einer; Gegenschlag vor dem Stück in die Reichweite; tötet die
## Antwort oder lässt sie taumeln, bricht der Weg ab
func _r7() -> void:
	_treffer(0)
	var h := _held({"waffe": "Bogen", "fert": {"Bogen": 10, "Ausweichen": 10}})
	var m := _kampf(h, ["wolf"], {"nur_einrichten": true})
	var g = m.all[1]
	m.gk.stelle(g, Kerbe.WEIT)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WACHSCHUSS})
	_plan(g, false)
	m.gk.gegner_zug()
	var arten: Array = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == g.id).map(func(e): return String(e.art))
	var ws := _spur(m, "wachschuss")
	var F: float = m.gk.feld_m()
	var stellen: Array = ws.map(func(e): return snappedf(e.gegner.distance_to(e.held) - Arena.umriss(h) - Arena.umriss(g) - _nah_m(h, g), 0.01))
	ok("Regel 7", int(m.gk.zaehler.wachschuss) == 2 and arten.slice(0, 4) == ["wachschuss", "weg", "wachschuss", "weg"] and ws.size() == 2
		and absf(float(stellen[0]) - 2.0 * F) < EPS and absf(float(stellen[1]) - F) < EPS,
		"Wachschuss je Feld in Schussweite: Folge %s, Stellen %s m über nah (Soll %.2f, %.2f)" % [str(arten), str(stellen), 2.0 * F, F])
	# Grenze der Schussweite mitten im Stück: der Wolf beginnt ein halbes Feld jenseits, das erste Stück wird an der Grenze geteilt
	h = _held({"waffe": "Bogen", "fert": {"Bogen": 10, "Ausweichen": 10}})
	m = _kampf(h, ["wolf"], {"nur_einrichten": true})
	g = m.all[1]
	_setze(m, h, g, 2.5)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WACHSCHUSS})
	_plan(g, false)
	m.gk.gegner_zug()
	arten = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == g.id).map(func(e): return String(e.art))
	stellen = _spur(m, "wachschuss").map(func(e): return _ueber_nah(e, h, g) / F)
	var erstes: Dictionary = _spur(m, "weg").filter(func(e): return e.wer == g.id)[0]
	ok("Regel 7", arten == ["weg", "wachschuss", "weg", "wachschuss", "weg", "wachschuss", "weg"] and stellen.size() == 3
		and absf(float(stellen[0]) - 2.0) < EPS and absf(float(stellen[1]) - 1.5) < EPS and absf(float(stellen[2]) - 0.5) < EPS
		and absf(erstes.von.distance_to(erstes.nach) - 0.5 * F) < EPS and Arena.abstand(m, h, g) == "nah",
		"Wachschuss an der Grenze der Schussweite: Folge %s, Stellen %s Felder über nah (Soll 2,0 an der Grenze, 1,5, 0,5), erstes Teilstück %.2f m" % [str(arten), str(stellen.map(func(x): return snappedf(x, 0.01))), erstes.von.distance_to(erstes.nach)])
	h = _held()
	m = _kampf(h, ["wolf"], {"nur_einrichten": true})
	g = m.all[1]
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
	_plan(g, false)
	m.gk.gegner_zug()
	var gs := _spur(m, "gegenschlag")
	var folge: Array = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == g.id).map(func(e): return String(e.art))
	ok("Regel 7", gs.size() == 1 and absf(_ueber_nah(gs[0], h, g)) < EPS and folge == ["weg", "gegenschlag"] and Arena.abstand(m, h, g) == "nah",
		"Gegenschlag an der Grenze der Reichweite: Folge %s, Stelle %.2f m über nah (Soll 0), kein Schlag aus %.2f m" % [str(folge), _ueber_nah(gs[0], h, g) if not gs.is_empty() else -1.0, F])
	# Grenze mitten im Stück: der Wolf beginnt anderthalb Felder über nah, das zweite Stück wird an der Grenze geteilt
	h = _held()
	m = _kampf(h, ["wolf"], {"nur_einrichten": true})
	g = m.all[1]
	_setze(m, h, g, 1.5)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
	_plan(g, false)
	m.gk.gegner_zug()
	gs = _spur(m, "gegenschlag")
	var wege: Array = _spur(m, "weg").filter(func(e): return e.wer == g.id).map(func(e): return snappedf(e.von.distance_to(e.nach) / F, 0.01))
	folge = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == g.id).map(func(e): return String(e.art))
	ok("Regel 7", gs.size() == 1 and absf(_ueber_nah(gs[0], h, g)) < EPS and folge == ["weg", "weg", "gegenschlag"] and wege == [1.0, 0.5],
		"Gegenschlag an der Grenze, Stück geteilt: Folge %s, Wegstücke %s Felder (Soll 1,0 und 0,5)" % [str(folge), str(wege)])
	_treffer(1)
	for taumeln in [false, true]:
		h = _held()
		m = _kampf(h, ["wolf"], {"nur_einrichten": true, "leben": 999})
		g = m.all[1]
		if taumeln:
			_plan(g, true)
			g.gl.verlust_seit_ansage = int(ceil(float(Kerbe.w().taumeln_anteil) * g.max_hp)) - 1
		else:
			_plan(g, false)
			g.hp = 1
		_zug(m, h)
		m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
		var hp := h.hp
		m.gk.gegner_zug()
		gs = _spur(m, "gegenschlag")
		ok("Regel 8", gs.size() == 1 and absf(_ueber_nah(gs[0], h, g)) < EPS and h.hp == hp and m.gk.spur.back().art == "gegenschlag",
			"Gegenschlag an der Grenze %s: der Angriff bricht ab, kein Schlag, kein Wegstück danach" % ["lässt taumeln" if taumeln else "tötet"])
	# Regel 8 auch aus nah (Sokrates 01.12., 03:45): der Wolf steht schon nah, der Gegenschlag vor seinem Schlag tötet oder lässt taumeln
	for taumeln in [false, true]:
		h = _held()
		m = _kampf(h, ["wolf"], {"nur_einrichten": true, "leben": 999})
		g = m.all[1]
		m.gk.stelle(g, Kerbe.NAH)
		if taumeln:
			_plan(g, true)
			g.gl.verlust_seit_ansage = int(ceil(float(Kerbe.w().taumeln_anteil) * g.max_hp)) - 1
		else:
			_plan(g, false)
			g.hp = 1
		_zug(m, h)
		m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
		var hp := h.hp
		var r0 := ringe
		m.gk.gegner_zug()
		ok("Regel 8", _spur(m, "gegenschlag").size() == 1 and h.hp == hp and ringe == r0 and _spur(m, "weg").is_empty(),
			"Gegenschlag aus nah %s: der Wolf schlägt nicht mehr zu (Leben %d → %d, Ringe %d)" % ["lässt taumeln" if taumeln else "tötet", hp, h.hp, ringe - r0])


## Regel 13: wer flieht, dem setzt ein schneller Gegner nach, wenn er in der Arena nah steht, nicht aus der Ferne
func _r13() -> void:
	_treffer(1)
	for nah in [true, false]:
		var h := _held()
		var m := _kampf(h, ["wolf"], {"nur_einrichten": true})
		var g = m.all[1]
		if nah:
			m.arena_punkte[g.id] = _p(m, h) + Vector2(Arena.umriss(h) + Arena.umriss(g) + 0.3, 0.4)
		var hp := h.hp
		m.gk._setzt_nach(h, false)
		ok("Regel 13", (h.hp < hp) == nah, "Flucht: schneller Wolf %s setzt %s nach" % ["nah (Arena)" if nah else "fern (Arena)", "" if h.hp < hp else "nicht"])


## Regel 17: Lauern löst im Weg des Helden aus, vor dem Stück, das ihn in die Reichweite des Lauernden bringt, auch wenn er nicht sein
## Ziel ist
func _r17() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["kobold"], {"nur_einrichten": true})
	var g = m.all[1]
	g.gl.lauert = 1
	g.gl.kerben_bereit = 1
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.GEGENSCHLAG})
	var la := _spur(m, "lauern")
	var folge: Array = (m.gk.spur as Array).map(func(e): return String(e.art))
	ok("Regel 17", la.size() == 1 and absf(_ueber_nah(la[0], h, g)) < EPS and folge == ["weg", "lauern"] and Arena.abstand(m, h, g) == "nah",
		"Lauern an der Grenze der Reichweite: Folge %s, Stelle %.2f m über nah (Soll 0), danach steht der Held nah" % [str(folge), _ueber_nah(la[0], h, g) if not la.is_empty() else -1.0])
	h = _held()
	m = _kampf(h, ["goblin", "kobold"], {"nur_einrichten": true})
	var ziel = m.all[1]
	var k = m.all[2]
	var ph := _p(m, h)
	var pz := _p(m, ziel)
	var ende := pz - (pz - ph).normalized() * (Arena.umriss(h) + Arena.umriss(ziel) + _nah_m(h, ziel))
	m.arena_punkte[k.id] = ende + Vector2(0.0, -(Arena.umriss(h) + Arena.umriss(k) + 0.4))
	k.gl.lauert = 1
	k.gl.kerben_bereit = 1
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": ziel.id, "haltung": Kerbe.GEGENSCHLAG})
	la = _spur(m, "lauern")
	folge = (m.gk.spur as Array).map(func(e): return String(e.art))
	ok("Regel 17", la.size() == 1 and la[0].wer == k.id and absf(_ueber_nah(la[0], h, k)) < EPS and folge == ["weg", "lauern", "weg"]
		and Arena.abstand(m, h, ziel) == "nah",
		"Lauern am Weg: der Held geht zum Goblin, das Stück wird an der Grenze des Kobolds geteilt (Folge %s, Stelle %.2f m über nah), dann weiter bis nah" % [str(folge), _ueber_nah(la[0], h, k) if not la.is_empty() else -1.0])
