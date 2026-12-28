class_name BodenLeben
extends Node3D
# Wilhelm (11.12.2026, Chef 11.12., 08:09: „eigentlich haben wir einen polierten Teppich, darauf stehen vereinzelt unterschiedliche
# Grasbüschel und Blumen … Was für Fauna haben wir denn? … können wir das lebendiger gestalten? Frisst es das zu viele FPS weg?“):
# drei Teile, wie die Gebietskarten draußen lebendiger werden, jede für sich schaltbar, Zahlen in daten/bodenleben.json.
#   A Boden: altes Laub, Nadeln, Zweige (tools/godot/waldstreu.py) und Moos fleckweise im Bodenshader, dichter unter den Kronen
#   B Streu: Kiesel mit Moos, Totholz, Pilzgruppen am Waldrand (nur Wald), Laubhäufchen an Kanten und Moospolster am Mauerfuß
#      (auch Dorf), je ein MultiMesh
#   C Leben: Krähen picken auf Wiese und Weg und fliegen auf, wenn der Held kommt (alt MapBirds), fallendes Laub im Wald (alt
#      WorldScreen drawCritters)
#   (Chef 11.12., 11:02: A und C in den Testbuild, B nur im Wald, Falter gestrichen)
# Schalter: Vorgabe „vorgabe“ in den Daten; Umgebung BODENLEBEN (etwa „A“, „AB“, „AUS“) wählt für Proben; Testmenü schaltet reihum
# an, ohne Boden, ohne Streu, ohne Krähen und Laub, aus (Build 320.4: 24/23/24/23/24 Bilder/s, Chef 11.12., 18:51).

const DATEN := "res://daten/bodenleben.json"
static var _d := {}
static var _streu: ImageTexture
static var _rausch: ImageTexture

var gebiet: Gebiet
var teile := ""
var kraehen: Array = []      # {n, leib, kopf, fl: [[Gelenk, Seite]], heim, zust, t, ph, weg}
var kraehen_mm: Array[MultiMesh] = []   # Rumpf, angelegte Flügel, Kopf, Schwinge links, rechts
var laub: CPUParticles3D
var zeit := 0.0
var zufall := RandomNumberGenerator.new()
var klang_zufall := RandomNumberGenerator.new()   # eigener Zufall: der Klang ändert Flugrichtung und Picken nicht
var auf_s := -INF            # Klang: wann (zeit) die letzte Krähe eines Schwarms zu hören ist
var fern_s := -1.0           # Klang: Zeit bis zum nächsten fernen Ruf, unter 0 = noch nicht gewürfelt

static var ein := true   # Testmenü Welt „Bodenleben“ (aus = alles wie vor dem 11.12.), gilt gleich am Ort
# Build 319.5 (Chef: 22/23 Bilder/s aus, 20/21 an): das Testmenü schaltet reihum Teile weg, damit das Handy zeigt, was kostet
const STUFEN := [["", "an", "on"], ["A", "ohne Boden", "no ground"], ["B", "ohne Streu", "no litter"], ["C", "ohne Krähen und Laub", "no crows, leaves"]]
static var ohne := 0     # Stufe, solange ein: welcher Teil fehlt

## welche Teile gebaut werden: Umgebung BODENLEBEN für Proben am Rechner, sonst die Vorgabe der Daten, wenn der Schalter an ist
static func schalter() -> String:
	var e := OS.get_environment("BODENLEBEN").to_upper()
	if e == "AUS": return ""   # Proben am Rechner: Stand ohne Bodenleben
	if e != "": return e
	if not ein: return ""
	var v := String(daten().get("vorgabe", "")).to_upper()
	var weg: String = STUFEN[ohne % STUFEN.size()][0]
	return v.replace(weg, "") if weg != "" else v

## Testmenü: reihum an, ohne Boden, ohne Streu, ohne Krähen, aus
static func weiter() -> void:
	if not ein:
		ein = true; ohne = 0
	elif ohne + 1 < STUFEN.size(): ohne += 1
	else: ein = false

static func name_stufe(de: bool) -> String:
	if not ein: return "aus" if de else "off"
	return STUFEN[ohne % STUFEN.size()][1 if de else 2]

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

## Testmenü: gleich am Ort neu bauen (aus = Boden ohne Streu und Moos, keine Krähen, kein Laub)
static func neu(g: Gebiet) -> void:
	var alt := g.get_node_or_null("BodenLeben")
	if alt:
		g.remove_child(alt); alt.queue_free()
	if g.boden:
		g.boden.set_shader_parameter("streu_k", 0.0); g.boden.set_shader_parameter("moos_k", 0.0)
	an(g)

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
	set_process(laub != null or not kraehen.is_empty())   # ohne Krähen und Laub nichts je Bild

