# Kamera nah (Chef 28.12., 14:20: „Ich finde, die Grundansicht ist halt schon sehr weit weg. … wenn … 1 gegen 1 oder 1 gegen 2 und alle
# stehen in einem Haufen und die Kamera ist so weit weg, dass ich eigentlich primär Umgebung sehe und eigentlich gar nicht so viel von
# den Effekten und von den Leuten.“; regeln/ruhe_bewegung.json „kamera_fahrt“: nah_an, nah_zoom_max): stehen die Beteiligten eng, bleibt
# die Linse bei den Angriffen so nah wie im eigenen Zug. Je Probekampf (Held FIGHTER, Gefährtin CLERIC, Saat 7, 1080 × 2340), der Held
# greift RUNDEN-mal von Hand an, die Gefährtin zieht selbst:
# (N1) in jedem Bild einer Handlung im engen Haufen (kampfort.fokus ohne die Figuren, die die Kern-Rahmung draußen lässt), in dem die
#      Linse „steht“ (kein Schlagzoom, kein Akzent), ist die Linse mindestens ANTEIL so nah wie die Kern-Rahmung des eigenen Zugs in diesem Bild (fokus_z gegen kern_z mal Kneifen);
# (N2) in diesen Bildern stehen Handelnder und Ziel mit ihrem ganzen Kasten in der Szene;
# (N3) Gegenprobe: mit nah_an = false (Fassung A) bleibt die Linse bei den Angriffen unter ANTEIL, der Test wäre dort rot.
# (N4) fällt ein Gegner, fährt die Linse nicht hinaus (K1-143, Chef 01.01., 21:15: „völlig weggezoomt“): mit dem Akzent auf den Gefallenen
#      ist das Ziel mindestens ANTEIL so nah wie ohne Akzent.
# (N5) die Linse zeigt auf den Kampf (K1-147, Chef 02.01., Build 337: nur leerer Boden im Bild): ein ganzer Kampf gegen drei Späher, alle auf
#      Auto, mit Ausweichen und Tod; in jedem Bild steht mindestens ein Lebender ganz in der Szene, bei einer Handlung einer der Handelnden.
#      Gemessen ist das erst, wenn dabei ein Pfeil im Schild steckte: seine leere Flugspur zog die Linse weg.
# Zeilen „KAMERANAH …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/kamera_nah.gd
# (KAMPF=KROGG nur dieser; mit Kaufmodellen, die Ersatzfiguren ohne Gerüst haben keine Kapseln)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const KAEMPFE := ["KROGG", "SCOUT", "GRIMM"]
const ANTEIL := 0.85     # Linse beim Angriff gegen die Kern-Rahmung; gemessen nah ab 0,90, Fassung A höchstens 0,79
const RUNDEN := 2
const MIN_BILDER := 20
const RAND_PX := 2.0
const SPAEHER_SAATEN := [3, 4, 5]     # so viele, bis ein Pfeil im Schild steckt
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("KAMERANAH %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _hoehe(kf: Variant, f: Variant) -> float:
	return absf(kf.screen_of(Vector3(f.position.x, f.head().y, f.position.z)).y - kf.screen_of(f.position).y)


func _steht(kf: Variant) -> bool:
	return not kf.verhuellt and kf.spieler_dran() and kf.kamera_ruht() and kf.hit.is_empty() and not bool(kf.kamera_faehrt)


## Kasten einer Figur am Schirm, die Dicke der Kapseln in ihrer Tiefe durch die Linse dieses Bilds gesehen (wie kampfort._fahrt_box)
func _kasten(kf: Variant, f: Variant) -> Rect2:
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


## ein Kampf: [kleinster Anteil, gemessene Bilder, Bilder mit Handelndem oder Ziel draußen, Angriffe]
func _kampf(name: String) -> Array:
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
	var held: Variant = kf.figures["hero"]
	var sr: Rect2 = kf.scene_rect()
	var klein := INF
	var bilder := 0
	var draussen := 0
	var runden := 0
	var still := 0
	var h_eigen := 0.0
	var fern: Array = []
	var wo := ""
	for n in 30 * 150:
		await process_frame
		if kf.mars.outcome != "ONGOING" or not held.visible or held.dead_at >= 0:
			break
		if not kf.fokus.is_empty():
			still = 0
			var eng := true
			for id: Variant in kf.fokus:
				if fern.has(id):
					eng = false
			if h_eigen > 0.0 and eng and kf.hit.is_empty() and not bool(kf.kamera_faehrt) and not kf.verhuellt:
				bilder += 1
				var an: float = float(kf.fokus_z) / (float(kf.kern_z) * float(kf.spieler_z))
				if an < klein:
					klein = an
					wo = "Bild %d, Fokus %s, Linse %.3f, Kern %.3f, Rand %.3f" % [n, str(kf.fokus), float(kf.fokus_z), float(kf.kern_z), float(kf.rand_z)]
				var raus := false
				for id: Variant in kf.fokus:
					var f: Variant = kf.figures.get(id)
					if f == null or not f.visible or f.dead_at >= 0:
						continue
					var b := _kasten(kf, f)
					if b.position.x < -RAND_PX or b.position.y < -RAND_PX or b.end.x > sr.size.x + RAND_PX or b.end.y > sr.size.y + RAND_PX:
						raus = true
				if raus:
					draussen += 1
			continue
		still = still + 1 if _steht(kf) else 0
		if still < 20 or String(kf.mars.current().id) != "hero":
			continue
		if runden >= RUNDEN:
			break
		h_eigen = float(kf.kern_z)
		fern = (kf.kern_draussen as Array).duplicate()
		runden += 1
		still = 0
		var ts: Array = kf.mars.targets(kf.mars.current())
		kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	for i in 5:
		await process_frame
	return [klein, bilder, draussen, runden, wo]


## Ziel-Zoom der Fahrt mit dem Akzent auf einen gefallenen Goblin gegen den ohne Akzent (alle stehen wie zu Beginn)
func _gefallen() -> float:
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "GOBLINS"
	p.ohne_soeldner = true
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 25:
		await process_frame
	var kf: Variant = p.fight
	var kfd: Dictionary = Kampfort.ruhe_daten()["kamera_fahrt"]
	var vs: Vector2 = root.get_visible_rect().size
	var per: float = kf.base_size / vs.y
	for id: String in ["gob2", "gob3"]:     # einer steht dicht beim Helden, die anderen sind gefallen
		kf.figures[id].dead_at = 0
	kf.figures["gob1"].position = kf.figures["hero"].position + Vector3(0.0, 0.0, -1.3)
	kf.fokus = ["hero", "gob1"]
	var ohne: float = kf._fahrt_ziel(kfd, kf.base_off, kf.scene_rect().size * per, per, vs, 0.0)[0]
	kf._akzent_ids = ["gob3"]
	var mit: float = kf._fahrt_ziel(kfd, kf.base_off, kf.scene_rect().size * per, per, vs, 1.0)[0]
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	for i in 5:
		await process_frame
	return mit / ohne


## ein ganzer Kampf auf Auto: [Bilder, Bilder ohne Lebenden ganz in der Szene, Bilder mit Pfeil im Schild, Gefallene, erstes leeres Bild]
func _wohin(saat: int) -> Array:
	var h := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	h.stufe = 6
	h.voll()
	var a := Aufruf.new()
	root.add_child(a)
	a.starte("SCOUTS", h, null, "wald", "tag", 2, -1, -1, saat, Callable(), {"platz": "lichtung", "blende": false, "eroeffnung": "NORMAL"})
	for _i in 3:
		await process_frame
	var kf: Variant = a.kampf
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	for m: Variant in kf.mars.all:
		if m.side == "PARTY":
			m.auto = true
	var bilder := 0
	var leer := 0
	var steckt := 0
	var wo := ""
	var schild: Node = kf.figures["hero"].model.find_child("Schild", true, false)
	for n in 30 * 90:
		await process_frame
		if kf.mars.outcome != "ONGOING":
			break
		if not kf.verhuellt:
			bilder += 1
			if kf.ui.pfeile.any(func(x: Variant) -> bool: return is_instance_valid(x) and x.get_parent() == schild):
				steckt += 1
			var lebt: Array = kf.figures.keys().filter(func(id: Variant) -> bool: return kf.figures[id].visible and kf.figures[id].dead_at < 0)
			var wer: Array = lebt.filter(func(id: Variant) -> bool: return kf.fokus.has(id))
			var szene: Rect2 = kf.scene_rect().grow(RAND_PX)
			if not (lebt if wer.is_empty() else wer).any(func(id: Variant) -> bool: return szene.encloses(_kasten(kf, kf.figures[id]))):
				leer += 1
				if wo == "":
					wo = ", erstes Bild %d: Fokus %s, Held bei %s" % [n, str(kf.fokus), str(Vector2i(kf.screen_of(kf.figures["hero"].position)))]
		if not (kf.busy or kf.playing or not kf.beats.is_empty() or kf.verhuellt):
			kf.go_on()
	var tot: int = kf.figures.values().filter(func(f: Variant) -> bool: return f.dead_at >= 0).size()
	a.queue_free()
	kf.queue_free()
	for _i in 5:
		await process_frame
	return [bilder, leer, steckt, tot, wo]


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	await process_frame
	OS.set_environment("EROEFFNUNG", "HERO_FIRST")     # der Held ist zuerst dran
	var fd: Dictionary = Kampfort.ruhe_daten().get("kamera_fahrt", {})
	var nur: PackedStringArray = OS.get_environment("KAMPF").split(",", false)
	var nah_daten: bool = bool(fd.get("nah_an", false))
	_pruef(nah_daten and bool(fd.get("an", false)), "Daten: kamera_fahrt an %s, nah_an %s, nah_zoom_max %s" % [str(fd.get("an")), str(fd.get("nah_an")), str(fd.get("nah_zoom_max"))])
	for name: String in KAEMPFE:
		if not nur.is_empty() and not nur.has(name):
			continue
		fd["nah_an"] = true
		var a: Array = await _kampf(name)
		_pruef(int(a[3]) >= 1 and int(a[1]) >= MIN_BILDER and float(a[0]) >= ANTEIL, "%s (N1) %d Angriffe des Helden, %d Bilder im engen Haufen: die Linse ist dort mindestens %.2f so nah wie die Kern-Rahmung (verlangt %.2f; %s)" % [
			name, int(a[3]), int(a[1]), float(a[0]), ANTEIL, String(a[4])])
		_pruef(int(a[2]) == 0, "%s (N2) Handelnder oder Ziel draußen in %d von %d Bildern" % [name, int(a[2]), int(a[1])])
		fd["nah_an"] = false
		var b: Array = await _kampf(name)
		_pruef(int(b[1]) >= MIN_BILDER and float(b[0]) < ANTEIL, "%s (N3) Gegenprobe ohne nah_an: %d Bilder, die Linse ist dort nur %.2f so nah wie die Kern-Rahmung" % [name, int(b[1]), float(b[0])])
		fd["nah_an"] = nah_daten
	fd["nah_an"] = true
	var g: float = await _gefallen()
	_pruef(g >= ANTEIL, "GOBLINS (N4) ein Goblin fällt: die Linse ist %.2f so nah wie ohne Akzent (mindestens %.2f)" % [g, ANTEIL])
	OS.set_environment("EROEFFNUNG", "")
	var im_schild := 0
	for saat: int in SPAEHER_SAATEN:
		if not nur.is_empty() and not nur.has("SCOUTS") or im_schild > 0:
			continue
		var w: Array = await _wohin(saat)
		im_schild = int(w[2])
		_pruef(int(w[0]) >= MIN_BILDER and int(w[1]) == 0 and int(w[3]) > 0, "SCOUTS Saat %d (N5) in %d von %d Bildern steht kein Beteiligter ganz im Bild, %d gefallen, %d Bilder mit Pfeil im Schild%s" % [saat, int(w[1]), int(w[0]), int(w[3]), im_schild, String(w[4])])
	if im_schild == 0 and OS.get_environment("KERNTEST") == "1" and not FileAccess.file_exists("res://kampf/daten/round_shield.bin"):
		print("KAMERANAH übersprungen SCOUTS (N5): Pfeil im Schild, ohne Kaufmodelle (kampf/daten/round_shield.bin)")
	else:
		_pruef(im_schild > 0 or not nur.is_empty() and not nur.has("SCOUTS"), "SCOUTS (N5) ein Pfeil steckte im Schild")
	print("KAMERANAH %s (%d Fehler)" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler > 0 else 0)
