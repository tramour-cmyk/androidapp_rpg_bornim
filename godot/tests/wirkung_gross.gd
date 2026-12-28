extends "res://tests/am_zug_565.gd"
# Wirkung-Anzeige bei großer Schrift (Gegenlesen 26.12. nach der Abnahme des Chefs): Probekampf (Held FIGHTER, Söldner FIGHTER,
# Wölfe, Saat 7, 1080 × 2340) mit der größten Schrift des Handys (2,0), wie das Spiel sie annimmt: gedeckelt bei 1,3 (Chef 28.12., Stil.schrift_vom_handy), der Held mit acht und mit
# fünfzehn Wirkungen (acht Zustände, zwei Tränke, fünf gute Wirkungen), die Wölfe mit je zwei.
# (1) Das Erklärfenster mit allen Wirkungen bleibt unter der Kopfzeile (kampf_ui.oben_frei) und über den Schaltern; passt der Text
#     nicht, rollt er zeilenweise bis zur letzten Zeile (kampf_ui.tip_rolle).
# (2) Die Zeichen der Gegner liegen in Ruhe auf keiner Ansage und nicht aufeinander.
# (3) Die Zeile im Kasten läuft auch mit zweistelligem „+N“ nicht über, und nichts fehlt; sie ist so hoch wie bei Schrift 1,0.
# (4) Ein Gefallener trägt keine Zeichen mehr.
# (5) Rechte Maustaste und Mausrad öffnen das Erklärfenster nicht, die linke Taste öffnet es.
# Zeilen „WIRKGROSS …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/wirkung_gross.gd

const Mars = preload("res://regeln/mars.gd")
const HANDY := 2.0     # größte Stufe des Handys; das Spiel deckelt sie (Chef 28.12., werte.json „anzeige“ „schrift_hoechstens“)
var FAKTOR := 1.0      # die Schrift, die das Spiel daraus macht (Stil.schrift_vom_handy)
const ZUSTAENDE := ["STUN", "POISON", "BLEED", "BURN", "BLIND", "SLOW", "WEAK", "DRUNK"]


