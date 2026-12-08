extends SceneTree
# 4.1/4.5 Ladebild je Ort, Entwürfe der Gestaltung (Chef 07.12., 20:43–20:44: zwei bis drei Entwürfe im Hochformat, Bild nicht
# zwingend formatfüllend): die Ladeblende nach „Weiter“ (Schwarz, Name, Zierleiste, Glut wie hauptmenue.gd) mit einem Bild des Orts,
# je Entwurf ein Bild. Nur Probe, nicht im Spiel.
#   voll      Bild über den ganzen Schirm, zur Mitte hin dunkel, Name und Glut darüber
#   gerahmt   Name und Glut im oberen Drittel, darunter das Bild in schmalem Goldrahmen
#   streifen  Bild als Band quer über die Mitte, weich ins Schwarz, Name darüber, Glut darunter
# Im Ordner godot: xvfb-run -a godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#   -s res://tests/ladebild_entwurf.gd -- --bild=<png> --name=<Ortsname> --aus=<ordner>

var aus := ""
var bild := ""
var ort := "Bornim"
var satz := ""   # Satz der Ortsblende (aus intro.json blende.orte), für die Fassungen satz_oben, satz_unten

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--bild="): bild = a.substr(7)
		if a.begins_with("--name="): ort = a.substr(7)
		if a.begins_with("--satz="): satz = a.substr(7)
	_lauf.call_deferred()

func knips(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(aus + "/" + n + ".png")
	print("BILD ", aus + "/" + n + ".png")

func textur() -> Texture2D:
	return ImageTexture.create_from_image(Image.load_from_file(bild))

## weicher Übergang ins Schwarz: senkrechter Verlauf (oben, unten Anteil der Höhe)
func verlauf(oben: float, unten: float, mitte_a := 0.0) -> TextureRect:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, oben, 1.0 - unten, 1.0])
	g.colors = PackedColorArray([Color.BLACK, Color(0, 0, 0, mitte_a), Color(0, 0, 0, mitte_a), Color.BLACK])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	var r := TextureRect.new()
	r.texture = t
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return r

func entwurf(art: String) -> Control:
	var e := Control.new()
	e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	e.add_child(Ortsblende.schwarz())
	var b := TextureRect.new()
	b.texture = textur()
	b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var kopf := Control.new()
	var dp := AktionsKnopf.DP
	var h := root.get_visible_rect().size.y
	var w := root.get_visible_rect().size.x
	match art:
		"voll":
			b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			e.add_child(b)
			var v := verlauf(0.1, 0.1, 0.1)
			e.add_child(v)
			var mitte := verlauf(0.0, 0.0, 0.0)   # Mitte dunkler, damit der Name liest
			var g := Gradient.new()
			g.offsets = PackedFloat32Array([0.0, 0.38, 0.5, 0.62, 1.0])
			g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.4), Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.4), Color(0, 0, 0, 0)])
			(mitte.texture as GradientTexture2D).gradient = g
			e.add_child(mitte)
			kopf.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		"gerahmt":
			kopf.position = Vector2(0, 0)
			kopf.size = Vector2(w, h * 0.42)
			var rand := 36.0 * dp
			var bw := w - 2 * rand
			var bh := bw * 1200.0 / 1080.0
			var rahmen := Panel.new()
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color.BLACK
			sb.border_color = Stil.GOLD
			sb.set_border_width_all(int(maxf(1.0, 1.0 * dp)))
			rahmen.add_theme_stylebox_override("panel", sb)
			rahmen.position = Vector2(rand - 3 * dp, h * 0.40 - 3 * dp)
			rahmen.size = Vector2(bw + 6 * dp, bh + 6 * dp)
			e.add_child(rahmen)
			b.position = Vector2(rand, h * 0.40)
			b.size = Vector2(bw, bh)
			e.add_child(b)
		"weich":   # Chef 08.12.: B ohne Rahmen, ringsum weich ins Schwarz wie C
			kopf.position = Vector2(0, 0)
			kopf.size = Vector2(w, h * 0.42)
			var bh := w * 1200.0 / 1080.0
			b.position = Vector2(0, h * 0.36)
			b.size = Vector2(w, bh)
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			m.shader.code = WEICH
			b.material = m
			e.add_child(b)
		"satz_oben", "satz_unten":   # D in der Ortsblende danach: Glut erloschen, Satz unter der Zierleiste oder unter dem Bild
			kopf.position = Vector2(0, 0)
			kopf.size = Vector2(w, h * (0.36 if art == "satz_oben" else 0.42))
			var bh := w * 1200.0 / 1080.0
			b.position = Vector2(0, h * (0.36 if art == "satz_oben" else 0.30))
			b.size = Vector2(w, bh)
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			m.shader.code = WEICH
			b.material = m
			e.add_child(b)
			if art == "satz_unten":
				var l := Ortsblende._zeile(satz, Ortsblende.SATZ_SP, Ortsblende.TEXT, 0.6, Ortsblende.SATZ_ZEILE)
				l.position = Vector2(36 * dp, h * 0.30 + bh * 0.9)
				l.size = Vector2(w - 72 * dp, 0)
				e.add_child(l)
		"streifen":
			var sh := h * 0.36
			var halter := Control.new()
			halter.position = Vector2(0, h * 0.5 - sh * 0.5)
			halter.size = Vector2(w, sh)
			b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			halter.add_child(b)
			halter.add_child(verlauf(0.22, 0.22, 0.0))
			e.add_child(halter)
			kopf.position = Vector2(0, 0)
			kopf.size = Vector2(w, h * 0.5 - sh * 0.5 + 40 * dp)
	var glut := Ladeglut.new()
	if art.begins_with("satz"): glut.modulate.a = 0.0   # erloschen
	kopf.add_child(Ortsblende.kopf_mittig(Ortsblende.worte_spalte(ort, satz if art == "satz_oben" else ""), glut))
	if art == "streifen":   # Glut unter dem Band: Kopf oben, Glut eigens
		pass
	e.add_child(kopf)
	return e

func _lauf() -> void:
	DirAccess.make_dir_recursive_absolute(aus)
	for art in (OS.get_environment("LB_ARTEN").split(",") if OS.get_environment("LB_ARTEN") != "" else ["voll", "gerahmt", "streifen", "weich"]):
		var e := entwurf(art)
		root.add_child(e)
		for i in 30: await process_frame
		await create_timer(1.0).timeout
		await knips("entwurf_" + art)
		e.queue_free()
		await process_frame
	quit(0)

## weicher Rand ringsum: Deckkraft fällt zu allen vier Kanten hin ab (Anteil der Breite, Höhe)
const WEICH := """
shader_type canvas_item;
uniform vec2 rand = vec2(0.16, 0.2);
void fragment() {
	vec2 a = smoothstep(vec2(0.0), rand, UV) * smoothstep(vec2(0.0), rand, 1.0 - UV);
	COLOR = texture(TEXTURE, UV);
	COLOR.rgb *= a.x * a.y;
}
"""
