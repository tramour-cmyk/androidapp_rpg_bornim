# Kampfkamera Teil 2 (Thread Martin, Chef 14.12., 16:20 „ob wir das mal irgendwann drehen können … automatisiert … wenn der Held am
# Zug ist, dass der Spieler selber die Kamera frei drehen kann, wie auf der Geländekarte“): aus welchem Drehwinkel um die Mitte der
# Arena Handelnder und Ziel frei zu sehen sind. Gerechnet auf der Ebene (Grundriss, Meter): Sichtlinien von der Kamera zu den Figuren
# im Fokus gegen andere stehende Figuren (Kreis) und Hindernisse der Ebene, die höher als eine Grenze sind. Kein Bild, keine Zufälle.
extends RefCounted


## Bester Winkel (Grad) aus [kandidaten] (Grad). [kamera_bei] (Callable Grad -> Vector2) gibt die Kamera im Grundriss, [ziele] die
## Punkte der Figuren im Fokus, [andere] [[Punkt, Radius], …] der übrigen stehenden Figuren, [hindernisse] wie ebene.gd (p/r oder
## vieleck, hoehe), [jetzt] der jetzige Winkel. Kosten: jede verdeckte Sichtlinie zählt 1000, dazu der Drehweg vom jetzigen Winkel.
static func waehle(kandidaten: Array, kamera_bei: Callable, ziele: Array, andere: Array, hindernisse: Array, hoehe_min: float, jetzt: float) -> float:
	var best := jetzt
	var best_k := INF
	for w: float in kandidaten:
		var c: Vector2 = kamera_bei.call(w)
		var k := absf(angle_difference(deg_to_rad(jetzt), deg_to_rad(w)))
		for z: Vector2 in ziele:
			if verdeckt(c, z, andere, hindernisse, hoehe_min):
				k += 1000.0
		if k < best_k:
			best_k = k
			best = w
	return best


## Ist die Sichtlinie von [c] nach [z] im Grundriss verdeckt (von einer Figur oder einem hohen Hindernis zwischen beiden)?
static func verdeckt(c: Vector2, z: Vector2, andere: Array, hindernisse: Array, hoehe_min: float) -> bool:
	for o: Array in andere:
		var p: Vector2 = o[0]
		if p.distance_to(z) < 0.05:
			continue
		var q := Geometry2D.get_closest_point_to_segment(p, c, z)
		if q.distance_to(p) < float(o[1]) and q.distance_to(z) > float(o[1]):
			return true
	for h: Dictionary in hindernisse:
		if float(h.get("hoehe", 0.0)) < hoehe_min:
			continue
		if h.has("p"):
			var p: Vector2 = h["p"]
			var q := Geometry2D.get_closest_point_to_segment(p, c, z)
			if q.distance_to(p) < float(h.get("r", 0.0)):
				return true
		elif h.has("vieleck"):
			var v: PackedVector2Array = h["vieleck"]
			for i in v.size():
				if Geometry2D.segment_intersects_segment(c, z, v[i], v[(i + 1) % v.size()]) != null:
					return true
	return false
