class_name Kampfwiese
extends RefCounted
# Wo im Waldkampf Gras und Blumen des Bausatzes stehen dürfen (Bello 28.12., 19:00): nicht in Wasser, Büschen und Steinen, keine Blumen
# vor den Startplätzen der Gegner, der Blumenfleck je Ort anders. So viele Blumenstellen wie vorher. Zahlen daten/kampfwiese.json.
# Punkte örtlich im Wald-Knoten: x zu den Gegnern (a), y quer (b), wie Arena.punkt.

const DATEI := "res://daten/kampfwiese.json"
const BLUMEN := 2     # GrasBausatz.baue: Blumenwiese
const NUR_GRAS := 3   # wie Wiese, ohne die vereinzelten Blumen

static var _gemerkt := {}     # Ort → gesperrte Zellen; das Netz eines Orts ist immer gleich

static func daten() -> Dictionary:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	return j if j is Dictionary else {}

static func zelle(p: Vector2, d: Dictionary) -> Vector2i:
	return Vector2i((p / float(d["zelle"])).floor())

## Grundfläche von allem, was im Netz des Walds am Boden steht
static func gesperrt(ort: String, wald: Node3D, d: Dictionary) -> Dictionary:
	if _gemerkt.has(ort): return _gemerkt[ort]
	var aus := {}
	if wald != null:
		for g: MeshInstance3D in wald.find_children("*", "MeshInstance3D", true, false):
			var t := g.transform
			var n: Node = g.get_parent()
			while n != null and n != wald.get_parent():     # auch vor dem Einhängen in den Baum
				if n is Node3D: t = (n as Node3D).transform * t
				n = n.get_parent()
			for i in g.mesh.get_surface_count(): _flaeche(aus, g.mesh.surface_get_arrays(i), t, d)
	_gemerkt[ort] = aus
	return aus

static func _flaeche(aus: Dictionary, a: Array, t: Transform3D, d: Dictionary) -> void:
	var v: PackedVector3Array = t * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var niedrig: float = d["niedrig"]
	var z: float = d["zelle"]
	var rand := Vector2.ONE * float(d["rand"])
	for k in range(0, ix.size(), 3):
		var p := v[ix[k]]; var q := v[ix[k + 1]]; var r := v[ix[k + 2]]
		if minf(p.y, minf(q.y, r.y)) > niedrig: continue
		var e := PackedVector2Array([Vector2(p.x, p.z), Vector2(q.x, q.z), Vector2(r.x, r.z)])
		var von := zelle(e[0].min(e[1]).min(e[2]) - rand, d)
		var bis := zelle(e[0].max(e[1]).max(e[2]) + rand, d)
		for x in range(von.x, bis.x + 1):
			for y in range(von.y, bis.y + 1):
				var c := Vector2i(x, y)
				if aus.has(c): continue
				var m := (Vector2(c) + Vector2(0.5, 0.5)) * z
				if Geometry2D.point_is_inside_triangle(m, e[0], e[1], e[2]) or _nah(m, e, rand.x): aus[c] = true

static func _nah(m: Vector2, e: PackedVector2Array, rand: float) -> bool:
	for i in 3:
		if m.distance_to(Geometry2D.get_closest_point_to_segment(m, e[i], e[(i + 1) % 3])) <= rand: return true
	return false

## Liegt [p] vor einem Gegner, von der Kamera aus gesehen? Dort verdecken Blumen ihn beim Kampfbeginn
static func in_gasse(p: Vector2, gegner: Array[Vector2], kamera: Vector2, d: Dictionary) -> bool:
	for g in gegner:
		var bis := g + (kamera - g).normalized() * float(d["gasse_lang"])
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, g, bis)) <= float(d["gasse_halb"]): return true
	return false

## Steht hinter [p], von der Kamera aus gesehen, gleich etwas Gesperrtes? Eine Blüte davor sieht aus, als wüchse sie darin
static func _verdeckt(p: Vector2, zu: Dictionary, kamera: Vector2, d: Dictionary) -> bool:
	var z: float = d["zelle"]
	var schritt := (p - kamera).normalized() * z
	for i in ceili(float(d["davor"]) / z):
		if zu.has(zelle(p + schritt * (i + 1), d)): return true
	return false

## K1-145: Halmstellen je Quadratmeter im Abstand [r] von der Kampfmitte: vorn dicht, nach außen dünner, ohne Sprung
static func dichte(r: float, u: Dictionary) -> float:
	if r <= float(u["nah_bis"]): return u["nah"]
	if r <= float(u["fern_ab"]): return remap(r, u["nah_bis"], u["fern_ab"], u["nah"], u["fern"])
	return remap(r, u["fern_ab"], u["bis_m"], u["fern"], u["rand"]) if r <= float(u["bis_m"]) else 0.0

## K1-145: Stellen rund um die Kampfmitte; [im_keil] sagt, wo die Wiese der Ausgangskamera schon wächst
static func rundum(u: Dictionary, im_keil: Callable, rng: RandomNumberGenerator) -> PackedVector2Array:
	const RING := 0.5
	var aus := PackedVector2Array()
	var r := 0.0
	while r < float(u["bis_m"]):
		for k in int(TAU * (r + RING * 0.5) * RING * dichte(r, u)):
			var p := Vector2.from_angle(rng.randf() * TAU) * (r + rng.randf() * RING)
			if not im_keil.call(p): aus.append(p)
		r += RING
	return aus

## Blumenflecken von einigen Metern; höher: eher Blumen
static func fleck(p: Vector2) -> float:
	return sin(p.x * 0.35 + 1.3) * sin(p.y * 0.41 + sin(p.x * 0.2))

## [stellen] ohne die gesperrten, dazu je Stelle die Art für GrasBausatz.baue; Blumen an so vielen Stellen wie das Muster vorher traf
static func ordne(ort: String, wald: Node3D, stellen: Array[Vector3], gegner: Array[Vector2], kamera: Vector2) -> Array:
	var d := daten()
	var zu := gesperrt(ort, wald, d)
	var soll := 0
	var frei: Array[Vector3] = []
	var art := PackedByteArray()
	var wahl := []     # [Wert, Nummer in frei]
	var v: Array = (d["fleck"] as Dictionary).get(ort, [0.0, 0.0])
	var versatz := Vector2(v[0], v[1])
	for s in stellen:
		var p := Vector2(s.x, s.z)
		if fleck(p) > float(d["fleck_ab"]): soll += 1
		if zu.has(zelle(p, d)): continue
		if in_gasse(p, gegner, kamera, d) or _verdeckt(p, zu, kamera, d):
			art.append(NUR_GRAS)
		else:
			art.append(0)
			wahl.append([fleck(p + versatz), frei.size()])
		frei.append(s)
	wahl.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for i in mini(soll, wahl.size()): art[wahl[i][1]] = BLUMEN
	return [frei, art]
