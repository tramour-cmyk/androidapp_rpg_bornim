# Raum und Flucht Schritt 3: vermisst die Kulisse eines Kampforts von oben (Werkzeug, kein Test). Je Kampfort ein Bild in der Ebene
# (x zum Gegner nach rechts, y quer nach unten, 40 Bildpunkte je Meter, Ausschnitt 20 × 16 m): rot = Kulisse zwischen 0,3 und 1,6 m
# Höhe (steht im Weg), blau = Wasser, weiß = Rechteck rand_m, gelb = Startplätze, grün/violett = Rand und Ausgänge aus
# regeln/kampforte.json, orange = Hindernisse der Daten. Dazu je Ort die Zahl der Zellen, an denen Daten und Kulisse sich widersprechen.
# Höhle (Chef 28.12., 16:17): gemessen wird der fertige Ort mit den Requisiten des Höhlenlichts (kampf/hoehlenlicht.gd): Feuer, Steine,
# Kisten, Pfosten und Standfackeln; Flammen und Pilze stehen nicht im Weg. Sie zählen ab STUECK_TIEF: auch durch einen flachen Stein oder den Steinkranz geht niemand.
# Run: godot --headless --path godot -s res://tests/kampfort_vermessen.gd -- --nach=<Ordner>
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const PPM := 40.0
const BX := 10.0
const BY := 8.0
const TIEF := 0.3
const HOCH := 1.6
const STUECK_TIEF := 0.05


func _initialize() -> void:
	_alles.call_deferred()


func _alles() -> void:
	var nach := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--nach="):
			nach = a.substr(7)
	var Kampfort: GDScript = load("res://kampf/kampfort.gd")
	var orte := []
	for p: String in Kampfort.PLAETZE:
		orte.append(["wald:" + p, "res://kampf/daten/kampfort-wald%s.bin" % ("" if p == "lichtung" else "-" + p)])
	for p: String in Kampfort.HOEHLENPLAETZE:
		orte.append(["hoehle:" + p, "res://kampf/daten/kampfort-hoehle-%s.bin" % p])
	for o: Array in orte:
		_ort(o[0], o[1], nach)
	quit(0)


func _px(p: Vector2) -> Vector2i:
	return Vector2i(int((p.x + BX) * PPM), int((p.y + BY) * PPM))


func _linie(img: Image, a: Vector2, b: Vector2, c: Color) -> void:
	var n := int(a.distance_to(b) * PPM * 2.0) + 1
	for i in n + 1:
		var q := _px(a.lerp(b, float(i) / n))
		if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height():
			img.set_pixelv(q, c)


