extends SceneTree
# 2.9 Tragkraft (DESIGN-BRS.md 10; Chef 06.12.): Grenze aus Kraft und Nimmersatt-Beutel, Last je Art und Stoff aus werte.json und
# Gegenstandskatalog, Tempo darueber langsamer, Anzeige „Last 33 / 55“ in der Tasche. Ohne Bild, Exit 0 oder 1.
# Aufruf: im Ordner godot mit -s res://tests/tragkraft_29.gd (vorher werte.json, held.json, texte.json, gegenstaende.json in daten/)

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if (ist is float or soll is float) and absf(float(ist) - float(soll)) < 0.001: return
	if ist != soll:
		fehler += 1
		print("FALSCH ", was, ": ", ist, " statt ", soll)

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var t := Tragkraft.t()
	pruefe("Block tragkraft in werte.json", t.is_empty(), false)
	# Last je Art und Stoff (Sokrates 22:31, Chef 06.12.: Fell 1, Kraut 0,1, Fleisch und Zaehne 0,3, Trank 0,5)
	for p in [["herbs", 0.1], ["raw_meat", 0.3], ["wolf_pelt", 1.0], ["boar_tusk", 0.3], ["spider_silk", 1.0], ["potion", 0.5],
			["chain_shirt", 10.0], ["robe", 2.0], ["plate", 15.0], ["gloves", 1.0], ["great_helm", 3.0], ["longsword", 3.0],
			["greatsword", 6.0], ["shield", 5.0], ["orb", 1.0], ["cloak", 1.0], ["ring", 0.0], ["gwenna_ring", 0.0],
			["longsword_oakford", 3.0], ["gauntlets_ogre", 1.0], ["unbekannt_xyz", 0.0]]:
		pruefe("Last " + String(p[0]), Tragkraft.last_von(String(p[0])), float(p[1]))
	# Abweichung nur ueber die Spalte „last“ im Katalog
	Katalog.eintrag("wolf_pelt")["last"] = 2
	pruefe("Spalte last gilt", Tragkraft.last_von("wolf_pelt"), 2.0)
	Katalog.eintrag("wolf_pelt").erase("last")
	# Grenze: 25 + 5 x Kraft; Nimmersatt-Beutel + 25
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Zauberlehrling")
	var z := Zustand.new()
	var kraft := hw.wert("kraft")
	pruefe("Grenze Kraft %d" % kraft, Tragkraft.grenze(hw, z), 25 + 5 * kraft)
	z.dazu(String(t["nimmersatt_id"]))
	pruefe("Grenze mit Nimmersatt-Beutel", Tragkraft.grenze(hw, z), 50 + 5 * kraft)
	z.weg(String(t["nimmersatt_id"]))
	# Last: Tasche, Ausruestung in der Tasche, Angelegtes
	var angelegt := 0.0
	for g in hw.ausruestung.values(): angelegt += Tragkraft.last_gear(g)
	pruefe("nur Angelegtes", Tragkraft.last(hw, z), angelegt)
	z.dazu("wolf_pelt", 3)
	z.dazu("herbs", 5)
	z.beutel.append({"base": "chain_shirt", "rarity": "COMMON"})
	pruefe("Tasche und Beutel", Tragkraft.last(hw, z), angelegt + 3.0 + 0.5 + 10.0)
	# Tempo: bis zur Grenze 1, darueber Grenze / Last, mindestens 0,5 (Rechnung 21:56)
	pruefe("Tempo an der Grenze", Tragkraft.tempo(40.0, 40), 1.0)
	pruefe("Tempo 50 / 40", Tragkraft.tempo(50.0, 40), 0.8)
	pruefe("Tempo 67,5 / 40", Tragkraft.tempo(67.5, 40), 40.0 / 67.5)
	pruefe("Tempo hoechstens halb so langsam", Tragkraft.tempo(200.0, 40), 0.5)
	# Anzeige ohne Einheit, aufgerundet
	pruefe("Anzeige", Tragkraft.anzeige(hw, z), "%d / %d" % [ceili(angelegt + 13.5 - 0.001), 25 + 5 * kraft])
	# das Gehtempo liest den Faktor (held.gd), im Kampf nicht
	var src := FileAccess.get_file_as_string("res://skripte/held.gd")
	pruefe("Gehen und Rennen mal last_faktor", src.count("* schnell * last_faktor"), 3)
	pruefe("spiel.gd setzt last_faktor", FileAccess.get_file_as_string("res://skripte/spiel.gd").contains("held.last_faktor = Tragkraft.tempo("), true)
	# Nimmersatt-Beutel (Chef 07.12.: Ja zum Entwurf [2.9.beutel.…]): im Katalog, Name, Wirkung, Last 0, Beute von Grimmzahn nach dem Kampf
	var nid := String(t["nimmersatt_id"])
	pruefe("Beutel im Katalog", Katalog.hat(nid), true)
	pruefe("Beutel Last", Tragkraft.last_von(nid), 0.0)
	pruefe("Beutel Name", Sprache.ding(nid), "Nimmersatt-Beutel")
	pruefe("Beutel Wirkung", LadenSchirm.kurz(nid), ["Tragkraft +%d" % int(t["nimmersatt"])])
	pruefe("Beutel Bild", FileAccess.file_exists("res://daten/ding-%s.bild" % nid), true)
	var bef: Array = Geschichte.gespraech("grimfang", Zustand.new())
	var kampf := -1
	var gabe := -1
	for i in bef.size():
		if String(bef[i].get("art", "")) == "kampf" and kampf < 0: kampf = i
		if String(bef[i].get("art", "")) == "geben" and String(bef[i].get("ding", "")) == nid: gabe = i
	pruefe("Grimmzahn gibt den Beutel nach dem Kampf", kampf >= 0 and gabe > kampf, true)
	print("TRAGKRAFT29 %d Fehler" % fehler)
	quit(1 if fehler else 0)
