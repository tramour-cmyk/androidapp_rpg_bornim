# 1589.6 (Chef 29.11., 17:50): Bild der offenen Zielwahl im Probekampf Wolfsrudel, sobald alle Wölfe am Helden stehen und einer
# davon auf einem hinteren Platz (Regeln): wählbare Ziele tragen den hellen Ring (kampf_ui.gd _draw_overlay, _waehlbare).
# Spielt wie reihe_1305 (Held greift das erste erlaubte Ziel an, Söldner Autopilot), Bild in Handygröße.
# Aufruf: BILD=/pfad.png [SEED=7] [WAHL=erste Wahl, die zählt] [ZEIT=Engine.time_scale bis zum Bild] [NAH=Meter statt Angriffsplatz] godot --path godot --fixed-fps 30 --resolution 540x1170 -s res://tests/bild_nahziel_15896.gd
# Zeile BILD15896 mit Platz, Abstand im Bild und wählbar je Wolf; Exit 1, wenn kein solcher Augenblick kam.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const Figur = preload("res://kampf/figur.gd")
const FPS := 30.0

var kf


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _tiefe(id: String) -> float:
	var h = kf.figures["hero"]
	var f = kf.figures[id]
	return Vector2(f.position.x - h.position.x, f.position.z - h.position.z).length()


func _am_helden(id: String, held: String, nah: float) -> bool:
	if nah > 0.0:
		return _tiefe(id) <= nah
	var f = kf.figures[id]
	var h = kf.figures[held]
	return Vector2(f.position.x - h.position.x, f.position.z - h.position.z).length() <= f.angriffsplatz_m(h) + Figur.ZUR_SEITE_M * f._scale()


## 2147: je Wolf ein Schild über dem Kopf: Kennung, Abstand der Arena zum Helden (nah, fern, weit) und wählbar
func _schilder(woelfe: Array, ts: Array, c) -> CanvasLayer:
	var ebene := CanvasLayer.new()
	ebene.layer = 120
	root.add_child(ebene)
	for x in woelfe:
		var l := Label.new()
		l.text = "%s %s\n%s" % [x.id, Arena.abstand(kf.mars, c, x), "wählbar" if ts.has(x) else "nicht wählbar"]
		l.add_theme_font_size_override("font_size", 22)
		l.add_theme_color_override("font_color", Color(1, 0.85, 0.3) if ts.has(x) else Color(0.75, 0.75, 0.8))
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 6)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ebene.add_child(l)
		var sp: Vector2 = kf.screen_of(kf.figures[x.id].position + Vector3(0, 1.3, 0))
		l.position = sp - Vector2(70, 50)
		l.size = Vector2(140, 50)
	return ebene


func _lauf() -> void:
	var s := int(_env("SEED", "7"))
	var nah := float(_env("NAH", "0"))
	seed(s)
	var p = Probe.new()
	p.hero_cls = _env("KLASSE", "FIGHTER")
	p.merc_cls = _env("SOELDNER", "CLERIC")
	p.foe = _env("GEGNER", "WOLVES")
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	kf = p.fight
	kf.mars.find("merc").auto = true
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame
	Engine.time_scale = float(_env("ZEIT", "1"))     # 2147: am Rechner (Software-OpenGL) schneller bis zum Augenblick, Bild bei 1
	var ring_seit := -1
	var n := 0
	var wahlen := 0
	while n < int(FPS) * 400:
		await process_frame
		n += 1
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			break
		if kf.ring_open:
			if ring_seit < 0:
				ring_seit = n
			elif n - ring_seit >= int(kf.RING_MS / 1000.0 * FPS):
				kf._answer_ring(Mars.GOOD)
		else:
			ring_seit = -1
		if kf.busy or kf.playing or not kf.beats.is_empty() or kf.mars.outcome != "ONGOING":
			continue
		if kf.mars.pilot_next():
			kf.go_on()
			continue
		wahlen += 1
		var c = kf.mars.current()
		var ts: Array = kf.mars.targets(c)
		var woelfe: Array = kf.mars.fighters().filter(func(x): return x.side == "FOES" and x.standing() and kf.figures.has(x.id))
		var zeile := []
		for x in woelfe:
			zeile.append("%s %s %.1f m %s (Arena %s, Lücke %.2f m, Reichweite Held %.2f, Wolf %.2f, Weg %s)" % [x.id, "vorn" if x.place.x == Mars.FRONT else "hinten", _tiefe(x.id),
				"wählbar" if ts.has(x) else "nicht wählbar", Arena.abstand(kf.mars, c, x), Arena.luecke(kf.mars, c, x), Arena.reichweite_nah(c),
				Arena.reichweite_nah(x), "frei" if Arena.frei(kf.mars, c, x) else "versperrt"])
		print("Wahl %d (%.1f s): %s" % [wahlen, n / FPS, ", ".join(zeile)])
		# 2147: der Augenblick, wenn jeder Wolf an seinem Angriffsplatz wartet (figur.angriffsplatz_m mit Absetzen plus halber Schritt,
		# wie kampfort._rudel_plaetze), gemessen an den Figuren, gleich für alt und neu; geprüft wird „wählbar“, das Schild zeigt dazu
		# den Abstand der Arena nach DESIGN-GEGNER.md 1 (Sokrates 30.11., 22:10); NAH > 0 setzt stattdessen eine feste Tiefe
		var alle_nah: bool = woelfe.size() >= 2 and woelfe.all(func(x): return _am_helden(x.id, c.id, nah))
		if wahlen >= int(_env("WAHL", "1")) and alle_nah and woelfe.any(func(x): return x.place.x == Mars.BACK):
			Engine.time_scale = 1.0
			kf.ui._set_pick("target")
			kf.ui.refresh()
			var ebene := _schilder(woelfe, ts, c)
			for i in 15:
				await process_frame
			var img: Image = root.get_texture().get_image()
			img.save_png(_env("BILD", "/tmp/bild_15896.png"))
			print("BILD15896 Seed %d Wahl %d (%.1f s), Held %s: %s" % [s, wahlen, n / FPS, c.id, ", ".join(zeile)])
			# 1589.6: BILD_ALT = derselbe Augenblick mit der alten Wahl (arena_an false: targets() nur vordere Reihe, solange dort
			# einer steht, wie main); nur die Wahl ändert sich, Stellung und Ansagen bleiben
			if _env("BILD_ALT", "") != "":
				kf.mars.arena_an = false
				var ts_alt: Array = kf.mars.targets(c)
				ebene.queue_free()
				kf.ui._set_pick("target")
				kf.ui.refresh()
				_schilder(woelfe, ts_alt, c)
				for i in 15:
					await process_frame
				root.get_texture().get_image().save_png(_env("BILD_ALT", ""))
				print("BILD15896 alt (Reihe): %s" % ", ".join(woelfe.map(func(x): return "%s %s" % [x.id, "wählbar" if ts_alt.has(x) else "nicht wählbar"])))
				kf.mars.arena_an = true
			quit(0)
			return
		kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	print("BILD15896 Seed %d: kein Augenblick mit allen Wölfen am Helden (am Angriffsplatz) und einem hinten" % s)
	quit(1)
