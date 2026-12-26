extends SceneTree
# Der Befehlsweg des Kerbenkampfs achtet die Sperren der Bedienung (Bello 25.12.; Fund Kassel, Gutachten Gemini 25.12., 17:54).
# Die Bedienung zeigt einen Zauber nur, wenn m.blocked(f, s) == null ist (kampf_ui.gd). Der Befehl ["KERBE", …] und der Vorschlag,
# den der Autopilot spielt, fragten das nicht: Wundsegen bei vollem Leben oder nach dem letzten Segen des Kampfs (1292 A) kostete
# Mana und Kerben ohne Wirkung, ein zweiter Bannschild zählte noch einmal Rüstung dazu („einmal je Kampf“, werte.json).
# Geprüft im ganzen Spiel an einem Kampf: Vorschlag (kerbe.gd vorschlag_roh), Kerbenzug (held_zug) und die Wirkung (mars.gd).
# Aufruf im Ordner godot: --headless -s res://tests/sperre_befehlsweg.gd   (Ende 0 = alles richtig)

const BILDER_HOECHSTENS := 20000

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(was: String, gut: bool, wie := "") -> void:
	if not gut: fehler += 1; print("FALSCH %s %s" % [was, wie])
	else: print("ok %s %s" % [was, wie])

func _lauf() -> void:
	Engine.time_scale = 30.0
	Sprache.setze("de")
	var spiel: Variant = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	await spiel.starte({"platz": 4, "name": "Probe", "schnell": true, "brs": BrsHeld.neu("Mensch", "Klosterschüler").als_daten()})
	for i in 5: await process_frame
	spiel._kampf_auf_karte("wolf", "NORMAL", null)
	var n := 0
	while (spiel.kampf == null or spiel.kampf.mars == null) and n < BILDER_HOECHSTENS:
		await process_frame
		n += 1
	var k: Variant = spiel.kampf
	if k == null or k.mars == null:
		pruefe("Kampf kommt", false); quit(1); return
	var m: Variant = k.mars
	var gk: Variant = m.gk
	var held: Variant = m.lead()
	held.zauber = ["Z_WUND", "Z_BANN"]
	held.max_sp = maxi(held.max_sp, held.sp)
	var voll: int = held.max_sp
	var kerben: int = held.gl.kerben
	var bann := {"tun": "Z_BANN", "ziel": held.id, "haltung": gk.AUTO}
	var wund := {"tun": "Z_WUND", "ziel": held.id, "haltung": gk.AUTO}

	# 1. Wundsegen bei vollem Leben: gesperrt („kein Ziel“), der Kerbenzug wirkt ihn nicht
	held.sp = voll
	pruefe("Wundsegen bei vollem Leben ist gesperrt", m.blocked(held, "Z_WUND") != null)
	gk.held_zug(held, wund)
	pruefe("Kerbenzug: Wundsegen bei vollem Leben kostet kein Mana", held.sp == voll, "Mana %d von %d" % [held.sp, voll])

	# 2. Bannschild: einmal je Kampf, im Kerbenzug und in der Wirkung
	held.sp = voll
	held.gl.kerben = kerben
	var s0: float = held.schutz
	gk.held_zug(held, bann)
	var s1: float = held.schutz
	var sp1: int = held.sp
	held.gl.kerben = kerben
	gk.held_zug(held, bann)
	pruefe("Kerbenzug: zweiter Bannschild wirkt nicht und kostet nichts", s1 > s0 and is_equal_approx(held.schutz, s1) and held.sp == sp1,
		"Schutz %.2f, dann %.2f, dann %.2f; Mana %d, dann %d" % [s0, s1, held.schutz, sp1, held.sp])
	var s2: float = held.schutz
	m._brs_wirke(held, "Z_BANN", held)
	pruefe("Wirkung: zweiter Bannschild zählt keine Rüstung dazu", is_equal_approx(held.schutz, s2), "Schutz %.2f, dann %.2f" % [s2, held.schutz])
	held.schutz = s1

	# 3. Vorschlag: kein Bannschild mehr, wenn er genutzt ist (Runde 1)
	held.sp = voll
	held.hp = held.max_hp
	var r: int = gk.runde
	gk.runde = 1
	var v1: Dictionary = gk.vorschlag_roh(held)
	pruefe("Vorschlag: kein genutzter Bannschild", String(v1.get("tun", "")) != "Z_BANN", str(v1.get("tun")))
	gk.runde = r

	# 4. Vorschlag und Kerbenzug: kein Wundsegen nach dem letzten Segen des Kampfs (1292 A)
	held.hp = held.max_hp / 2 - 1     # unter der Hälfte
	held.uses["H_KRAFT"] = 0     # Kraft schöpfen ginge sonst vor (einmal je Kampf, hier schon verbraucht)
	pruefe("Lage des Tests: Kraft schöpfen ist verbraucht", not "H_KRAFT" in m.moves(held) or m.blocked(held, "H_KRAFT") != null)
	held.wund_genutzt = m.wund_je_kampf()
	held.sp = voll
	pruefe("Wundsegen nach dem letzten Segen ist gesperrt", m.blocked(held, "Z_WUND") != null)
	var v2: Dictionary = gk.vorschlag_roh(held)
	pruefe("Vorschlag: kein Wundsegen nach dem letzten Segen", String(v2.get("tun", "")) != "Z_WUND", str(v2.get("tun")))
	held.gl.kerben = kerben
	var hp0: int = held.hp
	gk.held_zug(held, wund)
	pruefe("Kerbenzug: Wundsegen nach dem letzten Segen heilt nicht und kostet nichts", held.hp == hp0 and held.sp == voll,
		"Leben %d, dann %d; Mana %d von %d" % [hp0, held.hp, held.sp, voll])

	# 5. Gegenprobe: erlaubt wirkt er weiter
	held.wund_genutzt = 0
	held.gl.kerben = kerben
	pruefe("Vorschlag: Wundsegen, solange er erlaubt ist", String(gk.vorschlag_roh(held).get("tun", "")) == "Z_WUND", str(gk.vorschlag_roh(held).get("tun")))
	gk.held_zug(held, wund)
	pruefe("Kerbenzug: erlaubter Wundsegen heilt und kostet Mana", held.hp > hp0 and held.sp < voll, "Leben %d, dann %d; Mana %d von %d" % [hp0, held.hp, held.sp, voll])
	# 6. Chef 26.12., 11:01: der Wundsegen wirkt zweimal je Kampf, und jeder, der heilt, übt die Heilmagie einmal; der dritte Versuch
	# ist in Vorschlag und Kerbenzug gesperrt und übt nichts, ein Wundsegen ohne Wirkung auch nicht (Zählung wie kampfuebung.gd hoere)
	var geuebt := func() -> int:
		var ku := Kampfuebung.new()
		ku.hoere({}, m)
		var summe := 0
		for kw: String in ku.zaehler:
			if kw.begins_with("Heilmagie|"): summe += int(ku.zaehler[kw])
		return summe
	pruefe("erster Wundsegen übt Heilmagie einmal", int(geuebt.call()) == 1, "geübt %d" % int(geuebt.call()))
	held.hp = held.max_hp
	held.gl.kerben = kerben
	gk.held_zug(held, wund)
	pruefe("Wundsegen ohne Wirkung (volles Leben) übt nicht", int(geuebt.call()) == 1 and held.wund_genutzt == 1, "geübt %d, genutzt %d" % [int(geuebt.call()), held.wund_genutzt])
	held.hp = held.max_hp / 2 - 1
	held.sp = voll
	held.gl.kerben = kerben
	var hp1: int = held.hp
	gk.held_zug(held, wund)
	pruefe("zweiter Wundsegen heilt und übt Heilmagie zum zweiten Mal", held.hp > hp1 and int(geuebt.call()) == 2, "Leben %d, dann %d; geübt %d" % [hp1, held.hp, int(geuebt.call())])
	held.hp = held.max_hp / 2 - 1
	held.sp = voll
	held.gl.kerben = kerben
	pruefe("dritter Wundsegen ist gesperrt", m.blocked(held, "Z_WUND") != null, "genutzt %d von %d" % [held.wund_genutzt, m.wund_je_kampf()])
	pruefe("Vorschlag: kein dritter Wundsegen", String(gk.vorschlag_roh(held).get("tun", "")) != "Z_WUND", str(gk.vorschlag_roh(held).get("tun")))
	var hp2: int = held.hp
	gk.held_zug(held, wund)
	pruefe("Kerbenzug: dritter Wundsegen heilt nicht, kostet nichts und übt nicht", held.hp == hp2 and held.sp == voll and int(geuebt.call()) == 2,
		"Leben %d, dann %d; Mana %d von %d; geübt %d" % [hp2, held.hp, held.sp, voll, int(geuebt.call())])
	print("SPERREBEFEHLSWEG %d Fehler" % fehler)
	quit(1 if fehler else 0)
