class_name Hoehlenlicht
extends Node3D
# Höhlenlicht im Kampf (Chef 28.12., 16:17, Daumen auf „Soll das neue Licht in alle fünf Höhlenorte?“): Licht nur aus sichtbaren
# Quellen, helle Inseln um Feuer, Fackeln und Pilze, dunkle Ecken. Alle Zahlen in daten/hoehlenlicht.json. Hängt am Ort
# (kampfort.gd forest), ersetzt die Lampen aus _build_cave und nimmt der Sonne die Höhle; außerhalb der Höhle wird nichts gebaut.
# Figuren und Boden haben getrennte Lichter (wie die Laternen im Dorf, Gebiet.BODEN_SCHICHT): so überstrahlt nichts neben der Flamme.
# Die Mindesthelligkeit der Figuren (toon.gdshader fill) zählt nur bei Sonnenlicht; ohne Sonne in der Höhle leuchtet keine Figur selbst.

const DATEI := "res://daten/hoehlenlicht.json"
const HOEHLE_EBENE := 1 << 6      # Netz der Höhle und Requisiten
const SCHATTEN_EBENE := 1 << 7    # Schattenwerfer der Höhle
const PILZ_EBENE := 1 << 17       # Pilze, die selbst Quelle sind: ihr eigenes Licht überstrahlt sie nicht
const FARBE := "ALBEDO = t.rgb * eckfarbe(COLOR.rgb);"     # toon.gdshader

var kf: Node3D                    # Kampfort
var ort: Dictionary
var allg: Dictionary
var netz: MeshInstance3D          # die Höhle selbst
var quellen: Array[Vector3] = []  # Orte der sichtbaren Quellen (tests/hoehlenlicht_quellen.gd)
var _netze := {}                  # Ort → Netz, aus dem Requisiten kommen
var _toene := {}                  # Shader → Fassung mit Ton
var wand_schnitt_daten: Dictionary = {}
var _wand_mats: Array[Dictionary] = []
var _wand_aktiv := false
static var _wand_cut_sh: Dictionary = {}
const WAND_CUT_UNIFORMS := "uniform float wall_cut_on = 0.0;\nuniform vec3 wall_cut_cam = vec3(0.0);\nuniform vec3 wall_cut_ziel = vec3(0.0);\nuniform float wall_cut_r_in = 2.6;\nuniform float wall_cut_r_out = 4.8;\nuniform float wall_cut_ziel_ab = 0.8;\n"
const WAND_CUT_ANKER := "\tif (weg > 0.0 && "
const WAND_CUT_CODE := "\tif (!IN_SHADOW_PASS && wall_cut_on > 0.5) {\n\t\tvec3 wc_ab = wall_cut_ziel - wall_cut_cam;\n\t\tfloat wc_len = max(length(wc_ab), 0.001);\n\t\tvec3 wc_dir = wc_ab / wc_len;\n\t\tfloat wc_t = dot(wpos - wall_cut_cam, wc_dir);\n\t\tif (wc_t > 0.0 && wc_t < wc_len - wall_cut_ziel_ab) {\n\t\t\tvec3 wc_p = wall_cut_cam + wc_dir * wc_t;\n\t\t\tfloat wc_d = length(wpos - wc_p);\n\t\t\tfloat wc_fade = 1.0 - smoothstep(wall_cut_r_in, wall_cut_r_out, wc_d);\n\t\t\tif (wc_fade > 0.0) {\n\t\t\t\tconst float bayer[16] = float[16](\n\t\t\t\t\t0.0/16.0,  8.0/16.0,  2.0/16.0, 10.0/16.0,\n\t\t\t\t\t12.0/16.0, 4.0/16.0, 14.0/16.0,  6.0/16.0,\n\t\t\t\t\t3.0/16.0, 11.0/16.0,  1.0/16.0,  9.0/16.0,\n\t\t\t\t\t15.0/16.0, 7.0/16.0, 13.0/16.0,  5.0/16.0\n\t\t\t\t);\n\t\t\t\tivec2 bp = ivec2(mod(FRAGCOORD.xy, 4.0));\n\t\t\t\tif (wc_fade > bayer[bp.y * 4 + bp.x]) discard;\n\t\t\t}\n\t\t}\n\t}\n"

static func daten() -> Dictionary:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	return j if j is Dictionary else {}

