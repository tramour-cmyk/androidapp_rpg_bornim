# (10) 2b Film zur Vorlage (kein Test, in keinem Lauf): bewaffnete Gegner parieren den Fehlschlag des Helden mit der Waffe (Chef 15.12.,
# 13:48; 17.12., 10:21). Probekampf: Held KLASSE (Vorgabe FIGHTER) greift GEGNER an (Vorgabe GOBLINS); alle unsterblich. TREFFER=<0..1>
# senkt die Trefferchance des Helden (nur für den Film, damit viele Fehlschläge zu sehen sind). NUR=1 druckt die Paraden je Gegner.
# Aufruf: GEGNER=GOBLINS xvfb-run godot --path godot --rendering-method mobile --resolution 1080x2340
#   --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_parade_2b.gd   (SEKUNDEN=…, SAAT=…)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p: Variant = Probe.new()
	p.hero_cls = OS.get_environment("KLASSE") if OS.get_environment("KLASSE") != "" else "FIGHTER"
	p.merc_cls = "ROGUE"
	p.ohne_soeldner = true
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "GOBLINS"
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 7)
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("FILM2B FEHLER: kein Kampf")
		quit(1)
		return
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side != "PARTY":
			var fg: Variant = kf.figures[f.id]
			print("FILM2B %s art %s koerper %s gob %s/%s pariert %s Paraden %s" % [f.id, m.art_of(f.monster), m.koerper_of(f.monster), fg._gob_art(), fg._gob_kit(), m.gegner_pariert(f.id), fg.parade_liste(Vector3.INF)])
	if OS.get_environment("NUR") != "":
		quit(0)
		return
	if not Signatur.wache(kf, self, "Film Parade 2b"):
		quit(1)
		return
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = true
		f.max_hp = 999
		f.hp = 999
	if OS.get_environment("TREFFER") != "":
		var h: Variant = m.find("hero")
		for k: String in h.b.fert:
			if k not in ["Ausweichen", "Schild"]:
				h.b.fert[k] = float(OS.get_environment("TREFFER"))
		print("FILM2B fert ", h.b.fert)
	var sek := float(OS.get_environment("SEKUNDEN")) if OS.get_environment("SEKUNDEN") != "" else 30.0
	var n := 0
	var alt: Callable = m.listener
	var uhr := [0]
	var ziel := [""]
	var cam := [Camera3D.new()]
	cam[0].fov = 45.0
	kf.add_child(cam[0])
	m.listener = func(e: Dictionary) -> void:
		if str(e.get("actor", "")) == "hero" and e.has("roll") and e.get("roll") is Array:
			ziel[0] = str(e.get("target", ""))     # die Regel läuft in einem eigenen Faden: Kamera erst im Hauptfaden
			print("FILM2B %.1f s hero -> %s: %s %s" % [uhr[0] / 30.0, e.get("target", ""), e.get("fehl", "Treffer" if e.get("roll")[4] else "?"), e.get("damage", "")])
		if alt.is_valid():
			alt.call(e)
	while n < int(sek * 30.0):
		await process_frame
		n += 1
		uhr[0] = n
		if OS.get_environment("SEITE") != "" and kf.figures.has(ziel[0]):     # seitlich auf die Linie Held–Ziel, Hüfthöhe
			var hg: Vector3 = kf.figures["hero"].global_position
			var tg: Vector3 = kf.figures[ziel[0]].global_position
			var dl := tg - hg
			dl.y = 0.0
			var quer := Vector3(-dl.z, 0.0, dl.x).normalized() * float(OS.get_environment("SEITE"))
			var mitte := tg - dl.normalized() * 0.7     # der Schlag kommt am Ziel an: Mitte zwischen Ziel und dem Platz, an den der Held tritt
			cam[0].global_position = mitte + quer * float(OS.get_environment("ABST") if OS.get_environment("ABST") != "" else "3.5") + Vector3.UP * float(OS.get_environment("KH") if OS.get_environment("KH") != "" else "1.0")
			cam[0].look_at(mitte + Vector3.UP * float(OS.get_environment("BH") if OS.get_environment("BH") != "" else "0.9"))
			cam[0].make_current()
			kf.ui.visible = false     # die Oberfläche deckt sonst die untere Hälfte, in der die Figuren stehen
		if m.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		kf.go_on()
	print("FILM2B fertig nach %.1f s" % (n / 30.0))
	quit(0)
