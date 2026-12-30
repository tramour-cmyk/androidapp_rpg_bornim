class_name WirkungsVfx
extends Node3D
## Einheitliche sichtbare Kampfwirkungen (100 % matt außer Gold/Feuer/Magie, 0 OmniLight3D).
## Alle Maße, Farben, Dauer, Schichten, Knochen, Kurven, Distanz-Faktoren und Klang-Zuordnungen
## stammen zentral aus res://regeln/wirkungen_vfx.json (keine magischen Zahlen im Code).

const REGEL_PFAD := "res://regeln/wirkungen_vfx.json"

const UNIT_ZERO := 0.0
const UNIT_ONE := 1.0
const UNIT_HALF := 0.5
const UNIT_TWO := 2.0
const HERMITE_A := 3.0
const HERMITE_B := 2.0
const EPS_SQ := 0.00001
const EPS_VEC := 0.0001
const EPS_DOT := 0.9999
const MIN_DT := 0.004
const MIN_DIV := 0.001

static var _reg: Dictionary = {}
static var _shaders: Dictionary = {}
static var _overlay_stacks: Dictionary = {}  # mi_id -> {"mi": MeshInstance3D, "orig": Material, "entries": Array[Dictionary]}
static var _overlay_seq: int = 0

var kind: String = ""
var variante: String = ""
var body_h: float = 0.0
var body_r: float = 0.0
var body_len: float = 0.0
var center_z: float = 0.0
var quad_body: bool = false
var cam_dist: float = 0.0
var blood_level: int = 2

var fade: float = 0.0
var dim: float = 1.0
var _target_fade: float = 1.0
var _stopping: bool = false
var _fade_in_s: float = 0.0
var _fade_out_s: float = 0.0
var _fade_done_eps: float = 0.0
var _fade_dur_min_s: float = 0.0
var _ov_swap_out_s: float = 0.0
var _ov_swap_in_s: float = 0.0
var _t: float = 0.0
var _rng := RandomNumberGenerator.new()
var _seed_f: float = 0.0
var _cfg: Dictionary = {}
var _vcfg: Dictionary = {}
var _allg: Dictionary = {}

var _mats: Array[ShaderMaterial] = []
var _overlay_mats: Array[ShaderMaterial] = []
var _overlay_mi_ids: Array[int] = []
var _cam_ref: Camera3D = null
var _fig_ref: Node3D = null
var _sk_ref: Skeleton3D = null
var _b_head: int = -1
var _b_neck: int = -1
var _b_head_top: int = -1
var _b_jaw: int = -1

var _mm_a: MultiMeshInstance3D = null
var _seeds_a: Array[Dictionary] = []
var _mm_b: MultiMeshInstance3D = null
var _seeds_b: Array[Dictionary] = []
var _stain_mat: ShaderMaterial = null
var _bleed_spread: float = 0.0

# STUN Nachzieh-Ketten (Weltkoordinaten, vorgehaltener ArrayMesh-Buffer)
var _trail_mi: MeshInstance3D = null
var _trail_buf: Dictionary = {}
var _strands: Array[Dictionary] = []
var _dust_slots: Array[Dictionary] = []
var _head_prev_w: Vector3 = Vector3.ZERO
var _head_vel_w: Vector3 = Vector3.ZERO
var _trail_inited: bool = false

# BLIND Ruß-Binde + optional Rußflocken (Variante B, vorgehaltene ArrayMesh-Buffer)
var _blind_buf: Dictionary = {}
var _blind_buf2: Dictionary = {}
var _blind_head_hist: Array[Vector3] = []
var _blind_l_hist: Array[Vector3] = []
var _blind_r_hist: Array[Vector3] = []
var _blind_l_up: Array[Vector3] = []
var _blind_r_up: Array[Vector3] = []
var _blind_flakes: Array[Dictionary] = []
var _rest_head_basis: Basis = Basis.IDENTITY
var _rest_fig_basis: Basis = Basis.IDENTITY
var _have_rest: bool = false

var _modifier_ref: ZustandModifier = null
var _modifier_key: String = ""
var _auto_free_done: bool = false


