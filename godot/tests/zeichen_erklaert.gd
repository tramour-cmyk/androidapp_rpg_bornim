extends "res://tests/schleichen_karte.gd"
# Weißes und rotes Ausrufezeichen erklärt (Chef 29.12.): der Hinweis einmal je Spielstand beim ersten Schleichen, der Absatz im Handbuch,
# beides wortgetreu aus der Quelle, deutsch und englisch; und ob die Sätze an der echten Herde stimmen. Ohne Bild, im Flüsterwald.
# Die Zahlen im Test sind nur Aufstellungen. Aufruf: im Ordner godot ohne --fixed-fps (die Meldung zählt echte Zeit) mit -s res://tests/zeichen_erklaert.gd; maßgeblich ist ZEICHENERKLAERT.

const QUELLE := "../docs/STORY-SCHLEICHEN-ZEICHEN.md"
const HANDBUCH := "../docs/STORY-HANDBUCH-2.md"

## Nr. -> {de, en} aus den dreispaltigen Tabellen der Quelle
func saetze() -> Dictionary:
	var r := {}
	for z: String in FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join(QUELLE)).split("\n"):
		var s := z.strip_edges().trim_prefix("|").trim_suffix("|").split("|")
		if s.size() == 3 and s[0].strip_edges().is_valid_int(): r[int(s[0])] = {"de": s[1].strip_edges(), "en": s[2].strip_edges()}
	return r

func notiz() -> String:
	var f: PanelContainer = spiel.ui.notiz_feld
	return (f.get_child(0) as Label).text if f != null else ""

func _lauf() -> void:
	root.size = Vector2i(1080, 2340)     # hochkant wie am Handy
	Sprache.setze("de")
	var q := saetze()
	pruefe(q.size() == 9, "die Quelle hat neun Sätze: %d" % q.size())
	if q.size() != 9: _schluss(); return
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	_handbuch(q)     # die Texte lädt erst das Spiel
	await _breite()
	spiel.betrete("forest", Vector2i(16, 9), "DOWN")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	h = spiel.herde
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, e, w): angriffe.append([m, e, w]))
	spiel.set_process(false)
	await _dauer(q[9])
	await _hinweis(q[9])
	# dasselbe mit der größten Schrift des Handys
	var normal := [Stil.schriftfaktor, Stil.SP]
	Stil.schriftfaktor = float(Brs.lade()["anzeige"]["schrift_hoechstens"])
	Stil.SP = normal[1] * Stil.schriftfaktor / normal[0]
	spiel.ui.notiz_feld.free(); spiel.ui.notiz_feld = null
	await _hinweis(q[9])
	Stil.schriftfaktor = normal[0]; Stil.SP = normal[1]
	_stimmt()
	_schluss()

func _schluss() -> void:
	print("ZEICHENERKLAERT %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _handbuch(q: Dictionary) -> void:
	var quelle := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join(HANDBUCH))
	for sp in ["de", "en"]:
		Sprache.setze(sp)
		var absatz := " ".join(range(1, 8).map(func(n: int) -> String: return q[n][sp]))
		var teile := Menue.anleitung_teile()
		var i := teile.find(absatz)
		pruefe(i > 0 and teile.count(absatz) == 1, "%s: der Absatz steht wortgetreu und einmal im Handbuch (Stelle %d)" % [sp, i])
		var davor := String(teile[i - 1]) if i > 0 else ""
		pruefe(davor.begins_with("**Aus dem Schatten.**" if sp == "de" else "**From the shadows.**") and davor.ends_with(" " + q[8][sp]), "%s: davor „Aus dem Schatten“, am Ende mit dem Satz zur Last" % sp)
		pruefe(quelle.contains(absatz) and davor != "" and quelle.contains(davor), "%s: docs/STORY-HANDBUCH-2.md gleich" % sp)
	Sprache.setze("de")

