extends SceneTree
# 39 (Release-Plan C7, Gesamtprojektplan 2.4; Chef 16.10. „39.1 A, Build nach 38“, Chef 25.12. Leicht 0,8, Schwer „Faktor 1,2 für
# alle“): Schwierigkeit Leicht, Normal, Schwer je Held. Geprüft wird ohne Bild:
#  1. Daten: werte.json „schwierigkeit“ trägt je Stufe gegner_leben, gegner_schaden, ziel_sofort_gold und eine Voreinstellung.
#  2. Wirkung: BrsKampf.gegner gibt Leben und Schaden mal dem Faktor der Stufe, sonst nichts anderes (Stufe, Angriff, Abwehr,
#     Rüstung gleich); auch für Begleiter (Jungwolf). Ohne Stufe: wie die Voreinstellung.
#  3. Spielstand: ein neuer Held hat die Voreinstellung; die Wahl bleibt über Speichern und Laden; ein alter Stand ohne Feld
#     (tests/golden/spielstand_v2_1111.json) und ein kaputter Wert laden mit der Voreinstellung.
#  4. Kampf: der Kampf nimmt die Stufe beim Aufruf (aufruf.gd lage „schwierigkeit“, regeln/schwierigkeit.gd) und behält sie; Umstellen im Spielstand ändert
#     den laufenden Kampf nicht, erst der nächste rechnet neu. Auch ein später gerufener Gegner bekommt die Stufe seines Kampfes.
#  5. Karte: mit ziel_sofort_gold steht das Ziel eines angenommenen Aushangs auf der Karte, auch ungesehen; ohne erst gesehen.
#  6. Texte: [39.2.name], [39.2.stufen], [39.2.leicht|normal|schwer], [39.2.immer] deutsch und englisch; die Prozentzahl im Satz
#     kommt aus den Daten.
#  7. Schalter: der System-Reiter trägt das Zeichen; Antippen stellt eine Stufe weiter.
# Alle Sollwerte kommen aus den Daten, keine Zahl steht hier. Maßgeblich ist die Zeile SCHWIERIGKEIT39.
# Aufruf: im Ordner godot mit -s res://tests/schwierigkeit_39.gd

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const Brs = preload("res://regeln/brs.gd")
const GOLDEN := "res://tests/golden/spielstand_v2_1111.json"
const FELDER := ["gegner_leben", "gegner_schaden", "ziel_sofort_gold"]
const GLEICH := ["stufe", "angriff", "abwehr", "ruestung"]

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

# über das Skript gerufen: so lädt der Test auch vor dem Bau und meldet rot statt gar nicht
func _gegner(m: Dictionary, art: Dictionary, stufe: String) -> Dictionary:
	var k: Object = BrsKampf
	var b = k.call("gegner", m, art, stufe)
	return b if b is Dictionary else {}

func _satz(stufe: String) -> String:
	var k: Object = load("res://regeln/schwierigkeit.gd") if ResourceLoader.exists("res://regeln/schwierigkeit.gd") else null
	var t = k.call("satz", stufe) if k != null else null
	return String(t) if t != null else ""

func _block() -> Dictionary:
	var b = Brs.lade().get("schwierigkeit", {})
	return b if b is Dictionary else {}

func _stufen() -> Dictionary:
	var s = _block().get("stufen", {})
	return s if s is Dictionary else {}

func _soll(grund: Dictionary, stufe: String) -> Dictionary:
	var f: Dictionary = _stufen()[stufe]
	return {"leben": maxi(1, int(Brs.runde(float(grund["leben"]) * float(f["gegner_leben"])))), "schaden": float(grund["schaden"]) * float(f["gegner_schaden"])}

func _mars(gruppe: String, stufe: String, saat: int) -> Mars:
	var tab: Dictionary = Tabellen.lade()
	var monsters := {}
	for m in tab.monsters: monsters[m.id] = m
	var skills := {}
	for s in tab.skills: skills[s.id] = s
	var dice := Wuerfel.new(saat)
	var hs: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	var party := [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs, int(tab.probe.FIGHTER.hero.hp), hs.second, skills)]
	var foes: Array = Aufruf.gegner(gruppe, monsters, dice)
	var a: Object = load("res://regeln/schwierigkeit.gd") if ResourceLoader.exists("res://regeln/schwierigkeit.gd") else null   # über das Skript: lädt auch vor dem Bau
	if a != null: a.call("trage", foes, stufe)
	return Mars.new(party, foes, tab, dice, Wuerfel.new(saat + 1))

func _los(mars: Mars) -> void:   # Mars<->Ebene-Zyklus brechen (wie brs_kampf_478)
	if mars.ebene != null:
		mars.ebene.mars = null
		mars.ebene = null

