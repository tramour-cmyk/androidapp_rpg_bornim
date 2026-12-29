extends SceneTree
# 930.6 (DESIGN-GLUT.md 10 Stufe 1, Prüfpunkt „Kerntests je Regel, je Regelnummer oben ein Test“): der Regelkern regeln/kerbe.gd im
# Kampf mars.gd mit Schalter kerbe, je Regel 1–22 aus DESIGN-GLUT.md 3 und 4, dazu Ansage lesen (5), Vorschlag der Bedienung (7.1)
# und der Schalter selbst. Treffer, wo nötig, sicher oder nie (Trefferchance kurz auf 100 bzw. 0 %), sonst feste Würfel.
# Regel 18 (Mittel der Langsamen) baut Stufe 3 (Bauplan 10), hier nur vermerkt.
# Run: godot --headless --path godot -s res://tests/kerbe_930.gd   (Exit 0 = alle gut)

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
	for t in [_r1, _r2, _r3, _r4, _r5, _r6, _r7, _r8, _r9, _r10, _r11, _r12, _r13, _r14, _r15, _r16, _r17, _r18, _r19, _r20, _r21,
			_r22, _fehl_fern, _fehl_fern_gegner, _auto_haelt, _lesen, _offen, _vorschlag, _schalter]:
		_treffer(-1)
		t.call()
	_treffer(-1)
	print("KERBE930 %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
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


## 2188.4 (C, Chef 06.12., Testbuild 307): ein Feld sind kerbe_weg_schritte Schritte der Ebene (schritt_m); der Beginn steht auf den
## Startpunkten der Arena (vorn 6,3 m, also weit), nicht mehr in der Stufe fern. Wer eine Lage „ein Feld vor nah“ braucht, stellt sie
## hier: [g] [felder] Felder der Ebene (gerade) jenseits der Grenze, an der er den Helden [h] in der Ebene erreicht
func _fe() -> float:
	return float(Arena.w()["schritt_m"]) * int(Arena.w()["kerbe_weg_schritte"])


func _setze_e(m: Mars, h, g, felder: float) -> void:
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
	m.arena_punkte[g.id] = ph + d * (lo + felder * _fe())


# ---------------------------------------------------------------- Regeln

func _r1() -> void:
	ok("Regel 1", Kerbe.zug_kerben(0) == 3 and Kerbe.zug_kerben(1) == 2 and Kerbe.zug_kerben(2) == 1 and Kerbe.zug_kerben(5) == 1,
		"drei Kerben, Umreißen und Netz nehmen je eine, nie unter 1 (%d %d %d %d)" % [Kerbe.zug_kerben(0), Kerbe.zug_kerben(1), Kerbe.zug_kerben(2), Kerbe.zug_kerben(5)])
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	h.gl.betaeubt = 1
	ok("Regel 1", not m.gk.zug_beginnen(h) and m.gk.zug_beginnen(h) and int(h.gl.kerben) == 3, "betäubt: der Zug fällt aus, danach wieder drei")


func _r2() -> void:
	var t := [Kerbe.tempo_held({"werte": {"gewandtheit": 6}, "ruestung": "keine"}), Kerbe.tempo_held({"werte": {"gewandtheit": 4}, "ruestung": "keine"}),
		Kerbe.tempo_held({"werte": {"gewandtheit": 6}, "ruestung": "Schwere Rüstung"})]
	ok("Regel 2", t == ["schnell", "normal", "langsam"] and Kerbe.frei("schnell") == 2 and Kerbe.frei("normal") == 1 and Kerbe.frei("langsam") == 0,
		"Tempo und freie Felder: %s" % str(t))
	_treffer(0)
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	_setze_e(m, h, g, 0.3)     # 2188.4 (C): ein Feld vor nah
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.GEGENSCHLAG})
	ok("Regel 2", m.gk.ab(g) == Kerbe.NAH and int(h.gl.bereit) == 2, "ein Feld vor nah -> nah mit dem freien Schritt, Tun 1, Rest 2 (%d)" % int(h.gl.bereit))
	m = _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	h = m.all[0]
	g = m.all[1]
	_setze_e(m, h, g, 1.3)     # 2188.4 (C): zwei Felder vor nah
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.GEGENSCHLAG})
	ok("Regel 2", m.gk.ab(g) == Kerbe.NAH and int(h.gl.bereit) == 1, "zwei Felder -> nah: freier Schritt und eine Kerbe, Tun 1, Rest 1 (%d)" % int(h.gl.bereit))


func _r3() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["zombie"], {"nur_einrichten": true})
	var g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "loesen": true, "haltung": Kerbe.WEHR})
	ok("Regel 3", m.gk.ab(g) == Kerbe.FERN and int(h.gl.bereit) == 2, "Lösen kostet 1, der Langsame ist fern, Rest 2 in Wehr")
	for wehr in [false, true]:
		h = _held()
		m = _kampf(h, ["wolf"], {"nur_einrichten": true})
		g = m.all[1]
		m.gk.stelle(g, Kerbe.NAH)
		_zug(m, h)
		var hp: int = h.hp
		m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "loesen": true, "haltung": Kerbe.WEHR if wehr else Kerbe.GEGENSCHLAG})
		ok("Regel 3", (h.hp == hp) == wehr, "schneller Wolf setzt nach: %s (Haltung %s)" % ["nein" if h.hp == hp else "ja", "Wehr" if wehr else "Gegenschlag"])
	# 1275 (Regel 3 „außer die Haltung ist Wehr“): auch die vorgeschlagene Wehr (Haltung AUTO bei angesagtem großem Schlag) schützt
	h = _held()
	m = _kampf(h, ["wolf"], {"nur_einrichten": true})
	g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	_plan(g, true)
	_zug(m, h)
	var hp2: int = h.hp
	var vor: String = m.gk.vorschlag_haltung(h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "loesen": true, "haltung": Kerbe.AUTO})
	ok("Regel 3", vor == Kerbe.WEHR and h.hp == hp2 and h.gl.haltung == Kerbe.WEHR, "vorgeschlagene Wehr: der Wolf setzt nicht nach (%s, Leben %d → %d)" % [vor, hp2, h.hp])
	# 1275 (Homer 16.11., 00:17: Lösen „kostet 1“, verlangt nicht zwei): mit der letzten Kerbe löst er sich noch
	h = _held()
	m = _kampf(h, ["zombie"], {"nur_einrichten": true})
	g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	_zug(m, h)
	h.gl.kerben = 1
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "loesen": true, "haltung": Kerbe.WEHR})
	ok("Regel 3", m.gk.ab(g) == Kerbe.FERN and int(h.gl.bereit) == 0, "Lösen mit der letzten Kerbe: der Langsame ist fern, Rest %d" % int(h.gl.bereit))


