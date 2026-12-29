extends SceneTree
# Schein der Laternen und Fenster auf dem Boden am Handy (Chef 07.12.: „Laternen nachts ohne Lichtkreis“; shader/bodenschein.gdshaderinc,
# Zahlen daten/nachtlicht.json „insel_handy“): im Dorf bekommen Boden, Halme und das Gras des Kits denselben Schein, im Wald niemand.
# Aufruf: im Ordner godot mit --headless --rendering-method mobile -s res://tests/bodenschein.gd; massgeblich ist die Zeile BODENSCHEIN.

const WERTE := ["insel_hell", "insel_kraft", "insel_ufer", "inseln", "inseln_n", "night"]
var fehler := 0

func _initialize() -> void:
	_alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

func _gebiet(spiel: Node, karte: String, wo: Vector2i) -> Gebiet:
	spiel.zustand.minuten = 23 * 60
	spiel.betrete(karte, wo, "DOWN")
	for i in 10: await process_frame
	spiel._nacht(1.0)
	return spiel.gebiet

func _alles() -> void:
	_pruef("Renderer des Handys", RenderingServer.get_current_rendering_method() == "mobile", RenderingServer.get_current_rendering_method())
	var orte: Dictionary = Gebiet.nachtlicht()["insel_handy"]
	var soll: Array = orte["village"]
	_pruef("Zahlen: Anteil zwischen 0 und 1, beginnt erst nahe am Licht", soll[0] > 0.0 and soll[0] < 1.0 and soll[1] > 0.0 and soll[2] > soll[1], str(soll))
	for n in ["boden", "halm"]:
		_pruef(n + ".gdshader nimmt den gemeinsamen Schein", (load("res://shader/%s.gdshader" % n) as Shader).code.contains("EMISSION = bodenschein("))
	# Kit neu und anders gebaut: der Shader bleibt, wie er ist (im Dorf fällt es dann unten auf, „Gras des Kits hat den Schein“)
	var kopf := "shader_type spatial;\n"
	var ecke := "void vertex() {\n}\n"
	var punkt := "void fragment() {\n\tALBEDO = vec3(1.0);\n}\n"
	for f in [["wie erwartet", kopf + ecke + punkt, true], ["ohne vertex", kopf + punkt, false], ["ohne fragment", kopf + ecke, false],
			["fragment nicht am Ende", kopf + ecke + punkt + "void light() {\n}\n", false], ["fragment vorn", kopf + punkt + ecke, false]]:
		var sh := Shader.new()
		sh.code = f[1]
		_pruef("Shader " + f[0], (GrasBausatz.mit_schein(sh) != sh) == f[2])
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame

	var g: Gebiet = await _gebiet(spiel, "village", Vector2i(13, 11))
	_pruef("Dorf: Boden mit den Zahlen der Daten", g.boden.get_shader_parameter("insel_hell") == Vector3(soll[0], soll[1], soll[2]))
	_pruef("Dorf: Gras des Kits hat den Schein", g.kit_gras.all(func(m): return g.schein_mat.has(m.material_override) and (m.material_override as ShaderMaterial).shader.code.contains("bodenschein(ALBEDO")),
		"%d Netze, %d Stoffe" % [g.kit_gras.size(), g.schein_mat.size()])
	# Die Laterne der Brücke steht auf Brettern, nicht auf dem Boden: der Schein muss dort liegen, sonst bleiben sie dunkel
	var stoffe: Dictionary = Gebiet.nachtlicht()["insel_stoffe"]["village"]
	for n in stoffe:
		var st: Array = g.zell_mat.keys().filter(func(z): return String(z).get_slice("|", 1) == n).map(func(z): return g.zell_mat[z])
		_pruef("Dorf: Schein auf " + n, not st.is_empty() and st.all(func(m): return g.schein_mat.has(m) and m.shader.code.count("bodenschein(ALBEDO") == 1 and m.get_shader_parameter("insel_hoch") == float(stoffe[n])))
	_pruef("Dorf: nur Gras und Bretter mit Schein", g.schein_mat.all(func(m): return g.kit_gras.any(func(k): return k.material_override == m) or g.zell_mat.values().has(m)))
	g.insel_dazu(Vector4(1.0, 1.0, 2.0, 0.5))   # eine Lichtinsel später (Fackel der Schenke) muss überall ankommen
	for m: ShaderMaterial in [g.halme, g.korn_mat] + g.schein_mat:
		if m == null: continue
		var ab := WERTE.filter(func(w): return m.get_shader_parameter(w) != g.boden.get_shader_parameter(w))
		if not ab.is_empty(): _pruef("Dorf: Gras wie Boden", false, str(ab))
	_pruef("Dorf: Licht da", g.insel_liste.size() > 1 and g.boden.get_shader_parameter("night") == 1.0, "%d Lichtinseln" % g.insel_liste.size())
	var kit := not g.kit_gras.is_empty()

	g = await _gebiet(spiel, "forest", Vector2i(12, 11))
	_pruef("Wald: Boden wie bisher", g.boden.get_shader_parameter("insel_hell") == null)
	_pruef("Wald: Gras des Kits wie bisher", g.schein_mat.is_empty() and g.kit_gras.all(func(m): return not (m.material_override as ShaderMaterial).shader.code.contains("bodenschein")))
	print("BODENSCHEIN %s%s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", "" if kit else " ohne Paket", fehler])
	quit(1 if fehler else 0)
