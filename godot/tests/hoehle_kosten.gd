# Siegmund 14.12. (Chef 19:46, A56 Build 326, Halle gegen Krogg: ohne Bäume und Boden Grafik 27 → 10 ms): was am Netz der Höhle
# kostet. Werkzeug am Rechner, nicht in den Läufen. Lavapipe ist kein Handy: Zeiten nur als Verhältnis; Überzeichnung und Bilder gelten.
# Run: ORT=hoehle PLATZ=halle godot --path godot --rendering-driver vulkan --rendering-method mobile --resolution 1080x2340 -s res://tests/hoehle_kosten.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const RUHE := 10
const MESS := 20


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
	var netze: Array = kf.forest.find_children("*", "MeshInstance3D", true, false).filter(func(m): return not (m as MeshInstance3D).mesh is PlaneMesh)
	var lampen: Array = kf.forest.find_children("*", "OmniLight3D", true, false)
	for m in netze:
		var mi := m as MeshInstance3D
		print("Netz %s: %d Flächen, AABB %s, Lampen am Netz (Reichweite trifft AABB) %d" % [mi.name, mi.mesh.get_surface_count(), mi.get_aabb().size,
			lampen.filter(func(l): return (mi.global_transform * mi.get_aabb()).grow((l as OmniLight3D).omni_range).has_point((l as OmniLight3D).global_position)).size()])
	for m in netze:
		var mi := m as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var sm := mi.get_surface_override_material(i) as ShaderMaterial
			var tx = sm.get_shader_parameter("tex") if sm else null
			var im: Image = (tx as Texture2D).get_image() if tx is Texture2D else null
			print("Fläche %d %s: Bild %s, Größe %s, Mipmaps %s, Format %s, Shader %s" % [i, mi.mesh.surface_get_material(i).resource_name if mi.mesh.surface_get_material(i) else "?", tx, im.get_size() if im else "-", im.has_mipmaps() if im else "-", im.get_format() if im else "-", sm.shader.resource_path if sm else "-"])
	print("Lampen: %d, Grafikstufe-Auflösung %.2f" % [lampen.size(), root.scaling_3d_scale])
	if OS.get_environment("NUR_INFO") != "":
		quit(0)
		return
	var bild := func(name: String) -> void:
		var d := OS.get_environment("BILDER")
		if d != "": root.get_texture().get_image().save_png(d + "/" + name + ".png")
	var mess := func(name: String) -> void:
		for i in RUHE: await process_frame
		var g := 0.0
		for i in MESS:
			await process_frame
			g += RenderingServer.viewport_get_measured_render_time_gpu(rid)
		print("%-28s Grafik %.1f ms" % [name, g / MESS])
	await mess.call("alles an")
	bild.call("an")
	for e in kf.mip_tausch: (e[0] as ShaderMaterial).set_shader_parameter("tex", e[1])
	await mess.call("Bilder ohne Mipmaps")
	bild.call("ohne_mip")
	for e in kf.mip_tausch: (e[0] as ShaderMaterial).set_shader_parameter("tex", e[2])
	print("Mipmaps getauscht: %d Flächen" % kf.mip_tausch.size())
	for n in netze: n.visible = false
	await mess.call("ohne Höhlennetz")
	for n in netze: n.visible = true
	for l in lampen: l.visible = false
	await mess.call("ohne Lampen")
	for l in lampen: l.visible = true
	root.debug_draw = Viewport.DEBUG_DRAW_OVERDRAW
	for i in RUHE: await process_frame
	var img := root.get_texture().get_image()
	bild.call("ueberzeichnung")
	root.debug_draw = Viewport.DEBUG_DRAW_DISABLED
	var s := 0.0
	var n := 0
	for y in range(0, img.get_height(), 8):
		for x in range(0, img.get_width(), 8):
			var c := img.get_pixel(x, y)
			s += c.r + c.g + c.b
			n += 1
	print("Überzeichnung: Mittel der Farbe %.3f (je Lage additiv)" % (s / n))
	quit(0)
