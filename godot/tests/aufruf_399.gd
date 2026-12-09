# 399.2: der Kampfort aus einem Aufruf (kampf/aufruf.gd) wie aus dem Dorf: je Gegnergruppe und Tageszeit ein Kampf auf Autopilot,
# am Ende „Zurück“; geprüft wird das Signal ende (Ergebnis WON oder LOST, Trefferpunkte von Held und Söldner, Lohn nach dem Sieg)
# und dass der Aufruf sich danach entfernt.
# Run: godot --headless --path godot -s res://tests/aufruf_399.gd   (exit code 0 = jeder Kampf meldet sein Ende)
extends SceneTree

const Aufruf = preload("res://kampf/aufruf.gd")
const LIMIT_MS := 60000
const SOFORT_MS := 2500.0     # 545: so lange (Spielzeit) darf der laufende Schritt noch zu Ende spielen

var _ende := []


func _initialize() -> void:
	Engine.time_scale = 30.0
	_alle.call_deferred()


func _alle() -> void:
	var tab: Dictionary = Tabellen.lade()
	var fehler := 0
	var n := 0
	for fall in [["WOLVES", "tag"], ["RATS", "abend"], ["GRAK", "nacht"], ["GRIMM", "tag"]]:
		n += 1
		var held: Dictionary = tab.probe.FIGHTER.hero
		var merc: Dictionary = tab.probe.CLERIC.merc
		var r: String = await _einer(fall[0], fall[1], held.hero, int(held.hp), merc.hero, int(merc.hp))
		var gut := r.begins_with("WON ") or r.begins_with("LOST ")
		print(("endet " if gut else "FEHLER ") + "%s %s: %s" % [fall[0], fall[1], r])
		if not gut:
			fehler += 1
	# mit Toms Heldwerten (regeln/brs_held.gd (870.4), daten/held.json), sobald beide im Zweig liegen (399.1): neu erschaffener Held je
	# Klasse gegen das Wolfsrudel, Blatt wie MarsGoldenTest.sheet
	if FileAccess.file_exists("res://daten/held.json"):
		for k in ["Wachsoldat", "Zauberlehrling", "Herumtreiber", "Klosterschüler"]:   # 870.4: Herkunft statt Klasse
			n += 1
			var h = BrsHeld.fuer_spiel("Alrik", "Mensch", k)
			var r: String = await _einer("WOLVES", "tag", h, -1, tab.probe.CLERIC.merc.hero, int(tab.probe.CLERIC.merc.hp))
			var gut := r.begins_with("WON ") or r.begins_with("LOST ")
			print(("endet " if gut else "FEHLER ") + "Heldwerte %s: %s" % [k, r])
			if not gut:
				fehler += 1
		# 399.2a (Chef 14:19: Kapitel 1, der Held allein, Wolf mit 1–2 Jungwölfen): neu erschaffener Held ohne Söldner
		for k in ["Wachsoldat", "Zauberlehrling", "Herumtreiber", "Klosterschüler"]:   # 870.4: Herkunft statt Klasse
			n += 1
			var h = BrsHeld.fuer_spiel("Alrik", "Mensch", k)
			var r: String = await _einer("RUDEL", "tag", h, -1, null, 0)
			var gut := r.begins_with("WON ") or r.begins_with("LOST ")
			print(("endet " if gut else "FEHLER ") + "Rudel allein %s: %s" % [k, r])
			if not gut:
				fehler += 1
	else:
		print("Heldwerte fehlen (vor 399.1): nur Blätter aus tabellen.json")
	n += 1
	var rr: String = await _einer("RUDEL", "abend", tab.probe.FIGHTER.hero.hero, int(tab.probe.FIGHTER.hero.hp), null, 0)
	var rgut := rr.begins_with("WON ") or rr.begins_with("LOST ")
	print(("endet " if rgut else "FEHLER ") + "Rudel allein (Blatt): %s" % rr)
	if not rgut:
		fehler += 1
	# 272 (Testmodus): Haken und Kreuz enden den Kampf sofort, auch mitten im Zug (gilt, sobald er wartet); 399.2 Eröffnung, satt
	for win in [true, false]:
		n += 1
		var rt: String = await _testende(win, tab.probe.FIGHTER.hero)
		var tgut := rt == ("WON" if win else "LOST")
		print(("endet " if tgut else "FEHLER ") + "Testende %s: %s" % ["Haken" if win else "Kreuz", rt])
		if not tgut:
			fehler += 1
	# 402: die Blende vor dem Kampf: Hinterhalt schlagartig mit Herzschlag, der Kampf wartet darunter und läuft danach zu Ende
	n += 1
	var rb: String = await _blende(tab.probe.FIGHTER.hero)
	print(("endet " if rb.begins_with("gut") else "FEHLER ") + "Blende: %s" % rb)
	if not rb.begins_with("gut"):
		fehler += 1
	# ohne LP kein Kampf: ende kommt gleich mit NONE
	var a = Aufruf.new()
	root.add_child(a)
	a.ende.connect(func(e, tp, lohn): _ende.append([e, tp, lohn]))
	_ende.clear()
	var lief: bool = a.starte("WOLVES", tab.probe.FIGHTER.hero.hero, null, "wald", "tag", 2, 0)
	await process_frame
	await process_frame
	var none: bool = not lief and _ende.size() == 1 and _ende[0][0] == "NONE"
	print(("endet " if none else "FEHLER ") + "ohne LP: gestartet %s, Ende %s" % [lief, _ende])
	if not none:
		fehler += 1
	print("Aufruf 399.2: %d Kämpfe, %d ohne richtiges Ende" % [n + 1, fehler])
	quit(1 if fehler > 0 else 0)


