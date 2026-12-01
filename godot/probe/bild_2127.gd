extends SceneTree
# 2127 Beleg (Sokrates 30.11., 16:15): Spielbild Dorf, Mittag, Spielkamera nah, Handy 540x1170, Zauberlehrling W (Haar Schwarz) von hinten,
# daneben eine Fackel in der Sonne (Stiel: beleuchtetes Standardmaterial, fackel.gd). Legt <aus>/<name>.png ab; alt (main) gegen neu
# (dazu <name>-held.png ohne Fackel) setzt der Aufrufer zusammen. Werkzeug ohne Spielinhalt.
# Aufruf: xvfb-run -a godot --path godot --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 --fixed-fps 30
#   -s res://probe/bild_2127.gd -- --aus=<ordner> --name=<alt|neu>

func _initialize() -> void:
	_lauf.call_deferred()

func _bilder(n: int) -> void:
	for i in n: await process_frame

func _lauf() -> void:
	var aus := "/tmp"
	var nm := "bild"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--name="): nm = a.substr(7)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await _bilder(5)
	spiel.zustand.minuten = 12 * 60
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	if spiel.herde:
		spiel.herde.aus = true
		spiel.herde.process_mode = Node.PROCESS_MODE_DISABLED
	if spiel.held == null:
		print("BILD2127 FEHLER kein Held")
		quit(1)
		return
	spiel.werte = BrsHeld.fuer_spiel("Test", "Mensch", "Zauberlehrling")
	var a := HeldFigur.vorgabe("Zauberlehrling", "w", "HUMAN")
	a["haarfarbe"] = HeldFigur.haar_nummer("HUMAN", ["Schwarz"])
	spiel.zustand.aussehen = a
	var h = spiel.held
	h.neu_figur(spiel.figur_wahl())
	h.setze(Vector2i(19, 15), "UP")
	spiel.kamera.nah = true
	spiel.kamera.zoom = spiel.kamera.NAH
	spiel.kamera.springe()
	await _bilder(10)
	var ap := Gebiet.finde(h, "AnimationPlayer") as AnimationPlayer
	if ap and ap.current_animation != "":
		ap.seek(0.0, true)
		ap.pause()
	h.process_mode = Node.PROCESS_MODE_DISABLED
	# Prüfer 16:56 (2127-Ü9): erst der Held ohne Fackel (Haar nur in der Sonne), dann mit Fackel
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s-held.png" % [aus, nm])
	# Fackel rechts neben dem Helden, schräg in den Boden gesteckt (Stiel 42 cm, dreifach, damit er im Bild lesbar ist)
	var f := Fackel.new()
	Fackel.teile(f)
	root.add_child(f)
	f.global_position = h.global_position + Vector3(0.45, 0.45, 0.0)
	f.scale = Vector3.ONE * 3.0
	f.rotation = Vector3(0.0, 0.0, -0.35)
	await _bilder(20)
	if DisplayServer.get_name() == "headless":   # Trockenlauf ohne Bild
		print("BILD2127 trocken gut")
		quit(0)
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var p := "%s/%s.png" % [aus, nm]
	img.save_png(p)
	print("BILD2127 %s %s %s" % [p, RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name()])
	quit(0)
