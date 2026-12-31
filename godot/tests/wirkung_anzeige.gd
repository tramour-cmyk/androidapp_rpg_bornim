extends "res://tests/am_zug_565.gd"
# Wirkende Kampftränke in der Zustandsanzeige (Chef 25.12., zu Testbuild 333 Prüfpunkt 4: „kriegen wir da keine Anzeige, wenn ein
# Effekt wirkt, wie Steinhaut oder Berserkerrank. Haben wir bei anderen Effekten auch mit Rundenzahl.“): Probekampf (Held FIGHTER,
# Söldner FIGHTER, Wölfe, Saat 7, 1080 × 2340). Der Held trägt Gift und trinkt im ersten Zug Steinhaut, im zweiten Berserkertrank
# (ein Trank je Zug), dann wirken beide zugleich.
# Chef 26.12. („+3 und man tippt an und dann sieht man alles“; Daumen auf Telegram zur Zeile unten und einem Zeichen je Gegner):
# (1) Die Wirkungen des Helden (kampf_ui.wirkungen) sind das Gift und je Trank die Runden aus dem Regelwerk (Fighter.trank). Sie
#     stehen unten in seinem Kasten in einer festen Zeile (Wirkzeichen.Zeile), nicht mehr über der Figur; die Zeile ist leer so hoch
#     wie voll, Kasten und Szene ändern ihre Höhe nicht.
# (2) Der Tipp erklärt jede Wirkung mit Namen, Runden und dem Text aus der Quelle (kampf_ui.wirk_text).
# (3) Mit jedem eigenen Zug zählt die Zahl herunter wie im Regelwerk; endet die Wirkung, ist sie weg.
# (4) Schlimmstfall: acht Wirkungen am Helden passen in die eine Zeile, der Rest steht als „+N“ und nichts fehlt.
# (5) Am Gegner steht ein Zeichen und „+1“, in der Szene und auf keiner Ansage; der Tipp darauf und der lange Druck auf den Gegner
#     nennen beide Zustände. Der Datenwert gegner_zeichen (regeln/wirkanzeige.json) nimmt die Zeichen aus der Arena.
# (6) Die Anzeige liest die Tränke, während der Faden der Regeln sie ändert (Fund 29.12., kerntest-main zu b2c56483dc).
# Zeilen „WIRKUNG …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/wirkung_anzeige.gd

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const TRAENKE := ["stoneskin_potion", "berserker_potion"]
const ZUEGE := 4
const LESEN := 20000     # so oft liest die Anzeige in (6), so lange trinkt und verliert der Held Steinhaut
const LESEN_FRIST_MS := 60000     # Zeitgrenze dafür


