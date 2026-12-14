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
	sheet.main = {"id": String(o.get("id", "x")), "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": W.waffen[waffe].art == "fern", "reach": false, "two": false, "type": "SLASHING"}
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
	return Kerbe.nah_m(h, g)


func _spur(m: Mars, art: String) -> Array:
	return (m.gk.spur as Array).filter(func(e): return String(e.art) == art)


## Lücke über nah zwischen Held [h] und Gegner [g] an der Stelle der Antwort [e] (0 = Grenze der Reichweite)
func _ueber_nah(e: Dictionary, h, g) -> float:
	return snappedf(e.gegner.distance_to(e.held) - _vv(h, g) - _nah_m(h, g), 0.01)


## Lücke zweier zueinander gewandter Kapseln = Abstand der Punkte minus beide Vorderkanten (arena.gd luecke_kapsel, 2188.2)
func _vv(h, g) -> float:
	return Kerbe.vv(h, g)


## Stellt [g] auf [felder] Felder über nah zum Helden [h], in der Richtung seines Punkts
func _setze(m: Mars, h, g, felder: float) -> void:
	var d := (_p(m, g) - _p(m, h)).normalized()
	m.arena_punkte[g.id] = _p(m, h) + d * (_vv(h, g) + _nah_m(h, g) + felder * m.gk.feld_m())


## Stellt [g] auf [meter] über nah zum Helden [h], in der Richtung seines Punkts
func _setze_m(m: Mars, h, g, meter: float) -> void:
	var d := (_p(m, g) - _p(m, h)).normalized()
	m.arena_punkte[g.id] = _p(m, h) + d * (_vv(h, g) + _nah_m(h, g) + meter)


# ---------------------------------------------------------------- Ebene (2188.4 C, Chef 06.12., Testbuild 307)

## Ein Feld der Ebene in Metern: kerbe_weg_schritte Schritte zu schritt_m (werte.json „arena“); auf dem Weg der Ebene (Drehen kostet Schritte)
func _fe() -> float:
	return float(Arena.w()["schritt_m"]) * int(Arena.w()["kerbe_weg_schritte"])


## nah nach der Ebene (kerbe.gd ab: [g] erreicht den Helden, zu ihm gedreht, mit seinem besten Nahangriff)
func _nah_e(m: Mars, h, g) -> bool:
	return m.gk.ab(g, h) == Kerbe.NAH


## Mittenabstand auf der Linie Held [h] → [g], bis zu dem [a] ([g] oder [h]) den anderen in der Ebene erreicht
func _grenze_e(m: Mars, h, g, a) -> float:
	var ph := _p(m, h)
	var d := (_p(m, g) - ph).normalized()
	var E = m._ebene()
	var lo := 0.0
	var hi := 20.0
	for i in 30:
		var mi := 0.5 * (lo + hi)
		var ja: bool = E.nah(g, h, ph + d * mi, ph) if a == g else E.nah(h, g, ph, ph + d * mi)
		if ja:
			lo = mi
		else:
			hi = mi
	return lo


## Stellt [g] [felder] Felder der Ebene (gerade, _fe) jenseits der Grenze, an der [g] den Helden erreicht, in der Richtung seines Punkts
func _setze_e(m: Mars, h, g, felder: float) -> void:
	var d := (_p(m, g) - _p(m, h)).normalized()
	m.arena_punkte[g.id] = _p(m, h) + d * (_grenze_e(m, h, g, g) + felder * _fe())


## Steht die Antwort [e] an der Grenze, an der [a] den anderen in der Ebene erreicht (dort erreicht, ein Stück davor auf dem Weg nicht)?
## [vor]: der Punkt des Gehenden vor dem Stück
func _an_grenze_e(m: Mars, h, g, a, e: Dictionary, wer_geht, vor: Vector2) -> bool:
	var E = m._ebene()
	var ph: Vector2 = e.held
	var pg: Vector2 = e.gegner
	var jetzt: bool = E.nah(g, h, pg, ph) if a == g else E.nah(h, g, ph, pg)
	var p0: Vector2 = pg if wer_geht == g else ph
	var zurueck := p0 + (vor - p0).limit_length(0.03)
	var vorher: bool
	if wer_geht == g:
		vorher = E.nah(g, h, zurueck, ph) if a == g else E.nah(h, g, ph, zurueck)
	else:
		vorher = E.nah(g, h, pg, zurueck) if a == g else E.nah(h, g, zurueck, pg)
	return jetzt and (not vorher or p0.distance_to(vor) < EPS)


