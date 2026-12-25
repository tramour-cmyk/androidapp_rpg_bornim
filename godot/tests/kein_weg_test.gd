extends SceneTree
# Kein Weg (Folgeauftrag Bello 25.12., nach Rütteln heraus): ohne Bild; neues Spiel im Dorf. Tipp auf eine gesperrte Kachel ohne
# Tür, Schild oder Kiste: das Kreuz steht am Tipp-Punkt, der Held hat keinen Weg und steht nach einer halben Sekunde an derselben
# Stelle. Tipp auf eine begehbare Kachel daneben: kein Kreuz, der Held hat einen Weg. Nach dauer_s ist das Kreuz wieder aus.
# Aufruf: im Ordner godot mit -s res://tests/kein_weg_test.gd

var fehler := 0

func ok(was: String, gut: bool, mehr := "") -> void:
	print("%s %s%s" % ["ok    " if gut else "FEHLER", was, (" (" + mehr + ")") if mehr != "" else ""])
	if not gut: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

## eine Kachel im Umkreis, deren Mitte im Bild liegt, auf der keine Person getroffen wird und die [gesperrt] ist oder nicht
func suche(spiel, gesperrt: bool) -> Array:
	var k: Karte = spiel.karte
	var schirm: Rect2 = root.get_visible_rect().grow(-40.0)
	var h: Vector2i = spiel.held.kachel
	for r in range(2, 7):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r: continue
				var t := h + Vector2i(dx, dy)
				var sp: Vector2 = spiel.kamera.unproject_position(k.kachel_pos(t))
				if not schirm.has_point(sp) or spiel.person_bei(sp) != null: continue
				var p = spiel.kamera.boden(sp)
				if p == null or k.pos_kachel(p) != t: continue
				if gesperrt:
					if k.begehbar(t) or k.tuer(t) or not k.sperrt(t).is_empty() or spiel.zeichen_lesbar(t) or spiel.brett(t) \
							or k.zeichen(t) in ["z", "L"] or spiel.kiste(t) != {}: continue
				elif not k.begehbar(t) or k.weg_eck(h, t).is_empty(): continue
				return [t, sp]
	return []

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var kw: KeinWeg = spiel.kein_weg
	ok("Daten gelesen", KeinWeg.zahl("dauer_s") > 0.0 and KeinWeg.zahl("arm_dp") > 0.0, "dauer_s %s" % KeinWeg.zahl("dauer_s"))
	ok("am Anfang kein Kreuz", not kw.visible and kw.rest == 0.0)

	var zu := suche(spiel, true)
	ok("gesperrte Kachel gefunden", not zu.is_empty(), str(zu))
	if not zu.is_empty():
		var vor: Vector3 = spiel.held.position
		spiel._tippen(zu[1])
		ok("Tipp auf gesperrte Kachel: Kreuz am Tipp-Punkt", kw.visible and kw.rest > 0.0 and kw.wo == zu[1], "Kachel %s, Punkt %s" % [zu[0], zu[1]])
		ok("Held hat keinen Weg", spiel.held.weg.is_empty())
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 500: await process_frame
		ok("Held steht nach 0,5 s an derselben Stelle", spiel.held.position.distance_to(vor) < 0.001, "%.3f m" % spiel.held.position.distance_to(vor))
		while Time.get_ticks_msec() - t0 < int(KeinWeg.zahl("dauer_s") * 1000.0) + 300: await process_frame
		ok("Kreuz nach dauer_s wieder aus", not kw.visible and kw.rest == 0.0)

	var frei := suche(spiel, false)
	ok("begehbare Kachel gefunden", not frei.is_empty(), str(frei))
	if not frei.is_empty():
		spiel._tippen(frei[1])
		ok("Tipp auf begehbare Kachel: kein Kreuz", not kw.visible and kw.rest == 0.0, "Kachel %s" % [frei[0]])
		ok("Held hat einen Weg", not spiel.held.weg.is_empty(), "%d Schritte" % spiel.held.weg.size())
	print("KEINWEG %d Fehler" % fehler)
	quit(1 if fehler else 0)
