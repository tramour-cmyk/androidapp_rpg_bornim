# (10) Film zur Vorlage (kein Test, in keinem Lauf; Offenbach 17.12., Chef 17:31 „192 Ja.“): alle Ausgänge sichtbar.
# Wie film_parade_2b.gd, aber die Kamera folgt jedem Angriff mit dem Helden (Held greift an oder wird angegriffen), seitlich auf die
# Linie Angreifer–Ziel, und unten im Bild steht die Zeile des Kampfberichts. Druckt je Angriff „FILM10 <s> …“ mit Ausgang, damit
# man die Abschnitte nachher schneiden kann. Alle unsterblich.
# Aufruf: GEGNER=KOBOLDS xvfb-run godot --path godot --rendering-method mobile --resolution 1080x2340
#   --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_ausgaenge_10.gd   (SEKUNDEN=…, SAAT=…, TREFFER=…, KLASSE=…)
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
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "KOBOLDS"
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 7)
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("FILM10 FEHLER: kein Kampf")
		quit(1)
		return
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side != "PARTY":
			print("FILM10 %s art %s pariert %s" % [f.id, m.art_of(f.monster), m.gegner_pariert(f.id)])
	if not Signatur.wache(kf, self, "Film Ausgänge 10"):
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
	var sek := float(OS.get_environment("SEKUNDEN")) if OS.get_environment("SEKUNDEN") != "" else 60.0
	var n := 0
	var alt: Callable = m.listener
	var uhr := [0]
	var paar := ["", ""]
	var cam := Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_WIDTH     # Hochformat: Breite fest, damit Angreifer und Ziel nebeneinander passen
	cam.fov = float(OS.get_environment("FOV") if OS.get_environment("FOV") != "" else "60")
	kf.add_child(cam)
	var schicht := CanvasLayer.new()
	schicht.layer = 100
	kf.add_child(schicht)
	var zeile := Label.new()
	zeile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	zeile.position = Vector2(40, 1560)
	zeile.size = Vector2(1000, 300)
	zeile.add_theme_font_size_override("font_size", 46)
	zeile.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	zeile.add_theme_color_override("font_outline_color", Color.BLACK)
	zeile.add_theme_constant_override("outline_size", 12)
	schicht.add_child(zeile)
	var spiegel := []     # jede Meldung in der Reihenfolge, in der kampfort.gd sie als Schlag (beat) anstellt
	var gezeigt := [0]
	var seite := [0.0]
	var paar_alt := [""]
	m.listener = func(e: Dictionary) -> void:
		spiegel.append(e)     # die Regel läuft in einem eigenen Faden und rechnet voraus: Kamera und Zeile erst, wenn das Bild den Schlag spielt
		if alt.is_valid():
			alt.call(e)
	while n < int(sek * 30.0):
		await process_frame
		n += 1
		uhr[0] = n
		var gespielt: int = spiegel.size() - kf.beats.size()     # so viele Schläge hat das Bild schon vom Stapel genommen
		while gezeigt[0] < gespielt and gezeigt[0] < spiegel.size():
			var e: Dictionary = spiegel[gezeigt[0]]
			gezeigt[0] += 1
			var a := str(e.get("actor", ""))
			var t := str(e.get("target", ""))
			if (a == "hero" or t == "hero") and e.has("roll") and e.get("roll") is Array and t != "" and a != "":
				paar[0] = a
				paar[1] = t
				var aus := "Treffer"
				if e.has("fehl"):
					aus = str(e.get("fehl"))
				elif e.get("ruestung", false):
					aus = "RUESTUNG"
				elif e.get("streif", false):
					aus = "STREIF"
				elif not bool(e.get("roll")[4]):
					aus = "?"
				print("FILM10 %.2f %s -> %s: %s | %s" % [n / 30.0, a, t, aus, str(e.get("text", ""))])
				zeile.text = "Kampfbericht: " + str(e.get("text", ""))
		if kf.figures.has(paar[0]) and kf.figures.has(paar[1]):     # seitlich auf die Linie Angreifer–Ziel, Hüfthöhe
			var hg: Vector3 = kf.figures[paar[0]].global_position
			var tg: Vector3 = kf.figures[paar[1]].global_position
			var dl := tg - hg
			dl.y = 0.0
			if dl.length() > 0.01:
				var mitte := (hg + tg) * 0.5
				var abst := float(OS.get_environment("ABST") if OS.get_environment("ABST") != "" else "3.5")
				var quer := Vector3(-dl.z, 0.0, dl.x).normalized()
				if seite[0] == 0.0 or paar_alt[0] != paar[0] + paar[1]:     # die Seite, auf der keine dritte Figur vor der Linse steht (je Angriff einmal)
					paar_alt[0] = paar[0] + paar[1]
					var frei := [INF, INF]
					for i in 2:
						var c := mitte + quer * abst * (1.0 if i == 0 else -1.0)
						for id: Variant in kf.figures:
							if id == paar[0] or id == paar[1]:
								continue
							var fp: Vector3 = kf.figures[id].global_position
							fp.y = 0.0
							var pt := Geometry3D.get_closest_point_to_segment(fp, Vector3(c.x, 0, c.z), Vector3(mitte.x, 0, mitte.z))
							frei[i] = minf(frei[i], fp.distance_to(pt))
					seite[0] = 1.0 if frei[0] >= frei[1] else -1.0
				cam.global_position = mitte + quer * seite[0] * abst + Vector3.UP * float(OS.get_environment("KH") if OS.get_environment("KH") != "" else "1.6")
				cam.look_at(mitte + Vector3.UP * float(OS.get_environment("BH") if OS.get_environment("BH") != "" else "0.7"))
				cam.make_current()
			kf.ui.visible = false     # die Oberfläche deckt sonst die untere Hälfte, in der die Figuren stehen
		if m.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		kf.go_on()
	print("FILM10 fertig nach %.1f s" % (n / 30.0))
	quit(0)
