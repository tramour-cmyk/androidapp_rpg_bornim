extends SceneTree
# 4.6 Bossmusik (Erfurt, Chef 22.12.: „folgt der Empfehlung“): ein Kampf mit Boss spielt die Bossmusik, ein Kampf ohne die
# Kampfmusik. Über den Weg des Spiels (spiel.gd _kampf_lauf, Probekampf aus dem Testmenü): Rudel Wölfe -> Szene „BATTLE“ und ein
# Stück kampf_*, Grimmzahn mit Leibwache -> „BOSS“ und ein Stück boss_* (nie das Tempelstück). Beleg ist der Stand von Klang
# (szene, _zuletzt: zuletzt gewähltes Stück je Szene).
# Aufruf im Ordner godot: --headless -s res://tests/bossmusik_46.gd   (Ende 0 = alles richtig)

func _initialize() -> void: _lauf.call_deferred()

var fehler := 0

func pruefe(was: String, gut: bool, wie := "") -> void:
	if not gut: fehler += 1; print("FALSCH %s %s" % [was, wie])
	else: print("ok %s %s" % [was, wie])

func _kampf_da(spiel, alt) -> Object:
	var t0 := Time.get_ticks_msec()
	while (spiel.kampf == null or spiel.kampf == alt or spiel.kampf.mars == null) and Time.get_ticks_msec() - t0 < 20000: await process_frame
	return spiel.kampf if spiel.kampf != alt else null

## wartet, bis Klang zur Szene [sz] ein Stück gewählt hat (nach Blende und Pause)
func _stueck(klang, sz: String, vorher: String) -> String:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 20000:
		await process_frame
		var n := String(klang._zuletzt.get(sz, ""))
		if n != "" and n != vorher: return n
	return String(klang._zuletzt.get(sz, ""))

func _lauf() -> void:
	Engine.time_scale = 30.0
	Testmodus.probe_volk = "Mensch"; Testmodus.probe_waffe = "*"; Testmodus.probe_neben = "*"; Testmodus.probe_soeldner = ""
	Testmodus.probe_tasche = "zwei"; Testmodus.probe_leben = "voll"; Testmodus.probe_zeit = ""; Testmodus.probe_zug = ""
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var klang = root.get_node_or_null("/root/Klang")
	if klang == null or klang.liste.get("music", []).is_empty():
		pruefe("Klang mit Musikliste (liste.json)", false); quit(1); return
	klang.musik_an = true
	var vorige = null
	for fall in [["WOLVES", "BATTLE", "kampf_"], ["GRIMM", "BOSS", "boss_"]]:
		var vorher := String(klang._zuletzt.get(fall[1], ""))
		spiel.test_tat("probe", [fall[0], "Herumtreiber", 3, false])
		var k = await _kampf_da(spiel, vorige)
		if k == null: pruefe("Probekampf %s kommt" % fall[0], false); break
		vorige = k
		var boss: bool = k.mars.all.any(func(f): return f.side == "FOES" and f.boss())
		pruefe("%s: Boss im Kampf %s" % [fall[0], "ja" if fall[0] == "GRIMM" else "nein"], boss == (fall[0] == "GRIMM"))
		pruefe("%s: Szene %s" % [fall[0], fall[1]], klang.szene == fall[1], klang.szene)
		var n := await _stueck(klang, fall[1], vorher)
		pruefe("%s: Stück %s*" % [fall[0], fall[2]], n.begins_with(String(fall[2])) and n != "boss_ancient_legend", n)
		k.mars.outcome = "FLED"     # wie zweikampf_1025: Flucht baut den Kampfort ab
		k.finish()
		var t0 := Time.get_ticks_msec()
		while spiel.kampf_laeuft and Time.get_ticks_msec() - t0 < 20000: await process_frame
		for i in 10: await process_frame
		pruefe("%s: Kampf zu Ende" % fall[0], not spiel.kampf_laeuft)
	print("BOSSMUSIK46 ", "gut" if fehler == 0 else "%d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
