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
var start_texte := []


func _initialize() -> void:
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	K0 = (Brs.lade()["kampf"] as Dictionary).duplicate()
	for t in [_zustaende, _krit, _zustand_wirkt, _ausruestung, _gegenwirkungen, _sonder, _eroeffnung, _haltungen, _ring, _erzwungen, _anspringen, _von_hinten, _grak, _gefaehrten, _zweite_waffe]:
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
	return Mars.hero_fighter(String(o.get("id", "hero")), "PARTY", o.get("platz", Vector2i(Mars.FRONT, 0)), sheet, k.leben, null, skills)


## Ein Kampf im Kerbensystem, eingerichtet und in Runde 1, der Held [h] gegen [ids] (mit ihren Sonderregeln; Leben [leben], sonst
## hoch); die Gegner stehen nah, wenn nicht [fern]
func _kampf(h, ids: Array, o := {}) -> Mars:
	var foes := []
	for i in ids.size():
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), (monsters[ids[i]] as Dictionary).duplicate(true), 1))
	var gruppe: Array = h if h is Array else [h]
	h = gruppe[0]
	var m := Mars.new(gruppe, foes, tab, Wuerfel.new(int(o.get("seed", 7))), Wuerfel.new(8), 0, bool(o.get("atemlos", false)), String(o.get("opening", "NORMAL")))
	m.kerbe = true
	m.fed = bool(o.get("satt", false))
	ring_antwort = String(o.get("ring", Mars.NONE))
	start_texte = []
	if bool(o.get("start", false)):
		start_texte = m.start(_react()).map(func(e): return String(e.text))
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
	var log: Array = m._take_log()
	var t := log.map(func(e): return String(e.text))
	ok("1", g.hp == g.max_hp - soll and t.any(func(x): return "verliert Blut" in x), "Blutung schadet dem Gegner zu Zugbeginn (%d, soll %d)" % [g.max_hp - g.hp, soll])
	# was das Bild braucht (kampf_ui.gd _flare_merken, _zustand_malen): die Meldung des Schadens ohne Handelnden mit Ziel und Schaden,
	# und jede Meldung trägt die Zustände
	var kopf := String(Mars.ST_HURTS["BLEED"][0]).format([g.name(m.lang)])
	var auf := log.filter(func(e): return e.get("actor") == null and e.get("target") == g.id and int(e.get("damage", 0)) > 0 and String(e.text).begins_with(kopf))
	ok("1", auf.size() == 1 and int((auf[0].status as Dictionary).get(g.id, {}).get("BLEED", 0)) > 0,
		"Bild: die Meldung der Blutung trägt Ziel, Schaden und den Zustand (%d Meldungen)" % auf.size())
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


# ---------------------------------------------------------------- Ausrüstung, Finte, Beistand (30–33, 38, 82)

func _zauberer() -> Mars.Fighter:
	var h := _held({"zauber": ["Funkenpfeil"], "fert": {"Einhänder": 10, "Evokation": 10, "Ausweichen": 10}})
	h.sp = 40
	return h


## Schaden eines sicheren Schlags [tun] gegen [id], nie kritisch; [vor] richtet Held und Kampf vorher
func _schlag(tun: String, id: String, vor: Callable) -> int:
	var h := _zauberer()
	var m := _kampf(h, [id])
	vor.call(h, m)
	_treffer(1)
	m.gk.held_schlag(h, m.all[1], tun, 0.0, 1.0, true)
	_treffer(-1)
	return m.all[1].max_hp - m.all[1].hp


## Trefferchance in Prozent eines Hiebs
func _chance(vor: Callable) -> int:
	var h := _held()
	var m := _kampf(h, ["goblin"])
	vor.call(h, m)
	m.gk.held_schlag(h, m.all[1], Kerbe.WAFFE)
	return int(m._take_log().filter(func(x): return x.roll != null)[0].roll[3])


