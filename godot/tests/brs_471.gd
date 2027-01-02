extends SceneTree
# 471 ohne Bild: Fertigkeiten steigen durch Tun (regeln/brs_fertigkeit.gd) gegen die Simulation 444 (tools/sim444/sim.py Held.uebe,
# nach_sieg) und das Nachschlagewerk Abschnitt 3. Die Erwartung der Folge unten hat sim.py gerechnet (Wachsoldat, 21 Punkte):
# {"Einhänder": [32, 5.0, 49, 0], "Bogen": [18, 3.4, 24, 0], "Schild": [15, 2.0, 24, 0], ep 65, ep_fert 40, Stufe 1}.
# Braucht daten/werte.json wie im Bau. Aufruf: im Ordner godot mit -s res://tests/brs_471.gd -> „BRS471 gut“

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if typeof(ist) == TYPE_FLOAT or typeof(soll) == TYPE_FLOAT:
		if absf(float(ist) - float(soll)) < 0.0001: return
	elif ist == soll: return
	fehler += 1
	print("FALSCH %s: %s statt %s" % [was, ist, soll])

func _initialize() -> void: _lauf.call_deferred()

func arten(ev: Array) -> Array: return ev.map(func(e): return "%s %s %d" % [e["art"], e["fert"], e["wert"]])

