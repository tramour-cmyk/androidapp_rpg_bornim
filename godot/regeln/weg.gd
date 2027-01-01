# Raum und Flucht Schritt 3 (PROJEKTPLAN 2.3 Muss-Punkt (5); docs/regeln/raum-flucht.md R3 bis R5; Chef 07.12., 13:37 und 15:0x;
# Chef 09.12., 14:15): Wegsuche der Ebene. Reine Geometrie ohne Spielzahlen: der kürzeste freie Weg einer Figur der Breite [r]
# (Halbmesser) von einem Punkt zu einem Ziel oder zu einem Ausgang, um Sperren (Hindernisse, Figuren) herum und innerhalb der
# Wände. Die Ebene (regeln/ebene.gd) geht den Weg Schritt für Schritt und prüft jeden Schritt wie bisher mit der echten Form; das
# Bild spielt nur ab (Chef 11.12., 08:26/08:28).
#
# Sperre: {"p": Vector2, "r": float} Kreis · {"kapsel": [a, b, r]} · {"vieleck": PackedVector2Array}
# Wand: [a, b] (Strecke). Ausgang: [a, b] (Strecke des Rands, die keine Wand ist).
# Verfahren: Sichtbarkeitsgraph über die Ecken der um [r] geweiteten Sperren und des um [r] geschrumpften Rands, darauf A*.
extends RefCounted

const GLEICH := 0.001     # Rechengenauigkeit, keine Spielzahl
const LUFT := 0.05        # Rechengenauigkeit: so viel weiter als nötig geht der Weg um eine Ecke (sonst scheitert der Schritt an der Rundung)
const ECKEN := 8          # Rechengenauigkeit: ein Kreis als Vieleck
const RASTER := 0.5       # Rechengenauigkeit: Abstand der Zielpunkte auf einem Ausgang in m
const NETZE := 4          # Rechenzeit, keine Spielzahl: so viele Lagen bleiben gemerkt (_netze)

## nur für die Gegenprobe des Kerntests tests/weg_rand.gd: aus stellt die Ausnahme für Wände am Start ab (im Spiel immer an)
static var wand_ab_start := true

## K1-132 (Zug der Riesenspinne stand bis 0,46 s): ein Zug sucht viele Wege durch dieselbe Lage (je Schritt, je Platz am Ziel). Ecken und
## freie Strecken zwischen ihnen hängen nur an Breite, Rand, Sperren und Wänden; je Lage werden sie einmal gerechnet, das Ergebnis
## bleibt gleich. Schlüssel ist die ganze Lage ("lage"); wer sucht, nimmt das Netz heraus (zwei Fäden: Regeln und Bild)
static var _netze: Array[Dictionary] = []
static var _netze_schutz := Mutex.new()


static func _nimm_netz(r: float, rand: PackedVector2Array, sperren: Array, waende: Array) -> Dictionary:
	var lage := var_to_bytes([r, rand, sperren, waende, wand_ab_start])
	_netze_schutz.lock()
	for i in _netze.size():
		if _netze[i]["lage"] == lage:
			var da: Dictionary = _netze.pop_at(i)
			_netze_schutz.unlock()
			return da
	_netze_schutz.unlock()
	return {"lage": lage, "ecken": _ecken(r, rand, sperren, waende), "frei": {}, "von": Vector2.INF, "start": {}}


static func _gib_netz(netz: Dictionary) -> void:
	_netze_schutz.lock()
	_netze.push_front(netz)
	if _netze.size() > NETZE:
		_netze.pop_back()
	_netze_schutz.unlock()


static func strecke_strecke(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> float:
	if a.distance_to(b) > GLEICH and c.distance_to(d) > GLEICH and Geometry2D.segment_intersects_segment(a, b, c, d) != null:
		return 0.0
	var m := INF
	m = minf(m, a.distance_to(Geometry2D.get_closest_point_to_segment(a, c, d)))
	m = minf(m, b.distance_to(Geometry2D.get_closest_point_to_segment(b, c, d)))
	m = minf(m, c.distance_to(Geometry2D.get_closest_point_to_segment(c, a, b)))
	m = minf(m, d.distance_to(Geometry2D.get_closest_point_to_segment(d, a, b)))
	return m


## Abstand der Strecke [a]–[b] zum Rand der Sperre [s] (0: berührt oder liegt darin)
static func abstand(a: Vector2, b: Vector2, s: Dictionary) -> float:
	if s.has("vieleck"):
		var v: PackedVector2Array = s["vieleck"]
		if Geometry2D.is_point_in_polygon(a, v) or Geometry2D.is_point_in_polygon(b, v):
			return 0.0
		var m := INF
		for i in v.size():
			m = minf(m, strecke_strecke(a, b, v[i], v[(i + 1) % v.size()]))
		return m
	if s.has("kapsel"):
		var k: Array = s["kapsel"]
		return maxf(0.0, strecke_strecke(a, b, k[0], k[1]) - float(k[2]))
	var p: Vector2 = s["p"]
	return maxf(0.0, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) - float(s["r"]))


