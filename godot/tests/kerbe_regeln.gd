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
const BrsKampf = preload("res://regeln/brs_kampf.gd")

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
	for t in [_zustaende, _krit, _zustand_wirkt]:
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


# ---------------------------------------------------------------- kritischer Treffer (4, 5)

func _krit() -> void:
	_treffer(1)
	# (4) kritisch mit der Klinge: der Gegner blutet
	var h := _held({"typ": "SLASHING"})
	var m := _kampf(h, ["wolf"])
	m.held_immer_krit = true
	m.gk.held_schlag(h, m.all[1], Kerbe.WAFFE)
	ok("4", m.all[1].status.get("BLEED", 0) == 3 and _texte(m).any(func(x): return "blutet" in x), "kritischer Hieb mit der Klinge: Blutung %s" % str(m.all[1].status))
	# (4) ohne kritisch keine Blutung; die Antwort ist nie kritisch
	var h2 := _held({"typ": "SLASHING"})
	var m2 := _kampf(h2, ["wolf"])
	m2.held_immer_krit = true
	m2.gk.held_schlag(h2, m2.all[1], Kerbe.WAFFE, 0.0, 1.0, true)
	ok("4", m2.all[1].status.is_empty(), "die Antwort ist nie kritisch, keine Blutung")
	# (5) kritisch mit Wucht: betäubt etwa die Hälfte der Male, blutet nie
	var n := 0
	var blut := 0
	for i in 40:
		var h3 := _held({"typ": "BLUDGEONING"})
		var m3 := _kampf(h3, ["wolf"], {"seed": 1 + i * 7919})
		m3.held_immer_krit = true
		m3.gk.held_schlag(h3, m3.all[1], Kerbe.WAFFE)
		n += 1 if m3.all[1].status.has("STUN") else 0
		blut += 1 if m3.all[1].status.has("BLEED") else 0
	ok("5", n >= 10 and n <= 30 and blut == 0, "kritischer Hieb mit Wucht betäubt die Hälfte der Male (%d von 40), blutet nie" % n)
	# (5) der Funkenpfeil löst weder noch aus
	var h4 := _held({"zauber": ["Funkenpfeil"], "fert": {"Einhänder": 10, "Evokation": 10}})
	var m4 := _kampf(h4, ["wolf"])
	m4.held_immer_krit = true
	h4.sp = 40
	m4.gk.held_schlag(h4, m4.all[1], "Z_FUNKEN")
	ok("5", m4.all[1].status.is_empty(), "der Funkenpfeil lässt nicht bluten %s" % str(m4.all[1].status))


# ---------------------------------------------------------------- Zustände und Sättigung in Treffer und Schaden (6, 7, 24)

## Trefferchance in Prozent und Schaden eines sicheren Hiebs des Helden
func _hieb(o := {}) -> Array:
	var h := _held()
	var m := _kampf(h, ["wolf"], {"satt": bool(o.get("satt", false))})
	for st in o.get("status", []):
		h.status[st] = 3
	m.gk.held_schlag(h, m.all[1], Kerbe.WAFFE, 0.0, 1.0, true)     # als Antwort: nie kritisch, gleiche Würfel
	var e = m._take_log().filter(func(x): return x.roll != null)[0]
	var vor: int = m.all[1].hp
	_treffer(1)
	m.gk.held_schlag(h, m.all[1], Kerbe.WAFFE, 0.0, 1.0, true)
	_treffer(-1)
	return [int(e.roll[3]), vor - m.all[1].hp]


## dasselbe für den Schlag eines Wolfs auf den Helden
func _biss(status: Array) -> Array:
	var h := _held()
	var m := _kampf(h, ["wolf"])
	for st in status:
		m.all[1].status[st] = 3
	m.gk.auf_held(m.all[1], h)
	var e = m._take_log().filter(func(x): return x.roll != null)[0]
	var vor := h.hp
	_treffer(1)
	m.gk.auf_held(m.all[1], h)
	_treffer(-1)
	return [int(e.roll[3]), vor - h.hp]


func _zustand_wirkt() -> void:
	var Z: Dictionary = Brs.lade()["zustaende"]
	var T: Dictionary = Z["treffer"]
	var S: Dictionary = Z["schaden_faktor"]
	var ung := absf(BrsKampf.nachteil())
	var a := _hieb()
	var schwach := _hieb({"status": ["WEAK"]})
	ok("6", schwach[0] == a[0] + int(T["WEAK"]), "geschwächter Held trifft schlechter (%d → %d %%)" % [a[0], schwach[0]])
	ok("6", absf(schwach[1] - a[1] * float(S["WEAK"])) <= 1.0 and schwach[1] < a[1], "und schlägt schwächer (%d → %d)" % [a[1], schwach[1]])
	var lahm := _hieb({"status": ["SLOW"]})
	ok("6", lahm[0] == a[0] + int(T["SLOW"]) and lahm[1] == a[1], "verlangsamter Held trifft schlechter, Schaden gleich (%d %%)" % lahm[0])
	var blind := _hieb({"status": ["BLIND"]})
	ok("7", blind[0] == a[0] - int(ung), "geblendeter Held schlägt mit Ungunst (%d → %d %%)" % [a[0], blind[0]])
	var voll := _hieb({"status": ["DRUNK"]})
	ok("7", voll[0] == a[0] - int(ung), "betrunkener Held schlägt mit Ungunst (%d %%)" % voll[0])
	var satt := _hieb({"satt": true})
	ok("24", satt[0] == a[0] + int(T["satt"]) and absf(satt[1] - a[1] * float(S["satt"])) <= 1.0 and satt[1] > a[1],
		"satter Held trifft besser und schlägt härter (%d → %d %%, %d → %d)" % [a[0], satt[0], a[1], satt[1]])
	var b := _biss([])
	var gs := _biss(["WEAK"])
	ok("6", gs[0] == b[0] + int(T["WEAK"]) and absf(gs[1] - b[1] * float(S["WEAK"])) <= 1.0 and gs[1] < b[1],
		"geschwächter Gegner trifft schlechter und schlägt schwächer (%d → %d %%, %d → %d)" % [b[0], gs[0], b[1], gs[1]])
	var gb := _biss(["BLIND"])
	ok("7", gb[0] == b[0] - int(ung), "geblendeter Gegner schlägt mit Ungunst (%d → %d %%)" % [b[0], gb[0]])