# ---------------------------------------------------------------- A Boden
func baue_boden() -> void:
	var m := gebiet.boden
	if m == null: return
	if _streu == null:
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://daten/waldstreu.bild")) != OK: return
		img.generate_mipmaps()
		_streu = ImageTexture.create_from_image(img)
	if _rausch == null:
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://daten/streu_rausch.bild")) != OK: return
		img.generate_mipmaps()
		_rausch = ImageTexture.create_from_image(img)
	m.set_shader_parameter("streu", _streu)
	m.set_shader_parameter("streu_rausch", _rausch)
	m.set_shader_parameter("streu_rausch_m", float(daten()["a"]["rausch_m"]))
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

## Laubhäufchen: einige Blätter in Herbstfarben, leicht gewölbt, beidseitig (Sokrates 11.12., 11:55 nach Chef 11:54: im Dorf
## „wo ist denn dann noch was anderes?“ – einzelne Blätter erkennbar, am Wegrand und zwischen den Pflastersteinen)
func netz_laub() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var farben: Array = daten()["b"]["farbe_laub"]
	var bm: Array = daten()["b"]["blatt_m"]
	var z := RandomNumberGenerator.new(); z.seed = 1215
	for i in 12:
		var o := Vector3(z.randf_range(-0.2, 0.2), 0.004 + 0.002 * i, z.randf_range(-0.2, 0.2))
		var l := z.randf_range(float(bm[0]), float(bm[1])); var w := l * z.randf_range(0.38, 0.55)
		var b := Basis(Vector3.UP, z.randf() * TAU)
		var c := _farbe(farben[z.randi() % farben.size()]) * z.randf_range(0.85, 1.1)
		c.a = 1.0
		var rand := []
		for j in 10:   # Umriss: Spitze vorn, Stiel hinten, Ränder leicht hoch
			var a := TAU * j / 10.0
			var x := sin(a) * w * 0.5 * (1.0 - 0.35 * maxf(cos(a), 0.0))
			rand.append(o + b * Vector3(x, 0.006 * absf(sin(a)) + 0.008 * maxf(cos(a), 0.0), cos(a) * l * 0.5))
		var mitte := o + b * Vector3(0, -0.002, 0)
		for j in 10:
			var p0: Vector3 = rand[j]; var p1: Vector3 = rand[(j + 1) % 10]
			for v in [mitte, p1, p0]:   # eine Seite reicht (Windung nach oben, sonst dunkel), der Toon-Shader zeichnet ohne Rückseiten-Aussortieren (cull_disabled)
				st.set_color(c); st.set_normal(Vector3.UP); st.add_vertex(v)
	return st.commit()