func _ausruestung() -> void:
	var nichts := func(_h, _m): pass
	var a := _schlag(Kerbe.WAFFE, "goblin", nichts)
	var guete := _schlag(Kerbe.WAFFE, "goblin", func(h, _m): h.b.waffe_faktor = 2.0)
	ok("30", guete > a, "Güte der Waffe hebt den Schaden (%d → %d)" % [a, guete])
	var z := _schlag("Z_FUNKEN", "goblin", nichts)
	var zz := _schlag("Z_FUNKEN", "goblin", func(h, _m): h.b.zusatz = {"zauber": 100})
	ok("32", zz >= 2 * z, "Zauberschaden der Ausrüstung hebt den Funkenpfeil (%d → %d)" % [z, zz])
	# (31) kritisch der Zusatzeigenschaften
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["goblin"])
	h.b.zusatz = {"krit": 100}
	m.gk.held_schlag(h, m.all[1], Kerbe.WAFFE)
	ok("31", bool(m._take_log().filter(func(x): return x.roll != null)[0].roll[7]), "kritisch der Zusatzeigenschaften zählt")
	ok("38", h.geschlagen, "der Held hat geschlagen (Hinterhalt nur als erster Schlag)")
	_treffer(-1)
	# (33) Finte, Ruhige Hand, Beistand
	var c := _chance(nichts)
	var h2 := _held()
	var m2 := _kampf(h2, ["goblin"])
	h2.naechster = 20.0
	m2.gk.held_schlag(h2, m2.all[1], Kerbe.WAFFE)
	var c2 := int(m2._take_log().filter(func(x): return x.roll != null)[0].roll[3])
	ok("33", c2 == c + 20 and h2.naechster == 0.0, "der Zuschlag auf den nächsten Treffer zählt einmal (%d → %d %%)" % [c, c2])
	var bei := int(Brs.lade()["zauber"]["Beistand"]["treffer"])
	var c3 := _chance(func(x, _m): x.beistand = 2)
	ok("33", bei != 0 and c3 == c + bei, "Beistand hebt die Trefferchance (%d → %d %%)" % [c, c3])
	# (82) Testmenü „Rettung nie“: der Funkenpfeil trifft immer
	Mars.gegner_ohne_rettung = true
	var treffer := 0
	for i in 20:
		var hz := _zauberer()
		var mz := _kampf(hz, ["goblin"], {"seed": 1 + i * 7919})
		treffer += 1 if mz.gk.held_schlag(hz, mz.all[1], "Z_FUNKEN") else 0
	Mars.gegner_ohne_rettung = false
	ok("82", treffer == 20, "Rettung nie: der Funkenpfeil trifft immer (%d von 20)" % treffer)


# ---------------------------------------------------------------- Schwäche und Gegenwirkungen (14, 41, 42)

