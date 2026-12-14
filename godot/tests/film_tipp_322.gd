# 322.6 Film zur Vorlage (kein Test): Probekampf am Kampfort PLATZ (Standard felsen), echte Tipps mit Kreis, normale 3D-Sicht.
# Zug 1: Tipp auf einen Platz im Bild (Vorschau), zweiter Tipp: der Held geht. Danach, wenn die Wölfe eng stehen: Tipp nacheinander auf
# jeden Wolf im Bild (die Markierung springt mit), dann dasselbe in der Draufsicht. Druckt SCHNITT-Zeilen (Sekunde) für den Zusammenschnitt.
# Aufruf wie film_draufsicht_6.gd.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const FPS := 30.0

var kf: Variant
var n := 0
var kreise: Array = []     # [Bildpunkt, Bild]
var deck: Control
var _ring_seit := -1


func _initialize() -> void:
	_lauf.call_deferred()


func _warte(k: int) -> void:
	for i in k:
		await process_frame
		n += 1
		_ring()
		if deck != null:
			deck.queue_redraw()


func _ring() -> void:
	if kf != null and kf.ring_open:
		if _ring_seit < 0:
			_ring_seit = n
		elif n - _ring_seit >= int(kf.RING_MS * kf.ring_faktor / 1000.0 * FPS):
			kf._answer_ring(Mars.GOOD)
	else:
		_ring_seit = -1


func _tipp(p: Vector2, was: String) -> void:
	kreise.append([p, n])
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = p
	ev.pressed = true
	ev.device = 0
	kf.ui._scene_input(ev)
	await _warte(3)
	var ev2 := ev.duplicate()
	ev2.pressed = false
	kf.ui._scene_input(ev2)
	print("FILM322 Tipp %s bei %.1f s (%d|%d), Vorschau %s, busy %s" % [was, n / FPS, int(p.x), int(p.y), kf.ui.kerbe.vs.marke, kf.busy])


func _knopf(anfang: String) -> void:
	for x in kf.ui.find_children("*", "Button", true, false):
		var b := x as Button
		if b.is_visible_in_tree() and not b.disabled and b.text.begins_with(anfang):
			kreise.append([b.get_global_rect().get_center(), n])
			await _warte(4)
			b.pressed.emit()
			print("FILM322 Knopf %s bei %.1f s" % [anfang, n / FPS])
			return
	print("FILM322 FEHLER: Knopf %s fehlt" % anfang)


func _bis_wahl() -> Variant:
	for i in int(40 * FPS):
		await _warte(1)
		var f = kf.ui.kerbe.waehlender()
		if f != null and not kf.busy and not kf.playing and kf.beats.is_empty():
			return f
	return null


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(540, 1170))
	root.size = Vector2i(540, 1170)
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.ohne_soeldner = true
	p.foe = "WOLVES"
	if OS.get_environment("PLATZ") == "":
		OS.set_environment("PLATZ", "felsen")
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	kf = p.fight
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	var cl := CanvasLayer.new()
	cl.layer = 120
	deck = Control.new()
	deck.set_anchors_preset(Control.PRESET_FULL_RECT)
	deck.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deck.draw.connect(func() -> void:
		for k: Array in kreise:
			var a: float = float(n - int(k[1])) / (0.7 * FPS)
			if a < 1.0:
				deck.draw_arc(k[0], 22.0 + 10.0 * a, 0, TAU, 40, Color(1, 1, 1, 0.8 * (1.0 - a)), 3.0, true))
	cl.add_child(deck)
	root.add_child(cl)
	while kf.verhuellt:
		await _warte(1)
	var f = await _bis_wahl()
	kf.ui.tip_schliessen()
	await _warte(int(0.5 * FPS))
	var kb = kf.ui.kerbe
	var m = kf.mars
	# Zug 1: Platz im Bild, ein Stück auf die Wölfe zu
	var held: Vector2 = m.arena_punkte.get(f.id)
	var mitte := Vector2.ZERO
	var woelfe: Array = m.gk.gegner().filter(func(x) -> bool: return x.standing())
	for w in woelfe:
		mitte += m.arena_punkte.get(w.id) / woelfe.size()
	var hin: Vector2 = held + (mitte - held).normalized() * float(OS.get_environment("SCHRITT") if OS.get_environment("SCHRITT") != "" else "1.5")
	print("SCHNITT A %.1f" % (n / FPS))
	await _tipp(kb.vs.bild_von(hin), "Platz")
	await _warte(int(1.5 * FPS))
	await _tipp(kb.vs.bild_von(hin), "Platz, zweiter Tipp")
	print("SCHNITT B %.1f" % (n / FPS))
	await _warte(int(2.5 * FPS))
	print("SCHNITT C %.1f" % (n / FPS))
	# die Wölfe rücken heran; im nächsten Zug des Helden stehen sie eng (Probe mit Saat 7)
	for zug in 1:
		f = await _bis_wahl()
		if f == null:
			print("FILM322 FEHLER: keine Wahl")
			quit(1)
			return
		woelfe = m.gk.gegner().filter(func(x) -> bool: return x.standing())
		var eng := 0
		for w in woelfe:
			for x in woelfe:
				if x != w and kb._trifft_figur(x, kb._mitte_mass(w)[0]):
					eng += 1
		var ab := []
		for w in woelfe:
			ab.append("%s %s" % [w.id, m.arena_punkte.get(w.id)])
		print("FILM322 Zug %d: Held %s, Wölfe %s, eng %d" % [zug, m.arena_punkte.get(f.id), ab, eng])
		if eng == 0:
			print("FILM322 FEHLER: Wölfe stehen nicht eng")
	print("SCHNITT D %.1f" % (n / FPS))
	await _warte(int(0.6 * FPS))
	for w in woelfe:
		await _tipp(kb._mitte_mass(w)[0], "Wolf " + w.id)
		await _warte(int(1.0 * FPS))
	await _tipp(kf.ui.karte_rect.get_center(), "Draufsicht")
	await _warte(int(1.0 * FPS))
	for w in woelfe:
		await _tipp(kb._mitte_mass(w)[0], "Karte Wolf " + w.id)
		await _warte(int(1.0 * FPS))
	await _warte(int(0.5 * FPS))
	print("SCHNITT E %.1f" % (n / FPS))
	quit(0)