# ==============================================================================
# SkeletonModifier3D für Haltung / Taumeln / Abwehrgeste (STUN, BLIND, WEAK, DRUNK)
# ==============================================================================
class ZustandModifier extends SkeletonModifier3D:
	var is_quad: bool = false
	var fig_node: Node3D = null
	var _t: float = 0.0
	var _bones: Dictionary = {}
	var _active: Dictionary = {}
	var _owners: Dictionary = {}
	var _weights: Dictionary = {}
	var _mode_t: Dictionary = {}
	var _cfg: Dictionary = {}
	var _blind_var: String = "A"
	var _fade_in_s: float = 0.0
	var _fade_out_s: float = 0.0
	var _sup_out_s: float = 0.0
	var _sup_in_s: float = 0.0
	var _suppress_w: float = 1.0
	var _min_weight: float = 0.0
	var _min_ang_deg: float = 0.0
	var _ruhe_anims: Array[String] = []
	var _ruhe_prefixe: Array[String] = []

	func setup_bones(sk: Skeleton3D, p_fig: Node3D, p_quad: bool) -> void:
		fig_node = p_fig
		is_quad = p_quad
		_cfg = WirkungsVfx.taumel_regel()
		_fade_in_s = maxf(float(_cfg["fade_in_s"]), MIN_DIV)
		_fade_out_s = maxf(float(_cfg["fade_out_s"]), MIN_DIV)
		_sup_out_s = maxf(float(_cfg["unterdrueck_aus_s"]), MIN_DIV)
		_sup_in_s = maxf(float(_cfg["unterdrueck_ein_s"]), MIN_DIV)
		_min_weight = float(_cfg["min_weight"])
		_min_ang_deg = float(_cfg["min_ang_deg"])
		_ruhe_anims.clear()
		for ra: Variant in _cfg.get("ruhe_anims", []) as Array:
			_ruhe_anims.append(String(ra))
		_ruhe_prefixe.clear()
		for rp: Variant in _cfg.get("ruhe_prefixe", []) as Array:
			_ruhe_prefixe.append(String(rp))
		var b_reg: Dictionary = WirkungsVfx.zustand_regel("BLIND")
		_blind_var = String(b_reg.get("variante", "A"))
		_bones.clear()
		var names: Array = (_cfg.get("bones_quad", []) if is_quad else _cfg.get("bones_biped", [])) as Array
		for nm: Variant in names:
			var bi: int = sk.find_bone(String(nm))
			if bi >= 0:
				_bones[String(nm)] = bi
		_suppress_w = UNIT_ZERO if _is_suppressed() else UNIT_ONE
		active = false

	func set_state_active(key: String, on: bool, p_blind_var: String = "", owner_id: int = 0) -> void:
		if key == "":
			return
		if key == "blind" and p_blind_var != "":
			_blind_var = p_blind_var
		var owner_set: Dictionary = _owners.get(key, {}) as Dictionary
		if on:
			owner_set[owner_id] = true
			_owners[key] = owner_set
			if not bool(_active.get(key, false)):
				_mode_t[key] = UNIT_ZERO
			_active[key] = true
			active = true
		else:
			owner_set.erase(owner_id)
			_owners[key] = owner_set
			_active[key] = not owner_set.is_empty()

	func clear_all() -> void:
		_owners.clear()
		for k: Variant in _active.keys():
			_active[String(k)] = false

	func _is_own_action() -> bool:
		if fig_node == null or not is_instance_valid(fig_node):
			return false
		if fig_node.has_method("lunging") and bool(fig_node.call("lunging")):
			return true
		if "_stab_zwei" in fig_node and bool(fig_node.get("_stab_zwei")):
			return true
		if "ausholer" in fig_node:
			var ao: Variant = fig_node.get("ausholer")
			if ao != null and is_instance_valid(ao) and "an" in ao and bool(ao.get("an")):
				return true
		if "trinkhaende" in fig_node:
			var th: Variant = fig_node.get("trinkhaende")
			if th != null and is_instance_valid(th) and "pose" in th and String(th.get("pose")) != "":
				return true
		if "schuss" in fig_node:
			var sch: Variant = fig_node.get("schuss")
			if sch != null and is_instance_valid(sch):
				if sch.has_method("an") and bool(sch.call("an")):
					return true
				if "t" in sch and float(sch.get("t")) >= UNIT_ZERO:
					return true
		if "anim" in fig_node:
			var ap_v: Variant = fig_node.get("anim")
			if ap_v is AnimationPlayer:
				var ap: AnimationPlayer = ap_v as AnimationPlayer
				var cur: String = String(ap.current_animation)
				if cur == "":
					cur = String(ap.assigned_animation)
				if cur != "":
					if cur in _ruhe_anims:
						return false
					for pref: String in _ruhe_prefixe:
						if cur.begins_with(pref):
							return false
					if fig_node.has_method("_steht_ruhig") and bool(fig_node.call("_steht_ruhig", cur)):
						return false
					return true
		return false

	func _is_suppressed() -> bool:
		if fig_node == null or not is_instance_valid(fig_node):
			return false
		if fig_node.has_method("bedroht") and bool(fig_node.call("bedroht")):
			return true
		if "down" in fig_node and bool(fig_node.get("down")):
			return true
		return _is_own_action()

	func has_visible_effect() -> bool:
		for k: Variant in _weights.keys():
			if float(_weights[String(k)]) > _min_weight:
				return true
		for k: Variant in _active.keys():
			if bool(_active[String(k)]):
				return true
		return false

	func step_dt(dt: float) -> void:
		var sup_target: float = UNIT_ZERO if _is_suppressed() else UNIT_ONE
		if not has_visible_effect():
			_suppress_w = sup_target
			active = false
			return
		var sup_dur: float = _sup_out_s if sup_target < _suppress_w else _sup_in_s
		_suppress_w = move_toward(_suppress_w, sup_target, dt / sup_dur)
		_t += dt
		var still_any: bool = false
		var keys: Array = []
		for k: Variant in _active.keys():
			keys.append(String(k))
		for k: String in keys:
			var on: bool = bool(_active.get(k, false))
			var cur: float = float(_weights.get(k, UNIT_ZERO))
			var target: float = UNIT_ONE if on else UNIT_ZERO
			var dur: float = _fade_in_s if target > cur else _fade_out_s
			cur = move_toward(cur, target, dt / dur)
			_weights[k] = cur
			if on:
				_mode_t[k] = float(_mode_t.get(k, UNIT_ZERO)) + dt
			if cur > _min_weight or on:
				still_any = true
		active = still_any

	func _process(delta: float) -> void:
		step_dt(delta)

	func cache_schluessel() -> Array:
		if not active:
			return []
		var out: Array = [active, _blind_var, _suppress_w]
		for k: String in ["stun", "weak", "drunk", "blind"]:
			var w: float = float(_weights.get(k, UNIT_ZERO))
			if w > _min_weight or bool(_active.get(k, false)):
				out.append(k)
				out.append(w)
				out.append(float(_mode_t.get(k, UNIT_ZERO)))
				if k == "blind":
					out.append(_has_shield_l(get_skeleton()))
		out.append(_t)
		return out

	func _has_shield_l(sk: Skeleton3D) -> bool:
		if fig_node != null and is_instance_valid(fig_node) and fig_node.has_method("_schild"):
			var ft: Variant = fig_node.get("fighter") if "fighter" in fig_node else null
			if ft is Object and ft.get("monster") == null:
				return String(fig_node.call("_schild")) != ""
		if sk == null:
			return false
		var terms: Array = _cfg.get("schild_worte", ["shield", "schild"]) as Array
		for ch: Node in sk.get_children():
			if ch is BoneAttachment3D and (ch as BoneAttachment3D).visible:
				var ba: BoneAttachment3D = ch as BoneAttachment3D
				var bn: String = ba.bone_name.to_lower()
				var is_left: bool = bn.ends_with("_l") or bn.contains("fol") or bn.contains("wrl") or bn.contains("left")
				if not is_left:
					continue
				var was: String = String(ba.get_meta("was", "")).to_lower()
				for t_v: Variant in terms:
					if was.contains(String(t_v).to_lower()):
						return true
		return false

	func _smooth_w(x: float) -> float:
		return x * x * (HERMITE_A - HERMITE_B * x)

	func _axis_vec(ax_name: String, ax_fwd: Vector3, ax_left: Vector3, ax_up: Vector3) -> Vector3:
		match ax_name:
			"fwd":
				return ax_fwd
			"left":
				return ax_left
			_:
				return ax_up

	func _rot_bone_sk(sk: Skeleton3D, nm: String, ax_sk: Vector3, ang_deg: float) -> void:
		if not _bones.has(nm) or absf(ang_deg) < _min_ang_deg:
			return
		var bi: int = int(_bones[nm])
		var q_sk := Quaternion(ax_sk.normalized(), deg_to_rad(ang_deg))
		var pbi: int = sk.get_bone_parent(bi)
		var p_basis: Basis = sk.get_bone_global_pose(pbi).basis if pbi >= 0 else Basis.IDENTITY
		var g_basis: Basis = sk.get_bone_global_pose(bi).basis
		var new_local: Basis = p_basis.inverse() * Basis(q_sk) * g_basis
		sk.set_bone_pose_rotation(bi, new_local.get_rotation_quaternion().normalized())

	func _aim_bone_child_sk(sk: Skeleton3D, bone_nm: String, child_nm: String, want_dir_sk: Vector3, w: float) -> void:
		if not _bones.has(bone_nm) or not _bones.has(child_nm) or w <= _min_weight:
			return
		var bi: int = int(_bones[bone_nm])
		var ci: int = int(_bones[child_nm])
		var p_pos: Vector3 = sk.get_bone_global_pose(bi).origin
		var c_pos: Vector3 = sk.get_bone_global_pose(ci).origin
		var cur_dir: Vector3 = c_pos - p_pos
		if cur_dir.length_squared() < EPS_SQ or want_dir_sk.length_squared() < EPS_SQ:
			return
		cur_dir = cur_dir.normalized()
		var t_dir: Vector3 = want_dir_sk.normalized()
		var dot_v: float = clampf(cur_dir.dot(t_dir), -EPS_DOT, EPS_DOT)
		var ang: float = acos(dot_v) * w
		var ax: Vector3 = cur_dir.cross(t_dir)
		if ax.length_squared() < EPS_SQ:
			return
		ax = ax.normalized()
		var pbi: int = sk.get_bone_parent(bi)
		var p_basis: Basis = sk.get_bone_global_pose(pbi).basis if pbi >= 0 else Basis.IDENTITY
		var g_basis: Basis = sk.get_bone_global_pose(bi).basis
		var new_local: Basis = p_basis.inverse() * Basis(Quaternion(ax, ang)) * g_basis
		sk.set_bone_pose_rotation(bi, new_local.get_rotation_quaternion().normalized())

	func _smooth_key(mt: float, keys: Array) -> float:
		if keys.is_empty():
			return UNIT_ZERO
		var k0: Array = keys[0] as Array
		if mt <= float(k0[0]):
			return float(k0[1])
		for i: int in range(keys.size() - 1):
			var ka: Array = keys[i] as Array
			var kb: Array = keys[i + 1] as Array
			var t0: float = float(ka[0])
			var t1: float = float(kb[0])
			if mt <= t1:
				var u: float = clampf((mt - t0) / maxf(t1 - t0, MIN_DIV), UNIT_ZERO, UNIT_ONE)
				return lerpf(float(ka[1]), float(kb[1]), _smooth_w(u))
		var kl: Array = keys[keys.size() - 1] as Array
		return float(kl[1])

	func _process_modification() -> void:
		var sk: Skeleton3D = get_skeleton()
		if sk == null or fig_node == null or not is_instance_valid(fig_node):
			return
		var sup: float = _suppress_w
		if sup <= _min_weight:
			return
		var fig_to_sk: Basis = sk.global_transform.basis.inverse() * fig_node.global_transform.basis
		var ax_fwd: Vector3 = (fig_to_sk * Vector3(UNIT_ZERO, UNIT_ZERO, UNIT_ONE)).normalized()
		var ax_left: Vector3 = (fig_to_sk * Vector3(UNIT_ONE, UNIT_ZERO, UNIT_ZERO)).normalized()
		var ax_up: Vector3 = (fig_to_sk * Vector3(UNIT_ZERO, UNIT_ONE, UNIT_ZERO)).normalized()
		var w_stun: float = float(_weights.get("stun", UNIT_ZERO)) * sup
		if w_stun > _min_weight:
			_apply_stun(sk, _smooth_w(w_stun), ax_fwd, ax_left, ax_up)
		var w_weak: float = float(_weights.get("weak", UNIT_ZERO)) * sup
		if w_weak > _min_weight:
			_apply_weak(sk, _smooth_w(w_weak), ax_fwd, ax_left, ax_up)
		var w_drunk: float = float(_weights.get("drunk", UNIT_ZERO)) * sup
		if w_drunk > _min_weight:
			_apply_drunk(sk, _smooth_w(w_drunk), ax_fwd, ax_left, ax_up)
		var w_blind: float = float(_weights.get("blind", UNIT_ZERO)) * sup
		if w_blind > _min_weight:
			_apply_blind(sk, _smooth_w(w_blind), ax_fwd, ax_left, ax_up)

	func _apply_stun(sk: Skeleton3D, w: float, ax_fwd: Vector3, ax_left: Vector3, ax_up: Vector3) -> void:
		var c: Dictionary = _cfg.get("stun", {}) as Dictionary
		var s_sway: float = sin(_t * float(c.get("freq_sway", UNIT_ONE)))
		var s_nod: float = sin(_t * float(c.get("freq_nod", UNIT_ONE)))
		var s_roll: float = cos(_t * float(c.get("freq_roll", UNIT_ONE)))
		var list: Array = (c.get("quad", []) if is_quad else c.get("biped", [])) as Array
		for e_v: Variant in list:
			var e: Dictionary = e_v as Dictionary
			var fn_nm: String = String(e.get("fn", "sway"))
			var wave: float = s_sway if fn_nm == "sway" else (s_nod if fn_nm == "nod" else s_roll)
			var deg: float = (float(e.get("base", UNIT_ZERO)) + float(e.get("deg", UNIT_ZERO)) * wave) * w
			_rot_bone_sk(sk, String(e.get("bone", "")), _axis_vec(String(e.get("axis", "up")), ax_fwd, ax_left, ax_up), deg)

	func _apply_weak(sk: Skeleton3D, w: float, ax_fwd: Vector3, ax_left: Vector3, ax_up: Vector3) -> void:
		var c: Dictionary = _cfg.get("weak", {}) as Dictionary
		var wave: float = sin(_t * float(c.get("freq", UNIT_ONE)))
		var list: Array = (c.get("quad", []) if is_quad else c.get("biped", [])) as Array
		for e_v: Variant in list:
			var e: Dictionary = e_v as Dictionary
			var deg: float = (float(e.get("base", UNIT_ZERO)) + float(e.get("deg", UNIT_ZERO)) * wave) * w
			_rot_bone_sk(sk, String(e.get("bone", "")), _axis_vec(String(e.get("axis", "left")), ax_fwd, ax_left, ax_up), deg)

	func _apply_drunk(sk: Skeleton3D, w: float, ax_fwd: Vector3, ax_left: Vector3, ax_up: Vector3) -> void:
		var c: Dictionary = _cfg.get("drunk", {}) as Dictionary
		var wave: float = sin(_t * float(c.get("freq", UNIT_ONE)))
		var list: Array = (c.get("quad", []) if is_quad else c.get("biped", [])) as Array
		for e_v: Variant in list:
			var e: Dictionary = e_v as Dictionary
			var deg: float = float(e.get("deg", UNIT_ZERO)) * wave * w
			_rot_bone_sk(sk, String(e.get("bone", "")), _axis_vec(String(e.get("axis", "fwd")), ax_fwd, ax_left, ax_up), deg)

	func _apply_blind(sk: Skeleton3D, w: float, ax_fwd: Vector3, ax_left: Vector3, ax_up: Vector3) -> void:
		var bc: Dictionary = _cfg.get("blind", {}) as Dictionary
		var v: Dictionary = bc.get(_blind_var, bc.get("A", {})) as Dictionary
		var cyc: float = maxf(float(v["cycle_s"]), MIN_DIV)
		var mt: float = fposmod(float(_mode_t.get("blind", UNIT_ZERO)), cyc)
		var yaw_deg: float = _smooth_key(mt, v.get("yaw_keys", []) as Array)
		var ear_deg: float = float(v.get("ear_deg", UNIT_ZERO))
		if _blind_var == "B":
			var sway_b: float = sin(mt * float(v.get("sway_freq", UNIT_ONE)))
			var twitch: float = sin(mt * float(v.get("twitch_freq", UNIT_ONE))) * float(v.get("twitch_amp", UNIT_ZERO))
			var pitch_b: float = float(v.get("pitch_base", UNIT_ZERO)) + sin(mt * float(v.get("pitch_freq", UNIT_ONE))) * float(v.get("pitch_amp", UNIT_ZERO))
			if is_quad:
				var paw_b: float = _smooth_key(mt, v.get("paw_keys", []) as Array)
				var grope: float = sin(mt * float(v.get("grope_freq", UNIT_ONE))) * float(v.get("grope_amp", UNIT_ZERO))
				var sp_sw: Array = v.get("quad_spine_sway", [UNIT_ZERO, UNIT_ZERO, UNIT_ZERO]) as Array
				var q_ym: Array = v.get("quad_yaw_mul", [UNIT_ZERO, UNIT_ZERO, UNIT_ZERO, UNIT_ZERO]) as Array
				var q_pm: Array = v.get("quad_pitch_mul", [UNIT_ZERO, UNIT_ZERO]) as Array
				var q_gm: Array = v.get("quad_grope_mul", [UNIT_ZERO, UNIT_ZERO, UNIT_ZERO]) as Array
				var q_aw: Array = v.get("quad_aim_w", [UNIT_ZERO, UNIT_ZERO, UNIT_ZERO]) as Array
				_rot_bone_sk(sk, "Wolf_Spine_02SHJnt", ax_fwd, sway_b * float(sp_sw[0]) * w)
				_rot_bone_sk(sk, "Wolf_Spine_03SHJnt", ax_fwd, sway_b * float(sp_sw[1]) * w)
				_rot_bone_sk(sk, "Wolf_Spine_04SHJnt", ax_left, float(v.get("quad_spine4_pitch", UNIT_ZERO)) * w)
				_rot_bone_sk(sk, "Wolf_Spine_TopSHJnt", ax_fwd, sway_b * float(sp_sw[2]) * w)
				_rot_bone_sk(sk, "Wolf_Spine_TopSHJnt", ax_up, yaw_deg * float(q_ym[0]) * w)
				_rot_bone_sk(sk, "hals", ax_up, (yaw_deg * float(q_ym[1]) + twitch) * w)
				_rot_bone_sk(sk, "Wolf_Neck_02SHJnt", ax_up, yaw_deg * float(q_ym[2]) * w)
				_rot_bone_sk(sk, "kopf", ax_up, yaw_deg * float(q_ym[3]) * w)
				_rot_bone_sk(sk, "hals", ax_left, pitch_b * float(q_pm[0]) * w)
				_rot_bone_sk(sk, "kopf", ax_left, pitch_b * float(q_pm[1]) * w)
				_rot_bone_sk(sk, "kopf", ax_fwd, sway_b * float(v.get("quad_head_sway", UNIT_ZERO)) * w)
				_rot_bone_sk(sk, "Wolf_l_Ear_01_01SHJnt", ax_left, ear_deg * w)
				_rot_bone_sk(sk, "Wolf_r_Ear_01_01SHJnt", ax_left, ear_deg * w)
				var pw_b: float = w * paw_b
				var hd: Array = v.get("quad_hip_dir", [UNIT_ZERO, UNIT_ZERO, UNIT_ONE]) as Array
				var kd: Array = v.get("quad_knee_dir", [UNIT_ZERO, UNIT_ZERO, UNIT_ONE]) as Array
				var ad: Array = v.get("quad_ankle_dir", [UNIT_ZERO, UNIT_ZERO, UNIT_ONE]) as Array
				_aim_bone_child_sk(sk, "Wolf_l_FrontLeg_HipSHJnt", "Wolf_l_FrontLeg_KneeSHJnt", (ax_left * (float(hd[0]) + grope * float(q_gm[0])) + ax_up * float(hd[1]) + ax_fwd * float(hd[2])).normalized(), pw_b * float(q_aw[0]))
				_aim_bone_child_sk(sk, "Wolf_l_FrontLeg_KneeSHJnt", "Wolf_l_FrontLeg_AnkleSHJnt", (ax_left * (float(kd[0]) + grope * float(q_gm[1])) + ax_up * float(kd[1]) + ax_fwd * float(kd[2])).normalized(), pw_b * float(q_aw[1]))
				_aim_bone_child_sk(sk, "Wolf_l_FrontLeg_AnkleSHJnt", "vpfoteL", (ax_left * (float(ad[0]) + grope * float(q_gm[2])) + ax_up * float(ad[1]) + ax_fwd * float(ad[2])).normalized(), pw_b * float(q_aw[2]))
			else:
				var arm_wb: float = _smooth_key(mt, v.get("arm_keys", []) as Array) * w
				var grope_x: float = sin(mt * float(v.get("arm_grope_fx", UNIT_ONE))) * float(v.get("arm_grope_ax", UNIT_ZERO))
				var grope_y: float = sin(mt * float(v.get("arm_grope_fy", UNIT_ONE))) * float(v.get("arm_grope_ay", UNIT_ZERO))
				var b_ym: Array = v.get("biped_yaw_mul", [UNIT_ZERO, UNIT_ZERO]) as Array
				_rot_bone_sk(sk, "neck_01", ax_up, (yaw_deg * float(b_ym[0]) + twitch * float(v.get("biped_twitch_mul", UNIT_ONE))) * w)
				_rot_bone_sk(sk, "neck_01", ax_fwd, sway_b * float(v.get("biped_neck_sway", UNIT_ZERO)) * w)
				_rot_bone_sk(sk, "Head", ax_up, yaw_deg * float(b_ym[1]) * w)
				_rot_bone_sk(sk, "Head", ax_left, pitch_b * float(v.get("biped_pitch_mul", UNIT_ZERO)) * w)
				_rot_bone_sk(sk, "Head", ax_fwd, (sway_b * float(v.get("biped_head_sway", UNIT_ZERO)) + yaw_deg * float(v.get("biped_roll_mul", UNIT_ZERO))) * w)
				var uad: Array = v.get("biped_ua_dir", [UNIT_ONE, UNIT_ZERO, UNIT_ZERO]) as Array
				var lad: Array = v.get("biped_la_dir", [UNIT_ONE, UNIT_ZERO, UNIT_ZERO]) as Array
				_aim_bone_child_sk(sk, "upperarm_l", "lowerarm_l", (ax_left * (float(uad[0]) + grope_x * float(v.get("biped_ua_grope", UNIT_ZERO))) + ax_up * (float(uad[1]) + grope_y) + ax_fwd * float(uad[2])).normalized(), arm_wb)
				_aim_bone_child_sk(sk, "lowerarm_l", "hand_l", (ax_left * (float(lad[0]) + grope_x * float(v.get("biped_la_grope", UNIT_ZERO))) + ax_up * (float(lad[1]) + grope_y * float(v.get("biped_la_gy_mul", UNIT_ONE))) + ax_fwd * float(lad[2])).normalized(), arm_wb)
			return
		var pitch_deg: float = _smooth_key(mt, v.get("pitch_keys", []) as Array)
		if is_quad:
			var paw_lift: float = _smooth_key(mt, v.get("paw_keys", []) as Array)
			var wipe: float = sin(mt * float(v.get("wipe_freq", UNIT_ONE))) * float(v.get("wipe_amp", UNIT_ZERO)) * paw_lift
			var sp_deg: Array = v.get("quad_spine_deg", [UNIT_ZERO, UNIT_ZERO, UNIT_ZERO]) as Array
			var ym: Array = v.get("quad_yaw_mul", [UNIT_ZERO, UNIT_ZERO, UNIT_ZERO, UNIT_ZERO]) as Array
			var pm: Array = v.get("quad_pitch_mul", [UNIT_ZERO, UNIT_ZERO]) as Array
			var aw: Array = v.get("quad_aim_w", [UNIT_ZERO, UNIT_ZERO, UNIT_ZERO]) as Array
			_rot_bone_sk(sk, "Wolf_Spine_03SHJnt", ax_left, float(sp_deg[0]) * w)
			_rot_bone_sk(sk, "Wolf_Spine_04SHJnt", ax_left, float(sp_deg[1]) * w)
			_rot_bone_sk(sk, "Wolf_Spine_TopSHJnt", ax_left, float(sp_deg[2]) * w)
			_rot_bone_sk(sk, "Wolf_Spine_TopSHJnt", ax_up, yaw_deg * float(ym[0]) * w)
			_rot_bone_sk(sk, "hals", ax_up, yaw_deg * float(ym[1]) * w)
			_rot_bone_sk(sk, "Wolf_Neck_02SHJnt", ax_up, yaw_deg * float(ym[2]) * w)
			_rot_bone_sk(sk, "kopf", ax_up, yaw_deg * float(ym[3]) * w)
			_rot_bone_sk(sk, "hals", ax_left, pitch_deg * float(pm[0]) * w)
			_rot_bone_sk(sk, "kopf", ax_left, pitch_deg * float(pm[1]) * w)
			_rot_bone_sk(sk, "kopf", ax_fwd, yaw_deg * float(v.get("quad_roll_mul", UNIT_ZERO)) * w)
			_rot_bone_sk(sk, "Wolf_l_Ear_01_01SHJnt", ax_left, ear_deg * w)
			_rot_bone_sk(sk, "Wolf_r_Ear_01_01SHJnt", ax_left, ear_deg * w)
			var pw: float = w * paw_lift
			var hd_a: Array = v.get("quad_hip_dir", [UNIT_ZERO, UNIT_ZERO, UNIT_ONE]) as Array
			var kd_a: Array = v.get("quad_knee_dir", [UNIT_ZERO, UNIT_ZERO, UNIT_ONE]) as Array
			var ad_a: Array = v.get("quad_ankle_dir", [UNIT_ZERO, UNIT_ZERO, UNIT_ONE]) as Array
			_aim_bone_child_sk(sk, "Wolf_l_FrontLeg_HipSHJnt", "Wolf_l_FrontLeg_KneeSHJnt", (ax_left * float(hd_a[0]) + ax_up * (float(hd_a[1]) + wipe * float(v.get("quad_hip_wipe", UNIT_ZERO))) + ax_fwd * float(hd_a[2])).normalized(), pw * float(aw[0]))
			_aim_bone_child_sk(sk, "Wolf_l_FrontLeg_KneeSHJnt", "Wolf_l_FrontLeg_AnkleSHJnt", (ax_left * float(kd_a[0]) + ax_up * (float(kd_a[1]) + wipe * float(v.get("quad_knee_wipe", UNIT_ZERO))) + ax_fwd * float(kd_a[2])).normalized(), pw * float(aw[1]))
			_aim_bone_child_sk(sk, "Wolf_l_FrontLeg_AnkleSHJnt", "vpfoteL", (ax_left * float(ad_a[0]) + ax_up * float(ad_a[1]) + ax_fwd * float(ad_a[2])).normalized(), pw * float(aw[2]))
		else:
			var arm_w: float = _smooth_key(mt, v.get("arm_keys", []) as Array) * w
			if _has_shield_l(sk):
				var sp_sh: Array = v.get("biped_shield_spine_pitch_deg", [UNIT_ZERO, UNIT_ZERO]) as Array
				_rot_bone_sk(sk, "spine_02", ax_left, float(sp_sh[0]) * w)
				_rot_bone_sk(sk, "spine_03", ax_left, float(sp_sh[1]) * w)
				_rot_bone_sk(sk, "spine_02", ax_up, yaw_deg * float(v.get("biped_shield_spine_yaw_mul", UNIT_ZERO)) * w)
				_rot_bone_sk(sk, "spine_03", ax_fwd, yaw_deg * float(v.get("biped_shield_spine_roll_mul", UNIT_ZERO)) * w)
				var bym_s: Array = v.get("biped_shield_yaw_mul", [UNIT_ZERO, UNIT_ZERO]) as Array
				var bpm_s: Array = v.get("biped_shield_pitch_mul", [UNIT_ZERO, UNIT_ZERO]) as Array
				_rot_bone_sk(sk, "neck_01", ax_up, yaw_deg * float(bym_s[0]) * w)
				_rot_bone_sk(sk, "Head", ax_up, yaw_deg * float(bym_s[1]) * w)
				_rot_bone_sk(sk, "neck_01", ax_left, pitch_deg * float(bpm_s[0]) * w)
				_rot_bone_sk(sk, "Head", ax_left, pitch_deg * float(bpm_s[1]) * w)
				_rot_bone_sk(sk, "Head", ax_fwd, yaw_deg * float(v.get("biped_shield_roll_mul", UNIT_ZERO)) * w)
				var aw_s: float = arm_w * float(v.get("biped_shield_arm_w_mul", UNIT_ONE))
				var tr_s: float = sin(mt * float(v.get("tremor_freq", UNIT_ONE))) * float(v.get("tremor_amp", UNIT_ZERO)) * aw_s
				var uad_s: Array = v.get("biped_shield_ua_dir", [UNIT_ONE, -UNIT_ONE, UNIT_ZERO]) as Array
				var lad_s: Array = v.get("biped_shield_la_dir", [UNIT_ZERO, UNIT_ZERO, UNIT_ONE]) as Array
				_aim_bone_child_sk(sk, "upperarm_l", "lowerarm_l", (ax_left * float(uad_s[0]) + ax_up * (float(uad_s[1]) + tr_s * float(v.get("biped_shield_ua_tremor", UNIT_ZERO))) + ax_fwd * float(uad_s[2])).normalized(), aw_s)
				_aim_bone_child_sk(sk, "lowerarm_l", "hand_l", (ax_left * float(lad_s[0]) + ax_up * (float(lad_s[1]) + tr_s * float(v.get("biped_shield_la_tremor", UNIT_ZERO))) + ax_fwd * float(lad_s[2])).normalized(), aw_s)
			else:
				var tremor: float = sin(mt * float(v.get("tremor_freq", UNIT_ONE))) * float(v.get("tremor_amp", UNIT_ZERO)) * arm_w
				var bym: Array = v.get("biped_yaw_mul", [UNIT_ZERO, UNIT_ZERO]) as Array
				var bpm: Array = v.get("biped_pitch_mul", [UNIT_ZERO, UNIT_ZERO]) as Array
				_rot_bone_sk(sk, "neck_01", ax_up, yaw_deg * float(bym[0]) * w)
				_rot_bone_sk(sk, "Head", ax_up, yaw_deg * float(bym[1]) * w)
				_rot_bone_sk(sk, "neck_01", ax_left, pitch_deg * float(bpm[0]) * w)
				_rot_bone_sk(sk, "Head", ax_left, pitch_deg * float(bpm[1]) * w)
				_rot_bone_sk(sk, "Head", ax_fwd, yaw_deg * float(v.get("biped_roll_mul", UNIT_ZERO)) * w)
				var uad_a: Array = v.get("biped_ua_dir", [UNIT_ONE, UNIT_ZERO, UNIT_ZERO]) as Array
				var lad_a: Array = v.get("biped_la_dir", [UNIT_ONE, UNIT_ZERO, UNIT_ZERO]) as Array
				_aim_bone_child_sk(sk, "upperarm_l", "lowerarm_l", (ax_left * float(uad_a[0]) + ax_up * (float(uad_a[1]) + tremor * float(v.get("biped_ua_tremor", UNIT_ZERO))) + ax_fwd * float(uad_a[2])).normalized(), arm_w)
				_aim_bone_child_sk(sk, "lowerarm_l", "hand_l", (ax_left * float(lad_a[0]) + ax_up * (float(lad_a[1]) + tremor * float(v.get("biped_la_tremor", UNIT_ZERO))) + ax_fwd * float(lad_a[2])).normalized(), arm_w)


# ==============================================================================
# Regel-Lader (einmalig aus res://regeln/wirkungen_vfx.json)
# ==============================================================================
static func regel() -> Dictionary:
	if _reg.is_empty():
		if not FileAccess.file_exists(REGEL_PFAD):
			push_error("wirkungs_vfx: Regeldatei fehlt: %s" % REGEL_PFAD)
			return {}
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGEL_PFAD))
		if not (j is Dictionary):
			push_error("wirkungs_vfx: Regeldatei ungueltig: %s" % REGEL_PFAD)
			return {}
		var d: Dictionary = j as Dictionary
		for pflicht: String in ["allgemein", "klang", "zustaende", "taumel"]:
			if not d.has(pflicht):
				push_error("wirkungen_vfx.json: Pflichtabschnitt '%s' fehlt" % pflicht)
				return {}
		_reg = d
	return _reg


static func allgemein() -> Dictionary:
	return regel().get("allgemein", {}) as Dictionary


static func kasten_werte() -> Dictionary:
	return allgemein().get("kasten", {}) as Dictionary


static func klang_regel(st: String) -> Dictionary:
	return (regel().get("klang", {}) as Dictionary).get(st, {}) as Dictionary


static func klang_allgemein() -> Dictionary:
	return allgemein().get("klang", {}) as Dictionary


static func taumel_regel() -> Dictionary:
	return regel().get("taumel", {}) as Dictionary


static func zustand_regel(st: String) -> Dictionary:
	return (regel().get("zustaende", {}) as Dictionary).get(st, {}) as Dictionary


static func hat(st: String) -> bool:
	return (regel().get("zustaende", {}) as Dictionary).has(st)


static func alle_namen() -> Array[String]:
	var out: Array[String] = []
	for k: Variant in (regel().get("zustaende", {}) as Dictionary).keys():
		out.append(String(k))
	return out


static func _load_shader(path: String) -> Shader:
	if not _shaders.has(path):
		var res: Resource = load(path) if ResourceLoader.exists(path) else null
		_shaders[path] = res if res is Shader else null
	return _shaders[path] as Shader


