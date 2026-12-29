extends "res://probe/rudel_film.gd"
# Film: Rudel ruhig (Chef 29.12., Testbuild 335, „wildes Gedrehe“): vorher und nachher mit demselben Weg des Anführers, Spielkamera im
# normalen Abstand, mittags. Vorgegeben sind nur seine Kacheln; die Begleiter laufen von selbst.
# FILM="art|heldx heldy|saat|sek|x y,x y,…|x y,…"; ab dem fünften Feld je ein Gang (jeder beginnt, wo der vorige endet); mehrere Szenen
# mit „;“. Zeilen SPUR: je Begleiter alle 0,1 s Zeit, Ort, Blick, Bewegung. RUHIGFILM: von, bis (Bild) und Umkehren der Drehung.
# Aufruf wie rudel_film.gd; mit --headless zum Suchen der Stelle.

const PAUSE := 1.6      # so lange steht er zwischen zwei Gängen (s)

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	Herde.beachten_nicht = true
	for x in OS.get_environment("FILM").split(";", false):
		var f := x.split("|")
		var h := f[1].split(" ")
		var gaenge: Array = []
		for g in f.slice(4): gaenge.append(_weg(Array(g.split(",")).map(func(p: String) -> Array: return Array(p.split(" ")).map(func(z: String) -> int: return int(z)))))
		await _szene("forest", Vector2i(int(h[0]), int(h[1])), "DOWN", _eins(f[0], gaenge[0][0]))
		spiel.herde.zufall.seed = int(f[2])
		spiel.herde.zufall_rudel.seed = int(f[2])
		var von := Engine.get_process_frames()
		var k: int = await _spiele(f[0], float(f[3]), gaenge)
		print("RUHIGFILM %s von=%d bis=%d umkehren=%d rest=%d" % [f[0], von, Engine.get_process_frames(), k, gaenge.size()])
	_schluss()

func _schluss() -> void: quit(0)

## der Anführer geht die Gänge nacheinander
func _fuehre(s: Streuner, sek: float, gaenge: Array) -> void:
	var naechst := 0.3        # wann der nächste Gang angesagt wird
	var los := -1.0
	for i in int(sek * 30.0):
		await process_frame
		var t := i / 30.0
		if s.gang != null: naechst = t + PAUSE - 0.7
		elif los < 0.0 and t >= naechst and not gaenge.is_empty():      # wie im Spiel: 0,7 s vorher steht er fest, damit sie Platz machen
			s.plan = gaenge[0].duplicate()
			spiel.herde._pfad(s)
			los = t + 0.7
		elif los >= 0.0 and t >= los:
			s.plan.clear()
			s.geh_gang(gaenge.pop_front(), spiel.herde.jetzt, 560.0)
			los = -1.0

func _spiele(art: String, sek: float, gaenge: Array) -> int:
	var s: Streuner = spiel.herde.liste[0]
	var hub := deg_to_rad(25.0)
	var a := {}               # je Begleiter: Summe, Umkehrpunkt, Sinn, letzter Blick
	var kehren := 0
	_fuehre(s, sek, gaenge)
	for i in int(sek * 30.0):
		await process_frame
		var t := i / 30.0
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
			if i % 3 == 0: print("SPUR %s nr=%d t=%.1f ort=(%.2f, %.2f) blick=%d %s kopf=%d chef=%s" % [art, s.gefolge.find(b), t, b.ort.x, b.ort.y, rad_to_deg(b.gedreht), b.figur.anim.current_animation if b.figur != null and b.figur.anim != null else "-", _kopf(b), s.kachel])
	return kehren

## um so viel Grad ist sein Kopf gegen den Leib gedreht
func _kopf(b: Begleiter) -> float:
	if b.figur == null: return 0.0
	if b.figur._kopf_dreher is Leute.KopfDreher: return rad_to_deg(b.figur._kopf_dreher.winkel)
	return b.figur.neck.turned if b.figur.neck != null else 0.0
