extends SceneTree
# 542 (Abgleich Build 249: Jorins „Feuer am Steinkreis“ nicht abschliessbar, Gwennas Ring nicht findbar, Aldrics Ring als Ding):
# ohne Bild; wie alt (Jobs.findAt, Jobs.ringIn, Uniques.make): am Steinkreis des Fluesterwalds liegt bei angenommenem Auftrag der
# Fetzen (Knopf „LOOK“), in der Truhe cave_3 Gwennas Ring (auch wenn sie schon leer war), und Aldrics Ring kommt als Ausruestung
# (Einzelstueck) in die Tasche. Braucht godot/daten wie im Bau. Aufruf: im Ordner godot mit -s res://tests/auftraege_542.gd
# -> „AUFTRAEGE n Fehler“

func _initialize() -> void: _lauf.call_deferred()

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if ist != soll: fehler += 1; print("FEHLER %s: %s statt %s" % [was, ist, soll])
	else: print("gut %s" % was)

func lies(spiel) -> Array:
	var gelesen := []
	for i in 30:
		if not spiel.ui.spricht(): break
		gelesen.append(String(spiel.ui.text.text))
		spiel.ui.naechste()
		await process_frame
	return gelesen

## K1-082, K1-083 (Chef 31.12.): Gold und Gabe aus einem Gespräch klingen einmal, die Truhe nur mit ihrem eigenen Klang, jede
## Bezahlung bei Borin einmal; ein leerer Beutel (0 Gold) schweigt
func _klaenge() -> Array:
	return root.get_node("Klang").protokoll.map(func(e): return String(e.was).get_slice("_", 0)).filter(func(w): return w in ["coins", "loot", "chest"])

