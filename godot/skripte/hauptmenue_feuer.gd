class_name HauptmenueFeuer
extends RefCounted
# 292.4 (Chef 10.12., 10:22: die vier Helden „so rumstehen“; 11:28 zu Entwurf A: „Lagerfeuer, Ausrichtung, sonst das passt alles. Aber
# vielleicht nicht gar so heftig atmen“): die vier des Hauptmenüs nachts um ein Lagerfeuer. Das Feuer ist die einzige warme Quelle
# (Signatur), drumherum kaltes Blauschwarz und ein schwacher Mond von hinten; das gekaufte Lagerfeuer (REEBOO R7 campfire, wie die
# Höhle) mit Flammen, Glut und Funken, ohne seinen Rauch (Chef 11:08: „wie aus einem schlechten Animationsfilm aus den 80ern“); das
# Licht flackert; die Helden atmen ruhig (kein Standbild mehr). Alle Zahlen in daten/hauptmenue.json; ohne Datei oder mit "an": false
# bleibt das alte Standbild im Schein.

const DATEI := "res://daten/hauptmenue.json"
static var _d := {}

static func daten() -> Dictionary:
	if _d.is_empty() and FileAccess.file_exists(DATEI):
		var j = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
		if j is Dictionary: _d = j
	return _d

static func an() -> bool:
	return bool(daten().get("an", false))

static func v3(a) -> Vector3: return Vector3(float(a[0]), float(a[1]), float(a[2]))
static func farbe(a) -> Color: return Color(float(a[0]), float(a[1]), float(a[2]))

## Höhe des Bilds (dp): je nachdem, wie viele Knöpfe darunter stehen (Chef 10.12., 11:08: „Weiter“ immer einplanen)
static func hoehe_dp(stand: bool, test: bool) -> float:
	var h: Dictionary = daten().get("hoehe_dp", {})
	return float(h.get("test" if test else ("stand" if stand else "neu"), 330))

const RAND := """shader_type canvas_item;
void fragment() {
	vec2 d = min(UV, 1.0 - UV);
	float a = smoothstep(0.0, 0.16, d.x) * smoothstep(0.0, 0.2, d.y);
	COLOR = vec4(0.0, 0.0, 0.0, 1.0 - a);
}
"""
## die Kanten des Bilds weich ins Schwarz des Menüs, damit kein Kasten zu sehen ist
static func rand_weich() -> ColorRect:
	var r := ColorRect.new()
	var sh := Shader.new(); sh.code = RAND
	var m := ShaderMaterial.new(); m.shader = sh
	r.material = m
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

## stellt das gebaute Bild der Helden (HauptmenueHelden) ans Feuer: Licht, Boden, Feuer, Aufstellung, Kamera, ruhiges Atmen
static func richte(h: HauptmenueHelden, vp: SubViewport, schein: ShaderMaterial) -> void:
	var d := daten()
	if schein: schein.set_shader_parameter("farbe", Vector3.ZERO)   # kein Schein ohne Quelle: das Feuer leuchtet
	for c in vp.get_children():
		if c is Light3D: c.free()
		elif c is WorldEnvironment:
			var e: Environment = (c as WorldEnvironment).environment
			e.ambient_light_color = farbe(d["umgebung"]["farbe"])
			e.ambient_light_energy = float(d["umgebung"]["kraft"])
		elif c is Camera3D:
			var k := c as Camera3D
			k.fov = float(d["kamera"]["fov"])
			k.position = v3(d["kamera"]["pos"])
			k.rotation_degrees = Vector3(float(d["kamera"]["neigung"]), 0, 0)
	var mo := DirectionalLight3D.new()   # kalter Mond von hinten oben: nur eine Kante an Schulter und Haar
	mo.light_color = farbe(d["mond"]["farbe"])
	mo.light_energy = float(d["mond"]["kraft"])
	mo.rotation_degrees = v3(d["mond"]["richtung"])
	vp.add_child(mo)
	var mitte := v3(d["feuer"]["mitte"])
	vp.add_child(boden(d["boden"], mitte))
	scheite(vp, d["scheite"], mitte)
	if ResourceLoader.exists(HoehlenEffekte.FEUER):
		var traeger := Node3D.new()
		traeger.name = "Lagerfeuer"
		vp.add_child(traeger)
		HoehlenEffekte.teil(traeger, HoehlenEffekte.FEUER, mitte, d["feuer"])
	var l: Dictionary = d["licht"]
	var o := Flackern.new()
	o.name = "Feuerlicht"
	o.position = mitte + v3(l["hoehe"])
	o.omni_range = float(l["reich"])
	o.omni_attenuation = float(l["abfall"])
	o.light_color = farbe(l["farbe"])
	o.grund = float(l["kraft"])
	o.light_energy = o.grund
	o.spanne = Vector2(float(l["flackern"][0]), float(l["flackern"][1]))
	o.takt = Vector2(float(l["takt_s"][0]), float(l["takt_s"][1]))
	vp.add_child(o)
	var helden: Array = d["helden"]
	for i in mini(h.figuren.size(), helden.size()):
		var f: Node3D = h.figuren[i]
		var hd: Dictionary = helden[i]
		f.position = v3(hd["pos"])
		var zu := mitte - f.position
		# Chef 11:13: alle dem Feuer zugewandt und zum Betrachter geöffnet (Dreiviertel); der Kopf dreht einen Teil zurück zum Betrachter
		f.rotation.y = atan2(zu.x, zu.z) * float(hd["zum_feuer"])
		for kd in f.find_children("*", "SkeletonModifier3D", true, false):
			if kd is HauptmenueHelden.KopfDrehen:
				(kd as HauptmenueHelden.KopfDrehen).grad = -rad_to_deg(f.rotation.y) * float(hd["kopf_zurueck"])
		var ap := Gebiet.finde(f, "AnimationPlayer") as AnimationPlayer
		if ap: ap.speed_scale = float(d["atem_tempo"])   # Chef 11:28: „nicht gar so heftig atmen“