## 2188.4 (C, Chef 06.12., DESIGN-GEGNER 11a Punkt 2): Beginn auf den Startpunkten der Arena (vorn 6,3 m: weit, auch der Späher);
## Überfall (Krogg mit Merkmal, oder „überrascht“): die vordere Reihe ueberfall_vor_m näher (etwa 4 m), nicht mehr nah
func _r4() -> void:
	var m := _kampf(_held(), ["goblin", "goblin_archer"], {"nur_einrichten": true})
	var start: bool = m.all.all(func(x): return Arena.punkt(m, x).is_equal_approx(Arena.start_punkt(m, x)))
	ok("Regel 4", start and m.gk.ab(m.all[1]) == Kerbe.WEIT and m.gk.ab(m.all[2]) == Kerbe.WEIT, "Beginn auf den Startpunkten der Arena: weit; der Späher weit")
	var S: Dictionary = Arena.w()["start_je_platz"]
	var vorn := Vector2(float(S["FOES:vorn:allein"][0]), float(S["FOES:vorn:allein"][1]))
	m = _kampf(_held(), ["bugbear"], {"nur_einrichten": true})
	ok("Regel 4", Arena.punkt(m, m.all[1]).is_equal_approx(vorn - Vector2(float(S["ueberfall_vor_m"]), 0.0)),
		"Überfall (Krogg): vordere Reihe %.2f m näher (Stufe jetzt %d)" % [float(S["ueberfall_vor_m"]), m.gk.ab(m.all[1])])
	m = _kampf(_held(), ["goblin"], {"nur_einrichten": true, "opening": "AMBUSHED"})
	ok("Regel 4", Arena.punkt(m, m.all[1]).is_equal_approx(vorn - Vector2(float(S["ueberfall_vor_m"]), 0.0)),
		"überrascht: vordere Reihe %.2f m näher (Stufe jetzt %d)" % [float(S["ueberfall_vor_m"]), m.gk.ab(m.all[1])])


## Fund Homer (Bello 27.12., 17:34): ein Pfeil, der knapp verfehlt, hieß „pariert“ (Zeile und Bild), obwohl die Regel gegen
## Fernangriffe keine Parade kennt (BrsKampf.held_abwehr: Waffe nur bei „nah“). Der Fehlschuss nennt Ausweichen oder Schild;
## der Fehlschlag im Nahkampf bleibt, wie er war
func _fehl_fern() -> void:
	var h := _held()
	var m := _kampf(h, ["goblin", "goblin_archer"], {"nur_einrichten": true})
	var nah = m.all[1]
	var fern = m.all[2]
	ok("Fehlschuss", String(nah.b.get("art", "nah")) == "nah" and String(fern.b.get("art", "nah")) == "fern", "Goblin schlägt nah, Späher schießt fern")
	var knapp := ["BRS", 51, 0, 50, false, 0, false, false]     # ein Punkt über der Chance: knapp verfehlt, im Nahkampf pariert
	var parade: Array = m.TX["MSG279_FEHL_WAFFE"].map(func(z): return m.fmt(z, m.lang, [fern.name(m.lang), h.name(m.lang)]))
	ok("Fehlschuss", m.fehl_art("hero", knapp) == "Waffe", "knapp verfehlter Schlag im Nahkampf: pariert (%s)" % m.fehl_art("hero", knapp))
	var zeilen := {}
	var arten := {}
	for i in parade.size() * 4:     # jede Fassung der Zeile kommt dran
		zeilen[m.fehl_text(fern, h, knapp)] = true
		m._take_log()
		m._say("x", fern.id, "hero", 0, knapp)
		arten[String(m._take_log()[-1].get("fehl", ""))] = true
	ok("Fehlschuss", not zeilen.keys().any(func(z): return z in parade), "Zeile zum knapp verfehlten Pfeil nennt keine Parade (%s)" % " | ".join(zeilen.keys()))
	ok("Fehlschuss", arten.keys() == ["Ausweichen"], "Bild zum knapp verfehlten Pfeil: Ausweichen (%s)" % ", ".join(arten.keys()))
	m._say("x", nah.id, "hero", 0, knapp)
	ok("Fehlschuss", String(m._take_log()[-1].get("fehl", "")) == "Waffe", "Bild zum knapp verfehlten Schlag: Parade wie bisher")