## 28.12.: die Höhle ist fünffach belichtet (licht.gd HOEHLE_BELICHTUNG), damit Fels fern der Quellen zu sehen ist; Haut und Haar nah an
## Fackel und Tageslicht brannten dabei weiß aus. Nur die Figur [n] bekommt eine Grenze (daten/hoehlenlicht.json), der Raum bleibt gleich
static var _grenze := -1.0        # einmal gelesen: Begleiter entstehen mitten im Spiel
static func figur_grenze(n: Node) -> void:
	if _grenze < 0.0: _grenze = daten()["karte"]["lampen_grenze"]
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i: int in m.mesh.get_surface_count() if m.mesh else 0:
			var s := m.get_active_material(i) as ShaderMaterial
			if s: s.set_shader_parameter("lampen_grenze", _grenze)

static func baue(kampfort: Node3D, env: Environment, sonne: DirectionalLight3D) -> void:
	var d := daten()
	var h := Hoehlenlicht.new()
	h.name = "Hoehlenlicht"
	h.kf = kampfort
	h.allg = d["allgemein"]
	h.ort = d["orte"][kampfort.platz]
	h.wand_schnitt_daten = d.get("wand_schnitt", {})
	h.set_meta("funke", d["funke"])
	kampfort.forest.add_child(h)
	h._baue(env, sonne)

func _baue(env: Environment, sonne: DirectionalLight3D) -> void:
	env.ambient_light_color = _c(ort["umgebung"])
	env.ambient_light_energy = ort["umgebung_staerke"]
	var draussen: Dictionary = ort.get("sonne_draussen", {})
	sonne.light_cull_mask = kf.LICHTEBENE_DRAUSSEN
	sonne.shadow_enabled = false
	sonne.light_energy = draussen.get("staerke", 0.0)
	if not draussen.is_empty(): sonne.light_color = _c(draussen["farbe"])
	kf._flackern.clear()
	for l: Node in kf.forest.find_children("*", "OmniLight3D", true, false): l.free()
	var alle: Array = kf.forest.find_children("Hoehle*", "MeshInstance3D", true, false)
	if alle.is_empty(): return     # ohne gebaute Daten
	netz = alle[0]
	_netz_umbauen()
	_schattenwerfer()
	for s: Dictionary in ort["stuecke"]: _stelle(s)
	for f: Dictionary in ort["flammen"]: _flamme(f)
	for l: Dictionary in ort["lichter"]: _licht(l)
	for n: MeshInstance3D in _netze.values():
		n.get_meta("wurzel").free()
	_netze.clear()
	get_tree().node_added.connect(_dazu)

## Fackel in der Hand und Leuchtfunke kommen später (figur.gd): in der Höhle laufen sie ebenso weich aus
func _dazu(n: Node) -> void:
	if n is OmniLight3D and kf.is_ancestor_of(n): (n as OmniLight3D).light_specular = 0.0
	elif n is Funke and kf.is_ancestor_of(n): _funke.call_deferred(n)

func _c(a: Array) -> Color: return Color(a[0], a[1], a[2])
func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func _stoff(n: MeshInstance3D, i: int) -> String:
	var m := n.mesh.surface_get_material(i)
	return m.resource_name if m else ""

## Dreiecke einer Fläche ganz in der Kugel (drin) oder alle übrigen; Fackel: vom Fels nur der schmale Halter, Pfosten: ganze Höhe
func _teil(m: Mesh, i: int, s: Dictionary, stoff: String, drin: bool) -> Array:
	var a := m.surface_get_arrays(i)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var mitte := _v(s["mitte"])
	var r: float = s["r"]
	var eben := Vector3(1, 0, 1) if s["art"] == "pfosten" else Vector3.ONE
	var kante: float = allg["halter_kante_m"] if s["art"] == "wandfackel" and stoff == "feldstein" else INF
	var neu := PackedInt32Array()
	for d in range(0, ix.size(), 3):
		var p := v[ix[d]]; var q := v[ix[d + 1]]; var t := v[ix[d + 2]]
		var innen := (p * eben).distance_to(mitte) <= r and (q * eben).distance_to(mitte) <= r and (t * eben).distance_to(mitte) <= r
		if innen: innen = minf(p.distance_to(q), minf(q.distance_to(t), p.distance_to(t))) < kante
		if innen == drin: neu.append_array([ix[d], ix[d + 1], ix[d + 2]])
	a[Mesh.ARRAY_INDEX] = neu
	return a

