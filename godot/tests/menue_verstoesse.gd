extends SceneTree
# Klare Verstöße gegen docs/DESIGN-STIL.md in den Menüs (Bello 27.12., 17:24; Prüfung C:\Bornim\ergebnisse\menue_seiten\pruefung-27-12.md):
# (7) Spielstände: die Zeile „Kapitel … · Ziel“ steht gerade (schräg nur für erzählten Text, L:206; Chef 27.12. über Bello: Kursives
#     liest er schlecht) und nicht in GOLD (L:212: GOLD für Titel, Nebenwahl, Raute; kleine Angaben in ANGABE).
# (5) Einstellungen im Hauptmenü: die Grafik-Wahl ist eine antippbare Zeile (L:181: ganze Breite, 48 dp, Zeichen links, „›“ rechts,
#     gedrückt dunkel), unter jeder Zwischenüberschrift 10 dp, zwischen den Abschnitten eine schlichte Linie (L:183), Antippen wechselt, Gedrückthalten erklärt im Erklärkasten wie im Menü „System“; kein Knopf mit Rahmen (L:190 „Kein Rahmen“), der Absatz steht nicht mehr auf der Seite (L:164 „Erklärung nur,
#     wenn der Spieler sie aufruft“).
# (U) Umbrüche (Chef 27.12., 👍 Telegram 454514279): in den Spielständen steht „Heldenstufe n“ in einer eigenen Zeile ohne
#     hängenden Trennpunkt, Datum und Uhrzeit von „Gespeichert“ bleiben zusammen; in „Über das Spiel“ steht die Netzadresse ganz in
#     einer eigenen Zeile. Geprüft bei großer Handyschrift (1,3).
# (R) Rollhinweis (Chef 27.12., 👍 Telegram 454514280): rollt eine Menüseite weiter, steht unten über der Linie ein kleiner goldener
#     Winkel nach unten; am Ende und bei kurzem Inhalt nicht.
# Ohne Bild. Aufruf: im Ordner godot mit -s res://tests/menue_verstoesse.gd -> „MENUEVERSTOESSE n Fehler“

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void:
	_lauf.call_deferred()

func _schraeg(l: Label) -> bool:
	var f := l.get_theme_font("font") as FontVariation
	return f != null and f.variation_transform != Transform2D.IDENTITY

func _zielzeile() -> void:
	var z := Zustand.new()
	z.name = "Thora"
	var hw := BrsHeld.fuer_spiel("Thora", "Zwerg", "Klosterschüler", z.neue_uid)
	var alt_platz: int = Spielstand.platz
	Spielstand.platz = 4
	Spielstand.speichere(z, hw, {"karte": "village", "x": 4, "y": 6, "blick": "UP"})
	var s := Spielstaende.new()
	root.add_child(s)
	for i in 3: await process_frame
	var ziel: Array = s.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text.begins_with("Kapitel "))
	pruefe(not ziel.is_empty(), "(7) Spielstände: Zeile „Kapitel … · Ziel“ nicht gefunden")
	for l: Label in ziel:
		pruefe(not _schraeg(l), "(7) Zielzeile steht schräg: „%s“" % l.text.substr(0, 30))
		pruefe(l.get_theme_color("font_color") != Stil.GOLD, "(7) Zielzeile steht in GOLD (L:212)")
		pruefe(l.get_theme_color("font_color") == Spielstaende.ANGABE, "(7) Zielzeile nicht in der Farbe der kleinen Angaben")
	s.queue_free()
	Spielstand.loesche(4)
	Spielstand.platz = alt_platz
	await process_frame

func _labels(n: Node) -> Array:
	return n.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree())

