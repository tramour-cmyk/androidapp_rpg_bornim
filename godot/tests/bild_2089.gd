extends SceneTree
# 2089 Beleg: Standbild am Schlagbaum im Dorf mit offenem Kasten, Spiel ohne Argument „--x=y“ (wie film_staffel_4583), englisches
# Gerät. Vor 2089 englisch, danach deutsch. Mit Fenster (xvfb-run), 540 × 1170. Bild nach BILD2089_AUS (Vorgabe user://).
# Aufruf: im Ordner godot  LANG=en_US.UTF-8 xvfb-run -s "-screen 0 540x1170x24" godot --path . --rendering-driver opengl3
#   --resolution 540x1170 -s res://tests/bild_2089.gd -- --bild2089

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var aus := OS.get_environment("BILD2089_AUS")
	if aus == "": aus = OS.get_user_data_dir()
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	spiel.ui.mess.visible = false
	spiel.held.setze(Vector2i(17, 3), "UP")          # wie spiel.gd bilder(): vor dem Schlagbaum, Blick nach Norden
	spiel.held.richtung = Vector3(0, 0, -1)
	await create_timer(1.0).timeout
	spiel.held.richtung = Vector3.ZERO
	await create_timer(4.0).timeout   # Kasten schreibt zeichenweise; ganz ausgeschrieben
	await spiel.knips(aus + "/schlagbaum.png")
	var r: Rect2 = spiel.ui.textfeld.get_global_rect()
	print("BILD2089 Sprache %s Kasten %d %d %d %d" % [Sprache.aktiv(), r.position.x, r.position.y, r.size.x, r.size.y])
	quit()