func _marken(z: Zustand, karte: String) -> Array:
	var r := Kartenreiter.new(z, {"karte": karte, "x": 1, "y": 1}, 600.0, Callable())
	var m := r.zeichen()
	r.free()
	return m

func _ziel(ms: Array) -> bool: return ms.any(func(m): return m["art"] == "GOAL")

func _lauf() -> void:
	Sprache.lade()
	var block := _block()
	var stufen := _stufen()
	var vor := String(block.get("voreinstellung", ""))
	var reihe: Array = block.get("reihenfolge", [])
	# 1. Daten
	pruefe(reihe.size() >= 2 and reihe.all(func(s): return stufen.has(s)) and stufen.size() == reihe.size(), "Daten: Stufen %s in fester Reihenfolge" % [reihe])
	pruefe(stufen.has(vor), "Daten: Voreinstellung „%s“ ist eine Stufe" % vor)
	for s in stufen:
		pruefe(FELDER.all(func(f): return (stufen[s] as Dictionary).has(f)), "Daten: Stufe %s trägt %s" % [s, FELDER])
	if fehler > 0 or not Zustand.new().has_method("schwierigkeit_stufe"):
		pruefe(false, "Schwierigkeit fehlt in Daten oder Spielstand; die übrigen Prüfungen entfallen")
		print("SCHWIERIGKEIT39 %d Fehler" % fehler)
		quit(1)
		return
	# 2. Wirkung je Stufe: ein gewöhnlicher Gegner, ein Boss, ein Begleiter
	var arten: Array = BrsHeld.ohne_info(Brs.lade().get("kennungen", {})).filter(func(id): return not Brs.monster(String(id)).is_empty())
	var boss: Array = arten.filter(func(id): return bool(Brs.monster(String(id)).get("boss", false)))
	var faelle: Array = [{"id": String(arten[0])}, {"id": String(boss[0])}, {"id": "wolf", "rudel": "Jungwolf", "anfuehrer": "wolf"}]
	for m in faelle:
		var grund: Dictionary = Brs.begleiter(String(m.rudel), String(m.anfuehrer)) if m.has("rudel") else Brs.monster(String(m.id))
		var wer := String(m.get("rudel", m.id))
		for s in reihe:
			var b: Dictionary = _gegner(m, {}, String(s))
			var soll := _soll(grund, String(s))
			pruefe(int(b["leben"]) == int(soll["leben"]) and is_equal_approx(float(b["schaden"]), float(soll["schaden"])),
				"Wirkung %s auf %s: Leben %s, Schaden %s (Soll %s, %s; Grund %s, %s)" % [s, wer, b["leben"], b["schaden"], soll["leben"], soll["schaden"], grund["leben"], grund["schaden"]])
			pruefe(GLEICH.all(func(k): return b.get(k) == grund.get(k)), "Wirkung %s auf %s: %s unverändert" % [s, wer, GLEICH])
		var ohne: Dictionary = BrsKampf.gegner(m)
		pruefe(int(ohne["leben"]) == int(_soll(grund, vor)["leben"]) and is_equal_approx(float(ohne["schaden"]), float(_soll(grund, vor)["schaden"])), "ohne Stufe wie die Voreinstellung: %s" % wer)
	# die Tabelle selbst bleibt, wie sie ist
	pruefe(Brs.monster(String(arten[0])) == Brs.monster(String(arten[0])).duplicate() and int(Brs.monster(String(boss[0]))["leben"]) == int(Brs.lade()["monster"][String(Brs.kennung(String(boss[0])).get("art", ""))]["leben"]), "die Werte im Bestiarium bleiben unberührt")
	# 3. Spielstand
	var z := Zustand.new()
	pruefe(z.schwierigkeit_stufe() == vor, "neuer Held: Voreinstellung %s" % vor)
	for s in reihe:
		var zs := Zustand.new()
		zs.schwierigkeit = String(s)
		var wieder := Zustand.aus_daten(JSON.parse_string(JSON.stringify(zs.als_daten())))
		pruefe(wieder.schwierigkeit_stufe() == String(s), "Speichern und Laden hält die Wahl %s" % s)
	var alt = JSON.parse_string(FileAccess.get_file_as_string(GOLDEN))
	pruefe(alt is Dictionary and not (alt["zustand"] as Dictionary).has("schwierigkeit"), "der alte Stand trägt das Feld nicht")
	if alt is Dictionary:
		pruefe(Zustand.aus_daten(alt["zustand"]).schwierigkeit_stufe() == vor, "alter Stand ohne Feld lädt mit der Voreinstellung")
		var kaputt: Dictionary = (alt["zustand"] as Dictionary).duplicate(true)
		kaputt["schwierigkeit"] = "gibt_es_nicht"
		pruefe(Zustand.aus_daten(kaputt).schwierigkeit_stufe() == vor, "unbekannter Wert lädt mit der Voreinstellung")
	# einmal rundum weiterstellen kommt wieder an
	var zr := Zustand.new()
	var gesehen := []
	for i in reihe.size():
		zr.schwierigkeit_weiter()
		gesehen.append(zr.schwierigkeit_stufe())
	pruefe(zr.schwierigkeit_stufe() == vor and reihe.all(func(s): return gesehen.has(s)), "Weiterstellen geht durch alle Stufen und kommt wieder an: %s" % [gesehen])
	# 4. Kampf: gleiche Saat, je Stufe ein Kampf; Leben und Schaden der Gegner folgen dem Faktor
	var je := {}
	for s in reihe:
		var mars := _mars("GOBLINS", String(s), 39)
		pruefe(String(mars.get("schwierigkeit")) == String(s), "Kampf trägt die Stufe %s" % s)
		je[s] = mars.all.filter(func(f): return f.monster != null).map(func(f): return [f.max_hp, float(f.b.schaden), f.hp])
		_los(mars)
	for s in reihe:
		if s == vor: continue
		for i in (je[s] as Array).size():
			var fl := float(stufen[s]["gegner_leben"]) / float(stufen[vor]["gegner_leben"])
			var fs := float(stufen[s]["gegner_schaden"]) / float(stufen[vor]["gegner_schaden"])
			var a: Array = je[s][i]
			var n: Array = je[vor][i]
			pruefe(signf(float(a[0] - n[0])) == signf(fl - 1.0) and a[2] == a[0], "Kampf %s, Gegner %d: Leben %d gegen %d (Faktor %s), voll" % [s, i + 1, a[0], n[0], fl])
			pruefe(is_equal_approx(a[1], n[1] * fs), "Kampf %s, Gegner %d: Schaden %s gegen %s (Faktor %s)" % [s, i + 1, a[1], n[1], fs])
	# Umstellen wirkt ab dem nächsten Kampf: der laufende behält seine Stufe, auch für einen später Gerufenen
	var andere := String(reihe.filter(func(s): return s != vor)[0])
	var werte := func(m: Mars) -> Array: return m.all.filter(func(f): return f.monster != null).map(func(f): return [f.max_hp, float(f.b.schaden), f.hp])
	var zk := Zustand.new()
	zk.schwierigkeit = andere
	var lauf := _mars("GOBLINS", zk.schwierigkeit_stufe(), 39)
	zk.schwierigkeit_weiter()
	pruefe(zk.schwierigkeit_stufe() != andere and werte.call(lauf) == je[andere] and String(lauf.get("schwierigkeit")) == andere,
		"umgestellt auf %s: der laufende Kampf bleibt %s" % [zk.schwierigkeit_stufe(), andere])
	var erster: Dictionary = lauf.all.filter(func(f): return f.monster != null)[0].monster
	var spaet: Mars.Fighter = Mars.monster_fighter("spaet", Vector2i(0, 0), lauf.monsters[String(erster.id)], 1)   # aus der Tabelle, wie ein Gerufener
	lauf._brs_kaempfer(spaet)
	var soll_spaet := _soll(Brs.monster(String(erster.id)), andere)
	pruefe(spaet.b.has("merkmal") or (int(spaet.b.leben) == int(soll_spaet["leben"]) and is_equal_approx(float(spaet.b.schaden), float(soll_spaet["schaden"]))),
		"ein später Gerufener bekommt die Stufe %s seines Kampfes: Leben %s, Schaden %s" % [andere, spaet.b.leben, spaet.b.schaden])
	_los(lauf)
	var naechster := _mars("GOBLINS", zk.schwierigkeit_stufe(), 39)
	pruefe(String(naechster.get("schwierigkeit")) == zk.schwierigkeit_stufe() and werte.call(naechster) == je[zk.schwierigkeit_stufe()] and werte.call(naechster) != je[andere],
		"der nächste Kampf rechnet mit %s" % zk.schwierigkeit_stufe())
	_los(naechster)
	# der Aufruf aus der Welt reicht die Stufe in den Kampf (aufruf.gd lage „schwierigkeit“)
	var a = Aufruf.new()
	root.add_child(a)
	var tab: Dictionary = Tabellen.lade()
	if a.starte("GOBLINS", tab.probe.FIGHTER.hero.hero, null, "wald", "tag", 0, int(tab.probe.FIGHTER.hero.hp), -1, 39, Callable(), {"schwierigkeit": andere}):
		pruefe(String(a.kampf.mars.get("schwierigkeit")) == andere, "Aufruf mit lage „schwierigkeit“ %s: der Kampf trägt sie" % andere)
		await process_frame
		await process_frame
		a.kampf.queue_free()
	else: pruefe(false, "Aufruf startet nicht")
	a.queue_free()
	await process_frame
	# 5. Karte: Ziel des Aushangs sofort oder erst gesehen
	for s in reihe:
		var zm := Zustand.new()
		zm.schwierigkeit = String(s)
		zm.setze("job_stones")
		var sofort := bool(stufen[s]["ziel_sofort_gold"])
		pruefe(_ziel(_marken(zm, "forest")) == sofort, "Karte %s: Ziel des angenommenen Aushangs ungesehen %s" % [s, "zu sehen" if sofort else "nicht zu sehen"])
		var zo := Zustand.new()
		zo.schwierigkeit = String(s)
		pruefe(not _ziel(_marken(zo, "forest")), "Karte %s: ohne angenommenen Aushang kein Ziel" % s)
	# 6. Texte aus der Quelle (STORY-BLENDE.md 39.2), deutsch und englisch
	var tx: Dictionary = Sprache.texte.get("schwierigkeit", {})
	for l in ["de", "en"]:
		pruefe(String((tx.get("name", {}) as Dictionary).get(l, "")) != "", "Text [39.2.name] %s" % l)
		pruefe(String((tx.get("immer", {}) as Dictionary).get(l, "")) != "", "Text [39.2.immer] %s" % l)
		for s in reihe:
			pruefe(String((tx.get("stufen", {}).get(s, {}) as Dictionary).get(l, "")) != "", "Text [39.2.stufen] %s %s" % [s, l])
			pruefe(String((tx.get(s, {}) as Dictionary).get(l, "")) != "", "Text [39.2.%s] %s" % [s, l])
	for s in reihe:
		var satz: String = _satz(String(s))
		var pl := absi(roundi((float(stufen[s]["gegner_leben"]) - 1.0) * 100.0))
		var ps := absi(roundi((float(stufen[s]["gegner_schaden"]) - 1.0) * 100.0))
		pruefe(not satz.contains("{") and (pl == 0 or satz.contains(str(pl))) and (ps == 0 or satz.contains(str(ps))), "Satz %s nennt die Zahlen der Daten (%d, %d): %s" % [s, pl, ps, satz])
	# 7. Schalter im System-Reiter
	var zsys := Zustand.new()
	var h := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	var menue := Menue.new(h, zsys)
	root.add_child(menue)
	for i in 2: await process_frame
	menue.reiter = "system"; menue.baue()
	for i in 2: await process_frame
	var name_: String = Sprache.t(tx.get("name", {}))
	# Chef 27.12. (ein Stil für alle Einstellungen): Einstellzeile statt rundem Zeichen
	var knopf: Array = Spielstaende.einstell_zeilen(menue.inhalt).map(func(n): return n.get_meta("einstell")).filter(func(n): return n.wort == name_)
	pruefe(knopf.size() == 1, "System-Reiter: ein Zeichen „%s“" % name_)
	if knopf.size() == 1:
		var zn: Dictionary = knopf[0]
		pruefe(String(zn.wert) == Sprache.t(tx["stufen"][vor]), "Zeichen zeigt die Stufe „%s“" % Sprache.t(tx["stufen"][vor]))
		pruefe(zn.erklaerung.contains(_satz(vor)) and zn.erklaerung.contains(Sprache.t(tx["immer"])), "Gedrückthalten erklärt die Stufe und nennt [39.2.immer]")
		# Gemini 27.12. (d): der echte Tipp auf die Zeile, nicht der Aufruf an ihr vorbei
		var zeile_: Control = Spielstaende.einstell_zeilen(menue.inhalt).filter(func(n): return n.get_meta("einstell").wort == name_)[0]
		for druck in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT; e.pressed = druck
			e.position = zeile_.size / 2; e.global_position = zeile_.global_position + e.position
			zeile_.gui_input.emit(e)
		for i in 3: await process_frame
		var danach := String(reihe[(reihe.find(vor) + 1) % reihe.size()])
		pruefe(zsys.schwierigkeit_stufe() == danach, "Antippen stellt weiter auf %s" % danach)
		var neu_: Array = Spielstaende.einstell_zeilen(menue.inhalt).map(func(n): return n.get_meta("einstell")).filter(func(n): return n.wort == name_)
		pruefe(neu_.size() == 1 and String(neu_[0].wert) == Sprache.t(tx["stufen"][danach]), "das Zeichen zeigt danach „%s“" % Sprache.t(tx["stufen"][danach]))
	menue.queue_free()
	await process_frame
	print("SCHWIERIGKEIT39 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
