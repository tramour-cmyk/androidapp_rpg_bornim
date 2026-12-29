# 4.4.1 Weg 2 (Chef 04.12.2026, Anlauf 2: „es sieht jetzt mal nach einem Griff aus. Ja, bitte.“): im Kampf hält der Held eine
# Einhandwaffe in der festen Faust wie unterwegs (skripte/tragen.gd faust_feste, faust_waffe; daten/faust_einhand.json): die Finger aus
# der Datei, die Waffe im Loch der Faust. Läuft als letzte Schicht (wie faustgriff.gd), nach Ausholen und Haltung.
# Bogen links (4.4.1, Chef 05.12., 23:0x: mit gedrehter Hand „die Hand und der Arm völlig verdreht“): die Hand bleibt, wie die Bewegung sie
# hält, der Bogen liegt, wie die Faust ihn hält (Tragen.bogen_waffe); so in Stehen, Hieb, Ausholen, Abwehr, Treffer 7 cm und mehr frei
# von Körper und Kleidung (tests/linke_hand_blatt_441.gd MESSEN)
# Schild links (05.12.): Faust an der Griffstange (Tragen.schild_waffe), eigener Knoten „SchildFesteFaust“ neben dem der Waffe.
# Stab (05.12.): eigene Faust (daten/faust_stab.json); der Schaft läuft durch das Loch, gefasst auf der Höhe wie vorher (_hold).
extends SkeletonModifier3D

var waffe: Node3D = null     # Waffe an ihrer Halterung (BoneAttachment3D am Knochen [knochen])
var knochen := -1
var seite := "r"
var welche := "einhand"      # Faust aus Tragen.FAUST_DATEIEN
var alt := Transform3D()     # Stab: Lage der Waffe am Knochen vor der festen Faust (Höhe, auf der die Hand den Schaft fasst)
var abspreiz := 0.0          # Schild (Chef 06.12., 00:1x „A“): Oberarm um so viele Grad nach außen, der Schild frei vom Körper
var modell: Node3D = null    # Figur (vorn, außen)
var nur_finger := false      # Schild im Kampf (06.12.): nur die Finger, die Lage hält der Satz „Sword & Shield“
var stab_richtung_lokal := Vector3.ZERO   # Auftrag 22: Ausweichrichtung fuer Nebenhand-Stab waehrend Einhand-Zauber (aus zauber_cast.json)
var stab_max_mass := 0.0                  # > 0: begrenzt Massstab (z. B. 1.0 fuer Zwerg-Stab waehrend Zauber)
var stab_griff_hoch_m := 0.0              # > 0: schiebt Stab in der Faust um m nach oben (Bodenfreiheit)
var waffe_skala := 1.0                    # z. B. 1.2 fuer Wurfmesser aus regeln/wurf_held.json (Hand=Flug=Ziel)

func _process(_dt: float) -> void:
	var e := get_parent()
	if e == null: return
	for i in range(get_index() + 1, e.get_child_count()):   # zuletzt, nur hinter anderen festen Fäusten (Schild links) darf sie stehen
		if e.get_child(i).get_script() != get_script(): e.move_child(self, -1); return

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or waffe == null or not is_instance_valid(waffe) or knochen < 0: return
	var griff_alt := Vector3.ZERO
	var soll := Vector3.ZERO
	if welche == "stab":
		# der Stab steht wie vorher (_hold, Prüfer Film 403: nicht waagerecht auf den Nachbarn): die Hand dreht sich, bis das Loch der Faust
		# längs dieses Schafts liegt; gefasst auf der Höhe wie vorher
		var kb0 := sk.get_bone_global_pose(knochen)
		soll = (kb0.basis.orthonormalized() * alt.basis.y).normalized()
		griff_alt = kb0 * alt.origin
		if stab_richtung_lokal != Vector3.ZERO and modell != null:
			var mi_s: Transform3D = sk.global_transform.affine_inverse() * modell.global_transform
			soll = (mi_s.basis * stab_richtung_lokal).normalized()
			griff_alt += soll * stab_griff_hoch_m
		var ih := sk.find_bone("hand_" + seite)
		var a0 := Tragen.faust_waffe(sk, seite, welche).basis.y.normalized()
		if ih >= 0 and Tragen.faust_daten(welche).size() > 0:
			var hb := sk.get_bone_global_pose(ih).basis.orthonormalized()
			var nb := Tragen._richte(hb, a0, soll)   # Daumen zum Ende, zu dem der alte Griff (_hold: Kleinfinger zum Zeigefinger) wies
			var pi := sk.get_bone_parent(ih)
			var pb := sk.get_bone_global_pose(pi).basis.orthonormalized() if pi >= 0 else Basis.IDENTITY
			sk.set_bone_pose_rotation(ih, (pb.inverse() * nb).get_rotation_quaternion())
	if abspreiz != 0.0 and modell != null: _abspreizen(sk)
	if welche == "schild" and modell != null:   # Schildarm in Wehr (Tragen.schild_wehr), der Unterarm am Schild
		var mi := sk.global_transform.affine_inverse() * modell.global_transform
		Tragen.schild_wehr(sk, seite, (mi.basis * Vector3.BACK).normalized(), (mi.basis * Vector3.UP).normalized(),
			(mi.basis * (Vector3.LEFT if seite == "r" else Vector3.RIGHT)).normalized())
	if nur_finger and welche == "schild": _faust_ans_brett(sk)
	if not Tragen.faust_feste(sk, seite, welche): return
	if nur_finger: return
	var kb := sk.get_bone_global_pose(knochen)
	var T := Tragen.bogen_waffe(sk, seite, true) if welche == "bogen" else (Tragen.schild_waffe(sk, seite) if welche == "schild" else Tragen.faust_waffe(sk, seite, welche))
	if welche == "stab":
		if stab_max_mass > 0.0:
			var cur_s: float = T.basis.x.length()
			if cur_s > stab_max_mass:
				T.basis = T.basis.orthonormalized() * stab_max_mass
		var a := T.basis.y.normalized()
		T.origin += a * a.dot(griff_alt - T.origin)
		if a.dot(soll) < 0.0: T.basis = T.basis * Basis(Vector3.RIGHT, PI)   # Modell oben bleibt oben (Kopf eines Zauberstabs)
	if waffe_skala != 1.0:
		T.basis = T.basis.scaled(Vector3.ONE * waffe_skala)
	waffe.transform = kb.affine_inverse() * T

