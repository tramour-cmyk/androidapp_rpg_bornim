extends SceneTree
# Rücken-Umhang 552: der Platz „Umhang“ in den Menüs, als Bild (1080 × 2340): Reiter Ausrüstung mit angelegtem Umhang, Reiter
# Tasche mit Umhängen im Rucksack, Fenster eines Umhangs (Wehrmantel) mit „Anlegen“, Laden Kaufen und Verkaufen (Leiste „Angelegt“).
# Braucht für die Figur die Kaufmodelle; mit Fenster:
#   godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 1080x2340 -s res://tests/umhang_menue_bild_552.gd -- --aus=<ordner>
var aus := "."

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
	_lauf.call_deferred()

func _bild(n: String, hinten := false) -> void:
	for i in 30: await process_frame
	for d in root.find_children("*", "SubViewportContainer", true, false):
		if not d is Drehteller: continue
		d.dreht = false
		if d.teller: d.teller.rotation.y = PI * 0.82 if hinten else -0.5
		if d.get("_v"): d._v.render_target_update_mode = SubViewport.UPDATE_ALWAYS   # das Standbild zeichnet sonst nicht neu
	for i in 60: await process_frame   # das Tuch schwingt nach dem Sprung des Tellers aus
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [aus, n])
	print("BILD %s/%s.png" % [aus, n])

func _lauf() -> void:
	DirAccess.make_dir_recursive_absolute(aus)
	Sprache.lade()
	Sprache.setze("de")
	var z := Zustand.new()
	z.name = "Thora"; z.gold = 640
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	Testmodus.stufe_setzen(hw, z, 5)
	hw.ausruestung["CLOAK"] = {"uid": z.neue_uid(), "base": "cloak", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	z.beutel.append({"uid": z.neue_uid(), "base": "mantle", "rarity": "UNCOMMON", "ilvl": 3, "rolls": [], "name_seed": 4})
	z.beutel.append(Beute.einzel("cloak_protection", z.neue_uid(), 4))   # Wehrmantel der Riesenspinne
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	var m := Menue.new(hw, z)
	ebene.add_child(m)
	await process_frame
	m.reiter = "ausruestung"; m.baue()
	await _bild("menue_ausruestung_vorn")
	await _bild("menue_ausruestung_hinten", true)
	m.reiter = "tasche"; m.baue()
	await _bild("menue_tasche")
	var f := m.fenster_b(z.beutel[z.beutel.size() - 1])
	await _bild("menue_fenster_wehrmantel")
	if f: f.queue_free()
	m.queue_free()
	var l := LadenSchirm.new(hw, z, Laden.new(["potion", "remedy"], false))
	ebene.add_child(l)
	await _bild("laden_kaufen")
	l.seite = "verkaufen"; l.baue()
	await _bild("laden_verkaufen")
	print("UMHANGMENUE552 fertig")
	quit(0)
