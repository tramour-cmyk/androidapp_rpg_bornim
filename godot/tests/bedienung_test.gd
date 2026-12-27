extends SceneTree
# 399.1 ohne Bild: Bedienung aus dem Menue System wie alt (MenuSigns.kt „Bedienung“, „Rückfragen“): nur Wischen (663, kein
# Steuerkreuz), Aktionsknopf links, Joystick-Ring, Renntaste, Karte näher,
# Rückfragen beim Wegwerfen und im Laden, gespeichert. Aufruf: im Ordner godot mit -s res://tests/bedienung_test.gd
# Tests sichten (Chef 08.12.): Ladenfenster seit 549a (5a17827161) schwarz deckend (menue.gd:632), Knöpfe PanelContainer (spielstaende.gd:481); Helfer wie kopffeld_605

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if ist != soll:
		fehler += 1
		print("FALSCH ", was, ": ", ist, " statt ", soll)

func _initialize() -> void: _lauf.call_deferred()

func tipp(n: Control, p: Vector2, an: bool) -> void:
	var t := InputEventScreenTouch.new()
	t.position = p; t.pressed = an; t.index = 0
	n._gui_input(t)

func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	Bedienung.lade()
	var vorher := {}
	for k in ["ring", "lauf_taste", "links", "karte_nah", "rueckfragen"]: vorher[k] = Bedienung._wert(k)
	Bedienung.ring = 1; Bedienung.lauf_taste = false; Bedienung.links = false
	Bedienung.karte_nah = false; Bedienung.rueckfragen = true
	var dp := AktionsKnopf.DP
	var ui := Steuerung.new()
	root.add_child(ui)
	await process_frame
	var js := []
	ui.joystick.connect(func(v): js.append(v))
	var lauf := []
	ui.laufen.connect(func(an): lauf.append(an))
	var tipps := []
	ui.tippen.connect(func(p): tipps.append(p))
	# Wischen: ohne Angebot kein Knopf; Angebot rechts unten, 22 dp vom Rand
	pruefe("Wischen ohne Angebot", [ui.aktion_knopf.visible, ui.lauf_knopf.visible], [false, false])
	ui.biete_an("ENTER", "Laden")
	pruefe("Wischen Angebot", [ui.aktion_knopf.visible, ui.ort_schild.visible, ui.aktion_knopf.anchor_left], [true, true, 1.0])
	pruefe("Wischen rechts", Vector2(ui.aktion_knopf.offset_left, ui.aktion_knopf.offset_top).is_equal_approx(Vector2(-98, -98) * dp), true)   # vom Anker aus (t139)
	pruefe("Ring Normal", ui.JOY, 94.0 * dp)
	# Linkshaender: Knopf und Schild links
	Bedienung.links = true; Bedienung.ring = 0; Bedienung.lauf_taste = true
	ui.richte_ein()
	pruefe("links Knopf", [ui.aktion_knopf.anchor_left, Vector2(ui.aktion_knopf.offset_left, ui.aktion_knopf.offset_top).is_equal_approx(Vector2(22, -98) * dp)], [0.0, true])
	pruefe("links Schild", [ui.ort_schild.anchor_left, is_equal_approx(ui.ort_schild.offset_left, 106 * dp)], [0.0, true])
	pruefe("Ring Fein", ui.JOY, 76.0 * dp)
	pruefe("Renntaste da", ui.lauf_knopf.visible, true)
	ui.lauf_knopf.button_down.emit(); ui.lauf_knopf.button_up.emit()
	pruefe("Renntaste schaltet an", [lauf, ui.lauf_knopf.matt], [[true], false])
	ui.lauf_knopf.button_down.emit(); ui.lauf_knopf.button_up.emit()
	pruefe("Renntaste schaltet aus", lauf, [true, false])
	lauf.clear()
	# 663 (Chef 08.11., 15:24): nur Touch, kein Steuerkreuz und keine Knopfleiste; ein Finger auf der Welt tippt (hingehen)
	pruefe("kein Steuerkreuz", ui.find_children("*", "", true, false).filter(func(n): return String(n.name).to_lower().contains("kreuz")).size(), 0)
	var w := InputEventScreenTouch.new()
	w.position = Vector2(300, 400); w.pressed = true; w.index = 0
	ui._unhandled_input(w)
	w = w.duplicate(); w.pressed = false
	ui._unhandled_input(w)
	pruefe("Tippen geht hin", tipps.size(), 1)
	# im Gespraech kein Aktionsknopf und keine Renntaste; Weiter schaltet die Zeile weiter, das Textfeld steht unten
	var gelesen := [0]
	ui.gelesen.connect(func(): gelesen[0] += 1)
	ui.sage([{"text": "Eins"}])
	pruefe("Gespräch ohne Knöpfe", [ui.aktion_knopf.visible, ui.lauf_knopf.visible], [false, false])
	ui.naechste()
	pruefe("Weiter schliesst", [ui.textfeld.visible, gelesen[0]], [false, 1])
	pruefe("Textfeld unten", ui.textfeld.offset_bottom, -60.0)
	# Karte näher: 5,6 statt 6,75 Kacheln quer
	var k := Kamera.new()
	root.add_child(k)
	Bedienung.karte_nah = true
	k.fern_neu()
	pruefe("Karte näher", is_equal_approx(k.zoom, Kamera.FERN * 5.6 / 6.75), true)
	Bedienung.karte_nah = false
	k.fern_neu()
	pruefe("Karte normal", is_equal_approx(k.zoom, Kamera.FERN), true)
	k.free()
	# Rückfragen aus: Wegwerfen ohne Frage
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Mira", "Elf", "Zauberlehrling", z.neue_uid)
	z.beutel.append(Beute.erzeuge_mit_uid(KotlinZufall.new(42), z.neue_uid, 3, "RARE", "WIZARD"))
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	m.frage_wegwerfen(z.beutel[0])
	pruefe("Rückfrage an: fragt", z.beutel.size(), 1)
	Bedienung.rueckfragen = false
	m.frage_wegwerfen(z.beutel[0])
	pruefe("Rückfrage aus: weg", z.beutel.size(), 0)
	# Menue zeigt Bedienung; Antippen wechselt und speichert
	m.reiter = "system"; m.baue()
	await process_frame
	var aktion: Array = Spielstaende.einstell_zeilen(m.inhalt).map(func(n): return n.get_meta("einstell")).filter(func(b): return b.wort == "Aktion")   # Chef 27.12. (ein Stil): Einstellzeilen statt runder Zeichen
	pruefe("Menue Aktion", aktion.size(), 1)
	if aktion.size() == 1:
		aktion[0].tat.call()
		pruefe("Menue Aktion wechselt", Bedienung.links, false)
		Bedienung.geladen = false
		Bedienung.links = true
		Bedienung.lade()
		pruefe("gespeichert", Bedienung.links, false)
	var zk: Array = Spielstaende.einstell_zeilen(m.inhalt).map(func(n): return n.get_meta("einstell"))
	pruefe("Menue ohne Wahl der Steuerung, mit Joystick (663)", [zk.filter(func(b): return b.wort == "Steuerung").size(), zk.filter(func(b): return b.wort == "Joystick").size()], [0, 1])
	m.free()
	# Laden (416.3: ladenschirm.gd wie ShopScreen.kt): Seltenes verkaufen fragt noch einmal; „Abbrechen“ laesst es, „Verkaufen“ verkauft
	Bedienung.rueckfragen = true
	z.beutel.append(Beute.erzeuge_mit_uid(KotlinZufall.new(7), z.neue_uid, 3, "RARE", "WIZARD"))
	z.beutel.append(Beute.erzeuge_mit_uid(KotlinZufall.new(8), z.neue_uid, 3, "COMMON", "WIZARD"))
	z.beutel.append(Beute.erzeuge_mit_uid(KotlinZufall.new(9), z.neue_uid, 3, "COMMON", "WIZARD"))
	var ls := LadenSchirm.new(hw, z, Laden.new(["potion"], false))
	root.add_child(ls)
	await process_frame
	pruefe("Laden ganzer Schirm", ls.get_global_rect().size.y >= root.get_visible_rect().size.y * 0.9, true)
	for sw in ["verkaufen", "kaufen"]:
		ls.seite = sw; ls.baue(); await process_frame
	# Kaufen: ohne Gold matt; mit Gold nach dem Kasten gekauft
	z.gold = 0
	var ware: Array = Laden.ware(z, hw)
	if ware.is_empty(): fehler += 1; print("FALSCH keine Ware")
	else:
		ls.stueck(ware[0], true)
		var ok: Array = kasten(ls).filter(func(b): return KH.text(b).begins_with("KAUFEN"))
		pruefe("Kaufen matt ohne Gold", [ok.size(), not KH.an(ok[0]) if ok.size() > 0 else false], [1, true])
		await druecke(ls, "ABBRECHEN")
		z.gold = 100000
		var n0 := z.beutel.size()
		ls.stueck(ware[0], true)
		pruefe("noch nicht gekauft", z.beutel.size(), n0)
		await druecke(ls, "KAUFEN")
		pruefe("gekauft", z.beutel.size(), n0 + 1)
		z.beutel.remove_at(z.beutel.size() - 1)
	var g_selten: Dictionary = z.beutel.filter(func(x): return String(x["rarity"]) == "RARE")[0]
	# erst der Kasten mit dem Stueck (gearDialog), „Verkaufen“ darin fragt bei Seltenem noch einmal
	ls.stueck(g_selten, false)
	pruefe("Laden Kasten", [kasten(ls).size(), z.beutel.size()], [2, 3])
	await druecke(ls, "ABBRECHEN")
	pruefe("Kasten Abbrechen", [kasten(ls).size(), z.beutel.size()], [0, 3])
	ls.stueck(g_selten, false)
	await druecke(ls, "VERKAUFEN")
	pruefe("Laden fragt", [kopf_offen(ls), z.beutel.size()], ["WIRKLICH VERKAUFEN?" if Sprache.aktiv() == "de" else "REALLY SELL?", 3])
	await druecke(ls, "ABBRECHEN")
	pruefe("Abbrechen", [kasten(ls).size(), z.beutel.size()], [0, 3])
	ls.stueck(g_selten, false)
	await druecke(ls, "VERKAUFEN")
	await druecke(ls, "VERKAUFEN")
	pruefe("Verkaufen nach Frage", [z.beutel.size(), kasten(ls).size()], [2, 0])
	# Gewoehnliches: Kasten, dann sofort verkauft
	var gold0 := z.gold
	ls.stueck(z.beutel.filter(func(x): return String(x["rarity"]) == "COMMON")[0], false)
	await druecke(ls, "VERKAUFEN")
	pruefe("Gewöhnliches nach Kasten", [z.beutel.size(), z.gold > gold0, kasten(ls).size()], [1, true, 0])
	z.beutel.append(Beute.erzeuge_mit_uid(KotlinZufall.new(10), z.neue_uid, 3, "COMMON", "WIZARD"))
	ls.alle_gewoehnlichen(z.beutel.filter(func(x): return String(x["rarity"]) == "COMMON"))
	pruefe("Gewöhnliche fragt", [kasten(ls).size() > 0, z.beutel.size()], [true, 2])
	await druecke(ls, "VERKAUFEN")
	pruefe("Gewöhnliche verkauft", z.beutel.size(), 0)
	z.dazu("wolf_pelt", 3)
	ls.menge("wolf_pelt", false, 1)
	await druecke(ls, "ALLE")
	await druecke(ls, "VERKAUFEN")
	pruefe("Alle Felle fragt", [kasten(ls).size() > 0, z.anzahl("wolf_pelt")], [true, 3])
	await druecke(ls, "VERKAUFEN")
	pruefe("Alle Felle verkauft", z.anzahl("wolf_pelt"), 0)
	z.dazu("wolf_pelt", 3)
	Bedienung.rueckfragen = false
	ls.menge("wolf_pelt", false, 1)
	await druecke(ls, "ALLE")
	await druecke(ls, "VERKAUFEN")
	pruefe("Rückfragen aus: sofort", [kasten(ls).size(), z.anzahl("wolf_pelt")], [0, 0])
	pruefe("Notiz unten", ls.notiz.text != "", true)
	ls.queue_free()
	for kk in vorher:
		match kk:
			"ring": Bedienung.ring = vorher[kk]
			"lauf_taste": Bedienung.lauf_taste = vorher[kk]
			"links": Bedienung.links = vorher[kk]
			"karte_nah": Bedienung.karte_nah = vorher[kk]
			"rueckfragen": Bedienung.rueckfragen = vorher[kk]
	Bedienung.speichere()
	print("BEDIENUNG %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

# 416.3: die Knoepfe des obersten offenen Fensters im Ladenschirm. 549a: das Fenster (Menue.fenster, menge_c) ist ein schwarzer Schleier
# mit dem Knoten „Fenster“ als Kind des Schirms, das oberste ist das letzte; Knoepfe sind PanelContainer (Spielstaende.knopf), gefunden,
# gelesen und angetippt mit knopf_hilfe.gd (matt: Meta an = false)
const KH := preload("res://tests/knopf_hilfe.gd")

func fenster_offen(m: Node) -> Node:
	var r: Node = null
	for c in m.get_children():
		if c is ColorRect and not c.is_queued_for_deletion() and c.find_child("Fenster", true, false) != null: r = c
	return r

func kasten(m: Node) -> Array:
	var f := fenster_offen(m)
	return KH.alle(f) if f else []

func kopf_offen(m: Node) -> String:
	var f := fenster_offen(m)
	var t := f.find_child("Titel", true, false) if f else null
	return (t as Label).text if t is Label else ""

func druecke(m: Node, anfang: String) -> void:
	var b: Array = kasten(m).filter(func(x): return KH.text(x).begins_with(anfang) and KH.an(x))
	if b.is_empty():
		fehler += 1
		print("FALSCH kein Knopf %s in %s" % [anfang, kasten(m).map(func(x): return KH.text(x))])
		return
	KH.tippe(b[0])
	await process_frame
