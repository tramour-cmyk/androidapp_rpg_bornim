extends SceneTree
# Berta (Chef 10.12., 10:22: Hauptmenü „mit den jetzt 4 Helden, die ja da irgendwie so rumstehen … ansprechender“): Entwurfsbilder,
# nichts im Spiel geändert. Das heutige Hauptmenü wird gebaut und nur hier, im Bild, umgestellt.
#   heute: wie im Spiel
#   a: Am Feuer (292.4): Lagerfeuer vorn in der Mitte, die einzige warme Quelle; die vier im Halbkreis dahinter, kalter Mond von hinten
#   b: Fackeln am Tor: zwei Fackeln rahmen die vier, versetzt in die Tiefe wie zum Aufbruch; Bild über den ganzen Schirm, Knöpfe darüber
#   c: In Bornim: die vier nachts an Garricks Feuer im Dorf, Spielkamera diagonal; das Menü liegt über der lebenden Welt
# Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/hauptmenue_varianten_berta.gd -- --aus=<ordner> --v=heute|a|b|c [--bilder=N]
var aus := "/tmp"
var v := "heute"
var bilder := 1
var einst := false  # --einstellungen: die Seite „Einstellungen“ des Hauptmenüs (292.4)
var stand := false  # --stand: ein Spielstand da („Weiter“, „Spielstände“), auch ohne Testmodus
var test := false   # --test: das Hauptmenü des Chefs: Testmodus an und ein Spielstand da („Weiter“, „Spielstände“, „Schnellstart“)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--v="): v = a.substr(4)
		if a.begins_with("--bilder="): bilder = int(a.substr(9))
		if a == "--test": test = true; stand = true
		if a == "--stand": stand = true
		if a == "--einstellungen": einst = true
	_lauf.call_deferred()

func knips(n: String) -> void:
	await RenderingServer.frame_post_draw
	var p := "%s/%s%s.png" % [aus, n, "_test" if test else ("_stand" if stand else "")]
	root.get_texture().get_image().save_png(p)
	print("BERTABILD ", p)

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("BERTABILD ohne Kaufmodelle"); quit(0); return
	DirAccess.make_dir_recursive_absolute(aus)
	Testmodus.geladen = true
	Testmodus.an = test
	if stand:
		var f := FileAccess.open(Spielstand.datei(4), FileAccess.WRITE)   # Probestand, am Ende wieder weg
		f.store_string(JSON.stringify({"version": Spielstand.VERSION, "zustand": {"minuten": 600}, "held": {"name": "Ralph", "stufe": 3},
			"ort": {"karte": "village"}, "gespeichert": 1}))
		f.close()
	if v == "c":
		await in_bornim()
		return
	Hauptmenue.vorspann_gezeigt = true
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	for i in 3: await process_frame
	var hh := hm.find_children("*", "HauptmenueHelden", true, false)
	var h: HauptmenueHelden = hh[0] if not hh.is_empty() else null
	if v != "heute" and h:
		h.set_process(false)
		h._v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		match v:
			"a": am_feuer(hm, h)
			"b": fackeln(hm, h)
		rand_weich(h)
	if einst: hm.einstellungen()
	for i in 25: await process_frame
	await _bilder_machen()

func _bilder_machen() -> void:
	for n in bilder:
		await knips("menue_%s%s" % [v, "" if bilder == 1 else "_%03d" % n])
		if bilder > 1:
			await process_frame   # 30 Bilder je s bei --fixed-fps 30
	if stand: DirAccess.remove_absolute(ProjectSettings.globalize_path(Spielstand.datei(4)))
	quit(0)

# ---------------------------------------------------------------- Bausteine
func licht_weg(vp: SubViewport) -> void:
	for c in vp.get_children():
		if c is Light3D: c.queue_free()
		if c is WorldEnvironment:
			var e: Environment = (c as WorldEnvironment).environment
			e.ambient_light_color = Color(0.10, 0.12, 0.19)   # kaltes Blauschwarz außerhalb des Lichts
			e.ambient_light_energy = 0.55

