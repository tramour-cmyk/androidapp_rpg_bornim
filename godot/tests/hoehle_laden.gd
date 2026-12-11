extends SceneTree
# Samuel (Chef-Feedback Pico 09.12., 19:01: „Weiter (cave): erstes Bild nach 6087 ms; Schwarz nach 632 ms, Ortsaufbau 3443 ms“):
# misst „Weiter“ in einen Ort wie am Gerät, kalt: Spielstand an diesem Ort, dann ein frischer Start, der über Fortsetzen (wie nach
# „Weiter“, ohne Hauptmenü) gleich dort beginnt. Zerlegt den Ortsaufbau (Messung.schritt), die Figuren (Messung.teil) und die Zeit
# bis zum ersten Bild. Lavapipe rechnet auf dem Prozessor: die Anteile zählen, nicht die Zahl. Zwei Läufe im Ordner godot:
#   ORT=cave KACHEL=4,15 xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/hoehle_laden.gd -- --vorbereiten
#   rm -rf ~/.cache/mesa_shader_cache; xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/hoehle_laden.gd

func _initialize() -> void: _lauf.call_deferred()


func _lauf() -> void:
	if "--vorbereiten" in OS.get_cmdline_user_args():
		var spiel = load("res://spiel.tscn").instantiate()
		root.add_child(spiel)   # mit Argument: das Dorf am Brunnen
		var ort := OS.get_environment("ORT") if OS.get_environment("ORT") != "" else "cave"
		var k := (OS.get_environment("KACHEL") if OS.get_environment("KACHEL") != "" else "4,15").split(",")
		spiel.betrete(ort, Vector2i(int(k[0]), int(k[1])), "UP")
		Spielstand.platz = 1
		Spielstand.speichere(spiel.zustand, spiel.held_werte(), spiel.platz())
		Fortsetzen.merke(1)
		print("HOEHLE vorbereitet: %s %s" % [ort, k])
		quit(0)
		return
	# wie das Hauptmenü: Vorlader liest die Modelle des gespeicherten Orts, solange es steht (MENUE_MS, Vorgabe 1500 ms)
	var ort := String(Spielstand.lade(1).get("ort", {}).get("karte", ""))
	var t_menue := Time.get_ticks_usec()
	Vorlader.starte(ort)
	await create_timer(float(OS.get_environment("MENUE_MS") if OS.get_environment("MENUE_MS") != "" else "1500") / 1000.0).timeout
	print("HOEHLE Menü %.0f ms (Vorlader %s)" % [(Time.get_ticks_usec() - t_menue) / 1000.0, "an" if Vorlader.an() else "aus"])
	Messung.weiter_getippt()
	print("HOEHLE Pipelines vor dem Aufbau %s" % [_pipelines()])
	var t0 := Time.get_ticks_usec()
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)   # ohne Argument: Fortsetzen, starte, betrete den gespeicherten Ort
	var aufbau := (Time.get_ticks_usec() - t0) / 1000.0
	var schritte: Dictionary = Messung.schritte.duplicate()
	var figuren: Array = Messung.figuren.duplicate()
	print("HOEHLE Pipelines nach dem Aufbau %s" % [_pipelines()])
	var t := Time.get_ticks_usec()
	var bild := []
	for i in 3:
		await RenderingServer.frame_post_draw
		bild.append((Time.get_ticks_usec() - t) / 1000.0)
		print("HOEHLE Pipelines nach Bild %d (%.0f ms) %s" % [i + 1, bild[-1], _pipelines()])
	print("HOEHLE Aufbau (Szene und betrete) %.0f ms, Laden %s ms; Bilder danach %s ms" % [aufbau, Messung.laden, bild])
	var namen := schritte.keys()
	namen.sort_custom(func(a, b): return float(schritte[a]) > float(schritte[b]))
	for n in namen: print("HOEHLE Schritt %-32s %7.0f ms" % [n, schritte[n]])
	for f in figuren:
		var tt: Dictionary = f[1]
		var summe := 0.0
		for x in tt: summe += float(tt[x])
		var teile := tt.keys()
		teile.sort_custom(func(a, b): return float(tt[a]) > float(tt[b]))
		print("HOEHLE Figur %-12s %6.0f ms: %s" % [f[0], summe, ", ".join(teile.slice(0, 6).map(func(x): return "%s %.0f" % [x, tt[x]]))])
	await create_timer(0.5).timeout
	print("HOEHLE " + Messung.weiter_zeile)
	quit(0)


## Pipelines, die der Renderer bisher gebaut hat (Leinwand, Netz, Fläche, beim Zeichnen, Spezialisierung)
func _pipelines() -> Array:
	return [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH, Performance.PIPELINE_COMPILATIONS_SURFACE,
		Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION].map(func(m): return int(Performance.get_monitor(m)))
