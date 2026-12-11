extends SceneTree
# Viktor (Chef 11.12., 06:30: „Wegwerfknopf … Multi-Auswahl … wegwerfen … im Laden … auf einmal verkaufen“): ohne Bild.
# Tasche: „Auswählen“, Kästchen nur an Wählbarem (Questding und Einzelstück ohne), Antippen setzt und nimmt das Häkchen, unten
# „Wegwerfen (n)“ gesperrt bei 0; Wegwerfen nimmt Stapel und Stücke, nie Questding und Einzelstück, auch wenn ihr Schlüssel gewählt ist.
# Vorrat einzeln: „Wegwerfen“ im Fenster, nie beim Questding. Laden: Auswahl auf „Verkaufen“, „Verkaufen (n) · x Gold“, Gold genau
# der Erlös, Rückkauf gefüllt; danach ist die Auswahl beendet.
# Aufruf: im Ordner godot mit -s res://tests/wegwerfen_viktor.gd -> „WEGWERFEN n Fehler“

func _initialize() -> void: _lauf.call_deferred()

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func ding(z: Zustand, base: String, rar := "COMMON", unique: Variant = null) -> Dictionary:
	return z.ausruestung_dazu({"uid": 0, "base": base, "rarity": rar, "ilvl": 1, "plus": 0, "rolls": [], "unique": unique, "name_seed": 0})

func wahlzeilen(m: Node) -> Array:
	return m.find_children("*", "HBoxContainer", true, false).filter(func(h): return h.has_meta("wahl") and not h.is_queued_for_deletion())

func knopf(m: Node, n: String) -> Control:
	for c in m.find_children(n, "", true, false):
		if not c.is_queued_for_deletion(): return c
	return null

func texte(n: Node) -> String:
	return " | ".join(n.find_children("*", "Label", true, false).filter(func(l): return not l.is_queued_for_deletion()).map(func(l): return String(l.text).replace(" ", " ")))

