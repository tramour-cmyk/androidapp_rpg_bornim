# Dortmund 15.12. (Chef 20:18, 21:46 „96 ja. 97 ja.“): Bild des Kampfberichts beim Durchbruch, nach film_durchbruch_5a.gd;
# legt BILD= (Vorgabe /tmp/durchbruch) -spiel.png (Kampf mit Bericht) und -bericht.png (ganzer Bericht) ab. Kein Test.
# (5a) Durchbruch, Film zur Vorlage (kein Test): Probekampf Wolfsrudel am Kampfort PLATZ; die Wölfe stehen im Kreis um den Helden
# (Kopf zu ihm, kein Weg hinaus). Der Held flieht: die Ebene plant den Durchbruch (ebene.gd flucht_plan), die Sperrer schlagen frei,
# werden beiseitegestoßen, der Held läuft den Weg hinaus; unterwegs schlägt frei, wer in Reichweite kommt. SAAT= wählt den Würfel.
# OHNE_LINIEN=1: ohne Linien. Aufruf im Ordner godot wie film_weg_raum.gd, Skript res://tests/film_durchbruch_5a.gd
extends SceneTree

const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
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
	if OS.get_environment("KAMPFKAMERA") == "":     # der Film stellt den Zoom selbst (base_size); die Kampfkamera (Martin) sonst doppelt
		OS.set_environment("KAMPFKAMERA", "aus")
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
	p._start(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 7)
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
	while kf.verhuellt:
		await process_frame
	var e: Ebene = kf.mars._ebene()
	var m: Variant = kf.mars
	var held: Variant = null
	for x: Variant in m.all:
		if x.side == "PARTY" and x.hero != null:
			held = x
	# Wölfe im Kreis um den Helden: Abstand Mitte zu Mitte so, dass der Kopf 0,1 m vor ihm steht; Blick zu ihm
	var hp: Vector2 = m.arena_punkte.get(held.id, Vector2.ZERO)
	var wolfe: Array = m.all.filter(func(x: Variant) -> bool: return x.side == "FOES")
	var drehung := float(OS.get_environment("DREHUNG")) if OS.get_environment("DREHUNG") != "" else 0.0
	for i in wolfe.size():
		var w: Variant = wolfe[i]
		var fe: Variant = e.finde(w.id)
		var hf: Variant = e.finde(held.id)
		var luft := float(OS.get_environment("LUFT")) if OS.get_environment("LUFT") != "" else 0.02
		var ab := float(hf.k["r"]) + float(fe.k["r"]) + luft + float(fe.k["vorn"]) - float(fe.k["r"])
		print("FILMDB %s k %s, Held k %s" % [w.id, fe.k, hf.k])
		var u := Vector2.from_angle(deg_to_rad(drehung) + TAU * i / float(wolfe.size()))
		var q: Vector2 = (Ebene.kapsel(hf)[0] as Vector2) + u * ab
		m.arena_punkte[w.id] = q
		e.blicke[w.id] = (-u).angle()
		fe.blick = (-u).angle()
		fe.p = q
		var fig: Variant = kf.figures[w.id]
		var wp: Vector3 = kf.ebene_welt(q)
		fig.snap_to(Vector3(wp.x, fig.position.y, wp.z))
		fig.home = fig.position
		# von Hand gestellt: auch der Rumpf zum Blick der Ebene (sonst stand er, wie ihn die Aufstellung gedreht hatte, Chef 14.12., 14:57)
		if fig.tween != null and fig.tween.is_running():     # die Drehung der Aufstellung endet hier
			fig.tween.kill()
		fig.gang = ""
		fig.rotation.y = kf.ebene_yaw(fe.blick)
		fig.ebene_blick = fig.rotation.y
	e._sync()
	for f: Variant in e.figuren:
		print("FILMDB nach sync %s p %s blick %.2f kapsel %s" % [f.id, f.p, f.blick, Ebene.kapsel(f)])
	print("FILMDB weg_hinaus ", e.weg_hinaus(e.finde(held.id)))
	# BEFREIEN=x,y: statt zu fliehen tippt der Held diesen Platz (Befreien, Chef 14.12., 14:20)
	var bf := OS.get_environment("BEFREIEN").split(",")
	var hin := Vector2(float(bf[0]), float(bf[1])) if bf.size() == 2 else Vector2.INF
	var plan: Dictionary = m.flucht_vorschau(held) if hin == Vector2.INF else m.befreien_vorschau(held, hin)
	print("FILMDB Plan frei %s, möglich %s, Sperrer %s, Chance %d, Freischläger %s" % [plan["frei"], plan["moeglich"], plan["sperrer"], int(plan["chance"]), plan["schlaeger"]])
	schild.text = "Durchbruch %d %%" % int(plan["chance"])
	# (Sokrates 14.12., 15:45 „Kamera zu weit … Wölfe und Beine sichtbar“): Spielkamera herangezogen wie film_sturz_438a, Mitte zwischen
	# Held und Ziel (ZOOM=, Vorgabe 2); der Ring der Oberfläche bleibt aus (sie ist verborgen und zeichnet ihn nicht neu, er stand fest)
	var cam: Camera3D = kf.cam
	var vs: Vector2 = root.get_visible_rect().size
	var zoom := float(OS.get_environment("ZOOM")) if OS.get_environment("ZOOM") != "" else 2.0
	var hfig: Variant = kf.figures[held.id]
	var fuss := cam.unproject_position(hfig.global_position)
	var ziel_w: Vector3 = kf.ebene_welt(hin) if hin != Vector2.INF else hfig.global_position
	var c := (fuss + cam.unproject_position(Vector3(ziel_w.x, hfig.global_position.y, ziel_w.z))) * 0.5 - Vector2(0.0, vs.y * 0.04)
	var per: float = kf.base_size / vs.y
	cam.size = kf.base_size / zoom
	cam.frustum_offset = Vector2(kf.base_off.x + (c.x - vs.x / 2.0) * per, kf.base_off.y - (c.y - vs.y / 2.0) * per)
	kf.base_size = cam.size
	kf.base_off = cam.frustum_offset
	if linien:
		_daten_zeichnen(kf, e)
		var vor: Vector2 = hp
		for s: Dictionary in plan["schritte"]:
			_band(kf, vor, s["p"], Color(1.0, 1.0, 0.6), 0.05, 0.06)
			vor = s["p"]
	await _warte(1.5)
	var t0 := Engine.get_process_frames()
	var ruhe := 0
	var geflohen := false
	while Engine.get_process_frames() - t0 < 30 * 30 and ruhe < 30 * 4:
		await process_frame
		# (Chef 14.12., 16:51 „6 oder 7 Sekunden … sieht man einfach die Wölfe da stehen“): die Flucht endet, sobald der Held hinaus ist
		if geflohen and hin == Vector2.INF and m.outcome == "FLED" and not hfig.visible:
			break
		ruhe = ruhe + 1 if m.outcome != "ONGOING" and not kf.playing and kf.beats.is_empty() else 0
		if not kf.busy and not kf.playing and kf.beats.is_empty() and m.outcome == "ONGOING":
			if m.pilot_next():
				kf.go_on()
			elif m.current() == held and geflohen:     # misslungen: wieder am Zug, das Bild zeigt den Bericht bis hier
				break
			elif m.current() == held and not geflohen:
				geflohen = true
				print("FILMDB Held flieht" if hin == Vector2.INF else "FILMDB Held befreit sich")
				if hin == Vector2.INF:
					kf.order(["flee"])
				else:
					kf.order(["KERBE", {"tun": Kerbe.WARTEN, "hin": hin}])
			else:
				kf.order(["wait"])
	await _warte(float(OS.get_environment("NACHLAUF")) if OS.get_environment("NACHLAUF") != "" else (4.0 if hin != Vector2.INF else 0.5))     # der Held läuft hinaus
	var bild := OS.get_environment("BILD") if OS.get_environment("BILD") != "" else "/tmp/durchbruch"
	schild.text = ""
	await _warte(0.5)
	root.get_texture().get_image().save_png(bild + "-spiel.png")
	kf.ui._show_full_log(true)
	await _warte(0.5)
	root.get_texture().get_image().save_png(bild + "-bericht.png")
	print("BILD Bericht:\n", "\n".join(kf.ui.lines))
	print("FILMDB Ende %s, freigeschlagen %s, Held bei %s" % [m.outcome, m.freigeschlagen.keys(), Arena.punkt(m, held)])
	quit(0)
