extends SceneTree
# K1-157 (Chef 02.01., 17:20, 👍 454514519): Aufbrechen braucht Kraft, leichtes Schloss ab 5, mittleres ab 7 (werte.json „knacken“
# „stufen“ „kraft_ab“). Darunter steht der Knopf grau mit der nötigen Kraft da und tut nichts: Truhe zu, kein Lärm, die Wahl bleibt offen,
# „Nicht jetzt“ und der Dietrich gehen weiter. Aufbrechen klingt nach den drei Krach-Aufnahmen krach_1 bis krach_3 (nie dieselbe
# zweimal nacheinander) statt nach dem normalen Öffnen; fehlen sie, bleibt es bei chest. Alle fünf verschlossenen Truhen, echte Karten.
# Lärm (Chef 02.01., 19:25): der Krach holt den nächsten Gegner aus bis zu WEIT Feldern Laufweg, er kommt wirklich bis zur Truhe, sucht dort
# und geht heim; die Lagen dazu ab _laerm. Zeiten hier sind Spielzeit, in der Welt mit ihren Wänden und Bäumen.
# Aufruf im Ordner godot: --headless -s res://tests/truhe_aufbrechen_k1_157.gd   -> „TRUHE_AUFBRECHEN_K1_157 gut, 0 Fehler“
# Bilder: BILD=<Ordner>, ohne --headless, --rendering-method mobile --resolution 540x1170, hinten „-- bild“ (kein Hauptmenü); Schrift 100 und 130 %

const TRUHEN := [["forest", "forest_1", 5], ["deep_forest", "deep_3", 7], ["deep_forest", "deep_4", 7], ["cave", "cave_2", 7], ["cave", "cave_4", 7]]
const OFFEN := {"de": "Aufbrechen (Kraft)", "en": "Force (Strength)"}
const GRAU := {"de": "Aufbrechen (ab Kraft %d)", "en": "Force (from Strength %d)"}

const WEIT := 25

var fehler := 0
var kaempfe: Array = []
var spiel


func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1


func _initialize() -> void: _lauf.call_deferred()


func _lies() -> void:
	for i in 40:
		if not spiel.ui.spricht(): break
		spiel.knopf_offen = []
		spiel.ui.naechste()
		await process_frame


## der Held hat genau [n] Kraft
func _kraft(n: int) -> void:
	var h := BrsHeld.neu("Mensch", "Wachsoldat")
	h.mensch_frei = "wille"
	h.verteilt["kraft"] = n
	spiel.zustand.brs = h.als_daten()
	spiel.werte = null
	pruefe(spiel.held_werte().wert("kraft") == n, "Held mit Kraft %d" % n)


## die Wahlknöpfe im Textkasten: [Aufschrift, wählbar]
func _knoepfe() -> Array:
	return spiel.ui.text_knopf.find_children("*", "PanelContainer", true, false).filter(func(p: Node) -> bool:
		return String(p.get_meta("knopf", "")) == "haupt").map(func(p: Node) -> Array:
			return [(p.find_child("Text", true, false) as Label).text.replace("\u00a0", " "), bool(p.get_meta("an", true))])


func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	if OS.get_environment("BILD") != "":
		await _bilder()
		quit(0)
		return
	await _spiel()
	var st: Dictionary = spiel.knacken_werte()["stufen"]
	pruefe(int(st["1"].get("kraft_ab", 0)) == 5 and int(st["2"].get("kraft_ab", 0)) == 7, "werte.json: leicht ab Kraft 5, mittel ab Kraft 7")
	var kl: Node = root.get_node("Klang")
	var bestand: Array = (kl.liste.get("sfx", []) as Array).filter(func(n: Variant) -> bool: return not String(n).begins_with("krach_"))
	for t: Array in TRUHEN: await _truhe(t[0], t[1], t[2])
	await _laerm()
	await _klang(kl, bestand)
	print("TRUHE_AUFBRECHEN_K1_157 %s, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", fehler])
	quit(1 if fehler else 0)


func _spiel() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	await _lies()
	spiel.zustand.setze("cave_seen")
	spiel.zustand.setze(Geschichte.GATE_OPEN)
	spiel.zustand.setze(Geschichte.GRAK_DEFEATED)


