extends SceneTree
# Viktor Probe mit Bild am Rechner (nicht im Bau): Tasche mit voller Last; mit Auswahl Häkchen, „Wegwerfen (n)“, Rückfrage, Vorrat
# einzeln mit Mengenwahl; Laden „Verkaufen“ mit Auswahl und Rückfrage. Ohne die Auswahl (Code von main) entstehen nur die zwei
# Vorher-Bilder. PNG nach OBERFLAECHE_AUS. Aufruf: im Ordner godot, mit Fenster (xvfb-run), --resolution 1080x2340

func _initialize() -> void:
	_lauf.call_deferred()

func _bild(n: String) -> void:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	var aus := OS.get_environment("OBERFLAECHE_AUS")
	if aus == "": aus = OS.get_user_data_dir()
	root.get_texture().get_image().save_png(aus + "/" + n + ".png")
	print("BILD ", aus + "/" + n + ".png")

func ding(z: Zustand, base: String, rar := "COMMON", unique: Variant = null) -> Dictionary:
	return z.ausruestung_dazu({"uid": 0, "base": base, "rarity": rar, "ilvl": 3, "plus": 0, "rolls": [], "unique": unique, "name_seed": 0})

func weg(n: Node) -> void:
	n.queue_free()
	await process_frame

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	var z := Zustand.new()
	z.name = "Thora"; z.gold = 240
	for id in ["potion", "herbs", "wolf_pelt", "boar_tusk"]: z.dazu(id, 6)
	z.dazu("grak_key", 1)
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Zauberlehrling", z.neue_uid)
	Testmodus.stufe_setzen(hw, z, 5)
	var schwert := ding(z, "longsword")
	var axt := ding(z, "greataxe")
	ding(z, "dagger", "RARE", "dagger_borin")
	ding(z, "leather_cap", "UNCOMMON")
	var schild := ding(z, "shield")
	for i in 3: z.beutel.append(Beute.erzeuge_mit_uid(KotlinZufall.new(40 + i), z.neue_uid, 5, ["COMMON", "UNCOMMON", "RARE"][i], ""))
	var neu := "auswahl" in Menue.new(hw, z)
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	var m := Menue.new(hw, z)
	ebene.add_child(m)
	await process_frame
	m.reiter = "tasche"
	m.baue()
	await _bild("1-tasche" + ("" if neu else "-vorher"))
	if neu:
		m.set("auswahl", true)
		for s in ["d:wolf_pelt", "d:boar_tusk", "g:%d" % int(schwert["uid"]), "g:%d" % int(axt["uid"]), "g:%d" % int(schild["uid"])]: m.get("gewaehlt")[s] = true
		m.baue()
		await _bild("2-tasche-auswahl")
		m.rolle.scroll_vertical = 100000
		await _bild("3-tasche-auswahl-unten")
		Bedienung.rueckfragen = true
		var vor := m.get_child_count()
		m.call("frage_weg_mehrere")
		await _bild("4-rueckfrage-wegwerfen")
		for c in m.get_children().slice(vor): c.queue_free()
		m.set("auswahl", false); m.get("gewaehlt").clear(); m.baue()
		m.call("frage_weg_menge", "herbs", 3)
		await _bild("5-vorrat-einzeln")
	await weg(ebene)
	var e2 := CanvasLayer.new()
	root.add_child(e2)
	var l := LadenSchirm.new(hw, z, Laden.new(["potion"], false))
	e2.add_child(l)
	await process_frame
	l.seite = "verkaufen"; l.baue()
	await _bild("6-laden" + ("" if neu else "-vorher"))
	if neu:
		l.set("auswahl", true)
		for s in ["d:wolf_pelt", "d:boar_tusk", "g:%d" % int(schwert["uid"]), "g:%d" % int(axt["uid"])]: l.get("gewaehlt")[s] = true
		l.baue()
		await _bild("7-laden-auswahl")
		l.rolle.scroll_vertical = 100000
		await _bild("8-laden-auswahl-unten")
		l.call("frage_verkauf_mehrere")
		await _bild("9-rueckfrage-verkaufen")
	quit()
