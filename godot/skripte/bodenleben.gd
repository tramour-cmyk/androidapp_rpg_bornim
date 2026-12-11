class_name BodenLeben
extends Node3D
# Wilhelm (11.12.2026, Chef 11.12., 08:09: „eigentlich haben wir einen polierten Teppich, darauf stehen vereinzelt unterschiedliche
# Grasbüschel und Blumen … Was für Fauna haben wir denn? … können wir das lebendiger gestalten? Frisst es das zu viele FPS weg?“):
# drei Proben, wie die Gebietskarten draußen lebendiger werden, jede für sich schaltbar, Zahlen in daten/bodenleben.json.
#   A Boden: altes Laub, Nadeln, Zweige (tools/godot/waldstreu.py) und Moos fleckweise im Bodenshader, dichter unter den Kronen
#   B Streu: Kiesel mit Moos, Totholz, Pilzgruppen am Waldrand als je ein MultiMesh (drei Zeichenaufrufe)
#   C Leben: Krähen picken auf Wiese und Weg und fliegen auf, wenn der Held kommt (alt MapBirds), fallendes Laub im Wald (alt
#      WorldScreen drawCritters), nachts Falter um Feuer und Laternen (im Licht ihrer Quelle)
# Schalter: Umgebung BODENLEBEN (etwa „A“, „AB“, „ABC“); ohne Schalter baut nichts (Probe, nicht im Spiel).

const DATEN := "res://daten/bodenleben.json"
static var _d := {}
static var _streu: ImageTexture

var gebiet: Gebiet
var teile := ""
var kraehen: Array = []      # {n, fl: [Node3D, Node3D], kopf, heim, zust, t, ph, ziel}
var falter: Array = []       # {n, fl: [..], c, r, ph, sp}
var laub: CPUParticles3D
var zeit := 0.0
var zufall := RandomNumberGenerator.new()

static func schalter() -> String:
	return OS.get_environment("BODENLEBEN").to_upper()

static func daten() -> Dictionary:
	if _d.is_empty() and FileAccess.file_exists(DATEN):
		_d = JSON.parse_string(FileAccess.get_file_as_string(DATEN))
	return _d

## vom Gebiet nach baue_leben; nur draußen und nur mit Schalter
static func an(g: Gebiet) -> void:
	var s := schalter()
	if s == "" or g.info.get("innen", false) or not (g.karte.id in daten().get("orte", [])): return
	var b := BodenLeben.new()
	b.gebiet = g
	b.teile = s
	b.name = "BodenLeben"
	g.add_child(b)
	b.baue()

func _wert(teil: String, schl: String, sonst):
	var v = daten()[teil].get(schl, sonst)
	return v.get(gebiet.karte.id, sonst) if v is Dictionary else v

func baue() -> void:
	zufall.seed = 1211
	if "A" in teile: baue_boden()
	if "B" in teile: baue_streu()
	if "C" in teile:
		baue_kraehen()
		baue_laub()
		baue_falter()

# ---------------------------------------------------------------- A Boden
func baue_boden() -> void:
	var m := gebiet.boden
	if m == null: return
	if _streu == null:
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://daten/waldstreu.bild")) != OK: return
		img.generate_mipmaps()
		_streu = ImageTexture.create_from_image(img)
	m.set_shader_parameter("streu", _streu)
	m.set_shader_parameter("streu_m", float(daten()["a"]["bild_m"]))
	m.set_shader_parameter("streu_k", float(_wert("a", "streu", 0.0)))
	m.set_shader_parameter("streu_wald", float(_wert("a", "streu_wald", 0.0)))
	m.set_shader_parameter("moos_k", float(_wert("a", "moos", 0.0)))
	m.set_shader_parameter("moos_farbe", _farbe(daten()["a"]["moos_farbe"]))

# ---------------------------------------------------------------- B Streu
func _toon() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if Gebiet.toon == null: Gebiet.toon = load("res://shader/toon.gdshader")
	m.shader = Gebiet.toon
	var w := Image.create(4, 4, false, Image.FORMAT_RGBA8); w.fill(Color.WHITE)
	m.set_shader_parameter("tex", ImageTexture.create_from_image(w))
	m.set_shader_parameter("rand_karte", gebiet.rand_karte())
	return m

static func _farbe(a: Array) -> Color:
	return Color(float(a[0]), float(a[1]), float(a[2]))