func _hin(karte: String, id: String) -> Dictionary:
	var karte_ := Karte.lade(karte)
	var k: Dictionary = (karte_.daten["kisten"] as Array).filter(func(o: Dictionary) -> bool: return String(o["id"]) == id)[0]
	var ort := Vector2i(int(k["x"]), int(k["y"]))
	var davor: Array = [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP].filter(func(d: Vector2i) -> bool: return karte_.begehbar(ort + d))
	spiel.betrete(karte, ort + (davor[0] as Vector2i), "UP")
	for i in 5: await process_frame
	await _lies()
	spiel.set_process(false)
	spiel.herde.aus = false
	spiel.herde.frieden_bis = 0
	return k


func _truhe(karte: String, id: String, ab: int) -> void:
	var k := await _hin(karte, id)
	var ort := Vector2i(int(k["x"]), int(k["y"]))
	var flagge := "kiste:" + id
	# ein Jäger in der Nähe zeigt, ob es Lärm gab
	var h: Herde = spiel.herde
	for s: Streuner in h.liste: s.queue_free()
	h.liste.clear()
	var wolf := Streuner.new()
	wolf.karte = spiel.karte; wolf.art = "wolf"; wolf.kachel = _drei_vor_dem_helden(); wolf.heim = wolf.kachel; wolf.von = wolf.kachel
	h.liste.append(wolf)
	for kraft: int in [3, ab - 1, ab, 9]:
		for sprache: String in ["de", "en"]:
			Sprache.setze(sprache)
			_kraft(kraft)
			h.zum_krach.clear()
			spiel.zustand.flaggen.erase(flagge)
			spiel.zustand.taschen.erase("lockpick")
			spiel.szene.clear()
			spiel.oeffne_kiste(k)
			spiel.ui.text.visible_characters = -1
			var wer := "%s, Kraft %d, %s" % [id, kraft, sprache]
			var kn := _knoepfe()
			var soll := String(OFFEN[sprache]) if kraft >= ab else String(GRAU[sprache]) % ab
			if kn.size() < 2:
				pruefe(false, "%s: Knöpfe da %s" % [wer, kn])
				continue
			pruefe(kn[0][1] and kn[1] == [soll.to_upper(), kraft >= ab], "%s: %s" % [wer, kn])
			spiel.ui.knopf_im_text.emit(1)
			await process_frame
			if kraft >= ab: pruefe(spiel.zustand.has(flagge) and h.zum_krach.has(wolf), "%s: aufgebrochen, der Lärm holt ihn" % wer)
			else:
				pruefe(not spiel.zustand.has(flagge) and h.zum_krach.is_empty() and spiel.knopf_offen.size() == kn.size() and spiel.ui.spricht(), "%s: Tipp auf Grau tut nichts, die Wahl bleibt" % wer)
				spiel.ui.knopf_aus.emit()
				pruefe(not spiel.ui.spricht() and spiel.knopf_offen.is_empty() and not spiel.zustand.has(flagge), "%s: „Nicht jetzt“ geht, Truhe bleibt zu" % wer)
				# mit Dietrich geht sie trotz schwacher Arme auf
				pruefe(not spiel.truhe_knacken_ergebnis(k, true).is_empty() and spiel.zustand.has(flagge), "%s: Dietrich geht weiter" % wer)
			await _lies()
			spiel.szene.clear()
	Sprache.setze("de")
	h.zum_krach.clear()
	h.liste.erase(wolf)
	wolf.free()
	_kommt(k)


# ---------------------------------------------------------------- der Lärm
var netz := AStarGrid2D.new()


## wo ein Geholter gehen kann: nicht durch ein bewachtes Feuer und Ausgänge, schräg nur ohne Ecke; eigens gebaut, nicht das Netz der Herde
func _netz_neu() -> void:
	netz = AStarGrid2D.new()
	netz.region = Rect2i(0, 0, spiel.karte.breite, spiel.karte.hoehe)
	netz.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	netz.update()
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var p := Vector2i(x, y)
			netz.set_point_solid(p, not spiel.karte.begehbar(p) or not spiel.karte.ausgang(p).is_empty() or spiel.herde.sicher(p).has("text"))


## der kürzeste Weg von [von] auf ein Feld neben [ort]
func _pfad(von: Vector2i, ort: Vector2i) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	for d: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		if netz.is_point_solid(ort + d): continue
		var w := netz.get_id_path(von, ort + d)
		if not w.is_empty() and (best.is_empty() or w.size() < best.size()): best = w
	return best