func mond(vp: SubViewport, kraft: float) -> void:
	var m := DirectionalLight3D.new()   # kalter Mond von hinten oben: nur eine Kante an Schulter und Haar
	m.light_color = Color(0.55, 0.65, 0.95)
	m.light_energy = kraft
	m.rotation_degrees = Vector3(-35, 160, 0)
	vp.add_child(m)

func feuer(vp: Node, at: Vector3, gross: float, energie: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = at + Vector3(0, 0.3 * gross, 0)
	o.omni_range = 5.0 * gross
	o.omni_attenuation = 1.1
	o.light_color = Color(1.0, 0.58, 0.26)
	o.light_energy = energie
	vp.add_child(o)
	var fl := CPUParticles3D.new()   # wie Gebiet.baue_feuer, Flammen
	fl.amount = 40; fl.lifetime = 0.7; fl.preprocess = 1.0
	fl.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; fl.emission_sphere_radius = 0.13 * gross
	fl.direction = Vector3.UP; fl.spread = 14.0; fl.gravity = Vector3(0, 0.6, 0)
	fl.initial_velocity_min = 0.35 * gross; fl.initial_velocity_max = 0.7 * gross
	fl.scale_amount_min = 1.6; fl.scale_amount_max = 2.6
	var cv := Curve.new(); cv.add_point(Vector2(0, 1.0)); cv.add_point(Vector2(1, 0.15)); fl.scale_amount_curve = cv
	var gr := Gradient.new(); gr.set_color(0, Color(1.0, 0.85, 0.45, 0.9)); gr.add_point(0.4, Color(1.0, 0.5, 0.15, 0.8)); gr.set_color(gr.get_point_count() - 1, Color(0.6, 0.15, 0.05, 0))
	fl.color_ramp = gr
	var qm := QuadMesh.new(); qm.size = Vector2(0.14, 0.18) * gross
	qm.material = Gebiet.punkt_mat(true)   # weicher Punkt wie die Lagerfeuer im Dorf
	fl.mesh = qm
	fl.position = at
	vp.add_child(fl)
	var fu := fl.duplicate() as CPUParticles3D   # Funken: wenige, steigen hoch und verglühen
	fu.amount = 10; fu.lifetime = 1.8; fu.spread = 25.0
	fu.initial_velocity_min = 0.6 * gross; fu.initial_velocity_max = 1.1 * gross
	fu.scale_amount_min = 0.15; fu.scale_amount_max = 0.3
	vp.add_child(fu)
	return o

func scheiter(vp: Node, at: Vector3) -> void:
	var holz := StandardMaterial3D.new()
	holz.albedo_color = Color(0.16, 0.10, 0.06)
	var glut := StandardMaterial3D.new()
	glut.albedo_color = Color(0.1, 0.03, 0.0)
	glut.emission_enabled = true
	glut.emission = Color(1.0, 0.35, 0.08)
	glut.emission_energy_multiplier = 1.4
	for i in 5:   # Scheite im Kreis, zur Mitte geneigt
		var s := MeshInstance3D.new()
		var cy := CylinderMesh.new(); cy.top_radius = 0.04; cy.bottom_radius = 0.05; cy.height = 0.55
		s.mesh = cy
		s.material_override = holz
		var a := TAU * i / 5.0
		s.position = at + Vector3(cos(a) * 0.14, 0.09, sin(a) * 0.14)
		s.rotation = Vector3(0, -a, 0)
		s.rotate_object_local(Vector3.FORWARD, deg_to_rad(65))
		vp.add_child(s)
	var g := MeshInstance3D.new()
	var sp := SphereMesh.new(); sp.radius = 0.13; sp.height = 0.08
	g.mesh = sp; g.material_override = glut; g.position = at + Vector3(0, 0.02, 0)
	vp.add_child(g)
	var ring := StandardMaterial3D.new(); ring.albedo_color = Color(0.22, 0.21, 0.2)
	for i in 9:   # Steinkreis
		var st := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.07; sm.height = 0.08
		st.mesh = sm; st.material_override = ring
		var a := TAU * i / 9.0 + 0.2
		st.position = at + Vector3(cos(a) * 0.34, 0.03, sin(a) * 0.34)
		vp.add_child(st)

const BODEN := """shader_type spatial;
render_mode specular_disabled;
uniform vec3 mitte = vec3(0.0);
uniform float weit = 2.5;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float d = length(w.xz - mitte.xz);
	float n = fract(sin(dot(floor(w.xz * 9.0), vec2(12.9898, 78.233))) * 43758.5453);
	ALBEDO = vec3(0.15, 0.12, 0.09) * (0.8 + 0.3 * n) * (1.0 - smoothstep(weit * 0.5, weit, d));
	ROUGHNESS = 1.0;
}
"""
func boden(vp: Node, groesse: float, mitte := Vector3.ZERO, weit := 2.5) -> void:
	var b := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(groesse, groesse)
	b.mesh = pm
	var sh := Shader.new(); sh.code = BODEN
	var m := ShaderMaterial.new(); m.shader = sh
	m.set_shader_parameter("mitte", mitte); m.set_shader_parameter("weit", weit)
	b.material_override = m
	vp.add_child(b)

func fackel(vp: Node, at: Vector3) -> OmniLight3D:
	var pfahl := MeshInstance3D.new()
	var cy := CylinderMesh.new(); cy.top_radius = 0.035; cy.bottom_radius = 0.045; cy.height = at.y
	pfahl.mesh = cy
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.32, 0.22, 0.13)
	pfahl.material_override = m
	pfahl.position = Vector3(at.x, at.y / 2.0, at.z)
	vp.add_child(pfahl)
	return feuer(vp, at, 1.0, 1.6)