func _grafik_zeile() -> void:
	Hauptmenue.vorspann_gezeigt = true
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	for i in 5: await process_frame
	hm.einstellungen()
	for i in 3: await process_frame
	var satz: String = Menue.GRAFIK_SATZ[0]
	var wert := Grafik.name_wahl(true)
	pruefe(_labels(hm).filter(func(l: Label) -> bool: return l.text.replace("\u00a0", " ") == satz.replace("\u00a0", " ")).is_empty(), "(5) der Absatz zur Grafik steht auf der Seite")
	var gerahmt: Array = hm.find_children("*", "Button", true, false).filter(func(b: Button) -> bool:
		var sb := b.get_theme_stylebox("normal") as StyleBoxFlat
		return b.is_visible_in_tree() and b.text == wert.to_upper() and sb != null and sb.border_width_top > 0)
	pruefe(gerahmt.is_empty(), "(5) Knopf „%s“ mit Rahmen" % wert.to_upper())
	# Abstand und Trennlinien (L:183 „Abstand zwischen den Teilen 10 dp“, Zwischenüberschriften „durch eine schlichte Linie getrennt“):
	# unter jeder Zwischenüberschrift 10 dp bis zum nächsten Teil, vor jeder außer der ersten eine Linie mit je 10 dp davor und danach
	var dp_: float = AktionsKnopf.DP
	var koepfe: Array = _labels(hm).filter(func(l: Label) -> bool: return l.text in ["LAUTSTÄRKE", "HELLIGKEIT", "GRAFIK"])
	pruefe(koepfe.size() >= 2, "(5) Zwischenüberschriften der Einstellungen nicht gefunden (%d)" % koepfe.size())
	for kopf: Label in koepfe:
		var teile: Array = kopf.get_parent().get_children().filter(func(c: Node) -> bool: return c is Control and (c as Control).visible)
		var i := teile.find(kopf)
		var danach: Control = null
		for j in range(i + 1, teile.size()):
			if (teile[j] as Control).size.y > 0.0 and not (teile[j].get_class() == "Control" and teile[j].get_child_count() == 0):
				danach = teile[j]
				break
		if danach != null:
			var frei := danach.global_position.y - (kopf.global_position.y + kopf.size.y)
			pruefe(frei >= 10 * dp_ - 0.5, "(5) „%s“ klebt am nächsten Teil: %.1f dp statt 10" % [kopf.text, frei / dp_])
		if i > 0:
			var linien: Array = teile.slice(0, i).filter(func(c: Node) -> bool: return c is ColorRect and (c as ColorRect).color == Stil.RIM)
			var davor: Array = teile.slice(0, i).filter(func(c: Node) -> bool: return c is Label and (c as Label).text in ["LAUTSTÄRKE", "HELLIGKEIT", "GRAFIK"])
			pruefe(linien.size() == davor.size(), "(5) vor „%s“ fehlt die schlichte Linie (%d Linien, %d Überschriften davor)" % [kopf.text, linien.size(), davor.size()])
			if linien.size() == davor.size() and not linien.is_empty():
				var li: Control = linien[-1]
				var k := teile.find(li)
				var oben: Control = null
				for j in range(k - 1, -1, -1):
					if not (teile[j].get_class() == "Control" and teile[j].get_child_count() == 0):
						oben = teile[j]
						break
				pruefe(kopf.global_position.y - (li.global_position.y + li.size.y) >= 10 * dp_ - 0.5, "(5) unter der Linie vor „%s“ weniger als 10 dp" % kopf.text)
				if oben != null: pruefe(li.global_position.y - (oben.global_position.y + oben.size.y) >= 10 * dp_ - 0.5, "(5) über der Linie vor „%s“ weniger als 10 dp" % kopf.text)
	var zeile := hm.find_child("GrafikZeile", true, false) as Control
	pruefe(zeile != null, "(5) die antippbare Grafik-Zeile fehlt")
	if zeile != null:
		var dp: float = AktionsKnopf.DP
		var eltern := zeile.get_parent() as Control
		pruefe(zeile.size.y >= 48 * dp - 0.5, "(5) Zeile niedriger als 48 dp: %.1f dp" % (zeile.size.y / dp))
		pruefe(absf(zeile.size.x - eltern.size.x) < 1.0, "(5) Zeile nicht über die ganze Breite: %.0f von %.0f" % [zeile.size.x, eltern.size.x])
		var wahl := zeile.find_child("Wahl", true, false) as Label
		pruefe(wahl != null and wahl.text == wert and wahl.get_theme_color("font_color") == Stil.BRIGHT, "(5) die Zeile zeigt die Wahl nicht hell")
		var inhalt := zeile.get_child(0)
		pruefe(inhalt.get_child_count() == 3 and inhalt.get_child(0).get_signal_connection_list("draw").size() == 1, "(5) Zeichen links, Wahl, „›“ rechts erwartet")
		var mitte := zeile.size / 2
		var maus := func(gedrueckt: bool) -> void:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = gedrueckt
			e.position = mitte
			e.global_position = zeile.global_position + mitte
			zeile.gui_input.emit(e)
		# Gedrückthalten erklärt und wechselt nicht
		maus.call(true)
		pruefe((zeile.get_theme_stylebox("panel") as StyleBoxFlat) != null, "(5) gedrückt wird die Zeile nicht dunkel")
		await create_timer(Zeichenknopf.HALTEN + 0.2).timeout
		pruefe(not _labels(hm).filter(func(l: Label) -> bool: return l.text.replace("\u00a0", " ") == satz.replace("\u00a0", " ")).is_empty(), "(5) Gedrückthalten zeigt den Satz nicht")
		maus.call(false)
		for i in 2: await process_frame
		pruefe(Grafik.name_wahl(true) == wert, "(5) das Loslassen nach dem Halten wechselt die Wahl")
		# die Erklärung verdeckt den Rückweg nicht (Chef 23.12., Mangel 1 im Spielmenü; hier dieselbe Regel)
		var zurueck: Array = hm.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree() and l.text == Sprache.u("back").to_upper())
		var kasten: Array = hm.find_children("Schatten", "TextureRect", true, false)
		pruefe(zurueck.size() == 1 and kasten.size() == 1, "(5) Rückweg oder Erklärkasten nicht gefunden (%d, %d)" % [zurueck.size(), kasten.size()])
		if zurueck.size() == 1 and kasten.size() == 1:
			var kr: Rect2 = (kasten[0].get_parent() as Control).get_global_rect()
			pruefe(not kr.intersects((zurueck[0] as Control).get_global_rect()), "(5) die Erklärung verdeckt „‹ ZURÜCK“")
		# Antippen wechselt und schließt die Erklärung
		maus.call(true)
		maus.call(false)
		for i in 3: await process_frame
		var danach := Grafik.name_wahl(true)
		pruefe(danach != wert, "(5) Antippen wechselt die Wahl nicht")
		pruefe(wahl != null and wahl.text == danach, "(5) nach dem Antippen zeigt die Zeile die neue Wahl „%s“ nicht" % danach)
		pruefe(_labels(hm).filter(func(l: Label) -> bool: return l.text.replace("\u00a0", " ") == satz.replace("\u00a0", " ")).is_empty(), "(5) nach dem Antippen steht die Erklärung noch")
		while Grafik.name_wahl(true) != wert: Grafik.weiter(self)     # zurück auf die Wahl von vorher
	hm.queue_free()
	await process_frame

