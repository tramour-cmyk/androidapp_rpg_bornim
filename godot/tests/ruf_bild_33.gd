extends SceneTree
# 3.3 Probe mit Bild am Rechner (nicht im Bau): Thessas Laden (Kaufen) und Borins Reparaturliste je einmal ohne Ruf (Fremd) und nach dem
# Auftrag der Person (Bekannt, in Kapitel 1 die hoechste erreichbare Stufe), gleicher Held, gleiche Ware, gleiche Stuecke.
# PNG nach OBERFLAECHE_AUS. Aufruf: im Ordner godot, mit Fenster, --resolution 1080x2340

func _initialize() -> void:
	_lauf.call_deferred()

func _bild(n: String) -> void:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	var aus := OS.get_environment("OBERFLAECHE_AUS")
	if aus == "": aus = OS.get_user_data_dir()
	root.get_texture().get_image().save_png(aus + "/" + n + ".png")
	print("BILD ", aus + "/" + n + ".png")

func _held(z: Zustand) -> BrsHeld:
	z.name = "Thora"; z.gold = 640
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	hw.geuebt = {"Handeln": 0}
	return hw

func _laden(z: Zustand, n: String) -> void:
	var hw := _held(z)
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	var l := LadenSchirm.new(hw, z, Laden.new(Katalog.laden("Thessa"), false, Ansehen.rabatt(z, "thessa")))
	ebene.add_child(l)
	await process_frame
	l.seite = "kaufen"; l.baue()
	print("STUFE thessa ", Ansehen.stufe(z, "thessa"), " Heiltrank ", Laden.kaufpreis(hw, "potion", l.laden.nachlass))
	await _bild(n)
	ebene.queue_free()

func _reparatur(z: Zustand, n: String) -> void:
	var hw := _held(z)
	hw.ausruestung.clear()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 40.0}
	z.beutel.append({"uid": 2, "base": "chain_shirt", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 70.0})
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	var rs := ReparaturSchirm.new(hw, z)
	ebene.add_child(rs)
	await process_frame
	if rs.offen == null: rs.baue()
	print("STUFE borin ", Ansehen.stufe(z, "borin"), " alles ", Reparatur.angebot(hw, z)["preis"])
	await _bild(n)
	ebene.queue_free()

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	await _laden(Zustand.new(), "33_laden_fremd")
	var z := Zustand.new()
	z.setze("job_pelts_done")
	await _laden(z, "33_laden_bekannt")
	await _reparatur(Zustand.new(), "33_reparatur_fremd")
	z = Zustand.new()
	z.setze("job_tusks_done")
	await _reparatur(z, "33_reparatur_bekannt")
	quit(0)
