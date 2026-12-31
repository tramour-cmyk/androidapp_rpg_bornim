extends SceneTree
# Langes Drücken auf jede Kampfhandlung und jeden Zauber unter „Können“ zeigt den Satz aus docs/STORY-BRS-KOENNEN.md, deutsch und
# englisch, auch auf grauen Knöpfen; ausgelöst wird dabei nichts (Frage des Chefs 29.12., 15:05). Bei größter Schrift (1,3) läuft
# kein Satz über. Ein Satz mit „entwurf“ (texte.json „koennen“) bleibt verborgen; die Liste VERBORGEN sagt, welche das sind.
# Aufruf: im Ordner godot mit -s res://tests/koennen_tipps.gd -> „KOENNENTIPPS 0 Fehler“ (Exit 0)

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const VERBORGEN := ["Z_STRAHLEN"]     # Satz widerspricht der Wirkung, gemeldet 29.12.
const DRUCK_S := 0.65

var fehler := 0


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)


func _initialize() -> void:
	_lauf.call_deferred()


## Finger mit nachgebildeter Maus wie am Handy
func _touch(p: Vector2, down: bool) -> void:
	var t := InputEventScreenTouch.new()
	t.position = p
	t.pressed = down
	root.push_input(t, true)
	var m := InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.position = p
	m.global_position = p
	m.button_index = MOUSE_BUTTON_LEFT
	m.pressed = down
	root.push_input(m, true)


func _knopf(ui: Variant, wort: String) -> Button:
	for b: Button in ui.orders.find_children("*", "Button", true, false):
		if b.text.begins_with(wort.to_upper()) and b.is_visible_in_tree():
			return b
	return null


func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	var ids: Array = Mars.HANDLUNG.keys() + Mars.ZAUBER.keys()
	_quelle(ids)
	Stil.schriftfaktor = float(Brs.lade()["anzeige"]["schrift_hoechstens"])
	Stil.SP = AktionsKnopf.DP * 1.04 * Stil.schriftfaktor
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start()
	for i in 3:
		await process_frame
	var kf: Variant = p.fight
	var ui: Variant = kf.ui
	Engine.time_scale = 8.0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 20000 and (kf.busy or kf.playing or not kf.beats.is_empty() or kf.ring_open or kf.mars.current().side != "PARTY"):
		await process_frame
	Engine.time_scale = 1.0
	var f: Variant = kf.mars.current()
	f.handlungen = []
	for sprache in 2:     # deutsch wählbar, englisch grau
		ui.lang = sprache
		for s: String in ids:
			await _druck(kf, ui, f, s, sprache, sprache == 1)
	ui.lang = 0
	await _kurz(kf, ui, f)
	print("KOENNENTIPPS %d Fehler" % fehler)
	quit(1 if fehler else 0)


## jede Handlung und jeder Zauber hat beide Sätze, wörtlich wie in der Quelle
func _quelle(ids: Array) -> void:
	var doku := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/STORY-BRS-KOENNEN.md"))
	pruefe(doku != "", "Quelle fehlt")
	var texte: Dictionary = Sprache.texte.get("koennen", {})
	for s: String in ids:
		var e: Dictionary = texte.get(s, {})
		pruefe(String(e.get("de", "")) != "" and String(e.get("en", "")) != "", "%s ohne Satz" % s)
		var zeile := ""
		for z: String in doku.split("\n"):
			if z.begins_with("- `[%s]`" % String(e.get("marke", "?"))):
				zeile = z
		var name: Array = Mars.HANDLUNG_NAME.get(s, Mars.ZAUBER_NAME.get(s))
		pruefe(zeile.contains("%s / %s" % name) and zeile.contains(": %s / EN: %s" % [e.get("de"), e.get("en")]), "%s nicht wörtlich wie die Quelle" % s)
		pruefe(bool(e.get("entwurf", false)) == (s in VERBORGEN), "%s verborgen: %s" % [s, e.get("entwurf", false)])


func _druck(kf: Variant, ui: Variant, f: Variant, s: String, sprache: int, grau: bool) -> void:
	f.zauber = [s]     # moves(): die Liste zeigt genau diese
	f.sp = 99
	f.uses[s] = 1
	ui._set_pick("main")
	ui._set_pick("skills")
	for i in 3:
		await process_frame
	var name: String = (Mars.HANDLUNG_NAME.get(s, Mars.ZAUBER_NAME.get(s)) as Array)[sprache]
	var b := _knopf(ui, name)
	if b == null:
		pruefe(false, "%s: kein Knopf „%s“" % [s, name])
		return
	b.disabled = grau
	ui.tip_schliessen()
	var vorher := [f.sp, f.uses.duplicate(), f.hp, f.naechster, f.schildwall]
	var c := b.get_global_rect().get_center()
	_touch(c, true)
	await create_timer(DRUCK_S).timeout
	_touch(c, false)
	for i in 3:
		await process_frame
	var wo := "%s %s%s" % [s, ["deutsch", "englisch"][sprache], " grau" if grau else ""]
	if s in VERBORGEN:
		pruefe(not ui.tip_offen, "%s: verborgener Satz steht da" % wo)
		return
	pruefe(ui.tip.visible and ui.tip.text == String(Sprache.texte["koennen"][s][["de", "en"][sprache]]), "%s: Satz fehlt (offen %s: %s)" % [wo, ui.tip_offen, ui.tip.text])
	pruefe(ui.pick == "skills" and not kf.busy and vorher == [f.sp, f.uses, f.hp, f.naechster, f.schildwall], "%s: langes Drücken löst aus (%s)" % [wo, ui.pick])
	var r: Rect2 = ui.tip.get_global_rect()
	pruefe(not ui.tip_rollt and ui.tip.get_visible_line_count() == ui.tip.get_line_count() and ui.tip.get_minimum_size().y <= r.size.y + 0.5
		and root.get_visible_rect().encloses(r), "%s: Satz läuft über (%s)" % [wo, r])


## grau: kurz tippen nennt den Grund (K1-018, Chef 31.12., 18:26), wegziehen zeigt nichts; beides löst nichts aus
func _kurz(kf: Variant, ui: Variant, f: Variant) -> void:
	for weg: bool in [false, true]:
		f.zauber = ["H_SCHILDWALL"]
		ui._set_pick("main")
		ui._set_pick("skills")
		for i in 3:
			await process_frame
		var b := _knopf(ui, "Schildwall")
		b.disabled = true
		ui.tip_schliessen()
		var c := b.get_global_rect().get_center()
		_touch(c, true)
		await process_frame
		if weg:
			var d := InputEventScreenDrag.new()
			d.position = c - Vector2(0, 600)
			root.push_input(d, true)
		else:
			_touch(c, false)
		await create_timer(DRUCK_S).timeout
		if weg:
			pruefe(not ui.tip_offen, "grau, weggezogen: Satz steht da")
		else:
			pruefe(ui.tip_offen and ui.tip.text == String(Sprache.texte["kerben"]["grund.kein_freund"]["de"]), "grau, kurz getippt: Grund fehlt (offen %s: %s)" % [ui.tip_offen, ui.tip.text])
		_touch(c - Vector2(0, 600) if weg else c, false)
		await process_frame
		pruefe(ui.pick == "skills" and not kf.busy, "grau: Tippen löst aus")