func _klang_082(spiel) -> void:
	var k = root.get_node("Klang")
	for fall in [["Gold im Gespräch", [{"art": "gold", "anzahl": 3}], ["coins"]], ["Gabe im Gespräch", [{"art": "geben", "ding": "herbs", "anzahl": 1}], ["loot"]],
			["kein Gold", [{"art": "gold", "anzahl": 0}], []]]:
		k.protokoll.clear()
		spiel.spiele(fall[1])
		await process_frame
		pruefe("Klang " + String(fall[0]), _klaenge(), fall[2])
		await lies(spiel)
	k.protokoll.clear()
	spiel.oeffne_kiste({"id": "probe_082", "ding": "herbs", "gold": 2})
	await process_frame
	await lies(spiel)
	pruefe("Klang Truhe wie bisher", _klaenge(), ["chest"])
	var z: Zustand = spiel.zustand
	var gold := z.gold
	z.gold = 500
	var stuecke := []
	for i in 2: stuecke.append({"uid": 9080 + i, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 40.0})
	z.beutel.append_array(stuecke)
	for fall in [["einzeln", 1, ["coins"]], ["alles", 0, ["coins"]]]:
		k.protokoll.clear()
		spiel.oeffne_reparatur("borin")
		await process_frame
		var vor := z.gold
		var rs = spiel.reparatur_schirm
		if int(fall[1]) == 1:
			if Reparatur.einzeln(z, stuecke[0], "borin"): rs._bezahlt()
		elif Reparatur.alles(spiel.held_werte(), z, "borin"): rs._bezahlt()
		pruefe("Reparatur %s bezahlt" % fall[0], z.gold < vor, true)
		pruefe("Klang Reparatur " + String(fall[0]), _klaenge(), fall[2])
		rs.schliesse()
		await process_frame
		await lies(spiel)
	k.protokoll.clear()
	spiel.oeffne_reparatur("borin")
	await process_frame
	if spiel.reparatur_schirm != null: spiel.reparatur_schirm.schliesse()
	await process_frame
	pruefe("Klang ohne Reparatur", _klaenge(), [])
	await lies(spiel)
	for g in stuecke: z.beutel.erase(g)
	z.gold = gold

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	var z := Zustand.new()
	pruefe("Fetzen: ohne Auftrag nichts", Auftraege.fund_bei(z, "forest", "I").size(), 0)
	Auftraege.nimm(z, Auftraege.von("stones"))
	pruefe("Fetzen: mit Auftrag am Stein", Auftraege.fund_bei(z, "forest", "I").size(), 2)
	pruefe("Fetzen: nicht anderswo", [Auftraege.fund_bei(z, "deep_forest", "I").size(), Auftraege.fund_bei(z, "forest", "T").size()], [0, 0])
	z.dazu(Auftraege.RAG)
	pruefe("Fetzen: schon in der Tasche", Auftraege.fund_bei(z, "forest", "I").size(), 0)
	pruefe("Ring: ohne Auftrag nicht", Auftraege.ring_in(z, "cave_3"), false)
	Auftraege.nimm(z, Auftraege.von("ring"))
	pruefe("Ring: mit Auftrag in cave_3", [Auftraege.ring_in(z, "cave_3"), Auftraege.ring_in(z, "cave_1")], [true, false])
	# im Spiel
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	await lies(spiel)
	var sz: Zustand = spiel.zustand
	await _klang_082(spiel)
	spiel.spiele([{"art": "geben", "ding": "ring_protection", "anzahl": 1}])
	await process_frame
	var t: Array = await lies(spiel)
	var ring = null
	for g in sz.beutel:
		if g.get("unique") == "ring_protection": ring = g
	pruefe("Aldrics Ring als Ausrüstung", ring != null and String(ring["base"]) == "ring" and String(ring["rarity"]) == "RARE", true)
	pruefe("nicht als Ding", sz.anzahl("ring_protection"), 0)
	pruefe("Fundzeile nennt den Ring", t.size() > 0 and t[0].contains("Ring des Ältesten"), true)
	Auftraege.nimm(sz, Auftraege.von("ring"))
	sz.setze("kiste:cave_3")   # schon leer
	spiel.oeffne_kiste({"id": "cave_3"})
	await process_frame
	t = await lies(spiel)
	pruefe("Gwennas Ring aus der leeren Truhe", [sz.anzahl(Auftraege.RING), t.size() > 0 and t[0].begins_with("Unter Lumpen und Knochen")], [1, true])
	spiel.oeffne_kiste({"id": "cave_3"})
	await process_frame
	t = await lies(spiel)
	pruefe("danach wieder leer", sz.anzahl(Auftraege.RING), 1)
	# Steinkreis im Fluesterwald
	Auftraege.nimm(sz, Auftraege.von("stones"))
	spiel.betrete("forest", Vector2i(1, 1), "DOWN")
	for i in 3: await process_frame
	await lies(spiel)
	var k: Karte = spiel.karte
	var vor := Vector2i(-1, -1)
	for y in k.hoehe:
		for x in k.breite:
			if vor.x < 0 and k.zeichen(Vector2i(x, y)) == "I" and k.begehbar(Vector2i(x, y + 1)): vor = Vector2i(x, y + 1)
	pruefe("Stein mit freiem Feld davor", vor.x >= 0, true)
	if vor.x >= 0:
		# Lauf 310: ein Wolf der Herde stand zufällig neben dem Stein, der Knopf hieß „FIGHT“; die Herde hier räumen
		if spiel.herde != null:
			spiel.herde.aus = true
			for s in spiel.herde.liste: s.queue_free()
			spiel.herde.liste.clear()
		spiel.held.setze(vor, "UP")
		spiel.held.rotation.y = PI
		pruefe("Knopf am Stein", spiel.angebot(vor)[0], "LOOK")
		spiel._aktion()
		await process_frame
		t = await lies(spiel)
		pruefe("Fetzen gefunden", [sz.anzahl(Auftraege.RAG), t.size() > 0 and t[0].begins_with("Zwischen den Steinen")], [1, true])
	print("AUFTRAEGE %d Fehler" % fehler)
	quit(1 if fehler else 0)
