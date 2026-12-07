extends SceneTree
# 3.5 Abnutzung im echten Kampf (Chef 06.12.): ein Kampf auf der Karte (spiel.gd _kampf_auf_karte, Wolf) bis zum Sieg; danach hat die
# Waffe Zustandspunkte verloren und die Warnung „ist beschädigt“ steht im Textfeld. Kampfdateien unberuehrt.
# Aufruf im Ordner godot: --headless -s res://tests/abnutzung_kampf_35.gd   (Ende 0 = alles richtig)

func _initialize() -> void: _lauf.call_deferred()

var fehler := 0

func pruefe(was: String, gut: bool, wie := "") -> void:
	if not gut: fehler += 1; print("FALSCH %s %s" % [was, wie])
	else: print("ok %s" % was)

func _zu_ende(k: Variant) -> void:
	k.mars.set_autopilot(true)
	if not k.busy: k.go_on()
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 60000:
		await process_frame
		if k.mars.outcome != "ONGOING" and not k.busy and not k.playing and k.beats.is_empty(): break
		if not k.busy and not k.playing and k.beats.is_empty() and k.mars.outcome == "ONGOING":
			k.mars.set_autopilot(true)
			if k.mars.pilot_next(): k.go_on()
			else:
				var ts: Array = k.mars.targets(k.mars.current())
				k.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])

func _lauf() -> void:
	Engine.time_scale = 30.0
	Sprache.setze("de")
	var spiel: Variant = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var hw: BrsHeld = spiel.held_werte()
	hw.stufe = 20   # stark genug fuer den Sieg; der Stufenfaktor rechnet mit der Stufe aus dem Spielstand (zustand.stufe)
	hw.leben = hw.max_leben()
	var w: Variant = hw.ding("MAIN_HAND")
	if w == null: pruefe("Held hat eine Waffe", false); quit(1); return
	w["haltbar"] = 51.0
	spiel._kampf_auf_karte("wolf", "NORMAL", null)
	var t0 := Time.get_ticks_msec()
	while (spiel.kampf == null or spiel.kampf.mars == null) and Time.get_ticks_msec() - t0 < 20000: await process_frame
	var k: Variant = spiel.kampf
	if k == null: pruefe("Kampf kommt", false); quit(1); return
	await _zu_ende(k)
	var ausgang := String(k.mars.outcome)
	k.finish()
	t0 = Time.get_ticks_msec()
	while spiel.kampf != null and Time.get_ticks_msec() - t0 < 20000: await process_frame
	for i in 30: await process_frame
	var p := Abnutzung.punkte(hw.ding("MAIN_HAND"))
	print("Ausgang %s, Waffe %.2f Punkte" % [ausgang, p])
	pruefe("Waffe hat abgenutzt", p < 51.0, "%.2f" % p)
	pruefe("Waffe jetzt beschaedigt", Abnutzung.stufe(hw.ding("MAIN_HAND")) == 2, str(Abnutzung.stufe(hw.ding("MAIN_HAND"))))
	var text := String(spiel.ui.text.text)
	print("Textfeld: ", text)
	pruefe("Warnung im Textfeld", spiel.ui.spricht() and text.ends_with("ist beschädigt. Lass es bald reparieren."), text)
	print("ABNUTZUNGKAMPF35 %d Fehler" % fehler)
	quit(1 if fehler else 0)
