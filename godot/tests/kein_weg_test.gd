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

## Baudaten, ohne die im Dorf weder Held noch Leute stehen (frischer Stand ohne Bau, Gemini 25.12. unter Linux: 0 Leute, Fall 2 rot)
const BAUDATEN := ["res://daten/held.bin", "res://daten/held-info.json", "res://daten/dorf.bin", "res://daten/dorf-info.json"]

func _lauf() -> void:
	var fehlt := BAUDATEN.filter(func(d): return not FileAccess.file_exists(d))
	if not fehlt.is_empty():
		print("KEINWEG Daten fehlen, Test nicht gelaufen (erst bauen): %s" % ", ".join(fehlt))
		quit(2)
		return
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	if spiel.leute.get_child_count() == 0:
		print("KEINWEG Daten fehlen, Test nicht gelaufen (erst bauen): keine Leute im Dorf")
		quit(2)
		return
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

	# Bello 25.12. (Fund Gemini): ein Fehl-Tipp ändert nichts am laufenden Gang. Drei Fälle, je im Lauf zu einem Ziel.
	spiel.held.halt()
	var k: Karte = spiel.karte
	var h: Vector2i = spiel.held.kachel
	zu = suche(spiel, true)
	frei = suche(spiel, false)
	var insel := Vector2i(-1, -1)   # begehbar, aber vom Helden aus ohne Weg
	for y in k.hoehe:
		for x in k.breite:
			if insel.x < 0 and k.begehbar(Vector2i(x, y)) and k.weg_eck(h, Vector2i(x, y)).is_empty() and Vector2i(x, y) != h: insel = Vector2i(x, y)
	ok("Lage für die drei Fälle", not zu.is_empty() and not frei.is_empty(), "gesperrt %s, frei %s, Insel %s" % [zu, frei, insel])
	if not zu.is_empty() and not frei.is_empty():
		# Fall 1: unterwegs zu einer Tür oder einem Schild (ziel_stoss), Tipp auf eine Wand
		spiel.held.geh_zu(k.kachel_pos(frei[0]))
		spiel.ziel_stoss = Vector2i(3, 3)
		var weg_vor: Array = spiel.held.weg.duplicate()
		spiel._tippen(zu[1])
		ok("Fall 1 Wand im Gang zur Tür: Ziel bleibt", spiel.ziel_stoss == Vector2i(3, 3), str(spiel.ziel_stoss))
		ok("Fall 1: Weg bleibt, Kreuz steht", spiel.held.weg == weg_vor and kw.rest > 0.0)
		# Fall 2: unterwegs zu einer Person (ziel_person), Tipp auf eine Wand
		spiel.ziel_stoss = Vector2i(-1, -1)
		var wer = spiel.leute.get_child(0) if spiel.leute.get_child_count() > 0 else null
		spiel.ziel_person = wer
		spiel._tippen(zu[1])
		ok("Fall 2 Wand im Gang zur Person: Ziel bleibt", is_instance_valid(wer) and spiel.ziel_person == wer, "%d Leute" % spiel.leute.get_child_count())
		ok("Fall 2: Weg bleibt", spiel.held.weg == weg_vor)
		spiel.ziel_person = null
		# Fall 3: unterwegs, Tipp auf eine begehbare Kachel ohne Weg dorthin
		if insel.x >= 0:
			var sp3: Vector2 = spiel.kamera.unproject_position(k.kachel_pos(insel))
			var p3 = spiel.kamera.boden(sp3)
			ok("Fall 3: Tipp-Punkt trifft die Insel", p3 != null and k.pos_kachel(p3) == insel and spiel.person_bei(sp3) == null, str(insel))
			spiel.ziel_stoss = Vector2i(3, 3)
			spiel._tippen(sp3)
			ok("Fall 3 begehbar ohne Weg: Weg bleibt", spiel.held.weg == weg_vor, "%d statt %d Schritte" % [spiel.held.weg.size(), weg_vor.size()])
			ok("Fall 3: Ziel bleibt, Kreuz steht", spiel.ziel_stoss == Vector2i(3, 3) and kw.rest > 0.0)
			spiel.ziel_stoss = Vector2i(-1, -1)
		else:
			ok("Fall 3: Insel auf der Karte", false, "keine begehbare Kachel ohne Weg gefunden")
		# Fall 4 (Gemini): Tipp, unter dem kein Boden liegt (Blick waagerecht: kamera.boden gibt null), im Gang zur Tür
		var kam: Kamera = spiel.kamera
		var lage := kam.global_transform
		kam.rotation.x = 0.0
		var mitte: Vector2 = root.get_visible_rect().size * 0.5
		ok("Fall 4: unter dem Tipp-Punkt liegt kein Boden", kam.boden(mitte) == null and spiel.person_bei(mitte) == null)
		spiel.ziel_stoss = Vector2i(3, 3)
		spiel._tippen(mitte)
		kam.global_transform = lage
		ok("Fall 4 Tipp ohne Boden: Ziel und Weg bleiben, Kreuz steht", spiel.ziel_stoss == Vector2i(3, 3) and spiel.held.weg == weg_vor and kw.wo == mitte and kw.rest > 0.0, str(spiel.ziel_stoss))
		spiel.ziel_stoss = Vector2i(-1, -1)
		# ohne Fehl-Tipp wie bisher: ein neuer gültiger Tipp ersetzt den Gang
		spiel.ziel_stoss = Vector2i(3, 3)
		spiel._tippen(frei[1])
		ok("gültiger Tipp ersetzt das alte Ziel", spiel.ziel_stoss == Vector2i(-1, -1))
		spiel.held.halt()
	# das Kreuz liegt unter der Blende: ist der Schirm abgedunkelt, ist es auch das Kreuz
	ok("Kreuz liegt unter der Blende", kw.get_index() < spiel.blende.get_index(), "%d, Blende %d" % [kw.get_index(), spiel.blende.get_index()])
	print("KEINWEG %d Fehler" % fehler)
	quit(1 if fehler else 0)
