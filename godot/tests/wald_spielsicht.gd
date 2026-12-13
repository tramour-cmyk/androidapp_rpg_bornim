extends SceneTree
# Richard 10.12. (Chef 20:26/20:27: Waldbäume und Tusche im Wald neu; erst prüfen, ob Rückschritt): knipst die Spielansicht (Kamera
# wie im Spiel, mit Held) an Stellen im Wald, bei Tag und Nacht, zum Vergleich mit den Ladebildern auf Augenhöhe.
# Aufruf im Ordner godot: xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 1080x2340 \
#   -s res://tests/wald_spielsicht.gd -- --aus=<ordner>
const STELLEN := [["hoehle", "forest", Vector2i(10, 2)], ["feuer", "forest", Vector2i(13, 11)], ["eingang", "forest", Vector2i(10, 29)],
	["teich", "forest", Vector2i(5, 14)], ["tief_ruine", "deep_forest", Vector2i(10, 10)]]
var spiel

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var aus := "/tmp/wald"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
	DirAccess.make_dir_recursive_absolute(aus)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	Testmodus.alles_sichtbar = true
	for s in STELLEN:
		for zeit in [[720, "tag"], [1380, "nacht"]]:
			spiel.zustand.minuten = zeit[0]
			spiel.betrete(s[1], s[2], "UP")
			await create_timer(1.5).timeout
			var nacht: float = 1.0 - spiel.tageslicht(spiel.zustand.minuten)
			spiel.licht.ziel = nacht
			spiel.licht.stelle(nacht)
			spiel._nacht(nacht)
			for c in spiel.find_children("*", "CanvasLayer", true, false): c.visible = false
			await create_timer(1.0).timeout
			root.get_texture().get_image().save_png("%s/%s_%s.png" % [aus, s[0], zeit[1]])
	quit(0)
