extends SceneTree
# Freier Schirm (Chef 28.12., 17:18 „Clean-Screen-Schalter … dass ich keine Anzeigen kriege“, 18:39 „Dafür soll bitte fast alles
# ausblenden.“; 260, Chef 20.10.: die Wahl wird gespeichert). Am echten Kampfort im Hochformat, mit echten Tipps auf den Schalter:
# (1) an steht alles; (2) aus sind Ansagen, Balken, Namen, Zustände, Zugleiste, Kerben, Prozente, Urteil und Bericht weg; (3) Knöpfe,
# Gruppenkasten, Schalter, „reicht nicht“, Namen bei der Zielwahl, langes Drücken, Daumenmenü und Tasche bleiben; (4) ein Zug und ein
# Abwehrring gehen mit freiem Schirm; (5) die Wahl steht nach dem Neustart; (6) wieder an ist alles wie zuerst.
# Aufruf: im Ordner godot, --headless -s res://tests/freier_schirm.gd   (Exit 0 = alles gut)

const Kerbe = preload("res://regeln/kerbe.gd")
const Mars = preload("res://regeln/mars.gd")
const Probe = preload("res://kampf/probe.gd")
const Merker = preload("res://skripte/bedienung.gd")

var gut := 0
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func ok(bed: bool, was: String) -> void:
	if bed:
		gut += 1
	else:
		fehler += 1
	print("%s %s" % ["gut" if bed else "FALSCH", was])


func _warte(n: int) -> void:
	for i: int in n:
		await process_frame


## wartet, bis der Held am Zug ist und nichts mehr spielt
func _dran(kf: Variant) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 60000:
		if kf.spieler_dran() and kf.mars.current() == kf.mars.by_id("hero"):
			await _warte(20)
			return true
		if kf.spieler_dran() and kf.mars.pilot_next():     # der Söldner spielt selbst
			kf.go_on()
		await process_frame
	return false


func _starte() -> Array:
	var p := Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	p.fight.mars.by_id("merc").auto = true
	p.fight.mars.by_id("hero").max_hp = 9999     # der Zug und der Ring unten sollen den Kampf nicht beenden
	p.fight.mars.by_id("hero").hp = 9999
	return [p, p.fight, await _dran(p.fight)]


func _ende(a: Array) -> void:
	a[1].queue_free()
	a[0].queue_free()
	await _warte(3)


## ein kurzer Tipp mit dem Finger
func _tipp(ui: Variant, p: Vector2) -> void:
	for druck: bool in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = p
		e.pressed = druck
		ui._scene_input(e)
	await _warte(12)


func _plan(kf: Variant, tun: String, ziel: String) -> void:
	kf.ui.kerbe.vs.setzen(kf.mars.by_id("hero"), {"tun": tun, "ziel": ziel, "haltung": Kerbe.WEHR}, ziel)
	await _warte(6)


## die Lage zum Vergleich: der erste Wolf trägt ein Zustandsschild, der zweite hat keine Ansage (seine
## Leiste steht dann allein), der Söldner zwei Kerben am Fuß
func _lage(kf: Variant) -> String:
	var w: Array = kf.mars.all.filter(func(x: Variant) -> bool: return x.side == "FOES" and x.standing())
	kf.shown.status[w[0].id] = {"POISON": 2}
	kf.mars.by_id("merc").gl["marken"] = [Kerbe.M_GESCHLAGEN, Kerbe.M_HALT]
	kf.shown.intents.erase(w[1].id)
	await _plan(kf, Kerbe.WAFFE, w[0].id)
	return w[0].id


