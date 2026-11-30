extends SceneTree
# 2127: dunkle Grundfarben (0 bis 0,15 linear) bleiben beleuchtet unterscheidbar und fallen nicht auf 0.
# Reihe flacher Flächen (nach oben, Kamera senkrecht darüber, orthogonal) je Kanal R, G, B getrennt in STUFEN, Toon-Shader (Spiel)
# und Standardmaterial, unter dem Spiellicht (Licht, Mittag) und in der Höhle (Licht.hoehle). Gemessen wird der Bildwert (sRGB 0..255)
# des Kanals in der Mitte jeder Fläche.
# Fehler: zwei verschiedene Grundfarben ergeben denselben Bildwert, oder ein Kanal über 0 ergibt 0.
# Aufruf: xvfb-run -a godot --path godot [--rendering-driver opengl3 | --rendering-driver vulkan --rendering-method mobile]
#   --resolution 540x1170 -s res://tests/dunkel_2127.gd [-- --diag]
# --diag: zusätzlich je Stufe einzeln (ohne Urteil): Debanding an, hdr_2d an, Kontrast und Sättigung neutral, Tonemapping linear,
#   Belichtung ×4 bei Licht ÷4.
# Ausgabe: DUNKEL2127 <Renderer> <Ort> <Stufe> <Material> <Kanal>: Werte …; am Ende DUNKEL2127 ERGEBNIS Faelle, Fehler

const STUFEN := [0.0, 0.01, 0.02, 0.035, 0.05, 0.07, 0.1, 0.15]
const KANAELE := ["R", "G", "B"]
const DIAG := ["debanding", "hdr2d", "neutral", "linear", "belichtung4"]
# 2127 Befund 2 (Sokrates 30.11., 15:25): Einzelschalter fürs Standardmaterial in der Sonne (--diag2, nur Tag)
const DIAG2 := ["ohne_schatten", "umgebung0", "sonne0", "lambert", "cull_aus", "ohne_schatten_umgebung0", "umgebung0_lambert_cull_aus"]
const ZELLE := 1.0
const STUFE1 := 8   # Bildwert (sRGB) der ersten Stufe des 3D-Puffers im Renderer mobile (gemessen 7, Lauf 30.11., 17:10)

var licht: Licht
var kamera: Camera3D
var flaechen := []   # [material, kanal, stufe, MeshInstance3D]
var faelle := 0
var fehler := 0
var renderer := ""

func _initialize() -> void:
	_lauf.call_deferred()

func _bilder(n: int) -> void:
	for i in n: await process_frame

func _bild() -> Image:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img.get_format() != Image.FORMAT_RGBA8 and img.get_format() != Image.FORMAT_RGB8:
		img.convert(Image.FORMAT_RGBA8)   # Messlauf 1: linear_to_srgb nimmt nur RGB8/RGBA8, darum erst wandeln, dann umrechnen
		if root.use_hdr_2d: img.linear_to_srgb()
	return img

func _lauf() -> void:
	renderer = RenderingServer.get_current_rendering_method()   # Messlauf 1: Projekteinstellung nannte unter mobile „gl_compatibility“
	print("DUNKEL2127 Renderer ", renderer, ", ", RenderingServer.get_video_adapter_name())
	licht = Licht.new()
	root.add_child(licht)
	kamera = Camera3D.new()
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH   # Messlauf 1: Höhe 12 m ließ nur 5,5 m Breite, Stufe 0 und 0,15 lagen am Bildrand
	kamera.size = 9.5
	root.add_child(kamera)
	kamera.look_at_from_position(Vector3(0, 10, 0), Vector3.ZERO, Vector3.FORWARD)
	kamera.current = true
	var toon: Shader = load("res://shader/toon.gdshader")
	var weiss := ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RGBA8, PackedByteArray([255, 255, 255, 255])))
	var ebene := PlaneMesh.new()
	ebene.size = Vector2(ZELLE * 0.9, ZELLE * 0.9)
	var mats := ["toon", "standard"]
	for mi in mats.size():
		for ki in KANAELE.size():
			for si in STUFEN.size():
				var c := Vector3.ZERO
				c[ki] = STUFEN[si]
				var m: Material
				if mats[mi] == "toon":
					var sm := ShaderMaterial.new()
					sm.shader = toon
					sm.set_shader_parameter("tex", weiss)
					sm.set_shader_parameter("toenung", c)   # linear (wie heldfigur.gd)
					m = sm
				else:
					var st := Licht.matt(StandardMaterial3D.new())   # 2127 Behebung: wie das Spiel (fackel.gd, kampf_ui.gd)
					st.albedo_color = Color(c.x, c.y, c.z).linear_to_srgb()
					st.roughness = 1.0
					st.metallic_specular = 0.0
					m = st
				var n := MeshInstance3D.new()
				n.mesh = ebene
				n.material_override = m
				n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				n.position = Vector3((si - (STUFEN.size() - 1) / 2.0) * ZELLE, 0.0, ((mi * 3 + ki) - 2.5) * ZELLE * 1.1)
				root.add_child(n)
				flaechen.append([mats[mi], ki, si, n])
	var diag := OS.get_cmdline_user_args().has("--diag")
	if OS.get_cmdline_user_args().has("--diag2"):
		for st in ["spiel"] + DIAG2:
			await _ort("tag")
			_diag2(st)
			await _miss("tag", st, false)
	for ort in ["tag", "hoehle"]:
		await _ort(ort)
		await _miss(ort, "spiel", true)
		if diag:
			for st in DIAG:
				await _ort(ort)
				_diag(st)
				await _miss(ort, st, false)
	print("DUNKEL2127 ERGEBNIS %d Faelle, %d Fehler (%s)" % [faelle, fehler, renderer])
	quit(1 if fehler > 0 or faelle == 0 else 0)