## Kiesel: flache, unregelmäßige Kugel, oben Moos
func netz_kiesel() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stein := _farbe(daten()["b"]["farbe_kiesel"]); var moos := _farbe(daten()["b"]["farbe_moos"])
	var ri := 6; var ra := 10
	var p := []
	for i in ri + 1:
		var th := PI * i / ri
		var zeile := []
		for j in ra:
			var ph := TAU * j / ra
			var d := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
			var r := 1.0 + 0.18 * sin(ph * 3.0 + th * 2.0) + 0.1 * cos(ph * 5.0)
			zeile.append(Vector3(d.x * r, maxf(d.y, -0.2) * 0.55 * r, d.z * r * 0.8))
		p.append(zeile)
	for i in ri:
		for j in ra:
			var q := [p[i][j], p[i][(j + 1) % ra], p[i + 1][(j + 1) % ra], p[i + 1][j]]
			for k in [0, 2, 1, 0, 3, 2]:
				var v: Vector3 = q[k]
				var n := (v * Vector3(1, 1.8, 1)).normalized()
				st.set_color(stein.lerp(moos, smoothstep(0.38, 0.55, v.y) * 0.8) * (0.8 + 0.25 * v.y))
				st.set_normal(n); st.add_vertex(v)
	return st.commit()

## Totholz: krummer Ast mit Seitenzweig, dünn
func netz_zweig() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var holz := _farbe(daten()["b"]["farbe_holz"]); var moos := _farbe(daten()["b"]["farbe_moos"])
	_rohr(st, [Vector3(-0.5, 0.02, 0), Vector3(-0.15, 0.03, 0.06), Vector3(0.2, 0.025, -0.03), Vector3(0.5, 0.015, 0.04)], 0.035, 0.015, holz, moos)
	_rohr(st, [Vector3(-0.05, 0.03, 0.03), Vector3(0.08, 0.03, 0.18), Vector3(0.12, 0.02, 0.3)], 0.015, 0.006, holz, moos)
	return st.commit()

func _rohr(st: SurfaceTool, pts: Array, r0: float, r1: float, c: Color, moos: Color) -> void:
	var n := 6
	var ringe := []
	for i in pts.size():
		var a: Vector3 = pts[maxi(i - 1, 0)]; var b: Vector3 = pts[mini(i + 1, pts.size() - 1)]
		var t := (b - a).normalized()
		var u := t.cross(Vector3.UP).normalized(); var v := u.cross(t)
		var r := lerpf(r0, r1, float(i) / (pts.size() - 1))
		var ring := []
		for k in n:
			var w := TAU * k / n
			var d := u * cos(w) + v * sin(w)
			ring.append([pts[i] + d * r, d])
		ringe.append(ring)
	for i in pts.size() - 1:
		for k in n:
			var q := [ringe[i][k], ringe[i][(k + 1) % n], ringe[i + 1][(k + 1) % n], ringe[i + 1][k]]
			for j in [0, 1, 2, 0, 2, 3]:
				var d: Vector3 = q[j][1]
				st.set_color(c.lerp(moos, 0.5 * smoothstep(0.3, 0.9, d.y)))
				st.set_normal(d); st.add_vertex(q[j][0])

## Pilzgruppe: drei bis fünf Pilze, Hut in drei Tönen
func netz_pilze() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hut: Array = daten()["b"]["farbe_pilz"]
	var z := RandomNumberGenerator.new(); z.seed = 77
	for k in 5:
		var o := Vector3(z.randf_range(-0.09, 0.09), 0, z.randf_range(-0.09, 0.09))
		var h := z.randf_range(0.04, 0.09); var r := h * z.randf_range(0.55, 0.8)
		_rohr(st, [o, o + Vector3(0.004, h * 0.5, 0), o + Vector3(0.0, h, 0.004)], r * 0.22, r * 0.18, Color(0.62, 0.58, 0.5), Color(0.62, 0.58, 0.5))
		var c := _farbe(hut[k % hut.size()])
		var top := o + Vector3(0, h, 0)
		var n := 8
		for j in n:
			var a := TAU * j / n; var b := TAU * (j + 1) / n
			var pa := top + Vector3(cos(a) * r, -r * 0.25, sin(a) * r); var pb := top + Vector3(cos(b) * r, -r * 0.25, sin(b) * r)
			var spitze := top + Vector3(0, r * 0.45, 0)
			for v in [spitze, pb, pa]:
				st.set_color(c); st.set_normal(((v - top) + Vector3(0, r, 0)).normalized()); st.add_vertex(v)
			for v in [top + Vector3(0, -r * 0.2, 0), pa, pb]:   # Lamellen unten, dunkel
				st.set_color(c * 0.45); st.set_normal(Vector3.DOWN); st.add_vertex(v)
	return st.commit()

