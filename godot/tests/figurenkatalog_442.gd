extends SceneTree
# 4.4.2 Figurenkatalog: daten/figuren.json (tools/figuren.py --katalog) hat jede Monsterart aus „kennungen“ (Figurenkatalog, 161) und jede
# Person aus kartenblatt.json „leute“ mit Namen in beiden Sprachen und einem Gebiet; jede Monsterart hat ihren freigegebenen
# Hintergrund ([428]); nach_gebiet (Bestiarium, Chef 10.12., 12:38: auffindbar, erkennbare Sortierung) zeigt jede Figur genau
# einmal, Gebiete in der Reihenfolge der Karten, darin alphabetisch.
# Aufruf: im Ordner godot mit -s res://tests/figurenkatalog_442.gd

var fehler := 0

func _falsch(t: String) -> void:
	fehler += 1
	print("FALSCH " + t)

func _initialize() -> void:
	var werte = JSON.parse_string(FileAccess.get_file_as_string("res://daten/werte.json"))
	var blatt = JSON.parse_string(FileAccess.get_file_as_string("res://daten/kartenblatt.json"))
	var karten = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	if not (werte is Dictionary and blatt is Dictionary and karten is Dictionary) or FigurenKatalog.daten().is_empty():
		_falsch("Daten fehlen (werte.json, kartenblatt.json, karten.json oder figuren.json)")
		print("FIGURENKATALOG442 %d Fehler" % fehler)
		quit(1)
		return
	var gebiete: Array = FigurenKatalog.daten().gebiete.map(func(g): return g.id)
	var reihe: Array = karten.karten.keys().filter(func(k): return k in gebiete)
	if gebiete != reihe:
		_falsch("Gebiete %s nicht in der Reihenfolge der Karten %s" % [gebiete, reihe])
	var kennungen: Dictionary = Brs.lade().get("kennungen", {})     # 161 Schritt 4a: kennungen aus dem Figurenkatalog
	for k in kennungen:
		if k.begins_with("_"):
			continue
		var f := FigurenKatalog.figur("monster", k)
		if f.is_empty():
			_falsch("Monster %s fehlt" % k)
			continue
		if FigurenKatalog.name("monster", k, 0) != String(kennungen[k].de) or FigurenKatalog.name("monster", k, 1) != String(kennungen[k].en):
			_falsch("Monster %s: Name nicht wie kennungen" % k)
		if not String(f.get("gebiet", "")) in gebiete:
			_falsch("Monster %s ohne Gebiet" % k)
		if FigurenKatalog.hintergrund("monster", k, 0) == "" or FigurenKatalog.hintergrund("monster", k, 1) == "":
			_falsch("Monster %s ohne Hintergrund" % k)
	var personen := FigurenKatalog.figuren("leute")
	for p in blatt.leute:
		var wer := personen.keys().filter(func(x): return p.id in personen[x].kennungen)
		if wer.size() != 1:
			_falsch("Person %s nicht genau einmal im Katalog" % p.id)
			continue
		var e: Dictionary = personen[wer[0]]
		if e.name.get("de", "") != p.name.de or e.name.get("en", "") != p.name.en:
			_falsch("Person %s: Name nicht wie kartenblatt.json" % p.id)
		if not String(e.get("gebiet", "")) in gebiete:
			_falsch("Person %s ohne Gebiet" % p.id)
	for tier in ["huhn", "ziege", "kaninchen", "hund"]:   # leute.gd DORFTIERE und Hühner am Heuballen (Chef 10.12., 12:59: „NPCs sind auch die Tiere“)
		if FigurenKatalog.figur("dorftiere", tier).is_empty():
			_falsch("Dorftier %s fehlt" % tier)
	for reiter in FigurenKatalog.REITER:
		for sprache in [0, 1]:
			var gesehen := []
			var letzte := -1
			for g in FigurenKatalog.nach_gebiet(reiter, sprache):
				var i := gebiete.find(g.gebiet)
				if i <= letzte:
					_falsch("%s: Gebiet %s außer der Reihe" % [reiter, g.gebiet])
				letzte = i
				var namen: Array = g.figuren.map(func(k): return FigurenKatalog._schluessel(FigurenKatalog.sortname(reiter, k, sprache)))
				var sortiert := namen.duplicate()
				sortiert.sort()
				if namen != sortiert:
					_falsch("%s %s: nicht alphabetisch %s" % [reiter, g.gebiet, namen])
				gesehen.append_array(g.figuren)
			var alle := FigurenKatalog.figuren(reiter).keys()
			gesehen.sort()
			alle.sort()
			if gesehen != alle:
				_falsch("%s: nach_gebiet zeigt nicht jede Figur genau einmal" % reiter)
	# Sokrates 10.12., 13:05: Lyra unter der Höhle (erste Begegnung), Leute nach dem Eigennamen
	if FigurenKatalog.figur("leute", "lyra").get("gebiet", "") != "cave":
		_falsch("Lyra nicht unter der Höhle")
	if FigurenKatalog.sortname("leute", "lyra") != "Lyra" or FigurenKatalog.sortname("leute", "garrick", 1) != "Garrick":
		_falsch("Leute nicht nach dem Eigennamen")
	# Prüfer A 10.12.: Körper wie im Kampf, Felle aus dem Bau
	for k in ["wolf", "boar", "giant_centipede", "giant_spider", "ghoul", "dire_wolf"]:
		var mo: Dictionary = FigurenKatalog.figur("monster", k).get("modell", {})
		if (mo.get("aussehen", []) as Array).size() < 2:
			_falsch("Monster %s ohne Aussehen" % k)
	if FigurenKatalog.figur("monster", "wolf").modell.koerper != "kaufwolf":
		_falsch("Wolf nicht im Körper kaufwolf")
	if FigurenKatalog.figur("dorftiere", "huhn").get("gebiet", "") != "village":
		_falsch("Huhn ohne Gebiet")
	# Prüfer D 10.12.: Reihenfolge fest erwartet (nicht mit dem Schlüssel des Lesers nachgerechnet), Deutsch
	var soll := {"leute": {"village": ["aldric", "borin", "bram", "gwenna", "jorin", "liska", "osric", "pim", "rowena", "thessa"]},
		"monster": {"forest": ["goblin", "goblin_archer", "kobold", "stirge", "giant_bat", "giant_centipede", "giant_rat", "skeleton", "zombie", "boar", "wolf"],
			"cave": ["hobgoblin_captain", "bugbear", "ochre_jelly"]}}
	for reiter in soll:
		for g in FigurenKatalog.nach_gebiet(reiter, 0):
			if soll[reiter].has(g.gebiet) and g.figuren != soll[reiter][g.gebiet]:
				_falsch("%s %s: Reihenfolge %s statt %s" % [reiter, g.gebiet, g.figuren, soll[reiter][g.gebiet]])
	# jedes Monster mit Handlungen, Aussehen und Stimme (sonst las das Werkzeug den Code nicht)
	for k in FigurenKatalog.figuren("monster"):
		var f := FigurenKatalog.figur("monster", k)
		if (f.get("handlungen", []) as Array).is_empty() or (f.modell.get("aussehen", []) as Array).is_empty() or String(f.get("stimme", "")) == "":
			_falsch("Monster %s ohne Handlungen, Aussehen oder Stimme" % k)
	# Sokrates 11.12., 07:45 (vorhandene Daten in den Katalog): Verhalten, Maße, Erfahrung je Monster; Laden, Auftritt,
	# Tagesablauf, Körper je Person; Klänge je Dorftier
	for k in FigurenKatalog.figuren("monster"):
		var f := FigurenKatalog.figur("monster", k)
		var masse: Dictionary = f.get("masse", {})
		var hoehe_da: bool = masse.has("hoehe") or (not (masse.get("je_kit", {}) as Dictionary).is_empty() \
			and (masse.get("je_kit", {}) as Dictionary).values().all(func(v: Dictionary) -> bool: return v.has("hoehe")))
		if String((f.get("verhalten", {}) as Dictionary).get("denkweise", "")) == "" or not hoehe_da or int(f.get("erfahrung_basis", 0)) <= 0:
			_falsch("Monster %s ohne Verhalten, Höhe oder Erfahrung" % k)
	if not FigurenKatalog.figur("monster", "wolf").get("beruhigbar", false) or ((FigurenKatalog.figur("monster", "wolf").get("beute", {}) as Dictionary).get("zerlegen", []) as Array).is_empty():
		_falsch("Wolf nicht beruhigbar oder ohne Teile zum Zerlegen")
	if not ((FigurenKatalog.figur("leute", "thessa").get("laden", {}) as Dictionary).get("waren", []) as Array).has("potion"):
		_falsch("Thessa verkauft keinen Trank")
	if not ((FigurenKatalog.figur("leute", "borin").get("laden", {}) as Dictionary).get("dienste", []) as Array).has("reparatur"):
		_falsch("Borin repariert nicht")
	# Prüfer G 11.12.: Kits einer Art mit eigenem Eintrag (Kobold:fell) gingen verloren
	if not ((FigurenKatalog.figur("monster", "kobold").get("masse", {}) as Dictionary).get("je_kit", {}) as Dictionary).has("fell"):
		_falsch("Kobold ohne Kit fell in den Maßen")
	if not (FigurenKatalog.figur("leute", "jorin").get("auftritt", {}) as Dictionary).get("jorin", {}).has("runde"):
		_falsch("Jorin ohne Wachgang")
	if (FigurenKatalog.figur("leute", "pim").get("tagesablauf", {}) as Dictionary).is_empty():
		_falsch("Pim ohne Tagesablauf")
	for k in personen:
		if (FigurenKatalog.figur("leute", k).get("koerper", {}) as Dictionary).is_empty():
			_falsch("Person %s ohne Körper (leute.json)" % k)
	for k in FigurenKatalog.figuren("dorftiere"):
		if (FigurenKatalog.figur("dorftiere", k).get("klangdateien", {}) as Dictionary).is_empty():
			_falsch("Dorftier %s ohne Klänge" % k)
	print("FIGURENKATALOG442 %s (%d Monster, %d Leute)" % ["gut" if fehler == 0 else "%d Fehler" % fehler,
		FigurenKatalog.figuren("monster").size(), personen.size()])
	quit(0 if fehler == 0 else 1)