## Moospolster am Mauerfuß: eine Reihe flacher Buckel längs X (ein Kachelrand)
func netz_moos() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var farben: Array = daten()["b"]["farbe_moospolster"]
	var z := RandomNumberGenerator.new(); z.seed = 1216
	var x := -0.5
	while x < 0.5:
		var r := Vector3(z.randf_range(0.07, 0.14), z.randf_range(0.03, 0.06), z.randf_range(0.06, 0.12))
		var c := _farbe(farben[z.randi() % farben.size()]) * z.randf_range(0.85, 1.15)
		c.a = 1.0
		_ei(st, Vector3(x, 0.0, z.randf_range(-0.02, 0.03)), r, c)
		x += z.randf_range(0.06, 0.16)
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
	var laub: Array[Transform3D] = []; var moos: Array[Transform3D] = []
	var nlw := float(_wert("b", "laub_je_wegkachel", 0.0)); var nlr := float(_wert("b", "laub_je_wegrand", 0.0))
	var nm := float(_wert("b", "moos_je_mauerkante", 0.0))
	var wand: Array = daten()["b"]["mauer_zeichen"]
	for r in k.hoehe:
		for c in k.breite:
			var t := Vector2i(c, r)
			var z := k.zeichen(t)
			var mitte := k.kachel_pos(t)
			if z in [".", ",", "f", "=", "o"]:
				# Laub sammelt sich an Kanten (Sokrates 11.12., 12:06: „wie Konfetti … an Wegrändern, Mauerfüßen, Fässern und in
				# Pflasterecken sammeln, in der Wegmitte dünn“): je Kante zu Mauer, Gras oder Weg ein Häufchen dicht am Rand
				var weg := z in ["=", "o"]
				var kanten: Array[Vector2i] = []
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nz2 := k.zeichen(t + d)
					if nz2 in wand:
						kanten.append(d)
						if zufall.randf() < nm:
							var b := Basis(Vector3.UP, atan2(float(d.y), float(d.x)) + PI * 0.5) * Basis.from_scale(Vector3(zufall.randf_range(0.8, 1.0), 1.0, 1.0))
							moos.append(Transform3D(b, mitte + Vector3(d.x, 0, d.y) * ts * 0.44))
					elif weg != (nz2 in ["=", "o"]) or not k.begehbar(t + d): kanten.append(d)
				for d in kanten:
					var ml := nlr
					while zufall.randf() < ml:
						ml -= 1.0
						var quer := Vector3(-d.y, 0, d.x) * zufall.randf_range(-0.4, 0.4)
						var p := Vector3(d.x, 0, d.y) * zufall.randf_range(0.36, 0.46) + quer
						var s := zufall.randf_range(0.7, 1.2)
						laub.append(Transform3D(Basis(Vector3.UP, zufall.randf() * TAU) * Basis.from_scale(Vector3(s, 1.0, s)), mitte + p * ts))
				if weg and zufall.randf() < nlw:   # Wegmitte: selten ein einzelnes Häufchen
					var s := zufall.randf_range(0.5, 0.8)
					laub.append(Transform3D(Basis(Vector3.UP, zufall.randf() * TAU) * Basis.from_scale(Vector3(s, 1.0, s)),
						mitte + Vector3(zufall.randf_range(-0.3, 0.3), 0.0, zufall.randf_range(-0.3, 0.3)) * ts))
			if not z in [".", ",", "f", "="]: continue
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
	_streu_netz(netz_laub(), laub)
	_streu_netz(netz_moos(), moos)
	print("BODENLEBEN B %s: Kiesel %d, Zweige %d, Pilzgruppen %d, Laub %d, Moos %d" % [k.id, kiesel.size(), zweige.size(), pilze.size(), laub.size(), moos.size()])

# ---------------------------------------------------------------- C Leben
## Krähe: Rumpf, angelegte Flügel, Kopf mit Schnabel, zwei Schwingen; je Teil ein Netz für alle Krähen (Chef 11.12., 11:02:
## „Krähen als ein MultiMesh“), so kosten alle Krähen eines Orts fünf Zeichenaufrufe statt fünf je Krähe
func netze_kraehe() -> Array:
	# Nebelkrähe (in Brandenburg die Krähe, gut 45 cm): Rumpf aschgrau, Kopf, Latz, Flügel, Schwanz und Beine schwarz; liest sich auf
	# dunklem Gras. Rumpf vorn gehoben, Flügel im Sitzen angelegt (Ellipsoide), im Flug flache Schwingen
	var schwarz := _farbe(daten()["c"]["kraehe_schwarz"]); var grau := _farbe(daten()["c"]["kraehe_grau"])
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ei(st, Vector3(0, 0.16, 0), Vector3(0.068, 0.072, 0.14), grau, Basis(Vector3.RIGHT, -0.35))
	_ei(st, Vector3(0, 0.205, 0.1), Vector3(0.05, 0.055, 0.05), schwarz)                                # Latz
	_ei(st, Vector3(0, 0.12, -0.19), Vector3(0.042, 0.016, 0.11), schwarz, Basis(Vector3.RIGHT, 0.3))   # Schwanz
	for sgn in [-1.0, 1.0]:
		_rohr(st, [Vector3(0.025 * sgn, 0.1, 0.0), Vector3(0.026 * sgn, 0.05, 0.015), Vector3(0.027 * sgn, 0.0, 0.025)], 0.007, 0.005, schwarz, schwarz)
	var sw := SurfaceTool.new(); sw.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sgn in [-1.0, 1.0]:
		_ei(sw, Vector3(0.058 * sgn, 0.185, -0.04), Vector3(0.024, 0.055, 0.16), schwarz, Basis(Vector3.RIGHT, -0.22))
	var sk := SurfaceTool.new(); sk.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ei(sk, Vector3.ZERO, Vector3(0.042, 0.045, 0.055), schwarz)
	_ei(sk, Vector3(0, -0.008, 0.07), Vector3(0.011, 0.013, 0.042), Color(0.05, 0.05, 0.05), Basis(Vector3.RIGHT, 0.15))   # Schnabel
	var netze := [st.commit(), sw.commit(), sk.commit()]
	for sgn in [-1.0, 1.0]:
		var sf := SurfaceTool.new(); sf.begin(Mesh.PRIMITIVE_TRIANGLES)
		# Schwinge: Arm breit, Hand mit gespreizten Spitzen (drei Zacken)
		var p := [Vector3(0, 0, 0.05), Vector3(0.2 * sgn, 0, 0.06), Vector3(0.36 * sgn, 0, 0.0), Vector3(0.33 * sgn, 0, -0.06),
			Vector3(0.3 * sgn, 0, -0.03), Vector3(0.27 * sgn, 0, -0.1), Vector3(0.22 * sgn, 0, -0.07), Vector3(0.12 * sgn, 0, -0.12), Vector3(0, 0, -0.1)]
		for i in range(1, p.size() - 1):
			for v in [p[0], p[i], p[i + 1]]:
				sf.set_color(schwarz); sf.set_normal(Vector3.UP); sf.add_vertex(v)
		netze.append(sf.commit())
	return netze

