extends "res://tests/am_zug_565.gd"
# Wechsel allein (Chef 25.12., Testbuild 333, Bild: Held allein gegen Goblins, nach „Wechsel“ nur „Hinten (frei)“ und „Zurück“:
# „Macht keinen Sinn, ich bin allein. Mit wem soll ich denn da wechseln? Da muss man wechseln, ausblenden oder inaktiv schalten,
# die Schaltfläche.“): Probekampf Held FIGHTER, Goblins, Saat 7.
# (1) Allein (ohne Söldner): die Bedienung bietet keinen Platzwechsel an. Mit Zweitwaffe bleibt „Wechsel“ wählbar, das Untermenü
#     zeigt nur „Waffe: …“ und „Zurück“, kein „(frei)“. Ohne Zweitwaffe ist „Wechsel“ matt.
# (2) Gegenstück mit Söldner: das Untermenü bietet Plätze an.
# Die Regel selbst (mars.can_swap) bleibt, wie sie ist (tests/kerbe_930.gd Regel 5 tauscht mit einem Helden allein).
# Zeilen „WECHSELALLEIN …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/wechsel_allein.gd

const Probe = preload("res://kampf/probe.gd")


func _pruef(ok: bool, was: String) -> void:
	print("WECHSELALLEIN %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


## die Knöpfe der Befehlsleiste: Text -> gesperrt
func _knoepfe(k: Variant) -> Dictionary:
	var out := {}
	for b: Node in k.ui.orders.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion():
			out[(b as Button).text] = (b as Button).disabled
	return out


func _kampf(allein: bool) -> Variant:
	var p: Variant = load("res://kampf/probe.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.hero_cls = "FIGHTER"
	p.merc_cls = "FIGHTER"
	p.ohne_soeldner = allein
	p.foe = "GOBLINS"
	p._start(7)
	while p.fight == null:
		await process_frame
	await create_timer(2.5).timeout
	if not await _warte(p.fight, "PARTY", "hero"):
		_pruef(false, "der Held kommt an den Zug")
	return p


## „Wechsel“ in der Leiste und, wenn wählbar, die Knöpfe des Untermenüs
func _lage(k: Variant, was: String, tausch: bool, wechsel: bool) -> void:
	k.ui._set_pick("main")
	await process_frame
	var leiste: Dictionary = _knoepfe(k)
	_pruef(leiste.has("WECHSEL") and bool(leiste["WECHSEL"]) != wechsel, "%s: „Wechsel“ ist %s" % [was, "wählbar" if wechsel else "matt"])
	if not wechsel:
		return
	k.ui._set_pick("place")
	await process_frame
	var unter: Array = _knoepfe(k).keys()
	var plaetze: Array = unter.filter(func(s: String) -> bool: return s.contains("(FREI)") or s.contains("⇄"))
	var waffe: Array = unter.filter(func(s: String) -> bool: return s.begins_with("WAFFE: "))
	_pruef(plaetze.is_empty() != tausch, "%s: Untermenü %s Plätze: %s" % [was, "mit" if tausch else "ohne", str(unter)])
	_pruef(not waffe.is_empty() and unter.has("ZURÜCK"), "%s: Untermenü mit „Waffe: …“ und „Zurück“" % was)
	k.ui._set_pick("main")
	await process_frame


func _lauf() -> void:
	var p: Variant = await _kampf(true)
	var k: Variant = p.fight
	var f: Variant = k.mars.current()
	_pruef(f.spare() != null, "der Probeheld trägt eine Zweitwaffe")
	await _lage(k, "allein mit Zweitwaffe", false, true)
	f.second = null
	_pruef(not k.mars.can_draw(f), "ohne Zweitwaffe gibt es keinen Waffenwechsel")
	await _lage(k, "allein ohne Zweitwaffe", false, false)
	p.queue_free()
	if is_instance_valid(k):
		k.queue_free()
	for i in 5:
		await process_frame
	p = await _kampf(false)
	await _lage(p.fight, "mit Söldner", true, true)
	print("WECHSELALLEIN %s (%d Fehler)" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler > 0 else 0)