## Shader der Wirkung [st], zum Vorbereiten unter der Kampfblende (vorbereiten.gd)
static func shader_fuer(st: String) -> Array[Shader]:
	var out: Array[Shader] = []
	for pfad: Variant in (zustand_regel(st).get("shader", {}) as Dictionary).values():
		var sh: Shader = _load_shader(String(pfad))
		if sh != null:
			out.append(sh)
	return out


static func _lerp_pair(arr: Array, t: float) -> float:
	return lerpf(float(arr[0]), float(arr[1]), t)


static func _pick_idx(arr: Array, quad: bool) -> Variant:
	return arr[1] if (quad and arr.size() > 1) else arr[0]


static func _rand_pair(rng: RandomNumberGenerator, arr: Array) -> float:
	return rng.randf_range(float(arr[0]), float(arr[1]))


static func _vec3(arr: Array) -> Vector3:
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))


static func _col3(arr: Array) -> Color:
	return Color(float(arr[0]), float(arr[1]), float(arr[2]))


static func dim_fuer_anzahl(anzahl: int) -> float:
	var dc: Dictionary = allgemein()["dim"] as Dictionary
	if anzahl >= 3:
		return float(dc["ab_3"])
	if anzahl >= 2:
		return float(dc["ab_2"])
	return float(dc["max"])


static func _overlay_prio(st: String) -> int:
	var prio_list: Array = allgemein().get("overlay_prioritaet", []) as Array
	var idx: int = prio_list.find(st)
	return idx if idx >= 0 else prio_list.size()


static func _refresh_overlay_stack(mi_id: int) -> void:
	if not _overlay_stacks.has(mi_id):
		return
	var stack: Dictionary = _overlay_stacks[mi_id] as Dictionary
	var mi_v: Variant = stack.get("mi", null)
	if mi_v == null or not is_instance_valid(mi_v):
		_overlay_stacks.erase(mi_id)
		return
	var mi: MeshInstance3D = mi_v as MeshInstance3D
	var entries: Array = stack.get("entries", []) as Array
	var kept: Array = []
	for e_v: Variant in entries:
		var e: Dictionary = e_v as Dictionary
		var ow: Variant = e.get("owner", null)
		if ow != null and is_instance_valid(ow):
			kept.append(e)
	stack["entries"] = kept
	if kept.is_empty():
		mi.material_overlay = stack.get("orig", null) as Material
		_overlay_stacks.erase(mi_id)
		return
	var best: Dictionary = {}
	var best_stopping: bool = true
	var best_prio: int = 0
	var best_seq: int = 0
	for e_v: Variant in kept:
		var e: Dictionary = e_v as Dictionary
		var ow: WirkungsVfx = e["owner"] as WirkungsVfx
		var stp: bool = ow._stopping
		var pr: int = int(e["prio"])
		var sq: int = int(e["seq"])
		var better: bool = false
		if best.is_empty():
			better = true
		elif stp != best_stopping:
			better = not stp
		elif pr != best_prio:
			better = pr < best_prio
		else:
			better = sq > best_seq
		if better:
			best = e
			best_stopping = stp
			best_prio = pr
			best_seq = sq
	var want_ow: WirkungsVfx = best["owner"] as WirkungsVfx
	var want_mat: ShaderMaterial = best["mat"] as ShaderMaterial
	var cur_ow_v: Variant = stack.get("cur_owner", null)
	var cur_valid: bool = false
	var cur_mat_old: ShaderMaterial = stack.get("cur_mat", null) as ShaderMaterial
	if cur_ow_v != null and is_instance_valid(cur_ow_v):
		for e_v: Variant in kept:
			if (e_v as Dictionary).get("owner", null) == cur_ow_v:
				cur_valid = true
				break
	stack["want_owner"] = want_ow
	stack["want_mat"] = want_mat
	if not cur_valid:
		var had_visible: bool = cur_mat_old != null and float(cur_mat_old.get_shader_parameter("fade")) > float(allgemein()["fade_done_eps"])
		stack["cur_owner"] = want_ow
		stack["cur_mat"] = want_mat
		stack["swap_w"] = UNIT_ZERO if had_visible else UNIT_ONE
		if had_visible:
			want_mat.set_shader_parameter("fade", UNIT_ZERO)
		mi.material_overlay = want_mat
		return
	var cur_ow: WirkungsVfx = cur_ow_v as WirkungsVfx
	if cur_ow == want_ow:
		if mi.material_overlay != cur_mat_old:
			mi.material_overlay = cur_mat_old
		return
	if cur_ow.fade * float(stack.get("swap_w", UNIT_ONE)) <= float(allgemein()["fade_done_eps"]):
		stack["cur_owner"] = want_ow
		stack["cur_mat"] = want_mat
		stack["swap_w"] = UNIT_ONE
		mi.material_overlay = want_mat


# ==============================================================================
# Aufbau & Steuerung
# ==============================================================================
func setup(p_kind: String, p_body_h: float, p_body_r: float, p_body_len: float, p_quad: bool, p_seed: int, p_center_z: float = 0.0, p_cam_dist: float = -1.0, p_fig: Node3D = null, p_cam: Camera3D = null, p_blood: int = 2) -> void:
	_allg = allgemein()
	_cfg = zustand_regel(p_kind)
	if _cfg.is_empty():
		return
	var kmin: Dictionary = _allg["koerper_min"] as Dictionary
	var ent: Dictionary = _allg["entfernung"] as Dictionary
	kind = p_kind
	body_h = maxf(p_body_h, float(kmin["h"]))
	body_r = maxf(p_body_r, float(kmin["r"]))
	body_len = maxf(p_body_len, float(kmin["len"]))
	center_z = p_center_z
	quad_body = p_quad
	cam_dist = maxf(float(ent["standard_m"]) if p_cam_dist < UNIT_ZERO else p_cam_dist, float(kmin["cam_dist_min"]))
	_fig_ref = p_fig
	_cam_ref = p_cam
	blood_level = p_blood
	_stopping = false
	_rng.seed = p_seed
	_seed_f = _rng.randf()
	_fade_in_s = float(_cfg["fade_in_s"])
	_fade_out_s = float(_cfg["fade_out_s"])
	_fade_done_eps = float(_allg["fade_done_eps"])
	_fade_dur_min_s = float(_allg["fade_dur_min_s"])
	_ov_swap_out_s = float(_allg["overlay_wechsel_aus_s"])
	_ov_swap_in_s = float(_allg["overlay_wechsel_ein_s"])
	variante = String(_cfg.get("variante", ""))
	if variante != "" and _cfg.has(variante):
		_vcfg = _cfg[variante] as Dictionary
	else:
		_vcfg = {}

	if p_fig != null:
		for n: Node in p_fig.find_children("*", "Skeleton3D", true, false):
			_sk_ref = n as Skeleton3D
			break
		if _sk_ref != null:
			_b_head = _find_bone(_sk_ref, _allg.get("kopf_knochen", []) as Array)
			_b_neck = _find_bone(_sk_ref, _allg.get("hals_knochen", []) as Array)
			_b_head_top = _find_bone(_sk_ref, _allg.get("kopf_oben_knochen", []) as Array)
			_b_jaw = _find_bone(_sk_ref, _allg.get("kiefer_knochen", []) as Array)
			var mod_key: String = String(_cfg.get("modifier", ""))
			if mod_key != "":
				_modifier_key = mod_key
				_modifier_ref = _ensure_modifier(_sk_ref, p_fig, quad_body)
				_modifier_ref.set_state_active(mod_key, true, variante if mod_key == "blind" else "", get_instance_id())

	var typ: String = String(_cfg.get("typ", ""))
	match typ:
		"poison":
			_build_poison()
		"stun_trail":
			_build_stun_trail()
		"burn":
			_build_burn()
		"bleed":
			if blood_level > 0:
				_build_bleed()
		"slow":
			_build_slow()
		"weak":
			_build_weak()
		"drunk":
			_build_drunk()
		"blind":
			_build_blind()
		"steinhaut":
			_build_steinhaut()
		"berserker":
			_build_berserker()
		"ward":
			_build_ward()
	_apply_fade()


func _ensure_modifier(sk: Skeleton3D, p_fig: Node3D, p_quad: bool) -> ZustandModifier:
	if "zustand_mod" in p_fig and p_fig.get("zustand_mod") is ZustandModifier:
		var existing: ZustandModifier = p_fig.get("zustand_mod") as ZustandModifier
		if is_instance_valid(existing):
			return existing
	var nm: String = "ZustandMod"
	var found: Node = sk.get_node_or_null(nm)
	if found is ZustandModifier:
		if "zustand_mod" in p_fig:
			p_fig.set("zustand_mod", found)
		return found as ZustandModifier
	var mod := ZustandModifier.new()
	mod.name = nm
	sk.add_child(mod)
	mod.setup_bones(sk, p_fig, p_quad)
	if "zustand_mod" in p_fig:
		p_fig.set("zustand_mod", mod)
	return mod


func _exit_tree() -> void:
	cleanup_overlays()
	if _modifier_ref != null and is_instance_valid(_modifier_ref) and _modifier_key != "":
		_modifier_ref.set_state_active(_modifier_key, false, "", get_instance_id())


func cleanup_overlays() -> void:
	for mi_id: int in _overlay_mi_ids:
		if _overlay_stacks.has(mi_id):
			var stack: Dictionary = _overlay_stacks[mi_id] as Dictionary
			var entries: Array = stack.get("entries", []) as Array
			var kept: Array = []
			for e_v: Variant in entries:
				var e: Dictionary = e_v as Dictionary
				if e.get("owner", null) != self:
					kept.append(e)
			stack["entries"] = kept
			_refresh_overlay_stack(mi_id)
	_overlay_mi_ids.clear()
	_overlay_mats.clear()


func _find_bone(sk: Skeleton3D, names: Array) -> int:
	for nm: Variant in names:
		var bi: int = sk.find_bone(String(nm))
		if bi >= 0:
			return bi
	return -1


func _far_t() -> float:
	var ent: Dictionary = _allg["entfernung"] as Dictionary
	var nah: float = float(ent["nah_m"])
	var span: float = maxf(float(ent["span_m"]), MIN_DIV)
	return clampf((cam_dist - nah) / span, UNIT_ZERO, UNIT_ONE)


func stop_soft() -> void:
	_target_fade = UNIT_ZERO
	_stopping = true
	for mi_id: int in _overlay_mi_ids:
		_refresh_overlay_stack(mi_id)
	if _modifier_ref != null and is_instance_valid(_modifier_ref) and _modifier_key != "":
		_modifier_ref.set_state_active(_modifier_key, false, "", get_instance_id())


func is_done() -> bool:
	return _target_fade <= UNIT_ZERO and fade <= _fade_done_eps


func set_dim(p_dim: float) -> void:
	var dc: Dictionary = _allg["dim"] as Dictionary
	dim = clampf(p_dim, float(dc["min"]), float(dc["max"]))
	_apply_fade()


func _tick_overlay_fade(dt: float) -> void:
	for mi_id: int in _overlay_mi_ids:
		if not _overlay_stacks.has(mi_id):
			continue
		var stack: Dictionary = _overlay_stacks[mi_id] as Dictionary
		if stack.get("cur_owner", null) != self:
			continue
		var mi_v: Variant = stack.get("mi", null)
		if mi_v == null or not is_instance_valid(mi_v):
			_overlay_stacks.erase(mi_id)
			continue
		var want_v: Variant = stack.get("want_owner", null)
		var sw: float = float(stack.get("swap_w", UNIT_ONE))
		if want_v != null and is_instance_valid(want_v) and want_v != self:
			sw = move_toward(sw, UNIT_ZERO, dt / maxf(_ov_swap_out_s, _fade_dur_min_s))
			stack["swap_w"] = sw
			if sw <= _fade_done_eps:
				var wm: ShaderMaterial = stack["want_mat"] as ShaderMaterial
				stack["cur_owner"] = want_v
				stack["cur_mat"] = wm
				stack["swap_w"] = UNIT_ZERO
				if wm != null:
					wm.set_shader_parameter("fade", UNIT_ZERO)
				(mi_v as MeshInstance3D).material_overlay = wm
		else:
			sw = move_toward(sw, UNIT_ONE, dt / maxf(_ov_swap_in_s, _fade_dur_min_s))
			stack["swap_w"] = sw


func _apply_fade() -> void:
	var f: float = fade * fade * (HERMITE_A - HERMITE_B * fade) * dim
	for m: ShaderMaterial in _mats:
		m.set_shader_parameter("fade", f)
	for i: int in _overlay_mats.size():
		var om: ShaderMaterial = _overlay_mats[i]
		var sw: float = UNIT_ONE
		if i < _overlay_mi_ids.size():
			var mi_id: int = _overlay_mi_ids[i]
			if _overlay_stacks.has(mi_id):
				var stack: Dictionary = _overlay_stacks[mi_id] as Dictionary
				if stack.get("cur_owner", null) == self:
					sw = float(stack.get("swap_w", UNIT_ONE))
		var sw_s: float = sw * sw * (HERMITE_A - HERMITE_B * sw)
		om.set_shader_parameter("fade", f * sw_s)
		if _fig_ref != null and is_instance_valid(_fig_ref):
			om.set_shader_parameter("fig_origin", _fig_ref.global_position)


func _process(delta: float) -> void:
	if _auto_free_done:
		return
	step_visual(delta)
	if is_done():
		_auto_free_done = true
		cleanup_overlays()
		queue_free()


func step_visual(dt: float) -> void:
	if _cfg.is_empty():
		return
	_t += dt
	var dur: float = _fade_in_s if _target_fade > fade else _fade_out_s
	fade = move_toward(fade, _target_fade, dt / maxf(dur, _fade_dur_min_s))
	_tick_overlay_fade(dt)
	_apply_fade()
	var typ: String = String(_cfg.get("typ", ""))
	match typ:
		"poison":
			_tick_poison()
		"stun_trail":
			_tick_stun_trail(dt)
		"burn":
			_tick_burn()
		"bleed":
			if blood_level > 0:
				_tick_bleed(dt)
		"slow":
			_tick_slow()
		"weak":
			_tick_weak()
		"drunk":
			_tick_drunk()
		"blind":
			_tick_blind(dt)
		"steinhaut":
			_tick_steinhaut()
		"berserker":
			_tick_berserker()
		"ward":
			_tick_ward()
	if is_done():
		cleanup_overlays()


func _make_quad(sz: Vector2) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = sz
	return q


func _shader_mat(slot: String) -> ShaderMaterial:
	var sh_map: Dictionary = _cfg.get("shader", {}) as Dictionary
	var sh: Shader = _load_shader(String(sh_map.get(slot, "")))
	var mat := ShaderMaterial.new()
	if sh != null:
		mat.shader = sh
	return mat


func _add_quad(st: SurfaceTool, p00: Vector3, p01: Vector3, p11: Vector3, p10: Vector3, u0: float, v0: float, u1: float, v1: float, nrm: Vector3, col: Color) -> void:
	st.set_color(col); st.set_normal(nrm); st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
	st.set_color(col); st.set_normal(nrm); st.set_uv(Vector2(u0, v1)); st.add_vertex(p01)
	st.set_color(col); st.set_normal(nrm); st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
	st.set_color(col); st.set_normal(nrm); st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
	st.set_color(col); st.set_normal(nrm); st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
	st.set_color(col); st.set_normal(nrm); st.set_uv(Vector2(u1, v0)); st.add_vertex(p10)


func _bone_world(bi: int, fallback_local: Vector3) -> Vector3:
	if _sk_ref != null and is_instance_valid(_sk_ref) and bi >= 0:
		return _sk_ref.global_transform * _sk_ref.get_bone_global_pose(bi).origin
	if _fig_ref != null and is_instance_valid(_fig_ref):
		return _fig_ref.global_transform * fallback_local
	return fallback_local


