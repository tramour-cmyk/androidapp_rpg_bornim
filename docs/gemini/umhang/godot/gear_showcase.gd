extends Node3D

const OUT_DIR := "C:/Bornim/probe_umhang/frames_ausruestung"
const ORBIT_FRAMES := 120  # 5s × 360°
const WALK_FRAMES := 72    # 3s walking with shield

var anim_lib: AnimationLibrary
var cape_shader: Shader
var cam: Camera3D
var label: Label
var ap: AnimationPlayer
var sp: SpringBoneSimulator3D
var shield_att: BoneAttachment3D
var frame_idx := 0
var total_frames := ORBIT_FRAMES + WALK_FRAMES
var sim_warmup := 0

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	cape_shader = load("res://cape_tusche.gdshader")
	_build_stage()
	_load_anim_lib()
	_spawn_hero()
	_setup_hud()
	print("GEAR_READY")

func _build_stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.045, 0.055, 0.082)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.14, 0.17, 0.25)
	env.ambient_light_energy = 0.85
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# 2 warme Fackellichter (vorne-rechts + hinten-links) für klare Rundum-Lesbarkeit
	for p in [Vector3(2.2, 1.85, 2.0), Vector3(-2.2, 1.85, -1.8)]:
		var orb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.075; sm.height = 0.15
		orb.mesh = sm
		var emat := StandardMaterial3D.new()
		emat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		emat.albedo_color = Color(1.0, 0.72, 0.34)
		orb.material_override = emat
		orb.position = p
		add_child(orb)

		var l := OmniLight3D.new()
		l.position = p
		l.light_color = Color(1.0, 0.70, 0.38)
		l.light_energy = 5.4
		l.omni_range = 10.0
		l.shadow_enabled = true
		add_child(l)

	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.50, 0.62, 0.88)
	moon.light_energy = 0.65
	moon.rotation_degrees = Vector3(-35, -135, 0)
	add_child(moon)

	var fm := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20, 20)
	fm.mesh = pm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.11, 0.12, 0.145)
	fmat.roughness = 0.96
	fm.material_override = fmat
	add_child(fm)

	cam = Camera3D.new()
	cam.fov = 36.0
	cam.position = Vector3(0.0, 1.38, 2.35)
	add_child(cam)
	cam.look_at(Vector3(0.0, 1.08, 0.0), Vector3.UP)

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
			bm.metallic = 0.86
			bm.roughness = 0.34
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

