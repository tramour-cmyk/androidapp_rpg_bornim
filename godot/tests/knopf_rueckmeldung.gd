extends SceneTree
# Sichtbare Rückmeldung beim Drücken von Knöpfen im Spielmenü (Chef 27.12.: „… dann wäre es gut, wenn der mal die Farbe ändern
# würde, damit man weiß, dass man ihn erwischt hat. … Dauert ja manchmal doch ein bisschen, bis das Spiel reagiert.“).
# Vorher: der runde Zeichenknopf („Hauptmenü“, „Speichern“ im Reiter System) änderte beim Drücken keinen Bildpunkt; der Textknopf
# (Spielstaende.knopf, tippbar) zeigte den erhabenen Grund nur, solange der Finger lag.
# Ohne Bildschirm: (1) Zeichenknopf: gedrückt hell; nach dem Tipp hell im selben Bild und im nächsten, auch ein neu gebauter Knopf
# desselben Namens (das Menü baut nach jedem Tipp neu); nach gedrueckt_ms (intro.json knopf) wieder in Ruhe. (2) Textknopf: gedrückt
# erhabener Grund und helle Schrift; nach dem Tipp im selben und im nächsten Bild noch so, die Tat genau einmal; nach gedrueckt_ms in
# Ruhe; weggewischt (über 12 dp) sofort in Ruhe und keine Tat.
# Nicht geprüft: wie es aussieht (Bilder C:\Bornim\ergebnisse\knopf_rueckmeldung), die übrigen Knopfarten (Spielstaende.wahl, Reiter).
# Zeile „KNOPFRUECK n Fehler“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless -s res://tests/knopf_rueckmeldung.gd

var fehler := 0


func _initialize() -> void: _lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	if not ok:
		print("FEHLER ", was)
		fehler += 1


func _maus(p: Control, wo: Vector2, runter: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = runter
	e.position = wo
	e.global_position = p.global_position + wo
	p.gui_input.emit(e)


func _hell(p: PanelContainer) -> bool:
	return p.get_theme_stylebox("panel") is StyleBoxFlat and (p.get_child(0) as CanvasItem).modulate != Color.WHITE


func _lauf() -> void:
	var ms := float(Zwischenbild.daten().get("knopf", {}).get("gedrueckt_ms", 0))
	_pruef(ms > 0.0, "intro.json knopf.gedrueckt_ms fehlt oder ist null")
	# (1) Zeichenknopf
	var getan := [0]
	var zk := Zeichenknopf.new("Hauptmenü", null, "", func(): getan[0] += 1, func(_w, _e): pass, true, "MENU")
	root.add_child(zk)
	await process_frame
	if not zk.has_method("hell"):
		_pruef(false, "Zeichenknopf kennt keinen gedrückten Zustand")
	else:
		_pruef(not zk.hell(), "Zeichenknopf in Ruhe schon hell")
		zk.pressed.emit()
		_pruef(getan[0] == 1, "Zeichenknopf: Tat %d-mal statt einmal" % getan[0])
		_pruef(zk.hell() and zk._tinte() == Stil.BRIGHT, "Zeichenknopf nach dem Tipp nicht hell")
		await process_frame
		_pruef(zk.hell(), "Zeichenknopf im nächsten Bild nach dem Tipp nicht mehr hell")
		var neu := Zeichenknopf.new("Hauptmenü", null, "", func(): pass, func(_w, _e): pass, true, "MENU")
		var anderer := Zeichenknopf.new("Speichern", null, "", func(): pass, func(_w, _e): pass, true, "SAVE")
		root.add_child(neu); root.add_child(anderer)
		await process_frame
		_pruef(neu.hell(), "neu gebauter Zeichenknopf desselben Namens nicht hell")
		_pruef(not anderer.hell(), "ein anderer Zeichenknopf ist hell")
		# Gegenprüfung Gemini 27.12.: ein zweiter Knopf desselben Namens an anderer Stelle leuchtete mit
		var gleich := Zeichenknopf.new("Hauptmenü", null, "", func(): pass, func(_w, _e): pass, true, "MENU")
		root.add_child(gleich)
		gleich.position = zk.position + Vector2(0, 3 * maxf(zk.size.y, 1.0))
		await process_frame
		_pruef(neu.hell(), "neu gebauter Zeichenknopf desselben Namens an derselben Stelle nicht hell")
		_pruef(not gleich.hell(), "ein gleichnamiger Zeichenknopf an anderer Stelle leuchtet mit")
		gleich.queue_free()
		var aus := Zeichenknopf.new("Hauptmenü", null, "", func(): pass, func(_w, _e): pass, false, "MENU")
		root.add_child(aus)
		_pruef(not aus.hell(), "abgeschalteter Zeichenknopf ist hell")
		await create_timer(ms / 1000.0 + 0.15).timeout
		_pruef(not zk.hell() and not neu.hell() and zk._tinte() == Stil.GOLD, "Zeichenknopf nach %d ms noch hell" % int(ms))
		for k in [neu, anderer, aus]: k.queue_free()
	zk.queue_free()
	# (2) Textknopf
	getan[0] = 0
	var p := Spielstaende.knopf("neben", "Zurück", func(): getan[0] += 1, true)
	p.size = Vector2(400, 120)
	root.add_child(p)
	await process_frame
	var mitte := p.size / 2
	_pruef(not _hell(p), "Textknopf in Ruhe schon hell")
	_maus(p, mitte, true)
	_pruef(_hell(p), "Textknopf gedrückt: kein erhabener Grund oder Schrift nicht hell")
	_maus(p, mitte, false)
	_pruef(getan[0] == 1, "Textknopf: Tat %d-mal statt einmal" % getan[0])
	_pruef(_hell(p), "Textknopf nach dem Tipp nicht mehr hell")
	await process_frame
	_pruef(_hell(p), "Textknopf im nächsten Bild nach dem Tipp nicht mehr hell")
	await create_timer(ms / 1000.0 + 0.15).timeout
	_pruef(not _hell(p) and not (p.get_theme_stylebox("panel") is StyleBoxFlat), "Textknopf nach %d ms noch hell" % int(ms))
	# Gegenprüfung Gemini 27.12.: zweimal getippt binnen gedrueckt_ms, der Zeitgeber des ersten Tipps löschte das Hellsein des zweiten
	_maus(p, mitte, true)
	_maus(p, mitte, false)
	await create_timer(ms * 0.6 / 1000.0).timeout
	_maus(p, mitte, true)
	_maus(p, mitte, false)
	await create_timer(ms * 0.6 / 1000.0).timeout
	_pruef(_hell(p), "Textknopf: der zweite Tipp binnen %d ms ist vorzeitig nicht mehr hell" % int(ms))
	await create_timer(ms * 0.6 / 1000.0).timeout
	_pruef(not _hell(p), "Textknopf nach dem zweiten Tipp und %d ms noch hell" % int(ms))
	_pruef(getan[0] == 3, "Textknopf: Tat %d-mal statt dreimal" % getan[0])
	getan[0] = 1
	_maus(p, mitte, true)
	_maus(p, mitte + Vector2(0, 2 * Spielstaende.WISCH * Spielstaende.DP), false)
	_pruef(getan[0] == 1 and not _hell(p), "Textknopf weggewischt: Tat ausgelöst oder noch hell")
	p.queue_free()
	await process_frame
	print("KNOPFRUECK %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
