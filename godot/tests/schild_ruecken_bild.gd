extends "res://tests/schild_ruecken_alle.gd"
# Xanthippe (Chef 11.12., 08:22): Bilder zum Rückenschild im Drehteller wie in der Ausrüstung, je Fall von der Seite und schräg
# hinten. Nur mit Fenster; PNG nach OBERFLAECHE_AUS als rs_<n>.png. FAELLE wie unten.

const FAELLE := [["Mensch", "m", "Wachsoldat", "round_shield"], ["Mensch", "w", "Wachsoldat", "shield"],
	["Zwerg", "m", "Wachsoldat", "round_shield"], ["Mensch", "m", "Herumtreiber", "shield"]]

func _lauf() -> void:
	Sprache.lade()
	var aus := OS.get_environment("OBERFLAECHE_AUS")
	for i in FAELLE.size():
		var f: Array = FAELLE[i]
		var z := Zustand.new()
		var hw := BrsHeld.fuer_spiel("Thora", f[0], f[2], z.neue_uid)
		var w := HeldFigur.wahl(hw, z)
		w["aussehen"] = HeldFigur.vorgabe(f[2], f[1], HeldFigur.volk_modell(f[0]))
		var a: Dictionary = (w.get("ausruestung", {}) as Dictionary).duplicate(true)
		a["OFF_HAND"] = {"base": f[3], "uid": 999001}
		w["ausruestung"] = a
		var dt := Drehteller.new(w, 1.6)
		dt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		root.add_child(dt)
		for j in 20: await process_frame
		var reihe: Array[Image] = []
		for winkel in [90.0, 150.0, 270.0]:
			dt.teller.rotation.y = deg_to_rad(winkel)
			dt.set_process(false)
			for j in 4: await process_frame
			await RenderingServer.frame_post_draw
			reihe.append(dt.get_child(0).get_texture().get_image())
		var b := reihe[0].get_width(); var h := reihe[0].get_height()
		var ges := Image.create(b * 3, h, false, Image.FORMAT_RGBA8)
		ges.fill(Color(0.05, 0.04, 0.03))
		for j in 3:
			var x := reihe[j]; x.convert(Image.FORMAT_RGBA8)
			ges.blend_rect(x, Rect2i(0, 0, b, h), Vector2i(b * j, 0))
		ges.save_png(aus + "/rs_%d.png" % i)
		print("BILD ", aus + "/rs_%d.png" % i, " ", f)
		dt.queue_free()
		for j in 3: await process_frame
	quit(0)
