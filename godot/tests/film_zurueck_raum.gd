# Raum und Flucht, Schritt 2 (docs/regeln/raum-flucht.md R1, R2; Chef 08.12., 10:20, Abnahme am Film): Zurückweichen durch die echte
# Oberfläche, Kerbensystem an nur in diesem Lauf (probe.gd kerbe_an; werte.json „kerbe.an“ bleibt, wie es ist). Das Jägerkind mit dem
# Heiler hinten gegen [GEGNER] (Standard Wiedergänger): je Runde Tipp auf den Helden, [ZURUECK] Tipps auf „zurück“ (erst frei, dann je
# Feld eine Kerbe), Tipp auf den Gegner: der Held weicht in der Ebene zurück (um den Heiler herum, nie über den Rand), dann schießt er.
# Zeilen „RAUM …“: je Runde Punkt vorher und nachher, Schritte der Ebene, Schnitt für den Film (G4: vom ersten Tipp, je Runde bis 6 s).
# Exit 1, wenn ein Tipp nichts tat oder der Held nicht zurückwich.
# Aufruf im Ordner godot: --fixed-fps 30 -s res://tests/film_zurueck_raum.gd (SEED=7, RUNDEN=2, GEGNER=WIEDERGAENGER3, HELD=ROGUE, ZURUECK=2;
# BILDER=<Ordner> Einzelbilder je Schritt zur eigenen Durchsicht)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const Signatur = preload("res://kampf/signatur.gd")
const FPS := 30.0

var kf
var n := 0
var fehler := 0
var kreise: Array = []     # [Ort, Bild]
var deck: Control
var erster_tipp: Array = []
var tipp_merken := false


func _initialize() -> void:
	_lauf.call_deferred()


func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d


func _warte(bilder: int) -> void:
	for i in bilder:
		await process_frame
		n += 1
		if deck != null:
			deck.queue_redraw()


func _lauf() -> void:
	var film := DisplayServer.get_name() != "headless"
	if not film:
		DisplayServer.window_set_size(Vector2i(1080, 2340))
		root.size = Vector2i(1080, 2340)
	var s := int(_env("SEED", "7"))
	var runden := int(_env("RUNDEN", "2"))
	var tipps := int(_env("ZURUECK", "2"))
	seed(s)
	var p = Probe.new()
	p.hero_cls = _env("HELD", "ROGUE")
	p.merc_cls = _env("SOELDNER", "CLERIC")
	p.foe = _env("GEGNER", "WIEDERGAENGER3")
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	kf = p.fight
	if film and not Signatur.wache(kf, self, "Raum und Flucht"):
		quit(1)
		return
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	kf.mars.find("merc").auto = true
	_deck_anlegen()
	var versatz := Engine.get_process_frames() / FPS - n / FPS
	while kf.verhuellt:
		await _warte(1)
	var wahlen: Array = []
	var r := 0
	while n < int(FPS) * 240:
		await _warte(1)
		_ring()
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			break
		if kf.busy or kf.playing or not kf.beats.is_empty() or kf.mars.outcome != "ONGOING":
			continue
		var f = kf.mars.current()
		if f == null or f.id != "hero":
			continue
		if r >= runden:
			wahlen.append(n / FPS)
			break
		r += 1
		wahlen.append(n / FPS)
		await _warte(int(0.6 * FPS) if film else 0)
		var ziel = kf.mars.gk.vorschlag_ziel(f)
		if ziel == null:
			break
		var a: Vector2 = Arena.punkt(kf.mars, f)
		tipp_merken = true
		await _tipp(_auf(kf.figures[f.id]), "Held")
		await _warte(int(0.8 * FPS) if film else 2)
		for j in tipps:
			await _tipp(_zeichen("zurueck"), "zurück")
			await _warte(int(0.6 * FPS) if film else 2)
		await _knips("runde%d-plan" % r)
		var plan: Dictionary = kf.ui.kerbe.plan(f, ziel.id)
		await _tipp(_auf(kf.figures[ziel.id]), "Gegner")
		await _warte(int(0.6 * FPS) if film else 2)
		await _tipp(_auf(kf.figures[ziel.id]), "Gegner")     # (6) Chef 13.12., 22:09: der zweite Tipp aufs selbe Ziel löst aus
		await _warte(2)
		var t0 := n
		while (kf.busy or kf.playing or not kf.beats.is_empty()) and n - t0 < int(12 * FPS):
			await _warte(1)
			_ring()
		var b: Vector2 = Arena.punkt(kf.mars, f)
		var E = kf.mars._ebene()
		var ef = E.finde("hero")
		var im_rand: bool = ef == null or E.im_rand(E.kapsel(ef))
		print("RAUM Runde %d Plan %s: Held (%.2f|%.2f) -> (%.2f|%.2f), %.2f m, im Rand %s, Kerben übrig %d" % [r, str(plan), a.x, a.y, b.x, b.y,
			a.distance_to(b), im_rand, int(f.gl.get("bereit", 0))])
		if r == 1 and b.x > a.x - 0.5:
			print("RAUM FEHLER: der Held wich nicht zurück")
			fehler += 1
		if not im_rand:
			print("RAUM FEHLER: über den Rand")
			fehler += 1
	for i in range(1, wahlen.size()):
		var a0: float = (erster_tipp[i - 1] if erster_tipp.size() >= i else wahlen[i - 1]) - 0.4
		print("RAUM Schnitt %d %.2f %.2f" % [i, a0 + versatz, minf(6.0, wahlen[i] - a0)])
	if n >= int(FPS) * 240:
		fehler += 1
		print("RAUM FEHLER: der Kampf hängt")
	print("RAUM %d Fehler" % fehler)
	await _warte(int(1.0 * FPS) if film else 0)
	quit(1 if fehler > 0 else 0)