const BODEN := """shader_type spatial;
render_mode specular_disabled;
uniform vec3 mitte = vec3(0.0);
uniform float weit = 2.5;
uniform vec3 erde : source_color = vec3(0.15, 0.12, 0.09);
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float d = length(w.xz - mitte.xz);
	float n = fract(sin(dot(floor(w.xz * 9.0), vec2(12.9898, 78.233))) * 43758.5453);
	ALBEDO = erde * (0.8 + 0.3 * n) * (1.0 - smoothstep(weit * 0.5, weit, d));
	ROUGHNESS = 1.0;
}
"""
## Erde um das Feuer, nach außen ins Schwarz (kein Rand zu sehen)
static func boden(b: Dictionary, mitte: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE * float(b["groesse"])
	mi.mesh = pm
	var sh := Shader.new(); sh.code = BODEN
	var m := ShaderMaterial.new(); m.shader = sh
	m.set_shader_parameter("mitte", mitte)
	m.set_shader_parameter("weit", float(b["weit"]))
	m.set_shader_parameter("erde", farbe(b["farbe"]))
	mi.material_override = m
	return mi

## Scheite im Kreis zur Mitte geneigt, Glut darunter, ein Steinkreis
static func scheite(vp: Node, s: Dictionary, at: Vector3) -> void:
	var holz := StandardMaterial3D.new()
	holz.albedo_color = Color(0.16, 0.10, 0.06)
	var glut := StandardMaterial3D.new()
	glut.albedo_color = Color(0.1, 0.03, 0.0)
	glut.emission_enabled = true
	glut.emission = Color(1.0, 0.35, 0.08)
	glut.emission_energy_multiplier = 1.4
	var n := int(s["zahl"])
	for i in n:
		var mi := MeshInstance3D.new()
		var cy := CylinderMesh.new(); cy.top_radius = 0.04; cy.bottom_radius = 0.05; cy.height = float(s["laenge"])
		mi.mesh = cy
		mi.material_override = holz
		var a := TAU * i / float(n)
		mi.position = at + Vector3(cos(a) * float(s["kreis"]), 0.09, sin(a) * float(s["kreis"]))
		mi.rotation = Vector3(0, -a, 0)
		mi.rotate_object_local(Vector3.FORWARD, deg_to_rad(65))
		vp.add_child(mi)
	var g := MeshInstance3D.new()
	var sp := SphereMesh.new(); sp.radius = 0.13; sp.height = 0.08
	g.mesh = sp; g.material_override = glut; g.position = at + Vector3(0, 0.02, 0)
	vp.add_child(g)
	var stein := StandardMaterial3D.new(); stein.albedo_color = Color(0.22, 0.21, 0.2)
	var k := int(s["steine"])
	for i in k:
		var st := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.07; sm.height = 0.08
		st.mesh = sm; st.material_override = stein
		var a := TAU * i / float(k) + 0.2
		st.position = at + Vector3(cos(a) * float(s["steinkreis"]), 0.03, sin(a) * float(s["steinkreis"]))
		vp.add_child(st)

## Feuerlicht: springt in kurzen, ungleichen Schritten zwischen den Grenzen der Spanne um seine Kraft
class Flackern extends OmniLight3D:
	var grund := 1.0
	var spanne := Vector2(0.8, 1.15)
	var takt := Vector2(0.06, 0.16)
	var _von := 1.0
	var _zu := 1.0
	var _t := 0.0
	var _dauer := 0.1
	func _process(dt: float) -> void:
		_t += dt
		if _t >= _dauer:
			_t = 0.0
			_dauer = randf_range(takt.x, takt.y)
			_von = _zu
			_zu = randf_range(spanne.x, spanne.y)
		light_energy = grund * lerpf(_von, _zu, _t / _dauer)
