extends SceneTree
# 550 (Chef 04.11., 00:19: „erstes Mal Heilkräuter gepflückt ein riesen Kasten als Einblendung. Dann ab dem 2. Mal normale Größe“):
# die kurze Notiz (steuerung.gd kurz) ist schon beim ersten Mal so gross wie danach, eine Zeile. Ohne Bild. Aufruf: im Ordner godot,
# --headless -s res://tests/notiz_550.gd -> „NOTIZ550 n Fehler“

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var fehler := 0
	root.size = Vector2i(1080, 2340)
	var s := Steuerung.new()
	root.add_child(s)
	for i in 3: await process_frame
	var groessen := []
	for t in ["Du pflückst Heilkräuter (+2).", "Du pflückst Heilkräuter (+1).", "Du pflückst Heilkräuter (+2)."]:
		s.kurz(t)
		groessen.append(s.notiz_feld.size)
		await process_frame
	print("Groessen: %s" % str(groessen))
	if not groessen[0].is_equal_approx(groessen[2]): print("FEHLER erstes Mal %s, danach %s" % [groessen[0], groessen[2]]); fehler += 1
	var lb := s.notiz_feld.get_child(0) as Label
	if lb.get_line_count() != 1: print("FEHLER %d Zeilen statt einer" % lb.get_line_count()); fehler += 1
	# ein langer Text bricht um, auch beim ersten Mal nicht hoeher als danach
	var s2 := Steuerung.new()
	root.add_child(s2)
	for i in 3: await process_frame
	var lang := "Garrick schwenkt die Fackel aus dem Feuer: Die Biester weichen zurück, solange du am Lager bleibst und das Feuer brennt."
	var h := []
	for i in 2:
		s2.kurz(lang)
		await process_frame
		await process_frame
		h.append(s2.notiz_feld.size)
		if not s2.notiz_feld.visible: print("FEHLER lang nicht sichtbar"); fehler += 1
	print("Lang: %s" % str(h))
	if not h[0].is_equal_approx(h[1]) or h[0].y > 400: print("FEHLER lang erstes Mal %s, danach %s" % [h[0], h[1]]); fehler += 1
	# Standzeit (Bello 29.12., 10:29): eine Zeile wie bisher 1,8 s, umgebrochen 3 s
	for fall in [["Du pflückst Heilkräuter (+2).", 1800], [lang, 3000]]:
		var t0 := Time.get_ticks_msec()
		s2.kurz(fall[0])
		await process_frame
		await process_frame
		while s2.notiz_feld.visible and Time.get_ticks_msec() - t0 < 6000: await process_frame
		var stand := Time.get_ticks_msec() - t0
		print("Standzeit: %d ms, soll %d" % [stand, fall[1]])
		if stand < fall[1] or stand > fall[1] + 600: print("FEHLER Standzeit %d ms statt %d" % [stand, fall[1]]); fehler += 1
	# Umbruch: kein Name aus zwei Wörtern geteilt, der Kasten bleibt im Schirm, auch bei der größten Handyschrift
	var sp := Stil.SP
	var heute := 72 * AktionsKnopf.DP     # Oberkante bei Schrift 1,0 seit 490; unter der Leiste bleibt derselbe Abstand (Bello 29.12., 10:40)
	var abstand := -1.0
	for faktor: float in [1.0, float(Brs.lade()["anzeige"]["schrift_hoechstens"])]:
		Stil.SP = sp * faktor
		var s3 := Steuerung.new()
		root.add_child(s3)
		for i in 3: await process_frame
		for namen: Array in [["Ausweichen", "Leichte Rüstung", "Stumpfe Waffen"], ["Ausweichen", "Dolche", "Leichte Rüstung"], ["Schleichen", "Ausweichen", "Leichte Rüstung", "Stumpfe Waffen"]]:
			var ev := [{"art": "auf", "fert": "Mittlere Rüstung", "wert": 11}]
			for n: String in namen: ev.append({"art": "neu", "fert": n, "wert": 0})
			for mit in [ev, ev.slice(1)]:
				s3.kurz(Kampfuebung.notiz(mit))
				for i in 3: await process_frame
				var l3 := s3.notiz_feld.get_child(0) as Label
				for e: Dictionary in mit:
					var name_ := ErschaffungBrs.fert_name(e["fert"])
					var ab := l3.text.replace("\u00a0", " ").find(name_)
					if ab < 0 or not is_equal_approx(l3.get_character_bounds(ab).position.y, l3.get_character_bounds(ab + name_.length() - 1).position.y):
						print("FEHLER Schrift %.1f: „%s“ geteilt oder fehlt in „%s“" % [faktor, name_, l3.text]); fehler += 1
				var k := s3.notiz_feld.get_global_rect()
				print("Schrift %.1f: %d Zeilen, Kasten %s" % [faktor, l3.get_line_count(), k])
				if not Rect2(Vector2.ZERO, root.size).encloses(k): print("FEHLER Kasten nicht im Schirm: %s" % k); fehler += 1
				if l3.get_minimum_size().x > l3.size.x + 1 or l3.get_line_count() * l3.get_line_height() > l3.size.y + 1: print("FEHLER Text ragt aus dem Kasten"); fehler += 1
		# Ort: bei 1,0 auf den Bildpunkt wie bisher, sonst mit demselben Abstand unter der Leiste; auch unter der Kamera des Handys
		for rand: float in [0.0, 100.0]:
			Rand.test_oben = rand; Rand.beim_start = rand
			var s4 := Steuerung.new()
			root.add_child(s4)
			for i in 3: await process_frame
			s4.kurz("Neue Fertigkeit: Schleichen")
			var y := s4.notiz_feld.get_global_rect().position.y
			var unten := s4.leiste.get_global_rect().end.y
			if faktor == 1.0 and rand == 0.0: abstand = y - unten
			print("Schrift %.1f, Rand %.0f: Leiste bis %.2f, Kasten ab %.2f" % [faktor, rand, unten, y])
			if faktor == 1.0 and absf(y - rand - heute) > 0.01: print("FEHLER Kasten bei %.2f statt %.2f" % [y, rand + heute]); fehler += 1
			if absf(y - unten - abstand) > 0.01 or abstand <= 0.0: print("FEHLER Abstand zur Leiste %.2f statt %.2f" % [y - unten, abstand]); fehler += 1
			s4.queue_free()
		Rand.test_oben = -1.0; Rand.beim_start = -1.0
		s3.queue_free()
	Stil.SP = sp
	print("NOTIZ550 %d Fehler" % fehler)
	quit(1 if fehler else 0)
