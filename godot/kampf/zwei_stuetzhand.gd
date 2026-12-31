# K1-037 (Bello 31.12.): linke Stuetzhand beim zweihaendigen Grossschwert per 2-Knochen-IK
# auf den zweiten Griffpunkt (Grip_L am Schaft) setzen und die linke Faust schliessen.
# Laeuft in Skeleton3D direkt vor FesteFaust, damit eine leichte Schulter-/Arm-Korrektur
# bei kurzen Armen (Zwerg) vor dem endgueltigen Befestigen der Waffe in der rechten Faust wirkt.
extends SkeletonModifier3D

const REGEL_PFAD := "res://daten/zweihand_schwert.json"
const REGEL_PFAD_AXT := "res://daten/zweihand_grossaxt.json"
const REGEL_PFAD_HAMMER := "res://daten/zweihand_hammer.json"
const REGEL_PFADE := [REGEL_PFAD, REGEL_PFAD_AXT, REGEL_PFAD_HAMMER]
const AUS_BEW := ["Tod", "Pro_Death", "Sturz_", "Auf_", "Liegen_"]

var waffe: Node3D = null
var modell: Node3D = null
var anim: AnimationPlayer = null
var welche := "einhand"
var regel: Dictionary = {}
var _grip_l_cache := Vector3(0.0, -0.14, 0.0)
var _grip_l_gelesen := false


static func lade_regel(pfad := REGEL_PFAD) -> Dictionary:
	if FileAccess.file_exists(pfad):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad))
		if j is Dictionary:
			return j
	return {}


static func lade_regeln() -> Dictionary:
	var aus := {}
	for p: String in REGEL_PFADE:
		var cfg := lade_regel(p)
		for w: Variant in (cfg.get("waffen", []) as Array):
			aus[String(w)] = cfg
	return aus


func _griff_l_lokal() -> Vector3:
	if not _grip_l_gelesen:
		_grip_l_gelesen = true
		if waffe != null and is_instance_valid(waffe):
			var gl := waffe.find_child("Grip_L", true, false)
			if gl is Node3D:
				_grip_l_cache = (gl as Node3D).position
				return _grip_l_cache
		if regel.is_empty():
			regel = lade_regel()
		var arr: Array = regel.get("grip_l_lokal", [0.0, -0.14, 0.0])
		if arr.size() >= 3:
			_grip_l_cache = Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
	return _grip_l_cache


func cache_schluessel() -> Array:
	return [bool(active), String(welche), _griff_l_lokal()]


static func _richte_sicher(b: Basis, von: Vector3, nach: Vector3, ersatz_ax: Vector3) -> Basis:
	var v := von.normalized()
	var n := nach.normalized()
	var ax := v.cross(n)
	if ax.length() < 1e-5:
		if v.dot(n) >= 0.0:
			return b
		var fallback := v.cross(ersatz_ax)
		if fallback.length() < 1e-5:
			fallback = v.cross(Vector3.RIGHT if absf(v.x) < 0.9 else Vector3.UP)
		return Basis(fallback.normalized(), PI) * b
	return Tragen._richte(b, v, n)


func _rot_zu(sk: Skeleton3D, bi: int, von_dir: Vector3, zu_dir: Vector3, max_rad := INF) -> void:
	var ax := von_dir.cross(zu_dir)
	if ax.length() < 1e-4:
		return
	var ang := minf(von_dir.angle_to(zu_dir), max_rad)
	if ang < 1e-4:
		return
	var g := sk.get_bone_global_pose(bi).basis.orthonormalized()
	var nb := Basis(ax.normalized(), ang) * g
	var pi := sk.get_bone_parent(bi)
	var pb := sk.get_bone_global_pose(pi).basis.orthonormalized() if pi >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(bi, (pb.inverse() * nb).get_rotation_quaternion())


func _ik_zwei_knochen(sk: Skeleton3D, iu: int, il: int, ih: int, ziel_h: Vector3, pol: Vector3, oben: Vector3) -> void:
	var l1 := sk.get_bone_rest(il).origin.length()
	var l2 := sk.get_bone_rest(ih).origin.length()
	var A := sk.get_bone_global_pose(iu).origin
	var dv := ziel_h - A
	if dv.length() < 1e-4:
		return
	var dist := clampf(dv.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.995)
	var dir := dv.normalized()
	var ca := clampf((l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist), -1.0, 1.0)
	var q := pol - dir * pol.dot(dir)
	q = q.normalized() if q.length() > 1e-4 else oben.cross(dir).normalized()
	var E := A + dir * (l1 * ca) + q * (l1 * sqrt(maxf(0.0, 1.0 - ca * ca)))
	Tragen._zeige(sk, iu, il, E)
	Tragen._zeige(sk, il, ih, A + dir * dist)


