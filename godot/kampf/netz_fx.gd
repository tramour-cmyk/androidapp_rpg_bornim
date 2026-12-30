class_name NetzFx
extends Node3D
## Spinnennetz-Effekt im Kampf (v4): Flug mit Zugfaden, knochenverankerte Zweibein-Bindung
## (ohne Glocke/Kragen, automatisch fuer Mensch/Zwerg/Huegelvolk), kleiner Bodenklatsch bei Fehlschuss.
## 100 % matt (0 EMISSION, 0 OmniLight3D). Alle Werte stammen aus res://regeln/netz_fx.json.

const REGEL_PFAD := "res://regeln/netz_fx.json"
const SH_GEWEBE := preload("res://shader/vfx_netz_gewebe.gdshader")
const SH_FADEN := preload("res://shader/vfx_netz_faden.gdshader")
const SH_STAUB := preload("res://shader/vfx_netz_staub.gdshader")
const PFLICHT_ABSCH := ["zeit", "farben", "ort_daempfung", "shader_gewebe", "shader_faden", "shader_staub", "wurf", "zugfaden", "fessel", "bodenklatsch", "staub", "licht_schutz"]
const GEWEBE_KEYS := ["fbm_scale_u", "fbm_scale_v", "strand_freq_a", "strand_freq_b", "strand_sharp", "hole_thresh", "hole_soft", "edge_feather", "rim_dark", "normal_strength", "flutter_amp", "flutter_freq", "alpha_max"]
const FADEN_KEYS := ["fbm_scale", "bead_freq", "bead_amp", "edge_dark", "normal_strength", "vib_freq", "alpha_max"]
const LEG_KEYS := ["l_huefte", "l_knie", "l_fuss", "r_huefte", "r_knie", "r_fuss"]

static var _reg: Dictionary = {}

var _kampfort: Node3D
var _spider: Node3D
var _target: Node3D
var _target_id := ""
var _missed := false
var _manual_phase := false
var _has_launched := false
var _has_landed := false
var _kerbe_bound := false
var _had_hold := false
var _sp_cached := false
var _tg_cached := false
var _sp_bone := -1
var _seed_val := 1
var _wrap_rebuilds := 0
var _tether_rebuilds := 0
var _delay_s := 0.0
var _flug_s := 0.605
var _t := 0.0
var _t_post := 0.0
var _t_pull_active := 0.0
var _pull_grace_left := 0.0
var _release_t := -1.0
var _floor_y := 0.0
var _scale_f := 1.0
var _eps_div := 0.0001
var _eps_len := 0.001
var _eps_ortho := 0.01
var _tg_leg_r := 0.11
var _rb_basis := 0.88
var _rb_var := 0.24
var _rb_welle := 7.0
var _rb_lv_phase := 11.0
var _last_wrap_sc := -1.0
var _rng := RandomNumberGenerator.new()
var _prev_target_pos := Vector3.ZERO
var _from_pos := Vector3.ZERO
var _aim_pos := Vector3.ZERO
var _spider_last_pos := Vector3.ZERO
var _target_last_pos := Vector3.ZERO
var _dir_horiz := Vector3.RIGHT
var _side_horiz := Vector3.FORWARD
var _sp_sk: Skeleton3D
var _tg_sk: Skeleton3D
var _tg_bones := {}
var _wrap_spec := {}
var _last_tether_key: Array = []
var _last_wrap_pts := PackedVector3Array()
var _dust_seeds: Array[Dictionary] = []
var _mat_proj: ShaderMaterial
var _mat_wrap: ShaderMaterial
var _mat_splat: ShaderMaterial
var _mat_cords_proj: ShaderMaterial
var _mat_cords_wrap: ShaderMaterial
var _mat_cords_loop: ShaderMaterial
var _mat_cords_splat: ShaderMaterial
var _mat_tether: ShaderMaterial
var _mat_dust: ShaderMaterial
var _proj_root: Node3D
var _wrap_root: Node3D
var _splat_root: Node3D
var _im_wrap_sh: ImmediateMesh
var _im_wrap_loop: ImmediateMesh
var _im_wrap_cords: ImmediateMesh
var _mi_tether: MeshInstance3D
var _im_tether: ImmediateMesh
var _mm_dust: MultiMeshInstance3D

static func regel() -> Dictionary:
	if _reg.is_empty():
		if not FileAccess.file_exists(REGEL_PFAD):
			push_error("netz_fx: Regeldatei fehlt: %s" % REGEL_PFAD)
			return {}
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGEL_PFAD))
		if not (j is Dictionary):
			push_error("netz_fx: Regeldatei ungueltig: %s" % REGEL_PFAD)
			return {}
		var d: Dictionary = j as Dictionary
		for pflicht: String in PFLICHT_ABSCH:
			if not d.has(pflicht):
				push_error("netz_fx.json: Pflichtabschnitt '%s' fehlt" % pflicht)
				return {}
		_reg = d
	return _reg

static func arrives_ms() -> float:
	var reg: Dictionary = regel()
	return 605.0 if reg.is_empty() else float((reg["zeit"] as Dictionary)["flug_s"]) * 1000.0

static func _color3(a: Array) -> Color:
	return Color(float(a[0]), float(a[1]), float(a[2]))

