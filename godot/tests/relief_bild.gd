extends SceneTree
# Ludwig 10.12. (Relief im Figuren-Shader): Belegbilder alt gegen neu, Held (Mensch, Jägerkind) und eine Dorfperson im Dorf, mittags,
# Spielkamera und nah. Alt mit RELIEF=0 in der Umgebung (skripte/relief.gd).
# Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 1080x2340 -s res://tests/relief_bild.gd -- --aus=<ordner> --art=alt|neu [--person=bram]
var aus := "/tmp"
var art := "neu"
var wer := "bram"

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--art="): art = a.substr(6)
		if a.begins_with("--person="): wer = a.substr(9)
	_lauf.call_deferred()

func knips(n: String) -> void:
	await RenderingServer.frame_post_draw
	var p := "%s/%s_%s.png" % [aus, n, art]
	root.get_texture().get_image().save_png(p)
	print("RELIEFBILD ", p)
	print("RELIEFMESS %s %s: Zeichenaufrufe %d, Dreiecke %d, Texturen %.1f MB" % [n, art, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0])

func still(n: Node) -> void:
	n.set_process(false)
	n.set_physics_process(false)
	var ap := Gebiet.finde(n, "AnimationPlayer") as AnimationPlayer
	if ap:
		ap.speed_scale = 0.0
		ap.play("Stehen", 0.0)
		ap.seek(0.4, true)

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("RELIEFBILD ohne Kaufmodelle"); quit(0); return
	DirAccess.make_dir_recursive_absolute(aus)
	Hauptmenue.vorspann_gezeigt = true
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var b := BrsHeld.neu("Mensch", "Jägerkind")
	b.ausstatten()
	spiel.held.neu_figur({"herkunft": "Jägerkind", "volk": "HUMAN", "aussehen": HeldFigur.vorgabe("Jägerkind", "m", "HUMAN"), "ausruestung": b.ausruestung})
	for i in 5: await process_frame
	spiel.held.global_position += Vector3(-1.0, 0.0, 2.0)   # wie bild_2131: freies Pflaster, nichts davor
	spiel.held.rotation.y = 0.0
	still(spiel.held)
	var k: Kamera = spiel.kamera
	k.springe()
	for i in 8: await process_frame
	await knips("held")
	k.nah = true
	k.zoom = Kamera.NAH
	k.gieren_ziel = 0.0
	k.springe()
	for i in 8: await process_frame
	await knips("held_nah")
	for p in spiel.leute.get_children():
		if not (p is Leute) or String(p.daten.get("id", "")) != wer: continue
		still(p)
		p.rotation.y = 0.0
		spiel.held.global_position = p.global_position + Vector3(0.9, 0.0, 0.0)
		k.springe()
		for i in 8: await process_frame
		await knips("person_nah")
	quit(0)