func _ort(ort: String) -> void:
	licht.sonne.shadow_enabled = true
	root.use_debanding = false
	root.use_hdr_2d = false
	Licht.setze_gluehen(licht.env)
	licht.innen = ort == "hoehle"
	licht.hoehle = ort == "hoehle"
	licht.herd = false
	licht.setze_stand(Licht.Stand.MITTAG)
	licht.stelle(0.0)
	licht.env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	licht.env.adjustment_enabled = true
	if ort == "hoehle":   # Höhle: ein Licht wie die Fackel über der Reihe (sonst nur Umgebung 0,12)
		if not licht.has_node("Fackel2127"):
			var f := OmniLight3D.new()
			f.name = "Fackel2127"
			f.omni_range = 14.0
			f.light_energy = 1.2
			f.light_color = Color(1.0, 0.75, 0.45)
			f.position = Vector3(0, 4, 0)
			licht.add_child(f)
		licht.get_node("Fackel2127").visible = true
	elif licht.has_node("Fackel2127"):
		licht.get_node("Fackel2127").visible = false

func _diag2(st: String) -> void:
	for f in flaechen:
		if f[0] != "standard": continue
		var m: StandardMaterial3D = (f[3] as MeshInstance3D).material_override
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT if st.contains("lambert") else BaseMaterial3D.DIFFUSE_BURLEY
		m.cull_mode = BaseMaterial3D.CULL_DISABLED if st.contains("cull_aus") else BaseMaterial3D.CULL_BACK
	licht.sonne.shadow_enabled = not st.contains("ohne_schatten")
	if st.contains("umgebung0"): licht.env.ambient_light_energy = 0.0
	if st == "sonne0": licht.sonne.light_energy = 0.0

func _diag(st: String) -> void:
	match st:
		"debanding": root.use_debanding = true
		"hdr2d": root.use_hdr_2d = true
		"neutral":
			licht.env.adjustment_contrast = 1.0
			licht.env.adjustment_saturation = 1.0
			licht.env.adjustment_color_correction = null
			licht.fuss_bei = -1.0
		"linear": licht.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		"belichtung4":
			var b := CameraAttributesPractical.new()
			b.exposure_multiplier = 4.0 * (licht.belichtung.exposure_multiplier if licht.hoehle else 1.0)
			licht.welt.camera_attributes = b
			licht.env.glow_enabled = false   # Messlauf 1 (mobile): ×4 hob den Hintergrund über die Glühschwelle, Schein über allem
			licht.sonne.light_energy /= 4.0
			licht.env.ambient_light_energy /= 4.0
			if licht.has_node("Fackel2127"): licht.get_node("Fackel2127").light_energy = 1.2 / 4.0

func _miss(ort: String, stufe: String, urteil: bool) -> void:
	await _bilder(12)   # Messlauf 1 (mobile): erste Höhlenmessung nach 4 Bildern noch ohne die neue Fackel
	var img := await _bild()
	var sz := img.get_size()
	var werte := {}   # "mat kanal" -> Array
	for f in flaechen:
		var p := kamera.unproject_position((f[3] as MeshInstance3D).global_position)
		var x := clampi(int(p.x * sz.x / root.get_visible_rect().size.x), 0, sz.x - 1)
		var y := clampi(int(p.y * sz.y / root.get_visible_rect().size.y), 0, sz.y - 1)
		var c := img.get_pixel(x, y)
		var k := "%s %s" % [f[0], KANAELE[f[1]]]
		if not werte.has(k): werte[k] = []
		werte[k].append(int(round(c[f[1]] * 255.0)))
	if licht.has_node("Fackel2127"): licht.get_node("Fackel2127").light_energy = 1.2
	for k in werte:
		var w: Array = werte[k]
		var schlecht := []
		for i in w.size():
			# 2127 (nein Conrad 16:56): im Renderer mobile hat der 3D-Puffer 10 Bit; gibt die doppelte Grundfarbe erst die erste Stufe
			# (Bildwert bis STUFE1), liegt die einfache unter einer halben Stufe und wird 0 gerundet: kein Fehler (Höhle Blau 0,01)
			var gerundet: bool = renderer == "mobile" and i + 1 < w.size() and absf(STUFEN[i + 1] - 2.0 * STUFEN[i]) < 0.001 \
				and w[i + 1] > 0 and w[i + 1] <= STUFE1
			if i > 0 and STUFEN[i] > 0.0 and w[i] == 0 and not gerundet: schlecht.append("%.3f→0" % STUFEN[i])
			elif i > 0 and w[i] == w[i - 1] and not gerundet: schlecht.append("%.3f=%.3f" % [STUFEN[i - 1], STUFEN[i]])
		var txt := "DUNKEL2127 %s %s %s %s: %s" % [renderer, ort, stufe, k, str(w)]
		if urteil:
			faelle += w.size() - 1
			fehler += schlecht.size()
			txt += "  %s" % ("gut" if schlecht.is_empty() else "FEHLER " + ", ".join(schlecht))
		print(txt)
