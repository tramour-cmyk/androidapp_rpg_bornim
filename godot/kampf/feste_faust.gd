# 4.4.1 Weg 2 (Chef 04.12.2026, Anlauf 2: „es sieht jetzt mal nach einem Griff aus. Ja, bitte.“): im Kampf hält der Held eine
# Einhandwaffe in der festen Faust wie unterwegs (skripte/tragen.gd faust_feste, faust_waffe; daten/faust_einhand.json): die Finger aus
# der Datei, die Waffe im Loch der Faust. Läuft als letzte Schicht (wie faustgriff.gd), nach Ausholen und Haltung.
# Stab (05.12.): eigene Faust (daten/faust_stab.json); der Schaft läuft durch das Loch, gefasst auf der Höhe wie vorher (_hold).
extends SkeletonModifier3D

var waffe: Node3D = null     # Waffe an ihrer Halterung (BoneAttachment3D am Knochen [knochen])
var knochen := -1
var seite := "r"
var welche := "einhand"      # Faust aus Tragen.FAUST_DATEIEN
var alt := Transform3D()     # Stab: Lage der Waffe am Knochen vor der festen Faust (Höhe, auf der die Hand den Schaft fasst)

func _process(_dt: float) -> void:
	if get_parent() != null and get_index() != get_parent().get_child_count() - 1: get_parent().move_child(self, -1)

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or waffe == null or not is_instance_valid(waffe) or knochen < 0: return
	var griff_alt := Vector3.ZERO
	var soll := Vector3.ZERO
	if welche == "stab" or welche == "bogen":
		# 4.4.1 Bogen links (05.12.): steht wie vorher (_hold), die Hand dreht sich wie beim Stab; gefasst am Griff (keine Höhe)
		# der Stab steht wie vorher (_hold, Prüfer Film 403: nicht waagerecht auf den Nachbarn): die Hand dreht sich, bis das Loch der Faust
		# längs dieses Schafts liegt; gefasst auf der Höhe wie vorher
		var kb0 := sk.get_bone_global_pose(knochen)
		soll = (kb0.basis.orthonormalized() * alt.basis.y).normalized()
		griff_alt = kb0 * alt.origin
		var ih := sk.find_bone("hand_" + seite)
		var a0 := Tragen.faust_waffe(sk, seite, welche).basis.y.normalized()
		if ih >= 0 and Tragen.faust_daten(welche).size() > 0:
			var hb := sk.get_bone_global_pose(ih).basis.orthonormalized()
			var nb := Tragen._richte(hb, a0, soll)   # Daumen zum Ende, zu dem der alte Griff (_hold: Kleinfinger zum Zeigefinger) wies
			var pi := sk.get_bone_parent(ih)
			var pb := sk.get_bone_global_pose(pi).basis.orthonormalized() if pi >= 0 else Basis.IDENTITY
			sk.set_bone_pose_rotation(ih, (pb.inverse() * nb).get_rotation_quaternion())
			if welche == "bogen":   # 4.4.1: dazu um den Bogen gedreht, bis sein Rücken wie vorher liegt (nach außen und etwas vor)
				var xs := kb0.basis.orthonormalized() * alt.basis.x
				var x0 := Tragen.bogen_waffe(sk, seite).basis.x
				xs = (xs - soll * xs.dot(soll)).normalized(); x0 = (x0 - soll * x0.dot(soll)).normalized()
				var w := atan2(x0.cross(xs).dot(soll), x0.dot(xs))
				nb = Basis(soll, w) * sk.get_bone_global_pose(ih).basis.orthonormalized()
				sk.set_bone_pose_rotation(ih, (pb.inverse() * nb).get_rotation_quaternion())
	if not Tragen.faust_feste(sk, seite, welche): return
	var kb := sk.get_bone_global_pose(knochen)
	var T := Tragen.bogen_waffe(sk, seite) if welche == "bogen" else Tragen.faust_waffe(sk, seite, welche)
	if welche == "stab" or welche == "bogen":
		var a := T.basis.y.normalized()
		if welche == "stab": T.origin += a * a.dot(griff_alt - T.origin)
		if a.dot(soll) < 0.0: T.basis = T.basis * Basis(Vector3.RIGHT, PI)   # Modell oben bleibt oben (Kopf eines Zauberstabs)
	waffe.transform = kb.affine_inverse() * T
