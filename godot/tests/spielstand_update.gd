extends SceneTree
# Release-Plan Kapitel 1, Block D „Spielstand-Kompatibilität über Updates“ (Rostock 24.12.): ein Spielstand der Version 2, geschrieben
# mit dem Code vom 11.11. (Commit 33f22e9539: Zwerg, Kräutersammler „Brann“ im Dorf, drei Siege, geübt, Beute in der Tasche;
# tests/golden/spielstand_v2_1111.json, Herkunft in tests/golden/LIESMICH.md), lädt im heutigen Stand, und nichts geht verloren.
# Der Stand ist älter als 875 (Kräuterkunde heißt Kräutersammeln), 870.6 (Güte statt „plus“), 505 (erkundet) und 3.5 (haltbar).
#  1. Die Liste zeigt ihn als gültig, „Weiter“ findet ihn, lade() gibt ihn.
#  2. Ohne Spiel: Zustand und Held aus dem alten Stand, wieder als Daten: jedes Feld des alten Stands steht mit demselben Wert im
#     neuen. Ausnahmen nur mit Grund (ABSICHT) und die Namen, die BrsFertigkeit.neuer_name umbenennt.
#  3. Im Spiel: spiel.starte lädt ihn an seinen Ort; Name, Gold, Flaggen, Taschen, Ausrüstung, Beute und Übung sind da. Speichern
#     schreibt die heutige Version; darin steht wieder alles, nur die Uhr (LAUFEND) darf weitergelaufen sein.
# Alle Sollwerte kommen aus der Datei, keine Zahl steht hier. Die Spielstände des Rechners legt der Test zurück.
# Braucht godot/daten wie im Bau. Aufruf: im Ordner godot mit -s res://tests/spielstand_update.gd

const GOLDEN := "res://tests/golden/spielstand_v2_1111.json"
# Feld -> Grund: was das Laden mit Absicht nicht übernimmt
const ABSICHT := {"plus": "870.6: Güte statt „plus“ (zustand.gd stueck, beute.gd)"}
# Felder des Zustands, die im laufenden Spiel weiterzählen; dort gilt „nicht kleiner“ statt „gleich“
const LAUFEND := ["minuten", "tag", "gespielt_ms", "schritte"]
# Felder, die das laufende Spiel aus seinem Gang neu bestimmt (Atem des Helden)
const SPIELGANG := ["ausdauer", "atemlos"]

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func _falsch(t: String) -> void:
	fehler += 1
	print("FEHLER " + t)

# Daten wie aus der Datei: Zahlen und Listen so, wie JSON sie zurückgibt
func _wie_datei(d: Dictionary) -> Dictionary: return JSON.parse_string(JSON.stringify(d))

# alles aus [alt] steht in [neu]; was fehlt oder anders ist, kommt mit seinem Pfad nach [raus]
func _verlust(alt, neu, pfad: String, raus: Array, ohne: Array = []) -> void:
	if alt is Dictionary:
		if not neu is Dictionary:
			raus.append("%s: kein Wörterbuch mehr" % pfad)
			return
		for k in alt:
			if ABSICHT.has(String(k)) or ohne.has(String(k)): continue
			var nk := BrsFertigkeit.neuer_name(String(k))
			if not (neu as Dictionary).has(nk): raus.append("%s/%s fehlt" % [pfad, k])
			else: _verlust(alt[k], neu[nk], "%s/%s" % [pfad, k], raus, ohne)
	elif alt is Array:
		if not neu is Array or (neu as Array).size() != (alt as Array).size():
			raus.append("%s: %s statt %s" % [pfad, neu, alt])
			return
		for i in (alt as Array).size(): _verlust(alt[i], neu[i], "%s[%d]" % [pfad, i], raus, ohne)
	elif alt is String:
		if not neu is String or neu != BrsFertigkeit.neuer_name(alt): raus.append("%s: %s statt %s" % [pfad, neu, alt])
	elif alt is bool or alt == null:
		if typeof(neu) != typeof(alt) or neu != alt: raus.append("%s: %s statt %s" % [pfad, neu, alt])
	elif not (neu is float or neu is int) or not is_equal_approx(float(neu), float(alt)):
		raus.append("%s: %s statt %s" % [pfad, neu, alt])

