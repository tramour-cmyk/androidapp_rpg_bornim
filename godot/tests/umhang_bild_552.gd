extends SceneTree
# Rücken-Umhang 552: Bild des Helden mit Umhang wie im Menü Ausrüstung (Drehteller), von hinten, schräg, von der Seite, von vorn.
# Nur mit Fenster und Kaufdaten:
#   godot --path . --rendering-driver vulkan --rendering-method mobile -s res://tests/umhang_bild_552.gd -- --aus=<ordner>
#     [--volk=HUMAN --g=m --herkunft=Wachsoldat --bew=Rennen --ohne --schild --name=<datei>]
var aus := "."
var volk := "HUMAN"
var g := "m"
var herkunft := "Wachsoldat"
var bew := ""
var ohne := false
var schild := false
var name_ := ""

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--volk="): volk = a.substr(7)
		if a.begins_with("--g="): g = a.substr(4)
		if a.begins_with("--herkunft="): herkunft = a.substr(11)
		if a.begins_with("--bew="): bew = a.substr(6)
		if a.begins_with("--name="): name_ = a.substr(7)
		if a == "--ohne": ohne = true
		if a == "--schild": schild = true
	_l.call_deferred()

func wahl() -> Dictionary:
	var hw := BrsHeld.fuer_spiel("Test", String(HeldFigur.VOLK_MODELL.find_key(volk)), herkunft)
	var a: Dictionary = hw.ausruestung.duplicate()
	if not ohne: a["CLOAK"] = {"base": "cloak"}
	if schild:
		a["MAIN_HAND"] = {"base": "longsword"}; a["OFF_HAND"] = {"base": "round_shield"}
	else:
		a.erase("MAIN_HAND"); a.erase("OFF_HAND")
	return {"herkunft": herkunft, "volk": volk, "aussehen": {"geschlecht": g}, "ausruestung": a}

func _l() -> void:
	DirAccess.make_dir_recursive_absolute(aus)
	if not HauptmenueHelden.da():
		print("UMHANGBILD552 ohne Kaufdaten"); quit(0); return
	Beute.plaetze_aus_probe = []
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1600, 760)
	DisplayServer.window_set_size(Vector2i(1600, 760))
	var bg := ColorRect.new()
	bg.color = Color(0.36, 0.38, 0.40)
	bg.size = Vector2(1600, 760)
	root.add_child(bg)
	var reihe := HBoxContainer.new()
	reihe.size = Vector2(1600, 760)
	root.add_child(reihe)
	for w in [180.0, 140.0, 90.0, 0.0]:
		var d := Drehteller.new(wahl(), 1.6, false)
		d.custom_minimum_size = Vector2(400, 760)
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d.size_flags_vertical = Control.SIZE_EXPAND_FILL
		reihe.add_child(d)
		if d.teller:
			d.teller.rotation.y = deg_to_rad(w)
			var ap := Gebiet.finde(d.teller, "AnimationPlayer") as AnimationPlayer
			if ap and bew != "":
				Gebiet.bewegungen(ap, [bew])
				if ap.has_animation(bew): ap.play(bew)
	for k in (47 if bew != "" else 30): await process_frame
	await RenderingServer.frame_post_draw
	var p := "%s/%s.png" % [aus, name_ if name_ != "" else "umhang_%s_%s%s%s" % [volk, g, "_" + bew if bew != "" else "", "_schild" if schild else ""]]
	root.get_texture().get_image().save_png(p)
	print("BILD ", p)
	quit(0)
