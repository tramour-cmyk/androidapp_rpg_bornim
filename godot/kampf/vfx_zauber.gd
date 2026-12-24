extends Node3D
class_name VfxZauber

const SH_RAYS := preload("res://shader/vfx_glutstrahl_v3.gdshader")
const SH_FAN := preload("res://shader/vfx_flammenfaecher.gdshader")
const SH_GROUND := preload("res://shader/vfx_bodenlicht.gdshader")
const SH_SPARK_V1 := preload("res://shader/vfx_funken.gdshader")
const SH_SPARK_V2 := preload("res://shader/vfx_funken_v2.gdshader")
const SH_SMOKE_V1 := preload("res://shader/vfx_rauch.gdshader")
const SH_SMOKE_V2 := preload("res://shader/vfx_rauch_v2.gdshader")

enum Kind { RAYS, BURNING_HANDS }

var kind: int = Kind.RAYS
var from_pos: Vector3 = Vector3.ZERO
var to_pos: Vector3 = Vector3(3.8, 0.75, 0.0)
var progress: float = 0.0
var duration_s: float = 0.75
var arrive_share: float = 0.22
var flame_end: float = 0.72
var _floor_y: float = 0.0

var _mat_main: ShaderMaterial
var _mat_ground: ShaderMaterial
var _mat_hand: ShaderMaterial
var _mat_hit: ShaderMaterial
var _mat_spark: ShaderMaterial
var _mat_smoke: ShaderMaterial

var _mesh_main: MeshInstance3D
var _mesh_ground: MeshInstance3D
var _mesh_hand: MeshInstance3D
var _mesh_hit: MeshInstance3D
var _mm_sparks: MultiMeshInstance3D
var _mm_smoke: MultiMeshInstance3D
var _light_a: OmniLight3D
var _light_b: OmniLight3D

var _ray_curves: Array[PackedVector3Array] = []
var _spark_seeds: Array[Dictionary] = []
var _smoke_seeds: Array[Dictionary] = []

var tri_count: int = 0
var spark_count: int = 0
var smoke_count: int = 0
var draw_call_estimate: int = 0


