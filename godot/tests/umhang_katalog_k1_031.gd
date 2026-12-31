extends SceneTree
# K1-031 (Chef 31.12.2026: Werte, Namen, Preise, Fundorte der vier Umhänge angenommen). Geprüft, ohne Bild und ohne Kaufmodelle:
# 1. Katalog: Name deutsch und englisch, Stufe, Preis, Schnitt und Beutelbild je Seltenheit
# 2. Wirkung: anlegen ändert genau die zugesagten Werte, genau einmal; ablegen stellt alles zurück; so auch nach Speichern und Laden
# 3. höhere Seltenheit: gewürfelte Zusätze wie beim heutigen Umhang, der feste kommt dazu, jede Eigenschaft höchstens einmal am Stück
# 4. Laden: drei bei Thessa ab ihrer Stufe, der Aschenmantel nie; kaufen und anlegen wirkt; Beute: alle vier ab ihrer Stufe
# 5. Anzeige: Ladenliste, Tasche, Fenster und Vergleich nennen die Wirkung, deutsch und englisch
# 6. heutiger Umhang, Wehrmantel und Thessas Pelzumhang wie zuvor
# Aufruf: godot --headless --path godot -s res://tests/umhang_katalog_k1_031.gd
const Brs = preload("res://regeln/brs.gd")

# Kennung: [de, en, Stufe, Preis, Schnitt, im Laden, feste Zusätze, [Wortlaut de], [Wortlaut en]]
const SOLL := {
	"travel_cloak": ["Reiseumhang", "Travel Cloak", 1, 35, "reise", true, {"HP": 4}, ["+4 Leben"], ["+4 Life"]],
	"mercenary_cloak": ["Söldnerumhang", "Mercenary's Cloak", 2, 35, "soeldner", true, {"AC": 1}, ["+1 Schutzwert"], ["+1 Protection"]],
	"scout_cloak": ["Späherumhang", "Scout's Cloak", 2, 35, "dieb", true, {"DEX": 1}, ["+1 Gewandtheit"], ["+1 Agility"]],
	"ashen_mantle": ["Aschenmantel", "Ashen Mantle", 4, 110, "asche", false, {"TENACITY": 6, "CHA": 1}, ["+6 % Abwehrprobe", "+1 Wille"], ["+6% resistance roll", "+1 Will"]],
}
var fehler := 0
var uid := 0

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func _neu() -> int:
	uid += 1
	return uid

func _held(stufe: int) -> BrsHeld:
	var h := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", _neu)
	h.stufe = stufe
	h.ablegen("CLOAK")
	return h

func _werte(h: BrsHeld) -> Dictionary:
	var kb := h.mein_kampfblatt()
	return {"HP": h.max_leben(), "AC": h.schutzwert(), "TENACITY": h.abwehr_prozent(), "DEX": h.wert("gewandtheit"), "CHA": h.wert("wille"),
		"STR": h.wert("kraft"), "CON": h.wert("zaehigkeit"), "INT": h.wert("verstand"), "WIS": h.wert("wahrnehmung"),
		"CRIT": h.bonus("CRIT"), "SPELL": h.zauber_prozent(), "kampf_schutz": int(kb["zusatz"]["schutz"]),
		"kampf_abwehr": int(kb["zusatz"]["abwehr"]), "kampf_leben": int(kb["leben"])}

func _rolls(g: Dictionary) -> Dictionary:
	var d := {}
	for r in g["rolls"]:
		pruefe(not d.has(r[0]), "%s: %s steht zweimal am Stück" % [g["base"], r[0]])
		d[String(r[0])] = int(r[1])
	return d

func _texte(k: Array) -> String:
	var t: Array = []
	for n in k:
		if n is Label: t.append(n.text)
		t.append_array(n.find_children("*", "Label", true, false).map(func(l): return l.text))
	for n in k: n.free()
	return " | ".join(PackedStringArray(t))

