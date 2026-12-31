extends "res://tests/am_zug_565.gd"
# K1-087 mit K1-073: langer Druck auf Held oder Söldner sagt, wer er ist (Chef 20.10., 07:05 zu 211.15: Waffe und Klasse per langem
# Druck auf die Figur). Probekampf (Held FIGHTER, Söldner CLERIC, Wölfe, Saat 7, 1080 × 2340), gedrückt wird wie am Handy.
# (1) Langer Druck auf Held und Söldner: Erklärkasten mit „Name · Herkunft · Waffe“, Deutsch und Englisch, kein Daumenmenü, keine Vorschau.
# (2) Mit Wirkungen stehen sie darunter, wie wirk_text sie nennt; Bannschild, Arkanhaut, Beistand, Schildwall mit dem Satz aus texte.json.
# (3) Mit gezogener Zweitwaffe steht diese da, ohne Waffe entfällt sie.
# (4) Der lange Druck auf einen Gegner nennt weiter den Gegner.
# (5) Der kurze Tipp auf den Helden öffnet weiter das Daumenmenü, der kurze Tipp auf den Gegner stellt die Vorschau; beide ohne Kasten.
# Ohne Kaufmodelle überspringt nur der Kerntest (KERNTEST=1).
# Aufruf im Ordner godot: --headless -s res://tests/auskunft_k1_087.gd, ohne --fixed-fps: der lange Druck misst echte Zeit (Exit 0 = richtig)

const Mars = preload("res://regeln/mars.gd")
const SPRACHEN := ["de", "en"]


func _pruef(ok: bool, was: String) -> void:
	print("%s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _finger(p: Vector2, unten: bool) -> void:
	var t := InputEventScreenTouch.new()
	t.position = p
	t.pressed = unten
	root.push_input(t, true)
	var m := InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.position = p
	m.global_position = p
	m.button_index = MOUSE_BUTTON_LEFT
	m.pressed = unten
	root.push_input(m, true)


## drückt [s] Sekunden auf die Figur [id] und gibt den Text des Erklärkastens zurück („“: keiner da)
func _druck(k: Variant, id: String, s: float) -> String:
	var fig: Variant = k.figures[id]
	var p: Vector2 = k.ui._foot(fig) - Vector2(0, k.ui._tall(fig) * 0.6)
	_finger(p, true)
	if s > 0.0:
		await create_timer(s).timeout
	else:
		await process_frame
	_finger(p, false)
	for i in 3:
		await process_frame
	var text: String = k.ui.tip.text if k.ui.tip.visible else ""
	k.ui.tip_schliessen()
	return text


func _zeile(f: Variant, waffe: Variant, l: int) -> String:
	var teile: PackedStringArray = [String(f.hero.name), String(ErschaffungBrs.HERKUNFT[String(f.hero.herkunft)][SPRACHEN[l]])]
	if waffe != null:
		teile.append(String(waffe[SPRACHEN[l]]))
	return " · ".join(teile)


func _lauf() -> void:
	if OS.get_environment("KERNTEST") == "1" and not FileAccess.file_exists("res://daten/kampf-bewegungen.bin"):
		print("AUSKUNFT_K1_087 übersprungen (KERNTEST=1, ohne Kaufmodelle)")
		quit(0)
		return
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var p: Variant = load("res://kampf/probe.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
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
	Sprache.lade()
	# (1) wer er ist
	for l: int in 2:
		k.ui.lang = l
		for id: String in ["hero", "merc"]:
			var f: Variant = m.find(id)
			var ist: String = await _druck(k, id, 0.8)
			_pruef(ist == _zeile(f, f.weapon(), l), "lang auf %s: „%s“, soll „%s“" % [id, ist, _zeile(f, f.weapon(), l)])
			_pruef(not k.ui.kerbe.offen and not k.ui.kerbe.vs.steht(), "lang auf %s öffnet kein Daumenmenü und keine Vorschau" % id)
	# (2) mit Wirkungen
	for id: String in ["hero", "merc"]:
		var f: Variant = m.find(id)
		f.bann_genutzt = true
		f.haut_genutzt = true
		f.beistand = 4
		f.schildwall = true
		for l: int in 2:
			k.ui.lang = l
			var ist: String = await _druck(k, id, 0.8)
			var saetze: PackedStringArray = []
			for e: Array in [["Z_BANN", Mars.ZAUBER_NAME["Z_BANN"][l]], ["Z_HAUT", Mars.ZAUBER_NAME["Z_HAUT"][l]],
					["Z_BEISTAND", "%s 4" % Mars.ZAUBER_NAME["Z_BEISTAND"][l]], ["H_SCHILDWALL", Mars.HANDLUNG_NAME["H_SCHILDWALL"][l]]]:
				saetze.append("%s: %s" % [e[1], Sprache.texte["koennen"][e[0]][SPRACHEN[l]]] if id == "hero" else String(e[1]))     # Söldner nur Namen: die Sätze sagen „du“
			var zeilen: PackedStringArray = ist.split("\n")
			_pruef(zeilen.size() == 1 + saetze.size() and zeilen[0] == _zeile(f, f.weapon(), l) and Array(saetze).all(func(s: String) -> bool: return zeilen.has(s)),
				"lang auf %s mit vier Wirkungen (%s): „%s“" % [id, SPRACHEN[l], ist.replace("\n", " | ")])
		f.bann_genutzt = false
		f.haut_genutzt = false
		f.beistand = 0
		f.schildwall = false
	k.ui.lang = 0
	# (3) andere Waffe, keine Waffe
	var h: Variant = m.find("hero")
	var haupt: Variant = h.hero.main
	var zweite: Variant = h.second
	h.second = m.find("merc").hero.main
	h.drawn = true
	var mit: String = await _druck(k, "hero", 0.8)
	_pruef(mit == _zeile(h, h.second, 0), "gezogene Zweitwaffe: „%s“" % mit)
	h.second = zweite
	h.drawn = false
	h.hero.main = {"id": ""}
	var ohne: String = await _druck(k, "hero", 0.8)
	_pruef(ohne == _zeile(h, null, 0), "ohne Waffe: „%s“" % ohne)
	h.hero.main = haupt
	# (4) der Gegner: der erste, an dessen Körper kein anderer näher steht
	var wolf := ""
	for f: Variant in m.fighters():
		var fig: Variant = k.figures[f.id]
		if f.side == "FOES" and f.standing() and fig.visible and k.ui.kerbe._am_finger(m.fighters(), k.ui._foot(fig) - Vector2(0, k.ui._tall(fig) * 0.6)) == f:
			wolf = f.id
			break
	_pruef(wolf != "", "ein Gegner steht frei")
	if wolf != "":
		var gegner: String = await _druck(k, wolf, 0.8)
		_pruef(gegner.begins_with(m.find(wolf).name(0)), "lang auf den Gegner: „%s“" % gegner.replace("\n", " | "))
		# (5) kurzer Tipp
		var kurz: String = await _druck(k, wolf, 0.0)
		_pruef(kurz == "" and k.ui.kerbe.vs.steht() and not k.busy, "kurz auf den Gegner: Vorschau, noch kein Schlag")
		k.ui.kerbe.vs.leeren()
		k.ui.refresh()
	k.ui.kerbe.offen = false
	var held: String = await _druck(k, "hero", 0.0)
	_pruef(held == "" and k.ui.kerbe.offen, "kurz auf den Helden öffnet das Daumenmenü")
	print("AUSKUNFT_K1_087 %d Fehler" % fehler)
	quit(1 if fehler else 0)
