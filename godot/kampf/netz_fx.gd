class_name NetzFx
extends Node3D
## Spinnennetz-Effekt im Kampf (Wurf mit gespanntem Zugfaden, umhuellende Fesselung am Ziel, Bodenklatsch bei Fehlschuss).
## 100 % matt (kein Selbstleuchten, 0 OmniLight3D, reagiert rein diffus auf die echte Hoehlen-/Waldbeleuchtung).
## Alle Werte, Farben, Zeiten und Masse stammen zentral aus res://regeln/netz_fx.json.

const REGEL_PFAD := "res://regeln/netz_fx.json"
const SH_GEWEBE := preload("res://shader/vfx_netz_gewebe.gdshader")
const SH_FADEN := preload("res://shader/vfx_netz_faden.gdshader")
const SH_STAUB := preload("res://shader/vfx_netz_staub.gdshader")

const UNIT_ZERO := 0.0
const UNIT_ONE := 1.0
const UNIT_HALF := 0.5
const UNIT_TWO := 2.0
const HERMITE_A := 3.0
const HERMITE_B := 2.0
const MIN_FLOOR_SCALE := 0.01

static var _reg: Dictionary = {}

var _kampfort: Node3D = null
var _spider: Node3D = null
var _target: Node3D = null
var _missed: bool = false
var _crit: bool = false
var _delay_s: float = 0.0
var _flug_s: float = 0.605
var _t: float = 0.0
var _t_post: float = 0.0
var _t_pull_active: float = 0.0
var _pull_grace_left: float = 0.0
var _has_launched: bool = false
var _has_landed: bool = false
var _kerbe_bound: bool = false
var _had_hold: bool = false
var _release_t: float = -1.0
var _prev_target_pos: Vector3 = Vector3.ZERO
var _from_pos: Vector3 = Vector3.ZERO
var _aim_pos: Vector3 = Vector3.ZERO
var _floor_y: float = 0.0
var _seed_val: int = 1
var _scale_f: float = 1.0
var _eps_div: float = 0.0001
var _eps_len: float = 0.001
var _eps_ortho: float = 0.01
var _rng := RandomNumberGenerator.new()

var _mat_proj: ShaderMaterial = null
var _mat_wrap: ShaderMaterial = null
var _mat_splat: ShaderMaterial = null
var _mat_cords_proj: ShaderMaterial = null
var _mat_cords_wrap: ShaderMaterial = null
var _mat_cords_splat: ShaderMaterial = null
var _mat_tether: ShaderMaterial = null
var _mat_dust: ShaderMaterial = null

var _proj_root: Node3D = null
var _wrap_root: Node3D = null
var _splat_root: Node3D = null
var _mi_tether: MeshInstance3D = null
var _im_tether: ImmediateMesh = null
var _mm_dust: MultiMeshInstance3D = null
var _dust_seeds: Array[Dictionary] = []
var _manual_phase: bool = false

var _spider_last_pos: Vector3 = Vector3.ZERO
var _target_last_pos: Vector3 = Vector3.ZERO
var _dir_horiz: Vector3 = Vector3.RIGHT
var _side_horiz: Vector3 = Vector3.FORWARD

var _tether_count: int = 3
var _tether_segs: int = 14
var _tether_w_main: float = 0.015
var _tether_w_side: float = 0.009
var _tether_fan_sp_lat: float = 0.018
var _tether_fan_sp_up: float = 0.012
var _tether_fan_lat: float = 0.13
var _tether_fan_up: float = 0.065
var _flug_dust_start_u: float = 0.28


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
		for pflicht: String in ["zeit", "farben", "ort_daempfung", "shader_gewebe", "shader_faden", "shader_staub", "wurf", "zugfaden", "fessel", "bodenklatsch", "staub", "licht_schutz"]:
			if not d.has(pflicht):
				push_error("netz_fx.json: Pflichtabschnitt '%s' fehlt" % pflicht)
				return {}
		_reg = d
	return _reg


static func arrives_ms() -> float:
	var reg: Dictionary = regel()
	if reg.is_empty():
		return 605.0
	var z: Dictionary = reg["zeit"] as Dictionary
	return float(z["flug_s"]) * 1000.0


static func _color3(arr: Array) -> Color:
	return Color(float(arr[0]), float(arr[1]), float(arr[2]))


static func _smoothstep(e0: float, e1: float, x: float, eps: float) -> float:
	var t: float = clampf((x - e0) / maxf(e1 - e0, eps), UNIT_ZERO, UNIT_ONE)
	return t * t * (HERMITE_A - HERMITE_B * t)


static func spawn_wurf(kampfort: Node3D, spider: Node3D, target: Node3D, missed: bool, delay_ms: float = 0.0, crit: bool = false, actor_id: String = "", target_id: String = "", kerbe_bindung: bool = false) -> Node3D:
	if kampfort == null or not is_instance_valid(spider) or not is_instance_valid(target):
		return null
	var reg: Dictionary = regel()
	if reg.is_empty():
		return null
	# Vorheriges aktives Netz auf demselben Ziel sanft entfernen, damit nichts endlos stapelt
	for child: Node in kampfort.get_children():
		if child is NetzFx and (child as NetzFx)._target == target and not (child as NetzFx)._missed and not missed:
			(child as NetzFx).queue_free()
	var fx := NetzFx.new()
	fx.name = "NetzFx"
	fx._kampfort = kampfort
	fx._spider = spider
	fx._target = target
	fx._missed = missed
	fx._crit = crit
	fx._kerbe_bound = kerbe_bindung and not missed
	var z: Dictionary = reg["zeit"] as Dictionary
	fx._delay_s = maxf(UNIT_ZERO, delay_ms / 1000.0)
	fx._flug_s = maxf(float(z["min_flug_s"]), float(z["flug_s"]))
	fx._scale_f = float(z["krit_skala"]) if crit else UNIT_ONE
	fx._seed_val = (hash(actor_id + "|" + target_id) ^ int(Time.get_ticks_usec() & 0x7FFFFFFF)) & 0x7FFFFFFF
	if fx._seed_val == 0:
		fx._seed_val = 1337
	kampfort.add_child(fx)
	return fx


## Loest die visuelle Kerbe-Netzbindung aller aktiven Netze (sobald der gefesselte Held seinen Zug ausfuehrt).
static func loese_kerbe(kampfort: Node3D) -> void:
	if kampfort == null or not is_instance_valid(kampfort):
		return
	for child: Node in kampfort.get_children():
		if child is NetzFx:
			var nfx: NetzFx = child as NetzFx
			nfx._kerbe_bound = false


func _ready() -> void:
	var reg: Dictionary = regel()
	if reg.is_empty():
		queue_free()
		return
	var ls: Dictionary = reg["licht_schutz"] as Dictionary
	_eps_div = float(ls["eps_div"])
	_eps_len = float(ls["eps_len"])
	_eps_ortho = float(ls["eps_ortho"])
	var zf: Dictionary = reg["zugfaden"] as Dictionary
	_tether_count = int(zf["anzahl"])
	_tether_segs = int(zf["segs"])
	_tether_w_main = float(zf["haupt_breite_m"])
	_tether_w_side = float(zf["neben_breite_m"])
	_tether_fan_sp_lat = float(zf["faecher_spinne_lat_m"])
	_tether_fan_sp_up = float(zf["faecher_spinne_hoch_m"])
	_tether_fan_lat = float(zf["faecher_seitlich_m"])
	_tether_fan_up = float(zf["faecher_hoch_m"])
	var st_cfg: Dictionary = reg["staub"] as Dictionary
	_flug_dust_start_u = float(st_cfg["flug_start_u"])
	_rng.seed = _seed_val
	_init_materials(reg)
	_build_tether_node()
	_build_dust_node(reg)
	if is_instance_valid(_spider):
		_spider_last_pos = _spider.global_position
	if is_instance_valid(_target):
		_target_last_pos = _target.global_position
		_prev_target_pos = _target.global_position
	_update_basis()
	if _delay_s <= UNIT_ZERO:
		_launch_now()
	else:
		_set_all_visible(false)


func _set_all_visible(v: bool) -> void:
	if _proj_root != null:
		_proj_root.visible = v
	if _wrap_root != null:
		_wrap_root.visible = v
	if _splat_root != null:
		_splat_root.visible = v
	if _mi_tether != null:
		_mi_tether.visible = v
	if _mm_dust != null:
		_mm_dust.visible = v


func _is_hoehle() -> bool:
	return _kampfort != null and is_instance_valid(_kampfort) and "ort" in _kampfort and String(_kampfort.get("ort")) == "hoehle"


func _ort_cfg(reg: Dictionary) -> Dictionary:
	var od: Dictionary = reg["ort_daempfung"] as Dictionary
	var key: String = "hoehle" if _is_hoehle() else "wald"
	return od[key] as Dictionary