func _umbrueche() -> void:
	var f_alt: float = Stil.schriftfaktor
	var sp_alt: float = Stil.SP
	Stil.schriftfaktor = 1.3
	Stil.SP = AktionsKnopf.DP * 1.04 * 1.3
	var z := Zustand.new()
	z.name = "Falk"
	var hw := BrsHeld.fuer_spiel("Falk", "Mensch", BrsHeld.WANDERER, z.neue_uid)
	var alt_platz: int = Spielstand.platz
	Spielstand.platz = 4
	Spielstand.speichere(z, hw, {"karte": "village", "x": 4, "y": 6, "blick": "UP"})
	var s := Spielstaende.new()
	root.add_child(s)
	for i in 3: await process_frame
	var texte: Array = _labels(s).map(func(l: Label) -> String: return l.text)
	pruefe(texte.has(ErschaffungBrs.heldenstufe(hw.stufe)), "(U) „%s“ steht nicht in einer eigenen Zeile" % ErschaffungBrs.heldenstufe(hw.stufe))
	pruefe(texte.filter(func(t: String) -> bool: return t.replace("\u00a0", " ").contains("· Heldenstufe")).is_empty(), "(U) „· Heldenstufe“ hängt noch an Volk und Herkunft")
	pruefe(texte.filter(func(t: String) -> bool: return t.strip_edges().ends_with("·")).is_empty(), "(U) eine Zeile endet auf dem Trennpunkt")
	var gesp: Array = texte.filter(func(t: String) -> bool: return t.begins_with("Gespeichert"))
	pruefe(gesp.size() == 1, "(U) Zeile „Gespeichert“ nicht gefunden (%d)" % gesp.size())
	for t: String in gesp:
		var teile := t.split(",")
		pruefe(teile.size() == 2 and teile[1].begins_with("\u00a0") and not teile[1].substr(1).contains(" "), "(U) Datum und Uhrzeit sind nicht fest verbunden: „%s“" % t)
	s.queue_free()
	Spielstand.loesche(4)
	Spielstand.platz = alt_platz
	Hauptmenue.vorspann_gezeigt = true
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	for i in 5: await process_frame
	hm.ueber()
	for i in 3: await process_frame
	var adr: Array = _labels(hm).filter(func(l: Label) -> bool: return l.text.contains("godotengine.org/license"))
	pruefe(adr.size() == 1, "(U) Netzadresse nicht gefunden (%d)" % adr.size())
	for l: Label in adr:
		pruefe(l.text.strip_edges() == "godotengine.org/license", "(U) die Netzadresse steht nicht in einer eigenen Zeile: „%s“" % l.text)
		pruefe(l.get_line_count() == 1, "(U) die Netzadresse bricht um (%d Zeilen)" % l.get_line_count())
	hm.queue_free()
	Stil.schriftfaktor = f_alt
	Stil.SP = sp_alt
	await process_frame

