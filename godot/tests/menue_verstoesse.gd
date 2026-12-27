extends SceneTree
# Klare Verstöße gegen docs/DESIGN-STIL.md in den Menüs (Bello 27.12., 17:24; Prüfung C:\Bornim\ergebnisse\menue_seiten\pruefung-27-12.md):
# (7) Spielstände: die Zeile „Kapitel … · Ziel“ steht gerade (schräg nur für erzählten Text, L:206; Chef 27.12. über Bello: Kursives
#     liest er schlecht) und nicht in GOLD (L:212: GOLD für Titel, Nebenwahl, Raute; kleine Angaben in ANGABE).
# (5) Einstellungen im Hauptmenü: die Grafik-Wahl ist ein Zeichen wie im Menü „System“ (Antippen wechselt, Gedrückthalten erklärt im
#     Erklärkasten); kein Knopf mit Rahmen (L:190 „Kein Rahmen“), der Absatz steht nicht mehr auf der Seite (L:164 „Erklärung nur,
#     wenn der Spieler sie aufruft“).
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
	var zk: Array = hm.find_children("*", "Zeichenknopf", true, false).filter(func(k: Zeichenknopf) -> bool: return k.zeichen == "GFX" and k.is_visible_in_tree())
	pruefe(zk.size() == 1, "(5) genau ein Grafik-Zeichen auf der Seite (%d)" % zk.size())
	if zk.size() == 1:
		var k: Zeichenknopf = zk[0]
		pruefe(String(k.wert) == wert, "(5) das Zeichen zeigt die Wahl: „%s“ statt „%s“" % [k.wert, wert])
		pruefe(k.erklaerung == satz, "(5) Gedrückthalten erklärt mit dem Satz der Grafik")
		k.lang.call(k.wort, k.erklaerung)     # Gedrückthalten
		for i in 2: await process_frame
		pruefe(not _labels(hm).filter(func(l: Label) -> bool: return l.text.replace("\u00a0", " ") == satz.replace("\u00a0", " ")).is_empty(), "(5) Gedrückthalten zeigt den Satz nicht")
		# die Erklärung verdeckt den Rückweg nicht (Chef 23.12., Mangel 1 im Spielmenü; hier dieselbe Regel)
		var zurueck: Array = hm.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree() and l.text == Sprache.u("back").to_upper())
		var kasten: Array = hm.find_children("Schatten", "TextureRect", true, false)
		pruefe(zurueck.size() == 1 and kasten.size() == 1, "(5) Rückweg oder Erklärkasten nicht gefunden (%d, %d)" % [zurueck.size(), kasten.size()])
		if zurueck.size() == 1 and kasten.size() == 1:
			var kr: Rect2 = (kasten[0].get_parent() as Control).get_global_rect()
			pruefe(not kr.intersects((zurueck[0] as Control).get_global_rect()), "(5) die Erklärung verdeckt „‹ ZURÜCK“")
		k.tat.call()                          # Antippen
		for i in 3: await process_frame
		var danach := Grafik.name_wahl(true)
		pruefe(danach != wert, "(5) Antippen wechselt die Wahl nicht")
		pruefe(_labels(hm).filter(func(l: Label) -> bool: return l.text.replace("\u00a0", " ") == satz.replace("\u00a0", " ")).is_empty(), "(5) nach dem Antippen steht die Erklärung noch")
		var neu: Array = hm.find_children("*", "Zeichenknopf", true, false).filter(func(x: Zeichenknopf) -> bool: return x.zeichen == "GFX" and x.is_visible_in_tree() and not x.is_queued_for_deletion())
		pruefe(neu.size() == 1 and String((neu[0] as Zeichenknopf).wert) == danach, "(5) nach dem Antippen zeigt das Zeichen die neue Wahl „%s“ nicht" % danach)
		while Grafik.name_wahl(true) != wert: Grafik.weiter(self)     # zurück auf die Wahl von vorher
	hm.queue_free()
	await process_frame

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	await _zielzeile()
	await _grafik_zeile()
	print("MENUEVERSTOESSE %d Fehler" % fehler)
	quit(1 if fehler else 0)
