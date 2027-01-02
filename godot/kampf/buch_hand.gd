# K1-043: ein Buch hält die Hand am Rücken (Katalog „tragart“ buch), im Kampf und unterwegs: der Rücken liegt in der Handfläche, die
# Finger liegen gestreckt auf dem einen Deckel, der Daumen auf dem anderen. In der geschlossenen Faust der Zauberkugel (feste_faust.gd)
# steckten die Finger im Deckel: ihr Loch misst 2,3 cm, das Buch ist 6 cm dick.
# Keine Zahlen je Volk: Handfläche und Maßstab aus der Einhandfaust (daten/faust_einhand.json), Rücken aus regeln/halt.json, die Dicke am
# Netz, die Dicke der Finger aus dem Abstand der Knöchel. Nur Finger und Buch, Hand und Arm bleiben, wie die Bewegung sie führt.
extends "res://kampf/feste_faust.gd"

const Faust := preload("res://kampf/feste_faust.gd")
const FINGER := ["index", "middle", "ring", "pinky"]

var _netz := PackedVector3Array()     # Dreiecke des Buchs im Raum des Modells
var _dicken := {}     # schon gemessene Dicken: das Buch ändert sich nicht, gesucht wird nur beim ersten Bild. Je Seite nur zwei Stellen: am Rücken (0) und auf dem Deckel

## Der Halter für [id] in der linken Hand: Buch am Rücken oder feste Faust. Steht im Katalog eine „tragart“, geht der Oberarm so weit
## nach außen wie unterwegs mit dem Schild (Tragen.schild_abspreiz), sonst stecken Buch und Symbol im Gehen und Stehen in Rock und Bein
static func halter(id: String) -> SkeletonModifier3D:
	var art := Tragen.art_von(id)
	var h: SkeletonModifier3D = new() if art == "buch" else Faust.new()
	if art != "":
		var t := Tragen.new()
		h.abspreiz = t.schild_abspreiz
		t.free()
	return h

## zuletzt, nur hinter oder vor einer festen Faust (die Waffe rechts), sonst schöben sich beide in jedem Bild hintereinander
func _process(_dt: float) -> void:
	var e := get_parent()
	if e == null: return
	for i in range(get_index() + 1, e.get_child_count()):
		if not e.get_child(i) is Faust: e.move_child(self, -1); return

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or waffe == null or not is_instance_valid(waffe) or knochen < 0: return
	var d := Tragen.faust_daten(welche)
	var mass := Halt.gegenstand(String(waffe.get_parent().get_meta("was", "")))
	if d.is_empty() or mass.is_empty(): return
	if _netz.is_empty(): _lies_netz()
	if abspreiz != 0.0 and modell != null: _abspreizen(sk)
	var o := func(n: String) -> Vector3: return sk.get_bone_global_pose(sk.find_bone(n + "_" + seite)).origin
	var F := Tragen.faust_rahmen(sk, seite)
	var lh := F.basis.x.length()
	var ms := lh / float(d["handlaenge"])
	var x := F.basis.x.normalized()
	var y := F.basis.y.normalized()
	var n := -F.basis.z.normalized()     # aus der Handfläche heraus
	var vz := signf(x.cross(y).dot(n))     # Deckel am Daumen: links +Z des Modells, rechts -Z
	var finger := (o.call("index_01") as Vector3).distance_to(o.call("middle_01")) * 0.5     # halbe Dicke eines Fingers
	var flaeche := absf(float(d["waffe_ursprung"][2])) * lh - float(d["griff_halbmesser"]) * ms     # Knochen bis Handfläche
	# Buch: Achse des Rückens vor den Knöcheln, der Deckel an der Handfläche
	var mitte: Vector3 = ((o.call("index_01") as Vector3) + (o.call("pinky_01") as Vector3)) * 0.5
	var vorn := _dicke(_lang(sk, "middle") / ms * 0.5, -vz) * ms
	var g := mitte + n * ((F.origin - mitte).dot(n) + flaeche + vorn)
	var T := Transform3D(Basis(x, y, x.cross(y)) * ms, g)
	# Finger auf dem Deckel: der Ansatz senkt sich bis auf ihn, der Rest liegt flach
	for f: String in FINGER:
		for k: Array in [["_01", "_02"], ["_02", "_03"], ["_03", "_04_leaf"]]:
			var a: Vector3 = o.call(f + k[0])
			var b: Vector3 = o.call(f + k[1])
			var l := a.distance_to(b)
			var h := clampf((g - a).dot(n) - vorn - finger, -l, l)
			_stelle(sk, f + k[0], a + x * sqrt(l * l - h * h) + n * h, b)
	# Daumen um den Rücken auf den anderen Deckel
	var ruecken := g + x * (float((mass["kasten"] as AABB).position.x) * ms - finger)
	var spitze := g + n * (_dicke(0.0, vz) * ms + finger)
	for k: Array in [["_01", "_02", ruecken], ["_02", "_03", spitze], ["_03", "_04_leaf", spitze + x * lh]]:
		var a: Vector3 = o.call("thumb" + k[0])
		var z: Vector3 = k[2]
		_stelle(sk, "thumb" + k[0], z + y * (a - z).dot(y), o.call("thumb" + k[1]))
	waffe.transform = sk.get_bone_global_pose(knochen).affine_inverse() * T

## Knochen [n] drehen, bis sein Ende [ende] in Richtung [ziel] liegt
func _stelle(sk: Skeleton3D, n: String, ziel: Vector3, ende: Vector3) -> void:
	var i := sk.find_bone(n + "_" + seite)
	var gp := sk.get_bone_global_pose(i)
	var nb := Tragen._richte(gp.basis.orthonormalized(), ende - gp.origin, ziel - gp.origin)
	var pb := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, (pb.inverse() * nb).get_rotation_quaternion())

func _lang(sk: Skeleton3D, f: String) -> float:
	var l := 0.0
	for g: String in ["_02_", "_03_", "_04_leaf_"]: l += sk.get_bone_rest(sk.find_bone(f + g + seite)).origin.length()
	return l

func _lies_netz() -> void:
	for mi: MeshInstance3D in waffe.find_children("*", "MeshInstance3D", true, false):
		var im := HeldFigur.im_raum(waffe, mi)
		for p in mi.mesh.get_faces(): _netz.append(im * p)

## wie weit das Buch [x] vor dem Rücken zur Seite [vz] reicht (Modell)
func _dicke(x: float, vz: float) -> float:
	var wo := Vector2(signf(x), vz)
	if _dicken.has(wo): return _dicken[wo]
	var weit := 0.0
	for i in range(0, _netz.size() - 2, 3):
		var p: Variant = Geometry3D.ray_intersects_triangle(Vector3(x, 0, 0), Vector3(0, 0, vz), _netz[i], _netz[i + 1], _netz[i + 2])
		if p != null: weit = maxf(weit, absf((p as Vector3).z))
	_dicken[wo] = weit
	return weit
