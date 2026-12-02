# 2179 Film (Auftrag 2179 Umsetzen 3): Probekampf Wolfsrudel von der Seite (wie sollbild_784 KAMERA=seite); Wolf 1 hat 1 Leben und
# keine Abwehr, damit der Held ihn mit dem ersten Hieb tötet; danach stehen die anderen Wölfe neben ihm. Gezeigt wird, wohin Held und
# Söldnerin danach blicken. Ohne Bild (headless) nur die Zeitmarken. FILM_TEXT steht oben im Bild (alt/neu, Commit).
# Aufruf: im Ordner godot, SEED=7, FILM_S=40: --fixed-fps 30 --write-movie x.avi -s res://tests/film_2179.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Signatur = preload("res://kampf/signatur.gd")
const FPS := 30.0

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
		_kamera_seite()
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
		# erst im Zug des Helden: jeder Wolf 1 Leben, ohne Abwehr; der erste, der fällt, fällt durch den Helden; dann wieder voll
		var c = kf.mars.current()
		if not schwach and c != null and str(c.id) == "hero":
			schwach = true
			for id in kf.figures:
				if kf.figures[id].fighter.monster != null:
					var w = kf.mars.find(id)
					w.set_meta("hp0", w.hp)
					w.set_meta("ab0", w.b.abwehr)
					w.hp = 1
					w.b.abwehr = -99
		if schwach and not tot:
			for id in kf.figures:
				var f = kf.figures[id]
				if f.fighter.monster != null and (f.down or f.dead_at >= 0 or kf.mars.find(id).hp <= 0):
					tot = true
					print("TOD %s bei %.2f s Film" % [id, Engine.get_process_frames() / FPS])
			if tot:
				for id in kf.figures:
					var w = kf.mars.find(id)
					if kf.figures[id].fighter.monster != null and w.hp > 0:
						w.hp = w.get_meta("hp0")
						w.b.abwehr = w.get_meta("ab0")
	quit(0)


## wie sollbild_784 _kamera_seite: flach (15°) von der Seite auf Held und ersten Gegner
func _kamera_seite() -> void:
	var held = kf.figures.get("hero")
	var gegner = kf.figures.get("wolf1")
	if held == null or gegner == null:
		return
	var vs: Vector2 = root.get_visible_rect().size
	var cam := Camera3D.new()
	kf.add_child(cam)
	cam.fov = 40.0
	var zu: Vector3 = gegner.position - held.position
	zu.y = 0.0
	var quer := zu.normalized().cross(Vector3.UP)
	var hfov := 2.0 * atan(tan(deg_to_rad(cam.fov) / 2.0) * vs.x / vs.y)
	var d: float = (zu.length() * 0.5 + 1.0) / tan(hfov / 2.0)
	var z: Vector3 = (held.position + gegner.position) * 0.5 + Vector3(0, 1.0, 0)
	cam.position = z + quer * d * cos(deg_to_rad(15.0)) + Vector3(0, d * sin(deg_to_rad(15.0)), 0)
	cam.look_at(z)
	cam.make_current()
	kf.ink_ziel = z
