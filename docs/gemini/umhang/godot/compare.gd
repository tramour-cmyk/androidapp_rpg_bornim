extends Node3D

const OUT_DIR := "C:/Bornim/probe_umhang/frames_voelker_final"
const PHASE_FRAMES := 72  # 3s × 3 phases = 9s (216 frames)

var actors: Array[Dictionary] = []
var anim_lib: AnimationLibrary
var cam: Camera3D
var label: Label
var frame_idx := 0
var phase := -1
var total_frames := PHASE_FRAMES * 3
var sim_warmup := 0

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	_build_studio()
	_load_anim_lib()
	_spawn_actor("Zwerg", "res://cape_zwerg.glb", "res://cape_zwerg.json", Vector3(1.35, 0.0, 0.0))
	_spawn_actor("Frau", "res://cape_frau.glb", "res://cape_frau.json", Vector3(0.0, 0.0, 0.0))
	_spawn_actor("Ork", "res://cape_ork.glb", "res://cape_ork.json", Vector3(-1.35, 0.0, 0.0))
	_setup_hud()
	_set_phase(0)
	print("FINAL_READY actors=", actors.size())

func _build_studio() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.14, 0.16, 0.19)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.58, 0.60, 0.64)
	env.ambient_light_energy = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var key := DirectionalLight3D.new()
	key.light_energy = 1.65
	key.rotation_degrees = Vector3(-40, 148, 0)
	key.shadow_enabled = true
	add_child(key)

	var fill := DirectionalLight3D.new()
	fill.light_energy = 0.65
	fill.light_color = Color(0.84, 0.89, 1.0)
	fill.rotation_degrees = Vector3(-25, -45, 0)
	add_child(fill)

	var fm := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(22, 22)
	fm.mesh = pm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.22, 0.23, 0.25)
	fmat.roughness = 0.92
	fm.material_override = fmat
	add_child(fm)

	cam = Camera3D.new()
	cam.fov = 44.0
	cam.position = Vector3(0.0, 1.75, -4.35)
	add_child(cam)
	cam.look_at(Vector3(0.0, 0.95, 0.0), Vector3.UP)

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

func _tweak_cape_mat(node: Node) -> void:
	if node is MeshInstance3D and node.name.contains("Cape"):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.13, 0.095)
		mat.roughness = 0.94
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		node.material_override = mat
	for c in node.get_children():
		_tweak_cape_mat(c)

