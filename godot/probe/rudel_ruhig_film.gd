extends "res://probe/rudel_film.gd"
# Film: Rudel ruhig (Chef 29.12., Testbuild 335, „wildes Gedrehe“): ein Rudel streift von selbst, der Anführer verweilt nur kurz.
# FILM="art,x,y,heldx,heldy,saat,sek[,naeher m]"; mehrere mit „;“. Ohne Bild (--headless) zum Suchen der Stelle: je Szene die
# Umkehren der Drehung. Aufruf wie rudel_film.gd.

func _gehe(sek: float) -> int:
	var s: Streuner = spiel.herde.liste[0]
	s.verweilen_bis = spiel.herde.jetzt + 400
	var hub := deg_to_rad(25.0)
	var a := {}               # je Begleiter: Summe, Umkehrpunkt, Sinn, letzter Blick
	var kehren := 0
	var g_vor: Gang = null
	for i in int(sek * 30.0):
		await process_frame
		if s.gang != null and s.gang != g_vor:      # nach dem Gang nur kurz stehen
			g_vor = s.gang
			s.verweilen_bis = s.gang.ende_ms() + 1500
		for b in s.gefolge:
			if not b.wach: continue
			if not a.has(b): a[b] = [0.0, 0.0, 1.0, b.gedreht]
			var z: Array = a[b]
			z[0] += angle_difference(z[3], b.gedreht)
			z[3] = b.gedreht
			if (z[0] - z[1]) * z[2] > 0.0: z[1] = z[0]
			elif absf(z[0] - z[1]) > hub:
				z[2] = -z[2]
				z[1] = z[0]
				kehren += 1
	return kehren

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	Herde.beachten_nicht = true
	for x in OS.get_environment("FILM").split(";", false):
		var f := x.split(",")
		if f.size() > 7: spiel.kamera.fern = float(f[7])
		await _szene("forest", Vector2i(int(f[3]), int(f[4])), "DOWN", _eins(f[0], Vector2i(int(f[1]), int(f[2]))))
		if f.size() > 7: spiel.kamera.zoom = float(f[7]); spiel.kamera.size = float(f[7])
		spiel.herde.zufall.seed = int(f[5])
		spiel.herde.zufall_rudel.seed = int(f[5])
		var von := Engine.get_process_frames()
		var k: int = await _gehe(float(f[6]))
		print("RUHIGFILM %s von=%d bis=%d umkehren=%d anführer=%s" % [x, von, Engine.get_process_frames(), k, spiel.herde.liste[0].kachel])
	quit(0)
