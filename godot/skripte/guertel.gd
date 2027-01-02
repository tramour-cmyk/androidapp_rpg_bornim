class_name Guertel
extends RefCounted
# K1-033 (Chef 20.12., 11:21 „das sieht doch ziemlich cool aus“; 02.01., 12:28: „nicht … den Tornister, sondern … die Trinkflasche und …
# so eine kleine Tasche am Gürtel“): Gürteltasche rechts und Trinkflasche links am Gürtel des Helden. Form, Lage, Farben und Maße stehen
# in figuren/guertel/guertel.bin (bauen.py, nach docs/gemini/umhang). Hier rückt jedes Teil nur noch an die Kleidung, die der Held gerade
# trägt (Ruhelage wie in heldfigur.gd: Blick +Z, links +X). Es hängt am Becken und zum kleinen Teil am Oberschenkel: hebt sich im
# Rennen das Bein, geht es etwas mit, statt darin zu verschwinden.
# Nur der Held (Kennzeichen „guertel“), nicht Söldner und Dorfleute. Die Flasche fehlt, solange links ein Dolch hängt (1149 A).

const DATEI := "res://figuren/guertel/guertel.bin"
const KNOTEN := "Guertel"
const ZELLE := 0.01   # Raster der Ansicht von der Seite des Teils, m
const ARM := ["arm", "hand", "thumb", "index", "middle", "ring", "pinky"]
static var _vorlage: Node3D
static var _fertig := {}   # Kleidung und Form -> {Teil: Netz}; derselbe Held wird oft neu gebaut

## [mats]: die Stoffe der Figur, damit die Teile mit ihr verblassen und nachts mit ihr dunkel werden
static func an(m: Node3D, sk: Skeleton3D, w: Dictionary, mats: Array = []) -> void:
	if m == null or sk == null: return
	var alt := sk.get_node_or_null(KNOTEN)
	if alt:
		sk.remove_child(alt)
		alt.queue_free()
	if not bool(w.get("guertel", false)) or sk.find_bone("pelvis") < 0 or not FileAccess.file_exists(DATEI): return
	var key := _kleidung(m)
	if not _fertig.has(key): _fertig[key] = _baue(m, sk)
	var tragen: Variant = w.get("kleid", w.get("ausruestung", {}))   # im Kampf „kleid“, sonst „ausruestung“ (HeldFigur.kleide)
	var ort := Node3D.new()
	ort.name = KNOTEN
	sk.add_child(ort)
	var haut := Skin.new()
	for b in sk.get_bone_count(): haut.add_bind(b, sk.get_bone_global_rest(b).affine_inverse())
	for n: String in _fertig[key]:
		if n == "Flasche" and dolch_links(tragen): continue
		var x := MeshInstance3D.new()
		x.name = n
		x.mesh = _fertig[key][n]
		x.skin = haut
		ort.add_child(x)
		x.skeleton = NodePath("../..")
	Gebiet.male(ort, null, 2, mats)

## Hängt links am Gürtel schon der Dolch der Nebenhand?
static func dolch_links(tragen: Variant) -> bool:
	if not tragen is Dictionary: return false
	var n: Variant = tragen.get("OFF_HAND")
	return n is Dictionary and String(n.get("base", "")) == "dagger"

## Passen alle Wörter von [k] auf die Figur? Wörter: Teile des Trachtnamens (DWARF, W, ROBE), Gang (bogen), sichtbare Netze der Kleidung
static func _passt(k: String, m: Node3D) -> bool:
	var da := Array(String(m.get_meta("tracht", "")).split("_")) + [String(m.get_meta("gang", ""))] + _stoff(m).map(func(x: Node) -> String: return String(x.name))
	return Array(k.split(" ", false)).all(func(x: String) -> bool: return x in da)

## Grad nach vorn aus der Datei: der größte passende Wert („“ gilt immer)
static func vorn(masse: Dictionary, m: Node3D) -> float:
	var grad := 0.0
	for k: String in masse["vorn"]:
		if _passt(k, m): grad = maxf(grad, float(masse["vorn"][k]))
	return grad

static func _stoff(m: Node3D) -> Array[MeshInstance3D]:
	var aus: Array[MeshInstance3D] = []
	for x: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if x.skin and x.visible and not String(x.name).begins_with("Cape_"): aus.append(x)   # der Umhang hängt frei dahinter
	return aus

