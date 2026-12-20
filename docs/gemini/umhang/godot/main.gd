extends Node3D

const OUT_DIR := "C:/Bornim/probe_umhang/frames_schild"
const FPS := 24
const PHASE_FRAMES := 72  # 3s per phase × 5 phases = 15s (360 frames)

var skel: Skeleton3D
var hero_root: Node3D
var anim_player: AnimationPlayer
var spring: SpringBoneSimulator3D
var cam: Camera3D
var label: Label
var shield_attach: BoneAttachment3D

var anim_names: Array[String] = []
var walk_anim := ""
var run_anim := ""
var sword_anim := ""
var death_anim := ""

var frame_idx := 0
var phase := -1
var total_frames := PHASE_FRAMES * 5
var sim_warmup := 0

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	_build_studio()
	_load_hero()
	_attach_back_shield()
	_setup_animations()
	_setup_spring_bones()
	_setup_hud()
	print("PROBE_READY total_frames=", total_frames, " walk=", walk_anim, " run=", run_anim, " sword=", sword_anim, " death=", death_anim)
	_set_phase(0)

func _build_studio() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.14, 0.16, 0.19)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.58, 0.62)
	env.ambient_light_energy = 0.85
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var key := DirectionalLight3D.new()
	key.light_energy = 1.65
	key.rotation_degrees = Vector3(-42, 145, 0)
	key.shadow_enabled = true
	add_child(key)

	var fill := DirectionalLight3D.new()
	fill.light_energy = 0.65
	fill.light_color = Color(0.82, 0.88, 1.0)
	fill.rotation_degrees = Vector3(-25, -45, 0)
	add_child(fill)

	var floor_mesh := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(18, 18)
	floor_mesh.mesh = pm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.22, 0.23, 0.25)
	fmat.roughness = 0.92
	floor_mesh.material_override = fmat
	add_child(floor_mesh)

	for i in range(-4, 5):
		var line_x := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(16.0, 0.004, 0.025)
		line_x.mesh = bm
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color(0.30, 0.32, 0.35)
		line_x.material_override = lmat
		line_x.position = Vector3(0, 0.002, float(i) * 1.0)
		add_child(line_x)

	cam = Camera3D.new()
	cam.fov = 42.0
	cam.position = Vector3(1.55, 1.48, -2.15)
	add_child(cam)
	cam.look_at(Vector3(0, 1.0, 0), Vector3.UP)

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

func _load_hero() -> void:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path("res://held_mit_cape.glb"), state)
	if err != OK:
		push_error("Failed to load held_mit_cape.glb: " + str(err))
		get_tree().quit(1)
		return
	hero_root = doc.generate_scene(state)
	add_child(hero_root)
	skel = _find_skeleton(hero_root)
	if skel == null:
		push_error("No Skeleton3D found!")
		get_tree().quit(1)
		return
	_tweak_cape_mat(hero_root)

func _tweak_cape_mat(node: Node) -> void:
	if node is MeshInstance3D and node.name.contains("Cape"):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.13, 0.095)
		mat.roughness = 0.94  # More wool-like, less rubbery shine!
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		node.material_override = mat
	for c in node.get_children():
		_tweak_cape_mat(c)

func _attach_back_shield() -> void:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path("res://schild.glb"), state)
	if err != OK:
		push_error("Failed to load schild.glb: " + str(err))
		return
	var shield_scene := doc.generate_scene(state)

	# Give shield crisp dark wood + steel rim contrast so any clipping pops immediately!
	_style_shield(shield_scene)

	# Attach shield directly to spine_03 (EXACTLY behind the cape's upper surface!)
	shield_attach = BoneAttachment3D.new()
	shield_attach.name = "BackShieldAttach"
	shield_attach.bone_name = "spine_03"
	skel.add_child(shield_attach)

	# Compute exact back-offset in world space so shield rests cleanly outside the cape
	var s3_idx := skel.find_bone("spine_03")
	var s3_pos := skel.get_bone_global_pose(s3_idx).origin
	var holder := Node3D.new()
	holder.name = "ShieldHolder"
	shield_attach.add_child(holder)
	holder.add_child(shield_scene)
	# Place shield cleanly over the upper shoulder-blade Sandwich zone (world y = 1.32, z = -0.255)
	var target_world := Vector3(0.0, 1.32, -0.255)
	var local_t := skel.get_bone_global_pose(s3_idx).affine_inverse() * Transform3D(Basis.IDENTITY, target_world)
	holder.position = local_t.origin
	# Orient shield flat against back, pointed tip DOWN, straight & centered
	var desired_basis := Basis.from_euler(Vector3(deg_to_rad(-4.0), 0.0, deg_to_rad(180.0)))
	holder.basis = skel.get_bone_global_pose(s3_idx).basis.inverse() * desired_basis
	print("SHIELD_ATTACHED local_pos=", holder.position, " s3_pos=", s3_pos)