func _pruef(ok: bool, was: String) -> void:
	print("WIRKGROSS %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _zeile(k: Variant) -> Wirkzeichen.Zeile:
	var v: Node = k.ui.party_row.get_child(0).get_child(0)
	return v.get_child(v.get_child_count() - 1) as Wirkzeichen.Zeile


## setzt dem Helden [n] Wirkungen: erst Zustände und Tränke, ab der elften die guten Wirkungen
func _held(k: Variant, n: int) -> void:
	var h: Variant = k.mars.find("hero")
	h.status.clear()
	for i in mini(n, 6):
		h.status[ZUSTAENDE[i]] = 2
	h.trank = {"Steinhaut": {"runden": 2, "wirkung": 1.0}, "Berserkertrank": {"runden": 3, "wirkung": 1.0}} if n >= 8 else {}
	var mehr: bool = n > 8
	if mehr:
		h.status["WEAK"] = 2
		h.status["DRUNK"] = Mars.LASTING
	h.bann_genutzt = mehr
	h.haut_genutzt = mehr
	h.beistand = 4 if mehr else 0
	h.schildwall = mehr
	k.mars.fed = mehr
	k.shown["status"] = k.mars._statuses()


## das Erklärfenster mit allen Wirkungen des Helden: in den Grenzen, und rollbar bis zur letzten Zeile
func _fenster(k: Variant, n: int) -> void:
	var ui: Variant = k.ui
	var text: String = ui.wirk_text("hero")
	ui.show_tip(text)
	for i in 3:
		await process_frame
	var oben: float = ui.oben_frei()
	var unten: float = k.scene_rect().size.y
	var r := Rect2(ui.tip.position, ui.tip.size)
	_pruef(text.split("\n").size() == n and ui.tip.visible and r.position.y >= oben - 0.5 and r.end.y <= unten + 0.5,
		"%d Wirkungen: Erklärfenster von %.0f bis %.0f, erlaubt %.0f bis %.0f" % [n, r.position.y, r.end.y, oben, unten])
	var zeilen: int = ui.tip.get_line_count()
	if ui.tip_rollt:
		var sichtbar: int = ui.tip.max_lines_visible
		ui.tip_rolle(ui._tip_zeile() * zeilen)
		_pruef(sichtbar >= 1 and sichtbar < zeilen and ui.tip.lines_skipped == zeilen - sichtbar,
			"%d Wirkungen: %d von %d Zeilen sichtbar, gerollt bis Zeile %d" % [n, sichtbar, zeilen, ui.tip.lines_skipped + sichtbar])
		ui.tip_rolle(-ui._tip_zeile() * zeilen)
		_pruef(ui.tip.lines_skipped == 0, "%d Wirkungen: zurückgerollt an den Anfang" % n)
	else:
		_pruef(ui.tip.max_lines_visible < 0, "%d Wirkungen: alle %d Zeilen passen ohne Rollen" % [n, zeilen])
	ui.tip_schliessen()


## die Zeile im Kasten: nicht breiter als ihr Platz, gezeigte Zeichen und „+N“ ergeben zusammen alle
func _kasten(k: Variant, n: int) -> void:
	var ui: Variant = k.ui
	var alle: Array = ui.wirkungen("hero")
	var platz: float = _zeile(k).size.x
	var l: Array = Wirkzeichen.eine_zeile(ui, alle, platz)
	var felder: Array = l[0]
	var letzter: Array = felder[felder.size() - 1][1]
	var rest: int = int(str(letzter[1]).trim_prefix(Wirkzeichen.PLUS)) if letzter[0] == Wirkzeichen.PLUS else 0
	var gezeigt: int = felder.size() - (1 if rest > 0 else 0)
	var ende: float = (felder[felder.size() - 1][0] as Vector2).x + Wirkzeichen.breit(ui, letzter)
	_pruef(alle.size() == n and gezeigt >= 1 and gezeigt + rest == n and ende <= platz + 0.5,
		"%d Wirkungen: %d Zeichen und „+%d“, Ende bei %.0f von %.0f px" % [n, gezeigt, rest, ende, platz])


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	FAKTOR = Stil.schrift_vom_handy(HANDY)
	Stil.schriftfaktor = FAKTOR
	Stil.SP = AktionsKnopf.DP * 1.04 * FAKTOR
	var p: Variant = load("res://kampf/probe.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.hero_cls = "FIGHTER"
	p.merc_cls = "FIGHTER"
	p.foe = "WOLVES"
	p._start(7)
	while p.fight == null:
		await process_frame
	var k: Variant = p.fight
	await create_timer(2.5).timeout
	if not await _warte(k, "PARTY", "hero"):
		_pruef(false, "der Held kommt an den Zug")
		quit(1)
		return
	var ui: Variant = k.ui
	var m: Variant = k.mars
	m.find("merc").auto = true
	for i in 10:
		await process_frame
	# Bello 26.12., 19:35 (Entwurf vom Chef abgenommen): die Zeile wächst nicht mehr mit der Schrift, sonst verliert die Szene Höhe;
	# die Zahl wächst, soweit sie mit ihrem Rand in die Zeile passt (vorher: Zeile höher als der feste Schritt)
	var zahl: int = Wirkzeichen.schrift(ui)
	var klein: int = int(ui.sp(Wirkzeichen.wert("schrift_sp")) / FAKTOR)
	_pruef(is_equal_approx(Wirkzeichen.hoch(ui), Wirkzeichen.wert("zeile_dp") * ui.dp) and zahl > klein
		and zahl * Wirkzeichen.wert("zahl_hoch") + Wirkzeichen.wert("rand_dp") * ui.dp <= Wirkzeichen.hoch(ui),
		"große Schrift: Zeilenhöhe %.1f px wie in der Regeldatei, die Zahl wächst von %d auf %d px und passt hinein" % [Wirkzeichen.hoch(ui), klein, zahl])
	# (2) Gegner mit je zwei Wirkungen
	var paare: Array = [{"BLEED": 3, "STUN": 1}, {"BURN": 2, "BLEED": 2}, {"POISON": 3, "SLOW": 2}]
	var nr := 0
	for f: Variant in m.fighters():
		if f.side == "FOES":
			f.status = paare[nr % paare.size()]
			nr += 1
	# (1), (3) acht und fünfzehn Wirkungen am Helden
	for n: int in [8, 15]:
		_held(k, n)
		for i in 20:
			await process_frame
		_kasten(k, n)
		await _fenster(k, n)
	# (2) in Ruhe liegt kein Zeichen auf einer Ansage oder einem anderen Zeichen
	var reihen: Array = ui.placed_status
	var frei := reihen.size() == nr
	for i in reihen.size():
		for s: Rect2 in ui.sign_rects:
			if (reihen[i] as Rect2).intersects(s):
				frei = false
		for j in range(i + 1, reihen.size()):
			if (reihen[i] as Rect2).intersects(reihen[j]):
				frei = false
	_pruef(frei, "%d Gegner tragen Zeichen, keines liegt auf einer Ansage oder einem anderen: %s" % [reihen.size(), str(reihen)])
	# (5) nur die linke Taste oder eine Berührung öffnet das Fenster
	var z: Wirkzeichen.Zeile = _zeile(k)
	for taste: int in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_LEFT]:
		ui.tip_schliessen()
		var ev := InputEventMouseButton.new()
		ev.button_index = taste
		ev.pressed = true
		ev.position = z.size / 2
		z._gui_input(ev)
		_pruef(ui.tip_offen == (taste == MOUSE_BUTTON_LEFT), "Maustaste %d: Erklärfenster %s" % [taste, "offen" if ui.tip_offen else "zu"])
	ui.tip_schliessen()
	# (4) gefallen: keine Zeichen mehr, auch keine Tränke und guten Wirkungen
	var merke: int = int(k.shown.hp.get("hero", m.find("hero").hp))
	k.shown.hp["hero"] = 0
	for i in 5:
		await process_frame
	_pruef((ui.wirkungen("hero") as Array).is_empty() and z.gezeigt.is_empty() and ui.wirk_text("hero") == "", "der gefallene Held trägt keine Zeichen: %d" % z.gezeigt.size())
	k.shown.hp["hero"] = merke
	print("WIRKGROSS %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