func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	for id in SOLL:
		_katalog(id)
		_wirkung(id)
		_seltenheit(id)
		await _anzeige(id)
	_laden()
	_beute()
	_unveraendert()
	print("UMHANG_KATALOG_K1_031 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _katalog(id: String) -> void:
	var s: Array = SOLL[id]
	var g := Beute.schlicht(id, 1)
	pruefe(Beute.name(g, "de") == s[0] and Beute.name(g, "en") == s[1], "%s: Name %s, %s" % [id, Beute.name(g, "de"), Beute.name(g, "en")])
	pruefe(Katalog.stufe(id) == s[2] and Katalog.preis(id) == s[3], "%s: Stufe %d, Preis %d" % [id, Katalog.stufe(id), Katalog.preis(id)])
	pruefe(Umhang.wahl(id)[0] == s[4] and Umhang.wahl(id)[1] != "", "%s: Schnitt und Stoff %s" % [id, Umhang.wahl(id)])
	for sp in ["de", "en"]: pruefe(String(Katalog.eintrag(id)["text"][sp]) != "", "%s: Satz %s fehlt" % [id, sp])
	for r in Beute.SELTENHEIT: pruefe(Kartenreiter.bild("stueck-%s-%s" % [id, r]) != null, "%s: Beutelbild %s fehlt" % [id, r])

func _wirkung(id: String) -> void:
	var h := _held(4)
	var vorher := _werte(h)
	var soll := vorher.duplicate()
	var fest: Dictionary = SOLL[id][6]
	for a in fest: soll[a] += fest[a]
	soll["kampf_leben"] += fest.get("HP", 0)
	soll["kampf_schutz"] += fest.get("AC", 0)
	soll["kampf_abwehr"] += fest.get("TENACITY", 0)
	var g := Beute.schlicht(id, _neu())
	h.anlegen(g)
	pruefe(_werte(h) == soll, "%s angelegt: %s statt %s" % [id, _werte(h), soll])
	# Speichern und Laden: der Held mit dem Umhang, der Rucksack mit einem zweiten
	var z := Zustand.new()
	z.brs = h.als_daten()
	z.ausruestung_dazu(Beute.schlicht(id, 0))
	var z2 := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z.als_daten())))
	pruefe(JSON.stringify(z2.als_daten()) == JSON.stringify(z.als_daten()), "%s: Spielstand nach Laden anders" % id)
	pruefe(_rolls(z2.beutel[0]) == fest, "%s aus dem Rucksack geladen: %s" % [id, z2.beutel[0]["rolls"]])
	var h2 := _held(4)
	h2.anlegen(z2.beutel[0])
	pruefe(_werte(h2) == soll, "%s geladen und angelegt: %s statt %s" % [id, _werte(h2), soll])
	h2.anlegen(z2.beutel[0])
	pruefe(_werte(h2) == soll, "%s zweimal angelegt zählt doppelt" % id)
	h2.ablegen("CLOAK")
	h.ablegen("CLOAK")
	pruefe(_werte(h) == vorher and _werte(h2) == vorher, "%s abgelegt: %s statt %s" % [id, _werte(h), vorher])

func _seltenheit(id: String) -> void:
	var fest: Dictionary = SOLL[id][6]
	for r in Beute.SELTENHEIT:
		for saat in 40:
			var neu := Beute.wuerfle(1, id, 6, r, KotlinZufall.new(saat))
			var alt := Beute.wuerfle(1, "cloak", 6, r, KotlinZufall.new(saat))
			var soll := _rolls(alt)
			for a in fest: soll[a] = int(soll.get(a, 0)) + int(fest[a])
			pruefe(_rolls(neu) == soll, "%s %s: %s statt %s" % [id, r, neu["rolls"], soll])
			for sp in ["de", "en"]:   # der Name nennt nur Gewürfeltes: wie beim heutigen Umhang, mit dem Namen des neuen
				pruefe(Beute.name(neu, sp) == Beute.name(alt, sp).replace("Umhang" if sp == "de" else "Cloak", SOLL[id][0 if sp == "de" else 1]), "%s %s heißt „%s“" % [id, r, Beute.name(neu, sp)])

