extends Node3D
class_name VfxZauber

const REGEL_PFAD := "res://regeln/vfx_zauber.json"

const SH_RAYS := preload("res://shader/vfx_glutstrahl_v3.gdshader")
const SH_FAN := preload("res://shader/vfx_flammenfaecher.gdshader")
const SH_GROUND := preload("res://shader/vfx_bodenlicht.gdshader")
const SH_SPARK_V1 := preload("res://shader/vfx_funken.gdshader")
const SH_SPARK_V2 := preload("res://shader/vfx_funken_v2.gdshader")
const SH_SMOKE_V1 := preload("res://shader/vfx_rauch.gdshader")
const SH_SMOKE_V2 := preload("res://shader/vfx_rauch_v2.gdshader")

enum Kind { RAYS, BURNING_HANDS }

# Reine Mathematik-/Einheitskonstanten (Skalar 0/1/2/3/-1/0.5, Hermite-Glaettung, Schutz gegen Nulldivision/Nullvektor)
const UNIT_ZERO := 0.0
const UNIT_ONE := 1.0
const UNIT_HALF := 0.5
const QUAD_DOUBLE := 2.0
const HERMITE_A := 3.0
const HERMITE_B := 2.0
const EPS_DIV := 0.0001
const EPS_LEN := 0.001
const EPS_ORTHO := 0.01

static var _reg: Dictionary = {}

var kind: int = Kind.RAYS
var from_pos: Vector3 = Vector3.ZERO
var to_pos: Vector3 = Vector3.ZERO
var progress: float = 0.0
var duration_s: float = 0.0
var arrive_share: float = 0.0
var flame_end: float = 0.0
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


static func regel() -> Dictionary:
	if _reg.is_empty():
		if not FileAccess.file_exists(REGEL_PFAD):
			push_error("vfx_zauber: Regeldatei fehlt: %s" % REGEL_PFAD)
			return {}
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGEL_PFAD))
		if not (j is Dictionary):
			push_error("vfx_zauber: Regeldatei ungueltig: %s" % REGEL_PFAD)
			return {}
		var d: Dictionary = j as Dictionary
		for pflicht: String in ["allgemein", "rays", "burning_hands"]:
			if not d.has(pflicht):
				push_error("vfx_zauber.json: Pflichtabschnitt '%s' fehlt" % pflicht)
				return {}
		_reg = d
	return _reg


## Shader eines Zaubers, zum Vorbereiten unter der Kampfblende (vorbereiten.gd)
static func shader_fuer(p_kind: int) -> Array[Shader]:
	if p_kind == Kind.RAYS:
		return [SH_RAYS, SH_GROUND, SH_SPARK_V2, SH_SMOKE_V2]
	return [SH_FAN, SH_GROUND, SH_SPARK_V1, SH_SMOKE_V1]


static func _color3(arr: Array) -> Color:
	return Color(float(arr[0]), float(arr[1]), float(arr[2]))


static func _vec2(arr: Array) -> Vector2:
	return Vector2(float(arr[0]), float(arr[1]))


func _smoothstep(e0: float, e1: float, x: float) -> float:
	var t: float = clampf((x - e0) / maxf(e1 - e0, EPS_DIV), UNIT_ZERO, UNIT_ONE)
	return t * t * (HERMITE_A - HERMITE_B * t)


func setup(p_kind: int, p_from: Vector3, p_to: Vector3, p_seed: int, p_duration_s: float, p_arrive_share: float, p_flame_end: float, p_floor_y: float) -> void:
	var reg: Dictionary = regel()
	if reg.is_empty():
		return
	if p_duration_s <= UNIT_ZERO:
		push_error("vfx_zauber: p_duration_s muss > 0 sein (erhalten: %s)" % p_duration_s)
		return
	var alg: Dictionary = reg["allgemein"] as Dictionary
	kind = p_kind
	from_pos = p_from
	to_pos = p_to
	duration_s = p_duration_s
	arrive_share = clampf(p_arrive_share, float(alg["min_arrive_share"]), float(alg["max_arrive_share"]))
	if kind == Kind.BURNING_HANDS:
		flame_end = clampf(p_flame_end, arrive_share + float(alg["min_flame_gap"]), float(alg["max_flame_end"]))
	else:
		flame_end = UNIT_ZERO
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
		_build_rays(rng, reg)
	else:
		_build_burning_hands(rng, reg)

	set_progress(UNIT_ZERO)


func _make_quad_mesh(size: Vector2) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = size
	return q


func _rays_width(u: float, br: Dictionary) -> float:
	var flare: float = _smoothstep(UNIT_ZERO, float(br["flare_u"]), u)
	var cone_taper: float = lerpf(UNIT_ONE, float(br["taper_min"]), pow(u, float(br["taper_pow"])))
	var impact_flare: float = float(br["impact_flare"]) * pow(u, float(br["impact_pow"]))
	return lerpf(float(br["start_halbbreite_m"]), float(br["max_halbbreite_m"]), flare) * cone_taper + impact_flare


