extends SceneTree
# K1-165 (Chef 02.01.): Fackel, Schild und Fokus im Kampf aus der Tasche in die Nebenhand, eine Kerbe (werte.json „kerbe“ „nebenhand“),
# grau mit Grund, wenn die Waffe beide Hände braucht. Teil 1 die Regeln allein, Teil 2 echter Kampfort mit echten Knöpfen, Deutsch und
# Englisch, Teil 3 die Welt: echte Kämpfe über spiel.gd bis Sieg, Flucht und Niederlage, danach Spielstand speichern und laden.
# Läuft ohne Kaufmodelle. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/nebenhand_k1_165.gd -> „NEBENHAND_K1_165 0 Fehler“

const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")

var Aufruf: Variant = load("res://kampf/aufruf.gd")     # nicht preload: ohne K1-165 soll der Test rot enden, nicht am Übersetzen scheitern
var fehler := 0
var tab: Dictionary
var skills := {}
var monsters := {}
var kf: Variant
var kosten := 0


func _initialize() -> void:
	_lauf.call_deferred()


func ok(bed: bool, was: String) -> void:
	if not bed:
		fehler += 1
	print("%s %s" % ["gut:" if bed else "FEHLER", was])


func _stueck(base: String, uid := 1, mehr := {}) -> Dictionary:
	var g := {"uid": uid, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	g.merge(mehr, true)
	return g


func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills: skills[s.id] = s
	for mo: Dictionary in tab.monsters: monsters[mo.id] = mo
	kosten = int((Brs.lade()["kerbe"] as Dictionary).get("nebenhand", 0))
	ok(kosten == 1, "werte.json: ein Griff in die Nebenhand kostet 1 Kerbe (%d)" % kosten)
	var da: bool = (Aufruf as GDScript).get_script_method_list().any(func(x: Dictionary) -> bool: return x.name == "nebenhand_auf")
	ok(da, "die Nebenhand ist im Kampf zu wechseln")
	if da:
		_regeln()
		_waffen()
		_sonst()
		await _bedienung()
		await _lange_tasche()
		await _welt()
	print("NEBENHAND_K1_165 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


# ---------------------------------------------------------------- 1. Regeln

const FACKEL := 11
const RUND := 12
const TURM := 13
const BUCH := 14
const KAPUTT := 15
const SYMBOL := 16

func _beutel() -> Array:
	return [_stueck("dagger", 10), _stueck("torch", FACKEL), _stueck("round_shield", RUND, {"guete": 3, "rolls": [["AC", 2], ["CON", 1]]}),
		_stueck("tower_shield", TURM, {"ilvl": 9}), _stueck("tome", BUCH, {"rolls": [["SPELL", 12], ["SP", 7]]}),
		_stueck("shield", KAPUTT, {"haltbar": 0.0}), _stueck("holy_symbol", SYMBOL)]


func _regelkampf(haupt := "longsword", neben: Variant = "shield", zweite := "", beutel: Variant = null) -> Mars:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat")
	bh.stufe = 4
	bh.ausruestung.erase("MAIN_HAND")
	bh.ausruestung.erase("OFF_HAND")
	if haupt != "": bh.ausruestung["MAIN_HAND"] = _stueck(haupt, 2)
	if neben != null: bh.ausruestung["OFF_HAND"] = _stueck(String(neben), 3)
	bh.zweite = _stueck(zweite, 4) if zweite != "" else null
	bh.geuebt = {"Schild": 40, "Einhänder": 50}
	bh.voll()
	var sheet: Dictionary = Aufruf.blatt(bh, bh.zweite)
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, bh.leben, sheet.second, skills)
	Aufruf.nebenhand_auf(held, bh, _beutel() if beutel == null else beutel, bh.geuebt)
	var g := Mars.monster_fighter("g0", Vector2i(0, 0), (monsters["wolf"] as Dictionary).duplicate(true), 1)
	var m := Mars.new([held], [g], tab, Wuerfel.new(7), Wuerfel.new(8), 0, true)
	m.kerbe = true
	m.potions = {"potion": 3}
	m.start(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	g.max_hp = 9999
	g.hp = 9999
	held.gl.kerben = 3
	held.gl.marken = [Kerbe.M_FREI, Kerbe.M_FREI, Kerbe.M_FREI]
	return m


func _hand(h: Variant) -> Array:
	return [String(h.hero.schild), bool(h.hero.fackel), String(h.hero.fokus)]


func _uids(h: Variant) -> Array:
	var u: Array = h.beutel.map(func(g: Dictionary) -> int: return int(g.uid))
	u.sort()
	return u


func _abzug(h: Variant) -> float:
	return BrsKampf.held_abzug(h.b, h.schild_in_hand())


func _regeln() -> void:
	var m := _regelkampf()
	var h: Variant = m.lead()
	ok(_uids(h) == [FACKEL, RUND, TURM, BUCH, KAPUTT, SYMBOL], "aus dem Beutel nur, was in die Nebenhand gehört (%s)" % [_uids(h)])
	var arten: Array = h.nebenhand_stuecke().map(func(x: Array) -> String: return String(x[0].base))
	ok(arten[0] == "torch" and arten.slice(-2) == ["tome", "holy_symbol"], "Fackel, Schilde, Fokus in dieser Folge (%s)" % [arten])
	var echt: Dictionary = h.traeger.ausruestung
	var vor := _abzug(h)
	var schild0: float = h.b.schild_faktor
	# Schild → Fackel
	var l: Array = m.act(["nebenhand", FACKEL])
	ok(_hand(h) == ["", true, ""] and not bool(h.b.schild) and int(h.gl.kerben) == 3 - kosten and m.current() == h, "Schild → Fackel: eine Kerbe, der Zug geht weiter (%s, %d)" % [_hand(h), h.gl.kerben])
	ok(_abzug(h) < vor, "ohne Schild sinkt der Schutzwert gleich (%.1f → %.1f)" % [vor, _abzug(h)])
	ok(3 in _uids(h) and not FACKEL in _uids(h) and _uids(h).size() == 6, "das Alte liegt in der Tasche (%s)" % [_uids(h)])
	ok((m.gk.bild()["hero"].m as Array).count(Kerbe.M_GESCHLAGEN) == kosten, "eine Kerbe ist geschlagen")
	ok(l.any(func(e: Dictionary) -> bool: return e.cue == "KERBE_NEBENHAND" and String(e.text) == "T greift in die Tasche: Fackel."), "der Griff steht im Bericht (%s)" % [l.map(func(e: Dictionary) -> String: return e.text)])
	ok(echt.has("OFF_HAND") and int(echt["OFF_HAND"].uid) == 3, "der alte Träger bleibt unberührt")
	ok(not m._handlung_passt(h, "H_SCHILDWALL") or not "H_SCHILDWALL" in h.handlungen, "ohne Schild kein Schildwall")
	# Fackel → anderer Schild, besser
	m.act(["nebenhand", RUND])
	ok(_hand(h) == ["round_shield", false, ""] and bool(h.b.schild) and h.b.schild_faktor > schild0 and _abzug(h) > vor, "Fackel → Rundschild: mehr Schutz als vorher (%.1f → %.1f)" % [vor, _abzug(h)])
	ok(roundi(_abzug(h)) == roundi(BrsKampf.held_abzug(BrsKampf.aus_blatt(h.traeger.mein_kampfblatt()), true)), "derselbe Wert wie im Kampfblatt des Helden")
	# Rundschild → Schild
	m.act(["nebenhand", 3])
	ok(_hand(h) == ["shield", false, ""] and is_equal_approx(_abzug(h), vor) and int(h.gl.kerben) == 0 and h.max_hp == h.b.leben and h.hp <= h.max_hp, "Schild → Schild: wieder wie am Anfang, dritte Kerbe weg")
	m.act(["nebenhand", FACKEL])
	ok(_hand(h) == ["shield", false, ""] and int(h.gl.kerben) == 0 and m.gk.nebenhand_grund(h, h.beutelstueck(FACKEL)) == "kerbe", "ohne Kerbe kein Griff")
	# leer → Fackel, Fokus → Schild → Fokus
	m = _regelkampf("dagger", null)
	h = m.lead()
	m.act(["nebenhand", FACKEL])
	ok(_hand(h) == ["", true, ""] and _uids(h) == [RUND, TURM, BUCH, KAPUTT, SYMBOL], "leere Hand → Fackel, nichts kommt in die Tasche")
	m = _regelkampf("dagger", "holy_symbol")
	h = m.lead()
	m.act(["nebenhand", RUND])
	ok(_hand(h) == ["round_shield", false, ""], "Fokus → Schild")
	h.sp = 3
	m.act(["nebenhand", BUCH])
	var blatt: Dictionary = BrsKampf.aus_blatt(h.traeger.mein_kampfblatt())
	ok(_hand(h) == ["", false, "tome"] and float(h.b.zusatz.zauber) == float(blatt.zusatz.zauber) and float(h.b.zusatz.zauber) > 0.0 and h.max_sp == int(blatt.mana) and h.sp == 3,
			"Schild → Foliant: Zauberschaden +%s %%, Mana höchstens %d, jetzt %d" % [h.b.zusatz.zauber, h.max_sp, h.sp])
	m.act(["nebenhand", SYMBOL if SYMBOL in _uids(h) else 3])
	ok(String(h.hero.fokus) == "holy_symbol" and float(h.b.zusatz.zauber) == 0.0 and h.sp <= h.max_sp, "und zurück zum Symbol")
	# Stufe, Zustand, Unbekanntes
	m = _regelkampf()
	h = m.lead()
	ok(m.gk.nebenhand_grund(h, h.beutelstueck(TURM)) == "stufe" and m.gk.nebenhand_grund(h, h.beutelstueck(KAPUTT)) == "defekt", "Stufe und Zustand sperren")
	for u: int in [TURM, KAPUTT, 10, 999, 3]:
		m.act(["nebenhand", u])
		ok(int(h.gl.kerben) == 3 and _hand(h) == ["shield", false, ""], "Stück %d: kein Griff, keine Kerbe weg" % u)


## je Waffe: geht der Griff, und stimmt das Maß mit schild_in_hand und figur.gd fackel_frei
func _waffen() -> void:
	for fall: Array in [["dagger", ""], ["longsword", ""], ["quarterstaff", ""], ["", ""], ["staff", "haende"], ["greatsword", "haende"], ["shortbow", "haende"], ["light_crossbow", "haende"]]:
		var m := _regelkampf(fall[0], null)
		var h: Variant = m.lead()
		ok(m.gk.nebenhand_grund(h, h.beutelstueck(FACKEL)) == fall[1] and h.schild_in_hand() == (fall[1] == ""), "%s: %s" % [fall[0] if fall[0] != "" else "leere Hand", fall[1] if fall[1] != "" else "geht"])
		m.act(["nebenhand", FACKEL])
		ok(bool(h.hero.fackel) == (fall[1] == "") and int(h.gl.kerben) == (3 - kosten if fall[1] == "" else 3), "%s: Fackel %s, %d Kerben" % [fall[0], h.hero.fackel, h.gl.kerben])
	# nach dem Waffenwechsel im selben Zug, und hin und zurück
	var m := _regelkampf("longsword", "shield", "greatsword")
	var h: Variant = m.lead()
	m.act(["nebenhand", FACKEL])
	ok(m.can_draw(h), "der Waffenwechsel ist danach noch frei")
	m.act(["draw"])
	ok(h.zweite() and int(h.gl.kerben) == 2 and m.gk.nebenhand_grund(h, h.beutelstueck(3)) == "haende" and not h.schild_in_hand(), "Zweihänder gezogen: grau, der Wechsel kostet nichts")
	m = _regelkampf("greatsword", null, "dagger")
	h = m.lead()
	m.act(["draw"])
	m.act(["nebenhand", RUND])
	ok(_hand(h) == ["round_shield", false, ""] and h.schild_in_hand() and String(h.main_weapon().id) == "greatsword", "Dolch gezogen: der Schild geht, der Zweihänder bleibt die Hauptwaffe")


func _sonst() -> void:
	# Trank und Griff im selben Zug, beide Folgen
	var m := _regelkampf()
	var h: Variant = m.lead()
	h.hp = 5
	m.act(["drink", "potion", "hero"])
	m.act(["nebenhand", FACKEL])
	ok(int(h.gl.kerben) == 1 and bool(h.hero.fackel) and m.potions["potion"] == 2, "Trank, dann Fackel im selben Zug")
	m.act(["drink", "potion", "hero"])
	ok(m.potions["potion"] == 2 and int(h.gl.kerben) == 1, "der zweite Trank bleibt gesperrt")
	var uses: Dictionary = h.uses.duplicate()
	if h.uses.has("H_KRAFT"):
		h.uses["H_KRAFT"] = 0
		m.act(["nebenhand", 3])
		ok(int(h.uses["H_KRAFT"]) == 0, "der Griff füllt nichts auf, was einmal je Kampf geht (%s)" % uses)
	# Schildwall fällt mit dem Schild
	m = _regelkampf()
	h = m.lead()
	h.schildwall = true
	m.act(["nebenhand", RUND])
	ok(h.schildwall, "neuer Schild: der Schildwall bleibt")
	m.act(["nebenhand", FACKEL])
	ok(not h.schildwall, "ohne Schild fällt der Schildwall")
	# Faust nach dem letzten Messer: die Waffe im Kampfblatt bleibt, wie sie ist
	m = _regelkampf("throwing_knife", "shield")
	h = m.lead()
	h.geworfen = [99, 0]
	m.act(["nebenhand", FACKEL])
	ok(h.weapon() == null and h.b.waffe == "Faustkampf" and bool(h.hero.fackel), "ohne Messer: Faustkampf bleibt")
	# ohne Träger (Söldner, Probeblatt): nichts zu nehmen
	h.traeger = null
	ok(h.nebenhand_stuecke().is_empty(), "ohne Träger steht nichts da")
	# gleiche Stücke zusammen, ungleiche einzeln
	m = _regelkampf("dagger", null, "", [_stueck("torch", 21), _stueck("torch", 22), _stueck("shield", 23), _stueck("shield", 24, {"haltbar": 40.0})])
	h = m.lead()
	ok(h.nebenhand_stuecke().map(func(x: Array) -> Array: return [int(x[0].uid), x[1]]) == [[21, 2], [23, 1], [24, 1]], "zwei Fackeln eine Zeile, abgenutzter Schild eine eigene")
	# die Automatik greift nicht von selbst in die Tasche
	m = _regelkampf()
	h = m.lead()
	m.set_autopilot(true)
	for i in 6:
		if m.outcome == "ONGOING" and m.pilot_next():
			m.proceed(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	ok(_hand(h) == ["shield", false, ""], "die Automatik lässt die Nebenhand, wie sie ist")


# ---------------------------------------------------------------- 2. Bedienung

func _warte(k: int) -> void:
	for i in k:
		await process_frame
		if kf != null and is_instance_valid(kf) and kf.ring_open:
			kf._answer_ring(Mars.GOOD)


func _knoepfe() -> Array:
	return kf.ui.orders.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion() and b.is_visible_in_tree() and not b.has_meta("kerbfeld"))


func _finde(anfang: String) -> Button:
	for b: Button in _knoepfe():
		if b.text.to_upper().begins_with(anfang.to_upper()): return b
	return null


func _druecke(anfang: String) -> void:
	var b := _finde(anfang)
	if b == null or b.disabled:
		ok(false, "Knopf „%s“ fehlt oder ist grau (%s)" % [anfang, _knoepfe().map(func(x: Button) -> String: return x.text)])
		return
	b.pressed.emit()
	await _warte(3)


## kurzer Tipp auf einen grauen Knopf: der Satz im Erklärkasten
func _grund(anfang: String) -> String:
	var b := _finde(anfang)
	if b == null or not b.disabled:
		return "(nicht grau)"
	kf.ui.tip_schliessen()
	for an: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = b.size / 2.0
		ev.pressed = an
		b.gui_input.emit(ev)
	var s: String = kf.ui.tip.text if kf.ui.tip_offen else ""
	kf.ui.tip_schliessen()
	return s


func _worte() -> Array:
	return kf.ui.orders.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta("kerbfeld") and not b.is_queued_for_deletion()).map(func(b: Button) -> String: return b.text)


func _zeilen() -> Array:
	return kf.ui.kerbe.planzeilen().map(func(z: Array) -> String: return String(z[0]))


func _wahl() -> Variant:
	for i in 2400:
		await _warte(1)
		var f: Variant = kf.ui.kerbe.waehlender()
		if f != null and not kf.busy and kf.beats.is_empty() and not kf.verhuellt:
			if f.id == "hero":
				kf.ui.tip_schliessen()
				return f
			kf.order(["wait"])
	ok(false, "keine Wahl für den Helden")
	return null


func _starte(haupt: String, neben: Variant, zweite: Variant, beutel: Array, tasche: Dictionary) -> Variant:
	var h: Variant = Testmodus.probeheld("Wachsoldat", 6)
	h.ausruestung["MAIN_HAND"] = _stueck(haupt, 2)
	h.ausruestung.erase("OFF_HAND")
	if neben != null: h.ausruestung["OFF_HAND"] = _stueck(String(neben), 3)
	h.zweite = _stueck(String(zweite), 4) if zweite != null else null
	var a: Variant = Aufruf.new()
	root.add_child(a)
	a.starte("SCOUT", h, Testmodus.probeheld("Wachsoldat", 6), "hoehle", "tag", 2, -1, -1, 7, Callable(),
			{"platz": "halle", "flaggen": {Mars.GESEHEN_RING: true}, "beutel": beutel, "tasche": tasche})
	kf = a.kampf
	await _warte(4)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)
	kf.ui.lang = 0
	for x: Variant in kf.mars.fighters():
		x.max_hp = 900
		x.hp = 850
	if kf.tor != "": kf.tor_wahl(false)
	return a


