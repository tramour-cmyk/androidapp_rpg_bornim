extends SceneTree
# K1-156: der Auszug aus dem laufenden Spiel (skripte/spielauszug.gd). Drei Helden (neu, mitten im Kapitel, Kapitel geschafft), deutsch
# und englisch. Der Name des Helden kommt nirgends hinein: ein eigener Name steht nicht im Text, und der Text bleibt Zeichen für Zeichen
# gleich, wenn der Held wie ein Wort des Spiels heißt („Kraft“ steht dann nur als Grundwert da). Nichts am Spielstand ändert sich.
# Die Kämpfe (Zustand.kampf_zaehlen) mit echten Gegnergruppen: je Stufenpaar, auch aus einem alten Spielstand. Dazu das Menü, Reiter System: Zeigen, Kopieren und Schließen unter dem Geräte-Knopf, bei Schrift 1,0 und am Deckel, in 540 Breite.
# Bilder (ohne --headless, --resolution 540x1170): -- --bilder=<Ordner>
# Aufruf: godot --headless --path godot -s res://tests/spielauszug.gd   Maßgeblich ist die Zeile SPIELAUSZUG.

const HOECHSTENS := 12000                         # Zeichen, Feld der Testerseite (Auftrag K1-156)
const EIGEN := "Xaverquint"
const WIE_WORT: Array[String] = ["Kraft", "Wolf", "Gold", "Normal", "Falk", "Ring", "Tag"]

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)

func held(z: Zustand) -> BrsHeld:
	var hw := BrsHeld.aus_daten(z.brs)
	hw.name = z.name
	if not z.fert.is_empty(): hw.geuebt = z.fert["werte"]
	hw.ausstatten(z.neue_uid)
	hw.voll()
	return hw

func neu(volk: String, herkunft: String) -> Zustand:
	var z := Zustand.new()
	z.name = EIGEN
	var hw := BrsHeld.neu(volk, herkunft)
	for f: String in ["Bogen", "Schleichen", "Heilkunde", "Handeln"]: hw.waehle(f)   # Wanderer und Mensch wählen selbst; zu viele nimmt waehle nicht
	z.brs = hw.als_daten()
	z.fertigkeiten_stand()
	z.stufe_brs()
	z.spiegle()
	return z

func mitte() -> Zustand:
	var z := neu("Zwerg", "Wachsoldat")
	z.brs_stufe["stufe"] = 3
	z.schwierigkeit = "schwer"
	z.gold = 137; z.tag = 4; z.siege = 8; z.gespielt_ms = 5 * 3600000 + 12 * 60000
	for f: String in [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, Geschichte.HUNTER_MET, Geschichte.KROGG_HINT, "besucht:cave", "cave_seen",
		"job_pelts_seen", "job_ring_seen", "job_tusks_seen", "job_pelts", "job_ring", "job_ring_done"]: z.setze(f)
	z.dazu("wolf_pelt", 2)
	z.schritte = 4812
	for f: String in ["gesehen:bugbear", "gesehen:wolf", "besiegt:wolf", "gesehen:giant_spider"]: z.setze(f)
	kaempfe(z, 1, "RUDEL", ["WON", "WON", "WON", "LOST", "FLED"], 2)
	kaempfe(z, 2, "GOBLINS", ["WON", "WON", "ENEMY_FLED", "LOST"])
	kaempfe(z, 2, "RATTE", ["WON", "WON"])
	kaempfe(z, 3, "KROGG", ["LOST", "LOST", "LOST", "FLED"])
	z.brs_stufe["stufe"] = 3
	return z

## [z] hat auf der Heldenstufe [stufe] gegen die Gruppe [gruppe] (Aufruf.gegner wie im Spiel) gekämpft, je Eintrag in [enden] einmal
func kaempfe(z: Zustand, stufe: int, gruppe: String, enden: Array, begleiter := -1) -> Array:
	z.stufe_brs()["stufe"] = stufe
	var monsters := {}
	for m: Dictionary in Tabellen.lade().monsters: monsters[m.id] = m
	var foes: Array = load("res://kampf/aufruf.gd").gegner(gruppe, monsters, load("res://regeln/wuerfel.gd").new(7), begleiter)
	for e: String in enden: z.kampf_zaehlen(e, foes)
	return foes

