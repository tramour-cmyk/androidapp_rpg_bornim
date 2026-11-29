class_name SchaftMess
# 1694 D: Querschnitt des Schafts aus den Dreiecken, nur zum Messen (aus Zweig claude/figur-1694-griff, griff.gd Z. 160-288; der Fingerweg dort wird nicht fortgesetzt)
const FINGER := ["index", "middle", "ring", "pinky"]
const GRIFF_DICK := 0.02           # m: weiteste Stelle des Querschnitts; weiter ist Knauf, Parierstange oder Kopf
const SCHEIBE := 0.005
const ACHSE_WEIT := 0.06           # m: Schnittpunkte weiter von der Griffachse gehören nicht zum Griff (Sehne, Schaft der Armbrust)
static var _schaft := {}
static func schaft(ding: Node3D, halt: Dictionary) -> Dictionary:
	var key := ""
	for mi in ding.find_children("*", "MeshInstance3D", true, false) + ([ding] if ding is MeshInstance3D else []):
		if (mi as MeshInstance3D).mesh: key += str((mi as MeshInstance3D).mesh.get_rid().get_id()) + ","
	if _schaft.has(key): return _schaft[key]
	var m := halt if not halt.is_empty() else {"griff": Vector3.ZERO, "achse": Vector3.UP, "vorn": Vector3.RIGHT}
	var g := Halt.griff_rahmen(m)
	var punkte := {}
	var kanten := {}   # je Scheibe Schnittkanten der Dreiecke (Paare von Punkten): der Umriss, wie er gezeichnet wird
	for mi in ding.find_children("*", "MeshInstance3D", true, false) + ([ding] if ding is MeshInstance3D else []):
		var me := (mi as MeshInstance3D).mesh
		if me == null: continue
		var tr := g.affine_inverse() * HeldFigur.im_raum(ding, mi)
		for su in me.get_surface_count():
			var a := me.surface_get_arrays(su)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ix = a[Mesh.ARRAY_INDEX]
			var n: int = ix.size() if ix != null and ix.size() > 0 else vs.size()
			for t in range(0, n - 2, 3):
				var p: Array[Vector3] = []
				for k in 3: p.append(tr * vs[ix[t + k] if ix != null and ix.size() > 0 else t + k])
				var y0 := minf(p[0].y, minf(p[1].y, p[2].y)); var y1 := maxf(p[0].y, maxf(p[1].y, p[2].y))
				if y1 < -1.5 or y0 > 1.5: continue
				for sc in range(int(ceil(y0 / SCHEIBE)), int(floor(y1 / SCHEIBE)) + 1):
					var y := sc * SCHEIBE
					# 1694: nur was nah an der Achse liegt, gehört zum Griff (Bogen: die Sehne 10–15 cm daneben machte den Querschnitt
					# zum ganzen Bogen, „nicht in der Hand“)
					var nahe := 0
					for k in 3:
						var u0 := p[k]; var w0 := p[(k + 1) % 3]
						if (u0.y - y) * (w0.y - y) > 0.0 or is_equal_approx(u0.y, w0.y): continue
						var q0 := u0.lerp(w0, (y - u0.y) / (w0.y - u0.y))
						if Vector2(q0.x, q0.z).length() < ACHSE_WEIT: nahe += 1
					if nahe == 0: continue
					var qs: Array[Vector2] = []
					for k in 3:
						var u := p[k]; var w := p[(k + 1) % 3]
						if (u.y - y) * (w.y - y) > 0.0 or is_equal_approx(u.y, w.y): continue
						var q := u.lerp(w, (y - u.y) / (w.y - u.y))
						if not punkte.has(sc): punkte[sc] = []
						punkte[sc].append(Vector2(q.x, q.z)); qs.append(Vector2(q.x, q.z))
					if qs.size() >= 2:
						if not kanten.has(sc): kanten[sc] = PackedVector2Array()
						kanten[sc].append(qs[0]); kanten[sc].append(qs[1])
	# je Scheibe Mitte (der Schaft steht nicht immer genau auf der Achse aus Halt: Großaxt der Staffel 0,7 cm daneben), mittlerer und
	# größter Abstand zur Mitte
	var profil := {}; var mitte := {}; var groesst := {}
	for sc in punkte:
		var c := Vector2.ZERO
		for q in punkte[sc]: c += q
		c /= punkte[sc].size()
		var su := 0.0; var mx := 0.0
		for q in punkte[sc]:
			su += (q - c).length(); mx = maxf(mx, (q - c).length())
		profil[sc] = su / punkte[sc].size(); mitte[sc] = c; groesst[sc] = mx
	# 1694 (griff_alle 19.11., 10:13: Stiele von Axt, Speer, Stab dicker als 2 cm galten als Kopf, „kein Netz“): Grenze relativ zum
	# Querschnitt am Griffpunkt (dünnste Scheibe ±2 cm), Knauf, Parierstange und Kopf springen weit darüber hinaus
	var basis := INF
	for sc in range(-4, 5): if groesst.has(sc): basis = minf(basis, float(groesst[sc]))
	var grenze := maxf(GRIFF_DICK, basis * 1.35 + 0.003) if basis < INF else GRIFF_DICK
	var dick := func(sc: int) -> bool: return not profil.has(sc) or float(groesst[sc]) > grenze
	var lo := 0; var hi := 0
	if not dick.call(0):
		while not dick.call(lo - 1): lo -= 1
		while not dick.call(hi + 1): hi += 1
	var e := {"profil": profil, "mitte": mitte, "kanten": kanten, "groesst": groesst, "grenze": grenze, "lo": lo * SCHEIBE, "hi": hi * SCHEIBE}
	_schaft[key] = e
	return e

