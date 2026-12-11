class_name Feuerhaende
extends SkeletonModifier3D
# 11.12. (Chef 07:34 zu Garrick: „Eindüsen am Feuer, Erstocher dem Feuer … Hast du das mit der Kotlin-Version … abgeglichen?“; alt
# MapFolk.kt idleRig WARM, PEER, squatRig STOKE): Arme ueber der laufenden Bewegung, weil kein Kaufpaket das hat (Bildpruefer 11.12.:
# Spell_Double „zeigt ins Leere“, Fixing_Kneeling „kein Stochern“). Wie abwehr.gd: Ober- und Unterarm in Richtungen gedreht, weich
# hinein und hinaus (alt IDLE_EASE_MS 450). Posen:
#   waermen:  beide Unterarme vor dem Bauch zum Feuer, die Haende reiben aneinander vorbei (alt WARM)
#   spaehen:  die rechte Hand flach ueber den Augen, der Kopf sieht sich mit der Bewegung darunter um (alt PEER)
#   stochern: der rechte Arm stoesst einen Stock in die Glut vor ihm, kurz und wiederholt (alt STOKE, Stock wie dort)
# Zahlen in daten/ruhe.json „arme“.

var pose := ""                 # gewuenscht jetzt ("" keine)
var koerper: Node3D            # Leute-Knoten: Blickrichtung rotation.y
var feuer := Vector3.INF       # Welt: die Feuerstelle (leute.gd: eine Kachel in Blickrichtung der Karte), INF: vor ihm
var _zeige := ""               # die Pose, die gerade ein- oder ausblendet
var w := 0.0
var t := 0.0
var stock: MeshInstance3D
var _b := {}

func _zahl(k: String, sonst: float) -> float:
	return float(Leute.ruhe_daten().get("arme", {}).get(k, sonst))

func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or koerper == null: return
	t += maxf(delta, 0.0)
	var ein := _zahl("blende_s", 0.45)
	if pose != "" and (pose == _zeige or w <= 0.0):
		_zeige = pose
		w = move_toward(w, 1.0, delta / ein)
	else:
		w = move_toward(w, 0.0, delta / ein)
	if stock: stock.visible = _zeige == "stochern" and w > 0.3
	if w <= 0.001 or _zeige == "": return
	if _b.is_empty():
		for n in ["upperarm_r", "lowerarm_r", "hand_r", "upperarm_l", "lowerarm_l", "hand_l", "Head"]:
			_b[n] = sk.find_bone(n)
			if _b[n] < 0: _b.clear(); return
	var inv := sk.global_basis.inverse()
	var oben: Vector3 = (inv * Vector3.UP).normalized()
	var r := koerper.global_rotation.y
	var vorn: Vector3 = (inv * Vector3(sin(r), 0.0, cos(r))).normalized()
	var quer := vorn.cross(oben).normalized()   # rechte Seite der Figur (wie abwehr.gd)
	var zum_feuer := vorn   # waermen und stochern zielen auf die Feuerstelle, auch wenn er etwas schraeg steht
	if feuer != Vector3.INF:
		var f: Vector3 = inv * (feuer - koerper.global_position)
		f = f - oben * f.dot(oben)
		if f.length() > 0.05 and f.normalized().dot(vorn) > 0.2: zum_feuer = f.normalized()
	var fquer := zum_feuer.cross(oben).normalized()
	var e := smoothstep(0.0, 1.0, w)
	match _zeige:
		"waermen":
			var reib := sin(t * TAU / _zahl("reiben_s", 0.9))
			for s: float in [1.0, -1.0]:
				var seite := "r" if s > 0.0 else "l"
				var ober: Vector3 = (zum_feuer * 0.42 - oben * 0.88 + fquer * s * 0.10).normalized()
				var unter: Vector3 = (zum_feuer * 0.95 + oben * 0.18 - fquer * s * 0.32 + oben * s * reib * 0.10 + zum_feuer * s * reib * 0.06).normalized()
				_richte(sk, _b["upperarm_" + seite], _b["lowerarm_" + seite], ober, e)
				_richte(sk, _b["lowerarm_" + seite], _b["hand_" + seite], unter, e)
		"spaehen":
			var ober := (quer * 0.55 + vorn * 0.50 + oben * 0.30).normalized()
			_richte(sk, _b["upperarm_r"], _b["lowerarm_r"], ober, e)
			var arm := (sk.get_bone_global_pose(_b["lowerarm_r"]).origin - sk.get_bone_global_pose(_b["upperarm_r"]).origin).length()
			var m := arm / 0.28   # Einheiten des Gerueests je Meter (Oberarm etwa 0,28 m)
			var stirn := sk.get_bone_global_pose(_b["Head"]).origin + (vorn * 0.10 + oben * 0.17 + quer * 0.03) * m
			var ell := sk.get_bone_global_pose(_b["lowerarm_r"]).origin
			_richte(sk, _b["lowerarm_r"], _b["hand_r"], stirn - ell, e)
		"stochern":
			var stoss := maxf(0.0, sin(t * TAU / _zahl("stoss_s", 1.1)))
			var feuer_w: Vector3 = (feuer if feuer != Vector3.INF else koerper.global_position + Vector3(sin(r), 0.0, cos(r)) * _zahl("feuer_m", 1.1)) + Vector3.UP * 0.05
			var schulter := sk.get_bone_global_pose(_b["upperarm_r"]).origin
			var zu := (sk.global_transform.affine_inverse() * feuer_w - schulter).normalized()
			var ober := (zu * 0.6 - oben * 0.5 + quer * 0.2).normalized()
			var unter := (zu + oben * (0.25 - 0.3 * stoss)).normalized()
			_richte(sk, _b["upperarm_r"], _b["lowerarm_r"], ober, e)
			_richte(sk, _b["lowerarm_r"], _b["hand_r"], unter, e)
			_stock(sk, unter)

