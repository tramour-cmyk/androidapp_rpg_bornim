extends SceneTree
# Grimmzahn mit seiner Leibwache auf der Karte, wie im Spiel (Nebel, Kamera und Licht am Tag): der Held kommt heran, geht neben ihn
# und bleibt stehen. Aufruf im Ordner godot: --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 --fixed-fps 30
#   --write-movie grimm.avi -s res://probe/rudel_grimm.gd -- --rudelgrimm. Zeilen RUDELFILM: von, bis (Bild) und Abstände.

func _initialize() -> void: _lauf.call_deferred()

func warte(s: float) -> void:
	for i in int(s * 30.0): await process_frame

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	spiel.zustand.minuten = 720
	Herde.neues_spiel()
	Herde.bestand["deep_forest"] = []
	spiel.blende.color.a = 1.0
	spiel.betrete("deep_forest", Vector2i(21, 10), "UP")
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	await warte(1.5)
	spiel.blende.color.a = 0.0
	print("RUDELFILM von bild=%d gaeste=%d" % [Engine.get_process_frames(), spiel.herde.gaeste.size()])
	await warte(0.8)
	for t in [Vector2i(22, 6), Vector2i(24, 6), Vector2i(22, 6)]:
		spiel.held.geh_zu(spiel.karte.kachel_pos(t))
		for i in 200:
			await process_frame
			if not spiel.held.geht(): break
		await warte(1.0)
		print("RUDELFILM Held %s bild=%d Wölfe %s" % [spiel.held.kachel, Engine.get_process_frames(), spiel.herde.gaeste[0].gefolge.map(func(b: Begleiter) -> String: return "%s wach=%s sichtbar=%s" % [b.ort, b.wach, b.is_visible_in_tree()])])
	await warte(2.0)
	print("RUDELFILM bis bild=%d kampf=%s" % [Engine.get_process_frames(), spiel.im_kampf])
	quit(0)
