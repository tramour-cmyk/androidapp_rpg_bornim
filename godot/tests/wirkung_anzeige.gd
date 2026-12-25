extends "res://tests/am_zug_565.gd"
# Wirkende Kampftränke in der Zustandsanzeige (Chef 25.12., zu Testbuild 333 Prüfpunkt 4: „kriegen wir da keine Anzeige, wenn ein
# Effekt wirkt, wie Steinhaut oder Berserkerrank. Haben wir bei anderen Effekten auch mit Rundenzahl.“): Probekampf (Held FIGHTER,
# Söldner FIGHTER, Wölfe, Saat 7, 1080 × 2340). Der Held trägt Gift und trinkt im ersten Zug Steinhaut, im zweiten Berserkertrank
# (ein Trank je Zug), dann wirken beide zugleich.
# (1) Dann stehen an ihm drei Schilder in einer Zeile (kampf_ui._status_chips): das Gift wie bisher, dazu je Trank der Name aus
#     dem Gegenstandskatalog und die Runden aus dem Regelwerk (Fighter.trank); die Zeile liegt ganz in der Szene und auf keiner
#     Ansage (kampf_ui.placed_status, sign_rects).
# (2) Der Tipp auf ein Trankschild erklärt mit Namen und Text des Tranks (kampf_ui._status_tip).
# (3) Mit jedem eigenen Zug zählt die Zahl herunter wie im Regelwerk; endet die Wirkung, ist das Schild weg.
# Zeilen „WIRKUNG …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/wirkung_anzeige.gd

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const TRAENKE := ["stoneskin_potion", "berserker_potion"]
const ZUEGE := 4


func _pruef(ok: bool, was: String) -> void:
	print("WIRKUNG %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


## die Texte der Schilder des Helden, wie die Anzeige sie baut
func _schilder(k: Variant) -> Array:
	var zs: Array = k.ui._status_chips("hero")
	var out: Array = []
	if not zs.is_empty():
		for c: Array in zs[0]:
			out.append(String(c[0]))
	return out


## was nach dem Regelwerk an Tränken dastehen muss: „Name Runden“ je wirkendem Trank
func _soll(k: Variant) -> Array:
	var h: Variant = k.mars.find("hero")
	var out: Array = []
	for id: String in TRAENKE:
		var def: Dictionary = k.mars.items[id]
		if h.trank.has(String(def.brs)):
			out.append("%s %d" % [String(def.de), int(h.trank[String(def.brs)].runden)])
	return out


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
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
	var m: Variant = k.mars
	var h: Variant = m.find("hero")
	m.find("merc").auto = true
	h.max_hp = 100000
	h.hp = 100000
	h.status["POISON"] = Mars.LASTING - 1
	# ein Trank je Zug (kerbe.gd kann_trinken): Steinhaut im ersten, Berserkertrank im zweiten Zug; dann wirken beide zugleich
	var ist: Array = []
	var soll: Array = []
	for id: String in TRAENKE:
		m.potions[id] = 1
		k.order(["drink", id, "hero"])
		for i in 300:
			await process_frame
			if not k.busy and not k.playing:
				break
		for i in 10:
			await process_frame
		ist = _schilder(k)
		soll = _soll(k)
		_pruef(h.trank.has(String(m.items[id].brs)), "%s wirkt nach dem Regelwerk" % String(m.items[id].de))
		_pruef(ist.size() == 1 + soll.size() and soll.all(func(s: String) -> bool: return ist.has(s)), "nach %s: Schilder am Helden %s, Tränke nach Regelwerk %s" % [String(m.items[id].de), str(ist), str(soll)])
		if id != TRAENKE[TRAENKE.size() - 1]:
			k.order(["wait"])
			await create_timer(1.0).timeout
			if not await _warte(k, "PARTY", "hero"):
				_pruef(false, "der Held kommt wieder an den Zug")
	# (1) drei Schilder zugleich: Gift und beide Tränke mit Runden
	_pruef(soll.size() == TRAENKE.size() and ist.size() == 1 + TRAENKE.size(), "beide Tränke und das Gift stehen zugleich da: %s" % str(ist))
	var sr: Rect2 = k.scene_rect()
	var zeile: Rect2 = Rect2()
	for i in k.ui.placed_status.size():
		if k.ui.placed_status_of[i] == "hero":
			zeile = k.ui.placed_status[i]
	_pruef(zeile.size.x > 0.0 and Rect2(Vector2.ZERO, sr.size).encloses(zeile), "die Zeile liegt ganz in der Szene: %s in %s" % [str(zeile), str(sr.size)])
	var frei := true
	for r: Rect2 in k.ui.sign_rects:
		if zeile.intersects(r):
			frei = false
	_pruef(frei, "die Zeile liegt auf keiner Ansage")
	# (2) Tipp auf jedes Trankschild: Name und Text des Tranks
	Sprache.lade()
	for id: String in TRAENKE:
		var def: Dictionary = m.items[id]
		var info := String(Sprache.texte.get("dinge", {}).get(id, {}).get("info", {}).get("de", ""))
		var gefunden := ""
		for e: Array in k.ui.status_rects:
			var tip: String = k.ui._status_tip((e[0] as Rect2).get_center())
			if tip.begins_with(String(def.de) + ": "):
				gefunden = tip
		_pruef(info != "" and gefunden == "%s: %s" % [String(def.de), info], "Tipp auf %s: „%s“" % [String(def.de), gefunden])
	# (3) je eigenem Zug zählt die Anzeige mit dem Regelwerk, am Ende ist sie leer
	for z in ZUEGE:
		k.order(["wait"])
		await create_timer(1.0).timeout
		if not await _warte(k, "PARTY", "hero"):
			_pruef(false, "Zug %d: der Held kommt wieder an den Zug" % (z + 3))
			break
		for i in 10:
			await process_frame
		ist = _schilder(k)
		soll = _soll(k)
		_pruef(ist.size() == 1 + soll.size() and soll.all(func(s: String) -> bool: return ist.has(s)), "Zug %d: Schilder %s, Tränke nach Regelwerk %s" % [z + 3, str(ist), str(soll)])
	_pruef(h.trank.is_empty() and _schilder(k).size() == 1, "am Ende wirkt kein Trank mehr und nur das Gift steht da: %s" % str(_schilder(k)))
	print("WIRKUNG %s (%d Fehler)" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler > 0 else 0)
