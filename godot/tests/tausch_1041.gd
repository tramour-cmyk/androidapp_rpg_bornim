extends "res://tests/am_zug_565.gd"
# 1041 (Chef 12.11., 15:16, Build 280, Probekampf Jägerkind vorn, Söldner hinten: „das Jägerkind ist wie von der Tarantel gestochen,
# also sehr flott in einem Bogen rumgegangen und der Söldner hat halt einfach zwei Schrittchen nach vorne gemacht, ganz gemessen“):
# Probekampf Jägerkind (ROGUE) vorn, Söldner (FIGHTER) direkt dahinter, gegen die Wölfe; das Jägerkind tauscht mit ihm den Platz.
# Misst je Bild beide vom Befehl bis beide an ihrem Platz (home) angekommen sind (höchstens BIS_S): wann sie losgehen und ankommen,
# Tempo gegen das Tempo ihrer Schritte, die größte Richtungsänderung von einem Bild zum nächsten (eckig: ein Knick), den kleinsten
# Abstand, ob sie nacheinander gehen und wo der hintere steht, während der vordere geht. Exit 0 = beide angekommen, keiner schneller
# als seine Schritte um mehr als GRENZE, kein Knick über KNICK, Abstand nie unter NAH, nie beide zugleich unterwegs, und solange
# der vordere geht, steht der hintere seitlich, nicht weniger als NAH von dessen Strecke zum Platz.
# Ohne Kaufmodelle (am Rechner) mit dem eigenen Helden (Gehen). Aufruf: im Ordner godot --headless --fixed-fps 30 -s res://tests/tausch_1041.gd
# 2046: „zugleich los, zugleich an, gleiches Tempo“ entfällt (DESIGN-GEGNER.md 5: „Beim Platztausch gehen die Figuren nacheinander,
# nie ineinander; der hintere wartet seitlich, bis der Weg frei ist“, umgesetzt in figur.gd _wechsel_gehen, 1589.4 c95da5943). Es
# bleiben: jeder geht im Tempo seiner Schritte (GRENZE, Chef 12.11., 15:16), kein Knick im Gehen (KNICK, je Teilweg: nach einem Halt
# beginnt ein neuer, „kein Bogen“ DESIGN-GEGNER.md 5), nie ineinander (NAH = zweimal Figur.HERO_R, Umriss)
# 2046: Fenster vom Befehl swap bis beide an home angekommen sind statt fester 200 Bilder; dazu geprüft „nacheinander“ (kein Bild,
# in dem beide gehen) und „der hintere wartet seitlich, bis der Weg frei ist“ (DESIGN-GEGNER.md 5; Prüfer Fritz 28.11., 23:23)

const KNICK := 12.0     # Grad je Bild
const NAH := 0.6
const GRENZE := 1.6
const BIS_S := 40.0     # 2046: so lange höchstens bis zur Ankunft beider (wie tausch_2071)
const RUHE := 0.05      # m/s: darunter steht eine Figur (wie bisher der Halt)

