extends SceneTree
# 4.4.2 Bestiarium als Bild am Rechner (nicht im Bau, nicht in logik.txt): Chronik, Schalter Bestiarium, Monster und Leute, eine Seite.
# Der Held kennt einige Monster und Leute (Flaggen wie im Spiel). PNG nach OBERFLAECHE_AUS. Aufruf: im Ordner godot, xvfb-run,
# --resolution 540x1170 -s res://tests/bestiarium_bild.gd

func _initialize() -> void:
	_lauf.call_deferred()

func _bild(n: String) -> void:
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var aus := OS.get_environment("OBERFLAECHE_AUS")
	if aus == "": aus = OS.get_user_data_dir()
	root.get_texture().get_image().save_png(aus + "/" + n + ".png")
	print("BILD ", aus + "/" + n + ".png")

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	var z := Zustand.new()
	z.name = "Thora"
	for a in ["wolf", "giant_rat", "boar", "kobold", "goblin", "giant_spider"]: z.setze("gesehen:" + a)
	for p in ["aldric", "thessa", "osric", "garrick"]: z.setze("met_" + p)
	for n in range(1, 7): z.setze("gelernt:wolf|feuer#" + str(n)); z.setze("gegen_wolf")
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	var m := Menue.new(hw, z)
	ebene.add_child(m)
	await process_frame
	m.reiter = "chronik"; m.bestiar = true; m.baue()
	await _bild("bestiarium_monster")
	m.bestiar_figur = "wolf"; m.baue()
	await _bild("bestiarium_wolf")
	m.bestiar_figur = ""; m.bestiar_reiter = "leute"; m.baue()
	await _bild("bestiarium_leute")
	m.bestiar_figur = "garrick"; m.baue()
	await _bild("bestiarium_garrick")
	quit(0)