## dasselbe in der anderen Richtung (Bello 27.12., 17:48): ein bewaffneter Gegner (werte.json „kampf“ „parade_gegner“) pariert den
## knapp verfehlten Schlag des Helden, nicht aber seinen Pfeil; der Fehlschuss nennt Ausweichen (oder Schild, wenn er einen trägt)
func _fehl_fern_gegner() -> void:
	var knapp := ["BRS", 51, 0, 50, false, 0, false, false]
	for waffe in ["Einhänder", "Bogen"]:
		var h := _held({"waffe": waffe, "fert": {waffe: 10, "Ausweichen": 10}})
		var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
		var g = m.all[1]
		if not m.gegner_pariert(g.id) or g.gegner_schild:
			ok("Fehlschuss", false, "der Goblin pariert ohne Schild (Voraussetzung des Tests)")
			return
		var parade: Array = m.TX["MSG279_FEHL_WAFFE"].map(func(z): return m.fmt(z, m.lang, [h.name(m.lang), g.name(m.lang)]))
		var zeilen := {}
		var arten := {}
		for i in parade.size() * 4:
			zeilen[m.fehl_text(h, g, knapp)] = true
			m._take_log()
			m._say("x", "hero", g.id, 0, knapp)
			arten[String(m._take_log()[-1].get("fehl", ""))] = true
		if waffe == "Bogen":
			ok("Fehlschuss", not zeilen.keys().any(func(z): return z in parade), "Zeile zum knapp verfehlten Pfeil des Helden nennt keine Parade (%s)" % " | ".join(zeilen.keys()))
			ok("Fehlschuss", arten.keys() == ["Ausweichen"], "Bild zum knapp verfehlten Pfeil des Helden: Ausweichen (%s)" % ", ".join(arten.keys()))
		else:
			ok("Fehlschuss", zeilen.keys().all(func(z): return z in parade) and arten.keys() == ["Waffe"], "knapp verfehlter Schlag des Helden: der Goblin pariert wie bisher (%s)" % ", ".join(arten.keys()))


## Chef 16.12., 08:37 „113 A“ (docs/regeln/kerben.md 6): mit Kerben hält Held Auto bei einer starken Ansage nicht an, „nur bei wenig
## Leben und vor Bossen“. Fund Regelprüfer (Bello 27.12., 18:08): fällt das Leben im Kampf unter die Grenze von autopilot_blocked,
## spielte Held Auto mit Kerben weiter. Er hält an seinem nächsten Zug an (Zeile MSG72_AUTOPILOTSTOPS), der Spieler wählt selbst
func _auto_haelt() -> void:
	for wenig in [false, true]:
		var h := _held()
		var m := _kampf(h, ["goblin"])
		if m.current() != h or not m.set_autopilot(true):
			ok("Held Auto", false, "der Held ist am Zug und Auto lässt sich einschalten (Voraussetzung des Tests)")
			return
		if wenig:
			h.hp = 1     # sicher unter der Grenze
		var gesperrt: bool = m.autopilot_blocked() != null
		var log: Array = m.proceed(_react())
		var zeile: bool = log.any(func(e): return String(e.text) == String(m.TX["MSG72_AUTOPILOTSTOPS"][m.lang]))
		var gehandelt: bool = log.any(func(e): return e.actor != null and String(e.actor) == "hero")
		if wenig:
			ok("Held Auto", gesperrt and not m.autopilot and zeile and not gehandelt,
				"wenig Leben: Auto hält an (Auto %s, Zeile %s, gehandelt %s)" % [m.autopilot, zeile, gehandelt])
		else:
			ok("Held Auto", not gesperrt and m.autopilot and gehandelt and not zeile, "volles Leben: Auto spielt den Zug (Auto %s, gehandelt %s)" % [m.autopilot, gehandelt])


func _r5() -> void:
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "tausch": Vector2i(Mars.BACK, 0), "haltung": Kerbe.WEHR})
	ok("Regel 5", h.place == Vector2i(Mars.BACK, 0) and int(h.gl.frei) == 0 and int(h.gl.bereit) == 3, "Platztausch kostet den freien Schritt, keine Kerbe")
	# 1275: über die Knopfzeile (act „swap“) beendet der Tausch den Zug nicht; danach Schlag und Haltung, kein zweiter Tausch
	_treffer(0)
	var h2 := _held()
	var m2 := _kampf(h2, ["goblin"], {"nur_einrichten": true})
	var g2 = m2.all[1]
	m.gk.stelle(g2, Kerbe.NAH)
	m2.turn = 0
	m2.order = [h2, g2]
	_zug(m2, h2)
	var konnte: bool = m2.can_swap(h2)
	m2.act(["swap", Vector2i(Mars.BACK, 0), false])
	var nach := [konnte, m2.current() == h2, h2.place == Vector2i(Mars.BACK, 0), int(h2.gl.frei), int(h2.gl.kerben), m2.can_swap(h2)]
	ok("Regel 5", nach == [true, true, true, 0, 3, false], "Knopf Tausch: der Zug geht weiter, alle Kerben bleiben, kein zweiter %s" % str(nach))
	_zug(m2, h2)
	ok("Regel 5", m2.can_swap(h2), "im nächsten Zug wieder tauschen")


func _r6() -> void:
	ok("Regel 6", Kerbe.tun_kosten("Funkenpfeil") == 1 and Kerbe.tun_kosten("Glutstrahlen") == 2 and Kerbe.tun_kosten("Wuchtschlag") == 2
		and Kerbe.tun_kosten("Zwei auf einmal") == 2, "Tun 1, schwere Handlungen 2")
	_treffer(0)
	var h := _held({"zauber": ["Funkenpfeil"], "fert": {"Evokation": 10, "Faustkampf": 10}, "waffe": "Faustkampf"})
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	_setze_e(m, h, g, 0.5)     # 2188.4 (C): fern (ein Feld vor nah)
	_zug(m, h)
	var sp: int = h.sp
	m.gk.held_zug(h, {"tun": "Z_FUNKEN", "ziel": g.id, "haltung": Kerbe.WACHSCHUSS})
	ok("Regel 6", int(h.gl.bereit) == 2 and h.sp == sp - int(Brs.lade().zauber.Funkenpfeil.kosten) and m.gk.ab(g) == Kerbe.FERN,
		"Funkenpfeil aus fern: ein Tun, Mana ab, Rest 2 im Wachschuss")


