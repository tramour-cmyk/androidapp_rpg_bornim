extends SceneTree
# Rudel auf der Karte: Film aus dem echten Spiel (spiel.tscn, Spielkamera, Spielshader), Flüsterwald am Tag. Teile: Wölfe streifen und
# wenden; Goblins gehen um einen Baum; Verweilen; Wölfe jagen den Helden. Der Weg des Anführers ist je Teil vorgegeben (Streuner.geh_gang),
# die Begleiter laufen von selbst; der Nebel ist aus (Testmenü „Sichtlinie aus“), damit man alles sieht. Zeilen RUDELFILM: von, bis (Bild).
#   godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 --fixed-fps 30 --write-movie x.avi -s res://probe/rudel_film.gd

var spiel
var schild: Label
var mitte := Node3D.new()
var folgt: Array = []

func _initialize() -> void: _lauf.call_deferred()

func _process(dt: float) -> bool:
	if spiel != null and not folgt.is_empty():
		var p := Vector3.ZERO
		for n in folgt: p += n.position
		mitte.position = mitte.position.lerp(p / folgt.size(), minf(1.0, dt * 4.0))
	return false

func warte(s: float) -> void:
	for i in int(s * 30.0): await process_frame

func _teil(name_: String, held: Vector2i, art: String, t: Vector2i, zoom: float) -> Streuner:
	schild.text = name_
	Herde.neues_spiel()
	Herde.bestand["forest"] = [{"art": art, "kachel": t, "heim": t, "blick": Vector2i(0, 1), "nr": 1, "begleiter": 2 if art == "wolf" else -1}]
	seed(3)
	spiel.betrete("forest", held, "DOWN")
	spiel.herde.zufall_rudel.seed = 5
	spiel.herde.zufall.seed = 5
	spiel.licht.ziel = 0.0      # heller Tag (mit Argumenten stellt das Spiel das Licht nicht nach der Uhr)
	spiel.licht.stelle(0.0)
	spiel.kamera.gieren_ziel = Kamera.NORD
	for n in ["mess", "oben", "leiste", "textfeld"]:
		if spiel.ui.get(n): spiel.ui.get(n).visible = false
	var s: Streuner = spiel.herde.liste[0]
	s.verweilen_bis = 1 << 40
	folgt = [s]
	mitte.position = s.position
	spiel.kamera.ziel = mitte
	spiel.kamera.zoom = zoom
	spiel.kamera.springe()
	await warte(1.5)
	return s

func _weg(a: Array) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for p in a: r.append(Vector2i(p[0], p[1]))
	return r

func _marke(was: String) -> void: print("RUDELFILM %s bild=%d" % [was, Engine.get_process_frames()])

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	spiel.add_child(mitte)
	var deck := CanvasLayer.new()
	deck.layer = 100
	schild = Label.new()
	schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	schild.offset_top = 60.0
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.add_theme_font_size_override("font_size", 28)
	schild.add_theme_constant_override("outline_size", 8)
	schild.add_theme_color_override("font_outline_color", Color.BLACK)
	deck.add_child(schild)
	root.add_child(deck)
	Testmodus.alles_sichtbar = true
	Herde.beachten_nicht = true
	spiel.zustand.minuten = 720
	# 1. Wölfe streifen und kehren um
	var s: Streuner = await _teil("Wolfsrudel streift und wendet", Vector2i(9, 21), "wolf", Vector2i(10, 25), 6.0)
	_marke("wolf_von")
	s.geh_gang(_weg([[10, 25], [9, 25], [8, 25], [7, 24]]), spiel.herde.jetzt, 672.0)
	await warte(3.3)
	s.geh_gang(_weg([[7, 24], [8, 24], [9, 24], [10, 24]]), spiel.herde.jetzt, 672.0)
	await warte(3.0)
	_marke("wolf_bis")
	# 2. Goblins um einen Baum
	s = await _teil("Goblins gehen um einen Baum", Vector2i(9, 20), "goblin", Vector2i(6, 18), 6.0)
	_marke("goblin_von")
	s.geh_gang(_weg([[6, 18], [6, 19], [6, 20], [6, 21], [5, 22], [4, 22]]), spiel.herde.jetzt, 672.0)
	await warte(4.8)
	_marke("goblin_bis")
	# 3. Jagd
	s = await _teil("Wolfsrudel jagt", Vector2i(8, 20), "wolf", Vector2i(6, 18), 7.0)
	spiel.held.position = spiel.karte.kachel_pos(Vector2i(8, 20))
	folgt = [s, spiel.held]
	Herde.beachten_nicht = false
	spiel.herde.frieden_bis = 0
	spiel.laufen_will = false
	_marke("jagd_von")
	print("RUDELFILM reichweite=%d kachel=%s schutz=%s" % [spiel.herde.reichweite(), spiel.held.kachel, spiel.herde.sicher(spiel.held.kachel)])
	await warte(0.6)
	spiel.held.richtung = Vector3(0, 0, 1)
	for i in 95:
		await process_frame
		if spiel.im_kampf: break
	_marke("jagd_bis")
	quit(0)