## eine Krähe als Gerüst ohne Netz: die Gelenke bewegt _kraehen, ihre Lage geht jedes Bild in die MultiMeshes
func baue_kraehe() -> Dictionary:
	var n := Node3D.new()
	var leib := Node3D.new(); n.add_child(leib)
	var kopf := Node3D.new(); kopf.position = Vector3(0, 0.255, 0.13); leib.add_child(kopf)
	var fl := []
	for sgn in [-1.0, 1.0]:
		var g := Node3D.new(); g.position = Vector3(0.06 * sgn, 0.19, 0.03); leib.add_child(g)
		fl.append([g, sgn])
	return {"n": n, "leib": leib, "kopf": kopf, "fl": fl}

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
		elif gi == 0 and not (_wert("c", "kraehen_anker", []) as Array).is_empty():   # ohne Feuer (Dorf): am Anker der Daten, im Blick beim Ankommen (Chef 11.12., 11:47)
			var an: Array = _wert("c", "kraehen_anker", [])
			var ak := Vector2i(int(an[0]), int(an[1]))
			wahl = frei.filter(func(t: Vector2i) -> bool: return Vector2(t - ak).length() <= 1.5)
		if wahl.is_empty(): continue
		var mitte: Vector2i = wahl[z.randi() % wahl.size()]
		for i in int(gruppen[gi]):
			var kr := baue_kraehe()
			add_child(kr["n"])
			var heim := k.kachel_pos(mitte) + Vector3(z.randf_range(-0.9, 0.9), 0, z.randf_range(-0.9, 0.9)) * Karte.TS
			kr["n"].position = heim
			kr["n"].rotation.y = z.randf() * TAU
			kr.merge({"heim": heim, "zust": "sitzt", "t": z.randf_range(0.0, 2.0), "ph": z.randf() * TAU, "weg": Vector3.ZERO})
			kraehen.append(kr)
	if kraehen.is_empty(): return
	for netz in netze_kraehe():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = netz
		mm.instance_count = kraehen.size()
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.material_override = mat
		mi.top_level = true   # Lagen kommen in Weltkoordinaten
		add_child(mi)
		kraehen_mm.append(mm)
	_kraehen_zeichnen()

## fallendes Laub: wenige Blätter in einem Kasten um den Helden, in der Welt (nicht am Bild), matt, nachts dunkler
func baue_laub() -> void:
	var zahl := int(_wert("c", "laub", 0))
	if zahl <= 0: return
	var f: Array = daten()["c"]["laub_feld_m"]
	var lt: Dictionary = daten()["c"]["laub_teilchen"]
	laub = CPUParticles3D.new()
	laub.amount = zahl; laub.lifetime = float(lt["lebensdauer_s"]); laub.preprocess = laub.lifetime
	laub.local_coords = false
	laub.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	laub.emission_box_extents = Vector3(float(f[0]), 0.5, float(f[2]))
	laub.direction = Vector3(0.3, -1, 0.1); laub.spread = 25.0
	var fa: Array = lt["fall"]; var tp: Array = lt["tempo"]
	laub.gravity = Vector3(float(fa[0]), float(fa[1]), float(fa[2]))
	laub.initial_velocity_min = float(tp[0]); laub.initial_velocity_max = float(tp[1])
	laub.angular_velocity_min = -float(lt["drehen_grad_s"]); laub.angular_velocity_max = float(lt["drehen_grad_s"])
	laub.particle_flag_rotate_y = true
	var sk: Array = lt["skala"]
	laub.scale_amount_min = float(sk[0]); laub.scale_amount_max = float(sk[1])
	var fb: Array = lt["farben"]   # Anfang, Mitte, Ende; ein- und ausgeblendet
	var c0 := _farbe(fb[0]); var c1 := _farbe(fb[1]); var c2 := _farbe(fb[2])
	var g := Gradient.new()
	g.set_color(0, Color(c0, 0.0)); g.add_point(0.1, Color(c0, 1.0))
	g.add_point(0.5, Color(c1, 1.0)); g.add_point(0.9, Color(c2, 1.0))
	g.set_color(g.get_point_count() - 1, Color(c2, 0.0))
	laub.color_ramp = g
	var bg: Array = lt["blatt_m"]
	var q := QuadMesh.new(); q.size = Vector2(float(bg[0]), float(bg[1]))
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 1.0
	q.material = m
	laub.mesh = q
	laub.position = Vector3(0, float(f[1]), 0)
	laub.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(laub)

