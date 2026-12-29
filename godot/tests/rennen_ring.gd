extends SceneTree
# Rennen nur über den Ring (Chef 28.12., 18:43: „Die Renntaste gibt es eh nicht mehr, die haben wir abgeschafft“; überholt 1421 B vom
# 16.11. und ersetzt renntaste_78523): kein Knopf, keine Wahl im Menü, eine alte Einstellung „Taste“ führt still zum Ring, außer Atem
# rennt er nicht. Neues Spiel im Dorf, ohne Bild. Maßgeblich ist die Zeile RENNENRING.

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func finger(ui: Steuerung, p: Vector2, unten: bool, zug: bool) -> void:
	var e: InputEvent
	if zug:
		e = InputEventScreenDrag.new()
	else:
		e = InputEventScreenTouch.new()
		e.pressed = unten
	e.position = p
	e.index = 0
	ui._unhandled_input(e)

func _lauf() -> void:
	Sprache.lade(); Sprache.setze("de")
	# eine Datei aus der Zeit der Renntaste, mit einer zweiten Einstellung
	var da := FileAccess.file_exists(Bedienung.DATEI)
	var sicher := FileAccess.get_file_as_bytes(Bedienung.DATEI) if da else PackedByteArray()
	var c := ConfigFile.new()
	c.set_value("bedienung", "lauf_taste", true)
	c.set_value("bedienung", "karte_nah", true)
	c.save(Bedienung.DATEI)
	Bedienung.geladen = false
	Bedienung.lade()
	pruefe(Bedienung.karte_nah, "die übrigen Einstellungen der alten Datei gelten")
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	var ui: Steuerung = spiel.ui
	ui.richte_ein()
	pruefe(not "lauf_knopf" in ui and ui.find_children("*", "AktionsKnopf", true, false).all(func(k): return k.zeichen != "RUN"), "keine Renntaste auf der Karte")
	var o := Vector2(500, 1200)
	for weit in [false, true]:
		finger(ui, o, true, false)
		finger(ui, o + Vector2(ui.JOY * (1.3 if weit else 0.7), 0), true, true)
		pruefe(spiel.laufen_will == weit, "Finger %s den Ring: rennen %s" % ["über" if weit else "in", spiel.laufen_will])
		finger(ui, o, false, false)
		pruefe(not spiel.laufen_will, "losgelassen: er rennt nicht")
	spiel.zustand.atemlos = true
	spiel.zustand.ausdauer = 0.0
	finger(ui, o, true, false)
	finger(ui, o + Vector2(ui.JOY * 1.3, 0), true, true)
	for i in 3: await process_frame
	pruefe(not spiel.held.laeuft, "außer Atem rennt er auch über den Ring nicht")
	finger(ui, o, false, false)
	Bedienung.speichere()
	c = ConfigFile.new()
	c.load(Bedienung.DATEI)
	pruefe(not c.has_section_key("bedienung", "lauf_taste") and c.has_section_key("bedienung", "ring"), "gespeichert wird sie nicht mehr")
	# das Menü bietet sie nicht mehr an
	var quelle := FileAccess.get_file_as_string("res://skripte/menue.gd")
	pruefe(not quelle.contains("Knopf zum Rennen") and not quelle.contains("steht Rennen auf Ring"), "keine Wahl „Ring oder Taste“ im Menü")
	if da:
		var f := FileAccess.open(Bedienung.DATEI, FileAccess.WRITE)
		f.store_buffer(sicher)
		f.close()
	else: DirAccess.remove_absolute(ProjectSettings.globalize_path(Bedienung.DATEI))
	print("RENNENRING %d Fehler" % fehler)
	quit(1 if fehler else 0)