## alle Felder, von denen ein Monster hinkommt, mit ihrem Laufweg
func _felder(ort: Vector2i) -> Dictionary:
	_netz_neu()
	var r := {}
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var p := Vector2i(x, y)
			if netz.is_point_solid(p) or not spiel.herde.sicher(p).is_empty(): continue
			var w := _pfad(p, ort)
			if not w.is_empty(): r[p] = w.size() - 1
	return r


func _luft(a: Vector2i, b: Vector2i) -> int: return absi(a.x - b.x) + absi(a.y - b.y)


func _drei_vor_dem_helden() -> Vector2i:
	_netz_neu()
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var p := Vector2i(x, y)
			if not netz.is_point_solid(p) and netz.get_id_path(p, spiel.held.kachel).size() == 4: return p
	return Vector2i.ZERO


func _feld_bei(ort: Vector2i, n: int) -> Vector2i:
	var f := _felder(ort)
	for p: Vector2i in f:
		if f[p] == n: return p
	return ort


func _leer() -> void:
	var h: Herde = spiel.herde
	for s in h.liste.duplicate(): h._raeume(s)
	h.liste.clear()
	Herde.bestand[spiel.karte.id] = []
	h.aus = false
	h.frieden_bis = 0
	h.zufall.seed = 1
	kaempfe.clear()
	if h.kampf.is_connected(spiel._kampf_auf_karte): h.kampf.disconnect(spiel._kampf_auf_karte)
	for c in h.kampf.get_connections(): h.kampf.disconnect(c["callable"])
	h.kampf.connect(func(m: String, e: String, _w: Streuner) -> void: kaempfe.append([m, e]))


func _gegner(art: String, wo: Vector2i, rudel := 0) -> Streuner:
	var d := {"art": art, "kachel": wo, "heim": wo, "blick": Vector2i(0, 1), "nr": 1, "begleiter": rudel, "aufmerksam": 1.0}
	Herde.bestand[spiel.karte.id].append(d)
	var s: Streuner = spiel.herde._zeige(d)
	spiel.herde._baue_alle()
	return s


## der Held steht weit weg von allem, was zwischen [von] und der Truhe liegt
func _held_fort(von: Vector2i, ort: Vector2i) -> void:
	var w := _pfad(von, ort)
	var best := Vector2i.ZERO
	var weit := -1
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var p := Vector2i(x, y)
			if not spiel.karte.begehbar(p) or not spiel.herde.sicher(p).is_empty(): continue
			var n: int = w.map(func(q: Vector2i) -> int: return _luft(p, q)).min()
			if n > weit: weit = n; best = p
	spiel.held.setze(best, "UP")


## läuft, bis [s] an der Truhe ist (Sekunden, sonst -1), es kämpft oder die Zeit um ist
func _bis_truhe(s: Streuner, ort: Vector2i, hoechstens := 40.0) -> float:
	var t := 0.0
	while t < hoechstens:
		if _luft(s.kachel, ort) <= 1: return t
		if not kaempfe.is_empty(): return -1.0
		spiel.herde.schritt(0.05); t += 0.05
	return -1.0


func _davor(ort: Vector2i) -> Vector2i: return _feld_bei(ort, 0)


