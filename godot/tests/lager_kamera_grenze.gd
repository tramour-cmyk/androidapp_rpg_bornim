extends SceneTree
# Lager Krogg Kamera-Grenze (Bello 29.12.): Im Lager (hoehle:lager, dreh_max_grad = 85) begrenzte kamera_drehen bisher nur den
# Finger des Spielers. _blick_waehlen suchte rund um dreh_spieler bis ±(85 + auto_max_grad), dazu kamen dreh_foe_grad, dreh_merc_grad,
# dreh_hero_grad, Akzent und Atmen in _fahrt_dreh_ziel. Dieser Test stellt den Spieler auf +85° und -85°, prüft das Auslassen von
# Kandidaten außerhalb ±85° in _blick_waehlen, führt Fokus/Angriff + Akzent + Atmen von Held, Söldner und Krogg aus und prüft, dass
# sowohl dreh_jetzt als auch der aus cam.transform.basis gelesene gezeichnete Kamerawinkel in [-85°, +85°] bleiben.
# Gegenprobe im selben Lauf: andere Orte ohne dreh_max_grad (hoehle:halle, wald:lichtung) bleiben unverändert.
# Zeilen „LAGERKAMERA …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/lager_kamera_grenze.gd

const Probe = preload("res://kampf/probe.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const EPS := 0.01

var fehler := 0
var kf: Variant = null


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("LAGERKAMERA %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(n: int) -> void:
	for i in n:
		await process_frame


static func _cam_yaw_deg(cam: Camera3D) -> float:
	return rad_to_deg(atan2(cam.transform.basis.z.x, cam.transform.basis.z.z))


func _blockiere(angles: Array, ziel_p: Vector2) -> Array:
	var h: Array = []
	for w: float in angles:
		var c: Vector2 = kf._kamera_auf_ebene(w)
		h.append({"p": c.lerp(ziel_p, 0.35), "r": 0.4, "hoehe": 2.5})
	return h


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	OS.set_environment("ORT", "hoehle")
	OS.set_environment("PLATZ", "lager")
	OS.set_environment("EROEFFNUNG", "HERO_FIRST")

	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "KROGG"
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(10)
	kf = p.fight
	var n := 0
	while n < 30 * 90 and (kf.verhuellt or not kf.spieler_dran() or not kf.fokus.is_empty() or not kf.hit.is_empty()):
		await _warte(1)
		n += 1
	_pruef(kf.ort == "hoehle" and kf.platz == "lager", "Kampfort ist hoehle:lager (%s:%s)" % [kf.ort, kf.platz])
	var grenze := float(Hoehlenlicht.daten().get("orte", {}).get("lager", {}).get("dreh_max_grad", 0.0))
	_pruef(is_equal_approx(grenze, 85.0), "dreh_max_grad fuer lager ist 85.0 (%.2f)" % grenze)

	var foe_id := ""
	for f: Variant in kf.mars.fighters():
		if f.side == "FOES" and f.standing():
			foe_id = String(f.id)
			break
	_pruef(foe_id != "", "Gegner gefunden (%s)" % foe_id)

	var kf_cfg: Dictionary = Kampfort.ruhe_daten().get("kamera_fahrt", {})
	var eb: Variant = kf.mars._ebene()
	var orig_hind: Array = eb.hindernisse.duplicate()
	var ziel_foe: Vector2 = kf.mars.arena_punkte[foe_id]
	var ziel_hero: Vector2 = kf.mars.arena_punkte["hero"]

	# 1) _blick_waehlen: bei +85° und -85° alle Kandidaten innerhalb der Grenze blockieren, sodass ein unbegrenzter Lauf auf ±100° ausweicht.
	for anschlag: float in [grenze, -grenze]:
		kf.dreh_spieler = 0.0
		kf.kamera_drehen(200.0 if anschlag > 0.0 else -200.0)
		_pruef(is_equal_approx(kf.dreh_spieler, anschlag), "Spieler-Anschlag %.1f° (dreh_spieler=%.2f)" % [anschlag, kf.dreh_spieler])
		var block_w: Array = [40.0, 55.0, 70.0, 85.0] if anschlag > 0.0 else [-85.0, -70.0, -55.0, -40.0]
		eb.hindernisse = orig_hind + _blockiere(block_w, ziel_foe)
		var blick: float = kf._blick_waehlen([foe_id])
		eb.hindernisse = orig_hind.duplicate()
		_pruef(absf(blick) <= grenze + EPS, "_blick_waehlen bei %.1f° (Innenkandidaten blockiert): %.2f° in [%.1f, %.1f]" % [anschlag, blick, -grenze, grenze])

	# 2) Held, Söldner und Krogg greifen bei +85° und -85° an (Fokus + _fahrt_dreh_ziel + Akzent + volle Atemperiode).
	var faelle: Array = [
		["Held", "hero", foe_id, ziel_hero],
		["Soeldner", "merc", foe_id, ziel_hero],
		["Krogg", foe_id, "hero", ziel_foe],
	]
	for anschlag: float in [grenze, -grenze]:
		kf.fokus = []
		kf._akzent_el = -1.0
		kf._akzent_zoom = 0.0
		kf._akzent_ids = []
		kf._fokus_einzel_ziel = []
		kf._fokus_einzel_rest = 0.0
		kf.dreh_spieler = 0.0
		kf.kamera_drehen(200.0 if anschlag > 0.0 else -200.0)
		# Einrasten auf den Spieler-Anschlag (ohne Fokus)
		for i in 120:
			await process_frame
		_pruef(absf(kf.dreh_jetzt) <= grenze + EPS and absf(_cam_yaw_deg(kf.cam)) <= grenze + EPS,
			"Ruhe am Anschlag %.1f°: dreh_jetzt=%.3f° cam_yaw=%.3f°" % [anschlag, kf.dreh_jetzt, _cam_yaw_deg(kf.cam)])

		for fall: Array in faelle:
			var label: String = fall[0]
			var actor_id: String = fall[1]
			var target_id: String = fall[2]
			var z_p: Vector2 = kf.mars.arena_punkte[actor_id]
			var block_w: Array = [40.0, 55.0, 70.0, 85.0] if anschlag > 0.0 else [-85.0, -70.0, -55.0, -40.0]
			eb.hindernisse = orig_hind + _blockiere(block_w, z_p)
			kf.fokus = []
			kf._akzent_el = -1.0
			kf._akzent_zoom = 0.0
			kf._akzent_ids = []
			for i in 120:
				await process_frame
			var e := {"actor": actor_id, "target": target_id, "cue": "POUNCED", "damage": 5, "wucht": "schwer", "roll": null, "hp": {target_id: 10}}
			kf._fokus_setzen(e)
			kf._akzent_pruefen(e)
			eb.hindernisse = orig_hind.duplicate()
			var auto_w: float = kf.dreh_auto
			var fahrt_w: float = kf._fahrt_dreh_ziel(kf_cfg, 1.0)
			var max_var := absf(kf.dreh_jetzt)
			var max_cam := absf(_cam_yaw_deg(kf.cam))
			var extrem_var: float = kf.dreh_jetzt
			var extrem_cam: float = _cam_yaw_deg(kf.cam)
			for i in 180:
				await process_frame
				var dv: float = kf.dreh_jetzt
				var dc: float = _cam_yaw_deg(kf.cam)
				if absf(dv) > max_var:
					max_var = absf(dv)
					extrem_var = dv
				if absf(dc) > max_cam:
					max_cam = absf(dc)
					extrem_cam = dc
			var ok: bool = absf(auto_w) <= grenze + EPS and absf(fahrt_w) <= grenze + EPS and max_var <= grenze + EPS and max_cam <= grenze + EPS
			_pruef(ok, "%s bei %.1f°: dreh_auto=%.2f° fahrt_ziel(akz=1)=%.2f° max_dreh_jetzt=%.3f° max_cam_yaw=%.3f°" % [label, anschlag, auto_w, fahrt_w, extrem_var, extrem_cam])

	# 3) Gegenprobe: Orte ohne dreh_max_grad bleiben 100 % unverändert (hoehle:halle und wald:lichtung).
	kf.fokus = [foe_id, "hero"]
	kf._akzent_el = -1.0
	kf._akzent_zoom = 0.0
	kf._akzent_ids = []
	kf.ort = "hoehle"
	kf.platz = "halle"
	kf.dreh_spieler = 0.0
	kf.kamera_drehen(85.0)
	eb.hindernisse = orig_hind + _blockiere([40.0, 55.0, 70.0, 85.0], ziel_foe)
	var halle_blick: float = kf._blick_waehlen([foe_id])
	eb.hindernisse = orig_hind.duplicate()
	kf.kamera_drehen(20.0)
	var halle_fahrt: float = kf._fahrt_dreh_ziel(kf_cfg, 0.0)
	_pruef(is_equal_approx(kf.dreh_spieler, 105.0) and halle_blick > 90.0 and halle_fahrt > 105.0,
		"Halle unveraendert: dreh_spieler=%.2f° blick=%.2f° fahrt=%.2f°" % [kf.dreh_spieler, halle_blick, halle_fahrt])

	kf.ort = "wald"
	kf.platz = "lichtung"
	kf.dreh_spieler = 0.0
	kf.kamera_drehen(100.0)
	var w1: float = kf.dreh_spieler
	kf.kamera_drehen(100.0)
	var w2: float = kf.dreh_spieler
	_pruef(is_equal_approx(w1, 100.0) and is_equal_approx(w2, -160.0),
		"Wald unveraendert (wrap ±180°): +100->%.2f° +100->%.2f°" % [w1, w2])

	eb.hindernisse = orig_hind
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	await _warte(2)
	print("LAGERKAMERA %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