func _build_rays(rng: RandomNumberGenerator, reg: Dictionary) -> void:
	var alg: Dictionary = reg["allgemein"] as Dictionary
	var cfg: Dictionary = reg["rays"] as Dictionary
	var br: Dictionary = cfg["breite"] as Dictionary

	var ab: Vector3 = to_pos - from_pos
	var dist: float = maxf(ab.length(), float(cfg["min_dist_m"]))
	var fwd: Vector3 = ab / dist
	var side: Vector3 = fwd.cross(Vector3.UP)
	if side.length() < EPS_ORTHO:
		side = Vector3.RIGHT
	else:
		side = side.normalized()
	var up: Vector3 = side.cross(fwd).normalized()

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u_segs: int = int(cfg["u_segs"])
	var v_segs: int = int(cfg["v_segs"])
	var swirl_mul: float = float(cfg["swirl_mul"])
	var arc_h: float = float(cfg["arc_hoehe_m"])
	tri_count = 0

	var layers: Array = cfg["schichten"] as Array
	_ray_curves.clear()
	for lcfg_v: Variant in layers:
		var lcfg: Dictionary = lcfg_v as Dictionary
		var base_roll: float = deg_to_rad(float(lcfg["roll_deg"]))
		var hw_mul: float = float(lcfg["hw_mul"])
		var lw: float = float(lcfg["lw"])
		var twist: float = float(lcfg["twist"])
		var amp: float = float(lcfg["amp"])
		var phase: float = float(lcfg["phase"])
		var y_lift: float = float(lcfg["y_lift"])
		var lcol := Color(lw, UNIT_ZERO, UNIT_ZERO, UNIT_ONE)

		var centers := PackedVector3Array()
		for iu: int in range(u_segs + 1):
			var u: float = float(iu) / float(u_segs)
			var arch: float = sin(u * PI)
			var swirl_ang: float = phase + u * twist * swirl_mul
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

			var w0: float = _rays_width(u0, br) * hw_mul
			var w1: float = _rays_width(u1, br) * hw_mul
			var c0: Vector3 = centers[iu]
			var c1: Vector3 = centers[iu + 1]

			for iv: int in range(v_segs):
				var v0: float = float(iv) / float(v_segs)
				var v1: float = float(iv + 1) / float(v_segs)
				var s0: float = v0 * QUAD_DOUBLE - UNIT_ONE
				var s1: float = v1 * QUAD_DOUBLE - UNIT_ONE
				var arc00: Vector3 = nrm0 * ((UNIT_ONE - s0 * s0) * arc_h * sin(u0 * PI))
				var arc01: Vector3 = nrm0 * ((UNIT_ONE - s1 * s1) * arc_h * sin(u0 * PI))
				var arc10: Vector3 = nrm1 * ((UNIT_ONE - s0 * s0) * arc_h * sin(u1 * PI))
				var arc11: Vector3 = nrm1 * ((UNIT_ONE - s1 * s1) * arc_h * sin(u1 * PI))

				var p00: Vector3 = c0 + span0 * (s0 * w0) + arc00
				var p01: Vector3 = c0 + span0 * (s1 * w0) + arc01
				var p10: Vector3 = c1 + span1 * (s0 * w1) + arc10
				var p11: Vector3 = c1 + span1 * (s1 * w1) + arc11
				_add_quad(st, p00, p01, p11, p10, Vector2(u0, v0), Vector2(u1, v1), (nrm0 + nrm1).normalized(), lcol)
				tri_count += 2

	_mat_main = ShaderMaterial.new()
	_mat_main.shader = SH_RAYS
	_mat_main.set_shader_parameter("arrive_share", arrive_share)
	_mat_main.set_shader_parameter("seed_offset", rng.randf() * float(alg["seed_scale"]))
	# Zeitwerte und Glutfarben des Strahl-Shaders aus der Wertedatei (keine Zahl doppelt im Shader)
	var zv_sh: Dictionary = cfg["zeitverlauf"] as Dictionary
	for zk: String in ["tail_start", "tail_len", "fade_start"]:
		_mat_main.set_shader_parameter(zk, float(zv_sh[zk]))
	var sh_cfg: Dictionary = cfg["shader"] as Dictionary
	for sk: String in sh_cfg:
		var sv: Variant = sh_cfg[sk]
		if sv is Array:
			var sc: Color = _color3(sv as Array)
			_mat_main.set_shader_parameter(sk, Vector3(sc.r, sc.g, sc.b))
		else:
			_mat_main.set_shader_parameter(sk, float(sv))

	_mesh_main = MeshInstance3D.new()
	_mesh_main.mesh = st.commit()
	_mesh_main.material_override = _mat_main
	_mesh_main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_main)

	var hg: Dictionary = cfg["hand_glut"] as Dictionary
	_mat_hand = ShaderMaterial.new()
	_mat_hand.shader = SH_GROUND
	_mat_hand.set_shader_parameter("is_cone", UNIT_ZERO)
	_mat_hand.set_shader_parameter("glow_color", _color3(hg["color"] as Array))
	_mesh_hand = MeshInstance3D.new()
	_mesh_hand.mesh = _make_quad_mesh(_vec2(hg["quad_m"] as Array))
	_mesh_hand.material_override = _mat_hand
	_mesh_hand.position = from_pos + fwd * float(hg["fwd_off_m"])
	_mesh_hand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_hand)

	var zg: Dictionary = cfg["ziel_glut"] as Dictionary
	_mat_hit = ShaderMaterial.new()
	_mat_hit.shader = SH_GROUND
	_mat_hit.set_shader_parameter("is_cone", UNIT_ZERO)
	_mat_hit.set_shader_parameter("glow_color", _color3(zg["color"] as Array))
	_mesh_hit = MeshInstance3D.new()
	_mesh_hit.mesh = _make_quad_mesh(_vec2(zg["quad_m"] as Array))
	_mesh_hit.material_override = _mat_hit
	_mesh_hit.position = to_pos
	_mesh_hit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_hit)

	var fk: Dictionary = cfg["funken"] as Dictionary
	spark_count = int(fk["count"])
	var nozzle_n: int = int(fk["nozzle_count"])
	var beam_end: int = int(fk["beam_end_idx"])
	var nozzle_u_max: float = float(fk["nozzle_u_max"])
	var lat_span: float = float(fk["lat_span"])
	var vert_off: float = float(fk["vert_off"])
	var vert_span: float = float(fk["vert_span"])
	var rise_min: float = float(fk["rise_min"])
	var rise_span: float = float(fk["rise_span"])
	var size_min: float = float(fk["size_min"])
	var size_span: float = float(fk["size_span"])
	var speed_min: float = float(fk["speed_min"])
	var speed_span: float = float(fk["speed_span"])
	var rad_min: float = float(fk["rad_min"])
	var rad_span: float = float(fk["rad_span"])
	_spark_seeds.clear()
	for i: int in spark_count:
		var mode := "beam"
		if i < nozzle_n:
			mode = "nozzle"
		elif i >= beam_end:
			mode = "hit"
		_spark_seeds.append({
			"mode": mode,
			"curve": i % _ray_curves.size(),
			"u": rng.randf() * nozzle_u_max if mode == "nozzle" else rng.randf(),
			"lat": (rng.randf() - UNIT_HALF) * lat_span,
			"vert": (rng.randf() - vert_off) * vert_span,
			"rise": rise_min + rng.randf() * rise_span,
			"size": size_min + rng.randf() * size_span,
			"speed": speed_min + rng.randf() * speed_span,
			"phase": rng.randf(),
			"ang": rng.randf() * TAU,
			"rad": rad_min + rng.randf() * rad_span,
			"hot": rng.randf(),
		})

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _make_quad_mesh(Vector2(UNIT_ONE, UNIT_ONE))
	mm.instance_count = spark_count
	_mat_spark = ShaderMaterial.new()
	_mat_spark.shader = SH_SPARK_V2
	_mat_spark.set_shader_parameter("brightness", float(fk["brightness"]))
	_mat_spark.set_shader_parameter("deckung", float(fk["deckung"]))
	_mm_sparks = MultiMeshInstance3D.new()
	_mm_sparks.multimesh = mm
	_mm_sparks.material_override = _mat_spark
	_mm_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm_sparks)

	var rk: Dictionary = cfg["rauch"] as Dictionary
	smoke_count = int(rk["count"])
	var beam_smoke_n: int = int(rk["beam_count"])
	var u_start: float = float(rk["u_start"])
	var u_span: float = float(rk["u_span"])
	var u_jit: float = float(rk["u_jitter"])
	var lat_beam: float = float(rk["lat_beam"])
	var lat_hit: float = float(rk["lat_hit"])
	var fwd_off_span: float = float(rk["fwd_off_span"])
	_smoke_seeds.clear()
	for i: int in smoke_count:
		var is_hit: bool = i >= beam_smoke_n
		_smoke_seeds.append({
			"is_hit": is_hit,
			"u": (u_start + (float(i) / float(beam_smoke_n)) * u_span + rng.randf() * u_jit) if not is_hit else UNIT_ONE,
			"lat": (rng.randf() - UNIT_HALF) * (lat_beam if not is_hit else lat_hit),
			"fwd_off": (rng.randf() - UNIT_HALF) * fwd_off_span,
			"y_base": (float(rk["y_base_beam_min"]) + rng.randf() * float(rk["y_base_beam_span"])) if not is_hit else (float(rk["y_base_hit_min"]) + rng.randf() * float(rk["y_base_hit_span"])),
			"rise": (float(rk["rise_beam_min"]) + rng.randf() * float(rk["rise_beam_span"])) if not is_hit else (float(rk["rise_hit_min"]) + rng.randf() * float(rk["rise_hit_span"])),
			"size": (float(rk["size_beam_min"]) + rng.randf() * float(rk["size_beam_span"])) if not is_hit else (float(rk["size_hit_min"]) + rng.randf() * float(rk["size_hit_span"])),
			"delay": rng.randf() * float(rk["delay_span"]),
			"lit": float(rk["lit_min"]) + rng.randf() * float(rk["lit_span"]),
			"seed": rng.randf(),
		})
	var mm_s := MultiMesh.new()
	mm_s.transform_format = MultiMesh.TRANSFORM_3D
	mm_s.use_colors = true
	mm_s.mesh = _make_quad_mesh(Vector2(UNIT_ONE, UNIT_ONE))
	mm_s.instance_count = smoke_count
	_mat_smoke = ShaderMaterial.new()
	_mat_smoke.shader = SH_SMOKE_V2
	_mat_smoke.set_shader_parameter("dichte", float(rk["dichte"]))
	_mm_smoke = MultiMeshInstance3D.new()
	_mm_smoke.multimesh = mm_s
	_mm_smoke.material_override = _mat_smoke
	_mm_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm_smoke)

	var la: Dictionary = cfg["licht_hand"] as Dictionary
	_light_a = OmniLight3D.new()
	_light_a.light_color = _color3(la["color"] as Array)
	_light_a.omni_range = float(la["omni_range"])
	_light_a.shadow_enabled = false
	_light_a.position = from_pos + fwd * float(la["fwd_off_m"])
	add_child(_light_a)

	var lb: Dictionary = cfg["licht_ziel"] as Dictionary
	_light_b = OmniLight3D.new()
	_light_b.light_color = _color3(lb["color"] as Array)
	_light_b.omni_range = float(lb["omni_range"])
	_light_b.shadow_enabled = false
	_light_b.position = to_pos + fwd * float(lb["fwd_off_m"])
	add_child(_light_b)

	draw_call_estimate = int(alg["draw_calls"])