static func _kleidung(m: Node3D) -> String:
	var aus := String(m.get_meta("tracht", "")) + ":" + String(m.get_meta("gang", ""))
	for x in _stoff(m):
		aus += "|" + String(x.name)
		for i in x.get_blend_shape_count():
			if absf(x.get_blend_shape_value(i)) > 0.001: aus += ":%d=%.2f" % [i, x.get_blend_shape_value(i)]
	return aus

## beide Teile an ihrem Platz im Raum des Skeletts (Ruhelage), fertig zum Anhängen
static func _baue(m: Node3D, sk: Skeleton3D) -> Dictionary:
	if _vorlage == null: _vorlage = Gebiet.lade_glb(DATEI)
	if _vorlage == null: return {}
	var becken := sk.get_bone_global_rest(sk.find_bone("pelvis")).origin
	var g := HeldFigur.volk_G(String(m.get_meta("tracht", "")), "pelvis").basis
	var aus := {}
	var lage := {}   # Teil -> [Lage im eigenen Raum, eigener Raum]
	var band := Vector2(INF, -INF)
	for q: MeshInstance3D in _vorlage.find_children("*", "MeshInstance3D", true, false):
		var masse: Dictionary = q.get_meta("extras", {})
		if (masse["ohne"] as Array).any(func(x: String) -> bool: return _passt(x, m)): continue   # die Kleidung bringt selbst so ein Teil mit
		var mitte := q.get_aabb().get_center()
		var k := clampf(becken.y / q.position.y, float(masse["volk"][0]), float(masse["volk"][1])) * float(masse["groesse"])   # nach der Körpergröße (Höhe des Beckens gegen die des Menschen)
		# eigener Raum des Teils: Becken im Ursprung, um „vorn“ Grad gedreht; die Seite des Teils ist darin ±X
		var raum := Transform3D(Basis(Vector3.UP, -signf(mitte.x) * deg_to_rad(vorn(masse, m))), becken)
		var t := Transform3D(Basis.from_scale(Vector3(float(masse["flach"]), 1, 1) * k), g * mitte - mitte * k)
		lage[q] = [t, raum]
		var kasten := t * q.get_aabb()
		band = Vector2(minf(band.x, becken.y + kasten.position.y), maxf(band.y, becken.y + kasten.end.y))
	var haut := _haut(m, sk, band)
	for q: MeshInstance3D in lage:
		var seite := signf(q.get_aabb().get_center().x)   # links +X
		var t: Transform3D = lage[q][0]
		var raum: Transform3D = lage[q][1]
		var innen := {}   # Zelle -> dem Körper nächste Stelle des Teils
		var ecken := PackedVector3Array()
		for v in q.mesh.get_faces(): ecken.append(t * v)
		_raster(ecken, -seite, innen)
		var aussen := {}   # Zelle -> äußerste Stelle von Kleidung und Haut
		var hinein := raum.affine_inverse()
		var stoff := PackedVector3Array()
		for p in haut: stoff.append(hinein * p)
		_raster(stoff, seite, aussen, innen)
		var weg := -INF
		for z: Vector2i in aussen: weg = maxf(weg, float(aussen[z]) + float(innen[z]))   # beide mit Vorzeichen der Seite
		if is_inf(weg): continue   # nichts daneben
		t.origin.x += seite * (weg - float(q.get_meta("extras")["tief"]) * t.basis.x.x)
		aus[String(q.name)] = _netz(q.mesh, raum * t, sk.find_bone("pelvis"), sk.find_bone("thigh_l" if seite > 0.0 else "thigh_r"), float(q.get_meta("extras")["bein"]))
	return aus

## Kopie des Netzes in der Lage [t], am Becken und zum Anteil [bein] am Oberschenkel
static func _netz(q: Mesh, t: Transform3D, becken: int, schenkel: int, bein: float) -> ArrayMesh:
	var arr := q.surface_get_arrays(0)
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var bo := PackedInt32Array(); var we := PackedFloat32Array()
	for i in vs.size():
		vs[i] = t * vs[i]
		ns[i] = (t.basis * ns[i]).normalized()
		bo.append_array([becken, schenkel, 0, 0])
		we.append_array([1.0 - bein, bein, 0.0, 0.0])
	arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns
	arr[Mesh.ARRAY_BONES] = bo; arr[Mesh.ARRAY_WEIGHTS] = we
	var aus := ArrayMesh.new()
	aus.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return aus

