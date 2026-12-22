extends SceneTree
# 4.5 Probe mit Bild am Rechner (nicht im Bau): Vorspann (Firma, Name), Hauptmenü und jeder Reiter des Menüs als PNG nach
# OBERFLAECHE_AUS (Vorgabe user://), zur Abnahme „im selben Look“ an Tafeln. Erschaffung, Intro und Tempel liefern
# erschaffung_bild_470.gd und zwischenbild_bild_856.gd. Ohne gebaute Kaufmodelle fehlen Helden und Lagerfeuer.
# Aufruf: im Ordner godot, mit Fenster, -s res://tests/look_bilder_45.gd --resolution 540x1170

func _initialize() -> void:
	_lauf.call_deferred()

func _bild(n: String) -> void:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	var aus := OS.get_environment("OBERFLAECHE_AUS")
	if aus == "": aus = OS.get_user_data_dir()
	root.get_texture().get_image().save_png(aus + "/" + n + ".png")
	print("BILD ", aus + "/" + n + ".png")

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	Bedienung.lade()
	var kl = load("res://klang/klang.gd").new()
	kl.name = "Klang"
	root.add_child(kl)
	# Vorspann und Hauptmenü: die Zeiten aus intro.json „vorspann“, je ein Bild mitten in Firma und Name, dann das Menü
	Hauptmenue.vorspann_gezeigt = false
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	await process_frame
	if not hm.vorspann.is_empty():
		var v: Dictionary = hm.vorspann
		hm.vorspann_ms = (float(v["ein_ms"]) + float(v["firma_ms"])) / 2.0
		hm.stelle_vorspann()
		await _bild("45_vorspann_firma")
		hm.vorspann_ms = (float(v["name_ms"]) + float(v["menue_ms"])) / 2.0
		hm.stelle_vorspann()
		await _bild("45_vorspann_name")
		hm.ende_vorspann()
	else:
		print("LOOK45 kein Vorspann (Zwischenbild fehlt)")
	for i in 20: await process_frame
	await _bild("45_hauptmenue")
	hm.queue_free()
	await process_frame
	# jeder Reiter des Menüs, mit Testmodus und einer Fertigkeit, damit alle acht da sind
	var z := Zustand.new()
	z.name = "Mira"; z.gold = 37; z.tag = 3; z.minuten = 21 * 60 + 5; z.schritte = 1234; z.siege = 5
	for p in [["potion", 3], ["herbs", 2], ["wolf_pelt", 2]]: z.dazu(p[0], p[1])
	var hw := BrsHeld.fuer_spiel("Mira", "Elf", "Zauberlehrling", z.neue_uid)
	z.brs = hw.als_daten()
	Testmodus.an = true; Testmodus.geladen = true
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	var reiter := []
	for b in m.leiste.get_children():
		for r in b.find_children("*", "Reiterzeichen", true, false): reiter.append(r.art)
	print("LOOK45 Reiter ", reiter)
	for r in reiter:
		m.reiter = r; m.baue()
		await _bild("45_reiter_" + r)
	quit()
