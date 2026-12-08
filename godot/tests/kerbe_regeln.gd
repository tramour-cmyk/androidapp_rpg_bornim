extends SceneTree
# Regeln des alten Kampfs im Kerbenweg (docs/entwurf/kerben-regeln.md; Chef 08.12., 21:1x: „Umsetzung von Regeln ins neue
# Kerbensystem … einmal quertesten“): je Regel der Inventur (Nummer in Klammern) ein Kerntest mit Kerben an. Treffer, wo nötig,
# sicher oder nie (Trefferchance kurz auf 100 bzw. 0 %). Erwartete Zahlen aus werte.json, keine hier.
# Run: godot --headless --path godot -s res://tests/kerbe_regeln.gd   (Exit 0 = alle gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const Arena = preload("res://regeln/arena.gd")

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0
var ring_antwort := Mars.NONE
var K0 := {}


func _initialize() -> void:
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	K0 = (Brs.lade()["kampf"] as Dictionary).duplicate()
	for t in [_zustaende]:
		_treffer(-1)
		t.call()
	_treffer(-1)
	print("KERBEREGELN %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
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
	return func(_t, _i) -> String: return ring_antwort


## Held nach BRS; [o]: waffe (Gruppe), typ (SLASHING, BLUDGEONING …), stufe, leben, fert, zauber, volk, waffe_faktor, zusatz
func _held(o := {}) -> Mars.Fighter:
	var waffe: String = o.get("waffe", "Einhänder")
	var W := Brs.lade()
	var k := {"stufe": int(o.get("stufe", 2)), "werte": o.get("werte", {"kraft": 5, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4}),
		"fert": o.get("fert", {waffe: 10, "Ausweichen": 10}), "herkunft": "Wachsoldat", "ruestung": {"art": o.get("ruestung", "keine")},
		"schild": {}, "faehigkeiten": o.get("zauber", []), "waffe": {"gruppe": waffe, "art": W.waffen[waffe].art}, "leben": int(o.get("leben", 500)),
		"mana": 40, "volk": String(o.get("volk", "Mensch"))}
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": "x", "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": W.waffen[waffe].art == "fern", "reach": false, "two": false,
		"type": String(o.get("typ", "SLASHING"))}
	sheet.second = null
	sheet.level = k.stufe
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = k
	return Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, k.leben, null, skills)


## Ein Kampf im Kerbensystem, eingerichtet und in Runde 1, der Held [h] gegen [ids] (mit ihren Sonderregeln; Leben [leben], sonst
## hoch); die Gegner stehen nah, wenn nicht [fern]
func _kampf(h, ids: Array, o := {}) -> Mars:
	var foes := []
	for i in ids.size():
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), (monsters[ids[i]] as Dictionary).duplicate(true), 1))
	var m := Mars.new([h], foes, tab, Wuerfel.new(int(o.get("seed", 7))), Wuerfel.new(8), 0, bool(o.get("atemlos", false)), String(o.get("opening", "NORMAL")))
	m.kerbe = true
	m.fed = bool(o.get("satt", false))
	ring_antwort = String(o.get("ring", Mars.NONE))
	if bool(o.get("start", false)):
		m.start(_react())
	else:
		m.gk = Kerbe.new(m)
		m.gk.react = _react()
		m.gk._einrichten()
		m.gk.runde = 1
	for f in foes:
		f.max_hp = int(o.get("leben", 999))
		f.hp = f.max_hp
		if not bool(o.get("fern", false)) and not bool(o.get("start", false)):
			_nah(m, h, f)
	m._take_log()
	return m


## stellt [g] in der Ebene so, dass er [h] gerade erreicht
func _nah(m: Mars, h, g, felder := 0.0) -> void:
	var ph := Arena.punkt(m, h)
	var d := (Arena.punkt(m, g) - ph).normalized()
	var E = m._ebene()
	var lo := 0.0
	var hi := 20.0
	for i in 30:
		var mi := 0.5 * (lo + hi)
		if E.nah(g, h, ph + d * mi, ph):
			lo = mi
		else:
			hi = mi
	m.arena_punkte[g.id] = ph + d * (lo - 0.05 + felder * float(Arena.w()["schritt_m"]) * int(Arena.w()["kerbe_weg_schritte"]))