## die Zählung: Stufenpaar, Gruppe, Ausgänge, alter Spielstand, Speichern und Laden, Testmodus (ohne Sprache), dann die Zeilen im Bericht
func zaehlung() -> void:
	var z := neu("Mensch", "Wanderer")
	pruefe(z.kaempfe == {"ab": 0, "zahl": {}}, "neuer Held: schon gezählt " + str(z.kaempfe))
	var foes := kaempfe(z, 2, "GOBLINS", ["WON", "ENEMY_FLED", "LOST", "LOST", "FLED", "AGAIN", "NONE", ""])
	var st := Brs.stufe("goblin")
	pruefe(z.kaempfe["zahl"] == {"goblin|2|%d|3|normal" % st: [2, 2, 1]}, "Gruppe zählt nicht als ein Kampf: " + str(z.kaempfe))
	foes[2].called_in = true   # herbeigerufen: nicht zur Anzahl
	z.schwierigkeit = "schwer"
	z.kampf_zaehlen("LOST", foes)
	pruefe(z.kaempfe["zahl"].get("goblin|2|%d|2|schwer" % st) == [0, 1, 0], "Herbeigerufene oder Schwierigkeit falsch: " + str(z.kaempfe))
	kaempfe(z, 3, "GRIMM", ["LOST"])
	pruefe(z.kaempfe["zahl"].get("dire_wolf|3|%d|3|schwer" % Brs.stufe("dire_wolf")) == [0, 1, 0], "nicht unter dem stärksten Gegner: " + str(z.kaempfe))
	pruefe(z.siege == 0, "die Zählung ändert die Siege")
	# Speichern und Laden über JSON, wie der Spielstand
	var geladen := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z.als_daten())))
	pruefe(geladen.kaempfe == z.kaempfe, "geladen anders: " + str(geladen.kaempfe))
	geladen.kampf_zaehlen("WON", foes)
	pruefe(geladen.kaempfe != z.kaempfe and z.als_daten()["kaempfe"] == z.kaempfe, "geladen und alt hängen zusammen")
	# alter Spielstand ohne Zählung
	z.siege = 21
	var daten := z.als_daten()
	daten.erase("kaempfe")
	var alt := Zustand.aus_daten(JSON.parse_string(JSON.stringify(daten)))
	pruefe(alt.kaempfe == {"ab": 22, "zahl": {}} and alt.siege == 21, "alter Stand: " + str(alt.kaempfe))
	alt.siege += 1
	alt.kampf_zaehlen("WON", foes)
	alt = Zustand.aus_daten(JSON.parse_string(JSON.stringify(alt.als_daten())))
	pruefe(int(alt.kaempfe["ab"]) == 22, "alter Stand, wieder geladen: " + str(alt.kaempfe))
	Testmodus.lade()
	var an := Testmodus.an
	Testmodus.an = true
	var vorher := str(z.kaempfe)
	z.kampf_zaehlen("WON", foes)
	pruefe(str(z.kaempfe) == vorher, "im Testmodus gezählt")
	Testmodus.an = an
	for lang: String in ["de", "en"]:
		Sprache.lang = lang
		var i := 0 if lang == "de" else 1
		var n := abschnitt(Spielauszug.text(held(neu("Mensch", "Wanderer")), neu("Mensch", "Wanderer"), "village"), "kaempfe")
		pruefe(n == PackedStringArray([["Insgesamt: 0 gewonnen, 0 verloren, 0 geflohen", "In total: 0 won, 0 lost, 0 fled"][i]]), lang + ": neuer Held " + str(n))
		n = abschnitt(Spielauszug.text(held(alt), alt, "village"), "kaempfe")
		pruefe(n.size() > 0 and n[0] == ["Gezählt ab Sieg 22: 1 gewonnen, 0 verloren, 0 geflohen", "Counted from victory 22: 1 won, 0 lost, 0 fled"][i], lang + ": alter Stand " + str(n))
		var m := mitte()
		n = abschnitt(Spielauszug.text(held(m), m, "cave"), "kaempfe")
		var krogg := Brs.stufe("bugbear")
		pruefe(n.size() > 1 and n[0] == ["Insgesamt: 8 gewonnen, 5 verloren, 2 geflohen", "In total: 8 won, 5 lost, 2 fled"][i], lang + ": Summe " + str(n))
		pruefe(n.size() > 1 and n[1] == ["Verloren – %s: 3 (Stufe 3 gegen %d: 3×)", "Lost – %s: 3 (level 3 vs %d: 3×)"][i] % [Brs.name("bugbear", i), krogg], lang + ": Krogg " + str(n))
		pruefe(n.has(["Verloren – %s: 1 (Stufe 1 gegen %d, 3 Gegner: 1×)", "Lost – %s: 1 (level 1 vs %d, 3 foes: 1×)"][i] % [Brs.name("wolf", i), Brs.stufe("wolf")]), lang + ": Rudel " + str(n))
		pruefe(n.size() > 1 and n[-1] == ["Begegnet, nie besiegt: ", "Met, never beaten: "][i] + ["Krogg der Grobian, Riesenspinne", "Giant Spider, Krogg the Brute"][i], lang + ": nie besiegt " + str(n))
		# mehrere Stufenpaare in einer Zeile, der Reihe nach
		kaempfe(m, 4, "KROGG", ["LOST"])
		n = abschnitt(Spielauszug.text(held(m), m, "cave"), "kaempfe")
		pruefe(n.size() > 1 and n[1].ends_with(["(Stufe 3 gegen %d: 3×; Stufe 4 gegen %d: 1×)", "(level 3 vs %d: 3×; level 4 vs %d: 1×)"][i] % [krogg, krogg]), lang + ": Stufenpaare " + str(n))
		# zwei Schwierigkeiten: je eine Zeile
		m.schwierigkeit = "leicht"
		kaempfe(m, 4, "KROGG", ["WON"])
		n = abschnitt(Spielauszug.text(held(m), m, "cave"), "kaempfe")
		pruefe(n.size() > 2 and n[1].contains(Schwierigkeit.name_stufe("leicht") + ": 1 ") and n[2].contains(Schwierigkeit.name_stufe("schwer") + ": 8 "), lang + ": Schwierigkeiten " + str(n))
		# alle Gegner der Karte, jeder gewonnen, verloren, geflohen: alle Niederlagen stehen da, der Rest als Summe; nichts geht verloren
		for g: String in Streuner.GRUPPE.values(): kaempfe(m, 2, g, ["WON", "LOST", "FLED"])
		n = abschnitt(Spielauszug.text(held(m), m, "cave"), "kaempfe")
		var verloren := 0
		for x: String in n: verloren += int(x.begins_with(["Verloren", "Lost"][i]))
		pruefe(verloren == Streuner.GRUPPE.size(), lang + ": Niederlagen fehlen, %d Zeilen" % verloren)
		pruefe(Array(n).any(func(x: String) -> bool: return x.begins_with(Sprache.t(Spielauszug.WORT["rest"]))), lang + ": Rest fehlt " + str(n))
		# nur Siege gegen alle: der Abschnitt bleibt kurz
		var s := neu("Mensch", "Wanderer")
		for g: String in Streuner.GRUPPE.values(): kaempfe(s, 2, g, ["WON"])
		n = abschnitt(Spielauszug.text(held(s), s, "cave"), "kaempfe")
		pruefe(n.size() == Spielauszug.KAMPFZEILEN, lang + ": %d Zeilen Kämpfe" % n.size())