func _knips(name: String) -> void:
	var dir := _env("BILDER", "")
	if dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, name])


var _ring_seit := -1
func _ring() -> void:
	if kf.ring_open:
		if _ring_seit < 0:
			_ring_seit = n
		elif n - _ring_seit >= int(kf.RING_MS * kf.ring_faktor / 1000.0 * FPS):
			kf._answer_ring(Mars.GOOD)
	else:
		_ring_seit = -1


func _auf(fig) -> Vector2:
	return kf.ui._foot(fig) - Vector2(0, kf.ui._tall(fig) * 0.45)


func _zeichen(art: String) -> Vector2:
	var r = kf.ui.kerbe.symbol_rects.get(art)
	if r == null:
		print("RAUM FEHLER: Zeichen %s nicht im Daumenmenü" % art)
		fehler += 1
		return Vector2(-100, -100)
	return (r as Rect2).get_center()


func _tipp(p: Vector2, was: String) -> void:
	if tipp_merken:
		erster_tipp.append(n / FPS)
		tipp_merken = false
	kreise.append([p, n])
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = p
	ev.pressed = true
	ev.device = 0
	kf.ui._scene_input(ev)
	await _warte(3)
	var ev2 := ev.duplicate()
	ev2.pressed = false
	kf.ui._scene_input(ev2)
	print("RAUM Tipp %s bei %.1f s (%d|%d)" % [was, n / FPS, int(p.x), int(p.y)])


func _deck_anlegen() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 120
	deck = Control.new()
	deck.set_anchors_preset(Control.PRESET_FULL_RECT)
	deck.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deck.draw.connect(func():
		for k in kreise:
			var q: float = (n - int(k[1])) / (0.5 * FPS)
			if q >= 0.0 and q < 1.0:
				deck.draw_arc(k[0], (14.0 + 16.0 * q) * kf.ui.dp, 0, TAU, 40, Color(1, 1, 1, 0.85 * (1.0 - q)), 3.0 * kf.ui.dp, true))
	cl.add_child(deck)
	root.add_child(cl)
