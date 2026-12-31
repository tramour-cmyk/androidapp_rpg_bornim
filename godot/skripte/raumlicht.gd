class_name Raumlicht
extends Node3D
# 399.5 (Chef 28.10., 21:5x: „Innenräume … mit den Lichtquellen …, wie es vorher war. Und auch so schön mit Licht und Schatten“):
# Licht im Grundriss wie alt MapLight.sources, aus raum.py (<id>-info.json „lichter“, „waende“):
# - Kamin und Kerzen brennen Tag und Nacht und flackern (Flammen wie die Fackel, flamme.gdshader); der Kamin wirft Schatten;
# - Tageslicht faellt durch Fenster und Tuer (Licht von draussen mit Schatten, das Fensterkreuz auf dem Boden), nachts schwach Mond;
#   die Scheiben innen tags hell, nachts dunkelblau;
# - Waende: hinter dem Raum hoch, vor ihm nur die Bruestung (alt 5h.1), nach der Blickrichtung der Kamera, auch gedreht.

var gebiet: Node3D
var feuer: Array = []        # [OmniLight3D, Grundkraft, Saat]
var schein: Array = []   # 492: [Licht, Kraft, Phase, Takt s, Tiefe] der Pilze und Kristalle
var flammen: Array = []      # [Node3D Kern, Saat]
var fenster: Array = []      # [SpotLight3D, Kraft, Tuer?]
var scheiben: Array[ShaderMaterial] = []
var an_wand := {}            # hohe Fassung (Name) -> [Licht, Flammenkerne], gehen mit der Wand (Simskerze)
var waende: Array = []       # [hoch, tief, glas, innen (Godot, waagrecht), was mit der hohen Fassung geht]
var zeit := 0.0
var nacht_k := 0.0
var hoehle := false
var _verdeckt: Array[bool] = []
var _wand_netze: Array = []   # [AABB welt, Transform3D inv, TriangleMesh] (beim Laden vorgebaut)
var _wand_blend: PackedFloat32Array = PackedFloat32Array()   # 0.0 = hoch, 1.0 = tief (weich per vorn_korn)
var _wand_halte: PackedFloat32Array = PackedFloat32Array()   # Rest-Haltezeit (s) bevor abgesenkte Wand wieder steigt
var _wand_mats: Array = []    # je Wand Array[ShaderMaterial] mit wand_weg-Uniform
var _waende_init := false
var _letzte_held_pos := Vector3.INF
var _letzter_blick := Vector3.INF
var _letztes_zur := Vector3.INF
static var _wand_blende_shader := {}   # Original-Shader-Hash -> abgeleiteter Shader mit wand_weg
const VERDECK_RADIUS_M := 3.0
const VERDECK_RADIUS_HYST_M := 3.5   # Spielraum gegen Rand-Flackern beim Laufen
const VERDECK_HALTE_S := 0.25        # Mindest-Haltezeit, bevor eine abgesenkte Wand wieder ansteigt
const VERDECK_BLENDE_S := 0.30       # weiche Blende wie gebiet.gd blende_gruppen (0,3 s)
const VERDECK_STRAHL_M := 25.0
const VERDECK_HOEHEN := [0.1, 0.35, 0.7, 1.05, 1.4, 1.75]
const VERDECK_BREITEN := [-0.35, 0.0, 0.35]
const VERDECK_BODEN_Y := 0.08
const VERDECK_BEWEG_EPS := 0.04
const VERDECK_BLICK_EPS := 0.005
const WAND_WEG_UNIFORM_ANKER := "uniform float weg = 0.0;"
const WAND_WEG_DITHER_ANKER := "if (!IN_SHADOW_PASS && v_vorn > 0.0 && vorn_korn(FRAGCOORD.xy) < v_vorn * v_vorn) discard;"
static var flamme_shader: Shader
const KERZE_WEIT := 2.0       # Lauf 6 (Lauf 1-5: Reichweite 1, Abfall 1)
const KERZE_ABFALL := 2.0
const SCHEIBE_TAG := 0.3      # Lauf 1-5: 0,85; Lauf 6: 0,45, Lauf 7 (gedreht noch die groesste helle Flaeche)
const SCHEIBE_TAG_TON := 0.5
const SICHTBAR_AB := 0.15     # 501: flamme.gdshader „oben = smoothstep(0, 0.3, h)“, halb sichtbar bei 15 % der Hoehe
const TUER_ANTEIL := 0.6      # Licht durch die offene Tuer (Lauf 7: scharfer heller Keil ueber Teppich und Boden)