static var _klein := {}     # [Ort, Fläche] → Eckfarben mit den kleinen Stücken: das Netz eines Orts ist immer gleich, einmal je Spielstart gerechnet
## Netz ohne die alten Flammenkegel und ohne versetzte Quellen, Fels und Boden im Ton des Orts, auf eigener Lichtebene
func _netz_umbauen() -> void:
	# erst die Vorlage für Requisiten aus demselben Ort sichern
	var vorlage := MeshInstance3D.new()
	vorlage.mesh = netz.mesh
	for i in netz.mesh.get_surface_count(): vorlage.set_surface_override_material(i, netz.get_active_material(i))
	vorlage.set_meta("wurzel", vorlage)
	_netze[kf.platz] = vorlage
	var am := ArrayMesh.new()
	var stoffe: Array[Material] = []
	for i in netz.mesh.get_surface_count():
		var stoff := _stoff(netz, i)
		if stoff == "flamme": continue
		var a := netz.mesh.surface_get_arrays(i)
		var rest := netz.mesh
		for s: Dictionary in ort["weg"]:
			if not stoff in allg["stoffe"][s["art"]]: continue
			a = _teil(rest, i if rest == netz.mesh else 0, s, stoff, false)
			var zw := ArrayMesh.new()
			if a[Mesh.ARRAY_INDEX].is_empty(): break
			zw.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			rest = zw
		if stoff == "feldstein" and ort.has("wand_offen"): _oeffne(a, ort["wand_offen"])
		if a[Mesh.ARRAY_INDEX].is_empty(): continue
		if stoff == "feldstein":
			var fuer := [kf.platz, i]
			if not _klein.has(fuer):
				_kleine_stuecke(a, allg["klein_bis_m"])
				_klein[fuer] = a[Mesh.ARRAY_COLOR]
			a[Mesh.ARRAY_COLOR] = _klein[fuer]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		am.surface_set_material(am.get_surface_count() - 1, netz.mesh.surface_get_material(i))
		var m := netz.get_active_material(i)
		if stoff == "feldstein": m = _getoent(m, _c(ort["wand_ton"]), ort["ohne_gruen"])
		elif stoff in allg["getoent"]: m = _getoent(m, _c(ort["boden_ton"]), ort["ohne_gruen"])
		elif stoff == "pilz" and ort.has("pilz_glut"):
			m = m.duplicate()
			(m as ShaderMaterial).set_shader_parameter("glow", ort["pilz_glut"])
		_merke_wand(m, stoff)
		stoffe.append(m)
	netz.mesh = am
	for i in stoffe.size(): netz.set_surface_override_material(i, stoffe[i])
	netz.layers = HOEHLE_EBENE
	if ort.has("draussen_ton"):
		for d: MeshInstance3D in kf.forest.find_children("Draussen*", "MeshInstance3D", true, false):
			for i in d.mesh.get_surface_count(): d.set_surface_override_material(i, _getoent(d.get_active_material(i), _c(ort["draussen_ton"])))

## Kleine, frei stehende Stücke (Brocken, Steine am Feuer) an Eckfarbe Alpha 0 erkennbar: Fels mit kleinerem Muster (fels.gdshaderinc)
static func _kleine_stuecke(a: Array, bis: float) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var gleich := {}     # Lage → erste Ecke dort: an harten Kanten steht jede Ecke mehrfach im Netz
	var zu := PackedInt32Array()
	zu.resize(v.size())
	for i in v.size():
		var p := v[i].snappedf(0.001)
		if not gleich.has(p): gleich[p] = i
		zu[i] = gleich[p]
	for d in range(0, ix.size(), 3):
		var w := _wurzel(zu, ix[d])
		zu[_wurzel(zu, ix[d + 1])] = w
		zu[_wurzel(zu, ix[d + 2])] = w
	var kasten := {}
	for i in ix:
		var w := _wurzel(zu, i)
		kasten[w] = (kasten[w] as AABB).expand(v[i]) if kasten.has(w) else AABB(v[i], Vector3.ZERO)
	var farbe: PackedColorArray = a[Mesh.ARRAY_COLOR]
	for i in ix:
		if (kasten[_wurzel(zu, i)] as AABB).get_longest_axis_size() <= bis: farbe[i].a = 0.0
	a[Mesh.ARRAY_COLOR] = farbe