# ---------------------------------------------------------------- Regeln in der Arena

## Regel 2: freier Schritt nach Tempo und jedes weitere Feld als kerbe_weg_schritte Schritte der Ebene (2188.4 C); nah nach der Ebene
func _r2() -> void:
	_treffer(0)
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	var FE := _fe()
	_setze_e(m, h, g, 0.3)
	var a := _p(m, h)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.GEGENSCHLAG})
	var weg := a.distance_to(_p(m, h))
	ok("Regel 2", _nah_e(m, h, g) and weg > 0.3 and weg <= FE + EPS and int(h.gl.bereit) == 2 and not (g.gl as Dictionary).has("ab"),
		"freier Schritt (normal 1 Feld = %d Schritte, bis %.2f m): %.2f m gegangen, danach nah in der Ebene, Rest %d (Soll 2), kein Zähler gl.ab" % [int(Arena.w()["kerbe_weg_schritte"]), FE, weg, int(h.gl.bereit)])
	m = _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	h = m.all[0]
	g = m.all[1]
	_setze_e(m, h, g, 1.3)
	a = _p(m, h)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.GEGENSCHLAG})
	var stuecke := _spur(m, "weg").filter(func(e): return e.wer == h.id)
	weg = a.distance_to(_p(m, h))
	ok("Regel 2", _nah_e(m, h, g) and stuecke.size() == 2 and weg > FE and weg <= 2.0 * FE + EPS and int(h.gl.bereit) == 1,
		"zwei Felder: freier Schritt und eine Kerbe, %d Stücke (Soll 2), %.2f m (Soll über %.2f bis %.2f), Rest %d (Soll 1)" % [stuecke.size(), weg, FE, 2.0 * FE, int(h.gl.bereit)])
	# Chef 14.12., 15:44 („laufen, soweit ich kann … nicht … irgendeine Kerbe reserviert“): ist das Ziel zu weit, läuft er mit allen
	# Kerben; die Vorschau (rechnung) zeigt dasselbe: keine Kerbe für Abwehr
	m = _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	h = m.all[0]
	g = m.all[1]
	_setze_e(m, h, g, 9.0)
	a = _p(m, h)
	_zug(m, h)
	var k0 := int(h.gl.kerben)
	var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.WEHR})
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.WEHR})
	weg = a.distance_to(_p(m, h))
	stuecke = _spur(m, "weg").filter(func(e): return e.wer == h.id)
	ok("Regel 2", not _nah_e(m, h, g) and k0 >= 2 and int(h.gl.bereit) == 0 and int(r["halt"]) == 0 and not bool(r.get("heran", true)) \
			and int(r["weg_kerben"]) == k0 and weg > float(k0) * FE - EPS,
		"zu weit: alle %d Kerben gelaufen, %.2f m (Soll über %.2f), %d Stücke, Rest %d (Soll 0); Vorschau Weg %d Kerben, Rest %d (Soll %d, 0)" % [k0, weg, float(k0) * FE, stuecke.size(), int(h.gl.bereit), int(r["weg_kerben"]), int(r["halt"]), k0])
	# Grenzband (Prüfer 14.12.): bei jedem Abstand ist der Tipp auf den Gegner bestätigbar, und Vorschau und Zug sind sich über
	# Rest und Endpunkt einig (keine tote Zone, in der er nur mit allen Kerben herankommt)
	var schlecht: Array = []
	var x := 0.5
	while x <= 6.0 + EPS:
		m = _kampf(_held(), ["goblin"], {"nur_einrichten": true})
		h = m.all[0]
		g = m.all[1]
		_setze_e(m, h, g, x)
		_zug(m, h)
		k0 = int(h.gl.kerben)
		r = m.gk.rechnung(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.WEHR})
		m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.WEHR})
		var pf: Array = r.get("pfad", [])
		var ende: Vector2 = pf[pf.size() - 1] if pf.size() > 0 else Vector2.INF
		var ab := _p(m, h).distance_to(ende) if pf.size() > 0 else 0.0
		if not bool(r["reicht"]) or int(h.gl.bereit) != int(r["halt"]) or ab > 0.1:
			schlecht.append("%.2f: reicht %s Rest %d/%d (Vorschau/Zug), Ende %.2f m daneben" % [x, r["reicht"], int(r["halt"]), int(h.gl.bereit), ab])
		x += 0.25
	ok("Regel 2", schlecht.is_empty(), "Grenzband 0,5–6 Felder: Vorschau bestätigbar und gleich mit dem Zug; abweichend: %s" % [", ".join(schlecht) if not schlecht.is_empty() else "keine"])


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
	ok("Regel 3", not _nah_e(m, h, g) and absf(a.distance_to(_p(m, h)) - Kerbe.feld_ebene_m()) < EPS and _p(m, g) == pg and int(h.gl.bereit) == 2,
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
		ok("Regel 3", (h.hp == hp) == wehr and not _nah_e(m, h, g), "Lösen vom schnellen Wolf %s: %s" % ["in Wehr" if wehr else "ohne Wehr", "kein Nachsetzen" if h.hp == hp else "setzt nach"])


## Regel 4 (2188.4 C, Chef 06.12., DESIGN-GEGNER 11a Punkt 2): Beginn auf den Startpunkten der Arena (start_je_platz, vorn 6,3 m), der
## Abstand ist abgeleitet; Überfall auf uns: die vordere Reihe ueberfall_vor_m näher; mit der Ebene stellt _einrichten niemanden in eine Stufe
func _r4() -> void:
	var h := _held()
	var m := _kampf(h, ["goblin", "goblin_archer"], {"nur_einrichten": true})
	var S: Dictionary = Arena.w()["start_je_platz"]
	var auf_start: bool = m.all.all(func(x): return (m.arena_punkte[x.id] as Vector2).is_equal_approx(Arena.start_punkt(m, x)))
	var d1 := _p(m, h).distance_to(_p(m, m.all[1]))
	ok("Regel 4", auf_start and m.gk.ab(m.all[1]) == Kerbe.WEIT and m.gk.ab(m.all[2]) == Kerbe.WEIT and not (m.all[1].gl as Dictionary).has("ab"),
		"Beginn: alle auf den Startpunkten der Arena (%s), Goblin %.2f m (weit), Späher weit, kein Zähler" % [auf_start, d1])
	m = _kampf(_held(), ["bugbear"], {"nur_einrichten": true, "opening": "AMBUSHED"})
	var g = m.all[1]
	var normal := Vector2(float(S["FOES:vorn:allein"][0]), float(S["FOES:vorn:allein"][1]))
	ok("Regel 4", _p(m, g).is_equal_approx(normal - Vector2(float(S["ueberfall_vor_m"]), 0.0)) and m.gk.ab(g) != Kerbe.WEIT,
		"überrascht: vordere Reihe %.2f m näher, %.2f m vom Helden (Soll %.2f), nicht weit" % [float(S["ueberfall_vor_m"]), _p(m, m.all[0]).distance_to(_p(m, g)), _p(m, m.all[0]).distance_to(normal) - float(S["ueberfall_vor_m"])])
	m = _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	h = m.all[0]
	g = m.all[1]
	m.arena_punkte[g.id] = _p(m, h) + Vector2(_grenze_e(m, h, g, g) - 0.1, 0.0)
	ok("Regel 4", m.gk.ab(g) == Kerbe.NAH and not (g.gl as Dictionary).has("ab"), "abgeleitet: Punkt in der Arena versetzt, Abstand nah ohne Zähler")


## Regel 7 (mit 8): Wachschuss vor jedem Feld in Schussweite, je Kerbe einer; Gegenschlag vor dem Stück in die Reichweite; tötet die
## Antwort oder lässt sie taumeln, bricht der Weg ab. 2188.4 (C): der Weg geht in Feldern der Ebene (kerbe_weg_schritte Schritte, Drehen
## kostet Schritte, darum nicht immer _fe() lang); die Schussweite ist nah + schuss_felder × Feld der Ebene (kerbe.gd schuss_m, Chef 07.12., 17:42); die Grenze der
## Reichweite (Gegenschlag) ist, wo der Held den Gegner in der Ebene erreicht (kerbe.gd _grenze_ebene)
func _r7() -> void:
	_treffer(0)
	var h := _held({"waffe": "Bogen", "fert": {"Bogen": 10, "Ausweichen": 10}})
	var m := _kampf(h, ["wolf"], {"nur_einrichten": true})
	var g = m.all[1]
	_setze_m(m, h, g, float(Kerbe.w().get("schuss_felder", 2)) * Kerbe.feld_ebene_m())     # an der Schussweite (Chef 07.12., 17:42)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WACHSCHUSS})
	var bereit := int(h.gl.bereit)
	_plan(g, false)
	m.gk.gegner_zug()
	var arten: Array = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == g.id).map(func(e): return String(e.art))
	var ws := _spur(m, "wachschuss")
	var F: float = Kerbe.feld_ebene_m()     # Chef 07.12., 17:42: Schussweite in Feldern der Ebene
	var S: float = float(Kerbe.w().get("schuss_felder", 2)) * F     # Schussweite über nah (kerbe.gd schuss_m)
	var stellen: Array = ws.map(func(e): return snappedf(e.gegner.distance_to(e.held) - _vv(h, g) - _nah_m(h, g), 0.01))
	ok("Regel 7", int(m.gk.zaehler.wachschuss) == bereit and ws.size() == bereit and arten.slice(0, 2 * bereit) == _paare(bereit) and _faellt(stellen)
		and absf(float(stellen[0]) - S) < EPS and _nah_e(m, h, g),
		"Wachschuss je Feld in Schussweite, je Kerbe einer: Folge %s, Stellen %s m über nah (Soll erste %.2f, dann fallend, %d Schüsse)" % [str(arten), str(stellen), S, bereit])
	# Grenze der Schussweite mitten im Stück: der Wolf beginnt ein halbes Feld jenseits, das erste Stück wird an der Grenze geteilt
	h = _held({"waffe": "Bogen", "fert": {"Bogen": 10, "Ausweichen": 10}})
	m = _kampf(h, ["wolf"], {"nur_einrichten": true})
	g = m.all[1]
	_setze_m(m, h, g, (float(Kerbe.w().get("schuss_felder", 2)) + 0.5) * Kerbe.feld_ebene_m())
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WACHSCHUSS})
	bereit = int(h.gl.bereit)
	_plan(g, false)
	m.gk.gegner_zug()
	arten = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == g.id).map(func(e): return String(e.art))
	stellen = _spur(m, "wachschuss").map(func(e): return snappedf(_ueber_nah(e, h, g), 0.01))
	var erstes: Dictionary = _spur(m, "weg").filter(func(e): return e.wer == g.id)[0]
	ok("Regel 7", arten.slice(0, 1 + 2 * bereit) == ["weg"] + _paare(bereit) and stellen.size() == bereit and absf(float(stellen[0]) - S) < EPS and _faellt(stellen)
		and absf(erstes.von.distance_to(erstes.nach) - 0.5 * F) < EPS,
		"Wachschuss an der Grenze der Schussweite: Folge %s, Stellen %s m über nah (Soll erste %.2f an der Grenze, dann fallend), erstes Teilstück %.2f m (Soll %.2f)" % [str(arten), str(stellen), S, erstes.von.distance_to(erstes.nach), 0.5 * F])
	h = _held()
	m = _kampf(h, ["wolf"], {"nur_einrichten": true})
	g = m.all[1]
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
	_plan(g, false)
	m.gk.gegner_zug()
	var gs := _spur(m, "gegenschlag")
	var folge: Array = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == g.id).map(func(e): return String(e.art))
	ok("Regel 7", gs.size() == 1 and _grenze_ok(m, h, g, "gegenschlag") and folge.find("gegenschlag") >= 1 and _nah_e(m, h, g),
		"Gegenschlag an der Grenze der Reichweite (der Held erreicht den Wolf in der Ebene): Folge %s, an der Grenze %s, danach nah" % [str(folge), _grenze_ok(m, h, g, "gegenschlag")])
	# Grenze mitten im Stück: das Stück, in dem der Held den Wolf zu erreichen beginnt, wird dort geteilt
	h = _held()
	m = _kampf(h, ["wolf"], {"nur_einrichten": true})
	g = m.all[1]
	var d := (_p(m, g) - _p(m, h)).normalized()
	m.arena_punkte[g.id] = _p(m, h) + d * (_grenze_e(m, h, g, h) + 0.5 * _fe())
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
	_plan(g, false)
	m.gk.gegner_zug()
	gs = _spur(m, "gegenschlag")
	folge = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == g.id).map(func(e): return String(e.art))
	var geteilt := _geteilt(m, g, "gegenschlag")
	ok("Regel 7", gs.size() == 1 and _grenze_ok(m, h, g, "gegenschlag") and geteilt[0],
		"Gegenschlag an der Grenze, Stück geteilt: Folge %s, Teilstücke %s m (Soll beide über 0, zusammen ein Feld bis %.2f m, eine Linie)" % [str(folge), str(geteilt[1]), _fe()])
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
		var gr := _grenze_e(m, h, g, h)     # vorher: ein Toter steht nicht mehr in der Ebene
		m.gk.gegner_zug()
		gs = _spur(m, "gegenschlag")
		var st: float = gs[0].held.distance_to(gs[0].gegner) if gs.size() == 1 else -1.0
		ok("Regel 8", gs.size() == 1 and absf(st - gr) < 0.02 and h.hp == hp and m.gk.spur.back().art == "gegenschlag",
			"Gegenschlag an der Grenze %s (%.2f m, Grenze %.2f m): der Angriff bricht ab, kein Schlag, kein Wegstück danach (Spur endet mit %s)" % ["lässt taumeln" if taumeln else "tötet", st, gr, m.gk.spur.back().art if not m.gk.spur.is_empty() else "-"])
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


