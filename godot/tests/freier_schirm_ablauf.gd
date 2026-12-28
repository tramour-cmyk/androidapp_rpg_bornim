extends SceneTree
# Freier Schirm im Ablauf (Bello 28.12., 19:37), mit Söldner und Handyschrift am Deckel (werte.json „anzeige“ „schrift_hoechstens“):
# (1) beim Zurückschalten läuft nichts Altes nach (ziehendes Gold, sinkende Goldkerbe, Wurf, Namen); (2) der Schalter wirkt mitten im
# Zug, auch während ein Gegner handelt, der Zug geht zu Ende, Kasten und Kamera passen danach zusammen; (3) Sieg, Niederlage und
# Flucht bei freiem Schirm: Beute und Satz stehen ganz im Bild, kein Bericht, „Zurück“ beendet den Kampf, „Nochmal“ beginnt einen neuen mit freiem Schirm.
# Aufruf: im Ordner godot, --headless -s res://tests/freier_schirm_ablauf.gd   (Exit 0 = alles gut)

const Kerbe = preload("res://regeln/kerbe.gd")
const Probe = preload("res://kampf/probe.gd")
const GRENZE_MS := 60000

var gut := 0
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func ok(bed: bool, was: String) -> void:
	if bed:
		gut += 1
	else:
		fehler += 1
	print("%s %s" % ["gut" if bed else "FALSCH", was])


func _warte(n: int) -> void:
	for i: int in n:
		await process_frame


## wartet auf den Zug des Helden; false, wenn der Kampf vorher endet oder die Zeit um ist
func _dran(kf: Variant) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < GRENZE_MS:
		if kf.spieler_dran():
			if kf.mars.outcome != "ONGOING":
				return false
			if kf.mars.current() == kf.mars.by_id("hero"):
				await _warte(12)
				return true
			if kf.mars.pilot_next():
				kf.go_on()
		await process_frame
	return false


func _starte() -> Array:
	var p := Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	var m: Variant = p.fight.mars
	m.by_id("merc").auto = true
	for id: String in ["hero", "merc"]:     # der Kampf endet erst, wenn der Test es will
		m.by_id(id).max_hp = 9999
		m.by_id(id).hp = 9999
	if not await _dran(p.fight):
		ok(false, "der Held kommt an den Zug")
	return [p, p.fight]


func _ende(a: Array) -> void:
	if is_instance_valid(a[1]):
		a[1].queue_free()
	a[0].queue_free()
	await _warte(3)


func _schalte(ui: Variant) -> void:
	var p: Vector2 = ui.dice_rect.get_center()
	for druck: bool in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = p
		e.pressed = druck
		ui._scene_input(e)