func _lauf() -> void:
	# Regeln einzeln (NW 3, werte.json „ueben“)
	pruefe("Bedarf bei 10", BrsFertigkeit.bedarf(10), 4.0)
	pruefe("Bedarf bei 49", BrsFertigkeit.bedarf(49), 11.8)
	pruefe("Faktor gleich", BrsFertigkeit.faktor(3, 3), 1.0)
	pruefe("Faktor zu leicht", BrsFertigkeit.faktor(1, 6), 0.1)     # 971 (966 A): höchstens ein Zehntel
	pruefe("Faktor schwer", BrsFertigkeit.faktor(9, 1), 1.5)
	pruefe("Raenge", [0, 24, 25, 49, 50, 74, 75, 100].map(func(x): return BrsFertigkeit.rang(x)), [0, 0, 1, 1, 2, 2, 3, 3])
	# Folge wie sim.py (gegen471)
	var b := BrsHeld.neu("Mensch", "Wachsoldat")
	var s := BrsFertigkeit.neuer_stand(b.fertigkeiten())
	var h := Brs.neuer_stand()
	pruefe("Start", s["werte"], {"Schild": 10, "Mittlere Rüstung": 10, "Einhänder": 10})
	var ev := []
	for i in 200: ev.append_array(BrsFertigkeit.uebe(s, h, "Einhänder", 1))
	pruefe("Einhaender an der Decke", [BrsFertigkeit.wert(s, "Einhänder"), BrsFertigkeit.am_rangende(s, "Einhänder"), BrsFertigkeit.probe_offen(s, "Einhänder")], [24, true, true])
	pruefe("Puffer", float(s["uebung"]["Einhänder"]), 15.0)
	pruefe("Rangende einmal", ev.filter(func(e): return e["art"] == "rangende").size(), 1)
	pruefe("kein neuer Name", ev.filter(func(e): return e["art"] == "neu").size(), 0)
	ev = BrsFertigkeit.uebe(s, h, "Bogen", 3)
	pruefe("Bogen neu", arten(ev).slice(0, 1), ["neu Bogen 0"])
	for i in 49: BrsFertigkeit.uebe(s, h, "Bogen", 3)
	for i in 30: BrsFertigkeit.uebe(s, h, "Schild", 0)
	ev = []
	for i in 3: ev.append_array(BrsFertigkeit.nach_sieg(s, h, ["Einhänder", "Bogen"], 1))
	pruefe("Probe bestanden", arten(ev).filter(func(t): return t.begins_with("probe") or t.begins_with("rang ")), ["probe Einhänder 24", "rang Einhänder 26"])   # Puffer 15 reicht fuer zwei Punkte
	for i in 50: BrsFertigkeit.uebe(s, h, "Einhänder", 1)
	pruefe("niedriger Gegner zaehlt nicht", BrsFertigkeit.nach_sieg(s, h, ["Einhänder"], 0), [])
	# K1-153 (Chef 02.01., 454514532): ab Stufe 4 zählt jeder Gegner, darunter nur die eigene Stufe; sonst wäre die Probe ab Stufe 7 zu
	for fall: Array in [[1, 1, 1], [1, 0, 0], [3, 3, 1], [3, 2, 0], [4, 4, 1], [4, 3, 0], [5, 4, 1], [7, 4, 1], [7, 3, 0], [8, 4, 1], [8, 6, 1], [8, 3, 0]]:
		var sp := BrsFertigkeit.neuer_stand(b.fertigkeiten())
		sp["werte"]["Einhänder"] = 24
		BrsFertigkeit.nach_sieg(sp, {"stufe": fall[0], "ep": 0.0, "ep_fert": 0.0}, ["Einhänder"], fall[1])
		pruefe("Probe: Held Stufe %d, Gegner Stufe %d" % [fall[0], fall[1]], int(sp["probe"].get("Einhänder", 0)), fall[2])
	var h7 := Brs.neuer_stand()
	h7["stufe"] = 7
	var s7 := BrsFertigkeit.neuer_stand(b.fertigkeiten())
	s7["werte"]["Einhänder"] = 24
	for i in 2: BrsFertigkeit.nach_sieg(s7, h7, ["Einhänder"], 4)
	pruefe("zwei Siege reichen nicht", BrsFertigkeit.probe_offen(s7, "Einhänder"), true)
	BrsFertigkeit.nach_sieg(s7, h7, ["Einhänder"], 4)
	pruefe("Stufe 7: nach drei Siegen ist der Rang Geselle offen", [BrsFertigkeit.am_rangende(s7, "Einhänder"), BrsFertigkeit.decke(s7, "Einhänder")], [false, 49])
	var soll := {"Einhänder": [32, 5.0, 49, 0], "Bogen": [18, 3.4, 24, 0], "Schild": [15, 2.0, 24, 0], "Mittlere Rüstung": [10, 0.0, 24, 0]}
	for f in soll:
		var ist := [BrsFertigkeit.wert(s, f), snappedf(float(s["uebung"].get(f, 0.0)), 0.0001), BrsFertigkeit.decke(s, f), int(s["probe"].get(f, 0))]
		for i in 4: pruefe("%s [%d] wie sim.py" % [f, i], ist[i], soll[f][i])
	pruefe("Erfahrung wie sim.py", [snappedf(float(h["ep"]), 0.0001), snappedf(float(h["ep_fert"]), 0.0001), int(h["stufe"])], [65.0, 40.0, 1])
	pruefe("Deckel 40 %", Brs.deckel_erreicht(h), true)
	# Kapitel 1 endet bei Geselle: an 49 keine Probe mehr
	s["werte"]["Einhänder"] = 49
	pruefe("Geselle ist Kapitelende", BrsFertigkeit.probe_offen(s, "Einhänder"), false)
	# Heldenblatt nur Getanes, in der Reihenfolge der Gruppen
	pruefe("sichtbar", BrsFertigkeit.sichtbar(s), ["Einhänder", "Schild", "Bogen", "Mittlere Rüstung"])
	# im Spielstand (JSON hin und zurueck)
	var s2: Dictionary = JSON.parse_string(JSON.stringify(s))
	BrsFertigkeit.uebe(s2, h, "Bogen", 3)
	pruefe("Spielstand rechnet weiter", BrsFertigkeit.wert(s2, "Bogen") >= BrsFertigkeit.wert(s, "Bogen"), true)
	print("BRS471 ", "gut" if fehler == 0 else "%d falsch" % fehler)
	quit(1 if fehler else 0)
