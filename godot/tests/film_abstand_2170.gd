# 2170 Stufe 2 (e) (Auftrag 02.12., 08:01, Schritt B; Abstände A, Chef 01.12., 11:42): Film des Probekampfs (Held, Söldner, Autopilot)
# in der Spielkamera und Handygröße. Testanzeige: über jeder anderen Figur das Wort aus Arena.abstand aus Sicht der Figur am Zug
# (nah, mittel, fern) und „gebunden“ aus Arena.gebunden; oben Fassung (reichweite_wert), Commit, Zeit, wer am Zug ist und das Paar
# Held/Wolf aus beiden Sichten. Die Standorte sind die der Figuren im Bild (wie kampfort.arena_punkte_setzen), nur für die Anzeige
# und nur, wenn kein Zug im Hintergrund rechnet; danach wieder die alten Punkte (kein Eingriff in den Ablauf).
# Umgebung: REICHWEITE=treffer|stand (Schalter reichweite_wert, nur im Speicher, werte.json bleibt), GEBUNDEN=<id> legt dieser Figur
# zu Beginn Griff und Liegen auf (wie Anspringen, mars.gd 2155; im Bild „gesetzt“), GEGNER (probe.gd), SEED, BIS (s), FILM_TEXT.
# Je Bild Zeilen ABSTANDFILM <s> <am Zug> <andere> <Wort> <Lücke m> zum Schneiden.
# Aufruf: REICHWEITE=treffer GEBUNDEN=wolf2 GEGNER=WOLVES SEED=7 BIS=40 FILM_TEXT="…" xvfb-run -a -s "-screen 0 540x1170x24"
#   godot --path godot --rendering-driver opengl3 --resolution 540x1170 --write-movie <datei>.avi --fixed-fps 30
#   -s res://tests/film_abstand_2170.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const FPS := 30.0

var kf
var kopf: Label
var marken := {}     # id → Label über der Figur
var gesetzt := ""


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _label(gr: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", gr)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 7)
	return l


func _lauf() -> void:
	Arena.w()["reichweite_wert"] = _env("REICHWEITE", "treffer")     # nur im Speicher (Auftrag 5: Schalter per Umgebung)
	var s := int(_env("SEED", "7"))
	seed(s)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	kf = p.fight
	var cl := CanvasLayer.new()
	cl.layer = 128
	root.add_child(cl)
	kopf = _label(22)
	kopf.position = Vector2(10, 8)
	cl.add_child(kopf)
	for f in kf.mars.fighters():
		var l := _label(24)
		cl.add_child(l)
		marken[f.id] = l
	gesetzt = _env("GEBUNDEN", "")
	if gesetzt != "":
		var g = kf.mars.find(gesetzt)
		if g != null:
			g.held = true
			g.prone = true
	kf.mars.find("merc").auto = true
	kf.mars.find("hero").auto = true
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame
	print("ABSTANDFILM Fassung %s, reichweite Held %.2f, Söldner %.2f, Wolf %.2f" % [Arena.w()["reichweite_wert"],
		Arena.reichweite(kf.mars.find("hero")), Arena.reichweite(kf.mars.find("merc")), _wolf_reich()])
	var n := 0
	var bis := int(float(_env("BIS", "40")) * FPS)
	var ring_seit := -1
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
		_anzeige(n)
	quit(0)


func _wolf_reich() -> float:
	for f in kf.mars.fighters():
		if f.side == "FOES":
			return Arena.reichweite(f)
	return -1.0


func _name(f) -> String:
	return String(f.name(0))


## Wörter aus Sicht von [am] mit den Standorten im Bild; leer, wenn gerade ein Zug im Hintergrund rechnet
func _woerter(am) -> Dictionary:
	var mars = kf.mars
	if kf.worker and kf.worker.is_alive():
		return {}
	var alt: Dictionary = mars.arena_punkte
	var neu := {}
	for f in mars.fighters():
		if f.hp > 0 and kf.figures.has(f.id):
			neu[f.id] = kf._arena(kf.figures[f.id].position)
	mars.arena_punkte = neu
	var w := {}
	for t in mars.fighters():
		if t != am and t.hp > 0 and kf.figures.has(t.id):
			w[t.id] = [Arena.abstand(mars, am, t), Arena.luecke(mars, am, t)]
	var h = mars.find("hero")
	var wolf = null
	for t in mars.fighters():
		if t.side == "FOES" and t.hp > 0 and kf.figures.has(t.id):
			wolf = t
			break
	if h != null and wolf != null and h.hp > 0:
		w["_paar"] = [_name(wolf), Arena.abstand(mars, h, wolf), Arena.abstand(mars, wolf, h)]
	mars.arena_punkte = alt
	return w


func _anzeige(n: int) -> void:
	var mars = kf.mars
	var am = mars.current()
	var cam: Camera3D = root.get_viewport().get_camera_3d()
	var w := _woerter(am) if am != null else {}
	var t := "%s   %.1f s\nam Zug: %s" % [_env("FILM_TEXT", "Fassung " + String(Arena.w()["reichweite_wert"])), n / FPS,
		_name(am) if am != null else "–"]
	if w.has("_paar"):
		t += "\nHeld sieht %s: %s   %s sieht Held: %s" % [w["_paar"][0], w["_paar"][1], w["_paar"][0], w["_paar"][2]]
	kopf.text = t
	for f in mars.fighters():
		var l: Label = marken[f.id]
		var o = kf.figures.get(f.id, null)
		if o == null or f.hp <= 0 or cam == null or cam.is_position_behind(o.position):
			l.visible = false
			continue
		var z := ""
		if f == am:
			z = "am Zug"
		elif w.has(f.id):
			z = w[f.id][0]
			print("ABSTANDFILM %.2f %s %s %s %.2f" % [n / FPS, am.id, f.id, w[f.id][0], w[f.id][1]])
		if Arena.gebunden(f):
			z += "\ngebunden" + (" (gesetzt)" if f.id == gesetzt else "")
		l.text = z
		l.visible = z != ""
		l.reset_size()
		var sp := cam.unproject_position(o.position + Vector3.UP * 1.9)
		l.position = sp - Vector2(l.size.x * 0.5, l.size.y)
		var farbe := Color(1, 0.85, 0.3) if f == am else (Color(1, 0.45, 0.4) if z.begins_with("nah") else (Color(1, 1, 1) if z.begins_with("mittel") else Color(0.6, 0.8, 1)))
		l.add_theme_color_override("font_color", farbe)
