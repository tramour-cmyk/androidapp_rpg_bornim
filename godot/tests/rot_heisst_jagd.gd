extends "res://tests/schleichen_karte.gd"
# Rotes Ausrufezeichen heißt „entdeckt, er jagt dich“ (Chef 29.12., Daumen 454514365): wo ein Gegner den geduckten Helden bemerkt, jagte er
# auch den aufrechten, und auf Rot folgt die Jagd; entwischt er ihm noch davor, geht das Zeichen sofort weg. Wer nie jagt (Riesenratte), wird nie
# rot. Ohne Bild, im Flüsterwald. Aufruf: im Ordner godot mit --fixed-fps 30 -s res://tests/rot_heisst_jagd.gd; maßgeblich ist ROTHEISSTJAGD.

func rot(s: Streuner) -> bool: return s.ausruf.visible and s.ausruf.modulate.is_equal_approx(Streuner.AUSRUF_ROT)

## [bemerkt (Zeichen), rot, jagt] in [sek]; weg: dorthin versetzt, sobald das Zeichen rot ist
func verlauf(s: Streuner, sek: float, weg := Vector2i(-1, -1)) -> Array:
	spiel.held.richtung = Vector3(0.5, 0, 0)     # er geht (geduckt gesehen wird weiter als im Stand), bleibt hier aber auf dem Fleck
	var r := [false, false, false]
	for i in int(sek / 0.05):
		h.schritt(0.05)
		if s.stutzt: r[0] = true
		if s.jagt: r[2] = true; break
		if rot(s):
			if not r[1] and weg.x >= 0:
				spiel.held.setze(weg, "DOWN")
				# er bleibt stehen wie in stelle(): beim Bemerken bricht er das Verweilen ab, streifte dann zufällig weiter und sah den
				# Helden in 34 von 600 Fällen zu Recht ein zweites Mal
				s.verweilen_bis = 1 << 40
			r[1] = true
	return r

func _lauf() -> void:
	Sprache.setze("de")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	if gebaut("Rot heißt Jagd"):
		spiel.betrete("forest", Vector2i(16, 9), "DOWN")
		for i in 5: await process_frame
		while spiel.ui.spricht(): spiel.ui.weiter()
		h = spiel.herde
		h.kampf.disconnect(spiel._kampf_auf_karte)
		h.kampf.connect(func(m, e, w): angriffe.append([m, e, w]))
		spiel.set_process(false)
		_rundum()
		_entwischt()
	print("ROTHEISSTJAGD %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _rundum() -> void:
	var t := Vector2i(16, 9)
	for fall in [["goblin", 0], ["goblin", 2], ["wolf", 2], ["giant_spider", 0], ["giant_rat", 0]]:
		var zuviel := []; var luegt := []; var bemerkt := 0; var geprueft := 0; var gejagt := 0
		for dy in range(-6, 7):
			for dx in range(-6, 7):
				var p := t + Vector2i(dx, dy)
				if p == t or not spiel.karte.begehbar(p) or not h.sicher(p).is_empty() or not spiel.karte.ausgang(p).is_empty(): continue
				geprueft += 1
				schleiche(true)
				var s := stelle(fall[0], t, Vector2i(signi(dx), 0) if absi(dx) >= absi(dy) else Vector2i(0, signi(dy)), p, fall[1])
				h._baue_alle()
				s.aufmerksam = 1.25
				var a := verlauf(s, 2.5)
				if a[0]: bemerkt += 1
				if a[1] and not a[2]: luegt.append(Vector2i(dx, dy))
				if a[2]: gejagt += 1
				if fall[0] == "giant_rat": continue
				schleiche(false)
				s = stelle(fall[0], t, Vector2i(signi(dx), 0) if absi(dx) >= absi(dy) else Vector2i(0, signi(dy)), p, fall[1])
				if a[0] and not verlauf(s, 1.0)[2]: zuviel.append(Vector2i(dx, dy))
		print("%s mit %d Begleitern: %d Felder, bemerkt auf %d, gejagt auf %d" % [fall[0], fall[1], geprueft, bemerkt, gejagt])
		pruefe(bemerkt > 0, "%s bemerkt ihn überhaupt" % fall[0])
		pruefe(luegt.is_empty(), "%s, %d Begleiter: nie rot ohne Jagd %s" % [fall[0], fall[1], luegt])
		if fall[0] == "giant_rat": pruefe(gejagt == 0, "Riesenratte jagt nicht")
		else: pruefe(zuviel.is_empty(), "%s, %d Begleiter: geduckt nur bemerkt, wo er auch aufrecht gejagt würde %s" % [fall[0], fall[1], zuviel])

## rot, und im selben Augenblick ist der Held außer Sicht: keine Jagd, aber auch kein Zeichen mehr
func _entwischt() -> void:
	schleiche(true)
	var t := Vector2i(16, 9)
	var s := stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 3))
	var a := verlauf(s, 2.5, t + Vector2i(0, 5))
	pruefe(a[1] and not a[2] and not rot(s), "gerade noch entwischt: keine Jagd, kein Zeichen: %s" % [a])
	# am Feuer ist er sicher: das Zeichen geht weg
	s = stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 3))
	a = verlauf(s, 2.5, Vector2i(10, 9))
	pruefe(a[1] and not a[2] and not rot(s), "am Schutzort keine Jagd, kein Zeichen: %s" % [a])
	schleiche(false)