## ein Tipp durch das Fenster, wie der Finger ihn macht
func _tippe(p: Vector2) -> void:
	for druck: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = p
		e.global_position = p
		e.pressed = druck
		root.push_input(e, true)
		await _warte(2)
	await _warte(4)


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Bedienung.DATEI))
	var faktor := float(Brs.lade().anzeige.schrift_hoechstens)
	Stil.SP *= faktor / Stil.schriftfaktor
	Stil.schriftfaktor = faktor
	await _nachlauf()
	for ausgang: String in ["WON", "LOST", "FLED"]:
		await _ausgang(ausgang)
	await _nochmal()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Bedienung.DATEI))
	print("FREIERSCHIRMABLAUF %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


func _nachlauf() -> void:
	var a: Array = await _starte()
	var kf: Variant = a[1]
	var ui: Variant = kf.ui
	var kb: Variant = ui.kerbe
	_schalte(ui)
	await _warte(3)
	ok(not ui.dice_on, "der Schirm ist frei")
	var jetzt: float = kb._jetzt()
	kb.ziehen.append(["hero", 0, jetzt - kb.ZIEHT_MS - 1.0])
	kb.sinken.append(["hero", jetzt - kb.SINKT_MS - 1.0])
	await _warte(3)
	ok(kb.ziehen.is_empty() and kb.sinken.is_empty(), "Abgelaufenes geht auch bei freiem Schirm (ziehen %d, sinken %d)" % [kb.ziehen.size(), kb.sinken.size()])
	ui.roll_shown = ["hero", ["BRS", 50, 0, 60, true, 3], "hero"]
	ui.roll_at = int(ui.uhr.call())
	ui.names_until = Time.get_ticks_msec() + 3000
	_schalte(ui)
	await _warte(3)
	ok(ui.dice_on and ui.roll_shown == null and ui.name_rects.is_empty(), "wieder an: kein alter Wurf, keine alten Namen (%d)" % ui.name_rects.size())
	# --- mitten im Zug
	var wolf: Variant = kf.mars.targets(kf.mars.by_id("hero"))[0]
	wolf.max_hp = 9999
	wolf.hp = 9999
	kb.vs.setzen(kf.mars.by_id("hero"), {"tun": Kerbe.WAFFE, "ziel": wolf.id, "haltung": Kerbe.WEHR}, wolf.id)
	await _warte(4)
	var zuege: int = kf.zuege
	kb.vs.bestaetigen(kf.mars.by_id("hero"))
	var im_zug := 0
	var beim_gegner := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < GRENZE_MS and not (kf.zuege > zuege and kf.spieler_dran() and kf.mars.current() == kf.mars.by_id("hero")):
		if kf.spieler_dran() and kf.mars.pilot_next():
			kf.go_on()
		if kf.busy and ui.dice_rect.has_area():
			var vorher: bool = ui.dice_on
			_schalte(ui)
			im_zug += 1 if ui.dice_on != vorher and ui.log_box.visible == ui.dice_on else 0
			var vorn: Variant = ui._vorn()
			if vorn != null and vorn.side == "FOES":
				beim_gegner += 1
		await _warte(5)
	ok(im_zug > 3 and beim_gegner > 0, "%d mal mitten im Zug umgeschaltet, %d mal beim Gegner" % [im_zug, beim_gegner])
	ok(kf.spieler_dran() and kf.zuege > zuege, "der Zug geht zu Ende, der Held ist wieder dran")
	await create_timer(2.5).timeout
	if ui.dice_on:
		_schalte(ui)
		await create_timer(0.5).timeout
	ok(ui.sign_rects.is_empty() and not ui.log_box.visible and absf(ui.fitted_h - ui.panel.size.y) <= 1.0, "danach frei, Kamera passt zum Kasten (%.0f, %.0f)" % [ui.fitted_h, ui.panel.size.y])
	await _ende(a)


func _ausgang(ausgang: String) -> void:
	var a: Array = await _starte()
	var kf: Variant = a[1]
	var ui: Variant = kf.ui
	if ui.dice_on:
		_schalte(ui)
		await _warte(3)
	if ausgang == "FLED":
		for versuch: int in 20:
			kf.order(["flee"])
			if not await _dran(kf):
				break
	else:
		kf.test_end(ausgang == "WON")
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < GRENZE_MS and (kf.busy or kf.mars.outcome == "ONGOING"):
		await process_frame
	await _warte(20)
	ok(kf.mars.outcome == ausgang and not ui.dice_on and not ui.log_box.visible, "%s: zu Ende, Schirm frei, kein Bericht (%s)" % [ausgang, kf.mars.outcome])
	var schirm := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	var worte := []
	var draussen := []
	for l: Label in ui.orders.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and l.text != "":
			worte.append(l.text)
			if not schirm.encloses(l.get_global_rect().grow(-1.0)):
				draussen.append("%s %s" % [l.text, l.get_global_rect()])
	var lohn: Array = kf.reward.get("lines", [])
	ok(not worte.is_empty() and draussen.is_empty(), "%s: %d Zeilen ganz im Bild %s %s" % [ausgang, worte.size(), worte, draussen])
	ok(lohn.all(func(z: Variant) -> bool: return worte.has(String(z))) and (ausgang != "WON" or not lohn.is_empty()), "%s: jede Zeile der Beute steht da (%d)" % [ausgang, lohn.size()])
	var knoepfe: Array = ui.orders.find_children("*", "PanelContainer", true, false).filter(func(c: Node) -> bool:
		return c.has_meta("knopf") and c.is_visible_in_tree() and schirm.encloses(c.get_global_rect().grow(-1.0)))
	ok(knoepfe.size() == 2 and knoepfe.all(func(c: Control) -> bool: return bool(c.get_meta("an"))), "%s: „Zurück“ und „Nochmal“ stehen im Bild (%d)" % [ausgang, knoepfe.size()])
	var zurueck: Array = knoepfe.filter(func(c: Control) -> bool: return bool(c.get_meta("links")))
	var wo: Vector2 = zurueck[0].get_global_rect().get_center() if not zurueck.is_empty() else Vector2.ZERO
	knoepfe.clear()     # der Tipp gibt die Knöpfe mit dem Kampf frei
	zurueck.clear()
	await _tippe(wo)
	ok(not is_instance_valid(kf), "%s: „Zurück“ beendet den Kampf" % ausgang)
	await _ende(a)


func _nochmal() -> void:
	var a: Array = await _starte()
	var kf: Variant = a[1]
	if kf.ui.dice_on:
		_schalte(kf.ui)
		await _warte(3)
	kf.test_end(true)
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < GRENZE_MS and (kf.busy or kf.mars.outcome == "ONGOING"):
		await process_frame
	await _warte(20)
	var wo := Vector2.ZERO
	for c: Node in kf.ui.orders.find_children("*", "PanelContainer", true, false):
		if c.has_meta("knopf") and not c.get_meta("links"):
			wo = c.get_global_rect().get_center()
	await _tippe(wo)
	var neu: Variant = a[0].fight
	ok(not is_instance_valid(kf) and is_instance_valid(neu) and neu.mars.outcome == "ONGOING", "„Nochmal“ beginnt einen neuen Kampf")
	ok(is_instance_valid(neu) and not neu.ui.dice_on, "der neue Kampf beginnt mit freiem Schirm")
	await _ende([a[0], neu])