func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	Bedienung.rueckfragen = false
	var z := Zustand.new()
	z.gold = 100
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Zauberlehrling", z.neue_uid)
	var schwert := ding(z, "longsword")
	var kappe := ding(z, "leather_cap", "UNCOMMON")
	var dolch := ding(z, "dagger", "RARE", "dagger_borin")
	z.dazu("potion", 4)
	z.dazu("grak_key", 1)
	pruefe(Menue.questding("grak_key") and not Menue.questding("potion"), "Graks Schlüssel ist Questding, Heiltrank nicht")
	pruefe(Menue.einzelstueck(dolch) and not Menue.einzelstueck(schwert), "Borins Dolch ist Einzelstück")

	# Tasche
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	m.reiter = "tasche"
	m.baue()
	await process_frame
	pruefe(knopf(m, "Auswaehlen") != null, "Tasche: Knopf Auswählen")
	pruefe(texte(m).contains(Menue.last_stueck(schwert)) and texte(m).contains(Menue.last_je("potion")), "Tasche: Gewicht je Gegenstand (%s)" % Menue.last_stueck(schwert))
	pruefe(wahlzeilen(m).is_empty(), "ohne Auswahl keine Kästchen")
	m.auswahl = true
	m.baue()
	await process_frame
	var wz := wahlzeilen(m).map(func(h): return String(h.get_meta("wahl")))
	pruefe(wz.has("d:potion") and wz.has("g:%d" % int(schwert["uid"])) and wz.has("g:%d" % int(kappe["uid"])), "wählbar: Heiltrank, Schwert, Kappe (%s)" % [wz])
	pruefe(not wz.has("d:grak_key") and not wz.has("g:%d" % int(dolch["uid"])), "nicht wählbar: Questding, Einzelstück")
	var w := knopf(m, "WegwerfenAlle")
	pruefe(w != null and not bool(w.get_meta("an")), "Wegwerfen (0) gesperrt")
	m.tippe_zeile("d:potion", "quest", func(): pass)
	m.tippe_zeile("g:%d" % int(schwert["uid"]), "einzel", func(): pass)
	m.tippe_zeile("g:%d" % int(kappe["uid"]), "einzel", func(): pass)
	m.tippe_zeile("g:%d" % int(kappe["uid"]), "einzel", func(): pass)   # zweimal: wieder ab
	await process_frame
	w = knopf(m, "WegwerfenAlle")
	pruefe(w != null and bool(w.get_meta("an")) and texte(w).contains("(5)"), "Wegwerfen (5): 4 Tränke und Schwert (%s)" % [texte(w) if w else ""])
	var gewaehlt_kaestchen := m.find_children("Wahl", "", true, false).filter(func(c): return not c.is_queued_for_deletion() and bool(c.get_meta("gewaehlt")))
	pruefe(gewaehlt_kaestchen.size() == 2, "zwei Häkchen gesetzt (%d)" % gewaehlt_kaestchen.size())
	m.gewaehlt["d:grak_key"] = true   # selbst wenn geschützte Schlüssel hineinkämen
	m.gewaehlt["g:%d" % int(dolch["uid"])] = true
	m.frage_weg_mehrere()
	await process_frame
	pruefe(z.anzahl("potion") == 0 and m.im_beutel(schwert) < 0, "Tränke und Schwert weg")
	pruefe(z.anzahl("grak_key") == 1 and m.im_beutel(dolch) >= 0 and m.im_beutel(kappe) >= 0, "Questding, Einzelstück, Kappe bleiben")
	pruefe(not m.auswahl and m.gewaehlt.is_empty(), "Auswahl danach beendet")
	pruefe(knopf(m, "Auswaehlen") != null, "unten wieder Zurück, oben Auswählen")

	# Vorrat einzeln: Wegwerfen im Fenster, nicht beim Questding
	z.dazu("potion", 3)
	m.baue()
	await process_frame
	m.frage_ding("potion")
	await process_frame
	pruefe(texte(m).contains("WEGWERFEN"), "Heiltrank: Knopf Wegwerfen")
	Bedienung.rueckfragen = true
	m.frage_weg_menge("potion", 2)
	await process_frame
	pruefe(texte(m).contains("WEGWERFEN ×2") and texte(m).contains("3 → 1"), "Mengenwahl: Wegwerfen ×2, Besitz 3 → 1")
	Bedienung.rueckfragen = false
	m.wirf_weg_vorrat("potion", 2)   # die Wahl im Fenster
	m.wirf_weg_vorrat("grak_key", 1)
	pruefe(z.anzahl("grak_key") == 1, "Questding lässt sich auch so nicht wegwerfen")
	pruefe(z.anzahl("potion") == 1, "zwei Tränke weggeworfen, einer bleibt (%d)" % z.anzahl("potion"))
	m.queue_free()
	await process_frame
	var m2 := Menue.new(hw, z)
	root.add_child(m2)
	await process_frame
	m2.reiter = "tasche"
	m2.frage_ding("grak_key")
	await process_frame
	pruefe(not texte(m2).contains("WEGWERFEN"), "Questding: kein Wegwerfen")
	m2.queue_free()

	# Laden
	var t1 := ding(z, "longsword")
	var t2 := ding(z, "leather_cap", "RARE")
	z.dazu("potion", 2)
	var l := LadenSchirm.new(hw, z, Laden.new(["potion"], false))
	root.add_child(l)
	await process_frame
	l.seite = "verkaufen"; l.baue()
	await process_frame
	pruefe(knopf(l, "Auswaehlen") != null, "Laden: Knopf Auswählen auf Verkaufen")
	# Chef 06:37, 06:39: Last im Laden, Gewicht je Gegenstand
	var lk := knopf(l, "Last") as Label
	pruefe(lk != null and lk.text == "Last " + Tragkraft.anzeige(hw, z), "Laden: Last oben (%s)" % [lk.text if lk else ""])
	pruefe(texte(l).contains(Menue.last_stueck(t1)) and texte(l).contains(Menue.last_je("potion")), "Laden: Gewicht je Gegenstand")
	var la := Menue.last_aenderung(hw, z, -Tragkraft.last_gear(t1))
	var vor_ := ceili(Tragkraft.last(hw, z) - 0.001)
	var nach_ := ceili(Tragkraft.last(hw, z) - Tragkraft.last_gear(t1) - 0.001)
	pruefe(la.text.replace("\u00a0", " ") == "Last: %d → %d / %d" % [vor_, nach_, Tragkraft.grenze(hw, z)] and nach_ < vor_, "Last vorher → nachher beim Verkauf sinkt (%s)" % la.text)
	var lk2 := Menue.last_aenderung(hw, z, 0.3)
	pruefe(lk2.text.contains(","), "kleine Änderung mit Nachkommastelle (%s)" % lk2.text)
	lk2.free()
	la.free()
	l.auswahl = true; l.baue()
	await process_frame
	var lz := wahlzeilen(l).map(func(h): return String(h.get_meta("wahl")))
	pruefe(lz.has("d:potion") and lz.has("g:%d" % int(t1["uid"])) and not lz.has("g:%d" % int(dolch["uid"])), "Laden: Trank und Schwert wählbar, Einzelstück fehlt wie bisher")
	l.tippe_zeile("d:potion", "", func(): pass)
	l.tippe_zeile("g:%d" % int(t1["uid"]), "", func(): pass)
	l.tippe_zeile("g:%d" % int(t2["uid"]), "", func(): pass)
	await process_frame
	var erw := Laden.verkaufspreis(hw, "potion") * 3 + Laden.verkaufspreis_von(hw, t1) + Laden.verkaufspreis_von(hw, t2)
	var v := knopf(l, "VerkaufenAlle")
	pruefe(v != null and bool(v.get_meta("an")) and texte(v).contains("(5)") and texte(v).contains(str(erw)), "Verkaufen (5) · %d Gold (%s)" % [erw, texte(v) if v else ""])
	var vorher := z.gold
	l.frage_verkauf_mehrere()
	await process_frame
	pruefe(z.gold == vorher + erw, "Gold %d → %d" % [vorher, z.gold])
	pruefe(z.anzahl("potion") == 0 and l.im_beutel(t1) < 0 and l.im_beutel(t2) < 0 and z.anzahl("grak_key") == 1, "verkauft, Questding bleibt")
	pruefe(l.laden.rueckkauf.size() == 3, "Rückkauf: drei Einträge (%d)" % l.laden.rueckkauf.size())
	pruefe(not l.auswahl and knopf(l, "VerkaufenAlle") == null, "nach dem Verkauf Auswahl beendet")
	print("WEGWERFEN %d Fehler" % fehler)
	quit(1 if fehler else 0)
