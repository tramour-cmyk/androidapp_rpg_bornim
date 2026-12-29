extends SceneTree
# Fels im Höhlenkampf (Bello 28.12., 19:42): alle fünf Orte bekommen Wand und Boden aus dem Felspaket, kleine Stücke sind markiert, und ohne
# Paket bleibt überall das gemalte Bild. Baut den Ort wie tests/hoehlenlicht_quellen.gd, ohne Bild.
# Aufruf: im Ordner godot mit -s res://tests/hoehlenfels.gd; massgeblich ist die Zeile HOEHLENFELS.

const KampfortS = preload("res://kampf/kampfort.gd")

const ALTES_FEUER := ["halle", "eingang"]     # Bello 29.12., 12:28: hier bleibt die frühere Feuerstelle, gleich was im Lager steht

var fehler := 0

func _initialize() -> void:
	_alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

func _alles() -> void:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/hoehle_fels.json"))
	var regler := FileAccess.get_file_as_string("res://kampf/fels.gdshaderinc")
	var lagen := {}
	for o: String in KampfortS.HOEHLENPLAETZE: lagen[daten["kampf_versatz"].get(o)] = true
	_pruef("jeder Ort hat einen eigenen Versatz", lagen.size() == KampfortS.HOEHLENPLAETZE.size() and not lagen.has(null), str(lagen.keys()))
	for tabelle: Dictionary in [KampfortS.FELS_STOFF, KampfortS.FELS_STOFF_LAGER]:
		for stoff: String in tabelle:
			var teil: String = tabelle[stoff]
			_pruef("%s: Zahlen für %s da" % [teil, stoff], daten.has(teil))
			for k: String in daten.get(teil, {}): _pruef("%s: %s ist ein Regler" % [teil, k], regler.contains(" %s = " % k))
	if not FileAccess.file_exists("res://kampf/daten/kampfort-hoehle-halle.bin"):
		print("HOEHLENFELS ohne Daten (kampf/daten fehlt), %d Fehler" % fehler)
		quit(1 if fehler else 0)
		return
	var paket := true
	for t: String in daten["texturen"].values(): paket = paket and ResourceLoader.exists("res://addons/reeboo_surfaces/textures/%s.png" % t)
	if paket:
		for o: String in KampfortS.HOEHLENPLAETZE: await _ort(o, true)
	var ohne: Dictionary = daten.duplicate(true)     # so tun, als fehle das Paket
	for k: String in ohne["texturen"]: ohne["texturen"][k] = "fehlt"
	Gebiet._fels_daten = ohne
	Hoehlenlicht._schnitte.clear()
	for o: String in KampfortS.HOEHLENPLAETZE: await _ort(o, false)
	_pruef("kleine Stücke je Ort einmal gerechnet", Hoehlenlicht._klein.size() == KampfortS.HOEHLENPLAETZE.size(), "%d" % Hoehlenlicht._klein.size())
	print("HOEHLENFELS %s%s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", "" if paket else " ohne Paket", fehler])
	quit(1 if fehler else 0)

func _ort(o: String, mit: bool) -> void:
	var k = KampfortS.new()
	k.ort = "hoehle"
	k.platz = o
	root.add_child(k)     # ohne Kampf: _ready gibt ohne MARS gleich auf
	k._build_cave()
	var sonne := DirectionalLight3D.new()
	k.add_child(sonne)
	Hoehlenlicht.baue(k, Environment.new(), sonne)
	var fall := "%s %s Paket" % [o, "mit" if mit else "ohne"]
	var da := {}
	var falsch := []
	var fremd := []
	var klein := 0
	var wand := AABB()
	var fels_stoff: Dictionary = KampfortS.FELS_STOFF_LAGER if o == "lager" else KampfortS.FELS_STOFF
	for g: MeshInstance3D in k.forest.find_children("*", "MeshInstance3D", true, false):
		if g.mesh == null or g.name == "Schattenwerfer": continue
		for i in g.mesh.get_surface_count():
			var m := g.get_active_material(i) as ShaderMaterial
			if m == null: continue
			var fels := m.shader.code.contains("#define FELS\n")
			var src := g.mesh.surface_get_material(i)
			var stoff := src.resource_name if src else ""
			if fels and stoff != "" and not fels_stoff.has(stoff): fremd.append(stoff)
			if not fels_stoff.has(stoff): continue
			var teil: String = fels_stoff[stoff]
			da[teil] = true
			if mit: _pruef("%s: Muster um die Zahl des Orts verschoben" % fall, m.get_shader_parameter("fels_versatz") == Gebiet._fels_daten["kampf_versatz"][o])
			if fels != mit or m.shader.code.contains("#define FELS_BODEN\n") != (mit and teil.ends_with("grund")) \
				or (m.get_shader_parameter("fels_tex") != null) != mit or m.get_shader_parameter("tex") == null: falsch.append(stoff)
			if stoff != "feldstein": continue
			var a := g.mesh.surface_get_arrays(i)
			var farbe: PackedColorArray = a[Mesh.ARRAY_COLOR]
			var ecken: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for e: int in a[Mesh.ARRAY_INDEX]:
				if farbe[e].a < 0.5: klein += 1
				else: wand = wand.expand(ecken[e]) if wand.size != Vector3.ZERO else AABB(ecken[e], Vector3.ONE * 0.001)
	_pruef("%s: Wand und Boden gefunden" % fall, da.has(fels_stoff["feldstein"]) and da.has(fels_stoff["erde"]), str(da.keys()))
	_pruef("%s: %s" % [fall, "überall Fels" if mit else "überall das gemalte Bild"], falsch.is_empty(), str(falsch))
	_pruef("%s: kein anderer Stoff mit Fels" % fall, fremd.is_empty(), str(fremd))
	_pruef("%s: kleine Stücke markiert, Wand nicht" % fall, klein > 0 and wand.get_longest_axis_size() > 3.0 * float(Hoehlenlicht.daten()["allgemein"]["klein_bis_m"]), "%d Ecken klein, Wand %.1f m" % [klein, wand.get_longest_axis_size()])
	if o in ALTES_FEUER: _feuer(k, fall)
	k.free()
	await process_frame

## Das Feuer kommt aus eigener Quelle und ist sie ganz: aus einem Ort herausgeschnitten bliebe dort etwas übrig (und hier ein halber Brocken)
func _feuer(k: Node, fall: String) -> void:
	var da := 0
	for m: MeshInstance3D in k.find_children("*", "MeshInstance3D", true, false):
		if String(m.get_parent().name).begins_with("Stueck_feuer"): da += _dreiecke(m.mesh)
	var ganz := 0
	for s: Dictionary in Hoehlenlicht.daten()["orte"][k.platz]["stuecke"]:
		if s["art"] != "feuer": continue
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_buffer(FileAccess.get_file_as_bytes("res://kampf/daten/kampfort-hoehle-%s.bin" % s["aus"]), "", st) != OK: continue
		var w := doc.generate_scene(st)
		for m: MeshInstance3D in w.find_children("*", "MeshInstance3D", true, false): ganz += _dreiecke(m.mesh)
		w.free()
	_pruef("%s: Feuerstelle ganz aus eigener Quelle" % fall, da > 0 and da == ganz, "%d von %d Dreiecken" % [da, ganz])

func _dreiecke(m: Mesh) -> int:
	var n := 0
	for i in m.get_surface_count(): n += m.surface_get_arrays(i)[Mesh.ARRAY_INDEX].size() / 3
	return n