func _gegenwirkungen() -> void:
	var G: Dictionary = Brs.lade()["gegenwirkung"]
	_treffer(1)
	# (41) Schwäche: Faktor und beim ersten Mal die Zeile
	var h := _zauberer()
	var m := _kampf(h, ["wolf"])
	m.gk.held_schlag(h, m.all[1], "Z_FUNKEN", 0.0, 1.0, true)
	var eins := _texte(m).filter(func(x): return "verwundbar" in x).size()
	m.gk.held_schlag(h, m.all[1], "Z_FUNKEN", 0.0, 1.0, true)
	ok("41", eins == 1 and _texte(m).filter(func(x): return "verwundbar" in x).is_empty(), "Schwäche wird beim ersten Mal genannt, danach nicht mehr")
	# (42) Feuer vertreibt das Rudel, wenn der Leitwolf unter halbem Leben ist: Sieg ohne Lohn
	var h2 := _zauberer()
	var m2 := _kampf(h2, ["wolf"])
	m2.all[1].hp = m2.all[1].max_hp / 2 - 1
	m2.gk.held_schlag(h2, m2.all[1], "Z_FUNKEN", 0.0, 1.0, true)
	ok("42", m2.all[1].fled and m2.outcome == "WON" and m2.kein_lohn, "Feuer vertreibt den halb toten Wolf: %s, ohne Lohn %s" % [m2.outcome, m2.kein_lohn])
	# (42) Feuer macht das Wildschwein rasend, es schlägt härter
	var h3 := _zauberer()
	var m3 := _kampf(h3, ["boar"])
	m3.gk.held_schlag(h3, m3.all[1], "Z_FUNKEN", 0.0, 1.0, true)
	ok("42", m3.all[1].rasend and _texte(m3).any(func(x): return "rasend" in x), "Feuer macht das Wildschwein rasend")
	var d := []
	for rasend in [false, true]:
		var hx := _held()
		var mx := _kampf(hx, ["boar"])
		mx.all[1].rasend = rasend
		var vor := hx.hp
		mx.gk.auf_held(mx.all[1], hx)
		d.append(vor - hx.hp)
	ok("42", d[1] > d[0] and absf(d[1] - d[0] * float(G["rasend_schaden"])) <= 1.0, "rasend schlägt es härter (%d → %d)" % [d[0], d[1]])
	# (42) Feuer hält den Wiedergänger liegen
	var h4 := _zauberer()
	var m4 := _kampf(h4, ["zombie"])
	m4.gk.held_schlag(h4, m4.all[1], "Z_FUNKEN", 0.0, 1.0, true)
	ok("42", m4.all[1].kein_zaeh, "Feuer nimmt dem Wiedergänger die Zähigkeit")
	# (42) Feuer ohne angesagtes Netz verbrennt die Seide der Spinne
	var h5 := _zauberer()
	var m5 := _kampf(h5, ["giant_spider"])
	m5.gk.held_schlag(h5, m5.all[1], "Z_FUNKEN", 0.0, 1.0, true)
	ok("42", m5.all[1].seide_weg and _texte(m5).any(func(x): return "Seide" in x), "Feuer verbrennt die Seide der Spinne")
	# (42) Schnitt teilt den Schleim; der neue steht im Kerbensystem und handelt in der nächsten Runde
	var h6 := _held()
	var m6 := _kampf(h6, ["ochre_jelly"])
	m6.gk.held_schlag(h6, m6.all[1], Kerbe.WAFFE, 0.0, 1.0, true)
	var neu = m6.all[m6.all.size() - 1]
	ok("42", m6.all.size() == 3 and neu.gl.has("plan") and m6.arena_punkte.has(neu.id) and _texte(m6).any(func(x): return "teilt sich" in x),
		"der Schleim teilt sich (%d Kämpfer), der neue steht im Kerbensystem" % m6.all.size())
	_nah(m6, h6, neu)
	m6.gk.planen()
	m6.gk.zug_beginnen(h6)
	m6.gk.held_zug(h6, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	var vor6 := h6.hp
	m6.gk.gegner_zug()
	ok("42", m6.intents.has(neu.id) and h6.hp < vor6, "er sagt an und schlägt mit (Leben %d → %d)" % [vor6, h6.hp])
	# (14) der Blutflügler saugt am Blutenden gieriger
	var b := []
	var zeile := false
	for blutet in [false, true]:
		var hx := _held()
		var mx := _kampf(hx, ["stirge"])
		if blutet:
			hx.status["BLEED"] = 3
		var vor := hx.hp
		mx.gk.auf_held(mx.all[1], hx)
		b.append(vor - hx.hp)
		zeile = _texte(mx).any(func(x): return "wittert" in x)
	ok("14", b[1] > b[0] and absf(b[1] - b[0] * float(G["blut_schaden"])) <= 1.0 and zeile, "der Blutflügler schlägt den Blutenden härter (%d → %d), Zeile" % [b[0], b[1]])


# ---------------------------------------------------------------- Sonderregel beim Treffer eines Gegners (9)

## wie viele von 40 Helden nach einem sicheren Treffer eines Wildschweins mit der Sonderregel [sonder] den Zustand [st] tragen
func _wunden(sonder: String, st: String, volk := "Mensch") -> int:
	var n := 0
	for i in 40:
		var h := _held({"volk": volk})
		var m := _kampf(h, ["boar"], {"seed": 1 + i * 7919})
		m.all[1].monster.special = sonder
		_treffer(1)
		m.gk.auf_held(m.all[1], h)
		_treffer(-1)
		n += 1 if h.status.has(st) else 0
	return n


func _sonder() -> void:
	var ohne := _wunden("NONE", "POISON") + _wunden("NONE", "BLIND") + _wunden("NONE", "BLEED") + _wunden("NONE", "STUN")
	ok("9", ohne == 0, "ohne Sonderregel kein Zustand (%d)" % ohne)
	var gift := _wunden("POISON", "POISON")
	ok("9", gift > 0, "Gift beim Treffer (%d von 40 nach der Abwehrprobe)" % gift)
	var blind := _wunden("EVASIVE", "BLIND")
	ok("9", blind > 0 and blind < 20, "Blendung bei einem Teil der Treffer (%d von 40)" % blind)
	var blut := _wunden("BLOOD_DRAIN", "BLEED")
	ok("9", blut > 3 and blut < 25, "Blutung bei etwa 30 %% der Treffer (%d von 40)" % blut)
	var lahm := _wunden("PARALYZE", "STUN")
	var elf := _wunden("PARALYZE", "STUN", "Elf")
	ok("9", lahm > 0 and elf > 0, "Lähmung beim Treffer (%d von 40), auch Elfen (%d; Chef 28.12.)" % [lahm, elf])


# ---------------------------------------------------------------- Eröffnung (17, 23)

func _eroeffnung() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["wolf"], {"start": true, "opening": "AMBUSHED", "satt": true, "atemlos": true})
	ok("17", h.hp < h.max_hp and m.gk.runde == 1, "Hinterhalt: der Gegner schlägt vor dem ersten Zug des Helden (Leben %d von %d)" % [h.hp, h.max_hp])
	ok("23", start_texte.any(func(x): return "gut gestärkt" in x) and start_texte.any(func(x): return "keuchend" in x),
		"Zeilen zu Beginn: gut gestärkt, außer Atem")
	ok("23", m.hp_start.has("hero") and m.started, "Leben zu Kampfbeginn gemerkt")
	var h2 := _held()
	_kampf(h2, ["wolf"], {"start": true})
	ok("17", h2.hp == h2.max_hp, "ohne Hinterhalt beginnt der Held")


