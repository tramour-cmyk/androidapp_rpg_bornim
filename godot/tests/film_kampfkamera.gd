# Kampfkamera nah und weit (Thread Martin, Chef 14.12., 13:50), Film zur Vorlage (kein Test): Probekampf Held gegen Wölfe am Kampfort
# PLATZ (Standard felsen). Erst weit (Spielerzug), Tipp auf einen Wolf, zweiter Tipp: der Held greift an (Kamera nah), die Wölfe beißen
# (nah), dann ist der Spieler wieder dran (weit). Teil 2: vorher dreht der Spieler mit einem Finger und kneift mit zwei (DREHEN=0 ohne);
# bei Handlungen dreht die Kamera selbst auf einen freien Blick. Druckt KK-Zeilen (Zoom der Nahlinse je halbe Sekunde) und SCHNITT-Zeilen.
# Aufruf im Ordner godot wie film_draufsicht_6.gd (--resolution 540x1170 --fixed-fps 30 --write-movie x.avi -s res://tests/film_kampfkamera.gd)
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
	print("KKFILM Tipp %s bei %.1f s (%d|%d), Vorschau %s, busy %s" % [was, n / FPS, int(p.x), int(p.y), kf.ui.kerbe.vs.marke, kf.busy])


func _knopf(anfang: String) -> void:
	for x in kf.ui.find_children("*", "Button", true, false):
		var b := x as Button
		if b.is_visible_in_tree() and not b.disabled and b.text.begins_with(anfang):
			kreise.append([b.get_global_rect().get_center(), n])
			await _warte(4)
			b.pressed.emit()
			print("KKFILM Knopf %s bei %.1f s" % [anfang, n / FPS])
			return
	print("KKFILM FEHLER: Knopf %s fehlt" % anfang)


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
	p._start(int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 7)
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
	print("SCHNITT A %.1f" % (n / FPS))
	await _warte(int(1.0 * FPS))
	var kb = kf.ui.kerbe
	var m = kf.mars
	# Teil 2: im Zug des Spielers dreht ein Finger die Kamera (wischen), zwei Finger kneifen; Spur als Kreise
	if OS.get_environment("DREHEN") != "0":
		var st: Vector2 = kf.scene_rect().get_center()
		var tw := InputEventScreenTouch.new()
		tw.position = st
		tw.pressed = true
		root.push_input(tw, true)
		var a := st
		for k in 45:
			var b: Vector2 = st + Vector2(-140.0 * sin(PI * k / 44.0), 0)
			var dg := InputEventScreenDrag.new()
			dg.position = b
			dg.relative = b - a
			root.push_input(dg, true)
			a = b
			if k % 3 == 0:
				kreise.append([b, n])
			await _warte(1)
		var t2: InputEventScreenTouch = tw.duplicate()
		t2.position = a
		t2.pressed = false
		root.push_input(t2, true)
		print("KKFILM gewischt bis %.1f s, Winkel %.1f" % [n / FPS, kf.dreh_spieler])
		await _warte(int(0.5 * FPS))
		var f0 := st + Vector2(-110, 0)
		var f1 := st + Vector2(110, 0)
		for i in 2:
			var t := InputEventScreenTouch.new()
			t.index = i
			t.position = [f0, f1][i]
			t.pressed = true
			root.push_input(t, true)
		for k in 20:
			var r := 110.0 - 3.0 * (k + 1)
			for i in 2:
				var dg := InputEventScreenDrag.new()
				dg.index = i
				dg.position = st + Vector2(r * (1 if i == 1 else -1), 0).rotated(deg_to_rad(-2.0 * (k + 1)))
				root.push_input(dg, true)
				if k % 4 == 0:
					kreise.append([dg.position, n])
			await _warte(1)
		for i in 2:
			var t := InputEventScreenTouch.new()
			t.index = i
			t.position = st
			t.pressed = false
			root.push_input(t, true)
		print("KKFILM gekniffen bis %.1f s, Zoom %.2f, Winkel %.1f" % [n / FPS, kf.spieler_z, kf.dreh_spieler])
		while not kf.kamera_ruht():
			await _warte(1)
		await _warte(int(0.6 * FPS))
	for zug in int(OS.get_environment("ZUEGE") if OS.get_environment("ZUEGE") != "" else "2"):
		var woelfe: Array = m.gk.gegner().filter(func(x) -> bool: return x.standing())
		if woelfe.is_empty():
			break
		var held: Vector2 = m.arena_punkte.get(f.id)
		woelfe.sort_custom(func(a, b) -> bool: return held.distance_to(m.arena_punkte.get(a.id)) < held.distance_to(m.arena_punkte.get(b.id)))
		var w = woelfe[0]
		await _tipp(kb._mitte_mass(w)[0], "Wolf " + w.id)
		await _warte(int(0.8 * FPS))
		await _tipp(kb._mitte_mass(w)[0], "Wolf, zweiter Tipp")
		print("SCHNITT Angriff %d %.1f" % [zug, n / FPS])
		for i in int(40 * FPS):
			await _warte(1)
			if i % 15 == 0:
				print("KK %.1f s Zoom %.2f Winkel %.1f Fokus %s busy %s" % [n / FPS, kf.fokus_z, kf.dreh_jetzt, kf.fokus, kf.busy])
			if not kf.busy and not kf.playing and kf.beats.is_empty() and kb.waehlender() != null:
				break
		f = kb.waehlender()
		print("SCHNITT Spielerzug %d %.1f" % [zug, n / FPS])
		for i in int(2.0 * FPS):
			await _warte(1)
			if i % 15 == 0:
				print("KK %.1f s Zoom %.2f Winkel %.1f Fokus %s busy %s" % [n / FPS, kf.fokus_z, kf.dreh_jetzt, kf.fokus, kf.busy])
		if f == null:
			break
	print("SCHNITT Ende %.1f" % (n / FPS))
	quit(0)
