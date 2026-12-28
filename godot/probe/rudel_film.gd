extends SceneTree
# Film: Rudel auf der Karte wie im Spiel (Spielkamera am Helden, Nebel, Leiste, Ton, Tageslicht nach der Uhr): Wölfe streifen und
# wenden, Goblins gehen um einen Baum, ein Rudel jagt den Helden, Grimmzahn mit seiner Leibwache. Vorgegeben sind nur die Kacheln des
# Anführers; die Begleiter laufen von selbst. Zeilen RUDELFILM: je Szene von, bis (Bild), dazwischen ist aufgebaut (herausschneiden).
# Aufruf im Ordner godot: --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 --fixed-fps 30
#   --write-movie rudel.avi -s res://probe/rudel_film.gd -- --rudelfilm

const UHR := 720
var spiel: Node
var start := 0
var luft := INF
var vor := {}               # je Figur: Ort, Drehung, Sicht im Bild davor
var gleiten: Array[float] = []   # Fußgleiten in m/s: Weg des Leibs gegen den Weg der Schritte
var ruck := [0.0, 0.0]      # größter Sprung je Bild: Weg (m), Drehung (Grad)
var blinkt: Array = []      # Bild, Figur, sichtbar ja/nein

func _initialize() -> void: _lauf.call_deferred()

func warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame
		_miss()

func _miss() -> void:
	for s: Streuner in spiel.herde._rudel():
		for b in s.gefolge:
			if not b.wach: continue
			var sicht := b.is_visible_in_tree()
			if vor.has(b):
				var weg: float = b.position.distance_to(vor[b][0])
				var dreh: float = absf(rad_to_deg(angle_difference(vor[b][1], b.gedreht)))
				ruck = [maxf(ruck[0], weg), maxf(ruck[1], dreh)]
				if sicht != vor[b][2]: blinkt.append([Engine.get_process_frames() - start, s.gefolge.find(b), sicht, snappedf(b.position.distance_to(spiel.held.position), 0.1)])
				var a: String = b.figur.anim.current_animation
				if sicht and dreh < 1.0 and weg * 30.0 > 0.05:
					var takt: float = b.figur._mps(a) * b.figur.anim.speed_scale if a in ["Gehen", "Rennen"] else 0.0
					gleiten.append(absf(weg * 30.0 - takt))
			vor[b] = [b.position, b.gedreht, sicht]
	for s: Streuner in spiel.herde._rudel():
		for b in s.gefolge:
			if not b.wach: continue
			for o in s.gefolge + [s]:
				if o == b: continue
				var k: Dictionary = {"vorn": o.vorn, "hinten": o.hinten, "breit": o.breit} if o is Begleiter else Begleiter.leib(o.art)     # Jungtiere sind kleiner
				var d := Begleiter.achse(o.gedreht)
				var m := Vector2(o.position.x, o.position.z)
				luft = minf(luft, b.luft_zu(b.ort, b.gedreht, m - d * float(k["hinten"]), m + d * float(k["vorn"]), float(k["breit"])))

func _szene(karte: String, held: Vector2i, blick: String, monster: Array) -> void:
	spiel.blende.color.a = 1.0
	Herde.neues_spiel()
	Herde.bestand[karte] = monster
	seed(3)
	spiel.zustand.minuten = UHR
	spiel.betrete(karte, held, blick)
	spiel.herde.zufall_rudel.seed = 5
	spiel.herde.zufall.seed = 5
	spiel.licht.ziel = 1.0 - spiel.tageslicht(UHR)      # mit Argumenten stellt spiel.gd licht_nach_uhr es nicht selbst
	spiel.licht.stelle(spiel.licht.ziel)
	for s in spiel.herde.liste: s.verweilen_bis = 1 << 40
	for i in 45: await process_frame
	spiel.blende.color.a = 0.0
	for i in 3: await process_frame
	luft = INF
	vor.clear(); gleiten.clear(); blinkt.clear()
	ruck = [0.0, 0.0]
	start = Engine.get_process_frames()

func _ende(was: String) -> void:
	gleiten.sort()
	print("RUDELMESS %s gleiten halb=%.2f 95=%.2f groesst=%.2f m/s (%d Bilder) sprung=%.3f m drehung=%.1f Grad blinkt=%s" % [was,
		gleiten[gleiten.size() / 2] if gleiten else 0.0, gleiten[int(gleiten.size() * 0.95)] if gleiten else 0.0, gleiten[-1] if gleiten else 0.0, gleiten.size(), ruck[0], ruck[1], blinkt])
	print("RUDELFILM %s von=%d bis=%d luft=%.2f kampf=%s sichtbar=%s" % [was, start, Engine.get_process_frames(), luft, spiel.im_kampf,
		spiel.herde._rudel().map(func(s: Streuner) -> Array: return s.gefolge.map(func(b: Begleiter) -> bool: return b.is_visible_in_tree()))])

func _eins(art: String, t: Vector2i) -> Array:
	return [{"art": art, "kachel": t, "heim": t, "blick": Vector2i(0, 1), "nr": 1, "begleiter": 2}]

func _weg(a: Array) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for p in a: r.append(Vector2i(p[0], p[1]))
	return r

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	Herde.beachten_nicht = true
	await _szene("forest", Vector2i(9, 22), "DOWN", _eins("wolf", Vector2i(10, 25)))
	var s: Streuner = spiel.herde.liste[0]
	s.geh_gang(_weg([[10, 25], [9, 25], [8, 25], [7, 24]]), spiel.herde.jetzt, 560.0)
	await warte(2.3)
	s.geh_gang(_weg([[7, 24], [8, 24], [9, 24], [10, 24]]), spiel.herde.jetzt, 560.0)
	await warte(2.3)
	_ende("wolf")
	await _szene("forest", Vector2i(9, 20), "LEFT", _eins("goblin", Vector2i(6, 18)))
	s = spiel.herde.liste[0]
	s.geh_gang(_weg([[6, 18], [6, 19], [6, 20], [6, 21], [5, 22], [4, 22]]), spiel.herde.jetzt, 600.0)
	await warte(3.6)
	_ende("goblin")
	await _szene("forest", Vector2i(8, 20), "LEFT", _eins("wolf", Vector2i(6, 18)))
	Herde.beachten_nicht = false
	spiel.herde.frieden_bis = 0
	await warte(0.7)
	spiel.held.laeuft = true
	spiel.held.richtung = Vector3(0, 0, 1)
	for i in 75:
		await process_frame
		_miss()
		if spiel.im_kampf: break
	_ende("jagd")
	spiel.held.richtung = Vector3.ZERO
	spiel.held.laeuft = false
	Herde.beachten_nicht = true
	if not spiel.im_kampf:
		await _szene("deep_forest", Vector2i(22, 8), "UP", [])
		spiel.held.geh_zu(spiel.karte.kachel_pos(Vector2i(24, 6)))
		await warte(3.2)
		_ende("grimm")
	quit(0)
