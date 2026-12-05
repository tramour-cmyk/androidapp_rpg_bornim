extends SceneTree
# 4.4.1 Bogen und Schild links: Rohbilder für das Blatt je Waffe. Unterwegs (HeldFigur, Stehen und Gehen) und im Kampf (Probe, Held und
# Söldner, Stehen und eine Kampfbewegung): Figur ganz von vorn und hinten, die linke Hand nah von vorn, außen und oben; andere Figuren und
# Kampfanzeige aus. Die Hand nach allen Schichten gelesen (skeleton_updated, R235); Spielskript angehalten (R236).
# xvfb-run godot --path godot --rendering-driver vulkan --rendering-method mobile -s res://tests/linke_hand_blatt_441.gd
#   WAFFE=shortbow HERKUNFT=Jägerkind KLASSE=ROGUE AUS=<ordner>
const Probe = preload("res://kampf/probe.gd")
var aus := OS.get_environment("AUS")
var waffe := OS.get_environment("WAFFE")
var cam: Camera3D

func _initialize() -> void: _lauf.call_deferred()

func _hand(sk: Skeleton3D) -> Vector3:
	var h := [Vector3.ZERO]
	var f := func(): h[0] = sk.global_transform * ((sk.get_bone_global_pose(sk.find_bone("hand_l")).origin + sk.get_bone_global_pose(sk.find_bone("middle_01_l")).origin) * 0.5)
	sk.skeleton_updated.connect(f)
	await process_frame
	await process_frame
	sk.skeleton_updated.disconnect(f)
	return h[0]

func _bild(name: String, ziel: Vector3, von: Vector3, fov: float) -> void:
	cam.fov = fov
	cam.global_position = ziel + von
	cam.look_at(ziel, Vector3.UP if absf(von.normalized().y) < 0.9 else Vector3.FORWARD)
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var p := aus.path_join(name + ".png")
	root.get_texture().get_image().save_png(p)
	print("BILD ", p)

func _serie(tag: String, m: Node3D, sk: Skeleton3D) -> void:
	var b := m.global_basis.orthonormalized()
	var vorn := (b * Vector3.BACK).normalized(); var links := (b * Vector3.RIGHT).normalized()
	var mitte := m.global_position + Vector3.UP * 0.9 * m.global_basis.get_scale().y
	await _bild(tag + "_vorn", mitte, vorn * 3.2 + Vector3.UP * 0.2, 40.0)
	await _bild(tag + "_hinten", mitte, -vorn * 3.2 + Vector3.UP * 0.2, 40.0)
	var h: Vector3 = await _hand(sk)
	await _bild(tag + "_hand_vorn", h, vorn * 0.55, 30.0)
	await _bild(tag + "_hand_aussen", h, links * 0.55, 30.0)
	await _bild(tag + "_hand_oben", h, Vector3.UP * 0.55 + vorn * 0.05, 30.0)

func _lauf() -> void:
	root.size = Vector2i(720, 720)
	DirAccess.make_dir_recursive_absolute(aus)
	var schild := waffe.contains("shield")
	var herkunft := OS.get_environment("HERKUNFT")
	# unterwegs
	var welt := Node3D.new(); root.add_child(welt)
	var licht := DirectionalLight3D.new(); welt.add_child(licht); licht.rotation_degrees = Vector3(-40, 30, 0)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.35, 0.33, 0.3)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	welt.add_child(env)
	cam = Camera3D.new(); welt.add_child(cam); cam.current = true
	var aus_r := {"OFF_HAND": {"base": waffe}, "MAIN_HAND": {"base": "longsword"}} if schild else {"MAIN_HAND": {"base": waffe}}
	var m := HeldFigur.baue({"herkunft": herkunft, "volk": "HUMAN", "aussehen": HeldFigur.vorgabe(herkunft), "ausruestung": aus_r}, [])
	if m == null:
		print("FEHLER ohne Held"); quit(1); return
	welt.add_child(m)
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	for bew in ["Stehen", "Gehen"]:
		ap.play(bew); await process_frame
		ap.seek(ap.get_animation(bew).length * 0.3, true); ap.pause()
		print("BEWEGUNG ", ap.assigned_animation)
		await _serie("unterwegs_" + bew.to_lower(), m, sk)
	welt.queue_free()
	await process_frame
	# Kampf
	for wer in ["hero", "merc"]:
		var p = Probe.new()
		p.hero_cls = OS.get_environment("KLASSE"); p.merc_cls = OS.get_environment("KLASSE"); p.foe = "WOLVES"
		root.add_child(p)
		await process_frame
		p._start(1)
		for i in 6: await process_frame
		var fig = p.fight.figures.get(wer)
		if fig.fighter.hero.get("main") != null: print("WAFFE ", wer, " ", fig.fighter.hero.main.id, " schild ", fig.fighter.hero.get("schild", ""))
		p.fight.ui.visible = false
		for id in p.fight.figures:
			if id != wer: p.fight.figures[id].visible = false
		fig.set_process(false); fig.set_physics_process(false)
		cam = Camera3D.new(); p.fight.add_child(cam); cam.current = true
		var fsk := fig._find(fig.model, "Skeleton3D") as Skeleton3D
		var kampfbew := ""
		for n in ["Hieb", "Schuss", "Abwehr"]:
			if fig.anim.has_animation(n): kampfbew = n; break
		for bew in ["Stehen", kampfbew]:
			if bew == "" or not fig.anim.has_animation(bew): continue
			fig.anim.play(bew); await process_frame
			fig.anim.seek(fig.anim.get_animation(bew).length * 0.45, true); fig.anim.pause()
			print("BEWEGUNG ", wer, " ", fig.anim.assigned_animation)
			await _serie("kampf_%s_%s" % [wer, bew.to_lower()], fig.model, fsk)
		p.queue_free()
		await process_frame
	quit(0)
