# Kampfkamera im eigenen Zug, Randmarke (Chef 25.12., 10:21, Vorschau mit Marke; Auftrag Bello 25.12.): Probekämpfe mit Fernkämpfern
# (Held FIGHTER, Gefährtin CLERIC, Saat 7, 1080 × 2340), gespielt mit echten Tipps: je Zug zweimal auf den nächsten Gegner im Bild.
# Jedes Mal, wenn der Spieler dran ist und die Kamera ruht, und in jedem Bild der Sekunde danach:
# (1) für jede Figur außerhalb des Bilds (sichtbar, nicht gefallen, Mitte des Körpers nicht in der Szene) steht genau eine Marke am
#     Rand (kampf_ui.rand_marken), für keine Figur im Bild eine; die Marke liegt ganz in der Szene;
# (2) keine zwei Schilder (Ansagen und Marken, kampf_ui.sign_rects) überdecken sich;
# (3) wer eine Marke trägt, trägt keine Ansage;
# (4) im ersten Zug mit Marke: ein Tipp auf die Marke fährt die Kamera auf, danach steht die Figur im Bild, trägt keine Marke
#     mehr, der Finger auf ihrer Mitte trifft sie (kerbbild._am_finger) und ein Tipp dort stellt die Vorschau auf sie als Ziel.
#     Im laufenden Zug bleibt die Linse weit; nach dem Angriff rahmt der nächste eigene Zug wieder den Kern (Linse so nah wie vor
#     dem Tipp, Zoom des Spielers wie vorher; in SCOUTS auch nach einem Doppeltipp auf die Marke). Im zweiten Kampf kneift der Test nach dem Tipp von Hand: dann bleibt dieser Zoom.
# Kampfkamera v3 (Bello 28.12.): mit der Fahrt (regeln/ruhe_bewegung.json „kamera_fahrt“) steht von allein niemand mehr draußen. Darum
# fährt der Test dort in jedem Zug erst mit dem Mausrad heran, bis ein Gegner eine Marke trägt (_heran), und prüft dann (1) bis (4),
# in allen Kämpfen mit Pflicht zur Marke; danach laufen dieselben Kämpfe ohne die Fahrt, unverändert wie am 25.12.
# In SCOUT und SPIDER muss mindestens einmal eine Marke gestanden haben und getippt worden sein (KAEMPFE). Gegenprobe RANDMARKE_GEGENPROBE=1: Marken aus (daten/ansagen.json
# „randmarke“ an = false), (1) muss rot sein. Zeilen „RANDMARKE …“, Exit 1 bei Fehler.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/randmarke_ansagen.gd   (KAMPF=SCOUT nur dieser)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
# Kampf -> muss eine Marke stehen? Bei SCOUTS (drei Späher) nur mit Kaufmodellen: die breiteren Ersatzfiguren des Kerntests
# halten die Linse so weit, dass der hintere Späher im Bild bleibt; dort gelten (1) bis (3) ohne die Pflicht zur Marke
const KAEMPFE := {"SCOUT": true, "SPIDER": true, "SCOUTS": false}
const ZUEGE := 4
const HAND := 1.1     # Kneifen von Hand im Test (ein Schritt des Mausrads, kampf_ui._kamera_geste)
const FPS := 30.0
const RAD_MAX := 12     # höchstens so viele Rasten des Mausrads, bis ein Gegner draußen steht
var fehler := 0
var geprueft := 0
var gegenprobe := OS.get_environment("RANDMARKE_GEGENPROBE") == "1"
var kf: Variant
var _ring_seit := -1
var n := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("RANDMARKE %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(b: int) -> void:
	for i in b:
		await process_frame
		n += 1
		if kf != null and kf.ring_open:     # ein Ring des Gegners wird nach seiner Zeit gut beantwortet
			if _ring_seit < 0:
				_ring_seit = n
			elif n - _ring_seit >= int(kf.RING_MS * kf.ring_faktor / 1000.0 * FPS):
				kf._answer_ring(Mars.GOOD)
		else:
			_ring_seit = -1


func _tipp(p: Vector2) -> void:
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


func _fahrt() -> bool:
	return bool((Kampfort.ruhe_daten().get("kamera_fahrt", {}) as Dictionary).get("an", false))


## die Kennung des ersten Gegners mit Marke am Rand, null ohne
func _marke_gegner() -> Variant:
	for x: Variant in kf.mars.gk.gegner():
		if kf.ui.rand_marken.has(x.id):
			return x.id
	return null


## mit dem Mausrad heran, bis ein Gegner draußen steht und seine Marke trägt
func _heran() -> void:
	for i in RAD_MAX:
		if _marke_gegner() != null:
			break
		for an: bool in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_WHEEL_UP
			ev.position = kf.scene_rect().get_center()
			ev.pressed = an
			ev.device = 0
			kf.ui._scene_input(ev)
		await _warte(int(FPS))


func _bis_ruhe() -> bool:
	var still := 0
	for i in int(60 * FPS):
		await _warte(1)
		var ruhig: bool = not kf.verhuellt and kf.spieler_dran() and kf.ui.kerbe.waehlender() != null and kf.kamera_ruht() and kf.hit.is_empty() and not bool(kf.kamera_faehrt)
		still = still + 1 if ruhig else 0
		if still >= 10:
			return true
		if kf.mars.outcome != "ONGOING":
			return false
	return false


## prüft dieses Bild; gibt die Zahl der Marken zurück
func _bild(name: String, zug: int, stand: Dictionary) -> int:
	var sr: Rect2 = kf.scene_rect()
	var szene := Rect2(Vector2.ZERO, sr.size)
	var aussen: Array = []
	for key: Variant in kf.figures:
		var f: Variant = kf.figures[key]
		if not f.visible or f.down or f.dead_at >= 0:
			continue
		var mitte: Vector2 = kf.ui._foot(f) - Vector2(0.0, kf.ui._tall(f) * 0.5)
		if not szene.has_point(mitte):
			aussen.append(key)
	var marken: Dictionary = kf.ui.rand_marken
	var soll := aussen.duplicate()
	soll.sort()
	var ist: Array = marken.keys()
	ist.sort()
	if soll != ist:
		stand["marke"] = stand.get("marke", 0) + 1
		if stand["marke"] == 1:
			print("  %s Zug %d Bild %d: außerhalb %s, Marken %s" % [name, zug, n, str(soll), str(ist)])
	for key: Variant in marken:
		var r: Rect2 = marken[key]
		if not szene.encloses(r):
			stand["rand"] = stand.get("rand", 0) + 1
			if stand["rand"] == 1:
				print("  %s Zug %d Bild %d: Marke %s liegt nicht ganz in der Szene: %s" % [name, zug, n, str(key), str(r)])
		if kf.ui.sign_of.has(key):
			stand["doppelt"] = stand.get("doppelt", 0) + 1
	var rs: Array = kf.ui.sign_rects
	for i in rs.size():
		for j in range(i + 1, rs.size()):
			if (rs[i] as Rect2).intersects(rs[j] as Rect2):
				stand["decken"] = stand.get("decken", 0) + 1
				if stand["decken"] == 1:
					print("  %s Zug %d Bild %d: Schilder überdecken sich: %s und %s" % [name, zug, n, str(rs[i]), str(rs[j])])
	return ist.size()


## (4) Tipp auf die erste Randmarke: Kamera auf, Figur im Bild, ohne Marke, vom Finger getroffen und als Ziel in der Vorschau
func _marke_tippen(name: String) -> void:
	var id: Variant = _marke_gegner() if _fahrt() else kf.ui.rand_marken.keys()[0]
	var z_vor: float = float(kf.fokus_z)
	var sz_vor: float = float(kf.spieler_z)
	var marke_p: Vector2 = (kf.ui.rand_marken[id] as Rect2).get_center()
	await _tipp(marke_p)
	if name == "SCOUTS":     # Doppeltipp, solange die Kamera noch auffährt: der gemerkte Zoom des Spielers bleibt der vor dem ersten Tipp
		var noch: bool = kf.ui._marke_an(marke_p) != ""
		await _tipp(marke_p)
		_pruef(noch, "%s (4) zweiter Tipp trifft die Marke noch (Doppeltipp)" % name)
	var ruht: bool = await _bis_ruhe()
	var z_tipp: float = float(kf.fokus_z)
	var sz_tipp: float = float(kf.spieler_z)     # nach dem Tipp kleiner als vorher (aufgefahren)
	var fig: Variant = kf.figures[id]
	var mitte: Vector2 = kf.ui._foot(fig) - Vector2(0.0, kf.ui._tall(fig) * 0.5)
	var im_bild: bool = Rect2(Vector2.ZERO, kf.scene_rect().size).has_point(mitte)
	_pruef(ruht and float(kf.fokus_z) < z_vor and im_bild and not kf.ui.rand_marken.has(id),
		"%s (4) Tipp auf die Marke von %s: Linse %.3f → %.3f, Mitte der Figur %s im Bild %s, Marken danach %s" % [name, str(id), z_vor, float(kf.fokus_z), str(mitte.round()), str(im_bild), str(kf.ui.rand_marken.keys())])
	var K: Variant = kf.ui.kerbe
	var ziel: Variant = kf.mars.find(id)
	var p: Vector2 = K._mitte_mass(ziel)[0]
	var trifft: Variant = K._am_finger(kf.mars.gk.gegner().filter(func(x: Variant) -> bool: return x.standing()), p)
	await _tipp(p)
	await _warte(10)
	_pruef(trifft != null and trifft.id == id and K.vs.steht() and String(K.vs.plan.get("ziel", "")) == String(id),
		"%s (4) %s als Ziel wählbar: Finger trifft %s, Vorschau steht %s, Plan %s" % [name, str(id), str(trifft.id) if trifft != null else "niemanden", str(K.vs.steht()), str(K.vs.plan)])
	# im laufenden Zug bleibt sie weit
	await _warte(30)
	# (die Linse wiegt mit den Figuren höchstens um ruhe_anteil; je einmal für Halten und Messen wie in kamera_eigen_zug)
	var wiegen: float = 2.0 * float((Kampfort.kamera_daten().get("eigen", {}) as Dictionary).get("ruhe_anteil"))
	if _fahrt():     # die Linse atmet dazu, vom Halten bis zum Messen höchstens von der einen Grenze zur anderen
		wiegen += 2.0 * float((Kampfort.ruhe_daten().get("kamera_fahrt") as Dictionary).get("atmen_zoom"))
	_pruef(absf(float(kf.fokus_z) / z_tipp - 1.0) <= wiegen and kf.spieler_dran() and kf.ui.rand_marken.is_empty(),
		"%s (4) im laufenden Zug bleibt die Linse weit (%.3f, nach dem Tipp %.3f), Marken %s" % [name, float(kf.fokus_z), z_tipp, str(kf.ui.rand_marken.keys())])
	var hand: bool = name == "SPIDER"
	if hand:     # der Spieler kneift nach dem Tipp selbst: sein Wille gilt weiter
		kf.kamera_kneifen(HAND)
		await _warte(5)
	var sz_hand: float = float(kf.spieler_z)
	await _tipp(p)     # zweiter Tipp aufs selbe Ziel: Angriff
	await _warte(10)
	if not await _bis_ruhe():
		_pruef(false, "%s (4) nach dem Angriff kommt kein eigener Zug" % name)
		return
	if hand:
		_pruef(is_equal_approx(float(kf.spieler_z), sz_hand), "%s (4) von Hand gekniffen: Zoom des Spielers bleibt %.3f (jetzt %.3f)" % [name, sz_hand, float(kf.spieler_z)])
		kf.spieler_z = sz_vor     # Test: zurück, damit die weiteren Züge wieder Marken prüfen
		await _warte(5)
	elif _fahrt():
		_pruef(is_equal_approx(float(kf.spieler_z), sz_vor) and float(kf.spieler_z) > sz_tipp and absf(float(kf.fokus_z) / z_vor - 1.0) <= wiegen,
			"%s (4) nächster eigener Zug steht wieder so nah wie vor dem Tipp: Linse %.3f (vorher %.3f), Zoom des Spielers %.2f (vorher %.2f)" % [name, float(kf.fokus_z), z_vor, float(kf.spieler_z), sz_vor])
	else:
		_pruef(is_equal_approx(float(kf.spieler_z), sz_vor) and float(kf.spieler_z) > sz_tipp and is_equal_approx(float(kf.fokus_z), float(kf.kern_z) * sz_vor),
			"%s (4) nächster eigener Zug rahmt wieder den Kern: Linse %.3f (Kern %.3f × Spieler %.2f), Zoom des Spielers vor dem Tipp %.2f" % [name, float(kf.fokus_z), float(kf.kern_z), float(kf.spieler_z), sz_vor])


func _kampf(name: String) -> void:
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = name
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(25)
	kf = p.fight
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	if gegenprobe:
		kf.ui.ANSAGEN["randmarke"]["an"] = false
	var stand := {}
	var marken_max := 0
	var bilder := 0
	var zuege := 0
	var marke_getippt := false
	for zug in ZUEGE:
		if not await _bis_ruhe():
			break
		kf.ui.tip_schliessen()
		zuege += 1
		if _fahrt():
			await _heran()
		for i in int(FPS):
			await _warte(1)
			bilder += 1
			marken_max = maxi(marken_max, _bild(name, zug, stand))
		if not marke_getippt and not gegenprobe and not kf.ui.rand_marken.is_empty() and (not _fahrt() or _marke_gegner() != null):
			marke_getippt = true
			await _marke_tippen(name)
			if not await _bis_ruhe():
				break
		# nächster Gegner im Bild: erster Tipp wählt, zweiter greift an
		var m: Variant = kf.mars
		var f: Variant = kf.ui.kerbe.waehlender()
		var hier: Vector2 = m.arena_punkte.get(f.id)
		var ziele: Array = m.gk.gegner().filter(func(x: Variant) -> bool: return x.standing() and not kf.ui.rand_marken.has(x.id))
		if ziele.is_empty():
			break
		ziele.sort_custom(func(a: Variant, b: Variant) -> bool: return hier.distance_to(m.arena_punkte.get(a.id)) < hier.distance_to(m.arena_punkte.get(b.id)))
		await _tipp(kf.ui.kerbe._mitte_mass(ziele[0])[0])
		await _warte(20)
		await _tipp(kf.ui.kerbe._mitte_mass(ziele[0])[0])
		await _warte(10)
	geprueft += 1
	var pflicht: bool = bool(KAEMPFE[name]) or _fahrt()
	_pruef(zuege >= 2 and bilder > 0 and stand.get("marke", 0) == 0 and stand.get("rand", 0) == 0 and (marken_max >= 1 or not pflicht),
		"%s (1) %d Züge, %d Bilder: Marke fehlt oder zu viel in %d Bildern, nicht ganz im Bild %d, höchstens %d Marken zugleich" % [name, zuege, bilder, stand.get("marke", 0), stand.get("rand", 0), marken_max])
	_pruef(stand.get("decken", 0) == 0, "%s (2) Schilder überdecken sich in %d Bildern" % [name, stand.get("decken", 0)])
	_pruef(stand.get("doppelt", 0) == 0, "%s (3) Marke und Ansage zugleich in %d Bildern" % [name, stand.get("doppelt", 0)])
	if not gegenprobe and pflicht:
		_pruef(marke_getippt, "%s (4) eine Marke wurde getippt" % name)
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	kf = null
	await _warte(5)


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	await process_frame
	OS.set_environment("EROEFFNUNG", "HERO_FIRST")
	var nur := OS.get_environment("KAMPF")
	var fahrt := _fahrt()
	for mit: bool in ([true, false] if fahrt else [false]):
		if fahrt:
			(Kampfort.ruhe_daten()["kamera_fahrt"] as Dictionary)["an"] = mit
			print("RANDMARKE — %s Fahrt der Kamera" % ("mit" if mit else "ohne"))
		for name: String in KAEMPFE:
			if nur != "" and not nur.split(",").has(name):
				continue
			await _kampf(name)
	if fahrt:
		(Kampfort.ruhe_daten()["kamera_fahrt"] as Dictionary)["an"] = true
	if geprueft == 0:
		_pruef(false, "kein Kampf geprüft")
	print("RANDMARKE %s (%d Kämpfe, %d Fehler)" % ["gut" if fehler == 0 else "FEHLER", geprueft, fehler])
	quit(1 if fehler > 0 else 0)