## der Punkt der Sperre [s], der [q] am nächsten liegt (für „weg von der Sperre“)
static func _naechster_punkt(q: Vector2, s: Dictionary) -> Vector2:
	if s.has("vieleck"):
		var v: PackedVector2Array = s["vieleck"]
		var best := v[0]
		for i in v.size():
			var c := Geometry2D.get_closest_point_to_segment(q, v[i], v[(i + 1) % v.size()])
			if c.distance_to(q) < best.distance_to(q):
				best = c
		return best
	if s.has("kapsel"):
		var k: Array = s["kapsel"]
		return Geometry2D.get_closest_point_to_segment(q, k[0], k[1])
	return s["p"]


## ist die Strecke [a]–[b] für die Breite [r] frei von [sperren] und [waende]? [ab_start]: wer bei [a] schon enger an einer Sperre
## steht als [r] (am Gegner, neben dem Gefährten), darf von ihr weg; [bis_ziel]: dasselbe für [b] (Platz am Ziel).
## Für Wände gilt [ab_start] ebenso (Bello 25.12., Grimmzahn am Rand): die Ebene lässt eine Figur nach ihrer Form stehen
## (ebene.gd im_rand), ihr Punkt kann darum enger am Rand liegen als [r]; von dort fand die Suche sonst gar keinen Weg, auch
## keinen für den Durchbruch. Durch die Wand führt so kein Weg: erlaubt ist nur weg von ihr oder an ihr entlang
static func frei(a: Vector2, b: Vector2, r: float, sperren: Array, waende: Array, ab_start := false, bis_ziel := false) -> bool:
	# eine Wand neben dem um [r] geweiteten Kasten der Strecke ist weiter als [r] weg: die genaue Rechnung käme auf dasselbe
	var lo := a.min(b) - Vector2(r, r)
	var hi := a.max(b) + Vector2(r, r)
	for w: Array in waende:
		var wa: Vector2 = w[0]
		var wb: Vector2 = w[1]
		if (wa.x < lo.x and wb.x < lo.x) or (wa.x > hi.x and wb.x > hi.x) or (wa.y < lo.y and wb.y < lo.y) or (wa.y > hi.y and wb.y > hi.y):
			continue
		if strecke_strecke(a, b, w[0], w[1]) >= r - GLEICH:
			continue
		var okw := false
		if ab_start and wand_ab_start and strecke_strecke(a, a, w[0], w[1]) < r - GLEICH:
			var cw := Geometry2D.get_closest_point_to_segment(a, w[0], w[1])
			if (b - a).dot(a - cw) >= -GLEICH:     # weg von der Wand
				var aw := a.move_toward(b, r)
				okw = aw.distance_to(b) < GLEICH or strecke_strecke(aw, b, w[0], w[1]) >= minf(r, strecke_strecke(aw, aw, w[0], w[1])) - GLEICH
		if not okw:
			return false
	for s: Dictionary in sperren:
		if abstand(a, b, s) >= r - GLEICH:
			continue
		var ok := false
		if ab_start and abstand(a, a, s) < r - GLEICH:
			var c := _naechster_punkt(a, s)
			if (b - a).dot(a - c) >= -GLEICH:     # weg von der Sperre
				var a2 := a.move_toward(b, r)
				ok = a2.distance_to(b) < GLEICH or abstand(a2, b, s) >= minf(r, abstand(a2, a2, s)) - GLEICH
		if not ok and bis_ziel and abstand(b, b, s) < r - GLEICH:
			var c2 := _naechster_punkt(b, s)
			if (a - b).dot(b - c2) >= -GLEICH:
				var b2 := b.move_toward(a, r)
				ok = b2.distance_to(a) < GLEICH or abstand(a, b2, s) >= minf(r, abstand(b2, b2, s)) - GLEICH
		if not ok:
			return false
	return true


static func _geweitet(v: PackedVector2Array, um: float) -> Array:
	var aus := Geometry2D.offset_polygon(v, um, Geometry2D.JOIN_MITER)
	if um > 0.0:
		for p: PackedVector2Array in aus:
			for q: Vector2 in p:
				if Geometry2D.is_point_in_polygon(q, v):     # falscher Umlaufsinn: anders herum
					var u := v.duplicate()
					u.reverse()
					return Geometry2D.offset_polygon(u, um, Geometry2D.JOIN_MITER)
	return aus


## Ecken, über die ein Weg der Breite [r] führen kann
static func _ecken(r: float, rand: PackedVector2Array, sperren: Array, waende: Array) -> PackedVector2Array:
	var roh := PackedVector2Array()
	var um := r + LUFT
	for s: Dictionary in sperren:
		if s.has("vieleck"):
			for p: PackedVector2Array in _geweitet(s["vieleck"], um):
				roh.append_array(p)
		else:
			var enden: Array = [s["kapsel"][0], s["kapsel"][1]] if s.has("kapsel") else [s["p"]]
			var rs := float(s["kapsel"][2]) if s.has("kapsel") else float(s["r"])
			var weit := (rs + um) / cos(PI / ECKEN)
			for e: Vector2 in enden:
				for i in ECKEN:
					roh.append(e + Vector2.from_angle(TAU * (i + 0.5) / ECKEN) * weit)
	if rand.size() >= 3:
		for p: PackedVector2Array in Geometry2D.offset_polygon(rand, -um, Geometry2D.JOIN_MITER):
			roh.append_array(p)
	var aus := PackedVector2Array()
	for q: Vector2 in roh:
		if rand.size() >= 3 and not Geometry2D.is_point_in_polygon(q, rand):
			continue
		if frei(q, q, r, sperren, waende):
			aus.append(q)
	return aus


