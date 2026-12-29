extends SceneTree
# 1720 (Chef 18.11., 23:14: „Vordergrund deckt bis zur halben Bildfläche schwarz ab“; 03.12., 06:13: „Lösung 3 m bleibt“): im Wald gibt
# ein Baum vor dem Helden, der den Boden um ihn verdeckt, als Ganzes frei (toon.gdshader „vorn“, Standort und Höhe je Baum in UV2 aus
# dorf.py je_baum, Zahlen daten/vordergrund.json). Geprüft ohne Bild:
# (1) nur die Karten der Datei bekommen die Werte, und dort nur das Laub: Haus, Brunnen und Stand (Gruppen) bleiben stehen; (2) an jeder Stelle und Drehung kennen die
# Stoffe jeder Zelle, in der ein Baum weicht, den Helden: eine vergessene Zelle bliebe als schwarzes Stück stehen; (3) weit weg
# bleiben Zellen bei einem Durchgang (Zeichenzeit); (4) die Bäume kennen ihren Standort, und was den Boden im Umkreis verdeckt, ist ganz weg, nicht
# halb; (5) der Standort stimmt nach dem Laden (lade_glb verdichtet UV) mit dem Fuß des Stamms überein, und Stamm und Krone lesen denselben;
# (6) steht der Held, ist jeder Baum ganz da oder ganz weg, geht er, ist der Übergang wieder weich. Braucht godot/daten wie im Bau. Massgeblich ist die Zeile VORDERGRUND1720.

