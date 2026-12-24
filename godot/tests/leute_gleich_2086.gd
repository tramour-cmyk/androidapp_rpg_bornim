extends SceneTree
# 2086 (c) (a): baut jede Kaufperson, den Helden (Mann, Frau) und jedes Dorftier zweimal, einmal wie vorher (BILDTEILER=0,
# BEWEGUNGEN_TEILEN=0, MODELLSPEICHER=0, jedes Mal neu) und einmal geteilt (Bilder je Bytes einmal, Bewegungen je Skelett einmal,
# Tiere aus ModellSpeicher), und vergleicht: Bewegungen (Namen, Spuren, Pfade, jeder Schlüssel, Metadaten), Netze, Formregler
# (Gesicht), Stofffarben (jeder Stoff je Fläche, auch Überzug: Farbe, jeder Parameter, Bilder als Pixel) und Haltung des Skeletts
# (Ruhelage und Pose jedes Knochens in Ruhe und in der ersten Bewegung bei 0 s und halber Länge). Rot (Exit 1) bei jeder Abweichung.
# Gegenprobe (Sokrates 11:59, 2086-Ü12 B): „-- --falsch_farbe“ verstellt im geteilten Bau eine Stofffarbe um 1 %, „-- --falsch_haltung“
# einen Knochen um 1 Grad; beides muss rot werden.
# Mit Kaufmodellen und Dorftieren, im Ordner godot: ~/godot/godot --headless --path . -s res://tests/leute_gleich_2086.gd

const LEUTE := ["jorin", "pim", "bram", "liska", "gwenna", "rowena", "borin", "thessa", "aldric", "osric", "lyra", "garrick", "morwen"]
const HELDEN := [["Wachsoldat", "m"], ["Wachsoldat", "w"]]
var fehler := 0
var falsch_farbe := "--falsch_farbe" in OS.get_cmdline_user_args()
var falsch_haltung := "--falsch_haltung" in OS.get_cmdline_user_args()

func _initialize() -> void: _lauf.call_deferred()


func _schalte(teilen: bool) -> void:
	for n in ["BILDTEILER", "BEWEGUNGEN_TEILEN", "MODELLSPEICHER"]: OS.set_environment(n, "1" if teilen else "0")


func _bild(t: Texture2D) -> String:
	if t == null: return "-"
	var i := t.get_image()
	return "%dx%d %s" % [i.get_width(), i.get_height(), i.get_data().slice(0, 1 << 22).hex_encode().md5_text()] if i else "?"


func _wert(v) -> String:
	if v is Texture2D: return _bild(v)
	if v is Resource: return v.resource_path if v.resource_path != "" else v.get_class()
	return var_to_str(v)


## Stoff: Shader und jeder Parameter (ShaderMaterial) oder jede gespeicherte Eigenschaft (BaseMaterial3D), Folgestoffe mit
func _stoff(mat: Material, tiefe := 0) -> String:
	if mat == null: return "-"
	var s := PackedStringArray([mat.get_class()])
	if mat is ShaderMaterial:
		var sm := mat as ShaderMaterial
		s.append(sm.shader.resource_path if sm.shader else "-")
		if sm.shader:
			for u in sm.shader.get_shader_uniform_list(): s.append("%s=%s" % [u["name"], _wert(sm.get_shader_parameter(u["name"]))])
	else:
		for p in mat.get_property_list():
			if p["usage"] & PROPERTY_USAGE_STORAGE and p["name"] not in ["resource_name", "resource_path", "resource_local_to_scene", "script", "next_pass"]:
				s.append("%s=%s" % [p["name"], _wert(mat.get(p["name"]))])
	if mat.next_pass and tiefe < 3: s.append("next " + _stoff(mat.next_pass, tiefe + 1))
	return "|".join(s)


## Haltung: Ruhelage und Pose jedes Knochens als Zahlen; verglichen mit Spielraum 1e-4 (Tiere aus ModellSpeicher weichen in der
## Zwischenpose um die letzte Gleitkommastelle ab, 0,029705591 / 0,02970559; 1 Grad sind 0,01745)
const SPIEL := 1e-4
func _haltung(sk: Skeleton3D) -> PackedFloat32Array:
	var z := PackedFloat32Array()
	for b in sk.get_bone_count():
		for t: Transform3D in [sk.get_bone_rest(b), sk.get_bone_pose(b)]:
			for v in [t.basis.x, t.basis.y, t.basis.z, t.origin]: z.append_array([v.x, v.y, v.z])
	return z


