# Richard (Kampfort düster und flüssig, Chef 10.12., 19:51; Messung des Chefs am A56 19:59: „ohne Bäume“ Grafikzeit 45 → 19 ms):
# misst am Rechner im Probekampf, was die Kulisse des Walds kostet und was ein Shader ohne Ausschneiden und ohne Rückseiten spart.
# Lavapipe ist kein Handy: nur das Verhältnis der Zeilen zählt.
# Run: PLATZ=teich godot --path godot --rendering-driver vulkan --rendering-method mobile --resolution 1080x2340 -s res://tests/baeume_kosten.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const RUHE := 20
const MESS := 40


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1080, 2340)
	await process_frame
	seed(7)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = OS.get_environment("GEGNER") if OS.has_environment("GEGNER") else "KROGG"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	kf.messpause = true
	while kf.verhuellt or kf.playing:
		await process_frame
	var rid := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	var wald: Array = kf.forest.get_children().filter(func(c): return not (c is MultiMeshInstance3D) and not (c is MeshInstance3D and (c as MeshInstance3D).mesh is PlaneMesh) and not String(c.name).contains("Lichtschacht"))
	var netze: Array = []
	for w in wald:
		netze.append_array((w as Node).find_children("*", "MeshInstance3D", true, false))
		if w is MeshInstance3D: netze.append(w)
	var stoffe: Array = []
	var tri := 0
	for m in netze:
		var mi := m as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var sm = mi.get_surface_override_material(i)
			if sm is ShaderMaterial: stoffe.append(sm)
			var a: Array = mi.mesh.surface_get_arrays(i)
			tri += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] != null else a[Mesh.ARRAY_VERTEX].size()) / 3
	print("Kulisse: %d Netze, %d Stoffe, %d Dreiecke" % [netze.size(), stoffe.size(), tri])
	var alt := {}
	for s in stoffe: alt[s] = (s as ShaderMaterial).shader
	var umbau := func(ohne_aus: bool, ohne_rueck: bool, ohne_schablone := false) -> void:
		for s in stoffe:
			var code: String = (alt[s] as Shader).code
			if ohne_aus: code = code.replace("discard;", "{}")
			if ohne_rueck: code = code.replace("cull_disabled", "cull_back")
			if ohne_schablone: code = code.replace("\nstencil_mode write, compare_always, 1;", "")
			var sh := Shader.new()
			sh.code = code
			(s as ShaderMaterial).shader = sh
	var zurueck := func() -> void:
		for s in stoffe: (s as ShaderMaterial).shader = alt[s]
	var sicht := func(v: bool) -> void:
		for w in wald: w.visible = v
	var stufen := [
		["alles an", func(): pass],
		["ohne Kegellicht", func(): for l in kf.find_children("Schachtlicht", "SpotLight3D", true, false): l.visible = false],
		["Kegellicht wieder an", func(): for l in kf.find_children("Schachtlicht", "SpotLight3D", true, false): l.visible = true],
		["ohne Bäume", func(): sicht.call(false)],
		["Bäume ohne Ausschneiden", func(): sicht.call(true); umbau.call(true, false)],
		["Bäume ohne Rückseiten", func(): zurueck.call(); umbau.call(false, true)],
		["Bäume ohne beides", func(): zurueck.call(); umbau.call(true, true)],
		["Bäume ohne Schablone", func(): zurueck.call(); umbau.call(false, false, true)],
		["Bäume ohne alle drei", func(): zurueck.call(); umbau.call(true, true, true)],
		["alles an (nochmal)", func(): zurueck.call()],
	]
	for m in netze:
		var mi := m as MeshInstance3D
		var namen := []
		for i in mi.mesh.get_surface_count():
			var sm = mi.get_surface_override_material(i)
			namen.append("%s:%d" % [mi.mesh.surface_get_material(i).resource_name if mi.mesh.surface_get_material(i) else "?", (mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()])
		print("Netz %s (%s, %s): %s" % [mi.name, mi.mesh.get_class(), mi.get_parent().name, ", ".join(PackedStringArray(namen))])
		stufen.append(["ohne Netz " + String(mi.name), func(): for n in netze: n.visible = n != mi])
	stufen.append(["alles an (zuletzt)", func(): for n in netze: n.visible = true])
	for st in stufen:
		st[1].call()
		for i in RUHE: await process_frame
		var g := 0.0
		var t0 := Time.get_ticks_usec()
		for i in MESS:
			await process_frame
			g += RenderingServer.viewport_get_measured_render_time_gpu(rid)
		print("%-26s Grafik %.1f ms, Bild %.1f ms" % [st[0], g / MESS, (Time.get_ticks_usec() - t0) / 1000.0 / MESS])
	if OS.get_environment("BILD") != "":
		await process_frame
		root.get_texture().get_image().save_png(OS.get_environment("BILD"))
	quit(0)
