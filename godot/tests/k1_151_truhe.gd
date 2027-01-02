extends SceneTree
# K1-151 (Chef 02.01., 15:51 und 16:01: „Ja, eine Knackstruhe“): Graks Truhe cave_4 in seiner Halle. Frei erreichbar; solange Grak
# lebt, geht sie nicht auf (wer sie anfasst, hat ihn am Hals); danach knacken, aufbrechen oder Graks Schlüssel, auch wenn Lyra schon frei und
# der Schlüssel verbraucht ist, ohne Dietrich; Satz [954a.1.grak.truhe], Gold und Ausrüstung, nur einmal; alter Spielstand nach
# Kapitel 1: Truhe zu und voll. Maßgeblich: Zeile K1_151_TRUHE.

const SATZ := {"de": "Gold, sauber gezählt, in grauen Beuteln. Der Lohn für jede Seele.", "en": "Gold, neatly counted, in gray pouches. The price of every soul."}
var fehler := 0
var spiel

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func lies() -> Array:
	var z := []
	for i in 40:
		if not spiel.ui.spricht(): break
		z.append(String(spiel.ui.text.text))
		spiel.ui.naechste()
		await process_frame
	return z

func knoepfe() -> Array: return spiel.knopf_offen.map(func(k: Dictionary) -> String: return String(k["knopf"]["de"]))

