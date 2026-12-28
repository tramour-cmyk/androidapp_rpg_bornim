# Haltungsbogen im Kampf, Weg A (Chef 27.12., Daumen hoch auf „Daumen hoch heißt A“; Bello 27.12., 23:21): der Bogen bleibt, wo er
# ist; die Namen unter den vier Zeichen werden zuletzt gezeichnet und liegen über dem Rand des Nachbarkreises, sodass jedes Wort ganz
# zu lesen ist (vorher deckte der nächste Kreis das Ende des Namens darüber zu: bei „Gegenschlag“ fehlte das g, bei großer Schrift mehr).
# Probekampf wie kampf_lesbar (Wachsoldat und Heiler gegen zwei Wölfe), der Held am Zug, der Bogen offen; je Lage:
#   die vier Namen stehen; alle Namen kommen in der Zeichenfolge nach allen Kreisen; kein Name liegt auf einem anderen;
#   kein Namenskasten berührt das Zeichen im Kreis eines Nachbarn (Bello 28.12., 00:50, Gegenprüfung Gemini: bei Schrift 1,3 deckte
#   „Gegenschlag“ das Schild der Wehr oben zu). Je Bogen rechts und links, deutsch und englisch, Schrift 1,0, 1,3 und 2,0 (so weit
#   reicht die Schrift des Handys, stil.gd), der Held in der Mitte, am oberen und am unteren Rand des freien Bilds (Runde 2,
#   Bello 28.12., 01:50): Kreise, Namen und Ziffern der Schlagfolge bleiben im freien Bild, die Abstände im Bogen bleiben.
#   Über dem Deckel aus den Daten (1,33) wächst der Bogen nicht weiter (Chef 28.12., Daumen 454514297, Weg A).
# Zeilen „BOGENNAMEN …“, Exit 1 bei Fehler. BILDER=<Ordner>: mit Fenster je Lage ein Bild.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/haltungsbogen_namen.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Kerbe = preload("res://regeln/kerbe.gd")

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)


func _warte(bilder: int) -> void:
	for i in bilder:
		await process_frame


