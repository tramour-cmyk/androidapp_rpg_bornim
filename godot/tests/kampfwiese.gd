extends SceneTree
# Blumen im Waldkampf (Bello 28.12., 19:00): an allen sechs Waldorten kein Gras und keine Blume in Wasser, Büschen und Steinen, keine
# Blume vor den Startplätzen der Gegner, so viele Blumenstellen wie vorher und der Fleck je Ort anders. Legt ein dichtes Raster an
# Stellen in kampf/kampfwiese.gd, ohne Bild und ohne Gras-Kit.
# Aufruf: im Ordner godot mit -s res://tests/kampfwiese.gd; massgeblich ist die Zeile KAMPFWIESE.

const ORTE := {"lichtung": "", "waldrand": "-waldrand", "teich": "-teich", "baum": "-baum", "felsen": "-felsen", "steinkreis": "-steinkreis"}
const KAMERA := Vector2(-13.0, 7.5)     # kampfort.gd _grass cam_l
const GEGNER: Array[Vector2] = [Vector2(1.5, -1.0), Vector2(1.5, 1.0), Vector2(3.0, 0.0)]

var fehler := 0

func _initialize() -> void:
	_alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

func _alles() -> void:
	var d := Kampfwiese.daten()
	for o: String in ORTE: _pruef("%s: Fleck in den Daten" % o, (d["fleck"] as Dictionary).has(o))
	if not FileAccess.file_exists("res://kampf/daten/kampfort-wald.bin"):
		print("KAMPFWIESE ohne Daten (kampf/daten fehlt), %d Fehler" % fehler)
		quit(1 if fehler else 0)
		return
	var stellen: Array[Vector3] = []
	for x in range(-20, 40):
		for y in range(-30, 30): stellen.append(Vector3(x * 0.5 + 0.13, 0.0, y * 0.5 + 0.21))
	var muster := {}
	for o: String in ORTE:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_buffer(FileAccess.get_file_as_bytes("res://kampf/daten/kampfort-wald%s.bin" % ORTE[o]), "", st) != OK:
			_pruef("%s: Netz lesbar" % o, false)
			continue
		var wald := doc.generate_scene(st) as Node3D
		var t0 := Time.get_ticks_usec()
		var e := Kampfwiese.ordne(o, wald, stellen, GEGNER, KAMERA)
		print("%s: %.0f ms" % [o, (Time.get_ticks_usec() - t0) / 1000.0])
		var frei: Array[Vector3] = e[0]
		var art: PackedByteArray = e[1]
		# Gegenprobe ohne das Raster: jede Stelle gegen die niedrigen Ecken von Laub, Stein und Wasser
		var ecken := {}
		for g: MeshInstance3D in wald.find_children("*", "MeshInstance3D", true, false):
			for i in g.mesh.get_surface_count():
				for v: Vector3 in g.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
					if v.y < float(d["niedrig"]): ecken[Vector2i((Vector2(v.x, v.z) * 10.0).round())] = true     # auf 10 cm
		var drin := frei.filter(func(p: Vector3) -> bool: return ecken.has(Vector2i((Vector2(p.x, p.z) * 10.0).round())))
		_pruef("%s: nichts in Wasser, Busch und Stein" % o, frei.size() < stellen.size() and not ecken.is_empty() and drin.is_empty(), "%d von %d Stellen frei, %d falsch" % [frei.size(), stellen.size(), drin.size()])
		var blumen := PackedVector2Array()
		var davor := 0
		for i in frei.size():
			var p := Vector2(frei[i].x, frei[i].z)
			if art[i] == Kampfwiese.BLUMEN: blumen.append(p)
			if art[i] == Kampfwiese.NUR_GRAS: continue
			for g in GEGNER:
				if p.distance_to(g) < 0.5 or p.distance_to(g + (KAMERA - g).normalized()) < 0.5: davor += 1
		_pruef("%s: keine Blume vor den Gegnern" % o, davor == 0, "%d" % davor)
		var vorher := stellen.filter(func(s: Vector3) -> bool: return Kampfwiese.fleck(Vector2(s.x, s.z)) > float(d["fleck_ab"])).size()
		_pruef("%s: so viele Blumenstellen wie vorher" % o, blumen.size() == vorher, "%d, vorher %d" % [blumen.size(), vorher])
		muster[o] = blumen
		wald.free()
	for a: String in muster:
		for b: String in muster:
			if a >= b: continue
			var gleich := 0
			for p: Vector2 in muster[a]:
				if (muster[b] as PackedVector2Array).has(p): gleich += 1
			_pruef("%s und %s: Fleck anders" % [a, b], gleich < muster[a].size() * 0.5, "%d von %d gleich" % [gleich, muster[a].size()])
	print("KAMPFWIESE %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)
