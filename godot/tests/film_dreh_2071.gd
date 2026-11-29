# 2071-Ü7 (Chef 29.11., 12:48 „Flanke ist nicht gleich Rücken … Zeigen mir im Zweifelsfall mal ein Video davon“): Film des Probekampfs
# wie dreh_1072 (Held FIGHTER, Söldner CLERIC, beide Autopilot, Wölfe, SEED, DURCHGAENGE mit „Nochmal“), in der Spielkamera und
# Handygröße. Oben im Bild: Durchgang, Bildnummer wie dreh_1072 (n je Durchgang) und für FIGUR (wolf3) der Winkel des Rumpfs zum Ziel
# der Ansage (wie dreh_1072: 0° = Rumpf zum Ziel, über 90° zählt dreh_1072 als Rücken). Je Bild eine Zeile DREHFILM zum Schneiden.
# Aufruf: SEED=9 DURCHGAENGE=2 BIS_D=2 BIS_N=2100 PROBE=2071 xvfb-run -a godot --path godot --rendering-driver opengl3
#   --resolution 540x1170 --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_dreh_2071.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const FPS := 30.0

var kf
var lb: Label


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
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
	var cl := CanvasLayer.new()
	cl.layer = 128
	root.add_child(cl)
	lb = Label.new()
	lb.position = Vector2(12, 12)
	lb.add_theme_font_size_override("font_size", 26)
	lb.add_theme_color_override("font_color", Color.WHITE)
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", 6)
	cl.add_child(lb)
	kf = p.fight
	await _auto()
	var bis_d := int(_env("BIS_D", "1"))
	for durchgang in int(_env("DURCHGAENGE", "1")):
		if durchgang >= bis_d:
			break
		if durchgang > 0:     # „Nochmal“ wie dreh_1072
			kf.again_fn = p._start.bind(int(_env("NOCHMAL", str(s + durchgang * 1000))))
			kf.again()
			for i in 4:
				await process_frame
			kf = p.fight
			await _auto()
		await _durchgang(durchgang + 1, int(_env("BIS_N", "2700")) if durchgang + 1 == bis_d else int(FPS) * int(_env("SEKUNDEN", "90")))
	quit(0)


func _auto() -> void:
	kf.mars.find("merc").auto = true
	kf.mars.find("hero").auto = true
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame


func _durchgang(d: int, bis: int) -> void:
	var n := 0
	# Bilder vor FILM_AB (im letzten Durchgang) werden nicht gezeichnet (schneller; der Ablauf hängt nicht am Zeichnen)
	var ab := int(_env("FILM_AB", "0")) if d == int(_env("BIS_D", "1")) else 1 << 30
	RenderingServer.render_loop_enabled = ab <= 0
	var ring_seit := -1
	var id := _env("FIGUR", "wolf3")
	while n < bis:
		await process_frame
		n += 1
		if n == ab:
			RenderingServer.render_loop_enabled = true
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			break
		if kf.ring_open:
			if ring_seit < 0:
				ring_seit = n
			elif n - ring_seit >= int(kf.RING_MS / 1000.0 * FPS):
				kf._answer_ring(Mars.GOOD)
		else:
			ring_seit = -1
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING" and kf.mars.pilot_next():
			kf.go_on()
		var t := "Durchgang %d  Bild %d" % [d, n]
		var f = null
		for k in kf.figures:
			if String(k) == id:
				f = kf.figures[k]
		if f != null and not f.down and f.dead_at < 0 and f.aim != null and is_instance_valid(f.aim):
			var vorn := Vector2(sin(f.rotation.y), cos(f.rotation.y))
			var zu := Vector2(f.aim.position.x - f.position.x, f.aim.position.z - f.position.z)
			var w := rad_to_deg(absf(vorn.angle_to(zu)))
			t += "\n%s Rumpf %.0f° neben %s (%s)" % [id, w, f.aim.fighter.id, f.gang if f.gang != "" else "steht"]
			print("DREHFILM %d %d %s %.0f %s %s" % [d, n, id, w, f.gang, f.anim.current_animation if f.anim else ""])
		lb.text = t
