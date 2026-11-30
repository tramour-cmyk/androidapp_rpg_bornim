extends SceneTree
# 2034 Teil 0, Messlauf (Auftrag 26.11., 09:09, Umsetzen (1)): weisse Kugel (Bild weiss, Toon wie abzug_2034.gd: fill 0,42, metall 0)
# unter der Kampfort-Sonne (Sig.sonne_wie_kampf), je Fall die Pixelwerte der drei Lichtstufen, nur Zahlen, kein Bild gespeichert.
#   A  Buehne Probe 3 (d0ed0dc33): Umgebung UMGEBUNG x 0,5, Tonwerte Godot-Vorgabe (linear)
#   B  Buehne Probe 4 (1806d5665): A + Sig.einrichten (Filmic, Saettigung 0,8, Kontrast 1,06)
#   K  Licht wie im Kampfort (kampfort.gd Z. 300-311: Umgebung 0,62/0,66/0,75 x 0,75, Filmic, 0,8, 1,06; ohne Gluehen und Nebel)
#   A0, B0 wie A, B ohne Umgebung (nur Sonne): trennt Sonne von Umgebung
# Stufe je Pixel aus n.l (Kugel analytisch, Kamera orthogonal): hell l > 0,55 (b = 1), Stufe 2 0,16 < l < 0,34 (b = 0,55),
# Schatten l < 0 (b = fill 0,42); toon.gdshader light(): DIFFUSE += b * LIGHT_COLOR / PI, LIGHT_COLOR = Farbe x Energie x PI.
# Soll je Stufe linear = b x 1,3 x (1, 0,94, 0,82) + Umgebung x Energie (Farben sRGB -> linear), dann Tonemap (linear: abschneiden; Filmic weiss 1 wie
# Godot tonemap.glsl), sRGB, Kontrast und Saettigung (Godot apply_bcs). Rot: Schatten ueber Soll und weniger als 3 Stufen.
# Aufruf: godot --path godot --rendering-method mobile -s res://tests/mess_2034.gd (Renderer steht in der Ausgabe)
const Sig := preload("res://kampf/signatur.gd")
const N := 512
const KAM := 2.4
const GRUND := Color(0.035, 0.045, 0.075)    # abzug_2034.gd
const UMGEBUNG := Color(0.32, 0.36, 0.48)
const FILL := 0.42

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	print("MESS2034 Renderer methode=%s treiber=%s karte=%s api=%s" % [RenderingServer.get_current_rendering_method(), RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version()])
	var faelle := [
		["A", UMGEBUNG, 0.5, false, false],
		["B", UMGEBUNG, 0.5, true, true],
		["K", Color(0.62, 0.66, 0.75), 0.75, true, false],
		["A0", UMGEBUNG, 0.0, false, false],
		["B0", UMGEBUNG, 0.0, true, true],
	]
	for f in faelle: await _fall(f[0], f[1], f[2], f[3], f[4])
	print("MESS2034 fertig")
	quit(0)

