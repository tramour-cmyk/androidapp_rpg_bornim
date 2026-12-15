# (7) Teil A, Film zur Vorlage (kein Test, in keinem Lauf): Ausgang „Deckung im Weg“ (Chef 11.12., 10:57: „dann schlage ich ja die
# Deckung“; 14.12., 22:13: volle Deckung schützt ganz). Probekampf am Kampfort PLATZ (Vorgabe felsen): das Jägerkind steht bei VON,
# der Gegner (GEGNER, Vorgabe RATTE) bei ZIEL hinter dem Hindernis; Punkte der Ebene in m als „x,y“.
# Aufruf: PLATZ=felsen GEGNER=RATTE xvfb-run godot --path godot --rendering-method mobile --resolution 1080x2340
#   --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_deckung_7.gd   (SCHAU_FEHL=1 druckt die Ausgänge)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")

var out := OS.get_environment("OUT")


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p: Variant = Probe.new()
	p.hero_cls = OS.get_environment("KLASSE") if OS.get_environment("KLASSE") != "" else "ROGUE"     # KLASSE=WIZARD: Geschosszauber, FIGHTER: Nahkampf
	p.merc_cls = "ROGUE"
	p.ohne_soeldner = true
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "RATTE"
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 7)
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("FILMSCHUSS FEHLER: kein Kampf")
		quit(1)
		return
	if not Signatur.wache(kf, self, "Film Deckung"):
		quit(1)
		return
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true     # die Erklärung zum ersten Kampf deckt sonst das untere Feld
	kf.ui.tip_schliessen()
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = OS.get_environment("VORSCHAU") == ""
		f.max_hp = 999
		f.hp = 999
	for id: Variant in kf.figures:
		var fg: Variant = kf.figures[id]
		if fg.fighter.monster == null:
			print("FILMSCHUSS %s kauf %s Waffe %s Bewegungen %s" % [id, fg.kauf, fg._waffe_id(), fg.anim != null and fg.anim.has_animation("Schuss_ganz")])
	# von Hand gestellt (wie film_durchbruch_5a.gd): Schütze und Ziel beiderseits des Hindernisses
	var eb: Variant = m.ebene
	var stellen := {"hero": _punkt("VON", Vector2(-2.0, -1.6))}
	for f: Variant in m.all:
		if f.side == "FOES":
			stellen[f.id] = _punkt("ZIEL", Vector2(2.41, -2.86))
			break
	for id: String in stellen:
		var fe: Variant = eb.finde(id)
		var q: Vector2 = stellen[id]
		var zu: Vector2 = (stellen["hero"] if id != "hero" else stellen.values()[1]) - q
		m.arena_punkte[id] = q
		eb.blicke[id] = zu.angle()
		fe.blick = zu.angle()
		fe.p = q
		var fig: Variant = kf.figures[id]
		var wp: Vector3 = kf.ebene_welt(q)
		fig.snap_to(Vector3(wp.x, fig.position.y, wp.z))
		fig.home = fig.position
		if fig.tween != null and fig.tween.is_running():
			fig.tween.kill()
		fig.gang = ""
	print("FILMDECKUNG gestellt %s, Deckung %s" % [stellen, eb.deckung(m.find("hero"), m.find(stellen.keys()[1]))])
	print("FILMDECKUNG Gegenrichtung (Gegner auf Held): Deckung %s, fliegt %s" % [eb.deckung(m.find(stellen.keys()[1]), m.find("hero")), eb.fliegt(eb.finde(stellen.keys()[1]))])
	if OS.get_environment("VORSCHAU") != "":     # Standbild: die Vorschau auf den Gegner (Trefferchance mit Deckungszeichen)
		var kb: Variant = kf.ui.kerbe
		var wer: Variant = null
		for i in 900:
			await process_frame
			wer = kb.waehlender() if kb != null else null
			if wer != null:
				break
		if wer == null:
			print("FILMDECKUNG FEHLER: der Held kommt nicht an die Wahl")
			quit(1)
			return
		kf.ui.tip_schliessen()
		var gid := String(stellen.keys()[1])
		var tun := OS.get_environment("TUN") if OS.get_environment("TUN") != "" else "waffe"
		kb.vs.deckung_art = int(OS.get_environment("DECKZEICHEN"))
		kb.vs.setzen(wer, kb.plan(wer, gid, tun), gid)
		print("FILMDECKUNG Vorschau %s" % [kb.vs.r])
		for i in 45:
			await process_frame
		quit(0)
		return
	var sek := float(OS.get_environment("SEKUNDEN")) if OS.get_environment("SEKUNDEN") != "" else 30.0
	var n := 0
	while n < int(sek * 30.0):
		await process_frame
		n += 1
		if m.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		kf.go_on()
	print("FILMDECKUNG fertig nach %.1f s" % (n / 30.0))
	quit(0)


func _punkt(name: String, vorgabe: Vector2) -> Vector2:
	var t := OS.get_environment(name).split(",")
	return Vector2(float(t[0]), float(t[1])) if t.size() == 2 else vorgabe