func _init_materials(reg: Dictionary) -> void:
	var fb: Dictionary = reg["farben"] as Dictionary
	var sg: Dictionary = reg["shader_gewebe"] as Dictionary
	var sf: Dictionary = reg["shader_faden"] as Dictionary
	var ss: Dictionary = reg["shader_staub"] as Dictionary
	var oc: Dictionary = _ort_cfg(reg)

	var c_hell: Color = _color3(fb["seide_hell"] as Array)
	var c_mid: Color = _color3(fb["seide_mittel"] as Array)
	var c_dunk: Color = _color3(fb["seide_dunkel"] as Array)
	var c_kante: Color = _color3(fb["kante_dunkel"] as Array)
	var t_arr: Array = oc["tint"] as Array
	var tint_v := Vector3(float(t_arr[0]), float(t_arr[1]), float(t_arr[2]))
	var seed_f: float = float(_seed_val % 997) * 0.031

	_mat_proj = _make_gewebe_mat(sg, c_hell, c_mid, c_dunk, c_kante, seed_f, UNIT_ZERO, UNIT_ONE, float(oc["flug_mul"]), tint_v, float(oc["flug_sheet_mul"]))
	_mat_wrap = _make_gewebe_mat(sg, c_hell, c_mid, c_dunk, c_kante, seed_f + 1.7, UNIT_ZERO, 0.45, float(oc["fessel_mul"]), tint_v, float(sg["sheet_mul"]))
	_mat_splat = _make_gewebe_mat(sg, c_hell, c_mid, c_dunk, c_kante, seed_f + 3.1, UNIT_ONE, 0.25, float(oc["klatsch_mul"]), tint_v, float(sg["sheet_mul"]))

	_mat_cords_proj = _make_faden_mat(sf, c_hell, c_mid, c_dunk, c_kante, seed_f + 0.4, UNIT_ONE, float(oc["faden_flug_mul"]), tint_v)
	_mat_cords_wrap = _make_faden_mat(sf, c_hell, c_mid, c_dunk, c_kante, seed_f + 0.8, UNIT_ONE, float(oc["fessel_mul"]), tint_v)
	_mat_cords_splat = _make_faden_mat(sf, c_hell, c_mid, c_dunk, c_kante, seed_f + 2.4, UNIT_ONE, float(oc["faden_klatsch_mul"]), tint_v)
	_mat_tether = _make_faden_mat(sf, c_hell, c_mid, c_dunk, c_kante, seed_f + 4.2, UNIT_ZERO, float(oc["tether_mul"]), tint_v)

	_mat_dust = ShaderMaterial.new()
	_mat_dust.shader = SH_STAUB
	_mat_dust.render_priority = 4
	_mat_dust.set_shader_parameter("noise_scale", float(ss["noise_scale"]))
	_mat_dust.set_shader_parameter("soft_edge", float(ss["soft_edge"]))
	_mat_dust.set_shader_parameter("alpha_max", float(ss["alpha_max"]))
	_mat_dust.set_shader_parameter("albedo_mul", float(oc["staub_mul"]))
	_mat_dust.set_shader_parameter("albedo_tint", tint_v)


