# 2091 (Frage Kampf 1627, Sokrates 29.11., 20:17 „A“): Film je Art (GEGNER=GOBLINS,SCOUTS,SHAMANS,KOBOLDS wie probe.gd FOES): der
# Kämpfer geht heran und trifft einen Gegner (Figur.strike, beim Aufschlag Figur.hurt wie kampfort.gd); der Getroffene zuckt mit
# „Treffer“ zurück. Kamera von der Seite des Gegners, für alle Arten im selben Abstand (wahre Größe), der Gegner mittig; die übrigen
# Figuren sind aus. Beschriftet mit Art, Kit und COMMIT. Zum Schneiden druckt er je Art „Film 2091 … Aufschlag Bild c“.
# BILDER=<ordner>: dazu je Art ein Bild im Ruck (0,08 s nach dem Aufschlag), Name 2091-<art>.png (alt gegen neu: einmal mit den
# Modellen von main, einmal mit den neuen).
# Aufruf (Film): PROBE=2091 xvfb-run godot --path godot --rendering-driver vulkan --rendering-method mobile --resolution 540x1170
#   --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_treffer_2091.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")
const BLENDE_BILDER := 6
const ABSTAND_M := 4.5     # Kamera zum Gegner, für alle Arten gleich (wahre Größe); 3,6 m zeigte im Hochformat nur ±0,6 m (G1, s. u.)

var schwarz: ColorRect
var lb: Label
var lz: Label
var fehler := 0
var bilder := OS.get_environment("BILDER")
var commit := OS.get_environment("COMMIT")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var deck := CanvasLayer.new()
	deck.layer = 128
	schwarz = ColorRect.new()
	schwarz.color = Color.BLACK
	schwarz.set_anchors_preset(Control.PRESET_FULL_RECT)
	schwarz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deck.add_child(schwarz)
	root.add_child(deck)
	var cl := CanvasLayer.new()
	cl.layer = 10
	root.add_child(cl)
	var vs: Vector2 = root.get_visible_rect().size
	lb = _label(cl, Vector2(vs.x * 0.04, vs.y * 0.03), int(vs.x / 19.0), Color(0.95, 0.82, 0.45))
	lz = _label(cl, Vector2(vs.x * 0.04, vs.y * 0.075), int(vs.x / 28.0), Color(0.92, 0.88, 0.80))
	var liste := OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "GOBLINS,SCOUTS,SHAMANS,KOBOLDS"
	for g in liste.split(","):
		await _treffer(g.strip_edges())
	print("Film 2091 %s" % ("fertig" if fehler == 0 else "%d Fehler" % fehler))
	quit(1 if fehler > 0 else 0)


func _label(cl: CanvasLayer, pos: Vector2, fs: int, farbe: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", farbe)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", maxi(fs / 6, 3))
	cl.add_child(l)
	return l


func _blende(ziel: float) -> void:
	var von := schwarz.color.a
	for i in BLENDE_BILDER:
		await process_frame
		schwarz.color.a = lerpf(von, ziel, float(i + 1) / BLENDE_BILDER)


