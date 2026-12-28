extends SceneTree
# Ruf „!“ kräftiger (Chef 28.12., 👍 zum Probebild „So wie rechts“): Größe 2,2-fach, Rand deckend, höher über dem Kopf, Farbe wie
# bisher, und im Dorf nach Tusche (kamera.gd) und Nebel (nebel.gd) gemalt, damit beide es nicht abdunkeln. Ohne Bild.
# Aufruf: im Ordner godot mit -s res://tests/ruf_zeichen_deutlich.gd -> „RUFZEICHEN n Fehler“
const WER := "jorin"

var fehler := 0

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(was: String, ist, soll) -> void:
	var ok: bool = ist == soll
	print("%s %s: %s%s" % ["gut" if ok else "FEHLER", was, ist, "" if ok else " statt %s" % [soll]])
	if not ok: fehler += 1

# Malreihenfolge der Engine: erst render_priority, bei Gleichstand das Fernere zuerst, sorting_offset zieht nach vorn
func danach(g: GeometryInstance3D, prio: int, vor: GeometryInstance3D, vor_prio: int, cam: Camera3D) -> bool:
	return prio > vor_prio or (prio == vor_prio and _tiefe(g, cam) < _tiefe(vor, cam))

func _tiefe(g: GeometryInstance3D, cam: Camera3D) -> float:
	return -(cam.global_transform.affine_inverse() * g.global_position).z - g.sorting_offset

func _lauf() -> void:
	if Leute.datei_von({"id": WER}) == "":     # Kerntest auf main: ohne Kaufmodelle stehen keine Leute auf der Karte (leute.gd alle)
		print("RUFZEICHEN ohne Kaufmodelle, 0 Fehler"); quit(0); return
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("village", Vector2i(15, 6), "UP")
	for i in 10: await process_frame
	var l: Leute = null
	for x in spiel.leute_liste():
		if String(x.daten.get("id", "")) == WER: l = x
	pruefe("%s ist da" % WER, l != null, true)
	if l == null: _ende(); return
	l.rufe(true)
	var z: Label3D = l.ruf_zeichen
	pruefe("Größe, Höhe über dem Kopf", [is_equal_approx(z.pixel_size, 0.0088), is_equal_approx(z.position.y, l.kopfhoehe() + 0.62)], [true, true])
	pruefe("Farbe wie bisher", z.modulate.to_html(false), "f0c850")
	var rand: Label3D = z.get_child(0) if z.get_child_count() > 0 else null
	pruefe("eigener Rand", rand != null, true)
	if rand:
		pruefe("Rand: Breite, Farbe innen und außen", [rand.outline_size, rand.modulate.to_html(), rand.outline_modulate.to_html()], [30, "201408ff", "201408ff"])
		pruefe("Rand deckt sich mit dem Zeichen", [rand.text, rand.font == z.font, rand.font_size, is_equal_approx(rand.pixel_size, z.pixel_size), rand.position, z.outline_size],
			[z.text, true, z.font_size, true, Vector3.ZERO, 0])
		var cam: Camera3D = root.get_camera_3d()
		var ueber: Array = [[spiel.nebel.flaeche, spiel.nebel.mat.render_priority, "Nebel"]]
		for m in spiel.kamera.find_children("*", "MeshInstance3D", true, false):
			if m.material_override in spiel.kamera.tusche_mats: ueber.append([m, m.material_override.render_priority, "Tusche"])
		pruefe("Nebel und Tusche gefunden", ueber.size() >= 2, true)
		for u in ueber:
			pruefe("Rand nach %s gemalt" % u[2], danach(rand, mini(rand.render_priority, rand.outline_render_priority), u[0], u[1], cam), true)
		pruefe("Zeichen nach dem Rand gemalt", danach(z, z.render_priority, rand, maxi(rand.render_priority, rand.outline_render_priority), cam), true)
		l.rufe(false)
		pruefe("aus: Zeichen und Rand weg", [z.is_visible_in_tree(), rand.is_visible_in_tree()], [false, false])
	_ende()

func _ende() -> void:
	print("RUFZEICHEN %d Fehler" % fehler)
	quit(1 if fehler else 0)
