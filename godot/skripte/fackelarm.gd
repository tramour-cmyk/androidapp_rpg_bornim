class_name Fackelarm
extends SkeletonModifier3D
# Bello 29.12.: die gekauften Körper haben keine Bewegungen „_Fackel“ (die hatte nur der alte Held, rig.py mit_fackel), der Arm hing und
# die Flamme stand vor dem Bauch. Diese Schicht hebt nur den linken Arm über die laufende Bewegung (Stehen, Gehen, Rennen, Trinken), bei
# jedem Volk, und schließt die Faust um den Stiel (feste Faust des Bogengriffs, tragen.gd). Zahlen in daten/fackelarm.json.
# Beim Anzünden einer Wandfackel führt sie die Flamme (nicht die Hand) an deren Kopf [ziel]; wer zu klein ist, steht auf den Zehen.
# Danach richtet sie die Fackel nach der gezeichneten Hand: außerhalb der Schichten gibt get_bone_global_pose den Arm der Bewegung.

const DATEI := "res://daten/fackelarm.json"
const FAUST := "bogen"

var fackel: Fackel        # die Fackel in dieser Hand
var figur: Node3D         # Wurzel des Modells: +Z vorn, +X links
var oben := false         # erhoben gewünscht
var lage := ""            # Block in den Daten mit eigenen Zahlen für diese Ansicht (Ausrüstung: „menue“), sonst die der Welt
var w := -1.0             # 0 Bewegung, 1 erhoben; -1: gleich in der gewünschten Lage beginnen
var ziel := Vector3.INF   # Welt: Kopf der Wandfackel, die er anzündet
var zehen := 0.0          # so weit (m) hebt er sich dabei auf die Zehen
var lampe_vor := Vector3.INF   # Welt: Kopf der Wandfackel, vor dem die Lampe der Fackel Abstand hält, solange er zündet
var _lampe := 0.0
var _lampe_von := 0.0      # ihr Abstand zu Beginn: beim Herantreten nie näher
var _lampe_ort := Vector3.ZERO
var _hin := 0.0           # 0 getragen, 1 Flamme am Ziel
var _hin_ort := Vector3.ZERO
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
	if lampe_vor.is_finite(): _lampe_ort = lampe_vor
	_lampe = move_toward(_lampe, 1.0 if lampe_vor.is_finite() else 0.0, maxf(delta, 0.0) / z("lampe_s"))
	w = soll if w < 0.0 else move_toward(w, soll, maxf(delta, 0.0) / z("blende_s"))
	if w <= 0.0: _hin = 0.0; return
	if ziel.is_finite(): _hin_ort = ziel
	_hin = move_toward(_hin, 1.0 if ziel.is_finite() else 0.0, maxf(delta, 0.0) / z("blende_s"))
	if _hin > 0.0 and zehen > 0.0: _auf_zehen(sk, zehen * smoothstep(0.0, 1.0, _hin))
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
	var ort := s + (links * zl("neben_m") + vorn * zl("vor_m") + hoch * zl("hoch_m")) * m + vorn * schwung
	if _hin > 0.0:   # Handgelenk so weit vor dem Ziel, wie die gezeichnete Flamme von ihm entfernt ist; nur aus diesem Bild gerechnet
		var arm := [iu, il, ih]
		var vorher := arm.map(func(i: int) -> Quaternion: return sk.get_bone_pose_rotation(i))
		var am := sk.global_transform.affine_inverse() * _hin_ort
		am += (s - am).normalized() * z("zuenden_ab_m") / sk.global_basis.get_scale().y
		var hand := am - hoch * (l1 + l2) * 0.5
		for n in 3:
			_fuehre(sk, iu, il, ih, s, hand, b)
			_fackel_an_faust(1.0)
			hand = am - (sk.global_transform.affine_inverse() * fackel.flamme.global_position - sk.get_bone_global_pose(ih).origin)
			for i in 3: sk.set_bone_pose_rotation(arm[i], vorher[i])
		ort = ort.lerp(hand, smoothstep(0.0, 1.0, _hin))
	_fuehre(sk, iu, il, ih, s, ort, b)

## Handgelenk nach [ort] (Skelettraum), Hand am Unterarm, die Faust um den Stiel; [b]: Achsen der Figur
func _fuehre(sk: Skeleton3D, iu: int, il: int, ih: int, s: Vector3, ort: Vector3, b: Basis) -> void:
	var vorn := b.z; var hoch := b.y; var links := b.x
	var l1 := sk.get_bone_rest(il).origin.length()
	var l2 := sk.get_bone_rest(ih).origin.length()
	var d := ort - s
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

