extends SceneTree
# 785.2 (alt MenuScreen.kt 692): im Reiter „Fertigkeiten“ und im Heldenreiter erklaert Antippen einer Fertigkeit, was sie tut: das
# Erklaerfenster mit dem Namen als Kopf und demselben Satz wie in der Erschaffung (ErschaffungBrs.erklaerung „fert“), auch bei den
# matten, noch nicht geuebten; wo sie noch nicht wirkt, mit dem Satz [954.1.spaeter].
# Aufruf: im Ordner godot mit -s res://tests/fert_erklaer_7852.gd -> „FERTERKLAER7852 n Fehler“

var fehler := 0

# Erklärtext wie Muster 326 (Chef 23.12.: „Alle Pop-up-Erklärtexte machen wir wie A. Einheitlich.“): erhabener Grund mit Goldrand
static func wie_326(sb) -> bool:
	return sb is StyleBoxFlat and sb.bg_color == Stil.RAISED and sb.border_color == Stil.GOLD and sb.border_width_top > 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func tippe(c: Control) -> void:
	var p := c.get_global_rect().get_center()
	for an in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = an
		e.position = p - c.get_global_rect().position
		c.gui_input.emit(e)

func texte(n: Node) -> String:
	var t := []
	for l in n.find_children("*", "Label", true, false): t.append((l as Label).text.replace(char(0xA0), " "))
	return "\n".join(t)

func _lauf() -> void:
	root.size = Vector2i(1080, 2340)
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	Bedienung.lade()
	var gemerkt: Dictionary = Bedienung.fert_gruppen.duplicate()
	Bedienung.fert_gruppen = {"Schatten": true}
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	z.brs = BrsHeld.neu("Mensch", "Wachsoldat").als_daten()
	var m := Menue.new(hw, z)
	root.add_child(m)
	for reiter in ["held", "fertigkeiten"]:
		m.reiter = reiter; m.baue()
		for i in 6: await process_frame
		var proben: Array = (z.brs["fertigkeiten"] as Dictionary).keys().slice(0, 1)
		if reiter == "fertigkeiten": proben.append("Fallen entschärfen")   # matt, ungeuebt, ohne Wirkung
		for f in proben:
			var c := m.inhalt.find_child("Fert_" + String(f), true, false) as Control
			pruefe(c != null, "%s: Feld Fert_%s fehlt" % [reiter, f])
			if c == null: continue
			tippe(c)
			await process_frame
			pruefe(is_instance_valid(m.erklaer_fenster), "%s: Antippen %s oeffnet kein Fenster" % [reiter, f])
			if not is_instance_valid(m.erklaer_fenster): continue
			var t := texte(m.erklaer_fenster)
			var satz := ErschaffungBrs.erklaerung("fert", String(f)).replace(char(0xA0), " ")
			pruefe(satz != "" and t.contains(satz), "%s: Satz zu %s fehlt: %s" % [reiter, f, t.left(160)])
			pruefe(t.to_upper().contains(ErschaffungBrs.fert_name(String(f)).to_upper()), "%s: Kopf %s fehlt" % [reiter, f])
			if f == "Fallen entschärfen": pruefe(t.contains(ErschaffungBrs.tx(ErschaffungBrs.SPAETER).replace(char(0xA0), " ")), "Fallen entschärfen ohne Satz spaeter")
			m.schliesse_erklaerung()
			await process_frame
	# K1-141: am Amboss flickt jeder, also kein „noch nicht“ bei Schmieden, auch ohne Lehre
	m.hw = BrsHeld.fuer_spiel("Ida", "Mensch", BrsHeld.WANDERER)
	m.erklaere_fert("Schmieden")
	await process_frame
	var es := texte(m.erklaer_fenster)
	pruefe(es.contains("Waffen und Rüstung aus Metall flicken.") and not es.contains(ErschaffungBrs.tx(ErschaffungBrs.SPAETER).replace(char(0xA0), " ")), "Schmieden ohne Lehre: %s" % es.left(160))
	m.schliesse_erklaerung()
	await process_frame
	# Gotha 23.12.: auch Antippen eines Grundwerts zeigt den Kasten unten wie Muster 326, kein Fenster ueber allem
	m.reiter = "held"; m.baue()
	for i in 3: await process_frame
	m.erklaere("kraft")
	for i in 3: await process_frame
	var ek: Control = m.erklaer_fenster if is_instance_valid(m.erklaer_fenster) else null
	pruefe(ek != null, "Grundwert Kraft: kein Erklaerkasten")
	pruefe(m.find_child("Fenster", true, false) == null, "Grundwert Kraft: Fenster ueber allem statt Kasten unten")
	if ek:
		var innen: Array = ek.find_children("*", "PanelContainer", true, false).filter(func(p): return wie_326(p.get_theme_stylebox("panel")))
		pruefe(not innen.is_empty(), "Grundwert Kraft: Kasten nicht wie Muster 326")
		pruefe(ek.get_global_rect().end.y > root.get_visible_rect().size.y * 0.5, "Grundwert Kraft: Kasten nicht unten")
		pruefe(texte(ek).contains(String(Menue.erklaerung(hw, "kraft")[1])), "Grundwert Kraft: Satz fehlt")
		# Chef 23.12. (Mangel 1): „‹ ZURÜCK“ am kurzen Heldenreiter bleibt frei lesbar, der Kasten (mit Schatten) liegt nicht darauf
		pruefe(not ek.get_global_rect().intersects(m.fuss_box.get_global_rect()), "Grundwert Kraft: Kasten liegt auf „‹ ZURÜCK“ %s / %s" % [ek.get_global_rect(), m.fuss_box.get_global_rect()])
	m.schliesse_erklaerung()
	Bedienung.fert_gruppen = gemerkt
	Bedienung.speichere()
	print("FERTERKLAER7852 %d Fehler" % fehler)
	quit(1 if fehler else 0)
