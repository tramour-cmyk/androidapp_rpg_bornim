# 322.6 (Chef 14.12., 14:16: „in der 3D-Normalkampfansicht kann ich nur Monster anklicken und nicht Plätze“): ein Tipp auf einen Platz
# in der normalen Sicht stellt die Vorschau dorthin (Auftrag (6) Fassung 10, Z. 24 und 58), ein zweiter Tipp lässt den Helden gehen.
# Prüft: (1) die Umkehrung des Bilds trifft den Platz (vorschau.gd ebene_von gegen bild_von, Punkte der Fläche im Bild); (2) ein echter
# Tipp (ScreenTouch über root.push_input) auf einen freien Platz stellt dort die Vorschau „platz“; (3) der zweite Tipp: der Held steht
# danach am Platz; (1b) ein Tipp 1,2 m neben den Helden (im alten Umriss, Breite = Höhe) gilt dem Platz, nicht dem Helden (Gegenprobe
# tippt auf seinen Körper); (6) das Kostenschild der Draufsicht bleibt über dem Kasten und neben den Schaltern (TIPP3D_GROESSE=1080x1920
# für 16:9; ohne Gegenprobe, vor der Begrenzung in vorschau.gd _kosten belegt rot); (5) in der Draufsicht bleibt ein Platz 0,9 m neben Held und Gegner ein Platz; (4) Gegner eng beieinander (Chef 14.12., 14:18): ein Tipp auf die Mitte eines Gegners und neben sie (halbe Größe, weg vom Nachbarn) wählt genau ihn, im Bild und
# in der Draufsicht (drei Wölfe auf 0,5 m zusammengerückt). Gegenprobe TIPP3D_GEGENPROBE=1: (1) rechnet mit dem Kamerastrahl wie
# vorher, (2) und (3) tippen mit Draufsicht-Abbildung, (4) nimmt den ersten getroffenen der Liste wie vorher; alle müssen rot sein. Zeilen „TIPP3D …“, Exit 1 bei Fehler.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/tipp_platz_3d.gd  (SEED=7; TIPP3D_DREH=<Grad> mit gedrehter Kampfkamera)
extends SceneTree
const Probe = preload("res://kampf/probe.gd")
const FPS := 30.0
const EPS := 0.05     # m, Rechengenauigkeit der Umkehrung (keine Spielzahl)
var kf: Variant
var n := 0
var fehler := 0
var gegenprobe := OS.get_environment("TIPP3D_GEGENPROBE") == "1"


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("TIPP3D %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(b: int) -> void:
	for i in b:
		await process_frame
		n += 1


func _tipp(p: Vector2) -> void:
	for an: bool in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = p
		e.pressed = an
		root.push_input(e, true)
		await _warte(3)


## der alte Weg (bis 14.12.): Kamerastrahl auf den Boden; nur für die Gegenprobe
func _strahl(p: Vector2) -> Vector2:
	var k: Variant = kf
	var von: Vector3 = k.cam.project_ray_origin(p)
	var dir: Vector3 = k.cam.project_ray_normal(p)
	if absf(dir.y) < 0.0001:
		return Vector2.INF
	var t: float = (k.ebene_welt(Vector2.ZERO).y - von.y) / dir.y
	return k._arena(von + dir * t) if t > 0.0 else Vector2.INF


func _bis_wahl() -> Variant:
	var K: Variant = kf.ui.kerbe
	while n < int(FPS) * 120 and (kf.verhuellt or kf.busy or kf.playing or not kf.beats.is_empty() or K.waehlender() == null or kf.ring_open or not kf.kamera_ruht()):     # Kampfkamera: erst tippen, wenn sie steht (weit, im Winkel des Spielers)
		if kf.ring_open:
			kf._answer_ring(preload("res://regeln/mars.gd").GOOD)
		await _warte(1)
	return K.waehlender()


func _lauf() -> void:
	var gr: PackedStringArray = (OS.get_environment("TIPP3D_GROESSE") if OS.get_environment("TIPP3D_GROESSE") != "" else "1080x2340").split("x")
	DisplayServer.window_set_size(Vector2i(int(gr[0]), int(gr[1])))
	root.size = Vector2i(int(gr[0]), int(gr[1]))
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.ohne_soeldner = true
	p.foe = "WOLVES"
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 7)
	for i in 4:
		await process_frame
	kf = p.fight
	if OS.get_environment("TIPP3D_DREH") != "":     # Kampfkamera Teil 2: dasselbe bei gedrehter Kamera (Winkel des Spielers in Grad)
		kf.dreh_spieler = float(OS.get_environment("TIPP3D_DREH"))
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	var f: Variant = await _bis_wahl()
	if f == null:
		_pruef(false, "kein Zug des Helden")
		quit(1)
		return
	kf.ui.tip_schliessen()
	await _warte(3)
	var vs: Variant = kf.ui.kerbe.vs
	var m: Variant = kf.mars
	var e: Variant = m._ebene()
	vs.karte = false
	# (1) Punkte der Fläche, die im Bild liegen: zurückgerechnet derselbe Platz
	var vr: Rect2 = root.get_visible_rect()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for x: Vector2 in e.rand:
		lo = lo.min(x)
		hi = hi.max(x)
	var gezaehlt := 0
	var schlecht := []
	for i in 7:
		for j in 7:
			var q := lo + (hi - lo) * Vector2((i + 0.5) / 7.0, (j + 0.5) / 7.0)
			if not Geometry2D.is_point_in_polygon(q, e.rand):
				continue
			var b: Vector2 = vs.bild_von(q)
			if not vr.grow(-20.0).has_point(b):
				continue
			gezaehlt += 1
			var z: Vector2 = _strahl(b) if gegenprobe else vs.ebene_von(b)
			if z == Vector2.INF or z.distance_to(q) > EPS:
				schlecht.append("%s→%s" % [q, z])
	_pruef(gezaehlt >= 5 and schlecht.is_empty(), "Umkehrung: %d Punkte im Bild, daneben %d %s" % [gezaehlt, schlecht.size(), str(schlecht.slice(0, 3))])
	var held: Vector2 = m.arena_punkte.get(f.id)
	# (1b) ein freier Platz gleich neben dem Helden, im alten Umriss (Breite = Höhe) und nicht in seinem Körper: der Tipp gilt dem Platz
	var K0: Variant = kf.ui.kerbe
	var neben := Vector2.INF
	for i in 16:
		var c: Vector2 = held + Vector2.from_angle(TAU * i / 16.0) * 1.2
		var bc: Vector2 = vs.bild_von(c)
		var frei: bool = Geometry2D.is_point_in_polygon(c, e.rand) and K0._trifft(kf.figures[f.id], bc) and not K0._trifft_selbst(f, bc)
		for x: Variant in m.all:
			if x != f and x.standing() and m.arena_punkte.get(x.id, Vector2.INF).distance_to(c) < 1.0:
				frei = false
		if frei:
			neben = c
			break
	if neben != Vector2.INF:
		var bn: Vector2 = K0._mitte_mass(f)[0] if gegenprobe else vs.bild_von(neben)     # Gegenprobe: Tipp auf den Körper
		await _tipp(bn)
		await _warte(3)
		_pruef(vs.marke == "platz" and not K0.offen, "Tipp neben den Helden bei %s auf %s: Vorschau %s, Menü offen %s" % [bn, neben, vs.marke, K0.offen])
		if K0.offen:
			K0.offen = false
		vs.leeren()
		kf.ui.refresh()
		await _warte(3)
	else:
		_pruef(false, "kein freier Platz 1,2 m neben dem Helden im alten Umriss")
	# (2) echter Tipp auf einen freien Platz in der normalen Sicht, nicht auf einer Figur
	var hin := Vector2.INF
	for d: Vector2 in [Vector2(0.0, -1.6), Vector2(-1.6, 0.0), Vector2(1.6, 0.0), Vector2(0.0, 1.6), Vector2(-1.2, -1.2), Vector2(1.2, 1.2)]:
		var c: Vector2 = held + d
		var frei: bool = Geometry2D.is_point_in_polygon(c, e.rand) and vr.grow(-40.0).has_point(vs.bild_von(c))
		for x: Variant in m.all:
			if x.standing() and m.arena_punkte.get(x.id, Vector2.INF).distance_to(c) < 1.0:
				frei = false
		if frei:
			hin = c
			break
	if hin == Vector2.INF:
		_pruef(false, "kein freier Platz neben dem Helden bei %s" % held)
		quit(1)
		return
	var b2: Vector2 = vs.bild_von(hin)
	if gegenprobe:
		vs.karte = true     # Gegenprobe: der Tipp wird wie in der Draufsicht gelesen
	await _tipp(b2)
	await _warte(3)
	var steht: Vector2 = vs.plan.get("hin", Vector2.INF) if vs.steht() else Vector2.INF
	_pruef(vs.marke == "platz" and steht.distance_to(hin) < 0.3 and not kf.busy, "Tipp im Bild bei %s auf %s: Vorschau %s bei %s" % [b2, hin, vs.marke, steht])
	# (3) zweiter Tipp: der Held geht hin (wenn die Kerben reichen)
	var reicht: bool = vs.reicht()
	await _tipp(b2)
	await _warte(3)
	f = await _bis_wahl()
	var jetzt: Vector2 = m.arena_punkte.get(kf.mars.lead().id, Vector2.INF)
	_pruef(reicht and jetzt.distance_to(hin) < 0.5, "zweiter Tipp: der Held steht bei %s (Platz %s, Kerben reichen %s)" % [jetzt, hin, reicht])
	# (4) Gegner eng beieinander: wer am Finger ist, im Bild und in der Draufsicht
	var K: Variant = kf.ui.kerbe
	var woelfe: Array = m.gk.gegner().filter(func(x: Variant) -> bool: return x.standing())
	if woelfe.size() >= 3:     # dicht zusammen: in der Ebene (Draufsicht) und im Bild (Figuren)
		var a0: Vector2 = m.arena_punkte.get(woelfe[0].id)
		var g0: Vector3 = kf.figures[woelfe[0].id].global_position
		for i in 3:
			var d: Vector2 = [Vector2.ZERO, Vector2(0.45, 0.0), Vector2(0.2, 0.4)][i]
			m.arena_punkte[woelfe[i].id] = a0 + d
			kf.figures[woelfe[i].id].global_position = g0 + Vector3(d.x, 0.0, d.y)
		# Kampfkamera im eigenen Zug (Chef 25.12., 10:21): die Linse rahmt die Figuren neu, wenn sie umgestellt werden; erst tippen,
		# wenn sie wieder steht (Chef 14.12., 20:11, „Tests folgen der Kamera“)
		var warten := 0
		while warten < int(FPS) * 20 and (bool(kf.kamera_faehrt) or not kf.kamera_ruht() or warten < 3):
			await _warte(1)
			warten += 1
	for karte: bool in [false, true]:
		vs.karte = karte
		kf.ui.refresh()
		await _warte(3)
		var falsch := []
		for w: Variant in woelfe:
			var mitte: Vector2 = K._mitte_mass(w)[0]
			var wahl: Variant = null
			if gegenprobe:
				for x: Variant in woelfe:
					if K._trifft_figur(x, mitte):
						wahl = x
						break
			else:
				wahl = K._am_finger(woelfe, mitte)
			if wahl != w:
				falsch.append("%s→%s" % [w.id, wahl.id if wahl != null else "keiner"])
			# dazu ein Tipp neben die Mitte (halbe Größe), weg vom nächsten Nachbarn: ein Finger trifft nie genau
			var nb := Vector2.INF
			for x: Variant in woelfe:
				if x != w and (nb == Vector2.INF or K._mitte_mass(x)[0].distance_to(mitte) < nb.distance_to(mitte)):
					nb = K._mitte_mass(x)[0]
			var neben_p: Vector2 = mitte + (mitte - nb).normalized() * float(K._mitte_mass(w)[1]) * 0.5
			var wahl2: Variant = null
			if gegenprobe:
				for x: Variant in woelfe:
					if K._trifft_figur(x, neben_p):
						wahl2 = x
						break
			else:
				wahl2 = K._am_finger(woelfe, neben_p)
			if wahl2 != w:
				falsch.append("neben %s→%s" % [w.id, wahl2.id if wahl2 != null else "keiner"])
		var getippt := []     # dazu echte Tipps nacheinander auf jede Mitte (jeder ein anderes Ziel, also nur Vorschau)
		for w: Variant in woelfe:
			await _tipp(K._mitte_mass(w)[0])
			await _warte(2)
			if vs.marke != w.id:
				getippt.append("%s→%s" % [w.id, vs.marke])
		var eng := 0
		for w: Variant in woelfe:
			for x: Variant in woelfe:
				if x != w and K._trifft_figur(x, K._mitte_mass(w)[0]):
					eng += 1
		_pruef(woelfe.size() >= 3 and eng > 0 and falsch.is_empty() and getippt.is_empty(), "%s: %d Gegner, %d Mal trifft ein Tipp auf die Mitte auch einen Nachbarn, falsch gewählt %s, echter Tipp falsch %s" % ["Draufsicht" if karte else "Bild", woelfe.size(), eng, falsch, getippt])
	# (5) Draufsicht: ein freier Platz 0,9 m neben dem Helden und neben einem Gegner bleibt ein Platz (der Fangkreis schluckt ihn nicht).
	# Gegenprobe: mit dem Fangkreis FINGER_DP wie im Bild (Stand vor der Prüfung 14.12.) wären beide Plätze Figuren.
	vs.karte = true
	kf.ui.refresh()
	await _warte(3)
	var platz_falsch := []
	for wer: Variant in [f, woelfe[0] if not woelfe.is_empty() else f]:
		var a: Vector2 = m.arena_punkte.get(wer.id)
		var c := Vector2.INF
		for i in 16:
			var z: Vector2 = a + Vector2.from_angle(TAU * i / 16.0) * 0.9
			var frei: bool = Geometry2D.is_point_in_polygon(z, e.rand)
			for x: Variant in m.all:
				if x != wer and x.standing() and m.arena_punkte.get(x.id, Vector2.INF).distance_to(z) < 0.8:
					frei = false
			if frei:
				c = z
				break
		if c == Vector2.INF:
			platz_falsch.append("%s: kein freier Platz" % wer.id)
			continue
		var bp: Vector2 = vs.bild_von(c)
		var trifft: bool = vs.bild_von(vs._punkt(wer)).distance_to(bp) <= K.FINGER_DP * kf.ui.dp if gegenprobe else (K._trifft_selbst(f, bp) if wer == f else K._am_finger(woelfe, bp) != null)
		if trifft:
			platz_falsch.append("%s: %s trifft die Figur" % [wer.id, c])
	_pruef(platz_falsch.is_empty(), "Draufsicht: Plätze 0,9 m neben Held und Wolf bleiben Plätze, falsch %s" % [platz_falsch])
	# (6) Draufsicht, Ziel ein Wolf: das Kostenschild liegt über dem Kasten und neben den Schaltern (Prüfer 14.12.: bei 16:9 abgeschnitten)
	vs.leeren()
	kf.ui.refresh()
	await _warte(3)
	if not woelfe.is_empty():
		await _tipp(K._mitte_mass(woelfe[0])[0])
		await _warte(3)
	# K1-138: statt des Schilds stehen die Kreise des Menüs am Gegner, für sie gilt dasselbe
	var kr: Rect2 = vs.kosten_rect
	if not K.gegner_rects.is_empty():
		kr = (K.gegner_rects.values()[0] as Rect2).grow(-2 * kf.ui.dp)
	var boden: float = root.get_visible_rect().size.y - float(kf.ui.panel_height())
	_pruef(vs.marke != "" and kr.has_area() and kr.end.y <= boden and not kr.intersects(kf.ui.karte_rect) and not kr.intersects(kf.ui.dice_rect),
		"Kostenschild %s bei %s: %s, Szene endet bei %.0f, Schalter %s %s" % [vs.marke, root.size, kr, boden, kf.ui.karte_rect, kf.ui.dice_rect])
	print("TIPP3D %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