## Fersen hoch, die Ballen bleiben, wo sie sind: der Körper steigt um [m] (Welt), soweit der Fuß reicht (zehen_grad)
func _auf_zehen(sk: Skeleton3D, m: float) -> void:
	var b := (sk.global_basis.inverse() * figur.global_basis).orthonormalized()
	var auf := m / sk.global_basis.get_scale().y
	var ballen: Array[Vector3] = []
	var dreh: Array[float] = []
	for seite: String in ["l", "r"]:
		var fuss := sk.get_bone_global_pose(sk.find_bone("foot_" + seite)).origin
		var ba := sk.get_bone_global_pose(sk.find_bone("ball_" + seite)).origin
		var tief := (fuss - ba).dot(b.y)
		var weit := Vector2(tief, (ba - fuss).dot(b.z))
		var steil := atan2(weit.x, weit.y)
		dreh.append(minf(asin(clampf((tief + auf) / weit.length(), -1.0, 1.0)) - steil, deg_to_rad(z("zehen_grad"))))
		auf = minf(auf, weit.length() * sin(steil + dreh[-1]) - tief)
		ballen.append(ba)
	var schub := 0.0
	for i in 2:
		var seite: String = ["l", "r"][i]
		_kippe(sk, sk.find_bone("foot_" + seite), b.x, dreh[i])
		_kippe(sk, sk.find_bone("ball_" + seite), b.x, -dreh[i])
		schub += (ballen[i] - sk.get_bone_global_pose(sk.find_bone("ball_" + seite)).origin).dot(b.z) * 0.5
	var becken := sk.find_bone("pelvis")
	var ueber := sk.get_bone_global_pose(sk.get_bone_parent(becken)).basis if sk.get_bone_parent(becken) >= 0 else Basis.IDENTITY
	sk.set_bone_pose_position(becken, sk.get_bone_pose_position(becken) + ueber.inverse() * (b.y * auf + b.z * schub))

static func _kippe(sk: Skeleton3D, i: int, achse: Vector3, grad: float) -> void:
	var ueber := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
	sk.set_bone_pose_rotation(i, Quaternion((ueber.inverse() * achse).normalized(), grad) * sk.get_bone_pose_rotation(i))

## Was fehlt, damit die Flamme den Kopf der Wandfackel [weit] m vor ihm in [hoch] m Höhe erreicht: x = so viel näher treten, y = Boden dort,
## z = Zehenspitzen. [s]: linkes Schultergelenk in m gegen seine Füße (x links, y hoch, z vorn); [boden]: Höhe des Bodens im Abstand (m) vom Kopf
func fehlt(s: Vector3, weit: float, hoch: float, boden: Callable) -> Vector3:
	var sk := get_skeleton()
	var masstab := sk.global_basis.get_scale().y
	var arm := (sk.get_bone_rest(sk.find_bone("lowerarm_l")).origin.length() + sk.get_bone_rest(sk.find_bone("hand_l")).origin.length()) * masstab * z("zuenden_arm")
	var vor := weit - _griff.origin.length() * masstab - z("zuenden_ab_m") - s.z     # Handgelenk gegen das Schultergelenk
	var auf := hoch - fackel.flamme.position.y - s.y
	# höchster Zehenstand dieses Fußes
	var fuss := sk.get_bone_global_rest(sk.find_bone("ball_l")).origin - sk.get_bone_global_rest(sk.find_bone("foot_l")).origin
	var kipp := deg_to_rad(z("zehen_grad"))
	var hub := maxf(0.0, (Vector2(fuss.x, fuss.z).length() * sin(kipp) - fuss.y * cos(kipp) + fuss.y) * masstab)
	var r := Vector3.ZERO
	while true:
		if r.x > 0.0: r.y = boden.call(weit - r.x)
		r.z = clampf(auf - r.y - arm * sin(deg_to_rad(z("zuenden_steil_grad"))), 0.0, hub)
		var h := auf - r.y - r.z
		if vor - r.x <= sqrt(maxf(0.0, arm * arm - h * h - s.x * s.x)) or weit - r.x - 0.01 < z("zuenden_nah_m"): return r
		r.x += 0.01
	return r

func _richte_fackel() -> void:
	if fackel == null or not is_instance_valid(fackel) or not fackel.is_inside_tree() or not fackel.is_visible_in_tree(): return
	var e := smoothstep(0.0, 1.0, maxf(w, 0.0))
	_fackel_an_faust(e)
	# die Lampe bleibt so weit vor ihm wie bei hängendem Arm: näher am Fels schiene sie nur noch streifend, die Buckel daneben wären schwarz
	var blick := figur.global_basis.z.normalized()
	fackel.licht.global_position -= blick * maxf(0.0, (fackel.licht.global_position - figur.global_position).dot(blick) - z("lampe_vor_m")) * e
	if _lampe <= 0.0: return
	# sonst säße sie beim Anzünden im Fels: die Wand würde dunkel und fleckig. Die Flamme bleibt, wo sie ist
	var her := _her(_lampe_ort)
	var ab := (fackel.licht.global_position - _lampe_ort).dot(her)
	var grenze := lerpf(_lampe_von if lampe_vor.is_finite() else ab, z("lampe_ab_m"), smoothstep(0.0, 1.0, _lampe))
	fackel.licht.global_position += her * maxf(0.0, grenze - ab)

func _her(ort: Vector3) -> Vector3:
	var v := figur.global_position - ort
	return Vector3(v.x, 0, v.z).normalized()

## er beginnt, die Wandfackel mit dem Kopf [ort] anzuzünden
func lampe_haelt(ort: Vector3) -> void:
	_lampe_von = minf((fackel.licht.global_position - ort).dot(_her(ort)), z("lampe_ab_m"))

func _fackel_an_faust(e: float) -> void:
	var g := fackel.griff
	var a := fackel.achse
	fackel.griff = g.lerp(_griff.origin, e)
	fackel.achse = a.normalized().lerp(_griff.basis.y.normalized() * (1.0 if a.dot(_griff.basis.y) >= 0.0 else -1.0), e)
	fackel.richte()
	fackel.griff = g
	fackel.achse = a
