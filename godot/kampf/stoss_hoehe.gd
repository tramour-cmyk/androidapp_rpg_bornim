# Testbuild 333.5: Zielhoehe der gekauften Einhand-Bewegungen (P1_AttackA, P1_AttackB, P1_AttackB_tief)
# als eigene Schicht ueber dem Geruest (analog klinge_tief.gd).
# So treffen horizontaler Hieb (P1_AttackA), Bruststich (P1_AttackB) und tiefer Ausfallstich (P1_AttackB_tief)
# sowohl Goblins (0,90-1,11 m) als auch Menschengrosse Ziele (1,80 m), ohne Fuesse zu loesen oder
# kampf-bewegungen.bin neu bauen zu muessen. Alle Zahlen stehen in regeln/stich.json.
extends SkeletonModifier3D

var regel := {}          # regeln/stich.json
var anim: AnimationPlayer = null
## Stoß (Chef 30.12.: „Wir berechnen in der Ebene und stellen es 3D dar“): die Neigung, die die Ebene für diesen Stoß nennt (ebene.gd
## vorstoss „neig“, Grad, + nach oben), in der Bewegung [neig_nm] um die Querachse des Stoßes [neig_achse] (Welt) am Knochen
## regel.neigung.knochen, dem Drehpunkt der Messung. Das Bild rechnet kein Ziel. Ein und aus nach der Zeit der Bewegung (ein_s, aus_s),
## nicht nach Bildern; endet die Bewegung vorher (Halt am Ziel, Treffer), klingt die Neigung in aus_s aus statt zu springen
var neig_grad := 0.0
var neig_nm := ""
var neig_achse := Vector3.ZERO
var neig_g := 0.0     # Gewicht der Neigung im letzten Bild
var atem: SkeletonModifier3D = null     # hält im Stoß still (atem.gd „still“), damit die Waffe auf der Linie der Ebene liegt


func neig_gewicht(delta: float) -> float:
	var n: Dictionary = regel.get("neigung", {})
	if n.is_empty() or anim == null or (neig_nm == "" and neig_g <= 0.0):
		return 0.0
	var nm := String(anim.current_animation)
	var ziel := 0.0
	if nm != "" and nm == neig_nm:
		var pos := anim.current_animation_position
		var l := anim.get_animation(nm).length
		ziel = smoothstep(0.0, maxf(float(n["ein_s"]), 0.001), pos) * (1.0 - smoothstep(l - float(n["aus_s"]), l, pos))
	var g := maxf(ziel, neig_g - delta / maxf(float(n["aus_s"]), 0.001))
	if delta > 0.0:     # 0: eine Messung außer der Reihe (figur.gd _schichten_anwenden) ändert nichts
		neig_g = g
		if atem != null and atem.get("still") != null:
			atem.still = g
	return g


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


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or anim == null or regel.is_empty():
		return
	var nm := String(anim.current_animation)
	var g := gewicht_bei(nm, anim.current_animation_position) if nm != "" else 0.0
	if g >= 0.001:
		anwenden(sk, nm, g)
	var ng := neig_gewicht(delta)     # nach den festen Profilen: die Ebene neigt das gemessene Bild samt Profil
	var b := sk.find_bone(String((regel.get("neigung", {}) as Dictionary).get("knochen", ""))) if ng >= 0.001 else -1
	if b >= 0 and neig_achse.length_squared() > 1e-6:
		var p := sk.get_bone_global_pose(b)
		p.basis = Basis((sk.global_basis.inverse() * neig_achse).normalized(), deg_to_rad(neig_grad) * ng) * p.basis
		sk.set_bone_global_pose(b, p)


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