func _streu_netz(m: Mesh, xf: Array[Transform3D]) -> void:
	if xf.is_empty(): return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = xf.size()
	for i in xf.size(): mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _toon()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func baue_streu() -> void:
	var k := gebiet.karte
	var ts := Karte.TS
	var kiesel: Array[Transform3D] = []; var zweige: Array[Transform3D] = []; var pilze: Array[Transform3D] = []
	var nk := float(_wert("b", "kiesel_je_kachel", 0.0)); var nz := float(_wert("b", "zweig_je_kachel", 0.0))
	var np := float(_wert("b", "pilze_je_baumrand", 0.0))
	for r in k.hoehe:
		for c in k.breite:
			var t := Vector2i(c, r)
			var z := k.zeichen(t)
			if not z in [".", ",", "f", "="]: continue
			var mitte := k.kachel_pos(t)
			var baumrand := false
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if k.zeichen(t + d) == "T": baumrand = true
			var mk := nk * (0.5 if z == "=" else 1.0)
			while zufall.randf() < mk:
				mk -= 1.0
				var km: Array = daten()["b"]["kiesel_m"]
				var s := zufall.randf_range(float(km[0]), float(km[1])) * (0.6 if z == "=" else 1.0)
				var b := Basis(Vector3.UP, zufall.randf() * TAU) * Basis.from_scale(Vector3(s, s * zufall.randf_range(0.7, 1.2), s))
				kiesel.append(Transform3D(b, mitte + Vector3(zufall.randf_range(-0.5, 0.5), -0.01, zufall.randf_range(-0.5, 0.5)) * ts))
			var mz := nz * (1.6 if baumrand else 1.0) * (0.2 if z == "=" else 1.0)
			while zufall.randf() < mz:
				mz -= 1.0
				var s := zufall.randf_range(0.6, 1.3)
				var b := Basis(Vector3.UP, zufall.randf() * TAU) * Basis.from_scale(Vector3(s, 1.0, s))
				zweige.append(Transform3D(b, mitte + Vector3(zufall.randf_range(-0.4, 0.4), 0.0, zufall.randf_range(-0.4, 0.4)) * ts))
			if baumrand and z != "=" and zufall.randf() < np:
				var pg: Array = daten()["b"]["pilz_gross"]
				var s := zufall.randf_range(float(pg[0]), float(pg[1]))
				var b := Basis(Vector3.UP, zufall.randf() * TAU) * Basis.from_scale(Vector3(s, s, s))
				pilze.append(Transform3D(b, mitte + Vector3(zufall.randf_range(-0.4, 0.4), 0.0, zufall.randf_range(-0.4, 0.4)) * ts))
	_streu_netz(netz_kiesel(), kiesel)
	_streu_netz(netz_zweig(), zweige)
	_streu_netz(netz_pilze(), pilze)
	print("BODENLEBEN B %s: Kiesel %d, Zweige %d, Pilzgruppen %d" % [k.id, kiesel.size(), zweige.size(), pilze.size()])