## an jeder Truhe: einer aus der Ferne kommt ganz bis hin, sucht und geht heim; einer zu weit weg nicht; der Held davor bekommt den Kampf
func _kommt(k: Dictionary) -> void:
	var ort := Vector2i(int(k["x"]), int(k["y"]))
	var h: Herde = spiel.herde
	var id := String(k["id"])
	_leer()
	var f := _felder(ort)
	var fern := f.keys().filter(func(p: Vector2i) -> bool: return f[p] <= WEIT)
	fern.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return f[a] > f[b])
	var wo: Vector2i = fern[0]
	_held_fort(wo, ort)
	var s := _gegner("goblin", wo)
	var wer := h.laerm(ort, WEIT)
	pruefe(wer == [s] and not s.jagt, "%s: aus %d Feldern Laufweg (Luftlinie %d) geholt" % [id, f[wo], _luft(wo, ort)])
	var t := _bis_truhe(s, ort)
	pruefe(t >= 0.0, "%s: er ist an der Truhe nach %.1f s, steht auf %s" % [id, t, s.kachel])
	var nah := 0.0
	while nah < 30.0 and _luft(s.kachel, ort) <= 6 and not s.heimweg: h.schritt(0.05); nah += 0.05
	pruefe(s.heimweg and nah > 3.0, "%s: er sucht dort %.1f s, dann geht er heim" % [id, nah])
	for i in 1600:
		if not s.heimweg: break
		h.schritt(0.05)
	pruefe(_luft(s.kachel, s.heim) <= 1 and h.zum_krach.is_empty() and kaempfe.is_empty(), "%s: er ist wieder daheim (%s, Heim %s)" % [id, s.kachel, s.heim])
	# weiter weg als WEIT
	var drueber := f.keys().filter(func(p: Vector2i) -> bool: return f[p] == WEIT + 1)
	if not drueber.is_empty():
		_leer()
		_gegner("goblin", drueber[0])
		pruefe(h.laerm(ort, WEIT).is_empty(), "%s: aus %d Feldern kommt keiner" % [id, WEIT + 1])
	# der Held bleibt stehen
	_leer()
	spiel.held.setze(_pfad(wo, ort)[-1], "UP")
	s = _gegner("goblin", wo)
	h.laerm(ort, WEIT)
	t = 0.0
	while t < 40.0 and kaempfe.is_empty(): h.schritt(0.05); t += 0.05
	pruefe(kaempfe.size() == 1, "%s: bleibt der Held davor stehen, kommt es nach %.1f s zum Kampf %s" % [id, t, kaempfe])
	# von jeder Seite, von der er sie aufbrechen kann (deep_3: dazwischen ein langer Umweg)
	for d: Vector2i in Gang.RICHTUNGEN:     # auch schräg davor, so bricht er sie im Spiel ebenfalls auf
		if not f.has(ort + d): continue
		_leer()
		spiel.held.setze(ort + d, "UP")
		var nahe := {}
		for p: Vector2i in f: nahe[p] = netz.get_id_path(p, ort + d).size() - 1
		var start := _weit(nahe, 20)
		s = _gegner("goblin", start)
		h.laerm(ort, WEIT)
		t = 0.0
		while t < 40.0 and kaempfe.is_empty(): h.schritt(0.05); t += 0.05
		pruefe(kaempfe.size() == 1, "%s: Held auf %s, Gegner %d Felder weg auf %s: Kampf nach %.1f s, zuletzt auf %s" % [id, ort + d, nahe[start], start, t, s.kachel])


func _laerm() -> void:
	var k := await _hin("cave", "cave_4")
	var ort := Vector2i(int(k["x"]), int(k["y"]))
	var h: Herde = spiel.herde
	var f := _felder(ort)
	_leer()
	# der Nächste nach Laufweg, nicht nach Luftlinie; nur einer
	var paar: Array = []
	for a: Vector2i in f:
		for b: Vector2i in f:
			if paar.is_empty() and f[a] in range(8, WEIT) and f[b] in range(f[a] + 4, WEIT + 1) and _luft(b, ort) < _luft(a, ort) and _luft(a, b) > 3: paar = [a, b]
	pruefe(not paar.is_empty(), "Höhle: hinter einer Wand liegt ein Feld näher und ist doch weiter zu laufen %s" % [paar])
	if not paar.is_empty():
		_held_fort(paar[0], ort)
		var a := _gegner("goblin", paar[0])
		var b := _gegner("goblin", paar[1])
		pruefe(h.laerm(ort, WEIT) == [a] and not h.zum_krach.has(b), "nur der mit dem kürzeren Laufweg kommt (%d statt %d Felder)" % [f[paar[0]], f[paar[1]]])
		b.ruhig_bis = 1 << 40     # er soll den Helden in Ruhe lassen
		pruefe(_bis_truhe(a, ort) >= 0.0, "und ist da")
	# breite Gegner und ein Rudel kommen auch durch Engstellen, das Rudel mit seinen Begleitern
	var wo := _weit(f, 20)
	for g: Array in [["boar", 0], ["goblin", 2], ["giant_spider", 0], ["zombie", 0]]:
		_leer()
		_held_fort(wo, ort)
		var s := _gegner(g[0], wo, g[1])
		h.laerm(ort, WEIT)
		var t := _bis_truhe(s, ort, 60.0)
		pruefe(t >= 0.0, "%s mit %d Begleitern: aus %d Feldern da nach %.1f s" % [g[0], g[1], f[wo], t])
	_nie(ort, f)
	_haengt(ort, f)
	_zeichen(ort, f)
	_kampf_unterwegs(ort, f)
	_entkommt(ort, f)
	_geduckt(ort, f)
	_stark(ort, f)
	await _dialog(ort, f)
	await _fort_und_wieder(ort, f)
	await _zweite_truhe()
	await _schutzort()


