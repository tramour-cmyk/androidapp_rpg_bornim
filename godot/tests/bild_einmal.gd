# Weg A (Bello 27.12., 17:09; ergebnisse/astc/weg_a_plan.md): Bilder aus dem glTF liegen nur einmal im Grafikspeicher. Gebiet.mip
# legte die Mipmaps in ein zweites Bild, das erste hielt der Stoff im Netz weiter fest (Dorf, 13 Leute, Held: 119 Bilder doppelt).
# Geprüft: mip gibt dasselbe Bild zurück, mit Mipmaps, oberste Stufe unverändert, beim zweiten Mal ohne neue Arbeit; nach
# Gebiet.male zeigt der Stoff das Bild des Netzes; mit gebautem Dorf (daten/dorf.bin) dasselbe für jede Fläche.
# Run: godot --headless --path godot -s res://tests/bild_einmal.gd   (letzte Zeile „BILD EINMAL gut, 0 Fehler“)
extends SceneTree

var fehler := 0


func pruef(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)


func _muster() -> Image:
	var b := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in b.get_height():
		for x in b.get_width(): b.set_pixel(x, y, Color.WHITE if (x + y) % 2 else Color.DARK_BLUE)
	return b


## Bilder der Netze unter [n], neben denen im Stoff ein zweites liegt; dazu die Zahl der geprüften Flächen
func _doppelte(n: Node) -> Array:
	var doppelt := {}
	var flaechen := 0
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var q := mi.mesh.surface_get_material(i) as BaseMaterial3D
			var s := mi.get_surface_override_material(i) as ShaderMaterial
			if q == null or s == null or q.albedo_texture == null: continue
			flaechen += 1
			if s.get_shader_parameter("tex") != q.albedo_texture: doppelt[q.albedo_texture] = true
	return [doppelt.size(), flaechen]


func _initialize() -> void:
	var vorlage := _muster()
	var t := ImageTexture.create_from_image(vorlage)
	var r := Gebiet.mip(t)
	pruef(r == t, "mip legt ein zweites Bild an")
	var nach := r.get_image()
	pruef(nach.has_mipmaps(), "Bild ohne Mipmaps")
	nach.clear_mipmaps()
	pruef(nach.get_data() == vorlage.get_data(), "oberste Stufe des Bilds verändert")
	pruef(Gebiet.mip(t) == r, "zweiter Aufruf gibt ein anderes Bild")

	var stoff := StandardMaterial3D.new()
	stoff.albedo_texture = ImageTexture.create_from_image(vorlage)
	var netz := BoxMesh.new()
	netz.material = stoff
	var feld := ArrayMesh.new()
	feld.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, netz.get_mesh_arrays())
	feld.surface_set_material(0, stoff)
	var mi := MeshInstance3D.new()
	mi.mesh = feld
	var probe := Node3D.new()
	probe.add_child(mi)
	root.add_child(probe)
	Gebiet.male(probe)
	var d := _doppelte(probe)
	pruef(d[1] == 1, "Probefläche nicht gemalt")
	pruef(d[0] == 0, "Probefläche: Bild doppelt gehalten")

	if FileAccess.file_exists("res://daten/dorf.bin"):
		var dorf := Gebiet.lade_glb("res://daten/dorf.bin")
		root.add_child(dorf)
		Gebiet.male(dorf)
		d = _doppelte(dorf)
		print("Dorfnetz: %d Flächen mit Bild, %d Bilder doppelt gehalten" % [d[1], d[0]])
		pruef(d[1] > 0, "Dorfnetz ohne Bilder")
		pruef(d[0] == 0, "Dorfnetz: %d Bilder doppelt gehalten" % d[0])
	print("BILD EINMAL %s, %d Fehler" % ["gut" if fehler == 0 else "rot", fehler])
	quit(1 if fehler else 0)