const RAND := """shader_type canvas_item;
void fragment() {
	vec2 d = min(UV, 1.0 - UV);
	float a = smoothstep(0.0, 0.16, d.x) * smoothstep(0.0, 0.2, d.y);
	COLOR = vec4(0.0, 0.0, 0.0, 1.0 - a);
}
"""
## die Kanten des Bilds weich ins Schwarz des Menüs, damit kein Kasten zu sehen ist
func rand_weich(h: Control) -> void:
	var r := ColorRect.new()
	var sh := Shader.new(); sh.code = RAND
	var m := ShaderMaterial.new(); m.shader = sh
	r.material = m
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(r)

# ---------------------------------------------------------------- A Am Feuer
func am_feuer(hm: Hauptmenue, h: HauptmenueHelden) -> void:
	var vp := h._v
	licht_weg(vp)
	mond(vp, 0.35)
	var mitte := Vector3(0, 0, 0.55)
	boden(vp, 8.0, mitte, 1.9)
	scheiter(vp, mitte)
	# Chef 10.12., 11:08 („Rauch … wie aus einem schlechten Animationsfilm aus den 80ern“): gekauftes Lagerfeuer (REEBOO R7 campfire,
	# wie die Höhle) mit Flammen, Glut und Funken, ohne seinen Rauch; das Licht unser eigenes, flackernd
	if ResourceLoader.exists(HoehlenEffekte.FEUER):
		var traeger := Node3D.new()
		vp.add_child(traeger)
		HoehlenEffekte.teil(traeger, HoehlenEffekte.FEUER, mitte, {"lagen": ["Flames", "Glow", "Embers"], "gross": 0.8, "menge": 1.0, "versatz": [0, 0.02, 0]})
	var fo := OmniLight3D.new()
	fo.position = mitte + Vector3(0, 0.6, 0.1)   # Mitte der Flammen: erreicht die Gesichter unter Kapuze und Hut
	fo.omni_range = 6.0; fo.omni_attenuation = 0.9
	fo.light_color = Color(1.0, 0.58, 0.26); fo.light_energy = 2.6
	vp.add_child(fo)
	_flackern(fo, 2.6)
	# Halbkreis um das Feuer, jeder zum Feuer gewandt, der Kopf leicht zum Spieler
	var lagen := [Vector3(-0.95, 0, 0.75), Vector3(-0.4, 0, -0.05), Vector3(0.4, 0, -0.05), Vector3(0.95, 0, 0.75)]   # Chef 11:10: die Äußeren näher ans Feuer
	for i in h.figuren.size():
		var f: Node3D = h.figuren[i]
		f.position = lagen[i]
		var zu := mitte - f.position
		# Chef 11:13: alle gleich, dem Feuer zugewandt und zum Betrachter geöffnet (Dreiviertel); der Kopf dreht ein Drittel zurück
		# die Klosterschülerin steht in ihrer Haltung schon schräger als die Wachsoldatin: weniger Drehung, sonst Profil
		f.rotation.y = atan2(zu.x, zu.z) * (0.3 if i == 3 else 0.6)
		for kd in f.find_children("*", "SkeletonModifier3D", true, false):
			if kd is HauptmenueHelden.KopfDrehen:
				# Klosterschülerin (Chef 11:13: Kapuze „völlig im Gesicht“): die Kapuze ist Teil der Kutte (Teil_MH_KUTTE), nicht
				# abnehmbar; darum schaut sie mehr zum Betrachter, damit der Feuerschein unter die Kapuze fällt
				(kd as HauptmenueHelden.KopfDrehen).grad = -rad_to_deg(f.rotation.y) * (0.75 if i == 3 else 0.33)
	h.get_child(0).material.set_shader_parameter("farbe", Vector3(0.0, 0.0, 0.0))   # Schein hinter dem Bild aus: das Feuer leuchtet
	h.custom_minimum_size = Vector2(hm.box.custom_minimum_size.x + 48 * AktionsKnopf.DP, h.custom_minimum_size.y * (1.15 if test else (1.3 if stand else 1.6)))   # passt zur Höhe, die die Knöpfe lassen
	for c in vp.get_children():
		if c is Camera3D:
			c.fov = 30.0
			c.position = Vector3(0, 1.35, 6.0)   # tiefer: unter die Kapuzen
			c.rotation_degrees.x = -7.0