func _weit(f: Dictionary, n: int) -> Vector2i:
	for m in range(n, 0, -1):
		for p: Vector2i in f:
			if f[p] == m: return p
	return Vector2i.ZERO


## Bosse, wer nie jagt und wer in Ruhe ist, kommen nicht; fern an ihrer Stelle der nächste andere
func _nie(ort: Vector2i, f: Dictionary) -> void:
	_leer()
	var h: Herde = spiel.herde
	_held_fort(_weit(f, 20), ort)
	var n := 4
	for art: String in ["dire_wolf", "bugbear", "hobgoblin_captain", "giant_rat"]:
		_gegner(art, _weit(f, n))
		n += 2
	var ruhig := _gegner("goblin", _weit(f, 13))
	ruhig.ruhig_bis = h.jetzt + 60000
	pruefe(h.laerm(ort, WEIT).is_empty() and h.zum_krach.is_empty(), "Grimmzahn, Krogg, Grak, Ratte und wer in Ruhe ist: keiner kommt")
	var s := _gegner("goblin", _weit(f, 20))
	pruefe(h.laerm(ort, WEIT) == [s], "der nächste andere kommt")
	pruefe(h.gaeste.all(func(g: Streuner) -> bool: return not h.zum_krach.has(g)), "keine Leibwache kommt")


## ein anderer versperrt den einzigen Weg: er wartet, und kommt, sobald Platz ist
func _haengt(ort: Vector2i, f: Dictionary) -> void:
	var h: Herde = spiel.herde
	var wo := _weit(f, 20)
	var eng := Vector2i(-1, -1)
	for p: Vector2i in _pfad(wo, ort):
		if f.get(p, 0) < 4 or _luft(p, wo) < 3: continue
		netz.set_point_solid(p, true)
		var zu := _pfad(wo, ort).is_empty()
		netz.set_point_solid(p, false)
		if zu: eng = p; break
	_leer()
	_held_fort(wo, ort)
	var s := _gegner("goblin", wo)
	h.laerm(ort, WEIT)
	var riegel: Array[Streuner] = []
	# gibt es keine Engstelle, stehen sie rund um ihn
	var felder: Array = [eng] if eng.x >= 0 else [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].map(func(d: Vector2i) -> Vector2i: return wo + d)
	for p: Vector2i in felder:
		if not spiel.karte.begehbar(p): continue
		var x := _gegner("giant_spider", p)
		x.naechst_ms = 1 << 40
		riegel.append(x)
	pruefe(_bis_truhe(s, ort, 30.0) < 0.0 and h.zum_krach.has(s) and not s.heimweg, "versperrter Weg (%s): er gibt nach 30 s nicht auf, steht auf %s" % [felder, s.kachel])
	for x in riegel:
		h.liste.erase(x)
		x.queue_free()
	var t := _bis_truhe(s, ort)
	pruefe(t >= 0.0, "ist der Weg frei, ist er nach %.1f s da" % t)


## weißes „!“, er hat den Helden ja nicht entdeckt
func _zeichen(ort: Vector2i, f: Dictionary) -> void:
	_leer()
	var h: Herde = spiel.herde
	var wo := _weit(f, 20)
	_held_fort(wo, ort)
	var s := _gegner("giant_spider", wo)
	h.laerm(ort, WEIT)
	h.schritt(0.05)
	pruefe(s.ausruf.visible and s.ausruf.modulate == Stil.TEXT, "er horcht auf: weißes Zeichen")
	pruefe(h.eroeffnung(s) == "NORMAL" or s.blick == h._held_blick(), "unterwegs ist ein Lauerer nicht im Versteck")


