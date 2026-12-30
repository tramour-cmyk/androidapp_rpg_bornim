# Kampf-Ruhehaltung für Stoßwaffen (K1-036, datengetrieben über regeln/stoss_ruhe.json und Arena.stoss_regel()).
# Richtet den Waffenarm in den Ruhehaltungen (SS_IdleCombat, P1_IdleCombat) überhand nach vorn auf den Gegner aus,
# ohne den Griff in der Faust zu ändern (FesteFaust läuft danach). Blending läuft über ein_s / aus_s, damit der
# Überhand-Stoß ohne Umgreifen startet und weich zurückkehrt; im Aufschlag ist das Gewicht längst 0.
# Keine Waffen- oder Monsternamen im Code; alle Maße und Quellen stehen in regeln/stoss_ruhe.json.
extends SkeletonModifier3D

var regel := {}          # regeln/stoss_ruhe.json
var anim: AnimationPlayer = null
var ziel := 0.0          # 0 = aus, 1 = aktiv (figur.gd setzt es je Bild)
var gewicht := 0.0
var profil_nm := ""      # zuletzt aktives Profil (bleibt beim Ausblenden stehen)
var _cache := {}         # profil_nm -> {bone_name: Quaternion}
var _cache_anim_id := 0


## Setzt die Schicht sofort (Kampfbeginn und Messung in tests/mass_2188.gd); "" schaltet sofort aus.
func sofort(nm: String) -> void:
	if nm != "" and (regel.get("profile", {}) as Dictionary).has(nm):
		profil_nm = nm
		ziel = 1.0
		gewicht = 1.0
	else:
		ziel = 0.0
		gewicht = 0.0


func _profil_daten(p_nm: String) -> Dictionary:
	var p: Dictionary = (regel.get("profile", {}) as Dictionary).get(p_nm, {})
	if p.is_empty() or anim == null:
		return {}
	if _cache_anim_id != anim.get_instance_id():
		_cache.clear()
		_cache_anim_id = anim.get_instance_id()
	if not _cache.has(p_nm):
		var q_anim := String(p.get("quelle_anim", ""))
		var q_t := float(p.get("quelle_t", 0.0))
		var rot := {}
		if q_anim != "" and anim.has_animation(q_anim):
			var an := anim.get_animation(q_anim)
			var t := clampf(q_t, 0.0, an.length)
			var want: Array = p.get("knochen", [])
			for ti in an.get_track_count():
				if an.track_get_type(ti) != Animation.TYPE_ROTATION_3D:
					continue
				var bn := String(an.track_get_path(ti)).get_slice(":", 1)
				if bn in want:
					rot[bn] = an.rotation_track_interpolate(ti, t)
		_cache[p_nm] = rot
	return _cache[p_nm]


func _update_subtree(sk: Skeleton3D, root_b: int) -> void:
	var queue: Array[int] = [root_b]
	var qi := 0
	while qi < queue.size():
		var b := queue[qi]
		qi += 1
		var xf := Transform3D(Basis(sk.get_bone_pose_rotation(b)).scaled(sk.get_bone_pose_scale(b)), sk.get_bone_pose_position(b))
		var pa := sk.get_bone_parent(b)
		if pa >= 0:
			xf = sk.get_bone_global_pose(pa) * xf
		sk.set_bone_global_pose(b, xf)
		for ch: int in sk.get_bone_children(b):
			queue.append(ch)


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or anim == null or regel.is_empty():
		return
	if delta > 0.0:     # 0: Messung außer der Reihe (figur.gd _schichten_anwenden) verändert den Zustand nicht
		var cur_nm := String(anim.current_animation) if anim.is_playing() else String(anim.assigned_animation)
		if ziel > 0.5 and (regel.get("profile", {}) as Dictionary).has(cur_nm):
			profil_nm = cur_nm
		var dauer := float(regel.get("ein_s" if ziel > gewicht else "aus_s", 0.2))
		gewicht = move_toward(gewicht, ziel, delta / maxf(dauer, 0.001))
	if gewicht < 0.001 or profil_nm == "":
		return
	var g := smoothstep(0.0, 1.0, gewicht)
	anwenden(sk, profil_nm, g)


func anwenden(sk: Skeleton3D, p_nm: String, g: float) -> void:
	var p: Dictionary = (regel.get("profile", {}) as Dictionary).get(p_nm, {})
	if p.is_empty() or g < 0.001:
		return
	var rot: Dictionary = _profil_daten(p_nm)
	var first_b := -1
	for bn_v: Variant in p.get("knochen", []):
		var bn := String(bn_v)
		if not rot.has(bn):
			continue
		var bi := sk.find_bone(bn)
		if bi < 0:
			continue
		if first_b < 0:
			first_b = bi
		sk.set_bone_pose_rotation(bi, sk.get_bone_pose_rotation(bi).slerp(rot[bn] as Quaternion, g))
	if first_b >= 0:
		_update_subtree(sk, first_b)
	var fein: Array = p.get("fein", [])
	if fein.is_empty():
		return
	# Achsen im Raum des Skeletts wie klinge_tief.gd / atem.gd: oben aus der Welt, links aus den Oberarmen, vorn daraus
	var oben: Vector3 = (sk.global_basis.inverse() * Vector3.UP).normalized()
	var ol := sk.find_bone("upperarm_l")
	var orr := sk.find_bone("upperarm_r")
	if ol < 0 or orr < 0:
		return
	var links: Vector3 = sk.get_bone_global_pose(ol).origin - sk.get_bone_global_pose(orr).origin
	links = (links - oben * links.dot(oben)).normalized()
	if links.length_squared() < 1e-6:
		return
	var vorn := links.cross(oben).normalized()
	var achsen := {"vor": links, "seit": vorn, "dreh": oben}
	for k: Array in fein:
		var bi := sk.find_bone(String(k[0]))
		if bi < 0 or not achsen.has(String(k[1])):
			continue
		var gp := sk.get_bone_global_pose(bi)
		var nb := Basis(achsen[String(k[1])] as Vector3, deg_to_rad(float(k[2])) * g) * gp.basis.orthonormalized()
		var pa := sk.get_bone_parent(bi)
		var pb := sk.get_bone_global_pose(pa).basis.orthonormalized() if pa >= 0 else Basis.IDENTITY
		sk.set_bone_pose_rotation(bi, (pb.inverse() * nb).get_rotation_quaternion())
		_update_subtree(sk, bi)
