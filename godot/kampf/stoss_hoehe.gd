# Testbuild 333.5: Zielhoehe der gekauften Einhand-Bewegungen (P1_AttackA, P1_AttackB, P1_AttackB_tief)
# als eigene Schicht ueber dem Geruest (analog klinge_tief.gd).
# So treffen horizontaler Hieb (P1_AttackA), Bruststich (P1_AttackB) und tiefer Ausfallstich (P1_AttackB_tief)
# sowohl Goblins (0,90-1,11 m) als auch Menschengrosse Ziele (1,80 m), ohne Fuesse zu loesen oder
# kampf-bewegungen.bin neu bauen zu muessen. Alle Zahlen stehen in regeln/stich.json.
extends SkeletonModifier3D

var regel := {}          # regeln/stich.json
var anim: AnimationPlayer = null


func gewicht_bei(nm: String, pos: float) -> float:
	var profile: Dictionary = regel.get("profile", {})
	if not profile.has(nm) or anim == null or not anim.has_animation(nm):
		return 0.0
	var len := anim.get_animation(nm).length
	if len <= 0.001:
		return 0.0
	var u := clampf(pos / len, 0.0, 1.0)
	var ein := float(regel.get("ein_anteil", 0.22))
	var aus := float(regel.get("aus_anteil", 0.72))
	return smoothstep(0.0, maxf(ein, 0.001), u) * (1.0 - smoothstep(minf(aus, 0.999), 1.0, u))


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or anim == null or regel.is_empty():
		return
	var nm := String(anim.current_animation)
	if nm == "":
		return
	var g := gewicht_bei(nm, anim.current_animation_position)
	if g < 0.001:
		return
	anwenden(sk, nm, g)


func anwenden(sk: Skeleton3D, nm: String, g: float) -> void:
	var profile: Dictionary = regel.get("profile", {})
	var knochen: Array = profile.get(nm, [])
	if knochen.is_empty() or g < 0.001:
		return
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
	for k: Array in knochen:
		var b := sk.find_bone(String(k[0]))
		if b < 0 or not achsen.has(String(k[1])):
			continue
		var p := sk.get_bone_global_pose(b)
		p.basis = Basis(achsen[String(k[1])], deg_to_rad(float(k[2])) * g) * p.basis
		sk.set_bone_global_pose(b, p)