static func _smooth(e0: float, e1: float, x: float, eps: float) -> float:
	var t: float = clampf((x - e0) / maxf(e1 - e0, eps), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func spawn_wurf(kampfort: Node3D, spider: Node3D, target: Node3D, missed: bool, delay_ms: float = 0.0, crit: bool = false, actor_id: String = "", target_id: String = "", kerbe_bindung: bool = false) -> Node3D:
	if kampfort == null or not is_instance_valid(spider) or not is_instance_valid(target):
		return null
	var reg: Dictionary = regel()
	if reg.is_empty():
		return null
	for child: Node in kampfort.get_children():
		if child is NetzFx and (child as NetzFx)._target == target and not (child as NetzFx)._missed and not missed:
			(child as NetzFx).queue_free()
	var fx := NetzFx.new()
	fx.name = "NetzFx"; fx._kampfort = kampfort; fx._spider = spider; fx._target = target
	fx._target_id = target_id; fx._missed = missed; fx._kerbe_bound = kerbe_bindung and not missed
	var z: Dictionary = reg["zeit"] as Dictionary
	fx._delay_s = maxf(0.0, delay_ms / 1000.0)
	fx._flug_s = maxf(float(z["min_flug_s"]), float(z["flug_s"]))
	fx._scale_f = float(z["krit_skala"]) if crit else 1.0
	fx._seed_val = (hash(actor_id + "|" + target_id) ^ int(Time.get_ticks_usec() & 0x7FFFFFFF)) & 0x7FFFFFFF
	if fx._seed_val == 0:
		fx._seed_val = 1337
	kampfort.add_child(fx)
	return fx

## Vorbereiten unter der Kampfblende (vorbereiten.gd): ein Netz mit allen Teilen (Wurf, Bindung, Faden, Klatsch, Staub), das
## unsichtbar unter [halter] haengt und nicht laeuft, damit der erste echte Wurf Shader und Pipelines schon findet.
static func vorbereiten(kampfort: Node3D, halter: Node3D, spider: Node3D, target: Node3D) -> void:
	var reg: Dictionary = regel()
	if reg.is_empty():
		return
	var fx := NetzFx.new()
	fx._kampfort = kampfort; fx._spider = spider; fx._target = target
	halter.add_child(fx)
	fx.set_preview_time(fx._flug_s + float((reg["zeit"] as Dictionary)["fade_hit_s"]))

## Loest die visuelle Kerbe-Netzbindung nur fuer [fighter_id] (oder alle, wenn leer).
static func loese_kerbe(kampfort: Node3D, fighter_id: String = "") -> void:
	if kampfort == null or not is_instance_valid(kampfort):
		return
	var target_node: Node3D = null
	if fighter_id != "" and "figures" in kampfort and kampfort.get("figures") is Dictionary:
		var fv: Dictionary = kampfort.get("figures") as Dictionary
		if fv.has(fighter_id) and fv[fighter_id] is Node3D:
			target_node = fv[fighter_id] as Node3D
	for child: Node in kampfort.get_children():
		if child is NetzFx:
			var nfx: NetzFx = child as NetzFx
			if fighter_id == "" or nfx._target_id == fighter_id or (target_node != null and nfx._target == target_node):
				nfx._kerbe_bound = false

func _ready() -> void:
	var reg: Dictionary = regel()
	if reg.is_empty():
		queue_free(); return
	var ls: Dictionary = reg["licht_schutz"] as Dictionary
	_eps_div = float(ls["eps_div"]); _eps_len = float(ls["eps_len"]); _eps_ortho = float(ls["eps_ortho"])
	var fs_r: Dictionary = reg["fessel"] as Dictionary
	_rb_basis = float(fs_r["ribbon_breite_basis"]); _rb_var = float(fs_r["ribbon_breite_var"])
	_rb_welle = float(fs_r["ribbon_breite_welle"]); _rb_lv_phase = float(fs_r["ribbon_breite_lv_phase"])
	_rng.seed = _seed_val
	_init_materials(reg)
	_cache_spider_bone(reg)
	_cache_target_bones(reg)
	_init_wrap_nodes(reg)
	_im_tether = ImmediateMesh.new()
	_mi_tether = _make_im_node(_im_tether, _mat_tether, float((reg["zugfaden"] as Dictionary)["cull_margin_m"]), self)
	_build_dust_node(reg)
	if is_instance_valid(_spider): _spider_last_pos = _spider.global_position
	if is_instance_valid(_target):
		_target_last_pos = _target.global_position; _prev_target_pos = _target.global_position
	_update_basis()
	if _delay_s <= 0.0: _launch_now()
	else:
		for n: Node3D in [_proj_root, _wrap_root, _splat_root, _mi_tether, _mm_dust]:
			if n != null: n.visible = false

func _is_hoehle() -> bool:
	return _kampfort != null and is_instance_valid(_kampfort) and "ort" in _kampfort and String(_kampfort.get("ort")) == "hoehle"

func _make_mat(shader: Shader, cfg: Dictionary, keys: Array, prio: int, extra: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader; m.render_priority = prio
	for k: String in keys: m.set_shader_parameter(k, float(cfg[k]))
	for k: String in extra: m.set_shader_parameter(k, extra[k])
	return m

func _init_materials(reg: Dictionary) -> void:
	var fb: Dictionary = reg["farben"] as Dictionary; var sg: Dictionary = reg["shader_gewebe"] as Dictionary
	var sf: Dictionary = reg["shader_faden"] as Dictionary; var ss: Dictionary = reg["shader_staub"] as Dictionary
	var oc: Dictionary = (reg["ort_daempfung"] as Dictionary)["hoehle" if _is_hoehle() else "wald"] as Dictionary
	var cb := {"seide_hell": _color3(fb["seide_hell"] as Array), "seide_mittel": _color3(fb["seide_mittel"] as Array),
		"seide_dunkel": _color3(fb["seide_dunkel"] as Array), "kante_dunkel": _color3(fb["kante_dunkel"] as Array),
		"fade": 1.0, "albedo_tint": Vector3(float(oc["tint"][0]), float(oc["tint"][1]), float(oc["tint"][2]))}
	var sd0: float = float(_seed_val % int(sg["seed_mod"])) * float(sg["seed_step"])
	var mk := func(extra: Dictionary) -> Dictionary:
		var d := cb.duplicate(); d.merge(extra, true); return d
	var pr_r: int = int(sg["render_prio_radial"]); var pr_s: int = int(sg["render_prio_sheet"]); var pr_f: int = int(sf["render_prio"])
	_mat_proj = _make_mat(SH_GEWEBE, sg, GEWEBE_KEYS, pr_s, mk.call({"seed_offset": sd0 + float(sg["proj_seed_offset"]), "mode_radial": 0.0, "flutter_scale": 1.0, "albedo_mul": float(oc["flug_mul"]), "sheet_mul": float(oc["flug_sheet_mul"])}))
	_mat_wrap = _make_mat(SH_GEWEBE, sg, GEWEBE_KEYS, pr_s, mk.call({"seed_offset": sd0 + float(sg["wrap_seed_offset"]), "mode_radial": 0.0, "flutter_scale": float(sg["wrap_flutter_mul"]), "albedo_mul": float(oc["fessel_mul"]), "sheet_mul": float(sg["sheet_mul"])}))
	_mat_splat = _make_mat(SH_GEWEBE, sg, GEWEBE_KEYS, pr_r, mk.call({"seed_offset": sd0 + float(sg["splat_seed_offset"]), "mode_radial": 1.0, "flutter_scale": float(sg["splat_flutter_mul"]), "albedo_mul": float(oc["klatsch_mul"]), "sheet_mul": float(sg["sheet_mul"])}))
	_mat_cords_proj = _make_mat(SH_FADEN, sf, FADEN_KEYS, pr_f, mk.call({"seed_offset": sd0 + float(sf["proj_seed_offset"]), "taper_ends": 1.0, "albedo_mul": float(oc["faden_flug_mul"]), "vib_amp": 0.0}))
	_mat_cords_wrap = _make_mat(SH_FADEN, sf, FADEN_KEYS, pr_f, mk.call({"seed_offset": sd0 + float(sf["wrap_seed_offset"]), "taper_ends": 1.0, "albedo_mul": float(oc["fessel_mul"]), "vib_amp": 0.0}))
	_mat_cords_loop = _make_mat(SH_FADEN, sf, FADEN_KEYS, pr_f, mk.call({"seed_offset": sd0 + float(sf["loop_seed_offset"]), "taper_ends": 0.0, "albedo_mul": float(oc["fessel_mul"]), "vib_amp": 0.0}))
	_mat_cords_splat = _make_mat(SH_FADEN, sf, FADEN_KEYS, pr_f, mk.call({"seed_offset": sd0 + float(sf["splat_seed_offset"]), "taper_ends": 1.0, "albedo_mul": float(oc["faden_klatsch_mul"]), "vib_amp": 0.0}))
	_mat_tether = _make_mat(SH_FADEN, sf, FADEN_KEYS, pr_f, mk.call({"seed_offset": sd0 + float(sf["tether_seed_offset"]), "taper_ends": 0.0, "albedo_mul": float(oc["tether_mul"]), "vib_amp": 0.0}))
	_mat_dust = _make_mat(SH_STAUB, ss, ["noise_scale", "soft_edge", "alpha_max"], int(ss["render_prio"]), {"albedo_mul": float(oc["staub_mul"]), "albedo_tint": cb["albedo_tint"]})

func _find_skeleton(fig: Node3D) -> Skeleton3D:
	if not is_instance_valid(fig): return null
	var rn: Node = fig.get("model") as Node if "model" in fig and fig.get("model") is Node else fig
	var sk: Skeleton3D = rn.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk != null: return sk
	var sks: Array[Node] = rn.find_children("*", "Skeleton3D", true, false)
	return (sks[0] as Skeleton3D) if not sks.is_empty() else null

func _find_bone_any(sk: Skeleton3D, names: Array) -> int:
	if sk == null: return -1
	for exact: bool in [true, false]:
		for pv: Variant in names:
			var p: String = String(pv).to_lower()
			for bi: int in sk.get_bone_count():
				var bn: String = sk.get_bone_name(bi).to_lower()
				if (bn == p) if exact else bn.contains(p): return bi
	return -1

func _bone_w(sk: Skeleton3D, bi: int) -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(bi).origin

func _cache_spider_bone(reg: Dictionary) -> void:
	_sp_cached = true; _sp_sk = _find_skeleton(_spider)
	_sp_bone = _find_bone_any(_sp_sk, (reg["wurf"] as Dictionary)["spinne_knochen"] as Array)

func _cache_target_bones(reg: Dictionary) -> void:
	_tg_cached = true
	var fs: Dictionary = reg["fessel"] as Dictionary
	_tg_sk = _find_skeleton(_target); _tg_bones.clear()
	if _tg_sk != null:
		for k: String in LEG_KEYS: _tg_bones[k] = _find_bone_any(_tg_sk, fs["knochen_" + k] as Array)
	var hw: float = float(fs["fallback_hip_w_m"])
	if _tg_sk != null and int(_tg_bones.get("l_huefte", -1)) >= 0 and int(_tg_bones.get("r_huefte", -1)) >= 0:
		hw = maxf(_bone_w(_tg_sk, int(_tg_bones["l_huefte"])).distance_to(_bone_w(_tg_sk, int(_tg_bones["r_huefte"]))), float(fs["hip_min_w_m"]))
	_tg_leg_r = clampf(hw * float(fs["radius_hip_mul"]), float(fs["radius_min_m"]), float(fs["radius_max_m"])) * _scale_f

func _spinneret_pos(reg: Dictionary) -> Vector3:
	var wr: Dictionary = reg["wurf"] as Dictionary
	var sp_p: Vector3 = _spider.global_position if is_instance_valid(_spider) else _spider_last_pos
	if not _sp_cached: _cache_spider_bone(reg)
	if is_instance_valid(_sp_sk) and _sp_bone >= 0:
		var bp: Vector3 = _bone_w(_sp_sk, _sp_bone)
		if bp.y > sp_p.y + float(wr["spinne_knochen_min_y_m"]):
			return bp - _dir_horiz * float(wr["spinne_knochen_rueck_m"]) + Vector3.UP * float(wr["spinne_knochen_hoch_m"])
	return sp_p - _dir_horiz * float(wr["spinne_rueck_m"]) + Vector3.UP * float(wr["spinne_hoch_m"])

func _update_basis() -> void:
	var sp_p: Vector3 = _spider.global_position if is_instance_valid(_spider) else _spider_last_pos
	var tg_p: Vector3 = _target.global_position if is_instance_valid(_target) else _target_last_pos
	var d := Vector3(tg_p.x - sp_p.x, 0.0, tg_p.z - sp_p.z)
	if d.length() > _eps_ortho: _dir_horiz = d.normalized()
	_side_horiz = Vector3(-_dir_horiz.z, 0.0, _dir_horiz.x)

func _target_h(reg: Dictionary) -> float:
	var wr: Dictionary = reg["wurf"] as Dictionary
	if is_instance_valid(_target) and _target.has_method("head"):
		return clampf((_target.call("head") as Vector3).y - _target.global_position.y, float(wr["ziel_min_hoch_m"]), float(wr["ziel_max_hoch_m"]))
	return float(wr["ziel_fallback_hoch_m"])

func _floor_h(at: Vector3) -> float:
	if _kampfort != null and is_instance_valid(_kampfort) and _kampfort.has_method("_ground"):
		return (_kampfort.call("_ground", at.x, at.z) as Vector3).y
	return _target_last_pos.y

func _has_leg_bones() -> bool:
	if not is_instance_valid(_tg_sk): return false
	for k: String in LEG_KEYS:
		if int(_tg_bones.get(k, -1)) < 0: return false
	return true

func _leg_points(reg: Dictionary) -> PackedVector3Array:
	if not _tg_cached: _cache_target_bones(reg)
	if _has_leg_bones():
		return PackedVector3Array([
			_bone_w(_tg_sk, int(_tg_bones["l_fuss"])), _bone_w(_tg_sk, int(_tg_bones["l_knie"])), _bone_w(_tg_sk, int(_tg_bones["l_huefte"])),
			_bone_w(_tg_sk, int(_tg_bones["r_fuss"])), _bone_w(_tg_sk, int(_tg_bones["r_knie"])), _bone_w(_tg_sk, int(_tg_bones["r_huefte"])),
		])
	var fs: Dictionary = reg["fessel"] as Dictionary
	var b: Vector3 = _target.global_position if is_instance_valid(_target) else _target_last_pos
	var th: float = _target_h(reg); var hw: float = float(fs["fallback_hip_w_m"]) * 0.5
	var yl: float = b.y + th * float(fs["fallback_h_unten"]); var yk: float = b.y + th * float(fs["fallback_h_knie"]); var yh: float = b.y + th * float(fs["fallback_h_oben"])
	return PackedVector3Array([Vector3(b.x, yl, b.z) + _side_horiz * hw, Vector3(b.x, yk, b.z) + _side_horiz * hw, Vector3(b.x, yh, b.z) + _side_horiz * hw,
		Vector3(b.x, yl, b.z) - _side_horiz * hw, Vector3(b.x, yk, b.z) - _side_horiz * hw, Vector3(b.x, yh, b.z) - _side_horiz * hw])

func _interp_leg(pts: PackedVector3Array, off: int, t: float) -> Vector3:
	return pts[off].lerp(pts[off + 1], clampf(t, 0.0, 1.0)) if t <= 1.0 else pts[off + 1].lerp(pts[off + 2], clampf(t - 1.0, 0.0, 1.0))

func _leg_radius(t: float, fs: Dictionary, sc: float) -> float:
	var rs: Array = fs["radius_t_knochen"] as Array
	var t_mid: float = float(fs["radius_t_mitte"])
	var m: float = lerpf(float(rs[0]), float(rs[1]), clampf(t / maxf(t_mid, _eps_div), 0.0, 1.0)) if t <= t_mid else (lerpf(float(rs[1]), float(rs[2]), (t - t_mid) / maxf(1.0 - t_mid, _eps_div)) if t <= 1.0 else lerpf(float(rs[2]), float(rs[3]), clampf((t - 1.0) / maxf(float(fs["radius_t_oben_span"]), _eps_div), 0.0, 1.0)))
	return _tg_leg_r * m * sc

func _stadium_ring(p_l: Vector3, p_r: Vector3, r: float, fs: Dictionary) -> PackedVector3Array:
	var arc_n: int = int(fs["arc_segs"]); var br_n: int = int(fs["bridge_segs"])
	var ax := Vector3(p_r.x - p_l.x, 0.0, p_r.z - p_l.z)
	var al: float = ax.length()
	var u_ax: Vector3 = (ax / al) if al > _eps_ortho else _side_horiz
	var perp := Vector3(-u_ax.z, 0.0, u_ax.x)
	var pinch: float = float(fs["pinch_anteil"]) * clampf(al / maxf(r * 2.0, _eps_div), 0.0, 1.0)
	var out := PackedVector3Array()
	for i: int in arc_n:
		var a: float = PI * 0.5 + float(i) * PI / float(arc_n)
		out.append(p_l + (u_ax * cos(a) + perp * sin(a)) * r)
	for i: int in range(1, br_n + 1):
		var f: float = float(i) / float(br_n)
		out.append(p_l.lerp(p_r, f) - perp * r * (1.0 - sin(f * PI) * pinch))
	for i: int in range(1, arc_n):
		var a: float = -PI * 0.5 + float(i) * PI / float(arc_n)
		out.append(p_r + (u_ax * cos(a) + perp * sin(a)) * r)
	for i: int in range(1, br_n):
		var f: float = float(i) / float(br_n)
		out.append(p_r.lerp(p_l, f) + perp * r * (1.0 - sin(f * PI) * pinch))
	return out

func _sample_ring(ring: PackedVector3Array, u: float) -> Vector3:
	var n: int = ring.size(); var f: float = clampf(u, 0.0, 1.0) * float(n)
	return ring[int(floor(f)) % n].lerp(ring[(int(floor(f)) + 1) % n], f - floor(f))

func _make_im_node(mesh: Mesh, mat: ShaderMaterial, cull_m: float, parent: Node) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = cull_m; parent.add_child(mi)
	return mi

func _init_wrap_nodes(reg: Dictionary) -> void:
	var fs: Dictionary = reg["fessel"] as Dictionary; var cm: float = float(fs["cull_margin_m"])
	_wrap_root = Node3D.new(); _wrap_root.name = "Wrap"; add_child(_wrap_root)
	_im_wrap_sh = ImmediateMesh.new(); _make_im_node(_im_wrap_sh, _mat_wrap, cm, _wrap_root)
	_im_wrap_loop = ImmediateMesh.new(); _make_im_node(_im_wrap_loop, _mat_cords_loop, cm, _wrap_root)
	_im_wrap_cords = ImmediateMesh.new(); _make_im_node(_im_wrap_cords, _mat_cords_wrap, cm, _wrap_root)
	var t_min: float = float(fs["t_min"]); var t_max: float = float(fs["t_max"])
	var bands := []; var bn: int = int(fs["stadium_anz"])
	for bi: int in bn:
		var bf: float = float(bi) / maxf(float(bn - 1), 1.0)
		bands.append({"tc": lerpf(t_min, t_max, bf), "ph": _rng.randf(), "slope": (_rng.randf() - 0.5) * 2.0 * float(fs["stadium_steigung_t"]),
			"w": lerpf(float(fs["stadium_breite_duenn_m"]), float(fs["stadium_breite_m"]), _rng.randf()) * _scale_f, "wob": _rng.randf() * TAU, "lv": bf})
	var eights := []; var en: int = int(fs["achter_anz"])
	for ei: int in en:
		var ef: float = float(ei) / maxf(float(en - 1), 1.0)
		eights.append({"tc": lerpf(t_min + float(fs["achter_t_pad_unten"]), t_max - float(fs["achter_t_pad_oben"]), ef), "tilt": (_rng.randf() - 0.5) * 2.0 * float(fs["achter_span_t"]),
			"w": float(fs["achter_breite_m"]) * lerpf(float(fs["achter_breite_min_mul"]), float(fs["achter_breite_max_mul"]), _rng.randf()) * _scale_f, "lv": ef})
	var crosses := []; var xn: int = int(fs["kreuz_anz"]); var xlv: float = float(fs["kreuz_lv_step"])
	for ci: int in xn:
		crosses.append({"u0": float(ci) / float(xn) + (_rng.randf() - 0.5) * float(fs["kreuz_u_jitter"]), "du": lerpf(float(fs["kreuz_du_min"]), float(fs["kreuz_du_max"]), _rng.randf()) * (1.0 if ci % 2 == 0 else -1.0),
			"t0": lerpf(t_min, float(fs["kreuz_t0_max"]), _rng.randf()), "t1": lerpf(float(fs["kreuz_t1_min"]), t_max, _rng.randf()), "w": float(fs["kreuz_breite_m"]) * lerpf(float(fs["kreuz_breite_min_mul"]), float(fs["kreuz_breite_max_mul"]), _rng.randf()) * _scale_f, "lv": float(ci) * xlv})
	var patches := []; var pn: int = int(fs["flicken_anz"])
	for pi: int in pn:
		patches.append({"u0": float(pi) / float(pn) + (_rng.randf() - 0.5) * float(fs["flicken_u_jitter"]), "us": lerpf(float(fs["flicken_us_min"]), float(fs["flicken_us_max"]), _rng.randf()),
			"t0": lerpf(t_min + float(fs["flicken_t0_pad"]), float(fs["flicken_t0_max"]), _rng.randf()), "t_span": float(fs["flicken_t_span"]) * lerpf(float(fs["flicken_span_min_mul"]), float(fs["flicken_span_max_mul"]), _rng.randf()), "lv": float(pi) / maxf(float(pn), 1.0)})
	var anchors := []; var an: int = int(fs["boden_anker_anz"]); var alv: float = float(fs["boden_anker_lv_step"])
	for ai: int in an:
		anchors.append({"leg": 0 if ai % 2 == 0 else 3, "ang": float(ai) * TAU / float(an) + (_rng.randf() - 0.5) * float(fs["boden_anker_ang_jitter_rad"]),
			"out": lerpf(float(fs["boden_anker_out_min_m"]), float(fs["boden_anker_out_max_m"]), _rng.randf()) * _scale_f, "lv": float(ai) * alv})
	_wrap_spec = {"bands": bands, "eights": eights, "crosses": crosses, "patches": patches, "anchors": anchors}

func _wrap_dirty(pts: PackedVector3Array, sc: float, fs: Dictionary) -> bool:
	if _last_wrap_pts.size() != pts.size() or absf(sc - _last_wrap_sc) > float(fs["dirty_scale_eps"]): return true
	var e2: float = float(fs["dirty_bone_eps_m"]); e2 *= e2
	for i: int in pts.size():
		if pts[i].distance_squared_to(_last_wrap_pts[i]) > e2: return true
	return false

func _rebuild_wrap(pts: PackedVector3Array, sc: float, reg: Dictionary) -> void:
	var fs: Dictionary = reg["fessel"] as Dictionary
	_wrap_rebuilds += 1; _last_wrap_pts = pts.duplicate(); _last_wrap_sc = sc
	var t_min: float = float(fs["t_min"]); var t_max: float = float(fs["t_max"])
	var wob_a: float = float(fs["stadium_wackel"]); var wob_t: float = float(fs["stadium_t_wackel"]); var cr_m: float = float(fs["cross_ribbon_mul"])
	var wob_w: float = float(fs["stadium_wackel_welle"]); var wob_tw: float = float(fs["stadium_t_wackel_welle"])

	_im_wrap_loop.clear_surfaces(); _im_wrap_loop.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for bd: Dictionary in (_wrap_spec["bands"] as Array):
		var tc: float = float(bd["tc"]); var wob: float = float(bd["wob"])
		var rn: int = _stadium_ring(_interp_leg(pts, 0, tc), _interp_leg(pts, 3, tc), _leg_radius(tc, fs, sc), fs).size()
		var strip := PackedVector3Array()
		for si: int in int(float(rn) * (1.0 + float(fs["stadium_overlap_frac"]))) + 1:
			var frac: float = float(si) / float(rn)
			var tt: float = clampf(tc + sin(frac * TAU) * float(bd["slope"]) * 0.5 + wob_t * sin(frac * TAU * wob_tw + wob), t_min, t_max)
			var ring: PackedVector3Array = _stadium_ring(_interp_leg(pts, 0, tt), _interp_leg(pts, 3, tt), _leg_radius(tt, fs, sc) * (1.0 + wob_a * sin(frac * TAU * wob_w + wob)), fs)
			strip.append(to_local(ring[(si + int(float(bd["ph"]) * float(rn))) % rn]))
		_ribbon(_im_wrap_loop, strip, float(bd["w"]), float(bd["lv"]), Vector3.UP, cr_m)
	var cn: int = int(fs["manschette_segs"]); var c_clr: float = float(fs["manschette_clearance_m"]); var c_w: float = float(fs["manschette_breite_m"]) * _scale_f; var c_dt: float = float(fs["manschette_achsen_dt"]); var c_lvm: float = float(fs["manschette_lv_mul"])
	for tv: Variant in (fs["manschette_t"] as Array):
		var tc: float = float(tv); var cr: float = _leg_radius(tc, fs, sc) + c_clr
		for lo: int in [0, 3]:
			var cp: Vector3 = _interp_leg(pts, lo, tc)
			var ad: Vector3 = (_interp_leg(pts, lo, minf(tc + c_dt, t_max)) - _interp_leg(pts, lo, maxf(tc - c_dt, t_min))).normalized()
			if ad.length_squared() < _eps_len: ad = Vector3.UP
			var sa: Vector3 = ad.cross(Vector3.RIGHT)
			if sa.length_squared() < _eps_ortho: sa = ad.cross(Vector3.FORWARD)
			sa = sa.normalized(); var sb: Vector3 = ad.cross(sa).normalized()
			var cs := PackedVector3Array()
			for si: int in cn + 2: cs.append(to_local(cp + (sa * cos(float(si) * TAU / float(cn)) + sb * sin(float(si) * TAU / float(cn))) * cr))
			_ribbon(_im_wrap_loop, cs, c_w, tc * c_lvm, ad, cr_m)
	var en: int = int(fs["achter_segs"]); var a_clr: float = float(fs["achter_clearance_m"]); var a_zm: float = float(fs["achter_z_mul"])
	for ed: Dictionary in (_wrap_spec["eights"] as Array):
		var es := PackedVector3Array()
		for si: int in en + 2:
			var a: float = float(si) * TAU / float(en); var tt: float = clampf(float(ed["tc"]) + cos(a) * float(ed["tilt"]), t_min, t_max)
			var pl: Vector3 = _interp_leg(pts, 0, tt); var pr: Vector3 = _interp_leg(pts, 3, tt)
			var ax := Vector3(pr.x - pl.x, 0.0, pr.z - pl.z)
			var ua: Vector3 = ax.normalized() if ax.length() > _eps_ortho else _side_horiz
			var r: float = _leg_radius(tt, fs, sc) + a_clr
			es.append(to_local((pl + pr) * 0.5 + ua * (sin(a) * (ax.length() * 0.5 + r)) + Vector3(-ua.z, 0.0, ua.x) * (sin(a * 2.0) * r * a_zm)))
		_ribbon(_im_wrap_loop, es, float(ed["w"]), float(ed["lv"]), Vector3.UP, cr_m)
	_im_wrap_loop.surface_end()

	_im_wrap_cords.clear_surfaces(); _im_wrap_cords.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var xs: int = int(fs["kreuz_segs"]); var x_clr: float = float(fs["kreuz_clearance_m"])
	for cd: Dictionary in (_wrap_spec["crosses"] as Array):
		var xst := PackedVector3Array()
		for si: int in xs + 1:
			var f: float = float(si) / float(xs); var tt: float = lerpf(float(cd["t0"]), float(cd["t1"]), f)
			xst.append(to_local(_sample_ring(_stadium_ring(_interp_leg(pts, 0, tt), _interp_leg(pts, 3, tt), _leg_radius(tt, fs, sc) + x_clr, fs), fposmod(float(cd["u0"]) + float(cd["du"]) * f, 1.0))))
		_ribbon(_im_wrap_cords, xst, float(cd["w"]), float(cd["lv"]), Vector3.UP, cr_m)
	var bt: float = float(fs["boden_seil_t"]); var byo: float = float(fs["boden_y_off_m"]); var ans: int = int(fs["boden_anker_segs"]); var aw: float = float(fs["boden_anker_breite_m"]) * _scale_f; var drop_m: float = float(fs["boden_anker_drop_mul"])
	for anc: Dictionary in (_wrap_spec["anchors"] as Array):
		var ps: Vector3 = _interp_leg(pts, int(anc["leg"]), bt)
		var da := Vector3(cos(float(anc["ang"])), 0.0, sin(float(anc["ang"])))
		var pa: Vector3 = ps + da * _leg_radius(bt, fs, sc)
		var pe: Vector3 = ps + da * (float(anc["out"]) + _leg_radius(bt, fs, sc)); pe.y = _floor_h(pe) + byo
		var ast := PackedVector3Array()
		for si: int in ans + 1:
			var f: float = float(si) / float(ans); var p: Vector3 = pa.lerp(pe, f)
			p.y = lerpf(pa.y, pe.y, minf(f * drop_m, 1.0))
			ast.append(to_local(p))
		_ribbon(_im_wrap_cords, ast, aw, float(anc["lv"]), Vector3.UP, cr_m)
	_im_wrap_cords.surface_end()

	_im_wrap_sh.clear_surfaces(); _im_wrap_sh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var pu: int = int(fs["flicken_segs_u"]); var pv: int = int(fs["flicken_segs_v"]); var po: float = float(fs["flicken_out_m"])
	for pd: Dictionary in (_wrap_spec["patches"] as Array):
		var u0: float = float(pd["u0"]); var us: float = float(pd["us"]); var col := Color(float(pd["lv"]), 0.0, 0.0, 1.0)
		for iv: int in pv:
			var v0: float = float(iv) / float(pv); var v1: float = float(iv + 1) / float(pv)
			var tv0: float = clampf(float(pd["t0"]) + v0 * float(pd["t_span"]), t_min, t_max)
			var tv1: float = clampf(float(pd["t0"]) + v1 * float(pd["t_span"]), t_min, t_max)
			var r0p: PackedVector3Array = _stadium_ring(_interp_leg(pts, 0, tv0), _interp_leg(pts, 3, tv0), _leg_radius(tv0, fs, sc) + po, fs)
			var r1p: PackedVector3Array = _stadium_ring(_interp_leg(pts, 0, tv1), _interp_leg(pts, 3, tv1), _leg_radius(tv1, fs, sc) + po, fs)
			var ctr: Vector3 = (_interp_leg(pts, 0, tv0) + _interp_leg(pts, 3, tv0)) * 0.5
			for iu: int in pu:
				var f0: float = float(iu) / float(pu); var f1: float = float(iu + 1) / float(pu)
				var p00: Vector3 = _sample_ring(r0p, fposmod(u0 + f0 * us, 1.0)); var p10: Vector3 = _sample_ring(r0p, fposmod(u0 + f1 * us, 1.0))
				var p01: Vector3 = _sample_ring(r1p, fposmod(u0 + f0 * us, 1.0)); var p11: Vector3 = _sample_ring(r1p, fposmod(u0 + f1 * us, 1.0))
				var nrm: Vector3 = (((p00 + p11) * 0.5) - ctr).normalized()
				_quad(_im_wrap_sh, to_local(p00), to_local(p01), to_local(p11), to_local(p10), Vector2(f0, v0), Vector2(f1, v1), Vector3.UP if nrm.length_squared() < _eps_len else nrm, col)
	_im_wrap_sh.surface_end()

func _collect_ui_rects(sr: Rect2, bk: Dictionary) -> Array[Rect2]:
	var out: Array[Rect2] = []; var pad: float = float(bk["fehlschuss_ui_rand_px"])
	var dp: float = maxf(sr.size.x / float(bk["fehlschuss_dp_ref"]), 1.0)
	if _kampfort != null and is_instance_valid(_kampfort) and "ui" in _kampfort and _kampfort.get("ui") is Object:
		var u: Object = _kampfort.get("ui") as Object
		if u.get("dp") is float or u.get("dp") is int: dp = maxf(float(u.get("dp")), 1.0)
		for k: String in ["dice_rect", "tempo_rect", "karte_rect", "hilfe_rect", "win_rect", "lose_rect"]:
			var rv: Variant = u.get(k)
			if rv is Rect2 and (rv as Rect2).size.x > 1.0 and (rv as Rect2).size.y > 1.0: out.append((rv as Rect2).grow(pad))
	var ds: float = dp / float(bk["fehlschuss_dp_div"]); var bh: float = float(bk["fehlschuss_ui_band_hoch_px"]) * ds; var rf: float = float(bk["fehlschuss_ui_rechts_anteil"])
	out.append(Rect2(sr.end.x * (1.0 - rf) - pad, sr.end.y - bh - pad, sr.end.x * rf + pad * 2.0, bh + pad * 2.0))
	var bm: float = float(bk["fehlschuss_ui_boden_rand_px"]) * ds
	out.append(Rect2(sr.position.x, sr.end.y - bm, sr.size.x, bm + pad))
	return out

func _pick_miss_point(reg: Dictionary) -> Vector3:
	var bk: Dictionary = reg["bodenklatsch"] as Dictionary
	var sp_p: Vector3 = _spider.global_position if is_instance_valid(_spider) else _spider_last_pos
	var tg_p: Vector3 = _target.global_position if is_instance_valid(_target) else _target_last_pos
	var dh := Vector3(tg_p.x - sp_p.x, 0.0, tg_p.z - sp_p.z)
	var dir: Vector3 = dh.normalized() if dh.length() > _eps_ortho else Vector3.RIGHT
	var side := Vector3(-dir.z, 0.0, dir.x)
	var vp: Viewport = get_viewport(); var cam: Camera3D = vp.get_camera_3d() if vp != null else null
	var sr: Rect2 = (_kampfort.call("scene_rect") as Rect2) if _kampfort != null and is_instance_valid(_kampfort) and _kampfort.has_method("scene_rect") else (vp.get_visible_rect() if vp != null else Rect2(0, 0, 1280, 720))
	var splat_r: float = float(bk["r_aussen_m"]) * float(bk["skala_peak"]) * _scale_f
	var min_tg: float = float(bk["fehlschuss_zielring_r_m"]) + splat_r + float(bk["fehlschuss_ring_rand_m"])
	var min_o: float = float(bk["fehlschuss_frei_abstand_m"]) + splat_r * 0.5
	var min_s: float = float(bk["fehlschuss_quelle_min_m"]); var clr_max: float = float(bk["fehlschuss_klar_max_m"])
	var ui_r: Array[Rect2] = _collect_ui_rects(sr, bk)
	var srcs: Array[Vector3] = []
	if _kampfort != null and is_instance_valid(_kampfort) and "forest" in _kampfort and _kampfort.get("forest") is Node:
		var hl: Node = (_kampfort.get("forest") as Node).get_node_or_null("Hoehlenlicht")
		if hl != null and "quellen" in hl and hl.get("quellen") is Array:
			for pv: Variant in (hl.get("quellen") as Array):
				if pv is Vector3: srcs.append(pv as Vector3)
	var figs: Dictionary = (_kampfort.get("figures") as Dictionary) if _kampfort != null and "figures" in _kampfort and _kampfort.get("figures") is Dictionary else {}
	var d_on: float = _cam_z(cam, tg_p); var d_mid: float = (d_on + _cam_z(cam, sp_p)) * 0.5
	var ts: Vector2 = cam.unproject_position(tg_p) if cam != null else Vector2(-9999, -9999)
	var ths: Vector2 = cam.unproject_position(tg_p + Vector3.UP * _target_h(reg)) if cam != null else ts
	var px: float = sr.size.x * float(bk["fehlschuss_hero_pad_x"]); var py: float = sr.size.y * float(bk["fehlschuss_hero_pad_y"])
	var hrect := Rect2(minf(ts.x, ths.x) - px, minf(ts.y, ths.y) - py, absf(ts.x - ths.x) + px * 2.0, absf(ts.y - ths.y) + py)
	var backs: Array = bk["fehlschuss_rueck_m"] as Array; var lats: Array = bk["fehlschuss_seit_m"] as Array
	var best: Vector3 = tg_p + side * float(lats[0]) - dir * float(backs[0]); best.y = _floor_h(best)
	var best_sc := -INF; var best_ok := false; var rim_n: int = int(bk["rim_samples"])
	for bv: Variant in backs:
		for lv: Variant in lats:
			var q: Vector3 = tg_p - dir * float(bv) + side * float(lv); q.y = _floor_h(q)
			var td: float = Vector2(q.x - tg_p.x, q.z - tg_p.z).length()
			var clr: float = clr_max; var ok: bool = td >= min_tg; var pen := 0.0
			for ik: Variant in figs:
				var on: Node3D = figs[ik] as Node3D
				if on != null and on.visible:
					var od: float = Vector2(q.x - on.global_position.x, q.z - on.global_position.z).length()
					clr = minf(clr, od)
					if on != _target and od < min_o: ok = false
			for sp_s: Vector3 in srcs:
				var sd: float = Vector2(q.x - sp_s.x, q.z - sp_s.z).length()
				if sd < min_s: ok = false; pen += (min_s - sd) * float(bk["fehlschuss_src_malus"])
			if cam != null:
				var sq: Vector2 = cam.unproject_position(q)
				if sq.x < sr.position.x + sr.size.x * float(bk["fehlschuss_rand_min"]) or sq.x > sr.position.x + sr.size.x * float(bk["fehlschuss_rand_max"]) or sq.y < sr.position.y + sr.size.y * float(bk["fehlschuss_oben_min"]) or sq.y > sr.position.y + sr.size.y * float(bk["fehlschuss_unten_max"]):
					ok = false; pen += float(bk["fehlschuss_rand_malus"])
				if _cam_z(cam, q) > d_on and hrect.has_point(sq): ok = false; pen += float(bk["fehlschuss_hero_malus"])
				for ri: int in rim_n + 1:
					var rp: Vector3 = q if ri == 0 else q + Vector3(cos(float(ri - 1) * TAU / float(rim_n)) * splat_r, 0.0, sin(float(ri - 1) * TAU / float(rim_n)) * splat_r); rp.y = _floor_h(rp)
					var srp: Vector2 = cam.unproject_position(rp)
					for ur: Rect2 in ui_r:
						if ur.has_point(srp): ok = false; pen += float(bk["fehlschuss_ui_malus"]); break
			var sc: float = minf(clr, clr_max) - maxf(d_mid - _cam_z(cam, q), 0.0) * float(bk["fehlschuss_tiefe_malus"]) - absf(float(lv)) * float(bk["fehlschuss_lat_malus"]) - absf(td - float(bk["fehlschuss_ideal_dist_m"])) * float(bk["fehlschuss_dist_malus"]) - pen
			if (ok and not best_ok) or (ok == best_ok and sc > best_sc):
				best_ok = ok; best_sc = sc; best = q
	return best

func _cam_z(cam: Camera3D, p: Vector3) -> float:
	return 0.0 if cam == null else -(cam.global_transform.affine_inverse() * p).z

func _launch_now() -> void:
	if _has_launched: return
	var reg: Dictionary = regel()
	if reg.is_empty(): return
	_has_launched = true; _update_basis(); _from_pos = _spinneret_pos(reg)
	if _missed:
		_aim_pos = _pick_miss_point(reg); _floor_y = _aim_pos.y
	else:
		var tp: Vector3 = _target.global_position if is_instance_valid(_target) else _target_last_pos
		_floor_y = _floor_h(tp); _aim_pos = tp + Vector3.UP * (_target_h(reg) * float((reg["wurf"] as Dictionary)["ziel_brust_anteil"]))
	_build_projectile(reg); _build_splat(reg)
	_proj_root.visible = true; _wrap_root.visible = false; _splat_root.visible = false
	_mi_tether.visible = true; _mm_dust.visible = true
	_update_state(0.0)

func _build_dust_node(reg: Dictionary) -> void:
	var st: Dictionary = reg["staub"] as Dictionary; var z: Dictionary = reg["zeit"] as Dictionary
	var cnt: int = int(st["count"]); var fn: int = int(st["flug_anz"])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true
	var qm := QuadMesh.new(); qm.size = Vector2.ONE; mm.mesh = qm; mm.instance_count = cnt
	_mm_dust = MultiMeshInstance3D.new(); _mm_dust.multimesh = mm; _mm_dust.material_override = _mat_dust
	_mm_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _mm_dust.extra_cull_margin = float(st["cull_margin_m"]); add_child(_mm_dust)
	_dust_seeds.clear()
	for i: int in cnt:
		var is_f: bool = i < fn
		_dust_seeds.append({"flug": is_f, "u": float(i) / maxf(float(fn), 1.0) if is_f else 0.0, "ang": _rng.randf() * TAU,
			"rad_hit": lerpf(float(st["hit_rad_min_m"]), float(st["hit_rad_max_m"]), _rng.randf()), "h_hit": lerpf(float(st["hit_hoch_min_m"]), float(st["hit_hoch_max_m"]), _rng.randf()),
			"rad_miss": lerpf(float(st["miss_rad_min_m"]), float(st["miss_rad_max_m"]), _rng.randf()), "h_miss": lerpf(float(st["miss_hoch_min_m"]), float(st["miss_hoch_max_m"]), _rng.randf()),
			"size": lerpf(float(st["size_min_m"]), float(st["size_max_m"]), _rng.randf()) * _scale_f, "sx": (_rng.randf() - 0.5) * 2.0 * float(st["flug_streu_m"]),
			"sy": (_rng.randf() - 0.5) * float(st["flug_streu_m"]), "tone": lerpf(float(st["tone_min"]), float(st["tone_max"]), _rng.randf()),
			"seed": _rng.randf(), "delay": _rng.randf() * float(z["dust_delay_max_s"])})

func _build_projectile(reg: Dictionary) -> void:
	var wr: Dictionary = reg["wurf"] as Dictionary; var cr_m: float = float((reg["fessel"] as Dictionary)["cross_ribbon_mul"])
	_proj_root = Node3D.new(); _proj_root.name = "Proj"; add_child(_proj_root)
	var im_s := ImmediateMesh.new(); im_s.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var us: int = int(wr["proj_u_segs"]); var vs: int = int(wr["proj_v_segs"]); var dome: float = float(wr["proj_woelbung_m"])
	var wob: float = float(wr["proj_rand_unruhe"]); var wob2: float = float(wr["proj_rand_unruhe_2_mul"]); var oy: float = float(wr["proj_oval_y"]); var dm: float = float(wr["proj_dome_r_mul"]); var r2m: float = float(wr["proj_r2_max"]); var slv: float = float(wr["proj_schicht_lv"])
	for iu: int in us:
		var u0: float = float(iu) / float(us); var u1: float = float(iu + 1) / float(us)
		for iv: int in vs:
			var v0: float = float(iv) / float(vs); var v1: float = float(iv + 1) / float(vs)
			var p00 := _proj_pt(u0, v0, dome, wob, wob2, slv, oy, dm, r2m, wr); var p01 := _proj_pt(u0, v1, dome, wob, wob2, slv, oy, dm, r2m, wr)
			var p11 := _proj_pt(u1, v1, dome, wob, wob2, slv, oy, dm, r2m, wr); var p10 := _proj_pt(u1, v0, dome, wob, wob2, slv, oy, dm, r2m, wr)
			var nrm: Vector3 = ((p01 - p00).cross(p10 - p00)).normalized()
			_quad(im_s, p00, p01, p11, p10, Vector2(u0, v0), Vector2(u1, v1), Vector3.BACK if nrm.length_squared() < _eps_len else nrm, Color(slv, 0.0, 0.0, 1.0))
	im_s.surface_end(); _make_im_node(im_s, _mat_proj, 0.0, _proj_root)

	var im_c := ImmediateMesh.new(); im_c.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var rn: int = int(wr["proj_rippen"]); var rs: int = int(wr["proj_rippen_segs"]); var tips: Array[Vector3] = []
	var raj: float = float(wr["proj_rippen_ang_jitter_rad"]); var rom: float = float(wr["proj_rippen_oval_min"]); var rox: float = float(wr["proj_rippen_oval_max"]); var rdm: float = float(wr["proj_rippen_dome_mul"])
	var rbm: float = float(wr["proj_rippen_breite_min_mul"]); var rbx: float = float(wr["proj_rippen_breite_max_mul"])
	for ri: int in rn:
		var ba: float = float(ri) * TAU / float(rn) + (_rng.randf() - 0.5) * raj
		var lr: float = lerpf(float(wr["proj_rippen_len_min"]), float(wr["proj_rippen_len_max"]), _rng.randf())
		var bend: float = (_rng.randf() - 0.5) * float(wr["proj_rippen_bend_rad"]); var zt: float = lerpf(float(wr["proj_rippen_ztip_min"]), float(wr["proj_rippen_ztip_max"]), _rng.randf())
		var pts := PackedVector3Array()
		for si: int in rs + 1:
			var t: float = float(si) / float(rs); var a: float = ba + sin(t * PI) * bend; var r: float = t * lr
			pts.append(Vector3(cos(a) * r, sin(a) * r * lerpf(rom, rox, float(ri % 3) * 0.5), -(1.0 - t * t) * dome * rdm + zt * t))
		tips.append(pts[pts.size() - 1]); _ribbon(im_c, pts, float(wr["proj_rippen_breite_m"]) * lerpf(rbm, rbx, _rng.randf()), float(ri) / float(rn), Vector3.FORWARD, cr_m)
	var qn: int = int(wr["proj_quer_ringe"]); var qj: float = float(wr["proj_quer_jitter"]); var qcm: float = float(wr["proj_quer_clamp_min"]); var qcx: float = float(wr["proj_quer_clamp_max"])
	var qdm: float = float(wr["proj_quer_dome_mul"]); var qbm: float = float(wr["proj_quer_breite_min_mul"]); var qbx: float = float(wr["proj_quer_breite_max_mul"]); var qlv: float = float(wr["proj_quer_lv_step"])
	for qi: int in qn:
		var fb: float = lerpf(float(wr["proj_quer_frac_min"]), float(wr["proj_quer_frac_max"]), float(qi) / maxf(float(qn - 1), 1.0)); var pr := PackedVector3Array()
		for ri: int in rn + 1:
			var fj: float = clampf(fb + (_rng.randf() - 0.5) * qj, qcm, qcx); var tp: Vector3 = tips[ri % rn] * fj; tp.z -= (1.0 - fj) * dome * qdm; pr.append(tp)
		_ribbon(im_c, pr, float(wr["proj_quer_breite_m"]) * lerpf(qbm, qbx, _rng.randf()), float(qi) * qlv, Vector3.FORWARD, cr_m)
	var tn: int = int(wr["proj_schweif_anz"]); var ts: int = int(wr["proj_schweif_segs"]); var saj: float = float(wr["proj_schweif_ang_jitter_rad"])
	var srm: float = float(wr["proj_schweif_r_min"]); var srx: float = float(wr["proj_schweif_r_max"]); var slm: float = float(wr["proj_schweif_lang_min_mul"]); var slx: float = float(wr["proj_schweif_lang_max_mul"])
	var stp: float = float(wr["proj_schweif_taper_pow"]); var swx: float = float(wr["proj_schweif_wobble_x_m"]); var shy: float = float(wr["proj_schweif_hang_y_m"]); var swy: float = float(wr["proj_schweif_wobble_y_m"])
	var swxf: float = float(wr["proj_schweif_wobble_x_freq"]); var swyf: float = float(wr["proj_schweif_wobble_y_freq"]); var ttlv: float = float(wr["proj_schweif_lv_step"])
	for ti: int in tn:
		var ta: float = float(ti) * TAU / float(tn) + _rng.randf() * saj; var rr: float = lerpf(srm, srx, _rng.randf())
		var tl: float = float(wr["proj_schweif_lang_m"]) * lerpf(slm, slx, _rng.randf()); var pt := PackedVector3Array()
		for si: int in ts + 1:
			var f: float = float(si) / float(ts); var pc: float = pow(1.0 - f, stp)
			pt.append(Vector3(cos(ta) * rr * pc + sin(f * swxf + float(ti)) * swx * f * (1.0 - f), sin(ta) * rr * pc - f * shy + cos(f * swyf + float(ti)) * swy * f * (1.0 - f), f * tl))
		_ribbon(im_c, pt, float(wr["proj_schweif_breite_m"]), float(ti) * ttlv, Vector3.UP, cr_m)
	im_c.surface_end(); _make_im_node(im_c, _mat_cords_proj, 0.0, _proj_root)

func _proj_pt(u: float, v: float, dome: float, wob: float, wob2: float, lf: float, oy: float, dm: float, r2m: float, wr: Dictionary) -> Vector3:
	var sx: float = u * 2.0 - 1.0; var sy: float = v * 2.0 - 1.0; var ang: float = atan2(sy, sx)
	var irr: float = 1.0 + wob * sin(ang * float(wr["proj_unruhe_1_welle"]) + lf * float(wr["proj_unruhe_1_phase_mul"])) + wob * wob2 * cos(ang * float(wr["proj_unruhe_2_welle"]) - lf * float(wr["proj_unruhe_2_phase_mul"]))
	return Vector3(sx * irr, sy * irr * oy, -(1.0 - minf(sx * sx + sy * sy, r2m) * dm) * dome)

func _build_splat(reg: Dictionary) -> void:
	var bk: Dictionary = reg["bodenklatsch"] as Dictionary; var cr_m: float = float((reg["fessel"] as Dictionary)["cross_ribbon_mul"])
	_splat_root = Node3D.new(); _splat_root.name = "Splat"; add_child(_splat_root)
	var im_m := ImmediateMesh.new(); im_m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var ri_m: float = float(bk["r_innen_m"]) * _scale_f; var ro_m: float = float(bk["r_aussen_m"]) * _scale_f
	var hb: float = float(bk["h_buckel_m"]); var rad_s: int = int(bk["radial_segs"]); var rng_s: int = int(bk["ring_segs"]); var unr: float = float(bk["unruhe"]); var yb: float = float(bk["y_off_m"])
	for ri: int in rng_s:
		var v0: float = float(ri) / float(rng_s); var v1: float = float(ri + 1) / float(rng_s)
		for ai: int in rad_s:
			var u0: float = float(ai) / float(rad_s); var u1: float = float(ai + 1) / float(rad_s)
			_quad(im_m, _splat_pt(u0 * TAU, v0, ri_m, ro_m, hb, unr, yb, bk), _splat_pt(u0 * TAU, v1, ri_m, ro_m, hb, unr, yb, bk), _splat_pt(u1 * TAU, v1, ri_m, ro_m, hb, unr, yb, bk), _splat_pt(u1 * TAU, v0, ri_m, ro_m, hb, unr, yb, bk), Vector2(u0, v0), Vector2(u1, v1), Vector3.UP, Color(v0, 0.0, 0.0, 1.0))
	im_m.surface_end(); _make_im_node(im_m, _mat_splat, 0.0, _splat_root)

	var im_c := ImmediateMesh.new(); im_c.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var fn: int = int(bk["faeden_anz"]); var fs_n: int = int(bk["faeden_segs"]); var ends: Array[Vector3] = []
	var faj: float = float(bk["faeden_ang_jitter_rad"]); var fbr: float = float(bk["faeden_bend_rad"]); var fsr: float = float(bk["faeden_start_r_m"])
	var fyo: float = float(bk["faeden_y_off_m"]); var fbm: float = float(bk["faeden_buckel_mul"]); var fwy: float = float(bk["faeden_wobble_y_m"])
	var fwm: float = float(bk["faeden_breite_min_mul"]); var fwx: float = float(bk["faeden_breite_max_mul"]); var fwf: float = float(bk["faeden_wobble_freq"])
	for fi: int in fn:
		var ang: float = float(fi) * TAU / float(fn) + (_rng.randf() - 0.5) * faj
		var flen: float = lerpf(float(bk["faeden_lang_min_m"]), float(bk["faeden_lang_max_m"]), _rng.randf()) * _scale_f
		var bend: float = (_rng.randf() - 0.5) * fbr; var pts := PackedVector3Array()
		for si: int in fs_n + 1:
			var t: float = float(si) / float(fs_n); var a: float = ang + sin(t * PI) * bend; var rr: float = lerpf(fsr, flen, t)
			pts.append(Vector3(cos(a) * rr, yb + fyo + (1.0 - t) * hb * fbm + sin(t * fwf + float(fi)) * fwy, sin(a) * rr))
		ends.append(pts[pts.size() - 1]); _ribbon(im_c, pts, float(bk["faeden_breite_m"]) * lerpf(fwm, fwx, _rng.randf()), float(fi) / float(fn), Vector3.UP, cr_m)
	var qtm: float = float(bk["faeden_quer_t_min"]); var qtx: float = float(bk["faeden_quer_t_max"]); var qyo: float = float(bk["faeden_quer_y_off_m"]); var qbm_s: float = float(bk["faeden_quer_buckel_mul"]); var qby: float = float(bk["faeden_quer_bogen_y_m"]); var fqlv: float = float(bk["faeden_quer_lv_step"])
	for qi: int in int(bk["faeden_quer_anz"]):
		var i0: int = _rng.randi() % ends.size(); var i1: int = (i0 + 1 + (_rng.randi() % maxi(ends.size() - 2, 1))) % ends.size()
		var t0: float = lerpf(qtm, qtx, _rng.randf()); var t1: float = lerpf(qtm, qtx, _rng.randf())
		var pa: Vector3 = ends[i0] * t0; pa.y = yb + qyo + (1.0 - t0) * hb * qbm_s
		var pb: Vector3 = ends[i1] * t1; pb.y = yb + qyo + (1.0 - t1) * hb * qbm_s
		_ribbon(im_c, PackedVector3Array([pa, pa.lerp(pb, 0.5) + Vector3(0.0, qby, 0.0), pb]), float(bk["faeden_quer_breite_m"]), float(qi) * fqlv, Vector3.UP, cr_m)
	im_c.surface_end(); _make_im_node(im_c, _mat_cords_splat, 0.0, _splat_root)

func _splat_pt(ang: float, v: float, ri_m: float, ro_m: float, hb: float, unr: float, yb: float, bk: Dictionary) -> Vector3:
	var wave: float = 1.0 + unr * sin(ang * float(bk["unruhe_1_welle"]) + float(bk["unruhe_1_phase"])) + unr * float(bk["unruhe_2_mul"]) * cos(ang * float(bk["unruhe_2_welle"]) - float(bk["unruhe_2_phase"])) + unr * float(bk["unruhe_3_mul"]) * sin(ang * float(bk["unruhe_3_welle"]))
	var rr: float = lerpf(float(bk["r_mitte_min_m"]), lerpf(ri_m, ro_m, 0.5 + 0.5 * sin(ang * float(bk["r_rand_welle"]) + float(bk["r_rand_phase"]))), v) * wave
	return Vector3(cos(ang) * rr, yb + pow(maxf(0.0, 1.0 - v * v), float(bk["buckel_pow"])) * hb * (float(bk["buckel_basis_anteil"]) + float(bk["buckel_rand_anteil"]) * sin(ang * float(bk["buckel_rand_welle"]) + float(bk["buckel_rand_phase"]))), sin(ang) * rr)

func _quad(im: ImmediateMesh, p00: Vector3, p01: Vector3, p11: Vector3, p10: Vector3, uv0: Vector2, uv1: Vector2, nrm: Vector3, col: Color) -> void:
	var pts: Array[Vector3] = [p00, p01, p11, p10]
	var uvs: Array[Vector2] = [Vector2(uv0.x, uv0.y), Vector2(uv0.x, uv1.y), Vector2(uv1.x, uv1.y), Vector2(uv1.x, uv0.y)]
	for idx: int in [0, 1, 2, 0, 2, 3]:
		im.surface_set_color(col); im.surface_set_normal(nrm); im.surface_set_uv(uvs[idx]); im.surface_add_vertex(pts[idx])

func _ribbon(im: ImmediateMesh, pts: PackedVector3Array, width_m: float, lv: float, up_hint: Vector3, cross_m: float) -> void:
	var n_pts: int = pts.size()
	if n_pts < 2: return
	var hw: float = width_m * 0.5; var col := Color(lv, 0.0, 0.0, 1.0); var dn: float = maxf(float(n_pts - 1), 1.0)
	var sides: Array[Vector3] = []; var norms: Array[Vector3] = []; var widths: Array[float] = []
	var prev_s := Vector3.ZERO
	for i: int in n_pts:
		var a: Vector3 = pts[maxi(i - 1, 0)]; var b: Vector3 = pts[mini(i + 1, n_pts - 1)]
		var t: Vector3 = (b - a).normalized()
		if t.length_squared() < _eps_div: t = Vector3.RIGHT
		var s: Vector3 = t.cross(up_hint)
		if s.length_squared() < _eps_ortho: s = t.cross(Vector3.RIGHT)
		if s.length_squared() < _eps_ortho: s = Vector3.FORWARD
		s = s.normalized()
		if prev_s.length_squared() > 0.5 and s.dot(prev_s) < 0.0: s = -s
		prev_s = s; sides.append(s); norms.append(s.cross(t).normalized())
		widths.append(hw * (_rb_basis + _rb_var * sin(float(i) / dn * _rb_welle + lv * _rb_lv_phase)))
	for i: int in n_pts - 1:
		if pts[i].distance_squared_to(pts[i + 1]) < _eps_div: continue
		var u0: float = float(i) / dn; var u1: float = float(i + 1) / dn
		var s0: Vector3 = sides[i] * widths[i]; var s1: Vector3 = sides[i + 1] * widths[i + 1]
		var n0: Vector3 = norms[i] * (widths[i] * cross_m); var n1: Vector3 = norms[i + 1] * (widths[i + 1] * cross_m)
		_quad(im, pts[i] - s0, pts[i] + s0, pts[i + 1] + s1, pts[i + 1] - s1, Vector2(u0, 0.0), Vector2(u1, 1.0), norms[i], col)
		_quad(im, pts[i] - n0, pts[i] + n0, pts[i + 1] + n1, pts[i + 1] - n1, Vector2(u0, 0.0), Vector2(u1, 1.0), sides[i], col)

func _process(delta: float) -> void:
	if _manual_phase: return
	var reg: Dictionary = regel()
	if reg.is_empty(): queue_free(); return
	_t += delta
	if _t < _delay_s: return
	if not _has_launched: _launch_now()
	if is_instance_valid(_spider): _spider_last_pos = _spider.global_position
	if is_instance_valid(_target):
		var cp: Vector3 = _target.global_position; var z: Dictionary = reg["zeit"] as Dictionary
		if _has_landed and not _missed and delta > _eps_div and Vector2(cp.x - _prev_target_pos.x, cp.z - _prev_target_pos.z).length() / delta >= float(z["pull_detect_m_s"]):
			_pull_grace_left = float(z["pull_grace_s"])
		elif _pull_grace_left > 0.0: _pull_grace_left = maxf(0.0, _pull_grace_left - delta)
		_prev_target_pos = cp; _target_last_pos = cp
	_update_basis()
	if _update_state(_t - _delay_s): queue_free()

func set_preview_time(local_t: float, p_pulling: bool = false) -> void:
	_manual_phase = true
	if not _has_launched: _launch_now()
	if local_t < _flug_s: _had_hold = false; _release_t = -1.0
	_t = _delay_s + maxf(0.0, local_t)
	_pull_grace_left = float((regel()["zeit"] as Dictionary)["preview_pull_grace_s"]) if p_pulling else 0.0
	_update_basis(); _update_state(maxf(0.0, local_t))

func _is_target_held() -> bool:
	if _missed or not is_instance_valid(_target): return false
	if _kampfort != null and is_instance_valid(_kampfort) and "mars" in _kampfort and _kampfort.get("mars") is Object:
		var ov: Variant = (_kampfort.get("mars") as Object).get("outcome")
		if ov != null and String(ov) != "ONGOING": return false
	if "down" in _target and bool(_target.get("down")): return false
	var fv: Variant = _target.get("fighter") if "fighter" in _target else null
	if fv is Object:
		if (fv as Object).get("hp") is int and int((fv as Object).get("hp")) <= 0: return false
		if (fv as Object).get("held") is bool and bool((fv as Object).get("held")): return true
	return _kerbe_bound

func _arc_pos(u: float, reg: Dictionary) -> Vector3:
	var wr: Dictionary = reg["wurf"] as Dictionary
	var ah: float = minf(float(wr["bogen_max_m"]), float(wr["bogen_hoehe_m"]) + _from_pos.distance_to(_aim_pos) * float(wr["bogen_dist_mul"]))
	var p: Vector3 = _from_pos.lerp(_aim_pos, u); p.y += sin(u * PI) * ah
	return p

func _update_state(local_t: float) -> bool:
	var reg: Dictionary = regel()
	if reg.is_empty(): return true
	var z: Dictionary = reg["zeit"] as Dictionary; var wr: Dictionary = reg["wurf"] as Dictionary
	var zf: Dictionary = reg["zugfaden"] as Dictionary; var fs: Dictionary = reg["fessel"] as Dictionary; var bk: Dictionary = reg["bodenklatsch"] as Dictionary
	var sp_origin: Vector3 = _spinneret_pos(reg)
	if local_t < _flug_s:
		var u: float = clampf(local_t / _flug_s, 0.0, 1.0); var pn: Vector3 = _arc_pos(u, reg)
		var fwd: Vector3 = _arc_pos(minf(u + float(wr["proj_look_step_u"]), 1.0), reg) - pn
		_proj_root.visible = true; _wrap_root.visible = false; _splat_root.visible = false
		_proj_root.global_position = pn; _proj_root.look_at(pn + (fwd.normalized() if fwd.length() > _eps_len else _dir_horiz), Vector3.UP)
		_proj_root.rotate_object_local(Vector3.BACK, u * float(wr["proj_dreh_rad"]))
		var op: float = _smooth(float(wr["proj_oeffnen_start_u"]), float(wr["proj_oeffnen_ende_u"]), u, _eps_div)
		var sxy: float = lerpf(float(wr["proj_start_xy_m"]), float(wr["proj_ende_xy_m"]), op) * _scale_f
		_proj_root.scale = Vector3(sxy, sxy, lerpf(float(wr["proj_start_z_m"]), float(wr["proj_ende_z_m"]), op) * _scale_f)
		var fi: float = _smooth(0.0, float(wr["proj_fade_in_u"]), u, _eps_div)
		_mat_proj.set_shader_parameter("fade", fi); _mat_cords_proj.set_shader_parameter("fade", fi)
		_mat_tether.set_shader_parameter("fade", 1.0); _mat_tether.set_shader_parameter("vib_amp", float(zf["flug_vib_m"]))
		_rebuild_tether(sp_origin, pn, float(zf["flug_durchhang_m"]), 0.0, false, zf); _update_dust_flight(u, pn, reg)
		return false

	_has_landed = true; _t_post = local_t - _flug_s; _proj_root.visible = false
	if _missed:
		var hm: float = float(z["hold_miss_s"]); var tm: float = hm + float(z["fade_miss_s"])
		if _t_post >= tm: return true
		var fo: float = 1.0 - _smooth(hm, tm, _t_post, _eps_div)
		var st: float = clampf(_t_post / maxf(float(z["splat_spread_s"]), _eps_div), 0.0, 1.0); var pt: float = float(bk["peak_t"])
		var sxz: float = lerpf(lerpf(float(bk["skala_start"]), float(bk["skala_peak"]), _smooth(0.0, pt, st, _eps_div)), float(bk["skala_ende"]), _smooth(pt, 1.0, st, _eps_div))
		_splat_root.visible = true; _wrap_root.visible = false; _splat_root.global_position = Vector3(_aim_pos.x, _floor_y, _aim_pos.z)
		_splat_root.scale = Vector3(sxz, lerpf(float(bk["skala_y_start"]), 1.0, st), sxz)
		_mat_splat.set_shader_parameter("fade", fo); _mat_cords_splat.set_shader_parameter("fade", fo)
		var ttm: float = float(z["tether_hold_s"]) * float(z["tether_miss_mul"]); var tsn: float = float(z["tether_snap_s"])
		if _t_post < ttm + tsn:
			_mi_tether.visible = true; var sf: float = _smooth(ttm, ttm + tsn, _t_post, _eps_div)
			_mat_tether.set_shader_parameter("fade", (1.0 - sf) * fo)
			_mat_tether.set_shader_parameter("vib_amp", lerpf(float(zf["zug_vib_m"]), 0.0, clampf(_t_post / float(z["tether_miss_vib_s"]), 0.0, 1.0)))
			_rebuild_tether(sp_origin, Vector3(_aim_pos.x, _floor_y + float(bk["y_off_m"]) + float(zf["miss_ziel_y_off_m"]), _aim_pos.z), lerpf(float(zf["miss_durchhang_m"]), float(zf["snap_abfall_m"]), sf), sf * float(zf["snap_miss_f"]), true, zf)
		else: _mi_tether.visible = false
		_update_dust_impact(_t_post, Vector3(_aim_pos.x, _floor_y, _aim_pos.z), true, reg)
		return false

	var pulling: bool = _pull_grace_left > 0.0
	if pulling: _t_pull_active = _t_post
	var hmax: float = float(z["held_max_s"]); var held_on: bool = _is_target_held() and (hmax <= 0.0 or _t_post < hmax)
	if held_on: _had_hold = true; _release_t = -1.0
	var hh: float = maxf(float(z["hold_hit_s"]), _t_pull_active + float(z["pull_hold_pad_s"])); var fh: float = float(z["fade_hit_s"]); var foh := 1.0
	if not held_on:
		if _had_hold:
			if _release_t < 0.0: _release_t = _t_post
			if _t_post >= _release_t + fh: return true
			foh = 1.0 - _smooth(_release_t, _release_t + fh, _t_post, _eps_div)
		else:
			if _t_post >= hh + fh: return true
			foh = 1.0 - _smooth(hh, hh + fh, _t_post, _eps_div)
	var sc_r: float = lerpf(float(fs["skala_start"]), float(fs["skala_ende"]), _smooth(0.0, 1.0, clampf(_t_post / maxf(float(z["tighten_s"]), _eps_div), 0.0, 1.0), _eps_div))
	_wrap_root.visible = true; _splat_root.visible = false
	var lp: PackedVector3Array = _leg_points(reg)
	if _wrap_dirty(lp, sc_r, fs): _rebuild_wrap(lp, sc_r, reg)
	_mat_wrap.set_shader_parameter("fade", foh); _mat_cords_wrap.set_shader_parameter("fade", foh); _mat_cords_loop.set_shader_parameter("fade", foh)
	var t_th: float = float(fs["t_tether"])
	var anc_tg: Vector3 = (_interp_leg(lp, 0, t_th) + _interp_leg(lp, 3, t_th)) * 0.5 - _dir_horiz * _leg_radius(t_th, fs, sc_r)
	var th_e: float = maxf(float(z["tether_hold_s"]), _t_pull_active + float(z["pull_tether_pad_s"])); var tsn_h: float = float(z["tether_snap_s"])
	if _t_post < th_e + tsn_h and is_instance_valid(_spider):
		_mi_tether.visible = true; var sfh: float = 0.0 if pulling else _smooth(th_e, th_e + tsn_h, _t_post, _eps_div)
		var sag: float = float(zf["zug_durchhang_m"]) if pulling else lerpf(float(zf["zug_durchhang_m"]), float(zf["ruhe_durchhang_m"]), clampf((_t_post - float(z["tether_sag_delay_s"])) / float(z["tether_sag_blend_s"]), 0.0, 1.0))
		_mat_tether.set_shader_parameter("vib_amp", float(zf["zug_vib_m"]) if pulling else lerpf(float(zf["zug_vib_m"]), float(zf["ruhe_vib_m"]), clampf(_t_post / float(z["tether_vib_blend_s"]), 0.0, 1.0)))
		_mat_tether.set_shader_parameter("fade", (1.0 - sfh) * foh)
		_rebuild_tether(sp_origin, anc_tg, lerpf(sag, float(zf["snap_abfall_m"]), sfh), sfh, false, zf)
	else: _mi_tether.visible = false
	_update_dust_impact(_t_post, anc_tg, false, reg)
	return false

func _rebuild_tether(sp_w: Vector3, tg_w: Vector3, sag_m: float, snap_f: float, fc: bool, zf: Dictionary) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	var cp: Vector3 = cam.global_position if cam != null else (tg_w + Vector3(0.0, 2.5, 5.0))
	var pe: float = float(zf["dirty_eps_m"]); pe *= pe; var ce: float = float(zf["dirty_cam_eps_m"]); ce *= ce; var de: float = float(zf["dirty_param_eps"])
	if not _last_tether_key.is_empty() and bool(_last_tether_key[5]) == fc and sp_w.distance_squared_to(_last_tether_key[0] as Vector3) <= pe and tg_w.distance_squared_to(_last_tether_key[1] as Vector3) <= pe and cp.distance_squared_to(_last_tether_key[2] as Vector3) <= ce and absf(sag_m - float(_last_tether_key[3])) <= de and absf(snap_f - float(_last_tether_key[4])) <= de:
		return
	_tether_rebuilds += 1; _last_tether_key = [sp_w, tg_w, cp, sag_m, snap_f, fc]
	var segs: int = int(zf["segs"]); var fy_sp: float = _floor_h(sp_w) + float(zf["boden_lift_m"]); var fy_tg: float = _floor_h(tg_w) + float(zf["boden_lift_m"])
	_im_tether.clear_surfaces(); _im_tether.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var fhm: float = float(zf["faecher_hoch_mul"]); var fho: float = float(zf["faecher_hoch_off_m"]); var ndx: float = float(zf["neben_durchhang_extra"]); var buh: float = float(zf["boden_unterhang_m"]); var tlv: float = float(zf["lv_step"])
	for si: int in int(zf["anzahl"]):
		var sp_s: float = 0.0 if si == 0 else (-1.0 if si == 1 else 1.0)
		var hw: float = (float(zf["haupt_breite_m"]) if si == 0 else float(zf["neben_breite_m"])) * 0.5 * _scale_f
		var pa: Vector3 = sp_w + _side_horiz * (sp_s * float(zf["faecher_spinne_lat_m"])) + Vector3.UP * (sp_s * float(zf["faecher_spinne_hoch_m"]))
		var pb: Vector3 = tg_w + _side_horiz * (sp_s * float(zf["faecher_seitlich_m"])) + Vector3.UP * (absf(sp_s) * float(zf["faecher_hoch_m"]) * fhm - absf(sp_s) * fho)
		var prev := pa
		for k: int in range(1, segs + 1):
			var u: float = float(k) / float(segs); var cur: Vector3 = pa.lerp(pb, u); var ar: float = sin(u * PI)
			cur.y -= sag_m * ar * (1.0 + absf(sp_s) * ndx) + (snap_f * float(zf["snap_extra_hang_m"]) * ar if snap_f > 0.01 else 0.0)
			cur.y = maxf(cur.y, lerpf(fy_sp, fy_tg, u) - (0.0 if fc else buh))
			var a: Vector3 = to_local(prev); var b: Vector3 = to_local(cur); var d: Vector3 = b - a
			if d.length_squared() >= _eps_div * 0.1:
				var vl: Vector3 = to_local(cp) - (a + b) * 0.5; var sd: Vector3 = d.cross(vl)
				sd = (Vector3.UP if sd.length_squared() < _eps_div else sd.normalized()) * hw
				_quad(_im_tether, a - sd, a + sd, b + sd, b - sd, Vector2(float(k - 1) / float(segs), 0.0), Vector2(u, 1.0), vl.normalized() if vl.length_squared() > _eps_div else Vector3.UP, Color(float(si) * tlv, 0.0, 0.0, 1.0))
			prev = cur
	_im_tether.surface_end()

func _update_dust_flight(u: float, pn: Vector3, reg: Dictionary) -> void:
	var st: Dictionary = reg["staub"] as Dictionary; var u0: float = float(st["flug_start_u"]); var mm: MultiMesh = _mm_dust.multimesh
	for i: int in _dust_seeds.size():
		var sd: Dictionary = _dust_seeds[i]
		if not bool(sd["flug"]) or u < u0:
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.01), pn)); mm.set_instance_color(i, Color(0.5, float(sd["seed"]), 0.0, 0.0)); continue
		var du: float = clampf((u - u0) / maxf(1.0 - u0, _eps_div), 0.0, 1.0)
		var bp: Vector3 = _arc_pos(clampf(u - float(sd["u"]) * float(st["flug_trail_u"]), 0.0, 1.0), reg) + _side_horiz * float(sd["sx"]) + Vector3.UP * float(sd["sy"])
		var sz: float = float(sd["size"]) * lerpf(float(st["flug_size_start"]), float(st["flug_size_end"]), du)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), to_local(bp)))
		mm.set_instance_color(i, Color(float(sd["tone"]), float(sd["seed"]), 0.0, sin(du * PI) * float(st["flug_alpha_max"])))