func _r7() -> void:
	ok("Regel 7", is_equal_approx(Kerbe.vertiefen_faktor(0), 1.0) and is_equal_approx(Kerbe.vertiefen_faktor(2), 1.0 + 2.0 * float(Kerbe.w().vertiefen)),
		"Vertiefen je Kerbe +%d %%" % roundi(float(Kerbe.w().vertiefen) * 100))
	ok("Regel 7", is_equal_approx(Kerbe.antwort_faktor(24), 0.5) and is_equal_approx(Kerbe.antwort_faktor(25), 1.0), "Antwort halb, ab Geselle voll")
	# Vertiefen: gleicher Würfel, mehr Schaden
	_treffer(1)
	var dmg := []
	for nd in [0, 2]:
		var h := _held()
		var m := _kampf(h, ["goblin"], {"nur_einrichten": true, "seed": 3})
		var g = m.all[1]
		m.gk.stelle(g, Kerbe.NAH)
		_zug(m, h)
		m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "vertiefen": nd, "haltung": Kerbe.GEGENSCHLAG})
		dmg.append([g.max_hp - g.hp, int(h.gl.bereit), int(m.gk.zaehler.vertieft)])
	ok("Regel 7", dmg[1][0] > dmg[0][0] and dmg[1][1] == 0 and dmg[1][2] == 2 and dmg[0][1] == 2, "Vertiefen 2: Schaden %d statt %d, keine Haltung" % [dmg[1][0], dmg[0][0]])
	# Gegenschlag: der Goblin rückt heran und schlägt, der Held schlägt vorher
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	_setze_e(m, h, g, 0.5)     # 2188.4 (C): ein Feld vor nah (vom Start der Arena braucht der Goblin zwei Züge)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
	_plan(g, false)
	m._take_log()
	m.gk.gegner_zug()
	var c := _cues(m)
	ok("Regel 7", int(m.gk.zaehler.gegenschlag) == 1 and int(h.gl.bereit) == 2 and c.find("KERBE_GEGENSCHLAG") >= 0, "Gegenschlag beim Herankommen, eine Kerbe")
	# Wachschuss: Bogen, der Goblin rückt ein Feld vor
	h = _held({"waffe": "Bogen", "fert": {"Bogen": 10, "Ausweichen": 10}})
	m = _kampf(h, ["goblin"], {"nur_einrichten": true})
	g = m.all[1]
	_setze_e(m, h, g, 0.5)     # 2188.4 (C): ein Feld vor nah, in Schussweite
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WACHSCHUSS})
	_plan(g, false)
	m.gk.gegner_zug()
	ok("Regel 7", int(m.gk.zaehler.wachschuss) == 1, "Wachschuss, wenn er vorrückt")
	# Wehr: je Kerbe ein Schlag mit Ungunst, verfällt mit dem eigenen nächsten Zug
	h = _held()
	m = _kampf(h, ["goblin"], {"nur_einrichten": true})
	g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	_plan(g, false)
	m.gk.gegner_zug()
	ok("Regel 7", int(m.gk.zaehler.wehr) == 1 and int(h.gl.bereit) == 2, "Wehr: eine Kerbe je Schlag")
	m.gk.zug_beginnen(h)
	ok("Regel 7", int(h.gl.bereit) == 0 and int(m.gk.zaehler.verstrichen) == 2, "Haltung verfällt mit dem eigenen nächsten Zug")
	# Wehr: Ungunst im Treffer (Trefferchance wie werte.json); 1366: gegen kleine Schläge nur wehr_klein_anteil davon
	_treffer(-1)
	var ch := []
	for fall in [[false, false], [true, false], [false, true], [true, true]]:
		h = _held()
		m = _kampf(h, ["goblin"], {"nur_einrichten": true, "ring": Mars.NONE})
		g = m.all[1]
		h.gl.bereit = 1 if fall[0] else 0
		h.gl.haltung = Kerbe.WEHR
		m._take_log()
		m.gk.auf_held(g, h, 1.0, fall[1])
		var roll = m._take_log().filter(func(e): return e.roll != null)[0].roll
		ch.append(int(roll[3]))
	var wu := -float(Kerbe.w().wehr_ungunst)
	ok("Regel 7", ch[2] - ch[3] == roundi(wu), "Wehr gegen großen Schlag: Trefferchance %d statt %d" % [ch[3], ch[2]])
	ok("Regel 7", ch[0] - ch[1] == roundi(wu * float(Kerbe.w().wehr_klein_anteil)), "1366: Wehr gegen kleinen Schlag: Trefferchance %d statt %d" % [ch[1], ch[0]])
	# Antworten nie kritisch
	_treffer(1)
	var krit := []
	for antwort in [false, true]:
		h = _held({"werte": {"kraft": 5, "gewandtheit": 40, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4}, "fert": {"Einhänder": 100}})
		m = _kampf(h, ["goblin"], {"nur_einrichten": true})
		m._take_log()
		m.gk.held_schlag(h, m.all[1], Kerbe.WAFFE, 0.0, 1.0, antwort)
		krit.append(bool(m._take_log().filter(func(e): return e.roll != null)[0].roll[7]))
	ok("Regel 7", krit == [true, false], "Antwort nie kritisch (Schlag %s, Antwort %s)" % krit)


func _r8() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	_setze_e(m, h, g, 0.5)     # 2188.4 (C): ein Feld vor nah
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.GEGENSCHLAG})
	g.hp = 1
	_plan(g, false)
	var hp: int = h.hp
	m.gk.gegner_zug()
	ok("Regel 8", not g.standing() and h.hp == hp, "Gegenschlag tötet: kein Angriff mehr")


