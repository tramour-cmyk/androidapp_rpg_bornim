# Gedaempfter, erwachsener 3D-Netzeffekt der Riesenspinne (Testbuild 334.7, Entwurf 27.12.):
# 100 % matte, dunkle Spinnfaeden ausschliesslich um Beine/Fuesse (nie am Kopf), plus gespannte Zugfaeden
# zur Spinne waehrend des Heranziehens. Kein Leuchten, keine Partikel, 1 Draw Call (ImmediateMesh).
extends Node3D

const SILK_COLOR := Color("7d7668")
const STRAND_W := 0.0085
const ANCHOR_W := 0.0065
const WRAP_STEPS := 14

var _from_fig: Node3D = null
var _to_fig: Node3D = null
var _hold_s := 0.85
var _fade_s := 0.45
var _t := 0.0
var _with_anchor := true
var _mesh: ImmediateMesh = null
var _mat: StandardMaterial3D = null
var _mi: MeshInstance3D = null


static func spawn(parent: Node3D, spider: Node3D, target: Node3D, with_anchor: bool, hold_s := 0.90, fade_s := 0.45) -> Node3D:
	var fx: Node3D = load("res://kampf/netz_fx.gd").new()
	fx.name = "NetzFx"
	fx.set("_from_fig", spider)
	fx.set("_to_fig", target)
	fx.set("_with_anchor", with_anchor)
	fx.set("_hold_s", maxf(0.35, hold_s))
	fx.set("_fade_s", maxf(0.20, fade_s))
	parent.add_child(fx)
	return fx


func _ready() -> void:
	_mesh = ImmediateMesh.new()
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = SILK_COLOR
	_mat.roughness = 1.0
	_mat.metallic = 0.0
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_mat.no_depth_test = false
	_mi = MeshInstance3D.new()
	_mi.mesh = _mesh
	_mi.material_override = _mat
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mi)
	_rebuild()


func _process(delta: float) -> void:
	_t += delta
	if _t >= _hold_s + _fade_s or not is_instance_valid(_to_fig):
		queue_free()
		return
	_rebuild()


func _target_h() -> float:
	if is_instance_valid(_to_fig) and _to_fig.has_method("head"):
		var hv: Vector3 = _to_fig.head()
		return clampf(hv.y - _to_fig.global_position.y, 0.9, 2.5)
	return 1.75


func _add_ribbon(a: Vector3, b: Vector3, half_w: float, cam_pos: Vector3) -> void:
	var d := b - a
	var l := d.length()
	if l < 0.002:
		return
	var mid := (a + b) * 0.5
	var view := cam_pos - mid
	var side := d.cross(view)
	if side.length_squared() < 0.000001:
		side = Vector3.UP
	side = side.normalized() * half_w
	_mesh.surface_add_vertex(a - side)
	_mesh.surface_add_vertex(a + side)
	_mesh.surface_add_vertex(b + side)
	_mesh.surface_add_vertex(a - side)
	_mesh.surface_add_vertex(b + side)
	_mesh.surface_add_vertex(b - side)


func _rebuild() -> void:
	if _mesh == null or _mat == null or not is_instance_valid(_to_fig):
		return
	var alpha := 0.86
	if _t > _hold_s:
		alpha *= clampf(1.0 - (_t - _hold_s) / _fade_s, 0.0, 1.0)
	_mat.albedo_color = Color(SILK_COLOR.r, SILK_COLOR.g, SILK_COLOR.b, alpha)
	var vp := get_viewport()
	var cam := vp.get_camera_3d() if vp != null else null
	var cam_pos: Vector3 = cam.global_position if cam != null else (_to_fig.global_position + Vector3(0.0, 2.0, 4.0))
	var base: Vector3 = _to_fig.global_position
	var h := _target_h()
	var dir := Vector3.RIGHT
	if is_instance_valid(_from_fig):
		var raw := (_from_fig.global_position - base) * Vector3(1.0, 0.0, 1.0)
		if raw.length() > 0.05:
			dir = raw.normalized()
	var right := Vector3(-dir.z, 0.0, dir.x)
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	# Drei enganliegende, organische Spiralwindungen aus matter Spinnseide nur um Knoechel/Schienbeine (0,06..0,29 Koerperhoehe — nie am Kopf)
	var band_ys: Array[float] = [h * 0.065, h * 0.145, h * 0.235]
	var band_rs: Array[float] = [0.175, 0.205, 0.185]
	var tighten := clampf(_t / 0.18, 0.0, 1.0)
	var scale_r := lerpf(1.16, 1.0, tighten)
	for b_idx in band_ys.size():
		var yc: float = band_ys[b_idx]
		var rad: float = band_rs[b_idx] * scale_r
		var tilt: float = [-0.032, 0.042, -0.024][b_idx]
		var phase: float = float(b_idx) * 1.35
		var prev := Vector3.ZERO
		for s in WRAP_STEPS + 1:
			var frac: float = float(s) / float(WRAP_STEPS)
			var ang := phase + TAU * frac
			var wobble := 1.0 + 0.09 * sin(ang * 3.0 + float(b_idx) * 1.7)
			var y_off := tilt * sin(ang * 2.0 + float(b_idx)) + (frac - 0.5) * 0.055
			var pt := base + Vector3(0.0, yc + y_off, 0.0) + (dir * cos(ang) + right * sin(ang)) * (rad * wobble)
			if s > 0:
				_add_ribbon(prev, pt, STRAND_W * (0.85 if b_idx == 2 else 1.0), cam_pos)
			prev = pt
	# Fuenf schraege Kreuzfaeden zwischen Knoechel- und Schienbeinwindung
	for i in 5:
		var a0 := float(i) * TAU / 5.0 + 0.25
		var a1 := a0 + 0.55
		var p0 := base + Vector3(0.0, band_ys[0], 0.0) + (dir * cos(a0) + right * sin(a0)) * (band_rs[0] * scale_r)
		var p1 := base + Vector3(0.0, band_ys[2], 0.0) + (dir * cos(a1) + right * sin(a1)) * (band_rs[2] * scale_r)
		_add_ribbon(p0, p1, ANCHOR_W * 0.9, cam_pos)
	# Zwei straffe Zugfaeden zur Spinne (nur solange sie zieht / der Faden spannt)
	if _with_anchor and is_instance_valid(_from_fig):
		var sp_front := _from_fig.global_position - dir * 0.65 + Vector3(0.0, 0.24, 0.0)
		var sag := 0.045 * clampf(_t / maxf(_hold_s, 0.1), 0.0, 1.0)
		for side_sign: float in [-1.0, 1.0]:
			var start_p := base + Vector3(0.0, band_ys[1] + side_sign * 0.045, 0.0) + dir * (band_rs[1] * 0.92) + right * (side_sign * 0.085)
			var mid_p := start_p.lerp(sp_front + right * (side_sign * 0.07), 0.5) - Vector3(0.0, sag, 0.0)
			_add_ribbon(start_p, mid_p, ANCHOR_W, cam_pos)
			_add_ribbon(mid_p, sp_front + right * (side_sign * 0.07), ANCHOR_W, cam_pos)
	_mesh.surface_end()
