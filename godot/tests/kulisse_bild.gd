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
	for paar: Array in [["echt", true], ["kulisse", false]]:
		echt.call(paar[1])
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ordner.path_join(paar[0] + ".png"))
	print("KULISSE Bilder in ", ordner)
	quit(0)