static func _wurzel(zu: PackedInt32Array, i: int) -> int:
	while zu[i] != i:
		zu[i] = zu[zu[i]]     # Weg verkürzen
		i = zu[i]
	return i

## Felswand zwischen Kamera und Kämpfern (Stollen: sie verdeckte den dritten Gegner): Dreiecke ganz im Quader fallen weg, unten bleibt sie stehen
func _oeffne(a: Array, quader: Dictionary) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var raum := AABB(_v(quader["von"]), _v(quader["bis"]) - _v(quader["von"]))
	var neu := PackedInt32Array()
	for d in range(0, ix.size(), 3):
		if not (raum.has_point(v[ix[d]]) and raum.has_point(v[ix[d + 1]]) and raum.has_point(v[ix[d + 2]])): neu.append_array([ix[d], ix[d + 1], ix[d + 2]])
	a[Mesh.ARRAY_INDEX] = neu

func _getoent(alt: Material, ton: Color, ohne_gruen := false) -> Material:
	var sm := alt as ShaderMaterial
	if sm == null or not sm.shader.code.contains(FARBE): return alt     # der Himmel hat keine Tönung
	var fuer := [sm.shader, ohne_gruen]
	if not _toene.has(fuer):
		var sh := Shader.new()
		var kopf := "uniform vec3 ton = vec3(1.0);\n"
		var farbe := FARBE.replace(";", " * ton;")
		if ohne_gruen:
			kopf += "uniform vec3 erdton = vec3(1.0);\nuniform vec3 gruen = vec3(1.0);     // ab, bis, anteil\n"
			farbe += " ALBEDO = mix(ALBEDO, erdton * max(ALBEDO.r, ALBEDO.g * gruen.z), smoothstep(gruen.x, gruen.y, ALBEDO.g / max(ALBEDO.r, 0.001)));"
		sh.code = sm.shader.code.replace("void vertex() {", kopf + "void vertex() {").replace(FARBE, farbe)
		_toene[fuer] = sh
	var m := sm.duplicate() as ShaderMaterial
	m.shader = _toene[fuer]
	m.set_shader_parameter("ton", Vector3(ton.r, ton.g, ton.b))
	if ohne_gruen:
		var g: Dictionary = allg["gruen"]
		m.set_shader_parameter("gruen", Vector3(g["ab"], g["bis"], g["anteil"]))
		m.set_shader_parameter("erdton", _v(g["ton"]))
	return m

static func _wand_cut_shader(base_sh: Shader) -> Shader:
	var key: String = base_sh.code
	if not _wand_cut_sh.has(key):
		var sh := Shader.new()
		sh.code = key.replace("void vertex() {", WAND_CUT_UNIFORMS + "void vertex() {").replace(WAND_CUT_ANKER, WAND_CUT_CODE + WAND_CUT_ANKER)
		_wand_cut_sh[key] = sh
	return _wand_cut_sh[key] as Shader

func _merke_wand(mat: Material, stoff: String) -> void:
	var stoffe: Dictionary = wand_schnitt_daten.get("stoffe", {})
	if not stoffe.has(stoff):
		return
	var sm := mat as ShaderMaterial
	if sm == null or sm.shader == null or not sm.shader.code.contains(WAND_CUT_ANKER):
		return
	var normal_sh: Shader = sm.shader
	_wand_mats.append({
		"mat": sm,
		"normal": normal_sh,
		"cut": _wand_cut_shader(normal_sh),
		"cfg": stoffe[stoff] as Dictionary,
	})