func _kampf_unterwegs(ort: Vector2i, f: Dictionary) -> void:
	var h: Herde = spiel.herde
	var wo := _weit(f, 20)
	for ende: String in ["anderer", "FLED", "WON"]:
		_leer()
		_held_fort(wo, ort)
		var s := _gegner("goblin", wo)
		h.laerm(ort, WEIT)
		for i in 40: h.schritt(0.05)
		if ende == "anderer":     # der Held kämpft inzwischen mit einem anderen: danach kommt er weiter, die Ruhe gilt nur dem Angriff
			h.nach_kampf(null, "WON")
			pruefe(_bis_truhe(s, ort) >= 0.0, "Kampf mit einem anderen unterwegs: er kommt trotzdem")
			continue
		h.nach_kampf(s, ende)
		pruefe(not h.zum_krach.values().any(func(k: Dictionary) -> bool: return k["sucht"] < 4) and (ende == "WON" or s.heimweg), "Kampf mit ihm selbst, %s: der Krach ist vorbei" % ende)
		for i in 20: h.schritt(0.05)


## der Held geht sofort: er sieht ihn nicht mehr, der Gegner geht trotzdem bis zur Truhe. Und mitten in der Jagd entkommen: erst noch zur Truhe
func _entkommt(ort: Vector2i, f: Dictionary) -> void:
	_leer()
	var h: Herde = spiel.herde
	var wo := _weit(f, 20)
	_held_fort(wo, ort)
	var fort: Vector2i = spiel.held.kachel
	var s := _gegner("goblin", wo)
	h.laerm(ort, WEIT)
	for i in 60: h.schritt(0.05)
	spiel.held.setze(_pfad(s.kachel, ort)[3], "UP")
	for i in 60:
		if not s.jagt and kaempfe.is_empty(): h.schritt(0.05)
	pruefe(s.jagt, "unterwegs sieht er den Helden und jagt ihn")
	spiel.held.setze(fort, "UP")
	for i in 30: h.schritt(0.05)
	pruefe(not s.jagt and not s.heimweg, "der Held ist weg: die Jagd endet, heim geht er noch nicht")
	pruefe(_bis_truhe(s, ort) >= 0.0, "er geht weiter bis zur Truhe")


## geduckt am Rand: er bemerkt ihn nicht; geduckt vor der Truhe, ihm genau im Weg: er bemerkt ihn
func _geduckt(ort: Vector2i, f: Dictionary) -> void:
	var h: Herde = spiel.herde
	var wo := _weit(f, 20)
	for weg_: bool in [true, false]:
		_leer()
		_held_fort(wo, ort)
		if not weg_: spiel.held.setze(_davor(ort), "UP")
		spiel.held.schleicht = true
		var s := _gegner("goblin", wo)
		h.laerm(ort, WEIT)
		var t := 0.0
		var war_da := false
		while t < 40.0 and kaempfe.is_empty() and not s.heimweg:
			h.schritt(0.05); t += 0.05
			war_da = war_da or _luft(s.kachel, ort) <= 2
		if weg_: pruefe(kaempfe.is_empty() and war_da, "geduckt und fort: er sucht, ohne ihn zu bemerken")
		else: pruefe(kaempfe.size() == 1 and (s.ertappt or s.jagt), "geduckt vor der Truhe: er bemerkt ihn nach den Regeln des Schleichens %s" % [kaempfe])
		spiel.held.schleicht = false


func _stark(ort: Vector2i, f: Dictionary) -> void:
	_leer()
	var h: Herde = spiel.herde
	spiel.held.setze(_davor(ort), "UP")
	var vor: int = spiel.held_werte().stufe
	spiel.held_werte().stufe = int(spiel.karte.daten.get("stufe", 1)) + 5
	var s := _gegner("goblin", _weit(f, 20))
	h.laerm(ort, WEIT)
	for i in 900: h.schritt(0.05)
	pruefe(kaempfe.is_empty() and not s.jagt and (s.heimweg or h.zum_krach.is_empty()), "sehr starker Held: er weicht ihm aus, kein Kampf")
	spiel.held_werte().stufe = vor