func _smoothstep(e0: float, e1: float, x: float) -> float:
	var t: float = clampf((x - e0) / maxf(e1 - e0, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func setup(p_kind: int, p_from: Vector3, p_to: Vector3, p_seed: int = 42, p_duration_s: float = -1.0, p_arrive_share: float = 0.22, p_flame_end: float = 0.72, p_floor_y: float = 0.0) -> void:
	kind = p_kind
	from_pos = p_from
	to_pos = p_to
	arrive_share = clampf(p_arrive_share, 0.05, 0.95)
	flame_end = clampf(p_flame_end, arrive_share + 0.05, 0.98)
	_floor_y = p_floor_y
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	_mat_main = null
	_mat_ground = null
	_mat_hand = null
	_mat_hit = null
	_mat_spark = null
	_mat_smoke = null
	_mesh_main = null
	_mesh_ground = null
	_mesh_hand = null
	_mesh_hit = null
	_mm_sparks = null
	_mm_smoke = null
	_light_a = null
	_light_b = null

	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed

	if kind == Kind.RAYS:
		duration_s = p_duration_s if p_duration_s > 0.0 else 0.75
		_build_rays(rng)
	else:
		duration_s = p_duration_s if p_duration_s > 0.0 else 0.90
		_build_burning_hands(rng)

	set_progress(0.0)


func _make_quad_mesh(size: Vector2) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = size
	return q


func _rays_width(u: float) -> float:
	var flare: float = _smoothstep(0.0, 0.14, u)
	var cone_taper: float = lerpf(1.0, 0.56, pow(u, 0.78))
	var impact_flare: float = 0.045 * pow(u, 3.0)
	return lerpf(0.025, 0.23, flare) * cone_taper + impact_flare


func _build_rays(rng: RandomNumberGenerator) -> void:
	var ab: Vector3 = to_pos - from_pos
	var dist: float = maxf(ab.length(), 0.2)
	var fwd: Vector3 = ab / dist
	var side: Vector3 = fwd.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	else:
		side = side.normalized()
	var up: Vector3 = side.cross(fwd).normalized()

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u_segs := 18
	var v_segs := 4
	tri_count = 0

	var layers: Array[Array] = [
		[0.0,   0.70, 0.00, 0.0,  0.000, 0.0, 0.00],
		[90.0,  0.70, 0.08, 0.0,  0.000, 0.0, 0.00],
		[22.0,  0.94, 0.36, 2.2,  0.068, 0.0, 0.02],
		[-26.0, 0.94, 0.48, -2.5, 0.072, 2.1, 0.01],
		[56.0,  1.08, 0.72, 1.1,  0.055, 4.2, 0.05],
		[-54.0, 1.18, 0.92, -1.0, 0.062, 1.1, 0.08],
	]

	_ray_curves.clear()
	for lcfg: Array in layers:
		var base_roll: float = deg_to_rad(float(lcfg[0]))
		var hw_mul: float = float(lcfg[1])
		var lw: float = float(lcfg[2])
		var twist: float = float(lcfg[3])
		var amp: float = float(lcfg[4])
		var phase: float = float(lcfg[5])
		var y_lift: float = float(lcfg[6])
		var lcol := Color(lw, 0.0, 0.0, 1.0)

		var centers := PackedVector3Array()
		for iu: int in range(u_segs + 1):
			var u: float = float(iu) / float(u_segs)
			var arch: float = sin(u * PI)
			var swirl_ang: float = phase + u * twist * 2.2
			var off: Vector3 = (side * cos(swirl_ang) + up * sin(swirl_ang)) * (amp * arch)
			var pt: Vector3 = from_pos.lerp(to_pos, u) + off + Vector3.UP * (y_lift * arch)
			centers.append(pt)
		_ray_curves.append(centers)

		for iu: int in range(u_segs):
			var u0: float = float(iu) / float(u_segs)
			var u1: float = float(iu + 1) / float(u_segs)
			var r0: float = base_roll + u0 * twist
			var r1: float = base_roll + u1 * twist
			var span0: Vector3 = (side * cos(r0) + up * sin(r0)).normalized()
			var nrm0: Vector3 = (-side * sin(r0) + up * cos(r0)).normalized()
			var span1: Vector3 = (side * cos(r1) + up * sin(r1)).normalized()
			var nrm1: Vector3 = (-side * sin(r1) + up * cos(r1)).normalized()

			var w0: float = _rays_width(u0) * hw_mul
			var w1: float = _rays_width(u1) * hw_mul
			var c0: Vector3 = centers[iu]
			var c1: Vector3 = centers[iu + 1]

			for iv: int in range(v_segs):
				var v0: float = float(iv) / float(v_segs)
				var v1: float = float(iv + 1) / float(v_segs)
				var s0: float = v0 * 2.0 - 1.0
				var s1: float = v1 * 2.0 - 1.0
				var arc00: Vector3 = nrm0 * ((1.0 - s0 * s0) * 0.038 * sin(u0 * PI))
				var arc01: Vector3 = nrm0 * ((1.0 - s1 * s1) * 0.038 * sin(u0 * PI))
				var arc10: Vector3 = nrm1 * ((1.0 - s0 * s0) * 0.038 * sin(u1 * PI))
				var arc11: Vector3 = nrm1 * ((1.0 - s1 * s1) * 0.038 * sin(u1 * PI))

				var p00: Vector3 = c0 + span0 * (s0 * w0) + arc00
				var p01: Vector3 = c0 + span0 * (s1 * w0) + arc01
				var p10: Vector3 = c1 + span1 * (s0 * w1) + arc10
				var p11: Vector3 = c1 + span1 * (s1 * w1) + arc11
				_add_quad(st, p00, p01, p11, p10, Vector2(u0, v0), Vector2(u1, v1), (nrm0 + nrm1).normalized(), lcol)
				tri_count += 2

	_mat_main = ShaderMaterial.new()
	_mat_main.shader = SH_RAYS
	_mat_main.set_shader_parameter("arrive_share", arrive_share)
	_mat_main.set_shader_parameter("seed_offset", rng.randf() * 10.0)

	_mesh_main = MeshInstance3D.new()
	_mesh_main.mesh = st.commit()
	_mesh_main.material_override = _mat_main
	_mesh_main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_main)

	_mat_hand = ShaderMaterial.new()
	_mat_hand.shader = SH_GROUND
	_mat_hand.set_shader_parameter("is_cone", 0.0)
	_mat_hand.set_shader_parameter("glow_color", Color(1.0, 0.62, 0.20))
	_mesh_hand = MeshInstance3D.new()
	_mesh_hand.mesh = _make_quad_mesh(Vector2(0.26, 0.26))
	_mesh_hand.material_override = _mat_hand
	_mesh_hand.position = from_pos + fwd * 0.015
	_mesh_hand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_hand)

	_mat_hit = ShaderMaterial.new()
	_mat_hit.shader = SH_GROUND
	_mat_hit.set_shader_parameter("is_cone", 0.0)
	_mat_hit.set_shader_parameter("glow_color", Color(1.0, 0.44, 0.10))
	_mesh_hit = MeshInstance3D.new()
	_mesh_hit.mesh = _make_quad_mesh(Vector2(0.64, 0.64))
	_mesh_hit.material_override = _mat_hit
	_mesh_hit.position = to_pos
	_mesh_hit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_hit)

	spark_count = 68
	_spark_seeds.clear()
	for i: int in spark_count:
		var mode := "beam"
		if i < 18:
			mode = "nozzle"
		elif i >= 50:
			mode = "hit"
		_spark_seeds.append({
			"mode": mode,
			"curve": i % _ray_curves.size(),
			"u": rng.randf() * 0.30 if mode == "nozzle" else rng.randf(),
			"lat": (rng.randf() - 0.5) * 0.36,
			"vert": (rng.randf() - 0.28) * 0.28,
			"rise": 0.22 + rng.randf() * 0.44,
			"size": 0.032 + rng.randf() * 0.048,
			"speed": 0.85 + rng.randf() * 0.70,
			"phase": rng.randf(),
			"ang": rng.randf() * TAU,
			"rad": 0.12 + rng.randf() * 0.44,
			"hot": rng.randf(),
		})

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _make_quad_mesh(Vector2(1.0, 1.0))
	mm.instance_count = spark_count
	_mat_spark = ShaderMaterial.new()
	_mat_spark.shader = SH_SPARK_V2
	_mat_spark.set_shader_parameter("brightness", 1.85)
	_mm_sparks = MultiMeshInstance3D.new()
	_mm_sparks.multimesh = mm
	_mm_sparks.material_override = _mat_spark
	_mm_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm_sparks)

	smoke_count = 28
	_smoke_seeds.clear()
	for i: int in smoke_count:
		var is_hit: bool = i >= 18
		_smoke_seeds.append({
			"is_hit": is_hit,
			"u": (0.14 + (float(i) / 18.0) * 0.78 + rng.randf() * 0.05) if not is_hit else 1.0,
			"lat": (rng.randf() - 0.5) * (0.30 if not is_hit else 0.44),
			"fwd_off": (rng.randf() - 0.5) * 0.28,
			"y_base": (0.10 + rng.randf() * 0.14) if not is_hit else (0.12 + rng.randf() * 0.20),
			"rise": (0.30 + rng.randf() * 0.36) if not is_hit else (0.48 + rng.randf() * 0.52),
			"size": (0.36 + rng.randf() * 0.26) if not is_hit else (0.42 + rng.randf() * 0.28),
			"delay": rng.randf() * 0.08,
			"lit": 0.55 + rng.randf() * 0.40,
			"seed": rng.randf(),
		})
	var mm_s := MultiMesh.new()
	mm_s.transform_format = MultiMesh.TRANSFORM_3D
	mm_s.use_colors = true
	mm_s.mesh = _make_quad_mesh(Vector2(1.0, 1.0))
	mm_s.instance_count = smoke_count
	_mat_smoke = ShaderMaterial.new()
	_mat_smoke.shader = SH_SMOKE_V2
	_mm_smoke = MultiMeshInstance3D.new()
	_mm_smoke.multimesh = mm_s
	_mm_smoke.material_override = _mat_smoke
	_mm_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm_smoke)

	_light_a = OmniLight3D.new()
	_light_a.light_color = Color(1.0, 0.56, 0.18)
	_light_a.omni_range = 2.4
	_light_a.shadow_enabled = false
	_light_a.position = from_pos + fwd * 0.20
	add_child(_light_a)

	_light_b = OmniLight3D.new()
	_light_b.light_color = Color(1.0, 0.54, 0.20)
	_light_b.omni_range = 3.0
	_light_b.shadow_enabled = false
	_light_b.position = to_pos - fwd * 0.22
	add_child(_light_b)

	draw_call_estimate = 5


