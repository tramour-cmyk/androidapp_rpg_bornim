# 2071 A (Chef 29.11., 12:45 „Zu Vorgang 2071 Votum A“: die Arena endet am sichtbaren Boden der festen Kampfkamera mit Rand; Test
# über alle Gegnerarten, kein Teil außerhalb des Bilds): alle Probekämpfe wie biss_2071 (jede Art Kapitel 1, gemischte Gruppen),
# Held FIGHTER und Söldner CLERIC (wie wolf_mess_438), Autopilot, SPIEL_S Spielzeit, Handyformat 1080 × 2340. Je Bild jede sichtbare,
# nicht gefallene Figur: wie weit ihre Kapseln (figur.kapseln, mit Dicke) über den Rand der Szene ragen, gemessen wie wolf_mess_438
# „Bildrand“ (kampfort.screen_of, scene_rect, links, rechts, oben). Exit 0 = keine Figur in keinem Bild mehr als RAUS_PX draußen.
# Ein Kampf ohne ein einziges gemessenes Bild ist ein Fehler (Bello 28.12.).
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/rand_2071.gd   (RAND=WOLVES,RATS nur diese)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Arena = preload("res://regeln/arena.gd")
const KAEMPFE := ["RATS", "WOLVES", "RUDEL", "GRIMM", "SPIDER", "SCOUT", "GOBLINS", "KOBOLDS", "SHAMANS", "BOARS", "CENTIPEDES",
	"LEECHES", "SLUGS", "BATS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE", "KROGG", "GRAK"]
const RAUS_PX := 6.0     # wie wolf_mess_438 (Figur am Bildrand angeschnitten)
const SPIEL_S := 60.0
const ZEIT := 3.0
const RECHNEN_MAX_MS := 60000     # so lange dürfen die Regeln am Stück rechnen, wie dreh_2065 (_takt_warten); länger ist ein FEHLER

var fehler := 0
var leer_max := 0      # längster Leerlauf am Stück in ms, zum Vergleich mit RECHNEN_MAX_MS (Auskunft)
var figuren := 0


func _initialize() -> void:
	Engine.time_scale = ZEIT
	_lauf.call_deferred()


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	await process_frame
	var nur := OS.get_environment("RAND")
	var n := 0
	for k in KAEMPFE:
		if nur != "" and not k in nur.split(","):
			continue
		n += 1
		await _kampf(k)
	print("RAND2071 %d Kämpfe, %d Figuren geprüft, %s; längster Leerlauf %.1f s" % [n, figuren, "0 Fehler" if fehler == 0 else "%d FEHLER" % fehler, leer_max / 1000.0])
	quit(1 if fehler > 0 else 0)


## Leerlauf: das Bild hat alles gezeigt, und nur der Hintergrundfaden der Regeln rechnet (kampfort.worker, echte Zeit). Solche Bilder
## zählen nicht als Spielzeit, sonst prüft der Test auf einem schnellen Rechner weniger Kampf. beats nur unter der Sperre lesen
func _leerlauf(kf: Variant) -> bool:
	kf.beats_lock.lock()
	var leer: bool = kf.beats.is_empty()
	kf.beats_lock.unlock()
	return leer and kf.busy and not kf.playing and not kf.ring_open and kf.worker != null and kf.worker.is_alive()