# ---------------------------------------------------------------- Haltungen der Kampfhandlungen (34, 35, 37)

func _haltungen() -> void:
	# (34) am eigenen Zug: Beistand zählt, Auf Abstand, Schildwall und Griff enden
	_treffer(0)
	var h := _held()
	var m := _kampf(h, ["wolf"])
	var g = m.all[1]
	h.beistand = 2
	h.abstand = true
	h.schildwall = true
	g.gegriffen_von = h.id
	m.gk.planen()
	m.gk.zug_beginnen(h)
	m.gk._wartet = [h]
	m.gk.handeln(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	ok("34", h.beistand == 1 and not h.abstand and not h.schildwall and g.gegriffen_von == "", "am eigenen Zug zählt Beistand, Haltungen und Griff enden")
	# (34) der Platztausch vorweg zählt nicht als Zug
	var ht := _held()
	var mt := _kampf(ht, ["wolf"])
	ht.beistand = 2
	mt.gk.zug_beginnen(ht)
	mt.gk.tausch_vorweg(ht, Vector2i(Mars.BACK, 0))
	ok("34", ht.beistand == 2, "der Platztausch vorweg zählt Beistand nicht herunter (%d)" % ht.beistand)
	# (35) Auf Abstand: der Nahkämpfer läuft zuerst in die Spitze
	_treffer(1)
	var h2 := _held()
	var m2 := _kampf(h2, ["wolf"])
	h2.abstand = true
	var r = m2.gk.auf_held(m2.all[1], h2)
	ok("35", m2.all[1].hp < m2.all[1].max_hp and r != null and h2.hp < h2.max_hp, "Auf Abstand: der Wolf läuft in die Spitze (Leben %d von %d), dann beißt er" % [m2.all[1].hp, m2.all[1].max_hp])
	var h3 := _held()
	var m3 := _kampf(h3, ["wolf"], {"leben": 1})
	h3.abstand = true
	var r3 = m3.gk.auf_held(m3.all[1], h3)
	ok("35", not m3.all[1].standing() and r3 == null and h3.hp == h3.max_hp, "fällt er an der Spitze, beißt er nicht")
	# (37) Griff: der Gegriffene kommt nicht vom Fleck
	var weg := []
	for griff in [false, true]:
		var hx := _held()
		var mx := _kampf(hx, ["wolf"], {"fern": true})
		var gx = mx.all[1]
		gx.gegriffen_von = hx.id if griff else ""
		mx.gk.planen()
		gx.gl.plan = {"gross": false, "art": "schlag"}
		var vor: Vector2 = mx.arena_punkte[gx.id]
		mx.gk.gegner_zug()
		weg.append(vor.distance_to(mx.arena_punkte[gx.id]))
	ok("37", weg[0] > 0.1 and weg[1] == 0.0, "der Gegriffene kommt nicht vom Fleck (frei %.1f m, im Griff %.1f m)" % weg)


# ---------------------------------------------------------------- Ring (27, 46)

func _ring() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["goblin"], {"ring": Mars.GOOD})
	m.gk.auf_held(m.all[1], h, 1.0, true)
	var t := _texte(m)
	ok("27", t.any(func(x): return x == Mars.MSG219_ERSTER[0]) and m.gesehen.has(Mars.GESEHEN_RING), "der erste Ring erklärt das Zeichen")
	var gut_zeilen: Array = (m.TX["MSG72_GOOD"] as Array).map(func(x): return String(x[0]).replace("{0}", h.name(0)))
	ok("46", t.any(func(x): return x in gut_zeilen), "guter Ring: Zeile")
	m.gk.ringe = 0
	m.gk.auf_held(m.all[1], h, 1.0, true)
	ok("27", not _texte(m).any(func(x): return x == Mars.MSG219_ERSTER[0]), "beim zweiten Ring nicht mehr")


