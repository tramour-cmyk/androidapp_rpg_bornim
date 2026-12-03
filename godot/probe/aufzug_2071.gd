# 2071 B (Chef 29.11., 17:53: „Die Kamera zieht so weit auf, dass die ganze Arena im Bild ist“): Messung, wie weit die Grundstellung
# der Kampfkamera aufziehen muss. Ablauf wie tests/rand_2071.gd (19 Probekämpfe, FIGHTER und CLERIC, Autopilot, SPIEL_S, 1080 × 2340).
# Je Bild jede sichtbare, nicht gefallene Figur: ihre Kapseln (mit Dicke) und Waffenpunkte in der Grundstellung (kampfort.base_size,
# base_off: ohne Zoom des Schlags, ohne Rückzug von _rand_kamera, rand_z = 1), daraus der Aufzug A, mit dem der Punkt um die Mitte der
# Szene (wie _rand_anwenden) mit Rand Figur.IM_BILD_DP in der Szene läge. Ausgabe: größtes A je Kampf und Seite (Figur, Bild), dazu
# Bilder mit rand_z < 1 und mit Schlag-Zoom. Werkzeug, kein Test.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://probe/aufzug_2071.gd   (RAND=WOLVES,RATS nur diese)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Figur = preload("res://kampf/figur.gd")
const KAEMPFE := ["RATS", "WOLVES", "RUDEL", "GRIMM", "SPIDER", "SCOUT", "GOBLINS", "KOBOLDS", "SHAMANS", "BOARS", "CENTIPEDES",
	"LEECHES", "SLUGS", "BATS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE", "KROGG", "GRAK"]
const SPIEL_S := 60.0
const ZEIT := 3.0

var a_max := 0.0
var figuren := 0
var bilder_rand := 0
var bilder_alle := 0


func _initialize() -> void:
	Engine.time_scale = ZEIT
	_lauf.call_deferred()


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	await process_frame
	var nur := OS.get_environment("RAND")
	var n := 0
	for k in KAEMPFE:
		if nur != "" and not k in nur.split(","):
			continue
		n += 1
		await _kampf(k)
	print("AUFZUG2071 %d Kämpfe, %d Figuren, größter Aufzug %.3f, Bilder mit rand_z < 1: %d von %d" % [n, figuren, a_max, bilder_rand, bilder_alle])
	quit(0)


func _kampf(foe: String) -> void:
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = foe
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 6:
		await process_frame
	var kf = p.fight
	if kf == null:
		print("AUFZUG2071 %s: kein Kampfort" % foe)
		return
	for i in 15:
		await process_frame
	var mars = kf.mars
	for f in mars.fighters():
		if f.side == "PARTY":
			f.auto = true
	mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var ids := {}
	var best := {}     # Seite (links, rechts, oben, unten) -> [A, Kennung, Bild]
	var rand_n := 0
	var bild := 0
	var bilder := int(SPIEL_S * 30.0 / ZEIT)
	var cam: Camera3D = kf.cam
	while bild < bilder and mars.outcome == "ONGOING":
		await process_frame
		bild += 1
		for f in mars.fighters():
			if f.side == "PARTY" and f.hp > 0:
				f.hp = maxi(f.hp, f.max_hp)
		if not mars.autopilot:
			mars.set_autopilot(true)
			if not kf.busy:
				kf.go_on()
		if kf.rand_z < 0.999:
			rand_n += 1
		var sr: Rect2 = kf.scene_rect()
		var c := sr.size / 2.0
		var m: float = Figur.IM_BILD_DP * sr.size.x / 412.0
		var s_alt := cam.size
		var o_alt := cam.frustum_offset
		cam.size = kf.base_size
		cam.frustum_offset = kf.base_off
		for f in kf.figures.values():
			if not f.visible or f.down or f.dead_at >= 0:
				continue
			var id := String(f.fighter.id)
			ids[id] = true
			var pk: Array = []
			for k in f.kapseln():
				pk.append([k[0], k[2]])
				pk.append([k[1], k[2]])
			for q in f.waffen_punkte():
				pk.append([q, 0.0])
			for e in pk:
				var q: Vector3 = e[0]
				var d: Vector2 = kf.screen_of(q) - c
				var r: float = float(e[1]) / kf.m_per_dp(q) * (sr.size.x / 412.0)
				var seite := "rechts" if d.x > 0.0 else "links"
				var a := (absf(d.x) + r) / (c.x - m)
				if a > best.get(seite, [0.0])[0]:
					best[seite] = [a, id, bild]
				seite = "unten" if d.y > 0.0 else "oben"
				a = (absf(d.y) + r) / (c.y - m)
				if a > best.get(seite, [0.0])[0]:
					best[seite] = [a, id, bild]
		cam.size = s_alt
		cam.frustum_offset = o_alt
	figuren += ids.size()
	bilder_rand += rand_n
	bilder_alle += bild
	var z := ""
	for s in ["links", "rechts", "oben", "unten"]:
		var e: Array = best.get(s, [0.0, "-", 0])
		z += " %s %.3f (%s, %.1f s)" % [s, e[0], e[1], e[2] * ZEIT / 30.0]
		a_max = maxf(a_max, e[0])
	print("AUFZUG2071 %s: %.1f s, %s, %d Figuren, rand_z < 1 in %d von %d Bildern;%s" % [foe, bild * ZEIT / 30.0, mars.outcome, ids.size(), rand_n, bild, z])
	p.queue_free()
	await process_frame
	await process_frame
