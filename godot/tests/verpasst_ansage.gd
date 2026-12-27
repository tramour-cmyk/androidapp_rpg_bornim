extends SceneTree
# Fund im Krogg-Film (Bello 27.12., 11:21): das rote „Verpasst“ nach dem Ring lag auf der Ansage des Gegners („! Morgenstern“),
# beides unlesbar. Das Urteil steht jetzt direkt unter der Zugleiste, die Antwort der Klasse darunter, und keine Ansage liegt
# darauf; geprüft bei großem (Krogg) und kleinem Gegner (Goblins), je „Verpasst“, „Gut“ mit kurzer und „Perfekt“ mit längerer
# Antwort über ring_folge, in jedem Bild (Gegenprüfung Gemini 27.12., 11:54). Ohne Bild.
# Braucht die gebauten Modelle der Gegner (kampf/daten/<art>-info.json, MODELLE): ohne sie rechnet die Figur den Kopf des Goblins in
# Menschenhöhe (figur.gd head), die Ansagen stehen zu hoch und finden neben Urteil und Antwort keinen Platz (Geminis Linux-Lauf
# 27.12., 13:40: 616 Überschneidungen). Fehlen sie, ist das ein Fehler (Bauserver nach dem Bau, Aufruf von Hand). Nur der
# Kerntest (tools/godot/logik.py setzt KERNTEST=1, am Rechner und auf main ohne Kaufmodelle) meldet dann „VERPASSTANSAGE übersprungen:
# Modelle fehlen“, Exit 0 (Fund Rostock 27.12.: der Kerntest auf main war deshalb rot).
# Nicht geprüft: Marken am Rand; eine Antwort über mehrere Zeilen (ohne Bild ist der Schirm quer und die Schrift groß, dann
# bleibt für drei Ansagen kein freier Platz).
# Aufruf: im Ordner godot mit -s res://tests/verpasst_ansage.gd; maßgeblich die Zeile VERPASSTANSAGE.
const Aufruf = preload("res://kampf/aufruf.gd")
const LIMIT_MS := 60000
const MODELLE := ["res://kampf/daten/goblin-info.json", "res://kampf/daten/bugbear-info.json"]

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


## die Antwort der Klasse, wie sie im Bild steht: ihre Zeilen mittig, so breit wie die längste
func _antwort(ui) -> Rect2:
	var g: Rect2 = ui.verdict_antwort.get_rect()
	var w: float = minf(ui.font.get_multiline_string_size(ui.verdict_antwort.text, HORIZONTAL_ALIGNMENT_LEFT, g.size.x, ui.sp(15)).x, g.size.x)
	return Rect2(g.get_center().x - w * 0.5, g.position.y, w, g.size.y)


