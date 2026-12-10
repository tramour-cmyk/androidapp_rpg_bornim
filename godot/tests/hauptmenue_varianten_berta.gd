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

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--v="): v = a.substr(4)
		if a.begins_with("--bilder="): bilder = int(a.substr(9))
	_lauf.call_deferred()

func knips(n: String) -> void:
	await RenderingServer.frame_post_draw
	var p := "%s/%s.png" % [aus, n]
	root.get_texture().get_image().save_png(p)
	print("BERTABILD ", p)

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("BERTABILD ohne Kaufmodelle"); quit(0); return
	DirAccess.make_dir_recursive_absolute(aus)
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
			"a": am_feuer(h)
			"b": fackeln(hm, h)
	for i in 25: await process_frame
	for n in bilder:
		await knips("menue_%s%s" % [v, "" if bilder == 1 else "_%03d" % n])
		if bilder > 1:
			for i in 2: await process_frame   # 30 Bilder je s bei --fixed-fps 60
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
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pm.vertex_color_use_as_albedo = true
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.material = pm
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

func boden(vp: Node, groesse: float) -> void:
	var b := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(groesse, groesse)
	b.mesh = pm
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.13, 0.11, 0.09); m.roughness = 1.0
	b.material_override = m
	vp.add_child(b)

func fackel(vp: Node, at: Vector3) -> OmniLight3D:
	var pfahl := MeshInstance3D.new()
	var cy := CylinderMesh.new(); cy.top_radius = 0.035; cy.bottom_radius = 0.045; cy.height = at.y
	pfahl.mesh = cy
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.14, 0.09, 0.05)
	pfahl.material_override = m
	pfahl.position = Vector3(at.x, at.y / 2.0, at.z)
	vp.add_child(pfahl)
	return feuer(vp, at, 0.55, 1.6)

# ---------------------------------------------------------------- A Am Feuer
func am_feuer(h: HauptmenueHelden) -> void:
	var vp := h._v
	licht_weg(vp)
	mond(vp, 0.35)
	boden(vp, 8.0)
	var mitte := Vector3(0, 0, 0.55)
	scheiter(vp, mitte)
	var fo := feuer(vp, mitte, 1.0, 2.4)
	_flackern(fo, 2.4)
	# Halbkreis um das Feuer, jeder zum Feuer gewandt, der Kopf leicht zum Spieler
	var lagen := [Vector3(-1.25, 0, 0.75), Vector3(-0.45, 0, -0.15), Vector3(0.45, 0, -0.15), Vector3(1.25, 0, 0.75)]
	for i in h.figuren.size():
		var f: Node3D = h.figuren[i]
		f.position = lagen[i]
		var zu := mitte - f.position
		f.rotation.y = atan2(zu.x, zu.z) * 0.75
	for c in vp.get_children():
		if c is Camera3D:
			c.position += Vector3(0, 0.25, 0.4)
			c.rotation_degrees.x = -7.0
	h.get_child(0).material.set_shader_parameter("farbe", Vector3(0.10, 0.05, 0.02))   # Schein hinter dem Bild fast aus

func _flackern(o: OmniLight3D, basis: float) -> void:
	var tw := o.create_tween().set_loops()
	for k in 12:
		tw.tween_property(o, "light_energy", basis * randf_range(0.8, 1.15), randf_range(0.06, 0.16))

# ---------------------------------------------------------------- B Fackeln am Tor
func fackeln(hm: Hauptmenue, h: HauptmenueHelden) -> void:
	var vp := h._v
	licht_weg(vp)
	mond(vp, 0.45)
	boden(vp, 10.0)
	for x in [-1.75, 1.75]:
		_flackern(fackel(vp, Vector3(x, 1.75, 0.2)), 1.6)
	var lagen := [Vector3(-1.0, 0, 0.3), Vector3(-0.35, 0, -0.55), Vector3(0.35, 0, -0.55), Vector3(1.0, 0, 0.3)]
	for i in h.figuren.size():
		h.figuren[i].position = lagen[i]
		h.figuren[i].rotation.y = deg_to_rad([20.0, 10.0, -10.0, -20.0][i])
	h.get_child(0).material.set_shader_parameter("farbe", Vector3(0.05, 0.035, 0.02))
	# größer: über die volle Breite, höher
	h.custom_minimum_size = Vector2(hm.box.custom_minimum_size.x + 48 * AktionsKnopf.DP, h.custom_minimum_size.y * 1.6)
	for c in vp.get_children():
		if c is Camera3D:
			c.fov = 30.0
			c.position = Vector3(0, 1.25, 5.2)
			c.rotation_degrees.x = -4.0