func _ort(kennung: String, pfad: String, nach: String) -> void:
	if not FileAccess.file_exists(pfad):
		print("VERMESSEN %s: Modell fehlt (%s)" % [kennung, pfad])
		return
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_buffer(FileAccess.get_file_as_bytes(pfad), "", st) != OK:
		print("VERMESSEN %s: nicht lesbar" % kennung)
		return
	var n := doc.generate_scene(st) as Node3D
	if kennung.begins_with("hoehle:"):
		n.free()
		n = _hoehle(kennung.get_slice(":", 1))
	var w := int(2.0 * BX * PPM)
	var h := int(2.0 * BY * PPM)
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	img.fill(Color(0.08, 0.08, 0.08))
	var sperrt := {}
	var stoffe := {}
	for knoten: Node in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		var mi := knoten as MeshInstance3D
		var T := _welt(mi, n)
		var teil := _teil(mi)
		if teil == "nicht":
			continue
		var tief := TIEF if teil == "" else STUECK_TIEF
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s)
			var wasser := mat != null and "wasser" in mat.resource_name
			var stoff := 0     # fürs Rohbild: 1 Laub, 2 Rinde, 3 Stein, 0 sonst
			if mat != null:
				stoff = 1 if "laub" in mat.resource_name else (2 if "rinde" in mat.resource_name else (3 if "stein" in mat.resource_name or "fels" in mat.resource_name else 0))
			if teil == "feuer":
				stoff = 4
			elif teil != "":
				stoff = 5
			var arr := mi.mesh.surface_get_arrays(s)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var zahl := (I.size() if not I.is_empty() else V.size()) / 3
			for t in zahl:
				var a := T * V[I[t * 3] if not I.is_empty() else t * 3]
				var b := T * V[I[t * 3 + 1] if not I.is_empty() else t * 3 + 1]
				var c := T * V[I[t * 3 + 2] if not I.is_empty() else t * 3 + 2]
				var lo := minf(a.y, minf(b.y, c.y))
				var hi := maxf(a.y, maxf(b.y, c.y))
				var steht := hi > tief and lo < HOCH
				if not steht and not wasser:
					continue
				var kante := maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a)))
				var k := maxi(1, ceili(kante * PPM))
				for i in k + 1:
					for j in k + 1 - i:
						var q := a + (b - a) * (float(i) / k) + (c - a) * (float(j) / k)
						if not wasser and (q.y < tief or q.y > HOCH):
							continue
						var px := _px(Vector2(q.x, q.z))
						if px.x < 0 or px.y < 0 or px.x >= w or px.y >= h:
							continue
						if wasser:
							if not sperrt.has(px):
								img.set_pixelv(px, Color(0.15, 0.35, 0.8))
						else:
							sperrt[px] = maxf(float(sperrt.get(px, 0.0)), hi)
							stoffe[px] = stoff
							img.set_pixelv(px, Color(0.8, 0.15, 0.1))
	n.free()
	# Rohbild für tools/sim444/kampfort_daten.py: Rot 200 = steht im Weg, Grün = Oberkante (4 m = 255), Blau 200 = Wasser, Blau 30/60/90/120/150 = Laub/Rinde/Stein/Feuer/Requisite
	if nach != "":
		var roh := Image.create(w, h, false, Image.FORMAT_RGB8)
		for y in h:
			for x in w:
				var c := img.get_pixel(x, y)
				var px := Vector2i(x, y)
				if sperrt.has(px):
					roh.set_pixel(x, y, Color8(200, int(clampf(float(sperrt[px]) / 4.0, 0.0, 1.0) * 255.0), int(stoffe.get(px, 0)) * 30))
				elif c.b > 0.7:
					roh.set_pixel(x, y, Color8(0, 0, 200))
		roh.save_png(nach.path_join(kennung.replace(":", "-") + "-roh.png"))
	# Meterraster
	for x in range(-int(BX), int(BX) + 1):
		for y in range(-int(BY), int(BY) + 1):
			var q := _px(Vector2(x, y))
			if q.x < w and q.y < h:
				img.set_pixelv(q, Color(0.5, 0.5, 0.5))
	var rm: Array = Arena.w()["rand_m"]
	var bx := float(rm[0]) / 2.0
	var by := float(rm[1]) / 2.0
	var eck := [Vector2(-bx, -by), Vector2(bx, -by), Vector2(bx, by), Vector2(-bx, by)]
	for i in 4:
		_linie(img, eck[i], eck[(i + 1) % 4], Color.WHITE)
	var start: Dictionary = Arena.w()["start_je_platz"]
	for platz: String in start:
		if start[platz] is Array:
			var p := Vector2(float(start[platz][0]), float(start[platz][1]))
			for d: Vector2 in [Vector2(0.15, 0), Vector2(0, 0.15)]:
				_linie(img, p - d, p + d, Color.YELLOW if platz.begins_with("PARTY") else Color(1.0, 0.6, 0.9))
	# Daten
	var e := Ebene.new(1)
	var widerspruch := 0
	var im_feld := 0
	if e.ort_setzen(kennung):
		for i in e.rand.size():
			_linie(img, e.rand[i], e.rand[(i + 1) % e.rand.size()], Color(0.3, 1.0, 0.3) if e.ist_ausgang(i) else Color(0.8, 0.3, 1.0))
		for hd: Dictionary in e.hindernisse:
			if hd.has("vieleck"):
				var v: PackedVector2Array = hd["vieleck"]
				for i in v.size():
					_linie(img, v[i], v[(i + 1) % v.size()], Color.ORANGE)
			else:
				for i in 24:
					_linie(img, hd["p"] + Vector2.from_angle(TAU * i / 24.0) * float(hd["r"]), hd["p"] + Vector2.from_angle(TAU * (i + 1) / 24.0) * float(hd["r"]), Color.ORANGE)
		# Widerspruch: Kulisse steht, wo die Daten freien Boden sagen (im Rand, 0,15 m von der Wand, in keinem Hindernis)
		for px: Vector2i in sperrt:
			var q := Vector2((px.x + 0.5) / PPM - BX, (px.y + 0.5) / PPM - BY)
			if not Geometry2D.is_point_in_polygon(q, e.rand):
				continue
			im_feld += 1
			var frei := true
			for i in e.rand.size():
				if not e.ist_ausgang(i) and q.distance_to(Geometry2D.get_closest_point_to_segment(q, e.rand[i], e.rand[(i + 1) % e.rand.size()])) < 0.15:
					frei = false
			for hd: Dictionary in e.hindernisse:
				if e._hindernis_abstand([q, q, 0.15], hd) < 0.0:
					frei = false
			if frei:
				widerspruch += 1
				img.set_pixelv(px, Color(1.0, 1.0, 0.2))
	print("VERMESSEN %s: %d Zellen Kulisse, davon im Rand der Daten %d, ohne Hindernis oder Wand in den Daten %d" % [kennung, sperrt.size(), im_feld, widerspruch])
	if nach != "":
		img.save_png(nach.path_join(kennung.replace(":", "-") + ".png"))


## der fertige Höhlenort wie im Kampf (kampfort.gd _setup_world), nur die Kulisse
func _hoehle(platz: String) -> Node3D:
	var k: Node3D = load("res://kampf/kampfort.gd").new()
	k.ort = "hoehle"
	k.platz = platz
	root.add_child(k)
	k._build_cave()
	var sonne := DirectionalLight3D.new()
	k.add_child(sonne)
	Hoehlenlicht.baue(k, Environment.new(), sonne)
	var f: Node3D = k.forest
	f.transform = Transform3D.IDENTITY     # im Raum des Orts messen, nicht in dem der Kamera
	k.remove_child(f)
	k.free()
	return f


## Art der Requisite des Höhlenlichts, zu der [mi] gehört; "" = Kulisse, "nicht" = steht nicht im Weg (Flamme, Pilz, Schattenwerfer)
func _teil(mi: Node) -> String:
	var k := mi
	while k.get_parent() != null and not k.get_parent() is Hoehlenlicht:
		k = k.get_parent()
	if k.get_parent() == null:
		return ""
	if k.name.begins_with("Stueck_pilz") or k.name.begins_with("Flamme") or k.name.begins_with("Schattenwerfer"):
		return "nicht"
	return "feuer" if k.name.begins_with("Stueck_feuer") else "ding"


func _welt(mi: Node3D, wurzel: Node3D) -> Transform3D:
	var T := Transform3D.IDENTITY
	var k: Node = mi
	while k != null and k != wurzel:
		T = (k as Node3D).transform * T
		k = k.get_parent()
	return wurzel.transform * T if k == wurzel else T