func _process(dt: float) -> void:
	zeit += dt
	var nacht := gebiet.nacht_jetzt
	var held := gebiet.held
	if laub:
		laub.emitting = nacht < 0.6
		laub.visible = nacht < 0.6
		if held: laub.global_position = Vector3(held.global_position.x, laub.position.y, held.global_position.z)
	_kraehen(dt, nacht, held)
	_ferner_ruf(dt, nacht)

func _kraehen(dt: float, nacht: float, held: Node3D) -> void:
	var c: Dictionary = daten()["c"]
	var flieht := float(c["kraehe_flieht_kacheln"]) * Karte.TS
	for kr in kraehen:
		var n: Node3D = kr["n"]
		var leib: Node3D = kr["leib"]; var kopf: Node3D = kr["kopf"]
		var hp := held.global_position if held else Vector3(1e6, 0, 1e6)
		match kr["zust"]:
			"sitzt":
				n.visible = nacht < float(c["kraehe_nacht_weg"])
				var d := Vector2(hp.x - n.position.x, hp.z - n.position.z)
				if d.length() < flieht and n.visible:
					kr["zust"] = "fliegt"; kr["t"] = 0.0
					var weg := Vector3(-d.x, 0, -d.y).normalized()
					kr["weg"] = weg.rotated(Vector3.UP, zufall.randf_range(-0.6, 0.6))
					n.rotation.y = atan2(kr["weg"].x, kr["weg"].z)
					_auffliegen_klang(n.global_position)
					continue
				kr["t"] -= dt
				# picken: Kopf nach vorn unten und zurück; ab und zu ein Hüpfer und eine Wendung
				var pk := clampf(1.0 - absf(kr["t"]) / 0.18, 0.0, 1.0) if kr["t"] < 0.18 else 0.0
				kopf.position = Vector3(0, 0.255 - 0.15 * pk, 0.13 + 0.07 * pk)
				leib.rotation.x = 0.5 * pk
				var atem := sin(zeit * 2.1 + float(kr["ph"])) * 0.004
				leib.position.y = atem
				if kr["t"] < -0.18:
					var h: Array = c["kraehe_hacken_s"]
					kr["t"] = zufall.randf_range(float(h[0]), float(h[1]))
					var hu: Dictionary = c["kraehe_huepfen"]
					if zufall.randf() < float(hu["anteil"]):
						n.rotation.y += zufall.randf_range(-float(hu["wenden_rad"]), float(hu["wenden_rad"]))
						var schritt := Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * float(hu["schritt_m"])
						if (n.position + schritt - kr["heim"]).length() < float(hu["heim_m"]): n.position += schritt
			"fliegt":
				kr["t"] += dt
				var t: float = kr["t"]
				var fl: Dictionary = c["kraehe_flug"]
				var vt: Array = fl["tempo"]; var st: Array = fl["steigen"]   # m/s am Anfang und Zunahme je s
				n.position += kr["weg"] * dt * (float(vt[0]) + float(vt[1]) * t) + Vector3.UP * dt * (float(st[0]) + float(st[1]) * t)
				leib.rotation.x = -0.25
				kopf.position = Vector3(0, 0.255, 0.13)
				var flap := sin(zeit * float(fl["schlag"]) * (0.9 + 0.2 * fposmod(float(kr["ph"]), 1.0)) + float(kr["ph"])) * 0.9   # nie zwei im Gleichtakt (Signatur und Leben)
				for w in kr["fl"]: (w[0] as Node3D).rotation = Vector3(0, 0, flap * float(w[1]))
				if t > float(fl["dauer_s"]):
					kr["zust"] = "weg"; n.visible = false
					var z: Array = c["kraehe_zurueck_s"]
					kr["t"] = zufall.randf_range(float(z[0]), float(z[1]))
			"weg":
				kr["t"] -= dt
				var fern := Vector2(hp.x - kr["heim"].x, hp.z - kr["heim"].z).length() > flieht * 3.0
				if kr["t"] <= 0.0 and fern:
					n.position = kr["heim"]; kr["zust"] = "sitzt"; kr["t"] = 1.0
	_kraehen_zeichnen()