func _no_shadow_mesh(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = float(_allg["extra_cull_margin_m"])
	return mi


func _make_mm(count: int, mat: ShaderMaterial) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _make_quad(Vector2.ONE)
	mm.instance_count = maxi(count, 0)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.extra_cull_margin = float(_allg["extra_cull_margin_m"])
	add_child(mmi)
	return mmi


func _make_strip_buf(vert_count: int, idx: PackedInt32Array) -> Dictionary:
	var verts := PackedVector3Array()
	verts.resize(vert_count)
	var uvs := PackedVector2Array()
	uvs.resize(vert_count)
	var cols := PackedColorArray()
	cols.resize(vert_count)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	return {
		"mesh": ArrayMesh.new(),
		"verts": verts,
		"uvs": uvs,
		"cols": cols,
		"idx": idx,
		"arrays": arrays,
		"built": false,
	}


func _commit_strip_buf(buf: Dictionary) -> void:
	var am: ArrayMesh = buf["mesh"] as ArrayMesh
	var arr: Array = buf["arrays"] as Array
	arr[Mesh.ARRAY_VERTEX] = buf["verts"]
	arr[Mesh.ARRAY_TEX_UV] = buf["uvs"]
	arr[Mesh.ARRAY_COLOR] = buf["cols"]
	am.clear_surfaces()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	buf["built"] = true


func _apply_body_overlay(slot: String, staerke: float) -> void:
	if _fig_ref == null or not is_instance_valid(_fig_ref):
		return
	var sh_map: Dictionary = _cfg.get("shader", {}) as Dictionary
	var sh: Shader = _load_shader(String(sh_map.get(slot, "")))
	if sh == null:
		return
	var min_d: float = float(_allg["overlay_min_aabb_m"])
	var prio: int = _overlay_prio(kind)
	for n: Node in _fig_ref.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi == null or mi.mesh == null or mi.skin == null:
			continue
		var aabb_sz: Vector3 = mi.mesh.get_aabb().size
		var max_d: float = maxf(aabb_sz.x, maxf(aabb_sz.y, aabb_sz.z))
		if max_d < min_d:
			continue
		var om := ShaderMaterial.new()
		om.shader = sh
		om.set_shader_parameter("staerke", staerke)
		om.set_shader_parameter("norm_scale", UNIT_ONE / max_d)
		om.set_shader_parameter("body_h", body_h)
		om.set_shader_parameter("fig_origin", _fig_ref.global_position)
		om.set_shader_parameter("fade", UNIT_ZERO)
		var mi_id: int = mi.get_instance_id()
		if not _overlay_stacks.has(mi_id):
			_overlay_stacks[mi_id] = {
				"mi": mi,
				"orig": mi.material_overlay,
				"entries": [],
				"cur_owner": null,
				"cur_mat": null,
				"want_owner": null,
				"want_mat": null,
				"swap_w": UNIT_ONE,
			}
		var stack: Dictionary = _overlay_stacks[mi_id] as Dictionary
		var entries: Array = stack["entries"] as Array
		_overlay_seq += 1
		entries.append({"owner": self, "mat": om, "prio": prio, "seq": _overlay_seq})
		_overlay_mi_ids.append(mi_id)
		_overlay_mats.append(om)
		_refresh_overlay_stack(mi_id)


# ==============================================================================
# 1) VERGIFTET (POISON, v2)
# ==============================================================================
func _build_poison() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var puff_sc: float = _lerp_pair(c["puff_sc"] as Array, ft)
	var dens_sc: float = _lerp_pair(c["dens_sc"] as Array, ft)
	var rx: float = body_r * float(_pick_idx(c["rx_mul"] as Array, quad_body)) * _lerp_pair(c["rx_far"] as Array, ft)
	var rz: float = (body_len * float(c["rz_quad_len_mul"]) if quad_body else body_r * float(c["rz_biped_mul"])) * _lerp_pair(c["rz_far"] as Array, ft)

	var layers: int = int(c["dunst_layers"])
	var d_int: Array = c["dunst_int"] as Array
	var d_qb: Array = c["dunst_quad_base"] as Array
	var d_qs: Array = c["dunst_quad_step"] as Array
	var d_y: Array = c["dunst_y"] as Array
	for li: int in layers:
		var mat: ShaderMaterial = _shader_mat("dunst")
		mat.set_shader_parameter("seed_offset", _rng.randf() * float(c["dunst_seed_span"]) + float(li) * float(c["dunst_seed_step"]))
		mat.set_shader_parameter("intensity", float(d_int[mini(li, d_int.size() - 1)]) * _lerp_pair(c["dunst_int_far"] as Array, ft))
		_mats.append(mat)
		var mi: MeshInstance3D = _no_shadow_mesh(_make_quad(Vector2(rx * (float(d_qb[0]) + float(li) * float(d_qs[0])), rz * (float(d_qb[1]) + float(li) * float(d_qs[1])))), mat)
		mi.rotation_degrees = Vector3(-90.0, float(li) * float(c["dunst_yaw_step_deg"]), UNIT_ZERO)
		mi.position = Vector3(UNIT_ZERO, float(d_y[0]) + float(li) * float(d_y[1]), center_z)
		add_child(mi)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var band_count: int = int(_pick_idx(c["band_count"] as Array, quad_body))
	var u_segs: int = int(c["band_u_segs"])
	var v_segs: int = int(c["band_v_segs"])
	var b_h_arr: Array = (c["band_h_quad"] if quad_body else c["band_h_biped"]) as Array
	var b_hw_arr: Array = (c["band_hw_quad"] if quad_body else c["band_hw_biped"]) as Array
	var b_rr_l: Array = c["band_rr_lerp"] as Array
	var b_w_l: Array = c["band_w_lerp"] as Array
	var z_sc: float = (body_len * float(c["band_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	for bi: int in band_count:
		var ang0: float = float(bi) * TAU / float(band_count) + _rng.randf_range(-float(c["band_ang_jitter"]), float(c["band_ang_jitter"]))
		var lw: float = float(bi) / float(maxi(band_count - 1, 1))
		var h_top: float = body_h * _rand_pair(_rng, b_h_arr) * _lerp_pair(c["band_h_far"] as Array, ft)
		var r_base: float = body_r * _rand_pair(_rng, c["band_r"] as Array) * _lerp_pair(c["band_r_far"] as Array, ft)
		var twist: float = _rand_pair(_rng, c["band_twist"] as Array) * (UNIT_ONE if bi % 2 == 0 else -UNIT_ONE)
		var hw: float = body_r * _rand_pair(_rng, b_hw_arr) * _lerp_pair(c["band_hw_far"] as Array, ft)
		var col := Color(lw, UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		for iu: int in u_segs:
			var u0: float = float(iu) / float(u_segs)
			var u1: float = float(iu + 1) / float(u_segs)
			var a0: float = ang0 + u0 * twist
			var a1: float = ang0 + u1 * twist
			var rr0: float = r_base * _lerp_pair(b_rr_l, u0)
			var rr1: float = r_base * _lerp_pair(b_rr_l, u1)
			var c0 := Vector3(cos(a0) * rr0, float(c["band_y0"]) + u0 * h_top, center_z + sin(a0) * rr0 * z_sc)
			var c1 := Vector3(cos(a1) * rr1, float(c["band_y0"]) + u1 * h_top, center_z + sin(a1) * rr1 * z_sc)
			var tan0: Vector3 = Vector3(-sin(a0), UNIT_ZERO, cos(a0) * z_sc).normalized()
			var tan1: Vector3 = Vector3(-sin(a1), UNIT_ZERO, cos(a1) * z_sc).normalized()
			var nrm: Vector3 = (Vector3(cos(a0), float(c["band_nrm_y"]), sin(a0)).normalized() + Vector3(cos(a1), float(c["band_nrm_y"]), sin(a1)).normalized()).normalized()
			var w0: float = hw * _lerp_pair(b_w_l, sin(u0 * PI * float(c["band_w_pi"])))
			var w1: float = hw * _lerp_pair(b_w_l, sin(u1 * PI * float(c["band_w_pi"])))
			for iv: int in v_segs:
				var v0: float = float(iv) / float(v_segs)
				var v1: float = float(iv + 1) / float(v_segs)
				var s0: float = v0 * UNIT_TWO - UNIT_ONE
				var s1: float = v1 * UNIT_TWO - UNIT_ONE
				_add_quad(st, c0 + tan0 * (s0 * w0), c0 + tan0 * (s1 * w0), c1 + tan1 * (s1 * w1), c1 + tan1 * (s0 * w1), u0, v0, u1, v1, nrm, col)
	var mat_b: ShaderMaterial = _shader_mat("schwaden")
	mat_b.set_shader_parameter("seed_offset", _rng.randf() * float(c["band_seed_span"]))
	mat_b.set_shader_parameter("staerke", float(_pick_idx(c["band_staerke"] as Array, quad_body)) * _lerp_pair(c["band_staerke_far"] as Array, ft))
	mat_b.set_shader_parameter("deckung", float(c["band_deckung"]))
	_mats.append(mat_b)
	add_child(_no_shadow_mesh(st.commit(), mat_b))

	var cnt: int = int(_pick_idx(c["smoke_count"] as Array, quad_body))
	var mat_s: ShaderMaterial = _shader_mat("rauch")
	mat_s.set_shader_parameter("dichte", float(_pick_idx(c["smoke_dichte"] as Array, quad_body)) * dens_sc * float(c["smoke_dichte_mul"]))
	_mats.append(mat_s)
	_seeds_a.clear()
	var s_pj: float = float(c["smoke_phase_jitter"])
	var s_rise_arr: Array = (c["smoke_rise_quad"] if quad_body else c["smoke_rise_biped"]) as Array
	var ref_r: float = maxf(float(c["smoke_swirl_ref_r"]), MIN_DIV)
	for i: int in cnt:
		var ang: float = _rng.randf() * TAU
		var rr: float = body_r * _rand_pair(_rng, c["smoke_rr"] as Array) * _lerp_pair(c["smoke_rr_far"] as Array, ft)
		var z_off: float = center_z + (_rng.randf_range(-body_len * float(c["smoke_z_quad_frac"]), body_len * float(c["smoke_z_quad_frac"])) if quad_body else sin(ang) * rr)
		var x_off: float = cos(ang) * rr * (float(c["smoke_x_quad_mul"]) if quad_body else UNIT_ONE)
		_seeds_a.append({
			"phase": float(i) / float(cnt) + _rng.randf_range(-s_pj, s_pj),
			"speed": _rand_pair(_rng, c["smoke_speed"] as Array),
			"x": x_off,
			"z": z_off,
			"y0": body_h * _rand_pair(_rng, c["smoke_y0"] as Array),
			"rise": body_h * _rand_pair(_rng, s_rise_arr),
			"sz0": body_r * _rand_pair(_rng, c["smoke_sz0"] as Array) * puff_sc,
			"sz1": body_r * _rand_pair(_rng, c["smoke_sz1"] as Array) * puff_sc,
			"swirl_a": _rand_pair(_rng, c["smoke_swirl_a"] as Array) * (body_r / ref_r) * _lerp_pair(c["smoke_swirl_far"] as Array, ft),
			"swirl_f": _rand_pair(_rng, c["smoke_swirl_f"] as Array),
			"lit": _rand_pair(_rng, c["smoke_lit"] as Array),
			"g": _rng.randf(),
			"alpha": _rand_pair(_rng, c["smoke_alpha"] as Array),
		})
	_mm_a = _make_mm(cnt, mat_s)
	_tick_poison()


func _tick_poison() -> void:
	if _mm_a == null:
		return
	var c: Dictionary = _cfg
	var env_a: Array = c["smoke_env"] as Array
	var db: Array = c["smoke_drift_bias"] as Array
	var asp: Array = c["smoke_aspect"] as Array
	var mm: MultiMesh = _mm_a.multimesh
	for i: int in _seeds_a.size():
		var s: Dictionary = _seeds_a[i]
		var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
		var env: float = smoothstep(UNIT_ZERO, float(env_a[0]), age) * (UNIT_ONE - smoothstep(float(env_a[1]), UNIT_ONE, age))
		var ph: float = float(s["phase"]) * TAU
		var drift_b: float = float(db[0]) + float(db[1]) * age
		var px: float = float(s["x"]) + sin(_t * float(s["swirl_f"]) + ph) * float(s["swirl_a"]) * drift_b
		var py: float = float(s["y0"]) + pow(age, float(c["smoke_rise_pow"])) * float(s["rise"])
		var pz: float = float(s["z"]) + cos(_t * float(s["swirl_f"]) * float(c["smoke_drift_z_freq"]) + ph) * float(s["swirl_a"]) * float(c["smoke_drift_z_mul"]) * drift_b
		var sz: float = lerpf(float(s["sz0"]), float(s["sz1"]), pow(age, float(c["smoke_sz_pow"])))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz * float(asp[0]), sz * float(asp[1]), UNIT_ONE)), Vector3(px, py, pz)))
		mm.set_instance_color(i, Color(float(s["lit"]) * (UNIT_ONE - age * float(c["smoke_lit_fade"])), float(s["g"]), UNIT_ZERO, float(s["alpha"]) * env))


# ==============================================================================
# 2) BETÄUBT Fassung B (STUN, v3: nichts über dem Kopf, Nachzieh-Schleier + Taumeln)
# ==============================================================================
func _stun_anchors_world() -> Dictionary:
	var c: Dictionary = _cfg
	var hfb_a: Array = (c["head_fb_quad"] if quad_body else c["head_fb_biped"]) as Array
	var nfb_a: Array = (c["neck_fb_quad"] if quad_body else c["neck_fb_biped"]) as Array
	var head_fb := Vector3(float(hfb_a[0]), body_h * float(hfb_a[1]), body_len * float(hfb_a[2]))
	var neck_fb := Vector3(float(nfb_a[0]), body_h * float(nfb_a[1]), body_len * float(nfb_a[2]) if quad_body else float(nfb_a[2]))
	var head_w: Vector3 = _bone_world(_b_head, head_fb)
	var neck_w: Vector3 = _bone_world(_b_neck, neck_fb)
	var basis: Basis = _fig_ref.global_transform.basis if (_fig_ref != null and is_instance_valid(_fig_ref)) else Basis.IDENTITY
	var fwd_v: Vector3 = (basis * Vector3(UNIT_ZERO, UNIT_ZERO, UNIT_ONE)).normalized()
	var cam_right: Vector3 = (basis * Vector3(UNIT_ONE, UNIT_ZERO, UNIT_ZERO)).normalized()
	if _cam_ref != null and is_instance_valid(_cam_ref):
		cam_right = _cam_ref.global_transform.basis.x.normalized()
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	var temple_w: float = float(_pick_idx(c["temple_w"] as Array, quad_body)) * sc
	var back_off: float = float(_pick_idx(c["back_off"] as Array, quad_body)) * sc
	var cap_y: float = head_w.y + float(_pick_idx(c["cap_y_off"] as Array, quad_body))
	var down_bias: Vector3 = Vector3(UNIT_ZERO, float(c["down_bias_y"]) * sc, UNIT_ZERO) - fwd_v * (float(_pick_idx(c["down_bias_fwd"] as Array, quad_body)) * sc)
	var anchors: Array[Dictionary] = []
	for sd_v: Variant in c["strands"] as Array:
		var sd: Dictionary = sd_v as Dictionary
		var p0: Vector3
		if String(sd["src"]) == "head":
			p0 = head_w + cam_right * (temple_w * float(sd["right_sign"])) - fwd_v * back_off + Vector3(UNIT_ZERO, float(sd["y_off"]), UNIT_ZERO)
		else:
			p0 = neck_w - fwd_v * (float(sd.get("back_mul", UNIT_ZERO)) * sc) + Vector3(UNIT_ZERO, float(sd["y_off"]), UNIT_ZERO)
		var dr: Vector3 = down_bias * float(sd.get("drift_mul", UNIT_ONE)) + Vector3(UNIT_ZERO, float(sd.get("drift_y", UNIT_ZERO)), UNIT_ZERO) + fwd_v * float(sd.get("drift_fwd", UNIT_ZERO))
		anchors.append({
			"p": p0,
			"drift": dr,
			"w0": float(_pick_idx(sd["w0"] as Array, quad_body)) * sc,
			"w1": float(_pick_idx(sd["w1"] as Array, quad_body)) * sc,
			"max_y": cap_y + float(sd["max_y_off"]),
		})
	return {"head_w": head_w, "cap_y": cap_y, "anchors": anchors}


func _build_stun_trail() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var mat_tr: ShaderMaterial = _shader_mat("trail")
	mat_tr.set_shader_parameter("seed_offset", _rng.randf() * float(c["trail_seed_span"]))
	mat_tr.set_shader_parameter("staerke", _lerp_pair(c["trail_staerke"] as Array, ft))
	mat_tr.set_shader_parameter("deckung", float(c["trail_deckung"]))
	_mats.append(mat_tr)

	_strands.clear()
	var info: Dictionary = _stun_anchors_world()
	_head_prev_w = info["head_w"] as Vector3
	var anchors: Array = info["anchors"] as Array
	var segs: int = int(c["trail_segs"])
	var init_step: float = float(c["trail_init_step"])
	for si: int in anchors.size():
		var a: Dictionary = anchors[si] as Dictionary
		var pts: Array[Vector3] = []
		var p0: Vector3 = a["p"] as Vector3
		var dr: Vector3 = a["drift"] as Vector3
		for k: int in segs:
			pts.append(p0 + dr * (float(k) * init_step))
		_strands.append({
			"pts": pts,
			"lw": float(si) / float(maxi(anchors.size() - 1, 1)),
			"w0": float(a["w0"]),
			"w1": float(a["w1"]),
		})
	var idx_st := PackedInt32Array()
	idx_st.resize(_strands.size() * maxi(segs - 1, 0) * 6)
	var ipos: int = 0
	for si: int in _strands.size():
		var base_v: int = si * segs * 2
		for k: int in segs - 1:
			var v0: int = base_v + k * 2
			idx_st[ipos] = v0; ipos += 1
			idx_st[ipos] = v0 + 1; ipos += 1
			idx_st[ipos] = v0 + 3; ipos += 1
			idx_st[ipos] = v0; ipos += 1
			idx_st[ipos] = v0 + 3; ipos += 1
			idx_st[ipos] = v0 + 2; ipos += 1
	_trail_buf = _make_strip_buf(_strands.size() * segs * 2, idx_st)
	_trail_mi = _no_shadow_mesh(_trail_buf["mesh"] as ArrayMesh, mat_tr)
	add_child(_trail_mi)
	_trail_inited = true

	var mat_d: ShaderMaterial = _shader_mat("nebel")
	mat_d.set_shader_parameter("dichte", _lerp_pair(c["dust_dichte"] as Array, ft))
	_mats.append(mat_d)
	var d_cnt: int = int(c["dust_count"])
	_dust_slots.clear()
	var lit_a: Array = c["dust_lit"] as Array
	var al_a: Array = c["dust_alpha"] as Array
	var ds_start: int = int(c["dust_slot_start"])
	var ds_step: int = int(c["dust_slot_step"])
	var per_strand: int = maxi(1, d_cnt / maxi(anchors.size(), 1))
	for i: int in d_cnt:
		var si: int = i % maxi(anchors.size(), 1)
		var ji: int = i / maxi(anchors.size(), 1)
		var uf: float = float(ji) / float(maxi(per_strand - 1, 1))
		_dust_slots.append({
			"si": si,
			"k": clampi(ds_start + ji * ds_step, 1, segs - 1),
			"sz": _lerp_pair(c["dust_sz"] as Array, uf) * _lerp_pair(c["dust_far"] as Array, ft) * (float(c["dust_quad_mul"]) if quad_body else UNIT_ONE),
			"ox": _rand_pair(_rng, c["dust_ox"] as Array),
			"oy": _rand_pair(_rng, c["dust_oy"] as Array),
			"oz": _rand_pair(_rng, c["dust_oz"] as Array),
			"lit": _rand_pair(_rng, lit_a) * (UNIT_ONE - uf * float(c["dust_lit_fade"])),
			"g": _rng.randf(),
			"alpha": _lerp_pair(al_a, uf),
			"ph": _rng.randf() * TAU,
		})
	_mm_a = _make_mm(d_cnt, mat_d)
	_tick_stun_trail(float(c["init_dt"]))


func _tick_stun_trail(dt: float) -> void:
	if not _trail_inited or _trail_buf.is_empty():
		return
	var c: Dictionary = _cfg
	var info: Dictionary = _stun_anchors_world()
	var head_w: Vector3 = info["head_w"] as Vector3
	var raw_vel: Vector3 = (head_w - _head_prev_w) / maxf(dt, MIN_DT)
	_head_prev_w = head_w
	_head_vel_w = _head_vel_w.lerp(raw_vel, clampf(dt * float(c["trail_vel_lerp"]), UNIT_ZERO, UNIT_ONE))
	var cap_y: float = float(info["cap_y"])
	var anchors: Array = info["anchors"] as Array
	var cam_w: Vector3 = _cam_ref.global_position if (_cam_ref != null and is_instance_valid(_cam_ref)) else (head_w + Vector3(UNIT_ZERO, UNIT_TWO, float((_allg["entfernung"] as Dictionary)["nah_m"])))
	var wake_mul: float = _lerp_pair(c["trail_wake_mul"] as Array, _far_t())
	var fl_amp: float = float(c["trail_flutter_amp"])
	var cap_pad: float = float(c["trail_cap_pad"])
	var hw_pow: float = float(c["trail_hw_pow"])

	var skip_mesh: bool = bool(_trail_buf["built"]) and fade <= _fade_done_eps
	var verts: PackedVector3Array = _trail_buf["verts"] as PackedVector3Array
	var uvs: PackedVector2Array = _trail_buf["uvs"] as PackedVector2Array
	var cols: PackedColorArray = _trail_buf["cols"] as PackedColorArray
	var vpos: int = 0
	for si: int in _strands.size():
		var st_d: Dictionary = _strands[si]
		var a: Dictionary = anchors[si] as Dictionary
		var pts: Array[Vector3] = st_d["pts"] as Array[Vector3]
		var dr: Vector3 = a["drift"] as Vector3
		var max_y: float = float(a["max_y"])
		for k: int in range(pts.size() - 1, 0, -1):
			var u: float = float(k) / float(maxi(pts.size() - 1, 1))
			var vel_lag: Vector3 = -_head_vel_w * (dt * wake_mul * (float(c["trail_lag_base"]) + float(c["trail_lag_u"]) * u))
			var flutter := Vector3(
				sin(_t * float(c["trail_flutter_fx"]) + float(si) * float(c["trail_flutter_px"]) + u * float(c["trail_flutter_ux"])) * fl_amp * u,
				float(c["trail_flutter_drop"]) * u,
				cos(_t * float(c["trail_flutter_fz"]) + float(si) * float(c["trail_flutter_pz"]) + u * float(c["trail_flutter_uz"])) * fl_amp * u
			)
			var p_new: Vector3 = pts[k - 1] + dr * float(c["trail_drift_mul"]) + vel_lag + flutter
			p_new.y = minf(p_new.y, minf(max_y, cap_y - cap_pad))
			pts[k] = p_new
		pts[0] = a["p"] as Vector3

		if not skip_mesh:
			var col := Color(float(st_d["lw"]), UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
			var w0: float = float(st_d["w0"])
			var w1: float = float(st_d["w1"])
			for k: int in pts.size():
				var u: float = float(k) / float(maxi(pts.size() - 1, 1))
				var p_cur: Vector3 = pts[k]
				var tan_v: Vector3 = pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]
				tan_v = Vector3(UNIT_ZERO, -UNIT_ONE, UNIT_ZERO) if tan_v.length_squared() < EPS_SQ else tan_v.normalized()
				var to_cam: Vector3 = (cam_w - p_cur).normalized()
				var side: Vector3 = tan_v.cross(to_cam)
				side = Vector3.RIGHT if side.length_squared() < EPS_SQ else side.normalized()
				var hw: float = lerpf(w0, w1, pow(u, hw_pow)) * UNIT_HALF
				verts[vpos] = to_local(p_cur - side * hw)
				uvs[vpos] = Vector2(u, UNIT_ZERO)
				cols[vpos] = col
				vpos += 1
				verts[vpos] = to_local(p_cur + side * hw)
				uvs[vpos] = Vector2(u, UNIT_ONE)
				cols[vpos] = col
				vpos += 1
	if not skip_mesh:
		_trail_buf["verts"] = verts
		_trail_buf["uvs"] = uvs
		_trail_buf["cols"] = cols
		_commit_strip_buf(_trail_buf)

	if _mm_a != null:
		var d_cap: float = float(c["dust_cap_pad"])
		var d_asp: Array = c["dust_aspect"] as Array
		var mm: MultiMesh = _mm_a.multimesh
		for di: int in _dust_slots.size():
			var ds: Dictionary = _dust_slots[di]
			var pts_d: Array[Vector3] = _strands[int(ds["si"])]["pts"] as Array[Vector3]
			var pw: Vector3 = pts_d[int(ds["k"])] + Vector3(float(ds["ox"]), float(ds["oy"]), float(ds["oz"]))
			pw.y = minf(pw.y, cap_y - d_cap)
			var sz: float = float(ds["sz"]) * (float(c["dust_pulse_base"]) + float(c["dust_pulse_amp"]) * sin(_t * float(c["dust_pulse_freq"]) + float(ds["ph"])))
			mm.set_instance_transform(di, Transform3D(Basis.from_scale(Vector3(sz * float(d_asp[0]), sz * float(d_asp[1]), UNIT_ONE)), to_local(pw)))
			mm.set_instance_color(di, Color(float(ds["lit"]), float(ds["g"]), UNIT_ZERO, float(ds["alpha"])))


# ==============================================================================
# 3) BRENNEND (BURN, v3)
# ==============================================================================
func _build_burn() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	var dens: float = _lerp_pair(c["dens_far"] as Array, ft)

	var mat_g: ShaderMaterial = _shader_mat("dunst")
	mat_g.set_shader_parameter("seed_offset", _rng.randf() * float(c["ground_seed_span"]))
	mat_g.set_shader_parameter("intensity", _lerp_pair(c["ground_int"] as Array, ft))
	_mats.append(mat_g)
	var rx: float = body_r * float(_pick_idx(c["ground_rx_mul"] as Array, quad_body)) * _lerp_pair(c["ground_rx_far"] as Array, ft)
	var rz: float = (body_len * float(c["ground_rz_quad_len_mul"]) if quad_body else body_r * float(c["ground_rz_biped_mul"])) * _lerp_pair(c["ground_rz_far"] as Array, ft)
	var qmul: float = float(c["ground_quad_mul"])
	var mi_g: MeshInstance3D = _no_shadow_mesh(_make_quad(Vector2(rx * qmul, rz * qmul)), mat_g)
	mi_g.rotation_degrees = Vector3(-90.0, UNIT_ZERO, UNIT_ZERO)
	mi_g.position = Vector3(UNIT_ZERO, float(c["ground_y"]), center_z)
	add_child(mi_g)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var band_cnt: int = int(c["band_count"])
	var u_segs: int = int(c["band_u_segs"])
	var v_segs: int = int(c["band_v_segs"])
	var z_sc: float = (body_len * float(c["band_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	var b_h_arr: Array = (c["band_h_quad"] if quad_body else c["band_h_biped"]) as Array
	var b_hw_arr: Array = (c["band_hw_quad"] if quad_body else c["band_hw_biped"]) as Array
	var b_wl: Array = c["band_w_lerp"] as Array
	for bi: int in band_cnt:
		var ang: float = float(bi) * TAU / float(band_cnt) + _rng.randf_range(-float(c["band_ang_jitter"]), float(c["band_ang_jitter"]))
		var r_b: float = body_r * _rand_pair(_rng, c["band_r"] as Array) * _lerp_pair(c["band_r_far"] as Array, ft)
		var y0: float = body_h * _rand_pair(_rng, (c["band_y0_low"] if bi < int(c["band_low_count"]) else c["band_y0_high"]) as Array)
		var h_t: float = body_h * _rand_pair(_rng, b_h_arr) * _lerp_pair(c["band_h_far"] as Array, ft)
		var hw: float = body_r * _rand_pair(_rng, b_hw_arr) * sc
		var col := Color(float(bi) / float(maxi(band_cnt - 1, 1)), UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		var lean: float = _rand_pair(_rng, c["band_lean"] as Array)
		for iu: int in u_segs:
			var u0: float = float(iu) / float(u_segs)
			var u1: float = float(iu + 1) / float(u_segs)
			var a0: float = ang + u0 * lean
			var a1: float = ang + u1 * lean
			var c0 := Vector3(cos(a0) * r_b * lerpf(UNIT_ONE, float(c["band_r_top_mul"]), u0), y0 + u0 * h_t, center_z + sin(a0) * r_b * z_sc)
			var c1 := Vector3(cos(a1) * r_b * lerpf(UNIT_ONE, float(c["band_r_top_mul"]), u1), y0 + u1 * h_t, center_z + sin(a1) * r_b * z_sc)
			var t0: Vector3 = Vector3(-sin(a0), UNIT_ZERO, cos(a0) * z_sc).normalized()
			var t1: Vector3 = Vector3(-sin(a1), UNIT_ZERO, cos(a1) * z_sc).normalized()
			var nrm: Vector3 = Vector3(cos(ang), float(c["band_nrm_y"]), sin(ang)).normalized()
			var w0: float = hw * _lerp_pair(b_wl, u0 * u0)
			var w1: float = hw * _lerp_pair(b_wl, u1 * u1)
			for iv: int in v_segs:
				var v0: float = float(iv) / float(v_segs)
				var v1: float = float(iv + 1) / float(v_segs)
				_add_quad(st, c0 + t0 * ((v0 * UNIT_TWO - UNIT_ONE) * w0), c0 + t0 * ((v1 * UNIT_TWO - UNIT_ONE) * w0), c1 + t1 * ((v1 * UNIT_TWO - UNIT_ONE) * w1), c1 + t1 * ((v0 * UNIT_TWO - UNIT_ONE) * w1), u0, v0, u1, v1, nrm, col)
	var mat_b: ShaderMaterial = _shader_mat("band")
	mat_b.set_shader_parameter("seed_offset", _rng.randf() * float(c["band_seed_span"]))
	mat_b.set_shader_parameter("staerke", float(c["band_staerke"]) * dens)
	mat_b.set_shader_parameter("deckung", float(c["band_deckung"]))
	_mats.append(mat_b)
	add_child(_no_shadow_mesh(st.commit(), mat_b))

	var s_cnt: int = int(_pick_idx(c["smoke_count"] as Array, quad_body))
	var mat_s: ShaderMaterial = _shader_mat("rauch")
	mat_s.set_shader_parameter("dichte", _lerp_pair(c["smoke_dichte"] as Array, ft))
	_mats.append(mat_s)
	_seeds_a.clear()
	var s_rise_arr: Array = (c["smoke_rise_quad"] if quad_body else c["smoke_rise_biped"]) as Array
	var s_pj: float = float(c["smoke_phase_jitter"])
	for i: int in s_cnt:
		var ang: float = _rng.randf() * TAU
		var rr: float = body_r * _rand_pair(_rng, c["smoke_rr"] as Array)
		_seeds_a.append({
			"phase": float(i) / float(s_cnt) + _rng.randf_range(-s_pj, s_pj),
			"speed": _rand_pair(_rng, c["smoke_speed"] as Array),
			"x": cos(ang) * rr,
			"z": center_z + (_rng.randf_range(-body_len * float(c["smoke_z_quad_frac"]), body_len * float(c["smoke_z_quad_frac"])) if quad_body else sin(ang) * rr),
			"y0": body_h * _rand_pair(_rng, c["smoke_y0"] as Array),
			"rise": body_h * _rand_pair(_rng, s_rise_arr),
			"sz0": body_r * _rand_pair(_rng, c["smoke_sz0"] as Array) * sc,
			"sz1": body_r * _rand_pair(_rng, c["smoke_sz1"] as Array) * sc,
			"swirl_a": _rand_pair(_rng, c["smoke_swirl_a"] as Array) * sc,
			"swirl_f": _rand_pair(_rng, c["smoke_swirl_f"] as Array),
			"lit": _rand_pair(_rng, c["smoke_lit"] as Array),
			"g": _rng.randf(),
			"alpha": _rand_pair(_rng, c["smoke_alpha"] as Array),
		})
	_mm_a = _make_mm(s_cnt, mat_s)

	var f_cnt: int = int(_pick_idx(c["spark_count"] as Array, quad_body))
	var mat_f: ShaderMaterial = _shader_mat("funken")
	mat_f.set_shader_parameter("brightness", float(c["spark_brightness"]))
	mat_f.set_shader_parameter("deckung", float(c["spark_deckung"]))
	_mats.append(mat_f)
	_seeds_b.clear()
	for i: int in f_cnt:
		var ang: float = _rng.randf() * TAU
		var rr: float = body_r * _rand_pair(_rng, c["spark_rr"] as Array)
		_seeds_b.append({
			"phase": _rng.randf(),
			"speed": _rand_pair(_rng, c["spark_speed"] as Array),
			"x": cos(ang) * rr,
			"z": center_z + (_rng.randf_range(-body_len * float(c["spark_z_quad_frac"]), body_len * float(c["spark_z_quad_frac"])) if quad_body else sin(ang) * rr),
			"y0": body_h * _rand_pair(_rng, c["spark_y0"] as Array),
			"rise": body_h * _rand_pair(_rng, c["spark_rise"] as Array),
			"sz": _rand_pair(_rng, c["spark_sz"] as Array) * sc,
			"swirl_f": _rand_pair(_rng, c["spark_swirl_f"] as Array),
			"hot": _rng.randf(),
		})
	_mm_b = _make_mm(f_cnt, mat_f)
	_tick_burn()


func _tick_burn() -> void:
	var c: Dictionary = _cfg
	if _mm_a != null:
		var se: Array = c["smoke_env"] as Array
		var sdb: Array = c["smoke_drift_bias"] as Array
		var sasp: Array = c["smoke_aspect"] as Array
		var mm: MultiMesh = _mm_a.multimesh
		for i: int in _seeds_a.size():
			var s: Dictionary = _seeds_a[i]
			var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
			var env: float = smoothstep(UNIT_ZERO, float(se[0]), age) * (UNIT_ONE - smoothstep(float(se[1]), UNIT_ONE, age))
			var ph: float = float(s["phase"]) * TAU
			var db: float = float(sdb[0]) + float(sdb[1]) * age
			var px: float = float(s["x"]) + sin(_t * float(s["swirl_f"]) + ph) * float(s["swirl_a"]) * db
			var py: float = float(s["y0"]) + pow(age, float(c["smoke_rise_pow"])) * float(s["rise"])
			var pz: float = float(s["z"]) + cos(_t * float(s["swirl_f"]) * float(c["smoke_drift_z_freq"]) + ph) * float(s["swirl_a"]) * float(c["smoke_drift_z_mul"]) * db
			var sz: float = lerpf(float(s["sz0"]), float(s["sz1"]), pow(age, float(c["smoke_sz_pow"])))
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz * float(sasp[0]), sz * float(sasp[1]), UNIT_ONE)), Vector3(px, py, pz)))
			mm.set_instance_color(i, Color(float(s["lit"]) * (UNIT_ONE - age * float(c["smoke_lit_fade"])), float(s["g"]), UNIT_ZERO, float(s["alpha"]) * env))
	if _mm_b != null:
		var fe: Array = c["spark_env"] as Array
		var fb: Array = c["spark_swirl_bias"] as Array
		var fasp: Array = c["spark_aspect"] as Array
		var c_cool: Color = _col3(c["spark_col_cool"] as Array)
		var c_hot: Color = _col3(c["spark_col_hot"] as Array)
		var amp: float = float(c["spark_swirl_amp"])
		var mm_f: MultiMesh = _mm_b.multimesh
		for i: int in _seeds_b.size():
			var s: Dictionary = _seeds_b[i]
			var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
			var env: float = smoothstep(UNIT_ZERO, float(fe[0]), age) * (UNIT_ONE - smoothstep(float(fe[1]), UNIT_ONE, age))
			var ph: float = float(s["phase"])
			var drift: float = float(fb[0]) + (float(fb[1]) - float(fb[0])) * age
			var px: float = float(s["x"]) + sin(_t * float(s["swirl_f"]) + ph * float(c["spark_phase_x_mul"])) * amp * drift
			var py: float = float(s["y0"]) + age * float(s["rise"])
			var pz: float = float(s["z"]) + cos(_t * float(s["swirl_f"]) * float(c["spark_swirl_z_freq"]) + ph * float(c["spark_phase_z_mul"])) * amp * drift
			var sz: float = float(s["sz"]) * (UNIT_ONE - float(c["spark_sz_shrink"]) * age)
			mm_f.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz * float(fasp[0]), sz * float(fasp[1]), UNIT_ONE)), Vector3(px, py, pz)))
			var col: Color = c_cool.lerp(c_hot, float(s["hot"]))
			col.a = env * float(c["spark_alpha"])
			mm_f.set_instance_color(i, col)