func _build_burning_hands(rng: RandomNumberGenerator) -> void:
	var flat_to := Vector3(to_pos.x, to_pos.y + 0.08, to_pos.z)
	var ab: Vector3 = flat_to - from_pos
	var reach: float = maxf(ab.length(), 0.5)
	var fwd: Vector3 = ab / reach
	var side: Vector3 = fwd.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	else:
		side = side.normalized()
	var up: Vector3 = side.cross(fwd).normalized()

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u_segs := 14
	var v_segs := 6
	var half_fan: float = minf(0.36 * reach, 1.24)
	var layers: Array[Array] = [
		[0.0,   0.56, 0.00, 0.0],
		[22.0,  0.88, 0.04, 0.35],
		[-22.0, 0.88, 0.04, 0.40],
		[56.0,  0.70, 0.15, 0.62],
		[-56.0, 0.70, 0.15, 0.68],
		[4.0,   1.06, 0.17, 0.92],
	]
	tri_count = 0

	for lcfg: Array in layers:
		var roll: float = deg_to_rad(float(lcfg[0]))
		var hw_mul: float = float(lcfg[1])
		var y_off: float = float(lcfg[2])
		var lw: float = float(lcfg[3])
		var span_dir: Vector3 = (side * cos(roll) + up * sin(roll)).normalized()
		var nrm_dir: Vector3 = (-side * sin(roll) + up * cos(roll)).normalized()
		var lcol := Color(lw, 0.0, 0.0, 1.0)
		for iu: int in range(u_segs):
			var u0: float = float(iu) / float(u_segs)
			var u1: float = float(iu + 1) / float(u_segs)
			var w0: float = lerpf(0.09, half_fan * hw_mul, pow(u0, 0.62))
			var w1: float = lerpf(0.09, half_fan * hw_mul, pow(u1, 0.62))
			var c0: Vector3 = from_pos + fwd * (reach * u0) + Vector3.UP * (y_off * u0)
			var c1: Vector3 = from_pos + fwd * (reach * u1) + Vector3.UP * (y_off * u1)
			for iv: int in range(v_segs):
				var v0: float = float(iv) / float(v_segs)
				var v1: float = float(iv + 1) / float(v_segs)
				var s0: float = v0 * 2.0 - 1.0
				var s1: float = v1 * 2.0 - 1.0
				var arc00: Vector3 = nrm_dir * ((1.0 - s0 * s0) * 0.07 * u0)
				var arc01: Vector3 = nrm_dir * ((1.0 - s1 * s1) * 0.07 * u0)
				var arc10: Vector3 = nrm_dir * ((1.0 - s0 * s0) * 0.07 * u1)
				var arc11: Vector3 = nrm_dir * ((1.0 - s1 * s1) * 0.07 * u1)
				_add_quad(
					st,
					c0 + span_dir * (s0 * w0) + arc00,
					c0 + span_dir * (s1 * w0) + arc01,
					c1 + span_dir * (s1 * w1) + arc11,
					c1 + span_dir * (s0 * w1) + arc10,
					Vector2(u0, v0), Vector2(u1, v1), nrm_dir, lcol
				)
				tri_count += 2

	_mat_main = ShaderMaterial.new()
	_mat_main.shader = SH_FAN
	_mat_main.set_shader_parameter("arrive_share", arrive_share)
	_mat_main.set_shader_parameter("flame_end", flame_end)
	_mesh_main = MeshInstance3D.new()
	_mesh_main.mesh = st.commit()
	_mesh_main.material_override = _mat_main
	_mesh_main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_main)

	var st_g := SurfaceTool.new()
	st_g.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g_start := Vector3(from_pos.x, _floor_y + 0.025, from_pos.z)
	var g_fwd: Vector3 = Vector3(fwd.x, 0.0, fwd.z)
	g_fwd = g_fwd.normalized() if g_fwd.length() > 0.01 else Vector3.FORWARD
	var g_side: Vector3 = g_fwd.cross(Vector3.UP).normalized()
	var g_len: float = reach * 1.18
	var g_hw: float = half_fan * 1.75
	for iu: int in range(10):
		var u0: float = float(iu) / 10.0
		var u1: float = float(iu + 1) / 10.0
		var gw0: float = lerpf(0.38, g_hw, pow(u0, 0.65))
		var gw1: float = lerpf(0.38, g_hw, pow(u1, 0.65))
		var gc0: Vector3 = g_start + g_fwd * (g_len * u0)
		var gc1: Vector3 = g_start + g_fwd * (g_len * u1)
		for iv: int in range(6):
			var v0: float = float(iv) / 6.0
			var v1: float = float(iv + 1) / 6.0
			var s0: float = v0 * 2.0 - 1.0
			var s1: float = v1 * 2.0 - 1.0
			_add_quad(
				st_g,
				gc0 + g_side * (s0 * gw0),
				gc0 + g_side * (s1 * gw0),
				gc1 + g_side * (s1 * gw1),
				gc1 + g_side * (s0 * gw1),
				Vector2(u0, v0), Vector2(u1, v1), Vector3.UP, Color.WHITE
			)
			tri_count += 2

	_mat_ground = ShaderMaterial.new()
	_mat_ground.shader = SH_GROUND
	_mat_ground.set_shader_parameter("is_cone", 1.0)
	_mat_ground.set_shader_parameter("glow_color", Color(1.0, 0.48, 0.12))
	_mesh_ground = MeshInstance3D.new()
	_mesh_ground.mesh = st_g.commit()
	_mesh_ground.material_override = _mat_ground
	_mesh_ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_ground)

	_mat_hand = ShaderMaterial.new()
	_mat_hand.shader = SH_GROUND
	_mat_hand.set_shader_parameter("is_cone", 0.0)
	_mat_hand.set_shader_parameter("glow_color", Color(1.0, 0.78, 0.36))
	_mesh_hand = MeshInstance3D.new()
	_mesh_hand.mesh = _make_quad_mesh(Vector2(0.28, 0.28))
	_mesh_hand.material_override = _mat_hand
	_mesh_hand.position = from_pos + fwd * 0.06
	_mesh_hand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_hand)

	spark_count = 48
	_spark_seeds.clear()
	for i: int in spark_count:
		_spark_seeds.append({
			"u": rng.randf(),
			"lat": (rng.randf() - 0.5) * 2.0,
			"up": (rng.randf() - 0.35) * 0.9,
			"rise": 0.25 + rng.randf() * 0.55,
			"size": 0.032 + rng.randf() * 0.048,
			"speed": 0.75 + rng.randf() * 0.6,
			"phase": rng.randf(),
		})
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _make_quad_mesh(Vector2(1.0, 1.0))
	mm.instance_count = spark_count
	_mat_spark = ShaderMaterial.new()
	_mat_spark.shader = SH_SPARK_V1
	_mat_spark.set_shader_parameter("spark_color", Color(1.0, 0.58, 0.16))
	_mat_spark.set_shader_parameter("brightness", 1.7)
	_mm_sparks = MultiMeshInstance3D.new()
	_mm_sparks.multimesh = mm
	_mm_sparks.material_override = _mat_spark
	_mm_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm_sparks)

	smoke_count = 14
	_smoke_seeds.clear()
	for i: int in smoke_count:
		_smoke_seeds.append({
			"u": 0.45 + rng.randf() * 0.55,
			"lat": (rng.randf() - 0.5) * 1.4,
			"rise": 0.45 + rng.randf() * 0.65,
			"size": 0.28 + rng.randf() * 0.28,
			"delay": rng.randf() * 0.22,
		})
	var mm_s := MultiMesh.new()
	mm_s.transform_format = MultiMesh.TRANSFORM_3D
	mm_s.use_colors = true
	mm_s.mesh = _make_quad_mesh(Vector2(1.0, 1.0))
	mm_s.instance_count = smoke_count
	_mat_smoke = ShaderMaterial.new()
	_mat_smoke.shader = SH_SMOKE_V1
	_mm_smoke = MultiMeshInstance3D.new()
	_mm_smoke.multimesh = mm_s
	_mm_smoke.material_override = _mat_smoke
	_mm_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm_smoke)

	_light_a = OmniLight3D.new()
	_light_a.light_color = Color(1.0, 0.55, 0.18)
	_light_a.omni_range = 3.0
	_light_a.shadow_enabled = false
	_light_a.position = from_pos + fwd * (reach * 0.35) + Vector3(0.0, 0.15, 0.0)
	add_child(_light_a)

	_light_b = OmniLight3D.new()
	_light_b.light_color = Color(1.0, 0.46, 0.14)
	_light_b.omni_range = 3.4
	_light_b.shadow_enabled = false
	_light_b.position = from_pos + fwd * (reach * 0.85) + Vector3(0.0, 0.20, 0.0)
	add_child(_light_b)

	draw_call_estimate = 5