func _von_bis(a: Array) -> float:
	return klang_zufall.randf_range(float(a[0]), float(a[1]))

## der Klang-Knoten, wenn der Held gerade auf der Karte ist (nicht im Kampf, kein Menü), sonst null
func _klang() -> Node:
	var kl := get_node_or_null("/root/Klang")
	return kl if kl != null and kl.ruhig() else null

## Chef 28.12. (Entscheidung C): eine Krähe fliegt bei [wo] auf: Flügelschlag und Krächzen, im Schwarm versetzt; ohne Rufdateien
## nur der Flügelschlag
func _auffliegen_klang(wo: Vector3) -> void:
	var kl := _klang()
	if kl == null: return
	var k: Dictionary = daten()["c"]["kraehe_klang"]
	var erste := zeit - auf_s > float(k["schwarm_s"])
	auf_s = zeit if erste else maxf(zeit, auf_s + _von_bis(k["staffel_s"]))
	var nach := auf_s - zeit
	var flug: Dictionary = k["flug"]; var ruf: Dictionary = k["ruf"]
	var nr: int = kl.naechste_aufnahme(String(flug["klang"]))
	if nr >= 0: kl.laut_bei(String(flug["klang"]), float(flug["pegel_nah"]), wo, _von_bis(flug["tempo"]), nach, nr)
	if not erste and klang_zufall.randf() >= float(ruf["anteil"]): return
	nr = kl.naechste_aufnahme(String(ruf["klang"]))
	if nr >= 0: kl.laut_bei(String(ruf["klang"]), float(ruf["pegel_nah"]), wo, _von_bis(ruf["tempo"]), nach + _von_bis(ruf["nach_s"]), nr)

## ab und zu ruft fern eine Krähe, auch wenn keine auffliegt: nur wo es Krähen gibt und am Tag; im Regen leiser bis still wie die Vögel
func _ferner_ruf(dt: float, nacht: float) -> void:
	if kraehen.is_empty() or nacht >= float(daten()["c"]["kraehe_nacht_weg"]): return
	var f: Dictionary = daten()["c"]["kraehe_klang"]["fern"]
	if fern_s < 0.0: fern_s = _von_bis(f["erst_s"])
	fern_s -= dt
	if fern_s > 0.0: return
	fern_s = _von_bis(f["pause_s"])
	var kl := _klang()
	if kl == null: return   # Kampf oder Menü: dieser Ruf fällt aus
	var nr: int = kl.naechste_aufnahme(String(f["klang"]))
	var pegel := _von_bis(f["pegel"]) * Wetter.tiere_still()
	if nr >= 0 and pegel > 0.0: kl.fern_effekt(String(f["klang"]), pegel, kl.seite(klang_zufall), nr)

## Lage jeder Krähe in die fünf MultiMeshes; wer nicht zu sehen ist, bekommt Größe null
func _kraehen_zeichnen() -> void:
	if kraehen_mm.is_empty(): return
	var null_lage := Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO)
	for i in kraehen.size():
		var kr: Dictionary = kraehen[i]
		var da := (kr["n"] as Node3D).visible
		var fliegt: bool = kr["zust"] == "fliegt"
		var leib: Transform3D = (kr["leib"] as Node3D).global_transform
		kraehen_mm[0].set_instance_transform(i, leib if da else null_lage)
		kraehen_mm[1].set_instance_transform(i, leib if da and not fliegt else null_lage)
		kraehen_mm[2].set_instance_transform(i, (kr["kopf"] as Node3D).global_transform if da else null_lage)
		for s in 2:
			kraehen_mm[3 + s].set_instance_transform(i, (kr["fl"][s][0] as Node3D).global_transform if da and fliegt else null_lage)
