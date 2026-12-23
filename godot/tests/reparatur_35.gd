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
	var rb := Geschichte.reparatur_befehle(hw, z)
	pruefe("Angebot", texte(rb), ["Hrmpf. Zeig her. Für %d Gold ist alles wie neu." % soll])
	pruefe("danach die Liste", String(rb[-1]["art"]), "reparatur_liste")
	# Tasche zaehlt mit, Magisches nicht
	z.beutel.append({"uid": 2, "base": "chain_shirt", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 90.0})
	z.beutel.append({"uid": 3, "base": "dagger", "rarity": "EPIC", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 10.0})
	a = Reparatur.angebot(hw, z)
	pruefe("zwei Stuecke, Episches nicht", (a["stuecke"] as Array).size(), 2)
	pruefe("magisch gemerkt", bool(a["magisch"]), true)
	var t := texte(Geschichte.reparatur_befehle(hw, z))
	pruefe("Zauberkram genannt", t.size() == 2 and t[1] == Sprache.t(Geschichte.BORIN_REP["magisch"]), true)
	pruefe("Summe der Stueckpreise", int(a["preis"]), Reparatur.preis(schwert) + Reparatur.preis(z.beutel[0]))
	# Gold reicht nicht: nichts passiert
	z.gold = int(a["preis"]) - 1
	pruefe("alles: zu wenig Gold", Reparatur.alles(hw, z), false)
	pruefe("Schwert unveraendert", Abnutzung.punkte(schwert), 40.0)
	# Liste (Chef 07.12. ueber Sokrates 11:28): oben alles, dann je Stueck; was das Gold nicht deckt, grau
	var rs := ReparaturSchirm.new(hw, z)
	root.add_child(rs)
	if rs.offen == null: rs.baue()
	var frei := 0
	var grau := 0
	for c in rs.get_children(true) + rs.find_children("*", "PanelContainer", true, false):
		if c.has_meta("frei"):
			if bool(c.get_meta("frei")): frei += 1
			else: grau += 1
	pruefe("Liste: alles grau, beide Stuecke frei", [frei, grau], [2, 1])
	var ergebnis := [null]
	rs.zu.connect(func(r: bool): ergebnis[0] = r)
	rs.schliesse()
	pruefe("Liste zu meldet", ergebnis[0], false)
	pruefe("nichts repariert, Stuecke bezahlbar: still", texte(Geschichte.nach_liste_befehle(false, hw, z)), [])
	var gold_vorher := z.gold
	z.gold = 0
	pruefe("nichts bezahlbar: ohne Gold kein Hammer", texte(Geschichte.nach_liste_befehle(false, hw, z)), [Sprache.t(Geschichte.BORIN_REP["gold"]), Sprache.t(Geschichte.BORIN_REP["antwort"])])   # Chef 07.12., 19:57: Borins Knopf erscheint wieder
	z.gold = gold_vorher
	# einzeln: nur das Schwert
	var vor := z.gold
	pruefe("einzeln", Reparatur.einzeln(z, schwert), true)
	pruefe("einzeln bezahlt", z.gold, vor - soll)
	pruefe("Schwert wie neu", Abnutzung.punkte(schwert), 100.0)
	schwert["haltbar"] = 40.0
	# alles: gezahlt, wie neu
	z.gold = int(Reparatur.angebot(hw, z)["preis"]) + 5
	pruefe("alles", Reparatur.alles(hw, z), true)
	pruefe("fertig", texte(Geschichte.nach_liste_befehle(true, hw, z)), [Sprache.t(Geschichte.BORIN_REP["fertig"]), Sprache.t(Geschichte.BORIN_REP["antwort"])])   # Chef 07.12., 19:57: Borins Knopf erscheint wieder
	pruefe("Gold abgezogen", z.gold, 5)
	pruefe("Schwert wie neu", Abnutzung.punkte(schwert), 100.0)
	pruefe("Kette wie neu", Abnutzung.punkte(z.beutel[0]), 100.0)
	pruefe("Episches bleibt", Abnutzung.punkte(z.beutel[1]), 10.0)
	pruefe("nur Magisches beschaedigt", texte(Geschichte.reparatur_befehle(hw, z)), [Sprache.t(Geschichte.BORIN_REP["magisch"])])
	# Ruf-Nachlass (3.3, Chef 23.12.: B; ein Auftrag hebt um eine Stufe): Borin nach seinem Auftrag „Bekannt“, 10 % weniger
	pruefe("Rufstufen", Ansehen.w()["rabatt"], {"Fremd": 0.0, "Bekannt": 0.1, "Geschätzt": 0.2, "Vertraut": 0.3})
	var rz := Zustand.new()
	schwert["haltbar"] = 40.0
	var roh := Reparatur.preis_stueck(schwert)
	pruefe("Borin Fremd: voller Preis", Reparatur.preis(schwert, "borin", rz), ceili(roh - 0.0001))
	rz.setze("job_pelts_done")
	pruefe("Thessas Auftrag zaehlt bei Borin nicht", Reparatur.preis(schwert, "borin", rz), ceili(roh - 0.0001))
	rz.setze("job_tusks_done")
	pruefe("Borin Bekannt: 10 % weniger", Reparatur.preis(schwert, "borin", rz), ceili(roh * (1.0 - 0.1) - 0.0001))
	pruefe("Angebot mit Ruf", int(Reparatur.angebot(hw, rz)["preis"]), Reparatur.preis(schwert, "borin", rz))
	schwert.erase("haltbar")
	# Borin bietet es im Gespraech an
	var g: Array = Geschichte.gespraech("borin", z)
	pruefe("Borin: Knopf", g.any(func(c: Dictionary) -> bool: return String(c["art"]) == "knopf" and Sprache.t(c["knopf"]) == "Kannst du mein Zeug flicken?" and String(c["dann"][0]["art"]) == "reparatur"), true)
	# Reparaturset: +25, hoechstens bis 50; nur Stuecke unter 50
	var id := String(w["set_id"])
	pruefe("Set im Katalog, 10 Gold", Katalog.preis(id), 10)
	pruefe("Set bei Thessa", Katalog.laden("Thessa").has(id), true)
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
	# drei Wortlaute je Satz (Chef 07.12., 13:39): erstes Mal W1, danach nie zweimal derselbe hintereinander, alle drei kommen vor
	var zz := Zustand.new()
	var gesehen := {}
	var vorher := -1
	for n in 12:
		var bf := Geschichte.nach_liste_befehle(true, hw, zz)
		var vb: Dictionary = bf.filter(func(c): return String(c["art"]) == "variante")[0]
		var wahl := int(vb["wahl"])
		if n == 0: pruefe("Wortlaut 1 zuerst", wahl, 0)
		if wahl == vorher: pruefe("nicht zweimal derselbe", wahl, -1)
		pruefe("Marke", String(vb["marke"]), "3.5.borin.fertig")
		if n == 0: pruefe("danach wieder Borins Knopf", bf[-1].get("dann", []), [{"art": "reparatur", "wer": "borin"}])
		gesehen[wahl] = true
		vorher = wahl
		zz.varianten["3.5.borin.fertig"] = [n + 1, wahl]
	pruefe("alle drei Wortlaute", gesehen.size(), 3)
	pruefe("Lage zustand=30", Testmodus.lage_fehler({"zustand": "30"}), [])
	pruefe("Lage zustand=101 falsch", Testmodus.lage_fehler({"zustand": "101"}).size(), 1)
	_liste_bleibt.call_deferred()

