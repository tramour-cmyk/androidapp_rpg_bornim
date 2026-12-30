# Tracht der Goblins, Späher, Schamanen und Kobolde (Chef: „Relief drauf, nicht so schwarz“): jedes Stoffbild der genannten Modelle
# bekommt im Spiel ein Relief mit Tiefe über 0 (daten/relief.json, am Namen des Bilds) und ist dort, wo das Netz es benutzt, im Mittel
# mindestens so hell wie die Datei verlangt. Modelle, Kennzeichen der Stoffbilder und Helligkeit stehen in tests/<daten>.json, je Thema
# eine Datei. Liest die fertigen Modelle, ohne sie rot.
# Run: godot --headless --path godot -s res://tests/tracht_relief.gd -- --daten=<name>   (Exit 0 = gut)
extends SceneTree

const Figur = preload("res://kampf/figur.gd")
const DATEN := "res://kampf/daten"

var fehler := 0
var bilder := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var name := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--daten="): name = a.substr(8)
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://tests/%s.json" % name))
	if not d is Dictionary or d["modelle"].is_empty():
		_falsch("ohne Datei tests/%s.json" % name)
	else:
		for modell in d["modelle"]: _modell(String(modell), d)
	print("TRACHTRELIEF %s: %d Stoffbilder, %d Fehler" % [name, bilder, fehler])
	quit(1 if fehler > 0 or bilder == 0 else 0)


func _falsch(text: String) -> void:
	fehler += 1
	print("FEHLER Tracht: ", text)


func _modell(modell: String, d: Dictionary) -> void:
	var b := Figur.lade_bin("%s/%s.bin" % [DATEN, modell])
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if b.is_empty() or doc.append_from_buffer(b, "", st) != OK:
		_falsch("Modell %s fehlt" % modell)
		return
	var sz := doc.generate_scene(st)
	var hell := {}      # Bild -> [Summe, Zahl]
	var tiefe := {}
	for mi in sz.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		for i in mesh.get_surface_count():
			var stoff := mesh.surface_get_material(i) as BaseMaterial3D
			var tex: Texture2D = stoff.albedo_texture if stoff else null
			if tex == null or not d["stoff"].any(func(k): return String(tex.resource_name).contains(k)): continue
			var n := String(tex.resource_name)
			if not tiefe.has(n):
				var m := ShaderMaterial.new()
				m.shader = load("res://kampf/toon.gdshader")
				Relief.setze(m, tex)
				var t = m.get_shader_parameter("relief_tiefe")
				tiefe[n] = float(t) if t != null and m.get_shader_parameter("relief") != null else 0.0
				hell[n] = [0.0, 0]
			var bild := tex.get_image()
			if bild.is_compressed(): bild.decompress()
			for uv in mesh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV]:
				var x := posmod(int(uv.x * bild.get_width()), bild.get_width())
				var y := posmod(int(uv.y * bild.get_height()), bild.get_height())
				hell[n][0] += bild.get_pixel(x, y).get_luminance() * 255.0
				hell[n][1] += 1
	if tiefe.is_empty(): _falsch("%s ohne Stoffbild" % modell)
	for n in tiefe:
		bilder += 1
		var h: float = hell[n][0] / maxi(1, hell[n][1])
		print("TRACHT %s: Relief %.1f, Helligkeit %.1f" % [n, tiefe[n], h])
		if tiefe[n] <= 0.0: _falsch("%s in %s ohne Relief" % [n, modell])
		if h < float(d["hell_mindestens"]): _falsch("%s in %s zu dunkel: %.1f statt mindestens %.1f" % [n, modell, h, float(d["hell_mindestens"])])
	sz.free()