static func baue(g: Node3D, info: Dictionary, netz: Node3D) -> Raumlicht:
	var r := Raumlicht.new()
	r.name = "Raumlicht"
	r.gebiet = g
	r.hoehle = bool(info.get("hoehle", false))
	for l in info.get("lichter", []): r.licht(l)
	for w in info.get("waende", []):
		var h := netz.find_child(String(w["hoch"]), true, false) as Node3D
		var t := netz.find_child(String(w["tief"]), true, false) as Node3D
		var s := netz.find_child(String(w["glas"]), true, false) as Node3D
		var n := Vector3(float(w["innen"][0]), 0, float(w["innen"][1]))
		var mit: Array = []   # geht mit der hohen Fassung: Kleinkram der Wand, Feuerloch des Kamins
		for k in ["klein", "herd"]:
			var x := netz.find_child(String(w.get(k, "-")), true, false) if w.has(k) else null
			if x: mit.append(x)
		r.waende.append([h, t, s, n, mit])
		if info.get("hoehle", false) and h is MeshInstance3D: r.schattenfels(h as MeshInstance3D)
		if s: r.sammle_scheiben(s)
	r.ohne_schatten(netz)
	if r.hoehle:
		r._baue_wand_netze()
		r._baue_wand_blende()
	return r

# K1-112: TriangleMeshes und AABBs aller hohen Hoehlenwaende schon beim Laden vorbauen (kein Ruckler im Lauf).
func _baue_wand_netze() -> void:
	_wand_netze.clear()
	for w: Array in waende:
		var mi := w[0] as MeshInstance3D
		if mi == null or mi.mesh == null:
			_wand_netze.append(null)
		else:
			var xf := mi.global_transform if mi.is_inside_tree() else mi.transform
			_wand_netze.append([xf * mi.get_aabb(), xf.affine_inverse(), mi.mesh.generate_triangle_mesh()])

# K1-112: Weiches Ausblenden der hohen Hoehlenwaende per vorn_korn-Raster (wie toon.gdshader Baeume).
# Das bestehende ShaderMaterial-Objekt bleibt erhalten, damit gebiet.gruppen (cut_on/next_pass) unveraendert greift.
func _baue_wand_blende() -> void:
	_wand_mats.clear()
	_wand_blend.resize(waende.size())
	_wand_blend.fill(0.0)
	_wand_halte.resize(waende.size())
	_wand_halte.fill(0.0)
	_waende_init = false
	for w: Array in waende:
		var mats: Array[ShaderMaterial] = []
		var mi := w[0] as MeshInstance3D
		if mi != null and mi.mesh != null:
			for s in mi.mesh.get_surface_count():
				var m := mi.get_surface_override_material(s) as ShaderMaterial
				if m == null or m.shader == null: continue
				var sh := m.shader as Shader
				var code := sh.code
				if code.contains("wand_weg"):
					m.set_shader_parameter("wand_weg", 0.0)
					mats.append(m)
					continue
				if not code.contains(WAND_WEG_UNIFORM_ANKER) or not code.contains(WAND_WEG_DITHER_ANKER):
					continue
				var key := code.hash()
				var neu_sh: Shader = _wand_blende_shader.get(key)
				if neu_sh == null:
					neu_sh = Shader.new()
					neu_sh.code = code.replace(
						WAND_WEG_UNIFORM_ANKER,
						WAND_WEG_UNIFORM_ANKER + "\nuniform float wand_weg = 0.0;"
					).replace(
						WAND_WEG_DITHER_ANKER,
						WAND_WEG_DITHER_ANKER + "\n\tif (!IN_SHADOW_PASS && wand_weg > 0.0 && vorn_korn(FRAGCOORD.xy) < wand_weg * wand_weg) discard;"
					)
					_wand_blende_shader[key] = neu_sh
				m.shader = neu_sh
				m.set_shader_parameter("wand_weg", 0.0)
				mats.append(m)
		_wand_mats.append(mats)