## Schaltet nur feldstein und balken beim Drehen auf die Bayer-4x4-Ausschnitt-Variante (im Ausgangsblick bleibt der normale Shader ohne Zusatz-discard).
func wand_schnitt(dreh_grad: float, cam_pos: Vector3, ziel_pos: Vector3) -> void:
	if _wand_mats.is_empty():
		return
	var aktiv: bool = absf(dreh_grad) >= float(wand_schnitt_daten.get("aktiv_ab_grad", 5.0))
	var ziel_w := Vector3(ziel_pos.x, float(wand_schnitt_daten.get("ziel_hoehe_m", 1.0)), ziel_pos.z)
	if aktiv != _wand_aktiv:
		_wand_aktiv = aktiv
		for entry: Dictionary in _wand_mats:
			var sm: ShaderMaterial = entry["mat"]
			if not is_instance_valid(sm):
				continue
			sm.shader = (entry["cut"] if aktiv else entry["normal"]) as Shader
			if aktiv:
				var cfg: Dictionary = entry["cfg"]
				sm.set_shader_parameter("wall_cut_on", 1.0)
				sm.set_shader_parameter("wall_cut_r_in", float(cfg.get("r_in", 2.6)))
				sm.set_shader_parameter("wall_cut_r_out", float(cfg.get("r_out", 4.8)))
				sm.set_shader_parameter("wall_cut_ziel_ab", float(cfg.get("abstand_ziel_m", 0.8)))
	if aktiv:
		for entry: Dictionary in _wand_mats:
			var sm: ShaderMaterial = entry["mat"]
			if not is_instance_valid(sm):
				continue
			sm.set_shader_parameter("wall_cut_cam", cam_pos)
			sm.set_shader_parameter("wall_cut_ziel", ziel_w)

## Die Höhle wirft nur für diese Lichter Schatten (Säulen, Pfosten), unsichtbar, ohne die leuchtenden Stoffe
func _schattenwerfer() -> void:
	var am := ArrayMesh.new()
	for i in netz.mesh.get_surface_count():
		if not _stoff(netz, i) in allg["ohne_schatten"]: am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, netz.mesh.surface_get_arrays(i))
	var s := MeshInstance3D.new()
	s.name = "Schattenwerfer"
	s.mesh = am
	var m := StandardMaterial3D.new()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	s.material_override = m
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	s.layers = SCHATTEN_EBENE
	add_child(s)

func _vorlage(o: String) -> MeshInstance3D:
	if _netze.has(o): return _netze[o]
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_buffer(FileAccess.get_file_as_bytes("res://kampf/daten/kampfort-hoehle-%s.bin" % o), "", st) != OK: return null
	var w := doc.generate_scene(st) as Node3D
	kf._toon_all(w)
	var n: MeshInstance3D = w.find_children("Hoehle*", "MeshInstance3D", true, false)[0]
	for i in n.mesh.get_surface_count():
		var stoff := _stoff(n, i)
		if not kf.LEUCHTEN.has(stoff): continue
		var m := n.get_active_material(i) as ShaderMaterial
		m.set_shader_parameter("glow", kf.LEUCHT_STAERKE.get(stoff, 1.0))
		m.set_shader_parameter("glow_col", kf.LEUCHTEN[stoff])
	n.set_meta("wurzel", w)
	_netze[o] = n
	return n

## Flächen einer Requisite [Stoff, Netz, Material] aus dem Netz ihres Orts; gemerkt, damit das Netz eines anderen Orts nur einmal gelesen wird
static var _schnitte := {}
func _schneide(s: Dictionary) -> Array:
	var fuer := [s["art"], s["aus"], s["mitte"], s["r"]]
	if _schnitte.has(fuer): return _schnitte[fuer]
	var aus := []
	var n := _vorlage(s["aus"])
	if n == null: return aus
	for i in n.mesh.get_surface_count():
		var stoff := _stoff(n, i)
		if not stoff in allg["stoffe"][s["art"]]: continue
		var a := _teil(n.mesh, i, s, stoff, true)
		if a[Mesh.ARRAY_INDEX].is_empty(): continue
		if stoff == "feldstein": _kleine_stuecke(a, allg["klein_bis_m"])
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		aus.append([stoff, am, n.get_active_material(i)])
	_schnitte[fuer] = aus
	return aus