func _kampf(foe: String) -> void:
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = foe
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 6:
		await process_frame
	var kf = p.fight
	if kf == null:
		fehler += 1
		print("FEHLER 2071 %s: kein Kampfort" % foe)
		return
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)     # feste Bild-Uhr wie wolf_mess_438
	for i in 15:
		await process_frame
	var mars = kf.mars
	for f in mars.fighters():
		if f.side == "PARTY":
			f.auto = true
	mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var raus := {}     # Kennung -> [Bilder draußen, weitestes px, erstes Bild]
	var ids := {}
	var bild := 0
	var gesehen := 0      # alle Bilder des Kampfs, auch der Leerlauf der Regeln
	var gemessen := 0     # Bilder, in denen die Kamera stand und der Rand geprüft wurde
	var leer_ab := -1
	var bilder := int(SPIEL_S * 30.0 / ZEIT)
	while bild < bilder and mars.outcome == "ONGOING":
		await process_frame
		if _leerlauf(kf):
			if leer_ab < 0:
				leer_ab = Time.get_ticks_msec()
			var leer_ms := Time.get_ticks_msec() - leer_ab
			leer_max = maxi(leer_max, leer_ms)
			if leer_ms > RECHNEN_MAX_MS:
				fehler += 1
				print("FEHLER 2071 %s: die Regeln rechnen länger als %d s" % [foe, RECHNEN_MAX_MS / 1000])
				break
		else:
			leer_ab = -1
			bild += 1
		for f in mars.fighters():
			if f.side == "PARTY" and f.hp > 0:
				f.hp = maxi(f.hp, f.max_hp)
		if not mars.autopilot:
			mars.set_autopilot(true)
			if not kf.busy:
				kf.go_on()
		# Chef 14.12., 20:11 (Karte „Tests folgen der Kamera“): während die Kampfkamera fährt, misst kein Test den Rand;
		# steht sie nah, zählen nur Handelnder und Ziel (kf.fokus); steht sie weit, gilt alles wie bisher
		gesehen += 1
		if bool(kf.get("kamera_faehrt")):
			continue
		gemessen += 1
		var nah: Array = kf.get("fokus") if kf.get("fokus") != null else []
		var sr: Rect2 = kf.scene_rect()
		for key in kf.figures:
			var f = kf.figures[key]
			if not f.visible or f.down or f.dead_at >= 0:
				continue
			if not nah.is_empty() and not nah.has(key):
				continue
			# Chef 25.12., 10:21 (Kampfkamera im eigenen Zug): steht sie weit, darf draußen sein, wen die Kern-Rahmung draußen lässt
			# (kampfort.kern_draussen: Rolle fern, weit hinter dem nächsten Gegner); alle anderen zählen wie bisher
			if nah.is_empty() and (kf.get("kern_draussen") as Array).has(key):
				# selbst nachgerechnet (Härtung): Rolle und Abstand aus den Daten; lässt die Kamera einen anderen draußen, zählt er unten wie jede Figur außerhalb
				var held = kf.figures.get("hero")
				var d_nah := INF
				for g in kf.figures.values():
					if g.visible and g.dead_at < 0 and g.fighter.side != "PARTY":
						d_nah = minf(d_nah, Vector2(g.position.x - held.position.x, g.position.z - held.position.z).length())
				var eig: Dictionary = Kampfort.kamera_daten().get("eigen", {})
				var ab: float = Vector2(f.position.x - held.position.x, f.position.z - held.position.z).length()
				if f.fighter.side != "PARTY" and ab > d_nah + float(eig.get("kern_m", INF)) and Arena.rollen(f.fighter).has(String(eig.get("draussen_rolle", ""))):
					continue
			ids[String(f.fighter.id)] = true
			var r := 0.0
			for c in f.kapseln():
				for q in [c[0], c[1]]:
					var sp: Vector2 = kf.screen_of(q)
					var rpx: float = c[2] / kf.m_per_dp(q) * (sr.size.x / 412.0)
					r = maxf(r, maxf(maxf(-(sp.x - rpx), sp.x + rpx - sr.size.x), -(sp.y - rpx)))
			if r > RAUS_PX:
				var id := String(f.fighter.id)
				var e: Array = raus.get(id, [0, 0.0, bild])
				raus[id] = [e[0] + 1, maxf(e[1], r), e[2]]
	figuren += ids.size()
	for id in raus:
		var e: Array = raus[id]
		print("FEHLER 2071 %s/%s: ab Bild %d (%.1f s), %d Bilder draußen, bis %.0f px" % [foe, id, e[2], e[2] * ZEIT / 30.0, e[0], e[1]])
		fehler += 1
	# Bello 28.12.: ein Kampf, in dem kein Bild gemessen wurde (die Kamera meldet nie „steht“), beweist nichts und ist ein Fehler
	if gemessen == 0 or ids.is_empty():
		print("FEHLER 2071 %s: nichts gemessen, die Kamera stand in keinem von %d Bildern" % [foe, gesehen])
		fehler += 1
	print("RAND2071 %s: %.1f s, %s, %d Figuren, %d draußen, %d von %d Bildern gemessen" % [foe, bild * ZEIT / 30.0, mars.outcome, ids.size(), raus.size(), gemessen, gesehen])
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	await process_frame
	await process_frame
