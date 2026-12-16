# 2065 (Systemfrage zu 1072, Fund t293.1, Chef 16.11., 17:39/17:41: „der hat von der Seite halt angegriffen, aber dann hat er sich
# falsch ausgerichtet“; „Orientiert sein.“): jeder Gegner, nicht nur der Wolf, der am Gegner steht und angesagt hat, steht mit dem
# Rumpf zu seinem Ziel, auch wenn er an der Reihe ist („X setzt … ein“, FOE_STRIKES: die Meldung ohne Ansage nahm ihm das Ziel,
# kampfort.gd, und er drehte zur Achse des Kampforts).
# Je Probekampf (alle Arten in kampf/probe.gd FOES) und je Art darin die erste Figur (sie und der Held fallen nicht): neben den Helden gestellt, 30° bis 120° neben
# der Achse (wie dreh_1072 FLANKE), Ansage auf den Helden; der Kampf läuft auf Automatik weiter. Gemessen wird, wenn die Figur nach
# ihrer Meldung „setzt ein“ steht, gegen ihr Ziel (ohne Ziel gegen den Helden) (höchstens WARTE_S), sonst nach WARTE_S; steht sie dann nicht am Gegner (Rand über
# kampfort.KONTAKT_M) oder hat ihre Ansage kein Ziel, zählt die Stellung nicht (Zeile „nicht am Gegner“, „ohne Ziel“, nur Auskunft).
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/dreh_2065.gd (SEED=7; GEGNER=WOLVES,GRAK … nur diese)
# Exit = Zahl der Fehler (Rumpf über DREH_MAX neben dem Ziel). DREH_MAX wie dreh_1072.
# Steht die Figur nach WARTE_S noch im Gehen: Zeile „nicht messbar (geht noch)“, kein Fehler, im Abschluss gezählt (2199-Ü24).
# GEGENPROBE=1: die gemessene Figur bleibt je Stellung im Blick vom Aufstellen (dreht sich nicht); dann muss der Test rot sein (2199-Ü22).
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const FPS := 30.0
const DREH_MAX := 30.0     # wie dreh_1072
const HIEB_WARTE_S := 5.0  # 2199-Ü22 (Sokrates 03.12., 14:28): nach dem Hieb warten, bis der Hieb des Helden vorbei ist, höchstens so lange (vorher fest 2 s)
const WARTE_S := 8.0       # so lange läuft der Kampf je Stellung, bis die Figur nach ihrer Meldung „setzt ein“ steht

var fehler := 0
var geprueft := 0
var eingesetzt := 0
var geht_noch := 0     # 2199-Ü24: nach WARTE_S noch im Gehen, nicht gemessen


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
	var s := int(_env("SEED", "7"))
	var arten: Array = Array(_env("GEGNER", ",".join(Probe.FOES.keys())).split(","))
	var typen := 0
	for g in arten:
		seed(s)
		var p = Probe.new()
		p.hero_cls = _env("KLASSE", "FIGHTER")
		p.merc_cls = _env("SOELDNER", "CLERIC")
		root.add_child(p)
		await process_frame
		p.foe = g
		p._start(s)
		for i in 4:
			await process_frame
		var kf = p.fight
		kf.mars.find("merc").auto = true
		kf.mars.find("hero").auto = true
		kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
		_takt_an(kf)
		while kf.verhuellt:
			await process_frame
		var je_art := {}
		for id in kf.figures:
			var f = kf.figures[id]
			if f.fighter.side == "FOES" and not je_art.has(f.art()):
				je_art[f.art()] = id
		for a in je_art:
			if a == "giant_bat":     # hält den Rumpf zur Kamera, der Kopf blickt zum Ziel (figur.gd _face, Fledermaus Runde 4)
				print("  %s %s: Fledermaus, Rumpf zur Kamera, nicht gemessen" % [g, je_art[a]])
				continue
			typen += 1
			await _flanke(kf, g, je_art[a])
		takt.aus = true
		p.queue_free()
		await process_frame
	print("DREH2065: %d Fehler bei %d Stellungen am Gegner, %d Figurarten in %d Probekämpfen, %d nach „setzt ein“, %d nicht messbar (geht noch)" % [fehler, geprueft, typen, arten.size(), eingesetzt, geht_noch])
	quit(fehler)


