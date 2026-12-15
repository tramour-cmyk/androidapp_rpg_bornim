extends SceneTree
# Nachtlicht (Chef 15.12., 21:50 „102“): Bilder nachts in Bornim aus der Spielkamera, wie im Spiel (Held, Leiste, Nebel aus).
# Kein Test in den Läufen, nur Werkzeug am Rechner. Aufruf im Ordner godot:
#   xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 \
#   -s res://tests/nachtlicht_bild.gd -- --aus=<ordner>
const STELLEN := [["markt", Vector2i(12, 13)], ["haeuser_nord", Vector2i(7, 7)], ["haeuser_sued", Vector2i(5, 21)]]
var spiel

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var aus := "/tmp"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
	DirAccess.make_dir_recursive_absolute(aus)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	Testmodus.alles_sichtbar = true
	for s in STELLEN:
		spiel.kampf_laeuft = true
		spiel.zustand.minuten = 23 * 60
		spiel.betrete("village", s[1], "UP")
		await create_timer(1.5).timeout
		spiel.licht.ziel = 1.0
		spiel.licht.stelle(1.0)
		spiel._nacht(1.0)
		spiel.kamera.springe()
		await create_timer(2.5).timeout
		var g = spiel.gebiet
		print("GRAFIK ", Grafik.aktiv, " lampe ", g.lampen[0].light_energy, " ", g.lampen[0].omni_range, " sichtbar ", g.lampen.filter(func(o): return o.is_visible_in_tree()).size(), " schatten ", g.lampen[0].shadow_enabled, " boden insel_kraft ", g.boden.get_shader_parameter("insel_kraft") if g.boden else -1, " night ", g.boden.get_shader_parameter("night") if g.boden else -1)
		print("NACHTLICHT ", s[0], " Lampen ", spiel.gebiet.lampen.size(), " Fenster ", spiel.gebiet.get("fenster_lichter").size() if spiel.gebiet.get("fenster_lichter") != null else -1)
		paused = true   # alle drei Fassungen im selben Augenblick
		await spiel.knips("%s/%s_nach.png" % [aus, s[0]])
		var la := []
		for o in g.lampen:
			la.append([o.light_energy, o.omni_range, o.omni_attenuation, o.shadow_enabled])
			o.shadow_enabled = false
		await spiel.knips("%s/%s_ohneschatten.png" % [aus, s[0]])
		for o in g.lampen:   # vorher (main bis 15.12.): 1,4 × Nacht, 3 m, Abfall 0,8, ohne Schatten; Fenster ohne Licht; Insel 0,6
			o.light_energy = 1.4; o.omni_range = 3.0; o.omni_attenuation = 0.8
		for f in g.fenster_lichter: f.visible = false
		for m in [g.boden, g.halme, g.wasser]:
			if m: m.set_shader_parameter("insel_kraft", 0.6)
		await spiel.knips("%s/%s_vor.png" % [aus, s[0]])
		for i in g.lampen.size():
			var o = g.lampen[i]
			o.light_energy = la[i][0]; o.omni_range = la[i][1]; o.omni_attenuation = la[i][2]; o.shadow_enabled = la[i][3]
		for f in g.fenster_lichter: f.visible = true
		for m in [g.boden, g.halme, g.wasser]:
			if m: m.set_shader_parameter("insel_kraft", float(Gebiet.nachtlicht()["insel_kraft"]))
		paused = false
	quit(0)