func _anzeige(id: String) -> void:
	var h := _held(5)
	var g := Beute.schlicht(id, _neu())
	for sp in ["de", "en"]:
		Sprache.setze(sp)
		var worte: Array = SOLL[id][7 if sp == "de" else 8]
		var z := Zustand.new()
		var schirm := LadenSchirm.new(h, z, Laden.new([]))
		root.add_child(schirm)
		await process_frame
		for k in schirm.inhalt.get_children(): k.free()
		schirm.stueck_reihe(g, true, false)
		var stellen := {"Ladenliste": _texte(schirm.inhalt.get_children()), "Tasche": Menue.listen_zeile_b(g),
			"Fenster": _texte(Menue.stueck_zeilen_b(h, g)), "Fenster im Laden": _texte(Menue.stueck_zeilen_von(h, g))}
		schirm.free()
		for wo in stellen:
			for w in worte: pruefe(String(stellen[wo]).contains(w), "%s, %s (%s): „%s“ fehlt in „%s“" % [id, wo, sp, w, stellen[wo]])
		var v := Vergleich.von(h, g)
		pruefe(v.urteil() == 1 and v.zeilen.filter(func(x): return x["besser"] == 1).size() >= worte.size(), "%s, Vergleich (%s): %s" % [id, sp, v.zeilen])
	Sprache.setze("de")

func _laden() -> void:
	for stufe in range(1, 9):
		for kapitel in [1, 2]:
			var h := _held(stufe)
			h.kapitel = kapitel
			for siege in range(0, 400, 8):
				var ware := Beute.ladenware(h, siege)
				for id in SOLL:
					var n := ware.filter(func(g): return g["base"] == id).size()
					var soll := 1 if SOLL[id][5] and stufe >= SOLL[id][2] else 0
					if n != soll: pruefe(false, "Laden Stufe %d, Kapitel %d, %d Siege: %s liegt %d-mal da statt %d" % [stufe, kapitel, siege, id, n, soll])
	# kaufen, anlegen: Wirkung wie zugesagt; danach ist er aus der Ware
	var h := _held(2)
	var z := Zustand.new()
	z.gold = 1000
	var l := Laden.new([])
	for id in SOLL:
		if not SOLL[id][5]: continue
		var g: Dictionary = Laden.ware(z, h).filter(func(x): return x["base"] == id)[0]
		pruefe(Laden.kaufpreis_von(h, g) > 0 and h.kann_tragen(g), "%s: Preis und tragbar" % id)
		l.kaufe_ausruestung(z, h, g)
		pruefe(z.beutel[-1]["base"] == id and _rolls(z.beutel[-1]) == SOLL[id][6], "%s gekauft: %s" % [id, z.beutel[-1]])
		pruefe(Laden.ware(z, h).all(func(x): return x["base"] != id), "%s liegt nach dem Kauf noch da" % id)

func _beute() -> void:
	for stufe in [1, 2, 3, 4, 6]:
		var h := _held(stufe)
		var w := KotlinZufall.new(31 + stufe)
		var n := {}
		for i in 12000:
			for g in Beute.beute(h, w, stufe, false, false, _neu): n[g["base"]] = int(n.get(g["base"], 0)) + 1
		for id in SOLL: pruefe((int(n.get(id, 0)) > 0) == (stufe >= SOLL[id][2]), "Beute auf Stufe %d: %s %d-mal" % [stufe, id, int(n.get(id, 0))])

func _unveraendert() -> void:
	pruefe(Beute.schlicht("cloak", 1)["rolls"] == [] and Katalog.preis("cloak") == 5 and Katalog.stufe("cloak") == 1, "der heutige Umhang hat sich geändert")
	pruefe(_rolls(Beute.einzel("cloak_protection", 1, 4)) == {"AC": 1, "TENACITY": 5}, "der Wehrmantel hat sich geändert")
	pruefe(_rolls(Beute.einzel("cloak_thessa", 1, 1)) == {"TENACITY": 5}, "Thessas Pelzumhang hat sich geändert")
	for id in ["cloak", "cloak_protection", "cloak_thessa"]: pruefe(Umhang.wahl(id) == ["", ""], "%s hat einen anderen Schnitt" % id)