func _r9() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["goblin", "goblin", "goblin"], {"nur_einrichten": true})
	for i in [1, 2, 3]:
		m.gk.stelle(m.all[i], Kerbe.NAH)
		_plan(m.all[i], true)
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	ringe = 0
	m.gk.gegner_zug()
	ok("Regel 9", ringe == 2 and int(m.gk.zaehler.ringe_gekappt) == 1, "drei große Schläge: zwei Ringe, der dritte ohne (%d Ringe)" % ringe)


func _r10() -> void:
	_treffer(0)
	var h := _held()
	h.hp = 100
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	m.potions["potion"] = 1
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "trank": "potion", "haltung": Kerbe.WEHR})
	ok("Regel 10", int(m.potions["potion"]) == 0 and h.hp > 100 and int(h.gl.bereit) == 1, "Trank 1, Schlag 1, Wehr 1 in einem Zug")
	# 1266 (Befund Sokrates 15.11.): Trank über die Tasche (act „drink“) beendet den Zug nicht; Tun und Haltung bleiben, einer je Zug
	_treffer(0)
	var h2 := _held()
	h2.hp = 100
	var m2 := _kampf(h2, ["goblin"], {"nur_einrichten": true})
	var g2 = m2.all[1]
	# Chef 14.12., 15:44 (wer nicht herankommt, läuft mit allen Kerben): hier stand m statt m2, der Goblin blieb fern; die Kerbe blieb nur,
	# weil der Held damals vor der letzten stehen blieb. Gemeint ist der Nahe
	m2.gk.stelle(g2, Kerbe.NAH)
	m2.potions["potion"] = 2
	m2.turn = 0
	m2.order = [h2, g2]
	_zug(m2, h2)
	m2.act(["drink", "potion", h2.id])
	var nach_trank := [m2.current() == h2, int(h2.gl.kerben), int(m2.potions["potion"]), h2.hp > 100, m2.gk.kann_trinken(h2)]
	ok("Regel 10", nach_trank == [true, 2, 1, true, false], "Tasche: Trank wirkt, der Zug geht weiter, kein zweiter %s" % str(nach_trank))
	m2.gk.held_zug(h2, {"tun": Kerbe.WAFFE, "ziel": g2.id, "haltung": Kerbe.WEHR})
	ok("Regel 10", int(h2.gl.bereit) == 1 and h2.gl.marken.count(Kerbe.M_GESCHLAGEN) == 2,
		"Tasche, dann Schlag und Wehr: eine Kerbe bleibt (%d, %s)" % [int(h2.gl.bereit), str(h2.gl.marken)])
	# 1275 (Regel 10 „Waffe wechseln … einmal je Zug“ frei): act „draw“ spielte den Vorschlag, also einen Angriff; jetzt frei, Zug geht weiter
	_treffer(0)
	var h3 := _held()
	h3.second = (h3.hero.main as Dictionary).duplicate()
	h3.second.id = "y"
	var m3 := _kampf(h3, ["goblin"], {"nur_einrichten": true})
	var g3 = m3.all[1]
	m.gk.stelle(g3, Kerbe.NAH)
	m3.turn = 0
	m3.order = [h3, g3]
	_zug(m3, h3)
	m3.act(["draw"])
	var cues := _cues(m3)
	var nach_w := [m3.current() == h3, h3.drawn, int(h3.gl.kerben), m3.can_draw(h3), cues.has("KERBE_HALTUNG_WEHR") or cues.has("KERBE_HALTUNG_GEGENSCHLAG")]
	ok("Regel 10", nach_w == [true, true, 3, false, false], "Waffe wechseln: frei, kein Angriff, der Zug geht weiter, einmal je Zug %s" % str(nach_w))


func _r11() -> void:
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	_zug(m, h)
	h.hp = h.max_hp - 10     # bei vollem Leben ist Kraft schöpfen gesperrt (mars.gd aim_at)
	var uses: int = h.uses.get("H_KRAFT", 0)
	m.gk.held_zug(h, {"tun": "H_KRAFT", "ziel": h.id, "haltung": Kerbe.WEHR})
	ok("Regel 11", uses > 0 and int(h.uses["H_KRAFT"]) == uses - 1 and int(h.gl.bereit) == 2, "Kraft schöpfen kostet 1 (einmal je Kampf)")


func _r12() -> void:
	_treffer(1)
	for stufe in [3, 4]:
		var h := _held({"stufe": stufe})
		var m := _kampf(h, ["goblin"], {"nur_einrichten": true, "ring": Mars.PERFECT})
		var g = m.all[1]
		m.gk.stelle(g, Kerbe.NAH)
		_zug(m, h)
		m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
		_plan(g, true)
		m.gk.gegner_zug()
		m.gk.zug_beginnen(h)
		var soll := 4 if stufe >= 4 else 3
		ok("Regel 12", int(h.gl.kerben) == soll, "Goldkerbe nach perfektem Ring auf Stufe %d: %d Kerben" % [stufe, int(h.gl.kerben)])
		if stufe == 4:
			_plan(g, true)
			m.gk.gegner_zug()
			m.gk.zug_beginnen(h)
			ok("Regel 12", int(h.gl.kerben) == 3, "Goldkerbe nur einmal je Kampf")


func _r13() -> void:
	var m := _kampf(_held(), ["bugbear"], {"nur_einrichten": true})
	ok("Regel 13", not m.can_flee(m.all[0]), "nie vor einem Boss")
	var h := _held()
	m = _kampf(h, ["goblin"], {"nur_einrichten": true})
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.FLIEHEN})
	ok("Regel 13", int(h.gl.kerben) == 0 and int(h.gl.bereit) == 0, "Fliehen kostet alle Kerben (%s)" % m.outcome)


