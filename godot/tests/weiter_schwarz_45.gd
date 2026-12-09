extends SceneTree
# 4.5 Fund Schwarz nach „Weiter“ (Sokrates 09.12., 00:57 für den Chef: Test je Ort, rot über 650 ms): je Ort ein Spielstand, Tippen auf
# „Weiter“ im Hauptmenü in echter Zeit, gemessen wird vom Tippen bis Schwarz mit Name und Glut steht (Messung.weiter_schwarz). Hinter dem
# Menü wie im Spiel keine 3D-Welt (ladebild_messung.gd ohne_welt). Der Ort wird nicht aufgebaut: das Schwarz kommt vorher.
# Vor dem Bau (zwei gezeichnete Bilder nach dem Einblenden) am Rechner 8 von 20 Läufen über 650 ms.
# Im Ordner godot: xvfb-run -a godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#   -s res://tests/weiter_schwarz_45.gd

const GRENZE_MS := 650
const PLATZ := 4
const ORTE := [["village", 23, 7], ["inn", 4, 6], ["forest", 9, 30], ["cave", 10, 18]]

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 20: await process_frame
	load("res://tests/ladebild_messung.gd").ohne_welt(spiel)
	Hauptmenue.vorspann_gezeigt = true
	var fehler := 0
	for o in ORTE:
		var z := Zustand.new()
		z.setze(Geschichte.INTRO_DONE)
		z.minuten = 23 * 60
		var hw := BrsHeld.neu()
		hw.voll()
		Spielstand.platz = PLATZ
		Spielstand.speichere(z, hw, {"karte": o[0], "x": o[1], "y": o[2], "blick": "DOWN"})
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
		if weiter == null:
			print("FEHLER 45 %s: kein Knopf „Weiter“" % o[0]); fehler += 1
		else:
			weiter.pressed.emit()
			await hm.fertig
			var ms := Messung.weiter_schwarz - Messung.weiter_tipp
			var gut := ms > 0 and ms <= GRENZE_MS
			if not gut: fehler += 1
			print("%s %s: Schwarz nach %d ms (Grenze %d)" % ["gut" if gut else "FEHLER 45", o[0], ms, GRENZE_MS])
		Messung.weiter_tipp = -1; Messung.weiter_schwarz = -1
		ebene.queue_free()
		for i in 5: await process_frame
	Spielstand.loesche(PLATZ)
	print("WEITERSCHWARZ45 %s" % ("alles gut" if fehler == 0 else "%d Fehler" % fehler))
	quit(1 if fehler else 0)