func _flanke(kf, g: String, fid) -> void:
	var h = kf.figures["hero"]
	var achse: Vector3 = kf.facing(false)
	for k in ["hero", fid]:     # nur die Drehung zählt: Held und gemessene Figur fallen nicht, der Kampf läuft alle Stellungen
		kf.mars.find(k).max_hp = 99999
		kf.mars.find(k).hp = 99999
	for w in [30.0, 60.0, 90.0, 120.0]:
		for seite in [1.0, -1.0]:
			await _takt_halten(kf)
			var f = kf.figures.get(fid)
			if f == null or f.down or f.dead_at >= 0 or kf.mars.outcome != "ONGOING" or h.down:
				print("  %s %s: aus dem Kampf, Rest übersprungen" % [g, fid])
				takt.halt = false
				return
			for id in kf.figures:     # nur Held und diese Figur, wie dreh_1072 FLANKE
				kf.figures[id].visible = str(id) == "hero" or str(id) == str(fid)
			var abstand: float = f.angriffsplatz_m(h, false)
			if not is_finite(abstand) or abstand <= 0.0:
				abstand = 2.4 * f._scale()
			var pos: Vector3 = h.position + achse.rotated(Vector3.UP, deg_to_rad(w * seite)) * abstand
			# 2.3 (Chef 10.12., 06:06 über Sokrates: „E-Mail … 2 ja“; Prüfwerte unverändert): der Platz von Hand muss auch in der Ebene
			# frei sein (Form zum Helden gedreht), sonst kann dort keine Drehung der Ebene enden; so weit nach außen, bis er frei ist
			if kf.mars._ebene_an() and OS.get_environment("PLATZ_ALT") == "":
				_parken(kf, fid)
				var e2: Variant = kf.mars._ebene()
				var ef2: Variant = e2.finde(str(fid))
				var eh: Variant = e2.finde("hero")
				var k2 := 0
				while ef2 != null and eh != null and k2 < 30:
					var p2: Vector2 = kf._arena(pos)
					var kap: Array = e2.kapsel_bei(ef2, p2, (eh.p - p2).angle())
					if e2.frei_fuer(ef2, kap) and e2.im_rand(kap):
						break
					abstand += 0.1
					k2 += 1
					pos = h.position + achse.rotated(Vector3.UP, deg_to_rad(w * seite)) * abstand
				if k2 > 0:
					print("  Platz %+.0f°: %.1f m weiter außen (Ebene)" % [w * seite, 0.1 * k2])
			if f.tween and f.tween.is_running():
				f.tween.kill()
			f.position = Vector3(pos.x, f.position.y, pos.z)
			f.dreh_gen += 1     # Kampfzweig (07.12.): Drehungen der Ebene von der vorigen Stellung gelten nicht mehr
			f._ebene_nachher.clear()
			kf.mars.arena_punkte[str(fid)] = kf._arena(f.position)     # 2188.4 Teil 2: von Hand gestellt, die Ebene steht mit
			# Kampfzweig (07.12.): auch der Blick der Ebene steht mit (sonst dreht die Ebene ihn nach ihrem alten Blick, ebene.gd _zuwenden)
			if kf.mars._ebene_an():
				var vorn: Vector3 = f.position + Vector3(sin(f.rotation.y), 0.0, cos(f.rotation.y))
				kf.mars._ebene().blicke[str(fid)] = (kf._arena(vorn) - kf._arena(f.position)).angle()
				# Lauf 47896340147 (SPIDER +120°, RATS −60°): die Figur der Ebene vom vorigen Zug hielt den alten Blick, _sync schrieb ihn
				# zurück in blicke, eine spätere Drehung der Ebene drehte den Wolf 85° vom Helden weg
				var ef: Variant = kf.mars._ebene().finde(str(fid))
				if ef != null:
					ef.blick = kf.mars._ebene().blicke[str(fid)]
					ef.p = kf.mars.arena_punkte[str(fid)]
			_parken(kf, fid)
			kf.platz_eigen[fid] = Mars.FRONT
			f.aim = null
			f.announce(f.angesagt, h)
			takt.halt = false
			var steif := OS.get_environment("GEGENPROBE") != ""     # Gegenprobe 2199-Ü22: eine Figur, die sich wirklich nicht dreht, bleibt rot
			var y_steif: float = f.rotation.y
			var n := 0
			var letzte = kf.shown
			var setzt := false
			while n < int(FPS * WARTE_S):
				await process_frame
				_takt_warten(kf)
				n += 1
				if not is_same(kf.shown, letzte) and kf.shown is Dictionary:
					letzte = kf.shown
					if str(kf.shown.get("actor", "")) == str(fid) and kf.shown.get("cue") == "FOE_STRIKES":
						setzt = true
						n = maxi(n, int(FPS * WARTE_S) - int(FPS * 3.0))     # ab der Meldung noch 3 s zum Stehen
				if steif:
					f.rotation.y = y_steif
				if kf.ring_open:
					kf._answer_ring(Mars.GOOD)
				if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING" and kf.mars.pilot_next():
					kf.go_on()
				if setzt and n > int(FPS * WARTE_S) - int(FPS * 2.0) and not f.unterwegs() and not (f.tween and f.tween.is_running()):
					break
			var bed := 0     # 900: das Ziel eines Hiebs dreht sich nicht; gemessen wird, wenn der Hieb des Helden vorbei ist (bedroht bis Hiebende, figur.gd halt_fuer_hieb), höchstens HIEB_WARTE_S (2199-Ü22)
			while f.bedroht() and bed < int(FPS * HIEB_WARTE_S):
				await process_frame
				_takt_warten(kf)
				bed += 1
				if steif:
					f.rotation.y = y_steif
			if f.bedroht():
				print("  Hieb des Helden nach %.0f s nicht vorbei, gemessen wird trotzdem: %s %s %+.0f°" % [HIEB_WARTE_S, g, fid, w * seite])
			if f.down or f.dead_at >= 0:
				continue
			var lauf: String = String(f.anim.current_animation) if f.anim else ""
			if lauf in ["Gehen", "Rennen", "Zurück"]:     # 2199-Ü24 (Sokrates 14:56): im Gehen ist es keine Wende auf der Stelle; ein Biss im Anlauf wird gemessen
				geht_noch += 1
				print("  nicht messbar (geht noch): %s %s (%s) %+.0f° neben der Achse, Bewegung %s, Gang %s" % [g, fid, f.art(), w * seite, lauf, f.gang])
				continue
			var ziel = f.aim if f.aim != null and is_instance_valid(f.aim) else h     # ohne Ziel: der Held, den er angriff
			var rand: float = ziel.clearance(f.position)
			var vor := Vector3(sin(f.rotation.y), 0.0, cos(f.rotation.y))
			var zu := Vector3(ziel.position.x - f.position.x, 0.0, ziel.position.z - f.position.z)
			var grad := rad_to_deg(absf(vor.signed_angle_to(zu, Vector3.UP)))
			var zeile := "%s %s (%s) %+.0f° neben der Achse: Rumpf %.0f° neben %s (Rand %.2f m, %s, Ziel %s)" % [g, fid, f.art(), w * seite, grad, ziel.fighter.id, rand, "nach „setzt ein“" if setzt else "ohne Meldung", f.aim.fighter.id if f.aim != null and is_instance_valid(f.aim) else "keins"]
			if f.aim == null and not setzt:     # Ansage ohne Ziel (Hilfe rufen …): nichts, wohin er sich dreht
				print("  ohne Ziel (%s): %s" % [f.angesagt.get("id", "?") if f.angesagt is Dictionary else "keine Ansage", zeile])
				continue
			if rand > kf.KONTAKT_M * f._scale():
				print("  nicht am Gegner: " + zeile)
				continue
			geprueft += 1
			if setzt:
				eingesetzt += 1
			if grad > DREH_MAX:
				fehler += 1
				print("FEHLER 2065 Dreh: " + zeile)
			else:
				print("  " + zeile)