func _style_shield(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var n: int = mi.mesh.get_surface_count()
		for i in range(n):
			var mat := StandardMaterial3D.new()
			if i == 0:
				mat.albedo_color = Color(0.42, 0.26, 0.13)
				mat.roughness = 0.82
			elif i == 1:
				mat.albedo_color = Color(0.32, 0.35, 0.38)
				mat.metallic = 0.80
				mat.roughness = 0.42
			else:
				mat.albedo_color = Color(0.24, 0.16, 0.09)
				mat.roughness = 0.85
			mi.set_surface_override_material(i, mat)
	for c in node.get_children():
		_style_shield(c)

func _make_plane_basis_for_normal(target_n: Vector3) -> Basis:
	var y_axis := target_n.normalized()
	var ref := Vector3.RIGHT if abs(y_axis.dot(Vector3.RIGHT)) < 0.9 else Vector3.UP
	var z_axis := ref.cross(y_axis).normalized()
	var x_axis := y_axis.cross(z_axis).normalized()
	return Basis(x_axis, y_axis, z_axis)

func _spawn_actor(title: String, glb_path: String, json_path: String, pos: Vector3) -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path(glb_path), state)
	if err != OK:
		push_error("Load failed: " + glb_path)
		return
	var root: Node3D = doc.generate_scene(state)
	root.position = pos
	add_child(root)
	_tweak_cape_mat(root)

	var skel := _find_skeleton(root)
	var ap := AnimationPlayer.new()
	root.add_child(ap)
	ap.add_animation_library("", anim_lib)
	ap.root_node = NodePath("..")

	var sx_bake: float = float(meta["scale_baked"][0])
	var sy_bake: float = float(meta["scale_baked"][1])
	var sz_bake: float = float(meta["scale_baked"][2])

	# Scale pelvis position track properly using each actor's rest pelvis height relative to UAL1's ~0.949 m!
	var s_lib := ap.get_animation_library("")
	for nm in ["Walk_Loop", "Sprint_Loop", "Death01"]:
		var a: Animation = s_lib.get_animation(nm).duplicate()
		var to_rm: Array[int] = []
		for ti in range(a.get_track_count()):
			if a.track_get_type(ti) == Animation.TYPE_POSITION_3D:
				var pstr := String(a.track_get_path(ti))
				if pstr.ends_with(":pelvis"):
					for ki in range(a.track_get_key_count(ti)):
						var pv: Vector3 = a.track_get_key_value(ti, ki)
						a.track_set_key_value(ti, ki, Vector3(pv.x * sx_bake, pv.y * sz_bake, pv.z * sy_bake))
				elif not pstr.ends_with(":root"):
					to_rm.append(ti)
		for idx in range(to_rm.size() - 1, -1, -1):
			a.remove_track(to_rm[idx])
		s_lib.remove_animation(nm)
		s_lib.add_animation(nm, a)

	# Place shield cleanly behind the cape's outer surface (half shield thickness ~0.032 * sh_sc)
	var sh_sc: float = float(meta["shield_scale"])
	var sh_doc := GLTFDocument.new()
	var sh_state := GLTFState.new()
	sh_doc.append_from_file(ProjectSettings.globalize_path("res://schild.glb"), sh_state)
	var sh_scene := sh_doc.generate_scene(sh_state)
	_style_shield(sh_scene)
	sh_scene.scale = Vector3(sh_sc, sh_sc, sh_sc)

	var s3_idx := skel.find_bone("spine_03")
	var sh_att := BoneAttachment3D.new()
	sh_att.bone_name = "spine_03"
	skel.add_child(sh_att)
	var holder := Node3D.new()
	sh_att.add_child(holder)
	holder.add_child(sh_scene)
	var s3_pose := skel.get_bone_global_pose(s3_idx)
	# Place shield cleanly outside the cape, with matching inner-face plane
	var sh_z: float = float(meta["shield_target_z"]) - 0.055 * sy_bake
	var target_w := Vector3(0.0, float(meta["shield_target_y"]), sh_z)
	var local_t := s3_pose.affine_inverse() * Transform3D(Basis.IDENTITY, target_w)
	holder.position = local_t.origin
	var desired_b := Basis.from_euler(Vector3(deg_to_rad(-3.0), 0.0, deg_to_rad(180.0)))
	holder.basis = s3_pose.basis.inverse() * desired_b

	var s2_idx := skel.find_bone("spine_02")
	var bp_z: float = float(meta["back_plane_z"]) + 0.095 * sy_bake
	var hp_z: float = float(meta["hip_plane_z"]) + 0.075 * sy_bake
	# Shield inner face barrier (STRICTLY stops cape from reaching shield face!)
	var sp_z: float = sh_z + 0.055 * sh_sc

	# 1) NON-OVERLAPPING UPPER SIMULATOR (ONLY cape_*_01, clamped tightly behind shield!)
	var s_upper := SpringBoneSimulator3D.new()
	s_upper.name = "CapeSpringUpper"
	skel.add_child(s_upper)

	if s3_idx >= 0:
		var sp_u := SpringBoneCollisionPlane3D.new()
		sp_u.bone_name = "spine_03"
		var sw := Transform3D(_make_plane_basis_for_normal(Vector3(0, 0, +1)), Vector3(0, float(meta["shield_target_y"]), sp_z))
		var sl := s3_pose.affine_inverse() * sw
		sp_u.position_offset = sl.origin
		sp_u.rotation_offset = sl.basis.get_rotation_quaternion()
		s_upper.add_child(sp_u)

	var u_chains := [["cape_l_01", "cape_l_01"], ["cape_m_01", "cape_m_01"], ["cape_r_01", "cape_r_01"]]
	s_upper.setting_count = u_chains.size()
	for i in range(u_chains.size()):
		s_upper.set_root_bone_name(i, u_chains[i][0])
		s_upper.set_end_bone_name(i, u_chains[i][1])
		s_upper.set_extend_end_bone(i, false)
		s_upper.set_stiffness(i, 1.0)
		s_upper.set_drag(i, 0.8)
		s_upper.set_gravity(i, 0.0)
		s_upper.set_radius(i, 0.0)
		s_upper.set_enable_all_child_collisions(i, true)

	# 2) NON-OVERLAPPING LOWER SIMULATOR (ONLY cape_*_02..04!)
	var s_lower := SpringBoneSimulator3D.new()
	s_lower.name = "CapeSpringLower"
	skel.add_child(s_lower)

	var col_specs := [
		["pelvis", float(meta["pelvis_radius"]) * 0.45, 0.16 * sz_bake],
		["spine_01", float(meta["spine_radius"]) * 0.40, 0.14 * sz_bake],
		["thigh_l", float(meta["leg_radius"]) * 0.70, 0.30 * sz_bake],
		["thigh_r", float(meta["leg_radius"]) * 0.70, 0.30 * sz_bake],
	]
	for spec in col_specs:
		if skel.find_bone(spec[0]) < 0:
			continue
		var cap := SpringBoneCollisionCapsule3D.new()
		cap.bone_name = spec[0]
		cap.radius = spec[1]
		cap.height = spec[2]
		s_lower.add_child(cap)

	# Deep one-way back barrier on pelvis ONLY (stops Death01 belly flip without disturbing Walk/Run)
	var p_idx := skel.find_bone("pelvis")
	if p_idx >= 0:
		var hp_l := SpringBoneCollisionPlane3D.new()
		hp_l.bone_name = "pelvis"
		var p_pose := skel.get_bone_global_pose(p_idx)
		var hw := Transform3D(_make_plane_basis_for_normal(Vector3(0, 0, -1)), Vector3(0, p_pose.origin.y, hp_z))
		var hl := p_pose.affine_inverse() * hw
		hp_l.position_offset = hl.origin
		hp_l.rotation_offset = hl.basis.get_rotation_quaternion()
		s_lower.add_child(hp_l)

	# Shield-back barrier on spine_03 (strictly keeps cape on torso side of the shield!)
	if s3_idx >= 0:
		var sp_l := SpringBoneCollisionPlane3D.new()
		sp_l.bone_name = "spine_03"
		var sw := Transform3D(_make_plane_basis_for_normal(Vector3(0, 0, +1)), Vector3(0, float(meta["shield_target_y"]), sp_z))
		var sl := s3_pose.affine_inverse() * sw
		sp_l.position_offset = sl.origin
		sp_l.rotation_offset = sl.basis.get_rotation_quaternion()
		s_lower.add_child(sp_l)

	var root_idx := skel.find_bone("root")
	if root_idx >= 0:
		var fp := SpringBoneCollisionPlane3D.new()
		fp.bone_name = "root"
		var r_pose := skel.get_bone_global_pose(root_idx)
		var fw := Transform3D(_make_plane_basis_for_normal(Vector3.UP), Vector3(0, 0.03, 0))
		var fl := r_pose.affine_inverse() * fw
		fp.position_offset = fl.origin
		fp.rotation_offset = fp.basis.get_rotation_quaternion() if false else fl.basis.get_rotation_quaternion()
		s_lower.add_child(fp)

	var l_chains := [["cape_l_02", "cape_l_04"], ["cape_m_02", "cape_m_04"], ["cape_r_02", "cape_r_04"]]
	# Lower simulator uses ONLY capsules + deep back/hip/floor planes + shield barrier
	s_lower.setting_count = l_chains.size()
	for i in range(l_chains.size()):
		s_lower.set_root_bone_name(i, l_chains[i][0])
		s_lower.set_end_bone_name(i, l_chains[i][1])
		s_lower.set_extend_end_bone(i, true)
		s_lower.set_end_bone_length(i, 0.12 * sz_bake)
		s_lower.set_stiffness(i, 0.94)
		s_lower.set_drag(i, 0.55)
		s_lower.set_gravity(i, 0.22)
		s_lower.set_gravity_direction(i, Vector3(0, -1.0, 0.0))
		s_lower.set_radius(i, 0.015 * sy_bake)
		s_lower.set_enable_all_child_collisions(i, true)

	actors.append({"title": title, "root": root, "skel": skel, "ap": ap, "spring": s_lower, "base_y": pos.y, "sz": sz_bake})

