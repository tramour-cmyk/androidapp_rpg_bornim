class_name Lastbeuge
extends SkeletonModifier3D
# Chef 10.12., 06:12 (Laufen unter Last), Art „schwer“ (held.gd _last_haltung): wer über seiner Grenze trägt, beugt den Rumpf vor, der Kopf
# gleicht aus (Blick bleibt vorn). Eigene Schicht über jeder Bewegung wie der Atem (kampf/atem.gd); ziel 0..1 gleitet weich (WEICH_S),
# grad = Beuge bei ziel 1 (werte.json tragkraft.beuge_grad), verteilt nach ANTEIL.
const WEICH_S := 0.6
## [Knochen, Anteil an grad]; negativ: zurück (Hals und Kopf heben den Blick)
const ANTEIL := [["spine_01", 0.4], ["spine_02", 0.3], ["spine_03", 0.3], ["neck_01", -0.25], ["Head", -0.3]]

var ziel := 0.0
var grad := 0.0
var jetzt := 0.0
var _idx := []

func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null: return
	jetzt = lerpf(jetzt, ziel, 1.0 - exp(-maxf(delta, 0.0) / WEICH_S))
	if jetzt * grad < 0.01: return
	if _idx.is_empty():
		for k in ANTEIL: _idx.append(sk.find_bone(k[0]))
	# Querachse im Raum des Skeletts aus den Oberarmen (der Rumpf kann gedreht sein), sonst +X
	var quer := Vector3.RIGHT
	var l := sk.find_bone("upperarm_l"); var r := sk.find_bone("upperarm_r")
	if l >= 0 and r >= 0:
		var d := sk.get_bone_global_pose(l).origin - sk.get_bone_global_pose(r).origin
		if d.length() > 0.01: quer = d.normalized()
	var vorn: Vector3 = quer.cross(Vector3.UP)   # Blick des Rumpfs; Drehung um quer mit positivem Winkel neigt oben nach vorn
	var z := 1.0 if (Basis(quer, 0.1) * Vector3.UP).dot(vorn) > 0.0 else -1.0
	for i in ANTEIL.size():
		var b: int = _idx[i]
		if b < 0: continue
		var g := sk.get_bone_global_pose(b)
		var w := deg_to_rad(grad * jetzt * float(ANTEIL[i][1])) * z
		g.basis = Basis(quer, w) * g.basis
		sk.set_bone_global_pose(b, g)