func _style_shield(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for i in range(mi.mesh.get_surface_count()):
			var mat := StandardMaterial3D.new()
			if i == 0:
				mat.albedo_color = Color(0.32, 0.20, 0.11); mat.roughness = 0.90
			elif i == 1:
				mat.albedo_color = Color(0.24, 0.26, 0.30); mat.metallic = 0.72; mat.roughness = 0.50
			else:
				mat.albedo_color = Color(0.18, 0.12, 0.08); mat.roughness = 0.92
			mi.set_surface_override_material(i, mat)
	for c in node.get_children():
		_style_shield(c)

func _make_plane_basis_for_normal(target_n: Vector3) -> Basis:
	var y_axis := target_n.normalized()
	var ref := Vector3.RIGHT if abs(y_axis.dot(Vector3.RIGHT)) < 0.9 else Vector3.UP
	var z_axis := ref.cross(y_axis).normalized()
	var x_axis := y_axis.cross(z_axis).normalized()
	return Basis(x_axis, y_axis, z_axis)

func _spawn_hero() -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://var_reise_gear.json"))
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://var_reise_gear.glb"), state)
	var root: Node3D = doc.generate_scene(state)
	add_child(root)

	var img := Image.load_from_file(ProjectSettings.globalize_path("res://textures/tex_reise_moor.png"))
	_apply_materials(root, ImageTexture.create_from_image(img))

	var skel := _find_skeleton(root)
	ap = AnimationPlayer.new()
	root.add_child(ap)
	ap.add_animation_library("", anim_lib)
	ap.root_node = NodePath("..")
	ap.play("Idle_Loop" if anim_lib.has_animation("Idle_Loop") else "Walk_Loop")

	var sh_doc := GLTFDocument.new()
	var sh_state := GLTFState.new()
	sh_doc.append_from_file(ProjectSettings.globalize_path("res://schild.glb"), sh_state)
	var sh_scene := sh_doc.generate_scene(sh_state)
	_style_shield(sh_scene)
	var sh_sc: float = float(meta["shield_scale"])
	sh_scene.scale = Vector3(sh_sc, sh_sc, sh_sc)

	var s3_idx := skel.find_bone("spine_03")
	shield_att = BoneAttachment3D.new()
	shield_att.bone_name = "spine_03"
	skel.add_child(shield_att)
	var holder := Node3D.new()
	shield_att.add_child(holder)
	holder.add_child(sh_scene)
	var s3_pose := skel.get_bone_global_pose(s3_idx)
	var sh_z: float = float(meta["shield_target_z"]) - 0.032
	var local_t := s3_pose.affine_inverse() * Transform3D(Basis.IDENTITY, Vector3(0.0, float(meta["shield_target_y"]), sh_z))
	holder.position = local_t.origin
	holder.basis = s3_pose.basis.inverse() * Basis.from_euler(Vector3(deg_to_rad(-3.0), 0.0, deg_to_rad(180.0)))
	shield_att.visible = false

	var sp_z: float = sh_z + 0.048 * sh_sc
	sp = SpringBoneSimulator3D.new()
	sp.name = "CapeSpring"
	skel.add_child(sp)
	for spec in [["pelvis", 0.075, 0.16], ["spine_01", 0.065, 0.14], ["thigh_l", 0.075, 0.30], ["thigh_r", 0.075, 0.30]]:
		if skel.find_bone(spec[0]) >= 0:
			var cap := SpringBoneCollisionCapsule3D.new()
			cap.bone_name = spec[0]; cap.radius = spec[1]; cap.height = spec[2]
			sp.add_child(cap)
	var sp_plane := SpringBoneCollisionPlane3D.new()
	sp_plane.bone_name = "spine_03"
	var sw := Transform3D(_make_plane_basis_for_normal(Vector3(0, 0, +1)), Vector3(0, float(meta["shield_target_y"]), sp_z))
	var sl := s3_pose.affine_inverse() * sw
	sp_plane.position_offset = sl.origin
	sp_plane.rotation_offset = sl.basis.get_rotation_quaternion()
	sp.add_child(sp_plane)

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

func _setup_hud() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	label = Label.new()
	label.position = Vector2(18, 14)
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80))
	cl.add_child(label)

func _process(_delta: float) -> void:
	if sim_warmup < 6:
		sim_warmup += 1
		return
	if frame_idx >= total_frames:
		print("GEAR_DONE frames=", frame_idx)
		get_tree().quit(0)
		return

	if frame_idx < ORBIT_FRAMES:
		var ang := (float(frame_idx) / float(ORBIT_FRAMES)) * TAU
		cam.position = Vector3(sin(ang) * 2.35, 1.38, cos(ang) * 2.35)
		cam.look_at(Vector3(0.0, 1.08, 0.0), Vector3.UP)
		shield_att.visible = false
		label.text = "1/2 Rundumsicht: Brustfibel + Lederriemen · Guerteltasche (R) · Trinkschlauch (L)"
	else:
		if frame_idx == ORBIT_FRAMES:
			ap.play("Walk_Loop")
			shield_att.visible = true
		var t := float(frame_idx - ORBIT_FRAMES) / float(WALK_FRAMES)
		var ang := PI * 0.72 + t * 1.45
		cam.position = Vector3(sin(ang) * 2.75, 1.42, cos(ang) * 2.75)
		cam.look_at(Vector3(0.0, 1.02, 0.0), Vector3.UP)
		label.text = "2/2 Gehen (mit Schild & Cape): Kollisionscheck Tasche / Flasche / Cape"

	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/frame_%04d.png" % [OUT_DIR, frame_idx])
	frame_idx += 1