# 492 (Abgleich; Pruefer Lauf 2: weisse Wandflaechen ohne Quelle in Eingang, Teich, Westfluegel): die hohe Felswand ist vor dem Raum
# ausgeblendet (Kamera), dann warf sie keinen Schatten, und von hinten (einseitige Flaeche) nie: Licht des Ausgangs und der Fackeln
# fiel durch den Fels in Nachbarraeume. Jetzt wirft jede hohe Wand immer ihren Schatten, beidseitig, als eigene Schattenfassung
func schattenfels(h: MeshInstance3D) -> void:
	var sch := MeshInstance3D.new()
	sch.name = String(h.name) + "_Schatten"
	sch.mesh = h.mesh
	sch.transform = h.transform
	sch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var m := StandardMaterial3D.new()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	sch.material_override = m
	h.get_parent().add_child(sch)
	h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Kleinkram (raum.py Klein_…: Krug, Kerze, Buch) wirft keinen Schatten: Kamin und Fenster zeichnen den Raum sonst je Licht noch einmal
func ohne_schatten(n: Node) -> void:
	if n is MeshInstance3D and String(n.name).begins_with("Klein_"):
		(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): ohne_schatten(c)

static func gpos(p: Array) -> Vector3:
	return Vector3(float(p[0]), float(p[2]), -float(p[1]))