# Oberarm um die Vorwärtsachse der Figur nach außen (wie Tragen._abspreizen unterwegs)
func _abspreizen(sk: Skeleton3D) -> void:
	var iu := sk.find_bone("upperarm_" + seite); var ih := sk.find_bone("hand_" + seite)
	if iu < 0 or ih < 0: return
	var mi := sk.global_transform.affine_inverse() * modell.global_transform
	var vorn := (mi.basis * Vector3.BACK).normalized()
	var aussen := (mi.basis * (Vector3.LEFT if seite == "r" else Vector3.RIGHT)).normalized()
	var g := sk.get_bone_global_pose(iu)
	var r := sk.get_bone_global_pose(ih).origin - g.origin
	var nb := Basis(vorn, deg_to_rad(abspreiz) * signf(vorn.cross(r).dot(aussen))) * g.basis.orthonormalized()
	var p := sk.get_bone_parent(iu)
	var pb := sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(iu, (pb.inverse() * nb).get_rotation_quaternion())

# Schild im Kampf (06.12.): im Satz „Sword & Shield“ ist die Hand 30° vom Brett weg geknickt, die Faust lag 5 cm tiefer als das
# Handgelenk. Die Hand im Handgelenk drehen, bis das Loch der Faust (Mitte der Stange in faust_schild.json) längs des Bretts liegt;
# der Schild bleibt, wo er war
const SCHILD_LOCH := Vector3(-0.22, 0.0, -0.092)
func _faust_ans_brett(sk: Skeleton3D) -> void:
	var kb0 := sk.get_bone_global_pose(knochen)
	var w0 := kb0 * alt
	var n := w0.basis.z.normalized()
	var d := Tragen.schild_waffe(sk, seite) * SCHILD_LOCH - kb0.origin
	var dp := d - n * d.dot(n)
	if d.length() < 0.01 or dp.length() < 0.01: return
	var q := Quaternion(d.normalized(), dp.normalized())
	# dazu um diese Richtung rollen, bis auch die Stange (Achse des Lochs) längs des Bretts steht
	var e := dp.normalized()
	var a := q * Tragen.schild_waffe(sk, seite).basis.y.normalized()
	var a0 := (a - e * a.dot(e)).normalized()
	var t := a - n * a.dot(n)
	t = (t - e * t.dot(e)).normalized()
	if a0.length() > 0.5 and t.length() > 0.5 and a0.dot(t) > -0.99: q = Quaternion(a0, t) * q
	var nb := Basis(q) * kb0.basis.orthonormalized()
	var pi := sk.get_bone_parent(knochen)
	var pb := sk.get_bone_global_pose(pi).basis.orthonormalized() if pi >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(knochen, (pb.inverse() * nb).get_rotation_quaternion())
	waffe.transform = sk.get_bone_global_pose(knochen).affine_inverse() * w0
