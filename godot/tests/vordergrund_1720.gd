extends SceneTree
# 1720 (Chef 18.11., 23:14: „Vordergrund deckt bis zur halben Bildfläche schwarz ab“; 03.12., 06:13: „Lösung 3 m bleibt“): im Wald gibt
# Laub und Stamm vor dem Helden den Boden um ihn frei (toon.gdshader „vorn“, Zahlen daten/vordergrund.json). Geprüft ohne Bild:
# (1) nur die Karten der Datei bekommen die Werte, und dort nur das Laub: Haus, Brunnen und Stand (Gruppen) bleiben stehen; (2) an jeder Stelle und Drehung trägt jede Zelle,
# von der der Shader etwas ausblenden würde, ihre Durchsicht: eine vergessene Zelle bliebe als schwarzes Stück stehen; (3) weit weg
# bleiben Zellen deckend (Zeichenzeit). Braucht godot/daten wie im Bau. Massgeblich ist die Zeile VORDERGRUND1720.

const JEDE := 11       # jede elfte begehbare Kachel
const BETROFFEN := 5   # mindestens an jeder fünften Stelle steht Laub davor, sonst prüft der Test nichts
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://daten/vordergrund.json"))
	pruefe(d is Dictionary, "daten/vordergrund.json da")
	if d is Dictionary:
		for ort in [["village", Vector2i(12, 12)], ["cave", Vector2i(10, 9)], ["forest", Vector2i(11, 19)], ["deep_forest", Vector2i(10, 11)]]:
			spiel.betrete(ort[0], ort[1], "DOWN")
			for i in 5: await process_frame
			var g: Gebiet = spiel.gebiet
			var soll: bool = ort[0] in d["karten"]
			var mit := 0
			for m in g.laub:
				var v = m.get_shader_parameter("vorn")
				if v != null and v.x >= 0.0 and v.z == d["umkreis"] and v.y == d["deckkraft"]: mit += 1
			pruefe(mit == (g.laub.size() if soll else 0), "%s: %d von %d Laubstoffen mit freiem Vordergrund, soll %s" % [ort[0], mit, g.laub.size(), "alle" if soll else "keiner"])
			var haus := 0
			for key in g.gruppen:
				for e in g.gruppen[key]["mats"]:
					if e["m"] not in g.laub and e["m"].get_shader_parameter("vorn") != null: haus += 1
			pruefe(haus == 0, "%s: kein Haus, Brunnen oder Stand wird ausgeblendet (%d)" % [ort[0], haus])
			if soll: _zellen(spiel, g, d, ort[0])
	print("VORDERGRUND1720 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _zellen(spiel, g: Gebiet, d: Dictionary, id: String) -> void:
	var ecken := []   # je Zelle die Ecken ihrer Laubflächen in der Welt
	for z in g.zellen:
		var mi: MeshInstance3D = z["mi"]
		var p := PackedVector3Array()
		for i in mi.mesh.get_surface_count():
			if z["durch"][i] in g.laub: p.append_array(mi.global_transform * (mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		ecken.append(p)
	var stellen := 0
	var betroffen := 0
	var vergessen := 0
	var deckend := 0
	var n := 0
	for y in g.karte.hoehe:
		for x in g.karte.breite:
			if not g.karte.begehbar(Vector2i(x, y)): continue
			n += 1
			if n % JEDE: continue
			var fuss: Vector3 = g.karte.kachel_pos(Vector2i(x, y))
			spiel.kamera.rotation_degrees = Vector3(spiel.kamera.neigung, spiel.kamera.NORD + 45.0 * (stellen % 8), 0)
			spiel.kamera.force_update_transform()
			var zur: Vector3 = spiel.kamera.global_basis.z
			g.zellen_nah(fuss)
			stellen += 1
			for i in ecken.size():
				if not g.zellen[i]["nah"]: deckend += 1
				if _nahe(g.zellen[i]["box"], fuss) and _frei(ecken[i], fuss, zur, d): betroffen += 1
				else: continue
				if not g.zellen[i]["nah"]: vergessen += 1
	pruefe(betroffen > stellen / BETROFFEN and vergessen == 0, "%s: %d Stellen, %d Zellen mit freiem Vordergrund, davon ohne Durchsicht %d" % [id, stellen, betroffen, vergessen])
	pruefe(deckend * 2 > stellen * ecken.size(), "%s: %d von %d Zellen bleiben deckend" % [id, deckend, stellen * ecken.size()])

# nur Tempo: Zellen, deren Grundriss weiter weg liegt als jeder Baum hoch ist, können den Boden am Helden nicht verdecken
const FERN := 16.0
func _nahe(box: AABB, fuss: Vector3) -> bool:
	return box.grow(FERN).has_point(fuss)

# wie toon.gdshader: weiter als „ab“ vor dem Helden, und der Sehstrahl trifft den Boden innerhalb des Umkreises (hinter dem Helden zählt nur quer)
func _frei(p: PackedVector3Array, fuss: Vector3, zur: Vector3, d: Dictionary) -> bool:
	var w := Vector2(zur.x, zur.z).normalized()
	for e in p:
		var r := e - fuss
		var b := Vector2(r.x - zur.x * r.y / zur.y, r.z - zur.z * r.y / zur.y)
		if Vector2(r.x, r.z).dot(w) > float(d["ab"]) + float(d["kante"][0]) and Vector2(b.cross(w), maxf(b.dot(w), 0.0)).length() < float(d["umkreis"]) + float(d["kante"][1]): return true
	return false