func _flackern(o: OmniLight3D, basis: float) -> void:
	var tw := o.create_tween().set_loops()
	for k in 12:
		tw.tween_property(o, "light_energy", basis * randf_range(0.8, 1.15), randf_range(0.06, 0.16))

# ---------------------------------------------------------------- B Fackeln am Tor
func fackeln(hm: Hauptmenue, h: HauptmenueHelden) -> void:
	var vp := h._v
	licht_weg(vp)
	mond(vp, 0.45)
	boden(vp, 10.0, Vector3(0, 0, 0.1), 2.3)
	for x in [-1.3, 1.3]:
		_flackern(fackel(vp, Vector3(x, 1.55, 0.75)), 2.2)
	var lagen := [Vector3(-1.0, 0, 0.3), Vector3(-0.35, 0, -0.55), Vector3(0.35, 0, -0.55), Vector3(1.0, 0, 0.3)]
	for i in h.figuren.size():
		h.figuren[i].position = lagen[i]
		h.figuren[i].rotation.y = deg_to_rad([20.0, 10.0, -10.0, -20.0][i])
	h.get_child(0).material.set_shader_parameter("farbe", Vector3(0.05, 0.035, 0.02))
	# größer: über die volle Breite, höher
	h.custom_minimum_size = Vector2(hm.box.custom_minimum_size.x + 48 * AktionsKnopf.DP, h.custom_minimum_size.y * (1.15 if test else (1.3 if stand else 1.6)))   # passt zur Höhe, die die Knöpfe lassen
	for c in vp.get_children():
		if c is Camera3D:
			c.fov = 30.0
			c.position = Vector3(0, 1.25, 5.2)
			c.rotation_degrees.x = -4.0