func licht(l: Dictionary) -> void:
	var art := String(l["art"])
	var ts := Karte.TS
	var _gi: Variant = gebiet.get("info") if gebiet != null else null
	var hoehle_ort: bool = _gi is Dictionary and bool((_gi as Dictionary).get("hoehle", false))
	if art == "kamin" or art == "kerze":
		var o := OmniLight3D.new()
		o.position = gpos(l["pos"])
		# Kerze: kraeftiger, Licht tief ueber dem Tisch, damit der Boden darum hell wird (Pruefer Lauf 2, 3: keine Inseln am Boden)
		# Pruefer Lauf 6: an der Wand hinter der Theke eine runde Scheibe mit hartem Rand (Ende der kurzen Reichweite): Kerzen jetzt
		# mit doppelter Reichweite und Abfall wie im Quadrat, bei 1 m gleich hell, am Rand nichts mehr
		o.omni_range = float(l.get("reich", 2.0)) * ts * (1.0 if art == "kamin" else KERZE_WEIT)
		var k := float(l.get("kraft", 0.6))
		var kraft := k * (3.2 if art == "kamin" else 4.0)
		o.light_energy = kraft
		o.light_color = Color(1.0, 0.56, 0.26) if art == "kamin" else Color(1.0, 0.72, 0.42)
		# Kerzen: Lichtinsel um den Tisch (Pruefer Lauf 1: keine Inseln), steiler abfallend als der Kamin
		o.omni_attenuation = 1.2 if art == "kamin" else KERZE_ABFALL   # Lauf 3: bei 1,9 und kurzer Reichweite kam kein Licht am Boden an
		o.shadow_enabled = art == "kamin" and Grafik.innen_schatten()   # 698: Niedrig ohne Innenschatten
		if art == "kamin": o.add_to_group("grafik_schatten")
		o.shadow_bias = 0.06
		if hoehle_ort: o.light_specular = 0.0     # K1-117: weich auslaufend wie Hoehlenlicht (toon.gdshader)
		add_child(o)
		feuer.append([o, kraft, randf() * 10.0])
		o.add_to_group("tuschelicht")   # 348.13b: Tusche nach dem Licht
		o.set_meta("reich", o.omni_range); o.set_meta("kraft", k); o.set_meta("art", art)
		var teile: Array = [o]
		for f in l.get("flammen", []):
			teile.append(flamme(gpos(f), 2.0 if art == "kamin" else 0.32, art == "kamin"))
		if l.has("wand"): an_wand[String(l["wand"])] = an_wand.get(String(l["wand"]), []) + teile
	elif art == "fackel" or art == "schein":
		# 492 Hoehle (alt MapLight CAVE): Fackel an der Wand FFB060, Leuchtpilz 60E8D8, Kristall B088FF; brennen und leuchten immer;
		# Fackel mit Schatten und Flamme, Pilz und Kristall nur ein schwacher Schein ohne Schatten
		var o := OmniLight3D.new()
		o.position = gpos(l["pos"])
		o.omni_range = float(l.get("reich", 2.0)) * ts
		var k := float(l.get("kraft", 0.6))
		var kraft := k * (2.6 if art == "fackel" else 1.4)   # 492 Abgleich (Pruefer Lauf 1: Kristalle schweben vor dunkler Wand): Schein heller
		o.light_energy = kraft
		o.light_color = Color(1.0, 0.69, 0.38) if art == "fackel" else Color.html(String(l.get("farbe", "FFFFFF")))
		o.omni_attenuation = 1.4 if art == "fackel" else 1.5
		o.shadow_enabled = art == "fackel" and Grafik.innen_schatten()   # 698: Niedrig ohne Innenschatten
		if art == "fackel": o.add_to_group("grafik_schatten")
		o.shadow_bias = 0.06
		if hoehle_ort: o.light_specular = 0.0     # K1-117: weich auslaufend wie Hoehlenlicht (toon.gdshader)
		add_child(o)
		if art == "schein":   # 492 (Abgleich, alt WorldScreen 2642): Pilze atmen langsam (0,65 + 0,35 sin t/0,9 s), Kristalle schneller und flacher
			var pilz := String(l.get("farbe", "")) == "60E8D8"
			schein.append([o, kraft, randf() * 10.0, 0.9 if pilz else 0.6, 0.35 if pilz else 0.2])
		if art == "fackel":
			feuer.append([o, kraft, randf() * 10.0])
			o.add_to_group("tuschelicht")
			o.set_meta("reich", o.omni_range); o.set_meta("kraft", k); o.set_meta("art", art)
		var teile: Array = [o]
		for f in l.get("flammen", []): teile.append(flamme(gpos(f), 1.2, false))   # 492 (Pruefer Lauf 1: Fackel nur ein roter Punkt): 0,75 -> 1,2
		if l.has("wand"): an_wand[String(l["wand"])] = an_wand.get(String(l["wand"]), []) + teile
	elif art == "tageslicht" or art == "tuer":
		var s := SpotLight3D.new()
		var von := gpos(l["pos"]); var zu := gpos(l["ziel"])
		add_child(s)
		s.look_at_from_position(von, zu, Vector3.UP)
		s.spot_range = von.distance_to(zu) * 1.8
		if l.has("reich"): s.spot_range = float(l["reich"]) * ts   # 492: alt EXIT 3,4 Kacheln, SKY 3,0 (MapLight)
		s.spot_angle = float(l.get("winkel", 30.0 if art == "tageslicht" else 26.0))
		s.spot_attenuation = float(l.get("abfall", 0.6))   # Höhleneingang eigener Wert (hoehle.py)
		# Pruefer Lauf 6: rosa Lichtkeil mit scharfer Kante auf dem roten Teppich: Rand des Kegels weicher, Schatten weicher
		s.spot_angle_attenuation = float(l.get("rand", 0.6 if art == "tageslicht" else 0.35))   # Lauf 7: gedreht durch die Tuer noch ein scharfer Keil
		s.shadow_blur = 2.5
		# Lauf 8: durch die Tuer warf die Oeffnung einen scharfen Keil (auch mit weichem Schatten): Tuerlicht ohne Schatten, nur weicher Kegel
		s.shadow_enabled = art == "tageslicht" and Grafik.innen_schatten()   # 698: Niedrig ohne Innenschatten
		if art == "tageslicht": s.add_to_group("grafik_schatten")
		s.shadow_bias = 0.05
		if hoehle_ort: s.light_specular = 0.0     # K1-117: weich auslaufend wie Hoehlenlicht (toon.gdshader)
		fenster.append([s, float(l.get("kraft", 0.55)) * (1.0 if art == "tageslicht" else TUER_ANTEIL), art == "tuer"])