# ---------------------------------------------------------------- C Leben
## Krähe: Rumpf, Kopf, Schnabel, Schwanz; Flügel eigene Netze an Gelenken (am Boden angelegt, im Flug schlagend)
func baue_kraehe(mat: ShaderMaterial) -> Dictionary:
	var n := Node3D.new()
	var leib := Node3D.new(); n.add_child(leib)
	# Nebelkrähe (in Brandenburg die Krähe, gut 45 cm): Rumpf aschgrau, Kopf, Latz, Flügel, Schwanz und Beine schwarz; liest sich auf
	# dunklem Gras. Rumpf vorn gehoben, Flügel im Sitzen angelegt (Ellipsoide), im Flug flache Schwingen
	var schwarz := _farbe(daten()["c"]["kraehe_schwarz"]); var grau := _farbe(daten()["c"]["kraehe_grau"])
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ei(st, Vector3(0, 0.16, 0), Vector3(0.068, 0.072, 0.14), grau, Basis(Vector3.RIGHT, -0.35))
	_ei(st, Vector3(0, 0.205, 0.1), Vector3(0.05, 0.055, 0.05), schwarz)                                # Latz
	_ei(st, Vector3(0, 0.12, -0.19), Vector3(0.042, 0.016, 0.11), schwarz, Basis(Vector3.RIGHT, 0.3))   # Schwanz
	for sgn in [-1.0, 1.0]:
		_rohr(st, [Vector3(0.025 * sgn, 0.1, 0.0), Vector3(0.026 * sgn, 0.05, 0.015), Vector3(0.027 * sgn, 0.0, 0.025)], 0.007, 0.005, schwarz, schwarz)
	var rumpf := MeshInstance3D.new(); rumpf.mesh = st.commit(); rumpf.material_override = mat
	leib.add_child(rumpf)
	var sw := SurfaceTool.new(); sw.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sgn in [-1.0, 1.0]:
		_ei(sw, Vector3(0.058 * sgn, 0.185, -0.04), Vector3(0.024, 0.055, 0.16), schwarz, Basis(Vector3.RIGHT, -0.22))
	var angelegt := MeshInstance3D.new(); angelegt.mesh = sw.commit(); angelegt.material_override = mat
	leib.add_child(angelegt)
	var kopf := Node3D.new(); kopf.position = Vector3(0, 0.255, 0.13); leib.add_child(kopf)
	var sk := SurfaceTool.new(); sk.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ei(sk, Vector3.ZERO, Vector3(0.042, 0.045, 0.055), schwarz)
	_ei(sk, Vector3(0, -0.008, 0.07), Vector3(0.011, 0.013, 0.042), Color(0.05, 0.05, 0.05), Basis(Vector3.RIGHT, 0.15))   # Schnabel
	var km := MeshInstance3D.new(); km.mesh = sk.commit(); km.material_override = mat
	kopf.add_child(km)
	var fl := []
	for sgn in [-1.0, 1.0]:
		var g := Node3D.new(); g.position = Vector3(0.06 * sgn, 0.19, 0.03); leib.add_child(g)
		var sf := SurfaceTool.new(); sf.begin(Mesh.PRIMITIVE_TRIANGLES)
		# Schwinge: Arm breit, Hand mit gespreizten Spitzen (drei Zacken)
		var p := [Vector3(0, 0, 0.05), Vector3(0.2 * sgn, 0, 0.06), Vector3(0.36 * sgn, 0, 0.0), Vector3(0.33 * sgn, 0, -0.06),
			Vector3(0.3 * sgn, 0, -0.03), Vector3(0.27 * sgn, 0, -0.1), Vector3(0.22 * sgn, 0, -0.07), Vector3(0.12 * sgn, 0, -0.12), Vector3(0, 0, -0.1)]
		for i in range(1, p.size() - 1):
			for v in [p[0], p[i], p[i + 1]]:
				sf.set_color(schwarz); sf.set_normal(Vector3.UP); sf.add_vertex(v)
		var wm := MeshInstance3D.new(); wm.mesh = sf.commit(); wm.material_override = mat
		g.add_child(wm)
		g.visible = false
		fl.append([g, sgn])
	return {"n": n, "leib": leib, "kopf": kopf, "fl": fl, "angelegt": angelegt}

func _ei(st: SurfaceTool, o: Vector3, r: Vector3, c: Color, b := Basis()) -> void:
	var ri := 5; var ra := 8
	for i in ri:
		for j in ra:
			var q := []
			for d in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
				var th := PI * float(d[0]) / ri; var ph := TAU * float(d[1]) / ra
				q.append(Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph)))
			for k in [0, 2, 1, 0, 3, 2]:
				var u: Vector3 = q[k]
				st.set_color(c); st.set_normal((b * (u / r)).normalized() if r.x > 0 else u); st.add_vertex(o + b * (u * r))

