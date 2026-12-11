extends SceneTree
# Wilhelm 11.12. (Proben Boden und Kleintiere, bodenleben.gd): ein Bild aus der Spielkamera an einer Stelle der Gebietskarte und die
# Kosten: Zeichenaufrufe, Dreiecke, mittlere Bildzeit über die letzten Bilder (am Rechner nur als Verhältnis brauchbar).
# Variante über die Umgebung BODENLEBEN (AUS = ohne Bodenleben, leer = Vorgabe der Daten). Aufruf:
#   BODENLEBEN=AB godot --path . --rendering-method mobile -s res://tests/bodenleben_bilder.gd -- --bild=<datei.png> --ort=forest
#     --kachel=9,29 --blick=UP [--nacht] [--messen=20] [--warten=40] [--zoom=10.2]

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var a := {"bild": "", "ort": "forest", "kachel": "9,29", "blick": "UP", "messen": "20", "warten": "40"}
	var nacht := false
	for s in OS.get_cmdline_user_args():
		if s == "--nacht": nacht = true
		elif s.begins_with("--") and s.contains("="):
			a[s.substr(2, s.find("=") - 2)] = s.substr(s.find("=") + 1)
	if a.has("zoom"): Kamera.test_kacheln = float(a["zoom"])   # weiteste Sicht wie Fingerzoom ganz heraus (10,2 Kacheln)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 23 * 60 if nacht else 10 * 60
	var k := Vector2i(int(a["kachel"].get_slice(",", 0)), int(a["kachel"].get_slice(",", 1)))
	spiel.betrete(a["ort"], k, a["blick"])
	for i in 10: await process_frame
	if spiel.herde:
		spiel.herde.aus = true
		spiel.herde.visible = false   # Bilder ohne Monster: die streifen zufällig und stören den Vergleich
	if nacht:
		spiel.licht.ziel = 1.0
		spiel.licht.stelle(1.0)
		spiel._nacht(1.0)
	spiel.ui.mess.visible = false
	spiel.ui.oben.visible = false
	spiel.held.setze(k, a["blick"])
	for i in 3: spiel.kamera.springe()
	for i in int(a["warten"]): await process_frame
	spiel.ui.textfeld.visible = false
	var n := int(a["messen"])
	var vp := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	await process_frame
	var t0 := Time.get_ticks_usec()
	var gpu := 0.0; var cpu := 0.0
	for i in n:
		await process_frame
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0 / n
	await RenderingServer.frame_post_draw
	var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var pr := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	if a["bild"] != "": root.get_texture().get_image().save_png(a["bild"])
	print("BODENLEBEN-MESSUNG ort=%s kachel=%s nacht=%s variante=%s aufrufe=%d dreiecke=%d bildzeit_ms=%.1f gpu_ms=%.1f cpu_ms=%.1f" % [a["ort"], a["kachel"], nacht, OS.get_environment("BODENLEBEN"), dc, pr, ms, gpu / n, cpu / n])
	quit()
