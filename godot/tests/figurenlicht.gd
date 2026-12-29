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

## [ohne Schalter]: Flächen, deren Stoff die Grenze nicht kennt
func _ohne(n: Node) -> int:
	var r := 0
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i: int in m.mesh.get_surface_count() if m.mesh else 0:
			var sm := m.get_active_material(i) as ShaderMaterial
			if sm == null or not "lampen_grenze" in sm.shader.code: r += 1
	return r

func _lauf() -> void:
	s = load("res://spiel.tscn").instantiate()
	root.add_child(s)
	for i in 5: await process_frame
	var g: float = Hoehlenlicht.daten()["karte"]["lampen_grenze"]
	pruefe("Grenze gesetzt", g > 0.0, true)
	if not Streuner.da("goblin") or not HeldFigur.da("Wachsoldat"):
		print("FIGURENLICHT ohne Daten (Kaufkörper fehlen), %d Fehler" % fehler)
		quit(1 if fehler else 0)
		return
	s.zustand.setze("cave_seen")     # sonst spricht der Höhlentext, und das Menü bleibt zu
	s.betrete("cave", Vector2i(10, 16), "UP")
	pruefe("Höhle: ganzer Held mit Grenze", _grenzen(s.held.modell), [g])
	# neue Ausrüstung über das Menü wie im Spiel: beim Schließen baut spiel.gd die Figur neu
	var vorher: int = s.held.modell.get_instance_id()
	s.oeffne_menue()
	await process_frame
	s.held_werte().ausruestung["OFF_HAND"] = Beute.fackel(9991)
	for m: Menue in s.find_children("*", "Menue", true, false): m.zu.emit()
	await process_frame
	pruefe("Menü: Figur neu gebaut", s.held.modell.get_instance_id() != vorher, true)
	pruefe("Höhle: auch nach neuer Ausrüstung", _grenzen(s.held.modell), [g])
	pruefe("Höhle: Raum ohne Grenze", _grenzen(s.gebiet).filter(func(x): return x != 0.0), [])
	# Lyra, Krogg und Grak stehen als Leute in der Höhle (karten.json)
	var da := []
	for l: Node in s.leute.get_children():
		if not l is Leute or l.modell == null: continue
		var id := String(l.daten.get("id", ""))
		if not id in ["lyra_cave", "krogg", "grak"]: continue
		da.append(id)
		pruefe("Höhle: %s" % id, _grenzen(l.modell), [g])
		print("Flächen ohne Schalter an %s: %d" % [id, _ohne(l.modell)])
	da.sort()
	pruefe("alle drei stehen da", da, ["grak", "krogg", "lyra_cave"])
	for ort: Array in [["cave", [g]], ["forest", [0.0]]]:
		var k := Karte.lade(ort[0])
		var st := Streuner.aus_daten({"art": "goblin", "kachel": Vector2i(10, 16), "heim": Vector2i(10, 16), "blick": Vector2i(0, 1), "nr": 1}, k)
		root.add_child(st)
		pruefe("Goblin auf %s" % ort[0], _grenzen(st.figur), ort[1])
		var b := Begleiter.neu(st, 0, s.herde)
		root.add_child(b)
		b.baue_fertig()
		pruefe("Begleiter auf %s" % ort[0], _grenzen(b.figur) if b.figur else null, ort[1])
		b.free()
		st.free()
	s.betrete("forest", Vector2i(10, 28), "UP")
	pruefe("Wald: Held ohne Grenze", _grenzen(s.held.modell), [0.0])
	s.betrete("village", Vector2i(10, 16), "UP")
	var leute_ohne := {}
	for l: Node in s.leute.get_children():
		if l is Leute and l.modell and not l.daten.has("tier"): leute_ohne[_grenzen(l.modell)] = true
	pruefe("Dorf: Leute ohne Grenze", leute_ohne.keys(), [[0.0]])
	print("FIGURENLICHT %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)