func fertig() -> Zustand:
	var z := mitte()
	z.brs_stufe["stufe"] = Brs.hoechste_stufe()
	z.schwierigkeit = "leicht"
	for f: String in [Geschichte.KROGG_DEFEATED, Geschichte.SMOKE_GIVEN, Geschichte.GATE_OPEN, Geschichte.GRAK_DEFEATED, Geschichte.LYRA_RESCUED,
		Geschichte.CHAPTER1_DONE, Geschichte.GRIMFANG_DEFEATED, Geschichte.CAMP_TOLD]: z.setze(f)
	for j: Dictionary in Auftraege.alle():
		for s: String in ["job_%s", "job_%s_seen", "job_%s_done"]: z.setze(s % j["id"])
	return z

func titel(id: String) -> String: return Sprache.t(Auftraege.von(id)["titel"])

## die Zeilen unter der Überschrift [wort] bis zur nächsten Leerzeile
func abschnitt(t: String, wort: String) -> PackedStringArray:
	var i := t.find("\n" + Sprache.t(Spielauszug.WORT[wort]).to_upper() + "\n")
	return t.substr(i + 1).get_slice("\n\n", 0).split("\n").slice(1) if i >= 0 else PackedStringArray()

## die antippbare Zeile mit der Aufschrift [wort] im Reiter, oder null
func knopf(m: Menue, wort: String) -> Control:
	for l: Label in m.inhalt.find_children("*", "Label", true, false):
		if l.text == wort:
			var c: Node = l
			while c != null and not c is PanelContainer: c = c.get_parent()
			return c
	return null

