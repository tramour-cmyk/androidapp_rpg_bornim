extends SceneTree
# Ruf im Bestiarium (Chef 27.12., Testbuild 334: „wo kann ich denn nachlesen, welchen Ruf ich bei wem habe?“): im Reiter „Leute“ steht
# bei jeder Person mit Ruf (Geber eines Auftrags, Ansehen.gilt) die Stufe wie Ansehen.stufe, in der Einzelansicht als „Ruf: <Stufe>“,
# in der Liste als Kennzeichnung; Personen ohne Ruf zeigen nichts. Worte nur aus der Quelle ([447.4.ruf.stufen], [447.4.ruf.auf]).
var fehler := 0

func pruefe(gut: bool, was: String) -> void:
	if not gut:
		fehler += 1
		print("FALSCH ", was)

func _initialize() -> void:
	_lauf.call_deferred()

func texte(k: Node) -> Array:
	return k.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)

func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	var stufen: Array = Ansehen.w().get("stufen", [])
	pruefe(stufen.size() == 4, "vier Stufen in den Daten")
	# wer einen Ruf hat: die Geber der Aufträge, sonst niemand
	var geber := {}
	for j: Dictionary in Auftraege.alle(): geber[String(j.get("geber", ""))] = j
	for wer in geber: pruefe(Ansehen.gilt(String(wer)), "%s gibt einen Auftrag, hat aber keinen Ruf" % wer)
	for wer in ["aldric", "osric", "garrick", "pim"]: pruefe(not Ansehen.gilt(wer), "%s hat Ruf ohne Auftrag" % wer)
	# die Zeile je Stufe: Wortlaut deutsch aus den Daten, englisch aus der Quelle
	var quelle := FileAccess.get_file_as_string("res://../docs/STORY-RUF-K1.md")
	pruefe(quelle != "", "Quelle STORY-RUF-K1.md lesbar")
	for i in stufen.size():
		var st := String(stufen[i])
		Sprache.setze("de")
		pruefe(Bestiarium.ruf_text(st) == "Ruf: " + st, "Zeile deutsch für %s: %s" % [st, Bestiarium.ruf_text(st)])
		Sprache.setze("en")
		var en := Bestiarium.ruf_text(st)
		pruefe(en.begins_with("Reputation: ") and en != "Reputation: " + st, "Zeile englisch für %s: %s" % [st, en])
		pruefe(quelle.contains(en.trim_prefix("Reputation: ")), "englischer Stufenname nicht in der Quelle: %s" % en)
		pruefe(Bestiarium.ruf_gefuellt(st) == i + 1, "Marken für %s: %d" % [st, Bestiarium.ruf_gefuellt(st)])
	Sprache.setze("de")
	pruefe(Bestiarium.ruf_text("") == "", "ohne Stufe keine Zeile")
	# die Ansicht: eine Person je erreichbarer Stufe, wie Ansehen.stufe; Personen ohne Ruf ohne Zeile
	var z := Zustand.new()
	z.name = "Thora"
	for p in ["aldric", "thessa", "borin", "garrick"]: z.setze("met_" + p)
	z.setze("job_%s_done" % String(geber["thessa"]["id"]))
	pruefe(Ansehen.stufe(z, "thessa") == String(stufen[1]) and Ansehen.stufe(z, "borin") == String(stufen[0]), "Ausgangslage: Thessa zweite, Borin erste Stufe")
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	var sv := SubViewport.new()     # Handy hochkant, damit die Breite der Schalter stimmt
	sv.size = Vector2i(1080, 2340)
	root.add_child(sv)
	var ebene := CanvasLayer.new()
	sv.add_child(ebene)
	var m := Menue.new(hw, z)
	ebene.add_child(m)
	await process_frame
	m.reiter = "chronik"; m.bestiar = true; m.bestiar_reiter = "leute"
	for marken in [false, true]:
		Bestiarium.ruf_marken = marken
		for wer in ["thessa", "borin"]:
			m.bestiar_figur = wer; m.baue()
			await process_frame
			var soll := "Ruf: " + Ansehen.stufe(z, wer)
			pruefe(texte(m).count(soll) == 1, "Einzelansicht %s (Marken %s) ohne „%s“" % [wer, marken, soll])
			pruefe(m.find_children("RufMarken", "Control", true, false).size() == (1 if marken else 0), "Einzelansicht %s: Marken %s" % [wer, marken])
		for wer in ["aldric", "garrick"]:
			m.bestiar_figur = wer; m.baue()
			await process_frame
			pruefe(not texte(m).any(func(t: String) -> bool: return t.begins_with("Ruf")), "Einzelansicht %s zeigt Ruf" % wer)
			pruefe(m.find_children("RufMarken", "Control", true, false).is_empty(), "Einzelansicht %s zeigt Marken" % wer)
		# Liste: je Person mit Ruf eine Kennzeichnung (Wort oder Marken), die anderen keine
		m.bestiar_figur = ""; m.baue()
		await process_frame
		var kenn := m.find_children("RufKenn", "Control", true, false)
		pruefe(kenn.size() == 2, "Liste (Marken %s): %d Kennzeichnungen statt 2" % [marken, kenn.size()])
		var da := kenn.map(func(c): return String((c as Control).get_meta("stufe", "")))
		da.sort()
		var soll_da := [Ansehen.stufe(z, "borin"), Ansehen.stufe(z, "thessa")]
		soll_da.sort()
		pruefe(da == soll_da, "Liste (Marken %s): Stufen %s statt %s" % [marken, da, soll_da])
	Bestiarium.ruf_marken = false
	# Name des Schalters (Chef 27.12.: „Ja, es soll Begegnungen heißen“; englisch „Encounters“): Schalter der Chronik und Rückweg
	for paar in [["de", "Begegnungen"], ["en", "Encounters"]]:
		Sprache.setze(String(paar[0]))
		m.bestiar_figur = ""; m.baue()
		await process_frame
		pruefe(texte(m).any(func(t: String) -> bool: return t.to_upper() == String(paar[1]).to_upper()), "Chronik (%s) ohne Schalter „%s“" % paar)
		# kein Schalter der Chronik abgeschnitten (das neue Wort ist länger): die Schrift passt in ihr Feld
		for i in 3: await process_frame
		for w in m.find_children("*", "PanelContainer", true, false):
			if not w.has_meta("gewaehlt") or not w.get_child(0) is Label: continue     # Spielstaende.wahl
			var l := w.get_child(0) as Label
			var b: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
			pruefe(b <= l.size.x, "Schalter „%s“ (%s) abgeschnitten: %d von %d" % [l.text, paar[0], int(l.size.x), int(b)])
		m.bestiar_figur = "thessa"; m.baue()
		await process_frame
		pruefe(texte(m).has("‹ " + String(paar[1])), "Einzelansicht (%s) ohne Rückweg „‹ %s“" % paar)
		pruefe(not texte(m).any(func(t: String) -> bool: return t.to_lower().contains("bestiar")), "Einzelansicht (%s) nennt noch das Bestiarium" % paar[0])
	Sprache.setze("de")
	print("RUFANZEIGE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