# ---------------------------------------------------------------- Jungwolf knurrt (70), Testmenü erzwingt (82)

func _erzwungen() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["wolf"])
	m.gk.planen()
	m.all[1].gl.plan = {"gross": false, "art": "schlag"}
	m.all[1].gl.chance = 0.0
	m._take_log()
	m.gk.gegner_zug()
	ok("70", h.hp == h.max_hp and _texte(m).any(func(x): return "knurrt" in x or "bleckt" in x or "Biss" in x), "wer nicht beißt, knurrt (Zeile)")
	# (82) Kroggs Prankenhieb sagt sich wie alt als „paw“ an: daran spielt das Bild die Pranke (figur.gd, aufschlag_2024, stiel_2024)
	var hp := _held()
	var mp := _kampf(hp, ["bugbear"])
	Mars.test_gegnerzug = "paw"
	mp.gk.planen()
	Mars.test_gegnerzug = ""
	var ansage = mp.intents.get(mp.all[1].id)
	ok("82", String(mp.all[1].gl.plan.art) == "prankenhieb" and ansage != null and String(ansage[0].id) == "paw", "erzwungener Prankenhieb: Ansage „paw“")
	# (82) der Held weicht dem nächsten Angriff aus
	var h2 := _held()
	var m2 := _kampf(h2, ["wolf"])
	Mars.test_erzwungen.clear()
	Mars.test_ausweichen = true
	var r = m2.gk.auf_held(m2.all[1], h2)
	ok("82", r == null and h2.hp == h2.max_hp and not Mars.test_ausweichen and Mars.test_erzwungen.has("ausweichen"), "erzwungen: der Held weicht aus")
	ok("82", m2.gk.auf_held(m2.all[1], h2) != null, "danach trifft der Gegner wieder")
	# (82) alle Gegner fliehen
	var h3 := _held()
	var m3 := _kampf(h3, ["wolf", "wolf"])
	m3.gk.planen()
	Mars.test_gegnerzug = "flucht"
	m3.gk.gegner_zug()
	ok("82", m3.outcome == "WON" and m3.kein_lohn and Mars.test_gegnerzug == "" and h3.hp == h3.max_hp, "erzwungen: alle Gegner fliehen (%s)" % m3.outcome)
	Mars.test_gegnerzug = ""
	Mars.test_ausweichen = false
	Mars.test_erzwungen.clear()


# ---------------------------------------------------------------- Anspringen (68, 83; Chef 08.12., 22:50 „4A“)

func _anspringen() -> void:
	_treffer(1)
	var erg := []
	for ring in [Mars.NONE, Mars.PERFECT]:
		var h := _held()
		var m := _kampf(h, ["wolf"], {"ring": ring})
		m.gesehen[Mars.GESEHEN_RING] = true
		Mars.test_erzwungen.clear()
		Mars.test_gegnerzug = "pounce"
		m.gk.planen()
		var ansage: Dictionary = m.intents[m.all[1].id][0]
		m.gk.zug_beginnen(h)
		var voll := int(h.gl.kerben)
		m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": ""})
		m._take_log()
		m.gk.gegner_zug()
		var log := m._take_log()
		if ring == Mars.NONE:
			ok("83", Mars.test_erzwungen.has("pounce") and Mars.test_gegnerzug == "", "erzwungen: der Wolf springt an")
			ok("68", String(ansage.id) == "pounce" and bool(ansage.ring), "die Ansage heißt Anspringen und zeigt den Ring")
			ok("68", bool(h.gl.liegt) and log.any(func(e): return e.cue == "POUNCED"), "der Treffer reißt um (Zeile)")
			m.gk.planen()
			var dran: bool = m.gk.zug_beginnen(h)
			ok("68", dran and int(h.gl.kerben) == voll - 1 and m._take_log().any(func(e): return e.cue == "RISES" and not ("verloren" in String(e.text))),
				"er steht im eigenen Zug auf und handelt, eine Kerbe weniger (%d statt %d)" % [int(h.gl.kerben), voll])
			ok("68", not m.gk.kann_tauschen(h), "nach dem Aufstehen kein Platzwechsel (702 C)")
			var c := []
			for liegt in [false, true]:
				h.gl.liegt = liegt
				_treffer(-1)
				m.gk.held_schlag(h, m.all[1], Kerbe.WAFFE, 0.0, 1.0, true)
				_treffer(1)
				c.append(int(m._take_log().filter(func(x): return x.roll != null)[0].roll[3]))
			ok("68", c[1] == c[0] - int(absf(BrsKampf.nachteil())), "sein nächster Angriff mit Ungunst (%d → %d %%)" % [c[0], c[1]])
			m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": ""})
			m.gk.zug_beginnen(h)
			ok("68", int(h.gl.kerben) == voll and m.gk.kann_tauschen(h), "im Zug danach wieder alle Kerben und Platzwechsel")
		else:
			ok("68", not bool(h.gl.liegt) and not log.any(func(e): return e.cue == "POUNCED"), "der perfekte Ring weicht dem Sprung aus")
	Mars.test_gegnerzug = ""
	Mars.test_erzwungen.clear()