func _add_quad(st: SurfaceTool, p00: Vector3, p01: Vector3, p11: Vector3, p10: Vector3, uv0: Vector2, uv1: Vector2, nrm: Vector3, col: Color) -> void:
	var uvs: Array[Vector2] = [
		Vector2(uv0.x, uv0.y),
		Vector2(uv0.x, uv1.y),
		Vector2(uv1.x, uv1.y),
		Vector2(uv1.x, uv0.y),
	]
	var pts: Array[Vector3] = [p00, p01, p11, p10]
	for idx: int in [0, 1, 2, 0, 2, 3]:
		st.set_color(col)
		st.set_normal(nrm)
		st.set_uv(uvs[idx])
		st.add_vertex(pts[idx])


func set_progress(p: float) -> void:
	progress = clampf(p, 0.0, 1.0)
	if _mat_main:
		_mat_main.set_shader_parameter("progress", progress)

	if kind == Kind.RAYS:
		_update_rays(progress)
	else:
		_update_burning_hands(progress)


func orient_billboards(cam: Camera3D) -> void:
	if cam == null:
		return
	var basis_cam: Basis = cam.global_transform.basis
	if _mesh_hand:
		_mesh_hand.global_basis = basis_cam
	if _mesh_hit:
		_mesh_hit.global_basis = basis_cam


