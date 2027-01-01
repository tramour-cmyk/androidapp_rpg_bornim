extends SceneTree
# Bello 28.12., 15:50: das Schild der Vorschau („67 %“, „reicht nicht“) lag über der Ansage („! Anspringen“), keins war ganz lesbar.
# Prüft am echten Kampfort im Hochformat: das Schild (vorschau.gd kosten_rect) überschneidet keine Ansage, keinen Lebensbalken und
# keinen Namen, liegt unter der Zugleiste, über dem Kasten und im Bild. DE und EN, Handyschrift 1,0 und 1,3; Schwert, drei
# Glutstrahlen, Flammenfächer auf drei Ziele, „reicht nicht“; je Gegner als Ziel.
# Aufruf: im Ordner godot, --headless -s res://tests/vorschau_schild_frei.gd   (Exit 0 = alles gut)

const Kerbe = preload("res://regeln/kerbe.gd")
const Mars = preload("res://regeln/mars.gd")
const Probe = preload("res://kampf/probe.gd")
const FAELLE := {"FIGHTER": ["waffe", "H_WUCHT"], "WIZARD": ["Z_STRAHLEN", "Z_FAECHER"]}     # der Wuchtschlag kostet zu viel: „reicht nicht“
const GEGNER := ["WOLVES", "RUDEL", "GOBLINS"]

var gut := 0
var fehler := 0
var drei := 0     # Bilder mit drei Zeilen je Ziel
var mit_ansage := 0
var zu_teuer := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _warte(n: int) -> void:
	for i: int in n:
		await process_frame


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	for held: String in FAELLE:
		for foe: String in GEGNER:
			await _kampf(foe, held)
	if drei == 0 or mit_ansage == 0 or zu_teuer == 0:
		fehler += 1
		print("FALSCH Lage: %d Bilder mit drei Zielen, %d mit Ansagen, %d „reicht nicht“" % [drei, mit_ansage, zu_teuer])
	print("SCHILDFREI %s: %d gut, %d falsch, %d mit drei Zielen, %d mit Ansagen" % ["gut" if fehler == 0 else "FALSCH", gut, fehler, drei, mit_ansage])
	quit(0 if fehler == 0 else 1)


func _kampf(foe: String, held: String) -> void:
	Stil.schriftfaktor = 1.0
	var p := Probe.new()
	p.hero_cls = held
	p.merc_cls = "CLERIC"
	p.ohne_soeldner = true
	p.foe = foe
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	var kf: Variant = p.fight
	var h: Variant = kf.mars.by_id("hero")
	for i: int in 400:
		if not kf.verhuellt and not kf.busy and kf.mars.current() == h:
			break
		await process_frame
	if kf.mars.current() != h or kf.busy:
		fehler += 1
		print("FALSCH %s %s: der Held ist nicht am Zug" % [foe, held])
	else:
		var feinde: Array = kf.mars.all.filter(func(x: Variant) -> bool: return x.side == "FOES" and x.standing())
		if held == "WIZARD":     # alle in die vordere Reihe: der Flammenfächer trifft jeden
			for i: int in feinde.size():
				feinde[i].place = Vector2i(Mars.FRONT, i)
		for schrift: float in [1.0, 1.3]:
			for sprache: int in [0, 1]:
				Stil.schriftfaktor = schrift
				kf.mars.lang = sprache
				kf.ui.lang = sprache
				kf.ui.kerbe.vs.leeren()
				kf.ui.refresh()
				await _warte(20)
				for tun: String in FAELLE[held]:
					for ziel: Variant in feinde:
						kf.ui.kerbe.vs.setzen(h, {"tun": Kerbe.WAFFE if tun == "waffe" else tun, "ziel": ziel.id, "haltung": Kerbe.WEHR}, ziel.id)
						await _warte(6)
						_pruefe(kf, "%s %s, Schrift %.1f, %s, Ziel %s" % [foe, tun, schrift, "EN" if sprache == 1 else "DE", ziel.id])
	kf.queue_free()     # der Kampfort hängt an der Wurzel, nicht an der Probe
	p.queue_free()
	await _warte(3)


func _pruefe(kf: Variant, wo: String) -> void:
	var ui: Variant = kf.ui
	if ui.kerbe.vs.reicht() and (ui.kerbe.vs.r.get("aussicht", []) as Array).is_empty():
		return     # er kommt nur heran und greift diesmal nicht an: kein Schild
	var kr: Rect2 = ui.kerbe.vs.kosten_rect
	var auf := []
	# K1-138: bei einem Ziel ohne Deckung ersetzt die Zeile unten das Schild; dann gelten dieselben Grenzen für die Kreise am Gegner
	var dp: float = ui.dp
	var ohne: bool = ui.kerbe._ohne_schild() and ui.kerbe.vs.reicht()
	if ui.kerbe.gegner_rects.is_empty() or ui.kerbe.gegner_zeile().is_empty():
		auf.append("kein Menü am Gegner")
	for tun: String in ui.kerbe.gegner_rects:
		var c: Vector2 = (ui.kerbe.gegner_rects[tun] as Rect2).get_center()
		var liegt := func(q: Rect2) -> bool: return c.distance_to(c.clamp(q.position, q.end)) < 24 * dp
		if (ui.sign_rects as Array).any(liegt) or (ui.name_rects.values() as Array).any(liegt) or (ui.balken_of.values() as Array).any(func(p: Vector2) -> bool: return liegt.call(Rect2(p, Vector2(44, 4) * dp))):
			auf.append("Kreis %s auf Ansage, Name oder Balken" % tun)
		if c.y - 24 * dp < ui.turns_bottom or c.y + 24 * dp > root.get_visible_rect().size.y - float(ui.panel_height()) or c.x < 24 * dp or c.x > root.get_visible_rect().size.x - 24 * dp:
			auf.append("Kreis %s außerhalb" % tun)
		if kr.has_area() and liegt.call(kr):
			auf.append("Kreis %s auf dem Schild" % tun)
	for q: Rect2 in ui.sign_rects:
		if kr.intersects(q):
			auf.append("Ansage %s" % q)
	for id: Variant in ui.balken_of:
		if kr.intersects(Rect2(ui.balken_of[id], Vector2(44, 4) * ui.dp)):
			auf.append("Balken %s" % id)
	for id: Variant in ui.name_rects:
		if kr.intersects(ui.name_rects[id]):
			auf.append("Name %s" % id)
	if not ohne and kr.position.y < ui.turns_bottom:
		auf.append("Zugleiste")
	if kr.end.y > root.get_visible_rect().size.y - float(ui.panel_height()):
		auf.append("Kasten")
	if kr.position.x < 0.0 or kr.end.x > root.get_visible_rect().size.x:
		auf.append("Bildrand")
	if kr.has_area() == ohne:
		auf.append("Schild da: %s" % kr.has_area())
	if not ui.kerbe.vs.reicht():
		zu_teuer += 1
	if (ui.kerbe.vs.r.get("aussicht", []) as Array).size() >= 3:
		drei += 1
	if not (ui.sign_rects as Array).is_empty():
		mit_ansage += 1
	if auf.is_empty():
		gut += 1
	else:
		fehler += 1
		print("FALSCH %s: Schild %s auf %s" % [wo, kr, auf])