func _setup_hud() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	label = Label.new()
	label.position = Vector2(20, 16)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
	cl.add_child(label)

func _set_phase(p: int) -> void:
	phase = p
	var anim := "Walk_Loop" if p == 0 else ("Sprint_Loop" if p == 1 else "Death01")
	label.text = ("%d/3 %s (mit Schild) | L: Zwerg · M: Frau · R: Ork" % [
		p + 1, "Gehen" if p == 0 else ("Rennen" if p == 1 else "Hinfallen")
	])
	for a in actors:
		(a["ap"] as AnimationPlayer).play(anim)

func _ground_feet(cur_phase: int) -> void:
	# Keep lowest boot/foot touching y = 0.02 during Walk/Run (prevents Dwarf floating!)
	for a in actors:
		var root: Node3D = a["root"]
		var skel: Skeleton3D = a["skel"]
		if cur_phase == 2:
			root.position.y = float(a["base_y"])
			continue
		var fl := skel.find_bone("foot_l")
		var fr := skel.find_bone("foot_r")
		if fl < 0 or fr < 0:
			continue
		var yl := (skel.global_transform * skel.get_bone_global_pose(fl).origin).y
		var yr := (skel.global_transform * skel.get_bone_global_pose(fr).origin).y
		var min_y := minf(yl, yr) - 0.065 * float(a["sz"])  # ankle-to-sole offset
		if min_y > 0.01:
			root.position.y -= min_y * 0.5
		elif min_y < -0.01:
			root.position.y -= min_y * 0.5