const JEDE := 11       # jede elfte begehbare Kachel
const BETROFFEN := 5   # mindestens an jeder fünften Stelle steht Laub davor, sonst prüft der Test nichts
const GANZ := 0.98     # so viel der verdeckenden Punkte gehört zu Bäumen, die ganz weg sind (einzelne Äste ragen über „krone“ hinaus)
const BAEUME := 20     # so viele Bäume hat jede Karte der Datei mindestens
const BAUM_NULL := 32.0     # wie toon.gdshader und dorf.py
const BAUM_TEIL := 128.0
const BAUM_RASTER := 8.0
const DANEBEN := 0.2   # so weit (m) liegt der Standort höchstens neben der Mitte der untersten Rindenpunkte
const UNTEN := 0.05    # so hoch (m) über dem tiefsten zählt ein Rindenpunkt zum Fuß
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
				if v != null and is_equal_approx(v.x, d["umkreis"]) and is_equal_approx(v.y, d["weich"]) and absf(m.get_shader_parameter("vorn_krone") - d["krone"]) < 0.001: mit += 1
			pruefe(mit == (g.laub.size() if soll else 0), "%s: %d von %d Laubstoffen mit freiem Vordergrund, soll %s" % [ort[0], mit, g.laub.size(), "alle" if soll else "keiner"])
			var haus := 0
			for key in g.gruppen:
				for e in g.gruppen[key]["mats"]:
					if e["m"] not in g.laub and e["m"].get_shader_parameter("vorn") != null: haus += 1
			pruefe(haus == 0, "%s: kein Haus, Brunnen oder Stand wird ausgeblendet (%d)" % [ort[0], haus])
			if soll:
				_ruhe(g, d, ort[0])
				_zellen(spiel, g, d, ort[0])
	print("VORDERGRUND1720 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _zellen(spiel, g: Gebiet, d: Dictionary, id: String) -> void:
	var ecken := []   # je Zelle: Standort (x, Höhe, z) je Baum -> Ecken in der Welt
	var rinde := {}   # Standort -> Rindenpunkte, über alle Zellen (der Stamm kann in der Nachbarzelle liegen)
	var krone := {}
	var fremd := 0
	for z in g.zellen:
		var mi: MeshInstance3D = z["mi"]
		var je := {}
		for i in mi.mesh.get_surface_count():
			var f := mi.mesh.surface_get_arrays(i)
			if f[Mesh.ARRAY_TEX_UV2] == null: continue
			var p: PackedVector3Array = mi.global_transform * (f[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var u: PackedVector2Array = f[Mesh.ARRAY_TEX_UV2]
			var ist_rinde := mi.mesh.surface_get_material(i).resource_name.begins_with("rinde")
			for k in p.size():
				if u[k].x <= 0.0: continue
				if z["durch"][i] not in g.laub:
					fremd += 1
					continue
				var w := (u[k] * BAUM_RASTER).round() / BAUM_RASTER
				var b := Vector3(fmod(w.x, BAUM_TEIL) - BAUM_NULL, floorf(w.x / BAUM_TEIL) * 0.5, w.y - BAUM_NULL)
				if b not in je: je[b] = PackedVector3Array()
				je[b].append(p[k])
				var art: Dictionary = rinde if ist_rinde else krone
				if b not in art: art[b] = PackedVector3Array()
				art[b].append(p[k])
		ecken.append(je)
	var ohne := 0
	for b in krone: ohne += 0 if b in rinde else 1
	var weit := 0.0
	for b in rinde: weit = maxf(weit, _daneben(b, rinde[b]))
	pruefe(rinde.size() >= BAEUME and krone.size() >= BAEUME, "%s: %d Bäume kennen ihren Standort, %d mit Krone" % [id, rinde.size(), krone.size()])
	pruefe(ohne == 0, "%s: %d Kronen lesen einen anderen Standort als ihr Stamm" % [id, ohne])
	pruefe(weit <= DANEBEN, "%s: Standort höchstens %.2f m neben dem Fuß des Stamms" % [id, weit])
	pruefe(fremd == 0, "%s: %d Punkte eines Baums tragen keinen Laubstoff und blieben stehen" % [id, fremd])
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
			g.nah(true, fuss)
			stellen += 1
			for i in ecken.size():
				if not g.zellen[i]["nah"]: deckend += 1
				if not _nahe(g.zellen[i]["box"], fuss): continue
				var frei := false
				for b in ecken[i]:
					var w := _weicht(b, fuss, zur, d)
					if w > 0.0: frei = true
					if _vor(b, fuss, zur) >= float(d["ab"][1]):
						var k := _deckt(ecken[i][b], fuss, zur, d["umkreis"])
						punkte += k
						if w > 0.999: ganz += k
				if not frei: continue
				betroffen += 1
				if not _weichen(g.zellen[i], g, fuss, d): vergessen += 1
	pruefe(betroffen > stellen / BETROFFEN and vergessen == 0, "%s: %d Stellen, %d Zellen mit freiem Vordergrund, davon mit Bäumen, die stehen bleiben, %d" % [id, stellen, betroffen, vergessen])
	pruefe(deckend * 2 > stellen * ecken.size(), "%s: %d von %d Zellen bleiben deckend" % [id, deckend, stellen * ecken.size()])
	pruefe(ganz >= GANZ * punkte and punkte > 0, "%s: %d von %d Punkten vor dem Boden im Umkreis sind ganz weg" % [id, ganz, punkte])

# nur Tempo: Zellen, deren Grundriss weiter weg liegt als jeder Baum hoch ist, können den Boden am Helden nicht verdecken
const FERN := 16.0
func _nahe(box: AABB, fuss: Vector3) -> bool:
	return box.grow(FERN).has_point(fuss)

# die Baumstoffe, die die Zelle gerade trägt (Durchsicht oder deckender Zwilling), kennen Umkreis und Standort des Helden
func _weichen(z: Dictionary, g: Gebiet, fuss: Vector3, d: Dictionary) -> bool:
	for i in z["durch"].size():
		if z["durch"][i] not in g.laub: continue
		var m: ShaderMaterial = z["mi"].get_surface_override_material(i)
		var pos = m.get_shader_parameter("cut_pos")
		if m.get_shader_parameter("vorn") != Vector2(d["umkreis"], d["weich"]) or pos == null or not Vector2(pos.x, pos.z).is_equal_approx(Vector2(fuss.x, fuss.z)): return false
	return true

# so weit liegt der Standort neben der Mitte der untersten Rindenpunkte
func _daneben(b: Vector3, p: PackedVector3Array) -> float:
	var tief := INF
	for e in p: tief = minf(tief, e.y)
	var lo := Vector2(INF, INF)
	var hi := -lo
	for e in p:
		if e.y > tief + UNTEN: continue
		lo = lo.min(Vector2(e.x, e.z))
		hi = hi.max(Vector2(e.x, e.z))
	return ((lo + hi) * 0.5).distance_to(Vector2(b.x, b.z))

# (6) vorn_scharf an den Stoffen: im Stand nach „ruhe“ Sekunden scharf, beim Gehen und Drehen wieder weich
func _ruhe(g: Gebiet, d: Dictionary, id: String) -> void:
	var fuss := Vector3(5, 0, 5)
	var zur := Vector3(1, 1, 1).normalized()
	var schritt: float = float(d["ruhe"]) / 8.0
	var werte := []
	for lage in [[Vector3(1, 0, 0), 0.0], [Vector3.ZERO, 0.0], [Vector3.ZERO, 0.1]]:   # gehen, stehen, nur drehen
		for i in 10: g.vorn_ruhe(fuss + lage[0] * i, zur.rotated(Vector3.UP, lage[1] * i), schritt)
		for liste in [g.laub, g.zwilling.values()]: werte.append(float(liste[0].get_shader_parameter("vorn_scharf")))
	pruefe(werte.slice(0, 2) == [1.0, 1.0] and maxf(werte[2], werte[3]) < 0.01 and werte.slice(4) == [1.0, 1.0], "%s: Übergang beim Gehen %.3f, im Stand %.3f, beim Drehen %.3f" % [id, werte[0], werte[2], werte[4]])

# so weit steht der Stamm vor dem Helden
func _vor(b: Vector3, fuss: Vector3, zur: Vector3) -> float:
	return Vector2(b.x - fuss.x, b.z - fuss.z).dot(Vector2(zur.x, zur.z).normalized())

# wie toon.gdshader vertex(): so weit weicht der Baum (0 bis 1)
func _weicht(b: Vector3, fuss: Vector3, zur: Vector3, d: Dictionary) -> float:
	var hin := Vector2(zur.x, zur.z).normalized()
	var r := Vector2(b.x - fuss.x, b.z - fuss.z)
	var vor := r.dot(hin)
	var w := smoothstep(float(d["ab"][0]), float(d["ab"][1]), vor)
	var rest := Vector2(maxf(absf(r.cross(hin)) - float(d["krone"]), 0.0), maxf(vor - b.y * Vector2(zur.x, zur.z).length() / zur.y, 0.0))
	return w * (1.0 - smoothstep(float(d["umkreis"]), float(d["umkreis"]) + float(d["weich"]), rest.length()))

# so viele Ecken verdecken längs der Sehachse den Boden im Umkreis (hinter dem Helden zählt nur quer)
func _deckt(p: PackedVector3Array, fuss: Vector3, zur: Vector3, umkreis: float) -> int:
	var hin := Vector2(zur.x, zur.z).normalized()
	var n := 0
	for e in p:
		var r := e - fuss
		var b := Vector2(r.x - zur.x * r.y / zur.y, r.z - zur.z * r.y / zur.y)
		if Vector2(b.cross(hin), maxf(b.dot(hin), 0.0)).length() < umkreis: n += 1
	return n