func _style_shield(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var n: int = mi.mesh.get_surface_count()
		for i in range(n):
			var mat := StandardMaterial3D.new()
			if i == 0:
				mat.albedo_color = Color(0.42, 0.26, 0.13)  # Oak wood planks
				mat.roughness = 0.82
			elif i == 1:
				mat.albedo_color = Color(0.32, 0.35, 0.38)  # Iron frame
				mat.metallic = 0.80
				mat.roughness = 0.42
			else:
				mat.albedo_color = Color(0.24, 0.16, 0.09)
				mat.roughness = 0.85
			node.set_surface_override_material(i, mat)
	for c in node.get_children():
		_style_shield(c)

func _setup_animations() -> void:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path("res://UAL1_Standard.glb"), state)
	if err != OK:
		push_error("Failed to load UAL1_Standard.glb: " + str(err))
		return
	var anim_root := doc.generate_scene(state)
	var src_ap := _find_anim_player(anim_root)
	if src_ap == null:
		anim_root.queue_free()
		return

	anim_player = AnimationPlayer.new()
	hero_root.add_child(anim_player)
	var lib := AnimationLibrary.new()
	var src_names := src_ap.get_animation_list()
	for nm in src_names:
		var a: Animation = src_ap.get_animation(nm).duplicate()
		if String(nm) == "Death01":
			a.loop_mode = Animation.LOOP_NONE
		else:
			a.loop_mode = Animation.LOOP_LINEAR
		lib.add_animation(nm, a)
		anim_names.append(String(nm))
	anim_player.add_animation_library("", lib)
	anim_player.root_node = NodePath("..")
	anim_root.queue_free()

	walk_anim = "Walk_Loop" if "Walk_Loop" in anim_names else anim_names[0]
	run_anim = "Sprint_Loop" if "Sprint_Loop" in anim_names else anim_names[0]
	sword_anim = "Sword_Attack" if "Sword_Attack" in anim_names else anim_names[0]
	death_anim = "Death01" if "Death01" in anim_names else anim_names[0]

func _make_plane_basis_for_normal(target_n: Vector3) -> Basis:
	# Godot SpringBoneCollisionPlane3D pushes bones toward local +Y!
	var y_axis := target_n.normalized()
	var ref := Vector3.RIGHT if abs(y_axis.dot(Vector3.RIGHT)) < 0.9 else Vector3.UP
	var z_axis := ref.cross(y_axis).normalized()
	var x_axis := y_axis.cross(z_axis).normalized()
	return Basis(x_axis, y_axis, z_axis)