## keine Überschrift ist breiter als die Seite, bei keiner Schrift, auch im Kampfteil hinter „?“
func _breite() -> void:
	var normal := [Stil.schriftfaktor, Stil.SP]
	var platz := 1080 - 2 * int(24 * AktionsKnopf.DP)
	for f in [1.0, float(Brs.lade()["anzeige"]["schrift_hoechstens"])]:
		Stil.schriftfaktor = f; Stil.SP = normal[1] * f / normal[0]
		for sp in ["de", "en"]:
			Sprache.setze(sp)
			for kampf in [false, true]:
				var v := VBoxContainer.new()
				root.add_child(v)
				v.size.x = platz
				Menue.absaetze(v, Menue.anleitung_teile(kampf))
				for i in 3: await process_frame
				pruefe(v.size.x <= platz, "%s, Schrift %.1f, %s: Seite %d breit, Platz %d" % [sp, f, "Kampfteil" if kampf else "Handbuch", v.size.x, platz])
				v.free()
	Stil.schriftfaktor = normal[0]; Stil.SP = normal[1]
	Sprache.setze("de")

## er steht so lange wie in den Daten; verdrängt ihn vorher eine andere Meldung, kommt er beim nächsten Schleichen wieder
func _dauer(soll: Dictionary) -> void:
	var ui: Steuerung = spiel.ui
	var a: Dictionary = Brs.lade()["anzeige"]
	var kurz_s := int(a["meldung_lang_ms"]) / 1000.0
	var neu: Dictionary = spiel.zustand.flaggen.duplicate()
	schleiche(true)
	await create_timer(kurz_s / 2).timeout
	ui.kurz("-")
	await create_timer(kurz_s).timeout
	pruefe(not spiel.zustand.has(Schleichen.HINWEIS_FLAGGE), "zu früh verdrängt: nicht gemerkt")
	schleiche(false)
	var t0 := Time.get_ticks_msec()
	schleiche(true)
	pruefe(notiz() == soll["de"], "beim nächsten Schleichen kommt er wieder")
	await create_timer(kurz_s + 0.5).timeout
	pruefe(ui.zeigt_kurz(soll["de"]) and spiel.zustand.has(Schleichen.HINWEIS_FLAGGE), "nach %.1f s steht er noch und ist gemerkt" % (kurz_s + 0.5))
	while ui.notiz_feld.visible and Time.get_ticks_msec() - t0 < 20000: await process_frame
	var stand := Time.get_ticks_msec() - t0
	pruefe(stand >= int(a["hinweis_zeichen_ms"]) and stand < int(a["hinweis_zeichen_ms"]) + 1500, "er steht %d ms, soll %d" % [stand, int(a["hinweis_zeichen_ms"])])
	schleiche(false)
	spiel.zustand.flaggen = neu

func _hinweis(soll: Dictionary) -> void:
	var ui: Steuerung = spiel.ui
	var neu: Dictionary = spiel.zustand.flaggen.duplicate()
	neu.erase(Schleichen.HINWEIS_FLAGGE)
	for sp in ["de", "en"]:
		Sprache.setze(sp)
		spiel.zustand.flaggen = neu.duplicate()
		# verhindert (Last): der Satz zur Last, der Hinweis bleibt für das erste wirkliche Schleichen
		spiel.zustand.taschen["wolf_pelt"] = 9999
		spiel.schleichen_um()
		pruefe(not spiel.held.schleicht and notiz() != soll[sp] and spiel.zustand.flaggen == neu, "%s: verhindertes Schleichen verbraucht den Hinweis nicht" % sp)
		spiel.zustand.taschen.erase("wolf_pelt")
		schleiche(true)
		pruefe(notiz() == soll[sp], "%s: beim ersten Schleichen der Satz der Quelle: „%s“" % [sp, notiz()])
		for i in 3: await process_frame
		pruefe(spiel.held.schleicht and not ui.spricht() and not ui.waehlt(), "%s: das Schleichen läuft weiter, kein Fenster" % sp)
		var f := ui.notiz_feld.get_global_rect()
		var held_da: Vector2 = root.get_camera_3d().unproject_position(spiel.held.global_position + Vector3(0, 1, 0))
		pruefe(ui.notiz_feld.visible and ui.notiz_feld.mouse_filter == Control.MOUSE_FILTER_IGNORE and root.get_visible_rect().encloses(f) and not f.has_point(held_da)
			and not f.intersects(ui.schleich_knopf.get_global_rect()) and not f.intersects(ui.leiste.get_global_rect()), "%s: sichtbar, fängt keinen Tipp ab, frei von Held, Taste und Leiste: %s" % [sp, f])
		schleiche(false)
		await create_timer(int(Brs.lade()["anzeige"]["meldung_lang_ms"]) / 1000.0 + 0.2).timeout
		pruefe(ui.zeigt_kurz(soll[sp]) and spiel.zustand.has(Schleichen.HINWEIS_FLAGGE), "%s: lange genug gestanden, gemerkt" % sp)
		ui.kurz("-")
		schleiche(true)
		pruefe(notiz() == "-", "%s: beim zweiten Mal nicht mehr" % sp)
		schleiche(false)
		var z := Zustand.aus_daten(JSON.parse_string(JSON.stringify(spiel.zustand.als_daten())))
		spiel.zustand.flaggen = z.flaggen
		schleiche(true)
		pruefe(notiz() == "-", "%s: auch nach Speichern und Laden nicht mehr" % sp)
		schleiche(false)
	Sprache.setze("de")