## [n]-mal „wachschuss“, „weg“
func _paare(n: int) -> Array:
	var a := []
	for i in n:
		a += ["wachschuss", "weg"]
	return a


## streng fallend
func _faellt(a: Array) -> bool:
	for i in range(1, a.size()):
		if float(a[i]) >= float(a[i - 1]):
			return false
	return not a.is_empty()


## Steht die erste Antwort [art] an der Grenze der Ebene? Gegenschlag: der Held erreicht den Gehenden [g]; Lauern: der Lauernde [g]
## erreicht den gehenden Helden [h]. Verglichen mit dem Punkt des Gehenden vor dem Stück davor
func _grenze_ok(m: Mars, h, g, art: String) -> bool:
	var sp: Array = m.gk.spur
	for i in sp.size():
		if String(sp[i].art) != art or (art == "lauern" and String(sp[i].wer) != String(g.id)):
			continue
		var geher = g if art == "gegenschlag" else h
		var vor := Vector2.INF
		for k in range(i - 1, -1, -1):
			if String(sp[k].art) == "weg" and String(sp[k].wer) == String(geher.id):
				vor = sp[k].von
				break
		if vor == Vector2.INF:
			return false
		return _an_grenze_e(m, h, g, h if art == "gegenschlag" else g, sp[i], geher, vor)
	return false


