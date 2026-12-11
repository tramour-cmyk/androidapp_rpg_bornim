# 438a (Sokrates 11.12., 10:43: „Prüf Wiedergänger, Grabhund und Spinne Bild für Bild auf den echten Aufschlag. Danach gilt das
# gemessene Bild“): nur Messung. Je Angriffsbewegung Bild für Bild (30/s) das Netz der Figur im eigenen Raum (wie mass_2188 _netz):
# vorderster Punkt überhaupt und in der Mitte (seitlich höchstens MITTE_M), mit Höhe; dazu die Kapseln von Händen und Kopf.
# Daneben stehen die Werte, mit denen Bild und Regel heute rechnen (figur.gd hieb, bite; Umriss vorn).
# Aufruf: GEGNER=WIEDERGAENGER3,GRABHUNDE,SPIDER godot --headless --path godot --fixed-fps 30 -s res://tests/aufschlag_438a.gd
extends "res://tests/mass_2188.gd"

const MITTE_M := 0.15
const TEILE := ["hand", "head", "jaw", "kopf", "fang", "maul"]


func _figur(art: String, o) -> void:
	if o.fighter.monster == null or o.anim == null:
		return
	var s: float = absf(o.model.global_transform.basis.get_scale().x)
	var inv: Transform3D = Transform3D(Basis(Vector3.UP, o.rotation.y), o.global_position).affine_inverse()
	print("AUFSCHLAG %s Maßstab %.2f hieb %s pranke %s bite %s tempo %s" % [art, s, str(o.hieb), str(o.pranke), str(o.bite), str(o.tempo)])
	var lang := {}
	for an in o.anim.get_animation_list():
		lang[an] = snappedf(o.anim.get_animation(an).length, 0.001)
	print("AUFSCHLAG %s Längen der Bewegungen (s): %s" % [art, str(lang)])
	var sk = o._find(o.model, "Skeleton3D")
	for hn in ANGRIFFE:
		if not o.anim.has_animation(hn):
			continue
		var l: float = o.anim.get_animation(hn).length
		o.anim.play(hn, 0.0)
		var t := 0.0
		while t <= l + 0.001:
			o.anim.seek(t, true)
			if sk:
				sk.force_update_all_bone_transforms()
			var vorn := Vector3(0, 0, -INF)
			var mitte := Vector3(0, 0, -INF)
			for q in _netz(o)["koerper"]:
				var v := q as Vector3
				if v.z > vorn.z:
					vorn = v
				if absf(v.x) <= MITTE_M and v.z > mitte.z:
					mitte = v
			var teile := []
			for c in o.kapseln():
				var nm := String(c[3]).to_lower() if c.size() > 3 else ""
				if nm.begins_with("ik_") or not TEILE.any(func(w: String) -> bool: return nm.contains(w)):
					continue
				var a: Vector3 = inv * (c[0] as Vector3)
				var b: Vector3 = inv * (c[1] as Vector3)
				var e := a if a.z > b.z else b
				teile.append("%s vor %.2f seit %.2f hoch %.2f" % [nm, e.z + float(c[2]), e.x, e.y])
			print("AUFSCHLAG %s %s %.2f s: Netz vorn %.2f (seit %.2f, hoch %.2f), Mitte vorn %.2f (hoch %.2f) | %s" % [art, hn, t, vorn.z, vorn.x, vorn.y, mitte.z, mitte.y, "; ".join(teile)])
			t += 1.0 / 30.0
	_halte(o, "Stehen")