## solange Text offen ist, steht die Uhr der Monster; danach läuft er weiter
func _dialog(ort: Vector2i, f: Dictionary) -> void:
	_leer()
	var h: Herde = spiel.herde
	var wo := _weit(f, 20)
	_held_fort(wo, ort)
	var s := _gegner("goblin", wo)
	h.laerm(ort, WEIT)
	for i in 40: h.schritt(0.05)
	spiel.ui.sage([{"text": "…"}])
	spiel.set_process(true)
	var wo_jetzt := s.kachel
	var uhr := h.jetzt
	for i in 30: await process_frame
	pruefe(spiel.ui.spricht() and h.jetzt == uhr and s.kachel == wo_jetzt and h.zum_krach.has(s), "Text offen: er steht, der Krach gilt weiter")
	spiel.set_process(false)
	await _lies()
	pruefe(_bis_truhe(s, ort) >= 0.0, "Text zu: er kommt")


## der Held verlässt die Karte mitten im Lauf und kommt wieder: er läuft dort weiter; ein geladener Stand weiß nichts mehr davon
func _fort_und_wieder(ort: Vector2i, f: Dictionary) -> void:
	_leer()
	var h: Herde = spiel.herde
	var wo := _weit(f, 20)
	_held_fort(wo, ort)
	var fort: Vector2i = spiel.held.kachel
	h.laerm(ort, WEIT)
	var s := _gegner("goblin", wo)
	h.laerm(ort, WEIT)
	for i in 80: h.schritt(0.05)
	var stand := s.kachel
	spiel.betrete("forest", Vector2i(10, 29), "UP")
	for i in 5: await process_frame
	await _lies()
	spiel.betrete("cave", fort, "UP")
	for i in 5: await process_frame
	await _lies()
	spiel.set_process(false)
	h = spiel.herde
	pruefe(h.liste.size() == 1 and _luft(h.liste[0].kachel, stand) <= 2 and stand != wo, "wieder auf der Karte: er steht, wo er war (%s)" % stand)
	kaempfe.clear()
	h.frieden_bis = 0
	h.aus = false
	pruefe(h.liste.size() == 1 and _bis_truhe(h.liste[0], ort) >= 0.0, "und kommt noch bis zur Truhe")
	Herde.neues_spiel()     # so beginnt auch ein geladener Stand (spiel.gd starte)
	spiel.betrete("cave", fort, "UP")
	for i in 5: await process_frame
	await _lies()
	spiel.set_process(false)
	pruefe(spiel.herde.zum_krach.is_empty(), "geladener Stand: keiner ist unterwegs")


## kurz danach kracht die nächste Truhe: derselbe geht zur neuen, wenn er der nächste ist
func _zweite_truhe() -> void:
	var k := await _hin("deep_forest", "deep_3")
	var a := Vector2i(int(k["x"]), int(k["y"]))
	var k2: Dictionary = (spiel.karte.daten["kisten"] as Array).filter(func(o: Dictionary) -> bool: return String(o["id"]) == "deep_4")[0]
	var b := Vector2i(int(k2["x"]), int(k2["y"]))
	_leer()
	var h: Herde = spiel.herde
	var s := _gegner("goblin", _weit(_felder(a), 15))
	_held_fort(s.kachel, a)
	h.laerm(a, WEIT)
	for i in 60: h.schritt(0.05)
	var s2 := _gegner("goblin", _weit(_felder(b), 15))
	pruefe(h.laerm(b, WEIT) == [s2] and h.zum_krach.size() == 2, "zweite Truhe: ihr Nächster kommt dazu")
	var da := [false, false]
	for i in 1200:
		h.schritt(0.05)
		da = [da[0] or _luft(s.kachel, a) <= 1, da[1] or _luft(s2.kachel, b) <= 1]
	pruefe(da == [true, true] and kaempfe.is_empty(), "jeder ist an seiner Truhe gewesen")
	_leer()
	s = _gegner("goblin", _weit(_felder(b), 15))
	h.laerm(b, WEIT)
	h.laerm(b, WEIT)
	pruefe(h.zum_krach.size() == 1 and _bis_truhe(s, b) >= 0.0, "zweimal dieselbe Stelle: er kommt einmal")


