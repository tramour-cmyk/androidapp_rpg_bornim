extends SceneTree
# 4.5 Film (Chef 10.12., 18:12: Ladebild in allen Fällen, wo das Laden länger dauert): die Ladeblende ohne Hauptmenü.
#   --fall=fortsetzen  Rückkehr, nachdem Android das Spiel beendet hat (spiel.gd _ready: Fortsetzen), Spielstand im Flüsterwald
#   --fall=neu         neues Spiel (Schnellstart ohne Vorspann), Aufbau der Schenke
# Wie hauptmenue_weiter_film.gd steht der Ortsaufbau STILL_S still. Im Ordner godot:
#   xvfb-run -a godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#     --write-movie <datei.avi> --fixed-fps 30 -s res://tests/spiel_ladeblende_film.gd -- --fall=fortsetzen

const PLATZ := 4
const STILL_S := 2.9

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var fall := "fortsetzen"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fall="): fall = a.get_slice("=", 1)
	var z := Zustand.new()
	z.setze(Geschichte.INTRO_DONE)
	z.minuten = 22 * 60
	var hw := BrsHeld.neu()
	hw.voll()
	Spielstand.platz = PLATZ
	Spielstand.speichere(z, hw, {"karte": "forest", "x": 11, "y": 10, "blick": "LEFT"})
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 20: await process_frame
	spiel.blende.color.a = 1.0
	for i in 15: await process_frame
	# am Rechner baut der Film den Ort in einem Bild; am Handy steht die Blende so lange: Glut anhalten, sobald die Blende steht
	var halt := func():
		while spiel._ladeblende == null: await process_frame
		for i in 12: await process_frame
		for g in spiel._ladeblende.find_children("*", "Ladeglut", true, false): g.set_process(false)
		for i in int(STILL_S * 30): await process_frame
	if fall == "neu": spiel.starte({"name": "Alrik", "brs": BrsHeld.neu().als_daten(), "platz": PLATZ, "schnell": true})
	else: spiel.starte({"platz": PLATZ, "laden": true, "ladeblende": true})
	for i in 330: await process_frame
	print("FILM45B fertig: %s" % fall)
	Spielstand.loesche(PLATZ)
	quit()
