extends SceneTree
# Teiche im Kampf (Bello 28.12., 19:00): Wald- und Höhlenteich tragen das gewählte Wasser (kampf/kampfwasser.gd), genau auf der gemalten
# Fläche, in der Mitte tief, am Ufer flach; der Shader liest kein Bild des Schirms (Handy). Die anderen Orte bekommen keins, und ohne
# Paket bleibt das gemalte Wasser.
# Aufruf: im Ordner godot mit -s res://tests/kampfwasser.gd; massgeblich ist die Zeile KAMPFWASSER.

var fehler := 0

func _initialize() -> void:
	_alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

func _alles() -> void:
	var paket := ResourceLoader.exists(Gebiet.KIT_SHADER) and ResourceLoader.exists(Gebiet.KIT_VORGABE)
	var sh := Kampfwasser.shader()
	_pruef("Shader nur mit Paket", (sh != null) == paket, "Paket %s" % paket)
	if sh != null:
		var namen := sh.get_shader_uniform_list().map(func(u: Dictionary) -> String: return u["name"])
		_pruef("Shader übersetzt", "tiefe" in namen and "grund" in namen and "caustics_strength" in namen, "%d Werte" % namen.size())
		_pruef("Shader ohne Bild des Schirms", not "hint_screen_texture" in sh.code and not "hint_depth_texture" in sh.code)
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Kampfwasser.DATEI))["wald"]
		var eins := Kampfwasser._stoff(d, null)
		var zwei := Kampfwasser._stoff(d, null)
		_pruef("Bilder nur einmal gerechnet", ["normal_a", "normal_b", "caustics_texture", "foam_texture"].all(func(k: String) -> bool:
			return eins.get_shader_parameter(k) != null and eins.get_shader_parameter(k) == zwei.get_shader_parameter(k)))
	var gelesen := 0
	for o: Array in [["kampfort-wald-teich", "wald", true], ["kampfort-hoehle-teich", "hoehle", true], ["kampfort-wald", "wald", false], ["kampfort-hoehle-lager", "hoehle", false]]:
		var p := "res://kampf/daten/%s.bin" % o[0]
		if not FileAccess.file_exists(p): continue
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_buffer(FileAccess.get_file_as_bytes(p), "", st) != OK:
			_pruef("%s lesbar" % o[0], false)
			continue
		gelesen += 1
		var w := doc.generate_scene(st) as Node3D
		var n := Kampfwasser.baue(w, o[1], PlaceholderTexture2D.new())
		_pruef("%s: %s" % [o[0], "neues Wasser" if o[2] and paket else "kein neues Wasser"], (n != null) == (o[2] and paket))
		if n != null:
			var eltern := n.get_parent() as MeshInstance3D
			var alt: AABB
			for i in eltern.mesh.get_surface_count():
				if eltern.mesh.surface_get_material(i).resource_name in ["wasser", "teichwasser"]:
					for v: Vector3 in eltern.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]: alt = AABB(v, Vector3.ZERO) if alt == AABB() else alt.expand(v)
			_pruef("%s: gleiche Fläche" % o[0], n.mesh.get_aabb().size.distance_to(alt.size) < 0.001 and n.mesh.get_aabb().position.distance_to(alt.position) < 0.001, "%s und %s" % [n.mesh.get_aabb(), alt])
			var a := n.mesh.surface_get_arrays(0)
			var f: PackedColorArray = a[Mesh.ARRAY_COLOR]
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var oben := ix.size() > 0
			for k in range(0, ix.size(), 3): oben = oben and (v[ix[k + 2]] - v[ix[k]]).cross(v[ix[k + 1]] - v[ix[k]]).y > 0.0
			_pruef("%s: Vorderseite oben" % o[0], oben)
			var gut := ix.size() > 0
			for k in range(0, ix.size(), 3): gut = gut and is_equal_approx(f[ix[k]].r + f[ix[k + 1]].r + f[ix[k + 2]].r, 1.0)
			_pruef("%s: Mitte tief, Ufer flach" % o[0], gut, "%d Dreiecke" % (ix.size() / 3))
		w.free()
	if gelesen < 4:
		print("KAMPFWASSER ohne Daten (kampf/daten fehlt), %d Fehler" % fehler)
	else:
		print("KAMPFWASSER %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)