func get_active_lights() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if _light_a and _light_a.light_energy > 0.02:
		out.append({"pos": _light_a.global_position, "range": _light_a.omni_range, "energy": _light_a.light_energy})
	if _light_b and _light_b.light_energy > 0.02:
		out.append({"pos": _light_b.global_position, "range": _light_b.omni_range, "energy": _light_b.light_energy})
	return out


func _update_rays(p: float) -> void:
	var arrive: float = arrive_share
	var front: float = minf(p / arrive, 1.0)
	var tail: float = clampf((p - 0.54) / 0.46, 0.0, 1.0)
	var fade_out: float = 1.0 - _smoothstep(0.72, 1.0, p)
	var hand_i: float = (1.0 - tail) * clampf(p / 0.06, 0.0, 1.0) * fade_out
	if _mat_hand:
		_mat_hand.set_shader_parameter("intensity", hand_i * 0.68)

	var hit_s: float = clampf((p - arrive) / (1.0 - arrive), 0.0, 1.0)
	var hit_flash: float = (sin(minf(hit_s / 0.28, 1.0) * PI) * 0.62 + (1.0 - hit_s) * 0.24) * fade_out if p >= arrive else 0.0
	if _mat_hit:
		_mat_hit.set_shader_parameter("intensity", hit_flash)

	if _light_a:
		_light_a.light_energy = 1.9 * hand_i
	if _light_b:
		_light_b.light_energy = (2.5 * clampf(1.0 - hit_s * 0.82, 0.0, 1.0)) if p >= arrive else 0.0

	var ab: Vector3 = to_pos - from_pos
	var fwd: Vector3 = ab.normalized() if ab.length() > 0.001 else Vector3.FORWARD
	var side: Vector3 = fwd.cross(Vector3.UP)
	side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	var mm: MultiMesh = _mm_sparks.multimesh
	for i: int in spark_count:
		var sd: Dictionary = _spark_seeds[i]
		var pos := Vector3.ZERO
		var a := 0.0
		var sz: float = float(sd["size"])
		var m := str(sd["mode"])
		var col_hot: Color = Color(1.0, 0.82, 0.34).lerp(Color(1.0, 0.46, 0.10), float(sd["hot"]))
		if m == "hit":
			if p >= arrive:
				var hs: float = clampf(hit_s * 1.25 - float(sd["phase"]) * 0.18, 0.0, 1.0)
				var ang: float = float(sd["ang"])
				var rad: float = float(sd["rad"]) * (0.18 + 0.95 * hs)
				pos = to_pos + Vector3(cos(ang) * rad * 0.65, sin(ang) * rad * 0.55 + hs * 0.42, sin(ang * 1.3) * rad * 0.55)
				a = sin(hs * PI) * (1.0 - hs * 0.45) * fade_out
		elif m == "nozzle":
			var u: float = fmod(float(sd["u"]) + p * 0.80, 0.36)
			if u <= front and u >= tail * 0.6:
				var age: float = fmod(p * 1.8 + float(sd["phase"]), 1.0)
				var w_at: float = _rays_width(u)
				pos = from_pos.lerp(to_pos, u) + side * (float(sd["lat"]) * w_at * 6.0) + Vector3.UP * (float(sd["vert"]) * w_at * 5.0 + age * float(sd["rise"]) * 0.65)
				a = (1.0 - u / 0.36) * (1.0 - age * 0.55) * hand_i
		else:
			var u: float = fmod(float(sd["u"]) + p * float(sd["speed"]), 1.0)
			if u <= front and u >= tail * 0.92:
				var curve: PackedVector3Array = _ray_curves[int(sd["curve"])]
				var fi: float = u * float(curve.size() - 1)
				var idx0: int = mini(int(fi), curve.size() - 2)
				var base_pt: Vector3 = curve[idx0].lerp(curve[idx0 + 1], fi - float(idx0))
				var age: float = fmod(p * 1.5 + float(sd["phase"]), 1.0)
				pos = base_pt + side * float(sd["lat"]) * (0.5 + age * 0.9) + Vector3.UP * (float(sd["vert"]) + age * float(sd["rise"]))
				a = sin(u * PI) * (1.0 - age * 0.55) * fade_out
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), pos))
		mm.set_instance_color(i, Color(col_hot.r, col_hot.g, col_hot.b, a))

	var mm_s: MultiMesh = _mm_smoke.multimesh
	for i: int in smoke_count:
		var sd: Dictionary = _smoke_seeds[i]
		var a := 0.0
		var pos: Vector3 = to_pos
		var sz: float = float(sd["size"])
		var lit: float = float(sd["lit"])
		var is_hit: bool = bool(sd["is_hit"])
		if is_hit:
			if p >= arrive:
				var st_t: float = clampf((hit_s - float(sd["delay"])) / 0.85, 0.0, 1.0)
				if st_t > 0.0 and st_t < 1.0:
					pos = to_pos + fwd * float(sd["fwd_off"]) + side * float(sd["lat"]) + Vector3.UP * (float(sd["y_base"]) + st_t * float(sd["rise"]))
					a = sin(pow(st_t, 0.65) * PI) * (1.0 - st_t * 0.35)
					sz *= (0.75 + st_t * 0.95)
					lit *= (1.0 - st_t * 0.55)
		else:
			var u: float = float(sd["u"])
			var u_arrive: float = arrive * u
			if p >= u_arrive:
				var local_t: float = clampf((p - u_arrive - float(sd["delay"]) * 0.5) / 0.72, 0.0, 1.0)
				if local_t > 0.0 and local_t < 1.0:
					var base_pt: Vector3 = from_pos.lerp(to_pos, u)
					pos = base_pt + side * float(sd["lat"]) + Vector3.UP * (float(sd["y_base"]) + local_t * float(sd["rise"]))
					a = sin(pow(local_t, 0.55) * PI) * (1.0 - local_t * 0.30) * 0.92
					sz *= (0.72 + local_t * 0.90)
					lit *= (1.0 - local_t * 0.50) * (1.0 - tail * 0.65)
		mm_s.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), pos))
		mm_s.set_instance_color(i, Color(lit, float(sd["seed"]), 0.0, a))


