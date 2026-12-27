extends SceneTree
# Kampf-Anzeige (Plan 27.12.): der Hinweis unter dem Reaktionsring hat ein dunkles Band hinter sich, damit der äußere Ring nicht
# durch die Schrift läuft; das Band bleibt im Schirm. (Das Wurfschild über dem Gefallenen bleibt: Hilfe im Spiel, Bello 27.12., 08:20.) Ohne Bild, ohne Kaufmodelle. Aufruf: im Ordner godot mit -s res://tests/anzeige_zwei.gd;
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
	Engine.time_scale = 1.0
	# das Band hinter dem Hinweis unter dem Ring; der Ring ist wirklich offen (Kampfort und Anzeige)
	var sr: Rect2 = k.scene_rect()
	k.ring_start = k._ring_uhr()
	k.ring_open = true
	ui.ring_open("hero", {})
	pruefe(k.ring_open and ui.ring_target == "hero", "der Ring ist offen")
	ui.overlay.queue_redraw()
	await process_frame
	await process_frame
	var band = ui.get("hint_rect")
	pruefe(band is Rect2 and band.has_area(), "unter dem Ring liegt ein Band hinter dem Hinweis: %s" % [band])
	if band is Rect2 and band.has_area():
		var grund: float = sr.size.y - 12 * ui.dp     # Grundlinie des Hinweises (kampf_ui.gd _draw_overlay)
		pruefe(band.position.y < grund - ui.font.get_ascent(ui.sp(14)) + 1.0 and band.end.y > grund, "das Band deckt die Schrift in der Höhe: %s um %.1f" % [band, grund])
		pruefe(band.end.y <= sr.size.y + 0.5 and absf(band.get_center().x - sr.size.x * 0.5) < 1.0, "es liegt mittig und in der Szene: %s in %s" % [band, sr])
		pruefe(band.position.x >= 0.0 and band.end.x <= sr.size.x, "es ragt links und rechts nicht über den Schirm: %s in %s" % [band, sr])
		var breit: float = ui.font.get_string_size(ui.t("Tippen, wenn der große Ring auf dem kleinen liegt", "Tap when the large ring lies on the small one"), HORIZONTAL_ALIGNMENT_LEFT, -1, ui.sp(14)).x
		pruefe(band.size.x >= minf(breit, sr.size.x), "es ist mindestens so breit wie die Schrift: %.1f bei %.1f" % [band.size.x, breit])
	k.ring_open = false
	ui.ring_close()
	ui.overlay.queue_redraw()
	await process_frame
	await process_frame
	band = ui.get("hint_rect")
	pruefe(band is Rect2 and not band.has_area(), "ohne Ring kein Band: %s" % [band])
	print("ANZEIGEZWEI %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