func _setup_spring_bones() -> void:
	var cols: Array[SpringBoneCollision3D] = []
	var col_specs := [
		["pelvis", Vector3(0.0, 0.0, 0.0), 0.16, 0.24],
		["spine_01", Vector3(0.0, 0.02, 0.0), 0.15, 0.20],
		["spine_02", Vector3(0.0, 0.02, 0.0), 0.15, 0.20],
		["thigh_l", Vector3(0.0, 0.16, 0.0), 0.10, 0.34],
		["thigh_r", Vector3(0.0, 0.16, 0.0), 0.10, 0.34],
		["calf_l", Vector3(0.0, 0.18, 0.0), 0.085, 0.34],
		["calf_r", Vector3(0.0, 0.18, 0.0), 0.085, 0.34],
	]
	for spec in col_specs:
		var bname: String = spec[0]
		if skel.find_bone(bname) < 0:
			continue
		var cap := SpringBoneCollisionCapsule3D.new()
		cap.name = "Col_" + bname
		cap.bone_name = bname
		cap.position_offset = spec[1]
		cap.radius = spec[2]
		cap.height = spec[3]
		cap.inside = false
		cols.append(cap)

	# 1) UPPER SANDWICH SIMULATOR (cape_*_01, directly underneath the shield):
	# Physically trapped between BackPlane (normal -Z) and ShieldPlane (normal +Z).
	# IMPOSSIBLE to pierce the back OR pierce out through the shield!
	var s_upper := SpringBoneSimulator3D.new()
	s_upper.name = "CapeSpringUpper"
	skel.add_child(s_upper)

	var s2_idx := skel.find_bone("spine_02")
	var s3_idx := skel.find_bone("spine_03")
	if s2_idx >= 0:
		var bp_u := SpringBoneCollisionPlane3D.new()
		bp_u.name = "Upper_BackPlane"
		bp_u.bone_name = "spine_02"
		var b_pose := skel.get_bone_global_pose(s2_idx)
		var pw := Transform3D(_make_plane_basis_for_normal(Vector3(0.0, 0.0, -1.0)), Vector3(0.0, 1.15, -0.115))
		var pl := b_pose.affine_inverse() * pw
		bp_u.position_offset = pl.origin
		bp_u.rotation_offset = pl.basis.get_rotation_quaternion()
		s_upper.add_child(bp_u)

	if s3_idx >= 0:
		var sp_u := SpringBoneCollisionPlane3D.new()
		sp_u.name = "Upper_ShieldPlane"
		sp_u.bone_name = "spine_03"
		var s3_pose := skel.get_bone_global_pose(s3_idx)
		# Shield sits at z = -0.25; plane at z = -0.205 pushes cape INWARD (+Z) away from shield!
		var sw := Transform3D(_make_plane_basis_for_normal(Vector3(0.0, 0.0, +1.0)), Vector3(0.0, 1.28, -0.205))
		var sl := s3_pose.affine_inverse() * sw
		sp_u.position_offset = sl.origin
		sp_u.rotation_offset = sl.basis.get_rotation_quaternion()
		s_upper.add_child(sp_u)

	var upper_chains := [
		["cape_l_01", "cape_l_02"],
		["cape_m_01", "cape_m_02"],
		["cape_r_01", "cape_r_02"],
	]
	s_upper.setting_count = upper_chains.size()
	for i in range(upper_chains.size()):
		s_upper.set_root_bone_name(i, upper_chains[i][0])
		s_upper.set_end_bone_name(i, upper_chains[i][1])
		s_upper.set_extend_end_bone(i, false)
		s_upper.set_stiffness(i, 0.94)
		s_upper.set_drag(i, 0.55)
		s_upper.set_gravity(i, 0.12)
		s_upper.set_gravity_direction(i, Vector3.DOWN)
		s_upper.set_radius(i, 0.025)
		s_upper.set_enable_all_child_collisions(i, true)

	# 2) LOWER FREE-DRAPE SIMULATOR (cape_*_02..04, below the shield):
	# Uses body/leg capsules + one-way back planes + floor plane (NO shield blocker so it billows freely!)
	spring = SpringBoneSimulator3D.new()
	spring.name = "CapeSpringLower"
	skel.add_child(spring)
	for cap in cols:
		spring.add_child(cap)

	if s2_idx >= 0:
		var back_plane := SpringBoneCollisionPlane3D.new()
		back_plane.name = "Col_BackPlane"
		back_plane.bone_name = "spine_02"
		var b_pose := skel.get_bone_global_pose(s2_idx)
		var plane_world := Transform3D(_make_plane_basis_for_normal(Vector3(0.0, 0.0, -1.0)), Vector3(0.0, 1.15, -0.115))
		var plane_local := b_pose.affine_inverse() * plane_world
		back_plane.position_offset = plane_local.origin
		back_plane.rotation_offset = plane_local.basis.get_rotation_quaternion()
		spring.add_child(back_plane)

	var p_idx := skel.find_bone("pelvis")
	if p_idx >= 0:
		var hip_plane := SpringBoneCollisionPlane3D.new()
		hip_plane.name = "Col_HipBackPlane"
		hip_plane.bone_name = "pelvis"
		var p_pose := skel.get_bone_global_pose(p_idx)
		var hip_world := Transform3D(_make_plane_basis_for_normal(Vector3(0.0, 0.0, -1.0)), Vector3(0.0, 0.96, -0.125))
		var hip_local := p_pose.affine_inverse() * hip_world
		hip_plane.position_offset = hip_local.origin
		hip_plane.rotation_offset = hip_local.basis.get_rotation_quaternion()
		spring.add_child(hip_plane)

	var root_idx := skel.find_bone("root")
	if root_idx >= 0:
		var floor_plane := SpringBoneCollisionPlane3D.new()
		floor_plane.name = "Col_FloorPlane"
		floor_plane.bone_name = "root"
		var r_pose := skel.get_bone_global_pose(root_idx)
		var f_world := Transform3D(_make_plane_basis_for_normal(Vector3.UP), Vector3(0.0, 0.03, 0.0))
		var f_local := r_pose.affine_inverse() * f_world
		floor_plane.position_offset = f_local.origin
		floor_plane.rotation_offset = f_local.basis.get_rotation_quaternion()
		spring.add_child(floor_plane)

	var chains := [
		["cape_l_02", "cape_l_04"],
		["cape_m_02", "cape_m_04"],
		["cape_r_02", "cape_r_04"],
	]
	spring.setting_count = chains.size()
	for i in range(chains.size()):
		spring.set_root_bone_name(i, chains[i][0])
		spring.set_end_bone_name(i, chains[i][1])
		spring.set_extend_end_bone(i, true)
		spring.set_end_bone_length(i, 0.14)
		spring.set_stiffness(i, 0.88)
		spring.set_drag(i, 0.50)
		spring.set_gravity(i, 0.22)
		spring.set_gravity_direction(i, Vector3(0.0, -0.98, -0.10).normalized())
		spring.set_radius(i, 0.038)
		spring.set_enable_all_child_collisions(i, true)
	print("SPRING_SIM_READY upper=Sandwich lower=FreeDrape")

