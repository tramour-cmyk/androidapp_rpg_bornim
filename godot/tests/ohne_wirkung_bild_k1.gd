extends SceneTree
# Bildprobe zu ohne_wirkung_k1 (Release-Plan Block C), nicht im Bau: die Erschaffung mit dem Fenster zum Gedrückthalten.
# Aufruf im Ordner godot, im Fenster: OHNEWIRKUNG_AUS=<Ordner> godot --resolution 480x1040 --path . -s res://tests/ohne_wirkung_bild_k1.gd

func _initialize() -> void: _lauf.call_deferred()

func warte(n := 3) -> void:
	for i in n: await process_frame

func maus(p: Vector2, an: bool) -> void:
	var f := root.get_final_transform()
	if an:
		var h := InputEventMouseMotion.new(); h.position = f * p; h.global_position = f * p
		root.push_input(h)
	var t := InputEventScreenTouch.new()
	t.index = 0; t.position = f * p; t.pressed = an
	root.push_input(t)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT; e.pressed = an; e.position = f * p; e.global_position = f * p
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if an else 0
	root.push_input(e)

func feld(w: Node, t: String) -> Control:
	for l in w.find_children("Text", "Label", true, false):
		if (l as Label).text == t.to_upper().replace("ß", "SS"): return l.get_parent() as Control
	return null

func bild(name_: String) -> void:
	await warte(4)
	var aus := OS.get_environment("OHNEWIRKUNG_AUS")
	root.get_texture().get_image().save_png(aus.path_join(name_ + ".png"))
	print("BILD ", name_)

func halte(w: ErschaffungBrs, f: String, name_: String) -> void:
	var c := feld(w, ErschaffungBrs.fert_name(f))
	if c == null:
		print("FALSCH Feld fehlt: ", f); return
	w.rolle.ensure_control_visible(c)
	await warte(4)
	maus(c.get_global_rect().get_center(), true)
	await create_timer(Zeichenknopf.HALTEN + 0.3).timeout
	maus(c.get_global_rect().get_center(), false)
	await bild(name_)
	w.schliesse_erklaerung()
	await warte(3)

func _lauf() -> void:
	Sprache.setze("de")
	var w := ErschaffungBrs.new()
	root.add_child(w)
	await warte(8)
	w.herkunft_waehlen(BrsHeld.WANDERER)
	await warte(8)
	await halte(w, "Runenkunde", "1_runenkunde_markiert")
	await halte(w, "Schmieden", "2_schmieden_markiert")
	await halte(w, "Heilkunde", "3_heilkunde_wirkt")
	w.herkunft_waehlen("Schmiedelehrling")
	await warte(8)
	var h := feld(w, Sprache.t(ErschaffungBrs.HERKUNFT["Schmiedelehrling"]))
	if h != null: w.rolle.ensure_control_visible(h)
	await bild("4_schmiedelehrling_bergbau")
	# die Fertigkeiten der Herkunft sind einzeln zum Gedrückthalten: Bergbau zeigt seine Markierung
	var bg: Label = null
	for l in w.find_children("*", "Label", true, false):
		if (l as Label).text.begins_with(ErschaffungBrs.fert_name("Bergbau")) and (l as Label).mouse_filter != Control.MOUSE_FILTER_IGNORE: bg = l
	if bg == null:
		print("FALSCH Bergbau nicht haltbar")
	else:
		w.rolle.ensure_control_visible(bg)
		await warte(4)
		maus(bg.get_global_rect().get_center(), true)
		await create_timer(Zeichenknopf.HALTEN + 0.3).timeout
		maus(bg.get_global_rect().get_center(), false)
		await bild("5_bergbau_gehalten")
		w.schliesse_erklaerung()
	quit(0)
