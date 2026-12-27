extends SceneTree
# Fund im Krogg-Film (Bello 27.12., 11:21): das rote „Verpasst“ nach dem Ring lag auf der Ansage des Gegners („! Morgenstern“),
# beides unlesbar. Das Urteil steht jetzt direkt unter der Zugleiste, die Antwort der Klasse darunter, und keine Ansage liegt
# darauf; geprüft bei großem (Krogg) und kleinem Gegner (Goblins). Ohne Bild, ohne Kaufmodelle.
# Aufruf: im Ordner godot mit -s res://tests/verpasst_ansage.gd; maßgeblich die Zeile VERPASSTANSAGE.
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


## das Wort des Urteils, wie es im Bild steht: mittig in seiner Zeile
func _wort(ui) -> Rect2:
	var w: float = ui.font.get_string_size(ui.verdict.text, HORIZONTAL_ALIGNMENT_LEFT, -1, ui.sp(20)).x
	var g: Rect2 = ui.verdict.get_rect()
	return Rect2(g.get_center().x - w * 0.5, g.position.y, w, g.size.y)


func _kampf(gegner: String) -> void:
	var tab = Tabellen.lade()
	var held: Dictionary = tab.probe.FIGHTER.hero
	var a = Aufruf.new()
	root.add_child(a)
	if not a.starte(gegner, held.hero, null, "wald", "tag", 2, int(held.hp), -1, 7, Callable(), {"eroeffnung": "HERO_FIRST"}):
		pruefe(false, "%s: Kampf startet" % gegner)
		return
	await process_frame
	await process_frame
	var k = a.kampf
	Engine.time_scale = 30.0
	await _ruhig(k)
	Engine.time_scale = 1.0
	var ui = k.ui
	var feind: String = ""
	for id in k.figures:
		if k.figures[id].fighter.side == "FOES" and feind == "":
			feind = String(id)
	pruefe(k.shown.intents.has(feind), "%s: %s hat eine Ansage" % [gegner, feind])
	ui.ring_verdict("NONE")
	ui.verdict_antwort.text = ui.t("Probe: die Antwort der Klasse steht unter dem Urteil.", "Probe: the class answer stands below the verdict.")
	ui.verdict_antwort.visible = true
	var schlecht := 0
	var bilder := 0
	var t0 := Time.get_ticks_msec()
	while ui.verdict.visible and Time.get_ticks_msec() - t0 < 5000:
		ui.overlay.queue_redraw()
		await process_frame
		if not ui.verdict.visible:
			break
		bilder += 1
		var sperre: Array = [_wort(ui), ui.verdict_antwort.get_rect()]
		for r in ui.sign_rects:
			for s: Rect2 in sperre:
				if (r as Rect2).intersects(s):
					schlecht += 1
		if bilder == 3:
			var w := _wort(ui)
			pruefe(absf(w.position.y - ui.oben_frei()) < 1.0, "%s: das Urteil steht direkt unter der Zugleiste: %.1f bei %.1f" % [gegner, w.position.y, ui.oben_frei()])
			pruefe(w.position.y >= ui.turns_bottom, "%s: es liegt nicht auf der Zugleiste (%.1f, Leiste bis %.1f)" % [gegner, w.position.y, ui.turns_bottom])
			pruefe(w.size.y <= ui.sp(20) * 2.0, "%s: seine Zeile ist kompakt: %.1f hoch" % [gegner, w.size.y])
			var an: Rect2 = ui.verdict_antwort.get_rect()
			pruefe(an.position.y >= w.end.y - 1.0, "%s: die Antwort steht darunter: %s unter %s" % [gegner, an, w])
			print("LAGE %s Urteil %s Antwort %s Ansagen %s" % [gegner, w, an, ui.sign_rects])
	pruefe(bilder >= 3, "%s: das Urteil stand %d Bilder lang" % [gegner, bilder])
	pruefe(schlecht == 0, "%s: keine Ansage liegt auf Urteil oder Antwort (%d Überschneidungen in %d Bildern)" % [gegner, schlecht, bilder])
	a.queue_free()
	await process_frame
	await process_frame


func _lauf() -> void:
	for g in ["KROGG", "GOBLINS"]:
		await _kampf(g)
	print("VERPASSTANSAGE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