# ==============================================================================
# 4) BLUTEND (BLEED, v3 — respektiert blood_level)
# ==============================================================================
func _build_bleed() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	var bl_mul: float = UNIT_ONE if blood_level >= 2 else float(_allg["blut_stufe_1_mul"])
	_bleed_spread = float(c["spread_start"])

	_stain_mat = _shader_mat("boden")
	_stain_mat.set_shader_parameter("seed_offset", _rng.randf() * float(c["ground_seed_span"]))
	_stain_mat.set_shader_parameter("intensity", _lerp_pair(c["ground_int"] as Array, ft) * bl_mul)
	_stain_mat.set_shader_parameter("spread", _bleed_spread)
	_mats.append(_stain_mat)
	var rx: float = body_r * float(_pick_idx(c["ground_rx_mul"] as Array, quad_body)) * _lerp_pair(c["ground_rx_far"] as Array, ft)
	var rz: float = (body_len * float(c["ground_rz_quad_len_mul"]) if quad_body else body_r * float(c["ground_rz_biped_mul"])) * _lerp_pair(c["ground_rz_far"] as Array, ft)
	var qmul: float = float(c["ground_quad_mul"])
	var mi_st: MeshInstance3D = _no_shadow_mesh(_make_quad(Vector2(rx * qmul, rz * qmul)), _stain_mat)
	mi_st.rotation_degrees = Vector3(-90.0, _rng.randf_range(UNIT_ZERO, float(c["ground_rot_max_deg"])), UNIT_ZERO)
	mi_st.position = Vector3(UNIT_ZERO, float(c["ground_y"]), center_z)
	add_child(mi_st)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w_cnt: int = int(_pick_idx(c["streak_count"] as Array, quad_body))
	var z_arr: Array = (c["streak_z_quad"] if quad_body else c["streak_z_biped"]) as Array
	var xe_a: Array = c["streak_x_even"] as Array
	var segs: int = int(c["streak_segs"])
	var s_out: float = float(c["streak_out"])
	var y_bot: float = float(c["streak_y_bot"])
	for bi: int in w_cnt:
		var z_off: float = center_z + (body_len * _rand_pair(_rng, z_arr) if quad_body else _rand_pair(_rng, z_arr))
		var x_off: float = body_r * (float(xe_a[0]) + float(bi) * float(xe_a[1])) if bi % 2 == 0 else body_r * float(c["streak_x_odd"])
		var y_top: float = body_h * _rand_pair(_rng, c["streak_y_top"] as Array)
		var hw: float = body_r * _rand_pair(_rng, c["streak_hw"] as Array) * sc
		var col := Color(float(bi) / float(maxi(w_cnt - 1, 1)), UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		var side: Vector3 = Vector3.BACK if quad_body else Vector3.RIGHT
		var nrm: Vector3 = Vector3(signf(x_off), float(c["streak_nrm_y"]), UNIT_ZERO).normalized()
		for iu: int in segs:
			var u0: float = float(iu) / float(segs)
			var u1: float = float(iu + 1) / float(segs)
			var p0 := Vector3(x_off + u0 * s_out * signf(x_off), lerpf(y_top, y_bot, u0), z_off)
			var p1 := Vector3(x_off + u1 * s_out * signf(x_off), lerpf(y_top, y_bot, u1), z_off)
			_add_quad(st, p0 - side * hw, p0 + side * hw, p1 + side * hw, p1 - side * hw, u0, UNIT_ZERO, u1, UNIT_ONE, nrm, col)
	var mat_sc: ShaderMaterial = _shader_mat("schliere")
	mat_sc.set_shader_parameter("seed_offset", _rng.randf() * float(c["ground_seed_span"]))
	mat_sc.set_shader_parameter("staerke", _lerp_pair(c["streak_staerke"] as Array, ft) * bl_mul)
	_mats.append(mat_sc)
	add_child(_no_shadow_mesh(st.commit(), mat_sc))

	var d_cnt: int = int(round(float(_pick_idx(c["drop_count"] as Array, quad_body)) * bl_mul))
	var mat_d: ShaderMaterial = _shader_mat("tropfen")
	mat_d.set_shader_parameter("dichte", _lerp_pair(c["drop_dichte"] as Array, ft))
	_mats.append(mat_d)
	var wounds_raw: Array = (c["wounds_quad"] if quad_body else c["wounds_biped"]) as Array
	var wounds: Array[Vector3] = []
	for wr_v: Variant in wounds_raw:
		var wr: Array = wr_v as Array
		var z_val: float = (center_z + body_len * float(wr[2])) if quad_body else float(wr[2])
		wounds.append(Vector3(body_r * float(wr[0]), body_h * float(wr[1]), z_val))
	_seeds_a.clear()
	var pj: float = float(c["drop_phase_jitter"])
	for i: int in d_cnt:
		var wp: Vector3 = wounds[i % wounds.size()]
		var out_sgn: float = signf(wp.x) if absf(wp.x) > float(c["drop_out_eps"]) else UNIT_ONE
		_seeds_a.append({
			"phase": float(i) / float(maxi(d_cnt, 1)) + _rng.randf_range(-pj, pj),
			"speed": _rand_pair(_rng, c["drop_speed"] as Array),
			"x0": wp.x + _rand_pair(_rng, c["drop_jx"] as Array),
			"y0": wp.y + _rand_pair(_rng, c["drop_jy"] as Array),
			"z0": wp.z + _rand_pair(_rng, c["drop_jz"] as Array),
			"vx": out_sgn * _rand_pair(_rng, c["drop_vx"] as Array) * sc,
			"vz": _rand_pair(_rng, c["drop_vz"] as Array) * sc,
			"w": _rand_pair(_rng, c["drop_w"] as Array) * sc,
			"h": _rand_pair(_rng, c["drop_h"] as Array) * sc,
			"lit": _rand_pair(_rng, c["drop_lit"] as Array),
			"g": _rng.randf(),
			"alpha": _rand_pair(_rng, c["drop_alpha"] as Array),
		})
	_mm_a = _make_mm(d_cnt, mat_d)
	_tick_bleed(UNIT_ZERO)


func _tick_bleed(dt: float) -> void:
	var c: Dictionary = _cfg
	if _target_fade > UNIT_ZERO:
		_bleed_spread = minf(_bleed_spread + dt * float(c["spread_rate"]), UNIT_ONE)
	if _stain_mat != null:
		_stain_mat.set_shader_parameter("spread", _bleed_spread)
	if _mm_a == null:
		return
	var env_a: Array = c["drop_env"] as Array
	var st_a: Array = c["drop_stretch"] as Array
	var min_y: float = float(c["drop_min_y"])
	var fall_pad: float = float(c["drop_fall_pad"])
	var mm: MultiMesh = _mm_a.multimesh
	for i: int in _seeds_a.size():
		var s: Dictionary = _seeds_a[i]
		var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
		var y0: float = float(s["y0"])
		var py: float = maxf(min_y, y0 - age * age * (y0 + fall_pad))
		var px: float = float(s["x0"]) + float(s["vx"]) * age
		var pz: float = float(s["z0"]) + float(s["vz"]) * age
		var w: float = float(s["w"])
		var h: float = float(s["h"]) * _lerp_pair(st_a, age)
		var env: float = smoothstep(UNIT_ZERO, float(env_a[0]), age) * (UNIT_ONE - smoothstep(float(env_a[1]), UNIT_ONE, age))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(w, h, UNIT_ONE)), Vector3(px, py, pz)))
		mm.set_instance_color(i, Color(float(s["lit"]), float(s["g"]), UNIT_ZERO, float(s["alpha"]) * env))