## der Stock in der rechten Faust, laengs des Unterarms weiter in die Glut (alt STOKE: weapon-Richtung vom Unterarm hinab)
func _stock(sk: Skeleton3D, unter: Vector3) -> void:
	if stock == null:
		stock = MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.012; cm.bottom_radius = 0.016; cm.height = _zahl("stock_m", 0.85)
		cm.radial_segments = 6
		stock.mesh = cm
		var mt := Licht.matt(StandardMaterial3D.new())
		mt.albedo_color = Color(String(Leute.ruhe_daten().get("arme", {}).get("stock_farbe", "4a3826")))
		stock.material_override = mt
		stock.top_level = true
		koerper.add_child(stock)
		var glut := MeshInstance3D.new()   # glimmendes Ende: nur Feuer glaenzt (Signatur)
		var gm := SphereMesh.new()
		gm.radius = 0.02; gm.height = 0.04; gm.radial_segments = 6; gm.rings = 3
		glut.mesh = gm
		var glm := StandardMaterial3D.new()
		glm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glm.albedo_color = Color(String(Leute.ruhe_daten().get("arme", {}).get("glut_farbe", "ff7a2a")))
		glut.material_override = glm
		glut.position = Vector3(0.0, cm.height * 0.5, 0.0)
		stock.add_child(glut)
	var hand := sk.global_transform * sk.get_bone_global_pose(_b["hand_r"])
	var y: Vector3 = (sk.global_basis * unter).normalized()
	var x := y.cross(Vector3.UP).normalized() if absf(y.y) < 0.95 else Vector3.RIGHT
	var l := _zahl("stock_m", 0.85)
	stock.global_transform = Transform3D(Basis(x, y, x.cross(y)), hand.origin + y * (l * 0.5 - 0.08))

## Knochen b so drehen, dass er zum Kind k hin in Richtung d zeigt, mit Anteil a (wie abwehr.gd)
func _richte(sk: Skeleton3D, b: int, k: int, d: Vector3, a: float) -> void:
	var g := sk.get_bone_global_pose(b)
	var jetzt := sk.get_bone_global_pose(k).origin - g.origin
	if jetzt.length() < 1e-4 or d.length() < 1e-4: return
	var q := Quaternion.IDENTITY.slerp(Quaternion(jetzt.normalized(), d.normalized()), a)
	g.basis = Basis(q) * g.basis
	sk.set_bone_global_pose(b, g)