func tippe(m: Menue, wort: String) -> void:
	var k := knopf(m, wort)
	pruefe(k != null, "Knopf „%s“ fehlt" % wort)
	if k == null: return
	for an: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = an
		e.position = k.size / 2
		k.gui_input.emit(e)
	for i in 4: await process_frame

## das Feld mit dem Text [t]; die Anzeige hält die letzten Wörter mit einem festen Leerzeichen zusammen (Spielstaende.ohne_waise)
func textzeile(m: Menue, t: String) -> Label:
	for l: Label in m.inhalt.find_children("*", "Label", true, false):
		if l.text.replace("\u00a0", " ") == t: return l
	return null

## nichts ragt seitlich über den Rollbereich, kein Wort ist abgeschnitten
func passt(m: Menue, was: String) -> void:
	var rand := m.rolle.get_global_rect()
	pruefe(m.inhalt.size.x <= rand.size.x + 1.0, was + ": Reiter breiter als der Schirm (%.0f von %.0f)" % [m.inhalt.size.x, rand.size.x])
	for l: Label in m.inhalt.find_children("*", "Label", true, false):
		if not l.is_visible_in_tree(): continue
		var k := l.get_global_rect()
		pruefe(k.position.x >= rand.position.x - 1.0 and k.end.x <= rand.end.x + 1.0, was + ": „%s“ ragt hinaus" % l.text.left(40))
		var f := l.get_theme_font("font")
		for w: String in l.text.replace("\n", " ").split(" "):
			pruefe(f.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x <= l.size.x + 1.0, was + ": „%s“ bricht im Wort" % w)

## Leben, Schutzwert, Schaden im Auszug wie im Reiter „Held“ gezeigt
func heldenblatt(m: Menue, was: String) -> void:
	var da := PackedStringArray()
	m.hw.leben -= 3   # verletzt: jetzt und höchstens sind verschieden
	var t := Spielauszug.text(m.hw, m.z, "cave")
	m.reiter = "held"; m.baue()
	for l: Label in m.inhalt.find_children("*", "Label", true, false): da.append(l.text.replace("\u00a0", " "))
	var blatt := "\n".join(da)
	for k: String in ["schutz", "schaden"]:
		var wort := String(Menue.KAMPFWERT[k][0 if Sprache.aktiv() == "de" else 1])
		var treffer := RegEx.create_from_string("(?m)^%s: (\\d+)$" % wort).search(t)
		pruefe(treffer != null and blatt.contains("%s %s " % [wort, treffer.get_string(1)]), was + ": %s nicht wie im Heldenblatt" % wort)
	var leben := RegEx.create_from_string("(?m)^%s: (\\d+ / \\d+)$" % Sprache.u("hp")).search(t)
	pruefe(leben != null and da.has(leben.get_string(1)), was + ": Leben nicht wie im Heldenblatt")
	m.hw.leben += 3
	m.reiter = "system"; m.baue()

func bild(ordner: String, name_: String) -> void:
	if ordner == "": return
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ordner + "/" + name_ + ".png")
	print("BILD ", name_)

