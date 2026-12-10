extends SceneTree
# Viktor (Chef 09.12., 21:33: Zwerg, „Arme unendlich lang“): Belegbilder alt gegen neu in Handygröße.
#   menue_<art>.png: das Hauptmenü wie im Spiel (vier Helden, der Zwerg ist der dritte)
#   spiel_<art>.png, spiel_nah_<art>.png: der Held als Zwerg (Jägerkind, Mann) im Dorf, Spielkamera und nah, in „Stehen“
# Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/zwerg_arm_bild.gd -- --aus=<ordner> --art=alt|neu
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
	print("ZWERGBILD ", p)

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("ZWERGBILD ohne Kaufmodelle"); quit(0); return
	DirAccess.make_dir_recursive_absolute(aus)
	Hauptmenue.vorspann_gezeigt = true
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	for i in 25: await process_frame
	await knips("menue")
	hm.queue_free()
	for i in 3: await process_frame
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var b := BrsHeld.neu("Zwerg", "Jägerkind")
	b.ausstatten()
	spiel.held.neu_figur({"herkunft": "Jägerkind", "volk": "DWARF", "aussehen": HeldFigur.vorgabe("Jägerkind", "m", "DWARF"), "ausruestung": b.ausruestung})
	for i in 5: await process_frame
	spiel.held.global_position += Vector3(-1.0, 0.0, 2.0)   # wie bild_2131: freies Pflaster, nichts davor
	spiel.held.rotation.y = 0.0
	spiel.held.set_process(false)   # keine Ruhegeste im Bild: alt und neu in derselben Pose
	spiel.held.set_physics_process(false)
	var ap := Gebiet.finde(spiel.held, "AnimationPlayer") as AnimationPlayer
	if ap:
		ap.speed_scale = 0.0
		ap.play("Stehen", 0.0)
		ap.seek(0.4, true)
	var k: Kamera = spiel.kamera
	k.springe()
	for i in 8: await process_frame
	await knips("spiel")
	k.nah = true
	k.zoom = Kamera.NAH
	k.gieren_ziel = 0.0
	k.springe()
	for i in 8: await process_frame
	await knips("spiel_nah")
	quit(0)