## ein Urteil ([art]) über den echten Weg: ring_verdict, dann die Meldung nach dem Ring (ring_folge) mit der Antwort [antwort];
## jedes Bild, solange es steht: Lage von Urteil und Antwort, keine Ansage darauf (samt Umriss der Schrift), alles im Schirm
func _urteil(k, gegner: String, feind: String, art: String, antwort: String, verfehlt: bool) -> void:
	var ui = k.ui
	var fall := "%s %s" % [gegner, art]
	var sr: Rect2 = k.scene_rect()
	var vs: Vector2 = ui.get_viewport().get_visible_rect().size
	var umriss: float = int(4 * ui.dp)     # outline_size der beiden Labels (kampf_ui.gd)
	ui.ring_verdict(art)
	if antwort != "" or verfehlt:
		ui.ring_folge({"actor": feind, "roll": ["ATTACK", 0, 0, 0, not verfehlt], "answer": antwort != "", "text": antwort})
	pruefe(ui.verdict.visible, "%s: das Urteil steht" % fall)
	pruefe(ui.verdict_antwort.visible == (antwort != ""), "%s: die Antwort steht nur, wenn es eine gibt" % fall)
	if art == "GOOD" and verfehlt:
		pruefe(ui.verdict.text == ui.t("Gut", "Good"), "%s: verfehlt der Schlag ohnehin, steht nur das Wort: „%s“" % [fall, ui.verdict.text])
	var schlecht := 0
	var lage := 0
	var rand := 0
	var leer := 0
	var bilder := 0
	var t0 := Time.get_ticks_msec()
	while ui.verdict.visible and Time.get_ticks_msec() - t0 < 5000:
		ui.overlay.queue_redraw()
		await process_frame
		if not ui.verdict.visible:
			break
		bilder += 1
		var w := _wort(ui)
		var sperre: Array = [w.grow(umriss)]
		if absf(w.position.y - ui.oben_frei()) >= 1.0 or w.position.y < ui.turns_bottom or w.size.y > ui.sp(20) * 2.0 or w.position.x < 0.0 or w.end.x > vs.x:
			lage += 1
		if ui.verdict_antwort.visible:
			var an := _antwort(ui)
			sperre.append(an.grow(umriss))
			if an.position.y < w.end.y - 1.0 or an.position.x < 0.0 or an.end.x > vs.x or an.end.y > sr.size.y:
				lage += 1
		if ui.sign_rects.is_empty():
			leer += 1
		for r0 in ui.sign_rects:
			var r: Rect2 = r0
			if r.position.x < -0.5 or r.end.x > sr.size.x + 0.5 or r.position.y < ui.oben_frei() - 0.5 or r.end.y > sr.size.y - 4 * ui.dp + 0.5:
				rand += 1
			for s: Rect2 in sperre:
				if r.intersects(s):
					schlecht += 1
		if bilder == 3:
			print("LAGE %s Urteil %s Antwort %s Ansagen %s" % [fall, w, _antwort(ui) if ui.verdict_antwort.visible else "-", ui.sign_rects])
	pruefe(bilder >= 3, "%s: das Urteil stand %d Bilder lang" % [fall, bilder])
	pruefe(leer == 0, "%s: in jedem Bild steht eine Ansage (%d Bilder ohne)" % [fall, leer])
	pruefe(lage == 0, "%s: Urteil direkt unter der Zugleiste, eine Zeile hoch, Antwort darunter, beides im Schirm (%d Bilder falsch)" % [fall, lage])
	pruefe(schlecht == 0, "%s: keine Ansage liegt auf Urteil oder Antwort samt Umriss (%d Überschneidungen in %d Bildern)" % [fall, schlecht, bilder])
	pruefe(rand == 0, "%s: jede Ansage bleibt im Schirm unter der Zugleiste (%d daneben)" % [fall, rand])
	await process_frame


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
	var kurz: String = ui.t("Probe: kurz.", "Probe: short.")
	var lang_: String = ui.t("Probe: die Antwort der Klasse steht unter dem Urteil.", "Probe: the class answer stands below the verdict.")
	await _urteil(k, gegner, feind, "NONE", "", false)
	await _urteil(k, gegner, feind, "GOOD", kurz, true)
	# eine kurze Antwort sperrt nur ihre Schrift, nicht die ganze Zeile
	ui.ring_verdict("GOOD")
	ui.ring_folge({"actor": feind, "roll": ["ATTACK", 0, 0, 0, true], "answer": true, "text": kurz})
	await process_frame
	await process_frame
	var rs: Array = ui.urteil_rects()
	pruefe(rs.size() == 2, "%s: Urteil und Antwort sind gesperrt (%d Rechtecke)" % [gegner, rs.size()])
	if rs.size() == 2:
		var soll := _antwort(ui)
		var ist: Rect2 = rs[1]
		pruefe(ist.encloses(soll) and ist.size.x <= soll.size.x + 2 * 4 * ui.dp + 1.0, "%s: die kurze Antwort sperrt nur ihre Schrift samt Umriss: %.1f breit bei Schrift %.1f, Zeile %.1f" % [gegner, ist.size.x, soll.size.x, ui.verdict_antwort.size.x])
		var wort := _wort(ui)
		pruefe((rs[0] as Rect2).encloses(wort) and (rs[0] as Rect2).size.x <= wort.size.x + 2 * 4 * ui.dp + 1.0, "%s: das Wort ist samt Umriss gesperrt: %s um %s" % [gegner, rs[0], wort])
	while ui.verdict.visible:
		await process_frame
	await _urteil(k, gegner, feind, "PERFECT", lang_, false)
	# der Kampfort hängt an der Wurzel (aufruf.gd starte) und räumt sich im Spiel erst an seinem Ende selbst ab (kampfort.gd); hier
	# endet der Kampf nicht, darum räumt der Test ihn ab, sonst stehen Figuren und Ansagen des ersten Kampfs im zweiten (Fund 27.12.)
	k.queue_free()
	a.queue_free()
	await process_frame
	await process_frame


func _lauf() -> void:
	var ohne: Array = MODELLE.filter(func(p: String) -> bool: return not FileAccess.file_exists(p))
	if not ohne.is_empty():
		if OS.get_environment("KERNTEST") != "1":     # nur der Kerntest (tools/godot/logik.py) läuft ohne gebaute Modelle
			pruefe(false, "die gebauten Modelle fehlen %s; überspringen darf nur der Kerntest (KERNTEST=1)" % [ohne])
			print("VERPASSTANSAGE %d Fehler" % fehler)
			quit(1)
			return
		print("VERPASSTANSAGE übersprungen: Modelle fehlen %s" % [ohne])
		quit(0)
		return
	for g in ["KROGG", "GOBLINS"]:
		await _kampf(g)
	print("VERPASSTANSAGE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
