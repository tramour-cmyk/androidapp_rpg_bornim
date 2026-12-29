extends SceneTree
# 1720 (Chef 18.11., 23:14: „Vordergrund deckt bis zur halben Bildfläche schwarz ab“; 03.12., 06:13: „Lösung 3 m bleibt“): im Wald gibt
# ein Baum vor dem Helden, der den Boden um ihn verdeckt, als Ganzes frei (toon.gdshader „vorn“, Standort und Höhe je Baum in UV2 aus
# dorf.py je_baum, Zahlen daten/vordergrund.json). Geprüft ohne Bild, für beide Arten der Datei (ganzer Baum, Rand je Bildpunkt):
# (1) nur die Karten der Datei bekommen die Werte, und dort nur das Laub: Haus, Brunnen und Stand (Gruppen) bleiben stehen; (2) an jeder Stelle und Drehung trägt jede Zelle,
# von der der Shader etwas ausblenden würde, ihre Durchsicht: eine vergessene Zelle bliebe als schwarzes Stück stehen; (3) weit weg
# bleiben Zellen deckend (Zeichenzeit); (4) die Bäume kennen ihren Standort, und was den Boden im Umkreis verdeckt, ist ganz weg, nicht
# halb. Braucht godot/daten wie im Bau. Massgeblich ist die Zeile VORDERGRUND1720.

const JEDE := 11       # jede elfte begehbare Kachel
const BETROFFEN := 5   # mindestens an jeder fünften Stelle steht Laub davor, sonst prüft der Test nichts
const GANZ := 0.98     # so viel der verdeckenden Punkte gehört zu Bäumen, die ganz weg sind (einzelne Äste ragen über „krone“ hinaus)
const BAEUME := 20     # so viele Bäume hat jede Karte der Datei mindestens
const BAUM_NULL := 500.0
const BAUM_TEIL := 1000.0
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
				if v != null and is_equal_approx(v.x, d["umkreis"]) and absf(v.y - d["brust"]) < 0.001 and absf(m.get_shader_parameter("vorn_krone") - d["krone"]) < 0.001: mit += 1
			pruefe(mit == (g.laub.size() if soll else 0), "%s: %d von %d Laubstoffen mit freiem Vordergrund, soll %s" % [ort[0], mit, g.laub.size(), "alle" if soll else "keiner"])
			var haus := 0
			for key in g.gruppen:
				for e in g.gruppen[key]["mats"]:
					if e["m"] not in g.laub and e["m"].get_shader_parameter("vorn") != null: haus += 1
			pruefe(haus == 0, "%s: kein Haus, Brunnen oder Stand wird ausgeblendet (%d)" % [ort[0], haus])
			if soll:
				for art in d["arten"]:
					Gebiet.vordergrund(ort[0])["art"] = art
					d["art"] = art
					_zellen(spiel, g, d, ort[0])
	print("VORDERGRUND1720 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _zellen(spiel, g: Gebiet, d: Dictionary, id: String) -> void:
	var ecken := []   # je Zelle: Standort (x, Höhe, z) je Baum -> Ecken in der Welt
	var baeume := {}
	for z in g.zellen:
		var mi: MeshInstance3D = z["mi"]
		var je := {}
		for i in mi.mesh.get_surface_count():
			if z["durch"][i] not in g.laub: continue
			var f := mi.mesh.surface_get_arrays(i)
			if f[Mesh.ARRAY_TEX_UV2] == null: continue
			var p: PackedVector3Array = mi.global_transform * (f[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var u: PackedVector2Array = f[Mesh.ARRAY_TEX_UV2]
			for k in p.size():
				if u[k].x <= 0.0: continue
				if u[k] not in je: je[u[k]] = PackedVector3Array()
				je[u[k]].append(p[k])
		var fertig := {}
		for u in je: fertig[Vector3(fmod(u.x, BAUM_TEIL) - BAUM_NULL, floorf(u.x / BAUM_TEIL) * 0.1, u.y - BAUM_NULL)] = je[u]
		baeume.merge(fertig)
		ecken.append(fertig)
	pruefe(baeume.size() >= BAEUME, "%s: %d Bäume kennen ihren Standort" % [id, baeume.size()])
	var punkte := 0
	var ganz := 0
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
				if not _nahe(g.zellen[i]["box"], fuss): continue
				var frei := false
				for b in ecken[i]:
					var w := _weicht(b, fuss, zur, d)
					if w > 0.0 and (d["art"] == "baum" or _deckt(ecken[i][b], fuss, zur, float(d["umkreis"]) + float(d["arten"]["rand"]["weich"])) > 0): frei = true
					if d["art"] == "baum" and _vor(b, fuss, zur) >= float(d["ab"][1]):
						var k := _deckt(ecken[i][b], fuss, zur, d["umkreis"])
						punkte += k
						if w > 0.999: ganz += k
				if not frei: continue
				betroffen += 1
				if not g.zellen[i]["nah"]: vergessen += 1
	pruefe(betroffen > stellen / BETROFFEN and vergessen == 0, "%s (%s): %d Stellen, %d Zellen mit freiem Vordergrund, davon ohne Durchsicht %d" % [id, d["art"], stellen, betroffen, vergessen])
	pruefe(deckend * 2 > stellen * ecken.size(), "%s: %d von %d Zellen bleiben deckend" % [id, deckend, stellen * ecken.size()])
	if d["art"] == "baum": pruefe(ganz >= GANZ * punkte and punkte > 0, "%s: %d von %d Punkten vor dem Boden im Umkreis sind ganz weg" % [id, ganz, punkte])

# nur Tempo: Zellen, deren Grundriss weiter weg liegt als jeder Baum hoch ist, können den Boden am Helden nicht verdecken
const FERN := 16.0
func _nahe(box: AABB, fuss: Vector3) -> bool:
	return box.grow(FERN).has_point(fuss)

# so weit steht der Stamm vor dem Helden
func _vor(b: Vector3, fuss: Vector3, zur: Vector3) -> float:
	return Vector2(b.x - fuss.x, b.z - fuss.z).dot(Vector2(zur.x, zur.z).normalized())

# wie toon.gdshader vertex(): so weit weicht der Baum (0 bis 1); beim Rand entscheidet danach der Bildpunkt
func _weicht(b: Vector3, fuss: Vector3, zur: Vector3, d: Dictionary) -> float:
	var hin := Vector2(zur.x, zur.z).normalized()
	var r := Vector2(b.x - fuss.x, b.z - fuss.z)
	var vor := r.dot(hin)
	var w := smoothstep(float(d["ab"][0]), float(d["ab"][1]), vor)
	if d["art"] == "rand": return w
	var rest := Vector2(maxf(absf(r.cross(hin)) - float(d["krone"]), 0.0), maxf(vor - b.y * Vector2(zur.x, zur.z).length() / zur.y, 0.0))
	return w * (1.0 - smoothstep(float(d["umkreis"]), float(d["umkreis"]) + float(d["arten"]["baum"]["weich"]), rest.length()))

# so viele Ecken verdecken längs der Sehachse den Boden im Umkreis (hinter dem Helden zählt nur quer)
func _deckt(p: PackedVector3Array, fuss: Vector3, zur: Vector3, umkreis: float) -> int:
	var hin := Vector2(zur.x, zur.z).normalized()
	var n := 0
	for e in p:
		var r := e - fuss
		var b := Vector2(r.x - zur.x * r.y / zur.y, r.z - zur.z * r.y / zur.y)
		if Vector2(b.cross(hin), maxf(b.dot(hin), 0.0)).length() < umkreis: n += 1
	return n
