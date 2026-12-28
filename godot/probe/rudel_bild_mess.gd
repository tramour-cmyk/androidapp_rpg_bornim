extends SceneTree
# Rudel auf der Karte (begleiter.gd): Rechenzeit je Bild im Flüsterwald (7 Streuner) und Tiefen Wald (13), mit und ohne Rudel,
# dieselben Monster an denselben Plätzen. Zeile RUDELMESS je Lage: Figuren, wache Begleiter, Bild ms (Mittel, 95 %), Prozess ms,
# Zeichnen CPU und GPU ms, Zeichenaufrufe, Betreten ms. Mit Fenster und Renderer des Handys, im Ordner godot:
#   godot --rendering-driver vulkan --rendering-method mobile --disable-vsync --path . --resolution 540x1170 -s res://probe/rudel_bild_mess.gd

const LAGEN := [
	# Karte, Held, Monster [Art, Kachel, Jungwölfe]; „nah“: zwei Rudel um den Helden, „verteilt“: wie sie die Karte streut
	["forest", "nah", Vector2i(12, 19), [["wolf", Vector2i(15, 18), 2], ["goblin", Vector2i(12, 24), 2]]],
	["forest", "verteilt", Vector2i(9, 17), []],
	["deep_forest", "nah", Vector2i(12, 31), [["wolf", Vector2i(14, 30), 2], ["goblin", Vector2i(9, 30), 2], ["kobold", Vector2i(12, 34), 2]]],
	["deep_forest", "verteilt", Vector2i(21, 18), []],
]
const REST := ["giant_rat", "goblin", "boar", "kobold", "wolf", "giant_centipede", "stirge", "goblin_archer", "wolf", "boar", "kobold", "goblin", "goblin_shaman"]

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	Engine.max_fps = 0
	Herde.beachten_nicht = true
	spiel.zustand.minuten = 720
	for runde in 2:
		for l in LAGEN:
			for an in [false, true]:
				Begleiter.werte()["an"] = an
				seed(7)
				var anzahl := 7 if l[0] == "forest" else 13
				Herde.bestand[l[0]] = _bestand(l, anzahl)
				# Runde 0 kalt wie beim ersten Betreten, Runde 1 warm; die Blende deckt die kürzeste Zeit einer Ortstafel
				if runde == 0: ModellSpeicher.leeren()
				spiel.blende.color.a = 1.0
				var t0 := Time.get_ticks_usec()
				spiel.betrete(l[0], l[2], "DOWN")
				var lade := (Time.get_ticks_usec() - t0) / 1000.0
				spiel.herde.zufall.seed = 7
				spiel.herde.zufall_rudel.seed = 7
				var te := Time.get_ticks_msec()
				var vor2 := Time.get_ticks_usec()
				var unter := 0.0
				var danach: Array[float] = []
				var nah_da := -1.0
				var fertig := -1.0
				while Time.get_ticks_msec() - te < 9000:
					await process_frame
					var n := Time.get_ticks_usec()
					var ms := (n - vor2) / 1000.0
					vor2 = n
					var seit := float(Time.get_ticks_msec() - te)
					if spiel.blende.color.a > 0.5: unter = maxf(unter, ms)
					else: danach.append(ms)
					if seit > 800.0: spiel.blende.color.a = 0.0
					var nah := true
					var ganz := true
					for s in spiel.herde._rudel():
						for b in s.gefolge:
							ganz = ganz and b.bau == Begleiter.FERTIG
							if maxi(absi(s.kachel.x - l[2].x), absi(s.kachel.y - l[2].y)) <= int(Begleiter.werte()["wach_kacheln"]): nah = nah and b.wach
					if nah and nah_da < 0.0: nah_da = seit
					if ganz and fertig < 0.0: fertig = seit
				danach.sort()
				print("RUDELMESS runde %d %s %s rudel=%s betreten=%.0f unter der Blende längstes Bild=%.0f, nahe Rudel da nach %.0f ms, alle gebaut nach %.0f ms; danach längste Bilder=%s" % [runde, l[0], l[1], an, lade, unter, nah_da, fertig, danach.slice(-4)])
				var bild: Array[float] = []
				var cpu := 0.0
				var gpu := 0.0
				var proz := 0.0
				var ruf := 0.0
				var vor := Time.get_ticks_usec()
				te = Time.get_ticks_msec()
				while Time.get_ticks_msec() - te < 8000:
					await process_frame
					var n := Time.get_ticks_usec()
					bild.append((n - vor) / 1000.0)
					vor = n
					cpu += RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())
					gpu += RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
					proz += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
					ruf += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
				var k := float(bild.size())
				var summe := 0.0
				for b in bild: summe += b
				bild.sort()
				var wach := 0
				var sicht := 0
				var alle := 0
				for s in spiel.herde.liste:
					alle += 1 + s.gefolge.size()
					sicht += int(s.is_visible_in_tree())
					for b in s.gefolge:
						wach += int(b.wach)
						sicht += int(b.is_visible_in_tree())
				print("RUDELMESS runde %d %s %s rudel=%s figuren=%d wach=%d sichtbar=%d bild=%.2f median=%.2f p95=%.2f prozess=%.2f zcpu=%.2f gpu=%.2f aufrufe=%.0f betreten=%.0f" % [runde, l[0], l[1], an, alle, wach, sicht,
					summe / k, bild[int(k / 2)], bild[int(k * 0.95)], proz / k, cpu / k, gpu / k, ruf / k, lade])
	quit(0)

func _bestand(l: Array, anzahl: int) -> Array:
	var r := []
	for m in l[3]: r.append({"art": m[0], "kachel": m[1], "heim": m[1], "blick": Vector2i(0, 1), "nr": 1 + r.size() % 4, "begleiter": m[2]})
	var k := Karte.lade(l[0])
	var z := RandomNumberGenerator.new()
	z.seed = 5
	while r.size() < anzahl:
		var p := Vector2i(z.randi_range(1, k.breite - 2), z.randi_range(1, k.hoehe - 2))
		if k.zeichen(p) != "," or r.any(func(o): return absi(o["kachel"].x - p.x) + absi(o["kachel"].y - p.y) < 3): continue
		if absi(p.x - l[2].x) + absi(p.y - l[2].y) < 7: continue
		var a: String = REST[r.size()]
		r.append({"art": a, "kachel": p, "heim": p, "blick": Vector2i(0, 1), "nr": 1 + r.size() % 4, "begleiter": 2 if a == "wolf" else -1})
	return r