func _ende() -> void:
	print("BOGENNAMEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


func _lauf() -> void:
	root.size = Vector2i(1080, 2340)
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	seed(7)
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLF2"
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	var kf: Variant = p.fight
	if kf == null:
		_pruef(false, "kein Kampf")
		_ende()
		return
	while kf.verhuellt:
		await process_frame
	var kb: Variant = kf.ui.kerbe
	var f: Variant = null
	for i in 30 * 60:
		await process_frame
		f = kb.waehlender() if kb != null else null
		if f != null:
			break
	if f == null:
		_pruef(false, "der Held kommt nicht an die Wahl")
		_ende()
		return
	await _warte(30)
	kf.ui.tip_schliessen()
	var dp: float = kf.ui.dp
	var fig: Variant = kf.figures[f.id]
	var ort: Vector3 = fig.position
	var abstand := {}     # Seite, Sprache, Schrift -> Abstände der Kreise in der Lage „mitte“
	for links: bool in [false, true]:
		for rand: String in ["mitte", "oben", "unten"]:
			# nur die Figur im Bild verschoben, die Ebene bleibt: Bogen links heißt, der Held steht rechts der Bildmitte;
			# oben und unten heißt, er steht so nah am Rand des freien Bilds, wie es geht
			fig.position = _platz(kf, ort, links, rand)
			await _zeichne(kf, kb)
			var seite := "links" if links else "rechts"
			if _links(kb, f) != links:
				_pruef(false, "%s %s: der Bogen kommt nicht auf diese Seite des Helden" % [seite, rand])
				continue
			for sprache: int in [0, 1]:
				kf.ui.lang = sprache
				for schrift: float in [1.0, 1.3, 2.0]:
					Stil.schriftfaktor = schrift
					Stil.SP = AktionsKnopf.DP * 1.04 * schrift
					await _zeichne(kf, kb)
					var lage := "%s %s %s Schrift %.1f" % [seite, rand, ["de", "en"][sprache], schrift]
					_pruef(_links(kb, f) == links, "%s: der Bogen steht auf der falschen Seite" % lage)
					_lage(kf, kb, dp, lage)
					# die Abstände im Bogen bleiben am Rand dieselben wie in der Mitte (der Bogen rückt als Ganzes)
					var ab: Array = _abstaende(kb)
					var k := "%s %d %.1f" % [seite, sprache, schrift]
					if rand == "mitte":
						abstand[k] = ab
					elif abstand.has(k):
						var gleich: bool = ab.size() == (abstand[k] as Array).size()
						for n in ab.size():
							gleich = gleich and (ab[n] as Vector2).distance_to(abstand[k][n]) < 0.5
						_pruef(gleich, "%s: die Abstände der Kreise sind andere als in der Mitte (%s statt %s)" % [lage, ab, abstand[k]])
					var dir := OS.get_environment("BILDER")
					if dir != "" and DisplayServer.get_name() != "headless":
						await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_png("%s/bogen_%s.png" % [dir, lage.replace(" Schrift ", "_").replace(" ", "_")])
	# Chef 28.12., Daumen 454514297, Weg A („Den Bogen nur bis 1,3-fach wachsen lassen, darüber wächst nur noch die Schrift der
	# Namen.“): bei Schrift 2,0 stehen die Kreise genau wie bei 1,3, der Bogen deckt nicht mehr vom Bild zu
	# Der Deckel steht in werte.json „kerbe“ „bogen_schrift_bis“ (1,33 nach Bello 28.12., 10:37: bei 1,3 deckt bei Schrift 2,0 ein
	# Name das Zeichen der Wehr zu): die Kreise stehen bei 2,0 so weit auseinander wie bei 1,3 mal Deckel durch 1,3
	var deckel: float = float(Kerbe.w().get("bogen_schrift_bis", 0.0))
	_pruef(deckel >= 1.3 and deckel < 1.4, "der Deckel des Bogens steht in den Daten, bei 1,3 oder knapp darüber (%.2f)" % deckel)
	for seite: String in ["rechts", "links"]:
		for sprache: int in [0, 1]:
			var bis: Variant = abstand.get("%s %d %.1f" % [seite, sprache, 1.3])
			var gross: Variant = abstand.get("%s %d %.1f" % [seite, sprache, 2.0])
			var gleich: bool = bis is Array and gross is Array and (bis as Array).size() == (gross as Array).size()
			if gleich:
				for n in (bis as Array).size():
					gleich = gleich and ((bis[n] as Vector2) * deckel / 1.3).distance_to(gross[n]) < 1.0
			_pruef(gleich, "%s %s: bei Schrift 2,0 ist der Bogen weiter, als der Deckel %.2f erlaubt (%s; bei 1,3: %s)" % [seite, ["de", "en"][sprache], deckel, gross, bis])
	fig.position = ort
	_ende()


func _zeichne(kf: Variant, kb: Variant) -> void:
	kb.offen = true
	for i in 10:
		kf.ui.overlay.queue_redraw()
		await process_frame


## steht der Bogen links vom Helden (der Kreis der Wehr liegt links von der Mitte des Helden)?
func _links(kb: Variant, f: Variant) -> bool:
	var wehr: Variant = kb.symbol_rects.get("wehr")
	return wehr != null and (wehr as Rect2).get_center().x < (kb._mitte_mass(f)[0] as Vector2).x


func _lage(kf: Variant, kb: Variant, dp: float, lage: String) -> void:
	var kreise: Dictionary = kb.symbol_rects
	_pruef(kreise.size() == 4, "%s: vier Zeichen im Bogen (%d)" % [lage, kreise.size()])
	var namen: Variant = kb.get("name_rects")
	var folge: Variant = kb.get("menue_folge")
	var zeichen: Variant = kb.get("zeichen_rects")
	if not namen is Dictionary or not folge is Array:
		_pruef(false, "%s: Platz der Namen und Zeichenfolge des Bogens fehlen (kerbbild.gd name_rects, menue_folge)" % lage)
		return
	_pruef((namen as Dictionary).size() == 4, "%s: vier Namen am Bogen (%d)" % [lage, (namen as Dictionary).size()])
	# reicht ein Name in den Kreis eines Nachbarn (Kreis mit 24 dp um die Mitte des Zeichens, wie gezeichnet)?
	var beruehrt: Array = []
	for art: String in namen:
		var r: Rect2 = namen[art]
		for andere: String in kreise:
			if andere == art: continue
			var c: Vector2 = (kreise[andere] as Rect2).get_center()
			var nah := Vector2(clampf(c.x, r.position.x, r.end.x), clampf(c.y, r.position.y, r.end.y))
			if nah.distance_to(c) < 24.0 * dp: beruehrt.append("%s in %s" % [art, andere])
	var letzter_kreis := -1
	var erster_name := (folge as Array).size()
	for i in (folge as Array).size():
		if String(folge[i]).begins_with("kreis:"): letzter_kreis = i
		elif String(folge[i]).begins_with("name:"): erster_name = mini(erster_name, i)
	_pruef(letzter_kreis >= 0 and erster_name > letzter_kreis, "%s: die Namen werden nach allen Kreisen gezeichnet (Folge %s; berührt: %s)" % [lage, folge, beruehrt])
	var arten: Array = (namen as Dictionary).keys()
	for i in arten.size():
		for j in range(i + 1, arten.size()):
			_pruef(not (namen[arten[i]] as Rect2).intersects(namen[arten[j]]), "%s: die Namen %s und %s liegen aufeinander" % [lage, arten[i], arten[j]])
	# Bello 28.12., 00:50 (Gegenprüfung Gemini): kein Namenskasten berührt das Zeichen im Kreis eines Nachbarn
	if not zeichen is Dictionary or (zeichen as Dictionary).size() != 4:
		_pruef(false, "%s: Platz der Zeichen in den Kreisen fehlt (kerbbild.gd zeichen_rects)" % lage)
	else:
		for art: String in namen:
			for andere: String in zeichen:
				if andere == art: continue
				var schnitt: Rect2 = (namen[art] as Rect2).intersection(zeichen[andere])
				_pruef(not schnitt.has_area(), "%s: der Name %s deckt das Zeichen %s zu (%.1f × %.1f px)" % [lage, art, andere, schnitt.size.x, schnitt.size.y])
	# die Ziffern der Schlagfolge am Kopf des Helden liegen auf keinem Namen (mit dem weiteren Bogen bei großer Schrift fiel
	# „1 2 4“ auf „Gegenschlag“)
	for zr: Rect2 in kb.ziffer_rects:
		for art: String in namen:
			_pruef(not zr.intersects(namen[art]), "%s: eine Ziffer der Schlagfolge liegt auf dem Namen %s" % [lage, art])
	# Bello 28.12., 01:50 (Gegenprüfung Gemini, Runde 2): Kreise, Namen und Ziffern bleiben im freien Bild, unter der Leiste der
	# Züge und über dem Feld; keine Ziffer liegt auf einem Kreis
	var frei: Rect2 = _frei(kf).grow(0.5)
	for art: String in kreise:
		var c: Vector2 = (kreise[art] as Rect2).get_center()
		_pruef(frei.encloses(Rect2(c - Vector2(24, 24) * dp, Vector2(48, 48) * dp)), "%s: der Kreis %s liegt nicht ganz im freien Bild (Mitte %s, frei %s)" % [lage, art, c, frei])
	for art: String in namen:
		_pruef(frei.encloses(namen[art]), "%s: der Name %s liegt nicht ganz im freien Bild (%s, frei %s)" % [lage, art, namen[art], frei])
	for zr: Rect2 in kb.ziffer_rects:
		_pruef(frei.encloses(zr), "%s: eine Ziffer der Schlagfolge liegt nicht ganz im freien Bild (%s, frei %s)" % [lage, zr, frei])
		for art: String in kreise:
			_pruef(not zr.intersects(kreise[art]), "%s: eine Ziffer der Schlagfolge liegt auf dem Kreis %s" % [lage, art])
	var mitten: Array = []
	for art: String in kreise:
		mitten.append((kreise[art] as Rect2).get_center().round())
	print("AUSKUNFT %s: Kreise %s; Name über dem Rand von %s" % [lage, mitten, beruehrt])


## das freie Bild: unter der Leiste der Züge, über dem Feld
func _frei(kf: Variant) -> Rect2:
	var vs: Vector2 = root.get_visible_rect().size
	var oben: float = kf.ui.oben_frei()
	return Rect2(0, oben, vs.x, vs.y - kf.ui.panel_height() - oben)


## ein Platz für die Figur des Helden im Bild: auf der Seite (links: rechts der Bildmitte) und am Rand („oben“, „unten“; „mitte“: seine Höhe)
func _platz(kf: Variant, ort: Vector3, links: bool, rand: String) -> Vector3:
	var frei: Rect2 = _frei(kf)
	var dp: float = kf.ui.dp
	var bester := ort
	var wert := INF
	for ix in range(-16, 17):
		for iz in range(-24, 25):
			var q := ort + Vector3(ix * 0.25, 0, iz * 0.25)
			var p: Vector2 = kf.ui.kampfort.screen_of(q)
			var x: float = p.x / frei.size.x
			if (links and (x < 0.6 or x > 0.75)) or (not links and (x < 0.25 or x > 0.4)):
				continue
			if p.y < frei.position.y + 60 * dp or p.y > frei.end.y - 10 * dp:
				continue
			var w: float = absf(p.y - kf.ui.kampfort.screen_of(ort).y) if rand == "mitte" else (p.y if rand == "oben" else -p.y)
			if w < wert:
				wert = w
				bester = q
	return bester


## die Abstände der vier Kreise zum obersten
func _abstaende(kb: Variant) -> Array:
	var aus: Array = []
	var erster: Variant = null
	for art: String in kb.symbol_rects:
		var c: Vector2 = (kb.symbol_rects[art] as Rect2).get_center()
		if erster == null:
			erster = c
		aus.append(c - (erster as Vector2))
	return aus
