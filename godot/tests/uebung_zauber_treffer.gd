extends SceneTree
# Ein Treffer mit einem Zauber übt dessen Schule (Kopf von kampfuebung.gd), für jeden Zauber mit Schaden (Bello 25.12., Fund Kassel).
# Vorher übte der Funkenpfeil die Waffe in der Hand: Der Kerbenkampf rechnet ihn selbst (kerbe.gd _schlag) und nimmt das Zauberbild
# vor der Treffermeldung weg (m.casting = null, damit Parade und Ebene wie beim Schlag laufen); die Meldung trug keinen Zauber.
# Geprüft im ganzen Spiel: Der Held wirkt jeden Schadenszauber über den Kerbenzug auf einen Gegner („Rettung nie“: er trifft),
# und die Meldungen des Kampfs gehen durch Kampfuebung.benutzt wie im Spiel.
# Aufruf im Ordner godot: --headless -s res://tests/uebung_zauber_treffer.gd   (Ende 0 = alles richtig)

const BrsKampf = preload("res://regeln/brs_kampf.gd")
const BILDER_HOECHSTENS := 20000
const WAFFE := "Stumpfe Waffen"
const LEBEN_VIEL := 9999     # der Gegner hält jeden Zauber aus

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
	await spiel.starte({"platz": 4, "name": "Probe", "schnell": true, "brs": BrsHeld.neu("Mensch", "Zauberlehrling").als_daten()})
	for i in 5: await process_frame
	spiel._kampf_auf_karte("goblin", "NORMAL", null)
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
	var kerben: int = held.gl.kerben
	var geuebt := []
	var lage := {"waffe": WAFFE, "in_hand": true, "art": "nah", "feind": true}
	m.listener = func(e: Dictionary) -> void: geuebt.append_array(Kampfuebung.benutzt(e, {}, lage))     # nur dieser Zuhörer: kein Bild, keine Gutschrift
	m.gegner_ohne_rettung = true
	var gezaehlt := 0
	for s: String in m.ZAUBER:
		var z: Dictionary = BrsKampf.w()["zauber"][m.ZAUBER[s]]
		if not z.has("schaden"): continue
		gezaehlt += 1
		for g: Variant in m.all:     # kein Gegner fällt
			if g.side != held.side and g.standing(): g.hp = LEBEN_VIEL
		var ziel: Variant = m.targets(held)[0]
		held.zauber = [s]
		held.max_sp = maxi(held.max_sp, int(z["kosten"]))
		held.sp = held.max_sp
		held.gl.kerben = maxi(kerben, gk.tun_kosten(String(m.ZAUBER[s])))
		geuebt.clear()
		gk.held_zug(held, {"tun": s, "ziel": ziel.id, "haltung": gk.AUTO})
		pruefe("%s übt %s" % [m.ZAUBER[s], z["schule"]], str(z["schule"]) in geuebt and not WAFFE in geuebt, "geübt %s" % [geuebt])
		if m.outcome != "ONGOING": break
	pruefe("alle Schadenszauber geprüft", gezaehlt >= 6 and m.outcome == "ONGOING", "%d Zauber, Ausgang %s" % [gezaehlt, m.outcome])
	print("UEBUNGZAUBERTREFFER %d Fehler" % fehler)
	quit(1 if fehler else 0)