# ---------------------------------------------------------------- C In Bornim
const OBEN_UNTEN := """shader_type canvas_item;
uniform float oben = 0.22;
uniform float unten = 0.64;
void fragment() {
	float y = UV.y;
	float a = 1.0 - smoothstep(oben, oben + 0.1, y) + smoothstep(unten, unten + 0.1, y);   // oben Titel, unten Knöpfe auf Schwarz, dazwischen die Welt
	COLOR = vec4(0.0, 0.0, 0.0, clamp(a, 0.0, 0.93));
}
"""
func in_bornim() -> void:
	var spiel = (load("res://spiel.tscn") as PackedScene).instantiate()
	root.add_child(spiel)
	for i in 20: await process_frame
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	spiel.zustand.minuten = 23 * 60
	spiel.betrete("forest", Vector2i(11, 11), "UP")   # Garricks Feuer (forest-info.json „feuer“ 13,34/11,02 m: Kachel 11/9)
	if spiel.herde: spiel.herde.aus = true
	for i in 30: await process_frame
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	spiel.licht.ziel = 1.0
	spiel.licht.stelle(1.0); spiel._nacht(1.0)
	spiel.ui.visible = false
	var feuer_w := Vector3(13.34, 0, 11.02)
	# der Held des Spiels als Wachsoldatin weg; die vier des Menüs ums Feuer
	spiel.held.visible = false
	if spiel.leute: spiel.leute.visible = false   # Garrick und die Seinen aus dem Bild: nur die vier
	# Bogen hinter dem Feuer, in Richtung der Spielkamera gemessen (die Sicht ist diagonal)
	var cam: Camera3D = spiel.get_viewport().get_camera_3d()
	var re := cam.global_basis.x; re.y = 0; re = re.normalized()
	var zu_k := cam.global_basis.z; zu_k.y = 0; zu_k = zu_k.normalized()
	var lagen := []
	for p in [[-1.2, 0.15], [-0.45, -0.75], [0.45, -0.75], [1.2, 0.15]]:
		lagen.append(re * p[0] + zu_k * p[1])
	for i in HauptmenueHelden.HELDEN.size():
		var hd: Dictionary = HauptmenueHelden.HELDEN[i]
		var w := HauptmenueHelden.wahl(hd)
		var mats := []
		var m: Node3D = HeldFigur.baue(w, mats)
		if m == null: continue
		var trg := Node3D.new()
		spiel.gebiet.add_child(trg)
		trg.global_position = feuer_w + lagen[i]
		var zu: Vector3 = feuer_w - trg.global_position
		var zum_feuer := atan2(zu.x, zu.z)
		trg.rotation.y = lerp_angle(zum_feuer, atan2(zu_k.x, zu_k.z), 0.5)   # halb zum Feuer, halb zum Spieler
		trg.add_child(m)
		var anim := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
		var hl := HauptmenueHelden.haltung(m, w, String(hd["haltung"]), float(hd.get("arm", 0.0))) if anim else ""
		if anim and hl == "":
			Gebiet.bewegungen(anim, ["Stehen"])
			hl = "Stehen" if anim.has_animation("Stehen") else ""
		if hl != "":
			anim.play(hl)
			anim.seek(anim.get_animation(hl).length * (0.15 + 0.2 * i), true)
	var warm := OmniLight3D.new()   # Entwurf: das Feuer als warme Insel in der kalten Nacht (heute nachts fast weiß)
	warm.light_color = Color(1.0, 0.55, 0.25); warm.light_energy = 1.8; warm.omni_range = 3.6; warm.omni_attenuation = 1.0
	spiel.gebiet.add_child(warm)
	warm.global_position = feuer_w + Vector3(0, 0.5, 0)
	_flackern(warm, 1.8)
	var k: Kamera = spiel.kamera
	spiel.held.global_position = feuer_w + zu_k * (1.3 if test else (0.8 if stand else 0.0))   # die Kamera folgt ihm: das Feuer ins Fenster zwischen Titel und Knöpfen
	k.nah = true
	k.zoom = lerpf(Kamera.NAH, k.fern, 0.2)
	k.springe()
	for i in 10: await process_frame
	Hauptmenue.vorspann_gezeigt = true
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	for i in 3: await process_frame
	var bg := hm.get_child(0) as ColorRect   # Schwarz des Menüs: nur oben und unten, dazwischen die Welt
	var sh := Shader.new(); sh.code = OBEN_UNTEN
	var sm := ShaderMaterial.new(); sm.shader = sh
	bg.material = sm
	if stand: sm.set_shader_parameter("oben", 0.15 if test else 0.18); sm.set_shader_parameter("unten", 0.52 if test else 0.58)
	for hh in hm.find_children("*", "HauptmenueHelden", true, false):
		var leer := Control.new()
		leer.custom_minimum_size = (hh as Control).custom_minimum_size * Vector2(1.0, 1.25 if test else (1.55 if stand else 2.0))
		hh.add_sibling(leer)
		hh.queue_free()
	for i in 25: await process_frame
	await _bilder_machen()