# ==============================================================================
# 5) VERLANGSAMT (SLOW, v3 — am fernen Gegner deutlich kräftiger!)
# ==============================================================================
func _build_slow() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	var rx: float = body_r * float(_pick_idx(c["ground_rx_mul"] as Array, quad_body)) * _lerp_pair(c["ground_rx_far"] as Array, ft)
	var rz: float = (body_len * float(c["ground_rz_quad_len_mul"]) if quad_body else body_r * float(c["ground_rz_biped_mul"])) * _lerp_pair(c["ground_rz_far"] as Array, ft)

	var layers: int = int(c["ground_layers"])
	var g_y: Array = c["ground_y"] as Array
	var g_int_base: float = float(c["ground_int_base"])
	var g_int_step: float = float(c["ground_int_step"])
	var g_int_far: float = _lerp_pair(c["ground_int_far"] as Array, ft)
	var g_ma: float = _lerp_pair(c["ground_max_alpha"] as Array, ft)
	for li: int in layers:
		var mat: ShaderMaterial = _shader_mat("boden")
		mat.set_shader_parameter("seed_offset", _rng.randf() * float(c["ground_seed_span"]) + float(li) * float(c["ground_seed_step"]))
		mat.set_shader_parameter("intensity", (g_int_base - float(li) * g_int_step) * g_int_far)
		mat.set_shader_parameter("max_alpha", g_ma)
		_mats.append(mat)
		var qsz: float = float(c["ground_quad_base"]) + float(li) * float(c["ground_quad_step"])
		var mi: MeshInstance3D = _no_shadow_mesh(_make_quad(Vector2(rx * qsz, rz * qsz)), mat)
		mi.rotation_degrees = Vector3(-90.0, float(li) * float(c["ground_yaw_step_deg"]), UNIT_ZERO)
		mi.position = Vector3(UNIT_ZERO, float(g_y[0]) + float(li) * float(g_y[1]), center_z)
		add_child(mi)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var band_cnt: int = int(c["band_count"])
	var segs: int = int(c["band_segs"])
	var b_r_arr: Array = (c["band_r_quad"] if quad_body else c["band_r_biped"]) as Array
	var z_sc: float = (body_len * float(c["band_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	var b_y: Array = c["band_y"] as Array
	var b_h: Array = c["band_h"] as Array
	var b_h_far: float = _lerp_pair(c["band_h_far_mul"] as Array, ft)
	for bi: int in band_cnt:
		var yaw0: float = float(bi) * TAU / float(band_cnt) + _rng.randf_range(-float(c["band_ang_jitter"]), float(c["band_ang_jitter"]))
		var span: float = TAU * _rand_pair(_rng, c["band_span"] as Array)
		var r_b: float = body_r * _rand_pair(_rng, b_r_arr) * _lerp_pair(c["band_r_far"] as Array, ft)
		var frac: float = float(bi) / float(maxi(band_cnt, 1))
		var y_base: float = _lerp_pair(b_y, frac)
		var band_h: float = _lerp_pair(b_h, frac) * sc * b_h_far
		var col := Color(frac, UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		for iu: int in segs:
			var u0: float = float(iu) / float(segs)
			var u1: float = float(iu + 1) / float(segs)
			var a0: float = yaw0 + u0 * span
			var a1: float = yaw0 + u1 * span
			var p0 := Vector3(cos(a0) * r_b, y_base + sin(a0 * UNIT_TWO) * float(c["band_y_wave"]), center_z + sin(a0) * r_b * z_sc)
			var p1 := Vector3(cos(a1) * r_b, y_base + sin(a1 * UNIT_TWO) * float(c["band_y_wave"]), center_z + sin(a1) * r_b * z_sc)
			var nrm: Vector3 = Vector3(cos((a0 + a1) * UNIT_HALF), float(c["band_nrm_y"]), sin((a0 + a1) * UNIT_HALF)).normalized()
			var up_t0: Vector3 = (Vector3.UP * float(c["band_tilt_up"]) + Vector3(cos(a0), UNIT_ZERO, sin(a0)) * float(c["band_tilt_rad"])).normalized()
			var up_t1: Vector3 = (Vector3.UP * float(c["band_tilt_up"]) + Vector3(cos(a1), UNIT_ZERO, sin(a1)) * float(c["band_tilt_rad"])).normalized()
			_add_quad(st, p0 - up_t0 * band_h * UNIT_HALF, p0 + up_t0 * band_h * UNIT_HALF, p1 + up_t1 * band_h * UNIT_HALF, p1 - up_t1 * band_h * UNIT_HALF, u0, UNIT_ZERO, u1, UNIT_ONE, nrm, col)
	var mat_f: ShaderMaterial = _shader_mat("fessel")
	mat_f.set_shader_parameter("seed_offset", _rng.randf() * float(c["ground_seed_span"]))
	mat_f.set_shader_parameter("staerke", _lerp_pair(c["band_staerke"] as Array, ft))
	mat_f.set_shader_parameter("max_alpha", _lerp_pair(c["band_max_alpha"] as Array, ft))
	_mats.append(mat_f)
	add_child(_no_shadow_mesh(st.commit(), mat_f))

	var s_cnt: int = int(_pick_idx(c["smoke_count"] as Array, quad_body))
	var mat_s: ShaderMaterial = _shader_mat("rauch")
	mat_s.set_shader_parameter("dichte", _lerp_pair(c["smoke_dichte"] as Array, ft))
	mat_s.set_shader_parameter("max_alpha", _lerp_pair(c["smoke_max_alpha"] as Array, ft))
	_mats.append(mat_s)
	var rr_arr: Array = (c["smoke_rr_quad"] if quad_body else c["smoke_rr_biped"]) as Array
	var y0_far: float = _lerp_pair(c["smoke_y0_far_mul"] as Array, ft)
	var pj: float = float(c["smoke_phase_jitter"])
	_seeds_a.clear()
	for i: int in s_cnt:
		var ang: float = _rng.randf() * TAU
		var rr: float = body_r * _rand_pair(_rng, rr_arr) * _lerp_pair(c["smoke_rr_far"] as Array, ft)
		_seeds_a.append({
			"phase": float(i) / float(s_cnt) + _rng.randf_range(-pj, pj),
			"speed": _rand_pair(_rng, c["smoke_speed"] as Array),
			"ang": ang,
			"r0": rr * float(c["smoke_r0_mul"]),
			"r1": rr * float(c["smoke_r1_mul"]),
			"y0": _rand_pair(_rng, c["smoke_y0"] as Array) * (float(c["smoke_y0_quad_mul"]) if quad_body else UNIT_ONE) * y0_far,
			"y1": _rand_pair(_rng, c["smoke_y1"] as Array),
			"sz": body_r * _rand_pair(_rng, c["smoke_sz"] as Array) * sc,
			"lit": _rand_pair(_rng, c["smoke_lit"] as Array),
			"g": _rng.randf(),
			"alpha": _rand_pair(_rng, c["smoke_alpha"] as Array),
			"z_sc": (body_len * float(c["smoke_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE,
		})
	_mm_a = _make_mm(s_cnt, mat_s)
	_tick_slow()


func _tick_slow() -> void:
	if _mm_a == null:
		return
	var c: Dictionary = _cfg
	var env_a: Array = c["smoke_env"] as Array
	var asp: Array = c["smoke_aspect"] as Array
	var sz_l: Array = c["smoke_sz_lerp"] as Array
	var mm: MultiMesh = _mm_a.multimesh
	for i: int in _seeds_a.size():
		var s: Dictionary = _seeds_a[i]
		var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
		var env: float = smoothstep(UNIT_ZERO, float(env_a[0]), age) * (UNIT_ONE - smoothstep(float(env_a[1]), UNIT_ONE, age))
		var ang: float = float(s["ang"]) + sin(_t * float(c["smoke_sway_freq"]) + float(s["phase"]) * TAU) * float(c["smoke_sway_amp"])
		var rr: float = lerpf(float(s["r0"]), float(s["r1"]), age)
		var px: float = cos(ang) * rr
		var pz: float = center_z + sin(ang) * rr * float(s["z_sc"])
		var py: float = lerpf(float(s["y0"]), float(s["y1"]), pow(age, float(c["smoke_y_pow"])))
		var sz: float = float(s["sz"]) * _lerp_pair(sz_l, age)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz * float(asp[0]), sz * float(asp[1]), UNIT_ONE)), Vector3(px, py, pz)))
		mm.set_instance_color(i, Color(float(s["lit"]), float(s["g"]), UNIT_ZERO, float(s["alpha"]) * env))


# ==============================================================================
# 6) GESCHWÄCHT (WEAK, v4)
# ==============================================================================
func _build_weak() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var band_cnt: int = int(c["band_count"])
	var u_segs: int = int(c["band_u_segs"])
	var z_sc: float = (body_len * float(c["band_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	var rl: Array = c["band_r_lerp"] as Array
	var wl: Array = c["band_w_lerp"] as Array
	for bi: int in band_cnt:
		var ang: float = float(bi) * TAU / float(band_cnt) + _rng.randf_range(-float(c["band_ang_jitter"]), float(c["band_ang_jitter"]))
		var r_top: float = body_r * float(_pick_idx(c["band_r_top"] as Array, quad_body)) * _lerp_pair(c["band_r_far"] as Array, ft)
		var y_top: float = body_h * float(c["band_y_top"]) + _rng.randf_range(-float(c["band_y_jitter"]), float(c["band_y_jitter"]))
		var y_bot: float = body_h * _rand_pair(_rng, c["band_y_bot"] as Array)
		var hw: float = body_r * float(_pick_idx(c["band_hw"] as Array, quad_body)) * sc
		var col := Color(float(bi) / float(maxi(band_cnt - 1, 1)), UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		for iu: int in u_segs:
			var u0: float = float(iu) / float(u_segs)
			var u1: float = float(iu + 1) / float(u_segs)
			var r0: float = r_top * _lerp_pair(rl, u0)
			var r1: float = r_top * _lerp_pair(rl, u1)
			var p0 := Vector3(cos(ang) * r0, lerpf(y_top, y_bot, u0), center_z + sin(ang) * r0 * z_sc)
			var p1 := Vector3(cos(ang) * r1, lerpf(y_top, y_bot, u1), center_z + sin(ang) * r1 * z_sc)
			var tv: Vector3 = Vector3(-sin(ang), UNIT_ZERO, cos(ang) * z_sc).normalized()
			var nrm: Vector3 = Vector3(cos(ang), float(c["band_nrm_y"]), sin(ang)).normalized()
			_add_quad(st, p0 - tv * (hw * _lerp_pair(wl, u0)), p0 + tv * (hw * _lerp_pair(wl, u0)), p1 + tv * (hw * _lerp_pair(wl, u1)), p1 - tv * (hw * _lerp_pair(wl, u1)), u0, UNIT_ZERO, u1, UNIT_ONE, nrm, col)
	var mat_b: ShaderMaterial = _shader_mat("schleier")
	mat_b.set_shader_parameter("seed_offset", _rng.randf() * float(c["band_seed_span"]))
	mat_b.set_shader_parameter("staerke", _lerp_pair(c["band_staerke"] as Array, ft))
	_mats.append(mat_b)
	add_child(_no_shadow_mesh(st.commit(), mat_b))

	var s_cnt: int = int(_pick_idx(c["smoke_count"] as Array, quad_body))
	var mat_d: ShaderMaterial = _shader_mat("dunst")
	mat_d.set_shader_parameter("dichte", _lerp_pair(c["smoke_dichte"] as Array, ft))
	_mats.append(mat_d)
	var rr_arr: Array = (c["smoke_rr_quad"] if quad_body else c["smoke_rr_biped"]) as Array
	var pj: float = float(c["smoke_phase_jitter"])
	_seeds_a.clear()
	for i: int in s_cnt:
		var ang: float = _rng.randf() * TAU
		var rr: float = body_r * _rand_pair(_rng, rr_arr)
		_seeds_a.append({
			"phase": float(i) / float(s_cnt) + _rng.randf_range(-pj, pj),
			"speed": _rand_pair(_rng, c["smoke_speed"] as Array),
			"ang": ang,
			"r0": rr,
			"r1": rr * _rand_pair(_rng, c["smoke_r1_mul"] as Array),
			"y0": body_h * _rand_pair(_rng, c["smoke_y0"] as Array),
			"y1": body_h * _rand_pair(_rng, c["smoke_y1"] as Array),
			"sz0": body_r * _rand_pair(_rng, c["smoke_sz0"] as Array) * sc,
			"sz1": body_r * _rand_pair(_rng, c["smoke_sz1"] as Array) * sc,
			"lit": _rand_pair(_rng, c["smoke_lit"] as Array),
			"g": _rng.randf(),
			"alpha": _rand_pair(_rng, c["smoke_alpha"] as Array),
			"z_sc": z_sc,
		})
	_mm_a = _make_mm(s_cnt, mat_d)
	_tick_weak()


func _tick_weak() -> void:
	if _mm_a == null:
		return
	var c: Dictionary = _cfg
	var env_a: Array = c["smoke_env"] as Array
	var asp: Array = c["smoke_aspect"] as Array
	var mm: MultiMesh = _mm_a.multimesh
	for i: int in _seeds_a.size():
		var s: Dictionary = _seeds_a[i]
		var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
		var env: float = smoothstep(UNIT_ZERO, float(env_a[0]), age) * (UNIT_ONE - smoothstep(float(env_a[1]), UNIT_ONE, age))
		var ang: float = float(s["ang"]) + sin(_t * float(c["smoke_sway_freq"]) + float(s["phase"]) * TAU) * float(c["smoke_sway_amp"])
		var rr: float = lerpf(float(s["r0"]), float(s["r1"]), age)
		var py: float = lerpf(float(s["y0"]), float(s["y1"]), pow(age, float(c["smoke_y_pow"])))
		var sz: float = lerpf(float(s["sz0"]), float(s["sz1"]), age)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz * float(asp[0]), sz * float(asp[1]), UNIT_ONE)), Vector3(cos(ang) * rr, py, center_z + sin(ang) * rr * float(s["z_sc"]))))
		mm.set_instance_color(i, Color(float(s["lit"]) * (UNIT_ONE - age * float(c["smoke_lit_fade"])), float(s["g"]), UNIT_ZERO, float(s["alpha"]) * env))


# ==============================================================================
# 7) BETRUNKEN (DRUNK, v4)
# ==============================================================================
func _build_drunk() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var band_cnt: int = int(c["band_count"])
	var segs: int = int(c["band_segs"])
	var z_sc: float = (body_len * float(c["band_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	var b_y: Array = c["band_y"] as Array
	for bi: int in band_cnt:
		var yaw0: float = float(bi) * TAU / float(band_cnt) + _rng.randf_range(-float(c["band_ang_jitter"]), float(c["band_ang_jitter"]))
		var span: float = TAU * _rand_pair(_rng, c["band_span"] as Array)
		var r_b: float = body_r * float(_pick_idx(c["band_r"] as Array, quad_body)) * _lerp_pair(c["band_r_far"] as Array, ft)
		var y_base: float = body_h * _lerp_pair(b_y, float(bi) / float(maxi(band_cnt - 1, 1)))
		var band_h: float = body_r * _rand_pair(_rng, c["band_h"] as Array) * sc
		var col := Color(float(bi) / float(maxi(band_cnt, 1)), UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		for iu: int in segs:
			var u0: float = float(iu) / float(segs)
			var u1: float = float(iu + 1) / float(segs)
			var a0: float = yaw0 + u0 * span
			var a1: float = yaw0 + u1 * span
			var p0 := Vector3(cos(a0) * r_b, y_base + sin(a0 * UNIT_TWO) * float(c["band_y_wave"]), center_z + sin(a0) * r_b * z_sc)
			var p1 := Vector3(cos(a1) * r_b, y_base + sin(a1 * UNIT_TWO) * float(c["band_y_wave"]), center_z + sin(a1) * r_b * z_sc)
			var nrm: Vector3 = Vector3(cos((a0 + a1) * UNIT_HALF), float(c["band_nrm_y"]), sin((a0 + a1) * UNIT_HALF)).normalized()
			_add_quad(st, p0 - Vector3.UP * band_h * UNIT_HALF, p0 + Vector3.UP * band_h * UNIT_HALF, p1 + Vector3.UP * band_h * UNIT_HALF, p1 - Vector3.UP * band_h * UNIT_HALF, u0, UNIT_ZERO, u1, UNIT_ONE, nrm, col)
	var mat_b: ShaderMaterial = _shader_mat("schliere")
	mat_b.set_shader_parameter("seed_offset", _rng.randf() * float(c["band_seed_span"]))
	mat_b.set_shader_parameter("staerke", _lerp_pair(c["band_staerke"] as Array, ft))
	_mats.append(mat_b)
	add_child(_no_shadow_mesh(st.commit(), mat_b))

	var s_cnt: int = int(c["smoke_count"])
	var mat_d: ShaderMaterial = _shader_mat("dunst")
	mat_d.set_shader_parameter("dichte", _lerp_pair(c["smoke_dichte"] as Array, ft))
	_mats.append(mat_d)
	var pj: float = float(c["smoke_phase_jitter"])
	_seeds_a.clear()
	for i: int in s_cnt:
		_seeds_a.append({
			"phase": float(i) / float(s_cnt) + _rng.randf_range(-pj, pj),
			"speed": _rand_pair(_rng, c["smoke_speed"] as Array),
			"ang": _rng.randf() * TAU,
			"r": body_r * _rand_pair(_rng, c["smoke_rr"] as Array) * _lerp_pair(c["smoke_rr_far"] as Array, ft),
			"y": body_h * _rand_pair(_rng, c["smoke_y"] as Array),
			"sway": _rand_pair(_rng, c["smoke_sway"] as Array) * sc,
			"sz": body_r * _rand_pair(_rng, c["smoke_sz"] as Array) * sc,
			"lit": _rand_pair(_rng, c["smoke_lit"] as Array),
			"g": _rng.randf(),
			"alpha": _rand_pair(_rng, c["smoke_alpha"] as Array),
			"z_sc": z_sc,
		})
	_mm_a = _make_mm(s_cnt, mat_d)
	_tick_drunk()


func _tick_drunk() -> void:
	if _mm_a == null:
		return
	var c: Dictionary = _cfg
	var env_a: Array = c["smoke_env"] as Array
	var sz_l: Array = c["smoke_sz_lerp"] as Array
	var asp: Array = c["smoke_aspect"] as Array
	var cap_y: float = body_h * float(c["smoke_cap_y"])
	var mm: MultiMesh = _mm_a.multimesh
	for i: int in _seeds_a.size():
		var s: Dictionary = _seeds_a[i]
		var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
		var env: float = smoothstep(UNIT_ZERO, float(env_a[0]), age) * (UNIT_ONE - smoothstep(float(env_a[1]), UNIT_ONE, age))
		var t_w: float = _t * float(c["smoke_freq"]) + float(s["ang"])
		var rr: float = float(s["r"])
		var px: float = cos(float(s["ang"])) * rr + sin(t_w) * float(s["sway"])
		var pz: float = center_z + sin(float(s["ang"])) * rr * float(s["z_sc"]) + sin(t_w * UNIT_TWO) * float(s["sway"]) * float(c["smoke_z_sway_mul"])
		var py: float = minf(float(s["y"]) + sin(t_w * UNIT_TWO) * float(c["smoke_y_wave"]) + age * float(c["smoke_y_rise"]), cap_y)
		var sz: float = float(s["sz"]) * _lerp_pair(sz_l, age)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz * float(asp[0]), sz * float(asp[1]), UNIT_ONE)), Vector3(px, py, pz)))
		mm.set_instance_color(i, Color(float(s["lit"]), float(s["g"]), UNIT_ZERO, float(s["alpha"]) * env))


# ==============================================================================
# 8) GEBLENDET (BLIND — Fassung A Standard, 1-Zeilen-Umschaltung auf B in JSON!)
# ==============================================================================
func _capture_blind_rest() -> void:
	if _sk_ref == null or _b_head < 0 or _fig_ref == null or not is_instance_valid(_fig_ref):
		return
	var h_xf: Transform3D = _sk_ref.global_transform * _sk_ref.get_bone_global_pose(_b_head)
	_rest_head_basis = h_xf.basis.orthonormalized()
	_rest_fig_basis = _fig_ref.global_transform.basis.orthonormalized()
	_have_rest = true


func _blind_eye_frame() -> Dictionary:
	var c: Dictionary = _cfg
	if _sk_ref == null or _b_head < 0 or _fig_ref == null or not is_instance_valid(_fig_ref):
		var fb: Vector3 = _vec3(c["fallback_pos"] as Array)
		if _fig_ref != null and is_instance_valid(_fig_ref):
			fb = _fig_ref.global_transform * Vector3(UNIT_ZERO, body_h * float(c["eye_fallback_h_mul"]), UNIT_ZERO)
		return {"center": fb, "fwd": Vector3.BACK, "left": Vector3.RIGHT, "up": Vector3.UP}
	var h_xf: Transform3D = _sk_ref.global_transform * _sk_ref.get_bone_global_pose(_b_head)
	var h_cur_b: Basis = h_xf.basis.orthonormalized()
	if not _have_rest:
		_capture_blind_rest()
	var delta_b: Basis = h_cur_b * _rest_head_basis.inverse()
	var w_fwd: Vector3 = (delta_b * _rest_fig_basis.z).normalized()
	var w_left: Vector3 = (delta_b * _rest_fig_basis.x).normalized()
	var w_up: Vector3 = (delta_b * _rest_fig_basis.y).normalized()
	if quad_body:
		var kp: Vector3 = h_xf.origin
		var top_p: Vector3 = (_sk_ref.global_transform * _sk_ref.get_bone_global_pose(_b_head_top).origin) if _b_head_top >= 0 else kp + w_up * float(c["eye_quad_top_fb_m"])
		var jaw_p: Vector3 = (_sk_ref.global_transform * _sk_ref.get_bone_global_pose(_b_jaw).origin) if _b_jaw >= 0 else kp + w_fwd * float(c["eye_quad_jaw_fb_m"])
		var snout_dir: Vector3 = jaw_p - kp
		if snout_dir.length_squared() > EPS_VEC:
			w_fwd = snout_dir.normalized()
		var up_dir: Vector3 = top_p - kp
		if up_dir.length_squared() > EPS_VEC:
			w_up = (up_dir - w_fwd * up_dir.dot(w_fwd)).normalized()
		w_left = w_up.cross(w_fwd).normalized()
		return {"center": kp.lerp(top_p, float(c["eye_quad_lerp"])) + w_fwd * float(c["eye_quad_fwd_m"]), "fwd": w_fwd, "left": w_left, "up": w_up}
	return {"center": h_xf.origin + w_up * float(c["eye_biped_up_m"]) + w_fwd * float(c["eye_biped_fwd_m"]), "fwd": w_fwd, "left": w_left, "up": w_up}


func _reset_blind_trail() -> void:
	var c: Dictionary = _cfg
	var ef: Dictionary = _blind_eye_frame()
	var ctr: Vector3 = ef["center"] as Vector3
	var lf: Vector3 = ef["left"] as Vector3
	var up: Vector3 = ef["up"] as Vector3
	var fw: Vector3 = ef["fwd"] as Vector3
	var temple_w: float = float(_pick_idx(c["temple_init_w"] as Array, quad_body)) * _lerp_pair(c["temple_init_far"] as Array, _far_t())
	var back_m: float = float(c["anchor_back_m"])
	var tn: int = int(c["trail_n"])
	_blind_head_hist.clear()
	_blind_l_hist.clear()
	_blind_r_hist.clear()
	_blind_l_up.clear()
	_blind_r_up.clear()
	for _i: int in tn:
		_blind_head_hist.append(ctr)
		_blind_l_hist.append(ctr + lf * temple_w - fw * back_m)
		_blind_r_hist.append(ctr - lf * temple_w - fw * back_m)
		_blind_l_up.append(up)
		_blind_r_up.append(up)


func _make_blind_buf() -> Dictionary:
	var c: Dictionary = _cfg
	var tn: int = int(c["trail_n"])
	var f_segs: int = int(c["front_segs"])
	var strip_lens: Array[int] = [f_segs + 1, tn, tn]
	var total_v: int = 0
	var total_i: int = 0
	for sl: int in strip_lens:
		total_v += sl * 2
		total_i += maxi(sl - 1, 0) * 6
	var idx := PackedInt32Array()
	idx.resize(total_i)
	var v_base: int = 0
	var ipos: int = 0
	for sl: int in strip_lens:
		for i: int in sl - 1:
			var v0: int = v_base + i * 2
			idx[ipos] = v0; ipos += 1
			idx[ipos] = v0 + 1; ipos += 1
			idx[ipos] = v0 + 3; ipos += 1
			idx[ipos] = v0; ipos += 1
			idx[ipos] = v0 + 3; ipos += 1
			idx[ipos] = v0 + 2; ipos += 1
		v_base += sl * 2
	return _make_strip_buf(total_v, idx)


func _build_blind() -> void:
	var c: Dictionary = _cfg
	var v: Dictionary = _vcfg
	var ft: float = _far_t()
	var seed_off: float = _seed_f * float(c["seed_span"])
	var mat_b: ShaderMaterial = _shader_mat("band")
	mat_b.set_shader_parameter("seed_offset", seed_off)
	mat_b.set_shader_parameter("fade", UNIT_ZERO)
	mat_b.set_shader_parameter("alpha_max", float(v["alpha_max"]))
	mat_b.set_shader_parameter("edge_soft", float(v["edge_soft"]))
	mat_b.set_shader_parameter("core_frac", float(v["core_frac"]))
	mat_b.set_shader_parameter("farbe_kern", _vec3(v["farbe_kern"] as Array))
	mat_b.set_shader_parameter("farbe_rauch", _vec3(v["farbe_rauch"] as Array))
	mat_b.set_shader_parameter("farbe_saum", _vec3(v["farbe_saum"] as Array))
	mat_b.render_priority = int(c["band_render_priority"])
	_mats.append(mat_b)
	_blind_buf = _make_blind_buf()
	add_child(_no_shadow_mesh(_blind_buf["mesh"] as ArrayMesh, mat_b))

	if bool(v.get("zweite_lage", false)):
		var mat_b2: ShaderMaterial = _shader_mat("band")
		mat_b2.set_shader_parameter("seed_offset", seed_off + float(v["band2_seed_off"]))
		mat_b2.set_shader_parameter("fade", UNIT_ZERO)
		mat_b2.set_shader_parameter("alpha_max", float(v["band2_alpha_max"]))
		mat_b2.set_shader_parameter("edge_soft", float(v["band2_edge_soft"]))
		mat_b2.set_shader_parameter("core_frac", float(v["core_frac"]))
		mat_b2.set_shader_parameter("farbe_kern", _vec3(v["band2_farbe_kern"] as Array))
		mat_b2.set_shader_parameter("farbe_rauch", _vec3(v["band2_farbe_rauch"] as Array))
		mat_b2.set_shader_parameter("farbe_saum", _vec3(v["band2_farbe_saum"] as Array))
		mat_b2.render_priority = int(c["band2_render_priority"])
		_mats.append(mat_b2)
		_blind_buf2 = _make_blind_buf()
		add_child(_no_shadow_mesh(_blind_buf2["mesh"] as ArrayMesh, mat_b2))

	if bool(v.get("flocken", false)):
		var mat_fl: ShaderMaterial = _shader_mat("flocke")
		mat_fl.render_priority = int(c["flake_render_priority"])
		mat_fl.set_shader_parameter("fade", UNIT_ZERO)
		_mats.append(mat_fl)
		var f_cnt: int = int(_pick_idx(v["flake_count"] as Array, quad_body))
		var sz_sc: float = _lerp_pair(v["flake_far"] as Array, ft)
		_blind_flakes.clear()
		for _i: int in f_cnt:
			_blind_flakes.append({
				"pos": Vector3.ZERO,
				"vel": Vector3.ZERO,
				"age": _rng.randf(),
				"life": _rand_pair(_rng, v["flake_life"] as Array),
				"sz": _rand_pair(_rng, v["flake_sz"] as Array) * sz_sc,
				"tone": _rand_pair(_rng, v["flake_tone"] as Array),
				"g": _rng.randf(),
				"alpha": _rand_pair(_rng, v["flake_alpha"] as Array),
				"inited": false,
			})
		_mm_a = _make_mm(f_cnt, mat_fl)

	_capture_blind_rest()
	_reset_blind_trail()
	_tick_blind(UNIT_ZERO)


func _tick_blind(dt: float) -> void:
	if _blind_buf.is_empty():
		return
	var c: Dictionary = _cfg
	var v: Dictionary = _vcfg
	var tn: int = int(c["trail_n"])
	var ft: float = _far_t()
	var ef: Dictionary = _blind_eye_frame()
	var ctr: Vector3 = ef["center"] as Vector3
	var lf: Vector3 = ef["left"] as Vector3
	var up: Vector3 = ef["up"] as Vector3
	var fw: Vector3 = ef["fwd"] as Vector3
	var wrap_w: float = float(_pick_idx(c["wrap_w"] as Array, quad_body)) * _lerp_pair(c["wrap_w_far"] as Array, ft)
	var wrap_fwd: float = float(_pick_idx(v["wrap_fwd"] as Array, quad_body)) * _lerp_pair(c["wrap_fwd_far"] as Array, ft)
	var half_h: float = float(_pick_idx(v["half_h"] as Array, quad_body)) * _lerp_pair(c["half_h_far"] as Array, ft)
	var y_drop_main: float = float(v.get("band_y_drop_m", UNIT_ZERO))
	if _blind_l_hist.size() < tn:
		_reset_blind_trail()
	var bow_back: float = float(c["bow_back_m"])
	_blind_l_hist[0] = ctr + lf * wrap_w + fw * bow_back
	_blind_r_hist[0] = ctr - lf * wrap_w + fw * bow_back
	_blind_l_up[0] = up
	_blind_r_up[0] = up
	_blind_head_hist[0] = ctr

	var follow_k: float = float(v["follow_k"])
	var drift_len: float = float(v["drift_len"]) * _lerp_pair(v["drift_far"] as Array, ft)
	var side_spread: float = drift_len * float(c["side_spread_mul"])
	var grav_sag: float = float(v["grav_sag"])
	var prev_hv: Vector3 = (ctr - _blind_head_hist[1]) if _blind_head_hist.size() > 1 else Vector3.ZERO
	var sf_l: Array = c["sway_f_l"] as Array
	var sf_r: Array = c["sway_f_r"] as Array
	var sk_l: Array = c["sway_k_l"] as Array
	var sk_r: Array = c["sway_k_r"] as Array
	var s_amp: Array = c["sway_amp"] as Array
	var fk_l: Array = c["follow_k_lerp"] as Array
	var fk_c: Array = c["follow_k_clamp"] as Array
	var seed_off: float = _seed_f * float(c["seed_span"])
	for i: int in range(1, tn):
		var fi: float = float(i) / float(maxi(tn - 1, 1))
		var sw_l := Vector3(UNIT_ZERO, sin(_t * float(sf_l[0]) - fi * float(sk_l[0]) + seed_off) * float(s_amp[0]), cos(_t * float(sf_l[1]) - fi * float(sk_l[1])) * float(s_amp[1]))
		var sw_r := Vector3(UNIT_ZERO, sin(_t * float(sf_r[0]) - fi * float(sk_r[0]) + seed_off + UNIT_TWO) * float(s_amp[0]), sin(_t * float(sf_r[1]) - fi * float(sk_r[1])) * float(s_amp[1]))
		var sp_off: float = side_spread * (UNIT_ONE - fi * float(c["side_spread_taper"]))
		var bk_off: Vector3 = -fw * (side_spread * float(c["side_spread_back"]))
		var grav_v := Vector3(UNIT_ZERO, grav_sag * fi, UNIT_ZERO)
		var g_l: Vector3 = _blind_l_hist[i - 1] + lf * sp_off + bk_off - grav_v + sw_l - prev_hv * float(c["head_vel_lag"])
		var g_r: Vector3 = _blind_r_hist[i - 1] - lf * sp_off + bk_off - grav_v + sw_r - prev_hv * float(c["head_vel_lag"])
		var k_i: float = clampf(follow_k * _lerp_pair(fk_l, fi), float(fk_c[0]), float(fk_c[1]))
		_blind_l_hist[i] = _blind_l_hist[i].lerp(g_l, k_i)
		_blind_r_hist[i] = _blind_r_hist[i].lerp(g_r, k_i)
		_blind_l_up[i] = _blind_l_up[i].lerp(_blind_l_up[i - 1], float(c["up_hist_lerp"])).normalized()
		_blind_r_up[i] = _blind_r_up[i].lerp(_blind_r_up[i - 1], float(c["up_hist_lerp"])).normalized()
		_blind_head_hist[i] = _blind_head_hist[i].lerp(_blind_head_hist[i - 1], float(c["head_hist_lerp"]))

	if not (bool(_blind_buf["built"]) and fade <= _fade_done_eps):
		_rebuild_blind_band(_blind_buf, ctr - up * y_drop_main, fw, lf, up, wrap_w, wrap_fwd, half_h, UNIT_ONE, UNIT_ZERO, UNIT_ONE)
	if bool(v.get("zweite_lage", false)) and not _blind_buf2.is_empty() and not (bool(_blind_buf2["built"]) and fade <= _fade_done_eps):
		_rebuild_blind_band(_blind_buf2, ctr - up * (half_h * float(v["band2_y_drop_mul"])), fw, lf, up, wrap_w * float(v["band2_wrap_mul"]), wrap_fwd * float(v["band2_fwd_mul"]), half_h * float(v["band2_h_mul"]), float(v["band2_tail_mul"]), float(v["band2_mesh_drop"]), float(v["band2_alpha_mul"]))

	if bool(v.get("flocken", false)) and _mm_a != null:
		var mm: MultiMesh = _mm_a.multimesh
		var h_vel: Vector3 = (ctr - _blind_head_hist[2]) if _blind_head_hist.size() > 2 else Vector3.ZERO
		var t_idx: Array = v["flake_trail_idx"] as Array
		var f_env: Array = v["flake_env"] as Array
		var f_szl: Array = v["flake_sz_lerp"] as Array
		var f_up_max: float = float(v["flake_spawn_up_max_mul"])
		var f_jx: Array = v["flake_trail_jx"] as Array
		var f_jy: Array = v["flake_trail_jy"] as Array
		var f_jz: Array = v["flake_trail_jz"] as Array
		var f_sway_step: float = float(v["flake_sway_idx_step"])
		for i: int in _blind_flakes.size():
			var fl: Dictionary = _blind_flakes[i]
			var age: float = float(fl["age"]) + dt / maxf(float(fl["life"]), MIN_DIV)
			if not bool(fl["inited"]) or age >= UNIT_ONE:
				age = float(fl["age"]) if not bool(fl["inited"]) else fposmod(age, UNIT_ONE)
				fl["inited"] = true
				var sp_s: float = _rand_pair(_rng, v["flake_span"] as Array)
				var sp_p: Vector3 = ctr + lf * (sp_s * wrap_w * float(v["flake_span_w_mul"])) + fw * _rng.randf_range(bow_back, -bow_back) + up * _rng.randf_range(-half_h, half_h * f_up_max)
				if _rng.randf() < float(v["flake_trail_prob"]):
					var sh: Array[Vector3] = _blind_l_hist if _rng.randf() < UNIT_HALF else _blind_r_hist
					var hi: int = clampi(_rng.randi_range(int(t_idx[0]), int(t_idx[1])), 0, sh.size() - 1)
					sp_p = sh[hi] + Vector3(_rand_pair(_rng, f_jx), _rand_pair(_rng, f_jy), _rand_pair(_rng, f_jz))
				fl["pos"] = sp_p
				fl["vel"] = Vector3(_rand_pair(_rng, v["flake_vx"] as Array), _rand_pair(_rng, v["flake_vy"] as Array), _rand_pair(_rng, v["flake_vz"] as Array)) - h_vel * float(v["flake_head_vel_mul"])
			else:
				var vp: Vector3 = fl["vel"] as Vector3
				vp.x += sin(_t * float(v["flake_sway_freq"]) + float(i) * f_sway_step) * dt * float(v["flake_sway_amp"])
				vp.y = maxf(vp.y - dt * float(v["flake_grav"]), float(v["flake_vy_min"]))
				fl["vel"] = vp
				fl["pos"] = (fl["pos"] as Vector3) + vp * dt
			fl["age"] = age
			var env: float = smoothstep(UNIT_ZERO, float(f_env[0]), age) * (UNIT_ONE - smoothstep(float(f_env[1]), UNIT_ONE, age))
			var sz: float = float(fl["sz"]) * _lerp_pair(f_szl, age)
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz, sz, UNIT_ONE)), to_local(fl["pos"] as Vector3)))
			mm.set_instance_color(i, Color(float(fl["tone"]), float(fl["g"]), UNIT_ZERO, float(fl["alpha"]) * env))


