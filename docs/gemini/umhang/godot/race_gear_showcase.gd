extends Node3D

const OUT_DIR := "C:/Bornim/probe_umhang/frames_voelker_ausruestung"
const PHASE_FRAMES := 72  # 3s × 3 phases = 9s (216 frames)

var actors: Array[Dictionary] = []
var anim_lib: AnimationLibrary
var cape_shader: Shader
var cam: Camera3D
var label: Label
var frame_idx := 0
var phase := -1
var total_frames := PHASE_FRAMES * 3
var sim_warmup := 0

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	cape_shader = load("res://cape_tusche.gdshader")
	_build_stage()
	_load_anim_lib()
	# Links (+X von +Z aus gesehen ist -X! Kamera vorne bei +Z -> links ist -X):
	_spawn_race("Ork", "res://gear_ork.glb", "res://gear_ork.json", "res://textures/tex_soeldner_rost.png", Vector3(1.30, 0.0, 0.0))
	_spawn_race("Frau", "res://gear_frau.glb", "res://gear_frau.json", "res://textures/tex_reise_moor.png", Vector3(0.0, 0.0, 0.0))
	_spawn_race("Zwerg", "res://gear_zwerg.glb", "res://gear_zwerg.json", "res://textures/tex_wache_schiefer.png", Vector3(-1.30, 0.0, 0.0))
	_setup_hud()
	_set_phase(0)
	print("RACE_GEAR_READY actors=", actors.size())

func _build_stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.055, 0.068, 0.095)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.18, 0.21, 0.30)
	env.ambient_light_energy = 0.90
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	for p in [Vector3(2.8, 2.2, 2.6), Vector3(-2.6, 2.0, -2.2)]:
		var orb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.08; sm.height = 0.16
		orb.mesh = sm
		var emat := StandardMaterial3D.new()
		emat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		emat.albedo_color = Color(1.0, 0.72, 0.35)
		orb.material_override = emat
		orb.position = p
		add_child(orb)

		var l := OmniLight3D.new()
		l.position = p
		l.light_color = Color(1.0, 0.72, 0.42)
		l.light_energy = 6.2
		l.omni_range = 13.0
		l.shadow_enabled = true
		add_child(l)

	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.55, 0.66, 0.92)
	moon.light_energy = 0.75
	moon.rotation_degrees = Vector3(-35, -135, 0)
	add_child(moon)

	var fm := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(24, 24)
	fm.mesh = pm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.12, 0.13, 0.16)
	fmat.roughness = 0.95
	fm.material_override = fmat
	add_child(fm)

	cam = Camera3D.new()
	cam.fov = 40.0
	cam.position = Vector3(0.0, 1.38, 4.30)
	add_child(cam)
	cam.look_at(Vector3(0.0, 0.98, 0.0), Vector3.UP)

func _load_anim_lib() -> void:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://UAL1_Standard.glb"), state)
	var anim_root := doc.generate_scene(state)
	var src_ap := _find_anim_player(anim_root)
	anim_lib = AnimationLibrary.new()
	for nm in src_ap.get_animation_list():
		var a: Animation = src_ap.get_animation(nm).duplicate()
		a.loop_mode = Animation.LOOP_LINEAR
		anim_lib.add_animation(nm, a)
	anim_root.queue_free()

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D: return node
	for c in node.get_children():
		var r := _find_skeleton(c)
		if r != null: return r
	return null

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node
	for c in node.get_children():
		var r := _find_anim_player(c)
		if r != null: return r
	return null

func _apply_materials(node: Node, tex: Texture2D) -> void:
	if node is MeshInstance3D:
		var nm := node.name
		if nm.contains("Cape_Ruecken"):
			var sm := ShaderMaterial.new()
			sm.shader = cape_shader
			sm.set_shader_parameter("albedo_tex", tex)
			sm.set_shader_parameter("tint", Color(1, 1, 1, 1))
			node.material_override = sm
		elif nm.contains("Cape_Kragen"):
			var sm := ShaderMaterial.new()
			sm.shader = cape_shader
			sm.set_shader_parameter("albedo_tex", tex)
			sm.set_shader_parameter("tint", Color(0.75, 0.68, 0.60))
			node.material_override = sm
		elif nm.contains("Cape_Spange") or nm.contains("Fibel") or nm.contains("Niet") or nm.contains("Taschenknopf") or nm.contains("Flaschenhals"):
			var bm := StandardMaterial3D.new()
			bm.albedo_color = Color(0.68, 0.52, 0.26)
			bm.metallic = 0.86; bm.roughness = 0.34
			node.material_override = bm
		elif nm.contains("Riemen") or nm.contains("Brustband") or nm.contains("Guerteltasche") or nm.contains("Taschenklappe") or nm.contains("Schlaufe"):
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(0.24, 0.14, 0.08)
			lm.roughness = 0.88
			node.material_override = lm
		elif nm.contains("Trinkschlauch"):
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(0.32, 0.20, 0.11)
			fm.roughness = 0.82
			node.material_override = fm
		elif nm.contains("Korken"):
			var km := StandardMaterial3D.new()
			km.albedo_color = Color(0.56, 0.42, 0.25)
			km.roughness = 0.94
			node.material_override = km
	for c in node.get_children():
		_apply_materials(c, tex)