func _build_burning_hands(rng: RandomNumberGenerator, reg: Dictionary) -> void:
	var alg: Dictionary = reg["allgemein"] as Dictionary
	var cfg: Dictionary = reg["burning_hands"] as Dictionary

	var flat_to := Vector3(to_pos.x, to_pos.y + float(cfg["ziel_y_off_m"]), to_pos.z)
	var ab: Vector3 = flat_to - from_pos
	var reach: float = maxf(ab.length(), float(cfg["min_reach_m"]))
	var fwd: Vector3 = ab / reach
	var side: Vector3 = fwd.cross(Vector3.UP)
	if side.length() < EPS_ORTHO:
		side = Vector3.RIGHT
	else:
		side = side.normalized()
	var up: Vector3 = side.cross(fwd).normalized()

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u_segs: int = int(cfg["u_segs"])
	var v_segs: int = int(cfg["v_segs"])
	var half_fan: float = minf(float(cfg["half_fan_ratio"]) * reach, float(cfg["half_fan_max_m"]))
	var w_start: float = float(cfg["start_halbbreite_m"])
	var w_pow: float = float(cfg["breite_pow"])
	var arc_h: float = float(cfg["arc_hoehe_m"])
	var layers: Array = cfg["schichten"] as Array
	tri_count = 0

	for lcfg_v: Variant in layers:
		var lcfg: Dictionary = lcfg_v as Dictionary
		var roll: float = deg_to_rad(float(lcfg["roll_deg"]))
		var hw_mul: float = float(lcfg["hw_mul"])
		var y_off: float = float(lcfg["y_off"])
		var lw: float = float(lcfg["lw"])
		var span_dir: Vector3 = (side * cos(roll) + up * sin(roll)).normalized()
		var nrm_dir: Vector3 = (-side * sin(roll) + up * cos(roll)).normalized()
		var lcol := Color(lw, UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		for iu: int in range(u_segs):
			var u0: float = float(iu) / float(u_segs)
			var u1: float = float(iu + 1) / float(u_segs)
			var w0: float = lerpf(w_start, half_fan * hw_mul, pow(u0, w_pow))
			var w1: float = lerpf(w_start, half_fan * hw_mul, pow(u1, w_pow))
			var c0: Vector3 = from_pos + fwd * (reach * u0) + Vector3.UP * (y_off * u0)
			var c1: Vector3 = from_pos + fwd * (reach * u1) + Vector3.UP * (y_off * u1)
			for iv: int in range(v_segs):
				var v0: float = float(iv) / float(v_segs)
				var v1: float = float(iv + 1) / float(v_segs)
				var s0: float = v0 * QUAD_DOUBLE - UNIT_ONE
				var s1: float = v1 * QUAD_DOUBLE - UNIT_ONE
				var arc00: Vector3 = nrm_dir * ((UNIT_ONE - s0 * s0) * arc_h * u0)
				var arc01: Vector3 = nrm_dir * ((UNIT_ONE - s1 * s1) * arc_h * u0)
				var arc10: Vector3 = nrm_dir * ((UNIT_ONE - s0 * s0) * arc_h * u1)
				var arc11: Vector3 = nrm_dir * ((UNIT_ONE - s1 * s1) * arc_h * u1)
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
	# Glutfarben und Deckung des Faecher-Shaders aus der Wertedatei (keine Zahl doppelt im Shader)
	var sh_cfg: Dictionary = cfg["shader"] as Dictionary
	for sk: String in sh_cfg:
		var sv: Variant = sh_cfg[sk]
		if sv is Array:
			var sc: Color = _color3(sv as Array)
			_mat_main.set_shader_parameter(sk, Vector3(sc.r, sc.g, sc.b))
		else:
			_mat_main.set_shader_parameter(sk, float(sv))
	_mesh_main = MeshInstance3D.new()
	_mesh_main.mesh = st.commit()
	_mesh_main.material_override = _mat_main
	_mesh_main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_main)

	var bl: Dictionary = cfg["bodenlicht"] as Dictionary
	var st_g := SurfaceTool.new()
	st_g.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g_start := Vector3(from_pos.x, _floor_y + float(bl["y_off_m"]), from_pos.z)
	var g_fwd: Vector3 = Vector3(fwd.x, UNIT_ZERO, fwd.z)
	g_fwd = g_fwd.normalized() if g_fwd.length() > EPS_ORTHO else Vector3.FORWARD
	var g_side: Vector3 = g_fwd.cross(Vector3.UP).normalized()
	var g_len: float = reach * float(bl["len_mul"])
	var g_hw: float = half_fan * float(bl["hw_mul"])
	var gu_segs: int = int(bl["u_segs"])
	var gv_segs: int = int(bl["v_segs"])
	var gw_start: float = float(bl["start_halbbreite_m"])
	var gw_pow: float = float(bl["breite_pow"])
	for iu: int in range(gu_segs):
		var u0: float = float(iu) / float(gu_segs)
		var u1: float = float(iu + 1) / float(gu_segs)
		var gw0: float = lerpf(gw_start, g_hw, pow(u0, gw_pow))
		var gw1: float = lerpf(gw_start, g_hw, pow(u1, gw_pow))
		var gc0: Vector3 = g_start + g_fwd * (g_len * u0)
		var gc1: Vector3 = g_start + g_fwd * (g_len * u1)
		for iv: int in range(gv_segs):
			var v0: float = float(iv) / float(gv_segs)
			var v1: float = float(iv + 1) / float(gv_segs)
			var s0: float = v0 * QUAD_DOUBLE - UNIT_ONE
			var s1: float = v1 * QUAD_DOUBLE - UNIT_ONE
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
	_mat_ground.set_shader_parameter("is_cone", UNIT_ONE)
	_mat_ground.set_shader_parameter("glow_color", _color3(bl["color"] as Array))
	_mesh_ground = MeshInstance3D.new()
	_mesh_ground.mesh = st_g.commit()
	_mesh_ground.material_override = _mat_ground
	_mesh_ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_ground)

	var hg: Dictionary = cfg["hand_glut"] as Dictionary
	_mat_hand = ShaderMaterial.new()
	_mat_hand.shader = SH_GROUND
	_mat_hand.set_shader_parameter("is_cone", UNIT_ZERO)
	_mat_hand.set_shader_parameter("glow_color", _color3(hg["color"] as Array))
	_mesh_hand = MeshInstance3D.new()
	_mesh_hand.mesh = _make_quad_mesh(_vec2(hg["quad_m"] as Array))
	_mesh_hand.material_override = _mat_hand
	_mesh_hand.position = from_pos + fwd * float(hg["fwd_off_m"])
	_mesh_hand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh_hand)

	var fk: Dictionary = cfg["funken"] as Dictionary
	spark_count = int(fk["count"])
	var lat_span: float = float(fk["lat_span"])
	var up_off: float = float(fk["up_off"])
	var up_span: float = float(fk["up_span"])
	var rise_min: float = float(fk["rise_min"])
	var rise_span: float = float(fk["rise_span"])
	var size_min: float = float(fk["size_min"])
	var size_span: float = float(fk["size_span"])
	var speed_min: float = float(fk["speed_min"])
	var speed_span: float = float(fk["speed_span"])
	_spark_seeds.clear()
	for i: int in spark_count:
		_spark_seeds.append({
			"u": rng.randf(),
			"lat": (rng.randf() - UNIT_HALF) * lat_span,
			"up": (rng.randf() - up_off) * up_span,
			"rise": rise_min + rng.randf() * rise_span,
			"size": size_min + rng.randf() * size_span,
			"speed": speed_min + rng.randf() * speed_span,
			"phase": rng.randf(),
		})
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _make_quad_mesh(Vector2(UNIT_ONE, UNIT_ONE))
	mm.instance_count = spark_count
	_mat_spark = ShaderMaterial.new()
	_mat_spark.shader = SH_SPARK_V1
	_mat_spark.set_shader_parameter("spark_color", _color3(fk["color"] as Array))
	_mat_spark.set_shader_parameter("brightness", float(fk["brightness"]))
	_mm_sparks = MultiMeshInstance3D.new()
	_mm_sparks.multimesh = mm
	_mm_sparks.material_override = _mat_spark
	_mm_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm_sparks)

	var rk: Dictionary = cfg["rauch"] as Dictionary
	smoke_count = int(rk["count"])
	var r_u_min: float = float(rk["u_min"])
	var r_u_span: float = float(rk["u_span"])
	var r_lat_span: float = float(rk["lat_span"])
	var r_rise_min: float = float(rk["rise_min"])
	var r_rise_span: float = float(rk["rise_span"])
	var r_size_min: float = float(rk["size_min"])
	var r_size_span: float = float(rk["size_span"])
	var r_delay_span: float = float(rk["delay_span"])
	_smoke_seeds.clear()
	for i: int in smoke_count:
		_smoke_seeds.append({
			"u": r_u_min + rng.randf() * r_u_span,
			"lat": (rng.randf() - UNIT_HALF) * r_lat_span,
			"rise": r_rise_min + rng.randf() * r_rise_span,
			"size": r_size_min + rng.randf() * r_size_span,
			"delay": rng.randf() * r_delay_span,
		})
	var mm_s := MultiMesh.new()
	mm_s.transform_format = MultiMesh.TRANSFORM_3D
	mm_s.use_colors = true
	mm_s.mesh = _make_quad_mesh(Vector2(UNIT_ONE, UNIT_ONE))
	mm_s.instance_count = smoke_count
	_mat_smoke = ShaderMaterial.new()
	_mat_smoke.shader = SH_SMOKE_V1
	_mm_smoke = MultiMeshInstance3D.new()
	_mm_smoke.multimesh = mm_s
	_mm_smoke.material_override = _mat_smoke
	_mm_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm_smoke)

	var la: Dictionary = cfg["licht_hand"] as Dictionary
	_light_a = OmniLight3D.new()
	_light_a.light_color = _color3(la["color"] as Array)
	_light_a.omni_range = float(la["omni_range"])
	_light_a.shadow_enabled = false
	_light_a.position = from_pos + fwd * (reach * float(la["reach_share"])) + Vector3(UNIT_ZERO, float(la["y_off_m"]), UNIT_ZERO)
	add_child(_light_a)

	var lb: Dictionary = cfg["licht_ziel"] as Dictionary
	_light_b = OmniLight3D.new()
	_light_b.light_color = _color3(lb["color"] as Array)
	_light_b.omni_range = float(lb["omni_range"])
	_light_b.shadow_enabled = false
	_light_b.position = from_pos + fwd * (reach * float(lb["reach_share"])) + Vector3(UNIT_ZERO, float(lb["y_off_m"]), UNIT_ZERO)
	add_child(_light_b)

	draw_call_estimate = int(alg["draw_calls"])