func _abdruck(m: Node3D, verstellen := false) -> Dictionary:
	var d := {}
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if ap:
		var f32 := PackedFloat32Array([0.0])   # Animation.duplicate() quantisiert Key-Zeiten auf float32; beide Seiten gleich runden
		for n in ap.get_animation_list():
			var an := ap.get_animation(n)
			var s := PackedStringArray([str(an.length), str(an.loop_mode)])
			for k in an.get_meta_list(): s.append("%s=%s" % [k, an.get_meta(k)])
			for t in an.get_track_count():
				s.append("%s %d %d" % [an.track_get_path(t), an.track_get_type(t), an.track_get_key_count(t)])
				for i in an.track_get_key_count(t):
					f32[0] = an.track_get_key_time(t, i)
					s.append("%.5f %s" % [f32[0], an.track_get_key_value(t, i)])
			d["bew " + n] = "|".join(s).md5_text()
	var rx := RegEx.create_from_string("@[A-Za-z0-9]+@[0-9]+")   # Namen, die Godot selbst vergibt (zählen je Lauf weiter)
	var erster := true
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		var me := mi.mesh
		var pfad := rx.sub(String(m.get_path_to(mi)), "@", true)
		var s := PackedStringArray([str(me.get_surface_count()), str(me.get_aabb())])
		for i in me.get_surface_count():
			var mat := mi.get_active_material(i)
			if verstellen and falsch_farbe and erster and mat is ShaderMaterial:   # Gegenprobe: eine Stofffarbe (Farbe, Tönung) 1 % dunkler
				for u in (mat as ShaderMaterial).shader.get_shader_uniform_list():
					var v = (mat as ShaderMaterial).get_shader_parameter(u["name"])
					if v is Color or v is Vector3:
						(mat as ShaderMaterial).set_shader_parameter(u["name"], v * 0.99)
						print("GLEICH2086 Gegenprobe Farbe %s %s %s" % [pfad, u["name"], v]); erster = false; break
					if v is Texture2D and (v as Texture2D).get_image():   # Tiere: Farbe nur im Bild, Bild 1 % dunkler
						var bi := (v as Texture2D).get_image()
						bi.decompress()
						bi.adjust_bcs(0.99, 1.0, 1.0)
						(mat as ShaderMaterial).set_shader_parameter(u["name"], ImageTexture.create_from_image(bi))
						print("GLEICH2086 Gegenprobe Farbe %s %s (Bild)" % [pfad, u["name"]]); erster = false; break
			if verstellen and falsch_farbe and erster and mat is BaseMaterial3D:
				(mat as BaseMaterial3D).albedo_color = (mat as BaseMaterial3D).albedo_color.darkened(0.01)
				print("GLEICH2086 Gegenprobe Farbe %s albedo_color" % pfad); erster = false
			d["stoff %s %d" % [pfad, i]] = _stoff(mat)
			var q := me.surface_get_material(i) as BaseMaterial3D
			if q: s.append("roh " + _bild(q.albedo_texture))
		d["stoff %s über" % pfad] = _stoff(mi.material_override) + " / " + _stoff(mi.material_overlay)
		if me is ArrayMesh:
			for i in (me as ArrayMesh).get_blend_shape_count(): s.append("%.4f" % mi.get_blend_shape_value(i))
		d["netz " + pfad] = "|".join(s)
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	if sk:
		d["haltung knochen"] = ",".join(range(sk.get_bone_count()).map(func(i): return "%s<%d" % [sk.get_bone_name(i), sk.get_bone_parent(i)]))
		d["haltung ruhe"] = _haltung(sk)
		if ap and not ap.get_animation_list().is_empty():
			var l := ap.get_animation_list()
			var n: String = "Stehen" if ap.has_animation("Stehen") else l[0]
			ap.play(n)
			for z in [0.0, ap.get_animation(n).length * 0.5]:
				ap.seek(z, true)
				if verstellen and falsch_haltung and sk.get_bone_count() > 1:   # Gegenprobe: ein Knochen 1 Grad gedreht
					sk.set_bone_pose_rotation(1, sk.get_bone_pose_rotation(1) * Quaternion(Vector3.RIGHT, deg_to_rad(1.0)))
					print("GLEICH2086 Gegenprobe Haltung %s %s bei %.2f s" % [sk.get_bone_name(1), n, z])
				d["haltung %s %.2f" % [n, z]] = _haltung(sk)
			ap.stop()
	return d


