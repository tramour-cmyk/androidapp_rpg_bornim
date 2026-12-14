# Theo (Chef 14.12., 20:04: gegen bodennahe Gegner von oben nach unten schlagen, nicht waagerecht drüber): Film am Rechner, kein
# Lauftest. Probekampf Kämpfer (Schwert und Schild) und Söldner (SOELDNER, sonst ROGUE ohne Schild) gegen GEGNER (sonst LEECHES),
# Spielkamera, Autopilot. Je Angriff eines Helden eine Zeile SCHLAG: Bild, wer, Bewegung, tiefster Punkt der Klinge in dieser
# Bewegung (figur.gd _landepunkt), Rücken des Ziels.
# Aufruf: GEGNER=LEECHES xvfb-run -a godot --path godot --resolution 540x1170 --write-movie <datei>.avi --fixed-fps 30
#   -s res://tests/film_schlag_oben.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const FPS := 30.0
const HIEBE := ["SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3", "Hieb", "Stich"]

var kf
var lb: Label
var zuletzt := {}


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
	var s := int(_env("SEED", "7"))
	seed(s)
	var p = Probe.new()
	p.hero_cls = _env("HELD", "FIGHTER")
	p.merc_cls = _env("SOELDNER", "ROGUE")
	p.foe = _env("GEGNER", "LEECHES")
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	var cl := CanvasLayer.new()
	cl.layer = 128
	root.add_child(cl)
	lb = Label.new()
	lb.position = Vector2(float(_env("LX", "12")), float(_env("LY", "12")))
	lb.add_theme_font_size_override("font_size", int(_env("SCHRIFT", "22")))
	lb.add_theme_color_override("font_color", Color.WHITE)
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", 6)
	cl.add_child(lb)
	kf = p.fight
	kf.mars.find("merc").auto = true
	kf.mars.find("hero").auto = true
	# wie film_gegner_494 (595): im Film halten die Gegner aus, damit mehrere Schläge zu sehen sind (nur der Film)
	for f in kf.mars.all:
		if f.side == "FOES":
			f.max_hp = maxi(f.max_hp, int(_env("LEBEN", "60")))
			f.hp = f.max_hp
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame
	var n := 0
	var bis := int(FPS) * int(_env("SEKUNDEN", "40"))
	var ring_seit := -1
	var kopf := _env("ZEILE", "Aufnahme am Rechner")
	var text := ""
	while n < bis:
		await process_frame
		n += 1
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
		for k in kf.figures:
			var f = kf.figures[k]
			if f.fighter.monster != null or f.anim == null:
				continue
			var a := String(f.anim.current_animation)
			if _env("ALLE", "") != "" and zuletzt.get(k, "") != a:
				print("BEWEGUNG %d %s %s" % [n, k, a])
			if a in HIEBE and zuletzt.get(k, "") != a:
				var t = null     # Ziel: der nächste lebende Gegner (der Held steht beim Hieb vor ihm)
				for k2 in kf.figures:
					var g = kf.figures[k2]
					if g.fighter.monster != null and g.visible and g.dead_at < 0 and (t == null or g.position.distance_to(f.position) < t.position.distance_to(f.position)):
						t = g
				var ruecken := -1.0
				var wer := "?"
				if t != null:
					wer = String(t.fighter.id)
					for c in t.koerper_ruhe():
						ruecken = maxf(ruecken, maxf((c[0] as Vector3).y, (c[1] as Vector3).y) + float(c[2]) - t.position.y)
				var lp: Vector3 = f._landepunkt(a)
				var name: String = {"hero": "Held", "merc": "Gefährte"}.get(String(k), String(k))
				text = "%s, %s: Klinge kommt bis %.2f m hinunter,\nZiel ist %.2f m hoch: %s" % [name, a, lp.y, ruecken, "reicht hinunter" if lp.y <= ruecken else "geht drüber"]
				print("SCHLAG %d %s %s ziel %s klinge_tiefst %.2f seit %.2f ruecken %.2f schild %s" % [n, k, a, wer, lp.y, lp.x, ruecken, f._ss()])
			zuletzt[k] = a
		lb.text = kopf + ("\n" + text if _env("TEXT", "1") == "1" else "")
	print("SCHLAG Ende nach Bild %d, Ausgang %s" % [n, kf.mars.outcome])
	quit(0)