func _stelle(s: Dictionary) -> void:
	if s["art"] == "standfackel":
		var h := DorfEffekte.halter(s["lang"])
		h.position = _v(s["pos"])
		h.basis = Basis(_v(s["achse"]).normalized(), deg_to_rad(s["neigung"]))
		Gebiet.male(h, null)
		h.layers = HOEHLE_EBENE
		add_child(h)
		return
	var k := Node3D.new()
	k.name = "Stueck_" + String(s["art"])
	for schnitt: Array in _schneide(s):
		var stoff: String = schnitt[0]
		var m := MeshInstance3D.new()
		m.mesh = schnitt[1]
		m.position = -_v(s["mitte"])
		m.layers = PILZ_EBENE if s["art"] == "pilz" else HOEHLE_EBENE
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.material_override = schnitt[2]
		m.set_meta("stoff", stoff)
		if stoff == "feldstein": m.material_override = _getoent(m.material_override, _c(ort["wand_ton"]) * float(allg["stein_abdunkeln"]))
		if s.has("glut"):
			m.material_override = m.material_override.duplicate()
			(m.material_override as ShaderMaterial).set_shader_parameter("glow", s["glut"])
		_merke_wand(m.material_override, stoff)
		k.add_child(m)
	k.position = _v(s["pos"])
	k.rotation_degrees = _v(s["dreh"])
	k.scale = Vector3.ONE * float(s["gross"])
	add_child(k, true)
	if s["art"] == "pilz": quellen.append(k.position)

## Flamme der Handfackel (skripte/fackel.gd), am Lagerfeuer mit den Funken des Dorffeuers
func _flamme(f: Dictionary) -> void:
	var fackel := Fackel.new()
	Fackel.teile(fackel)
	var fl := fackel.flamme
	fackel.remove_child(fl)
	fackel.free()
	fl.name = "Flamme"
	fl.position = _v(f["pos"])
	fl.scale = Vector3.ONE * float(f["gross"])
	add_child(fl, true)
	quellen.append(fl.position)
	if f["funken"] and Grafik.kits():
		HoehlenEffekte.teil(self, HoehlenEffekte.FEUER, fl.position - Vector3(0, float(allg["flamme_ueber"]) * float(f["gross"]), 0), {"lagen": ["Embers"]})

func _licht(d: Dictionary) -> void:
	var l: Light3D
	if d.has("ziel"):
		var s := SpotLight3D.new()
		s.spot_range = d["reichweite"]; s.spot_angle = d["winkel"]; s.spot_attenuation = d["abfall"]; s.spot_angle_attenuation = d["rand"]
		s.basis = Basis.looking_at(_v(d["ziel"]) - _v(d["pos"]))
		l = s
	else:
		var o := OmniLight3D.new()
		o.omni_range = d["reichweite"]; o.omni_attenuation = d["abfall"]
		o.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
		l = o
	l.name = "Licht"
	l.position = _v(d["pos"])
	l.light_color = _c(d["farbe"])
	l.light_energy = d["staerke"]
	l.light_specular = 0.0     # weich auslaufend (toon.gdshader)
	var figuren: int = 0xFFFFF & ~kf.LICHTEBENE_DRAUSSEN & ~HOEHLE_EBENE & ~PILZ_EBENE
	l.light_cull_mask = {"figuren": figuren, "hoehle": HOEHLE_EBENE, "beide": figuren | HOEHLE_EBENE}[d["trifft"]]
	if d["schatten"]:
		l.shadow_enabled = Grafik.innen_schatten()
		l.shadow_bias = allg["schatten_bias"]
		l.add_to_group("grafik_schatten")
	add_child(l, true)
	if d["flackert"]: kf._flackern.append([l, float(d["staerke"]) / float(allg["flackern_mitte"]), l.position.x * float(allg["flackern_versatz"])])     # das Flackern schwankt um flackern_mitte

## Leuchtfunke kleiner und weicher, sonst überstrahlt er den Helden zwischen den Lichtinseln
func _funke(f: Funke) -> void:
	if not is_instance_valid(f): return
	var d: Dictionary = get_meta("funke")
	f._hd = d["hoehe"]
	f.grund = d["staerke"]
	f.licht.omni_attenuation = d["abfall"]
	var m := f.kern.material_override as StandardMaterial3D     # ohne Tiefe, sonst zieht die Tusche einen Ring um ihn
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.render_priority = 100     # nach der Tusche, wie die Flamme der Fackel
	if f.r7 == null: return
	DorfEffekte.massstab(f.r7, d["gross"])
	for p: GPUParticles3D in f.r7.find_children("*", "GPUParticles3D", true, false):
		var pm := (p.material_override as ShaderMaterial).duplicate() as ShaderMaterial
		pm.set_shader_parameter("emission_energy", float(pm.get_shader_parameter("emission_energy")) * float(d["glanz"]))
		p.material_override = pm
	DorfEffekte.daempfe(f.r7, 1.0, 1.0, d["deckung"])