func _add_quad(st: SurfaceTool, p00: Vector3, p01: Vector3, p11: Vector3, p10: Vector3, uv0: Vector2, uv1: Vector2, nrm: Vector3, col: Color) -> void:
	var uvs: Array[Vector2] = [
		Vector2(uv0.x, uv0.y),
		Vector2(uv0.x, uv1.y),
		Vector2(uv1.x, uv1.y),
		Vector2(uv1.x, uv0.y),
	]
	var pts: Array[Vector3] = [p00, p01, p11, p10]
	# Standard-Dreiecksreihenfolge fuer ein Viereck (0-1-2, 0-2-3)
	for idx: int in [0, 1, 2, 0, 2, 3]:
		st.set_color(col)
		st.set_normal(nrm)
		st.set_uv(uvs[idx])
		st.add_vertex(pts[idx])


func set_progress(p: float) -> void:
	progress = clampf(p, UNIT_ZERO, UNIT_ONE)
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
	var reg: Dictionary = regel()
	if reg.is_empty():
		return out
	var min_e: float = float((reg["allgemein"] as Dictionary)["light_min_energy"])
	if _light_a and _light_a.light_energy > min_e:
		out.append({"pos": _light_a.global_position, "range": _light_a.omni_range, "energy": _light_a.light_energy})
	if _light_b and _light_b.light_energy > min_e:
		out.append({"pos": _light_b.global_position, "range": _light_b.omni_range, "energy": _light_b.light_energy})
	return out


