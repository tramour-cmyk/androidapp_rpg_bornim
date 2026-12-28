extends SceneTree
# Kampfkamera v3, Bedienung im eigenen Zug (Auftrag Bello 28.12.): Kneifen und der Tipp auf die Randmarke ändern das Bild. Beides gibt
# es seit der Kampfkamera Teil 2 (Chef 14.12., 16:20) und dem Nahzoom im eigenen Zug (Chef 25.12.); mit der atmenden Linse
# (regeln/ruhe_bewegung.json „kamera_fahrt“) darf es nicht wirkungslos werden. Gemessen wird am Bild, nicht an Merkern: die Höhe des
# Helden am Schirm, gemittelt über eine Atemperiode des Zooms (atmen_zeit_s), und wer mit der Mitte in der Szene steht. Probekampf
# (Held FIGHTER, Gefährtin CLERIC, SCOUT, Saat 7, 1080 × 2340), der Held zuerst am Zug. Je Lauf mit Fahrt und als Gegenprobe ohne Fahrt:
# (1) zwei Finger auseinander: der Held wird größer, mindestens um den halben Weg des Kneifens und mehr, als das Atmen je ausmacht;
# (2) Mausrad zurück und weiter hinaus: der Held wird wieder kleiner, danach kleiner als am Anfang;
# (3) nah herangekniffen steht jemand draußen und trägt die Marke am Rand; der Tipp auf sie holt ihn ins Bild, die Marke ist weg und
#     der Held kleiner. Entsteht keine Marke, weil das Kneifen nicht wirkt, ist das ein Fehler, und die Auffahrt wird unmittelbar
#     geprüft (kamera_auf_marke nach gestelltem Zoom).
# Zeilen „KAMERABEDIENUNG …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/kamera_v3_bedienung.gd

