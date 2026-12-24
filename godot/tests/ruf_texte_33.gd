extends SceneTree
# 3.3 Ruf-Texte (docs/STORY-RUF-K1.md „Ruf (3.3)“, Chef 24.12. ueber Bello: „Ja, die passen, die Ruftexte.“): ab der zweiten Stufe
# ersetzt der Ruf-Gruss die erste Zeile der ueblichen Begruessung, der Preissatz steht beim Oeffnen von Laden oder Reparatur, die
# Auskunft einmal, solange ihre Bedingung gilt, und „Ruf bei {person} ↑“ meldet den Aufstieg bei der Abgabe. Ohne Bild, Exit 0 oder 1.
# Aufruf: im Ordner godot mit -s res://tests/ruf_texte_33.gd (vorher werte.json, held.json, texte.json, gegenstaende.json in daten/)

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if ist != soll:
		fehler += 1
		print("FALSCH ", was, ": ", ist, " statt ", soll)

## wie oft eine Zeile mit [marke] gesagt wird
func zahl(bef: Array, marke: String) -> int:
	return bef.filter(func(c: Dictionary) -> bool: return String(c["art"]) == "sagen" and String(c.get("marke", "")) == marke).size()

## Marke der ersten gesagten Zeile
func erste(bef: Array) -> String:
	for c: Dictionary in bef:
		if String(c["art"]) == "sagen": return String(c.get("marke", ""))
	return ""

## Text der ersten Zeile mit [marke]
func text(bef: Array, marke: String) -> String:
	for c: Dictionary in bef:
		if String(c["art"]) == "sagen" and String(c.get("marke", "")) == marke: return Sprache.t(c["text"])
	return ""

## Marke der Zeile direkt vor dem ersten Befehl [art]
func vor(bef: Array, art: String) -> String:
	for i in bef.size():
		if String(bef[i]["art"]) == art:
			for k in range(i - 1, -1, -1):
				if String(bef[k]["art"]) == "sagen": return String(bef[k].get("marke", ""))
			return ""
	return "kein " + art

## Marke der Zeile direkt vor der ersten Zeile mit [marke]
func davor(bef: Array, marke: String) -> String:
	var letzte := ""
	for c: Dictionary in bef:
		if String(c["art"]) != "sagen": continue
		if String(c.get("marke", "")) == marke: return letzte
		letzte = String(c.get("marke", ""))
	return "keine " + marke