func _gleich(x, y) -> bool:
	if x is PackedFloat32Array and y is PackedFloat32Array:
		if x.size() != y.size(): return false
		for i in x.size(): if absf(x[i] - y[i]) > SPIEL: return false
		return true
	return x == y


func _text(x) -> String:
	if x is PackedFloat32Array: return "|".join(Array(x).map(func(f): return "%.6f" % f))
	return str(x)


## erstes abweichendes Teil (durch „|“ getrennt), alt / neu
func _unterschied(x: String, y: String) -> String:
	var xs := x.split("|")
	var ys := y.split("|")
	for i in maxi(xs.size(), ys.size()):
		var u := xs[i] if i < xs.size() else "-"
		var v := ys[i] if i < ys.size() else "-"
		if u != v: return "Teil %d: %s / %s" % [i, u.left(160), v.left(160)]
	return "?"


func _vergleiche(name: String, a: Dictionary, b: Dictionary) -> void:
	var ab := 0
	var arten := {}
	for k in a.keys():
		var art := String(k).get_slice(" ", 0)
		arten[art] = int(arten.get(art, 0)) + 1
	var alle := a.duplicate()
	alle.merge(b)
	for k in alle:
		if not _gleich(a.get(k), b.get(k)):
			ab += 1
			if ab <= 3: print("GLEICH2086 FEHLER %s %s: %s" % [name, k, _unterschied(_text(a.get(k)), _text(b.get(k)))])
	var teile := PackedStringArray()
	for art in ["bew", "netz", "stoff", "haltung"]: teile.append("%d %s" % [arten.get(art, 0), art])
	print("GLEICH2086 %-20s %s; %d Abweichungen" % [name, ", ".join(teile), ab])
	if ab > 0 or a.is_empty() or not arten.has("stoff") or not arten.has("haltung"): fehler += 1


## baut dreimal (neu, geteilt, geteilt: der zweite geteilte Bau nimmt die Vorlagen) und vergleicht neu mit dem zweiten geteilten
func _dreimal(name: String, bau: Callable) -> bool:
	var abd := []
	for teilen in [false, true, true]:
		_schalte(teilen)
		var m: Node3D = bau.call()
		if m == null: break
		root.add_child(m)
		abd.append(_abdruck(m, abd.size() == 2))
		m.free()
	if abd.size() < 3:
		print("GLEICH2086 FEHLER %s fehlt" % name); fehler += 1
		return false
	_vergleiche(name, abd[0], abd[2])
	return true


func _tier(p: String) -> Node3D:   # wie leute.gd _bau: Modell, dann Stoffe (Gebiet.male)
	var m := ModellSpeicher.kopie(p) if OS.get_environment("MODELLSPEICHER") != "0" else Gebiet.lade_glb(p)
	root.add_child(m)
	Gebiet.male(m, null, 2, [])
	root.remove_child(m)
	return m


func _lauf() -> void:
	var n := {"Personen": 0, "Helden": 0, "Tiere": 0}
	for id in LEUTE:
		if _dreimal(id, func(): return HeldFigur.person(id, [])): n["Personen"] += 1
	for h in HELDEN:
		var w := {"herkunft": h[0], "volk": "HUMAN", "aussehen": HeldFigur.vorgabe(h[0], h[1]), "ausruestung": {}}
		if _dreimal("Held %s %s" % h, func(): return HeldFigur.baue(w, [])): n["Helden"] += 1
	var tiere := []
	if DirAccess.dir_exists_absolute("res://daten/dorftiere"):
		for f in DirAccess.get_files_at("res://daten/dorftiere"): if f.ends_with(".bin"): tiere.append("res://daten/dorftiere/" + f)
	for p in tiere:   # wie leute.gd _bau: alt Gebiet.lade_glb, neu ModellSpeicher.kopie (zweite Kopie)
		ModellSpeicher.kopie(p).free()
		if _dreimal(String(p).get_file().get_basename(), func(): return _tier(p)):
			n["Tiere"] += 1
	if tiere.is_empty(): print("GLEICH2086 FEHLER keine Dorftiere (daten/dorftiere)"); fehler += 1
	print("GLEICH2086 %d Personen, %d Helden, %d Tiere verglichen; %d Fehler" % [n["Personen"], n["Helden"], n["Tiere"], fehler])
	quit(1 if fehler > 0 or n["Personen"] < LEUTE.size() or n["Helden"] < HELDEN.size() else 0)