func _treffer(g: String) -> void:
	if not Probe.FOES.has(g):
		print("FEHLER 2091: Gegner %s fehlt in probe.gd FOES" % g)
		fehler += 1
		return
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = g
	root.add_child(p)
	await process_frame
	p._start(5)
	for i in 12:
		await process_frame
	var kf = p.fight
	if kf == null:
		print("FEHLER 2091: kein Kampfort für %s" % g)
		fehler += 1
		return
	if kf.ui != null:
		kf.ui.visible = false
	var held = kf.figures.get("hero")
	var gob = null
	for id in kf.figures:
		if kf.figures[id].fighter.monster != null and gob == null:
			gob = kf.figures[id]
	if held == null or gob == null:
		print("FEHLER 2091: Held oder Gegner fehlt (%s)" % g)
		fehler += 1
		return
	for id in kf.figures:
		var f = kf.figures[id]
		if f != held and f != gob:
			f.visible = false     # nur Held und Getroffener (Prüfgegenstand)
	var modell := String(gob._model_path()).get_file().get_basename()     # <art>-<kit>
	if not gob.anim or not gob.anim.has_animation("Treffer"):
		print("Film 2091 %s: %s ohne Treffer (alt)" % [g, modell])
	var cam := Camera3D.new()
	kf.add_child(cam)
	cam.fov = 40.0
	cam.make_current()
	# von der Seite des Gegners (quer zu seinem Blick zum Helden), leicht von oben, der Gegner mittig, für alle Arten gleich weit weg
	var zu: Vector3 = held.position - gob.position
	zu.y = 0.0
	var quer := zu.normalized().cross(Vector3.UP)
	# G1: bei 3,6 m schnitt mit 0,25 m zum Helden hin der linke Rand Schamane und Kobold im Ruck ab (Lauf 46419381416), mittig der
	# rechte Rand Kopf und Schild des Goblins in der Lauer (Lauf 46435232569); bei 4,5 m sind es ±0,76 m, 0,15 m zum Helden hin
	var ziel: Vector3 = gob.position + zu.normalized() * 0.15 + Vector3(0, 0.55, 0)
	cam.position = ziel + quer * ABSTAND_M * cos(deg_to_rad(12.0)) + Vector3(0, ABSTAND_M * sin(deg_to_rad(12.0)), 0)
	cam.look_at(ziel)
	kf.ink_ziel = ziel
	await process_frame
	if not Signatur.wache(kf, self, "Film 2091 " + g):
		return
	var art_de := String(gob.fighter.monster.de)
	lb.text = "2091 · %s, Kit %s" % [art_de, modell.get_slice("-", 1)]
	lz.text = "Treffer des Helden · %s" % (commit if commit != "" else "ohne Commit")
	await _blende(0.0)
	await create_timer(0.3).timeout
	var e := {"spell": null, "roll": ["BRS", 0, 0, 0, true, 0, 0, false]}
	var ab := Engine.get_process_frames()
	var becken0 := _becken(gob)
	var ms: int = held.strike(gob, e)
	var lands := int(ms * 0.42)
	gob.hurt(lands, false, false, "nah")
	# Aufschlag = das Bild, in dem „Treffer“ beginnt (die Zeitgeber laufen mit dem Tempo des Kampforts, nicht mit den Bildern)
	var auf := -1
	var erwartet := ab + int(lands * 30 / 1000.0 / maxf(Engine.time_scale, 0.01))
	var ohne: bool = not gob.anim or not gob.anim.has_animation("Treffer")
	while Engine.get_process_frames() < ab + 30 * 20:
		await process_frame
		if ohne and Engine.get_process_frames() >= erwartet + 3:     # alt: nur das Zittern, Bild 0,1 s nach dem Aufschlag
			auf = erwartet
			break
		if not ohne and gob.anim.current_animation == "Treffer":
			if auf < 0:
				auf = Engine.get_process_frames()
			if gob.anim.current_animation_position >= 0.08:
				break
	print("BILD 2091 %s %s: %s bei %.3f s" % [g, modell, gob.anim.current_animation, gob.anim.current_animation_position])
	if bilder != "":     # Stelle markiert: rot das Becken in der Lauer vor dem Treffer, gelb jetzt
		var striche: Array = []
		for q in [[becken0, Color(0.9, 0.15, 0.1)], [_becken(gob), Color(1.0, 0.85, 0.2)]]:
			var sp: Vector2 = cam.unproject_position(q[0])
			var r := ColorRect.new()
			r.color = q[1]
			r.position = sp - Vector2(2, 60)
			r.size = Vector2(4, 120)
			lb.get_parent().add_child(r)
			striche.append(r)
		print("BILD 2091 %s Becken am Schirm: Lauer x %.0f, jetzt x %.0f" % [g, cam.unproject_position(becken0).x, cam.unproject_position(_becken(gob)).x])
		await _knips(bilder + "/2091-%s.png" % g.to_lower())
		for r in striche:
			r.queue_free()
	var ende := auf + 30
	while Engine.get_process_frames() < ende:
		await process_frame
	print("Film 2091 %s %s: Aufschlag Bild %d, Commit %s" % [g, modell, auf, commit])
	await _blende(1.0)
	kf.queue_free()
	p.queue_free()
	await process_frame
	await process_frame


func _becken(fig) -> Vector3:
	var sk := fig._find(fig.model, "Skeleton3D") as Skeleton3D
	var i := sk.find_bone("pelvis-waist") if sk else -1
	return sk.global_transform * sk.get_bone_global_pose(i).origin if i >= 0 else (fig.global_position as Vector3)


func _knips(datei: String) -> void:
	await process_frame
	var e := root.get_texture().get_image().save_png(datei)
	print("BILD 2091 %s %s" % [datei.get_file(), "ok" if e == OK else "FEHLER %d" % e])
	if e != OK:
		fehler += 1
