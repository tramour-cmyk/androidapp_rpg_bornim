# Kerbholz in der Leiste mit Menü am Helden (Chef 14.12., 18:15–18:26), Film zur Vorlage (kein Test, nicht im Kerntest): Probekampf
# am Kampfort PLATZ (Standard felsen), echte Tipps mit Kreis. SZENE=bild (Standard): Tipp auf den Helden, Gegenschlag im Menü, die
# Leiste zeigt drei Kerben Gegenschlag; Abbrechen; dann Tipp auf eine Kerbe unten (Wehr, dann Gegenschlag), Bestätigen.
# SZENE=karte: Draufsicht, Tipp auf einen Platz (Kerben durch Gehen), Tipp auf den Helden, Wehr im Menü, Bestätigen: er geht.
# Aufruf im Ordner godot (Renderer wie am Handy):
#   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a ~/godot/godot --path . --rendering-driver vulkan \
#     --rendering-method mobile --resolution 540x1170 --fixed-fps 30 --write-movie x.avi -s res://tests/film_draufsicht_6.gd
# Probe ohne Bild: --headless --fixed-fps 30 (druckt KERBHOLZ-Zeilen)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const FPS := 30.0

var kf: Variant
var n := 0
var kreise: Array = []     # [Bildpunkt, Bild]
var deck: Control
var _ring_seit := -1


func _initialize() -> void:
	_lauf.call_deferred()


func _warte(k: int) -> void:
	for i in k:
		await process_frame
		n += 1
		_ring()
		if deck != null:
			deck.queue_redraw()


func _ring() -> void:
	if kf != null and kf.ring_open:
		if _ring_seit < 0:
			_ring_seit = n
		elif n - _ring_seit >= int(kf.RING_MS * kf.ring_faktor / 1000.0 * FPS):
			kf._answer_ring(Mars.GOOD)
	else:
		_ring_seit = -1


func _tipp(p: Vector2, was: String) -> void:
	kreise.append([p, n])
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = p
	ev.pressed = true
	ev.device = 0
	kf.ui._scene_input(ev)
	await _warte(3)
	var ev2 := ev.duplicate()
	ev2.pressed = false
	kf.ui._scene_input(ev2)
	print("KERBHOLZ Tipp %s bei %.1f s (%d|%d), Vorschau %s, busy %s" % [was, n / FPS, int(p.x), int(p.y), kf.ui.kerbe.vs.marke, kf.busy])


func _knopf(anfang: String) -> void:
	for x in kf.ui.find_children("*", "Button", true, false):
		var b := x as Button
		if b.is_visible_in_tree() and not b.disabled and b.text.begins_with(anfang):
			kreise.append([b.get_global_rect().get_center(), n])
			await _warte(4)
			b.pressed.emit()
			print("KERBHOLZ Knopf %s bei %.1f s" % [anfang, n / FPS])
			return
	print("KERBHOLZ FEHLER: Knopf %s fehlt" % anfang)


func _bis_wahl() -> Variant:
	for i in int(40 * FPS):
		await _warte(1)
		var f = kf.ui.kerbe.waehlender()
		if f != null and not kf.busy and not kf.playing and kf.beats.is_empty():
			return f
	return null


func _feld(i: int) -> void:
	var fl: Array = kf.ui.orders.find_children("*", "Button", true, false).filter(func(x): return x.has_meta("kerbfeld") and x.is_visible_in_tree())
	if i >= fl.size():
		print("KERBHOLZ FEHLER: Feld %d fehlt (%d Felder)" % [i, fl.size()])
		return
	var b: Button = fl[i]
	kreise.append([b.get_global_rect().get_center(), n])
	await _warte(4)
	b.pressed.emit()
	await _warte(2)
	print("KERBHOLZ Feld %d bei %.1f s: %s" % [i, n / FPS, _leiste()])


func _leiste() -> String:
	var aus := []
	for x in kf.ui.orders.find_children("*", "Button", true, false):
		if x.has_meta("kerbfeld") and x.is_visible_in_tree():
			aus.append(x.text)
	return ", ".join(aus)


func _zeichen(art: String, was: String) -> void:
	var r = kf.ui.kerbe.symbol_rects.get(art)
	if r == null:
		print("KERBHOLZ FEHLER: Zeichen %s fehlt" % art)
		return
	await _tipp((r as Rect2).get_center(), was)
	await _warte(2)
	print("KERBHOLZ Leiste nach %s: %s" % [was, _leiste()])