func _r14() -> void:
	var m := _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	var mb := _kampf(_held({"waffe": "Bogen", "fert": {"Bogen": 10}}), ["goblin"], {"nur_einrichten": true})
	var o: Array = m._auto_order(m.all[0])
	ok("Regel 14", m.gk.haltungen(m.all[0]) == [Kerbe.GEGENSCHLAG, Kerbe.WEHR] and mb.gk.haltungen(mb.all[0]) == [Kerbe.WACHSCHUSS, Kerbe.WEHR]
		and o[0] == "KERBE", "keine Abwehr-Taste: Wehr ist eine Haltung")


func _r15() -> void:
	var m := _kampf(_held(), ["goblin", "bugbear"], {"nur_einrichten": true})
	ok("Regel 15", Kerbe.gegner_kerben(false) == 2 and Kerbe.gegner_kerben(true) == 3 and int(m.all[1].gl.kerben) == 2 and int(m.all[2].gl.kerben) == 3,
		"gewöhnliche Gegner 2, Bosse 3")


func _r16() -> void:
	_treffer(1)
	for gross in [false, true]:
		var h := _held()
		var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
		var g = m.all[1]
		m.gk.stelle(g, Kerbe.NAH)
		_zug(m, h)
		m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
		_plan(g, gross)
		ringe = 0
		m.gk.gegner_zug()
		ok("Regel 16", ringe == (1 if gross else 0), "%s Schlag: %d Ring" % ["großer" if gross else "kleiner", ringe])


func _r17() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["kobold"], {"nur_einrichten": true})
	var g = m.all[1]
	_setze_e(m, h, g, 0.5)     # 2188.4 (C): fern (ein Feld vor nah)
	m.gk.planen()
	ok("Regel 17", String(g.gl.plan.art) == "lauern", "Kobold fern: lauert")
	m.gk.gegner_zug()
	_zug(m, h)
	m._take_log()
	var hp: int = h.hp
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.WEHR})
	var c := _cues(m)
	ok("Regel 17", h.hp < hp and c.find("KERBE_LAUERN") >= 0, "wer heranrückt, läuft in seinen Schlag")


func _r18() -> void:
	print("offen Regel 18: Mittel der Langsamen auf Abstand (Wiedergänger ruft Nachschub, Schnecke spuckt Säure) baut Stufe 3 (Bauplan 10)")


func _r19() -> void:
	_treffer(1)
	var h := _held()
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	_plan(g, true)
	var b1: bool = m.gk.brechen(g)
	_plan(g, false)
	var b2: bool = m.gk.brechen(g)
	_plan(g, true)
	m.gk.brechen(g)
	ringe = 0
	m.gk.gegner_zug()
	ok("Regel 19", b1 and not b2 and ringe == 0, "Brechen: der große Schlag geht ins Leere (kein Ring), ein kleiner nicht")
	# Taumeln (1352a A): ein Fünftel des Lebens seit der Ansage bricht den großen Schlag, jeder Schaden zählt (auch ohne Urheber);
	# darunter bleibt er, ein kleiner Schlag taumelt nie
	m = _kampf(h, ["goblin"], {"nur_einrichten": true, "leben": 100})
	g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	_plan(g, true)
	g.gl.verlust_seit_ansage = 0
	m._hurt(g, 12, "hero", "x")
	var bleibt: bool = g.gl.plan.gross
	m._hurt(g, 8, "", "x")     # Zustand ohne Urheber zählt mit: 20 von 100
	var taumelt: bool = not g.gl.plan.gross and g.gl.plan.art == "gebrochen" and not m.intents.has(g.id)
	ringe = 0
	m.gk.gegner_zug()
	_plan(g, false)
	g.gl.verlust_seit_ansage = 0
	m._hurt(g, 50, "hero", "x")
	ok("Regel 19", bleibt and taumelt and ringe == 0 and g.gl.plan.art == "schlag", "Taumeln: nach 12 von 100 steht der große Schlag noch, nach 20 geht er ins Leere (kein Ring); ein kleiner taumelt nie")
	# Netz verbrennen (1541): Feuer, das die Spinne trifft, während sie das Netz angesagt hat, lässt es ins Leere gehen (kein Ring,
	# kein Heranziehen, keine Kerbe weniger, die Seide ist verbrannt); ein Schwerthieb oder Feuer ohne angesagtes Netz bricht nichts
	_treffer(1)
	var hf := _held({"zauber": ["Funkenpfeil"]})
	m = _kampf(hf, ["giant_spider"], {"nur_einrichten": true, "ring": Mars.NONE, "leben": 500})
	g = m.all[1]
	m.gk.planen()
	var angesagt: bool = String(g.gl.plan.art) == "netz" and bool(g.gl.plan.gross)
	m.gk.held_schlag(hf, g, Kerbe.WAFFE)
	var nach_hieb: bool = String(g.gl.plan.art) == "netz"
	m.gk.held_schlag(hf, g, "Z_FUNKEN")
	var verbrannt: bool = String(g.gl.plan.art) == "gebrochen" and g.seide_weg and not m.intents.has(g.id)
	ringe = 0
	m.gk.gegner_zug()
	var frei: bool = ringe == 0 and int(hf.gl.minus) == 0
	_plan(g, false, "biss")
	m.gk.held_schlag(hf, g, "Z_FUNKEN")
	ok("Regel 19", angesagt and nach_hieb and verbrannt and frei and String(g.gl.plan.art) == "biss",
		"Netz verbrennen: Funkenpfeil auf die Spinne mit angesagtem Netz bricht es (kein Ring, zieht nicht heran, keine Kerbe weniger, Seide weg); Hieb oder Feuer ohne Netz nicht (angesagt %s, nach Hieb %s, verbrannt %s, frei %s)" % [angesagt, nach_hieb, verbrannt, frei])
	_treffer(-1)