## Zielpunkte hinter den Ausgängen [ausgaenge] ([[a, b], …]) für die Breite [r]: je RASTER einer, [r] von den Enden weg, [r] + LUFT
## hinter der Linie (nach außen, vom Inneren des Rands weg)
static func ausgang_ziele(r: float, rand: PackedVector2Array, ausgaenge: Array) -> PackedVector2Array:
	var aus := PackedVector2Array()
	for g: Array in ausgaenge:
		var a: Vector2 = g[0]
		var b: Vector2 = g[1]
		var l := a.distance_to(b)
		if l < GLEICH:
			continue
		var u := (b - a) / l
		var n := u.orthogonal()
		if Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.01, rand):
			n = -n
		var innen := minf(r, l * 0.5)
		var zahl := maxi(1, ceili((l - 2.0 * innen) / RASTER))
		for i in zahl + 1:
			aus.append(a + u * (innen + (l - 2.0 * innen) * float(i) / zahl) + n * (r + LUFT))
	return aus


## kürzester freier Weg von [von] zu einem der [ziele]: die Punkte nach [von] bis zum Ziel; leer: kein Weg.
## [ziel_draussen]: die Ziele liegen hinter einem Ausgang (nicht im Rand)
static func suche(von: Vector2, ziele: PackedVector2Array, r: float, rand: PackedVector2Array, sperren: Array, waende: Array, ziel_draussen := false) -> PackedVector2Array:
	if ziele.is_empty():
		return PackedVector2Array()
	# der häufige Fall zuerst: gerade zum nächsten Ziel
	var nach := Array(ziele)
	nach.sort_custom(func(a: Vector2, b: Vector2) -> bool: return von.distance_to(a) < von.distance_to(b))
	if frei(von, nach[0], r, sperren, waende, true, true):
		return PackedVector2Array([nach[0]])
	var netz := _nimm_netz(r, rand, sperren, waende)
	var weg := _suche_im(netz, von, ziele, r, rand, sperren, waende, ziel_draussen)
	_gib_netz(netz)
	return weg


## der Weg über die Ecken von [netz] (_nimm_netz)
static func _suche_im(netz: Dictionary, von: Vector2, ziele: PackedVector2Array, r: float, rand: PackedVector2Array, sperren: Array, waende: Array, ziel_draussen: bool) -> PackedVector2Array:
	if netz["von"] != von:
		netz["von"] = von
		netz["start"] = {}
	var frei_ecken: Dictionary = netz["frei"]
	var frei_start: Dictionary = netz["start"]
	var pts := PackedVector2Array([von])
	pts.append_array(netz["ecken"])
	var erstes_ziel := pts.size()
	for z: Vector2 in ziele:
		if ziel_draussen or rand.size() < 3 or Geometry2D.is_point_in_polygon(z, rand):
			pts.append(z)
	var n := pts.size()
	if erstes_ziel == n:
		return PackedVector2Array()
	var h := PackedFloat32Array()
	h.resize(n)
	for i in n:
		var m := INF
		for j in range(erstes_ziel, n):
			m = minf(m, pts[i].distance_to(pts[j]))
		h[i] = m
	var g := PackedFloat32Array()
	g.resize(n)
	g.fill(INF)
	var vor := PackedInt32Array()
	vor.resize(n)
	vor.fill(-1)
	var zu := PackedByteArray()
	zu.resize(n)
	var offen := [0]
	g[0] = 0.0
	while not offen.is_empty():
		var bi := 0
		for i in offen.size():
			if g[offen[i]] + h[offen[i]] < g[offen[bi]] + h[offen[bi]] - GLEICH * 0.001:
				bi = i
		var k: int = offen[bi]
		offen.remove_at(bi)
		if k >= erstes_ziel:
			var weg := PackedVector2Array()
			while k > 0:
				weg.append(pts[k])
				k = vor[k]
			weg.reverse()
			return weg
		zu[k] = 1
		for m in range(1, n):
			if zu[m] == 1 or m == k:
				continue
			var ng := g[k] + pts[k].distance_to(pts[m])
			if ng >= g[m] - GLEICH * 0.001:
				continue
			if m >= erstes_ziel:
				if not frei(pts[k], pts[m], r, sperren, waende, k == 0, true):
					continue
			else:
				var merk := frei_start if k == 0 else frei_ecken
				var strecke := Vector2i(k, m)
				if not merk.has(strecke):
					merk[strecke] = frei(pts[k], pts[m], r, sperren, waende, k == 0, false)
				if not merk[strecke]:
					continue
			if g[m] == INF:
				offen.append(m)
			g[m] = ng
			vor[m] = k
	return PackedVector2Array()