## was das Bild gerade trägt
func _bild(ui: Variant) -> Dictionary:
	return {"ansagen": ui.sign_rects.size(), "zeichen": ui.sign_of.size(), "balken": ui.balken_of.size(), "namen": ui.name_rects.size(),
		"zustand": ui.status_rects.size(), "zugleiste": ui.turns_bottom > 0.0, "kerben": ui.kerbe._oben.size(),
		"kerbflaechen": ui.kerbe.holz_rects.size(), "bericht": ui.log_box.visible, "prozente": ui.kerbe.vs.kosten_rect.has_area() or not ui.kerbe.gegner_zeile().is_empty(),     # K1-138: die Chance steht in der Zeile unten
		"menue": not ui.kerbe.gegner_rects.is_empty(),
		"hilfe": ui.hilfe_rect.has_area(), "draufsicht": ui.karte_rect.has_area(), "kasten": roundi(ui.panel.size.y)}


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Merker.DATEI))
	var a: Array = await _starte()
	var kf: Variant = a[1]
	var ui: Variant = kf.ui
	ok(a[2], "der Held ist am Zug")
	if not a[2]:
		quit(1)
		return
	var wolf: String = await _lage(kf)
	var vorher := _bild(ui)
	ok(ui.dice_on and vorher.ansagen > 0 and vorher.balken > 0 and vorher.zustand > 0 and vorher.zugleiste and vorher.kerben > 0 and vorher.bericht
		and vorher.prozente and vorher.menue and vorher.hilfe and vorher.draufsicht, "Vorgabe an, alles steht: %s" % vorher)
	var ring_vor: int = _bodenringe(ui)
	# --- aus
	await _tipp(ui, ui.dice_rect.get_center())
	var aus := _bild(ui)
	ok(not ui.dice_on, "ein Tipp auf den Schalter stellt aus")
	for was: String in ["ansagen", "zeichen", "balken", "namen", "zustand", "kerben", "kerbflaechen"]:
		ok(aus[was] == 0, "aus: %s %d" % [was, aus[was]])
	for was: String in ["zugleiste", "bericht", "prozente", "menue", "hilfe", "draufsicht"]:
		ok(not aus[was], "aus: %s weg" % was)
	ok(int(aus.kasten) < int(vorher.kasten), "aus: der Kasten wird niedriger (%d statt %d), das Bild größer" % [aus.kasten, vorher.kasten])
	ok(ui.dice_rect.has_area() and ui.dice_rect.end.y <= ui.panel.get_global_rect().position.y + 1.0, "aus: der Schalter steht über dem Kasten")
	ok(ui.party_row.is_visible_in_tree() and _knoepfe(ui) > 0, "aus: Gruppenkasten und %d Knöpfe stehen" % _knoepfe(ui))
	ok(ui.kerbe.vs.steht() and _bodenringe(ui) > 0 and ring_vor > 0, "aus: Vorschau und Zielring bleiben (%d Bodenringe)" % _bodenringe(ui))
	await _plan(kf, "H_WUCHT", wolf)
	ok(ui.kerbe.vs.reicht() or ui.kerbe.vs.kosten_rect.has_area(), "aus: reichen die Kerben nicht, steht es am Ziel (reicht %s)" % ui.kerbe.vs.reicht())
	ui.kerbe.vs.leeren()
	ui._set_pick("target")
	await _warte(4)
	ok(ui.name_rects.size() == kf.mars.targets(kf.mars.by_id("hero")).size() and ui.name_rects.size() > 0, "aus: bei der Zielwahl tragen die Wählbaren ihren Namen (%d)" % ui.name_rects.size())
	ui._set_pick("main")
	var fig: Variant = kf.figures[wolf]
	ok(ui.scene_tip(ui._foot(fig) - Vector2(0, ui._tall(fig) * 0.5)) != "", "aus: langes Drücken auf den Wolf gibt Auskunft")
	await _tipp(ui, ui._foot(kf.figures["hero"]) - Vector2(0, ui._tall(kf.figures["hero"]) * 0.5))
	ok(ui.kerbe.offen and not ui.kerbe.symbol_rects.is_empty() and ui.kerbe.ziffer_rects.is_empty(), "aus: das Daumenmenü geht auf, ohne Ziffern über Figuren")
	ui.kerbe.offen = false
	ui._set_pick("bag")
	await _warte(4)
	var h1: float = ui.panel.size.y
	ui.refresh()
	await _warte(4)
	ok(absf(ui.panel.size.y - h1) < 1.0, "aus: die Tasche wächst beim Auffrischen nicht (%.0f, %.0f)" % [h1, ui.panel.size.y])
	ui._set_pick("main")
	await _warte(4)
	ok(not ui.log_box.visible, "aus: nach der Tasche bleibt der Bericht zu")
	# --- ein Zug und die Abwehr mit freiem Schirm
	kf.mars.find(wolf).hp = 9999
	kf.mars.find(wolf).max_hp = 9999
	await _plan(kf, Kerbe.WAFFE, wolf)
	var zuege: int = kf.zuege
	var getippt := ui.kerbe.vs.bestaetigen(kf.mars.by_id("hero")) as bool
	ok(getippt, "aus: Bestätigen löst den Zug aus")
	ok(await _dran(kf) and kf.zuege > zuege, "aus: danach ist der Held wieder am Zug (%d Züge)" % kf.zuege)
	kf._play_ring("hero", {})
	await _warte(3)
	ok(kf.ring_open and ui.ring_target == "hero" and not ui.hint_rect.has_area(), "aus: der Abwehrring steht, ohne den Satz darunter")
	await _tipp(ui, Vector2(540, 600))
	ok(not kf.ring_open and ui.ring_ergebnis != "", "aus: ein Tipp beantwortet den Ring (%s)" % ui.ring_ergebnis)
	ok(not ui.verdict.visible, "aus: kein Urteil auf dem Bild")
	await create_timer(1.5).timeout
	ok(ui.dice_rect.has_area(), "aus: nach dem Ring steht der Schalter wieder da")
	await _ende(a)
	# --- Neustart: alles Gemerkte weg, nur die Datei bleibt
	(Merker as Variant).set("kampfanzeigen", true)
	Merker.geladen = false
	a = await _starte()
	kf = a[1]
	ui = kf.ui
	ok(a[2] and not ui.dice_on and not ui.log_box.visible and ui.sign_rects.is_empty(), "nach dem Neustart ist der Schirm noch frei")
	# --- wieder an: wie zuerst
	await _lage(kf)
	await _tipp(ui, ui.dice_rect.get_center())
	await _warte(20)
	var nachher := _bild(ui)
	ok(ui.dice_on and nachher == vorher, "wieder an steht alles wie zuerst: %s" % nachher)
	Merker.geladen = false
	Merker.lade()
	ok((Merker as Variant).get("kampfanzeigen") == true, "auch „an“ ist gespeichert")
	await _ende(a)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Merker.DATEI))
	print("FREIERSCHIRM %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


func _knoepfe(ui: Variant) -> int:
	return ui.orders.find_children("*", "Button", true, false).filter(func(b: Variant) -> bool: return b.is_visible_in_tree() and not b.disabled).size()


## Flächen im Netz der Bodenringe (Zielring, Platz des Geistes, Zugring)
func _bodenringe(ui: Variant) -> int:
	return ui._ring_mesh.get_surface_count() if ui._ring_mesh != null else 0
