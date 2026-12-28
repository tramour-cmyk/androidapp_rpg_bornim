# Kampfkamera im eigenen Zug (Chef 25.12., 10:21, Daumen auf „Kampfkamera im eigenen Zug, links heute, rechts Vorschau“): ist der
# Spieler dran und die Kamera ruht, prüft der Test die Kameralage gegen daten/kampfkamera.json „eigen“. Je Probekampf (Held FIGHTER,
# Gefährtin CLERIC, Saat 7, 1080 × 2340, wie die abgenommene Vorschau):
# (1) draußen gelassen ist genau, wer die Rolle draussen_rolle hat und mehr als kern_m hinter dem nächsten Gegner steht
#     (hier im Test aus Plätzen und Figurenkatalog nachgerechnet); bei SCOUT muss das der Späher sein, bei GRIMM niemand;
# (2) der Kasten um alle anderen Figuren (Kapseln mit Dicke, Fuß, Scheitel, am Schirm; die Dicke im Maß des Bildrands wie rand_2071,
#     mit der Linse vergrößert) ist höchstens rahmen_breite der Szene breit, beginnt nicht über dem Platz oben (Namensleiste und
#     Ansage) und endet nicht unter „unten“;
# (3) die Linse steht so nah, wie die Daten erlauben: der Kasten stößt an die Breite oder füllt die Höhe; seine Oberkante liegt am
#     Platz oben, seine Mitte waagerecht in der Bildmitte; der Zoom ist der aus dem Kasten der Grundstellung gerechnete. Läge der
#     über zoom_max (dicht stehende oder schmale Figuren, etwa die Ersatzfiguren ohne Kaufmodelle), steht die Linse genau auf
#     zoom_max und der Kasten um die halbe frei gewordene Höhe tiefer; dieselbe Prüfung mit und ohne Kaufmodelle;
# (4) der Zoom der Linse ist Kern-Rahmung mal Kneifen des Spielers, und der Held ist um diesen Faktor höher als in der Grundstellung;
# (6) Obergrenze: mit kleinerem zoom_max bleibt die Linse genau dort und der Kasten im Bild (mittig nur, soweit der Ausschnitt der
#     Grundstellung reicht: die Linse verlässt ihn nie, sonst endet die Kulisse);
# (5) Gegenprobe: mit „an“ = false steht die Grundstellung, der Held ist kleiner und (3) gilt nicht mehr.
# Kampfkamera v3 (Auftrag Bello 28.12.; regeln/ruhe_bewegung.json „kamera_fahrt“): die Linse atmet auch im eigenen Zug. (1) bis (6)
# laufen darum unverändert als Gegenprobe mit abgeschalteter Fahrt („kamera_fahrt“ „an“ = false, Zeilen „ohne Fahrt“). Mit der Fahrt gilt,
# gemessen in jedem Bild über eine ganze Atemperiode (die Drehung atmet halb so schnell, also zweimal atmen_zeit_s):
# (F0) die Kamera meldet im eigenen Zug „steht“ (kamera_ruht, nicht kamera_faehrt), nachdem sie eingeschwungen ist, und bleibt dabei;
# (F1) niemand steht draußen, auch der Späher nicht: jede Figur liegt mit ihrem ganzen Kasten in der Szene, keine Marke am Rand;
# (F2) um alle zusammen bleibt der Rand der Daten frei (rahmen_oben_dp, rahmen_unten_dp, rahmen_seite_dp, mit dem Zoom der Linse);
# (F3) die Linse steht so nah, wie die Daten erlauben: grund_zoom, weniger nur, wenn sonst der Rand nicht hielte (hier aus dem Kasten
#      nachgerechnet), dazu höchstens das Atmen; der gerahmte Kasten bleibt bis auf das Atmen in der Bildmitte;
# (F4) das Atmen hält die Grenzen der Daten (Zoom, Drehung) und ist da; der Held ist um den Zoom der Linse höher als in der Grundstellung;
# (F6) mit kleinerem grund_zoom steht die Linse dort, und alle bleiben im Bild;
# (F5) Gegenprobe: ohne Fahrt steht dieselbe Linse außerhalb der Grenzen von (F3).
# Zeilen „KAMERAEIGEN …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/kamera_eigen_zug.gd
# (KAMPF=SCOUT,GRIMM nur diese)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Figur = preload("res://kampf/figur.gd")
const KAEMPFE := {"SCOUT": ["scout"], "SPIDER": null, "GRIMM": [], "KROGG": []}     # erwartet draußen; null = nur nachrechnen
const TOL_PX := 3.0     # dazu kommt ruhe_anteil der Szenenbreite aus den Daten (Atmen und Wiegen zwischen Rechnung der Linse und Messung)
var fehler := 0
var geprueft := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("KAMERAEIGEN %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _kasten(kf: Variant, f: Variant, z: float) -> Rect2:
	var sr: Rect2 = kf.scene_rect()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for k: Array in f.kapseln():
		for q: Vector3 in [k[0], k[1]]:
			var sp: Vector2 = kf.screen_of(q)
			var r: float = float(k[2]) / kf.m_per_dp(q) * (sr.size.x / 412.0) * z
			lo = lo.min(sp - Vector2(r, r))
			hi = hi.max(sp + Vector2(r, r))
	for q2: Vector3 in [f.position, Vector3(f.position.x, f.head().y, f.position.z)]:
		var sp2: Vector2 = kf.screen_of(q2)
		lo = lo.min(sp2)
		hi = hi.max(sp2)
	if f.kapseln().is_empty():     # Ersatzfigur ohne Gerüst (ohne Kaufmodelle): Breite als Anteil der Höhe aus den Daten
		var e: Dictionary = Kampfort.kamera_daten().get("eigen", {})
		var halb: float = _hoehe(kf, f) * float(e.get("ohne_kapseln_vier" if Figur.vier(f.fighter) else "ohne_kapseln"))
		var fuss: Vector2 = kf.screen_of(f.position)
		lo.x = minf(lo.x, fuss.x - halb)
		hi.x = maxf(hi.x, fuss.x + halb)
	return Rect2(lo, hi - lo)


func _hoehe(kf: Variant, f: Variant) -> float:
	return absf(kf.screen_of(Vector3(f.position.x, f.head().y, f.position.z)).y - kf.screen_of(f.position).y)


func _ruhe(kf: Variant) -> bool:
	var n := 0
	var still := 0
	while n < 30 * 120 and still < 20:
		await process_frame
		n += 1
		var ruhig: bool = not kf.verhuellt and kf.spieler_dran() and kf.kamera_ruht() and kf.hit.is_empty() and not bool(kf.kamera_faehrt)
		still = still + 1 if ruhig else 0
	return still >= 20


# ---------------------------------------------------------------- Kampfkamera v3: im eigenen Zug mit atmender Linse
const EINSCHWINGEN := 6.0     # so viele der längsten Zeitkonstante der Fahrt, bis die Linse eingeschwungen sein muss
const BILDER_JE_S := 30.0     # --fixed-fps 30


static func _fahrt() -> Dictionary:
	return Kampfort.ruhe_daten().get("kamera_fahrt", {})


func _dran(kf: Variant) -> bool:
	return not kf.verhuellt and kf.spieler_dran() and kf.fokus.is_empty() and kf.hit.is_empty()


func _steht(kf: Variant) -> bool:
	return kf.kamera_ruht() and not bool(kf.kamera_faehrt)


## Kasten einer Figur am Schirm, die Dicke der Kapseln in ihrer Tiefe durch die Linse dieses Bilds gesehen (wie kampfort._fahrt_box)
func _kasten_fahrt(kf: Variant, f: Variant) -> Rect2:
	var hoch: float = root.get_visible_rect().size.y
	var fuss: Vector2 = kf.screen_of(f.global_position)
	var kopf: Vector2 = kf.screen_of(f.head())
	var lo := fuss.min(kopf)
	var hi := fuss.max(kopf)
	var welt: Transform3D = kf.cam.global_transform.affine_inverse()
	for k: Array in f.kapseln():
		for q: Vector3 in [k[0], k[1]]:
			var tiefe: float = maxf(-(welt * kf.to_global(q)).z, 0.01)
			var r: float = float(k[2]) * float(kf.cam.near) / tiefe * hoch / float(kf.cam.size)
			lo = lo.min(kf.screen_of(q) - Vector2(r, r))
			hi = hi.max(kf.screen_of(q) + Vector2(r, r))
	return Rect2(lo, hi - lo)


## misst [bilder] Bilder lang jedes Bild; gibt die Grenzwerte zurück
func _miss_fahrt(kf: Variant, bilder: int) -> Dictionary:
	var fd := _fahrt()
	var held: Variant = kf.figures["hero"]
	var u: float = kf.scene_rect().size.x / 412.0
	var tol: float = TOL_PX + float((Kampfort.kamera_daten().get("eigen", {}) as Dictionary).get("ruhe_anteil")) * kf.scene_rect().size.x
	var m := {"steht": 0, "draussen": {}, "marken": 0, "rand": INF, "z_ab_min": INF, "z_ab_max": -INF, "z_min": INF, "z_max": -INF, "dreh_min": INF, "dreh_max": -INF,
		"mitte": 0.0, "hoehe": 0.0, "z_eff": 0.0, "soll": 0.0, "tol": tol}
	for i in bilder:
		await process_frame
		var sr: Rect2 = kf.scene_rect()
		var szene := Rect2(Vector2.ZERO, sr.size)
		var box := Rect2()
		var erster := true
		for key: Variant in kf.figures:
			var f: Variant = kf.figures[key]
			if not f.visible or f.dead_at >= 0:
				continue
			var b := _kasten_fahrt(kf, f)
			if not szene.grow(TOL_PX).encloses(b):
				m.draussen[key] = b
			box = b if erster else box.merge(b)
			erster = false
		if _steht(kf):
			m.steht += 1
		if not kf.ui.rand_marken.is_empty() or not kf.kern_draussen.is_empty():
			m.marken += 1
		var z_eff: float = float(kf.base_size) / float(kf.cam.size)
		var oben: float = float(fd.get("rahmen_oben_dp")) * u
		var unten: float = float(fd.get("rahmen_unten_dp")) * u
		var seite: float = float(fd.get("rahmen_seite_dp")) * u
		m.rand = minf(m.rand, minf(minf(box.position.x, sr.size.x - box.end.x) - seite * z_eff, minf(box.position.y - oben * z_eff, sr.size.y - box.end.y - unten * z_eff)))
		# so nah wie erlaubt: der Kasten samt Rand (beide im Maß der Grundstellung) füllt höchstens die Szene
		var grenze: float = minf(sr.size.x / (box.size.x / z_eff + 2.0 * seite), sr.size.y / (box.size.y / z_eff + oben + unten)) / minf(float(kf.rand_z), 1.0)
		var soll: float = minf(float(fd.get("grund_zoom")), maxf(grenze, 1.0))
		m.soll += soll / bilder
		m.z_ab_min = minf(m.z_ab_min, float(kf.fokus_z) - soll)
		m.z_ab_max = maxf(m.z_ab_max, float(kf.fokus_z) - soll)
		m.z_min = minf(m.z_min, float(kf.fokus_z))
		m.z_max = maxf(m.z_max, float(kf.fokus_z))
		m.dreh_min = minf(m.dreh_min, float(kf.dreh_jetzt))
		m.dreh_max = maxf(m.dreh_max, float(kf.dreh_jetzt))
		var mitte := Vector2(box.get_center().x, (box.position.y - oben * z_eff + box.end.y + unten * z_eff) / 2.0)
		var ab := mitte - sr.size / 2.0
		m.mitte = maxf(m.mitte, maxf(absf(ab.x), absf(ab.y)) - float(fd.get("atmen_pan_dp")) * u * z_eff)
		m.hoehe += _hoehe(kf, held) / bilder
		m.z_eff += z_eff / bilder
	return m


func _kampf_fahrt(name: String) -> void:
	var fd := _fahrt()
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = name
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 25:
		await process_frame
	var kf: Variant = p.fight
	var n := 0
	while kf != null and n < 30 * 120 and not _dran(kf):
		await process_frame
		n += 1
	if kf == null or not _dran(kf):
		_pruef(false, "%s (F0) der Spieler kommt nicht an den Zug" % name)
		p.queue_free()
		return
	var ein: int = int(EINSCHWINGEN * maxf(float(fd.get("zurueck_s")), float(fd.get("dreh_zeit_s"))) * BILDER_JE_S)
	var periode: int = int(ceilf(2.0 * float(fd.get("atmen_zeit_s")) * BILDER_JE_S))
	for i in ein:
		await process_frame
	var m: Dictionary = await _miss_fahrt(kf, periode)
	var tol: float = m.tol
	_pruef(_dran(kf) and m.steht == periode, "%s (F0) eingeschwungen nach %d Bildern: „steht“ in %d von %d Bildern (kamera_ruht %s, kamera_faehrt %s)" % [name, ein, m.steht, periode, str(kf.kamera_ruht()), str(kf.kamera_faehrt)])
	_pruef(m.draussen.is_empty() and m.marken == 0, "%s (F1) niemand draußen über eine Atemperiode: %s, Bilder mit Marke %d" % [name, str(m.draussen), m.marken])
	_pruef(m.rand >= -tol, "%s (F2) Rand der Daten bleibt frei: engste Stelle %.0f px darüber (Spielraum %.0f)" % [name, m.rand, tol])
	var zt: float = float(fd.get("grund_zoom")) * float((Kampfort.kamera_daten().get("eigen", {}) as Dictionary).get("ruhe_anteil"))
	var atem: float = float(fd.get("atmen_zoom"))
	_pruef(m.z_ab_min >= -atem - zt and m.z_ab_max <= atem + zt and m.mitte <= tol, "%s (F3) Linse %.3f bis %.3f, nachgerechnet %.3f: Abweichung %.3f bis %.3f (Atmen %.3f, Spielraum %.3f); Kasten %.0f px neben der Mitte über das Atmen hinaus" % [
		name, m.z_min, m.z_max, m.soll, m.z_ab_min, m.z_ab_max, atem, zt, m.mitte])
	var dreh_soll: float = float(fd.get("dreh_grund_grad")) + float(kf.dreh_spieler)
	var dreh_atem: float = float(fd.get("atmen_dreh_grad")) if kf._kulisse == null or not bool(fd.get("dreh_nur_ohne_kulisse")) else 0.0
	_pruef(m.z_max - m.z_min > 0.0 and m.z_max - m.z_min <= 2.0 * atem + 0.0001 and m.dreh_min >= dreh_soll - dreh_atem - 0.01 and m.dreh_max <= dreh_soll + dreh_atem + 0.01
		and (dreh_atem == 0.0 or m.dreh_max - m.dreh_min >= dreh_atem), "%s (F4) Atmen: Zoom um %.4f (höchstens %.3f), Drehung %.2f bis %.2f Grad (um %.1f, höchstens %.1f)" % [
		name, m.z_max - m.z_min, 2.0 * atem, m.dreh_min, m.dreh_max, dreh_soll, dreh_atem])
	# (F6) kleinerer grund_zoom: die Linse steht dort
	var grund: float = float(fd.get("grund_zoom"))
	fd["grund_zoom"] = (1.0 + grund) / 2.0
	for i in ein:
		await process_frame
	var m6: Dictionary = await _miss_fahrt(kf, periode)
	_pruef(m6.draussen.is_empty() and m6.z_ab_min >= -atem - zt and m6.z_ab_max <= atem + zt and m6.z_eff < m.z_eff, "%s (F6) grund_zoom %.3f: Linse %.3f bis %.3f (vorher %.3f bis %.3f), draußen %s" % [
		name, float(fd["grund_zoom"]), m6.z_min, m6.z_max, m.z_min, m.z_max, str(m6.draussen.keys())])
	fd["grund_zoom"] = grund
	# (F5) ohne Fahrt: erst die Kern-Rahmung, dann die Grundstellung (dagegen die Höhe des Helden, F4)
	fd["an"] = false
	var ruht5: bool = await _ruhe(kf)
	var z5: float = float(kf.fokus_z)
	(Kampfort._kk as Dictionary)["eigen"]["an"] = false
	var ruht4: bool = await _ruhe(kf)
	var h_grund := _hoehe(kf, kf.figures["hero"])
	(Kampfort._kk as Dictionary)["eigen"]["an"] = true
	fd["an"] = true
	_pruef(ruht5 and absf(z5 - m.soll) > atem + zt, "%s (F5) Gegenprobe ohne Fahrt: Linse %.3f, außerhalb von %.3f ± %.3f" % [name, z5, m.soll, atem + zt])
	_pruef(ruht4 and absf(m.hoehe - h_grund * m.z_eff) <= 0.01 * m.hoehe, "%s (F4) Held im Mittel %.1f px, Grundstellung %.1f px, Faktor %.3f (Linse %.3f)" % [name, m.hoehe, h_grund, m.hoehe / h_grund, m.z_eff])
	geprueft += 1
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	for i in 5:
		await process_frame


# ---------------------------------------------------------------- ohne Fahrt: die Prüfungen vom 25.12.
func _kampf(name: String, erwartet: Variant) -> void:
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = name
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 25:
		await process_frame
	var kf: Variant = p.fight
	if kf == null or not await _ruhe(kf):
		_pruef(false, "%s: der Spieler kommt nicht ruhig an den Zug" % name)
		p.queue_free()
		if is_instance_valid(kf):
			kf.queue_free()
		return
	var e: Dictionary = Kampfort.kamera_daten().get("eigen", {})
	var held: Variant = kf.figures["hero"]
	var sr: Rect2 = kf.scene_rect()
	var u: float = sr.size.x / 412.0
	var tol: float = TOL_PX + float(e.get("ruhe_anteil")) * sr.size.x
	# (1) wer draußen sein darf, hier nachgerechnet
	var d_nah := INF
	var zahl := 0
	for key: Variant in kf.figures:
		var f: Variant = kf.figures[key]
		if not f.visible or f.dead_at >= 0:
			continue
		zahl += 1
		if f.fighter.side != "PARTY":
			d_nah = minf(d_nah, Vector2(f.position.x - held.position.x, f.position.z - held.position.z).length())
	var soll: Array = []
	var box := Rect2()
	var erster := true
	for key: Variant in kf.figures:
		var f: Variant = kf.figures[key]
		if not f.visible or f.dead_at >= 0:
			continue
		var ab: float = Vector2(f.position.x - held.position.x, f.position.z - held.position.z).length()
		if f.fighter.side != "PARTY" and ab > d_nah + float(e.get("kern_m")) and Arena.rollen(f.fighter).has(String(e.get("draussen_rolle"))):
			soll.append(key)
			continue
		var b := _kasten(kf, f, float(kf.fokus_z))
		box = b if erster else box.merge(b)
		erster = false
	_pruef(kf.kern_draussen == soll and (erwartet == null or soll == erwartet), "%s (1) draußen %s, nachgerechnet %s, erwartet %s (nächster Gegner %.1f m, Grenze +%.1f m)" % [name,
		str(kf.kern_draussen), str(soll), str(erwartet), d_nah, float(e.get("kern_m"))])
	# (2) der Kernkasten hält die Grenzen der Daten
	var leiste: float = float(e.get("leiste_zwei_dp")) if zahl >= int(e.get("leiste_zwei_ab")) else float(e.get("leiste_dp"))
	var oben: float = (leiste + float(e.get("ansage_dp"))) * u
	var breit: float = float(e.get("rahmen_breite")) * sr.size.x
	var unten: float = float(e.get("unten")) * sr.size.y
	_pruef(box.size.x <= breit + tol and box.position.y >= oben - tol and box.end.y <= unten + tol,
		"%s (2) Kernkasten %.0f px breit (höchstens %.0f), oben %.0f (ab %.0f), unten %.0f (bis %.0f)" % [name, box.size.x, breit, box.position.y, oben, box.end.y, unten])
	# (3) so nah wie erlaubt, höchstens zoom_max; waagerecht mittig. Frei (unter zoom_max): der Kasten stößt an die Breite oder füllt
	# die Höhe, seine Oberkante liegt am Platz oben. Gedeckelt (die freie Rahmung läge über zoom_max, etwa ohne Kaufmodelle mit den
	# schmalen Ersatzfiguren): die Linse steht genau auf zoom_max, der Kasten rückt um die halbe frei gewordene Höhe tiefer
	var zmax_daten: float = float(e.get("zoom_max"))
	var z_frei: float = float(kf.kern_z) * minf(breit / box.size.x, (unten - oben) / box.size.y)
	var gedeckelt: bool = z_frei > zmax_daten * (1.0 + float(e.get("ruhe_anteil")))
	var oben_soll: float = oben + (box.size.y * (z_frei / float(kf.kern_z) - 1.0) / 2.0 if gedeckelt else 0.0)
	var eng: bool = is_equal_approx(float(kf.kern_z), zmax_daten) if gedeckelt else (absf(box.size.x - breit) <= tol or absf(box.size.y - (unten - oben)) <= tol)
	# die Linse verlässt den Ausschnitt der Grundstellung nie (sonst endet die Kulisse): steht sie an dessen Rand (hier wie in
	# _fokus_kamera nachgerechnet), darf der Kasten in dieser Richtung von der Solllage abweichen, bleibt aber in seinen Grenzen
	var vs: Vector2 = root.get_visible_rect().size
	var per: float = float(kf.base_size) / vs.y
	var sc: Vector2 = Vector2(kf.base_off.x + (sr.size.x / 2.0 - vs.x / 2.0) * per, kf.base_off.y - (sr.size.y / 2.0 - vs.y / 2.0) * per)
	var off: Vector2 = kf.fokus_c - (sc - kf.base_off) / float(kf.fokus_z)
	var spiel: Vector2 = Vector2((float(kf.base_size) - float(kf.base_size) / float(kf.fokus_z)) * vs.x / vs.y, float(kf.base_size) - float(kf.base_size) / float(kf.fokus_z)) / 2.0
	var am_rand_x: bool = absf(off.x - kf.base_off.x) >= spiel.x - per
	var am_rand_y: bool = absf(off.y - kf.base_off.y) >= spiel.y - per
	var lage_x: bool = absf(box.get_center().x - sr.size.x / 2.0) <= tol or (am_rand_x and box.position.x >= -tol and box.end.x <= sr.size.x + tol)
	var lage_y: bool = absf(box.position.y - oben_soll) <= tol or (am_rand_y and box.position.y >= oben - tol and box.end.y <= unten + tol)
	var lage: bool = lage_x and lage_y
	_pruef(float(kf.kern_z) > 1.0 and float(kf.kern_z) <= zmax_daten and eng and lage, "%s (3) Kern-Rahmung %.3f (%s, frei wäre %.3f): Kasten %.0f × %.0f px in %.0f × %.0f, Oberkante %.0f (Soll %.0f), Mitte %.0f (Soll %.0f)%s" % [name,
		float(kf.kern_z), "gedeckelt bei zoom_max" if gedeckelt else "frei", z_frei, box.size.x, box.size.y, breit, unten - oben, box.position.y, oben_soll, box.get_center().x, sr.size.x / 2.0,
		(", Linse am Rand der Grundstellung" + (" waagerecht" if am_rand_x else "") + (" senkrecht" if am_rand_y else "")) if am_rand_x or am_rand_y else ""])
	# (4) Zoom der Linse und Heldenhöhe
	var z: float = float(kf.kern_z)
	var h_neu := _hoehe(kf, held)
	_pruef(is_equal_approx(float(kf.fokus_z), z * float(kf.spieler_z)), "%s (4) Linse %.3f = Kern %.3f × Spieler %.2f" % [name, float(kf.fokus_z), z, float(kf.spieler_z)])
	# (6) Obergrenze: zoom_max in der Mitte zwischen Grundstellung und der freien Rahmung
	var zmax_alt: float = float(e.get("zoom_max"))
	var zmax: float = (1.0 + z) / 2.0
	(Kampfort._kk as Dictionary)["eigen"]["zoom_max"] = zmax
	var ruht6: bool = await _ruhe(kf)
	var box6 := Rect2()
	erster = true
	for key: Variant in kf.figures:
		var f: Variant = kf.figures[key]
		if f.visible and f.dead_at < 0 and not soll.has(key):
			var b6 := _kasten(kf, f, float(kf.fokus_z))
			box6 = b6 if erster else box6.merge(b6)
			erster = false
	(Kampfort._kk as Dictionary)["eigen"]["zoom_max"] = zmax_alt
	_pruef(ruht6 and is_equal_approx(float(kf.kern_z), zmax) and is_equal_approx(float(kf.fokus_z), zmax) and box6.size.x <= breit + tol and box6.position.y >= oben - tol
		and box6.end.y <= unten + tol and box6.position.x >= -tol and box6.end.x <= sr.size.x + tol, "%s (6) Obergrenze %.3f: Linse %.3f, Kasten %.0f × %.0f px, oben %.0f, unten %.0f, links %.0f, rechts %.0f" % [name,
		zmax, float(kf.fokus_z), box6.size.x, box6.size.y, box6.position.y, box6.end.y, box6.position.x, box6.end.x])
	# (5) Gegenprobe: ohne Kern-Rahmung
	(Kampfort._kk as Dictionary)["eigen"]["an"] = false
	var ruht: bool = await _ruhe(kf)
	var h_alt := _hoehe(kf, held)
	var box2 := Rect2()
	erster = true
	for key: Variant in kf.figures:
		var f: Variant = kf.figures[key]
		if f.visible and f.dead_at < 0 and not soll.has(key):
			var b2 := _kasten(kf, f, 1.0)
			box2 = b2 if erster else box2.merge(b2)
			erster = false
	var eng2: bool = absf(box2.size.x - breit) <= tol or absf(box2.size.y - (unten - oben)) <= tol
	(Kampfort._kk as Dictionary)["eigen"]["an"] = true
	var z_soll: float = minf(maxf(minf(breit / box2.size.x, (unten - oben) / box2.size.y), 1.0), zmax_daten)
	# Spielraum: ruhe_anteil für die Linse (sie hält ihre Rahmung so lange) und noch einmal so viel für das Wiegen bis zur Messung
	_pruef(absf(z / z_soll - 1.0) <= 2.0 * float(e.get("ruhe_anteil")), "%s (3) Kern-Rahmung %.3f, aus dem Kasten der Grundstellung gerechnet %.3f" % [name, z, z_soll])
	_pruef(ruht and is_equal_approx(float(kf.kern_z), 1.0) and kf.kern_draussen.is_empty() and not eng2,
		"%s (5) Gegenprobe ohne Kern: Rahmung %.3f, Kasten %.0f × %.0f px, nicht an der Grenze" % [name, float(kf.kern_z), box2.size.x, box2.size.y])
	_pruef(absf(h_neu - h_alt * z) <= 0.01 * h_neu and h_neu > h_alt, "%s (4) Held %.0f px, Grundstellung %.0f px, Faktor %.3f (Kern %.3f)" % [name, h_neu, h_alt, h_neu / h_alt, z])
	geprueft += 1
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	for i in 5:
		await process_frame


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	await process_frame
	var nur := OS.get_environment("KAMPF")
	OS.set_environment("EROEFFNUNG", "HERO_FIRST")     # der Held ist zuerst dran: ruhender Zug ohne Schlag davor
	for name: String in KAEMPFE:
		if nur != "" and not nur.split(",").has(name):
			continue
		var mit_fahrt: bool = bool(_fahrt().get("an", false))
		if mit_fahrt:
			await _kampf_fahrt(name)
			_fahrt()["an"] = false
		print("KAMERAEIGEN — %s ohne Fahrt" % name)
		await _kampf(name, KAEMPFE[name])
		if mit_fahrt:
			_fahrt()["an"] = true
	if geprueft == 0:
		_pruef(false, "kein Kampf geprüft")
	print("KAMERAEIGEN %s (%d Kämpfe, %d Fehler)" % ["gut" if fehler == 0 else "FEHLER", geprueft, fehler])
	quit(1 if fehler > 0 else 0)
