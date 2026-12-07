extends SceneTree
# 3.5 Reparatur (DESIGN-BRS.md 11; Chef 06.12.): Borin repariert am Tisch („Alles reparieren“, 30 % des Ladenpreises anteilig, nichts
# Magisches, Nachlass je Rufstufe, bis Ruf gebaut ist Fremd), Reparaturset bei Thessa (+25, hoechstens bis 50). Ohne Bild, Exit 0 oder 1.
# Aufruf: im Ordner godot mit -s res://tests/reparatur_35.gd (vorher werte.json, held.json, texte.json, gegenstaende.json in daten/)

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if (ist is float or soll is float) and absf(float(ist) - float(soll)) < 0.001: return
	if ist != soll:
		fehler += 1
		print("FALSCH ", was, ": ", ist, " statt ", soll)

func texte(bef: Array) -> Array:
	var r: Array = []
	for c: Dictionary in bef:
		if String(c["art"]) in ["sagen", "knopf"]: r.append(Sprache.t(c["text"] if c.has("text") else c["knopf"]))
	return r

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var w := Reparatur.w()
	pruefe("Anteil 30 %", float(w["handwerker_anteil"]), 0.3)
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.ausruestung.clear()
	var z := Zustand.new()
	var schwert := {"uid": 1, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null}
	hw.ausruestung["MAIN_HAND"] = schwert
	# alles makellos: nichts zu flicken
	pruefe("makellos: nichts", texte(Geschichte.reparatur_befehle(hw, z)), [Sprache.t(Geschichte.BORIN_REP["nichts"])])
	# Preis: 30 % des Ladenpreises, anteilig
	schwert["haltbar"] = 40.0
	var soll := ceili(Beute.preis(schwert) * 0.3 * 0.6 - 0.0001)
	var a := Reparatur.angebot(hw, z)
	pruefe("Preis Schwert auf 40", int(a["preis"]), soll)
	pruefe("Angebot und Knopf", texte(Geschichte.reparatur_befehle(hw, z)), ["Hrmpf. Zeig her. Für %d Gold ist alles wie neu." % soll, "Alles reparieren (%d Gold)" % soll])
	# Tasche zaehlt mit, Magisches nicht
	z.beutel.append({"uid": 2, "base": "chain_shirt", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 90.0})
	z.beutel.append({"uid": 3, "base": "dagger", "rarity": "EPIC", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 10.0})
	a = Reparatur.angebot(hw, z)
	pruefe("zwei Stuecke, Episches nicht", (a["stuecke"] as Array).size(), 2)
	pruefe("magisch gemerkt", bool(a["magisch"]), true)
	var t := texte(Geschichte.reparatur_befehle(hw, z))
	pruefe("Zauberkram genannt", t.size() == 3 and t[1] == Sprache.t(Geschichte.BORIN_REP["magisch"]), true)
	# Gold reicht nicht: nichts passiert
	z.gold = int(a["preis"]) - 1
	pruefe("zu wenig Gold", texte(Geschichte.reparieren_befehle(hw, z)), [Sprache.t(Geschichte.BORIN_REP["gold"])])
	pruefe("Schwert unveraendert", Abnutzung.punkte(schwert), 40.0)
	# Gold reicht: gezahlt, wie neu
	z.gold = int(a["preis"]) + 5
	pruefe("fertig", texte(Geschichte.reparieren_befehle(hw, z)), [Sprache.t(Geschichte.BORIN_REP["fertig"])])
	pruefe("Gold abgezogen", z.gold, 5)
	pruefe("Schwert wie neu", Abnutzung.punkte(schwert), 100.0)
	pruefe("Kette wie neu", Abnutzung.punkte(z.beutel[0]), 100.0)
	pruefe("Episches bleibt", Abnutzung.punkte(z.beutel[1]), 10.0)
	pruefe("nur Magisches beschaedigt", texte(Geschichte.reparatur_befehle(hw, z)), [Sprache.t(Geschichte.BORIN_REP["magisch"])])
	# Ruf-Nachlass als Zahl (Ruf 3.3 nicht gebaut: Fremd)
	pruefe("Rufstufen", w["ruf_rabatt"], {"Fremd": 0.0, "Bekannt": 0.1, "Geschätzt": 0.2, "Vertraut": 0.3})
	pruefe("bis Ruf gebaut: Fremd", Reparatur.rufstufe("borin"), "Fremd")
	# Borin bietet es im Gespraech an
	var g: Array = Geschichte.gespraech("borin", z)
	pruefe("Borin: Knopf", g.any(func(c: Dictionary) -> bool: return String(c["art"]) == "knopf" and Sprache.t(c["knopf"]) == "Kannst du mein Zeug flicken?" and String(c["dann"][0]["art"]) == "reparatur"), true)
	# Reparaturset: +25, hoechstens bis 50; nur Stuecke unter 50
	var id := String(w["set_id"])
	pruefe("Set im Katalog, 10 Gold", Katalog.preis(id), 10)
	pruefe("Set bei Thessa", Geschichte.SHOP_STOCK.has(id), true)
	pruefe("Set Name", Sprache.ding(id), "Reparaturset")
	pruefe("Set Wirkung", LadenSchirm.kurz(id), ["Flickt ein Stück, höchstens bis „Benutzt“."])
	pruefe("Set Bild", FileAccess.file_exists("res://daten/ding-%s.bild" % id), true)
	pruefe("Set Last", Tragkraft.last_von(id), 0.5)
	z.dazu(id, 2)
	schwert["haltbar"] = 10.0
	z.beutel[0]["haltbar"] = 45.0
	pruefe("Ziele unter 50, ohne Episches nicht ausgenommen", Reparatur.set_ziele(hw, z).size(), 3)
	Reparatur.set_flicken(z, schwert)
	pruefe("+25", Abnutzung.punkte(schwert), 35.0)
	Reparatur.set_flicken(z, z.beutel[0])
	pruefe("hoechstens 50", Abnutzung.punkte(z.beutel[0]), 50.0)
	pruefe("zwei Sets verbraucht", z.anzahl(id), 0)
	pruefe("50 ist kein Ziel mehr", Reparatur.set_ziele(hw, z).has(z.beutel[0]), false)
	print("REPARATUR35 %d Fehler" % fehler)
	quit(1 if fehler else 0)