func _update_rays(p: float) -> void:
	var reg: Dictionary = regel()
	if reg.is_empty():
		return
	var cfg: Dictionary = reg["rays"] as Dictionary
	var zv: Dictionary = cfg["zeitverlauf"] as Dictionary
	var fk: Dictionary = cfg["funken"] as Dictionary

	var arrive: float = arrive_share
	var front: float = minf(p / arrive, UNIT_ONE)
	var tail: float = clampf((p - float(zv["tail_start"])) / float(zv["tail_len"]), UNIT_ZERO, UNIT_ONE)
	var fade_out: float = UNIT_ONE - _smoothstep(float(zv["fade_start"]), UNIT_ONE, p)
	var hand_i: float = (UNIT_ONE - tail) * clampf(p / float(zv["hand_fade_in"]), UNIT_ZERO, UNIT_ONE) * fade_out
	if _mat_hand:
		_mat_hand.set_shader_parameter("intensity", hand_i * float(zv["hand_intensity"]))

	var hit_s: float = clampf((p - arrive) / (UNIT_ONE - arrive), UNIT_ZERO, UNIT_ONE)
	var hit_flash: float = (sin(minf(hit_s / float(zv["hit_flash_peak"]), UNIT_ONE) * PI) * float(zv["hit_flash_mul"]) + (UNIT_ONE - hit_s) * float(zv["hit_tail_mul"])) * fade_out if p >= arrive else UNIT_ZERO
	if _mat_hit:
		_mat_hit.set_shader_parameter("intensity", hit_flash)

	if _light_a:
		_light_a.light_energy = float(zv["light_a_energy"]) * hand_i
	if _light_b:
		_light_b.light_energy = (float(zv["light_b_energy"]) * clampf(UNIT_ONE - hit_s * float(zv["light_b_decay"]), UNIT_ZERO, UNIT_ONE)) if p >= arrive else UNIT_ZERO

	var ab: Vector3 = to_pos - from_pos
	var fwd: Vector3 = ab.normalized() if ab.length() > EPS_LEN else Vector3.FORWARD
	var side: Vector3 = fwd.cross(Vector3.UP)
	side = side.normalized() if side.length() > EPS_ORTHO else Vector3.RIGHT
	var col_a: Color = _color3(fk["color_hot"] as Array)
	var col_b: Color = _color3(fk["color_cool"] as Array)
	var mm: MultiMesh = _mm_sparks.multimesh
	for i: int in spark_count:
		var sd: Dictionary = _spark_seeds[i]
		var pos := Vector3.ZERO
		var a := UNIT_ZERO
		var sz: float = float(sd["size"])
		var m := str(sd["mode"])
		var col_hot: Color = col_a.lerp(col_b, float(sd["hot"]))
		if m == "hit":
			if p >= arrive:
				var hs: float = clampf(hit_s * float(zv["hit_scale"]) - float(sd["phase"]) * float(zv["hit_delay_mul"]), UNIT_ZERO, UNIT_ONE)
				var ang: float = float(sd["ang"])
				var rad: float = float(sd["rad"]) * (float(zv["hit_rad_base"]) + float(zv["hit_rad_mul"]) * hs)
				pos = to_pos + Vector3(cos(ang) * rad * float(zv["hit_x_mul"]), sin(ang) * rad * float(zv["hit_y_mul"]) + hs * float(zv["hit_rise_mul"]), sin(ang * float(zv["hit_z_freq"])) * rad * float(zv["hit_z_mul"]))
				a = sin(hs * PI) * (UNIT_ONE - hs * float(zv["hit_alpha_fade"])) * fade_out
		elif m == "nozzle":
			var u: float = fmod(float(sd["u"]) + p * float(zv["nozzle_speed"]), float(zv["nozzle_wrap"]))
			if u <= front and u >= tail * float(zv["nozzle_tail_mul"]):
				var age: float = fmod(p * float(zv["nozzle_age_speed"]) + float(sd["phase"]), UNIT_ONE)
				var w_at: float = _rays_width(u, cfg["breite"] as Dictionary)
				pos = from_pos.lerp(to_pos, u) + side * (float(sd["lat"]) * w_at * float(zv["nozzle_lat_mul"])) + Vector3.UP * (float(sd["vert"]) * w_at * float(zv["nozzle_vert_mul"]) + age * float(sd["rise"]) * float(zv["nozzle_rise_mul"]))
				a = (UNIT_ONE - u / float(zv["nozzle_wrap"])) * (UNIT_ONE - age * float(zv["nozzle_age_fade"])) * hand_i
		else:
			var u: float = fmod(float(sd["u"]) + p * float(sd["speed"]), UNIT_ONE)
			if u <= front and u >= tail * float(zv["beam_tail_mul"]):
				var curve: PackedVector3Array = _ray_curves[int(sd["curve"])]
				var fi: float = u * float(curve.size() - 1)
				var idx0: int = mini(int(fi), curve.size() - 2)
				var base_pt: Vector3 = curve[idx0].lerp(curve[idx0 + 1], fi - float(idx0))
				var age: float = fmod(p * float(zv["beam_age_speed"]) + float(sd["phase"]), UNIT_ONE)
				pos = base_pt + side * float(sd["lat"]) * (float(zv["beam_lat_base"]) + age * float(zv["beam_lat_age"])) + Vector3.UP * (float(sd["vert"]) + age * float(sd["rise"]))
				a = sin(u * PI) * (UNIT_ONE - age * float(zv["beam_age_fade"])) * fade_out
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), pos))
		mm.set_instance_color(i, Color(col_hot.r, col_hot.g, col_hot.b, a))

	var mm_s: MultiMesh = _mm_smoke.multimesh
	for i: int in smoke_count:
		var sd: Dictionary = _smoke_seeds[i]
		var a := UNIT_ZERO
		var pos: Vector3 = to_pos
		var sz: float = float(sd["size"])
		var lit: float = float(sd["lit"])
		var is_hit: bool = bool(sd["is_hit"])
		if is_hit:
			if p >= arrive:
				var st_t: float = clampf((hit_s - float(sd["delay"])) / float(zv["smoke_hit_dur"]), UNIT_ZERO, UNIT_ONE)
				if st_t > UNIT_ZERO and st_t < UNIT_ONE:
					pos = to_pos + fwd * float(sd["fwd_off"]) + side * float(sd["lat"]) + Vector3.UP * (float(sd["y_base"]) + st_t * float(sd["rise"]))
					a = sin(pow(st_t, float(zv["smoke_hit_pow"])) * PI) * (UNIT_ONE - st_t * float(zv["smoke_hit_alpha_fade"]))
					sz *= (float(zv["smoke_hit_sz_base"]) + st_t * float(zv["smoke_hit_sz_grow"]))
					lit *= (UNIT_ONE - st_t * float(zv["smoke_hit_lit_fade"]))
		else:
			var u: float = float(sd["u"])
			var u_arrive: float = arrive * u
			if p >= u_arrive:
				var local_t: float = clampf((p - u_arrive - float(sd["delay"]) * float(zv["smoke_beam_delay_mul"])) / float(zv["smoke_beam_dur"]), UNIT_ZERO, UNIT_ONE)
				if local_t > UNIT_ZERO and local_t < UNIT_ONE:
					var base_pt: Vector3 = from_pos.lerp(to_pos, u)
					pos = base_pt + side * float(sd["lat"]) + Vector3.UP * (float(sd["y_base"]) + local_t * float(sd["rise"]))
					a = sin(pow(local_t, float(zv["smoke_beam_pow"])) * PI) * (UNIT_ONE - local_t * float(zv["smoke_beam_alpha_fade"])) * float(zv["smoke_beam_alpha_mul"])
					sz *= (float(zv["smoke_beam_sz_base"]) + local_t * float(zv["smoke_beam_sz_grow"]))
					lit *= (UNIT_ONE - local_t * float(zv["smoke_beam_lit_fade"])) * (UNIT_ONE - tail * float(zv["smoke_beam_tail_fade"]))
		mm_s.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), pos))
		mm_s.set_instance_color(i, Color(lit, float(sd["seed"]), UNIT_ZERO, a))


