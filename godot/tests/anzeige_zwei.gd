extends SceneTree
# Kampf-Anzeige, zwei Funde (Plan 27.12.): (1) das Wurfschild („Treffer“) steht nie über einem Gegner, der fällt oder liegt
# (leerer Lebensbalken); (2) der Hinweis unter dem Reaktionsring hat ein dunkles Band hinter sich, damit der äußere Ring nicht
# durch die Schrift läuft. Ohne Bild, ohne Kaufmodelle. Aufruf: im Ordner godot mit -s res://tests/anzeige_zwei.gd;
# maßgeblich die Zeile ANZEIGEZWEI.
const Aufruf = preload("res://kampf/aufruf.gd")
const LIMIT_MS := 60000

var fehler := 0


func pruefe(ok: bool, was: String) -> void:
	print(("gut    " if ok else "FEHLER ") + was)
	if not ok:
		fehler += 1


func _initialize() -> void:
	_lauf.call_deferred()


func _ruhig(k) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LIMIT_MS and (k.busy or k.playing or not k.beats.is_empty() or k.verhuellt):
		await process_frame
	for i in 3:
		await process_frame


func _lauf() -> void:
	var tab = Tabellen.lade()
	var held: Dictionary = tab.probe.FIGHTER.hero
	var a = Aufruf.new()
	root.add_child(a)
	if not a.starte("WOLVES", held.hero, null, "wald", "tag", 2, int(held.hp), -1, 7, Callable(), {"eroeffnung": "HERO_FIRST"}):
		print("ANZEIGEZWEI nicht gestartet")
		quit(1)
		return
	await process_frame
	await process_frame
	var k = a.kampf
	Engine.time_scale = 30.0
	await _ruhig(k)
	var ui = k.ui
	# ein echter Wurf aus dem Kampf: der Held greift an
	k.order(["attack", "wolf1"])
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LIMIT_MS and ui.roll_shown == null:
		if k.ring_open:
			k._answer_ring("NONE")
		await process_frame
	Engine.time_scale = 1.0
	pruefe(ui.roll_shown != null, "der Kampf liefert einen Wurf")
	if ui.roll_shown == null:
		print("ANZEIGEZWEI %d Fehler" % fehler)
		quit(1)
		return
	var wurf: Array = ui.roll_shown.duplicate()
	var ziel: String = String(wurf[0])
	var hp_alt = k.shown.hp.get(ziel)
	# (1) das Schild über dem Stehenden, keins über dem Gefallenen
	ui.dice_on = true
	k.shown.hp[ziel] = maxi(1, int(k.figures[ziel].fighter.hp))
	ui.roll_shown = wurf
	ui.roll_at = ui.uhr.call()
	ui.overlay.queue_redraw()
	await process_frame
	await process_frame
	var schild = ui.get("roll_rect")
	pruefe(schild is Rect2 and schild.has_area(), "über dem Stehenden steht das Schild: %s" % [schild])
	k.shown.hp[ziel] = 0
	ui.roll_at = ui.uhr.call()
	ui.overlay.queue_redraw()
	await process_frame
	await process_frame
	schild = ui.get("roll_rect")
	pruefe(schild is Rect2 and not schild.has_area(), "über dem Gefallenen (Leben 0) steht keins: %s" % [schild])
	if hp_alt == null:
		k.shown.hp.erase(ziel)
	else:
		k.shown.hp[ziel] = hp_alt
	ui.roll_shown = null
	# (2) das Band hinter dem Hinweis unter dem Ring
	var sr: Rect2 = k.scene_rect()
	ui.ring_target = "hero"
	ui.overlay.queue_redraw()
	await process_frame
	await process_frame
	var band = ui.get("hint_rect")
	pruefe(band is Rect2 and band.has_area(), "unter dem Ring liegt ein Band hinter dem Hinweis: %s" % [band])
	if band is Rect2 and band.has_area():
		var grund: float = sr.size.y - 12 * ui.dp     # Grundlinie des Hinweises (kampf_ui.gd _draw_overlay)
		pruefe(band.position.y < grund - ui.font.get_ascent(ui.sp(14)) + 1.0 and band.end.y > grund, "das Band deckt die Schrift in der Höhe: %s um %.1f" % [band, grund])
		pruefe(band.end.y <= sr.size.y + 0.5 and absf(band.get_center().x - sr.size.x * 0.5) < 1.0, "es liegt mittig und in der Szene: %s in %s" % [band, sr])
	ui.ring_target = ""
	ui.overlay.queue_redraw()
	await process_frame
	await process_frame
	band = ui.get("hint_rect")
	pruefe(band is Rect2 and not band.has_area(), "ohne Ring kein Band: %s" % [band])
	print("ANZEIGEZWEI %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
