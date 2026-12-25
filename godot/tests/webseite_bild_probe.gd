extends SceneTree
# Webseite 5.1 (Release-Plan Block E): Werbebilder aus der Spielwelt für bornwire.de. Wie ladebild_probe.gd (Ansichten-Datei,
# freie Kamera, Tusche des Spiels), dazu Bildregie für das Licht nach der Signatur: wenig Grundhelle, Mond als Gegenlicht mit
# Schatten, Laternen und Fenster kräftig, Glühen an. Das Spiel bleibt unverändert; nicht im Bau.
# Zusätzliche Werte je Ansicht oder in "regie": "umgebung" (Faktor auf die Grundhelle), "mond_kraft", "mond_schatten",
# "fenster_kraft" (Faktor), "laterne_schatten", "hof" und "fenster_hof" [Größe m, Stärke], "stelle" {id: [x, z, Grad]}, "gluehen" [Schwelle, Kraft], "dunst" [Dichte, r, g, b], "held" (true: Held bleibt im Bild).
# Aufruf im Ordner godot: godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 2560x1080
#   -s res://tests/webseite_bild_probe.gd -- --ansichten=<datei.json> --aus=<ordner> [--nur=<name,…>]

var spiel


func _initialize() -> void: _lauf.call_deferred()


func _lauf() -> void:
	var datei := ""
	var aus := ""
	var nur := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ansichten="): datei = a.substr(12)
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--nur="): nur = a.substr(6).split(",")
	DirAccess.make_dir_recursive_absolute(aus)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(datei))
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	Testmodus.alles_sichtbar = true   # kein Kartennebel: das Bild zeigt den Ort, nicht was der Held gesehen hat
	# 4.5 (Chef 10.12., 18:14): eine Ansicht mit "tag": true gibt es auch bei Tag, als „<name>_tag“ zur Uhrzeit "tag_minuten"
	var alle := []
	for a0 in d["ansichten"]:
		var v0: Dictionary = (d.get("regie", {}) as Dictionary).duplicate()
		v0.merge(a0, true)
		alle.append(v0)
		if bool(v0.get("tag", false)):
			var t: Dictionary = v0.duplicate()
			t["name"] = String(v0["name"]) + "_tag"
			t["minuten"] = int(v0.get("tag_minuten", 720))
			alle.append(t)
	for v: Dictionary in alle:
		if not nur.is_empty() and not String(v["name"]) in nur: continue
		spiel.kampf_laeuft = true   # 4.5: kein Kampf mitten in der Aufnahme (Gegner neben der Kachel, Begegnung)
		spiel.zustand.minuten = int(v.get("minuten", 23 * 60))
		var k: Array = v["kachel"]
		spiel.betrete(String(v["ort"]), Vector2i(int(k[0]), int(k[1])), String(v.get("richtung", "UP")))
		await create_timer(1.5).timeout
		for c in spiel.find_children("*", "CanvasLayer", true, false): c.visible = false
		spiel.held.visible = bool(v.get("held", false))
		if not bool(v.get("tiere", true)) and spiel.herde: spiel.herde.visible = false   # Gegner und Tiere aus dem Bild
		var nacht: float = 1.0 - spiel.tageslicht(spiel.zustand.minuten)
		spiel.licht.ziel = nacht
		spiel.licht.stelle(nacht)
		spiel._nacht(nacht)   # Laternen, Fenster, Fackeln an (licht_nach_uhr schweigt bei Skriptargumenten)
		var kam: Camera3D = spiel.kamera
		kam.ziel = null
		kam.projection = Camera3D.PROJECTION_PERSPECTIVE
		kam.keep_aspect = Camera3D.KEEP_HEIGHT
		kam.fov = float(v.get("fov", 55.0))
		kam.near = 0.1
		kam.far = 200.0
		kam.size = float(v.get("breite_m", 6.0))   # Tusche: Bildbreite in Metern (zoomdick)
		var ts := Karte.TS
		var a: Array = v["auge"]
		var b: Array = v["blick"]
		var auge := Vector3(float(a[0]) * ts, float(a[1]), float(a[2]) * ts)
		var ziel := Vector3(float(b[0]) * ts, float(b[1]), float(b[2]) * ts)
		regie(v, nacht)
		await create_timer(2.5).timeout
		kam.position = auge
		kam.look_at(ziel)
		var e: Environment = spiel.licht.env
		e.tonemap_exposure = float(v.get("belichtung", 1.0))
		if not bool(v.get("nebel", true)) and spiel.nebel and spiel.nebel.flaeche: spiel.nebel.flaeche.visible = false
		# 4.5: der Nachtnebel (nachtstuecke.json, 0,9 m hoch) ist von oben ein Schleier, auf Augenhöhe eine weiße Fläche über Boden und Feuer
		if not bool(v.get("nachtnebel", true)) and DorfEffekte.jetzt and DorfEffekte.jetzt.nachtnebel: DorfEffekte.jetzt.nachtnebel.visible = false
		mehr(v, nacht)
		for i in 6: await process_frame
		print("LADEBILD ", v["name"], " grafik ", Grafik.aktiv, " kam ", kam.global_position)
		await spiel.knips("%s/%s.png" % [aus, v["name"]])
	quit(0)


