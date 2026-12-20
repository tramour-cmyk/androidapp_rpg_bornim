extends Node3D

const OUT_DIR := "C:/Bornim/probe_umhang/frames_haertetest"
const PHASE_FRAMES := 72  # 3s × 4 phases = 12s (288 frames)

var actors: Array[Dictionary] = []
var anim_lib: AnimationLibrary
var cape_shader: Shader
var cam: Camera3D
var label: Label
var frame_idx := 0
var phase := -1
var total_frames := PHASE_FRAMES * 4
var sim_warmup := 0

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	cape_shader = load("res://cape_tusche.gdshader")
	_build_bornim_stage()
	_load_anim_lib()
	# Left = Wachmantel (mit Schild), Middle = Reise-Cape (mit Köcher), Right = Söldner (mit Schild)
	_spawn_variant("Wachmantel", "res://var_wache.glb", "res://var_wache.json", "res://textures/tex_wache_schiefer.png", Vector3(1.25, 0.0, 0.0), false)
	_spawn_variant("Reise-Cape", "res://var_reise.glb", "res://var_reise.json", "res://textures/tex_reise_moor.png", Vector3(0.0, 0.0, 0.0), true)
	_spawn_variant("Soeldner", "res://var_soeldner.glb", "res://var_soeldner.json", "res://textures/tex_soeldner_rost.png", Vector3(-1.25, 0.0, 0.0), false)
	_setup_hud()
	_set_phase(0)
	print("HAERTETEST_READY actors=", actors.size())

func _build_bornim_stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.045, 0.055, 0.082)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.11, 0.14, 0.22)
	env.ambient_light_energy = 0.72
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var torch_pos := Vector3(-2.35, 1.85, -1.65)
	var torch_orb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.085
	sm.height = 0.17
	torch_orb.mesh = sm
	var emat := StandardMaterial3D.new()
	emat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	emat.albedo_color = Color(1.0, 0.70, 0.30)
	torch_orb.material_override = emat
	torch_orb.position = torch_pos
	add_child(torch_orb)

	var torch_light := OmniLight3D.new()
	torch_light.position = torch_pos
	torch_light.light_color = Color(1.0, 0.68, 0.34)
	torch_light.light_energy = 6.2
	torch_light.omni_range = 10.5
	torch_light.shadow_enabled = true
	add_child(torch_light)

	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.45, 0.56, 0.80)
	moon.light_energy = 0.55
	moon.rotation_degrees = Vector3(-35, -135, 0)
	add_child(moon)

	var fm := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(22, 22)
	fm.mesh = pm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.11, 0.12, 0.145)
	fmat.roughness = 0.96
	fm.material_override = fmat
	add_child(fm)

	cam = Camera3D.new()
	cam.fov = 42.0
	cam.position = Vector3(0.45, 1.55, -3.70)
	add_child(cam)
	cam.look_at(Vector3(0.0, 1.00, 0.0), Vector3.UP)

func _load_anim_lib() -> void:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://UAL1_Standard.glb"), state)
	var anim_root := doc.generate_scene(state)
	var src_ap := _find_anim_player(anim_root)
	anim_lib = AnimationLibrary.new()
	for nm in src_ap.get_animation_list():
		var a: Animation = src_ap.get_animation(nm).duplicate()
		a.loop_mode = Animation.LOOP_NONE if String(nm) == "Death01" else Animation.LOOP_LINEAR
		anim_lib.add_animation(nm, a)
	anim_root.queue_free()

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for c in node.get_children():
		var r := _find_skeleton(c)
		if r != null:
			return r
	return null

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for c in node.get_children():
		var r := _find_anim_player(c)
		if r != null:
			return r
	return null

func _load_tex_direct(res_path: String) -> Texture2D:
	var img := Image.load_from_file(ProjectSettings.globalize_path(res_path))
	return ImageTexture.create_from_image(img)

func _apply_cape_materials(node: Node, tex: Texture2D, leather_tint: Color) -> void:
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
			sm.set_shader_parameter("tint", leather_tint)
			node.material_override = sm
		elif nm.contains("Cape_Spange"):
			var bm := StandardMaterial3D.new()
			bm.albedo_color = Color(0.62, 0.48, 0.25)
			bm.metallic = 0.85
			bm.roughness = 0.35
			node.material_override = bm
	for c in node.get_children():
		_apply_cape_materials(c, tex, leather_tint)