## Gerda 16.12. (Schwankung main 13/17 bei gleicher Saat): die Regeln rechnen im eigenen Faden voraus (kampfort.gd _run), das Bild
## spielt die Meldungen danach ab, am Rechner 2 bis 8 Meldungen hinterher. Von Hand gestellt mitten darin, brachten die schon
## gerechneten Meldungen Blicke vom alten Platz (_blicke_setzen), und Regeln und Bild sahen den Helden an verschiedenen Stellen;
## wie weit sie voraus waren, hing vom Rechner ab. Darum im Gleichschritt: nach jeder Meldung warten die Regeln, bis das Bild sie
## gespielt hat; gestellt wird, wenn die Regeln stehen und das Bild alles gezeigt hat. Inhalt der Meldungen und Prüfwerte unverändert
var takt := {"halt": false, "wartet": false, "aus": false}
func _takt_an(kf) -> void:
	takt.aus = false
	takt.halt = false
	kf.mars.listener = func(e):
		kf._post({"say": kf._mit_waffen(e)})
		takt.wartet = true
		var bis := Time.get_ticks_msec() + 60000
		while not takt.aus and Time.get_ticks_msec() < bis and (takt.halt or kf.playing or not kf.beats.is_empty()):
			OS.delay_msec(2)
		takt.wartet = false