## Dreiecke in der Ansicht von der Seite: je Zelle (y, z) das größte x * richtung; [nur]: nur Zellen, die es dort gibt
static func _raster(d: PackedVector3Array, richtung: float, aus: Dictionary, nur := {}) -> void:
	for i in range(0, d.size(), 3):
		if not nur.is_empty() and (d[i].x + d[i + 1].x + d[i + 2].x) * richtung <= 0.0: continue   # andere Körperhälfte
		var a := Vector2(d[i].y, d[i].z) / ZELLE; var b := Vector2(d[i + 1].y, d[i + 1].z) / ZELLE; var c := Vector2(d[i + 2].y, d[i + 2].z) / ZELLE
		var fl := (b - a).cross(c - a)
		if absf(fl) < 0.0001: continue
		var u := a.min(b).min(c).ceil(); var o := a.max(b).max(c).floor()
		for y in range(int(u.x), int(o.x) + 1):
			for z in range(int(u.y), int(o.y) + 1):
				var zelle := Vector2i(y, z)
				if not nur.is_empty() and not nur.has(zelle): continue
				var p := Vector2(y, z)
				var wb := (p - a).cross(c - a) / fl; var wc := (b - a).cross(p - a) / fl
				if wb < 0.0 or wc < 0.0 or wb + wc > 1.0: continue
				var x := (d[i].x + (d[i + 1].x - d[i].x) * wb + (d[i + 2].x - d[i].x) * wc) * richtung
				if x > float(aus.get(zelle, -INF)): aus[zelle] = x

## Dreiecke von Kleidung und Haut in der Höhe [band], Ruhelage im Raum des Skeletts, mit den Formen der Figur (Statur, unter_…), ohne Arme
static func _haut(m: Node3D, sk: Skeleton3D, band: Vector2) -> PackedVector3Array:
	var ecken := PackedVector3Array()
	for x in _stoff(m):
		var lage: Array[Transform3D] = []
		var arm := PackedByteArray()
		var nah := false
		for i in x.skin.get_bind_count():
			var b := x.skin.get_bind_bone(i)
			if b < 0: b = sk.find_bone(x.skin.get_bind_name(i))
			var bn := sk.get_bone_name(b) if b >= 0 else ""
			lage.append((sk.get_bone_global_rest(b) if b >= 0 else Transform3D.IDENTITY) * x.skin.get_bind_pose(i))
			arm.append(1 if ARM.any(func(n: String) -> bool: return bn.contains(n)) else 0)
			if bn == "pelvis":
				var k := lage[i] * x.mesh.get_aabb()
				nah = k.position.y < band.y and k.end.y > band.x
		if not nah: continue   # Kopf, Schuhe, Armschienen
		for s in x.mesh.get_surface_count():
			var arr := x.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if vs.is_empty() or arr[Mesh.ARRAY_BONES] == null: continue
			if x.mesh is ArrayMesh:
				var roh := vs.duplicate()
				var formen := (x.mesh as ArrayMesh).surface_get_blend_shape_arrays(s)
				for f in formen.size():
					var k := x.get_blend_shape_value(f)
					if absf(k) < 0.001: continue
					var fv: PackedVector3Array = formen[f][Mesh.ARRAY_VERTEX]
					for i in vs.size(): vs[i] += (fv[i] - roh[i]) * k
			var bo: PackedInt32Array = arr[Mesh.ARRAY_BONES]; var we: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			var n := int(bo.size() / float(vs.size()))
			var ort := PackedVector3Array(); ort.resize(vs.size())
			for i in vs.size():
				var p := lage[bo[i * n]] * vs[i]
				if p.y > band.x - 0.1 and p.y < band.y + 0.1:   # Spielraum: die anderen Knochen der Ecke verschieben sie noch
					p = Vector3.ZERO
					for j in n:
						if we[i * n + j] > 0.0: p += (lage[bo[i * n + j]] * vs[i]) * we[i * n + j]
				ort[i] = p
			var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
			for i in range(0, ix.size(), 3):
				var a := ort[ix[i]]; var b := ort[ix[i + 1]]; var c := ort[ix[i + 2]]
				if maxf(a.y, maxf(b.y, c.y)) < band.x or minf(a.y, minf(b.y, c.y)) > band.y or arm[bo[ix[i] * n]] == 1: continue
				ecken.append_array([a, b, c])
	return ecken
