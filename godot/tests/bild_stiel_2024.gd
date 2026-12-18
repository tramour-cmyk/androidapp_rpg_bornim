extends SceneTree
# Rheine 18.12. (stiel_2024): Grak im letzten Bild seiner Parade P2_ParryFront, von der Seite auf Hüfthöhe und genau von oben, je
# orthogonal. LOS=1: die Schicht Faustgriff ist in diesem Bild aus, wie vor de54e8d (current_animation leer, sie ließ los).
# Nur am Rechner, nicht in logik.txt. Aufruf:
#   [LOS=1] xvfb-run godot --path godot --rendering-method mobile --resolution 1000x1000 --fixed-fps 30 -s res://tests/bild_stiel_2024.gd
# Bilder: $AUS/seite.png, $AUS/oben.png

const Probe = preload("res://kampf/probe.gd")


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "GRAK"
	root.add_child(p)
	await process_frame
	p._start(2024)
	for i in 4:
		await process_frame
	var fig = null
	for f in p.fight.figures.values():
		if f.fighter.monster != null and String(f.fighter.monster.id) == "hobgoblin_captain":
			fig = f
	# die anderen Figuren aus dem Bild
	for f in p.fight.figures.values():
		if f != fig:
			f.visible = false
	fig.set_process(false)
	var sk: Skeleton3D = fig._find(fig.model, "Skeleton3D")
	var ap: AnimationPlayer = fig.anim
	ap.speed_scale = 0.0
	ap.play("P2_ParryFront", 0.0)
	var a := ap.get_animation("P2_ParryFront")
	ap.seek(a.length, true)
	await process_frame
	print("BILD2024 nach dem Ende: current „%s“, assigned „%s“, Länge %.3f s" % [ap.current_animation, ap.assigned_animation, a.length])
	if OS.get_environment("LOS") != "":
		(sk.get_node("Faustgriff") as SkeletonModifier3D).active = false
	var mitte: Vector3 = fig.global_position + Vector3.UP * 1.0
	var aus := OS.get_environment("AUS")
	var vorn: Vector3 = -fig.model.global_transform.basis.z.normalized()
	var seite := vorn.cross(Vector3.UP).normalized()
	for paar in [["seite", Transform3D(Basis.looking_at(-seite, Vector3.UP), mitte + seite * 6.0)],
			["oben", Transform3D(Basis.looking_at(Vector3.DOWN, vorn), fig.global_position + Vector3.UP * 8.0)]]:
		var vp := SubViewport.new()
		vp.size = Vector2i(1000, 1000)
		vp.world_3d = root.get_viewport().world_3d
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var kc := Camera3D.new()
		kc.projection = Camera3D.PROJECTION_ORTHOGONAL
		kc.size = 3.0
		kc.far = 50.0
		vp.add_child(kc)
		root.add_child(vp)
		kc.global_transform = paar[1]
		kc.current = true
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("%s/%s.png" % [aus, paar[0]])
		vp.queue_free()
	quit(0)