# ---------------------------------------------------------------- Von hinten, Atemlos (18, 19; Chef 08.12., 22:50 „1A“)

func _von_hinten() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["wolf", "wolf"], {"start": true, "opening": "HERO_FIRST"})
	for g in [m.all[1], m.all[2]]:
		_nah(m, h, g)
	var ansagen: bool = m.intents.has(m.all[1].id) and m.intents.has(m.all[2].id)
	var t: Array = m.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": ""}]).map(func(e): return String(e.text))
	ok("18", ansagen and h.hp == h.max_hp and t.filter(func(x): return "überrascht" in x).size() == 2,
		"von hinten: beide Gegner setzen die erste Runde aus (Leben %d von %d), ihre Ansage stand" % [h.hp, h.max_hp])
	ok("18", m.gk.runde == 2 and m.surprised.is_empty(), "danach Runde 2, keiner mehr überrascht")
	m.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": ""}])
	ok("18", h.hp < h.max_hp, "in der zweiten Runde schlagen sie (Leben %d)" % h.hp)
	# (19) atemlos: der erste Zug mit weniger Kerben, danach voll
	var h2 := _held()
	var m2 := _kampf(h2, ["wolf"], {"start": true, "atemlos": true})
	var W: Dictionary = Brs.lade()["kerbe"]
	ok("19", int(h2.gl.kerben) == int(W["held"]) - int(W["atemlos_minus"]) and start_texte.any(func(x): return "keuchend" in x),
		"atemlos: erster Zug mit %d statt %d Kerben, Zeile" % [int(h2.gl.kerben), int(W["held"])])
	m2.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": ""}])
	ok("19", int(h2.gl.kerben) == int(W["held"]), "im zweiten Zug wieder alle Kerben (%d)" % int(h2.gl.kerben))


# ---------------------------------------------------------------- Grak ruft Hilfe und sammelt Kraft (76, 77; Chef 08.12., 22:50 „5 Rat“)