func menue(ordner: String) -> void:
	root.size = Vector2i(540, 1170)
	var deckel := Stil.schrift_vom_handy(INF)
	var sp := Stil.SP / Stil.schriftfaktor
	for lang: String in ["de", "en"]:
		for fak: float in [1.0, deckel]:
			Sprache.lang = lang
			Stil.schriftfaktor = fak; Stil.SP = sp * fak
			var w := "Menü %s %.1f" % [lang, fak]
			var z := mitte()
			var hw := held(z)
			var m := Menue.new(hw, z)
			m.ort = {"karte": "cave", "x": 1, "y": 1, "blick": "UP"}
			m.reiter = "system"
			root.add_child(m)
			for i in 4: await process_frame
			var vorher := JSON.stringify([z.als_daten(), hw.als_daten()])
			var i_de := 0 if lang == "de" else 1
			var zeigen: String = ["Spielbericht zeigen …", "Show game report…"][i_de]
			var zu: String = ["Spielbericht schließen", "Hide game report"][i_de]
			var kopie: String = ["Spielbericht kopieren", "Copy game report"][i_de]
			var geraet := knopf(m, ["Gerät zeigen …", "Show device…"][i_de])
			var mein := knopf(m, zeigen)
			pruefe(geraet != null and mein != null and mein.get_index() == geraet.get_index() + 1, w + ": der Knopf steht nicht direkt beim Geräte-Knopf")
			pruefe(knopf(m, kopie) == null, w + ": Kopieren vor dem Zeigen")
			pruefe(mein != null and mein.size.y >= 48.0 * AktionsKnopf.DP - 1.0, w + ": Tippfläche zu niedrig")
			passt(m, w + " zu")
			heldenblatt(m, w)
			for i in 4: await process_frame
			m.rolle.scroll_vertical = int(m.inhalt.size.y)
			await bild(ordner, "knoepfe_%s_%d" % [lang, roundi(fak * 100)])
			await tippe(m, zeigen)
			var soll := Spielauszug.text(hw, z, "cave", m.ort)
			pruefe(soll.contains([", Feld 1/1\n", ", tile 1/1\n"][i_de]) and soll.contains("4812\n"), w + ": Feld oder Schritte fehlen")
			pruefe(soll.contains("%s: %s\n" % [Sprache.t(Spielauszug.WORT["kampftempo"]), Menue.KAMPFTEMPO[i_de][Bedienung.tempo]]), w + ": Kampftempo fehlt")
			var feld := textzeile(m, soll)
			pruefe(feld != null, w + ": der Auszug steht nicht ganz im Menü")
			pruefe(knopf(m, zeigen) == null and knopf(m, zu) != null, w + ": Aufschrift nach dem Öffnen")
			passt(m, w + " offen")
			if feld != null:
				m.rolle.scroll_vertical = int(m.inhalt.size.y)
				await bild(ordner, "auszug_ende_%s_%d" % [lang, roundi(fak * 100)])
				m.rolle.scroll_vertical = int(knopf(m, zu).position.y)
				await bild(ordner, "auszug_anfang_%s_%d" % [lang, roundi(fak * 100)])
				m.rolle.scroll_vertical += int(m.rolle.size.y * 0.7)
				await bild(ordner, "auszug_kaempfe_%s_%d" % [lang, roundi(fak * 100)])
			if DisplayServer.get_name() == "headless":   # mit Fenster würde der Test die Zwischenablage des Rechners überschreiben
				await tippe(m, kopie)
				pruefe(m.meldung_.visible and m.meldung_.text == ["Spielbericht kopiert.", "Game report copied."][i_de], w + ": keine Meldung nach dem Kopieren")
			await tippe(m, zu)
			pruefe(textzeile(m, soll) == null and knopf(m, kopie) == null, w + ": der Auszug geht nicht zu")
			pruefe(vorher == JSON.stringify([z.als_daten(), hw.als_daten()]), w + ": der Spielstand hat sich geändert")
			m.queue_free()
			await process_frame
	Stil.schriftfaktor = 1.0; Stil.SP = sp

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	Sprache.lade()
	var faelle := {"neu": [neu("Mensch", "Wanderer"), "village"], "mitte": [mitte(), "cave"], "fertig": [fertig(), "temple"]}
	for lang: String in ["de", "en"]:
		Sprache.lang = lang
		for wer: String in faelle:
			var z: Zustand = faelle[wer][0]
			var karte := String(faelle[wer][1])
			var hw := held(z)
			var vorher := JSON.stringify([z.als_daten(), hw.als_daten()])
			var t := Spielauszug.text(hw, z, karte)
			var w := "%s %s: " % [lang, wer]
			if OS.get_cmdline_user_args().has("--zeigen"): print("--- ", w, "\n", t, "\n---")
			pruefe(vorher == JSON.stringify([z.als_daten(), hw.als_daten()]), w + "der Spielstand hat sich geändert")
			pruefe(t.length() > 0 and t.length() < HOECHSTENS, w + "Länge %d" % t.length())
			pruefe(not t.containsn(EIGEN), w + "Name des Helden im Text")
			for n: String in WIE_WORT:
				z.name = n; hw.name = n
				pruefe(Spielauszug.text(hw, z, karte) == t, w + "Text ändert sich mit dem Namen „%s“" % n)
			z.name = EIGEN; hw.name = EIGEN
			for s: String in ["{", "}", "%d", "%s", "res://", "user://", "null", "\\", OS.get_model_name(), str(Time.get_date_dict_from_system()["year"])]:
				pruefe(s == "" or not t.contains(s), w + "„%s“ im Text" % s)
			for s: String in [Schwierigkeit.name_stufe(z.schwierigkeit), ErschaffungBrs.volk_name(hw.volk), ErschaffungBrs.herkunft_name(hw.herkunft),
				ErschaffungBrs.heldenstufe(z.stufe()), "%s: %d" % [Sprache.u("gold"), z.gold], Spielstaende.gespielt(z.gespielt_ms, lang == "de"),
				Spielauszug._ortsname(karte), Sprache.t(Geschichte.ziel(z))]:
				pruefe(s != "" and t.contains(s), w + "„%s“ fehlt" % s)
			for g: String in BrsHeld.grundwerte():
				pruefe(t.contains("\n%s: %d\n" % [ErschaffungBrs.tx(ErschaffungBrs.GRUNDWERT[g]), hw.wert(g)]), w + "Grundwert %s fehlt" % g)
			var f: Dictionary = z.brs["fertigkeiten"]
			pruefe(not f.is_empty() and abschnitt(t, "fertigkeiten").size() == f.size(), w + "Fertigkeiten nicht vollständig")
			pruefe(hw.waffe() != null and t.contains(Beute.name(hw.waffe())), w + "Waffe fehlt")
		# die Aufträge des mittleren Helden: je einer erledigt, angenommen, gelesen; was er nicht gefunden hat, nur als Zahl
		var m: Zustand = faelle["mitte"][0]
		var tm := Spielauszug.text(held(m), m, "cave")
		pruefe(abschnitt(tm, "erledigt") == PackedStringArray([titel("ring")]), lang + ": erledigt ist " + str(abschnitt(tm, "erledigt")))
		var offen := abschnitt(tm, "offen")
		pruefe(offen.size() == 2 and offen[1].begins_with(titel("pelts") + ": 2 "), lang + ": offen ist " + str(offen))
		var liegt := abschnitt(tm, "liegt")
		pruefe(liegt.size() == 2 and liegt[0] == titel("tusks"), lang + ": nicht angenommen ist " + str(liegt))
		for j: Dictionary in Auftraege.alle():
			if not m.has("job_%s_seen" % j["id"]): pruefe(not tm.contains(Sprache.t(j["titel"])), lang + ": verrät „%s“" % Sprache.t(j["titel"]))
		for c: Dictionary in Chronik.auftraege():
			if not Chronik.gegeben(String(c["id"]), m): pruefe(not tm.contains(Sprache.t(c["titel"])), lang + ": verrät „%s“" % Sprache.t(c["titel"]))
		m.dazu("wolf_pelt", 1)
		pruefe(Spielauszug.text(held(m), m, "cave").contains(titel("pelts") + ": " + Sprache.t(Spielauszug.WORT["bereit"])), lang + ": bereit zur Abgabe fehlt")
		m.weg("wolf_pelt", 1)
		var z_f: Zustand = faelle["fertig"][0]
		pruefe(abschnitt(Spielauszug.text(held(z_f), z_f, "temple"), "liegt") == PackedStringArray([Sprache.t(Spielauszug.WORT["keine"])]), lang + ": am Ende liegt noch etwas")
	zaehlung()
	var ordner := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--bilder="): ordner = a.trim_prefix("--bilder=")
	await menue(ordner)
	print("SPIELAUSZUG %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