func _ende(a: Variant) -> void:
	kf = null
	a.queue_free()
	for i in 5: await process_frame


func _bedienung() -> void:
	root.size = Vector2i(540, 1170)
	var a: Variant = await _starte("longsword", "shield", "greatsword", _beutel(), {"potion": 3})
	var f: Variant = await _wahl()
	var ui: Variant = kf.ui
	ok(kf.mars.find("merc").nebenhand_stuecke().is_empty(), "der Söldner hat nichts für die Nebenhand in der Tasche")
	await _druecke("Tasche")
	var namen: Array = _knoepfe().map(func(b: Button) -> String: return b.text)
	ok(namen[0].begins_with("HEILTRANK") and namen[1] == "FACKEL" and namen[-1] == "ZURÜCK" and namen.size() == 8, "Tasche: Trank, Fackel, Schilde, Fokus, Zurück (%s)" % [namen])
	ok(_grund("Turmschild") == "Erst ab Heldenstufe 9.", "Turmschild grau: %s" % _grund("Turmschild"))
	ok(_grund("Schild") == "Defekt heißt nutzlos, nicht verloren.", "defekter Schild grau: %s" % _grund("Schild"))
	ui.lang = 1
	ui.refresh()
	ok(_finde("Torch") != null and _grund("Tower Shield") == "Only from Hero Level 9." and _grund("Shield") == "Broken means useless, not lost.", "englisch: %s, %s" % [_grund("Tower Shield"), _grund("Shield")])
	await _druecke("Torch")
	ok(_zeilen().size() == 1 and String(_zeilen()[0]).begins_with("Into the bag: Shield. Protection "), "englische Vorschau (%s)" % [_zeilen()])
	await _druecke("Cancel")
	ui.lang = 0
	ui.refresh()
	await _druecke("Tasche")
	await _druecke("Fackel")
	ok(ui.kerbe.vs.steht() and ui.kerbe.vs.reicht() and _worte() == ["Fackel", "frei", "frei"] and not bool(f.hero.fackel), "Vorschau: eine Kerbe, noch nichts getan (%s)" % [_worte()])
	var z: String = String(_zeilen()[0]) if not _zeilen().is_empty() else ""
	ok(z.begins_with("In die Tasche: Schild. Schutzwert ") and z.contains(" → "), "und was in die Tasche wandert, was sich am Schutz ändert (%s)" % z)
	await _druecke("Abbrechen")
	ok(not ui.kerbe.vs.steht() and int(f.gl.kerben) == 3 and _hand(f) == ["shield", false, ""], "Abbrechen nimmt alles zurück")
	await _druecke("Tasche")
	await _druecke("Fackel")
	await _druecke("Bestätigen")
	f = await _wahl()
	ok(_hand(f) == ["", true, ""] and int(f.gl.kerben) == 2, "bestätigt: Fackel in der Hand, zwei Kerben")
	ok(ui.kerb_stand.is_empty() or ui.kerb_stand["hero"].w[0][2] == "Fackel", "das Feld heißt „Fackel“ (%s)" % [ui.kerb_stand])
	ok(ui.lines.any(func(s: String) -> bool: return s.ends_with("greift in die Tasche: Fackel.")), "Zeile im Bericht (%s)" % [ui.lines.slice(-3)])
	var fig: Variant = kf.figures["hero"]
	ok(fig._schild() == "" and (not fig.kauf or fig.fackel != null), "die Figur hält die Fackel statt des Schilds")
	# nach dem Trank bleibt die Tasche offen, der Trank ist grau
	await _druecke("Tasche")
	await _druecke("Heiltrank")
	await _druecke(f.name(0))
	await _druecke("Bestätigen")
	f = await _wahl()
	ok(int(f.gl.kerben) == 1 and _finde("Tasche") != null and not _finde("Tasche").disabled, "nach dem Trank ist „Tasche“ noch offen")
	await _druecke("Tasche")
	ok(_grund("Heiltrank").begins_with("Ein Heiltrank aus deinem Vorrat.") and not _finde("Rundschild").disabled, "der zweite Trank grau mit Grund, der Rundschild nicht")
	await _druecke("Zurück")
	# Zweihänder: alles für die Nebenhand grau mit Grund, der Trank nicht
	await _druecke("Wechsel")
	await _druecke("Waffe: ")
	f = await _wahl()
	ok(f.zweite() and _finde("Tasche").disabled and _grund("Tasche") == "Die geführte Waffe braucht beide Hände.", "Zweihänder, Trank genommen: Tasche grau (%s)" % _grund("Tasche"))
	ok(fig._schild() == "" and not fig.fackel_frei(), "mit dem Zweihänder ist die Fackel weg")
	f.gl.trank_genommen = false
	ui.refresh()
	await _druecke("Tasche")
	ok(not _finde("Heiltrank").disabled and _grund("Rundschild") == "Die geführte Waffe braucht beide Hände.", "Tasche offen: Trank frei, Rundschild grau mit Grund (%s)" % _grund("Rundschild"))
	await _druecke("Zurück")
	f.gl.gewechselt = false
	ui.refresh()
	await _druecke("Wechsel")
	await _druecke("Waffe: ")
	f = await _wahl()
	ok(fig.fackel_frei() and (not fig.kauf or fig.fackel != null), "zurückgewechselt: die Fackel ist wieder da")
	# letzte Kerbe weg
	f.gl.kerben = 0
	ui.refresh()
	ok(_finde("Tasche").disabled and _grund("Tasche") != "", "ohne Kerbe ist die Tasche grau und sagt warum (%s)" % _grund("Tasche"))
	await _ende(a)