func _process(_delta: float) -> void:
	if sim_warmup < 6:
		sim_warmup += 1
		return
	if frame_idx >= total_frames:
		print("FINAL_DONE frames=", frame_idx)
		get_tree().quit(0)
		return

	var cur_phase := frame_idx / PHASE_FRAMES
	if cur_phase != phase:
		_set_phase(cur_phase)

	_ground_feet(cur_phase)

	if cur_phase == 0:
		cam.position = Vector3(0.0, 1.75, -4.35)
		cam.look_at(Vector3(0.0, 0.95, 0.0), Vector3.UP)
	elif cur_phase == 1:
		cam.position = Vector3(1.15, 1.75, -4.35)
		cam.look_at(Vector3(0.0, 0.95, 0.0), Vector3.UP)
	else:
		cam.position = Vector3(0.0, 3.15, -3.55)
		cam.look_at(Vector3(0.0, 0.25, -0.30), Vector3.UP)

	var back_amt := 0.16 if cur_phase == 1 else 0.0
	var g_dir := (Vector3(0, -1.0, 0) + Vector3(0, 0, -back_amt)).normalized()
	for a in actors:
		var sp: SpringBoneSimulator3D = a["spring"]
		for i in range(sp.setting_count):
			sp.set_gravity_direction(i, g_dir)

	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/frame_%04d.png" % [OUT_DIR, frame_idx])
	frame_idx += 1