func baue_kraehen() -> void:
	var gruppen: Array = _wert("c", "kraehen", [])
	if gruppen.is_empty(): return
	var k := gebiet.karte
	var frei: Array[Vector2i] = []
	for r in k.hoehe:
		for c in k.breite:
			var t := Vector2i(c, r)
			if k.zeichen(t) in [".", "=", "f"] and k.ausgang(t).is_empty(): frei.append(t)
	var mat := _toon()
	var z := RandomNumberGenerator.new(); z.seed = 1213
	var am_feuer: Array = daten()["c"]["kraehen_am_feuer_kacheln"]
	for gi in gruppen.size():
		var wahl := frei
		if gi == 0 and not gebiet.feuer.is_empty():   # die erste Gruppe sucht die Reste am Lager
			var fk := k.pos_kachel((gebiet.feuer[0]["licht"] as Node3D).global_position)
			wahl = frei.filter(func(t: Vector2i) -> bool: return Vector2(t - fk).length() >= float(am_feuer[0]) and Vector2(t - fk).length() <= float(am_feuer[1]))
		if wahl.is_empty(): continue
		var mitte: Vector2i = wahl[z.randi() % wahl.size()]
		for i in int(gruppen[gi]):
			var kr := baue_kraehe(mat)
			add_child(kr["n"])
			var heim := k.kachel_pos(mitte) + Vector3(z.randf_range(-0.9, 0.9), 0, z.randf_range(-0.9, 0.9)) * Karte.TS
			kr["n"].position = heim
			kr["n"].rotation.y = z.randf() * TAU
			kr.merge({"heim": heim, "zust": "sitzt", "t": z.randf_range(0.0, 2.0), "ph": z.randf() * TAU, "weg": Vector3.ZERO})
			kraehen.append(kr)

## fallendes Laub: wenige Blätter in einem Kasten um den Helden, in der Welt (nicht am Bild), matt, nachts dunkler
func baue_laub() -> void:
	var zahl := int(_wert("c", "laub", 0))
	if zahl <= 0: return
	var f: Array = daten()["c"]["laub_feld_m"]
	laub = CPUParticles3D.new()
	laub.amount = zahl; laub.lifetime = 9.0; laub.preprocess = 9.0
	laub.local_coords = false
	laub.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	laub.emission_box_extents = Vector3(float(f[0]), 0.5, float(f[2]))
	laub.direction = Vector3(0.3, -1, 0.1); laub.spread = 25.0
	laub.gravity = Vector3(0.05, -0.12, 0.02)
	laub.initial_velocity_min = 0.25; laub.initial_velocity_max = 0.45
	laub.angular_velocity_min = -120; laub.angular_velocity_max = 120
	laub.particle_flag_rotate_y = true
	laub.scale_amount_min = 0.8; laub.scale_amount_max = 1.3
	var g := Gradient.new()
	g.set_color(0, Color(0.42, 0.30, 0.15, 0.0)); g.add_point(0.1, Color(0.42, 0.30, 0.15, 1.0))
	g.add_point(0.5, Color(0.36, 0.33, 0.16, 1.0)); g.add_point(0.9, Color(0.45, 0.24, 0.12, 1.0))
	g.set_color(g.get_point_count() - 1, Color(0.45, 0.24, 0.12, 0.0))
	laub.color_ramp = g
	var q := QuadMesh.new(); q.size = Vector2(0.07, 0.045)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 1.0
	q.material = m
	laub.mesh = q
	laub.position = Vector3(0, float(f[1]), 0)
	add_child(laub)

## Nachtfalter: an jedem Feuer und jeder Laterne ein paar, im Licht ihrer Quelle; nur nachts
func baue_falter() -> void:
	var orte := []
	for f in gebiet.feuer: orte.append([(f["licht"] as Node3D).global_position, int(daten()["c"]["falter_je_feuer"]), 0.6])
	for o in gebiet.lampen: orte.append([o.global_position, int(daten()["c"]["falter_je_laterne"]), 0.35])
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(0.78, 0.66, 0.5)   # graubraun, warm angestrahlt
	var z := RandomNumberGenerator.new(); z.seed = 1214
	for o in orte:
		for i in int(o[1]):
			var n := Node3D.new()
			var fl := []
			for sgn in [-1.0, 1.0]:
				var g := Node3D.new(); n.add_child(g)
				var w := MeshInstance3D.new()
				var q := QuadMesh.new(); q.size = Vector2(0.03, 0.025)
				w.mesh = q; w.material_override = m
				w.rotation_degrees = Vector3(-90, 0, 0); w.position = Vector3(0.016 * sgn, 0, 0)
				g.add_child(w)
				fl.append([g, sgn])
			add_child(n)
			n.visible = false
			falter.append({"n": n, "fl": fl, "c": o[0], "r": float(o[2]) * z.randf_range(0.6, 1.3), "ph": z.randf() * TAU, "sp": z.randf_range(1.2, 2.2)})

