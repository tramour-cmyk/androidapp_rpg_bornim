extends SceneTree
# Klare Verstöße gegen docs/DESIGN-STIL.md in den Menüs (Bello 27.12., 17:24; Prüfung C:\Bornim\ergebnisse\menue_seiten\pruefung-27-12.md):
# (7) Spielstände: die Zeile „Kapitel … · Ziel“ steht gerade (schräg nur für erzählten Text, L:206; Chef 27.12. über Bello: Kursives
#     liest er schlecht) und nicht in GOLD (L:212: GOLD für Titel, Nebenwahl, Raute; kleine Angaben in ANGABE).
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

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	await _zielzeile()
	print("MENUEVERSTOESSE %d Fehler" % fehler)
	quit(1 if fehler else 0)
