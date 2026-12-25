extends SceneTree
# Mainz 23.12. (568 A, Bello 21:50: Zwerg-Korrektur, Beleg aus dem echten Spiel): Seitenbild des Helden im Moment „Hand am Ding“
# (hand_s, daten/sammeln.json) beim Pflücken und beim Aufheben, im Spiel (spiel.tscn, Flüsterwald, Mittag), Kraut auf der Kachel davor.
# Ohne Gebietskarte (am Rechner) steht an der Stelle des Krauts ein Ersatz seiner Größe auf einer Bodenplatte.
# Eigene Kamera quer zum Helden (rechts, auf der Seite der greifenden Hand), in Hüfthöhe; je Bewegung <BILD>-<Bewegung>.png. Umgebung: VOLK (Vorgabe DWARF), G (m/w), BILD.
# Aufruf im Ordner godot, mit Kaufmodellen und Fenster: godot --path . --resolution 900x900 --fixed-fps 30 -s res://tests/bild_sammeln_hand_568.gd
var spiel

func _initialize() -> void: _lauf.call_deferred()

func kraut_mit(ohne: Array) -> Vector2i:
	var k: Karte = spiel.karte
	for y in k.hoehe:
		for x in range(2, k.breite - 2):
			var t := Vector2i(x, y)
			if t in ohne or not spiel.kraut_da(t): continue
			var frei := true
			for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1)]:
				if not k.begehbar(t + d) or spiel.kraut_da(t + d) or not k.ausgang(t + d).is_empty(): frei = false
			if frei and k.begehbar(t): return t
	return Vector2i(-1, -1)

func _lauf() -> void:
	var volk := OS.get_environment("VOLK") if OS.get_environment("VOLK") != "" else "DWARF"
	var g := OS.get_environment("G") if OS.get_environment("G") != "" else "m"
	var praefix := OS.get_environment("BILD") if OS.get_environment("BILD") != "" else "hand568"
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	spiel.betrete("forest", Vector2i(12, 25), "LEFT")
	var bh := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(volk)), "Jägerkind")
	bh.ausstatten()
	spiel.held.neu_figur({"herkunft": "Jägerkind", "volk": volk, "aussehen": HeldFigur.vorgabe("Jägerkind", g, volk), "ausruestung": bh.ausruestung})
	if spiel.herde:
		spiel.herde.aus = true
		for st in spiel.herde.liste.duplicate(): st.visible = false
		spiel.herde.liste.clear()
	for i in 60: await process_frame
	var ui_teil = spiel.get("ui")
	if ui_teil: ui_teil.visible = false
	var liste: Array = spiel.sammel_daten()["arten"]["kraut"]["bewegungen"]
	var genutzt := []
	for j in liste.size():
		var kr := kraut_mit(genutzt)
		genutzt.append(kr)
		if kr.x < 0:
			print("BILD568 FEHLER kein Kraut"); quit(1); return
		spiel.held.setze(kr + Vector2i(1, 0), "LEFT")
		for i in 20: await process_frame
		var bw: Dictionary = spiel.sammel_wahl(liste, spiel.held.hat_bewegung, spiel.sammel_zug)
		var n := String(bw.get("name", ""))
		var kp: Vector3 = spiel.gebiet.to_global(spiel.gebiet.kraut_lage(kr))
		if not spiel.gebiet.kraeuter.has(kr):   # ohne Gebietskarte (am Rechner): Ersatz in Größe des Krauts (dorf.py Plant_7: 38 x 30 cm)
			var ers := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = 0.19; cy.bottom_radius = 0.05; cy.height = 0.30
			ers.mesh = cy
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.25, 0.5, 0.2, 0.6)
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ers.material_override = mat
			spiel.add_child(ers)
			ers.global_position = kp + Vector3(0, 0.15, 0)
			var boden := MeshInstance3D.new()
			var pl := PlaneMesh.new()
			pl.size = Vector2(3, 3)
			boden.mesh = pl
			spiel.add_child(boden)
			boden.global_position = Vector3(kp.x, 0.0, kp.z)
		spiel._aktion()
		var an: AnimationPlayer = spiel.held.anim
		for i in 600:
			await process_frame
			if an.current_animation == n and an.current_animation_position >= float(bw.get("hand_s", 0.0)): break
		an.pause()
		var h: Node3D = spiel.held
		var quer := -h.global_basis.x.normalized()   # rechts des Helden, auf der Seite der greifenden Hand
		var mitte := (h.global_position + kp) * 0.5 + Vector3(0, 0.4, 0)
		var kam := Camera3D.new()
		kam.fov = 30.0
		spiel.add_child(kam)
		kam.global_position = mitte + quer * 4.2 + Vector3(0, 0.2, 0)
		kam.look_at(mitte)
		kam.make_current()
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var pfad := "%s-%s.png" % [praefix, n]
		root.get_texture().get_image().save_png(pfad)
		print("BILD568 %s %s %s Bild %s, Kraut bei %s, Held bei %s" % [volk, g, n, pfad, kp, h.global_position])
		kam.queue_free()
		an.play()
		for i in 120:
			await process_frame
			if not spiel.held.sammelt(): break
	quit(0)