func _setup_hud() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	label = Label.new()
	label.position = Vector2(20, 18)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
	cl.add_child(label)

func _set_phase(p: int) -> void:
	phase = p
	if p == 0:
		label.text = "1 / 5  Gehen (Walk) – MIT Rückenschild"
		hero_root.rotation_degrees.y = 0.0
		anim_player.play(walk_anim)
	elif p == 1:
		label.text = "2 / 5  Drehen im Gehen (360°) – MIT Rückenschild"
		anim_player.play(walk_anim)
	elif p == 2:
		label.text = "3 / 5  Rennen (Sprint) – MIT Rückenschild"
		hero_root.rotation_degrees.y = 0.0
		anim_player.play(run_anim)
	elif p == 3:
		label.text = "4 / 5  Schwertschlag (Sword_Attack) – MIT Rückenschild"
		hero_root.rotation_degrees.y = 0.0
		anim_player.play(sword_anim)
	elif p == 4:
		label.text = "5 / 5  Hinfallen (Death01) – liegen auf Cape & Schild"
		hero_root.rotation_degrees.y = 0.0
		anim_player.play(death_anim)

func _process(_delta: float) -> void:
	if sim_warmup < 6:
		sim_warmup += 1
		return
	if frame_idx >= total_frames:
		print("PROBE_DONE frames=", frame_idx)
		get_tree().quit(0)
		return

	var cur_phase := frame_idx / PHASE_FRAMES
	if cur_phase != phase:
		_set_phase(cur_phase)

	var local_f := frame_idx % PHASE_FRAMES
	var t := float(local_f) / float(PHASE_FRAMES)

	if cur_phase == 0:
		hero_root.rotation_degrees.y = 0.0
		cam.position = Vector3(1.55, 1.48, -2.15)
		cam.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)
	elif cur_phase == 1:
		hero_root.rotation_degrees.y = t * 360.0
		cam.position = Vector3(0.0, 1.45, -2.65)
		cam.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)
	elif cur_phase == 2:
		hero_root.rotation_degrees.y = -18.0
		cam.position = Vector3(1.70, 1.45, -2.15)
		cam.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)
	elif cur_phase == 3:
		hero_root.rotation_degrees.y = -32.0
		cam.position = Vector3(1.85, 1.50, -2.15)
		cam.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)
	else:
		# Overhead-angled view so we clearly see body falling onto cape + shield!
		hero_root.rotation_degrees.y = 0.0
		cam.position = Vector3(1.95, 2.05, -2.10)
		cam.look_at(Vector3(0.0, 0.35, -0.35), Vector3.UP)

	# Keep Walk/Turn more vertical (less "Dauer-Rückenwind"), Sprint trails softly back
	var back_dir := -hero_root.global_transform.basis.z.normalized()
	var back_amt := 0.45 if cur_phase == 2 else (0.20 if cur_phase == 3 else 0.08)
	var g_dir := (Vector3(0.0, -0.96, 0.0) + back_dir * back_amt).normalized()
	for i in range(spring.setting_count):
		spring.set_gravity_direction(i, g_dir)

	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/frame_%04d.png" % [OUT_DIR, frame_idx])
	frame_idx += 1