func regie(v: Dictionary, nacht: float) -> void:
	var vp: Viewport = spiel.get_viewport()
	vp.positional_shadow_atlas_size = int(v.get("schattenatlas", 4096))   # Schatten der Laternen (Punktlichter)
	vp.positional_shadow_atlas_16_bits = true
	if bool(v.get("himmel", true)): himmel(spiel.licht.env, v)
	else: spiel.licht.env.background_mode = Environment.BG_COLOR   # Raum, Höhle: Schwarz wie im Spiel
	# Tusche kräftiger als im Spiel (Chef 08.12., 10:49): Faktoren auf Breite und Dicke der Linie (kamera.gd tusche_flaeche)
	for m in spiel.kamera.tusche_mats:
		if not m.has_meta("px0"):
			m.set_meta("px0", m.get_shader_parameter("px")); m.set_meta("dick0", m.get_shader_parameter("dick"))
		m.set_shader_parameter("px", float(m.get_meta("px0")) * float(v.get("tusche_breite", 1.0)))
		m.set_shader_parameter("dick", float(m.get_meta("dick0")) * float(v.get("tusche_dick", 1.0)))
	# Lichtinseln am Boden (boden.gdshader): Laternenschein auf dem Weg als Blickfang (Chef 10:49)
	var g = spiel.gebiet
	for m in [g.boden, g.halme]:
		if m: m.set_shader_parameter("insel_kraft", float(v.get("insel_kraft", 0.6)))
	# warme Kegel unter den Laternen mit Schatten (Signatur 1): seit dem Nachtlicht (15.12., daten/nachtlicht.json) hat das Spiel
	# selbst dieses Maß; die Regie stellt nur noch die Laternen des Spiels (vorher kam hier ein zweites Licht dazu)
	for o in g.lampen:
		o.set_meta("kraft_nacht", float(v.get("laterne_kraft", 3.0)))
		o.light_energy = float(v.get("laterne_kraft", 3.0)) * nacht
		o.omni_range = float(v.get("laterne_reich", 6.0))
		o.omni_attenuation = float(v.get("laterne_abfall", 1.2))
		o.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID   # Würfelschatten löschen das Licht hier ganz (Rechner, mobile)
		o.shadow_enabled = true


## Nachthimmel mit Mond und Sternen wie im Intro (Gegenlicht kalt, Signatur 2); das Spiel blickt von oben und hat keinen Himmel
const HIMMEL := """
shader_type sky;
uniform vec3 mond_dir = vec3(0.3, 0.35, -0.88);
uniform float nacht = 1.0;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float rausch(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0; float a = 0.5; for (int i = 0; i < 5; i++) { s += a * rausch(p); p *= 2.03; a *= 0.5; } return s; }
void sky() {
	vec3 d = normalize(EYEDIR);
	float hoch = clamp(d.y, 0.0, 1.0);
	vec3 tag = mix(vec3(0.36, 0.42, 0.5), vec3(0.08, 0.16, 0.34), pow(hoch, 0.7));   // linear: Horizont sRGB etwa 160/172/186, oben 80/110/158
	vec2 wp = d.xz / max(d.y + 0.08, 0.05) * 1.3;   // Wolkenebene über dem Kopf
	float wolke = smoothstep(0.5, 0.78, fbm(wp)) * smoothstep(0.0, 0.2, d.y);
	tag = mix(tag, vec3(0.62, 0.62, 0.64), wolke * 0.7);
	vec3 nachts = mix(vec3(0.018, 0.024, 0.075), vec3(0.002, 0.003, 0.012), pow(hoch, 0.5));   // linear: Horizont sRGB etwa 35/42/78, oben 6/8/25 wie das Intro
	vec3 c = mix(tag, nachts, nacht);
	vec2 uv = vec2(atan(d.x, d.z), asin(d.y)) * 180.0;
	vec2 z = floor(uv);
	float s = h21(z);
	float stern = step(0.993, s) * smoothstep(0.5, 0.0, length(fract(uv) - 0.5)) * hoch * 4.0;
	c += vec3(0.5, 0.52, 0.6) * stern * nacht * (0.4 + 0.6 * h21(z + 7.0));
	float w = dot(d, normalize(mond_dir));
	float scheibe = smoothstep(0.99905, 0.9992, w);
	float hof = pow(max(w, 0.0), 300.0) * 0.35 + pow(max(w, 0.0), 30.0) * 0.06;
	vec3 mond = vec3(0.93, 0.92, 0.84) * (1.0 - 0.12 * h21(floor(d.xy * 900.0)));
	c = mix(c, mond, scheibe * nacht) + vec3(0.25, 0.28, 0.4) * hof * nacht;
	COLOR = c;
}
"""

