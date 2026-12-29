extends SceneTree
# 3.5 Zweitwaffe im echten Ablauf (Bello 28.12.): zwei Kämpfe über spiel.gd (kampf_im_wald, _kampf_lauf) bis zum Sieg, die Waffe wechselt
# über den Befehl des Spielers (Kampfort.order „draw“). Einmal schlägt der Held mit der Zweitwaffe: Warnung im Siegfenster, danach hat sie
# Punkte verloren. Einmal zieht er sie nur und siegt mit der Hauptwaffe: keine Warnung, kein Verlust. Der Held im Kampf muss dafür beim
# Siegfenster und bei der Abrechnung noch da sein (Abnutzung._kaempfer ist ein WeakRef).
# Aufruf im Ordner godot: --headless --path . -s res://tests/zweitwaffe_kampf_35.gd   (Ende 0 = alles richtig)

func _initialize() -> void: _lauf.call_deferred()

var fehler := 0

func pruefe(was: String, gut: bool, wie := "") -> void:
	if not gut: fehler += 1; print("FALSCH %s %s" % [was, wie])
	else: print("ok %s %s" % [was, wie])

## bis das Bild steht und der Held wählen kann (oder der Kampf aus ist)
func _ruhig(k: Variant) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 60000:
		await process_frame
		if not k.busy and not k.playing and k.beats.is_empty(): return

func _befehl(k: Variant, o: Array) -> void:
	k.order(o)
	await _ruhig(k)

func _kampf(spiel: Variant, hw: BrsHeld, schlaegt: bool) -> void:
	var was := "geschlagen: " if schlaegt else "nur gezogen: "
	hw.stufe = 20     # stark genug für den Sieg, vor jedem Kampf (danach gilt wieder die Stufe aus dem Spielstand, mit ihr rechnet der Stufenfaktor)
	hw.leben = hw.max_leben()
	hw.ding("MAIN_HAND")["haltbar"] = 100.0
	hw.zweite = {"uid": 990, "base": "dagger", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0, "haltbar": 51.0}
	var fertig := [""]
	var ruf := func() -> void: fertig[0] = await spiel.kampf_im_wald(spiel.held.kachel, "RUDEL")
	ruf.call()
	var t0 := Time.get_ticks_msec()
	while (spiel.kampf == null or spiel.kampf.mars == null) and Time.get_ticks_msec() - t0 < 20000: await process_frame
	var k: Variant = spiel.kampf
	if k == null: pruefe(was + "Kampf kommt", false); return
	await _ruhig(k)
	if k.tor != "": k.go_on(); await _ruhig(k)
	var held_: Variant = k.mars.find("hero")
	await _befehl(k, ["draw"])
	pruefe(was + "die Zweitwaffe ist gezogen", held_.zweite())
	if not schlaegt:
		await _befehl(k, ["wait"])     # Wehr, ohne Schlag; im nächsten Zug zurück zur Hauptwaffe
		await _befehl(k, ["draw"])
		pruefe(was + "zurück zur Hauptwaffe", not held_.zweite())
	t0 = Time.get_ticks_msec()
	while k.mars.outcome == "ONGOING" and Time.get_ticks_msec() - t0 < 60000:     # wie feste_saat.gd: der Autopilot hält unterwegs an
		k.mars.set_autopilot(true)
		if k.mars.pilot_next(): k.go_on()
		else:
			var ts: Array = k.mars.targets(k.mars.current())
			k.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
		await _ruhig(k)
	await _ruhig(k)
	pruefe(was + "Sieg", String(k.mars.outcome) == "WON", String(k.mars.outcome))
	pruefe(was + "am Ende in der Hand", held_.zweite() == schlaegt)
	held_ = null     # der Test hält den Kämpfer nicht am Leben
	var dolch := func(z: Variant) -> bool: return "Dolch" in str(z) and "beschädigt" in str(z)
	var zeilen: Array = k.reward.get("lines", [])
	pruefe(was + "Warnung im Siegfenster " + ("steht" if schlaegt else "fehlt"), zeilen.any(dolch) == schlaegt, str(zeilen))
	pruefe(was + "das Siegfenster rechnet nur voraus", Abnutzung.punkte(hw.zweite) == 51.0, str(hw.zweite["haltbar"]))
	k.finish()
	k = null
	t0 = Time.get_ticks_msec()
	while fertig[0] == "" and Time.get_ticks_msec() - t0 < 20000: await process_frame
	var haupt := 100.0 - Abnutzung.punkte(hw.ding("MAIN_HAND"))
	var zweit := 51.0 - Abnutzung.punkte(hw.zweite)
	print("%sAusgang %s, Verlust Hauptwaffe %.2f, Zweitwaffe %.2f" % [was, fertig[0], haupt, zweit])
	pruefe(was + "die Hauptwaffe nutzt ab", haupt > 0.0)
	pruefe(was + ("die Zweitwaffe nutzt gleich ab" if schlaegt else "die Zweitwaffe nutzt nicht ab"), is_equal_approx(zweit, haupt if schlaegt else 0.0) and haupt > 0.0, "%.2f" % zweit)

func _lauf() -> void:
	Engine.time_scale = 30.0
	Sprache.setze("de")
	var spiel: Variant = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	current_scene = spiel     # das Siegfenster sucht den Helden dort (kampfort.gd _abnutzung_zeilen)
	for i in 5: await process_frame
	spiel.probe_saat = func() -> int: return 35     # fester Würfel
	var hw: BrsHeld = spiel.held_werte()
	if hw.ding("MAIN_HAND") == null: pruefe("Held hat eine Waffe", false); quit(1); return
	await _kampf(spiel, hw, true)
	for i in 30: await process_frame
	await _kampf(spiel, hw, false)
	print("ZWEITWAFFEKAMPF35 %d Fehler" % fehler)
	quit(1 if fehler else 0)