func _process(dt: float) -> void:
	zeit += dt
	var nacht := gebiet.nacht_jetzt
	var held := gebiet.held
	if laub:
		laub.emitting = nacht < 0.6
		laub.visible = nacht < 0.6
		if held: laub.global_position = Vector3(held.global_position.x, laub.position.y, held.global_position.z)
	for f in falter:
		var n: Node3D = f["n"]
		n.visible = nacht > 0.5
		if not n.visible: continue
		var t: float = zeit * float(f["sp"]) + float(f["ph"])
		var r: float = f["r"]
		var p: Vector3 = f["c"] + Vector3(sin(t) * r + 0.15 * sin(t * 3.7), 0.1 * sin(t * 2.3) + 0.08 * sin(t * 5.3), cos(t * 1.3) * r * 0.8)
		var v := p - n.position
		n.position = p
		if v.length() > 1e-4: n.rotation.y = atan2(v.x, v.z)
		var flap := sin(zeit * 38.0 + float(f["ph"])) * 1.2
		for w in f["fl"]: (w[0] as Node3D).rotation.z = flap * float(w[1])
	_kraehen(dt, nacht, held)

func _kraehen(dt: float, nacht: float, held: Node3D) -> void:
	var c: Dictionary = daten()["c"]
	var flieht := float(c["kraehe_flieht_kacheln"]) * Karte.TS
	for kr in kraehen:
		var n: Node3D = kr["n"]
		var leib: Node3D = kr["leib"]; var kopf: Node3D = kr["kopf"]
		var hp := held.global_position if held else Vector3(1e6, 0, 1e6)
		match kr["zust"]:
			"sitzt":
				n.visible = nacht < 0.5
				var d := Vector2(hp.x - n.position.x, hp.z - n.position.z)
				if d.length() < flieht and n.visible:
					kr["zust"] = "fliegt"; kr["t"] = 0.0
					var weg := Vector3(-d.x, 0, -d.y).normalized()
					kr["weg"] = weg.rotated(Vector3.UP, zufall.randf_range(-0.6, 0.6))
					n.rotation.y = atan2(kr["weg"].x, kr["weg"].z)
					continue
				kr["t"] -= dt
				# picken: Kopf nach vorn unten und zurück; ab und zu ein Hüpfer und eine Wendung
				var pk := clampf(1.0 - absf(kr["t"]) / 0.18, 0.0, 1.0) if kr["t"] < 0.18 else 0.0
				kopf.position = Vector3(0, 0.255 - 0.15 * pk, 0.13 + 0.07 * pk)
				leib.rotation.x = 0.5 * pk
				var atem := sin(zeit * 2.1 + float(kr["ph"])) * 0.004
				leib.position.y = atem
				for w in kr["fl"]: (w[0] as Node3D).visible = false
				(kr["angelegt"] as Node3D).visible = true
				if kr["t"] < -0.18:
					var h: Array = c["kraehe_hacken_s"]
					kr["t"] = zufall.randf_range(float(h[0]), float(h[1]))
					if zufall.randf() < 0.35:
						n.rotation.y += zufall.randf_range(-1.2, 1.2)
						var schritt := Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * 0.12
						if (n.position + schritt - kr["heim"]).length() < 0.6: n.position += schritt
			"fliegt":
				kr["t"] += dt
				var t: float = kr["t"]
				n.position += kr["weg"] * dt * (2.0 + 4.0 * t) + Vector3.UP * dt * (1.6 + 1.2 * t)
				leib.rotation.x = -0.25
				kopf.position = Vector3(0, 0.255, 0.13)
				var flap := sin(zeit * 22.0) * 0.9
				(kr["angelegt"] as Node3D).visible = false
				for w in kr["fl"]:
					(w[0] as Node3D).visible = true
					(w[0] as Node3D).rotation = Vector3(0, 0, flap * float(w[1]))
				if t > 3.0:
					kr["zust"] = "weg"; n.visible = false
					var z: Array = c["kraehe_zurueck_s"]
					kr["t"] = zufall.randf_range(float(z[0]), float(z[1]))
			"weg":
				kr["t"] -= dt
				var fern := Vector2(hp.x - kr["heim"].x, hp.z - kr["heim"].z).length() > flieht * 3.0
				if kr["t"] <= 0.0 and fern:
					n.position = kr["heim"]; kr["zust"] = "sitzt"; kr["t"] = 1.0