func himmel(env: Environment, v: Dictionary) -> void:
	var sh := Shader.new()
	sh.code = HIMMEL
	var m := ShaderMaterial.new()
	m.shader = sh
	var md: Array = v.get("mond", [0.3, 0.35, -0.88])
	m.set_shader_parameter("mond_dir", Vector3(float(md[0]), float(md[1]), float(md[2])))
	m.set_shader_parameter("nacht", 1.0 - spiel.tageslicht(spiel.zustand.minuten))
	var sky := Sky.new()
	sky.sky_material = m
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.fog_sky_affect = 0.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED


## Bildregie fürs Licht (Signatur 1: Licht hat eine Quelle; im Lichtkreis warm, außerhalb kaltes Blauschwarz)
func mehr(v: Dictionary, nacht: float) -> void:
	if hof_ebene:
		hof_ebene.queue_free()
		hof_ebene = null
	var li = spiel.licht
	li.set_process(false)   # die Uhr des Spiels stellt das Licht sonst in jedem Bild zurück
	var e: Environment = li.env
	e.ambient_light_energy *= float(v.get("umgebung", 1.0))
	if v.has("mond_kraft"):
		var md: Array = v.get("mond", [0.3, 0.35, -0.88])
		var dir := Vector3(float(md[0]), float(md[1]), float(md[2])).normalized()
		li.sonne.look_at_from_position(dir * 50.0, Vector3.ZERO)   # scheint vom Mond her ins Bild
		li.sonne.light_energy = float(v["mond_kraft"]) * nacht + li.sonne.light_energy * (1.0 - nacht)
		li.sonne.shadow_enabled = bool(v.get("mond_schatten", true))
		li.sonne.directional_shadow_max_distance = 60.0
	for o in spiel.gebiet.lampen: o.shadow_enabled = bool(v.get("laterne_schatten", true))   # mit Schatten sperrt das Gehäuse der Laterne ihr eigenes Licht ein
	for s in spiel.gebiet.fenster_lichter:
		s.light_energy = float(s.get_meta("kraft_nacht")) * nacht * float(v.get("fenster_kraft", 1.0))
		s.spot_range *= float(v.get("fenster_reich", 1.0))
	if v.has("gluehen"):
		var g: Array = v["gluehen"]
		e.glow_enabled = true
		e.glow_normalized = false
		for i in 7: e.set_glow_level(i, 1.0 if i in [1, 2, 3, 4, 5] else 0.0)
		e.glow_hdr_threshold = float(g[0])
		e.glow_intensity = float(g[1])
		e.glow_strength = 1.0
		e.glow_bloom = 0.0
		e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	if v.has("lampen_nah"):   # der Renderer mobile rechnet je Netz nur 8 Punktlichter: nur die nächsten zur Kamera bleiben an
		var kp: Vector3 = spiel.kamera.global_position
		var ls: Array = Array(spiel.gebiet.lampen)
		ls.sort_custom(func(x, y): return x.global_position.distance_to(kp) < y.global_position.distance_to(kp))
		for i in ls.size():
			if i >= int(v["lampen_nah"]): ls[i].visible = false
			else: ls[i].visible = true
		print("LAMPEN ", ls.size(), " nah: ", ls.slice(0, 4).map(func(o): return [o.global_position, snappedf(o.global_position.distance_to(kp), 0.1), o.light_energy, o.omni_range]))
	if v.has("suche"):   # Befund: welche Netze liegen am Punkt, auf welcher Schicht, mit welchem Material
		var sp: Array = v["suche"]
		var p3 := Vector3(float(sp[0]), float(sp[1]), float(sp[2]))
		for mi in spiel.find_children("*", "MeshInstance3D", true, false):
			var bb: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
			if bb.grow(0.3).has_point(p3) and bb.size.length() < float(sp[3]):
				var mm = (mi as MeshInstance3D).get_active_material(0)
				print("STEGSUCHE ", mi.get_path(), " schicht ", (mi as MeshInstance3D).layers, " groesse ", bb.size, " mat ", mm, " ", (mm.shader.resource_path if mm is ShaderMaterial else ""))
	if v.has("lampe_test"):   # Befund: die nächste Laterne überstark und rot, zeigt, was ihr Licht erreicht
		var kp2: Vector3 = spiel.kamera.global_position
		var nl: OmniLight3D = null
		for o in spiel.gebiet.lampen:
			if nl == null or o.global_position.distance_to(kp2) < nl.global_position.distance_to(kp2): nl = o
		nl.light_color = Color(1, 0, 0)
		nl.light_energy = float(v["lampe_test"])
		nl.omni_range = 10.0
		nl.shadow_enabled = bool(v.get("laterne_schatten", false))
		if v.has("lampe_modus"): nl.omni_shadow_mode = int(v["lampe_modus"])   # 0 Doppelparabel, 1 Würfel
		print("LAMPETEST schatten ", nl.shadow_enabled, " modus ", nl.omni_shadow_mode, " atlas ", spiel.get_viewport().positional_shadow_atlas_size, " viewport ", spiel.get_viewport().get_path())
		print("LAMPETEST ", nl.global_position, " maske ", nl.light_cull_mask, " sichtbar ", nl.is_visible_in_tree(), " eltern ", nl.get_parent().get_path())
	if v.has("laterne_modus"):   # nur als Beleg: 1 = Würfelschatten
		for o in spiel.gebiet.lampen: o.omni_shadow_mode = int(v["laterne_modus"])
	if v.has("laterne_tiefer"):   # nur als Beleg: Licht unter das Gehäuse der Laterne gesetzt, dann sperrt das Gehäuse den Schatten nicht
		for o in spiel.gebiet.lampen:
			if not o.has_meta("y0"): o.set_meta("y0", o.position.y)
			o.position.y = float(o.get_meta("y0")) - float(v["laterne_tiefer"])
	if v.has("hof"):   # warmer Schein um jede Laterne (das Spiel zeigt ihn von oben als Lichtinsel am Boden)
		var h: Array = v["hof"]
		for o in spiel.gebiet.lampen: hof(o.global_position, float(h[0]), float(h[1]), o.light_color)
	if v.has("fenster_hof"):
		var h2: Array = v["fenster_hof"]
		for f in spiel.gebiet.fenster_lichter: hof(f.global_position, float(h2[0]), float(h2[1]), f.light_color)
	for id in (v.get("stelle", {}) as Dictionary):   # Bewohner für das Bild an einen Platz stellen: [Kachel x, Kachel z, Drehung in Grad]
		for l in spiel.leute.get_children():
			if String(l.daten.get("id", "")) != String(id): continue
			var w: Array = v["stelle"][id]
			l.set_process(false); l.set_physics_process(false)
			l.position = Vector3((float(w[0]) + 0.5) * Karte.TS, l.position.y, (float(w[1]) + 0.5) * Karte.TS)
			l.rotation.y = deg_to_rad(float(w[2]))
			l.visible = true
			if l.anim: print("BEWEGUNGEN ", id, " ", l.anim.get_animation_list())
			if w.size() > 3 and l.anim and l.anim.has_animation(String(w[3])):   # Bewegung des Bewohners an einer Stelle anhalten: [.., Name, Sekunde]
				l.anim.play(String(w[3]))
				l.anim.seek(float(w[4]) if w.size() > 4 else 0.0, true)
				l.anim.pause()
	if v.has("dunst"):
		var d: Array = v["dunst"]
		e.fog_enabled = true
		e.fog_density = float(d[0])
		e.fog_light_color = Color(float(d[1]), float(d[2]), float(d[3]))
		e.fog_sky_affect = 0.0


var hof_ebene: CanvasLayer

## Schein als Bild über der Welt (2D, additiv): so zieht die Tusche keinen Rand um ihn
func hof(wo: Vector3, groesse: float, kraft: float, farbe: Color) -> void:
	var kam: Camera3D = spiel.kamera
	if kam.is_position_behind(wo): return
	if hof_ebene == null:
		hof_ebene = CanvasLayer.new()
		spiel.add_child(hof_ebene)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.12, 0.3, 0.6, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.2), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 256
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var r := TextureRect.new()
	r.texture = t
	r.material = m
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var px: float = groesse / maxf(kam.global_position.distance_to(wo), 1.0) * float(spiel.get_viewport().size.y) * 0.9   # nah groß, fern klein
	r.size = Vector2(px, px)
	r.position = kam.unproject_position(wo) - r.size * 0.5
	r.modulate = Color(farbe.r * kraft, farbe.g * kraft, farbe.b * kraft, 1.0)
	hof_ebene.add_child(r)
