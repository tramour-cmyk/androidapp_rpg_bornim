class_name Relief
## Ludwig 10.12. (Chef 10.12., 14:53, „zu 2 auf jeden Fall ja“): Relief der Kaufmodelle (Haut, Stoff, Fell, Haar) als Zusatz in
## toon.gdshader, wie der Fels der Höhle (4.3). Nur die Normale für unser Stufenlicht, kein Glanz; Tusche bleibt. Welches Farbbild
## welches Reliefbild bekommt und wie tief, steht in daten/relief.json; die Bilder legt der Bau ab (tools/godot/relief_bilder.py).
## Fehlt eines, bleibt die Figur wie bisher. RELIEF=0 schaltet es zum Vergleichen ab.

static var _daten: Dictionary
static var _bilder := {}
static var an := true          # Testmenü „Relief“: nur zum Messen der Bildrate am Handy
static var _mats: Array = []   # [WeakRef auf Material, Tiefe] für den Schalter

static func schalte(neu: bool) -> void:
	an = neu
	for e in _mats:
		var m = (e[0] as WeakRef).get_ref()
		if m: (m as ShaderMaterial).set_shader_parameter("relief_tiefe", e[1] if an else 0.0)
	_mats = _mats.filter(func(e): return (e[0] as WeakRef).get_ref() != null)

static func setze(m: ShaderMaterial, farbbild: Texture2D) -> void:
	if farbbild == null or OS.get_environment("RELIEF") == "0": return
	if _daten.is_empty():
		var p := "res://daten/relief.json"
		_daten = JSON.parse_string(FileAccess.get_file_as_string(p)) if FileAccess.file_exists(p) else {"bilder": []}
		if OS.has_environment("RELIEF_TIEFE"):   # nur zum Abstimmen am Rechner
			for e in _daten["bilder"]: e["tiefe"] = float(OS.get_environment("RELIEF_TIEFE"))
	var n := String(farbbild.resource_name)
	for e in _daten["bilder"]:
		if not n.begins_with(String(e["beginnt"])): continue
		var b := _bild(String(e["relief"]))
		if b != null and float(e["tiefe"]) > 0.0:
			m.set_shader_parameter("relief", b)
			m.set_shader_parameter("relief_tiefe", float(e["tiefe"]) if an else 0.0)
			_mats = _mats.filter(func(x): return (x[0] as WeakRef).get_ref() != null)   # sonst wächst die Liste mit jedem Ortswechsel (sprung_680)
			_mats.append([weakref(m), float(e["tiefe"])])
			m.set_shader_parameter("relief_schatten", float(OS.get_environment("RELIEF_SCHATTEN")) if OS.has_environment("RELIEF_SCHATTEN") else float(e.get("schatten", _daten["schatten"])))
			m.set_shader_parameter("relief_kante", float(e.get("kante", _daten["kante"])))
		return

static func _bild(name: String) -> ImageTexture:
	if _bilder.has(name): return _bilder[name]
	var p := "res://daten/relief/%s.bild" % name
	var t: ImageTexture = null
	var img := Image.new()
	# 348.12i B: Reliefbilder aus Kaufpaketen liegen verschlüsselt im Bau (relief_bilder.py, daten/kauf.txt); offene gehen durch
	if FileAccess.file_exists(p) and img.load_jpg_from_buffer(Gebiet.entschluessele(FileAccess.get_file_as_bytes(p), p)) == OK:
		img.generate_mipmaps()
		t = ImageTexture.create_from_image(img)
	_bilder[name] = t
	return t
