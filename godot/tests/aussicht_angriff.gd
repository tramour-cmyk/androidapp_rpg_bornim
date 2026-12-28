extends SceneTree
# Bello 28.12., 14:47/14:48 (Handbuch „Vor jedem Angriff …“): die Vorschau zeigt die Aussicht bei jedem Angriff, auch bei den übrigen
# Zaubern und Kampfhandlungen, aus derselben Rechnung wie der Wurf. Je Angriffsart und Lage: Vorschau über das Kerbbild (wie der Knopf),
# dann derselbe Zug (handeln: _haltungen_enden, held_zug); die Prozente der Vorschau müssen je Ziel und Wurf die des echten Wurfs sein
# (Meldung roll[3]). Lagen: offen, Ungunst (geblendet, Ziel in Wehr, Ziel verborgen, Ziel hinten, selbst hinten), Zuschläge (Finte,
# Beistand, Beistand in seiner letzten Runde), Geschwächt, schwere Rüstung, volle und halbe Deckung, erst gegangen. Dazu: Reihen je Ziel, mehrere Würfe,
# Fledermaus (Häufigkeit), Wurfmittel, kein Prozent ohne Angriff, und die Vorschau ändert nichts und würfelt nicht.
# Aufruf: im Ordner godot, --headless -s res://tests/aussicht_angriff.gd   (Exit 0 = alles gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const Kerbbild = preload("res://kampf/kerbbild.gd")
const ORT := "wald:lichtung"
const NAH := {"hero": Vector2(-6.078751, -1.982008), "g0": Vector2(-3.95, -0.10)}     # deckung_form.gd LAGE
const VERDECKT := {"hero": Vector2(-6.2, -1.38), "g0": Vector2(-2.0, -1.38)}     # deckung_form.gd DAHINTER: Stamm dazwischen
const FERN := {"hero": Vector2(-3.0, 0.0), "g0": Vector2(1.5, 0.5)}     # freie Linie
const WAFFEN := {"H_HINTERHALT": "Dolche", "H_WUCHT": "Zweihänder", "H_ABSTAND": "Stangenwaffen", "H_SCHAEDEL": "Stumpfe Waffen",
	"H_GRIFF": "Faustkampf", "H_DURCH": "Armbrust", "H_ZWEI": "Wurfwaffen"}
const ZAUBER := ["Z_FUNKEN", "Z_ARKAN", "Z_GLEISS", "Z_STRAHLEN", "Z_FAECHER", "Z_GLUT"]
const LAGEN := ["offen", "geblendet", "wehr", "verborgen", "ziel hinten", "selbst hinten", "finte", "beistand", "beistand endet", "schwach", "schwere ruestung", "verdeckt", "teildeckung", "gegangen"]

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0


class Ort:
	extends RefCounted
	var mars: Variant


class Feld:
	extends RefCounted
	var kampfort := Ort.new()
	var dp := 1.0
	var lang := 0
	func refresh() -> void:
		pass


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
	else:
		fehler += 1
	print("%s %s: %s" % ["gut" if bed else "FALSCH", was, wie])


func _initialize() -> void:
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	for mo: Dictionary in tab.monsters:
		monsters[mo.id] = mo
	for tun: String in [Kerbe.WAFFE] + ZAUBER + WAFFEN.keys():
		_art(tun)
	_reihe()
	_fledermaus()
	_ohne()
	print("AUSSICHT %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


func _kampf(gruppe: String, ids: Array, saat: int, ruestung := "keine") -> Mars:
	var W: Dictionary = Brs.lade()
	var fern: bool = W.waffen[gruppe].art == "fern"
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": "longsword", "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": fern, "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = 2
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = {"stufe": 2, "werte": {"kraft": 5, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 5, "wille": 4, "wahrnehmung": 4},
		"fert": {gruppe: 30, "Ausweichen": 10, "Evokation": 30, "Heilmagie": 20}, "herkunft": "Wachsoldat", "ruestung": {"art": ruestung},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": gruppe, "art": W.waffen[gruppe].art}, "leben": 500, "mana": 90, "volk": "Mensch"}
	var h := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, null, skills)
	var foes := []
	for i: int in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Mars.SPOTS[i], mo, 9999))
	var m := Mars.new([h], foes, tab, Wuerfel.new(saat), Wuerfel.new(8), 0, false, "NORMAL")
	m.kampfort = ORT
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = func(_t: Variant, _i: Variant) -> String: return Mars.NONE
	m.gk._einrichten()
	m.gk.runde = 1
	for g: Mars.Fighter in foes:
		g.max_hp = 9999
		g.hp = 9999
	h.sp = 90
	for s: String in Mars.HANDLUNG.keys() + Mars.ZAUBER.keys():
		h.uses[s] = 9
	return m