## Wird das Stück des Gehenden an der Antwort [art] geteilt? [ja, [Länge davor, Länge danach]]: beide Teile über 0, auf einer Linie,
## zusammen höchstens ein Feld der Ebene
func _geteilt(m: Mars, geher, art: String) -> Array:
	var sp: Array = (m.gk.spur as Array).filter(func(e): return e.art != "weg" or e.wer == geher.id)
	var i := sp.map(func(e): return String(e.art)).find(art)
	if i < 1 or i + 1 >= sp.size() or String(sp[i - 1].art) != "weg" or String(sp[i + 1].art) != "weg":
		return [false, []]
	var a: Dictionary = sp[i - 1]
	var b: Dictionary = sp[i + 1]
	var la: float = a.von.distance_to(a.nach)
	var lb: float = b.von.distance_to(b.nach)
	var linie: bool = (a.nach as Vector2).is_equal_approx(b.von) and (a.nach - a.von).normalized().dot((b.nach - b.von).normalized()) > 0.999
	return [la > EPS and lb > EPS and linie and la + lb <= _fe() + EPS, [snappedf(la, 0.01), snappedf(lb, 0.01)]]


## Regel 13: wer flieht, dem setzt ein schneller Gegner nach, wenn er in der Arena nah steht, nicht aus der Ferne
func _r13() -> void:
	_treffer(1)
	for nah in [true, false]:
		var h := _held()
		var m := _kampf(h, ["wolf"], {"nur_einrichten": true})
		var g = m.all[1]
		if nah:
			m.arena_punkte[g.id] = _p(m, h) + Vector2(Kerbe.vv(h, g) + 0.3, 0.4)
		var hp := h.hp
		m.gk._setzt_nach(h, false)
		ok("Regel 13", (h.hp < hp) == nah, "Flucht: schneller Wolf %s setzt %s nach" % ["nah (Arena)" if nah else "fern (Arena)", "" if h.hp < hp else "nicht"])