func _style_shield(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var n: int = mi.mesh.get_surface_count()
		for i in range(n):
			var mat := StandardMaterial3D.new()
			if i == 0:
				mat.albedo_color = Color(0.32, 0.20, 0.11)
				mat.roughness = 0.90
			elif i == 1:
				mat.albedo_color = Color(0.24, 0.26, 0.30)
				mat.metallic = 0.72
				mat.roughness = 0.50
			else:
				mat.albedo_color = Color(0.18, 0.12, 0.08)
				mat.roughness = 0.92
			mi.set_surface_override_material(i, mat)
	for c in node.get_children():
		_style_shield(c)

func _build_quiver() -> Node3D:
	# Clean placeholder medieval leather quiver + 5 fletched arrow shafts (same back-attachment layer as shield)
	var q := Node3D.new()
	var body := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.062
	cyl.bottom_radius = 0.044
	cyl.height = 0.46
	body.mesh = cyl
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color(0.22, 0.13, 0.08)
	lmat.roughness = 0.90
	body.material_override = lmat
	q.add_child(body)

	var rim := MeshInstance3D.new()
	var rcyl := CylinderMesh.new()
	rcyl.top_radius = 0.068
	rcyl.bottom_radius = 0.066
	rcyl.height = 0.05
	rim.mesh = rcyl
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.10, 0.07, 0.05)
	rmat.roughness = 0.85
	rim.material_override = rmat
	rim.position = Vector3(0.0, 0.21, 0.0)
	q.add_child(rim)

	for i in range(5):
		var ang := float(i) * TAU / 5.0
		var arrow := MeshInstance3D.new()
		var acyl := CylinderMesh.new()
		acyl.top_radius = 0.006
		acyl.bottom_radius = 0.006
		acyl.height = 0.20
		arrow.mesh = acyl
		var amat := StandardMaterial3D.new()
		amat.albedo_color = Color(0.55, 0.42, 0.28)
		amat.roughness = 0.85
		arrow.material_override = amat
		arrow.position = Vector3(cos(ang) * 0.026, 0.30 + (i % 2) * 0.02, sin(ang) * 0.026)
		q.add_child(arrow)

		var fletch := MeshInstance3D.new()
		var fbox := BoxMesh.new()
		fbox.size = Vector3(0.024, 0.055, 0.005)
		fletch.mesh = fbox
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = Color(0.62, 0.56, 0.44)
		fmat.roughness = 0.95
		fletch.material_override = fmat
		fletch.position = arrow.position + Vector3(0, 0.075, 0)
		fletch.rotation_degrees.y = float(i) * 37.0
		q.add_child(fletch)
	return q

func _make_plane_basis_for_normal(target_n: Vector3) -> Basis:
	var y_axis := target_n.normalized()
	var ref := Vector3.RIGHT if abs(y_axis.dot(Vector3.RIGHT)) < 0.9 else Vector3.UP
	var z_axis := ref.cross(y_axis).normalized()
	var x_axis := y_axis.cross(z_axis).normalized()
	return Basis(x_axis, y_axis, z_axis)

