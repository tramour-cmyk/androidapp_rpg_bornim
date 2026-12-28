extends SceneTree
# 28.12. (Bello 14:47, Handbuch-Abgleich): die Oberfläche bietet und verspricht nur, was gilt, durch die echte Oberfläche:
#  1. Flammenfächer trifft die vordere Reihe, solange dort einer steht (mars.gd _brs_wirke): „Reihe hinten“ steht dann nicht zur Wahl,
#     auch nicht beim Tipp auf die Figur; ohne vordere Reihe schon. Bei der Glutkugel zählt die Wahl, beide Reihen stehen da.
#  2. Fluchtwarnung: bei der Flucht schützt Wehr nicht (kerbe.gd held_zug _setzt_nach mit wehr=false), die Zeile verspricht es nicht;
#     beim Lösen bleibt [kl.warnung] mit der Wehr.
# Aufruf: im Ordner godot, --headless -s res://tests/angebot_gilt.gd   (Exit 0 = alles wie Soll)
const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
const LIMIT_MS := 60000

var fehler := 0


func _soll(ok: bool, was: String) -> void:
	print(("gut    " if ok else "FEHLER ") + was)
	if not ok:
		fehler += 1


func _initialize() -> void:
	_lauf.call_deferred()


func _ruhig(k: Variant) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LIMIT_MS and (k.busy or k.playing or not k.beats.is_empty() or k.verhuellt):
		await process_frame
	for i in 3:
		await process_frame


## die Reihen, die die Leiste und der Tipp auf eine Figur für [zauber] anbieten: [Knöpfe vorn, Knöpfe hinten, Figuren hinten]
func _reihen(ui: Variant, f: Variant, zauber: String) -> Array:
	ui.pick = "skill_at"
	ui.pick_arg = zauber
	ui.refresh()
	await process_frame
	var tx: Array = ui.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return (b as Button).is_visible_in_tree()).map(func(b: Node) -> String: return (b as Button).text.to_lower())
	return [tx.filter(func(t: String) -> bool: return t.contains("reihe vorn")).size(), tx.filter(func(t: String) -> bool: return t.contains("reihe hinten")).size(),
		ui._waehlbare(f).filter(func(x: Variant) -> bool: return x.place.x == Mars.BACK).size()]


func _lauf() -> void:
	var tab = Tabellen.lade()
	var held: Dictionary = tab.probe.FIGHTER.hero
	var a = Aufruf.new()
	root.add_child(a)
	if not a.starte("WOLVES", held.hero, null, "wald", "tag", 2, int(held.hp), -1, 7, Callable(), {"eroeffnung": "HERO_FIRST"}):
		print("ANGEBOT nicht gestartet")
		quit(1)
		return
	await process_frame
	await process_frame
	var k = a.kampf
	Engine.time_scale = 30.0
	await _ruhig(k)
	Engine.time_scale = 1.0
	var ui = k.ui
	var m = k.mars
	var f = m.current()
	var wo: Array = m.feinde(f)
	_soll(f != null and f.id == "hero" and wo.size() >= 2, "Held am Zug, %d Gegner" % wo.size())
	if fehler > 0:
		quit(1)
		return
	for i in wo.size():
		wo[i].place = Vector2i(Mars.FRONT if i == 0 else Mars.BACK, i)
	var r: Array = await _reihen(ui, f, "Z_FAECHER")
	_soll(r[0] == 1 and r[1] == 0 and r[2] == 0, "Flammenfächer, vorn steht einer: vorn %d, hinten %d, Tipp hinten %d (Soll 1, 0, 0)" % r)
	r = await _reihen(ui, f, "Z_GLUT")
	_soll(r[0] == 1 and r[1] == wo.size() - 1 and r[2] == wo.size() - 1, "Glutkugel: vorn %d, hinten %d, Tipp hinten %d" % r)
	wo[0].place = Vector2i(Mars.BACK, 0)
	r = await _reihen(ui, f, "Z_FAECHER")
	_soll(r[0] == 0 and r[1] == wo.size() and r[2] == wo.size(), "Flammenfächer, vorn steht keiner: vorn %d, hinten %d, Tipp hinten %d" % r)
	ui.pick = "main"
	ui.refresh()

	# 2. der erste Wolf (schnell) steht nah
	var kb = ui.kerbe
	m.arena_punkte[wo[0].id] = Arena.punkt(m, f) + Vector2(float(Arena.kapsel_figur(f)["vorn"]) + float(Arena.kapsel_figur(wo[0])["vorn"]) + 0.1, 0.0)
	_soll(m.gk.ab(wo[0], f) == Kerbe.NAH and String(wo[0].gl.get("tempo", "")) == "schnell", "der Wolf steht nah und ist schnell")
	for l in 2:
		Sprache.wechsle()     # erst englisch, dann wieder deutsch
		var en: bool = Sprache.aktiv() == "en"
		kb.vs.leeren()
		kb.vs.tipp(f, {"tun": Kerbe.FLIEHEN}, "flucht")
		var z: Array = kb.planzeilen()
		_soll(z.size() == 1 and String(z[0][0]) != "" and not String(z[0][0]).contains("Guard" if en else "Wehr") and String(z[0][0]) != kb.text("warnung"),
			"Flucht (%s): %s" % [Sprache.aktiv(), z])
		kb.vs.leeren()
		kb.waehlender()
		kb.zurueck = 1
		kb.gewaehlt = true
		kb.haltung = Kerbe.GEGENSCHLAG
		z = kb.planzeilen()
		_soll(z.any(func(x: Array) -> bool: return String(x[0]) == kb.text("warnung")), "Lösen (%s): %s" % [Sprache.aktiv(), z])
	print("ANGEBOT %d Fehler" % fehler)
	quit(1 if fehler else 0)
