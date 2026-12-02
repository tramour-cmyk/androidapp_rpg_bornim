# 2154 (Bild am Rechner, Auftrag Umsetzen 5): wie dreh_2065, aber mit Fenster in Handygröße; bei der Stellung STELLUNG (Grad neben
# der Achse, z. B. +60) wird im Augenblick der Messung ein Bild der Spielkamera gespeichert. Das Ziel (der im Test verborgene Söldner)
# wird nur für dieses Bild sichtbar gemacht, damit man sieht, wohin der Rumpf zeigt; der Ablauf davor ist der des Tests.
#   GEGNER=GRAK SEED=7 STELLUNG=+60 xvfb-run -a -s "-screen 0 540x1170x24" godot --path . --resolution 540x1170 --fixed-fps 30
#     -s res://tests/bild_2154.gd -- --aus=<Datei.png>
# Zeile „BILD2154 <Art> <Figur> <Stellung> Ziel <Ziel> Figur bei x,y“ (Bildpunkte der Figur im Bild, zum Markieren)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const FPS := 30.0
const DREH_MAX := 30.0     # wie dreh_1072
const WARTE_S := 8.0       # so lange läuft der Kampf je Stellung, bis die Figur nach ihrer Meldung „setzt ein“ steht

var fehler := 0
var geprueft := 0
var eingesetzt := 0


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
		p.queue_free()
		await process_frame
	print("DREH2065: %d Fehler bei %d Stellungen am Gegner, %d Figurarten in %d Probekämpfen, %d nach „setzt ein“" % [fehler, geprueft, typen, arten.size(), eingesetzt])
	quit(fehler)


func _flanke(kf, g: String, fid) -> void:
	var h = kf.figures["hero"]
	var achse: Vector3 = kf.facing(false)
	for k in ["hero", fid]:     # nur die Drehung zählt: Held und gemessene Figur fallen nicht, der Kampf läuft alle Stellungen
		kf.mars.find(k).max_hp = 99999
		kf.mars.find(k).hp = 99999
	for w in [30.0, 60.0, 90.0, 120.0]:
		for seite in [1.0, -1.0]:
			var f = kf.figures.get(fid)
			if f == null or f.down or f.dead_at >= 0 or kf.mars.outcome != "ONGOING" or h.down:
				print("  %s %s: aus dem Kampf, Rest übersprungen" % [g, fid])
				return
			for id in kf.figures:     # nur Held und diese Figur, wie dreh_1072 FLANKE
				kf.figures[id].visible = str(id) == "hero" or str(id) == str(fid)
			var abstand: float = f.angriffsplatz_m(h, false)
			if not is_finite(abstand) or abstand <= 0.0:
				abstand = 2.4 * f._scale()
			var pos: Vector3 = h.position + achse.rotated(Vector3.UP, deg_to_rad(w * seite)) * abstand
			if f.tween and f.tween.is_running():
				f.tween.kill()
			f.position = Vector3(pos.x, f.position.y, pos.z)
			kf.platz_eigen[fid] = Mars.FRONT
			f.aim = null
			f.announce(f.angesagt, h)
			var n := 0
			var letzte = kf.shown
			var setzt := false
			while n < int(FPS * WARTE_S):
				await process_frame
				n += 1
				if not is_same(kf.shown, letzte) and kf.shown is Dictionary:
					letzte = kf.shown
					if str(kf.shown.get("actor", "")) == str(fid) and kf.shown.get("cue") == "FOE_STRIKES":
						setzt = true
						n = maxi(n, int(FPS * WARTE_S) - int(FPS * 3.0))     # ab der Meldung noch 3 s zum Stehen
				if kf.ring_open:
					kf._answer_ring(Mars.GOOD)
				if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING" and kf.mars.pilot_next():
					kf.go_on()
				if setzt and n > int(FPS * WARTE_S) - int(FPS * 2.0) and not f.unterwegs() and not (f.tween and f.tween.is_running()):
					break
			var bed := 0     # 900: das Ziel eines Hiebs dreht sich nicht; gemessen wird danach (höchstens 2 s)
			while f.bedroht() and bed < int(FPS * 2.0):
				await process_frame
				bed += 1
			if f.down or f.dead_at >= 0:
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
			if "%+.0f" % (w * seite) == _env("STELLUNG", "+60"):
				var aus := "user://bild_2154.png"
				for arg in OS.get_cmdline_user_args():
					if arg.begins_with("--aus="):
						aus = arg.substr(6)
				for id in kf.figures:
					kf.figures[id].visible = str(id) in ["hero", str(fid), str(ziel.fighter.id)]
				await process_frame
				await process_frame
				var bild := root.get_texture().get_image()
				var sp: Vector2 = kf.screen_of(f.position) * float(bild.get_width()) / root.get_visible_rect().size.x
				bild.save_png(aus)
				print("BILD2154 %s %s %+.0f Ziel %s Figur bei %d,%d Bild %dx%d" % [g, fid, w * seite, ziel.fighter.id, sp.x, sp.y, bild.get_width(), bild.get_height()])
				for id in kf.figures:
					kf.figures[id].visible = str(id) == "hero" or str(id) == str(fid)
			if grad > DREH_MAX:
				fehler += 1
				print("FEHLER 2065 Dreh: " + zeile)
			else:
				print("  " + zeile)
