extends SceneTree
# Fund 27.12. (Messung zu verpasst_ansage, Bello 15:58): bei Schriftgröße 1,3 des Handys und vier Kämpfern bricht die Zugleiste in
# eine zweite Zeile um; oben_frei() rechnete fest mit einer Zeile, das Urteil und die Ansagen standen auf Höhe der zweiten Zeile.
# Jetzt rechnet oben_frei() mit der echten Unterkante der Leiste (turns_bottom). Geprüft im Hochformat des Handys mit drei Goblins:
# bei Schrift 1,3 (gesetzt wie am Gerät: Stil.schriftfaktor und Stil.SP) stehen Urteil, Antwort und jede Ansage unter der Leiste;
# bei 1,0 (Leiste einzeilig) bleibt die Lage wie vorher (Zeile LAGE zum Vergleich). Braucht die gebauten Modelle wie verpasst_ansage (fehlen sie: Fehler, nur im Kerntest übersprungen).
# Aufruf: im Ordner godot mit -s res://tests/urteil_leiste.gd; maßgeblich die Zeile URTEILLEISTE.
const Aufruf = preload("res://kampf/aufruf.gd")
const LIMIT_MS := 60000
const MODELLE := ["res://kampf/daten/goblin-info.json"]
const SCHIRM := Vector2i(1080, 2340)
const SCHRIFTEN := [1.0, 1.3]

var fehler := 0


func pruefe(ok: bool, was: String) -> void:
	print(("gut    " if ok else "FEHLER ") + was)
	if not ok:
		fehler += 1


func _initialize() -> void:
	_lauf.call_deferred()


func _fall(faktor: float) -> void:
	Stil.schriftfaktor = faktor
	Stil.SP = AktionsKnopf.DP * 1.04 * faktor
	var tab = Tabellen.lade()
	var held: Dictionary = tab.probe.FIGHTER.hero
	var a = Aufruf.new()
	root.add_child(a)
	var fall := "Schrift %.1f" % faktor
	if not a.starte("GOBLINS", held.hero, null, "wald", "tag", 2, int(held.hp), -1, 7, Callable(), {"eroeffnung": "HERO_FIRST"}):
		pruefe(false, "%s: Kampf startet" % fall)
		return
	await process_frame
	await process_frame
	var k = a.kampf
	Engine.time_scale = 30.0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LIMIT_MS and (k.busy or k.playing or not k.beats.is_empty() or k.verhuellt):
		await process_frame
	Engine.time_scale = 1.0
	var ui = k.ui
	var feind: String = ""
	for id in k.figures:
		if k.figures[id].fighter.side == "FOES" and feind == "":
			feind = String(id)
	ui.ring_verdict("PERFECT")
	ui.ring_folge({"actor": feind, "roll": ["ATTACK", 0, 0, 0, true], "answer": true, "text": ui.t("Probe: kurz.", "Probe: short.")})
	for i in 4:
		ui.overlay.queue_redraw()
		await process_frame
	var eine_zeile: float = ui.turns_top + ui.sp(13) * 1.35 + 4 * ui.dp
	var zeilen := 1 if ui.turns_bottom <= eine_zeile + 0.5 else 2
	pruefe(zeilen == (1 if faktor == 1.0 else 2), "%s: Zugleiste %d-zeilig (bis %.1f, eine Zeile bis %.1f)" % [fall, zeilen, ui.turns_bottom, eine_zeile])
	pruefe(ui.verdict.visible and ui.verdict_antwort.visible, "%s: Urteil und Antwort stehen" % fall)
	pruefe(ui.oben_frei() >= ui.turns_bottom + 4 * ui.dp - 0.5, "%s: oben_frei %.1f liegt unter der Leiste (bis %.1f)" % [fall, ui.oben_frei(), ui.turns_bottom])
	pruefe(ui.verdict.position.y >= ui.turns_bottom, "%s: das Urteil (ab %.1f) steht unter der Leiste (bis %.1f)" % [fall, ui.verdict.position.y, ui.turns_bottom])
	pruefe(ui.verdict_antwort.position.y >= ui.verdict.position.y + ui.verdict.size.y - 1.0, "%s: die Antwort steht unter dem Urteil" % fall)
	var drauf := 0
	for r0 in ui.sign_rects:
		if (r0 as Rect2).position.y < ui.turns_bottom:
			drauf += 1
	pruefe(not ui.sign_rects.is_empty() and drauf == 0, "%s: keine der %d Ansagen steht auf Höhe der Leiste (%d)" % [fall, ui.sign_rects.size(), drauf])
	print("LAGE %s oben_frei %.3f Urteil %s Antwort %s Ansagen %s" % [fall, ui.oben_frei(), ui.verdict.get_rect(), ui.verdict_antwort.get_rect(), ui.sign_rects])
	k.queue_free()
	a.queue_free()
	await process_frame
	await process_frame


func _lauf() -> void:
	var ohne: Array = MODELLE.filter(func(p: String) -> bool: return not FileAccess.file_exists(p))
	if not ohne.is_empty():
		if OS.get_environment("KERNTEST") != "1":     # nur der Kerntest (tools/godot/logik.py) läuft ohne gebaute Modelle
			pruefe(false, "die gebauten Modelle fehlen %s; überspringen darf nur der Kerntest (KERNTEST=1)" % [ohne])
			print("URTEILLEISTE %d Fehler" % fehler)
			quit(1)
			return
		print("URTEILLEISTE übersprungen: Modelle fehlen %s" % [ohne])
		quit(0)
		return
	DisplayServer.window_set_size(SCHIRM)
	root.size = SCHIRM
	for f: float in SCHRIFTEN:
		await _fall(f)
	Stil.schriftfaktor = 1.0
	Stil.SP = AktionsKnopf.DP * 1.04
	print("URTEILLEISTE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