func setze(z: Zustand, flaggen: Array) -> Zustand:
	for f in flaggen: z.setze(String(f))
	return z

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	# Thessa: Fremd wie bisher
	var g := Geschichte.gespraech("thessa", Zustand.new())
	pruefe("Thessa Fremd: ueblicher Gruss", erste(g), "504.thessa.gruss")
	pruefe("Thessa Fremd: kein Preissatz", zahl(g, "447.4.ruf.thessa.preis"), 0)
	# Thessa Bekannt: Gruss ersetzt die erste Zeile, Preissatz vor dem Laden, Abschied bleibt
	var z := setze(Zustand.new(), ["job_pelts_done"])
	g = Geschichte.gespraech("thessa", z)
	pruefe("Thessa Bekannt: Ruf-Gruss zuerst", erste(g), "447.4.ruf.thessa.gruss")
	pruefe("Thessa Bekannt: ueblicher Gruss ersetzt", zahl(g, "504.thessa.gruss"), 0)
	pruefe("Thessa Gruss Wortlaut 1", text(g, "447.4.ruf.thessa.gruss"), "Ah, {name}! Meine liebste Kundschaft.")
	pruefe("Thessa Preissatz vor dem Laden", vor(g, "laden"), "447.4.ruf.thessa.preis")
	pruefe("Thessa Preissatz Wortlaut 1", text(g, "447.4.ruf.thessa.preis"), "Für dich mach ich's billiger. Sag's nicht weiter.")
	pruefe("Thessa Abschied bleibt", zahl(g, "504.thessa.abschied"), 1)
	# Varianten: nach dem ersten Hoeren ein anderer der drei Wortlaute
	z.varianten["447.4.ruf.thessa.gruss"] = [1, 0]
	var w2 := text(Geschichte.gespraech("thessa", z), "447.4.ruf.thessa.gruss")
	pruefe("Thessa Gruss Variante", w2 in ["Da ist ja {name}. Für dich hab ich immer etwas zurückgelegt.", "Komm rein, komm rein. Liska muss nicht wissen, dass du hier bist."], true)
	Sprache.setze("en")
	pruefe("Thessa Gruss englisch", text(Geschichte.gespraech("thessa", setze(Zustand.new(), ["job_pelts_done"])), "447.4.ruf.thessa.gruss"), "Ah, {name}! My favourite customer.")
	Sprache.setze("de")
	# Borin: der Gruss ersetzt nur die erste Zeile, die zweite bleibt
	pruefe("Borin Fremd: zwei Zeilen", zahl(Geschichte.gespraech("borin", Zustand.new()), "504.borin"), 2)
	g = Geschichte.gespraech("borin", setze(Zustand.new(), ["job_tusks_done"]))
	pruefe("Borin Bekannt: Ruf-Gruss zuerst", erste(g), "447.4.ruf.borin.gruss")
	pruefe("Borin Bekannt: zweite Zeile bleibt", zahl(g, "504.borin"), 1)
	# Gwenna, Morwen, Jorin: Gruss ersetzt die erste Zeile
	pruefe("Gwenna Bekannt", erste(Geschichte.gespraech("gwenna", setze(Zustand.new(), ["job_ring_done"]))), "447.4.ruf.gwenna.gruss")
	var zm := setze(Zustand.new(), [Geschichte.HERBALIST_MET, Geschichte.KROGG_DEFEATED, "job_glands_done"])
	g = Geschichte.gespraech("morwen", zm)
	pruefe("Morwen Bekannt", erste(g), "447.4.ruf.morwen.gruss")
	pruefe("Morwen Preissatz vor dem Laden", vor(g, "laden"), "447.4.ruf.morwen.preis")
	pruefe("Morwen Fremd: kein Preissatz", zahl(Geschichte.gespraech("morwen", setze(Zustand.new(), [Geschichte.HERBALIST_MET, Geschichte.KROGG_DEFEATED])), "447.4.ruf.morwen.preis"), 0)
	var zj := setze(Zustand.new(), [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, "job_stones_done"])
	pruefe("Jorin Bekannt", erste(Geschichte.gespraech("jorin", zj)), "447.4.ruf.jorin.gruss")
	# Auskunft: erst ab der zweiten Stufe, nur solange die Bedingung gilt, nur einmal
	pruefe("Thessa Auskunft Fremd: nein", zahl(Geschichte.gespraech("thessa", setze(Zustand.new(), ["job_ring"])), "447.4.ruf.thessa.auskunft"), 0)
	pruefe("Thessa Auskunft ohne Ring-Auftrag: nein", zahl(Geschichte.gespraech("thessa", setze(Zustand.new(), ["job_pelts_done"])), "447.4.ruf.thessa.auskunft"), 0)
	var za := setze(Zustand.new(), ["job_pelts_done", "job_ring"])
	g = Geschichte.gespraech("thessa", za)
	pruefe("Thessa Auskunft: ja", zahl(g, "447.4.ruf.thessa.auskunft"), 1)
	pruefe("Thessa Auskunft nach dem Gruss", davor(g, "447.4.ruf.thessa.auskunft"), "447.4.ruf.thessa.gruss")
	pruefe("Thessa Auskunft gemerkt", g.any(func(c): return String(c["art"]) == "flagge" and String(c["flagge"]) == Geschichte.ruf_auskunft_flagge("thessa")), true)
	za.setze(Geschichte.ruf_auskunft_flagge("thessa"))
	pruefe("Thessa Auskunft nur einmal", zahl(Geschichte.gespraech("thessa", za), "447.4.ruf.thessa.auskunft"), 0)
	pruefe("Thessa Ring abgegeben: nein", zahl(Geschichte.gespraech("thessa", setze(Zustand.new(), ["job_pelts_done", "job_ring_done"])), "447.4.ruf.thessa.auskunft"), 0)
	pruefe("Morwen Auskunft, Grimmzahn lebt", zahl(Geschichte.gespraech("morwen", zm), "447.4.ruf.morwen.auskunft"), 1)
	zm.setze(Geschichte.GRIMFANG_DEFEATED)
	pruefe("Morwen Auskunft, Grimmzahn tot: nein", zahl(Geschichte.gespraech("morwen", zm), "447.4.ruf.morwen.auskunft"), 0)
	pruefe("Jorin Auskunft, Grak lebt", zahl(Geschichte.gespraech("jorin", zj), "447.4.ruf.jorin.auskunft"), 1)
	zj.setze(Geschichte.GRAK_DEFEATED)
	pruefe("Jorin Auskunft, Grak tot: nein", zahl(Geschichte.gespraech("jorin", zj), "447.4.ruf.jorin.auskunft"), 0)
	var zg := setze(Zustand.new(), ["job_ring_done"])
	pruefe("Gwenna Auskunft, Steinkreis offen", zahl(Geschichte.gespraech("gwenna", zg), "447.4.ruf.gwenna.auskunft"), 1)
	zg.setze("job_stones_done")
	pruefe("Gwenna Auskunft, Steinkreis erledigt: nein", zahl(Geschichte.gespraech("gwenna", zg), "447.4.ruf.gwenna.auskunft"), 0)
	# Borin beim Oeffnen der Reparatur: Preissatz ab Bekannt, Auskunft bei Beschaedigtem
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.ausruestung.clear()
	var schwert := {"uid": 1, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 70.0}
	hw.ausruestung["MAIN_HAND"] = schwert
	var rb := Geschichte.reparatur_befehle(hw, Zustand.new())
	pruefe("Borin Fremd: kein Preissatz", zahl(rb, "447.4.ruf.borin.preis"), 0)
	var zb := setze(Zustand.new(), ["job_tusks_done"])
	rb = Geschichte.reparatur_befehle(hw, zb)
	pruefe("Borin Preissatz vor der Liste", vor(rb, "reparatur_liste"), "447.4.ruf.borin.preis")
	pruefe("Borin Benutzt: keine Auskunft", zahl(rb, "447.4.ruf.borin.auskunft"), 0)
	schwert["haltbar"] = 40.0
	rb = Geschichte.reparatur_befehle(hw, zb)
	pruefe("Borin Beschaedigt: Auskunft", zahl(rb, "447.4.ruf.borin.auskunft"), 1)
	pruefe("Borin Fremd Beschaedigt: keine Auskunft", zahl(Geschichte.reparatur_befehle(hw, Zustand.new()), "447.4.ruf.borin.auskunft"), 0)
	zb.setze(Geschichte.ruf_auskunft_flagge("borin"))
	pruefe("Borin Auskunft nur einmal", zahl(Geschichte.reparatur_befehle(hw, zb), "447.4.ruf.borin.auskunft"), 0)
	# Meldung beim Aufstieg: bei der Abgabe
	var zt := setze(Zustand.new(), ["job_pelts"])
	var j := Auftraege.von("pelts")
	zt.dazu(String(j["ding"]), int(j["anzahl"]))
	var ab := Auftraege.abgabe(zt, "thessa")
	var kurz := ab.filter(func(c: Dictionary) -> bool: return String(c["art"]) == "kurz")
	pruefe("Meldung beim Aufstieg", kurz.size(), 1)
	if kurz.size() == 1:
		pruefe("Meldung Wortlaut", Sprache.t(kurz[0]["text"]), "Ruf bei Thessa ↑")
		Sprache.setze("en")
		pruefe("Meldung englisch", Sprache.t(kurz[0]["text"]), "Reputation with Thessa ↑")
		Sprache.setze("de")
	print("RUFTEXTE33 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
