# (10) Film zur Vorlage (kein Test, in keinem Lauf): Parade des Helden ohne Schild (Chef 13.12., 12:20: Fehlschlag = Reaktion des
# Ziels; 15.12., 13:48 „mit der Waffe parieren“). Probekampf: Held KLASSE gegen GEGNER (Vorgabe WOLF); der Held greift nicht an
# (wartet), damit die Gegner oft zuschlagen. NUR=1 druckt nur Abwehr und Waffe des Helden und endet.
# Aufruf: KLASSE=CLERIC GEGNER=WOLF xvfb-run godot --path godot --rendering-method mobile --resolution 1080x2340
#   --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_parade_10.gd   (SEKUNDEN=…)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p: Variant = Probe.new()
	p.hero_cls = OS.get_environment("KLASSE") if OS.get_environment("KLASSE") != "" else "CLERIC"
	p.merc_cls = "ROGUE"
	p.ohne_soeldner = true
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "WOLF"
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 7)
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("FILMPARADE FEHLER: kein Kampf")
		quit(1)
		return
	var m: Variant = kf.mars
	var h: Variant = m.find("hero")
	var fg: Variant = kf.figures["hero"]
	if OS.get_environment("STAB") != "":     # gestellt: Waffenfertigkeit so hoch, dass die Waffe die beste Abwehr ist (kein Probeheld hat das)
		var wt = h.weapon()
		var tw := BrsKampf.waffe_held(h.b, wt if wt != null else h.hero.main, false)
		h.b.fert[tw] = float(OS.get_environment("STAB"))
	var tw0 := BrsKampf.waffe_held(h.b, h.weapon() if h.weapon() != null else h.hero.main, false)
	print("FILMPARADE %s Waffe %s Abwehr %s Parade %s" % [p.hero_cls, fg._waffe_id(), m.abwehr_name("hero"), fg.parade_liste(Vector3.ZERO)])
	print("FILMPARADE Werte %s: Parade %s, Ausweichen %s, fert %s" % [tw0, BrsKampf.parade_wert(h.b, tw0), BrsKampf.ausweich_wert(h.b), h.b.fert])
	if OS.get_environment("NUR") != "":
		quit(0)
		return
	if not Signatur.wache(kf, self, "Film Parade"):
		quit(1)
		return
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = true
		f.max_hp = 999
		f.hp = 999
	var sek := float(OS.get_environment("SEKUNDEN")) if OS.get_environment("SEKUNDEN") != "" else 30.0
	var n := 0
	var alt: Callable = m.listener
	var uhr := [0]
	m.listener = func(e: Dictionary) -> void:     # Ausgänge mit Filmzeit, zum Sichten
		if OS.get_environment("ALLE") != "":
			print("FILMLOG ", e)
		if str(e.get("target", "")) == "hero" and e.has("roll"):
			print("FILMPARADE %.1f s %s -> hero: %s %s" % [uhr[0] / 30.0, e.get("actor", ""), m.fehl_art("hero", e.get("roll"), str(e.get("cue", ""))), e.get("damage", "")])
		if alt.is_valid():
			alt.call(e)
	while n < int(sek * 30.0):
		await process_frame
		n += 1
		uhr[0] = n
		if m.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		kf.go_on()
	print("FILMPARADE fertig nach %.1f s" % (n / 30.0))
	quit(0)
