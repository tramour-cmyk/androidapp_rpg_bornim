extends SceneTree
# Viktor (Sokrates 09.12., 22:00: Borin auf den richtigen Zwergenkörper): Belegbild alt gegen neu. Borin am Tisch der Schenke wie im
# Spiel (spiel.tscn, Spielshader), Spielkamera und nah; Aufbau wie film_sitzen_758.gd.
# Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/borin_zwerg_bild.gd -- --aus=<ordner> --art=alt|neu
var aus := "/tmp"
var art := "neu"

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--art="): art = a.substr(6)
	_lauf.call_deferred()

func knips(n: String) -> void:
	await RenderingServer.frame_post_draw
	var p := "%s/%s_%s.png" % [aus, n, art]
	root.get_texture().get_image().save_png(p)
	print("BORINBILD ", p)

func _lauf() -> void:
	DirAccess.make_dir_recursive_absolute(aus)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.ui.mess.visible = false
	spiel.ui.oben.visible = false
	spiel.ui.leiste.visible = false
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	spiel.zustand.setze(Geschichte.INTRO_DONE)
	spiel.szene.clear()
	spiel.betrete("inn", Vector2i(2, 6), "RIGHT")
	for i in 30: await process_frame
	spiel.szene.clear()
	spiel.ui.sage([])
	spiel.ui.textfeld.visible = false
	var borin = null
	for l in spiel.leute_liste():
		if String(l.daten.get("id", "")) == "borin": borin = l
	if borin == null or borin.anim == null:
		print("BORINBILD kein Borin"); quit(1); return
	var sk := Gebiet.finde(borin, "Skeleton3D") as Skeleton3D
	print("BORINBILD Modell %s, Kopf %.2f m ueber dem Boden, sitzt %s" % [Gebiet.finde(borin, "AnimationPlayer").get_parent().get_meta("tracht", "-"), sk.to_global(sk.get_bone_global_pose(sk.find_bone("Head")).origin).y, not borin.sitzt.is_empty()])
	var k: Kamera = spiel.kamera
	k.ziel = borin
	k.springe()
	for i in 20: await process_frame
	await knips("borin")
	k.nah = true
	k.zoom = Kamera.NAH
	k.springe()
	for i in 20: await process_frame
	await knips("borin_nah")
	for g in [90, 180, 270]:   # ringsum: Haltung aus allen Blickrichtungen (Signatur und Leben)
		k.gieren_ziel = Kamera.NORD + g
		k.springe()
		for i in 20: await process_frame
		await knips("borin_nah_%d" % g)
	quit(0)