func _spawn_race(title: String, glb_path: String, _json_path: String, tex_path: String, pos: Vector3) -> void:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path(glb_path), state)
	var root: Node3D = doc.generate_scene(state)
	root.position = pos
	add_child(root)

	var img := Image.load_from_file(ProjectSettings.globalize_path(tex_path))
	_apply_materials(root, ImageTexture.create_from_image(img))

	var skel := _find_skeleton(root)
	var ap := AnimationPlayer.new()
	root.add_child(ap)
	ap.add_animation_library("", anim_lib)
	ap.root_node = NodePath("..")

	var sp := SpringBoneSimulator3D.new()
	sp.name = "CapeSpring"
	skel.add_child(sp)
	for spec in [["pelvis", 0.075, 0.16], ["spine_01", 0.065, 0.14], ["thigh_l", 0.075, 0.30], ["thigh_r", 0.075, 0.30]]:
		if skel.find_bone(spec[0]) >= 0:
			var cap := SpringBoneCollisionCapsule3D.new()
			cap.bone_name = spec[0]; cap.radius = spec[1]; cap.height = spec[2]
			sp.add_child(cap)
	var chains := [["cape_l_02", "cape_l_04"], ["cape_m_02", "cape_m_04"], ["cape_r_02", "cape_r_04"]]
	sp.setting_count = chains.size()
	for i in range(chains.size()):
		sp.set_root_bone_name(i, chains[i][0])
		sp.set_end_bone_name(i, chains[i][1])
		sp.set_extend_end_bone(i, true)
		sp.set_end_bone_length(i, 0.12)
		sp.set_stiffness(i, 0.92)
		sp.set_drag(i, 0.52)
		sp.set_gravity(i, 0.20)
		sp.set_gravity_direction(i, Vector3(0, -1.0, 0.0))
		sp.set_radius(i, 0.015)
		sp.set_enable_all_child_collisions(i, true)

	actors.append({"title": title, "ap": ap, "sp": sp})

func _setup_hud() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	label = Label.new()
	label.position = Vector2(18, 14)
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80))
	cl.add_child(label)

func _set_phase(p: int) -> void:
	phase = p
	var anim := "Idle_Loop" if p == 0 else "Walk_Loop"
	for a in actors:
		(a["ap"] as AnimationPlayer).play(anim)
	if p == 0:
		label.text = "1/3 Vorne (Brustfibel + Riemen + Guertel) | L: Zwerg · M: Frau · R: Ork"
	elif p == 1:
		label.text = "2/3 Schraege Seite (Gehen, Arm-Kollisionscheck) | L: Zwerg · M: Frau · R: Ork"
	else:
		label.text = "3/3 Hinten (Gehen, Cape-Sitz) | L: Zwerg · M: Frau · R: Ork"

func _process(_delta: float) -> void:
	if sim_warmup < 6:
		sim_warmup += 1
		return
	if frame_idx >= total_frames:
		print("RACE_GEAR_DONE frames=", frame_idx)
		get_tree().quit(0)
		return

	var cur_phase := frame_idx / PHASE_FRAMES
	if cur_phase != phase:
		_set_phase(cur_phase)

	if cur_phase == 0:
		cam.position = Vector3(0.0, 1.38, 4.30)
		cam.look_at(Vector3(0.0, 0.98, 0.0), Vector3.UP)
	elif cur_phase == 1:
		var t := float(frame_idx - PHASE_FRAMES) / float(PHASE_FRAMES)
		var ang := 0.55 + t * 1.15
		cam.position = Vector3(sin(ang) * 4.55, 1.48, cos(ang) * 4.55)
		cam.look_at(Vector3(0.0, 0.98, 0.0), Vector3.UP)
	else:
		cam.position = Vector3(0.0, 1.52, -4.35)
		cam.look_at(Vector3(0.0, 0.96, 0.0), Vector3.UP)

	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/frame_%04d.png" % [OUT_DIR, frame_idx])
	frame_idx += 1
