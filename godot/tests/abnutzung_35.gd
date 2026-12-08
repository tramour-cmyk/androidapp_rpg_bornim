extends SceneTree
# 3.5 Abnutzung (DESIGN-BRS.md 11; Chef 06.12.): Zustandspunkte am Stueck, 4 je Kampf x Stufenfaktor x Guete, Grenzen der Zustaende,
# zwei Warnungen, Defekt wirkt nicht im Kampfblatt, gespeichert im Spielstand. Ohne Bild, Exit 0 oder 1.
# Aufruf: im Ordner godot mit -s res://tests/abnutzung_35.gd (vorher werte.json, held.json, texte.json, gegenstaende.json in daten/)

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if (ist is float or soll is float) and absf(float(ist) - float(soll)) < 0.001: return
	if ist != soll:
		fehler += 1
		print("FALSCH ", was, ": ", ist, " statt ", soll)

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	# Grenzen (werte.json zustand_ab): Makellos ab 90, Benutzt ab 50, Beschaedigt ab 1, Defekt bei 0
	for p in [[100.0, 0], [90.0, 0], [89.9, 1], [50.0, 1], [49.9, 2], [1.0, 2], [0.2, 2], [0.0, 3]]:
		pruefe("Stufe bei %s" % p[0], Abnutzung.stufe_von(float(p[0])), int(p[1]))
	var g := {"base": "longsword", "rarity": "COMMON", "guete": 0}
	pruefe("ohne Punkte makellos", Abnutzung.punkte(g), 100.0)
	pruefe("Langschwert nutzt ab", Abnutzung.nutzt_ab(g), true)
	pruefe("Ring nutzt nicht ab", Abnutzung.nutzt_ab({"base": "ring"}), false)
	# 4 je Kampf (Chef 06.12.), Stufenfaktor 1 + (G - H) / 5 zwischen 0,05 und 1,5, Guete
	pruefe("gleich stark Normal", Abnutzung.verlust(g, 3, 3), 4.0)
	pruefe("Gut", Abnutzung.verlust({"guete": 1}, 3, 3), 3.0)
	pruefe("Meisterhaft", Abnutzung.verlust({"guete": 2}, 3, 3), 2.0)
	pruefe("Schlecht", Abnutzung.verlust({"guete": -1}, 3, 3), 6.0)
	pruefe("Gegner 5 tiefer", Abnutzung.verlust(g, 1, 6), 0.2)
	pruefe("Gegner 2 tiefer", Abnutzung.verlust(g, 1, 3), 2.4)
	pruefe("Gegner 5 hoeher", Abnutzung.verlust(g, 8, 3), 6.0)
	# Kapitel 1, Normal, gleich stark: Beschaedigt nach 13, Defekt nach 25 Kaempfen; Warnungen bei 13 und unter 10 (nach 23)
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": "longsword", "rarity": "COMMON", "guete": 0, "rolls": [], "unique": null}
	hw.ausruestung["FINGER"] = {"uid": 2, "base": "ring", "rarity": "COMMON", "guete": 0, "rolls": [], "unique": null}
	var warn := {}
	var beschaedigt := 0
	var defekt := 0
	for k in range(1, 27):
		for x in Abnutzung.nach_kampf(hw, 2, 2): warn[k] = String(x[0])
		var st := Abnutzung.stufe(hw.ausruestung["MAIN_HAND"])
		if st == 2 and beschaedigt == 0: beschaedigt = k
		if st == 3 and defekt == 0: defekt = k
	pruefe("Beschaedigt nach", beschaedigt, 13)
	pruefe("Defekt nach", defekt, 25)
	pruefe("Warnungen", warn, {13: "3.5.warn.beschaedigt", 23: "3.5.warn.fast"})
	pruefe("Ring unberuehrt", hw.ausruestung["FINGER"].has("haltbar"), false)
	pruefe("Text Warnung", Sprache.t(Abnutzung.warnung("3.5.warn.beschaedigt", hw.ausruestung["MAIN_HAND"])["text"]), "Langschwert ist beschädigt. Lass es bald reparieren.")
	# Siegfenster (Chef 07.12. ueber Sokrates 10:05): sieg_zeilen rechnet voraus, aendert nichts, merkt sich „gezeigt“
	hw.ausruestung["MAIN_HAND"]["haltbar"] = 51.0
	Abnutzung.kampf_beginn(0, 1)
	pruefe("ohne Kampf keine Zeilen", Abnutzung.sieg_zeilen(hw), [])
	Abnutzung.kampf_beginn(2, 2)
	var sz := Abnutzung.sieg_zeilen(hw)
	pruefe("Siegfenster eine Zeile", sz.size(), 1)
	if sz.size() == 1:
		pruefe("Zeile deutsch", String(sz[0]["de"]), "Langschwert ist beschädigt. Lass es bald reparieren.")
		pruefe("Zeile englisch", String(sz[0]["en"]), "Longsword is damaged. Have it repaired soon.")
	pruefe("Vorschau aendert nichts", Abnutzung.punkte(hw.ausruestung["MAIN_HAND"]), 51.0)
	pruefe("gezeigt gemerkt", Abnutzung.gezeigt, true)
	hw.ausruestung["MAIN_HAND"]["haltbar"] = 0.0
	# Defekt wirkt nicht: Waffe = Faustkampf im Kampfblatt, Zusatz der defekten Waffe zaehlt nicht
	pruefe("defekte Waffe zaehlt nicht", String(hw.getragen()["waffe"]), "")
	hw.ausruestung["MAIN_HAND"]["rolls"] = [["AC", 2]]
	pruefe("Zusatz defekt 0", hw.roh_bonus("AC"), 0)
	hw.ausruestung["MAIN_HAND"]["haltbar"] = 30.0
	pruefe("beschaedigte Waffe zaehlt", String(hw.getragen()["waffe"]), "longsword")
	pruefe("Zusatz beschaedigt zaehlt", hw.roh_bonus("AC"), 2)
	hw.ausruestung["CHEST"] = {"uid": 3, "base": "chain_shirt", "rarity": "COMMON", "guete": 0, "rolls": [], "unique": null, "haltbar": 0.0}
	pruefe("defekte Ruestung = keine", String(hw.getragen()["ruestung"]), "keine")
	var schutz_defekt := hw.schutzwert()
	hw.ausruestung["CHEST"]["haltbar"] = 60.0
	pruefe("Schutzwert ohne defekte Ruestung kleiner", schutz_defekt < hw.schutzwert(), true)
	var schaden_ganz := hw.schaden()
	hw.ausruestung["MAIN_HAND"]["haltbar"] = 0.0
	pruefe("Schaden mit defekter Waffe wie Faustkampf", hw.waffengruppe(), "Faustkampf")
	pruefe("Schaden kleiner", hw.schaden() < schaden_ganz, true)
	hw.ausruestung["MAIN_HAND"]["haltbar"] = 30.0
	# Anzeige und Spielstand
	pruefe("Inventar liest Punkte", Menue.zustand_von(hw.ausruestung["MAIN_HAND"]), 2)
	pruefe("Inventar ohne Punkte wie bisher", Menue.zustand_von({"zustand": 1}), 1)
	pruefe("Spielstand behaelt Punkte", Zustand.stueck({"base": "longsword", "haltbar": 37.5})["haltbar"], 37.5)
	pruefe("Spielstand ohne Punkte", Zustand.stueck({"base": "longsword"}).has("haltbar"), false)
	# am Kampfende in spiel.gd, Kampfdateien unberuehrt
	var src := FileAccess.get_file_as_string("res://skripte/spiel.gd")
	var sk: GDScript = load("res://skripte/spiel.gd")
	pruefe("spiel.gd laedt", sk != null and sk.can_instantiate(), true)
	pruefe("spiel.gd ruft nach_kampf", src.contains("Abnutzung.nach_kampf(hw, gegner_stufe, zustand.stufe())"), true)
	# Zustandsbalken nach Punkten (Chef 07.12., 17:13 am Bild abgenommen)
	var sw := {"uid": 900, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	pruefe("Balken ohne haltbar: 100", Menue.balken_punkte(sw), 100.0)
	sw["haltbar"] = 37.5
	pruefe("Balken = Punkte", Menue.balken_punkte(sw), 37.5)
	pruefe("Ring ohne Balken", Menue.balken_punkte({"base": "ring", "rarity": "COMMON"}), -1.0)
	var alt := sw.duplicate(); alt.erase("haltbar"); alt["zustand"] = 1
	pruefe("alt Benutzt: Ersatz 70", Menue.balken_punkte(alt), 70.0)
	alt["zustand"] = 3
	pruefe("alt Defekt: Ersatz 0", Menue.balken_punkte(alt), 0.0)
	pruefe("Farbe 50 grau", Menue.balken_farbe(50.0), Menue.BALKEN_GRAU)
	pruefe("Farbe 49 gelb", Menue.balken_farbe(49.0), Menue.ZUSTAND_GELB)
	pruefe("Farbe 9 rot", Menue.balken_farbe(9.0), Menue.ZUSTAND_ROT)
	print("ABNUTZUNG35 %d Fehler" % fehler)
	quit(1 if fehler else 0)