func _grak() -> void:
	_treffer(1)
	var rufe := 0
	var sammelt := 0
	var schlag := 0
	var gezeigt := true
	for i in 60:
		var h := _held()
		var m := _kampf(h, ["hobgoblin_captain"], {"seed": 1 + i * 7919})
		var g = m.all[1]
		g.hp = g.max_hp / 2 - 1
		m.gk.planen()
		var art := String(g.gl.plan.art)
		rufe += 1 if art == "rufen" else 0
		sammelt += 1 if art == "sammeln" else 0
		schlag += 1 if art == "schlag" else 0
		if art == "rufen":
			gezeigt = gezeigt and String(m.intents[g.id][0].id) == "call"
		if art == "sammeln":
			gezeigt = gezeigt and String(m.intents[g.id][0].id) == "gather"
	ok("76", rufe > 5 and sammelt > 5 and schlag > 15 and gezeigt, "unter halbem Leben wählt Grak im Los: %d Hilfe rufen, %d Kraft sammeln, %d Schlag von 60, Ansage zeigt es" % [rufe, sammelt, schlag])
	# (76) Hilfe rufen: einmal, ein Goblin kommt, steht im Kerbensystem, schlägt ab der nächsten Runde
	var h := _held()
	var m := _kampf(h, ["hobgoblin_captain"])
	var g = m.all[1]
	m.gk.planen()
	g.gl.plan = {"gross": false, "art": "rufen"}
	m.gk.zug_beginnen(h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": ""})
	var vor := h.hp
	m.gk.gegner_zug()
	var neu = m.all[m.all.size() - 1]
	ok("76", m.all.size() == 3 and neu.called_in and neu.gl.has("plan") and h.hp == vor and bool(g.gl.gerufen),
		"Hilfe rufen: ein Goblin kommt (%s), Grak schlägt in dem Zug nicht" % neu.name(0))
	var nie := true
	for i in 30:
		m.gk.planen()
		nie = nie and String(g.gl.plan.art) != "rufen"
	ok("76", nie, "er ruft nur einmal")
	m.gk.planen()
	ok("76", m.intents.has(neu.id), "der Gerufene sagt in der nächsten Runde an")
	# (77) Kraft sammeln heilt den Anteil aus werte.json
	var h2 := _held()
	var m2 := _kampf(h2, ["hobgoblin_captain"])
	var g2 = m2.all[1]
	g2.hp = g2.max_hp / 4
	m2.gk.planen()
	g2.gl.plan = {"gross": false, "art": "sammeln"}
	var soll: int = m2._anteil(g2, float(Brs.lade()["zustaende"]["sammeln_anteil"]))
	var vor2: int = g2.hp
	m2._take_log()
	m2.gk.gegner_zug()
	ok("77", g2.hp - vor2 == soll and h2.hp == h2.max_hp and m2._take_log().any(func(e): return e.cue == "GATHER"),
		"Kraft sammeln heilt %d (soll %d), kein Schlag, Zeile" % [g2.hp - vor2, soll])
	# über halbem Leben und nach dem Ruf steht nur der Schlag zur Wahl
	var h3 := _held()
	var m3 := _kampf(h3, ["hobgoblin_captain"])
	m3.all[1].gl.gerufen = true
	var nur := true
	for i in 30:
		m3.gk.planen()
		nur = nur and String(m3.all[1].gl.plan.art) == "schlag"
	ok("77", nur, "über halbem Leben sammelt er nicht")


# ---------------------------------------------------------------- Gefährten als Ziel, Schildwall (61, 36; Chef 08.12., 22:50 „3A“)

func _soeldner() -> Mars.Fighter:
	var s := _held({"id": "merc", "platz": Vector2i(Mars.FRONT, 1)})
	s.auto = true
	return s


func _gefaehrten() -> void:
	_treffer(1)
	# (61) der Wolf (Instinkt) nimmt den Nächsten, auch den Söldner
	for wer in ["merc", "hero"]:
		var h := _held()
		var s := _soeldner()
		var m := _kampf([h, s], ["wolf"], {"fern": true})
		var g = m.all[2]
		_nah(m, s if wer == "merc" else h, g)
		m.arena_ziel.erase(g.id)     # ohne früheres Ziel (sonst hält die Trägheit, Arena._deutlich_besser)
		m.gk.planen()
		var ziel := String(g.gl.plan.ziel)
		g.gl.plan.gross = false
		m.gk.gegner_zug()
		var held_heil: bool = h.hp == h.max_hp
		var soeldner_heil: bool = s.hp == s.max_hp
		ok("61", ziel == wer and String(m.intents.get(g.id, [null, [ziel]])[1][0]) == wer and held_heil == (wer == "merc") and soeldner_heil == (wer == "hero"),
			"der Wolf greift den Nächsten an: %s (Ziel %s, Held heil %s, Söldner heil %s)" % [wer, ziel, held_heil, soeldner_heil])
	# (61) den großen Schlag fängt der Gefährte gut ab (kein Ring für den Spieler)
	var h2 := _held()
	var s2 := _soeldner()
	var m2 := _kampf([h2, s2], ["wolf"], {"ring": Mars.NONE})
	var r = m2.gk.auf_held(m2.all[2], s2, 1.0, true)
	ok("61", r != null and float(r) == float(Kerbe.ANTEIL[Mars.GOOD]), "den großen Schlag nimmt der Söldner gut (Anteil %s)" % str(r))
	# (36) Schildwall: der Nachbar fängt den Schlag, einmal
	var h3 := _held()
	var s3 := _soeldner()
	var m3 := _kampf([h3, s3], ["wolf"])
	s3.schildwall = true
	m3.gk.auf_held(m3.all[2], h3)
	ok("36", h3.hp == h3.max_hp and s3.hp < s3.max_hp and not s3.schildwall, "Schildwall: der Söldner fängt den Schlag auf den Helden")
	m3.gk.auf_held(m3.all[2], h3)
	ok("36", h3.hp < h3.max_hp, "nur einmal: der nächste Schlag trifft den Helden")


# ---------------------------------------------------------------- Zweite Waffe: die gewählte (Chef 25.12., „B“; vorher Chef 08.12., 22:06: aus dem Gepäck)

func _zweite_waffe() -> void:
	var Aufruf = load("res://kampf/aufruf.gd")
	var stueck := func(base: String, ilvl := 1) -> Dictionary:
		return {"uid": 77, "base": base, "rarity": "COMMON", "ilvl": ilvl, "guete": 0, "rolls": [], "unique": null}
	for hk in Brs.lade()["welt"]["start"]:
		var h := BrsHeld.fuer_spiel("Probe", "Mensch", String(hk))
		var b: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
		var soll := "throwing_knife" if hk == "Jägerkind" else ""     # Wurfmesser (Chef 28.12., 15:46): das Jägerkind beginnt mit einem Bündel
		ok("zweite", (String(b.second.id) if b.second != null else "") == soll, "Startgepäck %s: zweite Waffe „%s“" % [hk, soll])
	var w := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	ok("zweite", Aufruf.ersatzwaffe(w) == null, "ohne Wahl keine zweite Waffe (das Spiel sucht nicht mehr im Gepäck)")
	w.zweite = stueck.call("dagger")
	var z = Aufruf.ersatzwaffe(w)
	ok("zweite", z != null and String(z.base) == "dagger", "die gewählte zweite Waffe, auch gleicher Art (%s)" % str(z))
	z = Aufruf.probe_waffe(w, [stueck.call("dagger"), stueck.call("leather"), stueck.call("longbow", 9), stueck.call("shortbow")])
	ok("zweite", z != null and String(z.base) == "shortbow", "Probeblatt: aus dem Probegepäck die erste Fernwaffe, die er führen darf (%s)" % str(z))
	# im Kampf: ohne zweite Waffe kein Wechsel, auch hinten nicht; Gegenstände und zurücktauschen gehen
	var h2 := _held()
	var m := _kampf(h2, ["wolf"])
	m.potions["potion"] = 1
	m.gk.zug_beginnen(h2)
	ok("zweite", not m.gk.kann_wechseln(h2), "ohne zweite Waffe kein Waffenwechsel")
	var getauscht: bool = m.gk.tausch_vorweg(h2, Vector2i(Mars.BACK, 0))
	var v: Dictionary = m.gk.vorschlag(h2)
	# der Vorschlag hinten bleibt der Nahangriff (Reihen sperren im Kerbenweg nichts, Abstand zählt): Inventur „Zweite Waffe“, offen
	ok("zweite", getauscht and h2.place.x == Mars.BACK and not m.gk.kann_wechseln(h2) and m.gk.kann_trinken(h2),
		"hinten ohne Fernwaffe: kein Wechsel, Trank geht (Vorschlag %s)" % v.get("tun", ""))
	m.gk.held_zug(h2, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	m.gk.zug_beginnen(h2)
	ok("zweite", m.gk.kann_tauschen(h2) and m.gk.tausch_vorweg(h2, Vector2i(Mars.FRONT, 0)) and h2.place.x == Mars.FRONT, "im nächsten Zug zurück nach vorn")
	# von hinten schlägt er nur aus der Reichweite (Sokrates 09.12., 00:08 im Namen des Chefs): jeder eigene Nahangriff fällt in „nah“
	for fern in [false, true]:
		var h5 := _held({"platz": Vector2i(Mars.BACK, 0)})
		var s5 := _soeldner()
		var m5 := _kampf([h5, s5], ["wolf"], {"fern": fern})
		var g5 = m5.all[2]
		var hiebe := [0, 0]     # alle, davon außer Reichweite
		m5.listener = func(e): if e.actor == "hero" and e.target == g5.id and e.roll != null and Mars.ist_angriff(e.roll):
			hiebe[0] += 1
			if m5.gk.ab(h5, g5) != Kerbe.NAH: hiebe[1] += 1
		for i in 3:
			if m5.outcome != "ONGOING" or not m5.gk.zug_beginnen(h5): break
			m5.gk.handeln(h5, {"tun": Kerbe.WAFFE, "ziel": g5.id, "haltung": Kerbe.WEHR})
		ok("zweite", hiebe[0] > 0 and hiebe[1] == 0, "Held hinten, Söldner vorn, Wolf %s: %d Hiebe, %d außer Reichweite" % ["fern" if fern else "nah", hiebe[0], hiebe[1]])
