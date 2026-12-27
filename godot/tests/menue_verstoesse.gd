extends SceneTree
# Klare Verstöße gegen docs/DESIGN-STIL.md in den Menüs (Bello 27.12., 17:24; Prüfung C:\Bornim\ergebnisse\menue_seiten\pruefung-27-12.md):
# (7) Spielstände: die Zeile „Kapitel … · Ziel“ steht gerade (schräg nur für erzählten Text, L:206; Chef 27.12. über Bello: Kursives
#     liest er schlecht) und nicht in GOLD (L:212: GOLD für Titel, Nebenwahl, Raute; kleine Angaben in ANGABE).
# (5) Einstellungen im Hauptmenü: die Grafik-Wahl ist eine antippbare Zeile (L:181: ganze Breite, 48 dp, Zeichen links, „›“ rechts,
#     gedrückt dunkel), unter jeder Zwischenüberschrift 10 dp, zwischen den Abschnitten eine schlichte Linie (L:183), Antippen wechselt, Gedrückthalten erklärt im Erklärkasten wie im Menü „System“; kein Knopf mit Rahmen (L:190 „Kein Rahmen“), der Absatz steht nicht mehr auf der Seite (L:164 „Erklärung nur,
#     wenn der Spieler sie aufruft“).
# (S) Ein Stil für alle Einstellungen (Chef 27.12. im Chat: „Super Menü. Gute Zusammenarbeit! So an allen Stellen umsetzen.“):
#     Reiter „System“ und Einstellungen der Startseite aus derselben Einstellzeile (Spielstaende.einstell_zeile), keine runden Zeichen.
# (U) Umbrüche (Chef 27.12., 👍 Telegram 454514279): in den Spielständen steht „Heldenstufe n“ in einer eigenen Zeile ohne
#     hängenden Trennpunkt, Datum und Uhrzeit von „Gespeichert“ bleiben zusammen; in „Über das Spiel“ steht die Netzadresse ganz in
#     einer eigenen Zeile. Geprüft bei großer Handyschrift (1,3).
# (R) Rollhinweis (Chef 27.12., 👍 Telegram 454514280): rollt eine Menüseite weiter, steht unten über der Linie ein kleiner goldener
#     Winkel nach unten; am Ende und bei kurzem Inhalt nicht.
# Ohne Bild. Aufruf: im Ordner godot mit -s res://tests/menue_verstoesse.gd -> „MENUEVERSTOESSE n Fehler“

var fehler := 0

