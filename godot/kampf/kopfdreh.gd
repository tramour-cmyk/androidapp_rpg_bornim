# 348.7: dreht Hals und Kopf eines Tiers nach dem Abspielen der Bewegung um die Hochachse zu seinem Ziel (Prüfer Runde 11:
# „alle gleich ausgerichtet; zeigt jeder Kopf auf sein Ziel?“). Der Rumpf bleibt halb seitlich, der Rest kommt vom Hals.
extends SkeletonModifier3D

const BONES := {"hals": 0.45, "kopf": 0.55, "Head": 0.55}     # 2199-Ü14: auch der Kopfknochen der Zweibeiner (Grak, Krogg)
const MAX_DEG := 60.0      # Runde 24: mit 35° blickte der graue Wolf an Mira vorbei (soll 52°)

## Gewünschte Drehung in Grad (positiv = links herum von oben gesehen), weich nachgeführt.
var want := 0.0
var now := 0.0
var turned := 0.0       # für den Prüflauf: zuletzt angewandte Drehung
## 438a Teil 2 (Chef 13.12., 12:19: der rechte Wolf „steht auch nicht in Kampfbereitschaft“; zwei Prüfer zu Film 36: in Ruhe dreht
## er den Kopf je etwa eine Sekunde zur Kamera; Sokrates 13:07: im Kampf schauen Gegner in Ruhe zu ihrem Ziel): [fest] hält den Kopf
## auf dem Ziel, das Umblicken der Ruhebewegung (gemessen am Kopfknochen gegen seine Ruhelage, um die Hochachse) wird herausgedreht
var fest := false
var fest_g := 0.0       # Anteil, weich ein und aus
var fest_je_s := 3.0    # regeln/sturz.json kampf_ruhe
## „geduckt und lauernd“ (Sokrates 13.12., 13:07): mit [fest] senkt der Hals den Kopf um so viele Grad (sturz.json kampf_ruhe)
var tief_grad := 0.0
var tief_jetzt := 0.0
const TIEF_GRAD_JE_S := 30.0     # weich, nie in einem Bild


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	now = move_toward(now, clampf(want, -MAX_DEG, MAX_DEG), 120.0 * maxf(delta, 1.0 / 60.0))
	fest_g = move_toward(fest_g, 1.0 if fest else 0.0, fest_je_s * maxf(delta, 1.0 / 60.0))
	# Hochachse der Welt im Raum des Skeletts (das Modell kann gedreht und skaliert sein)
	var up: Vector3 = (sk.global_basis.inverse() * Vector3.UP).normalized()
	var dreh := now
	if fest_g > 0.001:
		var kb := sk.find_bone("kopf")
		if kb < 0:
			kb = sk.find_bone("Head")
		if kb >= 0:
			var d: Basis = sk.get_bone_global_pose(kb).basis.orthonormalized() * sk.get_bone_global_rest(kb).basis.orthonormalized().inverse()
			var v: Vector3 = up.cross(Vector3.RIGHT if absf(up.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD).normalized()
			var dv: Vector3 = d * v
			dv = dv - up * dv.dot(up)
			if dv.length() > 0.01:
				dreh -= rad_to_deg(v.signed_angle_to(dv.normalized(), up)) * fest_g
	dreh = clampf(dreh, -MAX_DEG, MAX_DEG)
	turned = dreh
	tief_jetzt = move_toward(tief_jetzt, tief_grad * fest_g, TIEF_GRAD_JE_S * maxf(delta, 1.0 / 60.0))
	var tief := tief_jetzt
	if absf(dreh) < 0.1 and absf(tief) < 0.1:
		return
	var hb := sk.find_bone("hals")
	if hb >= 0 and absf(tief) >= 0.1:
		# um die Querachse des Tiers: Blickrichtung (Hals zum Kopf, waagerecht) kreuz Hochachse; Kopf und alles am Hals folgen
		var kb2 := sk.find_bone("kopf")
		var g0 := sk.get_bone_global_pose(hb)
		var vor: Vector3 = (sk.get_bone_global_pose(kb2).origin - g0.origin) if kb2 >= 0 else Vector3.ZERO
		vor = vor - up * vor.dot(up)
		if vor.length() > 0.001:
			var quer: Vector3 = up.cross(vor.normalized()).normalized()
			g0.basis = Basis(quer, deg_to_rad(tief)) * g0.basis
			sk.set_bone_global_pose(hb, g0)
	for name in BONES:
		var b := sk.find_bone(name)
		if b < 0:
			continue
		var g := sk.get_bone_global_pose(b)
		var r := Basis(up, deg_to_rad(dreh * BONES[name]))
		g.basis = r * g.basis
		sk.set_bone_global_pose(b, g)