## gehört die Scheibe [sc] zum freien Griff (nicht Knauf, Parierstange, Kopf)?
static func frei(sch: Dictionary, sc: int) -> bool:
	return sch["profil"].has(sc) and float(sch["groesst"][sc]) <= float(sch["grenze"])

## mittlerer Radius des Schafts zwischen y0 und y1 (m, Raum des Griffs); ohne Querschnitt 1,5 cm
static func radius_bei(sch: Dictionary, y0: float, y1: float) -> float:
	var rs := []
	for sc in range(int(floor(y0 / SCHEIBE)), int(ceil(y1 / SCHEIBE)) + 1):
		if frei(sch, sc): rs.append(float(sch["profil"][sc]))
	if rs.is_empty(): return 0.015
	rs.sort()
	return rs[rs.size() / 2]

## Abstand der Oberfläche von der Mitte der Scheibe [sc] in Richtung [v] (Strahl gegen die Schnittkanten, weitester Treffer); -1 ohne
static func oberflaeche(sch: Dictionary, sc: int, v: Vector2) -> float:
	if not sch["kanten"].has(sc): return -1.0
	var c: Vector2 = sch["mitte"][sc]
	var r := v.normalized()
	var best := -1.0
	var k: PackedVector2Array = sch["kanten"][sc]
	for i in range(0, k.size() - 1, 2):
		var a := k[i] - c; var b := k[i + 1] - c
		var e := b - a
		var den := r.x * e.y - r.y * e.x
		if absf(den) < 1e-9: continue
		var t := (a.x * e.y - a.y * e.x) / den       # Abstand längs des Strahls
		var s := (a.x * r.y - a.y * r.x) / den       # Stelle auf der Kante
		if t > 0.0 and s >= -1e-4 and s <= 1.0001: best = maxf(best, t)
	return best

## größter Abstand der Oberfläche in ±45° um [v] (je 15°), über ±[weit] Scheiben (die Faust ist breit); [sonst] ohne Umriss
static func breite(sch: Dictionary, sc: int, v: Vector2, sonst: float, weit := 1) -> float:
	var m := -1.0
	for ds in range(-weit, weit + 1):
		if sch["profil"].has(sc + ds) and not frei(sch, sc + ds): continue   # Knauf, Parierstange
		for a in range(-45, 46, 15): m = maxf(m, oberflaeche(sch, sc + ds, v.rotated(deg_to_rad(a))))
	return m if m > 0.0 else sonst

## Mitte des Schafts zwischen y0 und y1 quer zur Achse (x, z im Raum des Griffs)
static func mitte_bei(sch: Dictionary, y0: float, y1: float) -> Vector2:
	var c := Vector2.ZERO; var n := 0
	for sc in range(int(floor(y0 / SCHEIBE)), int(ceil(y1 / SCHEIBE)) + 1):
		if sch["mitte"].has(sc) and frei(sch, sc): c += sch["mitte"][sc]; n += 1
	return c / n if n > 0 else Vector2.ZERO

## Radius am Griffpunkt (Hand um den Griff, ±4,5 cm)
static func radius(ding: Node3D, halt: Dictionary) -> float:
	return radius_bei(schaft(ding, halt), -0.045, 0.045)

## Lage des Gegenstands in der Faust (Skelettraum). [g]: Griffrahmen des Gegenstands im Skelettraum (Halt.griff_rahmen, Basis mit dem
## Maßstab Modell → Skelett), [sch]: schaft(); [griffart] „einhand“ (Faust mitten auf dem freien Griff, nicht auf Knauf oder Parierstange),
## „zweihand“ (Faust oben am Griff, Platz für die zweite darunter), „stab“ (wo die Bewegung ihn fasst). Ergebnis: verschieben (um so viel