func _update_burning_hands(p: float) -> void:
	var arrive: float = arrive_share
	var fend: float = flame_end
	var front: float = minf(p / arrive, 1.0)
	var back: float = clampf((p - fend * 0.55) / (fend * 0.45), 0.0, 1.0)
	var hand_i: float = (1.0 - clampf(back * 2.5, 0.0, 1.0)) * clampf(p / 0.08, 0.0, 1.0)
	var fade_out: float = 1.0 - clampf((p - 0.68) / 0.32, 0.0, 1.0)
	var glow_i: float = front * (1.0 - back * 0.75) * fade_out

	if _mat_hand:
		_mat_hand.set_shader_parameter("intensity", hand_i * 0.95)
	if _mat_ground:
		_mat_ground.set_shader_parameter("intensity", glow_i * 1.15)
	if _light_a:
		_light_a.light_energy = 2.6 * glow_i
	if _light_b:
		_light_b.light_energy = 2.2 * glow_i * front

	var flat_to := Vector3(to_pos.x, _floor_y + (from_pos.y - _floor_y) * 0.72, to_pos.z)
	var ab: Vector3 = flat_to - from_pos
	var reach: float = maxf(ab.length(), 0.5)
	var fwd: Vector3 = ab / reach
	var side: Vector3 = fwd.cross(Vector3.UP)
	side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	var half_fan: float = minf(0.28 * reach, 1.08)

	var mm: MultiMesh = _mm_sparks.multimesh
	for i: int in spark_count:
		var sd: Dictionary = _spark_seeds[i]
		var u: float = fmod(float(sd["u"]) + p * float(sd["speed"]), 1.0)
		var a := 0.0
		var pos: Vector3 = from_pos
		var sz: float = float(sd["size"])
		if u <= front and u >= back * 0.85:
			var lat: float = float(sd["lat"]) * half_fan * u
			var age: float = fmod(p * 1.3 + float(sd["phase"]), 1.0)
			pos = from_pos + fwd * (reach * u) + side * lat + Vector3.UP * (float(sd["up"]) * half_fan * u + age * float(sd["rise"]))
			a = sin(clampf(u, 0.0, 1.0) * PI) * (1.0 - age * 0.5) * fade_out
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), pos))
		mm.set_instance_color(i, Color(1.0, 0.8, 0.5, a))

	var mm_s: MultiMesh = _mm_smoke.multimesh
	for i: int in smoke_count:
		var sd: Dictionary = _smoke_seeds[i]
		var st_t: float = clampf((p - 0.18 - float(sd["delay"])) / 0.80, 0.0, 1.0)
		var a := 0.0
		var pos: Vector3 = from_pos
		var sz: float = float(sd["size"])
		if st_t > 0.0 and st_t < 1.0:
			var u: float = float(sd["u"])
			pos = from_pos + fwd * (reach * u) + side * (float(sd["lat"]) * half_fan * u) + Vector3.UP * (0.25 + st_t * float(sd["rise"]))
			a = sin(st_t * PI) * 0.85
			sz *= (0.75 + st_t * 0.85)
		mm_s.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), pos))
		mm_s.set_instance_color(i, Color(1.0, 1.0, 1.0, a))
