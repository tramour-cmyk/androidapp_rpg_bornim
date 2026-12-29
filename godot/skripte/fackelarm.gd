class_name Fackelarm
extends SkeletonModifier3D
# Bello 29.12.: die gekauften Körper haben keine Bewegungen „_Fackel“ (die hatte nur der alte Held, rig.py mit_fackel), der Arm hing und
# die Flamme stand vor dem Bauch. Diese Schicht hebt nur den linken Arm über die laufende Bewegung (Stehen, Gehen, Rennen, Trinken), bei
# jedem Volk, und schließt die Faust um den Stiel (feste Faust des Bogengriffs, tragen.gd). Zahlen in daten/fackelarm.json.
# Danach richtet sie die Fackel nach der gezeichneten Hand: außerhalb der Schichten gibt get_bone_global_pose den Arm der Bewegung.

const DATEI := "res://daten/fackelarm.json"
const FAUST := "bogen"

var fackel: Fackel        # die Fackel in dieser Hand
var figur: Node3D         # Wurzel des Modells: +Z vorn, +X links
var oben := false         # erhoben gewünscht
var lage := ""            # Block in den Daten mit eigenen Zahlen für diese Ansicht (Ausrüstung: „menue“), sonst die der Welt
var w := -1.0             # 0 Bewegung, 1 erhoben; -1: gleich in der gewünschten Lage beginnen
var _griff: Transform3D   # Handknochen: Mitte und Achse (+Y) der geschlossenen Faust

static var _daten := {}
static func daten() -> Dictionary:
	if _daten.is_empty(): _daten = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	return _daten

static func z(k: String) -> float: return float(daten()[k])

## Zahl der Ansicht, sonst die der Welt
func zl(k: String) -> float: return float((daten().get(lage, {}) as Dictionary).get(k, daten()[k]))

static func an(sk: Skeleton3D, f: Fackel, m: Node3D) -> Fackelarm:
	for n in ["upperarm_l", "lowerarm_l", "hand_l", "middle_01_l", "index_01_l", "pinky_01_l"]:
		if sk.find_bone(n) < 0: return null   # der alte Held hat eigene Bewegungen
	var a := Fackelarm.new()
	a.name = "Fackelarm"
	a.fackel = f; a.figur = m
	sk.add_child(a)
	sk.skeleton_updated.connect(a._richte_fackel)
	return a

func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or figur == null: return
	var soll := 1.0 if oben else 0.0
	w = soll if w < 0.0 else move_toward(w, soll, maxf(delta, 0.0) / z("blende_s"))
	if w <= 0.0: return
	var iu := sk.find_bone("upperarm_l")
	var il := sk.find_bone("lowerarm_l")
	var ih := sk.find_bone("hand_l")
	var knochen: Array[int] = [iu, il, ih]
	for g: Dictionary in Tragen.faust_daten(Tragen.faust_wahl(sk, "l", FAUST))["glieder"]:
		knochen.append(sk.find_bone(String(g["knochen"]) + "_l"))
	var vorher: Array[Quaternion] = []
	for i in knochen: vorher.append(sk.get_bone_pose_rotation(i))
	_hebe(sk, iu, il, ih)
	var e := smoothstep(0.0, 1.0, w)
	for n in knochen.size():
		sk.set_bone_pose_rotation(knochen[n], vorher[n].slerp(sk.get_bone_pose_rotation(knochen[n]), e))

## Faust vor und neben die Schulter, Ellbogen unten am Körper, der Stiel aufrecht, die Hand gerade am Unterarm
func _hebe(sk: Skeleton3D, iu: int, il: int, ih: int) -> void:
	var b := (sk.global_basis.inverse() * figur.global_basis).orthonormalized()
	var vorn := b.z; var hoch := b.y; var links := b.x
	Tragen.faust_feste(sk, "l", FAUST)
	_griff = sk.get_bone_global_pose(ih).affine_inverse() * Tragen.faust_waffe(sk, "l", FAUST)
	var s := sk.get_bone_global_pose(iu).origin
	var l1 := sk.get_bone_rest(il).origin.length()
	var l2 := sk.get_bone_rest(ih).origin.length()
	var m := (l1 + l2) / z("arm_m")   # kurze Arme (Zwerg, Hügelvolk) im Verhältnis
	var schwung := (sk.get_bone_global_pose(ih).origin - s).dot(vorn) * z("schwung")
	var ziel := s + (links * zl("neben_m") + vorn * zl("vor_m") + hoch * zl("hoch_m")) * m + vorn * schwung
	var d := ziel - s
	var l := clampf(d.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.995)
	d = d.normalized()
	var pol := links * zl("ellbogen_aussen") - hoch - vorn * zl("ellbogen_hinten")
	pol = (pol - d * pol.dot(d)).normalized()
	var ca := clampf((l1 * l1 + l * l - l2 * l2) / (2.0 * l1 * l), -1.0, 1.0)
	Tragen._zeige(sk, iu, il, s + (d * ca + pol * sqrt(1.0 - ca * ca)) * l1)
	Tragen._zeige(sk, il, ih, s + d * l)
	# Hand: Mittelfinger in Richtung des Unterarms, Faustachse längs des Stiels
	var y := (hoch + links * zl("stiel_aussen") + vorn * zl("stiel_vor")).normalized()
	var hp := sk.get_bone_global_pose(ih)
	var x := hp.origin - sk.get_bone_global_pose(il).origin
	x = (x - y * x.dot(y)).normalized()
	var hb := hp.basis.orthonormalized()
	var fy := (hb * _griff.basis.y).normalized()
	var fx := sk.get_bone_global_pose(sk.find_bone("middle_01_l")).origin - hp.origin
	fx = (fx - fy * fx.dot(fy)).normalized()
	var hand := Basis(x, y, x.cross(y)) * Basis(fx, fy, fx.cross(fy)).transposed() * hb
	# die Drehung um die Längsachse macht wie am Menschen der Unterarm, nicht das Handgelenk
	var ub := sk.get_bone_global_pose(il).basis.orthonormalized()
	var lang := (ub.inverse() * (hp.origin - sk.get_bone_global_pose(il).origin)).normalized()
	var q := (ub.inverse() * hand).get_rotation_quaternion() * sk.get_bone_rest(ih).basis.get_rotation_quaternion().inverse()
	var dreh := 2.0 * atan2(Vector3(q.x, q.y, q.z).dot(lang), q.w)
	dreh = wrapf(dreh, -PI, PI) * z("unterarm_dreht")
	sk.set_bone_pose_rotation(il, sk.get_bone_pose_rotation(il) * Quaternion(lang, dreh))
	ub = sk.get_bone_global_pose(il).basis.orthonormalized()
	sk.set_bone_pose_rotation(ih, (ub.inverse() * hand).get_rotation_quaternion())

func _richte_fackel() -> void:
	if fackel == null or not is_instance_valid(fackel) or not fackel.is_inside_tree() or not fackel.is_visible_in_tree(): return
	var g := fackel.griff
	var a := fackel.achse
	var e := smoothstep(0.0, 1.0, maxf(w, 0.0))
	fackel.griff = g.lerp(_griff.origin, e)
	fackel.achse = a.normalized().lerp(_griff.basis.y.normalized() * (1.0 if a.dot(_griff.basis.y) >= 0.0 else -1.0), e)
	fackel.richte()
	fackel.griff = g
	fackel.achse = a