func _rebuild_blind_band(buf: Dictionary, ctr: Vector3, fw: Vector3, lf: Vector3, up: Vector3, wrap_w: float, wrap_fwd: float, half_h: float, tail_mul: float, y_drop: float, alpha_mul: float) -> void:
	var c: Dictionary = _cfg
	var v: Dictionary = _vcfg
	var tn: int = int(c["trail_n"])
	var f_segs: int = int(c["front_segs"])
	var uv_split: float = float(c["tail_uv_split"])
	var bow_back: float = float(c["bow_back_m"])
	var bow_drop_mul: float = float(c["front_bow_drop_mul"])
	var tail_drop_fi_mul: float = float(c["tail_drop_fi_mul"])
	var flare: float = float(v["tail_flare"])
	var vpos: int = 0

	var pts_c: Array[Vector3] = []
	var pts_u: Array[Vector3] = []
	var pts_uvx: Array[float] = []
	for i: int in f_segs + 1:
		var sx: float = lerpf(UNIT_ONE, -UNIT_ONE, float(i) / float(f_segs))
		var bow: float = cos(sx * PI * UNIT_HALF)
		pts_c.append(ctr + lf * (sx * wrap_w) + fw * (bow_back + (wrap_fwd - bow_back) * bow) - up * (y_drop * (UNIT_ONE - bow * bow_drop_mul)))
		pts_u.append(up)
		pts_uvx.append(absf(sx) * uv_split)
	vpos = _emit_blind_strip(buf, vpos, pts_c, pts_u, pts_uvx, half_h, float(c["tail_front_flare"]), alpha_mul)

	for side_idx: int in 2:
		var hist: Array[Vector3] = _blind_l_hist if side_idx == 0 else _blind_r_hist
		var h_up: Array[Vector3] = _blind_l_up if side_idx == 0 else _blind_r_up
		var t_pts: Array[Vector3] = []
		var t_ups: Array[Vector3] = []
		var t_uvx: Array[float] = []
		for i: int in tn:
			var fi: float = float(i) / float(maxi(tn - 1, 1))
			var base_p: Vector3 = hist[i]
			t_pts.append(base_p + (base_p - hist[0]) * (tail_mul - UNIT_ONE) - Vector3(UNIT_ZERO, y_drop * (UNIT_ONE + fi * tail_drop_fi_mul), UNIT_ZERO))
			t_ups.append(h_up[i])
			t_uvx.append(lerpf(uv_split, UNIT_ONE, fi))
		vpos = _emit_blind_strip(buf, vpos, t_pts, t_ups, t_uvx, half_h, flare, alpha_mul)
	_commit_strip_buf(buf)