func _einer(gegner: String, zeit: String, held, held_tp: int, merc, merc_tp: int) -> String:
	var a = Aufruf.new()
	root.add_child(a)
	_ende.clear()
	a.ende.connect(func(e, tp, lohn): _ende.append([e, tp, lohn]))
	if not a.starte(gegner, held, merc, "wald", zeit, 2, held_tp, merc_tp, 7):
		return "nicht gestartet"
	await process_frame
	await process_frame
	var k = a.kampf
	if k.tageszeit != zeit:
		return "Tageszeit %s statt %s" % [k.tageszeit, zeit]
	if merc != null:
		k.mars.find("merc").auto = true
	k.mars.set_autopilot(true)
	if not k.busy:
		k.go_on()
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LIMIT_MS:
		await process_frame
		if k.mars.outcome != "ONGOING" and not k.busy and not k.playing and k.beats.is_empty():
			break
		if not k.busy and not k.playing and k.beats.is_empty() and k.mars.outcome == "ONGOING":
			if k.mars.pilot_next() or k.mars.set_autopilot(true):
				k.go_on()
			else:     # gegen einen Anführer kein Autopilot: der Held schlägt den ersten, den er erreicht
				var c = k.mars.current()
				var ts: Array = k.mars.targets(c)
				k.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	if k.mars.outcome == "ONGOING":
		return "hängt"
	k.finish()     # „Zurück“
	await process_frame
	await process_frame
	if _ende.size() != 1:
		return "%s, ende %d-mal" % [k.mars.outcome if is_instance_valid(k) else "?", _ende.size()]
	var e: Array = _ende[0]
	if not (e[1].has("hero") and (merc == null or e[1].has("merc"))):
		return "%s ohne Trefferpunkte %s" % [e[0], e[1]]
	if e[0] == "WON" and e[2].is_empty():
		return "WON ohne Lohn"
	if is_instance_valid(a) and a.is_inside_tree():
		return "%s, Aufruf bleibt" % e[0]
	return "%s TP %s Lohn %s" % [e[0], e[1], e[2].keys()]


