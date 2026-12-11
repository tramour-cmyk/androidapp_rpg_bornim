# Richard 11.12. (Kampfort flüssig, A56 Build 319: ohne ferne Bäume 32 → 18 ms): ferne Bäume echt gegen Kulisse im selben Augenblick.
# Run: VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1080x2340x24" godot --rendering-driver vulkan
#      --rendering-method mobile --path godot --resolution 1080x2340 -s res://tests/kulisse_bild.gd -- --ordner=<ordner>
extends SceneTree

const Probe = preload("res://kampf/probe.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var ordner := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ordner="): ordner = a.substr(9)
	root.size = Vector2i(1080, 2340)
	await process_frame
	seed(7)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "KROGG"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	kf.messpause = true
	while kf.verhuellt or kf.playing:
		await process_frame
	for i in 30:
		await process_frame
	if kf._kulisse == null:
		print("KULISSE fehlt")
		quit(1)
		return
	var echt := func(an: bool) -> void:
		kf._kulisse.visible = not an
		for f: MeshInstance3D in kf._fernen: f.visible = an
		if an: kf.cam.cull_mask |= kf.KULISSE_EBENE
		else: kf.cam.cull_mask &= ~kf.KULISSE_EBENE
	# Linse wie im Kampf: Grundstellung, ganz aufgezogen (rand_z 0,8), Schlag-Zoom (1,5-fach auf Krogg), Ruck (5 % seitlich)
	var base_size: float = kf.base_size
	var base_off: Vector2 = kf.base_off
	var feind: Vector2 = kf._near_of(kf.figures.values().filter(func(f: Node) -> bool: return f.fighter.side != "PARTY")[0].position)
	var lagen := {
		"grund": func() -> void: kf.cam.size = base_size; kf.cam.frustum_offset = base_off,
		"auf": func() -> void: kf.rand_z = 0.8; kf._rand_anwenden(),
		"zoom": func() -> void: kf.cam.size = base_size / 1.5; kf.cam.frustum_offset = feind + (base_off - feind) / 1.5,
		"ruck": func() -> void: kf.cam.size = base_size; kf.cam.frustum_offset = base_off + Vector2(base_size * 0.05, 0.0),
	}
	kf.set_process(false)     # die Linse bleibt, wie hier gesetzt (sonst führt _rand_kamera sie zwischen den Bildern zurück)
	for name: String in lagen:
		for paar: Array in [["echt", true], ["kulisse", false]]:
			(lagen[name] as Callable).call()
			echt.call(paar[1])
			for i in 3:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ordner.path_join("%s-%s.png" % [name, paar[0]]))
	kf.set_process(true)
	kf.rand_z = 1.0
	kf._rand_anwenden()
	# Kasten wächst (wie zu Beginn des Heldenzugs): rechnet die Kulisse neu?
	var vorher: int = kf.kulisse_mal
	kf._fit_camera()
	for i in 10:
		await RenderingServer.frame_post_draw
	var nach_kasten: int = kf.kulisse_mal
	# Augenhöhe stark verändert: muss neu rechnen, und das Bild muss danach wieder stimmen
	kf._kulisse_stand.w += 1.0
	kf._fit_camera()
	for i in 10:
		await RenderingServer.frame_post_draw
	print("KULISSE gerechnet %d-mal, nach _fit_camera %d-mal, nach Höhenwechsel %d-mal" % [vorher, nach_kasten, kf.kulisse_mal])
	for paar: Array in [["echt", true], ["kulisse", false]]:
		echt.call(paar[1])
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ordner.path_join("neu-%s.png" % paar[0]))
	print("KULISSE Bilder in ", ordner)
	quit(0)