func _melde(teil: String, raus: Array) -> void:
	for r in raus: _falsch("%s: %s" % [teil, r])

func _lauf() -> void:
	var eigene := {}   # die Spielstände des Rechners
	for n in range(1, Spielstand.PLAETZE + 1):
		if FileAccess.file_exists(Spielstand.datei(n)): eigene[n] = FileAccess.get_file_as_string(Spielstand.datei(n))
		Spielstand.loesche(n)
	var text := FileAccess.get_file_as_string(GOLDEN)
	var alt = JSON.parse_string(text)
	if not alt is Dictionary or not (alt as Dictionary).has("zustand"):
		_falsch("alter Spielstand %s fehlt oder ist kein JSON" % GOLDEN)
		print("SPIELSTANDUPDATE %d Fehler" % fehler)
		quit(1)
		return
	var az: Dictionary = alt["zustand"]
	var ah: Dictionary = alt["held"]
	var ao: Dictionary = alt["ort"]
	Spielstand.platz = 1
	var q := FileAccess.open(Spielstand.datei(1), FileAccess.WRITE)
	q.store_string(text)
	q.close()

	# 1. gültig, „Weiter“ findet ihn
	var l := Spielstand.liste()
	if Spielstand.alt(l[0]) or Spielstand.letzter() != 1 or Spielstand.lade().is_empty() or int(Spielstand.lade().get("platz", 0)) != 1:
		_falsch("alter Stand gilt nicht: alt %s, letzter %d, lade %s" % [Spielstand.alt(l[0]), Spielstand.letzter(), Spielstand.lade().keys()])
	if int(alt.get("version", 0)) > Spielstand.VERSION: _falsch("der alte Stand ist neuer als das Spiel (Version %s)" % alt.get("version"))

	# 2. ohne Spiel: nichts geht verloren
	var z := Zustand.aus_daten(az)
	var h := BrsHeld.aus_spiel_daten(ah)
	var raus := []
	_verlust(az, _wie_datei(z.als_daten()), "zustand", raus)
	_verlust(ah, _wie_datei(h.spiel_daten()), "held", raus)
	_melde("Laden ohne Spiel", raus)
	print("ohne Spiel: %d Felder anders; %s %s %s, Leben %d/%d, Gold %d" % [raus.size(), h.name, h.volk, h.herkunft, h.leben, h.max_leben(), z.gold])
	# 875: die alte Übung steht unter dem heutigen Namen, der alte Name ist weg
	for f in (az.get("fert", {}) as Dictionary).get("uebung", {}):
		var nf := BrsFertigkeit.neuer_name(String(f))
		if nf != String(f) and (z.fert["uebung"] as Dictionary).has(f): _falsch("875: alter Name %s noch im Stand" % f)
		if not (z.fert["uebung"] as Dictionary).has(nf): _falsch("875: Übung %s fehlt unter %s" % [f, nf])

	# 3. im Spiel: laden, prüfen, speichern, wieder lesen
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	q = FileAccess.open(Spielstand.datei(1), FileAccess.WRITE)   # das Spiel beginnt beim Aufbau selbst und speichert in Platz 1
	q.store_string(text)
	q.close()
	spiel.starte({"laden": true, "platz": 1})
	for i in 5: await process_frame
	var sz: Zustand = spiel.zustand
	var sh: BrsHeld = spiel.held_werte()
	print("im Spiel: %s %s, %s, Gold %d, %s %s" % [spiel.karte.id, spiel.held.kachel, sz.name, sz.gold, sh.volk, sh.herkunft])
	if spiel.karte.id != String(ao["karte"]) or spiel.held.kachel != Vector2i(int(ao["x"]), int(ao["y"])): _falsch("Ort: %s %s statt %s" % [spiel.karte.id, spiel.held.kachel, ao])
	if sz.name != String(az["name"]) or sz.gold != int(az["gold"]): _falsch("Name oder Gold: %s %d" % [sz.name, sz.gold])
	for fl in az["flaggen"]:
		if not sz.has(String(fl)): _falsch("Flagge %s fehlt" % fl)
	for d in az["taschen"]:
		if sz.anzahl(String(d)) != int(az["taschen"][d]): _falsch("Tasche %s: %d statt %d" % [d, sz.anzahl(String(d)), int(az["taschen"][d])])
	if sh.volk != String(ah["volk"]) or sh.herkunft != String(ah["herkunft"]) or sh.name != String(ah["name"]): _falsch("Held: %s %s %s" % [sh.name, sh.volk, sh.herkunft])
	# jedes Stück von damals (am Leib und in der Tasche) ist noch da, am Leib oder in der Tasche (1291, _ruhende_plaetze räumen um)
	var da := {}
	for g in sz.beutel: da[int(g["uid"])] = String(g["base"])
	for p in sh.ausruestung:
		if sh.ausruestung[p] is Dictionary: da[int(sh.ausruestung[p]["uid"])] = String(sh.ausruestung[p]["base"])
	var damals: Array = (az["beutel"] as Array).duplicate()
	for p in ah["ausruestung"]: damals.append(ah["ausruestung"][p])
	for g in damals:
		if String(da.get(int(g["uid"]), "")) != String(g["base"]): _falsch("Stück %s (uid %d) fehlt: %s" % [g["base"], int(g["uid"]), da])
	for f in (az.get("fert", {}) as Dictionary).get("werte", {}):
		var nf := BrsFertigkeit.neuer_name(String(f))
		if BrsFertigkeit.wert(sz.fertigkeiten_stand(), nf) != int(az["fert"]["werte"][f]): _falsch("Fertigkeit %s: %s statt %s" % [nf, BrsFertigkeit.wert(sz.fertigkeiten_stand(), nf), az["fert"]["werte"][f]])
	spiel.speichere()
	var neu := Spielstand.lade(1)
	if neu.is_empty() or int(neu.get("version", 0)) != Spielstand.VERSION:
		_falsch("nach dem Speichern im Spiel lädt der Stand nicht (Version %s)" % neu.get("version"))
	else:
		var raus2 := []
		_verlust(az, neu["zustand"], "zustand", raus2, LAUFEND + SPIELGANG + ["beutel", "flaggen"])   # beutel: Stück für Stück oben
		for fl in az["flaggen"]:   # das Spiel setzt eigene dazu (besucht:<Ort>); von den alten fehlt keine
			if not (neu["zustand"]["flaggen"] as Array).has(fl): raus2.append("zustand/flaggen: %s fehlt" % fl)
		for k in LAUFEND:
			if float(neu["zustand"].get(k, -1)) < float(az[k]): raus2.append("zustand/%s läuft zurück: %s statt %s" % [k, neu["zustand"].get(k), az[k]])
		_verlust(ah, neu["held"], "held", raus2, ["ausruestung"])
		_verlust(ao, neu["ort"], "ort", raus2)
		_melde("Speichern im Spiel", raus2)
		print("gespeichert im Spiel: Version %d, %d Felder anders" % [int(neu["version"]), raus2.size()])

	for n in range(1, Spielstand.PLAETZE + 1): Spielstand.loesche(n)
	for n in eigene:
		var e := FileAccess.open(Spielstand.datei(n), FileAccess.WRITE)
		e.store_string(eigene[n])
		e.close()
	print("SPIELSTANDUPDATE %d Fehler" % fehler)
	quit(1 if fehler else 0)