func _process(_dt: float) -> void:
	var e := get_parent()
	if e == null:
		return
	var ff := e.get_node_or_null("FesteFaust")
	if ff == null:
		if get_index() < e.get_child_count() - 1:
			e.move_child(self, -1)
		return
	var fi := ff.get_index()
	if get_index() != fi - 1:
		e.move_child(self, fi - 1 if get_index() < fi else fi)


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or waffe == null or not is_instance_valid(waffe) or modell == null:
		return
	if anim != null:
		var nm := String(anim.current_animation)
		for p: String in AUS_BEW:
			if nm.begins_with(p):
				return
	if regel.is_empty():
		regel = lade_regel()
	var iu := sk.find_bone("upperarm_l")
	var il := sk.find_bone("lowerarm_l")
	var ih := sk.find_bone("hand_l")
	var im := sk.find_bone("middle_01_l")
	if iu < 0 or il < 0 or ih < 0 or im < 0:
		return
	if Tragen.faust_daten(welche).is_empty():
		return

	var mi := sk.global_transform.affine_inverse() * modell.global_transform
	var vorn := (mi.basis * Vector3.BACK).normalized()
	var oben := (mi.basis * Vector3.UP).normalized()
	var links := (mi.basis * Vector3.RIGHT).normalized()
	var pv := float(regel.get("pol_vorn", -0.55))
	var pl := float(regel.get("pol_links", 0.60))
	var po := float(regel.get("pol_oben", -0.55))
	var pol_l := (vorn * pv + links * pl + oben * po).normalized()
	var pol_r := (vorn * pv - links * pl + oben * po).normalized()

	var grip_l_lokal := _griff_l_lokal()
	var l1 := sk.get_bone_rest(il).origin.length()
	var l2 := sk.get_bone_rest(ih).origin.length()
	var max_r := (l1 + l2) * float(regel.get("max_arm_anteil", 0.96))

	var T_r := Tragen.faust_waffe(sk, "r", welche)
	var gl_sk := T_r * grip_l_lokal
	var shaft_sk := T_r.basis.y.normalized()

	# Zuerst linke Hand so drehen, dass die Faustachse schon zum Schaft zeigt: erst dann
	# stimmt der echte Handgelenks-Versatz palm_v (Zwergenhand 1,3x) fuer die Reichweitenpruefung.
	var T_l0 := Tragen.faust_waffe(sk, "l", welche)
	var nb0 := _richte_sicher(sk.get_bone_global_pose(ih).basis.orthonormalized(), T_l0.basis.y.normalized(), shaft_sk, oben)
	var pi0 := sk.get_bone_parent(ih)
	var pb0 := sk.get_bone_global_pose(pi0).basis.orthonormalized() if pi0 >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(ih, (pb0.inverse() * nb0).get_rotation_quaternion())
	var palm_v := Tragen.faust_waffe(sk, "l", welche).origin - sk.get_bone_global_pose(ih).origin
	var w_soll := gl_sk - palm_v

	var icl := sk.find_bone("clavicle_l")
	if icl >= 0 and sk.get_bone_global_pose(iu).origin.distance_to(w_soll) > max_r:
		var cl_o := sk.get_bone_global_pose(icl).origin
		var sh_v := sk.get_bone_global_pose(iu).origin - cl_o
		var to_w := w_soll - cl_o
		if sh_v.length() > 1e-4 and to_w.length() > 1e-4:
			_rot_zu(sk, icl, sh_v.normalized(), to_w.normalized(), deg_to_rad(float(regel.get("schluesselbein_max_grad", 18.0))))

	var u_len := sk.get_bone_global_pose(iu).origin.distance_to(w_soll)
	var iur := sk.find_bone("upperarm_r")
	var ilr := sk.find_bone("lowerarm_r")
	var ihr := sk.find_bone("hand_r")
	if u_len > max_r and iur >= 0 and ilr >= 0 and ihr >= 0:
		var A0 := sk.get_bone_global_pose(iu).origin
		var H_r := sk.get_bone_global_pose(ihr).origin
		var hb_r := sk.get_bone_global_pose(ihr).basis.orthonormalized()
		var reserve := float(regel.get("einziehen_reserve_m", 0.04))
		var h_ziel := H_r + (A0 - w_soll).normalized() * (u_len - max_r + reserve)
		_ik_zwei_knochen(sk, iur, ilr, ihr, h_ziel, pol_r, oben)
		var pir := sk.get_bone_parent(ihr)
		var pbr := sk.get_bone_global_pose(pir).basis.orthonormalized() if pir >= 0 else Basis.IDENTITY
		sk.set_bone_pose_rotation(ihr, (pbr.inverse() * hb_r).get_rotation_quaternion())
		T_r = Tragen.faust_waffe(sk, "r", welche)
		gl_sk = T_r * grip_l_lokal
		shaft_sk = T_r.basis.y.normalized()

	var schritte := maxi(1, int(regel.get("ik_schritte", 4)))
	for _it in schritte:
		var T_l := Tragen.faust_waffe(sk, "l", welche)
		var hand_p := sk.get_bone_global_pose(ih).origin
		var W := gl_sk - (T_l.origin - hand_p)
		_ik_zwei_knochen(sk, iu, il, ih, W, pol_l, oben)
		T_l = Tragen.faust_waffe(sk, "l", welche)
		var ax_l := T_l.basis.y.normalized()
		var hb := sk.get_bone_global_pose(ih).basis.orthonormalized()
		var nb := _richte_sicher(hb, ax_l, shaft_sk, oben)
		var pi := sk.get_bone_parent(ih)
		var pb := sk.get_bone_global_pose(pi).basis.orthonormalized() if pi >= 0 else Basis.IDENTITY
		sk.set_bone_pose_rotation(ih, (pb.inverse() * nb).get_rotation_quaternion())

	Tragen.faust_feste(sk, "l", welche)