func flamme(p: Vector3, gross: float, kamin: bool) -> Node3D:
	if flamme_shader == null: flamme_shader = load("res://shader/flamme.gdshader")
	var kern := Node3D.new()
	kern.scale = Vector3.ONE * gross
	add_child(kern)
	# wie held.gd Fackel (Runde 5b): Kern, Mantel, Zungen mit eigenem Takt; beim Kamin mehr Zungen nebeneinander
	var form := [[0.055, 0.24, 0.0, 0.0], [0.03, 0.14, 0.0, -0.04], [0.022, 0.15, 0.022, 0.05], [0.02, 0.13, -0.024, 0.04], [0.016, 0.11, 0.0, 0.07]]
	if kamin: form += [[0.04, 0.2, -0.05, -0.01], [0.04, 0.19, 0.05, -0.01], [0.025, 0.13, -0.08, -0.03], [0.025, 0.12, 0.08, -0.03]]
	# Fuss der Flamme auf Docht oder Scheit: der tiefste sichtbare Punkt (flamme.gdshader blendet unten aus, sichtbar ab SICHTBAR_AB
	# der Hoehe) liegt auf p. 501 (Chef 03.11., 07:26, Schaenke: „das scheint ja irgendwie zu schweben“): vorher p + 0,1 × Groesse,
	# im Kamin begann die Flamme 8 cm ueber den Scheiten (Test kamin_501)
	var tief := 0.0
	for f_ in form: tief = minf(tief, float(f_[3]) - float(f_[1]) * (0.5 - SICHTBAR_AB))
	kern.position = p - Vector3(0, tief * gross, 0)
	for k in form.size() + 1:
		var mi := MeshInstance3D.new()
		var m := ShaderMaterial.new()
		m.shader = flamme_shader
		m.render_priority = 100
		if k < form.size():
			var fm := SphereMesh.new()
			fm.radius = form[k][0]; fm.height = form[k][1]
			fm.radial_segments = 10; fm.rings = 8
			mi.mesh = fm
			m.set_shader_parameter("hoehe", fm.height)
			m.set_shader_parameter("saat", 2.3 * k + p.x * 7.0)
			if k == 1: m.set_shader_parameter("aussen", Color(1.0, 0.7, 0.25))
			m.set_shader_parameter("kraft", 0.75 if k < 2 else 0.6)
			mi.position = Vector3(form[k][2], form[k][3], 0.01 * (k - 3) if k >= 2 else 0.0)
		else:
			var qm := QuadMesh.new()
			qm.size = Vector2(0.7, 0.7)
			mi.mesh = qm
			m.set_shader_parameter("glanz", 1.0)
			m.set_shader_parameter("kraft", 0.5 if kamin else 0.55)
			mi.position = Vector3(0, 0.08, 0)
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kern.add_child(mi)
	flammen.append([kern, p.x * 3.0 + p.z])
	return kern

func sammle_scheiben(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i) as ShaderMaterial
			if m: scheiben.append(m)
	for c in n.get_children(): sammle_scheiben(c)