func _testende(win: bool, held: Dictionary) -> String:
	Testmodus.geladen = true     # die Schalter zeichnen sich nur im Testmodus
	Testmodus.an = true
	var a = Aufruf.new()
	root.add_child(a)
	_ende.clear()
	a.ende.connect(func(e, tp, lohn): _ende.append([e, tp, lohn]))
	if not a.starte("WOLVES", held.hero, null, "wald", "tag", 2, int(held.hp), -1, 7, Callable(), {"eroeffnung": "AMBUSHED", "satt": true}):
		return "nicht gestartet"
	await process_frame
	await process_frame
	var k = a.kampf
	if k.mars.opening != "AMBUSHED" or not k.mars.fed:
		return "Lage nicht angekommen: %s, satt %s" % [k.mars.opening, k.mars.fed]
	await process_frame
	var schalter: bool = k.ui.win_rect.has_area() and k.ui.lose_rect.has_area()
	var im_zug: bool = k.busy
	var c0: float = k.clock_ms
	k.test_end(win)
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LIMIT_MS and k.mars.outcome == "ONGOING":
		await process_frame
	# 545 (Chef 05.11.: „muss vorher wirken“): mitten im Zug der Gegner gilt der Knopf gleich, nicht erst nach allen ihren Zügen
	var spaet: float = k.clock_ms - c0
	print("  Testende %s: im Zug %s, wirkt nach %.1f s Spielzeit" % ["Haken" if win else "Kreuz", im_zug, spaet / 1000.0])
	while Time.get_ticks_msec() - t0 < LIMIT_MS and (k.busy or k.playing or not k.beats.is_empty()):
		await process_frame
	var o: String = k.mars.outcome
	if not im_zug or spaet > SOFORT_MS:
		o += " zu spät (im Zug %s, %.1f s)" % [im_zug, spaet / 1000.0]
	k.finish()
	await process_frame
	Testmodus.an = false
	return o if schalter or k.ring_open else o + " ohne Schalter"


func _blende(held: Dictionary) -> String:
	var a = Aufruf.new()
	root.add_child(a)
	_ende.clear()
	a.ende.connect(func(e, tp, lohn): _ende.append([e, tp, lohn]))
	if not a.starte("RUDEL", held.hero, null, "wald", "nacht", 2, int(held.hp), -1, 7, Callable(), {"eroeffnung": "AMBUSHED", "blende": true}):
		return "nicht gestartet"
	await process_frame
	await process_frame
	var k = a.kampf
	var kb: Array = k.find_children("*", "Kampfblende", true, false)
	if kb.is_empty() or not k.verhuellt:
		return "keine Blende (verhüllt %s)" % k.verhuellt
	var b = kb[0]
	var worte: Array = b.worte.get_children().filter(func(c): return c is Label).map(func(c): return c.text)
	var art: String = b.art_name
	var t0 := Time.get_ticks_msec()
	while k.verhuellt and Time.get_ticks_msec() - t0 < LIMIT_MS:
		await process_frame
	var unter := Time.get_ticks_msec() - t0
	k.mars.set_autopilot(true)
	while Time.get_ticks_msec() - t0 < LIMIT_MS and (k.mars.outcome == "ONGOING" or k.busy or k.playing or not k.beats.is_empty()):
		await process_frame
		if not k.busy and not k.playing and k.beats.is_empty() and k.mars.outcome == "ONGOING":
			if k.mars.pilot_next() or k.mars.set_autopilot(true):
				k.go_on()
	var o: String = k.mars.outcome
	k.finish()
	await process_frame
	# 661: alle Blenden ein Aufbau, oben der Name des Gegners gesperrt, darunter der Satz (vorher Satz, dann Name; 882.1 nachgestellt)
	# 1223: der Anführer heißt im Kampf „Leitwolf“ (kampf/aufruf.gd:130)
	var gut: bool = art == "AMBUSH" and worte.size() == 2 and worte[0] == "LEITWOLF" and o != "ONGOING"
	return ("gut " if gut else "") + "%s, %s, %d ms verhüllt (Spielzeit ×30), %s" % [art, worte, unter, o]