func _spawn_variant(title: String, glb_path: String, json_path: String, tex_path: String, pos: Vector3, use_quiver: bool) -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path(glb_path), state)
	var root: Node3D = doc.generate_scene(state)
	root.position = pos
	add_child(root)

	var tex := _load_tex_direct(tex_path)
	_apply_cape_materials(root, tex, Color(0.75, 0.68, 0.60))

	var skel := _find_skeleton(root)
	var ap := AnimationPlayer.new()
	root.add_child(ap)
	ap.add_animation_library("", anim_lib)
	ap.root_node = NodePath("..")

	var s3_idx := skel.find_bone("spine_03")
	var s3_pose := skel.get_bone_global_pose(s3_idx)
	var sh_sc: float = float(meta["shield_scale"])
	var sh_z: float = float(meta["shield_target_z"]) - 0.032

	var att := BoneAttachment3D.new()
	att.bone_name = "spine_03"
	skel.add_child(att)
	var holder := Node3D.new()
	att.add_child(holder)

	if use_quiver:
		var q := _build_quiver()
		holder.add_child(q)
		var q_local := s3_pose.affine_inverse() * Transform3D(Basis.IDENTITY, Vector3(0.06, float(meta["shield_target_y"]) + 0.02, sh_z + 0.005))
		holder.position = q_local.origin
		holder.basis = s3_pose.basis.inverse() * Basis.from_euler(Vector3(deg_to_rad(-6.0), 0.0, deg_to_rad(-28.0)))
	else:
		var sh_doc := GLTFDocument.new()
		var sh_state := GLTFState.new()
		sh_doc.append_from_file(ProjectSettings.globalize_path("res://schild.glb"), sh_state)
		var sh_scene := sh_doc.generate_scene(sh_state)
		_style_shield(sh_scene)
		sh_scene.scale = Vector3(sh_sc, sh_sc, sh_sc)
		holder.add_child(sh_scene)
		var local_t := s3_pose.affine_inverse() * Transform3D(Basis.IDENTITY, Vector3(0.0, float(meta["shield_target_y"]), sh_z))
		holder.position = local_t.origin
		holder.basis = s3_pose.basis.inverse() * Basis.from_euler(Vector3(deg_to_rad(-3.0), 0.0, deg_to_rad(180.0)))

	# Single non-overlapping SpringBoneSimulator3D (02..04 free, shield/quiver barrier on spine_03, floor + deep pelvis plane)
	var sp_z: float = sh_z + 0.048 * sh_sc
	var sp := SpringBoneSimulator3D.new()
	sp.name = "CapeSpring"
	skel.add_child(sp)
	for spec in [["pelvis", 0.075, 0.16], ["spine_01", 0.065, 0.14], ["thigh_l", 0.075, 0.30], ["thigh_r", 0.075, 0.30]]:
		if skel.find_bone(spec[0]) >= 0:
			var cap := SpringBoneCollisionCapsule3D.new()
			cap.bone_name = spec[0]
			cap.radius = spec[1]
			cap.height = spec[2]
			sp.add_child(cap)

	var sp_plane := SpringBoneCollisionPlane3D.new()
	sp_plane.bone_name = "spine_03"
	var sw := Transform3D(_make_plane_basis_for_normal(Vector3(0, 0, +1)), Vector3(0, float(meta["shield_target_y"]), sp_z))
	var sl := s3_pose.affine_inverse() * sw
	sp_plane.position_offset = sl.origin
	sp_plane.rotation_offset = sl.basis.get_rotation_quaternion()
	sp.add_child(sp_plane)

	var p_idx := skel.find_bone("pelvis")
	if p_idx >= 0:
		var hp := SpringBoneCollisionPlane3D.new()
		hp.bone_name = "pelvis"
		var p_pose := skel.get_bone_global_pose(p_idx)
		var hw := Transform3D(_make_plane_basis_for_normal(Vector3(0, 0, -1)), Vector3(0, p_pose.origin.y, float(meta["hip_plane_z"]) + 0.075))
		var hl := p_pose.affine_inverse() * hw
		hp.position_offset = hl.origin
		hp.rotation_offset = hl.basis.get_rotation_quaternion()
		sp.add_child(hp)

	var root_idx := skel.find_bone("root")
	if root_idx >= 0:
		var fp := SpringBoneCollisionPlane3D.new()
		fp.bone_name = "root"
		var r_pose := skel.get_bone_global_pose(root_idx)
		var fw := Transform3D(_make_plane_basis_for_normal(Vector3.UP), Vector3(0, 0.03, 0))
		var fl := r_pose.affine_inverse() * fw
		fp.position_offset = fl.origin
		fp.rotation_offset = fl.basis.get_rotation_quaternion()
		sp.add_child(fp)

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

	actors.append({"title": title, "root": root, "ap": ap, "spring": sp})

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
	for a in actors:
		var ap: AnimationPlayer = a["ap"]
		if p == 0:
			ap.play("Sword_Attack")
		elif p == 1:
			ap.play("Death01")
		elif p == 2:
			# Play Death01 backwards to test smooth standing back up!
			ap.play_backwards("Death01")
		else:
			ap.play("Walk_Loop")
	if p == 0:
		label.text = "1/4 Schwertschlag | L: Wache (Schild) · M: Reise (Koecher) · R: Soeldner (Schild)"
	elif p == 1:
		label.text = "2/4 Hinfallen | L: Wache (Schild) · M: Reise (Koecher) · R: Soeldner (Schild)"
	elif p == 2:
		label.text = "3/4 Aufstehen | L: Wache (Schild) · M: Reise (Koecher) · R: Soeldner (Schild)"
	else:
		label.text = "4/4 Gehen danach | L: Wache (Schild) · M: Reise (Koecher) · R: Soeldner (Schild)"

func _process(_delta: float) -> void:
	if sim_warmup < 6:
		sim_warmup += 1
		return
	if frame_idx >= total_frames:
		print("HAERTETEST_DONE frames=", frame_idx)
		get_tree().quit(0)
		return

	var cur_phase := frame_idx / PHASE_FRAMES
	if cur_phase != phase:
		_set_phase(cur_phase)

	if cur_phase == 0:
		cam.position = Vector3(0.95, 1.52, -3.55)
		cam.look_at(Vector3(0.0, 1.00, 0.0), Vector3.UP)
	elif cur_phase == 1:
		cam.position = Vector3(0.0, 2.85, -3.35)
		cam.look_at(Vector3(0.0, 0.35, -0.25), Vector3.UP)
	elif cur_phase == 2:
		cam.position = Vector3(0.55, 2.35, -3.45)
		cam.look_at(Vector3(0.0, 0.70, -0.15), Vector3.UP)
	else:
		cam.position = Vector3(0.0, 1.52, -3.55)
		cam.look_at(Vector3(0.0, 1.00, 0.0), Vector3.UP)

	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/frame_%04d.png" % [OUT_DIR, frame_idx])
	frame_idx += 1
