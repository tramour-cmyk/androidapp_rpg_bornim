extends SceneTree
# 4.1 Film (Chef 07.12., „Passt“ zum Entwurf): Hauptmenü, Tippen auf „Weiter“ (zweimal), Leuchten, Schwarz mit Ortsname und Glut,
# Ortsaufbau, Ortsblende mit stehendem Namen und Satz, der Ort. Wie spiel.gd _ready: Menü auf eigener Ebene, danach starte().
# Der Film läuft mit fester Bildrate: der Ortsaufbau ist darin ein Bild, am Handy steht dort das Schwarz mit Name und Glut still.
# Braucht einen Spielstand im Nutzerordner. Im Ordner godot:
#   xvfb-run -a godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#     --write-movie <datei.avi> --fixed-fps 30 -s res://tests/hauptmenue_weiter_film.gd -- --film41

const STILL_S := 2.9

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	if Spielstand.lade().is_empty():
		print("FILM41 kein Spielstand"); quit(1); return
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 20: await process_frame
	Hauptmenue.vorspann_gezeigt = true
	var ebene := CanvasLayer.new()
	ebene.layer = 50
	root.add_child(ebene)
	var hm := Hauptmenue.new(spiel.ui)
	ebene.add_child(hm)
	for i in 45: await process_frame
	var weiter: Button = null
	for b in hm.find_children("*", "Button", true, false):
		for l in b.find_children("*", "Label", true, false):
			if (l as Label).text.begins_with("WEITER"): weiter = b
	weiter.pressed.emit()
	for i in 3: await process_frame
	weiter.pressed.emit()   # nachgetippt: darf nichts auslösen
	var w: Dictionary = await hm.fertig
	# am Rechner baut der Film den Ort in einem Bild; am Handy steht das Bild so lange still (A56 Dorf 2,9 s, LISTE-TESTGERAETE):
	# die Glut hält an, das Bild steht STILL_S
	for g in hm.find_children("*", "Ladeglut", true, false): g.set_process(false)
	for i in int(STILL_S * 30): await process_frame
	ebene.queue_free()
	spiel.starte(w)
	for i in 300: await process_frame
	print("FILM41 fertig: %s" % Messung.weiter_zeile)
	quit()
