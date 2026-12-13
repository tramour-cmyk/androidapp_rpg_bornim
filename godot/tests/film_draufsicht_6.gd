# (6) Raum und Flucht Schritt 4, Film zur Vorlage (kein Test): Probekampf am Kampfort PLATZ (Standard felsen), echte Tipps mit Kreis.
# Zug 1: Schalter Draufsicht, Tipp auf einen Platz hinter dem Felsblock (Vorschau: Geist, Weg, Kosten), zweiter Tipp darauf: der Held
# geht. Zug 2: Tipp auf einen Wolf (Vorschau: Weg, markiertes Ziel), dann der Knopf „Bestätigen“: er greift an.
# Aufruf im Ordner godot (Renderer wie am Handy):
#   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a ~/godot/godot --path . --rendering-driver vulkan \
#     --rendering-method mobile --resolution 540x1170 --fixed-fps 30 --write-movie x.avi -s res://tests/film_draufsicht_6.gd
# Probe ohne Bild: --headless --fixed-fps 30 (druckt FILM6-Zeilen)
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
	print("FILM6 Tipp %s bei %.1f s (%d|%d), Vorschau %s, busy %s" % [was, n / FPS, int(p.x), int(p.y), kf.ui.kerbe.vs.marke, kf.busy])


func _knopf(anfang: String) -> void:
	for x in kf.ui.find_children("*", "Button", true, false):
		var b := x as Button
		if b.is_visible_in_tree() and not b.disabled and b.text.begins_with(anfang):
			kreise.append([b.get_global_rect().get_center(), n])
			await _warte(4)
			b.pressed.emit()
			print("FILM6 Knopf %s bei %.1f s" % [anfang, n / FPS])
			return
	print("FILM6 FEHLER: Knopf %s fehlt" % anfang)


func _bis_wahl() -> Variant:
	for i in int(40 * FPS):
		await _warte(1)
		var f = kf.ui.kerbe.waehlender()
		if f != null and not kf.busy and not kf.playing and kf.beats.is_empty():
			return f
	return null


func _lauf() -> void:
	root.size = Vector2i(540, 1170)
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.ohne_soeldner = true
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "WOLVES"
	if OS.get_environment("PLATZ") == "":
		OS.set_environment("PLATZ", "felsen")
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	kf = p.fight
	if kf == null:
		print("FILM6 FEHLER: kein Kampf")
		quit(1)
		return
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)     # Bildzeit: ein langsames Bild ist kein langes Drücken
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
	if f == null:
		print("FILM6 FEHLER: keine Wahl")
		quit(1)
		return
	await _warte(int(0.8 * FPS))
	kf.ui.tip_schliessen()
	await _warte(int(0.8 * FPS))
	var kb = kf.ui.kerbe
	# Zug 1: Draufsicht, Platz hinter dem Fels, zweiter Tipp
	await _tipp(kf.ui.karte_rect.get_center(), "Draufsicht")
	await _warte(int(1.2 * FPS))
	var hin := Vector2(0.1, -2.6)
	await _tipp(kb.vs.bild_von(hin), "Platz")
	await _warte(int(2.0 * FPS))
	await _tipp(kb.vs.bild_von(hin), "Platz, zweiter Tipp")
	f = await _bis_wahl()
	if f == null:
		print("FILM6 FEHLER: kein zweiter Zug")
		quit(1)
		return
	print("FILM6 Held steht bei %s (Soll nahe %s)" % [kf.mars.arena_punkte.get(f.id), hin])
	await _warte(int(1.0 * FPS))
	# Zug 2: in der normalen Sicht Tipp auf den nächsten Wolf, dann Bestätigen
	await _tipp(kf.ui.karte_rect.get_center(), "Draufsicht zu")
	await _warte(int(0.8 * FPS))
	var ziel = null
	for g in kf.mars.gk.gegner():
		if g.standing() and (ziel == null or kf.mars.arena_punkte.get(g.id, Vector2.ZERO).distance_to(hin) < kf.mars.arena_punkte.get(ziel.id, Vector2.ZERO).distance_to(hin)):
			ziel = g
	var fig = kf.figures[ziel.id]
	await _tipp(kf.ui._foot(fig) - Vector2(0, kf.ui._tall(fig) * 0.45), "Wolf")
	await _warte(int(2.0 * FPS))
	await _knopf("BESTÄTIGEN")
	await _warte(int(6.0 * FPS))
	print("FILM6 Ende bei %.1f s" % (n / FPS))
	quit(0)