func _rollhinweis() -> void:
	# der gemeinsame Aufbau aller Schirme (Spielstaende.folge_inhalt): langer Inhalt in kleinem Rahmen
	var rahmen := Control.new()
	rahmen.size = Vector2(300, 240)
	root.add_child(rahmen)
	var spalte := VBoxContainer.new()
	spalte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rahmen.add_child(spalte)
	var rolle := ScrollContainer.new()
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolle.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	spalte.add_child(rolle)
	var innen := VBoxContainer.new()
	innen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolle.add_child(innen)
	for i in 30: innen.add_child(Stil.txt("Zeile %d" % i, 14))
	Spielstaende.folge_inhalt(spalte, rolle, innen)
	for i in 5: await process_frame
	var w := rolle.find_child("Rollhinweis", false, false) as Control
	pruefe(w != null, "(R) der Rollhinweis fehlt am gemeinsamen Aufbau der Schirme")
	if w != null:
		pruefe(w.is_visible_in_tree(), "(R) langer Inhalt, oben: der Winkel ist nicht zu sehen")
		var r := w.get_global_rect()
		var q := rolle.get_global_rect()
		pruefe(absf(r.end.y - q.end.y) < 1.0 and r.position.y >= q.position.y and absf(r.get_center().x - q.get_center().x) < 1.0, "(R) der Winkel steht nicht unten mittig im Rollbereich: %s in %s" % [r, q])
		# Fund 27.12. (Bello 20:38, Reiter „System“): bei gestauchtem Fenster rundet der Ausschnitt des Rollbereichs nach außen, unter dem
		# Band blieb eine Pixelzeile der angeschnittenen Beschriftung stehen. Das Schwarz reicht darum über den unteren Rand hinaus.
		var schwarz: Rect2 = w.flaeche() if w.has_method("flaeche") else Rect2(Vector2.ZERO, w.size)
		pruefe(w.global_position.y + schwarz.end.y > rolle.global_position.y + rolle.size.y + 0.5, "(R) das Schwarz des Bands endet am unteren Rand des Rollbereichs (%.1f, Rand %.1f), darunter bleibt beim Stauchen eine Pixelzeile stehen" % [w.global_position.y + schwarz.end.y, rolle.global_position.y + rolle.size.y])
		pruefe(not w.top_level, "(R) der Winkel liegt als eigene Ebene über allem (stünde über jeder Seite, die darüber aufgeht)")
		# keine Zeile ist angeschnitten: jede sichtbare Zeile endet über dem Band oder liegt ganz darunter
		for l: Label in innen.get_children():
			var lr := l.get_global_rect()
			pruefe(lr.end.y <= r.position.y + 0.5 or lr.position.y >= r.position.y - 0.5, "(R) „%s“ ist vom Band angeschnitten" % l.text)
		rolle.scroll_vertical = int(rolle.get_v_scroll_bar().max_value)
		for i in 3: await process_frame
		pruefe(not w.is_visible_in_tree(), "(R) am Ende des Inhalts steht der Winkel noch")
		rolle.scroll_vertical = 0
		for c in innen.get_children().slice(2): c.queue_free()
		for i in 5: await process_frame
		pruefe(not w.is_visible_in_tree(), "(R) kurzer Inhalt: der Winkel steht trotzdem")
	rahmen.queue_free()
	# Gegenprüfung Gemini 27.12. (Bello 19:19): wird der Hinweis vor dem Inhalt angehängt (Erschaffung, Menue._rollend, Kapitelschirm,
	# Laden), lag er als erstes Kind hinter dem Inhalt und der gerollte Inhalt malte über Band und Winkel. Er liegt immer zuletzt.
	var r2 := ScrollContainer.new()
	r2.size = Vector2(300, 240)
	r2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r2.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root.add_child(r2)
	Spielstaende.rollhinweis(r2)
	var i2 := VBoxContainer.new()
	i2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r2.add_child(i2)
	for i in 30: i2.add_child(Stil.txt("Zeile %d" % i, 14))
	for i in 5: await process_frame
	var w2 := r2.find_child("Rollhinweis", false, false) as Control
	pruefe(w2 != null and w2.is_visible_in_tree(), "(R) Hinweis vor dem Inhalt angehängt: der Winkel ist nicht zu sehen")
	if w2 != null: pruefe(w2.get_index() > i2.get_index(), "(R) Hinweis vor dem Inhalt angehängt: er liegt hinter dem Inhalt (Platz %d, Inhalt %d), der Inhalt malt darüber" % [w2.get_index(), i2.get_index()])
	r2.queue_free()
	# die Seiten des Hauptmenüs tragen ihn
	Hauptmenue.vorspann_gezeigt = true
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	for i in 5: await process_frame
	hm.ueber()
	for i in 3: await process_frame
	pruefe(not hm.find_children("Rollhinweis", "Control", true, false).is_empty(), "(R) „Über das Spiel“ hat keinen Rollhinweis")
	hm.queue_free()
	await process_frame
	# die Erschaffung hängt ihn vor dem Inhalt an: auch dort liegt er über dem Inhalt
	var e := ErschaffungBrs.new()
	root.add_child(e)
	for i in 8: await process_frame
	var we := e.rolle.find_child("Rollhinweis", false, false) as Control
	pruefe(we != null, "(R) die Erschaffung hat keinen Rollhinweis")
	if we != null: pruefe(we.get_index() == e.rolle.get_child_count() - 1, "(R) Erschaffung: der Hinweis liegt hinter dem Inhalt (Platz %d von %d)" % [we.get_index(), e.rolle.get_child_count()])
	e.queue_free()
	await process_frame

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	await _zielzeile()
	await _grafik_zeile()
	await _umbrueche()
	await _rollhinweis()
	print("MENUEVERSTOESSE %d Fehler" % fehler)
	quit(1 if fehler else 0)