## [hin_zu]: der Plan der Lage „gegangen“ geht erst dorthin
var hin_zu := Vector2.INF
func _plan(_m: Mars, tun: String, ziel: String) -> Dictionary:
	var p := {"tun": tun, "ziel": ziel, "haltung": Kerbe.WEHR}
	if hin_zu != Vector2.INF:
		p["hin"] = hin_zu
	return p


func _fern(tun: String) -> bool:
	return Mars.ZAUBER.has(tun) or tun in ["H_DURCH", "H_ZWEI"]


## der Stamm der Lage „verdeckt“, so niedrig, dass er g0 nur halb deckt
func _halb_gedeckt(m: Mars) -> bool:
	var e: Variant = m._ebene()
	e._sync()
	var g: Variant = e.finde("g0")
	var hoch: float = g.hoehe_ziel if g.hoehe_ziel > 0.0 else g.hoehe
	e.hindernisse = e.hindernisse.map(func(x: Dictionary) -> Dictionary: return x.merged({"hoehe": minf(float(x.get("hoehe", 0.0)), hoch * 0.5)}, true))
	var d: Dictionary = e.treffer_lage(m.by_id("hero"), m.by_id("g0"))[1]
	return not d.is_empty() and not bool(d["voll"]) and float(d["punkte"]) > 0.0


## die Rechnung, die am Ziel steht (vorschau.gd)
func _vorschau(m: Mars, tun: String, ziel: String) -> Dictionary:
	var ui := Feld.new()
	ui.kampfort.mars = m
	var kb := Kerbbild.new(ui)
	kb.vs.handlung(m.by_id("hero"), ["KERBE", _plan(m, tun, ziel)], "x")
	return kb.vs.r


## derselbe Zug: je Ziel die Prozente der echten Würfe in ihrer Folge
func _wuerfe(m: Mars, tun: String, ziel: String) -> Dictionary:
	var aus := {}
	m.listener = func(e: Variant) -> void:
		if e.actor == "hero" and e.target != null and Mars.ist_angriff(e.roll) and not e.answer:
			if not aus.has(String(e.target)):
				aus[String(e.target)] = []
			(aus[String(e.target)] as Array).append(int(e.roll[3]))
	var h: Mars.Fighter = m.by_id("hero")
	m._haltungen_enden(h)
	m.gk.held_zug(h, _plan(m, tun, ziel))
	m.listener = Callable()
	return aus


## Punkte, Blicke, Leben, Mana und Zuschläge: die Vorschau darf nichts davon ändern
func _stand(m: Mars) -> String:
	var h: Mars.Fighter = m.by_id("hero")
	var e: Variant = m._ebene()
	e._sync()
	return str([e.figuren.map(func(x: Variant) -> Array: return [x.id, x.p, x.blick]), e.blicke, e.blick_sync, e._letztes_ziel, m.all.map(func(x: Variant) -> Array: return [x.id, x.hp, x.sp, x.place]),
		h.naechster, h.beistand, h.geschlagen, h.gl, h.uses])


func _gezeigt(r: Dictionary) -> Dictionary:
	var aus := {}
	for a: Dictionary in r.get("aussicht", []):
		aus[String(a["id"])] = a["chancen"]
	return aus


func _lage(m: Mars, lage: String, fern := false) -> void:
	var h: Mars.Fighter = m.by_id("hero")
	var g: Mars.Fighter = m.by_id("g0")
	var orte: Dictionary = VERDECKT if lage in ["verdeckt", "teildeckung"] else (FERN if fern else NAH)
	for id: String in orte:
		m.arena_punkte[id] = orte[id]
	m.arena_punkte["g1"] = Vector2(-3.0, 3.0)
	match lage:
		"geblendet":
			h.status["BLIND"] = 3
		"wehr":
			g.waited = true
		"verborgen":
			g.hidden = true
		"ziel hinten":
			g.place = Vector2i(Mars.BACK, 0)
		"selbst hinten":
			h.place = Vector2i(Mars.BACK, 0)
		"finte":
			h.naechster = 20.0
		"beistand":
			h.beistand = 3
		"beistand endet":
			h.beistand = 1
		"schwach":
			h.status["WEAK"] = 3
		"teildeckung":
			if fern and not _halb_gedeckt(m):
				ok("halbe Deckung", false, "der niedrige Stamm deckt nicht halb")
	m._ebene().zuwenden_jetzt()     # wie nach jedem Gegnerzug: die Gegner stehen zum Helden gedreht
	m.gk.zug_beginnen(h)
	h.gl.kerben = 3


