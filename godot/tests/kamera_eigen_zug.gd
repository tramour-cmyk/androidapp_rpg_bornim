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
# Kampfkamera Fassung A (Chef 28.12., 12:27: „Der Kampfkamera, ja, aber möchte schon noch was sehen. Und ich hoffe, am Schluss gibt es
# trotzdem noch Kamerafahrten, die nicht springen.“; regeln/ruhe_bewegung.json „kamera_fahrt“): im eigenen Zug steht die Linse nah am
# Kern wie ohne Fahrt, die Fahrt gilt für die Angriffe. (1) bis (6) laufen darum mit der Fahrt und als Gegenprobe ohne sie (Zeilen
# „mit Fahrt“, „ohne Fahrt“). Dazu mit der Fahrt, der Held greift RUNDEN-mal von Hand an, die Gefährtin zieht selbst, jedes Bild gemessen:
# (A1) in jedem Bild einer Handlung (kampfort.fokus: Handelnder und Ziel) stehen beide mit ihrem ganzen Kasten in der Szene;
#      Kamera nah (Chef 28.12., 14:20): wen die Kern-Rahmung draußen ließ (Randmarke), der darf noch ANFAHRT_BILDER lang draußen
#      sein, nachdem er zu handeln beginnt oder Ziel wird (die Linse fährt zu ihm; gezählt und gemeldet);
# (A2) kein Sprung: die Linse ändert sich je Bild höchstens um max_dsize_je_bild_pct und max_doff_je_bild_px der Daten;
# (A3) kein Ruck am Ende eines Schlags mit Schlagzoom (kampfort.hit): der Schirmort eines festen Bodenpunkts ändert seinen Weg je Bild
#      dort um höchstens RUCK_PX (vorher sprang der Schwenk zum Getroffenen im letzten Bild des Schlags zurück, 25 px); über alle
#      Kämpfe muss mindestens ein solcher Schlag gemessen sein;
# (A4) bei den Angriffen fährt die Linse (sie verlässt die Kern-Rahmung), danach meldet sie im eigenen Zug wieder „steht“, bevor
#      EINSCHWINGEN Zeitkonstanten um sind, und ist dann genau auf Kern mal Kneifen. (Gegen Krogg wiegt die Mitte der Kern-Rahmung
#      danach weiter um einige Pixel, auf main ebenso; darum zählt das erste stehende Bild, nicht eine Folge.)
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
var schlag_enden := 0     # (A3) über alle Kämpfe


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


# ---------------------------------------------------------------- Fassung A: die Fahrt bei den Angriffen
const EINSCHWINGEN := 6.0     # so viele der längsten Zeitkonstante der Fahrt, bis die Linse im eigenen Zug wieder stehen muss
const BILDER_JE_S := 30.0     # --fixed-fps 30
const RUNDEN := 3             # so oft greift der Held an
const ANFAHRT_BILDER := 30    # (A1) Kamera nah: so lange darf die Linse zu einer Figur fahren, die die Kern-Rahmung draußen ließ (1 s)
const RUCK_PX := 8.0          # (A3) bei 1080 px Breite; gemessen nach der Behebung höchstens 4, vorher 24


static func _fahrt() -> Dictionary:
	return Kampfort.ruhe_daten().get("kamera_fahrt", {})


func _steht(kf: Variant) -> bool:
	return not kf.verhuellt and kf.spieler_dran() and kf.kamera_ruht() and kf.hit.is_empty() and not bool(kf.kamera_faehrt)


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


