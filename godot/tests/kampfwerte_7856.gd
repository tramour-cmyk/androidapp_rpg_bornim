extends SceneTree
# 785.6 (MenuScreen.kt 882–887): die Kampfwerte im Reiter Ausruestung zeigen die Boni der getragenen Stuecke, die in keinem anderen
# Wert stecken: nach BRS Zauberschaden und Abwehrprobe in Prozent, nur wenn groesser 0; Lebensraub, Widerstand, Goldfund, EP nicht.
# K1-081: unter „Schaden“ steht der Schaden der Zweitwaffe, so gross wie im Kampf nach dem Wechsel (Guete, Zustand, defekt Faustkampf);
# ohne Zweitwaffe keine Zeile mehr als zuvor.
# Aufruf: im Ordner godot mit -s res://tests/kampfwerte_7856.gd -> „KAMPFWERTE7856 n Fehler“

const Mars = preload("res://regeln/mars.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Kerbe = preload("res://regeln/kerbe.gd")

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func texte(n: Node) -> Array:
	return n.find_children("*", "Label", true, false).map(func(l): return (l as Label).text.replace(char(0xA0), " "))

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	for mit in [false, true]:
		var z := Zustand.new()
		var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
		if mit: hw.ausruestung["AMULET"] = {"uid": z.neue_uid(), "base": "amulet", "rarity": "RARE", "ilvl": 1, "plus": 0,
			"rolls": [["SPELL", 5], ["TENACITY", 3]], "unique": null, "name_seed": 0}
		var m := Menue.new(hw, z)
		ebene.add_child(m)
		m.reiter = "ausruestung"; m.baue()
		await process_frame
		var t := texte(m.inhalt)
		for p in [["Zauberschaden", "+5 %"], ["Abwehrprobe", "+3 %"]]:
			var k := t.find(p[0])
			pruefe((k >= 0) == mit, "%s %s" % [p[0], "fehlt" if mit else "ohne Bonus da"])
			if mit and k >= 0: pruefe(k + 1 < t.size() and t[k + 1] == p[1], "%s: %s statt %s" % [p[0], t[k + 1] if k + 1 < t.size() else "-", p[1]])
		for alt in ["Lebensraub", "Widerstand", "Goldfund"]: pruefe(not t.has(alt), "%s steht da" % alt)
		m.free()
	await _zweitwaffe(ebene)
	print("KAMPFWERTE7856 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func stueck(uid: int, base: String, guete := 0, punkte := 100.0) -> Dictionary:
	return {"uid": uid, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": guete, "haltbar": punkte, "rolls": [], "unique": null, "name_seed": 0}

## Schaden eines Treffers im Kampf, nachdem der Held die Zweitwaffe gezogen hat: Groessen des Kaempfers wie Kerbe.held_schlag, Rechnung
## Brs.schaden_roh, gleiche Stufe, kein Glueck, nicht kritisch, mittlere Streuung
func im_kampf(hw: BrsHeld) -> Array:
	var tab := Tabellen.lade()
	var wolf: Dictionary = {}
	for m: Variant in tab.monsters:
		if String(m.id) == "wolf": wolf = (m as Dictionary).duplicate(true)
	var sheet: Dictionary = Aufruf.blatt(hw, Aufruf.ersatzwaffe(hw))
	var f: Variant = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 99, sheet.second, {})
	var mars := Mars.new([f], [Mars.monster_fighter("g0", Vector2i(0, 0), wolf, 1)], tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	mars.brs_einrichten()
	mars.kerbe = true
	mars.gk = Kerbe.new(mars)
	mars.gk._einrichten()
	mars._draw(f)
	pruefe(f.zweite(), "die Zweitwaffe ist nicht gezogen")
	var wd: Dictionary = mars.gk._waffe(f)
	var gw: Variant = wd.get("grundwert")
	var grund := float(wd["schaden"]) * BrsKampf.faktor_held(f.b, wd.zweite) + (float(f.b.werte.get(gw, 0)) if gw != null else 0.0)
	var n := Brs.runde(Brs.schaden_roh(grund, float(f.b.fert.get(wd.gruppe, 0)), 0.0, 1.0, 1.0, 0.5))
	# kritisch in Prozent wie Kerbe.held_schlag: Gruppe der gezogenen Waffe, dazu die Zusatzeigenschaften
	var krit := roundi(BrsKampf.krit_prozent(f.b.werte, wd.gruppe, float(f.b.fert.get(wd.gruppe, 0)))) + int(f.b.get("zusatz", {}).get("krit", 0))
	if mars.ebene != null:
		mars.ebene.mars = null
		mars.ebene = null
	return [n, krit]

func _zweitwaffe(ebene: CanvasLayer) -> void:
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	hw.ausruestung["MAIN_HAND"] = stueck(9001, "longsword", 1)
	# „Fertigkeit +n“ der getragenen Stuecke zaehlt auch fuer die gezogene Waffe
	hw.ausruestung["RING"] = {"uid": 9002, "base": "ring", "rarity": "EPIC", "ilvl": 1, "rolls": [["SKILL", 5, "Dolche"]], "unique": null, "name_seed": 0}
	var m := Menue.new(hw, z)
	ebene.add_child(m)
	m.reiter = "ausruestung"
	for sprache: Array in [["de", "Schaden", "Schaden (Zweitwaffe)", "Kritisch"], ["en", "Damage", "Damage (Second weapon)", "Critical"]]:
		Sprache.setze(sprache[0])
		hw.zweite = null
		m.baue()
		await process_frame
		var ohne := texte(m.inhalt)
		var o := ohne.find(sprache[1])
		pruefe(o >= 0 and ohne[o + 1] == str(hw.schaden()) and ohne[o + 2] == sprache[3], "%s ohne Zweitwaffe: %s" % [sprache[0], ohne.slice(o, o + 3)])
		pruefe(not ohne.has(sprache[2]), "%s: Zeile der Zweitwaffe ohne Zweitwaffe da" % sprache[0])
		var werte := {}
		var krits := {}
		for base: String in ["dagger", "longsword", "shortbow", "quarterstaff", "throwing_knife"]:
			for guete: int in [0, 2]:
				for punkte: float in [100.0, 70.0, 30.0, 0.0]:
					var was := "%s %s, Güte %d, Punkte %d" % [sprache[0], base, guete, punkte]
					hw.zweite = stueck(9003, base, guete, punkte)
					m.baue()
					await process_frame
					var t := texte(m.inhalt)
					var k := t.find(sprache[1])
					var kampf := im_kampf(hw)
					var soll := str(kampf[0])
					werte[soll] = true
					pruefe(t.slice(k, k + 5) == [sprache[1], str(hw.schaden()), sprache[2], soll, sprache[3]], "%s: %s, im Kampf %s" % [was, t.slice(k, k + 5), soll])
					var zk := t.find("%s (%s" % [sprache[3], String(sprache[2]).get_slice("(", 1)])
					var ks := ("%d %%" if sprache[0] == "de" else "%d%%") % kampf[1]
					pruefe(zk == k + 6 and t[zk + 1] == ks, "%s: kritisch der Zweitwaffe %s, im Kampf %s" % [was, t.slice(k + 4, k + 8), ks])
					krits[ks] = true
		pruefe(krits.size() > 1, "kritisch ändert sich mit der Zweitwaffe nie: %s" % [krits.keys()])
		pruefe(werte.size() > 3, "Güte, Zustand und Art ändern die Zahl nicht: %s" % [werte.keys()])
	m.free()
	Sprache.setze("de")
