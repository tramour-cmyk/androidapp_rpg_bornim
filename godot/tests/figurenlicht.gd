extends SceneTree
# Figuren der Höhlenkarte brennen an Fackel und Tageslicht nicht aus (28.12., Fund im Renderer mobile): Held und Gegner tragen dort die
# Grenze aus daten/hoehlenlicht.json, auch nach neuer Ausrüstung; im Wald und am Fels gilt sie nicht.
# Aufruf: im Ordner godot mit -s res://tests/figurenlicht.gd; maßgeblich ist die Zeile FIGURENLICHT.
var fehler := 0
var s

func pruefe(was: String, ist, soll) -> void:
	print(("gut   " if ist == soll else "FEHLER ") + was + ("" if ist == soll else ": %s statt %s" % [ist, soll]))
	if ist != soll: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

## welche Grenzen tragen die Flächen unter [n]? Nur Stoffe mit dem Schalter
func _grenzen(n: Node) -> Array:
	var r := {}
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i: int in m.mesh.get_surface_count() if m.mesh else 0:
			var sm := m.get_active_material(i) as ShaderMaterial
			if sm == null or not "lampen_grenze" in sm.shader.code: continue
			var w: Variant = sm.get_shader_parameter("lampen_grenze")
			r[0.0 if w == null else float(w)] = true
	return r.keys()

func _lauf() -> void:
	s = load("res://spiel.tscn").instantiate()
	root.add_child(s)
	for i in 5: await process_frame
	var g: float = Hoehlenlicht.daten()["karte"]["lampen_grenze"]
	pruefe("Grenze gesetzt", g > 0.0, true)
	s.betrete("cave", Vector2i(10, 16), "UP")
	pruefe("Höhle: ganzer Held mit Grenze", _grenzen(s.held.modell), [g])
	s.held.neu_figur({"herkunft": "Jägerkind", "volk": "ELF", "aussehen": HeldFigur.vorgabe("Jägerkind", "w", "ELF"), "ausruestung": {}})
	s.fackel_neu()
	pruefe("Höhle: auch nach neuer Ausrüstung", _grenzen(s.held.modell), [g])
	pruefe("Höhle: Raum ohne Grenze", _grenzen(s.gebiet).filter(func(x): return x != 0.0), [])
	for ort: Array in [["cave", [g]], ["forest", [0.0]]]:
		var k := Karte.lade(ort[0])
		if not Streuner.da("goblin"): print("ohne Gegnermodell"); break
		var st := Streuner.aus_daten({"art": "goblin", "kachel": Vector2i(10, 16), "heim": Vector2i(10, 16), "blick": Vector2i(0, 1), "nr": 1}, k)
		root.add_child(st)
		pruefe("Goblin auf %s" % ort[0], _grenzen(st.figur), ort[1])
		st.free()
	s.betrete("forest", Vector2i(10, 28), "UP")
	pruefe("Wald: Held ohne Grenze", _grenzen(s.held.modell), [0.0])
	print("FIGURENLICHT %d Fehler" % fehler)
	quit(1 if fehler else 0)