func _update_dust_impact(post_t: float, cw: Vector3, is_miss: bool, reg: Dictionary) -> void:
	var z: Dictionary = reg["zeit"] as Dictionary; var st: Dictionary = reg["staub"] as Dictionary
	var dur: float = maxf(float(z["dust_miss_s"]) if is_miss else float(z["dust_hit_s"]), _eps_div); var mm: MultiMesh = _mm_dust.multimesh
	var rpow: float = float(st["hit_rad_pow"]); var afm: float = float(st["alpha_fade_mul"])
	for i: int in _dust_seeds.size():
		var sd: Dictionary = _dust_seeds[i]; var lt: float = clampf((post_t - float(sd["delay"])) / dur, 0.0, 1.0)
		if lt <= 0.0 or lt >= 1.0:
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.01), to_local(cw))); mm.set_instance_color(i, Color(0.5, float(sd["seed"]), 0.0, 0.0)); continue
		var ang: float = float(sd["ang"]); var rad: float = float(sd["rad_miss"] if is_miss else sd["rad_hit"]) * pow(lt, rpow)
		var wp: Vector3 = cw + Vector3(cos(ang) * rad, sin(lt * PI) * float(sd["h_miss"] if is_miss else sd["h_hit"]), sin(ang) * rad)
		if is_miss: wp.y = maxf(wp.y, _floor_y + float(st["miss_floor_lift_m"]))
		var sz: float = float(sd["size"]) * lerpf(float(st["hit_size_start"]), float(st["hit_size_end"]), lt)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), to_local(wp)))
		mm.set_instance_color(i, Color(float(sd["tone"]), float(sd["seed"]), 0.0, sin(pow(lt, 0.5) * PI) * (1.0 - lt * afm)))