func _make_gewebe_mat(sg: Dictionary, c_hell: Color, c_mid: Color, c_dunk: Color, c_kante: Color, seed_f: float, mode_radial: float, flutter_scale: float, albedo_mul: float, albedo_tint: Vector3, sheet_mul: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SH_GEWEBE
	m.render_priority = 1 if mode_radial > UNIT_HALF else 2
	m.set_shader_parameter("seide_hell", c_hell)
	m.set_shader_parameter("seide_mittel", c_mid)
	m.set_shader_parameter("seide_dunkel", c_dunk)
	m.set_shader_parameter("kante_dunkel", c_kante)
	m.set_shader_parameter("seed_offset", seed_f)
	m.set_shader_parameter("mode_radial", mode_radial)
	m.set_shader_parameter("fbm_scale_u", float(sg["fbm_scale_u"]))
	m.set_shader_parameter("fbm_scale_v", float(sg["fbm_scale_v"]))
	m.set_shader_parameter("strand_freq_a", float(sg["strand_freq_a"]))
	m.set_shader_parameter("strand_freq_b", float(sg["strand_freq_b"]))
	m.set_shader_parameter("strand_sharp", float(sg["strand_sharp"]))
	m.set_shader_parameter("hole_thresh", float(sg["hole_thresh"]))
	m.set_shader_parameter("hole_soft", float(sg["hole_soft"]))
	m.set_shader_parameter("edge_feather", float(sg["edge_feather"]))
	m.set_shader_parameter("rim_dark", float(sg["rim_dark"]))
	m.set_shader_parameter("normal_strength", float(sg["normal_strength"]))
	m.set_shader_parameter("flutter_amp", float(sg["flutter_amp"]))
	m.set_shader_parameter("flutter_freq", float(sg["flutter_freq"]))
	m.set_shader_parameter("flutter_scale", flutter_scale)
	m.set_shader_parameter("alpha_max", float(sg["alpha_max"]))
	m.set_shader_parameter("albedo_mul", albedo_mul)
	m.set_shader_parameter("albedo_tint", albedo_tint)
	m.set_shader_parameter("sheet_mul", sheet_mul)
	m.set_shader_parameter("fade", UNIT_ONE)
	return m


func _make_faden_mat(sf: Dictionary, c_hell: Color, c_mid: Color, c_dunk: Color, c_kante: Color, seed_f: float, taper_ends: float, albedo_mul: float, albedo_tint: Vector3) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SH_FADEN
	m.render_priority = 3
	m.set_shader_parameter("seide_hell", c_hell)
	m.set_shader_parameter("seide_mittel", c_mid)
	m.set_shader_parameter("seide_dunkel", c_dunk)
	m.set_shader_parameter("kante_dunkel", c_kante)
	m.set_shader_parameter("seed_offset", seed_f)
	m.set_shader_parameter("fbm_scale", float(sf["fbm_scale"]))
	m.set_shader_parameter("bead_freq", float(sf["bead_freq"]))
	m.set_shader_parameter("bead_amp", float(sf["bead_amp"]))
	m.set_shader_parameter("edge_dark", float(sf["edge_dark"]))
	m.set_shader_parameter("normal_strength", float(sf["normal_strength"]))
	m.set_shader_parameter("vib_freq", float(sf["vib_freq"]))
	m.set_shader_parameter("vib_amp", UNIT_ZERO)
	m.set_shader_parameter("taper_ends", taper_ends)
	m.set_shader_parameter("alpha_max", float(sf["alpha_max"]))
	m.set_shader_parameter("albedo_mul", albedo_mul)
	m.set_shader_parameter("albedo_tint", albedo_tint)
	m.set_shader_parameter("fade", UNIT_ONE)
	return m


func _update_basis() -> void:
	var sp_p: Vector3 = _spider.global_position if is_instance_valid(_spider) else _spider_last_pos
	var tg_p: Vector3 = _target.global_position if is_instance_valid(_target) else _target_last_pos
	var d := Vector3(tg_p.x - sp_p.x, UNIT_ZERO, tg_p.z - sp_p.z)
	if d.length() > _eps_ortho:
		_dir_horiz = d.normalized()
	_side_horiz = Vector3(-_dir_horiz.z, UNIT_ZERO, _dir_horiz.x)


func _target_h() -> float:
	var reg: Dictionary = regel()
	var wr: Dictionary = reg["wurf"] as Dictionary
	if is_instance_valid(_target) and _target.has_method("head"):
		var hv: Vector3 = _target.call("head") as Vector3
		return clampf(hv.y - _target.global_position.y, float(wr["ziel_min_hoch_m"]), float(wr["ziel_max_hoch_m"]))
	return float(wr["ziel_fallback_hoch_m"])


func _spinneret_pos() -> Vector3:
	var reg: Dictionary = regel()
	var wr: Dictionary = reg["wurf"] as Dictionary
	var sp_p: Vector3 = _spider.global_position if is_instance_valid(_spider) else _spider_last_pos
	if is_instance_valid(_spider):
		var model_v: Variant = _spider.get("model") if "model" in _spider else null
		if model_v is Node:
			var sk: Skeleton3D = (model_v as Node).find_child("Skeleton3D", true, false) as Skeleton3D
			if sk == null:
				var sks: Array[Node] = (model_v as Node).find_children("*", "Skeleton3D", true, false)
				if not sks.is_empty():
					sk = sks[0] as Skeleton3D
			if sk != null:
				var names: Array = wr["spinne_knochen"] as Array
				for pat_v: Variant in names:
					var pat_low: String = String(pat_v).to_lower()
					for bi: int in sk.get_bone_count():
						var bn: String = sk.get_bone_name(bi).to_lower()
						if bn.contains(pat_low):
							var bp: Vector3 = sk.global_transform * sk.get_bone_global_pose(bi).origin
							if bp.y > sp_p.y + float(wr["spinne_knochen_min_y_m"]):
								return bp - _dir_horiz * float(wr["spinne_knochen_rueck_m"]) + Vector3.UP * float(wr["spinne_knochen_hoch_m"])
	return sp_p - _dir_horiz * float(wr["spinne_rueck_m"]) + Vector3.UP * float(wr["spinne_hoch_m"])


func _floor_height(at: Vector3) -> float:
	if _kampfort != null and is_instance_valid(_kampfort) and _kampfort.has_method("_ground"):
		var g: Vector3 = _kampfort.call("_ground", at.x, at.z) as Vector3
		return g.y
	return _target_last_pos.y


func _collect_ui_rects(sr: Rect2, bk: Dictionary) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var pad: float = float(bk["fehlschuss_ui_rand_px"])
	var dp_est: float = maxf(sr.size.x / 412.0, 1.0)
	if _kampfort != null and is_instance_valid(_kampfort) and "ui" in _kampfort:
		var ui_v: Variant = _kampfort.get("ui")
		if ui_v is Object:
			var ui_o: Object = ui_v as Object
			var dp_v: Variant = ui_o.get("dp")
			if dp_v is float or dp_v is int:
				dp_est = maxf(float(dp_v), 1.0)
			for key: String in ["dice_rect", "tempo_rect", "karte_rect", "hilfe_rect", "win_rect", "lose_rect"]:
				var rv: Variant = ui_o.get(key)
				if rv is Rect2:
					var r: Rect2 = rv as Rect2
					if r.size.x > UNIT_ONE and r.size.y > UNIT_ONE:
						out.append(r.grow(pad))
	var band_h: float = float(bk["fehlschuss_ui_band_hoch_px"]) * (dp_est / 1.75)
	var right_frac: float = float(bk["fehlschuss_ui_rechts_anteil"])
	out.append(Rect2(sr.end.x * (UNIT_ONE - right_frac) - pad, sr.end.y - band_h - pad, sr.end.x * right_frac + pad * UNIT_TWO, band_h + pad * UNIT_TWO))
	var bot_m: float = float(bk["fehlschuss_ui_boden_rand_px"]) * (dp_est / 1.75)
	out.append(Rect2(sr.position.x, sr.end.y - bot_m, sr.size.x, bot_m + pad))
	return out


func _collect_light_sources() -> Array[Vector3]:
	var out: Array[Vector3] = []
	if _kampfort == null or not is_instance_valid(_kampfort) or not ("forest" in _kampfort):
		return out
	var f_v: Variant = _kampfort.get("forest")
	if not (f_v is Node):
		return out
	var hl: Node = (f_v as Node).get_node_or_null("Hoehlenlicht")
	if hl != null and "quellen" in hl:
		var qv: Variant = hl.get("quellen")
		if qv is Array:
			for p_v: Variant in (qv as Array):
				if p_v is Vector3:
					out.append(p_v as Vector3)
	return out


func _pick_miss_point(reg: Dictionary) -> Vector3:
	var bk: Dictionary = reg["bodenklatsch"] as Dictionary
	var sp_p: Vector3 = _spider.global_position if is_instance_valid(_spider) else _spider_last_pos
	var tg_p: Vector3 = _target.global_position if is_instance_valid(_target) else _target_last_pos
	var d_h := Vector3(tg_p.x - sp_p.x, UNIT_ZERO, tg_p.z - sp_p.z)
	var dir: Vector3 = d_h.normalized() if d_h.length() > _eps_ortho else Vector3.RIGHT
	var side := Vector3(-dir.z, UNIT_ZERO, dir.x)
	var cam: Camera3D = null
	var sr := Rect2(UNIT_ZERO, UNIT_ZERO, 1280.0, 720.0)
	var vp: Viewport = get_viewport()
	if vp != null:
		cam = vp.get_camera_3d()
		sr = vp.get_visible_rect()
	if _kampfort != null and is_instance_valid(_kampfort) and _kampfort.has_method("scene_rect"):
		sr = _kampfort.call("scene_rect") as Rect2
	var backs: Array = bk["fehlschuss_rueck_m"] as Array
	var lats: Array = bk["fehlschuss_seit_m"] as Array
	var rand_min: float = float(bk["fehlschuss_rand_min"])
	var rand_max: float = float(bk["fehlschuss_rand_max"])
	var top_min: float = float(bk["fehlschuss_oben_min"])
	var bot_max: float = float(bk["fehlschuss_unten_max"])
	var ring_r: float = float(bk["fehlschuss_zielring_r_m"])
	var ring_margin: float = float(bk["fehlschuss_ring_rand_m"])
	var splat_outer_r: float = float(bk["r_aussen_m"]) * float(bk["skala_peak"]) * _scale_f
	var min_tg_dist: float = ring_r + splat_outer_r + ring_margin
	var min_other_dist: float = float(bk["fehlschuss_frei_abstand_m"]) + splat_outer_r * UNIT_HALF
	var min_src_dist: float = float(bk["fehlschuss_quelle_min_m"])
	var clear_max: float = float(bk["fehlschuss_klar_max_m"])
	var depth_pen: float = float(bk["fehlschuss_tiefe_malus"])
	var lat_pen: float = float(bk["fehlschuss_lat_malus"])
	var ideal_dist: float = float(bk["fehlschuss_ideal_dist_m"])
	var dist_pen: float = float(bk["fehlschuss_dist_malus"])
	var ui_rects: Array[Rect2] = _collect_ui_rects(sr, bk)
	var sources: Array[Vector3] = _collect_light_sources()
	var figs_dict: Dictionary = {}
	if _kampfort != null and "figures" in _kampfort:
		var fv: Variant = _kampfort.get("figures")
		if fv is Dictionary:
			figs_dict = fv as Dictionary

	var best: Vector3 = tg_p + side * float(lats[0]) - dir * float(backs[0])
	best.y = _floor_height(best)
	var best_score: float = -INF
	var best_hard_ok: bool = false
	var d_on: float = _cam_depth(cam, tg_p)
	var d_sp: float = _cam_depth(cam, sp_p)
	var tg_screen: Vector2 = cam.unproject_position(tg_p) if cam != null else Vector2(-9999.0, -9999.0)
	var tg_head_screen: Vector2 = cam.unproject_position(tg_p + Vector3.UP * _target_h()) if cam != null else Vector2(-9999.0, -9999.0)
	var hero_min_x: float = minf(tg_screen.x, tg_head_screen.x) - sr.size.x * 0.06
	var hero_max_x: float = maxf(tg_screen.x, tg_head_screen.x) + sr.size.x * 0.06
	var hero_min_y: float = minf(tg_screen.y, tg_head_screen.y) - sr.size.y * 0.04
	var hero_max_y: float = maxf(tg_screen.y, tg_head_screen.y)
	var d_mid: float = (d_on + d_sp) * UNIT_HALF
	for back_v: Variant in backs:
		for lat_v: Variant in lats:
			var q: Vector3 = tg_p - dir * float(back_v) + side * float(lat_v)
			q.y = _floor_height(q)
			var tg_dist: float = Vector2(q.x - tg_p.x, q.z - tg_p.z).length()
			var clear: float = clear_max
			var hard_ok: bool = tg_dist >= min_tg_dist
			for id_k: Variant in figs_dict:
				var o_v: Variant = figs_dict[id_k]
				if o_v is Node3D:
					var o_n: Node3D = o_v as Node3D
					if o_n.visible:
						var od: float = Vector2(q.x - o_n.global_position.x, q.z - o_n.global_position.z).length()
						clear = minf(clear, od)
						if o_n != _target and od < min_other_dist:
							hard_ok = false
			var src_pen: float = UNIT_ZERO
			for sp_src: Vector3 in sources:
				var sd: float = Vector2(q.x - sp_src.x, q.z - sp_src.z).length()
				if sd < min_src_dist:
					hard_ok = false
					src_pen += (min_src_dist - sd) * 4.0
			var ui_pen: float = UNIT_ZERO
			if cam != null:
				var sq: Vector2 = cam.unproject_position(q)
				if sq.x < sr.position.x + sr.size.x * rand_min or sq.x > sr.position.x + sr.size.x * rand_max:
					hard_ok = false
					ui_pen += 5.0
				if sq.y < sr.position.y + sr.size.y * top_min or sq.y > sr.position.y + sr.size.y * bot_max:
					hard_ok = false
					ui_pen += 5.0
				# Nicht hinter dem Heldenkoerper verstecken
				if _cam_depth(cam, q) > d_on and sq.x >= hero_min_x and sq.x <= hero_max_x and sq.y >= hero_min_y and sq.y <= hero_max_y:
					hard_ok = false
					ui_pen += 8.0
				for rim_i: int in 9:
					var rp: Vector3 = q
					if rim_i > 0:
						var ra: float = float(rim_i - 1) * (TAU / 8.0)
						rp = q + Vector3(cos(ra) * splat_outer_r, UNIT_ZERO, sin(ra) * splat_outer_r)
						rp.y = _floor_height(rp)
					var srp: Vector2 = cam.unproject_position(rp)
					for ur: Rect2 in ui_rects:
						if ur.has_point(srp):
							hard_ok = false
							ui_pen += 10.0
							break
			var score: float = minf(clear, clear_max) - maxf(d_mid - _cam_depth(cam, q), UNIT_ZERO) * depth_pen - absf(float(lat_v)) * lat_pen - absf(tg_dist - ideal_dist) * dist_pen - src_pen - ui_pen
			if (hard_ok and not best_hard_ok) or (hard_ok == best_hard_ok and score > best_score):
				best_hard_ok = hard_ok
				best_score = score
				best = q
	return best


func _cam_depth(cam: Camera3D, p: Vector3) -> float:
	if cam == null:
		return UNIT_ZERO
	return -(cam.global_transform.affine_inverse() * p).z


func _launch_now() -> void:
	if _has_launched:
		return
	var reg: Dictionary = regel()
	if reg.is_empty():
		return
	_has_launched = true
	_update_basis()
	_from_pos = _spinneret_pos()
	var wr: Dictionary = reg["wurf"] as Dictionary
	var th: float = _target_h()
	if _missed:
		_aim_pos = _pick_miss_point(reg)
		_floor_y = _aim_pos.y
	else:
		var tg_p: Vector3 = _target.global_position if is_instance_valid(_target) else _target_last_pos
		_floor_y = _floor_height(tg_p)
		_aim_pos = tg_p + Vector3.UP * (th * float(wr["ziel_brust_anteil"]))
	_build_projectile(reg)
	_build_wrap(reg, th)
	_build_splat(reg)
	_proj_root.visible = true
	_wrap_root.visible = false
	_splat_root.visible = false
	_mi_tether.visible = true
	_mm_dust.visible = true
	_update_state(UNIT_ZERO)


func _build_tether_node() -> void:
	_im_tether = ImmediateMesh.new()
	_mi_tether = MeshInstance3D.new()
	_mi_tether.mesh = _im_tether
	_mi_tether.material_override = _mat_tether
	_mi_tether.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi_tether.extra_cull_margin = 4.0
	add_child(_mi_tether)


func _build_dust_node(reg: Dictionary) -> void:
	var st: Dictionary = reg["staub"] as Dictionary
	var count: int = int(st["count"])
	var flug_n: int = int(st["flug_anz"])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var qm := QuadMesh.new()
	qm.size = Vector2(UNIT_ONE, UNIT_ONE)
	mm.mesh = qm
	mm.instance_count = count
	_mm_dust = MultiMeshInstance3D.new()
	_mm_dust.multimesh = mm
	_mm_dust.material_override = _mat_dust
	_mm_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mm_dust.extra_cull_margin = 3.0
	add_child(_mm_dust)

	_dust_seeds.clear()
	for i: int in count:
		var is_flug: bool = i < flug_n
		_dust_seeds.append({
			"flug": is_flug,
			"u": float(i) / maxf(float(flug_n), UNIT_ONE) if is_flug else UNIT_ZERO,
			"ang": _rng.randf() * TAU,
			"rad_hit": lerpf(float(st["hit_rad_min_m"]), float(st["hit_rad_max_m"]), _rng.randf()),
			"h_hit": lerpf(float(st["hit_hoch_min_m"]), float(st["hit_hoch_max_m"]), _rng.randf()),
			"rad_miss": lerpf(float(st["miss_rad_min_m"]), float(st["miss_rad_max_m"]), _rng.randf()),
			"h_miss": lerpf(float(st["miss_hoch_min_m"]), float(st["miss_hoch_max_m"]), _rng.randf()),
			"size": lerpf(float(st["size_min_m"]), float(st["size_max_m"]), _rng.randf()) * _scale_f,
			"streu_x": (_rng.randf() - UNIT_HALF) * UNIT_TWO * float(st["flug_streu_m"]),
			"streu_y": (_rng.randf() - UNIT_HALF) * float(st["flug_streu_m"]),
			"tone": lerpf(0.42, 0.72, _rng.randf()),
			"seed": _rng.randf(),
			"delay": _rng.randf() * 0.14,
		})


func _build_projectile(reg: Dictionary) -> void:
	var wr: Dictionary = reg["wurf"] as Dictionary
	_proj_root = Node3D.new()
	_proj_root.name = "Proj"
	add_child(_proj_root)

	var st_sheet := SurfaceTool.new()
	st_sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	var layers: int = int(wr["proj_schichten"])
	var u_segs: int = int(wr["proj_u_segs"])
	var v_segs: int = int(wr["proj_v_segs"])
	var dome: float = float(wr["proj_woelbung_m"])
	var wobble_a: float = float(wr["proj_rand_unruhe"])
	for li: int in layers:
		var lf: float = UNIT_HALF if layers <= 1 else float(li) / float(layers - 1)
		var roll: float = UNIT_ZERO if layers <= 1 else lf * 0.95 - 0.42 + (_rng.randf() - UNIT_HALF) * 0.35
		var tilt: float = UNIT_ZERO if layers <= 1 else (lf - UNIT_HALF) * 0.72 + (_rng.randf() - UNIT_HALF) * 0.35
		var b_rot := Basis(Vector3.FORWARD, roll) * Basis(Vector3.RIGHT, tilt)
		var z_off: float = UNIT_ZERO if layers <= 1 else (lf - UNIT_HALF) * 0.24
		var lcol := Color(lf, UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		for iu: int in u_segs:
			var u0: float = float(iu) / float(u_segs)
			var u1: float = float(iu + 1) / float(u_segs)
			for iv: int in v_segs:
				var v0: float = float(iv) / float(v_segs)
				var v1: float = float(iv + 1) / float(v_segs)
				var p00: Vector3 = _proj_patch_pt(u0, v0, dome, wobble_a, lf, z_off, b_rot)
				var p01: Vector3 = _proj_patch_pt(u0, v1, dome, wobble_a, lf, z_off, b_rot)
				var p11: Vector3 = _proj_patch_pt(u1, v1, dome, wobble_a, lf, z_off, b_rot)
				var p10: Vector3 = _proj_patch_pt(u1, v0, dome, wobble_a, lf, z_off, b_rot)
				var nrm: Vector3 = ((p01 - p00).cross(p10 - p00)).normalized()
				if nrm.length_squared() < _eps_len:
					nrm = Vector3.BACK
				_add_quad(st_sheet, p00, p01, p11, p10, Vector2(u0, v0), Vector2(u1, v1), nrm, lcol)
	var mi_s := MeshInstance3D.new()
	mi_s.mesh = st_sheet.commit()
	mi_s.material_override = _mat_proj
	mi_s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_proj_root.add_child(mi_s)

	# Asymmetrische Rippen-, Quer- und Schweiffaeden als 3D-Baender (keine starre Scheibe!)
	var st_c := SurfaceTool.new()
	st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rib_n: int = int(wr["proj_rippen"])
	var rib_segs: int = int(wr["proj_rippen_segs"])
	var rib_w: float = float(wr["proj_rippen_breite_m"])
	var tips: Array[Vector3] = []
	for ri: int in rib_n:
		var base_a: float = float(ri) * TAU / float(rib_n) + (_rng.randf() - UNIT_HALF) * 0.42
		var len_r: float = lerpf(0.72, 1.18, _rng.randf())
		var bend_a: float = (_rng.randf() - UNIT_HALF) * 0.52
		var z_tip: float = lerpf(0.04, 0.26, _rng.randf())
		var pts := PackedVector3Array()
		for si: int in rib_segs + 1:
			var t: float = float(si) / float(rib_segs)
			var a: float = base_a + sin(t * PI) * bend_a
			var r: float = t * len_r
			var y_mul: float = lerpf(0.74, 1.05, float(ri % 3) / 2.0)
			pts.append(Vector3(cos(a) * r, sin(a) * r * y_mul, -(UNIT_ONE - t * t) * dome * 0.7 + z_tip * t))
		tips.append(pts[pts.size() - 1])
		_add_ribbon_strip(st_c, pts, rib_w * lerpf(0.75, 1.35, _rng.randf()), float(ri) / float(rib_n), Vector3.FORWARD)

	var ring_n: int = int(wr["proj_quer_ringe"])
	var ring_w: float = float(wr["proj_quer_breite_m"])
	for qi: int in ring_n:
		var frac_base: float = lerpf(0.24, 0.88, float(qi) / maxf(float(ring_n - 1), UNIT_ONE))
		var pts_r := PackedVector3Array()
		for ri: int in rib_n + 1:
			var idx: int = ri % rib_n
			var f_j: float = clampf(frac_base + (_rng.randf() - UNIT_HALF) * 0.16, 0.15, 0.98)
			var tp: Vector3 = tips[idx] * f_j
			tp.z -= (1.0 - f_j) * dome * 0.45
			pts_r.append(tp)
		_add_ribbon_strip(st_c, pts_r, ring_w * lerpf(0.7, 1.25, _rng.randf()), float(qi) * 0.27, Vector3.FORWARD)

	var tail_n: int = int(wr["proj_schweif_anz"])
	var tail_l: float = float(wr["proj_schweif_lang_m"])
	var tail_w: float = float(wr["proj_schweif_breite_m"])
	for ti: int in tail_n:
		var ta: float = float(ti) * TAU / float(tail_n) + _rng.randf() * 0.5
		var rr: float = lerpf(0.18, 0.62, _rng.randf())
		var pts_t := PackedVector3Array()
		var t_len: float = tail_l * lerpf(0.75, 1.15, _rng.randf())
		for si: int in 10:
			var f: float = float(si) / 9.0
			var pinch: float = pow(UNIT_ONE - f, 1.35)
			pts_t.append(Vector3(
				cos(ta) * rr * pinch + sin(f * 5.0 + float(ti)) * 0.035 * f * (UNIT_ONE - f),
				sin(ta) * rr * pinch - f * 0.04 + cos(f * 4.2 + float(ti)) * 0.025 * f * (UNIT_ONE - f),
				f * t_len
			))
		_add_ribbon_strip(st_c, pts_t, tail_w, float(ti) * 0.19, Vector3.UP)

	var mi_c := MeshInstance3D.new()
	mi_c.mesh = st_c.commit()
	mi_c.material_override = _mat_cords_proj
	mi_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_proj_root.add_child(mi_c)


func _proj_patch_pt(u: float, v: float, dome: float, wobble_a: float, lf: float, z_off: float, b_rot: Basis) -> Vector3:
	var sx: float = (u * UNIT_TWO - UNIT_ONE)
	var sy: float = (v * UNIT_TWO - UNIT_ONE)
	var r2: float = minf(sx * sx + sy * sy, 1.6)
	var ang: float = atan2(sy, sx)
	var irreg: float = UNIT_ONE + wobble_a * sin(ang * 3.0 + lf * 5.1) + wobble_a * 0.55 * cos(ang * 5.0 - lf * 3.7)
	var local := Vector3(sx * irreg, sy * irreg * 0.84, -(UNIT_ONE - r2 * 0.58) * dome - z_off)
	return b_rot * local


func _build_wrap(reg: Dictionary, th: float) -> void:
	var fs: Dictionary = reg["fessel"] as Dictionary
	_wrap_root = Node3D.new()
	_wrap_root.name = "Wrap"
	add_child(_wrap_root)

	var y0: float = th * float(fs["h_unten_anteil"])
	var y1: float = th * float(fs["h_mitte_anteil"])
	var y2: float = th * float(fs["h_oben_anteil"])
	var r0: float = float(fs["radius_unten_m"]) * _scale_f
	var r1: float = float(fs["radius_mitte_m"]) * _scale_f
	var r2: float = float(fs["radius_oben_m"]) * _scale_f

	# 1) Asymmetrische, zerrissene Klebehaut-Flicken um Beine/Knie/Huefte (nie am Kopf!)
	var st_sh := SurfaceTool.new()
	st_sh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var patch_n: int = int(fs["flicken_anz"])
	var pu: int = int(fs["flicken_u_segs"])
	var pv: int = int(fs["flicken_v_segs"])
	var arc_rad: float = float(fs["flicken_bogen_rad"])
	var bulge: float = float(fs["flicken_beule_m"])
	var w_unr: float = float(fs["flicken_rand_unruhe"])
	var nrm_up: float = float(fs["normal_hoch_anteil"])
	for pi: int in patch_n:
		var a_start: float = float(pi) * TAU / float(patch_n) + (_rng.randf() - UNIT_HALF) * 0.55
		var span_a: float = arc_rad * lerpf(0.76, 1.18, _rng.randf())
		var h_low: float = lerpf(y0, y1 * 0.72, _rng.randf())
		var h_high: float = lerpf(y1 * 1.15, y2, _rng.randf())
		var lf: float = float(pi) / maxf(float(patch_n), UNIT_ONE)
		var lcol := Color(lf, UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		for iu: int in pu:
			var u0: float = float(iu) / float(pu)
			var u1: float = float(iu + 1) / float(pu)
			for iv: int in pv:
				var v0: float = float(iv) / float(pv)
				var v1: float = float(iv + 1) / float(pv)
				var p00: Vector3 = _wrap_cyl_pt(a_start + u0 * span_a, lerpf(h_low, h_high, v0), y0, y1, y2, r0, r1, r2, u0, v0, bulge, w_unr, lf)
				var p01: Vector3 = _wrap_cyl_pt(a_start + u0 * span_a, lerpf(h_low, h_high, v1), y0, y1, y2, r0, r1, r2, u0, v1, bulge, w_unr, lf)
				var p11: Vector3 = _wrap_cyl_pt(a_start + u1 * span_a, lerpf(h_low, h_high, v1), y0, y1, y2, r0, r1, r2, u1, v1, bulge, w_unr, lf)
				var p10: Vector3 = _wrap_cyl_pt(a_start + u1 * span_a, lerpf(h_low, h_high, v0), y0, y1, y2, r0, r1, r2, u1, v0, bulge, w_unr, lf)
				var nrm: Vector3 = Vector3((p00.x + p11.x) * UNIT_HALF, nrm_up, (p00.z + p11.z) * UNIT_HALF).normalized()
				_add_quad(st_sh, p00, p01, p11, p10, Vector2(u0, v0), Vector2(u1, v1), nrm, lcol)

	# Kleberock / ausgefranster Kragen am Boden um die Stiefel (ohne dunkles Loch in der Mitte)
	var kr_r: float = float(fs["kragen_r_m"]) * _scale_f
	var kr_h: float = float(fs["kragen_h_m"])
	var kr_y: float = float(fs["boden_y_off_m"])
	var kr_segs: int = int(fs["kragen_segs"])
	for ki: int in kr_segs:
		var a0: float = float(ki) * TAU / float(kr_segs)
		var a1: float = float(ki + 1) * TAU / float(kr_segs)
		var j0: float = UNIT_ONE + 0.14 * sin(a0 * 3.0 + 1.1) + 0.08 * cos(a0 * 5.0)
		var j1: float = UNIT_ONE + 0.14 * sin(a1 * 3.0 + 1.1) + 0.08 * cos(a1 * 5.0)
		var ip0 := Vector3(cos(a0) * r0 * 0.25, kr_y + kr_h, sin(a0) * r0 * 0.25)
		var ip1 := Vector3(cos(a1) * r0 * 0.25, kr_y + kr_h, sin(a1) * r0 * 0.25)
		var op0 := Vector3(cos(a0) * kr_r * j0, kr_y, sin(a0) * kr_r * j0)
		var op1 := Vector3(cos(a1) * kr_r * j1, kr_y, sin(a1) * kr_r * j1)
		_add_quad(st_sh, ip0, op0, op1, ip1, Vector2(float(ki) / float(kr_segs), UNIT_ZERO), Vector2(float(ki + 1) / float(kr_segs), UNIT_ONE), Vector3.UP, Color(0.5, UNIT_ZERO, UNIT_ZERO, UNIT_ONE))

	var mi_sh := MeshInstance3D.new()
	mi_sh.mesh = st_sh.commit()
	mi_sh.material_override = _mat_wrap
	mi_sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_wrap_root.add_child(mi_sh)

	# 2) Spiralige, eng verschnuerte 3D-Faeden, schraege Kreuzbindungen & Bodenanker
	var st_c := SurfaceTool.new()
	st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var band_n: int = int(fs["baender_anz"])
	var band_segs: int = int(fs["baender_segs"])
	var bw_thick: float = float(fs["baender_breite_m"])
	var bw_thin: float = float(fs["baender_breite_duenn_m"])
	var bw_wob: float = float(fs["baender_wackel"])
	var bw_steigung: float = float(fs["baender_steigung_m"])
	for bi: int in band_n:
		var bf: float = float(bi) / maxf(float(band_n - 1), UNIT_ONE)
		var yc: float = lerpf(y0 + 0.03, y2 - 0.03, bf)
		var ph: float = _rng.randf() * TAU
		var arc_len: float = TAU * lerpf(1.05, 1.38, _rng.randf())
		var slope: float = (_rng.randf() - UNIT_HALF) * UNIT_TWO * bw_steigung
		var w_b: float = lerpf(bw_thin, bw_thick, _rng.randf())
		var pts := PackedVector3Array()
		for si: int in band_segs + 1:
			var frac: float = float(si) / float(band_segs)
			var ang: float = ph + frac * arc_len
			var yy: float = clampf(yc + (frac - UNIT_HALF) * slope + 0.024 * sin(ang * 2.0 + float(bi)), y0, y2)
			var rr: float = _wrap_radius(yy, y0, y1, y2, r0, r1, r2) * (UNIT_ONE + bw_wob * sin(ang * 3.0 + float(bi) * 1.9)) + 0.008
			pts.append(Vector3(cos(ang) * rr, yy, sin(ang) * rr))
		_add_ribbon_strip(st_c, pts, w_b, bf, Vector3.UP)

	var cross_n: int = int(fs["kreuz_anz"])
	var cross_segs: int = int(fs["kreuz_segs"])
	var cross_w: float = float(fs["kreuz_breite_m"])
	for ci: int in cross_n:
		var a0: float = float(ci) * TAU / float(cross_n) + (_rng.randf() - UNIT_HALF) * 0.45
		var a1: float = a0 + lerpf(0.42, 1.25, _rng.randf()) * (UNIT_ONE if ci % 2 == 0 else -UNIT_ONE)
		var ya: float = lerpf(y0, y1 * 0.9, _rng.randf())
		var yb: float = lerpf(y1 * 1.05, y2, _rng.randf())
		var pts_x := PackedVector3Array()
		for si: int in cross_segs + 1:
			var f: float = float(si) / float(cross_segs)
			var ang: float = lerpf(a0, a1, f)
			var yy: float = lerpf(ya, yb, f)
			var rr: float = _wrap_radius(yy, y0, y1, y2, r0, r1, r2) + 0.022 + sin(f * PI) * 0.032
			pts_x.append(Vector3(cos(ang) * rr, yy, sin(ang) * rr))
		_add_ribbon_strip(st_c, pts_x, cross_w * lerpf(0.75, 1.25, _rng.randf()), float(ci) * 0.14, Vector3.UP)

	var anc_n: int = int(fs["boden_anker_anz"])
	var anc_min: float = float(fs["boden_anker_min_m"]) * _scale_f
	var anc_max: float = float(fs["boden_anker_max_m"]) * _scale_f
	var anc_w: float = float(fs["boden_anker_breite_m"])
	for ai: int in anc_n:
		var aa: float = float(ai) * TAU / float(anc_n) + (_rng.randf() - UNIT_HALF) * 0.48
		var dist_out: float = lerpf(anc_min, anc_max, _rng.randf())
		var h_att: float = lerpf(y0 + 0.04, y1 * 0.95, _rng.randf())
		var r_att: float = _wrap_radius(h_att, y0, y1, y2, r0, r1, r2)
		var p_start := Vector3(cos(aa) * r_att, h_att, sin(aa) * r_att)
		var p_end := Vector3(cos(aa + (_rng.randf() - UNIT_HALF) * 0.25) * dist_out, kr_y + 0.005, sin(aa + (_rng.randf() - UNIT_HALF) * 0.25) * dist_out)
		var pts_a := PackedVector3Array()
		for si: int in 5:
			var f: float = float(si) / 4.0
			var pa: Vector3 = p_start.lerp(p_end, f)
			pa.y -= sin(f * PI) * 0.045
			pts_a.append(pa)
		_add_ribbon_strip(st_c, pts_a, anc_w, float(ai) * 0.21, Vector3.UP)

	var mi_c := MeshInstance3D.new()
	mi_c.mesh = st_c.commit()
	mi_c.material_override = _mat_cords_wrap
	mi_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_wrap_root.add_child(mi_c)


func _wrap_radius(y: float, y0: float, y1: float, y2: float, r0: float, r1: float, r2: float) -> float:
	if y <= y1:
		var t: float = clampf((y - y0) / maxf(y1 - y0, _eps_div), UNIT_ZERO, UNIT_ONE)
		return lerpf(r0, r1, t)
	var t2: float = clampf((y - y1) / maxf(y2 - y1, _eps_div), UNIT_ZERO, UNIT_ONE)
	return lerpf(r1, r2, t2)


func _wrap_cyl_pt(ang: float, y: float, y0: float, y1: float, y2: float, r0: float, r1: float, r2: float, u: float, v: float, bulge: float, unr: float, lf: float) -> Vector3:
	var base_r: float = _wrap_radius(y, y0, y1, y2, r0, r1, r2)
	var wob: float = UNIT_ONE + unr * sin(ang * 3.0 + lf * 4.5) * 0.55 + 0.08 * cos(v * 9.0 + lf * 3.1)
	var billow: float = sin(u * PI) * sin(v * PI) * bulge
	var rr: float = base_r * wob + billow
	return Vector3(cos(ang) * rr, y, sin(ang) * rr)


func _build_splat(reg: Dictionary) -> void:
	var bk: Dictionary = reg["bodenklatsch"] as Dictionary
	_splat_root = Node3D.new()
	_splat_root.name = "Splat"
	add_child(_splat_root)

	var st_m := SurfaceTool.new()
	st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r_in: float = float(bk["r_innen_m"]) * _scale_f
	var r_out: float = float(bk["r_aussen_m"]) * _scale_f
	var h_bump: float = float(bk["h_buckel_m"])
	var rad_segs: int = int(bk["radial_segs"])
	var ring_segs: int = int(bk["ring_segs"])
	var unr: float = float(bk["unruhe"])
	var y_base: float = float(bk["y_off_m"])

	for ri: int in ring_segs:
		var v0: float = float(ri) / float(ring_segs)
		var v1: float = float(ri + 1) / float(ring_segs)
		for ai: int in rad_segs:
			var u0: float = float(ai) / float(rad_segs)
			var u1: float = float(ai + 1) / float(rad_segs)
			var a0: float = u0 * TAU
			var a1: float = u1 * TAU
			var p00: Vector3 = _splat_pt(a0, v0, r_in, r_out, h_bump, unr, y_base)
			var p01: Vector3 = _splat_pt(a0, v1, r_in, r_out, h_bump, unr, y_base)
			var p11: Vector3 = _splat_pt(a1, v1, r_in, r_out, h_bump, unr, y_base)
			var p10: Vector3 = _splat_pt(a1, v0, r_in, r_out, h_bump, unr, y_base)
			_add_quad(st_m, p00, p01, p11, p10, Vector2(u0, v0), Vector2(u1, v1), Vector3.UP, Color(v0, UNIT_ZERO, UNIT_ZERO, UNIT_ONE))

	var mi_m := MeshInstance3D.new()
	mi_m.mesh = st_m.commit()
	mi_m.material_override = _mat_splat
	mi_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_splat_root.add_child(mi_m)

	# Lange, unregelmaessig hingeklatschte Faeden auf dem Boden
	var st_c := SurfaceTool.new()
	st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fn: int = int(bk["faeden_anz"])
	var f_segs: int = int(bk["faeden_segs"])
	var f_min: float = float(bk["faeden_lang_min_m"]) * _scale_f
	var f_max: float = float(bk["faeden_lang_max_m"]) * _scale_f
	var f_w: float = float(bk["faeden_breite_m"])
	var ends: Array[Vector3] = []
	for fi: int in fn:
		var ang: float = float(fi) * TAU / float(fn) + (_rng.randf() - UNIT_HALF) * 0.45
		var flen: float = lerpf(f_min, f_max, _rng.randf())
		var bend: float = (_rng.randf() - UNIT_HALF) * 0.36
		var pts := PackedVector3Array()
		for si: int in f_segs + 1:
			var t: float = float(si) / float(f_segs)
			var a: float = ang + sin(t * PI) * bend
			var rr: float = lerpf(0.05, flen, t)
			var yy: float = y_base + 0.008 + (UNIT_ONE - t) * h_bump * 0.68 + sin(t * 9.0 + float(fi)) * 0.009
			pts.append(Vector3(cos(a) * rr, yy, sin(a) * rr))
		ends.append(pts[pts.size() - 1])
		_add_ribbon_strip(st_c, pts, f_w * lerpf(0.75, 1.35, _rng.randf()), float(fi) / float(fn), Vector3.UP)

	var qn: int = int(bk["faeden_quer_anz"])
	var qw: float = float(bk["faeden_quer_breite_m"])
	for qi: int in qn:
		var i0: int = _rng.randi() % ends.size()
		var i1: int = (i0 + 1 + (_rng.randi() % maxi(ends.size() - 2, 1))) % ends.size()
		var t0: float = lerpf(0.28, 0.88, _rng.randf())
		var t1: float = lerpf(0.28, 0.88, _rng.randf())
		var pa: Vector3 = ends[i0] * t0
		var pb: Vector3 = ends[i1] * t1
		pa.y = y_base + 0.012 + (UNIT_ONE - t0) * h_bump * 0.45
		pb.y = y_base + 0.012 + (UNIT_ONE - t1) * h_bump * 0.45
		var pts_q := PackedVector3Array([pa, pa.lerp(pb, 0.5) + Vector3(0.0, 0.018, 0.0), pb])
		_add_ribbon_strip(st_c, pts_q, qw, float(qi) * 0.17, Vector3.UP)

	var mi_c := MeshInstance3D.new()
	mi_c.mesh = st_c.commit()
	mi_c.material_override = _mat_cords_splat
	mi_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_splat_root.add_child(mi_c)


func _splat_pt(ang: float, v: float, r_in: float, r_out: float, h_bump: float, unr: float, y_base: float) -> Vector3:
	var wave: float = UNIT_ONE + unr * sin(ang * 3.0 + 0.7) + unr * 0.55 * cos(ang * 5.0 - 1.2) + unr * 0.25 * sin(ang * 7.0)
	var rr: float = lerpf(0.04, lerpf(r_in, r_out, 0.5 + 0.5 * sin(ang * 2.0 + 1.4)), v) * wave
	var yy: float = y_base + pow(maxf(UNIT_ZERO, UNIT_ONE - v * v), 1.4) * h_bump * (0.65 + 0.35 * sin(ang * 4.0 + 0.5))
	return Vector3(cos(ang) * rr, yy, sin(ang) * rr)


func _add_quad(st: SurfaceTool, p00: Vector3, p01: Vector3, p11: Vector3, p10: Vector3, uv0: Vector2, uv1: Vector2, nrm: Vector3, col: Color) -> void:
	var pts: Array[Vector3] = [p00, p01, p11, p10]
	var uvs: Array[Vector2] = [Vector2(uv0.x, uv0.y), Vector2(uv0.x, uv1.y), Vector2(uv1.x, uv1.y), Vector2(uv1.x, uv0.y)]
	for idx: int in [0, 1, 2, 0, 2, 3]:
		st.set_color(col)
		st.set_normal(nrm)
		st.set_uv(uvs[idx])
		st.add_vertex(pts[idx])


func _add_ribbon_strip(st: SurfaceTool, pts: PackedVector3Array, width_m: float, layer_v: float, up_hint: Vector3) -> void:
	if pts.size() < 2:
		return
	var hw: float = width_m * UNIT_HALF
	var col := Color(layer_v, UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
	var denom: float = maxf(float(pts.size() - 1), UNIT_ONE)
	for i: int in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var tangent: Vector3 = b - a
		if tangent.length_squared() < _eps_div:
			continue
		tangent = tangent.normalized()
		var side: Vector3 = tangent.cross(up_hint)
		if side.length_squared() < _eps_ortho:
			side = tangent.cross(Vector3.RIGHT)
		if side.length_squared() < _eps_ortho:
			side = Vector3.FORWARD
		side = side.normalized()
		var nrm: Vector3 = side.cross(tangent).normalized()
		var u0: float = float(i) / denom
		var u1: float = float(i + 1) / denom
		var w0: float = hw * (0.85 + 0.3 * sin(u0 * 7.0 + layer_v * 11.0))
		var w1: float = hw * (0.85 + 0.3 * sin(u1 * 7.0 + layer_v * 11.0))
		_add_quad(st, a - side * w0, a + side * w0, b + side * w1, b - side * w1, Vector2(u0, UNIT_ZERO), Vector2(u1, UNIT_ONE), nrm, col)
		# Kreuzband 90° fuer runde 3D-Lesbarkeit aus jedem Kamerawinkel
		var s2: Vector3 = nrm
		_add_quad(st, a - s2 * w0 * 0.72, a + s2 * w0 * 0.72, b + s2 * w1 * 0.72, b - s2 * w1 * 0.72, Vector2(u0, UNIT_ZERO), Vector2(u1, UNIT_ONE), side, col)


func _process(delta: float) -> void:
	if _manual_phase:
		return
	var reg: Dictionary = regel()
	if reg.is_empty():
		queue_free()
		return
	_t += delta
	if _t < _delay_s:
		return
	if not _has_launched:
		_launch_now()
	var local_t: float = _t - _delay_s
	if is_instance_valid(_spider):
		_spider_last_pos = _spider.global_position
	if is_instance_valid(_target):
		var cur_tp: Vector3 = _target.global_position
		var moved: float = Vector2(cur_tp.x - _prev_target_pos.x, cur_tp.z - _prev_target_pos.z).length()
		var z: Dictionary = reg["zeit"] as Dictionary
		if _has_landed and not _missed and delta > _eps_div and moved / delta >= float(z["pull_detect_m_s"]):
			_pull_grace_left = float(z["pull_grace_s"])
		elif _pull_grace_left > UNIT_ZERO:
			_pull_grace_left = maxf(UNIT_ZERO, _pull_grace_left - delta)
		_prev_target_pos = cur_tp
		_target_last_pos = cur_tp
	_update_basis()
	var done: bool = _update_state(local_t)
	if done:
		queue_free()


## Fuer Bild-/Filmproben: setzt den lokalen Ablaufzeitpunkt (ab Abwurf) deterministisch fest
func set_preview_time(local_t: float, p_pulling: bool = false) -> void:
	_manual_phase = true
	if not _has_launched:
		_launch_now()
	if local_t < _flug_s:
		_had_hold = false
		_release_t = -1.0
	_t = _delay_s + maxf(UNIT_ZERO, local_t)
	_pull_grace_left = 0.25 if p_pulling else UNIT_ZERO
	_update_basis()
	_update_state(maxf(UNIT_ZERO, local_t))


func _is_combat_over() -> bool:
	if _kampfort == null or not is_instance_valid(_kampfort):
		return false
	if "mars" in _kampfort:
		var m_v: Variant = _kampfort.get("mars")
		if m_v is Object:
			var out_v: Variant = m_v.get("outcome")
			if out_v != null and String(out_v) != "ONGOING":
				return true
	return false


func _is_target_held() -> bool:
	if _missed or not is_instance_valid(_target) or _is_combat_over():
		return false
	if "down" in _target and bool(_target.get("down")):
		return false
	var ft_v: Variant = _target.get("fighter") if "fighter" in _target else null
	if ft_v is Object:
		var hp_v: Variant = ft_v.get("hp")
		if hp_v is int and int(hp_v) <= 0:
			return false
		var held_v: Variant = ft_v.get("held")
		if held_v is bool and bool(held_v):
			return true
	return _kerbe_bound


func _arc_pos(u: float, reg: Dictionary) -> Vector3:
	var wr: Dictionary = reg["wurf"] as Dictionary
	var dist: float = _from_pos.distance_to(_aim_pos)
	var arc_h: float = minf(float(wr["bogen_max_m"]), float(wr["bogen_hoehe_m"]) + dist * float(wr["bogen_dist_mul"]))
	var p: Vector3 = _from_pos.lerp(_aim_pos, u)
	p.y += sin(u * PI) * arc_h
	return p


func _update_state(local_t: float) -> bool:
	var reg: Dictionary = regel()
	if reg.is_empty():
		return true
	var z: Dictionary = reg["zeit"] as Dictionary
	var wr: Dictionary = reg["wurf"] as Dictionary
	var zf: Dictionary = reg["zugfaden"] as Dictionary
	var fs: Dictionary = reg["fessel"] as Dictionary
	var bk: Dictionary = reg["bodenklatsch"] as Dictionary

	var sp_origin: Vector3 = _spinneret_pos()
	var tg_base: Vector3 = _target.global_position if is_instance_valid(_target) else _target_last_pos
	var target_dead: bool = false
	if is_instance_valid(_target) and "down" in _target and bool(_target.get("down")):
		target_dead = true

	if local_t < _flug_s:
		# Phase 1: Enger Abwurf direkt aus dem Hinterleib (Abdomen_3), Entfaltung erst im Flug!
		var u: float = clampf(local_t / _flug_s, UNIT_ZERO, UNIT_ONE)
		var pos_now: Vector3 = _arc_pos(u, reg)
		var pos_next: Vector3 = _arc_pos(minf(u + 0.04, UNIT_ONE), reg)
		var fwd: Vector3 = pos_next - pos_now
		fwd = fwd.normalized() if fwd.length() > _eps_len else _dir_horiz
		_proj_root.visible = true
		_wrap_root.visible = false
		_splat_root.visible = false
		_proj_root.global_position = pos_now
		_proj_root.look_at(pos_now + fwd, Vector3.UP)
		_proj_root.rotate_object_local(Vector3.BACK, u * float(wr["proj_dreh_rad"]))
		var open_f: float = _smoothstep(float(wr["proj_oeffnen_start_u"]), float(wr["proj_oeffnen_ende_u"]), u, _eps_div)
		var s_xy: float = lerpf(float(wr["proj_start_xy_m"]), float(wr["proj_ende_xy_m"]), open_f) * _scale_f
		var s_z: float = lerpf(float(wr["proj_start_z_m"]), float(wr["proj_ende_z_m"]), open_f) * _scale_f
		_proj_root.scale = Vector3(s_xy, s_xy, s_z)
		var f_in: float = _smoothstep(UNIT_ZERO, 0.06, u, _eps_div)
		_mat_proj.set_shader_parameter("fade", f_in)
		_mat_cords_proj.set_shader_parameter("fade", f_in)
		_mat_cords_wrap.set_shader_parameter("fade", f_in)
		_mat_tether.set_shader_parameter("fade", UNIT_ONE)
		_mat_tether.set_shader_parameter("vib_amp", float(zf["flug_vib_m"]))
		_rebuild_tether(sp_origin, pos_now, float(zf["flug_durchhang_m"]), UNIT_ZERO, false)
		_update_dust_flight(u, pos_now, reg)
		return false

	# Phase 2: Landung (Treffer/Fesselung oder Fehlschuss/Bodenklatsch)
	_has_landed = true
	_t_post = local_t - _flug_s
	_proj_root.visible = false

	if _missed:
		var hold_m: float = float(z["hold_miss_s"])
		var fade_m: float = float(z["fade_miss_s"])
		var total_m: float = hold_m + fade_m
		if _t_post >= total_m:
			return true
		var fade_out: float = UNIT_ONE - _smoothstep(hold_m, total_m, _t_post, _eps_div)
		var spread_t: float = clampf(_t_post / maxf(float(z["splat_spread_s"]), _eps_div), UNIT_ZERO, UNIT_ONE)
		var sc_xz: float = lerpf(float(bk["skala_start"]), float(bk["skala_peak"]), _smoothstep(UNIT_ZERO, 0.55, spread_t, _eps_div))
		sc_xz = lerpf(sc_xz, float(bk["skala_ende"]), _smoothstep(0.55, UNIT_ONE, spread_t, _eps_div))
		_splat_root.visible = true
		_wrap_root.visible = false
		_splat_root.global_position = Vector3(_aim_pos.x, _floor_y, _aim_pos.z)
		_splat_root.scale = Vector3(sc_xz, lerpf(1.35, UNIT_ONE, spread_t), sc_xz)
		_mat_splat.set_shader_parameter("fade", fade_out)
		_mat_cords_splat.set_shader_parameter("fade", fade_out)

		# Zugfaden schlaegt zu Boden und reisst sanft ab
		var t_tether: float = float(z["tether_hold_s"]) * 0.72
		var t_snap: float = float(z["tether_snap_s"])
		if _t_post < t_tether + t_snap:
			_mi_tether.visible = true
			var snap_f: float = _smoothstep(t_tether, t_tether + t_snap, _t_post, _eps_div)
			_mat_tether.set_shader_parameter("fade", (UNIT_ONE - snap_f) * fade_out)
			_mat_tether.set_shader_parameter("vib_amp", lerpf(float(zf["zug_vib_m"]), UNIT_ZERO, clampf(_t_post / 0.35, UNIT_ZERO, UNIT_ONE)))
			var end_pt := Vector3(_aim_pos.x, _floor_y + float(bk["y_off_m"]) + 0.03, _aim_pos.z)
			_rebuild_tether(sp_origin, end_pt, lerpf(float(zf["miss_durchhang_m"]), float(zf["snap_abfall_m"]), snap_f), snap_f * 0.35, true)
		else:
			_mi_tether.visible = false
		_update_dust_impact(_t_post, Vector3(_aim_pos.x, _floor_y, _aim_pos.z), true, reg)
		return false

	# Treffer & Fesselung (bleibt voll sichtbar, solange fighter.held bzw. Kerbe-Netzbindung aktiv ist!)
	var pulling: bool = _pull_grace_left > UNIT_ZERO
	if pulling:
		_t_pull_active = _t_post
	var held_max: float = float(z["held_max_s"])
	var held_raw: bool = _is_target_held() and not target_dead
	var held_on: bool = held_raw and (held_max <= UNIT_ZERO or _t_post < held_max)
	if held_on:
		_had_hold = true
		_release_t = -1.0
	var hold_h: float = maxf(float(z["hold_hit_s"]), _t_pull_active + 0.9)
	var fade_h: float = float(z["fade_hit_s"])
	var fade_out_h: float = UNIT_ONE
	if not held_on:
		if _had_hold:
			if _release_t < UNIT_ZERO:
				_release_t = _t_post
			if _t_post >= _release_t + fade_h:
				return true
			fade_out_h = UNIT_ONE - _smoothstep(_release_t, _release_t + fade_h, _t_post, _eps_div)
		else:
			if _t_post >= hold_h + fade_h:
				return true
			fade_out_h = UNIT_ONE - _smoothstep(hold_h, hold_h + fade_h, _t_post, _eps_div)
	var tight_t: float = clampf(_t_post / maxf(float(z["tighten_s"]), _eps_div), UNIT_ZERO, UNIT_ONE)
	var sc_r: float = lerpf(float(fs["skala_start"]), float(fs["skala_ende"]), _smoothstep(UNIT_ZERO, UNIT_ONE, tight_t, _eps_div))
	var breath: float = UNIT_ONE + sin(_t_post * float(fs["atmung_freq"])) * float(fs["atmung_amp"])
	_wrap_root.visible = true
	_splat_root.visible = false
	_wrap_root.global_position = Vector3(tg_base.x, _floor_height(tg_base), tg_base.z)
	_wrap_root.scale = Vector3(sc_r * breath, UNIT_ONE, sc_r * breath)
	_mat_wrap.set_shader_parameter("fade", fade_out_h)
	_mat_cords_wrap.set_shader_parameter("fade", fade_out_h)

	var t_hold_eff: float = maxf(float(z["tether_hold_s"]), _t_pull_active + 0.45)
	var t_snap_h: float = float(z["tether_snap_s"])
	if _t_post < t_hold_eff + t_snap_h and is_instance_valid(_spider):
		_mi_tether.visible = true
		var snap_f_h: float = UNIT_ZERO if pulling else _smoothstep(t_hold_eff, t_hold_eff + t_snap_h, _t_post, _eps_div)
		var sag_h: float = float(zf["zug_durchhang_m"]) if pulling else lerpf(float(zf["zug_durchhang_m"]), float(zf["ruhe_durchhang_m"]), clampf((_t_post - 0.5) / 0.8, UNIT_ZERO, UNIT_ONE))
		sag_h = lerpf(sag_h, float(zf["snap_abfall_m"]), snap_f_h)
		var vib_h: float = float(zf["zug_vib_m"]) if pulling else lerpf(float(zf["zug_vib_m"]), float(zf["ruhe_vib_m"]), clampf(_t_post / 0.7, UNIT_ZERO, UNIT_ONE))
		_mat_tether.set_shader_parameter("vib_amp", vib_h)
		_mat_tether.set_shader_parameter("fade", (UNIT_ONE - snap_f_h) * fade_out_h)
		var th: float = _target_h()
		var anchor_tg: Vector3 = _wrap_root.global_position + Vector3.UP * (th * float(fs["h_mitte_anteil"])) + (-_dir_horiz) * (float(fs["radius_mitte_m"]) * 0.88)
		_rebuild_tether(sp_origin, anchor_tg, sag_h, snap_f_h, false)
	else:
		_mi_tether.visible = false
	_update_dust_impact(_t_post, _wrap_root.global_position + Vector3.UP * (_target_h() * float(fs["h_mitte_anteil"])), false, reg)
	return false


func _rebuild_tether(sp_world: Vector3, tg_world: Vector3, sag_m: float, snap_f: float, floor_clamp: bool) -> void:
	if _im_tether == null:
		return
	var cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	var cam_pos: Vector3 = cam.global_position if cam != null else (tg_world + Vector3(0.0, 2.5, 5.0))
	_im_tether.clear_surfaces()
	_im_tether.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var fy_sp: float = _floor_height(sp_world) + 0.025
	var fy_tg: float = _floor_height(tg_world) + 0.025
	for si: int in _tether_count:
		var spread: float = 0.0 if si == 0 else (-1.0 if si == 1 else 1.0)
		var w_half: float = (_tether_w_main if si == 0 else _tether_w_side) * UNIT_HALF * _scale_f
		var p_a: Vector3 = sp_world + _side_horiz * (spread * _tether_fan_sp_lat) + Vector3.UP * (spread * _tether_fan_sp_up)
		var p_b: Vector3 = tg_world + _side_horiz * (spread * _tether_fan_lat) + Vector3.UP * (absf(spread) * _tether_fan_up * 0.55 - absf(spread) * 0.03)
		var prev_p: Vector3 = p_a
		for k: int in range(1, _tether_segs + 1):
			var u: float = float(k) / float(_tether_segs)
			var u_prev: float = float(k - 1) / float(_tether_segs)
			var cur_p: Vector3 = p_a.lerp(p_b, u)
			var arch: float = sin(u * PI)
			cur_p.y -= sag_m * arch * (1.0 + absf(spread) * 0.28)
			if snap_f > 0.01:
				# Beim Abreissen haengt die Mitte deutlich abwaerts
				cur_p.y -= snap_f * 0.16 * arch
			if floor_clamp:
				cur_p.y = maxf(cur_p.y, lerpf(fy_sp, fy_tg, u))
			else:
				cur_p.y = maxf(cur_p.y, lerpf(fy_sp, fy_tg, u) - 0.01)
			_emit_cam_ribbon(prev_p, cur_p, w_half, cam_pos, u_prev, u, float(si) * 0.31)
			prev_p = cur_p
	_im_tether.surface_end()


func _emit_cam_ribbon(a_world: Vector3, b_world: Vector3, half_w: float, cam_pos: Vector3, u0: float, u1: float, layer_v: float) -> void:
	var a: Vector3 = to_local(a_world)
	var b: Vector3 = to_local(b_world)
	var d: Vector3 = b - a
	if d.length_squared() < _eps_div * 0.1:
		return
	var mid_w: Vector3 = (a_world + b_world) * UNIT_HALF
	var view_local: Vector3 = to_local(cam_pos) - to_local(mid_w)
	var side: Vector3 = d.cross(view_local)
	if side.length_squared() < _eps_div:
		side = Vector3.UP
	side = side.normalized() * half_w
	var nrm: Vector3 = view_local.normalized() if view_local.length_squared() > _eps_div else Vector3.UP
	var col := Color(layer_v, UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
	_im_tether.surface_set_color(col)
	_im_tether.surface_set_normal(nrm)
	_im_tether.surface_set_uv(Vector2(u0, UNIT_ZERO))
	_im_tether.surface_add_vertex(a - side)
	_im_tether.surface_set_color(col)
	_im_tether.surface_set_normal(nrm)
	_im_tether.surface_set_uv(Vector2(u0, UNIT_ONE))
	_im_tether.surface_add_vertex(a + side)
	_im_tether.surface_set_color(col)
	_im_tether.surface_set_normal(nrm)
	_im_tether.surface_set_uv(Vector2(u1, UNIT_ONE))
	_im_tether.surface_add_vertex(b + side)
	_im_tether.surface_set_color(col)
	_im_tether.surface_set_normal(nrm)
	_im_tether.surface_set_uv(Vector2(u0, UNIT_ZERO))
	_im_tether.surface_add_vertex(a - side)
	_im_tether.surface_set_color(col)
	_im_tether.surface_set_normal(nrm)
	_im_tether.surface_set_uv(Vector2(u1, UNIT_ONE))
	_im_tether.surface_add_vertex(b + side)
	_im_tether.surface_set_color(col)
	_im_tether.surface_set_normal(nrm)
	_im_tether.surface_set_uv(Vector2(u1, UNIT_ZERO))
	_im_tether.surface_add_vertex(b - side)


func _update_dust_flight(u: float, pos_now: Vector3, reg: Dictionary) -> void:
	var mm: MultiMesh = _mm_dust.multimesh
	var count: int = _dust_seeds.size()
	for i: int in count:
		var sd: Dictionary = _dust_seeds[i]
		if not bool(sd["flug"]) or u < _flug_dust_start_u:
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * MIN_FLOOR_SCALE), pos_now))
			mm.set_instance_color(i, Color(0.5, float(sd["seed"]), UNIT_ZERO, UNIT_ZERO))
			continue
		var du: float = clampf((u - _flug_dust_start_u) / maxf(UNIT_ONE - _flug_dust_start_u, _eps_div), UNIT_ZERO, UNIT_ONE)
		var su: float = clampf(u - float(sd["u"]) * 0.25, UNIT_ZERO, UNIT_ONE)
		var bp: Vector3 = _arc_pos(su, reg) + _side_horiz * float(sd["streu_x"]) + Vector3.UP * float(sd["streu_y"])
		var a: float = sin(du * PI) * 0.42
		var sz: float = float(sd["size"]) * lerpf(0.55, 1.05, du)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), to_local(bp)))
		mm.set_instance_color(i, Color(float(sd["tone"]), float(sd["seed"]), UNIT_ZERO, a))


