# Haltungsbogen im Kampf, Weg A (Chef 27.12., Daumen hoch auf „Daumen hoch heißt A“; Bello 27.12., 23:21): der Bogen bleibt, wo er
# ist; die Namen unter den vier Zeichen werden zuletzt gezeichnet und liegen über dem Rand des Nachbarkreises, sodass jedes Wort ganz
# zu lesen ist (vorher deckte der nächste Kreis das Ende des Namens darüber zu: bei „Gegenschlag“ fehlte das g, bei großer Schrift mehr).
# Probekampf wie kampf_lesbar (Wachsoldat und Heiler gegen zwei Wölfe), der Held am Zug, der Bogen offen; je Schrift 1,0 und 1,3:
#   die vier Namen stehen; mindestens ein Name reicht in den Kreis eines Nachbarn (sonst prüfte der Test nichts);
#   alle Namen kommen in der Zeichenfolge nach allen Kreisen; kein Name liegt auf einem anderen.
# Zeilen „BOGENNAMEN …“, Exit 1 bei Fehler. BILDER=<Ordner>: mit Fenster je Schrift ein Bild.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/haltungsbogen_namen.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")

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
	for schrift: float in [1.0, 1.3]:
		Stil.schriftfaktor = schrift
		Stil.SP = AktionsKnopf.DP * 1.04 * schrift
		kb.offen = true
		for i in 10:
			kf.ui.overlay.queue_redraw()
			await process_frame
		var kreise: Dictionary = kb.symbol_rects
		_pruef(kreise.size() == 4, "Schrift %.1f: vier Zeichen im Bogen (%d)" % [schrift, kreise.size()])
		var namen: Variant = kb.get("name_rects")
		var folge: Variant = kb.get("menue_folge")
		if not namen is Dictionary or not folge is Array:
			_pruef(false, "Schrift %.1f: Platz der Namen und Zeichenfolge des Bogens fehlen (kerbbild.gd name_rects, menue_folge)" % schrift)
			continue
		_pruef((namen as Dictionary).size() == 4, "Schrift %.1f: vier Namen am Bogen (%d)" % [schrift, (namen as Dictionary).size()])
		# reicht ein Name in den Kreis eines Nachbarn (Kreis mit 24 dp um die Mitte des Zeichens, wie gezeichnet)?
		var beruehrt: Array = []
		for art: String in namen:
			var r: Rect2 = namen[art]
			for andere: String in kreise:
				if andere == art: continue
				var c: Vector2 = (kreise[andere] as Rect2).get_center()
				var nah := Vector2(clampf(c.x, r.position.x, r.end.x), clampf(c.y, r.position.y, r.end.y))
				if nah.distance_to(c) < 24.0 * dp: beruehrt.append("%s in %s" % [art, andere])
		_pruef(not beruehrt.is_empty(), "Schrift %.1f: kein Name reicht in einen Nachbarkreis, der Test prüft nichts" % schrift)
		var letzter_kreis := -1
		var erster_name := (folge as Array).size()
		for i in (folge as Array).size():
			if String(folge[i]).begins_with("kreis:"): letzter_kreis = i
			elif String(folge[i]).begins_with("name:"): erster_name = mini(erster_name, i)
		_pruef(letzter_kreis >= 0 and erster_name > letzter_kreis, "Schrift %.1f: die Namen werden nach allen Kreisen gezeichnet (Folge %s; berührt: %s)" % [schrift, folge, beruehrt])
		var arten: Array = (namen as Dictionary).keys()
		for i in arten.size():
			for j in range(i + 1, arten.size()):
				_pruef(not (namen[arten[i]] as Rect2).intersects(namen[arten[j]]), "Schrift %.1f: die Namen %s und %s liegen aufeinander" % [schrift, arten[i], arten[j]])
		print("AUSKUNFT Schrift %.1f: berührt %s" % [schrift, beruehrt])
		var dir := OS.get_environment("BILDER")
		if dir != "" and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/bogen_schrift_%.1f.png" % [dir, schrift])
	_ende()
