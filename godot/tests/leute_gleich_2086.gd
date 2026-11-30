extends SceneTree
# 2086 (c): baut jede Kaufperson (und je ein Dorftier) zweimal, einmal wie vorher (BILDTEILER=0, BEWEGUNGEN_TEILEN=0, MODELLSPEICHER=0,
# jedes Mal neu) und einmal geteilt (Bilder je Bytes einmal, Bewegungen je Skelett einmal), und vergleicht: Bewegungen (Namen, Spuren,
# Pfade, jeder Schlüssel, Metadaten), Bilder der Stoffe (Pixel), Formregler (Gesicht) und Netze. Rot (Exit 1) bei jeder Abweichung.
# Mit Kaufmodellen, im Ordner godot: ~/godot/godot --headless --path . -s res://tests/leute_gleich_2086.gd

const LEUTE := ["jorin", "pim", "bram", "liska", "gwenna", "rowena", "borin", "thessa", "aldric", "osric", "lyra", "garrick", "morwen"]
var fehler := 0

func _initialize() -> void: _lauf.call_deferred()


func _schalte(teilen: bool) -> void:
	for n in ["BILDTEILER", "BEWEGUNGEN_TEILEN", "MODELLSPEICHER"]: OS.set_environment(n, "1" if teilen else "0")


func _bild(t: Texture2D) -> String:
	if t == null: return "-"
	var i := t.get_image()
	return "%dx%d %s" % [i.get_width(), i.get_height(), i.get_data().slice(0, 1 << 22).hex_encode().md5_text()] if i else "?"


func _abdruck(m: Node3D) -> Dictionary:
	var d := {}
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if ap:
		for n in ap.get_animation_list():
			var an := ap.get_animation(n)
			var s := PackedStringArray([str(an.length), str(an.loop_mode)])
			for k in an.get_meta_list(): s.append("%s=%s" % [k, an.get_meta(k)])
			for t in an.get_track_count():
				s.append("%s %d %d" % [an.track_get_path(t), an.track_get_type(t), an.track_get_key_count(t)])
				for i in an.track_get_key_count(t): s.append("%.5f %s" % [an.track_get_key_time(t, i), an.track_get_key_value(t, i)])
			d["bew " + n] = "|".join(s).md5_text()
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		var me := mi.mesh
		var s := PackedStringArray([str(me.get_surface_count()), str(me.get_aabb())])
		for i in me.get_surface_count():
			var mat := mi.get_active_material(i)
			if mat is ShaderMaterial:
				for p in ["albedo_tex", "textur", "tex"]:
					var v = (mat as ShaderMaterial).get_shader_parameter(p)
					if v is Texture2D: s.append(p + " " + _bild(v))
			var q := me.surface_get_material(i) as BaseMaterial3D
			if q: s.append("roh " + _bild(q.albedo_texture))
		if me is ArrayMesh:
			for i in (me as ArrayMesh).get_blend_shape_count(): s.append("%.4f" % mi.get_blend_shape_value(i))
		var rx := RegEx.create_from_string("@[A-Za-z0-9]+@[0-9]+")   # Namen, die Godot selbst vergibt (zählen je Lauf weiter)
		d["netz " + rx.sub(String(m.get_path_to(mi)), "@", true)] = "|".join(s)
	return d


func _vergleiche(name: String, a: Dictionary, b: Dictionary) -> void:
	var ab := 0
	for k in a.keys() + b.keys():
		if a.get(k) != b.get(k):
			ab += 1
			if ab <= 3: print("GLEICH2086 FEHLER %s %s: %s / %s" % [name, k, str(a.get(k)).left(120), str(b.get(k)).left(120)])
	print("GLEICH2086 %-12s %3d Teile, %d Abweichungen" % [name, a.size(), ab])
	if ab > 0 or a.is_empty(): fehler += 1


func _lauf() -> void:
	var n := 0
	for id in LEUTE:
		var abd := []
		for teilen in [false, true, true]:   # geteilt zweimal: der zweite Bau nimmt die Vorlagen
			_schalte(teilen)
			var m := HeldFigur.person(id, [])
			if m == null: break
			root.add_child(m)
			abd.append(_abdruck(m))
			m.free()
		if abd.size() < 3:
			print("GLEICH2086 FEHLER %s fehlt" % id); fehler += 1; continue
		_vergleiche(id, abd[0], abd[2])
		n += 1
	for tier in ["kauf_huhn-braun", "kauf_ziege-natur"]:
		var p := "res://daten/dorftiere/%s.bin" % tier
		if not FileAccess.file_exists(p): continue
		_schalte(true)
		var a := Gebiet.lade_glb(p)
		ModellSpeicher.kopie(p).free()
		var b := ModellSpeicher.kopie(p)
		_vergleiche(tier, _abdruck(a), _abdruck(b))
		a.free(); b.free()
		n += 1
	print("GLEICH2086 %d Figuren verglichen; %d Fehler" % [n, fehler])
	quit(1 if fehler > 0 or n < 13 else 0)