func _art(tun: String) -> void:
	var gleich := 0
	var werte := {}
	for lage: String in LAGEN:
		var m := _kampf(WAFFEN.get(tun, "Einhänder"), ["wolf", "wolf"], 5, "Schwere Rüstung" if lage == "schwere ruestung" else "keine")
		_lage(m, lage, _fern(tun))
		hin_zu = FERN["hero"] + Vector2(0.5, -1.0) if lage == "gegangen" and _fern(tun) else Vector2.INF
		if lage in ["verdeckt", "teildeckung", "gegangen"] and not _fern(tun):
			continue     # Nahkampf: er ginge erst heran
		var z0: Variant = m.dice.rng.state
		var stand0 := _stand(m)
		var r := _vorschau(m, tun, "g0")
		var ruhig: bool = m.dice.rng.state == z0 and _stand(m) == stand0
		var soll := _wuerfe(m, tun, "g0")
		var ist := _gezeigt(r)
		werte[lage] = ist
		if ist == soll and not soll.is_empty() and ruhig:
			gleich += 1
		else:
			ok("%s, %s" % [tun, lage], false, "Vorschau %s, Wurf %s, ohne Würfel %s, reicht %s" % [ist, soll, ruhig, r.get("reicht")])
	hin_zu = Vector2.INF
	var frei := int((werte["offen"] as Dictionary).get("g0", [0])[0])
	ok(tun, gleich == werte.size() and frei > int((werte["geblendet"] as Dictionary).get("g0", [0])[0]), "%d von %d Lagen gleich dem Wurf: %s" % [gleich, werte.size(), werte])


## Reihe: je Ziel eine Zeile mit Prozent; mehrere Würfe stehen als solche da
func _reihe() -> void:
	for tun: String in ["Z_FAECHER", "Z_GLUT"]:
		var m := _kampf("Einhänder", ["wolf", "goblin", "kobold", "wolf"], 5)
		m.arena_punkte["hero"] = NAH["hero"]
		m._ebene().zuwenden_jetzt()
		m.gk.zug_beginnen(m.by_id("hero"))
		m.by_id("hero").gl.kerben = 3
		var hinten := ""
		for g: Mars.Fighter in m.gk.gegner():
			if g.place.x == Mars.BACK:
				hinten = g.id
		var ist := _gezeigt(_vorschau(m, tun, hinten))
		var soll := _wuerfe(m, tun, hinten)
		ok("%s auf die hintere Reihe" % tun, ist == soll and ist.size() == 2, "Vorschau %s, Wurf %s" % [ist, soll])
	var V: GDScript = load("res://kampf/vorschau.gd")
	ok("Schrift", V.prozente([62]) == "62 %" and V.prozente([62, 62, 62]) == "3 × 62 %" and V.prozente([92, 62]) == "92 · 62 %",
		"%s | %s | %s" % [V.prozente([62]), V.prozente([62, 62, 62]), V.prozente([92, 62])])


## die Fledermaus weicht nach dem Treffer noch aus (FLUTTER): die Vorschau zeigt, wie oft er wirklich trifft
func _fledermaus() -> void:
	const N := 600
	const WEIT := 5     # Prozentpunkte Streuung bei 600 Würfen
	var trifft := 0
	var gezeigt := -1
	for i: int in N:
		var m := _kampf("Zweihänder", ["giant_bat"], 100 + i)
		for id: String in NAH:
			m.arena_punkte[id] = NAH[id]
		var h: Mars.Fighter = m.by_id("hero")
		m.gk.zug_beginnen(h)
		h.gl.kerben = 3
		if i == 0:
			gezeigt = int(_gezeigt(_vorschau(m, "H_WUCHT", "g0")).get("g0", [-1])[0])
		_wuerfe(m, "H_WUCHT", "g0")
		if m.by_id("g0").hp < 9999:
			trifft += 1
	ok("Fledermaus, Wuchtschlag", absi(roundi(100.0 * trifft / N) - gezeigt) <= WEIT, "Vorschau %d %%, getroffen %d von %d" % [gezeigt, trifft, N])


## kein Prozent, wo nichts angreift; ein Wurfmittel trifft immer
func _ohne() -> void:
	for tun: String in ["H_KRAFT", "H_FINTE", "H_RUHIG", "H_SCHILDWALL", "Z_BANN", "Z_HAUT", "Z_WUND", "Z_BEISTAND"]:
		var m := _kampf("Einhänder", ["wolf"], 5)
		m.by_id("hero").hp = 100
		m.gk.zug_beginnen(m.by_id("hero"))
		var r := _vorschau(m, tun, "hero")
		ok("%s ohne Prozent" % tun, (r.get("aussicht", []) as Array).is_empty(), str(r.get("aussicht", [])))
	var w := _kampf("Einhänder", ["wolf"], 5)
	w.gk.zug_beginnen(w.by_id("hero"))
	var ist := _gezeigt(_vorschau(w, Kerbe.WURF, "g0"))
	ok("Wurfmittel trifft immer", ist == {"g0": [100]}, str(ist))