func nacht(k: float) -> void:
	nacht_k = k
	for f in fenster:
		var s: SpotLight3D = f[0]
		var tag := 1.0 - k
		# MapLight WINDOW/DOOR: Tageslicht nur am Tag (grau-weiss); nachts Mond kuehl und schwach (MOON_RGB, 0,5)
		s.light_energy = f[1] * (5.0 * tag + 2.0 * k)
		s.light_color = Color(1.0, 0.95, 0.86).lerp(Color(0.64, 0.71, 0.9), k)   # Lauf 6: blaeuliches Weiss auf Rot las sich rosa
		s.visible = s.light_energy > 0.02
	# Pruefer Lauf 6: gedreht die Fenster fast reines Weiss (hellster Fleck im Bild), nachts im Tempel cremefarben (Altarlicht auf dem
	# hellen Glas): tags gedaempft, nachts das Glas selbst dunkel, nur ein schwacher blauer Schein
	for m in scheiben:
		m.set_shader_parameter("glow", SCHEIBE_TAG * (1.0 - k) + 0.3 * k)
		m.set_shader_parameter("glow_col", Color(0.8, 0.84, 0.9).lerp(Color(0.2, 0.26, 0.45), k))
		var t := lerpf(SCHEIBE_TAG_TON, 0.15, k)
		m.set_shader_parameter("toenung", Vector3(t, t, t))

func _process(dt: float) -> void:
	zeit += dt
	for f in feuer:
		var o: OmniLight3D = f[0]
		var t: float = zeit + f[2]
		o.light_energy = f[1] * (0.86 + 0.09 * sin(t * 13.0) * sin(t * 5.3) + 0.05 * sin(t * 29.0))
	for f in schein:
		(f[0] as OmniLight3D).light_energy = f[1] * (1.0 - f[4] + f[4] * sin((zeit + f[2]) / f[3]))
	for f in flammen:
		var kern: Node3D = f[0]
		var innen := kern.get_child(1) as Node3D
		innen.scale = Vector3.ONE * (0.85 + 0.2 * sin(zeit * 17.0 + f[1]))
	var kam := get_viewport().get_camera_3d()
	if kam == null: return
	aktualisiere_waende(kam, dt)

# K1-112: Hoehlenwaende (auch innere Trennwaende), die zwischen Kamera und Held oder begehbarem Boden
# bis 3 m um ihn herum auf derselben Raumseite stehen, blenden weich auf ihre niedrige Brüstung (_tief) ab
# (mit Hysterese 3,0/3,5 m und Haltezeit). Wandlichter (Light3D in an_wand), der beidseitige Schattenwerfer
# (schattenfels) und der Nebel (nebel.gdshader) bleiben an bzw. unberuehrt.
func aktualisiere_waende(kam: Camera3D, dt := 0.0) -> void:
	var blick := -kam.global_basis.z
	blick.y = 0.0
	if blick.length() < 0.01: return
	blick = blick.normalized()
	if not hoehle:
		for w in waende:
			# Innenseite zur Kamera (die Wand steht hinter dem Raum): hoch; davor: tief
			var hoch: bool = (w[3] as Vector3).dot(blick) < 0.3
			if w[0]: (w[0] as Node3D).visible = hoch
			if w[1]: (w[1] as Node3D).visible = not hoch
			if w[2]: (w[2] as Node3D).visible = hoch
			for x in w[4]: (x as Node3D).visible = hoch   # Kleinkram der Wand, Feuerloch
			if w[0]:
				for t in an_wand.get(String((w[0] as Node3D).name), []): (t as Node3D).visible = hoch
		return
	_aktualisiere_verdeckt(kam, blick)
	if _wand_blend.size() != waende.size():
		_wand_blend.resize(waende.size())
		_wand_blend.fill(0.0)
	if _wand_halte.size() != waende.size():
		_wand_halte.resize(waende.size())
		_wand_halte.fill(0.0)
	var erster := not _waende_init
	_waende_init = true
	var schritt: float = dt / VERDECK_BLENDE_S if dt > 0.0 else 1.0
	for i in waende.size():
		var w: Array = waende[i]
		# Innenseite zur Kamera (die Wand steht hinter dem Raum): hoch; davor oder den Helden/3-m-Boden verdeckend: tief
		var hinter_raum: bool = (w[3] as Vector3).dot(blick) < 0.3
		var soll_hoch: bool = hinter_raum and not (i < _verdeckt.size() and _verdeckt[i])
		var weg_alt: float = _wand_blend[i]
		var weg: float = weg_alt
		if erster:
			weg = 0.0 if soll_hoch else 1.0
			_wand_halte[i] = 0.0 if soll_hoch else VERDECK_HALTE_S
		elif not soll_hoch:
			_wand_halte[i] = VERDECK_HALTE_S
			weg = move_toward(weg, 1.0, schritt)
		elif _wand_halte[i] > 0.0:
			_wand_halte[i] = maxf(0.0, _wand_halte[i] - maxf(dt, 0.0))
		else:
			weg = move_toward(weg, 0.0, schritt)
		_wand_blend[i] = weg
		if (erster or weg != weg_alt) and i < _wand_mats.size():
			for m: ShaderMaterial in _wand_mats[i]:
				m.set_shader_parameter("wand_weg", weg)
		var hoch_sicht: bool = weg < 0.999
		var tief_sicht: bool = weg > 0.001
		var deko_sicht: bool = weg < 0.5
		if w[0]: (w[0] as Node3D).visible = hoch_sicht
		if w[1]: (w[1] as Node3D).visible = tief_sicht
		if w[2]: (w[2] as Node3D).visible = deko_sicht
		for x in w[4]: (x as Node3D).visible = deko_sicht   # Kleinkram der Wand, Feuerloch
		if w[0]:
			for t in an_wand.get(String((w[0] as Node3D).name), []):
				if t is Light3D:
					(t as Node3D).visible = true   # Raumlicht bleibt an, auch wenn die Wand weicht
				else:
					(t as Node3D).visible = hinter_raum   # Wandfackel-Halter und Flamme bleiben von vorn tipp- und sichtbar (spiel.gd wandfackel_bei)