func _pruef(ok: bool, was: String) -> void:
	print("WIRKUNG %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


## die wirkenden Tränke des Helden, wie die Anzeige sie führt: „Kennung Runden“
func _schilder(k: Variant) -> Array:
	var out: Array = []
	for e: Array in k.ui.wirkungen("hero"):
		out.append("%s %d" % [String(e[0]), int(e[1])])
	return out


## was nach dem Regelwerk an Tränken dastehen muss: „Kennung Runden“ je wirkendem Trank
func _soll(k: Variant) -> Array:
	var h: Variant = k.mars.find("hero")
	var out: Array = []
	for id: String in TRAENKE:
		var def: Dictionary = k.mars.items[id]
		if h.trank.has(String(def.brs)):
			out.append("%s%s %d" % [k.ui.TRANK_SCHILD, id, int(h.trank[String(def.brs)].runden)])
	return out


## die feste Zeile im Kasten des Helden
func _zeile(k: Variant) -> Control:
	var v: Node = k.ui.party_row.get_child(0).get_child(0)
	return v.get_child(v.get_child_count() - 1) as Control


## (6) trinken und auslaufen im Faden der Regeln, dabei liest die Anzeige ununterbrochen: der Berserkertrank wirkt die ganze Zeit,
## also darf die Anzeige nie leer sein (vorher: Skriptfehler in _traenke und ein Bild ohne Tränke, seltener ein Absturz)
func _zwei_faeden(k: Variant, m: Variant, h: Variant) -> void:
	h.trank["Berserkertrank"] = {"runden": 1000000, "wirkung": 1.0}
	var halt: Semaphore = Semaphore.new()
	var faden: Thread = Thread.new()
	faden.start(func() -> void:
		while not halt.try_wait():
			m.potions[TRAENKE[0]] = 1
			m._drink(h, TRAENKE[0], h)
			while h.trank.has(String(m.items[TRAENKE[0]].brs)):
				m._traenke_zaehlen(h))
	var gelesen: int = 0
	var leer: int = 0
	var ab: int = Time.get_ticks_msec()
	while gelesen < LESEN and Time.get_ticks_msec() - ab < LESEN_FRIST_MS:
		gelesen += 1
		if (k.ui._traenke("hero") as Array).is_empty():
			leer += 1
	halt.post()
	faden.wait_to_finish()
	h.trank.clear()
	_pruef(gelesen == LESEN and leer == 0, "Anzeige liest, während die Regeln rechnen: %d-mal gelesen, %d-mal ohne Tränke (%d ms)" % [gelesen, leer, Time.get_ticks_msec() - ab])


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
	for i in 10:
		await process_frame
	var leer_hoch: float = _zeile(k).size.y
	var kasten_vor: float = k.ui.party_row.size.y
	var szene_vor: Vector2 = k.scene_rect().size
	_pruef(_zeile(k) is Wirkzeichen.Zeile and leer_hoch >= Wirkzeichen.hoch(k.ui) and leer_hoch < Wirkzeichen.hoch(k.ui) + 1.0,
		"ohne Wirkung ist die Zeile im Kasten freigehalten: %.1f px (Zeichenhöhe %.1f)" % [leer_hoch, Wirkzeichen.hoch(k.ui)])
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
		_pruef(ist.size() == 1 + soll.size() and soll.all(func(s: String) -> bool: return ist.has(s)), "nach %s: Wirkungen am Helden %s, Tränke nach Regelwerk %s" % [String(m.items[id].de), str(ist), str(soll)])
		if id != TRAENKE[TRAENKE.size() - 1]:
			k.order(["wait"])
			await create_timer(1.0).timeout
			if not await _warte(k, "PARTY", "hero"):
				_pruef(false, "der Held kommt wieder an den Zug")
	# (1) Gift und beide Tränke zugleich, unten im Kasten, nichts springt
	_pruef(soll.size() == TRAENKE.size() and ist.size() == 1 + TRAENKE.size(), "beide Tränke und das Gift stehen zugleich da: %s" % str(ist))
	_pruef((_zeile(k) as Wirkzeichen.Zeile).gezeigt.size() == ist.size(), "die Zeile im Kasten zeigt sie: %d" % (_zeile(k) as Wirkzeichen.Zeile).gezeigt.size())
	_pruef(is_equal_approx(_zeile(k).size.y, leer_hoch) and is_equal_approx(k.ui.party_row.size.y, kasten_vor) and k.scene_rect().size.is_equal_approx(szene_vor),
		"nichts springt: Zeile %.1f, Kasten %.1f (vorher %.1f), Szene %s (vorher %s)" % [_zeile(k).size.y, k.ui.party_row.size.y, kasten_vor, str(k.scene_rect().size), str(szene_vor)])
	_pruef(not k.ui.placed_status_of.has("hero"), "über dem Helden steht in der Arena nichts mehr")
	# (2) der Tipp erklärt jeden Trank mit Namen, Runden und Text des Tranks, das Gift mit dem Text des Zustands
	Sprache.lade()
	var zeilen: PackedStringArray = String(k.ui.wirk_text("hero")).split("\n")
	for id: String in TRAENKE:
		var def: Dictionary = m.items[id]
		var info := String(Sprache.texte.get("dinge", {}).get(id, {}).get("info", {}).get("de", ""))
		var erwartet := "%s %d: %s" % [String(def.de), int(h.trank[String(def.brs)].runden), info]
		_pruef(info != "" and zeilen.has(erwartet), "Tipp nennt „%s“" % erwartet)
	_pruef(zeilen.has("%s %d: %s" % [Mars.STATUS["POISON"][0][0], int(k.shown.status["hero"]["POISON"]), Mars.STATUS_DESC["POISON"][0]]), "Tipp nennt das Gift mit dem Text aus der Quelle")
	# (4) Schlimmstfall: acht Wirkungen in einer Zeile, der Rest als „+N“
	var merke: Dictionary = (h.status as Dictionary).duplicate()
	for st: String in ["STUN", "BLEED", "BLIND", "WEAK", "DRUNK"]:
		h.status[st] = Mars.LASTING if st == "DRUNK" else 2
	k.shown["status"] = m._statuses()
	var alle: Array = k.ui.wirkungen("hero")
	var l: Array = Wirkzeichen.eine_zeile(k.ui, alle, _zeile(k).size.x)
	var felder: Array = l[0]
	var plus: String = String(felder[felder.size() - 1][1][1]) if felder[felder.size() - 1][1][0] == Wirkzeichen.PLUS else ""
	_pruef(alle.size() == 8 and plus == "+%d" % (alle.size() - (felder.size() - 1)) and (l[1] as Vector2).x <= _zeile(k).size.x,
		"acht Wirkungen: %d Zeichen und „%s“ auf %.0f von %.0f px" % [felder.size() - 1, plus, (l[1] as Vector2).x, _zeile(k).size.x])
	_pruef(String(felder[0][1][0]) in ["STUN", k.ui.TRANK_SCHILD + TRAENKE[0], k.ui.TRANK_SCHILD + TRAENKE[1]] and felder.any(func(f: Array) -> bool: return f[1][0] == "STUN"),
		"was den Zug nimmt, steht in der Zeile: %s" % str(felder.map(func(f: Array) -> String: return String(f[1][0]))))
	_pruef(String(k.ui.wirk_text("hero")).split("\n").size() == alle.size(), "der Tipp nennt alle acht")
	h.status = merke
	# (4b) Bello 26.12., 14:25: gute Wirkungen aus Zauber und Kampfhandlung stehen mit Zeichen und dem Namen aus der Quelle da;
	# K1-073 (31.12.): dahinter der Satz der Quelle (texte.json „koennen“), beide Sprachen; Satt bleibt ohne Satz
	h.bann_genutzt = true
	h.haut_genutzt = true
	h.beistand = 4
	h.schildwall = true
	m.fed = true
	var segen: Array = (k.ui.wirkungen("hero") as Array).filter(func(e: Array) -> bool: return String(e[0]).begins_with(k.ui.SEGEN_SCHILD))
	var stext: PackedStringArray = String(k.ui.wirk_text("hero")).split("\n")
	_pruef(segen.size() == 5 and segen.all(func(e: Array) -> bool: return e[2] == true), "Bannschild, Arkanhaut, Beistand, Schildwall und Satt stehen als gute Wirkungen da: %d" % segen.size())
	_pruef(stext.has(Leiste.SATT[0]) and not String(k.ui.wirk_text("merc")).split("\n").has(Leiste.SATT[0]), "Satt steht mit dem Wort der Weltleiste beim Helden, nicht beim Gefährten")
	for sp: int in 2:
		k.ui.lang = sp
		var sz: PackedStringArray = String(k.ui.wirk_text("hero")).split("\n")
		for e: Array in [["Z_BANN", Mars.ZAUBER_NAME["Z_BANN"][sp]], ["Z_HAUT", Mars.ZAUBER_NAME["Z_HAUT"][sp]], ["Z_BEISTAND", "%s 4" % Mars.ZAUBER_NAME["Z_BEISTAND"][sp]],
				["H_SCHILDWALL", Mars.HANDLUNG_NAME["H_SCHILDWALL"][sp]]]:
			var satz := String(Sprache.texte["koennen"][e[0]][["de", "en"][sp]])
			_pruef(satz != "" and sz.has("%s: %s" % [e[1], satz]), "der Tipp nennt „%s: %s“" % [e[1], satz])
		_pruef(sz.has(Leiste.SATT[sp]), "„%s“ steht ohne Satz da" % Leiste.SATT[sp])
	k.ui.lang = 0
	h.bann_genutzt = false
	h.haut_genutzt = false
	h.beistand = 0
	h.schildwall = false
	m.fed = false
	# (5) am Gegner ein Zeichen und „+1“; Tipp und langer Druck nennen beide Zustände
	var w: Variant = m.find("wolf1")
	w.status["BLEED"] = 3
	w.status["STUN"] = 1
	k.shown["status"] = m._statuses()
	for i in 10:
		await process_frame
	var zs: Array = k.ui._status_chips("wolf1")
	var gf: Array = zs[0][0] if not zs.is_empty() else []
	_pruef(gf.size() == 2 and gf[0][1][0] == "STUN" and gf[1][1][1] == "+1", "am Gegner das Wichtigste und „+1“: %s" % str(gf.map(func(f: Array) -> String: return str(f[1][0]) + str(f[1][1]))))
	var sr: Rect2 = k.scene_rect()
	var zeile: Rect2 = Rect2()
	for i in k.ui.placed_status.size():
		if k.ui.placed_status_of[i] == "wolf1":
			zeile = k.ui.placed_status[i]
	_pruef(zeile.size.x > 0.0 and Rect2(Vector2.ZERO, sr.size).encloses(zeile), "das Zeichen liegt ganz in der Szene: %s in %s" % [str(zeile), str(sr.size)])
	var frei := true
	for r: Rect2 in k.ui.sign_rects:
		if zeile.intersects(r):
			frei = false
	_pruef(frei, "das Zeichen liegt auf keiner Ansage")
	var beide: Array = ["%s 1: %s" % [Mars.STATUS["STUN"][0][0], Mars.STATUS_DESC["STUN"][0]], "%s 3: %s" % [Mars.STATUS["BLEED"][0][0], Mars.STATUS_DESC["BLEED"][0]]]
	var tip: String = k.ui._status_tip(zeile.get_center())
	_pruef(tip == "\n".join(beide), "Tipp auf das Zeichen nennt beide Zustände: „%s“" % tip.replace("\n", " | "))
	var fig: Variant = k.figures["wolf1"]
	var lang: String = k.ui.scene_tip(k.ui._foot(fig) - Vector2(0, k.ui._tall(fig) * 0.5))
	_pruef(lang.begins_with(String(w.name(0))) and lang.ends_with("\n".join(beide)), "langer Druck auf den Gegner nennt Namen und Zustände: „%s“" % lang.replace("\n", " | "))
	Wirkzeichen.daten()["gegner_zeichen"] = false
	for i in 5:
		await process_frame
	_pruef(k.ui._status_chips("wolf1").is_empty() and k.ui.placed_status.is_empty() and k.ui._status_tip(zeile.get_center()) == "", "Datenwert gegner_zeichen aus: kein Zeichen in der Arena")
	_pruef(String(k.ui.scene_tip(k.ui._foot(fig) - Vector2(0, k.ui._tall(fig) * 0.5))).ends_with("\n".join(beide)), "der lange Druck nennt die Zustände weiter")
	Wirkzeichen.daten()["gegner_zeichen"] = true
	w.status.clear()
	k.shown["status"] = m._statuses()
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
		_pruef(ist.size() == 1 + soll.size() and soll.all(func(s: String) -> bool: return ist.has(s)), "Zug %d: Wirkungen %s, Tränke nach Regelwerk %s" % [z + 3, str(ist), str(soll)])
	_pruef(h.trank.is_empty() and _schilder(k).size() == 1, "am Ende wirkt kein Trank mehr und nur das Gift steht da: %s" % str(_schilder(k)))
	_zwei_faeden(k, m, h)
	print("WIRKUNG %s (%d Fehler)" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler > 0 else 0)
