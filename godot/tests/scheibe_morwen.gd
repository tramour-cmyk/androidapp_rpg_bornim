extends SceneTree
# Xanthippe 09.12.: weiße Scheibe oben links bei Morwens Feuer (Tiefer Flüsterwald, 21/31, 23 Uhr). Je Bild die Helligkeit oben
# links; mit -- --suche: welche sichtbaren Dinge die Scheibe machen (einzeln aus).

var spiel

func _initialize() -> void:
	_lauf.call_deferred()

func hell() -> float:
	var img := root.get_texture().get_image()
	var s := 0.0
	for y in range(200, 240, 4):
		for x in range(10, 50, 4):
			s += img.get_pixel(x, y).get_luminance()
	return s / 100.0

func zaehle(n: int) -> int:
	var k := 0
	for i in n:
		await process_frame
		if hell() > 0.3:
			if k == 0: root.get_texture().get_image().save_png("user://scheibe_an.png")   # erstes Bild mit Scheibe
			k += 1
	return k

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 23 * 60
	if "--weg" in OS.get_cmdline_user_args():   # wie im Film film_nacht_43: erst Teich, Lichtung, Steinkreis, dann Morwen
		spiel.betrete("deep_forest", Vector2i(32, 30), "RIGHT")
		for i in 5: await process_frame
		for s in [[Vector2i(18, 20), "DOWN"], [Vector2i(8, 15), "DOWN"], [Vector2i(21, 31), "RIGHT"]]:
			spiel.held.setze(s[0], s[1])
			spiel.kamera.springe()
			for i in 90: await process_frame
	else:
		spiel.betrete("deep_forest", Vector2i(21, 31), "RIGHT")
		for i in 5: await process_frame
	if spiel.herde: spiel.herde.aus = true
	spiel.licht.ziel = 1.0
	spiel.licht.stelle(1.0)
	spiel._nacht(1.0)
	spiel.kamera.springe()
	for i in 10: await process_frame
	if "--ohne-nebel" in OS.get_cmdline_user_args() and spiel.nebel and spiel.nebel.flaeche: spiel.nebel.flaeche.visible = false
	var k: int = await zaehle(60)
	print("SCHEIBE hell %d von 60" % k)
	var bild := root.get_texture().get_image()
	bild.save_png("user://scheibe_morwen.png")
	print("SCHEIBE bild ", ProjectSettings.globalize_path("user://scheibe_morwen.png"))
	if "--halbieren" in OS.get_cmdline_user_args():   # Ding suchen durch Halbieren: eine Hälfte aus, Scheibe weg -> dort weiter
		var liste: Array = []
		var stapel: Array = [root]
		while not stapel.is_empty():
			var n: Node = stapel.pop_back()
			stapel.append_array(n.get_children())
			if n is GeometryInstance3D and (n as Node3D).is_visible_in_tree(): liste.append(n)
		while liste.size() > 1:
			var a := liste.slice(0, liste.size() / 2)
			for g in a: g.visible = false
			var ka: int = await zaehle(24)
			for g in a: g.visible = true
			var kb: int = await zaehle(12)
			print("SCHEIBE %d Dinge: erste Hälfte aus %d von 24, alle an %d von 12" % [liste.size(), ka, kb])
			liste = a if ka == 0 else liste.slice(liste.size() / 2)
		var g: Node3D = liste[0]
		print("SCHEIBE Verursacher ", g.get_path(), " ", g.get_class(), " ", g.global_position, " ", g.get("material_override"), " ", g.get("mesh"))
	if "--suche" in OS.get_cmdline_user_args():
		var kam: Camera3D = root.get_viewport().get_camera_3d()
		var liste: Array = []
		var stapel: Array = [root]
		while not stapel.is_empty():
			var n: Node = stapel.pop_back()
			stapel.append_array(n.get_children())
			if n is GeometryInstance3D and (n as Node3D).is_visible_in_tree(): liste.append(n)
		print("SCHEIBE kamera ", kam.global_position, " ", liste.size(), " Dinge")
		for g in liste:
			g.visible = false
			var k2: int = await zaehle(20)
			g.visible = true
			var k3: int = await zaehle(10)   # Gegenprobe: mit dem Ding wieder da?
			if k2 == 0 and k3 > 0:
				print("SCHEIBE weg ohne ", g.get_path(), " ", g.get_class(), " ", (g as Node3D).global_position)
	print("SCHEIBE fertig")
	quit(0)