## was die Sätze sagen, an der echten Herde
func _stimmt() -> void:
	geuebt(10)
	var t := Vector2i(15, 9)
	schleiche(true)
	# 1, 2: hinter ihm gehend fällt er auf (weiß), bleibt er stehen, beruhigt sich der Gegner
	var s := stelle("goblin", t, Vector2i(0, -1), t + Vector2i(0, 2))
	s.naechst_ms = h.jetzt + 60000
	spiel.held.richtung = Vector3(0, 0, -1)
	for i in 4: h._horche(s, 0.05, spiel.held.position, true)
	pruefe(s.ausruf.visible and s.ausruf.modulate != Streuner.AUSRUF_ROT and s.verdacht > 0.0, "gehend hinter ihm: weißes Zeichen (%.2f)" % s.verdacht)
	# 3, 9: solange es weiß ist, beginnt der Held
	s.blick = Vector2i(1, 0)     # nicht der Blick des Helden: von hinten begönne er auch aufrecht
	pruefe(h.eroeffnung(s) == "HERO_FIRST", "weiß: der Held ist zuerst am Zug")
	spiel.held.richtung = Vector3.ZERO
	for i in 60: h._horche(s, 0.05, spiel.held.position, true)
	pruefe(s.verdacht == 0.0 and not s.stutzt and not s.jagt, "er bleibt stehen: der Gegner beruhigt sich (%.2f)" % s.verdacht)
	# 4: rot, er jagt, und lässt ab, wenn der Held weit genug weg ist
	s = stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 2))
	var a := schau(s, 60, func() -> bool: return s.jagt)
	s.blick = Vector2i(1, 0)
	pruefe(a[0].has("r") and s.jagt and h.eroeffnung(s) == "NORMAL", "rot: entdeckt, er jagt, der Held beginnt nicht")
	spiel.held.setze(t + Vector2i(0, 4), "DOWN")
	zeit(0.5)
	pruefe(s.jagt or not angriffe.is_empty(), "nahe bei ihm jagt er weiter")
	s = stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 2))
	schau(s, 60, func() -> bool: return s.jagt)
	spiel.held.setze(t + Vector2i(0, 12), "DOWN")
	zeit(2.0)
	pruefe(not s.jagt and angriffe.is_empty(), "weit genug weg: er lässt ab")
	# 5: die Ratte jagt nie, geduckt wie aufrecht, auch nach der Entdeckung; ihr Zeichen verschwindet und wird nie rot
	for an in [true, false]:
		schleiche(an)
		s = stelle("giant_rat", t, Vector2i(0, 1), t + Vector2i(0, 2))
		s.naechst_ms = h.jetzt + 60000
		a = schau(s, 200)
		pruefe(a[2] < 0 and not a[0].has("r") and a[0].back() == "" and (not an or (a[0][0] == "w" and s.weiss_es)), "Ratte, geduckt %s: nie Jagd, nie rot, Zeichen weg" % an)
	# 6: von hinten erst aus der Nähe
	schleiche(true)
	var ab := []
	for blick in [Vector2i(0, 1), Vector2i(0, -1)]:
		var weit := 0.0
		for i in range(1, 60):
			s = stelle("goblin", t, blick, t)
			spiel.held.richtung = Vector3(0, 0, 1)
			h._horche(s, 0.05, s.position + Vector3(0, 0, i * 0.1 * Karte.TS), true)
			if s.stutzt: weit = i * 0.1
		ab.append(weit)
	pruefe(ab[1] > 0.0 and ab[1] < ab[0], "von hinten näher als von vorn (Felder vorn, hinten): %s" % [ab])
	spiel.held.richtung = Vector3.ZERO
	schleiche(false)
