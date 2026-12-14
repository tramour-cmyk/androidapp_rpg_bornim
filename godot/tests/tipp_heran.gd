# Kampf lesbar (Chef 09.12., 14:15, über Sokrates): ein Tipp auf einen Gegner, an den der Held nicht herankommt, sagt im Bericht, wer
# davor steht ([kl.nicht_heran]); „Nahkampf erreicht nur die vordere Reihe.“ steht im Arenakampf nicht mehr (836 entfällt).
# Wachsoldat und Heiler gegen drei Wölfe, Kerbensystem an; echter Tipp (ScreenTouch über root.push_input) auf einen Wolf, der kein
# Ziel ist, dann auf ein Ziel. Zeilen „HERAN …“, Exit 1 bei Fehler.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/tipp_heran.gd  (SEED=7)
extends SceneTree
const Probe = preload("res://kampf/probe.gd")
const FPS := 30.0
var kf
var n := 0
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("HERAN %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(b: int) -> void:
	for i in b:
		await process_frame
		n += 1


func _tipp(p: Vector2) -> void:
	for an in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = p
		e.pressed = an
		root.push_input(e, true)
		await _warte(3)


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 7)
	for i in 4:
		await process_frame
	kf = p.fight
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	kf.mars.find("merc").auto = true
	var K = kf.ui.kerbe
	while n < int(FPS) * 120 and (kf.verhuellt or kf.busy or kf.playing or not kf.beats.is_empty() or K.waehlender() == null):
		await _warte(1)
	_pruef(not kf.ui.lines.has("Nahkampf erreicht nur die vordere Reihe."), "kein Reihenhinweis im Arenakampf")
	kf.ui.tip_schliessen()
	var f = kf.mars.current()
	var ziele: Array = kf.mars.targets(f)
	var fern: Array = kf.mars.gk.gegner().filter(func(g): return not ziele.has(g))
	_pruef(not fern.is_empty(), "ein Wolf ist kein Ziel (Ziele %s)" % [ziele.map(func(x): return x.id)])
	if not fern.is_empty():
		var g = fern[0]
		var fig = kf.figures[g.id]
		var zeilen: int = kf.ui.lines.size()
		await _tipp(kf.ui._foot(fig) - Vector2(0, kf.ui._tall(fig) * 0.45))
		await _warte(3)
		var neu: String = kf.ui.lines[-1] if kf.ui.lines.size() > zeilen else ""
		var vorn = K._davor(f, g)
		_pruef(not kf.busy and vorn != null and neu == "%s ist hinter %s, du kommst nicht heran." % [g.name(0), vorn.name(0)],
			"Tipp auf %s: kein Zug, Meldung „%s“" % [g.id, neu])
		# 322.6 (Chef 14.12., 20:10): dazu die Vorschau, so weit heran wie möglich (wie der Platz neben ihm)
		_pruef(K.vs.steht() and K.vs.marke == g.id, "Tipp auf %s: Vorschau steht (Marke „%s“)" % [g.id, K.vs.marke])
		K.vs.leeren()
		kf.ui.refresh()
		await _warte(2)
		if OS.get_environment("BILD") != "" and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("BILD"))
	var z = ziele[0]
	await _tipp(kf.ui._foot(kf.figures[z.id]) - Vector2(0, kf.ui._tall(kf.figures[z.id]) * 0.45))
	await _warte(3)
	# (6) Chef 13.12., 22:09: der erste Tipp zeigt nur die Vorschau, der zweite aufs selbe Ziel löst aus
	_pruef(not kf.busy and not kf.playing and K.vs.steht() and K.vs.marke == z.id, "erster Tipp auf %s (Ziel): nur Vorschau, kein Zug" % z.id)
	await _tipp(kf.ui._foot(kf.figures[z.id]) - Vector2(0, kf.ui._tall(kf.figures[z.id]) * 0.45))
	await _warte(3)
	_pruef(kf.busy or kf.playing, "zweiter Tipp auf %s (Ziel): der Zug läuft" % z.id)
	print("HERAN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