const Probe = preload("res://kampf/probe.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const BILDER_JE_S := 30.0
const EINSCHWINGEN := 6.0     # so viele der längsten Zeitkonstante, bis die Linse eingeschwungen ist (wie kamera_eigen_zug)
const FINGER_AB := 60.0       # Abstand jedes Fingers von der Mitte, Anfang und Ende: Kneifen um das 1,5-fache
const FINGER_BIS := 90.0
const RAD := 4                # Rasten des Mausrads je Richtung
var fehler := 0
var kf: Variant = null


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("KAMERABEDIENUNG %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(b: int) -> void:
	for i in b:
		await process_frame


static func _fahrt() -> Dictionary:
	return Kampfort.ruhe_daten().get("kamera_fahrt", {})


func _ein() -> void:
	await _warte(int(EINSCHWINGEN * maxf(float(_fahrt().get("zurueck_s")), float(_fahrt().get("dreh_zeit_s"))) * BILDER_JE_S))


## mittlere Höhe des Helden am Schirm über eine Atemperiode, nachdem die Linse eingeschwungen ist
func _held() -> float:
	await _ein()
	var f: Variant = kf.figures["hero"]
	var b: int = int(ceilf(float(_fahrt().get("atmen_zeit_s")) * BILDER_JE_S))
	var h := 0.0
	for i in b:
		await process_frame
		h += absf(kf.screen_of(Vector3(f.position.x, f.head().y, f.position.z)).y - kf.screen_of(f.position).y) / b
	return h


func _im_bild(id: Variant) -> bool:
	var f: Variant = kf.figures[id]
	return Rect2(Vector2.ZERO, kf.scene_rect().size).has_point(kf.ui._foot(f) - Vector2(0.0, kf.ui._tall(f) * 0.5))


func _touch(i: int, p: Vector2, an: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = an
	root.push_input(e, true)


func _kneife(ab: float, bis: float) -> void:
	var m: Vector2 = kf.scene_rect().get_center()
	_touch(0, m - Vector2(ab, 0), true)
	await _warte(1)
	_touch(1, m + Vector2(ab, 0), true)
	await _warte(1)
	for k in 10:
		var r: float = lerpf(ab, bis, (k + 1) / 10.0)
		for i in 2:
			var e := InputEventScreenDrag.new()
			e.index = i
			e.position = m + Vector2(r if i == 1 else -r, 0)
			root.push_input(e, true)
		await _warte(1)
	_touch(1, m + Vector2(bis, 0), false)
	await _warte(1)
	_touch(0, m - Vector2(bis, 0), false)
	await _warte(2)


func _maus(taste: MouseButton, p: Vector2) -> void:
	for an: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = taste
		ev.position = p
		ev.pressed = an
		ev.device = 0
		kf.ui._scene_input(ev)
		await _warte(3)


func _kampf(was: String) -> void:
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "SCOUT"
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(25)
	kf = p.fight
	var n := 0
	while n < 30 * 120 and not (kf.spieler_dran() and kf.fokus.is_empty() and kf.hit.is_empty() and kf.ui.kerbe.waehlender() != null):
		await _warte(1)
		n += 1
	_pruef(kf.spieler_dran(), "%s: der Held ist am Zug" % was)
	kf.ui.tip_schliessen()
	var atem: float = 1.0 + 2.0 * float(_fahrt().get("atmen_zoom"))
	var mitte: Vector2 = kf.scene_rect().get_center()
	# (1) zwei Finger auseinander
	var h0: float = await _held()
	var z0: float = float(kf.spieler_z)
	await _kneife(FINGER_AB, FINGER_BIS)
	var f1: float = float(kf.spieler_z) / z0
	var h1: float = await _held()
	_pruef(f1 > 1.2 and h1 / h0 >= 1.0 + (f1 - 1.0) / 2.0 and h1 / h0 > atem, "%s (1) Finger auseinander, Kneifen ×%.2f: Held %.0f → %.0f px, ×%.3f (Atmen höchstens ×%.3f)" % [was, f1, h0, h1, h1 / h0, atem])
	# (2) Mausrad hinaus: erst zurück, dann weiter als am Anfang
	for i in RAD:
		await _maus(MOUSE_BUTTON_WHEEL_DOWN, mitte)
	var h2: float = await _held()
	for i in RAD:
		await _maus(MOUSE_BUTTON_WHEEL_DOWN, mitte)
	var f3: float = float(kf.spieler_z) / z0
	var h3: float = await _held()
	_pruef(h2 < h1 / atem and f3 < 1.0 and h3 / h0 <= 1.0 - (1.0 - f3) / 2.0 and h3 / h0 < 1.0 / atem, "%s (2) Mausrad hinaus: Held %.0f → %.0f → %.0f px, zuletzt Kneifen ×%.2f, Bild ×%.3f gegen den Anfang" % [was, h1, h2, h3, f3, h3 / h0])
	# (3) nah heran, bis jemand draußen steht, dann der Tipp auf seine Marke
	for i in RAD * 5:
		if not kf.ui.rand_marken.is_empty():
			break
		await _maus(MOUSE_BUTTON_WHEEL_UP, mitte)
		await _warte(20)
	var h4: float = await _held()
	var marken: Array = kf.ui.rand_marken.keys()
	_pruef(not marken.is_empty(), "%s (3) nah herangekniffen (Kneifen ×%.2f, Held %.0f px) trägt jemand die Marke am Rand: %s" % [was, float(kf.spieler_z) / z0, h4, str(marken)])
	if not marken.is_empty():
		var id: Variant = marken[0]
		var vorher: bool = _im_bild(id)
		await _maus(MOUSE_BUTTON_LEFT, (kf.ui.rand_marken[id] as Rect2).get_center())
		var h5: float = await _held()
		_pruef(not vorher and _im_bild(id) and not kf.ui.rand_marken.has(id) and h5 < h4 / atem, "%s (3) Tipp auf die Marke von %s: im Bild %s → %s, Marken danach %s, Held %.0f → %.0f px" % [was, str(id), str(vorher), str(_im_bild(id)), str(kf.ui.rand_marken.keys()), h4, h5])
	else:
		kf.spieler_z = 1.5 * z0
		var h6: float = await _held()
		kf.kamera_auf_marke()
		var h7: float = await _held()
		_pruef(h7 < h6 / atem, "%s (3) Auffahrt nach dem Tipp auf eine Marke, unmittelbar gerufen: Held %.0f → %.0f px" % [was, h6, h7])
	_pruef(kf.spieler_dran(), "%s: noch derselbe Zug" % was)
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	await _warte(5)


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	await process_frame
	OS.set_environment("EROEFFNUNG", "HERO_FIRST")
	_pruef(bool(_fahrt().get("an", false)), "die Fahrt ist in den Daten an")
	await _kampf("mit Fahrt")
	_fahrt()["an"] = false
	await _kampf("Gegenprobe ohne Fahrt")
	_fahrt()["an"] = true
	print("KAMERABEDIENUNG %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
