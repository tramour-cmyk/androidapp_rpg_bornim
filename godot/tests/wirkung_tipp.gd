extends "res://tests/am_zug_565.gd"
# Wirkung-Anzeige, Tippflächen der drei Reihen unter dem Spielerkasten (Chef 26.12., Daumen auf Telegram zum Entwurf; Bello 19:35,
# Hinweis Gemini): Kerbholz, Handlungen und Schalter sehen niedriger aus (regeln/wirkanzeige.json knopf_sicht_dp), getippt wird
# weiter auf dem Mindestmaß (knopf_tipp_dp, DESIGN-STIL „Tippfläche mindestens 48 dp“). Probekampf (FIGHTER, FIGHTER, Wölfe,
# Saat 7, 1080 × 2340), Held am Zug, mit der Schrift des Spielers aus der Umgebung TIPP_FAKTOR (ohne: 1,0; größte Stufe des Handys: 2,0, das Spiel deckelt sie bei 1,3, Chef 28.12.).
# (1) Jede Schaltfläche der drei Reihen ist mindestens knopf_tipp_dp hoch zu tippen, und ihre Fläche nimmt den Tipp dort wirklich an.
# (2) Die Tippflächen aufeinander folgender Reihen überlappen nicht.
# (3) Sichtbar ist jede Schaltfläche knopf_sicht_dp hoch, höher nur, wenn ihre Schrift es verlangt.
# (4) Der Überstand über der Kerbleiste und unter der Schalterreihe bleibt im Kasten und im Schirm.
# (5) Die Szene verliert bei großer Schrift nichts an die Zeile der Zeichen: die Zeile ist so hoch wie bei Schrift 1,0.
# Zeilen „WIRKTIPP …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/wirkung_tipp.gd

const TOLERANZ := 0.5     # px, Rundung der Behälter


func _pruef(ok: bool, was: String) -> void:
	print("WIRKTIPP %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


## Tippfläche einer Schaltfläche im Schirm
func _flaeche(b: Button) -> Rect2:
	var ueber: float = b.ueber if b is Wirkzeichen.Tippknopf else 0.0
	return Rect2(b.global_position.x, b.global_position.y - ueber, b.size.x, b.size.y + 2.0 * ueber)


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var faktor := float(OS.get_environment("TIPP_FAKTOR")) if OS.get_environment("TIPP_FAKTOR") != "" else 1.0
	faktor = Stil.schrift_vom_handy(faktor)     # Chef 28.12.: das Spiel deckelt die Schrift des Handys (werte.json „anzeige“)
	Stil.schriftfaktor = faktor
	Stil.SP = AktionsKnopf.DP * 1.04 * faktor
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
	var dp: float = ui.dp
	var tipp: float = Wirkzeichen.wert("knopf_tipp_dp") * dp
	var sicht: float = Wirkzeichen.wert("knopf_sicht_dp") * dp
	var reihen: Array = ui.orders.get_children().filter(func(r: Node) -> bool: return r is HBoxContainer)
	_pruef(reihen.size() == 3, "Schrift %.1f: drei Reihen unter dem Spielerkasten (%d)" % [faktor, reihen.size()])
	var oben: Array = []     # je Reihe: oberste Kante der Tippflächen
	var unten: Array = []
	var zahl := 0
	for i in reihen.size():
		var o := INF
		var u := -INF
		for b: Node in reihen[i].get_children():
			if not b is Button:
				continue
			zahl += 1
			var f := _flaeche(b)
			o = minf(o, f.position.y)
			u = maxf(u, f.end.y)
			var eigen: float = (b as Button).get_combined_minimum_size().y
			var mitte: float = b.size.x / 2.0
			var nimmt: bool = b is Wirkzeichen.Tippknopf and b._has_point(Vector2(mitte, -b.ueber + 1.0)) \
					and b._has_point(Vector2(mitte, b.size.y + b.ueber - 1.0)) and not b._has_point(Vector2(mitte, -b.ueber - 1.0)) \
					and not b._has_point(Vector2(mitte, b.size.y + b.ueber + 1.0))
			if f.size.y < tipp - TOLERANZ or not nimmt:
				_pruef(false, "Schrift %.1f Reihe %d „%s“: Tippfläche %.1f px (Mindestmaß %.1f), nimmt den Tipp an den Rändern: %s" % [faktor, i + 1, b.text, f.size.y, tipp, str(nimmt)])
			if absf(b.size.y - maxf(sicht, eigen)) > 1.0 + TOLERANZ:
				_pruef(false, "Schrift %.1f Reihe %d „%s“: sichtbar %.1f px statt %.1f (Regeldatei %.1f, eigene Schrift %.1f)" % [faktor, i + 1, b.text, b.size.y, maxf(sicht, eigen), sicht, eigen])
		oben.append(o)
		unten.append(u)
	_pruef(zahl >= 9, "Schrift %.1f: %d Schaltflächen in den drei Reihen geprüft, Tippfläche mindestens %.1f px (%.0f dp), sichtbar %.1f px (%.0f dp)" %
		[faktor, zahl, tipp, Wirkzeichen.wert("knopf_tipp_dp"), sicht, Wirkzeichen.wert("knopf_sicht_dp")])
	for i in range(1, reihen.size()):
		_pruef(unten[i - 1] <= oben[i] + TOLERANZ, "Schrift %.1f: Tippflächen der Reihen %d und %d überlappen nicht (%.1f bis %.1f)" % [faktor, i, i + 1, unten[i - 1], oben[i]])
	var kasten: Rect2 = (ui.orders.get_parent().get_parent() as Control).get_global_rect()
	_pruef(reihen.size() == 3 and oben[0] >= kasten.position.y - TOLERANZ and oben[0] >= ui.party_row.get_global_rect().end.y - TOLERANZ
		and unten[2] <= kasten.end.y + TOLERANZ and unten[2] <= float(root.size.y) + TOLERANZ,
		"Schrift %.1f: der Überstand bleibt im Kasten (%.1f bis %.1f, Kasten %.1f bis %.1f, Spielerkasten endet %.1f, Schirm %d)" %
		[faktor, oben[0] if not oben.is_empty() else 0.0, unten[2] if unten.size() == 3 else 0.0, kasten.position.y, kasten.end.y, ui.party_row.get_global_rect().end.y, root.size.y])
	var v: Node = ui.party_row.get_child(0).get_child(0)
	var zeile: Control = v.get_child(v.get_child_count() - 1)
	_pruef(zeile is Wirkzeichen.Zeile and absf(zeile.size.y - Wirkzeichen.wert("zeile_dp") * dp) <= 1.0 and Wirkzeichen.schrift(ui) * Wirkzeichen.wert("zahl_hoch") + Wirkzeichen.wert("rand_dp") * dp <= zeile.size.y + TOLERANZ,
		"Schrift %.1f: die Zeile der Zeichen ist %.1f px hoch (Regeldatei %.1f), die Zahl mit %d px passt hinein" % [faktor, zeile.size.y, Wirkzeichen.wert("zeile_dp") * dp, Wirkzeichen.schrift(ui)])
	print("WIRKTIPP %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