func _emit_blind_strip(buf: Dictionary, v_start: int, pts: Array[Vector3], ups: Array[Vector3], uvx: Array[float], half_h: float, flare: float, alpha_mul: float) -> int:
	var c: Dictionary = _cfg
	var uv_split: float = float(c["tail_uv_split"])
	var cam_start: float = float(c["tail_cam_start"])
	var cam_sc: float = float(c["tail_cam_scale"])
	var cam_max: float = float(c["tail_cam_max"])
	var col := Color(UNIT_ONE, UNIT_ONE, UNIT_ONE, alpha_mul)
	var cam_pos: Vector3 = _cam_ref.global_position if (_cam_ref != null and is_instance_valid(_cam_ref)) else _vec3(c["fallback_cam_pos"] as Array)
	var denom: float = maxf(UNIT_ONE - uv_split, MIN_DIV)
	var verts: PackedVector3Array = buf["verts"] as PackedVector3Array
	var uvs: PackedVector2Array = buf["uvs"] as PackedVector2Array
	var cols: PackedColorArray = buf["cols"] as PackedColorArray
	var vpos: int = v_start
	var n: int = pts.size()
	for i: int in n:
		var u_val: float = uvx[i]
		var hh: float = half_h * lerpf(UNIT_ONE, flare, maxf(u_val - uv_split, UNIT_ZERO) / denom)
		var p_loc: Vector3 = to_local(pts[i])
		var ud: Vector3 = ups[i]
		if n > 1 and u_val > cam_start:
			var tan_v: Vector3 = pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]
			if tan_v.length_squared() > EPS_SQ:
				var s_dir: Vector3 = tan_v.normalized().cross((cam_pos - pts[i]).normalized())
				if s_dir.length_squared() > MIN_DIV:
					var sn: Vector3 = s_dir.normalized()
					ud = ud.lerp(sn if sn.dot(ud) >= UNIT_ZERO else -sn, clampf((u_val - uv_split) * cam_sc, UNIT_ZERO, cam_max)).normalized()
		verts[vpos] = p_loc - ud * hh
		uvs[vpos] = Vector2(u_val, UNIT_ZERO)
		cols[vpos] = col
		vpos += 1
		verts[vpos] = p_loc + ud * hh
		uvs[vpos] = Vector2(u_val, UNIT_ONE)
		cols[vpos] = col
		vpos += 1
	buf["verts"] = verts
	buf["uvs"] = uvs
	buf["cols"] = cols
	return vpos


# ==============================================================================
# 9) STEINHAUT (v4)
# ==============================================================================
func _build_steinhaut() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	_apply_body_overlay("haut", _lerp_pair(c["overlay_staerke"] as Array, ft))
	var s_cnt: int = int(_pick_idx(c["dust_count"] as Array, quad_body))
	var mat_d: ShaderMaterial = _shader_mat("staub")
	mat_d.set_shader_parameter("dichte", _lerp_pair(c["dust_dichte"] as Array, ft))
	_mats.append(mat_d)
	var rr_arr: Array = (c["dust_rr_quad"] if quad_body else c["dust_rr_biped"]) as Array
	var pj: float = float(c["dust_phase_jitter"])
	var z_sc: float = (body_len * float(c["dust_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	_seeds_a.clear()
	for i: int in s_cnt:
		_seeds_a.append({
			"phase": float(i) / float(s_cnt) + _rng.randf_range(-pj, pj),
			"speed": _rand_pair(_rng, c["dust_speed"] as Array),
			"ang": _rng.randf() * TAU,
			"r": body_r * _rand_pair(_rng, rr_arr),
			"y0": body_h * _rand_pair(_rng, c["dust_y0"] as Array),
			"drop": body_h * _rand_pair(_rng, c["dust_drop"] as Array),
			"sz": body_r * _rand_pair(_rng, c["dust_sz"] as Array) * sc,
			"lit": _rand_pair(_rng, c["dust_lit"] as Array),
			"g": _rng.randf(),
			"alpha": _rand_pair(_rng, c["dust_alpha"] as Array),
			"z_sc": z_sc,
		})
	_mm_a = _make_mm(s_cnt, mat_d)
	_tick_steinhaut()


func _tick_steinhaut() -> void:
	if _mm_a == null:
		return
	var c: Dictionary = _cfg
	var env_a: Array = c["dust_env"] as Array
	var sz_l: Array = c["dust_sz_lerp"] as Array
	var mm: MultiMesh = _mm_a.multimesh
	for i: int in _seeds_a.size():
		var s: Dictionary = _seeds_a[i]
		var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
		var env: float = smoothstep(UNIT_ZERO, float(env_a[0]), age) * (UNIT_ONE - smoothstep(float(env_a[1]), UNIT_ONE, age))
		var ang: float = float(s["ang"])
		var rr: float = float(s["r"]) * (UNIT_ONE + age * float(c["dust_r_grow"]))
		var py: float = maxf(float(c["dust_min_y"]), float(s["y0"]) - pow(age, float(c["dust_drop_pow"])) * float(s["drop"]))
		var sz: float = float(s["sz"]) * _lerp_pair(sz_l, age)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz, sz, UNIT_ONE)), Vector3(cos(ang) * rr, py, center_z + sin(ang) * rr * float(s["z_sc"]))))
		mm.set_instance_color(i, Color(float(s["lit"]), float(s["g"]), UNIT_ZERO, float(s["alpha"]) * env))


# ==============================================================================
# 10) BERSERKERTRANK (v4)
# ==============================================================================
func _build_berserker() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	_apply_body_overlay("haut", _lerp_pair(c["overlay_staerke"] as Array, ft))
	var s_cnt: int = int(c["haze_count"])
	var mat_h: ShaderMaterial = _shader_mat("hauch")
	mat_h.set_shader_parameter("dichte", _lerp_pair(c["haze_dichte"] as Array, ft))
	_mats.append(mat_h)
	var pj: float = float(c["haze_phase_jitter"])
	var z_sc: float = (body_len * float(c["haze_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	_seeds_a.clear()
	for i: int in s_cnt:
		_seeds_a.append({
			"phase": float(i) / float(s_cnt) + _rng.randf_range(-pj, pj),
			"speed": _rand_pair(_rng, c["haze_speed"] as Array),
			"ang": _rng.randf() * TAU,
			"r": body_r * _rand_pair(_rng, c["haze_rr"] as Array),
			"y0": body_h * _rand_pair(_rng, c["haze_y0"] as Array),
			"rise": body_h * _rand_pair(_rng, c["haze_rise"] as Array),
			"sz0": body_r * _rand_pair(_rng, c["haze_sz0"] as Array) * sc,
			"sz1": body_r * _rand_pair(_rng, c["haze_sz1"] as Array) * sc,
			"lit": _rand_pair(_rng, c["haze_lit"] as Array),
			"g": _rng.randf(),
			"alpha": _rand_pair(_rng, c["haze_alpha"] as Array),
			"z_sc": z_sc,
		})
	_mm_a = _make_mm(s_cnt, mat_h)
	_tick_berserker()


func _tick_berserker() -> void:
	if _mm_a == null:
		return
	var c: Dictionary = _cfg
	var env_a: Array = c["haze_env"] as Array
	var asp: Array = c["haze_aspect"] as Array
	var cap_y: float = body_h * float(c["haze_cap_y"])
	var mm: MultiMesh = _mm_a.multimesh
	for i: int in _seeds_a.size():
		var s: Dictionary = _seeds_a[i]
		var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
		var env: float = smoothstep(UNIT_ZERO, float(env_a[0]), age) * (UNIT_ONE - smoothstep(float(env_a[1]), UNIT_ONE, age))
		var ang: float = float(s["ang"])
		var rr: float = float(s["r"])
		var px: float = cos(ang) * rr + sin(_t * float(c["haze_sway_freq"]) + float(s["phase"]) * TAU) * float(c["haze_sway_amp"])
		var py: float = minf(float(s["y0"]) + age * float(s["rise"]), cap_y)
		var sz: float = lerpf(float(s["sz0"]), float(s["sz1"]), age)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz * float(asp[0]), sz * float(asp[1]), UNIT_ONE)), Vector3(px, py, center_z + sin(ang) * rr * float(s["z_sc"]))))
		mm.set_instance_color(i, Color(float(s["lit"]) * (UNIT_ONE - age * float(c["haze_lit_fade"])), float(s["g"]), UNIT_ZERO, float(s["alpha"]) * env))


# ==============================================================================
# 11) BANNSCHILD / ARKANHAUT (WARD, v4 exakt wie im Film — Chef-Daumen 454514239)
# ==============================================================================
func _build_ward() -> void:
	var c: Dictionary = _cfg
	var ft: float = _far_t()
	var sc: float = _lerp_pair(c["sc_far"] as Array, ft)
	_apply_body_overlay("haut", _lerp_pair(c["overlay_staerke"] as Array, ft))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var band_cnt: int = int(c["band_count"])
	var segs: int = int(c["band_segs"])
	var z_sc: float = (body_len * float(c["band_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	var b_y: Array = c["band_y"] as Array
	for bi: int in band_cnt:
		var yaw0: float = float(bi) * TAU / float(band_cnt) + _rng.randf_range(-float(c["band_ang_jitter"]), float(c["band_ang_jitter"]))
		var span: float = TAU * _rand_pair(_rng, c["band_span"] as Array)
		var r_b: float = body_r * float(_pick_idx(c["band_r"] as Array, quad_body)) * _lerp_pair(c["band_r_far"] as Array, ft)
		var y_base: float = body_h * _lerp_pair(b_y, float(bi) / float(maxi(band_cnt - 1, 1)))
		var band_h: float = body_r * _rand_pair(_rng, c["band_h"] as Array) * sc
		var col := Color(float(bi) / float(maxi(band_cnt, 1)), UNIT_ZERO, UNIT_ZERO, UNIT_ONE)
		for iu: int in segs:
			var u0: float = float(iu) / float(segs)
			var u1: float = float(iu + 1) / float(segs)
			var a0: float = yaw0 + u0 * span
			var a1: float = yaw0 + u1 * span
			var p0 := Vector3(cos(a0) * r_b, y_base + sin(a0 * UNIT_TWO) * float(c["band_y_wave"]), center_z + sin(a0) * r_b * z_sc)
			var p1 := Vector3(cos(a1) * r_b, y_base + sin(a1 * UNIT_TWO) * float(c["band_y_wave"]), center_z + sin(a1) * r_b * z_sc)
			var nrm: Vector3 = Vector3(cos((a0 + a1) * UNIT_HALF), float(c["band_nrm_y"]), sin((a0 + a1) * UNIT_HALF)).normalized()
			_add_quad(st, p0 - Vector3.UP * band_h * UNIT_HALF, p0 + Vector3.UP * band_h * UNIT_HALF, p1 + Vector3.UP * band_h * UNIT_HALF, p1 - Vector3.UP * band_h * UNIT_HALF, u0, UNIT_ZERO, u1, UNIT_ONE, nrm, col)
	var mat_s: ShaderMaterial = _shader_mat("schleier")
	mat_s.set_shader_parameter("seed_offset", _rng.randf() * float(c["band_seed_span"]))
	mat_s.set_shader_parameter("staerke", _lerp_pair(c["band_staerke"] as Array, ft))
	_mats.append(mat_s)
	add_child(_no_shadow_mesh(st.commit(), mat_s))

	var m_cnt: int = int(c["mote_count"])
	var mat_m: ShaderMaterial = _shader_mat("staub")
	mat_m.set_shader_parameter("deckung", float(c["mote_deckung"]))
	_mats.append(mat_m)
	var pj: float = float(c["mote_phase_jitter"])
	var mz_sc: float = (body_len * float(c["mote_z_sc_quad"]) / maxf(body_r, MIN_DIV)) if quad_body else UNIT_ONE
	_seeds_a.clear()
	for i: int in m_cnt:
		_seeds_a.append({
			"phase": float(i) / float(m_cnt) + _rng.randf_range(-pj, pj),
			"speed": _rand_pair(_rng, c["mote_speed"] as Array),
			"ang": _rng.randf() * TAU,
			"r": body_r * _rand_pair(_rng, c["mote_rr"] as Array) * _lerp_pair(c["mote_rr_far"] as Array, ft),
			"y0": body_h * _rand_pair(_rng, c["mote_y0"] as Array),
			"rise": body_h * _rand_pair(_rng, c["mote_rise"] as Array),
			"sz": _rand_pair(_rng, c["mote_sz"] as Array) * sc,
			"warm": _rng.randf(),
			"z_sc": mz_sc,
		})
	_mm_a = _make_mm(m_cnt, mat_m)
	_tick_ward()


func _tick_ward() -> void:
	if _mm_a == null:
		return
	var c: Dictionary = _cfg
	var env_a: Array = c["mote_env"] as Array
	var c_low: Color = _col3(c["mote_col_low"] as Array)
	var c_high: Color = _col3(c["mote_col_high"] as Array)
	var cap_y: float = body_h * float(c["mote_cap_y"])
	var mm: MultiMesh = _mm_a.multimesh
	for i: int in _seeds_a.size():
		var s: Dictionary = _seeds_a[i]
		var age: float = fposmod(_t * float(s["speed"]) + float(s["phase"]), UNIT_ONE)
		var env: float = smoothstep(UNIT_ZERO, float(env_a[0]), age) * (UNIT_ONE - smoothstep(float(env_a[1]), UNIT_ONE, age))
		var ang: float = float(s["ang"]) + sin(_t * float(c["mote_sway_freq"]) + float(s["phase"]) * TAU) * float(c["mote_sway_amp"])
		var rr: float = float(s["r"])
		var py: float = minf(float(s["y0"]) + age * float(s["rise"]), cap_y)
		var sz: float = float(s["sz"]) * (float(c["mote_sz_base"]) + float(c["mote_sz_amp"]) * sin(_t * float(c["mote_sz_freq"]) + float(s["phase"]) * float(c["mote_pulse_phase_mul"])))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sz, sz, UNIT_ONE)), Vector3(cos(ang) * rr, py, center_z + sin(ang) * rr * float(s["z_sc"]))))
		var col: Color = c_low.lerp(c_high, float(s["warm"]))
		col.a = env * float(c["mote_alpha"])
		mm.set_instance_color(i, col)