## acht Stücke bei Schrift 130 %: die Liste rollt, „Zurück“ steht fest darunter, und der Bericht kommt danach wieder
func _lange_tasche() -> void:
	var viel: Array = [_stueck("torch", 31), _stueck("torch", 32)]
	for i in 4: viel.append(_stueck("shield", 33 + i, {"guete": i}))
	viel.append_array([_stueck("round_shield", 40), _stueck("tome", 41), _stueck("orb", 42)])
	var a: Variant = await _starte("dagger", null, null, viel, {"potion": 3, "greater_potion": 1})
	await _wahl()
	var ui: Variant = kf.ui
	await _druecke("Tasche")
	await _warte(3)
	var rolle: Array = ui.orders.find_children("*", "ScrollContainer", true, false).filter(func(s: Node) -> bool: return not s.is_queued_for_deletion())
	ok(rolle.size() == 1 and _finde("Fackel ×2") != null, "zwei Fackeln in einer Zeile")
	if rolle.size() == 1:
		var r: ScrollContainer = rolle[0]
		ok(r.get_child(0).size.y > r.size.y and r.get_global_rect().end.y <= _finde("Zurück").get_global_rect().position.y + 1.0, "die lange Tasche rollt (%.0f in %.0f), „Zurück“ darunter" % [r.get_child(0).size.y, r.size.y])
	ok(not ui.log_box.visible, "die Liste steht an der Stelle des Berichts")
	await _druecke("Zurück")
	ok(ui.log_box.visible, "nach „Zurück“ ist der Bericht wieder da")
	await _ende(a)