func _kampf_angriff(name: String) -> void:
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
	if kf.mars.find("merc") != null:
		kf.mars.find("merc").auto = true
	var boden: Vector3 = kf._ground(0, 0)
	var grenze: int = int(EINSCHWINGEN * maxf(float(fd.get("zurueck_s")), float(fd.get("dreh_zeit_s"))) * BILDER_JE_S)
	var m := {"handlung": 0, "draussen": 0, "weit": 0.0, "dz": 0.0, "doff": 0.0, "ruck": 0.0, "enden": 0, "fern": 0.0, "bilder": 0, "anfahrt": 0}
	var runden := 0
	var still := 0
	var stand := false     # in diesem eigenen Zug hat die Linse schon „steht“ gemeldet
	var wartet := 0
	var groesse := NAN
	var versatz := Vector2.ZERO
	var ort := Vector2.INF
	var weg := Vector2.ZERO
	var schlag_vor := false
	var gut_a4 := true
	var anfahrt := {}     # Kennung → so viele Bilder darf sie noch draußen sein, seit die Kern-Rahmung sie zuletzt draußen ließ
	var n := 0
	while n < 30 * 240 and kf.mars.outcome == "ONGOING":
		await process_frame
		n += 1
		m.bilder += 1
		# (A2) Änderung der Linse je Bild, im Maß der Daten
		var sr: Rect2 = kf.scene_rect()
		if not is_nan(groesse):
			m.dz = maxf(m.dz, absf(float(kf.cam.size) / groesse - 1.0) * 100.0)
			var dv: Vector2 = kf.cam.frustum_offset - versatz
			m.doff = maxf(m.doff, (absf(dv.x) + absf(dv.y)) * sr.size.y / float(kf.cam.size))
		groesse = float(kf.cam.size)
		versatz = kf.cam.frustum_offset
		# (A3) Ruck am Ende eines Schlags
		var jetzt: Vector2 = kf.screen_of(boden)
		var weg_neu: Vector2 = jetzt - ort if ort != Vector2.INF else Vector2.ZERO
		var schlag: bool = not kf.hit.is_empty()
		if schlag_vor and not schlag:
			m.enden += 1
			m.ruck = maxf(m.ruck, (weg_neu - weg).length())
		schlag_vor = schlag
		weg = weg_neu
		ort = jetzt
		# (A1) Handelnder und Ziel im Bild
		for id: Variant in anfahrt.keys():
			anfahrt[id] = ANFAHRT_BILDER if kf.kern_draussen.has(id) and not kf.fokus.has(id) else int(anfahrt[id]) - 1
		for id: Variant in kf.kern_draussen:
			if not kf.fokus.has(id):
				anfahrt[id] = ANFAHRT_BILDER
		if not kf.fokus.is_empty():
			m.handlung += 1
			for id: Variant in kf.fokus:
				var f: Variant = kf.figures.get(id)
				if f == null or not f.visible or f.dead_at >= 0:
					continue
				var b := _kasten_fahrt(kf, f)
				var raus: float = maxf(maxf(-b.position.x, b.end.x - sr.size.x), maxf(-b.position.y, b.end.y - sr.size.y))
				if raus > TOL_PX and int(anfahrt.get(id, 0)) > 0:
					m.anfahrt += 1     # die Kern-Rahmung ließ sie draußen (Randmarke), jetzt handelt sie: die Linse fährt zu ihr
				elif raus > TOL_PX:
					m.draussen += 1
					m.weit = maxf(m.weit, raus)
			m.fern = maxf(m.fern, absf(float(kf.fokus_z) / float(kf.weit_z) - 1.0))
		if kf.busy or kf.playing or not kf.beats.is_empty() or kf.ring_open:
			still = 0
			stand = false
			wartet = 0
			continue
		if kf.mars.pilot_next():
			kf.go_on()
			continue
		# der Held ist am Zug: erst muss die Linse stehen
		wartet += 1
		still = still + 1 if _steht(kf) else 0
		stand = stand or still > 0
		if still < 20 and wartet < grenze:
			continue
		var genau: bool = stand and is_equal_approx(float(kf.fokus_z), float(kf.kern_z) * float(kf.spieler_z))
		if runden > 0 and not genau:
			gut_a4 = false
			print("  %s eigener Zug %d nach %d Bildern: stand %s, Linse %.3f (Kern %.3f × Spieler %.2f); ruht %s, fährt %s, dran %s, Schlag %s, Fokus %s, Drehung %.3f (Spieler %.3f)" % [name, runden + 1, wartet, str(stand),
				float(kf.fokus_z), float(kf.kern_z), float(kf.spieler_z), str(kf.kamera_ruht()), str(kf.kamera_faehrt), str(kf.spieler_dran()), str(not kf.hit.is_empty()), str(kf.fokus), float(kf.dreh_jetzt), float(kf.dreh_spieler)])
		if runden >= RUNDEN:
			break
		runden += 1
		still = 0
		stand = false
		wartet = 0
		var ts: Array = kf.mars.targets(kf.mars.current())
		kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	_pruef(m.handlung > 0 and m.draussen == 0, "%s (A1) %d Bilder einer Handlung, Handelnder oder Ziel draußen in %d (bis %.0f px); Anfahrt zu einer Figur von draußen: %d Bilder" % [name, m.handlung, m.draussen, m.weit, m.anfahrt])
	_pruef(m.dz <= float(fd.get("max_dsize_je_bild_pct")) + 0.01 and m.doff <= float(fd.get("max_doff_je_bild_px")) + 0.1, "%s (A2) kein Sprung in %d Bildern: Linse höchstens %.2f %% je Bild (erlaubt %.2f), Versatz höchstens %.1f px je Bild (erlaubt %.1f)" % [
		name, m.bilder, m.dz, float(fd.get("max_dsize_je_bild_pct")), m.doff, float(fd.get("max_doff_je_bild_px"))])
	_pruef(m.ruck <= RUCK_PX, "%s (A3) Ende von %d Schlägen: der Weg des Bodenpunkts ändert sich um höchstens %.1f px je Bild (erlaubt %.0f)" % [name, m.enden, m.ruck, RUCK_PX])
	_pruef(runden >= 1 and (runden >= RUNDEN or kf.mars.outcome != "ONGOING") and gut_a4 and m.fern > float(fd.get("atmen_zoom")), "%s (A4) %d Angriffe des Helden: die Linse fährt (bis %.0f %% neben der Kern-Rahmung) und steht danach wieder auf Kern mal Kneifen: %s" % [
		name, runden, m.fern * 100.0, str(gut_a4)])
	schlag_enden += int(m.enden)
	geprueft += 1
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	for i in 5:
		await process_frame


# ---------------------------------------------------------------- im eigenen Zug: die Prüfungen vom 25.12., mit und ohne Fahrt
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
			print("KAMERAEIGEN — %s mit Fahrt" % name)
			await _kampf(name, KAEMPFE[name])
			await _kampf_angriff(name)
			_fahrt()["an"] = false
		print("KAMERAEIGEN — %s ohne Fahrt" % name)
		await _kampf(name, KAEMPFE[name])
		if mit_fahrt:
			_fahrt()["an"] = true
	if geprueft == 0:
		_pruef(false, "kein Kampf geprüft")
	if bool(_fahrt().get("an", false)) and nur == "":
		_pruef(schlag_enden > 0, "(A3) über alle Kämpfe %d Schläge mit Schlagzoom gemessen" % schlag_enden)
	print("KAMERAEIGEN %s (%d Kämpfe, %d Fehler)" % ["gut" if fehler == 0 else "FEHLER", geprueft, fehler])
	quit(1 if fehler > 0 else 0)
