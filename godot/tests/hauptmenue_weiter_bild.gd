extends SceneTree
# 4.1 Probebild (Chef 07.12., 17:43: „Weiter“ zeigt nichts; Entwurf erst als Bild): Hauptmenü vor dem Tippen, „Weiter“ leuchtet,
# Schwarz mit Ortsname und Glut, die Glut vergrößert. Tippt zweimal und zählt, wie oft das Menü fertig meldet (soll 1).
# Braucht einen Spielstand im Nutzerordner. Nur mit Fenster, im Ordner godot:
#   xvfb-run -a godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#     -s res://tests/hauptmenue_weiter_bild.gd -- --aus=<ordner>

var aus := ""
var gemeldet := 0

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
	_lauf.call_deferred()

func knips(n: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(aus + "/" + n + ".png")
	print("BILD ", aus + "/" + n + ".png")

func _lauf() -> void:
	DirAccess.make_dir_recursive_absolute(aus)
	if Spielstand.lade().is_empty():
		print("WEITER41 kein Spielstand"); quit(1); return
	Hauptmenue.vorspann_gezeigt = true
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	hm.fertig.connect(func(_w): gemeldet += 1)
	for i in 20: await process_frame
	await knips("41_vorher")
	var weiter: Button = null
	for b in hm.find_children("*", "Button", true, false):
		for l in b.find_children("*", "Label", true, false):
			if (l as Label).text.begins_with("WEITER") or (l as Label).text.begins_with("CONTINUE"): weiter = b
	if weiter == null:
		print("WEITER41 kein Knopf Weiter"); quit(1); return
	weiter.pressed.emit()
	weiter.pressed.emit()   # doppelt getippt
	for i in 4: await process_frame
	await knips("41_leuchtet")
	await create_timer((Hauptmenue.weiter_ms("leucht_ms") + Hauptmenue.weiter_ms("schwarz_ms")) / 1000.0 + 0.3).timeout
	await knips("41_schwarz")
	await create_timer(0.7).timeout
	await knips("41_schwarz_spaeter")   # die Glut glimmt: anders hell als im Bild davor
	print("WEITER41 fertig gemeldet: %d (soll 1)" % gemeldet)
	quit(0 if gemeldet == 1 else 1)