# ---------------------------------------------------------------- 3. Welt

func _ruhig(k: Variant) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 60000:
		await process_frame
		if not is_instance_valid(k) or (not k.busy and not k.playing and k.beats.is_empty()): return


func _welt() -> void:
	Engine.time_scale = 30.0
	var spiel: Variant = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	current_scene = spiel     # das Siegfenster sucht den Helden dort (kampfort.gd _abnutzung_zeilen)
	for i in 5: await process_frame
	spiel.probe_saat = func() -> int: return 35
	for fall: Array in [["WON", "longsword", 3, RUND], ["FLED", "longsword", 3, FACKEL], ["LOST", "longsword", 3, FACKEL], ["WON", "greatsword", 0, RUND]]:
		await _weltkampf(spiel, fall[0], fall[1], fall[2], fall[3])
		for i in 30: await process_frame
	Engine.time_scale = 1.0


## ein Kampf über spiel.gd mit Ausgang [ende]; [alt] liegt vorher in der Nebenhand (0: leer, der Zweihänder ist die Hauptwaffe), [neu] nimmt er
func _weltkampf(spiel: Variant, ende: String, haupt: String, alt: int, neu: int) -> void:
	var was := "%s mit %s: " % [ende, haupt]
	var hw: BrsHeld = spiel.held_werte()
	hw.stufe = 20
	hw.ausruestung = {"MAIN_HAND": _stueck(haupt, 2, {"haltbar": 100.0})}
	if alt > 0: hw.ausruestung["OFF_HAND"] = _stueck("shield", alt, {"haltbar": 51.0})
	hw.zweite = _stueck("dagger", 4) if haupt == "greatsword" else null
	hw.voll()
	spiel.fackel_neu()
	spiel.zustand.beutel = [_stueck("helmet", 50) if BrsHeld.daten()["grundformen"].has("helmet") else _stueck("dagger", 50), _stueck("torch", FACKEL), _stueck("round_shield", RUND, {"haltbar": 51.0})]
	var fertig := [""]
	var ruf := func() -> void: fertig[0] = await spiel.kampf_im_wald(spiel.held.kachel, "RUDEL")
	ruf.call()
	var t0 := Time.get_ticks_msec()
	while (spiel.kampf == null or spiel.kampf.mars == null) and Time.get_ticks_msec() - t0 < 20000: await process_frame
	var k: Variant = spiel.kampf
	if k == null:
		ok(false, was + "Kampf kommt")
		return
	await _ruhig(k)
	if k.tor != "": k.go_on(); await _ruhig(k)
	var h: Variant = k.mars.find("hero")
	if haupt == "greatsword":
		k.order(["draw"])
		await _ruhig(k)
	k.order(["nebenhand", neu])
	await _ruhig(k)
	ok(int(h.traeger.ding("OFF_HAND").uid) == neu, was + "im Kampf genommen")
	ok((int(hw.ding("OFF_HAND").uid) if hw.ding("OFF_HAND") != null else 0) == alt, was + "die Welt wartet bis zum Ende")
	if ende == "WON":
		t0 = Time.get_ticks_msec()
		while k.mars.outcome == "ONGOING" and Time.get_ticks_msec() - t0 < 60000:
			k.mars.set_autopilot(true)
			if k.mars.pilot_next(): k.go_on()
			else:
				var ts: Array = k.mars.targets(k.mars.current())
				k.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
			await _ruhig(k)
		await _ruhig(k)
		if alt > 0:
			var zeilen: Array = k.reward.get("lines", []).filter(func(s: Variant) -> bool: return "beschädigt" in str(s))
			ok(zeilen.any(func(s: Variant) -> bool: return "Rundschild" in str(s)) and zeilen.size() == 1, was + "das Siegfenster warnt für das neue Stück (%s)" % [zeilen])
	else:
		k.mars.outcome = ende
	h = null
	k.finish()
	k = null
	t0 = Time.get_ticks_msec()
	while fertig[0] == "" and Time.get_ticks_msec() - t0 < 30000:
		await process_frame
		if spiel.ui.has_method("weiter") and ende == "LOST": spiel.ui.weiter()
	var hand: int = int(hw.ding("OFF_HAND").uid) if hw.ding("OFF_HAND") != null else 0
	var soll := neu if haupt != "greatsword" else 0
	ok(hand == soll and int(hw.waffe().uid) == 2, was + "danach angelegt: %d (Ausgang %s)" % [hand, fertig[0]])
	ok(spiel.held.traegt_fackel == (soll == FACKEL), was + "die Figur der Welt trägt die Fackel: %s" % spiel.held.traegt_fackel)
	var alle: Array = (hw.ausruestung.values() + spiel.zustand.beutel).filter(func(g: Variant) -> bool: return g is Dictionary).map(func(g: Dictionary) -> int: return int(g.uid)).filter(func(u: int) -> bool: return u in [2, 3, 50, FACKEL, RUND])     # ohne Beute
	alle.sort()
	var erwartet := [2, FACKEL, RUND, 50]
	if alt > 0: erwartet.append(alt)
	erwartet.sort()
	ok(alle == erwartet, was + "kein Stück doppelt, keines weg (%s)" % [alle])
	if alt > 0:
		var altes: Dictionary = spiel.zustand.beutel.filter(func(g: Dictionary) -> bool: return int(g.uid) == alt)[0]
		ok(Abnutzung.punkte(altes) == 51.0, was + "das Alte nutzt nicht mit ab")
		if soll == RUND: ok(Abnutzung.punkte(hw.ding("OFF_HAND")) < 51.0, was + "das Neue nutzt ab (%.1f)" % Abnutzung.punkte(hw.ding("OFF_HAND")))
	# Spielstand: hin und zurück wie Spielstand.speichere und lade
	var hd: Dictionary = JSON.parse_string(JSON.stringify(hw.spiel_daten()))
	var zd: Dictionary = JSON.parse_string(JSON.stringify(spiel.zustand.als_daten()))
	var h2 := BrsHeld.aus_spiel_daten(hd)
	var z2: Variant = Zustand.aus_daten(zd)
	ok((int(h2.ding("OFF_HAND").uid) if h2.ding("OFF_HAND") != null else 0) == hand and z2.beutel.map(func(g: Dictionary) -> int: return int(g.uid)) == spiel.zustand.beutel.map(func(g: Dictionary) -> int: return int(g.uid)), was + "Speichern und Laden")
