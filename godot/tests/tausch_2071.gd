extends "res://tests/am_zug_565.gd"
# 2071 (Systemfrage zu tausch_1041, DESIGN-GEGNER.md 5 „nacheinander, nie ineinander“): Platztausch jedes Paars, das figur.gd
# _wechsel_gehen kennt (Held und Söldner, je Klasse aus probe.gd CLASSES, der Held vorn oder hinten), im Probekampf gegen die
# Wölfe wie tausch_1041. Gemessen je Bild der kleinste Abstand der beiden im ganzen Tausch, vom Befehl bis beide angekommen sind
# (Platz erreicht, kein Gang mehr; höchstens BIS_S), nicht nur feste 200 Bilder (Fritz 28.11., 23:24; Sokrates 21:20 (3)).
# Exit 0 = in jedem Fall beide angekommen und Abstand nie unter NAH (wie tausch_1041: zweimal Figur.HERO_R).
# Aufruf: im Ordner godot --headless --fixed-fps 30 -s res://tests/tausch_2071.gd   (PAARE=ROGUE/FIGHTER/vorn,… nur diese)

const NAH := 0.6
const BIS_S := 40.0
const Probe = preload("res://kampf/probe.gd")

func _fall(held: String, soeldner: String, vorn: bool) -> Array:
	var p = load("res://kampf/probe.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.hero_cls = held
	p.merc_cls = soeldner
	p.foe = "WOLVES"
	p._start(7)
	var t0 := Time.get_ticks_msec()
	while p.fight == null and Time.get_ticks_msec() - t0 < 15000:
		await process_frame
	var k = p.fight
	await create_timer(2.5).timeout
	var aus := ["", INF, -1]
	if not await _warte(k, "PARTY", "hero"):
		aus[0] = "Kampf vorbei"
		p.queue_free()
		if is_instance_valid(k):
			k.queue_free()
		return aus
	var m = k.mars
	var f = m.current()
	# gemessen wird das Gehen, nicht die Regel, wann getauscht werden darf: der Held hat den Tausch noch frei (im Probekampf
	# stand er mit Söldner hinten schon als gezogen da)
	f.moved = false
	if not m.can_swap(f):
		aus[0] = "kein Wechsel"
		p.queue_free()
		if is_instance_valid(k):
			k.queue_free()
		return aus
	# wie tausch_1041: der Söldner direkt hinter (oder vor) dem Helden in derselben Spalte
	var merc = m.find("merc")
	var hp_platz := Vector2i(0 if vorn else 1, f.place.y)
	var mp_platz := Vector2i(1 - hp_platz.x, f.place.y)
	for o in m.fighters():
		if o != merc and o != f and o.side == "PARTY" and (o.place == mp_platz or o.place == hp_platz):
			o.place = merc.place
	f.place = hp_platz
	merc.place = mp_platz
	for o in m.fighters():
		if k.shown.places.has(o.id):
			k.shown.places[o.id] = o.place
	k.stelle_fest.clear()
	k.stelle_platz.clear()
	var figs := {"hero": k.figures["hero"], "merc": k.figures["merc"]}
	var mp: Vector3 = k._spot_pos(merc, mp_platz)
	figs.merc.position = mp
	figs.merc.home = mp
	var hp: Vector3 = k._spot_pos(f, hp_platz)
	figs.hero.position = hp
	figs.hero.home = hp
	# Kampfzweig (07.12.): mit der Ebene hält sie die Punkte (der Platztausch tauscht sie, das Bild geht hin) und das Bild merkt sich den
	# gezeigten Platz (kampfort.ebene_platz); die gesetzte Aufstellung gilt darum auch dort
	if m._ebene_an():
		m.arena_punkte["hero"] = k._arena(hp)
		m.arena_punkte["merc"] = k._arena(mp)
		m.ebene = null
		k.ebene_platz["hero"] = hp_platz
		k.ebene_platz["merc"] = mp_platz
	await create_timer(0.5).timeout
	k.order(["swap", mp_platz, false])
	var nah := INF
	var an := -1
	var ziel := {"hero": figs.hero.home, "merc": figs.merc.home}
	for i in int(BIS_S * 30):
		await process_frame
		var a: Vector3 = figs.hero.position
		var b: Vector3 = figs.merc.position
		nah = minf(nah, Vector2(a.x - b.x, a.z - b.z).length())
		var da := true
		for id in figs:
			var g = figs[id]
			var h: Vector3 = g.home
			if Vector2(g.position.x - h.x, g.position.z - h.z).length() > 0.02 or (g.tween != null and g.tween.is_running() and g.gang != "dreh"):
				da = false
		if da and i > 3:
			an = i
			break
	aus[1] = nah
	aus[2] = an
	p.queue_free()
	if is_instance_valid(k):
		k.queue_free()
	await process_frame
	await process_frame
	return aus

func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var faelle := []
	if OS.get_environment("PAARE") != "":
		for s in OS.get_environment("PAARE").split(","):
			var t := s.split("/")
			faelle.append([t[0], t[1], t[2] == "vorn"])
	else:
		for h in Probe.CLASSES:
			for s in Probe.CLASSES:
				for v in [true, false]:
					faelle.append([h, s, v])
	var fehler := 0
	var kleinster := INF
	for c in faelle:
		var r: Array = await _fall(c[0], c[1], c[2])
		var name := "%s/%s/%s" % [c[0], c[1], "vorn" if c[2] else "hinten"]
		if r[0] != "":
			print("FEHLER 2071 %s: %s" % [name, r[0]]); fehler += 1
			continue
		kleinster = minf(kleinster, r[1])
		var gut: bool = r[2] >= 0 and r[1] >= NAH
		print("%s 2071 %s: kleinster Abstand %.2f m, beide an nach %s" % ["gut   " if gut else "FEHLER", name, r[1], ("%.2f s" % (r[2] / 30.0)) if r[2] >= 0 else "nicht in %.0f s" % BIS_S])
		if not gut:
			fehler += 1
	print("TAUSCH2071 %d Fehler bei %d Fällen, kleinster Abstand %.2f m" % [fehler, faelle.size(), kleinster])
	quit(1 if fehler else 0)