func _fall(name: String, umg: Color, umg_e: float, filmic: bool, ueber_sig: bool) -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(N, N)
	sv.own_world_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = GRUND
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = umg
	env.ambient_light_energy = umg_e
	if filmic and not ueber_sig:     # K: wie kampfort.gd Z. 308-311
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.adjustment_enabled = true
		env.adjustment_saturation = 0.8
		env.adjustment_contrast = 1.06
	var welt := WorldEnvironment.new()
	welt.environment = env
	sv.add_child(welt)
	var sonne := DirectionalLight3D.new()
	Sig.sonne_wie_kampf(sonne, true)
	sv.add_child(sonne)
	var kam := Camera3D.new()
	kam.projection = Camera3D.PROJECTION_ORTHOGONAL
	kam.keep_aspect = Camera3D.KEEP_HEIGHT
	kam.size = KAM
	kam.position = Vector3(0, 0, 4)
	kam.near = 0.05
	kam.far = 10.0
	sv.add_child(kam)
	sonne.directional_shadow_max_distance = kam.far
	if ueber_sig:     # B: wie abzug_2034.gd an 1806d5665 (Sig.einrichten, Tusche weg)
		var buehne := Node3D.new()
		sv.add_child(buehne)
		Sig.einrichten(buehne, kam, Vector3.ZERO, env, sonne, true)
		sonne.directional_shadow_max_distance = kam.far
		for q in kam.get_children(): q.queue_free()
	var licht := sonne.global_transform.basis.z if sonne.is_inside_tree() else Basis.from_euler(sonne.rotation).z
	var kugel := MeshInstance3D.new()
	var sp := SphereMesh.new(); sp.radius = 1.0; sp.height = 2.0; sp.radial_segments = 128; sp.rings = 64
	kugel.mesh = sp
	var m := ShaderMaterial.new()
	m.shader = load("res://shader/toon.gdshader")
	var wi := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	wi.fill(Color(1, 1, 1, 1))
	m.set_shader_parameter("tex", ImageTexture.create_from_image(wi))
	m.set_shader_parameter("fill", FILL)
	m.set_shader_parameter("metall", 0.0)
	m.set_shader_parameter("licht_dir", licht)
	kugel.material_override = m
	sv.add_child(kugel)
	for k in 8: await process_frame
	await RenderingServer.frame_post_draw
	var im := sv.get_texture().get_image()     # nur lesen, nichts gespeichert
	var stufen := {"hell": [], "stufe2": [], "schatten": []}
	for py in N:
		for px in N:
			var x := (px + 0.5 - N / 2.0) / N * KAM
			var y := -(py + 0.5 - N / 2.0) / N * KAM
			var r2 := x * x + y * y
			if r2 > 0.94 * 0.94: continue
			var l := Vector3(x, y, sqrt(1.0 - r2)).dot(licht)
			var s := "hell" if l > 0.55 else ("stufe2" if l > 0.16 and l < 0.34 else ("schatten" if l < 0.0 else ""))
			if s != "": stufen[s].append(im.get_pixel(px, py))
	var sun_c := sonne.light_color.srgb_to_linear() * sonne.light_energy     # Godot nimmt Licht- und Umgebungsfarbe als sRGB (Messlauf 30.11.)
	var umg_l := umg.srgb_to_linear()
	var mess := {}
	var zeile := "MESS2034 %s umgebung %.2f/%.2f/%.2f x %.2f tonemap %d saett %.2f kontrast %.2f sonne %s energie %.2f" % [name, umg.r, umg.g, umg.b, umg_e, env.tonemap_mode, env.adjustment_saturation if env.adjustment_enabled else 1.0, env.adjustment_contrast if env.adjustment_enabled else 1.0, sonne.rotation_degrees, sonne.light_energy]
	print(zeile)
	for s in ["hell", "stufe2", "schatten"]:
		var b := 1.0 if s == "hell" else (0.55 if s == "stufe2" else FILL)
		var px: Array = stufen[s]
		var med := _median(px)
		mess[s] = med
		var hdr := Color(b * sun_c.r + umg_l.r * umg_e, b * sun_c.g + umg_l.g * umg_e, b * sun_c.b + umg_l.b * umg_e)
		var soll := _soll(hdr, env)
		print("MESS2034 %s %-8s punkte %6d  ist sRGB %.3f %.3f %.3f (hell %.3f) linear %.3f %.3f %.3f  |  soll HDR linear %.3f %.3f %.3f -> sRGB %.3f %.3f %.3f (hell %.3f) linear %.3f %.3f %.3f" % [name, s, px.size(), med.r, med.g, med.b, _hl(med), med.srgb_to_linear().r, med.srgb_to_linear().g, med.srgb_to_linear().b, hdr.r, hdr.g, hdr.b, soll.r, soll.g, soll.b, _hl(soll), soll.srgb_to_linear().r, soll.srgb_to_linear().g, soll.srgb_to_linear().b])
		mess[s + "_soll"] = soll
	var h: Array[float] = [_hl(mess["hell"]), _hl(mess["stufe2"]), _hl(mess["schatten"])]
	var n_st := 1 + (1 if absf(h[0] - h[1]) >= 0.02 else 0) + (1 if absf(h[1] - h[2]) >= 0.02 else 0)
	var hs: Array[float] = [_hl(mess["hell_soll"]), _hl(mess["stufe2_soll"]), _hl(mess["schatten_soll"])]
	var n_soll := 1 + (1 if absf(hs[0] - hs[1]) >= 0.02 else 0) + (1 if absf(hs[1] - hs[2]) >= 0.02 else 0)
	var rot: bool = h[2] > hs[2] + 0.02 and n_st < 3
	print("MESS2034 %s ergebnis stufen %d (soll %d), abstand hell-stufe2 %.3f stufe2-schatten %.3f (soll %.3f %.3f), schatten ist %.3f soll %.3f -> %s" % [name, n_st, n_soll, h[0] - h[1], h[1] - h[2], hs[0] - hs[1], hs[1] - hs[2], h[2], hs[2], "ROT" if rot else ("gruen" if n_st >= 3 else "unter 3 Stufen")])
	sv.queue_free()
	await process_frame

func _hl(c: Color) -> float: return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b   # Helligkeit (Bildwerte sRGB)

func _median(a: Array) -> Color:
	if a.is_empty(): return Color(-1, -1, -1)
	var r := []; var g := []; var b := []
	for c in a: r.append(c.r); g.append(c.g); b.append(c.b)
	r.sort(); g.sort(); b.sort()
	return Color(r[r.size() / 2], g[g.size() / 2], b[b.size() / 2])

# Godot tonemap.glsl (4.x, aus dem Gedaechtnis, nicht am Quelltext belegt): Filmic mit exposure_bias 2 und white; danach linear -> sRGB,
# dann apply_bcs (Kontrast um 0,5, Saettigung zum Mittel). Gilt nur fuer B, B0, K; A und A0 haben nur Abschneiden und sRGB
func _filmic1(x: float, white: float) -> float:
	var A := 0.22; var B := 0.30; var C := 0.10; var D := 0.20; var E := 0.01; var F := 0.30
	var f := func(v: float) -> float: return ((v * (A * v + C * B) + D * E) / (v * (A * v + B) + D * F)) - E / F
	return f.call(maxf(x, 0.0) * 2.0) / f.call(white * 2.0)

func _soll(hdr: Color, env: Environment) -> Color:
	var c := hdr
	if env.tonemap_mode == Environment.TONE_MAPPER_FILMIC:
		c = Color(_filmic1(c.r, env.tonemap_white), _filmic1(c.g, env.tonemap_white), _filmic1(c.b, env.tonemap_white))
	c = Color(clampf(c.r, 0, 1), clampf(c.g, 0, 1), clampf(c.b, 0, 1)).linear_to_srgb()
	if env.adjustment_enabled:
		var k := env.adjustment_contrast
		c = Color(0.5 + (c.r - 0.5) * k, 0.5 + (c.g - 0.5) * k, 0.5 + (c.b - 0.5) * k)
		var lum := (c.r + c.g + c.b) / 3.0     # apply_bcs: Mittel der Kanaele
		var s := env.adjustment_saturation
		c = Color(lum + (c.r - lum) * s, lum + (c.g - lum) * s, lum + (c.b - lum) * s)
	return Color(clampf(c.r, 0, 1), clampf(c.g, 0, 1), clampf(c.b, 0, 1))