func _lauf() -> void:
	Sprache.setze("de"); Sprache.lade()
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	await lies()
	var z: Zustand = spiel.zustand
	z.setze("cave_seen"); z.setze(Geschichte.GATE_OPEN)
	var stark := BrsHeld.neu("Mensch", "Wachsoldat")     # K1-157: ein mittleres Schloss bricht erst ab Kraft 7 auf
	stark.verteilt["kraft"] = 7
	z.brs = stark.als_daten()
	spiel.werte = null
	spiel.betrete("cave", Vector2i(10, 6), "UP")
	for i in 5: await process_frame
	await lies()
	spiel.set_process(false)
	if spiel.herde: spiel.herde.aus = true
	var kisten: Array = spiel.karte.daten["kisten"].filter(func(c: Dictionary) -> bool: return String(c["id"]) == "cave_4")
	pruefe(kisten.size() == 1, "Graks Truhe cave_4 steht in der Höhle")
	if kisten.is_empty(): _ende(); return
	var k: Dictionary = kisten[0]
	var ort := Vector2i(int(k["x"]), int(k["y"]))
	pruefe(ort.y <= 3 and spiel.karte.zeichen(ort) == "C" and spiel.kiste(ort) == k, "in Graks Halle: %s" % ort)
	pruefe(int(k.get("schloss", 0)) == 2 and not k.has("falle"), "verschlossen, mittel, ohne Falle")

	# erreichbar vom Tor, und niemand steht dadurch fest: Lyra und Grak haben je einen freien Weg zum Tor
	var frei := {Vector2i(10, 4): true}
	var offen := [Vector2i(10, 4)]
	while not offen.is_empty():
		var t: Vector2i = offen.pop_back()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not frei.has(t + d) and spiel.karte.begehbar(t + d): frei[t + d] = true; offen.append(t + d)
	var davor: Array = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT].map(func(d: Vector2i) -> Vector2i: return ort + d).filter(func(t: Vector2i) -> bool: return frei.has(t))
	pruefe(davor.has(ort + Vector2i.DOWN), "von vorn erreichbar: %s" % [davor])
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) in ["grak", "lyra_cave"]:
			pruefe(l.kachel != ort and [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(d: Vector2i) -> bool: return frei.has(l.kachel + d)), "%s steht frei" % l.daten["id"])
	spiel.held.setze(ort + Vector2i.DOWN, "UP")
	spiel.held.rotation.y = PI
	pruefe(spiel.angebot(ort + Vector2i.DOWN)[0] == "OPEN", "Knopf „Öffnen“ vor der Truhe: %s" % [spiel.angebot(ort + Vector2i.DOWN)])

	# Grak lebt: zu, er spricht und greift an
	z.dazu("lockpick", 2)
	spiel.oeffne_kiste(k)
	pruefe(spiel.knopf_offen.is_empty() and not z.has("kiste:cave_4") and spiel.szene.any(func(c: Dictionary) -> bool: return String(c["art"]) == "kampf" and String(c["monster"]) == "hobgoblin_captain"), "solange Grak lebt: kein Öffnen, er stellt den Helden")
	spiel.szene.clear(); await lies()

	# Grak besiegt, Lyra noch nicht befreit, und danach: je Stand alle drei Wege
	z.setze(Geschichte.GRAK_DEFEATED)
	for stand: String in ["Schlüssel in der Tasche", "Lyra frei, Schlüssel verbraucht, Kapitel 1 vorbei"]:
		if stand.begins_with("Lyra"):
			z.taschen.erase("grak_key")
			for f in [Geschichte.LYRA_RESCUED, Geschichte.LYRA_GONE, Geschichte.CHAPTER1_DONE]: z.setze(f)
		else: z.dazu("grak_key")
		for weg: int in [0, 1, 2]:
			z.flaggen.erase("kiste:cave_4")
			z.taschen.erase("lockpick")
			if weg == 0: z.dazu("lockpick", 1)
			var gold: int = z.gold
			var beutel: int = z.beutel.size()
			var schluessel: int = z.anzahl("grak_key")
			spiel.oeffne_kiste(k)
			pruefe(knoepfe() == ["Knacken (Schlösser knacken)", "Aufbrechen (Kraft)", "Graks Schlüssel"], "%s: drei Wege %s" % [stand, knoepfe()])
			if spiel.knopf_offen.size() != 3: continue
			var zeilen: Array
			if weg == 0:
				spiel._knopf_ausgelassen()
				await lies()
				spiel.spiele(spiel.truhe_knacken_ergebnis(k, true))
			else: spiel._knopf_gewaehlt(weg)
			zeilen = await lies()
			pruefe(z.has("kiste:cave_4") and z.gold == gold + int(k["gold"]) and z.beutel.size() == beutel + 1, "%s, Weg %d: offen, %d Gold, %d Stück Ausrüstung" % [stand, weg, z.gold - gold, z.beutel.size() - beutel])
			pruefe(zeilen.has(SATZ["de"]) and zeilen.any(func(t: String) -> bool: return t.contains(str(int(k["gold"])))), "Satz [954a.1.grak.truhe] und Goldzeile: %s" % [zeilen])
			pruefe(z.anzahl("grak_key") == schluessel, "Graks Schlüssel bleibt für Lyras Ketten")
			spiel.oeffne_kiste(k)
			pruefe(spiel.knopf_offen.is_empty() and (await lies()) == [Sprache.u("chestEmpty")] and z.gold == gold + int(k["gold"]), "ein zweites Mal leer")
	var g: Dictionary = (load("res://skripte/geschichte.gd") as GDScript).get_script_constant_map()
	pruefe(g.get("GRAK_TRUHE_SATZ", {}) == SATZ, "Satz wortgetreu, deutsch und englisch")

	# alter Spielstand: die Flagge fehlt, der Deckel ist zu; stand der Held auf dem Feld, kommt er weg
	z.flaggen.erase("kiste:cave_4")
	spiel.betrete("cave", ort, "DOWN")
	for i in 5: await process_frame
	pruefe([Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT].any(func(d: Vector2i) -> bool: return spiel.karte.begehbar(spiel.held.kachel + d)), "alter Stand auf dem Feld der Truhe: nicht eingesperrt (%s)" % spiel.held.kachel)
	_ende()

func _ende() -> void:
	print("K1_151_TRUHE %s, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", fehler])
	quit(1 if fehler else 0)
