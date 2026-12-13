# Raum und Flucht Schritt 3, Film zur Vorlage (kein Test): Probekampf am Kampfort PLATZ (ORT=hoehle für die Höhle) aus der
# Spielkamera. Auf dem Boden liegen die Daten der Ebene (regeln/kampforte.json): Wand dunkelrot, Ausgang grün, Hindernis orange.
# Nach dem ersten Zug der Gruppe fliehen die Gegner (Ansage der Flucht wie im Spiel gesetzt, mars.gd _fort): die Ebene rechnet den
# Weg zum Ausgang (weiß eingezeichnet), das Bild läuft ihn. STELLE= stellt Figuren um. OHNE_LINIEN=1: derselbe Ablauf ohne Linien (so sieht es im Spiel aus).
# Aufruf im Ordner godot (Renderer wie am Handy):
#   PLATZ=teich xvfb-run -a ~/godot/godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#     --fixed-fps 30 --write-movie x.avi -s res://tests/film_weg_raum.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")
const Ebene = preload("res://regeln/ebene.gd")

var schild: Label
var linien := OS.get_environment("OHNE_LINIEN") == ""


func _initialize() -> void:
	_lauf.call_deferred()


func _warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame


func _band(kf: Node3D, a: Vector2, b: Vector2, farbe: Color, breit := 0.07, hoch := 0.04) -> void:
	if a.distance_to(b) < 0.01:
		return
	var mi := MeshInstance3D.new()
	var im := ImmediateMesh.new()
	var q := (b - a).normalized().orthogonal() * breit * 0.5
	var ecken := [a - q, a + q, b + q, b - q]
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in [0, 1, 2, 0, 2, 3, 0, 2, 1, 0, 3, 2]:
		var w: Vector3 = kf.ebene_welt(ecken[i])
		im.surface_add_vertex(Vector3(w.x, hoch, w.z))
	im.surface_end()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = farbe
	mi.mesh = im
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kf.add_child(mi)


func _daten_zeichnen(kf: Node3D, e: Ebene) -> void:
	for i in e.rand.size():
		_band(kf, e.rand[i], e.rand[(i + 1) % e.rand.size()], Color(0.2, 0.9, 0.3) if e.ist_ausgang(i) else Color(0.55, 0.08, 0.08))
	for h: Dictionary in e.hindernisse:
		var v := PackedVector2Array()
		if h.has("vieleck"):
			v = h["vieleck"]
		else:
			for i in 16:
				v.append(h["p"] + Vector2.from_angle(TAU * i / 16.0) * float(h["r"]))
		for i in v.size():
			_band(kf, v[i], v[(i + 1) % v.size()], Color(1.0, 0.55, 0.1))


func _lauf() -> void:
	root.size = Vector2i(540, 1170)
	var deck := CanvasLayer.new()
	deck.layer = 100
	schild = Label.new()
	schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	schild.offset_top = 36.0
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	schild.add_theme_font_size_override("font_size", 22)
	schild.add_theme_color_override("font_outline_color", Color.BLACK)
	schild.add_theme_constant_override("outline_size", 8)
	deck.add_child(schild)
	root.add_child(deck)
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.ohne_soeldner = OS.get_environment("SOELDNER") == ""     # SOELDNER=1: mit Gefährtin
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("FILMWEG FEHLER: kein Kampf")
		quit(1)
		return
	if not Signatur.wache(kf, self, "Film Weg"):
		quit(1)
		return
	kf.ui.visible = false
	while kf.verhuellt:
		await process_frame
	var e: Ebene = kf.mars._ebene()
	# STELLE="hero=-1.5,-3.6;wolf1=3,-1": Figuren vor dem Kampf umstellen (Meter der Ebene), damit ein Hindernis im Weg liegt
	for teil: String in OS.get_environment("STELLE").split(";", false):
		var kv := teil.split("=")
		var xy := kv[1].split_floats(",")
		var q := Vector2(xy[0], xy[1])
		var fig: Variant = kf.figures[kv[0]]
		kf.mars.arena_punkte[kv[0]] = q
		for f: Variant in e.figuren:
			if f.id == kv[0]:
				f.p = q
		var w: Vector3 = kf.ebene_welt(q)
		fig.snap_to(Vector3(w.x, fig.position.y, w.z))
		fig.home = fig.position
	for f: Variant in e.figuren:
		print("FILMWEG steht %s %s" % [f.id, f.p])
	# WEG="hero>wolf1": den Weg der Ebene von der einen zur anderen Figur ausgeben und (mit Linien) hell einzeichnen
	var wv := OS.get_environment("WEG").split(">", false)
	if wv.size() == 2:
		var fa: Variant = null
		var fb: Variant = null
		for f: Variant in e.figuren:
			if f.id == wv[0]:
				fa = f
			if f.id == wv[1]:
				fb = f
		var weg := e.weg_zum(fa, fb.p, [fb])
		print("FILMWEG Weg %s: %s" % [OS.get_environment("WEG"), weg])
		if linien:
			var vor: Vector2 = fa.p
			for q: Vector2 in weg:
				_band(kf, vor, q, Color(1.0, 1.0, 0.6), 0.05, 0.06)
				vor = q
	schild.text = "%s%s" % [e.ort, "\nWand dunkelrot, Ausgang grün, Hindernis orange" if linien else ""]
	if linien:
		_daten_zeichnen(kf, e)
	print("FILMWEG Ort %s, Rand %d Ecken, %d Ausgänge, %d Hindernisse" % [e.ort, e.rand.size(), e.ausgaenge.size(), e.hindernisse.size()])
	await _warte(2.0)
	# Flucht ansagen wie im Spiel: jeder Gegner flieht in seinem nächsten Zug (mars.gd _fort ruft die Ebene)
	var m: Variant = kf.mars
	for x: Variant in m.all:
		if x.side == "FOES" and x.standing():
			m.flucht_grund[x.id] = "allein"
			m.intents[x.id] = [m.I_FLEE, []]
	var gezeichnet := {}
	var t0 := Engine.get_process_frames()
	var ruhe := 0     # Bilder, seit der Kampf entschieden ist und das Bild nichts mehr spielt
	while Engine.get_process_frames() - t0 < 30 * 45 and ruhe < 30 * 5:
		await process_frame
		ruhe = ruhe + 1 if m.outcome != "ONGOING" and not kf.playing and kf.beats.is_empty() else 0
		if not kf.busy and not kf.playing and kf.beats.is_empty() and m.outcome == "ONGOING":
			m.set_autopilot(true)
			if m.pilot_next():
				kf.go_on()
			else:
				kf.order(["wait"])
		for id: String in kf.flucht_pfad:
			if not gezeichnet.has(id):
				gezeichnet[id] = true
				var pts: Array = kf.flucht_pfad[id]
				print("FILMWEG %s flieht über %d Punkte" % [id, pts.size()])
				if linien:
					var a: Vector2 = kf._arena(kf.figures[id].position)
					for q: Vector3 in pts:
						var b: Vector2 = kf._arena(q)
						_band(kf, a, b, Color.WHITE, 0.05, 0.06)
						a = b
	print("FILMWEG Ausgang %s, geflohen %s, Sackgasse %s" % [m.outcome, m.all.filter(func(x: Variant) -> bool: return x.fled).map(func(x: Variant) -> String: return x.id), e.kein_ausweg.keys()])
	quit(0)