## Fund 308 (Chef 07.12., 17:26): nach einer Einzelreparatur bleibt die Liste offen und ist aktuell; leer: zu
func _liste_bleibt() -> void:
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.ausruestung.clear()
	var z := Zustand.new()
	var a := {"uid": 11, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 40.0}
	var b := {"uid": 12, "base": "round_shield", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 40.0}
	hw.ausruestung["MAIN_HAND"] = a
	hw.ausruestung["OFF_HAND"] = b
	z.gold = 1000
	var rs := ReparaturSchirm.new(hw, z)
	var zu := [null]
	rs.zu.connect(func(r: bool): zu[0] = r)
	root.add_child(rs)
	for i in 3: await process_frame
	var zeilen := func() -> Array: return rs.find_children("*", "PanelContainer", true, false).filter(func(c: Node) -> bool: return c.has_meta("frei") and c.is_inside_tree() and not c.is_queued_for_deletion())
	pruefe("Liste: alles und zwei Stuecke", zeilen.call().size(), 3)
	var gold := z.gold
	Reparatur.einzeln(z, a); rs.repariert = true; rs.baue()
	for i in 3: await process_frame
	pruefe("nach einem Stueck: Liste offen", zu[0], null)
	pruefe("nach einem Stueck: alles und ein Stueck", zeilen.call().size(), 2)
	pruefe("Gold abgezogen", z.gold < gold, true)
	Reparatur.einzeln(z, b); rs.baue()
	for i in 3: await process_frame
	pruefe("nichts mehr: zu, repariert", zu[0], true)
	print("REPARATUR35 %d Fehler" % fehler)
	quit(1 if fehler else 0)
