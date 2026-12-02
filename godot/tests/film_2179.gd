# 2179 Film (Auftrag 2179 Umsetzen 3): Probekampf Wolfsrudel in der Spielansicht; Wolf 1 hat 1 Leben und
# keine Abwehr, damit der Held ihn mit dem ersten Hieb tötet; danach stehen die anderen Wölfe neben ihm. Gezeigt wird, wohin Held und
# Söldnerin danach blicken. Ansicht: die Kampfort-Linse wie im Spiel (Sokrates 10:57 zu 2179-Ü17), keine eigene Kamera. Ohne Bild (headless) nur die Zeitmarken. FILM_TEXT steht oben im Bild (alt/neu, Commit).
# Aufruf: im Ordner godot, SEED=7, FILM_S=40: --fixed-fps 30 --write-movie x.avi -s res://tests/film_2179.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Signatur = preload("res://kampf/signatur.gd")
const FPS := 30.0
const WEITER_M := 1.2     # Wolf 2 und 3 so viel weiter weg als ihr Angriffsplatz

var kf


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
	var film := DisplayServer.get_name() != "headless"
	if film:
		root.size = Vector2i(1080, 2340)
	var s := int(_env("SEED", "7"))
	seed(s)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	kf = p.fight
	kf.mars.find("merc").auto = true
	kf.mars.find("hero").auto = true
	if film:
		if not Signatur.wache(kf, self, "Film 2179"):
			quit(1)
			return
		var deck := CanvasLayer.new()
		deck.layer = 100
		var l := Label.new()
		l.position = Vector2(24, 150)
		l.add_theme_font_size_override("font_size", 56)
		l.text = _env("FILM_TEXT", "")
		deck.add_child(l)
		root.add_child(deck)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame
	print("Filmversatz %.2f s" % (Engine.get_process_frames() / FPS))
	var tot := false
	var schwach := false
	var n := 0
	while n < int(FPS * float(_env("FILM_S", "40"))):
		await process_frame
		n += 1
		if kf.ring_open:
			kf._answer_ring(Mars.GOOD)
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING" and kf.mars.pilot_next():
			kf.go_on()
		# erst im Zug des Helden: Wolf 1 hat 1 Leben, ohne Abwehr, und fällt durch den Helden; Wolf 2 und 3 links neben ihn
		if OS.get_environment("BLICK_SPUR") != "" and n % 15 == 0 and n > 780:
			var g = kf.figures["hero"]
			var ng = g.gegner_ruhe()
			print("SPUR %.1f s hero %s Rumpf %.0f°, nächster %s %s" % [n / FPS, g.anim.current_animation, rad_to_deg(g.rotation.y), ng.fighter.id if ng else "-", ("%.0f°" % rad_to_deg(atan2(ng.position.x - g.position.x, ng.position.z - g.position.z))) if ng else ""])
		var c = kf.mars.current()
		if not schwach and c != null and str(c.id) == "hero":
			schwach = true
			print("ZUG hero bei %.2f s Film" % (Engine.get_process_frames() / FPS))
			var w1 = kf.mars.find("wolf1")
			w1.hp = 1
			w1.b.abwehr = -99
			_links_stellen()
		if schwach and not tot:
			for id in kf.figures:
				var f = kf.figures[id]
				if f.fighter.monster != null and (f.down or f.dead_at >= 0 or kf.mars.find(id).hp <= 0):
					tot = true
					print("TOD %s bei %.2f s Film" % [id, Engine.get_process_frames() / FPS])

	quit(0)


## 2179 (Sokrates 09:44 zu Ü12; Lage des Chefs 07:15: nach dem Tod des ersten Wolfs „standen auf seiner linken Seite halt 2 andere
## Wölfe“): Wolf 2 und 3 stehen 80° und 110° links neben dem Helden (zu seiner Blickrichtung), am eigenen Angriffsplatz, wie die Flanke
## in dreh_2065; ihr Platz (home) geht mit
func _links_stellen() -> void:
	var h = kf.figures["hero"]
	var vor := Vector3(sin(h.rotation.y), 0.0, cos(h.rotation.y))
	var winkel := {"wolf2": 80.0, "wolf3": 110.0}
	for id in winkel:
		var f = kf.figures.get(id)
		if f == null or f.down or f.dead_at >= 0:
			continue
		var abstand: float = f.angriffsplatz_m(h, false)
		if not is_finite(abstand) or abstand <= 0.0:
			abstand = 2.4 * f._scale()
		abstand += WEITER_M     # Prüfer Dirk 11:35: weiter als Wolf 1, so blickt Ansgar bis zu dessen Tod zu Wolf 1, erst dann dreht er
		if f.tween and f.tween.is_running():
			f.tween.kill()
		var pos: Vector3 = h.position + vor.rotated(Vector3.UP, deg_to_rad(winkel[id])) * abstand
		f.position = Vector3(pos.x, f.position.y, pos.z)
		f.home = f.position
		kf.platz_eigen[id] = Mars.FRONT
		f._face(Vector3(h.position.x - pos.x, 0.0, h.position.z - pos.z))
		print("LINKS %s %.0f° links, %.2f m" % [id, winkel[id], abstand])