func _update_burning_hands(p: float) -> void:
	var reg: Dictionary = regel()
	if reg.is_empty():
		return
	var cfg: Dictionary = reg["burning_hands"] as Dictionary
	var zv: Dictionary = cfg["zeitverlauf"] as Dictionary

	var arrive: float = arrive_share
	var fend: float = flame_end
	var front: float = minf(p / arrive, UNIT_ONE)
	var back: float = clampf((p - fend * float(zv["back_start_mul"])) / (fend * float(zv["back_len_mul"])), UNIT_ZERO, UNIT_ONE)
	var hand_i: float = (UNIT_ONE - clampf(back * float(zv["hand_back_mul"]), UNIT_ZERO, UNIT_ONE)) * clampf(p / float(zv["hand_fade_in"]), UNIT_ZERO, UNIT_ONE)
	var fade_out: float = UNIT_ONE - clampf((p - float(zv["fade_start"])) / float(zv["fade_len"]), UNIT_ZERO, UNIT_ONE)
	var glow_i: float = front * (UNIT_ONE - back * float(zv["glow_back_mul"])) * fade_out

	if _mat_hand:
		_mat_hand.set_shader_parameter("intensity", hand_i * float(zv["hand_intensity"]))
	if _mat_ground:
		_mat_ground.set_shader_parameter("intensity", glow_i * float(zv["ground_intensity"]))
	if _light_a:
		_light_a.light_energy = float(zv["light_a_energy"]) * glow_i
	if _light_b:
		_light_b.light_energy = float(zv["light_b_energy"]) * glow_i * front

	var flat_to := Vector3(to_pos.x, _floor_y + (from_pos.y - _floor_y) * float(zv["target_y_share"]), to_pos.z)
	var ab: Vector3 = flat_to - from_pos
	var reach: float = maxf(ab.length(), float(cfg["min_reach_m"]))
	var fwd: Vector3 = ab / reach
	var side: Vector3 = fwd.cross(Vector3.UP)
	side = side.normalized() if side.length() > EPS_ORTHO else Vector3.RIGHT
	var half_fan: float = minf(float(zv["spark_half_fan_ratio"]) * reach, float(zv["spark_half_fan_max_m"]))
	var sp_col: Color = _color3(zv["spark_color"] as Array)

	var mm: MultiMesh = _mm_sparks.multimesh
	for i: int in spark_count:
		var sd: Dictionary = _spark_seeds[i]
		var u: float = fmod(float(sd["u"]) + p * float(sd["speed"]), UNIT_ONE)
		var a := UNIT_ZERO
		var pos: Vector3 = from_pos
		var sz: float = float(sd["size"])
		if u <= front and u >= back * float(zv["spark_back_mul"]):
			var lat: float = float(sd["lat"]) * half_fan * u
			var age: float = fmod(p * float(zv["spark_age_speed"]) + float(sd["phase"]), UNIT_ONE)
			pos = from_pos + fwd * (reach * u) + side * lat + Vector3.UP * (float(sd["up"]) * half_fan * u + age * float(sd["rise"]))
			a = sin(clampf(u, UNIT_ZERO, UNIT_ONE) * PI) * (UNIT_ONE - age * float(zv["spark_age_fade"])) * fade_out
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), pos))
		mm.set_instance_color(i, Color(sp_col.r, sp_col.g, sp_col.b, a))

	var mm_s: MultiMesh = _mm_smoke.multimesh
	for i: int in smoke_count:
		var sd: Dictionary = _smoke_seeds[i]
		var st_t: float = clampf((p - float(zv["smoke_start"]) - float(sd["delay"])) / float(zv["smoke_dur"]), UNIT_ZERO, UNIT_ONE)
		var a := UNIT_ZERO
		var pos: Vector3 = from_pos
		var sz: float = float(sd["size"])
		if st_t > UNIT_ZERO and st_t < UNIT_ONE:
			var u: float = float(sd["u"])
			pos = from_pos + fwd * (reach * u) + side * (float(sd["lat"]) * half_fan * u) + Vector3.UP * (float(zv["smoke_y_off_m"]) + st_t * float(sd["rise"]))
			a = sin(st_t * PI) * float(zv["smoke_alpha_mul"])
			sz *= (float(zv["smoke_sz_base"]) + st_t * float(zv["smoke_sz_grow"]))
		mm_s.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), pos))
		mm_s.set_instance_color(i, Color(UNIT_ONE, UNIT_ONE, UNIT_ONE, a))