## rechnen die Regeln gerade (das Bild hat alles gezeigt), steht das Bild, bis die nächste Meldung da ist: sonst liefe das Bild so viele
## Bilder weiter, wie der Rechner für die Meldung braucht (Vorstoß 0,4 bis 0,9 s), und die Drehung stünde je Lauf anders
func _takt_warten(kf) -> void:
	var bis := Time.get_ticks_msec() + 60000
	while kf.busy and not takt.wartet and not kf.playing and kf.beats.is_empty() and kf.worker != null and kf.worker.is_alive() \
			and Time.get_ticks_msec() < bis:
		OS.delay_msec(1)


## wartet, bis die Regeln nach einer Meldung stehen (oder nichts rechnen) und das Bild alles gezeigt hat; danach halten sie, bis takt.halt fällt
func _takt_halten(kf) -> void:
	takt.halt = true
	var n := 0
	while n < int(FPS * 60.0) and ((kf.busy and not takt.wartet) or kf.playing or not kf.beats.is_empty()):
		await process_frame
		_takt_warten(kf)
		n += 1
		if kf.ring_open:
			kf._answer_ring(Mars.GOOD)
	if n >= int(FPS * 60.0):
		print("  Gleichschritt: Regeln nach 60 s nicht zum Stehen gekommen")


## 2.3 (Chef 10.12., 06:06 über Sokrates: „E-Mail … 2 ja“): nur Held und gemessene Figur sind im Bild; die übrigen Gegner
## stehen in der Ebene (sie rechnet mit allen) am fernen Rand, sonst stünde die von Hand gestellte Figur in ihnen und keine Drehung wäre frei
func _parken(kf, fid) -> void:
	if not kf.mars._ebene_an():
		return
	var e: Variant = kf.mars._ebene()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q: Vector2 in e.rand:
		lo = lo.min(q)
		hi = hi.max(q)
	if not is_finite(lo.x):
		return
	var hx: float = (kf.mars.arena_punkte.get("hero", Vector2.ZERO) as Vector2).x
	var x: float = (hi.x - 1.0) if hx < 0.5 * (lo.x + hi.x) else (lo.x + 1.0)
	var i := 0
	for o in kf.mars.all:
		if o.side == "FOES" and str(o.id) != str(fid) and o.standing():
			var p := Vector2(x, lo.y + 1.0 + 1.6 * i)
			kf.mars.arena_punkte[str(o.id)] = p
			var ef: Variant = e.finde(str(o.id))
			if ef != null:
				ef.p = p
			i += 1
