extends SceneTree
## Prueft, dass der Kartenrand-Fade (rand_licht + rand_boden) in res://shader/toon.gdshader
## NUR bei perspektivischer Kamera (PROJECTION_MATRIX[3][3] < 0.5, z. B. Ladebilder) abgeschaltet ist,
## waehrend die orthogonale Spielkamera zu 100 % unveraendert bleibt.
## Unter GPU/Vulkan wird zusaetzlich per SubViewport (perspektivisch vs. orthogonal) ein Pixelbeleg gefahren.

const SHADER_PFAD := "res://shader/toon.gdshader"

var _fehler := 0

func _pruefe(ok: bool, text: String) -> void:
	if not ok:
		_fehler += 1
		print("FEHLER LADEBILDRAND ", text)

func _ohne_kommentare(src: String) -> String:
	var zeilen := PackedStringArray()
	for z: String in src.split("\n"):
		var pos := z.find("//")
		if pos >= 0:
			zeilen.append(z.substr(0, pos))
		else:
			zeilen.append(z)
	return "\n".join(zeilen)

func _norm_ws(s: String) -> String:
	var rx := RegEx.new()
	rx.compile("\\s+")
	return rx.sub(s, " ", true).strip_edges()

func _initialize() -> void:
	_run.call_deferred()

func _render_wand_lum(perspektivisch: bool) -> float:
	var vp := SubViewport.new()
	vp.size = Vector2i(64, 64)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.0, 0.0, 0.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 1.0, 1.0)
	env.ambient_light_energy = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45.0, 20.0, 0.0)
	sun.light_energy = 1.0
	vp.add_child(sun)

	var sh := load(SHADER_PFAD) as Shader
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var img_w := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img_w.fill(Color(0.8, 0.8, 0.8, 1.0))
	mat.set_shader_parameter("tex", ImageTexture.create_from_image(img_w))
	mat.set_shader_parameter("rand_karte", Vector3(10.0, 10.0, 1.0))

	# Wand hinter dem Kartenrand (x=18 > 10, y=5):
	# Bei leicht geneigter Kamera (blick.y < -0.05) projiziert rand_boden noch weiter nach aussen -> orthogonal rl = 0.0!
	var box := BoxMesh.new()
	box.size = Vector3(8.0, 12.0, 1.0)
	var mi := MeshInstance3D.new()
	mi.mesh = box
	mi.material_override = mat
	mi.position = Vector3(18.0, 5.0, 0.0)
	vp.add_child(mi)

	var cam := Camera3D.new()
	if perspektivisch:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = 50.0
	else:
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 6.0
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(18.0, 6.2, 10.0), Vector3(18.0, 5.0, 0.0), Vector3.UP)
	cam.make_current()

	for _i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	var c := img.get_pixel(32, 32)
	var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
	vp.queue_free()
	await process_frame
	return lum

func _run() -> void:
	var sh := load(SHADER_PFAD) as Shader
	_pruefe(sh != null, "toon.gdshader nicht ladbar")
	if sh == null:
		print("LADEBILDRAND %d Fehler" % _fehler)
		quit(1)
		return

	var code := _norm_ws(_ohne_kommentare(sh.code))
	# 1) Orthogonale Kernfunktionen unveraendert erhalten
	_pruefe(code.contains("float rand_licht(vec3 w, mat4 iv)"), "rand_licht Signatur fehlt")
	_pruefe(code.contains("if (rand_karte.z < 0.5) return 1.0;"), "rand_karte.z < 0.5 Guard fehlt")
	_pruefe(code.contains("vec3 rand_boden(vec3 w, vec3 blick)"), "rand_boden Signatur fehlt")
	_pruefe(code.contains("if (w.y <= 0.0 || blick.y > -0.05) return w;"), "rand_boden Schwellwert geaendert")
	_pruefe(code.contains("return w + blick * (w.y / -blick.y);"), "rand_boden Projektion geaendert")

	# 2) Aufrufstelle in fragment(): bei perspektivischer Kamera (PROJECTION_MATRIX[3][3] < 0.5) rl = 1.0,
	#    bei orthogonaler Kamera exakt rand_licht(rand_boden(wpos, -INV_VIEW_MATRIX[2].xyz), INV_VIEW_MATRIX)
	var rx_guard := RegEx.new()
	rx_guard.compile("float\\s+rl\\s*=\\s*PROJECTION_MATRIX\\[3\\]\\[3\\]\\s*<\\s*0\\.5\\s*\\?\\s*1\\.0\\s*:\\s*rand_licht\\(\\s*rand_boden\\(\\s*wpos\\s*,\\s*-INV_VIEW_MATRIX\\[2\\]\\.xyz\\s*\\)\\s*,\\s*INV_VIEW_MATRIX\\s*\\)\\s*;")
	_pruefe(rx_guard.search(code) != null, "rand_licht/rand_boden wird bei perspektivischer Kamera (PROJECTION_MATRIX[3][3] < 0.5) nicht abgeschaltet")

	# 3) Echter GPU-Pixelbeleg (nur wenn nicht headless)
	if DisplayServer.get_name() == "headless":
		print("LADEBILDRAND Hinweis: headless ohne GPU — Pixelprobe (perspektivisch vs. orthogonal) laeuft nur unter Vulkan/GPU")
	else:
		var lum_persp := await _render_wand_lum(true)
		var lum_ortho := await _render_wand_lum(false)
		print("LADEBILDRAND GPU lum_persp=%.3f lum_ortho=%.3f" % [lum_persp, lum_ortho])
		_pruefe(lum_persp > 0.15, "Perspektivische Kamera hat Wand hinter Kartenrand abgedunkelt (lum=%.3f)" % lum_persp)
		_pruefe(lum_ortho < 0.05, "Orthogonale Kamera hat Rand-Fade verloren (lum=%.3f)" % lum_ortho)

	print("LADEBILDRAND %d Fehler" % _fehler)
	quit(0 if _fehler == 0 else 1)
