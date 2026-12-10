extends SceneTree
# 4.5 Film (Chef 10.12., 17:56 „Ja, zu 1.“): Laden aus den Spielständen mit Ladeblende und Ortsbild wie „Weiter“. Legt einen
# Spielstand im Flüsterwald bei Garrick an (Platz 4), öffnet im Hauptmenü „Spielstände“, tippt dort „Laden“, zeigt die Blende, den
# Ortsaufbau und den Ort; danach wird der Platz wieder gelöscht. Wie hauptmenue_weiter_film.gd steht der Ortsaufbau STILL_S still.
# Im Ordner godot:
#   xvfb-run -a godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#     --write-movie <datei.avi> --fixed-fps 30 -s res://tests/spielstaende_laden_film.gd -- --film45 [--minuten=600]

const PLATZ := 4
const STILL_S := 2.9

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var minuten := 10 * 60
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--minuten="): minuten = int(a.get_slice("=", 1))
	var z := Zustand.new()
	z.setze(Geschichte.INTRO_DONE)
	z.minuten = minuten
	var hw := BrsHeld.neu()
	hw.voll()
	Spielstand.platz = PLATZ
	Spielstand.speichere(z, hw, {"karte": "forest", "x": 11, "y": 10, "blick": "LEFT"})
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 20: await process_frame
	Hauptmenue.vorspann_gezeigt = true
	var ebene := CanvasLayer.new()
	ebene.layer = 50
	root.add_child(ebene)
	var hm := Hauptmenue.new(spiel.ui)
	ebene.add_child(hm)
	for i in 30: await process_frame
	hm.spielstaende()
	for i in 45: await process_frame
	var w := {}
	hm.fertig.connect(func(x): w.merge(x))   # vor 4.5 kam fertig gleich beim Tippen, ohne Blende
	var s: Spielstaende = hm.find_children("*", "Spielstaende", true, false)[0]
	s.laden.emit(PLATZ)
	for i in 3: await process_frame
	s.laden.emit(PLATZ)   # nachgetippt: darf nichts auslösen
	while w.is_empty(): await process_frame
	for g in hm.find_children("*", "Ladeglut", true, false): g.set_process(false)
	for i in int(STILL_S * 30): await process_frame
	ebene.queue_free()
	spiel.starte(w)
	for i in 300: await process_frame
	print("FILM45 fertig: %s" % w)
	Spielstand.loesche(PLATZ)
	quit()

