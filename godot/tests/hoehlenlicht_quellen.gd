extends SceneTree
# Höhlenlicht (Chef 28.12., 16:17, Fassung A „Jeder Kampfort bekommt genug sichtbare Lichtquellen“): je Höhlenort kein Licht ohne
# sichtbare Quelle, und keine Figur leuchtet selbst. Baut den Ort wie kampfort.gd _setup_world (_build_cave, Hoehlenlicht.baue), ohne Bild.
# Aufruf: im Ordner godot mit -s res://tests/hoehlenlicht_quellen.gd; massgeblich ist die Zeile HOEHLENLICHT.

const KampfortS = preload("res://kampf/kampfort.gd")
const NAH := 3.0          # m: so weit darf die Mitte eines Lichts von seiner Flamme, seinem Pilz liegen (Lichtinsel zur Kampfmitte versetzt)
const MUND := 1.5         # m: so nah muss der Tageslichtkegel am Ausgang der Höhle vorbeigehen
const FIGUR := 1          # Lichtebene der Figuren

var fehler := 0

func _initialize() -> void:
	_alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

func _alles() -> void:
	# die Mindesthelligkeit im Schatten (figur.gd fill) zählt nur unter der Sonne: in der Höhle gibt es für Figuren keine
	var toon: String = (load("res://kampf/toon.gdshader") as Shader).code
	_pruef("Mindesthelligkeit nur unter der Sonne", toon.count("max(b, fill)") == 1 and toon.contains("if (LIGHT_IS_DIRECTIONAL) b = max(b, fill);"))
	var orte: Dictionary = Hoehlenlicht.daten().get("orte", {})
	for o: String in KampfortS.HOEHLENPLAETZE: _pruef("%s: Lichtdaten da" % o, orte.has(o))
	if not FileAccess.file_exists("res://kampf/daten/kampfort-hoehle-halle.bin"):
		print("HOEHLENLICHT ohne Daten (kampf/daten fehlt), %d Fehler" % fehler)
		quit(1 if fehler else 0)
		return
	for o: String in KampfortS.HOEHLENPLAETZE: await _ort(o)
	await _ort("halle")     # zweiter Kampf: Requisiten aus dem Gemerkten
	print("HOEHLENLICHT %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)

func _ort(o: String) -> void:
	var k = KampfortS.new()
	k.ort = "hoehle"
	k.platz = o
	root.add_child(k)     # ohne Kampf: _ready gibt ohne MARS gleich auf
	k._build_cave()
	var env := Environment.new()
	var sonne := DirectionalLight3D.new()
	k.add_child(sonne)
	var t0 := Time.get_ticks_msec()
	Hoehlenlicht.baue(k, env, sonne)
	print("%s: gebaut in %d ms" % [o, Time.get_ticks_msec() - t0])
	var h: Hoehlenlicht = k.forest.get_node("Hoehlenlicht")
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://kampf/daten/hoehle-info-%s.json" % o))
	var quellen: Array[Vector3] = h.quellen.duplicate()
	var ausgang := Vector3.INF
	for m: Dictionary in info["merk"]:
		var p := Vector3(m["pos"][0], m["pos"][1], m["pos"][2])
		if m["name"] == "Pilze": quellen.append(p)
		elif m["name"] == "Ausgang": ausgang = p
	_pruef("%s: sichtbare Quellen" % o, quellen.size() >= 2, "%d" % quellen.size())
	# jede Flamme und jeder versetzte Pilz ist wirklich zu sehen (Netz mit Dreiecken), jede Requisite gefunden
	var stuecke: Array = h.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Stueck") or String(n.name).begins_with("Flamme"))
	var leer: Array = stuecke.filter(func(n: Node) -> bool: return n.find_children("*", "MeshInstance3D", true, false).is_empty())
	var soll: int = h.ort["flammen"].size() + h.ort["stuecke"].filter(func(s: Dictionary) -> bool: return s["art"] != "standfackel").size()
	_pruef("%s: Requisiten und Flammen im Bild" % o, leer.is_empty() and stuecke.size() == soll, "%d von %d, leer %d" % [stuecke.size(), soll, leer.size()])
	var auf_figuren := 0
	for l: Light3D in k.forest.find_children("*", "Light3D", true, false):
		if not l.visible or l.light_energy <= 0.0: continue
		if l.light_cull_mask & FIGUR: auf_figuren += 1
		_pruef("%s: Licht erreicht draußen nicht" % o, (l.light_cull_mask & KampfortS.LICHTEBENE_DRAUSSEN) == 0)
		if l is SpotLight3D:
			var weg: Vector3 = ausgang - l.position
			var neben: float = weg.cross(-l.basis.z).length() if ausgang != Vector3.INF else INF
			_pruef("%s: Tageslicht kommt durch den Ausgang" % o, neben <= MUND, "%.2f m daneben" % neben)
			_pruef("%s: Tageslicht trifft keine Figur" % o, (l.light_cull_mask & FIGUR) == 0)
			continue
		var nah := INF
		for q in quellen: nah = minf(nah, q.distance_to(l.position))
		_pruef("%s: Licht bei %s hat eine Quelle" % [o, l.position], nah <= NAH, "%.2f m" % nah)
	_pruef("%s: Figuren bekommen Licht aus Quellen" % o, auf_figuren >= 1, "%d" % auf_figuren)
	_pruef("%s: Sonne trifft weder Figuren noch Höhle" % o, (sonne.light_cull_mask & (FIGUR | Hoehlenlicht.HOEHLE_EBENE)) == 0)
	# jede Fläche wirft nur einmal Schatten: sonst zeichnet jedes Schattenlicht die Höhle doppelt
	var wirft := {}
	for g: MeshInstance3D in k.forest.find_children("*", "MeshInstance3D", true, false):
		if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or g.mesh == null: continue
		for i in g.mesh.get_surface_count():
			var v: PackedVector3Array = g.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			var flaeche := [v.size(), hash(v)]
			wirft[flaeche] = wirft.get(flaeche, []) + [String(g.name)]
	var doppelt: Array = wirft.values().filter(func(n: Array) -> bool: return n.size() > 1)
	_pruef("%s: jede Fläche wirft einmal Schatten" % o, not wirft.is_empty() and doppelt.is_empty(), "%d Flächen, doppelt %s" % [wirft.size(), doppelt])
	# Fackel in der Hand und Leuchtfunke kommen erst nach dem Aufbau dazu und laufen ebenso weich aus
	var spaeter := OmniLight3D.new()
	k.add_child(spaeter)
	var fremd := OmniLight3D.new()
	root.add_child(fremd)
	_pruef("%s: spätere Lampe weich, außerhalb des Kampforts unverändert" % o, spaeter.light_specular == 0.0 and fremd.light_specular > 0.0)
	fremd.free()
	k.free()
	await process_frame
