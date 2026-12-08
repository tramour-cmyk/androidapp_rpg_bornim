extends SceneTree
# 4.1/4.5 Ladebild je Ort (Chef 07.12., 20:39–20:44; Weg Chef 08.12., 09:32 über Sokrates: in Godot ohne Bildschirm aus der Spielwelt,
# Tusche des Spiels): knipst Ansichten aus der Spielwelt auf Augenhöhe mit freier Kamera (Perspektive), ohne Held und Knöpfe.
# Die Ansichten stehen in einer JSON-Datei (Liste): {"name", "ort", "kachel": [x, y], "auge": [x, h, z], "blick": [x, h, z],
# "fov", "minuten"}; auge und blick in Kacheln (x, z) und Metern (h).
# Aufruf im Ordner godot: xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 1080x1200 \
#   -s res://tests/ladebild_probe.gd -- --ansichten=<datei.json> --aus=<ordner>

var spiel


func _initialize() -> void: _lauf.call_deferred()


func _lauf() -> void:
	var datei := ""
	var aus := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ansichten="): datei = a.substr(12)
		if a.begins_with("--aus="): aus = a.substr(6)
	DirAccess.make_dir_recursive_absolute(aus)
	var ansichten: Array = JSON.parse_string(FileAccess.get_file_as_string(datei))
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	for v in ansichten:
		spiel.zustand.minuten = int(v.get("minuten", 23 * 60))
		var k: Array = v["kachel"]
		spiel.betrete(String(v["ort"]), Vector2i(int(k[0]), int(k[1])), String(v.get("richtung", "UP")))
		await create_timer(1.5).timeout
		for c in spiel.find_children("*", "CanvasLayer", true, false): c.visible = false
		spiel.held.visible = false
		var nacht: float = 1.0 - spiel.tageslicht(spiel.zustand.minuten)
		spiel.licht.ziel = nacht
		spiel.licht.stelle(nacht)
		var kam: Camera3D = spiel.kamera
		kam.ziel = null
		kam.projection = Camera3D.PROJECTION_PERSPECTIVE
		kam.keep_aspect = Camera3D.KEEP_HEIGHT
		kam.fov = float(v.get("fov", 50.0))
		kam.near = 0.1
		kam.far = 200.0
		kam.size = float(v.get("breite_m", 6.0))   # Tusche: Bildbreite in Metern (zoomdick)
		var ts := Karte.TS
		var a: Array = v["auge"]
		var b: Array = v["blick"]
		kam.position = Vector3(float(a[0]) * ts, float(a[1]), float(a[2]) * ts)
		kam.look_at(Vector3(float(b[0]) * ts, float(b[1]), float(b[2]) * ts))
		await create_timer(2.5).timeout
		kam.position = Vector3(float(a[0]) * ts, float(a[1]), float(a[2]) * ts)
		kam.look_at(Vector3(float(b[0]) * ts, float(b[1]), float(b[2]) * ts))
		await process_frame
		await spiel.knips("%s/%s.png" % [aus, v["name"]])
	quit(0)