func _r20() -> void:
	var T: Dictionary = Kerbe.w().taeuschen
	var alt := float(T.anteil)
	T.anteil = 1.0
	var m := _kampf(_held(), ["goblin_archer"], {"nur_einrichten": true})
	var g = m.all[1]
	m.gk.planen()
	var p: Dictionary = g.gl.plan
	g.gl.stufe_lesen = 2
	var s2: Array = m.gk.gesehen(g)
	g.gl.stufe_lesen = 3
	var s3: Array = m.gk.gesehen(g)
	T.anteil = alt
	ok("Regel 20", g.gl.taeuscht and p.zeigt_gross != p.gross and s2[0] == p.zeigt_gross and s3[0] == p.gross,
		"Späher täuscht: Stufe 2 sieht %s, Stufe 3 sieht %s" % ["groß" if s2[0] else "klein", "groß" if s3[0] else "klein"])


func _r21() -> void:
	_treffer(1)
	# Spinne: Netz aus fern (Ring), zieht heran, nimmt eine Kerbe
	var h := _held()
	var m := _kampf(h, ["giant_spider"], {"nur_einrichten": true, "ring": Mars.NONE})
	var g = m.all[1]
	m.gk.planen()
	var d0 := Arena.punkt(m, h).distance_to(Arena.punkt(m, g))
	m.gk.gegner_zug()
	# 2188.4 (C): das Netz zieht den Helden ein Feld der Ebene heran (kerbe_weg_schritte Schritte, ein Wegstück), nicht mehr von fern auf nah
	var zug: Array = (m.gk.spur as Array).filter(func(e): return e.art == "weg" and e.wer == h.id)
	var lang: float = zug[0].von.distance_to(zug[0].nach) if zug.size() == 1 else -1.0
	var d1 := Arena.punkt(m, h).distance_to(Arena.punkt(m, g))
	ok("Regel 21", String(g.gl.plan.art) == "netz" and zug.size() == 1 and lang > 0.0 and lang <= _fe() + 0.01 and d1 < d0 and m.gk.zug_beginnen(h) and int(h.gl.kerben) == 2,
		"Spinne: Netz zieht ein Feld heran (%.2f m, bis %.2f; %.2f -> %.2f m), eine Kerbe weniger" % [lang, _fe(), d0, d1])
	# Fledermaus: beißt und löst sich
	m = _kampf(_held(), ["giant_bat"], {"nur_einrichten": true})
	g = m.all[1]
	m.gk.stelle(g, Kerbe.NAH)
	m.gk.planen()
	m.gk.gegner_zug()
	ok("Regel 21", m.gk.ab(g) == Kerbe.FERN, "Fledermaus: beißt und löst sich")
	# Krogg: Prankenhieb, Wehr hilft nicht, schleudert auf fern, danach offen
	h = _held()
	m = _kampf(h, ["bugbear"], {"nur_einrichten": true, "ring": Mars.NONE})
	g = m.all[1]
	g.gl.erster = false
	_zug(m, h)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
	_plan(g, true, "prankenhieb")
	m.gk.gegner_zug()
	ok("Regel 21", int(m.gk.zaehler.wehr) == 0 and m.gk.ab(g) == Kerbe.FERN and g.gl.offen, "Krogg: Prankenhieb ohne Wehr, schleudert, offen")
	# Schamane heilt
	m = _kampf(_held(), ["kobold", "goblin_shaman"], {"nur_einrichten": true})
	var k = m.all[1]
	k.hp = 100
	_plan(m.all[2], false, "heilen")
	_plan(k, false, "lauern")
	m.gk.gegner_zug()
	ok("Regel 21", k.hp == 100 + int(Kerbe.w().plan.schamane_heilung), "Schamane heilt um %d" % int(Kerbe.w().plan.schamane_heilung))


func _r22() -> void:
	var m := _kampf(_held(), ["kobold", "goblin_shaman"], {"nur_einrichten": true})
	m.gk.stelle(m.all[1], Kerbe.NAH)
	var mb := _kampf(_held({"waffe": "Bogen", "fert": {"Bogen": 10}}), ["kobold", "goblin_shaman"], {"nur_einrichten": true})
	ok("Regel 22", m.gk.vorschlag_ziel(m.all[0]) == m.all[1] and mb.gk.vorschlag_ziel(mb.all[0]) == mb.all[2],
		"gemischt: nah zuerst; mit Bogen der Schamane")


func _lesen() -> void:
	var b := {"werte": {"wahrnehmung": 4}, "fert": {}}
	var sp := {"werte": {"wahrnehmung": 4}, "fert": {"Spähen": 25}}
	var r := [Kerbe.lesestufe(b, "Wolf", false), Kerbe.lesestufe(b, "Goblin", false), Kerbe.lesestufe(b, "Grak", true),
		Kerbe.lesestufe({"werte": {"wahrnehmung": 1}, "fert": {}}, "Skelett", false), Kerbe.lesestufe(sp, "Goblin", false)]
	ok("Abschnitt 5", r == [2, 2, 1, 1, 3], "Lesestufe Wolf, Goblin, Grak (Boss), Skelett mit Wahrnehmung 1, Goblin mit Spähen Geselle: %s" % str(r))
	var m := _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	_plan(g, false)
	g.gl.stufe_lesen = 0
	var s0: Array = m.gk.gesehen(g)
	_plan(g, true)
	var s0g: Array = m.gk.gesehen(g)
	g.gl.stufe_lesen = 1
	var s1g: Array = m.gk.gesehen(g)
	ok("Abschnitt 5", s0[1] == null and s0g == [false, null] and s1g[0] == true and s1g[1] != null,
		"1366: Stufe 0 zeigt auch den großen Schlag nur als „!“ ohne Art (%s), Stufe 1 groß mit Art (%s)" % [str(s0g), str(s1g)])
	var gb := _kampf(_held(), ["bugbear"], {"nur_einrichten": true})
	ok("Abschnitt 5", int(gb.all[1].gl.stufe_lesen) >= 1, "Boss mindestens Stufe 1, sieht die Größe")


