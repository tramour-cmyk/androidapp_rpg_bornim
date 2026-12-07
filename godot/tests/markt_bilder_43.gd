extends SceneTree
# 4.3 Marktplatz (Chef 06.12., 22:43): Bilder vom Marktplatz bei Tag (12 Uhr) und Nacht (23 Uhr) aus Sicht des Helden,
# dazu die Bildrate am Markt (4 s), je Grafikstufe (--grafik=hoch|mittel|niedrig). Vorher und nachher gleich aufgerufen.
# Aufruf im Ordner godot: godot --path . --resolution 540x1170 -s res://tests/markt_bilder_43.gd -- --markt=<ordner> --grafik=hoch

const ORTE := [["markt", Vector2i(17, 13), "UP"], ["stand", Vector2i(13, 14), "UP"], ["tuch", Vector2i(20, 14), "UP"], ["kraeuter", Vector2i(13, 18), "UP"], ["brunnen", Vector2i(18, 18), "UP"]]
# nah (Chef 07.12.: freie Kamera): Held vor dem Stand (unsichtbar, verdeckt sonst die Ware), Kamera gedreht (Gieren Grad) und nah (Bildbreite m), nur bei Tag
const NAHE := [["obst_nah", Vector2i(14, 13), 20.0, 4.5], ["tuch_nah", Vector2i(21, 13), 20.0, 4.5], ["kraeuter_nah", Vector2i(14, 15), 135.0, 4.0], ["kraeuter_vorn", Vector2i(13, 17), 30.0, 4.5]]
const ZEITEN := [["tag", 12 * 60], ["nacht", 23 * 60]]

var spiel


func _lauf() -> void:
	var dir := ""
	var stufe := "hoch"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--markt="): dir = a.substr(8)
		if a.begins_with("--grafik="): stufe = a.substr(9)
	DirAccess.make_dir_recursive_absolute(dir)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5:
		await process_frame
	for z in ZEITEN:
		spiel.zustand.minuten = z[1]
		for o in ORTE:
			spiel.betrete("village", o[1], o[2])
			await create_timer(1.5).timeout
			for n in ["mess", "oben", "leiste", "textfeld"]:
				var k = spiel.ui.get(n)
				if k: k.visible = false
			var nacht: float = 1.0 - spiel.tageslicht(z[1])
			spiel.licht.ziel = nacht
			spiel.licht.stelle(nacht)
			await create_timer(2.5).timeout
			await spiel.knips("%s/%s_%s_%s.png" % [dir, o[0], z[0], stufe])
			if o[0] == "markt":
				var w: Dictionary = await spiel._bildrate_fenster()
				print("MARKT43 %s %s %s" % [z[0], stufe, JSON.stringify(w)])
	spiel.zustand.minuten = ZEITEN[0][1]
	for o in NAHE:
		spiel.betrete("village", o[1], "UP")
		await create_timer(1.5).timeout
		for n in ["mess", "oben", "leiste", "textfeld"]:
			var k = spiel.ui.get(n)
			if k: k.visible = false
		var tag: float = 1.0 - spiel.tageslicht(ZEITEN[0][1])
		spiel.licht.ziel = tag
		spiel.licht.stelle(tag)
		for c in spiel.find_children("*", "CanvasLayer", true, false): c.visible = false   # nah ohne Knoepfe
		spiel.held.visible = false
		spiel.kamera.gieren_ziel = o[2]
		spiel.kamera.zoom = o[3]
		spiel.kamera.springe()
		await create_timer(2.5).timeout
		await spiel.knips("%s/%s_%s.png" % [dir, o[0], stufe])
	quit(0)


func _initialize() -> void:
	_lauf.call_deferred()
