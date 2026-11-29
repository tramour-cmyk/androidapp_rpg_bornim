extends SceneTree
# 1484 (a) (Auftrag 26.11., 11:38: Vergleich Build 286 gegen main an Dorf 23/7, Wald 9/12, Wald 11/19, Höhle, Kampf Ratte Lichtung, je
# Grafikstufe Niedrig): je Ort Ladezeit kalt (erster Besuch der Karte im Lauf; das Dorf lädt beim Start), Bilder/s, langsamstes 1 %,
# Grafikzeit, Zeichenaufrufe, Dreiecke. Schreibt die Messung im Format von spiel.gd --bildrate (tools/bildrate.py --vergleich).
# Läuft auch auf Ständen ohne Grafikstufen (vor 698, Build 286): dann ohne Stufe. Lavapipe rechnet auf dem Prozessor: nur Verhältnisse.
# Kalt wie am Gerät nach dem Einspielen: vorher rm -rf ~/.cache/mesa_shader_cache (Ablage des Treibers). Aufruf im Ordner godot:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/geraete_1484.gd -- --geraete1484=<datei.json>

const RUHE := 1.5
const SEK := 4.0
var spiel


func _initialize() -> void: _lauf.call_deferred()


func _fenster(vp: RID) -> Dictionary:
	var ms: Array = []
	var gpu := 0.0
	var zeichen := 0
	var dreiecke := 0
	var t := Time.get_ticks_usec()
	var ende := t + int(SEK * 1e6)
	while t < ende:
		await process_frame
		var n := Time.get_ticks_usec()
		ms.append((n - t) / 1000.0)
		t = n
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		zeichen = maxi(zeichen, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		dreiecke = maxi(dreiecke, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	# wie Messung.werte (gibt es vor 1270 nicht): Schnitt, das schnellste der langsamsten 1 %, längste, über 50 ms
	var s := ms.duplicate(); s.sort()
	var summe := 0.0
	var langsam := 0
	for x in s:
		summe += x
		if x > 50.0: langsam += 1
	return {"fps": snappedf(1000.0 * s.size() / maxf(summe, 0.1), 0.1), "eins_ms": roundf(float(s[s.size() - maxi(1, ceili(s.size() * 0.01))])),
		"laengste_ms": roundf(float(s[-1])), "ueber50": langsam, "bilder": ms.size(), "zeichen": zeichen, "dreiecke": dreiecke, "gpu_ms": snappedf(gpu / maxf(ms.size(), 1), 0.1)}


func _lauf() -> void:
	var datei := "user://geraete_1484.json"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--geraete1484="): datei = a.get_slice("=", 1)
	var stufe := "ohne Stufen"
	if ResourceLoader.exists("res://skripte/grafik.gd"):
		var g = load("res://skripte/grafik.gd")
		g.zwang = g.NIEDRIG   # vor dem ersten Ladepunkt (spiel.gd _ready betritt das Dorf)
		stufe = "Niedrig"
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)   # betritt das Dorf am Brunnen: Ladezeit kalt
	var dorf_kalt := float(Messung.laden.get("village", -1.0))
	var td := Time.get_ticks_usec()
	for i in 3: await process_frame
	var dorf_bilder3 := (Time.get_ticks_usec() - td) / 1000.0
	for i in 2: await process_frame
	spiel.zustand.minuten = 10 * 60
	spiel.licht_nach_uhr(true)
	Herde.beachten_nicht = true
	var vp: RID = root.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var orte := {}
	for o in [["dorf", "village", Vector2i(23, 7)], ["tiefwald", "deep_forest", Vector2i(9, 12)], ["wald", "forest", Vector2i(11, 19)],
			["hoehle", "cave", Vector2i(10, 18)]]:
		spiel.betrete(String(o[1]), o[2], "DOWN")
		var t3 := Time.get_ticks_usec()
		for i in 3: await process_frame
		var bilder3 := (Time.get_ticks_usec() - t3) / 1000.0   # Shader und Pipelines beim ersten Zeichnen (das Dorf: nach dem Start)
		var kalt := dorf_kalt if o[0] == "dorf" else float(Messung.laden.get(String(o[1]), -1.0))
		if spiel.herde: spiel.herde.aus = true
		for i in 80:
			if not spiel.ui.spricht() and spiel.szene.is_empty(): break
			spiel.ui.naechste()
			await process_frame
		await create_timer(RUHE).timeout
		var w := await _fenster(vp)
		w["laden_ms"] = roundf(kalt)
		w["bilder3_ms"] = roundf(dorf_bilder3 if o[0] == "dorf" else bilder3)
		orte[o[0]] = w
		print("GERAETE1484 %s %s/%d/%d %s" % [o[0], o[1], o[2].x, o[2].y, JSON.stringify(w)])
	# Kampf Ratte auf der Lichtung des Walds (Tablet 16.11.: „Kampf (Ratte, Lichtung)“)
	spiel.betrete("forest", Vector2i(9, 29), "UP")
	if spiel.herde: spiel.herde.aus = true
	await create_timer(RUHE).timeout
	spiel.kampf_im_wald(Vector2i(9, 29), "RATTE")   # ohne await: gemessen wird der stehende Kampfort
	var bis := Time.get_ticks_msec() + 60000
	while spiel.kampf == null and Time.get_ticks_msec() < bis: await process_frame
	if spiel.kampf != null:
		await create_timer(RUHE).timeout
		var w := await _fenster(vp)
		w["laden_ms"] = roundf(Messung.kampf_ms)   # Kampfort bereit: mit den ersten Bildern unter der Blende
		orte["kampf"] = w
		print("GERAETE1484 kampf Ratte %s" % JSON.stringify(w))
	else: print("FEHLER GERAETE1484 kein Kampfort nach 60 s")
	var f := FileAccess.open(datei, FileAccess.WRITE)
	f.store_string(JSON.stringify({"renderer": RenderingServer.get_current_rendering_method(), "grafik": RenderingServer.get_video_adapter_name(),
		"cpu": OS.get_processor_name(), "kerne": OS.get_processor_count(), "stufe": stufe, "orte": orte,
		"namen": {"dorf": "Dorf 23/7", "tiefwald": "Wald 9/12", "wald": "Wald 11/19", "hoehle": "Höhle 10/18", "kampf": "Kampf Ratte"}}, "  "))
	f.close()
	print("GERAETE1484 fertig %s (%s, %d Orte)" % [datei, stufe, orte.size()])
	quit()
