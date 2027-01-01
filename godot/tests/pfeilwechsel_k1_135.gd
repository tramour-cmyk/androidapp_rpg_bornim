extends SceneTree
# K1-135 (Chef 01.01.): Pfeilart und Zahl am Schuss, Pfeilart unter „Wechsel“ umstellen, ein Pfeilwechsel kostet eine Kerbe (werte.json
# „kerbe“ „pfeil_wechseln“). Teil 1 die Regeln allein, Teil 2 echter Kampfort mit echten Knöpfen und Tipps, Deutsch und Englisch.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/pfeilwechsel_k1_135.gd -> „PFEILWECHSEL_K1_135 0 Fehler“

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const HOLZ := "arrow_wood"
const STAHL := "arrow_steel"
const BRAND := "arrow_fire"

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


func _stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}


func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills: skills[s.id] = s
	for mo: Dictionary in tab.monsters: monsters[mo.id] = mo
	kosten = int((Brs.lade()["kerbe"] as Dictionary).get("pfeil_wechseln", 0))
	ok(kosten == 1, "werte.json: ein Pfeilwechsel kostet 1 Kerbe (%d)" % kosten)
	_regeln()
	_automatik()
	await _bedienung()
	await _sonderfaelle()
	print("PFEILWECHSEL_K1_135 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


# ---------------------------------------------------------------- 1. Regeln

func _regelkampf(vorrat: Variant, art := "", haupt := "shortbow", zweite := "") -> Mars:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	bh.zweite = _stueck(zweite) if zweite != "" else null
	bh.anlegen(_stueck(haupt))
	var sheet: Dictionary = Aufruf.blatt(bh, bh.zweite)
	sheet.brs = bh.kampfblatt(2, bh.getragen(), {"Bogen": 60})
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, sheet.second, skills)
	held.pfeile = vorrat.duplicate() if vorrat != null else null
	held.pfeil = art
	var g := Mars.monster_fighter("g0", Vector2i(0, 0), (monsters["wolf"] as Dictionary).duplicate(true), 1)
	var m := Mars.new([held], [g], tab, Wuerfel.new(7), Wuerfel.new(8), 0, true)
	m.kerbe = true
	m.start(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	for f: Variant in [held, g]:
		f.max_hp = 9999
		f.hp = 9999
	held.gl.kerben = 3     # ein voller Zug, gleich, was der erste Zug des Kampfs bringt
	held.gl.marken = [Kerbe.M_FREI, Kerbe.M_FREI, Kerbe.M_FREI]
	return m


func _schuss(m: Mars) -> void:
	m.act(["KERBE", {"tun": Kerbe.WAFFE, "ziel": "g0", "haltung": Kerbe.WEHR}])


func _regeln() -> void:
	var m := _regelkampf({HOLZ: 3, BRAND: 2, STAHL: 0}, HOLZ, "shortbow", "dagger")
	var h := m.lead()
	var vor := int(h.gl.kerben)
	var l := m.act(["arrow", BRAND])
	ok(h.pfeilart() == BRAND and int(h.gl.kerben) == vor - kosten and m.current() == h, "Wechsel: Brandpfeil eingelegt, %d von %d Kerben, der Zug geht weiter" % [h.gl.kerben, vor])
	ok(h.pfeile == {HOLZ: 3, BRAND: 2, STAHL: 0} and h.verschossen.is_empty(), "der Wechsel verbraucht keinen Pfeil")
	ok((m.gk.bild()["hero"].m as Array).count(Kerbe.M_GESCHLAGEN) == kosten, "eine Kerbe ist geschlagen (%s)" % [m.gk.bild()["hero"].m])
	ok(l.any(func(e: Dictionary) -> bool: return e.cue == "KERBE_PFEIL"), "der Wechsel wird gemeldet")
	ok(m.can_draw(h), "die Waffe ist danach noch zu wechseln")
	_schuss(m)
	ok(h.pfeile[BRAND] == 1 and h.pfeile[HOLZ] == 3, "der Schuss danach nimmt die neue Art (%s)" % h.pfeile)

	for bad: String in [BRAND, STAHL, "arrow_poison", "potion"]:     # schon eingelegt, leer, nicht im Köcher, kein Pfeil
		m = _regelkampf({HOLZ: 3, BRAND: 2, STAHL: 0}, BRAND)
		h = m.lead()
		m.act(["arrow", bad])
		ok(int(h.gl.kerben) == vor and h.pfeilart() == BRAND and h.verschossen.is_empty() and m.current() == h, "kein Wechsel auf %s, keine Kerbe weg" % bad)

	m = _regelkampf({HOLZ: 3, BRAND: 2, STAHL: 4}, HOLZ)
	h = m.lead()
	for id: String in [BRAND, STAHL]: m.act(["arrow", id])
	ok(int(h.gl.kerben) == 1 and h.pfeilart() == STAHL, "zweimal gewechselt: eine Kerbe übrig")
	_schuss(m)
	ok(h.pfeile[STAHL] == 3, "die letzte Kerbe schießt noch, mit Stahlspitze")
	m = _regelkampf({HOLZ: 3, BRAND: 2, STAHL: 4}, HOLZ)
	h = m.lead()
	for id: String in [BRAND, STAHL, HOLZ]: m.act(["arrow", id])
	ok(int(h.gl.kerben) == 0 and h.pfeilart() == HOLZ, "die letzte Kerbe geht in den Wechsel")
	m.act(["arrow", BRAND])
	ok(int(h.gl.kerben) == 0 and h.pfeilart() == HOLZ, "ohne Kerbe kein Wechsel")
	m.act(["wait"])
	ok(h.standing() and m.outcome == "ONGOING", "ohne Kerbe endet der Zug wie sonst")

	m = _regelkampf({BRAND: 1, HOLZ: 2}, BRAND)     # leere Art: das Nachlegen bleibt kostenlos
	h = m.lead()
	_schuss(m)
	ok(h.pfeilart() == HOLZ, "letzter Brandpfeil fort: das Spiel legt Holzpfeile ein")
	m.leere_ablegen(h)
	ok(int(h.gl.kerben) == vor or m.current() != h, "das Nachlegen kostet keine Kerbe (%d)" % h.gl.kerben)
	for fall: Array in [[null, "shortbow"], [{HOLZ: 3, BRAND: 1}, "dagger"], [{HOLZ: 3, BRAND: 1}, "light_crossbow"]]:
		m = _regelkampf(fall[0], HOLZ, fall[1])
		h = m.lead()
		m.act(["arrow", BRAND])
		ok(int(h.gl.kerben) == vor and h.pfeil == HOLZ, "%s, Köcher %s: kein Pfeilwechsel" % [fall[1], fall[0]])


## Autopilot: schießt mit der eingelegten Art und wechselt nicht von selbst, solange sie reicht
func _automatik() -> void:
	var m := _regelkampf({HOLZ: 40, BRAND: 2}, HOLZ)
	var h := m.lead()
	m.set_autopilot(true)
	for i in 12:
		if m.outcome == "ONGOING" and m.pilot_next():
			m.proceed(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	ok(h.pfeil == HOLZ and h.pfeile[BRAND] == 2 and h.pfeile[HOLZ] < 40, "die Automatik schießt und wechselt nicht (%s)" % h.pfeile)
	m.set_autopilot(false)
	m.act(["arrow", BRAND])
	m.set_autopilot(true)
	var vor: int = h.pfeile[HOLZ]
	for i in 3:
		if h.pfeile[BRAND] == 2 and m.pilot_next():
			m.proceed(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	ok(h.pfeile[BRAND] < 2 and h.pfeile[HOLZ] == vor, "nach dem Wechsel von Hand schießt die Automatik die neue Art (%s)" % h.pfeile)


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


func _worte() -> Array:
	return kf.ui.orders.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta("kerbfeld") and not b.is_queued_for_deletion()).map(func(b: Button) -> String: return b.text)


func _tipp(g: Variant) -> void:
	for an: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = kf.ui.kerbe._mitte_mass(g)[0]
		ev.pressed = an
		kf.ui._scene_input(ev)
		await _warte(3)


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


func _starte(vorrat: Variant, art: String, zweite: String, allein := false) -> Variant:
	var h: Variant = Testmodus.probeheld("Jägerkind", 6)
	h.zweite = _stueck(zweite) if zweite != "" else null
	var lage := {"platz": "halle", "flaggen": {Mars.GESEHEN_RING: true}}
	if vorrat != null:
		lage["pfeile"] = vorrat
		lage["pfeil"] = art
	var a: Variant = Aufruf.new()
	root.add_child(a)
	a.starte("SCOUT", h, null if allein else Testmodus.probeheld("Wachsoldat", 6), "hoehle", "tag", 2, -1, -1, 7, Callable(), lage)
	kf = a.kampf
	await _warte(4)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)
	kf.ui.lang = 0
	for x: Variant in kf.mars.fighters():
		x.max_hp = 900
		x.hp = 900
	if kf.tor != "": kf.tor_wahl(false)
	return a


func _ende(a: Variant) -> void:
	kf = null
	a.queue_free()
	for i in 5: await process_frame


func _zeilen() -> Array:
	return kf.ui.kerbe.planzeilen().map(func(z: Array) -> String: return String(z[0]))


func _menuezeile() -> Array:
	return kf.ui.kerbe.gegner_zeile().map(func(z: Array) -> String: return str(z[0]))


func _bedienung() -> void:
	root.size = Vector2i(540, 1170)
	var a: Variant = await _starte({HOLZ: 14, STAHL: 6, BRAND: 5, "arrow_poison": 0}, HOLZ, "dagger")
	var f: Variant = await _wahl()
	var ui: Variant = kf.ui
	ok(_finde("Angriff ×14") != null, "„Angriff“ zeigt die eingelegte Art, nicht die Summe")
	ok("Holzpfeil ×14" in _zeilen(), "Pfeilart und Zahl stehen unten (%s)" % [_zeilen()])
	var g: Variant = kf.mars.gk.gegner()[0]
	await _tipp(g)
	# K1-138: beim Zielen nennt die Zeile des Menüs am Gegner die Art, die Zahl steht im Feld, am Knopf und am Kreis
	ok(ui.kerbe.vs.steht() and "Holzpfeil" in _menuezeile() and _finde("Angriff ×14") != null and "Schuss ×14" in _worte() and String(ui.kerbe.vs.plan.get("name", "")) == "Holzpfeil ×14",
			"Gegner angetippt: Art und Zahl am Gegner, im Feld und unten (%s, %s)" % [_worte(), ui.kerbe.vs.plan])
	await _druecke("Abbrechen")

	await _druecke("Wechsel")
	var namen: Array = _knoepfe().map(func(b: Button) -> String: return b.text)
	for s: String in ["HOLZPFEIL ×14", "PFEIL MIT STAHLSPITZE ×6", "BRANDPFEIL ×5"]:
		ok(s in namen, "unter „Wechsel“ steht %s" % s)
	ok(namen.any(func(s: String) -> bool: return s.begins_with("WAFFE: ")), "unter „Wechsel“ steht die Zweitwaffe")
	ok(not namen.any(func(s: String) -> bool: return s.contains("GIFT")), "die leere Art steht nicht da (%s)" % [namen])
	var b0 := _finde("Holzpfeil")
	var b1 := _finde("Brandpfeil")
	ok(b0 != null and b1 != null and b0.get_theme_stylebox("normal") != null and (b0.get_theme_stylebox("normal") as StyleBoxFlat).bg_color != (b1.get_theme_stylebox("normal") as StyleBoxFlat).bg_color, "die eingelegte Art ist hervorgehoben")
	ui.lang = 1
	ui.refresh()
	for s: String in ["WOODEN ARROW ×14", "STEEL-TIPPED ARROW ×6", "FIRE ARROW ×5"]:
		ok(_finde(s) != null, "englisch: %s" % s)
	ui.lang = 0
	ui.refresh()

	await _druecke("Holzpfeil")     # schon eingelegt: nichts geschieht
	ok(not ui.kerbe.vs.steht() and int(f.gl.kerben) == 3 and ui.pick == "main", "die eingelegte Art kostet nichts")
	await _druecke("Wechsel")
	await _druecke("Brandpfeil")
	ok(ui.kerbe.vs.steht() and ui.kerbe.vs.reicht() and f.pfeilart() == HOLZ and _worte() == ["Wechsel", "frei", "frei"] and "Brandpfeil ×5" in _zeilen(),
			"Vorschau: eine Kerbe für den Wechsel, noch nichts getan (%s, %s)" % [_worte(), _zeilen()])
	await _druecke("Abbrechen")
	ok(not ui.kerbe.vs.steht() and f.pfeilart() == HOLZ and int(f.gl.kerben) == 3 and "Holzpfeil ×14" in _zeilen(), "Abbrechen nimmt alles zurück")
	await _druecke("Wechsel")
	await _druecke("Brandpfeil")
	await _druecke("Bestätigen")
	var im_lauf: Array = []
	for i in 300:
		if not kf.busy: break
		if not _worte().is_empty(): im_lauf = _worte()
		await _warte(1)
	ok(im_lauf.is_empty() or im_lauf == ["Wechsel", "frei", "frei"], "beim Abspielen bleibt die Kerbe „Wechsel“ (%s)" % [im_lauf])
	f = await _wahl()
	ok(f.pfeilart() == BRAND and int(f.gl.kerben) == 2 and _finde("Angriff ×5") != null and "Brandpfeil ×5" in _zeilen(), "bestätigt: Brandpfeil, zwei Kerben, neue Zahl (%s)" % [_zeilen()])
	ok(int(ui.kerb_stand.get("hero", {}).get("ab", 0)) == 1 or ui.kerb_stand.is_empty() or ui.kerb_stand["hero"].w[0][2] == "Wechsel", "das Feld heißt „Wechsel“, nicht „Weg“ (%s)" % [ui.kerb_stand])
	await _druecke("Wechsel")
	ok(_finde("Waffe: ") != null and not _finde("Waffe: ").disabled, "die Zweitwaffe ist danach noch frei")
	await _druecke("Zurück")
	await _tipp(g)
	ok("Schuss ×5" in _worte() and "Brandpfeil" in _menuezeile(), "der nächste Schuss zeigt den neuen Pfeil (%s)" % [_worte()])
	await _druecke("Bestätigen")
	f = await _wahl()
	ok(int(f.verschossen.get(BRAND, 0)) >= 1 and int(f.verschossen.get(HOLZ, 0)) == 0, "verschossen ist die neue Art (%s)" % f.verschossen)

	# letzte Kerbe: danach ist der Wechsel grau und sagt warum
	f.gl.kerben = 0
	ui.refresh()
	await _druecke("Wechsel")
	var zu := _finde("Holzpfeil")
	ok(zu != null and zu.disabled, "ohne Kerbe ist der Pfeilwechsel grau")
	if zu != null:
		for an: bool in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.position = zu.size / 2.0
			ev.pressed = an
			zu.gui_input.emit(ev)
		ok(ui.tip_offen and ui.tip.text == ui.kerbe.text("vorschau.reicht_nicht"), "und der Tipp darauf nennt den Grund (%s)" % ui.tip.text)
	await _ende(a)


func _sonderfaelle() -> void:
	var a: Variant = await _starte({HOLZ: 4}, HOLZ, "", true)
	await _wahl()
	ok(_finde("Angriff ×4") != null and _finde("Wechsel") != null and _finde("Wechsel").disabled, "nur eine Art, keine Zweitwaffe, allein: nichts zu wechseln")
	await _ende(a)
	a = await _starte({HOLZ: 4, BRAND: 1}, HOLZ, "", true)
	await _wahl()
	await _druecke("Wechsel")
	ok(_finde("Brandpfeil ×1") != null and _finde("Waffe: ") == null, "zwei Arten ohne Zweitwaffe: „Wechsel“ ist offen")
	await _ende(a)
	a = await _starte(null, "", "dagger")
	var f: Variant = await _wahl()
	ok(_finde("Angriff").text == "ANGRIFF" and _zeilen().is_empty(), "ohne Köcher: keine Zahl, keine Zeile")
	await _tipp(kf.mars.gk.gegner()[0])
	ok("Schuss" in _worte() and not kf.ui.kerbe.vs.plan.has("name"), "ohne Köcher: „Schuss“ wie bisher")
	await _druecke("Abbrechen")
	await _druecke("Wechsel")
	await _druecke("Waffe: ")
	f = await _wahl()
	ok(f.drawn and int(f.gl.kerben) == 3, "Waffenwechsel geht sofort und kostet nichts")
	await _ende(a)