func _aktualisiere_verdeckt(kam: Camera3D, blick: Vector3) -> void:
	if _verdeckt.size() != waende.size():
		_verdeckt.resize(waende.size())
		_verdeckt.fill(false)
	var held_node := gebiet.get("held") as Node3D if gebiet != null else null
	var k := gebiet.get("karte") as Karte if gebiet != null else null
	if held_node == null or not is_instance_valid(held_node) or k == null:
		_verdeckt.fill(false)
		_letzte_held_pos = Vector3.INF
		return
	var hp := held_node.global_position
	var zur := kam.global_basis.z.normalized()
	if _letzte_held_pos != Vector3.INF and hp.distance_to(_letzte_held_pos) < VERDECK_BEWEG_EPS and blick.distance_to(_letzter_blick) < VERDECK_BLICK_EPS and zur.distance_to(_letztes_zur) < VERDECK_BLICK_EPS:
		return
	_letzte_held_pos = hp
	_letzter_blick = blick
	_letztes_zur = zur
	if _wand_netze.size() != waende.size():
		_baue_wand_netze()
	var quer := kam.global_basis.x.normalized()
	var ortho := kam.projection == Camera3D.PROJECTION_ORTHOGONAL
	var strahlen_ein: Array = []
	var strahlen_aus: Array = []
	var box_ein := AABB()
	var box_ein_init := false
	var box_aus := AABB()
	var box_aus_init := false
	for h: float in VERDECK_HOEHEN:
		for s: float in VERDECK_BREITEN:
			var von: Vector3 = hp + Vector3(0.0, h, 0.0) + quer * s
			var r_dir := zur if ortho else (kam.global_position - von).normalized()
			var bis: Vector3 = von + r_dir * VERDECK_STRAHL_M
			strahlen_ein.append([von, bis, hp])
			if not box_ein_init:
				box_ein = AABB(von, Vector3.ZERO).expand(bis)
				box_ein_init = true
			else:
				box_ein = box_ein.expand(von).expand(bis)
	var hk := k.pos_kachel(hp)
	var rk := int(ceilf(VERDECK_RADIUS_HYST_M / Karte.TS))
	for dy in range(-rk, rk + 1):
		for dx in range(-rk, rk + 1):
			var kt := hk + Vector2i(dx, dy)
			if not k.begehbar(kt): continue
			var bp := k.kachel_pos(kt)
			var dist := Vector2(bp.x - hp.x, bp.z - hp.z).length()
			if dist > VERDECK_RADIUS_HYST_M: continue
			if not _freie_raumlinie(k, hk, kt): continue
			var bvon := bp + Vector3(0.0, VERDECK_BODEN_Y, 0.0)
			var b_dir := zur if ortho else (kam.global_position - bvon).normalized()
			var bbis: Vector3 = bvon + b_dir * VERDECK_STRAHL_M
			if dist <= VERDECK_RADIUS_M:
				strahlen_ein.append([bvon, bbis, bp])
				box_ein = box_ein.expand(bvon).expand(bbis)
			else:
				strahlen_aus.append([bvon, bbis, bp])
				if not box_aus_init:
					box_aus = AABB(bvon, Vector3.ZERO).expand(bbis)
					box_aus_init = true
				else:
					box_aus = box_aus.expand(bvon).expand(bbis)
	for i in waende.size():
		var w: Array = waende[i]
		if (w[3] as Vector3).dot(blick) >= 0.3 or _wand_netze[i] == null:
			_verdeckt[i] = false
			continue
		var cache: Array = _wand_netze[i]
		var box: AABB = cache[0]
		var xf_inv: Transform3D = cache[1]
		var tmesh := cache[2] as TriangleMesh
		if tmesh == null:
			_verdeckt[i] = false
			continue
		var hit := false
		# Chef 30.12., 23:21 („darf nur ausblenden, wenn ich auf der anderen Seite“ bin; „nicht von innen nach außen“): steht der Held dicht
		# vor der Wand, stecken seine aeusseren Strahlen in ihren Buckeln. Was auf ihrer Raumseite steht (Koerpermitte, Bodenkachel), verdeckt sie nicht
		var innen := w[3] as Vector3
		var kante := roundf((box.get_center().dot(innen) + absf(box.size.dot(innen)) * 0.5) / Karte.TS) * Karte.TS   # Felskante: Kachelgrenze, ohne die Buckel davor
		if box_ein_init and box.intersects(box_ein):
			for st: Array in strahlen_ein:
				var von: Vector3 = st[0]
				var bis: Vector3 = st[1]
				if (st[2] as Vector3).dot(innen) > kante: continue
				if box.intersects_segment(von, bis) == null: continue
				if not tmesh.intersect_segment(xf_inv * von, xf_inv * bis).is_empty():
					hit = true
					break
		# Hysterese: bereits abgesenkte Wand bleibt abgesenkt, bis auch die Randzone (3,0..3,5 m) frei ist
		if not hit and _verdeckt[i] and box_aus_init and box.intersects(box_aus):
			for st: Array in strahlen_aus:
				var von: Vector3 = st[0]
				var bis: Vector3 = st[1]
				if (st[2] as Vector3).dot(innen) > kante: continue
				if box.intersects_segment(von, bis) == null: continue
				if not tmesh.intersect_segment(xf_inv * von, xf_inv * bis).is_empty():
					hit = true
					break
		_verdeckt[i] = hit

# Prueft per Bresenham, ob keine Hoehlenfels-Kachel zwischen a und b liegt (Nachbarraeume hinter Mauern bleiben unberuehrt).
static func _freie_raumlinie(k: Karte, a: Vector2i, b: Vector2i) -> bool:
	var x := a.x; var y := a.y
	var dx := absi(b.x - a.x); var dy := -absi(b.y - a.y)
	var sx := 1 if a.x < b.x else -1
	var sy := 1 if a.y < b.y else -1
	var err := dx + dy
	while true:
		if x == b.x and y == b.y: return true
		if (x != a.x or y != a.y):
			var nm := String(k.kacheln.get(k.zeichen(Vector2i(x, y)), {}).get("name", ""))
			if nm in Nebel.HOEHLENFELS: return false
		var e2 := 2 * err
		if e2 >= dy: err += dy; x += sx
		if e2 <= dx: err += dx; y += sy
	return true
