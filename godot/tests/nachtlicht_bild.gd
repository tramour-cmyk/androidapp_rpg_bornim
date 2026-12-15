extends SceneTree
# Nachtlicht (Chef 15.12., 21:50 „102“): Bilder nachts in Bornim aus der Spielkamera, wie im Spiel (Held, Leiste, Nebel aus).
# Kein Test in den Läufen, nur Werkzeug am Rechner. Aufruf im Ordner godot:
#   xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 \
#   -s res://tests/nachtlicht_bild.gd -- --aus=<ordner>
const STELLEN := [["markt", Vector2i(12, 13)], ["haeuser_nord", Vector2i(7, 7)], ["haeuser_sued", Vector2i(5, 21)]]
var spiel

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var aus := "/tmp"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
	DirAccess.make_dir_recursive_absolute(aus)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	Testmodus.alles_sichtbar = true
	for s in STELLEN:
		spiel.kampf_laeuft = true
		spiel.zustand.minuten = 23 * 60
		spiel.betrete("village", s[1], "UP")
		await create_timer(1.5).timeout
		spiel.licht.ziel = 1.0
		spiel.licht.stelle(1.0)
		spiel._nacht(1.0)
		spiel.kamera.springe()
		await create_timer(2.5).timeout
		print("NACHTLICHT ", s[0], " Lampen ", spiel.gebiet.lampen.size(), " Fenster ", spiel.gebiet.get("fenster_lichter").size() if spiel.gebiet.get("fenster_lichter") != null else -1)
		await spiel.knips("%s/%s.png" % [aus, s[0]])
	quit(0)