func _held(f) -> Vector2:
	if kf.ui.kerbe.vs.karte:
		return kf.ui.kerbe.vs.bild_von(kf.ui.kerbe.vs._punkt(f))
	var fig = kf.figures[f.id]
	return kf.ui._foot(fig) - Vector2(0, kf.ui._tall(fig) * 0.5)


func _lauf() -> void:
	root.size = Vector2i(540, 1170)
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.ohne_soeldner = true
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "WOLVES"
	if OS.get_environment("PLATZ") == "":
		OS.set_environment("PLATZ", "felsen")
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	kf = p.fight
	if kf == null:
		print("KERBHOLZ FEHLER: kein Kampf")
		quit(1)
		return
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)     # Bildzeit: ein langsames Bild ist kein langes Drücken
	var cl := CanvasLayer.new()
	cl.layer = 120
	deck = Control.new()
	deck.set_anchors_preset(Control.PRESET_FULL_RECT)
	deck.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deck.draw.connect(func() -> void:
		for k: Array in kreise:
			var a: float = float(n - int(k[1])) / (0.7 * FPS)
			if a < 1.0:
				deck.draw_arc(k[0], 22.0 + 10.0 * a, 0, TAU, 40, Color(1, 1, 1, 0.8 * (1.0 - a)), 3.0, true))
	cl.add_child(deck)
	root.add_child(cl)
	while kf.verhuellt:
		await _warte(1)
	var f = await _bis_wahl()
	if f == null:
		print("KERBHOLZ FEHLER: keine Wahl")
		quit(1)
		return
	kf.ui.tip_schliessen()
	await _warte(int(0.6 * FPS))
	var kb = kf.ui.kerbe
	print("KERBHOLZ Leiste ohne Plan: %s" % _leiste())
	if OS.get_environment("SZENE") == "lauern":     # 322.5 (Chef 14.12., 20:14): Zug beenden, die Kobolde lauern (Waffe oben); dann frei
		# zu einem Platz neben dem nächsten Kobold: er schlägt, wenn der Held in seine Reichweite kommt
		await _knopf("ZUG BEENDEN")
		await _warte(int(0.8 * FPS))
		await _knopf("BESTÄTIGEN")
		await _warte(int(1.5 * FPS))
		f = await _bis_wahl()
		print("KERBHOLZ Runde 2 bei %.1f s: %s" % [n / FPS, kf.mars.all.filter(func(g): return g.side == "FOES").map(func(g): return [g.id, g.gl.lauert, g.gl.kerben_bereit, kf.mars.gk.ab(g)])])
		await _warte(int(1.0 * FPS))
		var lauer: Array = kf.mars.all.filter(func(g): return g.side == "FOES" and g.standing() and int(g.gl.lauert) > 0)
		print("KERBHOLZ lauernd: %s, Waffe oben: %s" % [lauer.map(func(g): return g.id), lauer.map(func(g): return kf.figures[g.id].ausgeholt())])
		for g in lauer:
			var fg = kf.figures[g.id]
			print("KERBHOLZ %s lauernd %s kann_ausholen %s Hieb %s weg %s hieb %d" % [g.id, fg.lauernd, fg.kann_ausholen(), fg.anim != null and fg.anim.has_animation("Hieb"), fg.weg.keys(), fg.hieb.size()])
		if OS.get_environment("NUR_LAUER") != "":
			quit(0)
			return
		if lauer.is_empty():
			print("KERBHOLZ FEHLER: keiner lauert")
			quit(1)
			return
		await _tipp(kf.ui.karte_rect.get_center(), "Draufsicht")
		await _warte(int(1.0 * FPS))
		var hp: Vector2 = Arena.punkt(kf.mars, f)
		lauer.sort_custom(func(a, b): return Arena.punkt(kf.mars, a).distance_to(hp) < Arena.punkt(kf.mars, b).distance_to(hp))
		var gp: Vector2 = Arena.punkt(kf.mars, lauer[0])
		var hin := gp + (hp - gp).normalized() * float(OS.get_environment("ABSTAND") if OS.get_environment("ABSTAND") != "" else "1.3")
		await _tipp(kb.vs.bild_von(hin), "Platz neben " + String(lauer[0].id))
		await _warte(int(1.4 * FPS))
		await _knopf("BESTÄTIGEN")
		await _tipp(kf.ui.karte_rect.get_center(), "Draufsicht aus")
		await _warte(int(5.0 * FPS))
		print("KERBHOLZ Spur: %s" % [kf.mars.gk.spur.filter(func(x): return String(x.art) == "lauern")])
	elif OS.get_environment("SZENE") == "fern":     # 322.6 (Chef 14.12., 20:10): Wolf außer Reichweite und Platz neben ihm gleich, Rest
		# in der gewählten Haltung, das Kerbholz zeigt ihn
		var hp0: Vector2 = Arena.punkt(kf.mars, f)
		var woelfe: Array = kf.mars.all.filter(func(g): return g.side == "FOES" and g.standing())
		woelfe.sort_custom(func(a, b): return Arena.punkt(kf.mars, a).distance_to(hp0) > Arena.punkt(kf.mars, b).distance_to(hp0))
		var w0 = woelfe[0]
		await _tipp(kf.ui._foot(kf.figures[w0.id]) - Vector2(0, kf.ui._tall(kf.figures[w0.id]) * 0.5), "Wolf " + String(w0.id))
		await _warte(int(1.8 * FPS))
		print("KERBHOLZ Leiste nach Wolf: %s, Rechnung %s" % [_leiste(), kb.vs.r])
		if OS.get_environment("NUR_WOLF") != "":     # der Wolf-Tipp ausgeführt: Vorschau gegen Zug
			var ev: Vector2 = (kb.vs.r["pfad"] as PackedVector2Array)[-1] if (kb.vs.r.get("pfad", PackedVector2Array()) as PackedVector2Array).size() > 0 else hp0
			var rv := int(kb.vs.r.get("halt", -1))
			await _knopf("BESTÄTIGEN")
			await _warte(int(5.0 * FPS))
			print("KERBHOLZ Wolf: Vorschau Ende %s Rest %d, steht %s, Haltung %s bereit %d" % [ev, rv, Arena.punkt(kf.mars, f), f.gl.haltung, int(f.gl.bereit)])
			quit(0)
			return
		await _knopf("ABBRECHEN")
		await _warte(int(0.8 * FPS))
		await _tipp(kf.ui.karte_rect.get_center(), "Draufsicht")
		await _warte(int(1.0 * FPS))
		var gp0: Vector2 = Arena.punkt(kf.mars, w0)
		await _tipp(kb.vs.bild_von(gp0 + (hp0 - gp0).normalized() * 1.3), "Platz neben " + String(w0.id))
		await _warte(int(1.8 * FPS))
		print("KERBHOLZ Leiste nach Platz: %s, Rechnung %s" % [_leiste(), kb.vs.r])
		var ende_v: Vector2 = (kb.vs.r["pfad"] as PackedVector2Array)[-1] if (kb.vs.r.get("pfad", PackedVector2Array()) as PackedVector2Array).size() > 0 else hp0
		var rest_v := int(kb.vs.r.get("halt", -1))
		await _knopf("BESTÄTIGEN")
		await _tipp(kf.ui.karte_rect.get_center(), "Draufsicht aus")
		await _warte(int(4.0 * FPS))
		print("KERBHOLZ Platz: Vorschau Ende %s Rest %d, steht %s, Haltung %s bereit %d" % [ende_v, rest_v, Arena.punkt(kf.mars, f), f.gl.haltung, int(f.gl.bereit)])
	elif OS.get_environment("SZENE") == "karte":
		await _tipp(kf.ui.karte_rect.get_center(), "Draufsicht")
		await _warte(int(1.0 * FPS))
		var hin := Vector2(0.1, -2.6)
		await _tipp(kb.vs.bild_von(hin), "Platz")
		await _warte(int(1.6 * FPS))
		print("KERBHOLZ Leiste nach Platz: %s" % _leiste())
		await _tipp(_held(f), "Held")
		await _warte(int(1.0 * FPS))
		await _zeichen(kf.mars.gk.WEHR, "Wehr")
		await _warte(int(1.6 * FPS))
		await _knopf("BESTÄTIGEN")
		await _warte(int(4.0 * FPS))
	else:
		await _tipp(_held(f), "Held")
		await _warte(int(1.0 * FPS))
		await _zeichen(kf.mars.gk.haltungen(f)[0], "Gegenschlag")
		await _warte(int(1.4 * FPS))
		await _knopf("ABBRECHEN")
		await _warte(int(1.0 * FPS))
		print("KERBHOLZ Leiste nach Abbrechen: %s" % _leiste())
		await _feld(0)
		await _warte(int(0.8 * FPS))
		await _feld(1)
		await _warte(int(1.0 * FPS))
		await _knopf("BESTÄTIGEN")
		await _warte(int(4.0 * FPS))
	print("KERBHOLZ Ende bei %.1f s" % (n / FPS))
	quit(0)