func _update_dust_impact(post_t: float, center_w: Vector3, is_miss: bool, reg: Dictionary) -> void:
	var z: Dictionary = reg["zeit"] as Dictionary
	var dur: float = maxf(float(z["dust_miss_s"]) if is_miss else float(z["dust_hit_s"]), _eps_div)
	var mm: MultiMesh = _mm_dust.multimesh
	var count: int = _dust_seeds.size()
	for i: int in count:
		var sd: Dictionary = _dust_seeds[i]
		var lt: float = clampf((post_t - float(sd["delay"])) / dur, UNIT_ZERO, UNIT_ONE)
		if lt <= UNIT_ZERO or lt >= UNIT_ONE:
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * MIN_FLOOR_SCALE), to_local(center_w)))
			mm.set_instance_color(i, Color(0.5, float(sd["seed"]), UNIT_ZERO, UNIT_ZERO))
			continue
		var ang: float = float(sd["ang"])
		var rad: float = float(sd["rad_miss"] if is_miss else sd["rad_hit"]) * pow(lt, 0.55)
		var h_max: float = float(sd["h_miss"] if is_miss else sd["h_hit"])
		var yy: float = sin(lt * PI) * h_max
		var wp: Vector3 = center_w + Vector3(cos(ang) * rad, yy, sin(ang) * rad)
		if is_miss:
			wp.y = maxf(wp.y, _floor_y + 0.04)
		var sz: float = float(sd["size"]) * lerpf(0.75, 1.55, lt)
		var a: float = sin(pow(lt, 0.5) * PI) * (UNIT_ONE - lt * 0.45)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(sz, sz, sz)), to_local(wp)))
		mm.set_instance_color(i, Color(float(sd["tone"]), float(sd["seed"]), UNIT_ZERO, a))