func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var p = load("res://kampf/probe.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.hero_cls = OS.get_environment("KLASSE") if OS.get_environment("KLASSE") != "" else "ROGUE"
	p.merc_cls = "FIGHTER"
	p.foe = "WOLVES"
	p._start(7)
	var t0 := Time.get_ticks_msec()
	while p.fight == null and Time.get_ticks_msec() - t0 < 15000:
		await process_frame
	var k = p.fight
	await create_timer(2.5).timeout
	if not await _warte(k, "PARTY", "hero"):
		print("FEHLER Kampf vorbei, bevor der Held dran war"); quit(1); return
	var m = k.mars
	var f = m.current()
	for versuch in 4:
		if m.can_swap(f):
			break
		k.order(["wait"])
		await create_timer(0.5).timeout
		if not await _warte(k, "PARTY", "hero"):
			print("FEHLER Kampf vorbei"); quit(1); return
		f = m.current()
	if not m.can_swap(f):
		print("FEHLER kein Wechsel möglich"); quit(1); return
	# der Söldner direkt hinter den Helden (wie im Probekampf des Chefs), dort auch die Figur
	var merc = m.find("merc")
	var hinter := Vector2i(1 - f.place.x, f.place.y)
	for o in m.fighters():
		if o != merc and o.side == "PARTY" and o.place == hinter:
			o.place = merc.place
	merc.place = hinter
	for o in m.fighters():     # die Anzeige (shown) kennt die neuen Plätze, sonst stünde jeder wie neben einem zweiten in der Reihe
		if k.shown.places.has(o.id):
			k.shown.places[o.id] = o.place
	k.stelle_fest.clear()     # 973: Plätze von Hand gesetzt, die festgehaltenen Stellen neu rechnen
	m.arena_punkte.erase("hero")     # 2188.4 Teil 2: ebenso die Punkte der Ebene (an den Startpunkt der neuen Plätze)
	m.arena_punkte.erase(merc.id)
	k.ebene_platz = {"hero": f.place, merc.id: hinter}
	k.stelle_platz.clear()
	var figs := {"hero": k.figures["hero"], "merc": k.figures["merc"]}
	var mp: Vector3 = k._spot_pos(merc, hinter)
	figs.merc.position = mp
	figs.merc.home = mp
	var hp: Vector3 = k._spot_pos(f, f.place)     # allein in der Reihe: in der Mitte
	figs.hero.position = hp
	figs.hero.home = hp
	await create_timer(0.5).timeout
	print("Held %s, Söldner %s" % [f.place, merc.place])
	var vor := {}
	var rich := {}
	for id in figs:
		vor[id] = figs[id].position
	k.order(["swap", hinter, false])
	print("Held %s -> %s, Söldner %s -> %s" % [vor.hero, figs.hero.home, vor.merc, figs.merc.home])
	# los, an, größtes Tempo gegen die Schritte, Weg, größter Knick, Tempo (m/s) Mittel
	var mess := {"hero": [-1, -1, 0.0, 0.0, 0.0], "merc": [-1, -1, 0.0, 0.0, 0.0]}
	var nah := INF
	var dt := 1.0 / 30.0
	var zugleich := 0       # 2046: Bilder, in denen beide gehen
	var im_weg := 0         # 2046: Bilder, in denen der vordere geht und der hintere ihm näher als NAH an der Strecke steht
	var weg_min := INF      # 2046: kleinster Abstand des hinteren zur Strecke des gehenden vorderen
	var an := -1
	for i in int(BIS_S * 30):
		await process_frame
		var geht := {}
		for id in figs:
			var g = figs[id]
			var s: Vector3 = g.position - vor[id]
			s.y = 0.0
			var v: float = s.length() / dt
			vor[id] = g.position
			geht[id] = v > RUHE
			if v <= RUHE:
				rich.erase(id)     # 2046: Halt (Warten seitlich), danach ein neuer Teilweg
			if v > RUHE:
				var w: Array = mess[id]
				if w[0] < 0:
					w[0] = i
				w[1] = i
				w[3] += v * dt
				var a: String = g.anim.current_animation if g.anim else ""
				var gang: bool = a.contains("Walk") or a.contains("Gehen") or a.contains("Run") or a.contains("Rennen")
				if not (g.position.is_equal_approx(g.home) and not gang):
					var schritt: float = g._held_mps(a) * absf(g.anim.get_playing_speed()) if gang else 0.0
					w[2] = maxf(w[2], v / maxf(schritt, 0.01) if gang else INF)
				if rich.has(id):
					var knick := rad_to_deg(absf(wrapf(atan2(s.x, s.z) - rich[id], -PI, PI)))
					w[4] = maxf(w[4], knick)
				rich[id] = atan2(s.x, s.z)
		var hp2 := Vector2(figs.hero.position.x, figs.hero.position.z)
		var mp2 := Vector2(figs.merc.position.x, figs.merc.position.z)
		nah = minf(nah, hp2.distance_to(mp2))
		if geht.hero and geht.merc:
			zugleich += 1
			if zugleich == 1:
				print("FEHLER zugleich ab Bild %d: Held %s, Söldner %s" % [i, figs.hero.position, figs.merc.position])
		if geht.hero:     # der vordere geht: der hintere steht neben dessen Strecke zum Platz
			var zh := Vector2(figs.hero.home.x, figs.hero.home.z)
			var ab := mp2.distance_to(Geometry2D.get_closest_point_to_segment(mp2, hp2, zh))
			weg_min = minf(weg_min, ab)
			if ab < NAH:
				im_weg += 1
				if im_weg == 1:
					print("FEHLER im Weg ab Bild %d: Söldner %.2f m neben der Strecke des Helden (%s -> %s)" % [i, ab, figs.hero.position, figs.hero.home])
		var da := true
		for id in figs:
			var g = figs[id]
			if Vector2(g.position.x - g.home.x, g.position.z - g.home.z).length() > 0.02 or (g.tween != null and g.tween.is_running() and g.gang != "dreh"):
				da = false
		if da and i > 3:
			an = i
			break
	var fehler := 0
	for id in mess:
		var w: Array = mess[id]
		var dauer: float = (w[1] - w[0] + 1) * dt
		print("%s: los Bild %d, an Bild %d (%.2f s), Weg %.2f m, %.2f m/s, Tempo höchstens %.2f-fach der Schritte, Knick höchstens %.0f°" % [id, w[0], w[1], dauer, w[3], w[3] / maxf(dauer, 0.01), w[2], w[4]])
		if w[0] < 0:
			print("FEHLER %s bewegt sich nicht" % id); fehler += 1
		elif w[2] > GRENZE:
			print("FEHLER %s gleitet" % id); fehler += 1
		if w[4] > KNICK:
			print("FEHLER %s geht eckig (Knick %.0f°)" % [id, w[4]]); fehler += 1
	print("beide an: %s; zugleich %d Bilder; hinterer im Weg des vorderen %d Bilder, kleinster Abstand zur Strecke %.2f m" % [("Bild %d (%.2f s)" % [an, an * dt]) if an >= 0 else "nicht in %.0f s" % BIS_S, zugleich, im_weg, weg_min])
	if an < 0:
		print("FEHLER nicht beide angekommen"); fehler += 1
	if zugleich > 0:
		print("FEHLER nicht nacheinander (%d Bilder beide unterwegs)" % zugleich); fehler += 1
	if im_weg > 0:
		print("FEHLER hinterer wartet nicht seitlich (%d Bilder)" % im_weg); fehler += 1
	print("Abstand Held–Söldner kleinster %.2f m" % nah)
	if nah < NAH:
		print("FEHLER zu nah (unter %.2f m)" % NAH); fehler += 1
	print("TAUSCH1041 %d Fehler" % fehler)
	quit(1 if fehler else 0)
