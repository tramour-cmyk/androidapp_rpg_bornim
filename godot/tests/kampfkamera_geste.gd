# Kampfkamera Teil 2 (Thread Martin, Chef 14.12., 16:21: „wenn ich am Zug bin, soll ja meine Berührung des Bildschirms nichts dafür
# sorgen, dass ich irgendwelche Wege auswähle“): echte Berührungen (root.push_input) im Zug des Spielers. Prüft: (1) ein Finger wischt
# waagerecht: die Kamera dreht, keine Vorschau; (2) zwei Finger kneifen und drehen: Zoom und Winkel ändern sich, keine Vorschau, auch
# nicht beim Loslassen; (3) danach wirkt ein gewöhnlicher Tipp auf einen Platz wieder (Vorschau steht); (4) Rechnung des Blicks
# (kampfblick.gd): eine Figur auf der Sichtlinie verdeckt, daneben nicht, ein hohes Hindernis verdeckt, ein niedriges nicht; der
# gewählte Winkel meidet die Verdeckung. Gegenprobe KAMERA_GESTE_GEGENPROBE=1: Gesten gehen wie vorher als Tipps durch (alle rot).
# Zeilen „KKGESTE …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/kampfkamera_geste.gd
extends SceneTree
const Probe = preload("res://kampf/probe.gd")
const Blick = preload("res://kampf/kampfblick.gd")
var kf: Variant
var fehler := 0
var gegenprobe := OS.get_environment("KAMERA_GESTE_GEGENPROBE") == "1"


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("KKGESTE %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(b: int) -> void:
	for i in b:
		await process_frame


func _touch(i: int, p: Vector2, an: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = an
	root.push_input(e, true)


func _zieh(i: int, p: Vector2, rel: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = p
	e.relative = rel
	root.push_input(e, true)


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.ohne_soeldner = true
	p.foe = "WOLVES"
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	kf = p.fight
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)
	var n := 0
	while n < 30 * 120 and (kf.verhuellt or not kf.spieler_dran() or kf.ui.kerbe.waehlender() == null or not kf.kamera_ruht()):
		await _warte(1)
		n += 1
	kf.ui.tip_schliessen()
	await _warte(10)
	var vs: Variant = kf.ui.kerbe.vs
	var held: Vector2 = kf.mars.arena_punkte.get("hero")
	var platz: Vector2 = vs.bild_von(held + Vector2(-1.0, 0.8))
	# (1) ein Finger wischt
	var w0: float = kf.dreh_spieler
	var a := platz
	_touch(0, a, true)
	await _warte(2)
	for k in 12:
		var b: Vector2 = a + Vector2(-20, 0) * float(kf.ui.dp)
		if not gegenprobe:
			_zieh(0, b, b - a)
		a = b
		await _warte(1)
	_touch(0, a if not gegenprobe else platz, false)
	await _warte(3)
	_pruef(absf(kf.dreh_spieler - w0) > 5.0 and not vs.steht(), "Wischen: Winkel %.1f → %.1f, Vorschau %s" % [w0, kf.dreh_spieler, vs.steht()])
	vs.leeren()
	# (2) zwei Finger kneifen und drehen
	var z0: float = kf.spieler_z
	var w1: float = kf.dreh_spieler
	var m := platz
	var f0 := m + Vector2(-60, 0)
	var f1 := m + Vector2(60, 0)
	_touch(0, f0, true)
	await _warte(1)
	_touch(1, f1, true)
	await _warte(1)
	for k in 10:
		var r := 60.0 + 12.0 * (k + 1)
		var wi := deg_to_rad(3.0 * (k + 1))
		if not gegenprobe:
			_zieh(0, m - Vector2(r, 0).rotated(wi), Vector2.ZERO)
			_zieh(1, m + Vector2(r, 0).rotated(wi), Vector2.ZERO)
		await _warte(1)
	_touch(1, f1, false)
	await _warte(1)
	_touch(0, f0 if gegenprobe else m, false)
	await _warte(3)
	_pruef(kf.spieler_z > z0 * 1.2 and absf(kf.dreh_spieler - w1) > 5.0 and not vs.steht(), "zwei Finger: Zoom %.2f → %.2f, Winkel %.1f → %.1f, Vorschau %s" % [z0, kf.spieler_z, w1, kf.dreh_spieler, vs.steht()])
	vs.leeren()
	# (3) danach ein gewöhnlicher Tipp
	while not kf.kamera_ruht():
		await _warte(1)
	var q: Vector2 = kf.scene_rect().get_center() + Vector2(0, 0.25 * kf.scene_rect().size.y)     # ein Platz mitten im Bild
	_touch(0, q, true)
	await _warte(2)
	_touch(0, q, false)
	await _warte(3)
	_pruef(vs.steht(), "Tipp nach der Geste: Vorschau %s (Geste %s, Finger %s, bei %s, Ebene %s)" % [vs.marke, kf.ui._geste, kf.ui._finger, q, vs.ebene_von(q)])
	# (4) Rechnung des Blicks
	var c := Vector2(0, -10)
	var z := Vector2(0, 0)
	_pruef(Blick.verdeckt(c, z, [[Vector2(0, -4), 0.45]], [], 1.0) != gegenprobe, "Figur auf der Sichtlinie verdeckt")
	_pruef(not Blick.verdeckt(c, z, [[Vector2(1.5, -4), 0.45]], [], 1.0), "Figur daneben verdeckt nicht")
	_pruef(Blick.verdeckt(c, z, [], [{"p": Vector2(0, -5), "r": 0.5, "hoehe": 4.0}], 1.0) != gegenprobe, "hohes Hindernis verdeckt")
	_pruef(not Blick.verdeckt(c, z, [], [{"p": Vector2(0, -5), "r": 0.5, "hoehe": 0.4}], 1.0), "niedriges Hindernis verdeckt nicht")
	var bei := func(w: float) -> Vector2: return Vector2(0, -10).rotated(deg_to_rad(w))
	var gew: float = Blick.waehle([-30.0, -15.0, 0.0, 15.0, 30.0], bei, [z], [[Vector2(0, -4), 0.45]], [], 1.0, 0.0)
	_pruef((absf(gew) >= 15.0) != gegenprobe, "Blick meidet die Verdeckung: %.0f Grad" % gew)
	print("KKGESTE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