# Gemini 27.12. (Nachprüfung): die Zeitgeber der Tipp-Rückmeldung liefen ab, nachdem die Zeile neu gebaut war, und schrieben bei jedem
# Tipp „Lambda capture at index 0 was freed“ ins Protokoll (574). Der Lauscher zählt diese Meldungen über den ganzen Test
class Lauscher extends Logger:
	var funde := 0
	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String, _editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if (code + " " + rationale).contains("Lambda capture"): funde += 1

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
	# Bello 27.12., 21:56 (Weg A): über der einen Zeile „Grafik“ steht keine Überschrift „GRAFIK“ (doppelt); die Zeile steht für sich
	# direkt unter der Trennlinie
	pruefe(_labels(hm).filter(func(l: Label) -> bool: return l.is_visible_in_tree() and l.text == "GRAFIK").is_empty(), "(S) über der Zeile „Grafik“ steht noch die Überschrift „GRAFIK“")
	if zeile != null:
		var davor: Node = zeile.get_parent().get_child(zeile.get_index() - 1)
		pruefe(davor is ColorRect and (davor as ColorRect).color == Stil.RIM, "(S) die Zeile „Grafik“ steht nicht direkt unter der Trennlinie")
	if zeile != null:
		var dp: float = AktionsKnopf.DP
		var eltern := zeile.get_parent() as Control
		pruefe(zeile.size.y >= 48 * dp - 0.5, "(5) Zeile niedriger als 48 dp: %.1f dp" % (zeile.size.y / dp))
		pruefe(absf(zeile.size.x - eltern.size.x) < 1.0, "(5) Zeile nicht über die ganze Breite: %.0f von %.0f" % [zeile.size.x, eltern.size.x])
		var wahl := zeile.find_child("Wert", true, false) as Label
		pruefe(wahl != null and wahl.text == wert and wahl.get_theme_color("font_color") == Stil.BRIGHT, "(5) die Zeile zeigt die Wahl nicht hell")
		var inhalt := zeile.get_child(0)
		# (S) wie im Reiter „System“: Zeichen links, das Wort, die Wahl, „›“ rechts
		pruefe(inhalt.get_child_count() == 4 and inhalt.get_child(0).get_signal_connection_list("draw").size() == 1, "(5) Zeichen links, Wort, Wahl, „›“ rechts erwartet")
		var em: Dictionary = zeile.get_meta("einstell", {})
		pruefe(String(em.get("art", "")) == Spielstaende.WEITER and String(em.get("wort", "")) == "Grafik", "(S) die Grafik-Zeile der Startseite ist keine Einstellzeile mit „›“ (vier Werte)")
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
		# (S) Antippen schließt die Erklärung und öffnet die Auswahlseite (vier Werte: Auswahl statt Weiterschalten, Chef 27.12.);
		# dort wählt ein Tipp, die gewählte Zeile ist hell, „Zurück“ zeigt die neue Wahl in der Zeile
		maus.call(true)
		maus.call(false)
		for i in 3: await process_frame
		pruefe(Grafik.name_wahl(true) == wert, "(S) Antippen der Grafik-Zeile schaltet weiter statt die Auswahl zu öffnen")
		# Gemini 27.12. (Testlücke): der Erklärkasten ist nach dem Tipp weg
		pruefe(hm.find_children("Schatten", "TextureRect", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).is_empty(), "(5) nach dem Antippen steht die Erklärung noch")
		var gs := hm.find_child("GrafikSchirm", true, false) as Control
		pruefe(gs != null, "(S) Antippen der Grafik-Zeile öffnet die Auswahlseite nicht")
		if gs != null:
			var wahlen: Array = gs.find_children("*", "PanelContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("grafik_wahl"))
			pruefe(wahlen.map(func(n: Node) -> String: return String(n.get_meta("grafik_wahl"))) == Grafik.WAHL, "(S) Auswahlseite: nicht je Stufe eine Zeile in der Reihenfolge der Wahl")
			pruefe(wahlen.filter(func(n: Node) -> bool: return bool(n.get_meta("gewaehlt"))).size() == 1, "(S) Auswahlseite: nicht genau eine Zeile gewählt")
			for n: Control in wahlen: pruefe(n.size.y >= 48 * dp - 0.5, "(S) Auswahlseite: Zeile niedriger als 48 dp")
			pruefe(not _labels(gs).filter(func(l: Label) -> bool: return l.text.replace("\u00a0", " ") == satz.replace("\u00a0", " ")).is_empty(), "(S) Auswahlseite ohne die Erklärung der Grafik")
			var anders: Array = wahlen.filter(func(n: Node) -> bool: return not bool(n.get_meta("gewaehlt")))
			if not anders.is_empty():
				var ziel := anders[-1] as Control
				var zw := String(ziel.get_meta("grafik_wahl"))
				for druck in [true, false]:
					var e := InputEventMouseButton.new()
					e.button_index = MOUSE_BUTTON_LEFT
					e.pressed = druck
					e.position = ziel.size / 2
					e.global_position = ziel.global_position + ziel.size / 2
					ziel.gui_input.emit(e)
				for i in 3: await process_frame
				pruefe(Grafik.wahl == zw, "(S) Auswahlseite: Antippen von „%s“ wählt nicht (Wahl %s)" % [zw, Grafik.wahl])
				var hell: Array = gs.find_children("*", "PanelContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("grafik_wahl") and bool(n.get_meta("gewaehlt")) and not n.is_queued_for_deletion())
				pruefe(hell.size() == 1 and String(hell[0].get_meta("grafik_wahl")) == zw, "(S) Auswahlseite: die neue Wahl ist nicht als gewählt gezeigt")
				# Gemini 27.12. (b): die getippte Zeile bleibt über den Neubau der Auswahl hell (Chef 27.12. zur Rückmeldung)
				pruefe(hell.size() == 1 and ((hell[0] as Control).get_theme_stylebox("panel") as StyleBoxFlat) != null, "(S) Auswahlseite: die getippte Zeile bleibt nach dem Neubau nicht hell")
				# Gemini 27.12. (Testlücke): „Zurück“ zeigt die neue Wahl in der Zeile der Startseite
				pruefe(Zurueck.taste(self), "(S) „Zurück“ nimmt die Auswahlseite nicht")
				for i in 3: await process_frame
				var neu: Array = hm.find_children("GrafikZeile", "PanelContainer", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
				var nw := (neu[0] as Control).find_child("Wert", true, false) as Label if neu.size() == 1 else null
				pruefe(nw != null and nw.text == Grafik.name_wahl(true) and nw.text == String(Grafik.NAMEN[zw][0]), "(S) nach „Zurück“ zeigt die Grafik-Zeile die neue Wahl nicht (%s)" % (nw.text if nw else "Zeile fehlt"))
		while Grafik.name_wahl(true) != wert: Grafik.weiter(self)     # zurück auf die Wahl von vorher
	hm.queue_free()
	await process_frame

# (S) Ein Stil für alle Einstellungen (Chef 27.12.: „Super Menü. Gute Zusammenarbeit! So an allen Stellen umsetzen.“): im Reiter
# „System“ keine runden Zeichen mehr, sondern Einstellzeilen zwischen feinen Linien in den Gruppen des Entwurfs; 2 bis 3 Werte
# schalten weiter (zwei Pfeile), Grafik (4 Werte), Unterseiten und Handlungen tragen „›“; kein Dauerhinweis; Halten erklärt
func _ein_stil() -> void:
	var dp: float = AktionsKnopf.DP
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	Bedienung.lade()
	var gesehen := Bedienung.zeichen_gesehen
	Bedienung.zeichen_gesehen = false
	var m := Menue.new(hw, z)
	root.add_child(m)
	m.reiter = "system"; m.baue()
	for i in 6: await process_frame
	pruefe(m.inhalt.find_children("*", "Zeichenknopf", true, false).is_empty(), "(S) im Reiter „System“ stehen noch runde Zeichen (%d)" % m.inhalt.find_children("*", "Zeichenknopf", true, false).size())
	pruefe(_labels(m).filter(func(l: Label) -> bool: return l.is_visible_in_tree() and l.text.begins_with("Halte ein Zeichen")).is_empty(), "(S) der Dauerhinweis „Halte ein Zeichen gedrückt …“ steht im Reiter „System“")
	var zeilen: Array = Spielstaende.einstell_zeilen(m.inhalt)
	var W := Spielstaende.WECHSEL
	var klang := root.get_node_or_null("/root/Klang") != null     # „Schritte“ und die Lautstärke gibt es nur mit dem Klang-Knoten
	var soll := [["Spielstand", Spielstaende.TAT], ["Sprache", W], [Schwierigkeit.titel(), W], ["Grafik", Spielstaende.WEITER], ["Blut", W], ["Tempo", W], ["Rückfragen", W],
		["Joystick", W], ["Rennen", W], ["Aktion", W], ["Karte", W]] + ([["Schritte", W]] if klang else []) + [["Handbuch", Spielstaende.WEITER], ["Über", Spielstaende.WEITER], ["Hauptmenü", Spielstaende.WEITER]]
	var ist: Array = zeilen.map(func(n: Node) -> Array: return [String(n.get_meta("einstell")["wort"]), String(n.get_meta("einstell")["art"])])
	pruefe(ist == soll, "(S) Zeilen im Reiter „System“: %s statt %s" % [ist, soll])
	var koepfe: Array = _labels(m.inhalt).map(func(l: Label) -> String: return l.text).filter(func(t: String) -> bool: return t in ["SPIELSTAND", "SPIEL", "KAMPF", "BEDIENUNG", "LAUTSTÄRKE", "HELLIGKEIT", "HILFE UND AUSGANG"])
	pruefe(koepfe == ["SPIELSTAND", "SPIEL", "KAMPF", "BEDIENUNG"] + (["LAUTSTÄRKE"] if klang else []) + ["HELLIGKEIT", "HILFE UND AUSGANG"], "(S) Gruppen in der Reihenfolge des Entwurfs erwartet, gefunden %s" % [koepfe])
	for n: Control in zeilen:
		var e: Dictionary = n.get_meta("einstell")
		var w := String(e["wort"])
		pruefe(n.size.y >= 48 * dp - 0.5, "(S) „%s“ niedriger als 48 dp: %.1f" % [w, n.size.y / dp])
		pruefe(absf(n.size.x - (n.get_parent() as Control).size.x) < 1.0, "(S) „%s“ nicht über die ganze Breite" % w)
		pruefe((n.get_theme_stylebox("panel") as StyleBoxFlat) == null, "(S) „%s“ hat in Ruhe einen Kasten" % w)
		pruefe(String(e["erklaerung"]) != "" and (e["lang"] as Callable).is_valid(), "(S) „%s“ erklärt sich beim Halten nicht" % w)
		var wert := n.find_child("Wert", true, false) as Label
		if String(e["art"]) == W: pruefe(wert != null and wert.text != "" and wert.is_visible_in_tree(), "(S) „%s“ zeigt rechts keinen Wert" % w)
		# unter jeder Zeile eine feine Linie
		var geschw: Array = n.get_parent().get_children()
		var danach: Node = geschw[n.get_index() + 1] if n.get_index() + 1 < geschw.size() else null
		pruefe(danach is ColorRect and (danach as ColorRect).color == Stil.RIM, "(S) unter „%s“ fehlt die feine Linie" % w)
	# unter jeder Zwischenüberschrift 10 dp bis zum nächsten Teil (wie in den Einstellungen der Startseite, L:183)
	for kopf: Label in _labels(m.inhalt).filter(func(l: Label) -> bool: return l.text in ["SPIELSTAND", "SPIEL", "KAMPF", "BEDIENUNG", "LAUTSTÄRKE", "HELLIGKEIT", "HILFE UND AUSGANG"]):
		var teile: Array = kopf.get_parent().get_children()
		var naechst: Control = null
		for j in range(kopf.get_index() + 1, teile.size()):
			if not (teile[j].get_class() == "Control" and teile[j].get_child_count() == 0) and (teile[j] as Control).visible: naechst = teile[j]; break
		if naechst != null: pruefe(naechst.global_position.y - (kopf.global_position.y + kopf.size.y) >= 10 * dp - 0.5, "(S) „%s“ klebt am nächsten Teil: %.1f dp statt 10" % [kopf.text, (naechst.global_position.y - kopf.global_position.y - kopf.size.y) / dp])
	# Sprache nennt ihren Wert (vorher nur „DE“ im Kreis)
	var sprache: Array = zeilen.filter(func(n: Node) -> bool: return String(n.get_meta("einstell")["wort"]) == "Sprache")
	pruefe(sprache.size() == 1 and String(sprache[0].get_meta("einstell")["wert"]) == "Deutsch", "(S) „Sprache“ nennt den Wert „Deutsch“ nicht")
	# Gemini 27.12. (Nachprüfung): der Schlüssel der Tipp-Rückmeldung hängt bei „Sprache“ nicht am Wort, das mit dem Tipp wechselt
	pruefe(sprache.size() == 1 and String(sprache[0].get_meta("einstell").get("schluessel", "")) == "einstell:sprache", "(S) „Sprache“ hat keinen festen Schlüssel für die Tipp-Rückmeldung")
	# Antippen schaltet sofort weiter, die neue Zeile zeigt den neuen Wert; Halten erklärt und schaltet nicht
	var blut_alt: int = Bedienung.blut
	var finde := func(w: String) -> Control:
		for n in Spielstaende.einstell_zeilen(m.inhalt):
			if String(n.get_meta("einstell")["wort"]) == w: return n
		return null
	var maus := func(n: Control, gedrueckt: bool) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = gedrueckt
		e.position = n.size / 2
		e.global_position = n.global_position + n.size / 2
		n.gui_input.emit(e)
	var blut: Control = finde.call("Blut")
	if blut != null:
		Spielstaende.getippt = ""
		maus.call(blut, true)
		await create_timer(Zeichenknopf.HALTEN + 0.2).timeout
		pruefe(is_instance_valid(m.erklaer_fenster) and Zeichenknopf.offen == "Blut", "(S) Halten auf „Blut“ öffnet die Erklärung nicht")
		maus.call(blut, false)
		# Gemini 27.12. (Nachprüfung): das Loslassen nach dem Halten ist kein Tipp: die Zeile ruht sofort und merkt sich nichts
		pruefe((blut.get_theme_stylebox("panel") as StyleBoxFlat) == null and Spielstaende.getippt == "", "(S) das Loslassen nach dem Halten gilt als Tipp (hell: %s, gemerkt: „%s“)" % [(blut.get_theme_stylebox("panel") as StyleBoxFlat) != null, Spielstaende.getippt])
		for i in 3: await process_frame
		pruefe(Bedienung.blut == blut_alt, "(S) das Loslassen nach dem Halten schaltet „Blut“ weiter")
		m.schliesse_erklaerung()
		for i in 2: await process_frame
		blut = finde.call("Blut")
		maus.call(blut, true); maus.call(blut, false)
		for i in 4: await process_frame
		pruefe(Bedienung.blut == (blut_alt + 1) % 3, "(S) Antippen schaltet „Blut“ nicht sofort weiter (%d nach %d)" % [Bedienung.blut, blut_alt])
		var neu_: Control = finde.call("Blut")
		pruefe(neu_ != null and String(neu_.get_meta("einstell")["wert"]) == ["Aus", "Dezent", "Deutlich"][Bedienung.blut], "(S) die Zeile „Blut“ zeigt den neuen Wert nicht")
		# Gemini 27.12. (b): das Menü baut nach dem Tipp neu; die neue Zeile am selben Ort bleibt hell, bis gedrueckt_ms um sind (Chef
		# 27.12.: „damit man sieht, dass man es gedrückt hat“; wie beim Zeichenknopf), danach ruht sie
		pruefe(neu_ != null and neu_ != blut and (neu_.get_theme_stylebox("panel") as StyleBoxFlat) != null, "(S) die getippte Zeile „Blut“ bleibt nach dem Neubau nicht hell")
		var andere: Control = finde.call("Tempo")
		pruefe(andere != null and (andere.get_theme_stylebox("panel") as StyleBoxFlat) == null, "(S) eine nicht getippte Zeile ist hell")
		await create_timer(float(Zeichenknopf.rueckmeldung().get("gedrueckt_ms", 0)) / 1000.0 + 0.2).timeout
		neu_ = finde.call("Blut")
		pruefe(neu_ != null and (neu_.get_theme_stylebox("panel") as StyleBoxFlat) == null, "(S) die getippte Zeile „Blut“ ruht nach der Tippzeit nicht")
		# Bello 27.12., 22:20: der Wert „Aus“ steht hell wie beim Regler (matt heißt gesperrt), nur das Zeichen links wird matt
		Bedienung.blut = 0
		m.baue()
		for i in 3: await process_frame
		var aus: Control = finde.call("Blut")
		var aw := aus.find_child("Wert", true, false) as Label if aus else null
		pruefe(aw != null and aw.text == "Aus" and aw.get_theme_color("font_color") == Stil.BRIGHT and not bool(aus.get_meta("einstell")["an"]), "(S) der Wert „Aus“ steht nicht hell")
		Bedienung.blut = blut_alt; Bedienung.speichere()
		m.baue()
		for i in 3: await process_frame
	# Grafik hat vier Werte: Antippen öffnet die Auswahlseite, schaltet nicht weiter
	var wahl_alt: String = Grafik.wahl
	var grafik: Control = finde.call("Grafik")
	if grafik != null:
		maus.call(grafik, true); maus.call(grafik, false)
		for i in 4: await process_frame
		pruefe(Grafik.wahl == wahl_alt and m.find_child("GrafikSchirm", true, false) != null, "(S) Antippen von „Grafik“ öffnet die Auswahlseite nicht")
	Bedienung.zeichen_gesehen = gesehen
	m.queue_free()
	await process_frame

# (K) Regler und Probefeld ganz im Bild (Bello 27.12., 21:50; schon auf main so, Bild von 17:13): der Reglerknopf bei 100 % und der
# Rahmen des Probefelds „Dunkle Töne“ lagen mit der halben Linie außerhalb ihrer Fläche, der Rollbereich schnitt die rechte Kante ab
func _kanten() -> void:
	var v := VBoxContainer.new()
	v.size = Vector2(300, 0)
	root.add_child(v)
	var voll := Menue.Regler.new("Probe", 100, "Aus", func(_w: int) -> void: pass, Callable())
	var leer := Menue.Regler.new("Probe", 0, "Aus", func(_w: int) -> void: pass, Callable())
	var feld := Menue.Probezeichen.new()
	for c in [voll, leer, feld]: v.add_child(c)
	for i in 3: await process_frame
	for r: Menue.Regler in [voll, leer]:
		var innen := Rect2(Vector2.ZERO, r.linie.size)
		var k: Rect2 = r.knopf_flaeche() if r.has_method("knopf_flaeche") else Rect2(-1, -1, 0, 0)
		pruefe(r.has_method("knopf_flaeche") and innen.encloses(k), "(K) Reglerknopf bei %d %% ragt mit seiner Linie über die Fläche des Reglers hinaus (%s in %s)" % [r.wert, k, innen])
	var f: Rect2 = feld.rahmen_flaeche() if feld.has_method("rahmen_flaeche") else Rect2(-1, -1, 0, 0)
	pruefe(feld.has_method("rahmen_flaeche") and Rect2(Vector2.ZERO, feld.size).encloses(f), "(K) der Rahmen des Probefelds ragt über seine Fläche hinaus (%s in %s)" % [f, Rect2(Vector2.ZERO, feld.size)])
	v.queue_free()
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
	var lauscher := Lauscher.new()
	OS.add_logger(lauscher)
	await _zielzeile()
	await _grafik_zeile()
	await _ein_stil()
	await _kanten()
	await _umbrueche()
	await _rollhinweis()
	await create_timer(maxf(Zeichenknopf.HALTEN, float(Zeichenknopf.rueckmeldung().get("gedrueckt_ms", 0)) / 1000.0) + 0.3).timeout   # alle Zeitgeber der Tipps sind abgelaufen
	pruefe(lauscher.funde == 0, "(574) %d-mal „Lambda capture … was freed“ im Protokoll: ein Zeitgeber hält eine freigegebene Zeile" % lauscher.funde)
	OS.remove_logger(lauscher)
	print("MENUEVERSTOESSE %d Fehler" % fehler)
	quit(1 if fehler else 0)