func _schutzort() -> void:
	await _hin("deep_forest", "deep_3")
	_leer()
	var h: Herde = spiel.herde
	var ort := Vector2i(39, 31)
	_gegner("goblin", _weit(_felder(ort), 15))
	spiel.held.setze(Vector2i(21, 21), "DOWN")
	pruefe(not h.sicher(spiel.held.kachel).is_empty() and h.laerm(ort, WEIT).is_empty(), "Held an Morwens Feuer: keiner kommt")
	# ein Krach gleich neben dem Kreis: der Weg führt nie hindurch
	var s: Streuner = h.liste[0]
	var rand_ := Vector2i(21, 26)
	for p: Vector2i in [Vector2i(21, 27), Vector2i(15, 21), Vector2i(27, 21), Vector2i(21, 15)]:
		if _felder(p).size() > 50: rand_ = p
	var f := _felder(rand_)
	var drueben := _weit(f, WEIT)
	h._raeume(s)
	h.liste.clear()
	Herde.bestand[spiel.karte.id] = []
	_held_fort(drueben, rand_)
	s = _gegner("goblin", drueben)
	h.laerm(rand_, WEIT)
	var drin := false
	var t := 0.0
	while t < 40.0 and _luft(s.kachel, rand_) > 1:
		h.schritt(0.05); t += 0.05
		drin = drin or h.sicher(s.kachel).has("text")
	pruefe(t < 40.0 and not drin, "am Schutzkreis vorbei, nie hindurch (%.1f s)" % t)


func _klang(kl: Node, bestand: Array) -> void:
	var k := await _hin("deep_forest", "deep_3")
	_kraft(7)
	for mit: bool in [false, true]:
		kl.liste["sfx"] = bestand + (["krach_1", "krach_2", "krach_3"] if mit else [])
		var folge: Array = []
		for i in 12:
			kl.protokoll.clear()
			spiel.zustand.flaggen.erase("kiste:deep_3")
			spiel.truhe_aufbrechen_ergebnis(k)
			folge.append_array(kl.protokoll.map(func(p: Dictionary) -> String: return String(p["was"])).filter(func(n: String) -> bool: return n.begins_with("krach") or n.begins_with("chest")))
		if mit:
			var gleich := range(1, folge.size()).any(func(i: int) -> bool: return folge[i] == folge[i - 1])
			pruefe(folge.size() == 12 and folge.all(func(n: String) -> bool: return n.begins_with("krach_")) and not gleich, "Krach statt Öffnen, nie zweimal derselbe: %s" % [folge])
			pruefe(["krach_1", "krach_2", "krach_3"].all(func(n: String) -> bool: return folge.has(n)), "alle drei Fassungen kommen vor")
			kl.protokoll.clear()
			spiel.zustand.flaggen.erase("kiste:deep_3")
			spiel.truhe_knacken_ergebnis(k, true)
			pruefe(kl.protokoll.any(func(p: Dictionary) -> bool: return String(p["was"]).begins_with("chest")) and not kl.protokoll.any(func(p: Dictionary) -> bool: return String(p["was"]).begins_with("krach")), "Knacken klingt wie bisher")
		else:
			pruefe(folge.size() == 12 and folge.all(func(n: String) -> bool: return n.begins_with("chest")), "ohne Krach-Aufnahmen bleibt es beim heutigen Klang: %s" % [folge.slice(0, 3)])
	kl.liste["sfx"] = bestand


func _bilder() -> void:
	for f: float in [1.0, 1.3]:
		Stil.schriftfaktor = f
		Stil.SP = AktionsKnopf.DP * 1.04 * f
		await _spiel()
		for b: Array in [["forest", "forest_1", 4], ["forest", "forest_1", 5], ["cave", "cave_4", 6], ["cave", "cave_4", 7]]:
			for sprache: String in ["de", "en"]:
				if sprache == "en" and b[2] >= 5 and b[1] == "forest_1" or sprache == "en" and b[2] == 7: continue
				Sprache.setze(sprache)
				_kraft(b[2])
				spiel.held_werte().ausstatten(spiel.zustand.neue_uid)     # sonst steht er unbekleidet da
				var k := await _hin(b[0], b[1])
				spiel.herde.aus = true
				spiel.set_process(true)
				spiel.zustand.flaggen.erase("kiste:" + String(b[1]))
				spiel.szene.clear()
				for i in 40: await process_frame
				spiel.oeffne_kiste(k)
				for i in 120: await process_frame
				var name_ := "%s_kraft%d_%s_%d" % [b[1], b[2], sprache, int(f * 100)]
				print("Bild %s %s" % [name_, error_string(root.get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("BILD"), name_]))])
				await _lies()
		spiel.queue_free()
		await process_frame