## Regel 17: Lauern löst im Weg des Helden aus, vor dem Stück, das ihn in die Reichweite des Lauernden bringt, auch wenn er nicht sein
## Ziel ist. 2188.4 (C): die Grenze ist, wo der Lauernde den Helden in der Ebene erreicht (kerbe.gd _grenze_ebene); nah nach der Ebene
func _r17() -> void:
	_treffer(1)
	# Chef 07.12., 17:42 (Lauern a): mit längerer Waffe erreicht der Held den Lauernden, bevor er in dessen Reichweite kommt (Antwort auf
	# Lauern wie Fernkampf); geprüft wird das Lauern darum mit dem Dolch
	var h := _held({"id": "dagger"})
	var m := _kampf(h, ["kobold"], {"nur_einrichten": true})
	var g = m.all[1]
	g.gl.lauert = 1
	g.gl.kerben_bereit = 1
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.GEGENSCHLAG})
	var la := _spur(m, "lauern")
	var folge: Array = (m.gk.spur as Array).map(func(e): return String(e.art))
	ok("Regel 17", la.size() == 1 and _grenze_ok(m, h, g, "lauern") and folge.find("lauern") >= 1 and _nah_e(m, h, g),
		"Lauern an der Grenze der Reichweite: Folge %s, an der Grenze %s, danach steht der Held nah (%s)" % [str(folge), _grenze_ok(m, h, g, "lauern"), _nah_e(m, h, g)])
	h = _held({"id": "dagger"})
	m = _kampf(h, ["goblin", "kobold"], {"nur_einrichten": true})
	var ziel = m.all[1]
	var k = m.all[2]
	var ph := _p(m, h)
	var pz := _p(m, ziel)
	var ende := pz - (pz - ph).normalized() * (Kerbe.vv(h, ziel) + _nah_m(h, ziel))
	m.arena_punkte[k.id] = ende + Vector2(0.0, -(Kerbe.vv(h, k) + 0.4))
	k.gl.lauert = 1
	k.gl.kerben_bereit = 1
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": ziel.id, "haltung": Kerbe.GEGENSCHLAG})
	la = _spur(m, "lauern")
	folge = (m.gk.spur as Array).map(func(e): return String(e.art))
	var fi := folge.find("lauern")
	ok("Regel 17", la.size() == 1 and la[0].wer == k.id and _grenze_ok(m, h, k, "lauern") and fi >= 1 and fi + 1 < folge.size() and folge[fi + 1] == "weg"
		and _nah_e(m, h, ziel),
		"Lauern am Weg: der Held geht zum Goblin, das Stück wird an der Grenze des Kobolds geteilt (Folge %s, an der Grenze %s), dann weiter bis nah (%s)" % [str(folge), _grenze_ok(m, h, k, "lauern"), _nah_e(m, h, ziel)])