func _texte(m: Mars) -> Array:
	return m._take_log().map(func(e): return String(e.text))


# ---------------------------------------------------------------- Zustände (1, 2, 3)

func _zustaende() -> void:
	var Z: Dictionary = Brs.lade()["zustaende"]["schaden_anteil"]
	# (1, 2) Gegner blutet: Schaden zu Beginn seines Zugs, dann zählt die Blutung herunter
	_treffer(0)
	var h := _held()
	var m := _kampf(h, ["wolf"])
	var g = m.all[1]
	g.status["BLEED"] = 3
	m.gk.zug_beginnen(h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	m._take_log()
	m.gk.gegner_zug()
	var soll: int = m._anteil(g, float(Z["BLEED"]))
	var t := _texte(m)
	ok("1", g.hp == g.max_hp - soll and t.any(func(x): return "verliert Blut" in x), "Blutung schadet dem Gegner zu Zugbeginn (%d, soll %d)" % [g.max_hp - g.hp, soll])
	ok("2", g.status == {"BLEED": 2}, "Blutung zählt herunter %s" % str(g.status))
	# (1, 2) Held vergiftet: Schaden zu Beginn seines Zugs, er handelt danach
	var h2 := _held()
	var m2 := _kampf(h2, ["wolf"])
	h2.status["POISON"] = 2
	var vor := h2.hp
	var dran: bool = m2.gk.zug_beginnen(h2)
	ok("1", dran and vor - h2.hp == m2._anteil(h2, float(Z["POISON"])) and h2.status == {"POISON": 1},
		"Gift schadet dem Helden zu Zugbeginn, er bleibt am Zug (%d, %s)" % [vor - h2.hp, str(h2.status)])
	# (2) der Zustand endet mit Zeile
	m2._take_log()
	m2.gk.zug_beginnen(h2)
	ok("2", h2.status.is_empty() and _texte(m2).any(func(x): return "nicht mehr vergiftet" in x), "Gift endet nach dem letzten Zug mit Zeile")
	# (3) betäubter Held: Zug fällt aus, danach Schutz
	var h3 := _held()
	var m3 := _kampf(h3, ["wolf"])
	h3.status["STUN"] = 1
	var dran3: bool = m3.gk.zug_beginnen(h3)
	ok("3", not dran3 and _texte(m3).any(func(x): return "kann nicht handeln" in x) and h3.status.is_empty(), "betäubter Held setzt aus, Zeile")
	ok("3", m3.gk.zug_beginnen(h3), "danach ist er wieder dran")
	# (3) betäubter Gegner schlägt nicht
	_treffer(1)
	var h4 := _held()
	var m4 := _kampf(h4, ["wolf"])
	var g4 = m4.all[1]
	g4.status["STUN"] = 1
	m4.gk.planen()
	m4.gk.zug_beginnen(h4)
	m4.gk.held_zug(h4, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	var hp4 := h4.hp
	m4.gk.gegner_zug()
	ok("3", h4.hp == hp4 and g4.status.is_empty(), "betäubter Gegner setzt aus (Leben %d → %d)" % [hp4, h4.hp])
	m4.gk.planen()
	m4.gk.gegner_zug()
	ok("3", h4.hp < hp4, "im nächsten Zug schlägt er wieder")
	# (1) wer am Zustand stirbt, fällt: Sieg
	var h5 := _held()
	var m5 := _kampf(h5, ["wolf"], {"leben": 1})
	m5.all[1].status["BURN"] = 2
	m5.gk.zug_beginnen(h5)
	m5.gk.held_zug(h5, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	m5.gk.gegner_zug()
	ok("1", m5.outcome == "WON", "verbrannt: Sieg (%s)" % m5.outcome)