## 1366 (1288b A Regel 2): in Gegenschlag gegen einen großen Schlag offen: Gunst und Schaden mal offen_faktor, Eingebung einmal
func _offen() -> void:
	_treffer(-1)
	var ch := []
	for h_ in ["", Kerbe.GEGENSCHLAG]:
		var h := _held()
		var m := _kampf(h, ["goblin"], {"nur_einrichten": true, "ring": Mars.NONE})
		h.gl.bereit = 0
		h.gl.haltung = h_
		m._take_log()
		m.gk.auf_held(m.all[1], h, 1.6, true)
		ch.append(int(m._take_log().filter(func(e): return e.roll != null)[0].roll[3]))
	ok("Regel 7", ch[1] - ch[0] == -roundi(float(Kerbe.w().ungunst)), "1366: großer Schlag gegen Gegenschlag: Trefferchance %d statt %d" % [ch[1], ch[0]])
	# Schaden: gleicher Würfel, Gegenschlag gegen keine Haltung, klein und groß
	_treffer(1)
	var sch := {}
	for fall in [["", true], [Kerbe.GEGENSCHLAG, true], [Kerbe.GEGENSCHLAG, false]]:
		var h := _held({"leben": 5000})
		var m := _kampf(h, ["goblin"], {"nur_einrichten": true, "ring": Mars.NONE, "seed": 5})
		m.all[1].b.schaden = 40
		h.gl.bereit = 0
		h.gl.haltung = fall[0]
		m.gk.auf_held(m.all[1], h, 1.0, fall[1])
		sch[str(fall)] = h.max_hp - h.hp
	var a := int(sch[str(["", true])])
	var b := int(sch[str([Kerbe.GEGENSCHLAG, true])])
	var c := int(sch[str([Kerbe.GEGENSCHLAG, false])])
	ok("Regel 7", b > a and absf(float(b) / a - float(Kerbe.w().offen_faktor)) < 0.1 and c < b, "1366: offen getroffen %d statt %d (klein %d)" % [b, a, c])
	# Eingebung [1367.offen] beim ersten Treffer, einmal je Spielstand
	var h := _held({"leben": 5000})
	var m := _kampf(h, ["goblin"], {"nur_einrichten": true, "ring": Mars.NONE})
	h.gl.haltung = Kerbe.GEGENSCHLAG
	m._take_log()
	m.gk.auf_held(m.all[1], h, 1.6, true)
	m.gk.auf_held(m.all[1], h, 1.6, true)
	var e := m._take_log().filter(func(x): return x.cue == "EINGEBUNG")
	ok("Regel 7", e.size() == 1 and e[0].text == Mars.EINGEBUNG.offen[0] and int(m.gk.zaehler.offen) == 2,
		"1366: Eingebung „offen“ einmal (%d), offen %d" % [e.size(), int(m.gk.zaehler.offen)])


func _vorschlag() -> void:
	var m := _kampf(_held(), ["goblin"], {"nur_einrichten": true})
	var g = m.all[1]
	_plan(g, true)
	var a: String = m.gk.vorschlag_haltung(m.all[0])
	_plan(g, false)
	var b: String = m.gk.vorschlag_haltung(m.all[0])
	var ms := _kampf(_held(), ["wolf", "goblin_archer"], {"nur_einrichten": true})
	_plan(ms.all[1], false)
	_plan(ms.all[2], false)
	var c: String = ms.gk.vorschlag_haltung(ms.all[0])
	ok("Bedienung 7.1", a == Kerbe.WEHR and b == Kerbe.GEGENSCHLAG and c == Kerbe.WEHR, "Vorschlag: groß -> Wehr, klein -> Gegenschlag, Schütze -> Wehr (%s %s %s)" % [a, b, c])


func _schalter() -> void:
	var h := _held()
	var foes := [Mars.monster_fighter("g0", Vector2i(0, 0), monsters["goblin"], 1)]
	var m := Mars.new([h], foes, tab, Wuerfel.new(1), Wuerfel.new(2), 0, false)
	# Kerben im Spiel an (Chef 08.12.): der Schalter gilt im Kampf, wie er steht; aus ist der alte Kampf ohne Regelkern
	ok("Schalter", m.kerbe == Kerbe.an(), "werte.json „kerbe“ „an“ %s gilt im Kampf" % ("an" if Kerbe.an() else "aus"))
	m.start(Callable())
	ok("Schalter", (m.gk != null) == Kerbe.an() and (m._auto_order(m.current())[0] == "KERBE") == Kerbe.an(),
		"Regelkern nur mit Kerben, aus: alter Kampf")
	var m2 := _kampf(_held(), ["goblin"])
	ok("Schalter", m2.gk != null and m2.current() == m2.all[0] and int(m2.all[0].gl.kerben) == 3 and m2.gk.runde == 1, "an: Runde 1, der Held wählt mit drei Kerben")
	var log1: Array = m2.act(["attack", "g0"], _react())
	ok("Schalter", not log1.is_empty() and m2.gk.runde == 2,
		"an: der Befehl „Angriff“ des alten Kampfs wird ein Plan, dann Gegnerzug, Runde 2")
	m2.set_autopilot(true)
	var r0: int = m2.gk.runde
	m2.proceed(_react())
	ok("Schalter", m2.gk.runde == r0 + 1 or m2.outcome != "ONGOING", "an: Autopilot spielt über proceed den Vorschlag")
