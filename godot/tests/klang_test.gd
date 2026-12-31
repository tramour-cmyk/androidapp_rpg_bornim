extends SceneTree
# 399.3: Klang wie alt (klang/klang.gd): die Aufnahmen liegen in daten/klang (godot.yml „Klang“), jede Szene hat Stücke, ein
# Stück und ein Effekt laden als Klangstrom, Schritte nach dem Boden wie Footsteps.kt, Mischung wie Mix.gain; ein Ortswechsel
# startet die Musik nach Ausblenden und Ruhe (2000 + 500 ms), ein Kampf nach 300 + 500 ms.
# Aufruf: im Ordner godot mit -s res://tests/klang_test.gd (Exit 0 = alles wie alt)

const KlangS = preload("res://klang/klang.gd")

var fehler := 0


func _initialize() -> void:
	_alles.call_deferred()


func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut:
		fehler += 1


func _alles() -> void:
	var k = KlangS.new()
	root.add_child(k)
	await process_frame
	_pruef("liste.json", k.liste.get("music", []).size() == 56 and k.liste.get("sfx", []).size() >= 300, "%d Stücke, %d Effekte" % [k.liste.get("music", []).size(), k.liste.get("sfx", []).size()])
	for sz in ["TITLE", "VILLAGE", "FOREST", "CAVE", "BATTLE", "BOSS", "VICTORY"]:
		_pruef("Stücke " + sz, not k._stuecke(sz).is_empty(), str(k._stuecke(sz).size()))
	_pruef("BOSS ohne Tempelstück", not "boss_ancient_legend" in k._stuecke("BOSS"))
	# 4.6 (Chef 23.12., Tonprobe: „das zweite passt nicht so ganz“): BOSS nur noch die zwei übrigen Stücke, choir1 bleibt im Bestand
	var boss: Array = k._stuecke("BOSS").duplicate()
	boss.sort()
	_pruef("4.6 BOSS nur Nightmares und Choir2", boss == ["boss_fall_of_nightmares", "boss_fantasy_choir2"], str(boss))
	_pruef("4.6 Choir1 im Bestand", "boss_fantasy_choir1" in k.liste.get("music", []))
	_tageszeit_46(k)
	await _umgebung_46(k)
	var m = k._strom("music/" + String(k._stuecke("VILLAGE")[0])) if not k._stuecke("VILLAGE").is_empty() else null
	_pruef("Stück lädt", m is AudioStream)
	var e = k._strom("sfx/click_1")
	_pruef("Effekt lädt", e is AudioStream)
	for id in ["click", "door", "coins", "pant_man", "pant_woman", "step_grass", "step_wood", "step_cobble", "step_earth", "step_stone",
			"step_forest", "step_tallgrass", "step_rubble", "step_rug"]:
		_pruef("Aufnahmen " + id, k.liste.get("sfx", []).any(func(n): return String(n) == id + "_1"))
	_pruef("Schritt Höhle", KlangS.schritt_klang("CAVE", "cave", "GRASS") == "step_stone")
	_pruef("Schritt Tempel", KlangS.schritt_klang("INTERIOR", "temple", "FLOOR") == "step_cobble")
	_pruef("Schritt Schenke", KlangS.schritt_klang("INTERIOR", "inn", "FLOOR") == "step_wood")
	_pruef("Schritt Brücke", KlangS.schritt_klang("TOWN", "village", "BRIDGE") == "step_wood")
	_pruef("Schritt Pflaster", KlangS.schritt_klang("TOWN", "village", "COBBLE") == "step_cobble")
	_pruef("Schritt Weg", KlangS.schritt_klang("TOWN", "village", "PATH") == "step_earth")
	_pruef("Schritt Gras", KlangS.schritt_klang("TOWN", "village", "GRASS") == "step_grass")
	# 4.7: Waldboden, hohes Gras, Geröll und Knochen, Teppich (daten/klang/schritte.json)
	_pruef("Schritt Waldboden", KlangS.schritt_klang("FOREST", "forest", "GRASS") == "step_forest")
	_pruef("Schritt Waldweg", KlangS.schritt_klang("FOREST", "deep_forest", "PATH") == "step_forest")
	_pruef("Schritt hohes Gras", KlangS.schritt_klang("FOREST", "deep_forest", "TALL_GRASS") == "step_tallgrass")
	_pruef("Schritt Geröll", KlangS.schritt_klang("CAVE", "cave", "RUBBLE") == "step_rubble")
	_pruef("Schritt Knochen (4.3)", KlangS.schritt_klang("CAVE", "cave", "BONES") == "step_bones")
	_pruef("Schritt Pfütze (4.3)", KlangS.schritt_klang("CAVE", "cave", "PFUETZE") == "step_puddle")
	_pruef("Pfütze der Höhle 4/15 (4.3)", KlangS.ist_pfuetze({"pfuetzen": [[4.0, 15.0]]}, Vector2i(4, 15)) and not KlangS.ist_pfuetze({"pfuetzen": [[4.0, 15.0]]}, Vector2i(5, 15)))
	_pruef("Pfütze hallt in der Höhle (4.3)", k.liste.get("raum", {}).get("cave", []).has("step_puddle_1"))
	_pruef("Schritt Teppich", KlangS.schritt_klang("INTERIOR", "inn", "RUG") == "step_rug")
	_pruef("Schritt hallt in der Höhle (4.7)", k.liste.get("raum", {}).get("cave", []).has("step_stone_1"))
	_pruef("Schritt in der Schenke gedämpft (4.7)", k.liste.get("raum", {}).get("tavern", []).has("step_rug_1"))
	_pruef("Schritt Pegel Teppich leiser", KlangS.schritt_pegel(false, "RUG") < KlangS.schritt_pegel(false, "WOOD_FLOOR"))
	_pruef("Schritt Pegel rennen leiser", KlangS.schritt_pegel(true, "GRASS") < KlangS.schritt_pegel(false, "GRASS"))
	# Keuchen (Panting.kt, PantingTest.kt): atemlos leer, dann im Stehen zurück bis Stamina.AGAIN (20 s für den vollen Vorrat)
	var atem := []
	var aus := 0.0
	var t := 0.0
	_pruef("kein Keuchen mit Atem", k.atem_pegel(false, 0.5, 0.0) < 0.0)
	while aus < 0.25:
		var p: float = k.atem_pegel(true, aus, t)
		if p > 0.0: atem.append([t, p])
		aus += 20.0 / 20000.0; t += 20.0
	_pruef("kein Keuchen, wenn der Atem zurück ist", k.atem_pegel(false, aus, t) < 0.0)
	var luecken := []
	for i in atem.size() - 1: luecken.append(atem[i + 1][0] - atem[i][0])
	_pruef("Keuchen sofort, dann Zug auf Zug, Pausen wachsen, leiser", atem.size() >= 3 and atem[0][0] == 0.0 and is_equal_approx(atem[0][1], 0.6)
		and luecken[0] <= KlangS.atem_ms(false) + 200 and range(luecken.size() - 1).all(func(i): return luecken[i + 1] >= luecken[i])
		and range(atem.size() - 1).all(func(i): return atem[i + 1][1] <= atem[i][1]), str(atem))
	_pruef("Keuchen höchstens %d Atemzüge (4.7)" % KlangS.atem_hoechstens(), atem.size() == KlangS.atem_hoechstens(), str(atem.size()))
	_pruef("Atemzug Frau", KlangS.atem_ms(true) == 1600.0)
	# Dorftiere (401): je Tier mindestens drei Aufnahmen, jede da; leiser mit dem Abstand, ab 6 Kacheln still
	for tier in KlangS.TIERLAUT:
		var a: Dictionary = KlangS.TIERLAUT[tier]
		var ids: Array = []
		for anl in ["fressen", "anfang", "ruf", "schlaf", "aufwachen", "stehen", "nach_gehen", "winseln", "knurren"]:
			if a.has(anl) and not ids.has(a[anl][0]):
				ids.append(a[anl][0])
		for l in a.get("held", []):
			if not ids.has(l[0]):
				ids.append(l[0])
		var takes := {}
		for id in ids:
			for n in k.liste.get("sfx", []):
				if String(n).begins_with(id + "_") and String(n).substr(String(id).length() + 1).is_valid_int(): takes[n] = true
		_pruef("Laute " + tier, takes.size() >= 3 and ids.all(func(id): return takes.keys().any(func(n): return String(n).begins_with(id + "_"))), str(takes.keys()))
	_pruef("Tiere nach Abstand", is_equal_approx(KlangS.tier_pegel(1.0, 0.4), 0.4) and KlangS.tier_pegel(6.0, 0.4) == 0.0
		and KlangS.tier_pegel(3.0, 0.4) > KlangS.tier_pegel(4.5, 0.4))
	# im Ablauf: eine Ziege 2 Kacheln vor dem Helden beginnt zu fressen (Grasrupfen), dann kommt er heran (Meckern)
	var hof := Node3D.new()
	root.add_child(hof)
	var held := Node3D.new()
	hof.add_child(held)
	var ziege := _Probetier.new()
	hof.add_child(ziege)
	ziege.position = Vector3(2.32, 0, 0)
	k._held = held
	k._tierlaute(100.0)
	var vorher: int = k._naechster
	ziege.pause = "Fressen"
	for i in 5: k._tierlaute(100.0)
	var gerupft: int = k._naechster - vorher
	ziege.nah = true
	k._tierlaute(100.0)
	_pruef("Ziege rupft und meckert", gerupft == 1 and k._naechster - vorher == 2 and String(k._effekte[(k._naechster + 7) % 8].stream.resource_path).get_file().begins_with("goat_bleat"),
		"%d, %d" % [gerupft, k._naechster - vorher])
	# 1750: im Kampf ruht die Welt unsichtbar; das Tier meckert halb so laut
	ziege.nah = false
	k._tierlaute(100.0)
	hof.visible = false
	k._ort_k = 0.5
	ziege.nah = true
	k._tierlaute(100.0)
	var m_db: float = k._effekte[(k._naechster + 7) % 8].volume_db
	_pruef("1750 Dorftier im Kampf halb", absf(db_to_linear(m_db) - KlangS.tier_pegel(2.0, 0.5) * 0.5) < 0.001, "%.3f" % db_to_linear(m_db))
	k._ort_k = 1.0
	k._held = null
	hof.queue_free()
	# 28 Katze: Schnurren-Schleife im Schlaf und beim Sitzen nahe am Helden, Maunzen beim Aufwachen
	var kat_hof := Node3D.new()
	root.add_child(kat_hof)
	var kat_held := Node3D.new()
	kat_hof.add_child(kat_held)
	var katze := _Probetier.new()
	katze.daten = {"tier": "katze"}
	katze.pause = "Schlafen"
	katze.position = Vector3(2.32, 0, 0)
	kat_hof.add_child(katze)
	k._held = kat_held
	k._tiere_suche = 0.0
	k._tierlaute(100.0)
	k._tierlaute(100.0)
	var sk_kat: String = String(k._tiere[katze].get("schleife", ""))
	_pruef("Katze schnurrt im Schlaf (Schleife)", k._schleifen.has(sk_kat) and float(k._schleifen[sk_kat].v) > 0.0)
	var vor_aw: int = k._naechster
	katze.pause = "Aufstehen"
	k._tierlaute(100.0)
	_pruef("Katze maunzt beim Aufwachen", k._naechster - vor_aw == 1 and String(k._effekte[(k._naechster + 7) % 8].stream.resource_path).get_file().begins_with("cat_wake"))
	katze.pause = "Sitzen"
	katze.nah = false
	for _s in 20: k._tierlaute(100.0)
	_pruef("Katze schnurrt beim Sitzen fern nicht", not k._schleifen.has(sk_kat))
	katze.nah = true
	k._tierlaute(100.0)
	_pruef("Katze schnurrt beim Sitzen nahe am Helden", k._schleifen.has(sk_kat) and float(k._schleifen[sk_kat].v) > 0.0)
	# Chef 28.12., 15:18 („schnurren nicht erkennbar“): beim Helden lauter als im Schlaf, der Kamin tritt solange zurück
	var schn: Dictionary = k.umgebung.get("schnurren", {})
	for _s in 20: k._tierlaute(100.0)
	var laut_sitz: float = k._schleifen[sk_kat].v
	_pruef("Katze schnurrt beim Helden mit dem Pegel aus umgebung.json", absf(laut_sitz - KlangS.tier_pegel(2.0, float(schn.get("pegel_beim_helden", 0.0)))) < 0.01, "%.2f" % laut_sitz)
	_pruef("Kamin tritt beim Schnurren zurück", k._feuer_faktor() == float(schn.get("feuer", 1.0)) and k._feuer_faktor() < 1.0)
	katze.pause = "Schlafen"
	for _s in 20: k._tierlaute(100.0)
	_pruef("Katze schnurrt im Schlaf leiser, Kamin wieder voll", float(k._schleifen[sk_kat].v) < laut_sitz and float(k._schleifen[sk_kat].v) > 0.0 and k._feuer_faktor() == 1.0, "%.2f" % k._schleifen[sk_kat].v)
	k._schleife(sk_kat, "cat_purr", 0.0, 1.0, 2000.0, 100.0)
	k._tiere.clear()
	k._held = null
	kat_hof.queue_free()
	_hund_23(k)
	# Kampfklang (MarsSound.kt): synthetische Klänge aus KlangExport.kt, Tabelle, Stimmen
	_pruef("kampfklang.json", String(k.kampftabelle.get("monster_fx", {}).get("wolf", "")) == "BITE")
	_pruef("Synthese lädt", k._strom("sfx/hit_slash_1") is AudioStream and k._strom("sfx/swing_heavy_3") is AudioStream)
	_pruef("Klang je Effekt", k._fx_klang("BITE") == "bite" and k._fx_klang("SLASH", true) == "crit" and k._fx_klang("FIRE_BOLT") == "fire" and k._fx_klang("ARROW", true) == "arrow")
	_pruef("Wolfsstimme", k.liste.get("sfx", []).has("wolf_angriff_1") and k.liste.get("sfx", []).has("wolf_tod_3"))
	# 575: Ratte im Wolfskörper (aufruf.gd ART) spricht und beißt als Ratte
	_pruef("Art statt Körper", KlangS.art_von({"id": "giant_rat", "koerper": "wolf"}) == "giant_rat" and KlangS.art_von({"id": "wolf"}) == "wolf")
	_pruef("Rattenstimme da", String(k.kampftabelle.get("stimme", {}).get("giant_rat", {}).get("stimme", "")) == "giant_rat" and k.liste.get("sfx", []).has("giant_rat_angriff_1"))
	# 4.7 (Vorgang 18): jede Gegnerart hat Angriff, Schmerz, Tod und Ruhe in je drei Fassungen
	var fehlt: Array = []
	for art in k.kampftabelle.get("stimme", {}):
		var st := String(k.kampftabelle.stimme[art].stimme)
		for ruf in ["%s_angriff" % st, "%s_schmerz" % st, "%s_tod" % st, "idle_%s" % st]:
			for i in 3:
				if not k.liste.get("sfx", []).has("%s_%d" % [ruf, i + 1]):
					fehlt.append("%s_%d" % [ruf, i + 1])
	_pruef("Stimmen je Gegnerart (4.7)", fehlt.is_empty(), ", ".join(fehlt))
	_pruef("Ruhelaut zur Geste (4.7)", int(k.ruhelaut_geste("Knurren")[0]) == 1 and is_equal_approx(float(k.ruhelaut_geste("Knurren")[1]), 0.4) and k.ruhelaut_geste("Lefzen").size() == 2 and k.ruhelaut_geste("Stehen").is_empty())
	_pruef("Mischung", is_equal_approx(KlangS.gain(100, 50), 0.25) and is_equal_approx(KlangS.gain(50, 50), 0.0625))
	# Ortsklang (PlaceSound.kt, Ambience.kt, RiverSound.kt) und Raumklang (Room.kt)
	_pruef("Ortsart", KlangS.ortsart_von("TOWN", "village") == "OUTSIDE" and KlangS.ortsart_von("INTERIOR", "inn") == "TAVERN"
		and KlangS.ortsart_von("INTERIOR", "temple") == "HALL" and KlangS.ortsart_von("INTERIOR", "smithy") == "ROOM" and KlangS.ortsart_von("CAVE", "cave") == "CAVE")
	# 517 Kleines Leben, ferne Laute (WildSound.kt)
	_pruef("Wildart", KlangS.wild_art("FOREST", "deep_forest") == "DEEP_WOOD" and KlangS.wild_art("FOREST", "forest") == "WOOD"
		and KlangS.wild_art("TOWN", "village") == "VILLAGE" and KlangS.wild_art("CAVE", "cave") == "CAVE" and KlangS.wild_art("INTERIOR", "inn") == "NONE")
	var z := RandomNumberGenerator.new()
	z.seed = 517
	var wald_nacht := {}
	for i in 300:
		wald_nacht[KlangS.leben("WOOD", true, false, z)] = true
	_pruef("Wald nachts Eule und Grillen", wald_nacht.has("owl") and wald_nacht.has("cricket") and wald_nacht.size() == 2, str(wald_nacht.keys()))
	_pruef("am Tag Vögel, im Tiefen Wald keine", KlangS.leben("WOOD", false, false, z) == "bird" and KlangS.leben("VILLAGE", false, false, z) == "bird"
		and KlangS.leben("DEEP_WOOD", false, false, z) == "" and KlangS.leben("DEEP_WOOD", true, false, z) == "cricket"
		and KlangS.leben("VILLAGE", true, false, z) == "cricket" and KlangS.leben("WOOD", false, true, z) == "" and KlangS.leben("CAVE", false, false, z) == "")
	_pruef("fern: Wolf im Tiefen Wald, Berg in der Höhle", KlangS.fern("DEEP_WOOD") == "wolf_far" and KlangS.fern("CAVE") == "rumble"
		and KlangS.fern("WOOD") == "" and KlangS.fern("VILLAGE") == "")
	var p_n := KlangS.fern_pause_ms("DEEP_WOOD", true, z)
	var p_t := KlangS.fern_pause_ms("DEEP_WOOD", false, z)
	_pruef("Wolf selten, am Tag seltener", p_n >= 60000.0 and p_n <= 150000.0 and p_t >= 120000.0 and p_t <= 300000.0, "%.0f %.0f" % [p_n, p_t])
	var sei := KlangS.seite(z)
	_pruef("von der Seite, nie geradeaus", absf(sei) >= 0.35 and absf(sei) <= 0.85 and is_equal_approx(KlangS.panner(0.5), 0.4))
	_pruef("Knistern", KlangS.ziel(null, 6.0, 1.0, 0.5) == 0.0 and is_equal_approx(KlangS.ziel(1.0, 6.0, 1.0, 0.5), 0.5) and is_equal_approx(KlangS.ziel(3.5, 6.0, 1.0, 0.5), 0.25))
	_pruef("nie ein Sprung", is_equal_approx(KlangS.naeher(0.0, 0.5, 0.5, 100.0, 1000.0), 0.05))
	_pruef("Husten nur mit Gast", KlangS.ereignisse("TAVERN", ["innkeeper"]) == [["creak", 2]] and KlangS.ereignisse("TAVERN", ["innkeeper", "farmer"]).size() == 2
		and KlangS.ereignisse("OUTSIDE", ["farmer"]).is_empty())
	var kf := {"kacheln": {".": {"name": "FLOOR"}, "#": {"name": "WALL"}, "f": {"name": "HEARTH"}}, "daten": {"art": "INTERIOR"}, "breite": 7, "hoehe": 3,
		"zeilen": ["f.#....", "..#....", "......."]}
	var karte := _Probekarte.new(kf)
	# die Wand dazwischen: unten herum 5 gerade Schritte und einer schräg (schräg nie an der Wand vorbei), drinnen 1,5-mal so weit getragen
	var um = KlangS.feuer_weit(karte, Vector2i(3, 0))
	_pruef("Feuer um die Wand", um != null and is_equal_approx(float(um), (5.0 + sqrt(2.0)) / 1.5), str(um))
	_pruef("Feuer zu weit", KlangS.feuer_weit(_Probekarte.new({"kacheln": kf.kacheln, "daten": {"art": "TOWN"}, "breite": 7, "hoehe": 3, "zeilen": kf.zeilen}), Vector2i(3, 0)) == null)
	_pruef("Raumfassungen", k.liste.get("raum", {}).get("tavern", []).has("creak_1") and k.liste.get("raum", {}).get("cave", []).has("hit_slash_1")
		and not k.liste.get("raum", {}).get("cave", []).has("drip_1"))
	# Schwarzblende (Hush, VeilGate): still darin, danach in 400 ms wieder ganz
	# create_timer zählt das laufende Bild mit: nach dem Laden davor liefen die 0,6 s am Rechner in unter 0,4 s ab (Pegel 0,86), darum
	# beginnt die Messung erst in einem frischen Bild
	await process_frame
	await process_frame
	k.verhuelle(true)
	var zu: float = k.schleier_pegel()
	k.verhuelle(false)
	var gleich: float = k.schleier_pegel()
	await create_timer(0.6).timeout
	_pruef("Schwarzblende", zu == 0.0 and gleich < 0.2 and k.schleier_pegel() == 1.0, "%.2f %.2f %.2f" % [zu, gleich, k.schleier_pegel()])
	# nie zweimal dasselbe Stück hintereinander
	var l: Array = k._stuecke("FOREST")
	var zweimal := false
	var vor := ""
	for i in 40:
		var n: String = k._waehle("FOREST", l)
		zweimal = zweimal or (l.size() > 1 and n == vor)
		vor = n
	_pruef("nie zweimal hintereinander", not zweimal)
	# Ortswechsel: erst nach 2,5 s spielt die neue Musik
	k.spiele_szene("VILLAGE")
	await create_timer(2.2).timeout
	var still: bool = not k._spieler.any(func(p): return p.playing)
	await create_timer(0.6).timeout
	var spielt: bool = k._spieler.any(func(p): return p.playing)
	_pruef("Ortsmusik nach 2,5 s", still and spielt, "vorher still %s, danach spielt %s" % [still, spielt])
	# Kampf: altes Stück aus in 0,3 s, Kampfmusik nach 0,8 s, in Schleife
	k.spiele_szene("BATTLE")
	await create_timer(1.0).timeout
	var kampf = k._spieler.filter(func(p): return p.playing)
	var schleife: bool = kampf.size() == 1 and kampf[0].stream is AudioStreamOggVorbis and kampf[0].stream.loop
	_pruef("Kampfmusik nach 0,8 s in Schleife", schleife and String(kampf[0].stream.resource_path).get_file().begins_with("kampf_"))
	await _wald_517(k)
	_kampf_1750(k)
	# Klang zur Tat (Kaufen, Brauen, Rasten): jede Tat hat Aufnahmen und klingt einmal
	for was in ["muenzen", "fund", "brauen", "heilen"]:
		var soll: Array = k.umgebung.get("taten", {}).get(was, ["", 0.0])
		k.protokoll.clear()
		k.tat(was)
		_pruef("Klang zur Tat " + was, k.protokoll.size() == 1 and String(k.protokoll[0].was).begins_with(String(soll[0]) + "_") and is_equal_approx(float(k.protokoll[0].pegel), float(soll[1])) and String(k.protokoll[0].grund) == "", str(k.protokoll))
	print("KLANG %d Fehler" % fehler)
	quit(1 if fehler else 0)


## 4.6 (Chef 09.12.): Dorf und Wald spielen je Tageszeit nur ihre Stücke (musik_tageszeit.json); jedes Dorf- und Waldstück steht
## dort; Market Day nur, solange Bram am Stand steht (8–13 Uhr laut karten.json); Höhle ohne Tageszeit
## 4.6 (598, Auftrag Erfurt 22.12.): Umweltklang aus daten/klang/umgebung.json: Borin trinkt und stellt den Becher ab (nur in der
## Schenke, nur sichtbar, nur beim Beginn der Bewegung), Fackeln knistern um die Wand herum, Tropfen kommen vom nächsten Wasser
func _umgebung_46(k) -> void:
	var u: Dictionary = k.umgebung
	_pruef("4.6 umgebung.json geladen", not u.is_empty() and u.has("bewegung") and u.has("fackel") and u.has("becken"))
	var namen := []
	for ort in u.get("bewegung", {}):
		for bew in u.bewegung[ort]:
			for l in u.bewegung[ort][bew]: namen.append(String(l[0]))
	namen += [String(u.get("fackel", {}).get("klang", "")), String(u.get("becken", {}).get("klang", ""))]
	_pruef("4.6 jeder Umweltklang hat Aufnahmen", namen.all(func(n): return k.liste.get("sfx", []).has(n + "_1")), str(namen))
	var tafel: Dictionary = u.get("bewegung", {}).get("TAVERN", {})
	_pruef("4.6 Becher zum Trinken in der Schenke", KlangS.leute_laute(tafel, "Ruhe_Trinken").map(func(l): return l[0]) == ["cup"]
		and KlangS.leute_laute(tafel, "Gesten").is_empty() and u.get("bewegung", {}).get("OUTSIDE", {}).is_empty())
	var kf := {"kacheln": {".": {"name": "CAVE_FLOOR"}, "#": {"name": "CAVE_WALL"}, "t": {"name": "TORCH"}, "~": {"name": "WATER"}}, "daten": {"art": "CAVE"},
		"breite": 7, "hoehe": 3, "zeilen": ["t.#...~", "..#....", "......."]}
	var hk := _Probekarte.new(kf)
	# Fackel oben links in der Wand: unten um die Wand herum (schräg nie an der Wand vorbei) 5 Schritte bis (1,1) vor der Fackel, dann einer dazu
	var fw = KlangS.feuer_weit(hk, Vector2i(3, 0), ["TORCH"], 6.0, true)
	_pruef("4.6 Fackel um die Wand", fw != null and is_equal_approx(float(fw), 6.0), str(fw))
	_pruef("4.6 Fackel zu weit", KlangS.feuer_weit(hk, Vector2i(6, 2), ["TORCH"], 4.0, true) == null)
	_pruef("4.6 Fackel nur als Wand", KlangS.feuer_weit(hk, Vector2i(3, 0), ["TORCH"]) == null)
	_pruef("4.6 Feuer wie vorher", KlangS.feuer_weit(hk, Vector2i(3, 0)) == null)
	_pruef("4.6 Tropfen vom nächsten Wasser", KlangS.becken_naechst(hk, Vector2i(5, 2), "WATER") == Vector2i(6, 0)
		and KlangS.becken_naechst(hk, Vector2i(0, 0), "LAVA") == null)
	# Klang zur Bewegung im Lauf: eine Person beginnt zu trinken, der Becher klingt nach der Zeit der Tafel, ein zweites Mal nicht
	var welt := Node3D.new()
	root.add_child(welt)
	var held := Node3D.new()
	welt.add_child(held)
	var borin := _Probeperson.new()
	welt.add_child(borin)
	borin.position = Vector3(1.0, 0.0, 0.0)
	var held_alt = k._held
	var ort_alt: String = k.ortsart
	k._held = held
	k.ortsart = "TAVERN"
	k._leute.clear()
	k._leute_suche = 0.0
	k._leute_klang(100.0, 1.0)
	borin.pause = "Ruhe_Trinken"
	var vorher: int = k.protokoll.filter(func(e): return String(e.was).begins_with("cup")).size()
	k._leute_klang(100.0, 1.0)
	k._leute_klang(100.0, 1.0)
	var nach := float(tafel["Ruhe_Trinken"][0][3])
	await create_timer(nach + 0.3).timeout
	var becher: int = k.protokoll.filter(func(e): return String(e.was).begins_with("cup")).size() - vorher
	borin.pause = "Stehen"
	k._leute_klang(100.0, 1.0)
	borin.visible = false
	borin.pause = "Ruhe_Trinken"
	k._leute_klang(100.0, 1.0)
	await create_timer(nach + 0.3).timeout
	var unsichtbar: int = k.protokoll.filter(func(e): return String(e.was).begins_with("cup")).size() - vorher - becher
	_pruef("4.6 Becher einmal je Trinken, nur sichtbar", becher == 1 and unsichtbar == 0, "%d %d" % [becher, unsichtbar])
	k._held = held_alt
	k.ortsart = ort_alt
	k._leute.clear()
	welt.queue_free()


func _tageszeit_46(k) -> void:
	var tafel: Dictionary = k.tageszeit
	_pruef("4.6 Tafel geladen", tafel.has("VILLAGE") and tafel.has("FOREST"))
	var alle: Array = k.liste.get("music", [])
	var fehlt := []
	for n in alle:
		var sz := "VILLAGE" if String(n).begins_with("dorf_") else ("FOREST" if String(n).begins_with("wald_") else "")
		if sz != "" and not n in tafel[sz]["tag"] and not n in tafel[sz]["nacht"]:
			fehlt.append(n)
	_pruef("4.6 jedes Dorf- und Waldstück in der Tafel", fehlt.is_empty(), str(fehlt))
	var genannt := []
	for sz in ["VILLAGE", "FOREST"]:
		for z in ["tag", "nacht"]:
			genannt.append_array(tafel[sz][z])
	var ohne := genannt.filter(func(n): return not n in alle)
	_pruef("4.6 jedes Stück der Tafel vorhanden", ohne.is_empty(), str(ohne))
	var karten = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	var ablauf: Dictionary = karten.get("tagesablauf", {})
	for fall in [["VILLAGE", false, 9 * 60, 7, "dorf_market_day"], ["VILLAGE", false, 15 * 60, 6, ""], ["VILLAGE", true, 23 * 60, 4, ""],
			["FOREST", false, 12 * 60, 8, ""], ["FOREST", true, 23 * 60, 4, ""]]:
		var l: Array = KlangS.tageszeit_auswahl(fall[0], k._stuecke_alle(fall[0]), fall[1], fall[2], tafel, ablauf)
		var soll: Array = tafel[fall[0]]["nacht" if fall[1] else "tag"]
		var gut: bool = l.size() == fall[3] and l.all(func(n): return n in soll) and (fall[4] == "" or fall[4] in l)
		_pruef("4.6 %s %s %d Uhr" % [fall[0], "Nacht" if fall[1] else "Tag", fall[2] / 60], gut, ", ".join(l))
	_pruef("4.6 Market Day nicht nach dem Markt", not "dorf_market_day" in KlangS.tageszeit_auswahl("VILLAGE", k._stuecke_alle("VILLAGE"), false, 13 * 60, tafel, ablauf))
	_pruef("4.6 Höhle ohne Tageszeit", k._stuecke("CAVE").size() == 8 and "hoehle_moongate" in k._stuecke("CAVE"), str(k._stuecke("CAVE").size()))


## 517: im Tiefen Wald nachts Grillen und von einer Seite ein ferner Wolf, am Tag dort nichts als Wind; im Wald nachts auch die Eule,
## am Tag Vögel (WildSound.kt); die Uhr des Orts läuft hier ohne Warten (_ortsklang je 100 ms wie WorldScreen.kt)
func _wald_517(k) -> void:
	var sp := Node3D.new()
	var skript := GDScript.new()
	skript.source_code = "extends Node3D\nvar licht\n"
	skript.reload()
	sp.set_script(skript)
	var lk := Node.new()
	var lskript := GDScript.new()
	lskript.source_code = "extends Node\nvar nacht := 1.0\n"
	lskript.reload()
	lk.set_script(lskript)
	sp.set("licht", lk)
	var held := Node3D.new()
	sp.add_child(held)
	root.add_child(sp)
	k.spiele_szene("FOREST")
	# fester Zufall (wie oben z.seed, unten 1750): die Eule kommt je Laut nur jedes dritte Mal (klang.gd leben); mit freiem Zufall blieb
	# sie selten drei Minuten lang aus, und „forest nachts“ war ohne Fehler im Spiel rot (Mainz 24.12., einmal in 128 Läufen)
	k._zufall.seed = 517
	for fall in [["deep_forest", 1.0], ["deep_forest", 0.0], ["forest", 1.0], ["forest", 0.0]]:
		var karte := _Probekarte.new({"kacheln": {".": {"name": "GRASS"}}, "daten": {"art": "FOREST"}, "breite": 3, "hoehe": 3, "zeilen": ["...", "...", "..."]})
		karte.id = fall[0]
		lk.set("nacht", fall[1])
		k._karte = null
		k.ort(karte, held)
		var gehoert := {}
		var fern := 0
		var fern_seite := 0.0
		for i in 1800:     # 3 Minuten
			k._ortsklang(100.0)
			for pl in k._effekte:
				if pl.playing and pl.stream != null:
					gehoert[String(pl.stream.resource_path).get_file().get_slice("_", 0)] = true
			if k._fern.playing and k._fern.stream != null and k._fern.get_playback_position() < 0.15:
				fern += 1
				fern_seite = (AudioServer.get_bus_effect(AudioServer.get_bus_index("Fern"), 0) as AudioEffectPanner).pan
			for pl in k._effekte + [k._fern]:
				pl.stop()
		var g := gehoert.keys()
		g.sort()
		var soll: bool
		match fall:
			["deep_forest", 1.0]:
				soll = g == ["cricket"] and fern >= 1 and absf(fern_seite) >= 0.28
			["deep_forest", 0.0]:
				soll = g.is_empty() and fern >= 1     # am Tag halb so oft, in 3 Minuten mindestens einmal (2–5 Minuten Pause, das erste nach 8–20 s)
			["forest", 1.0]:
				soll = g == ["cricket", "owl"] and fern == 0
			_:
				soll = g == ["bird"] and fern == 0
		_pruef("517 %s %s" % [fall[0], "nachts" if fall[1] > 0.5 else "am Tag"], soll, "%s, fern %d (Seite %.2f)" % [g, fern, fern_seite])
	sp.queue_free()


## 1750 (D3a, Chef 20.11., 14:11): im Kampf der Ortsklang der Kartenstelle halb so laut (−6 dB), Vögel und Eule still, im Menü alles
## still, nach dem Kampf weich zurück; über alle Ortsarten (OUTSIDE, CAVE, HALL, TAVERN, ROOM), Tag und Nacht. Je Fall 40 s Karte,
## 30 s Kampf (der nächste Laut gleich bei Kampfbeginn); gemessen werden die Pegel der Schleifen und der letzte Einzellaut je Art
func _kampf_1750(k) -> void:
	_pruef("1750 Faktor", KlangS.ort_faktor("KARTE", "bird") == 1.0 and KlangS.ort_faktor("KAMPF", "wind") == 0.5
		and KlangS.ort_faktor("KAMPF", "bird") == 0.0 and KlangS.ort_faktor("KAMPF", "owl") == 0.0 and KlangS.ort_faktor("STILL", "wind") == 0.0)
	var sp := Node3D.new()
	var skript := GDScript.new()
	skript.source_code = "extends Node3D\nvar licht\n"
	skript.reload()
	sp.set_script(skript)
	var lk := Node.new()
	var lskript := GDScript.new()
	lskript.source_code = "extends Node\nvar nacht := 0.0\n"
	lskript.reload()
	lk.set_script(lskript)
	sp.set("licht", lk)
	var held := Node3D.new()
	sp.add_child(held)
	root.add_child(sp)
	var arten := {}
	for fall in [["FOREST", "forest"], ["FOREST", "deep_forest"], ["TOWN", "village"], ["CAVE", "cave"], ["INTERIOR", "temple"], ["INTERIOR", "inn"], ["INTERIOR", "smithy"]]:
		for nacht in [0.0, 1.0]:
			var feuer := "f" if fall[0] == "INTERIOR" else "c"
			var karte := _Probekarte.new({"kacheln": {".": {"name": "GRASS"}, "~": {"name": "WATER"}, "c": {"name": "CAMPFIRE"}, "f": {"name": "HEARTH"}},
				"daten": {"art": fall[0]}, "breite": 12, "hoehe": 3, "zeilen": ["~." + feuer + ".........", "~...........", "~..........."]})
			karte.id = fall[1]
			lk.set("nacht", nacht)
			held.position = Vector3(2.5 * 1.16, 0, 1.5 * 1.16)     # Kachel (2, 1): Feuer 1 Kachel, Fluss 2 Kacheln
			k._karte = null
			k._fluss.clear()     # 517 hat dieselben Kartennamen ohne Wasser
			k.ort(karte, held)
			k._zufall.seed = 1750
			k._fern_ms = 1000.0     # der ferne Laut auch auf der Karte in der kurzen Probe
			k.szene = KlangS.szene_von(fall[0])
			arten[k.ortsart] = true
			var karte_m := _hoere_1750(k, 400)
			k.szene = "BATTLE"
			k._leben_ms = k._ort_ms     # der nächste kleine und ferne Laut gleich im Kampf
			k._fern_ms = k._ort_ms
			k._ereignis_ms = k._ort_ms
			held.position = Vector3(11.5 * 1.16, 0, 1.5 * 1.16)     # im Kampf zählt die Kachel bei Kampfbeginn
			var kampf_m := _hoere_1750(k, 300)
			var tag := "%s %s %s" % [k.ortsart, fall[1], "nachts" if nacht > 0.5 else "am Tag"]
			var gut: bool = not kampf_m.l.is_empty() or not karte_m.l.is_empty()
			var zeilen := []
			for s in karte_m.l:
				var a: float = karte_m.l[s]
				var b: float = kampf_m.l.get(s, 0.0)
				gut = gut and a > 0.0 and absf(b - a * 0.5) < 0.001
				zeilen.append("%s %.3f→%.3f" % [s, a, b])
			for id in karte_m.e:
				var a: float = karte_m.e[id]
				var b: float = kampf_m.e.get(id, 0.0)
				if id in ["bird", "owl"]:
					gut = gut and b == 0.0
				elif id in ["wolf", "rumble"]:     # fern_pegel: zufällig 0,22/0,3 bis +0,1, im Kampf halb
					gut = gut and b > 0.0 and b <= (0.32 if id == "wolf" else 0.4) * 0.5 + 0.001
				else:
					gut = gut and absf(b - a * 0.5) < 0.001
				zeilen.append("%s %.3f→%.3f" % [id, a, b])
			gut = gut and not kampf_m.e.has("bird") and not kampf_m.e.has("owl") and kampf_m.e.keys().all(func(id): return karte_m.e.has(id))
			_pruef("1750 Karte→Kampf " + tag, gut, ", ".join(zeilen))
			# Menü: alles still; nach dem Kampf weich zurück, nie ein Sprung
			get_tree_paused(true)
			var menue := _hoere_1750(k, 30)
			get_tree_paused(false)
			k.szene = ""
			held.position = Vector3(2.5 * 1.16, 0, 1.5 * 1.16)
			var stumm: bool = menue.l.values().all(func(v): return v == 0.0) and menue.e.is_empty()
			k._ortsklang(100.0)
			var weich: bool = k._schleifen.keys().all(func(s): return float(k._schleifen[s].v) < float(karte_m.l.get(s, 1.0)) - 0.001)
			var zurueck := _hoere_1750(k, 30)
			var wieder: bool = karte_m.l.keys().all(func(s): return absf(float(zurueck.l.get(s, 0.0)) - float(karte_m.l[s])) < 0.001)
			_pruef("1750 Menü still, dann weich zurück " + tag, stumm and weich and wieder, "%s, %s" % [menue, zurueck.l])
	_pruef("1750 alle Ortsarten", arten.keys().size() == 5, str(arten.keys()))
	sp.queue_free()


func get_tree_paused(an: bool) -> void:
	paused = an


## [n] Takte zu 100 ms: Pegel jeder Schleife am Ende („l“) und der Pegel des letzten Einzellauts je Art („e“, ohne Nummer der Aufnahme)
func _hoere_1750(k, n: int) -> Dictionary:
	var e := {}
	for i in n:
		k._ortsklang(100.0)
		for pl in k._effekte + [k._fern]:
			if pl.playing and pl.stream != null:
				var id := String(pl.stream.resource_path).get_file().get_basename()
				id = id.substr(0, id.rfind("_"))
				id = id.get_slice("_", 0)
				e[id] = db_to_linear(pl.volume_db)     # der letzte, nach dem Einblenden des Feuers
			pl.stop()
	var l := {}
	for s in ["bett", "feuer", "fluss"]:
		l[s] = float(k._schleifen[s].v) if k._schleifen.has(s) else 0.0
	var aus := {}
	for s in l:
		if l[s] > 0.0 or n <= 30:
			aus[s] = l[s]
	return {"l": aus, "e": e}


## Eine kleine Karte wie skripte/karte.gd (zeichen, kacheln, daten, breite, hoehe, flaggen) für feuer_weit
class _Probekarte:
	var kacheln: Dictionary
	var daten: Dictionary
	var breite: int
	var hoehe: int
	var zeilen: Array
	var id := "probe"
	var flaggen := {}     # wie karte.gd: ohne Merker brennt keine Wandfackel

	func _init(d: Dictionary) -> void:
		kacheln = d.kacheln
		daten = d.daten
		breite = d.breite
		hoehe = d.hoehe
		zeilen = d.zeilen

	func zeichen(t: Vector2i) -> String:
		return String(zeilen[t.y][t.x])

	func pos_kachel(p: Vector3) -> Vector2i:
		return Vector2i(clampi(floori(p.x / 1.16), 0, breite - 1), clampi(floori(p.z / 1.16), 0, hoehe - 1))

	# wie skripte/karte.gd (4.6 Becken: laut_bei an der Wasserkachel)
	func kachel_pos(t: Vector2i) -> Vector3:
		return Vector3((t.x + 0.5) * 1.16, 0.0, (t.y + 0.5) * 1.16)



## 4.6: eine Person wie skripte/leute.gd (daten.aussehen, pause) für _leute_klang
class _Probeperson extends Node3D:
	var daten := {"aussehen": "dwarf"}
	var pause := "Stehen"


## Ein Dorftier wie skripte/leute.gd (daten.tier, pause, kachel, ziel, nah_am_held) für _tierlaute
class _Probetier extends Node3D:
	var daten := {"tier": "ziege"}
	var pause := "Stehen"
	var kachel := Vector2i(2, 0)
	var ziel := Vector2i(-1, -1)
	var nah := false

	func nah_am_held(_t: Vector2i) -> bool:
		return nah


## [n] Schritte der Tierlaute zu 100 ms; gibt die dabei gestarteten Laute als [Datei, Pegel] in ihrer Folge. Gelesen wird nach jedem
## Schritt aus dem Ring der Effektspieler: über ein ganzes Fenster gelesen, sah der Test bei genau so vielen Lauten, wie der Ring
## Spieler hat, nichts (Zeiger wieder am Anfang; Mainz 24.12., in 80 Läufen dreimal „knurrt nachts: []“)
func _hund_schritte(k, n: int) -> Array:
	var aus: Array = []
	for _i in n:
		var idx: int = k._naechster
		k._tierlaute(100.0)
		while idx != k._naechster:
			var p = k._effekte[idx]
			idx = (idx + 1) % k._effekte.size()
			if p.stream:
				aus.append([String(p.stream.resource_path).get_file(), db_to_linear(p.volume_db)])
	return aus


func _hund_23(k) -> void:
	# 23 (Chef-Urteil 24.12.): Bellen als Ruf & bei Annäherung, Hecheln leise (26,2 dB unter Nah-Bellen),
	# Winseln selten, Knurren nur nachts oder wenn Held im Hörbereich rennt (kein Schnüffeln).
	var welt := Node3D.new()
	var wsp := GDScript.new()
	wsp.source_code = "extends Node3D\nvar licht\n"
	wsp.reload()
	welt.set_script(wsp)
	var lk := Node.new()
	var lsk := GDScript.new()
	lsk.source_code = "extends Node\nvar nacht := 0.0\n"
	lsk.reload()
	lk.set_script(lsk)
	welt.set("licht", lk)
	root.add_child(welt)
	var held := Node3D.new()
	var hsk := GDScript.new()
	hsk.source_code = "extends Node3D\nvar anim: AnimationPlayer\n"
	hsk.reload()
	held.set_script(hsk)
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for nm in ["Stehen", "Rennen"]:
		var an := Animation.new()
		an.length = 1.0
		lib.add_animation(nm, an)
	ap.add_animation_library("", lib)
	held.add_child(ap)
	held.set("anim", ap)
	ap.play("Stehen")
	welt.add_child(held)
	var hund := _Probetier.new()
	hund.daten = {"tier": "hund"}
	hund.pause = "Stehen"
	hund.position = Vector3(2.32, 0, 0)
	welt.add_child(hund)
	var held_alt = k._held
	k._held = held
	k._tiere.clear()
	k._tiere_suche = 0.0
	k.protokoll.clear()
	k._tierlaute(100.0)
	# Stehen am Tag -> Hecheln (dog_pant), kein Knurren
	var tag: Array = _hund_schritte(k, 120)
	var tag_laute: Array = tag.map(func(l): return l[0])
	var hechel_pegel := 0.0
	for l in tag:
		if String(l[0]).begins_with("dog_pant"):
			hechel_pegel = float(l[1])
	_pruef("23 Hund Stehen am Tag hechelt ohne Knurren",
		tag_laute.any(func(f): return f.begins_with("dog_pant")) and not tag_laute.any(func(f): return f.begins_with("dog_growl")),
		str(tag_laute))
	# Held geht nah -> Bellen (dog_bark) lauter als Hecheln; fällt der seltene Ruf (leiser) in denselben Schritt, zählt das lauteste
	# Bellen: das bei Annäherung (ohne es bliebe nur der Ruf, und die Prüfung wäre rot)
	hund.nah = true
	var nah: Array = _hund_schritte(k, 1)
	var nah_laute: Array = nah.map(func(l): return l[0])
	var nah_pegel := 0.0
	for l in nah:
		if String(l[0]).begins_with("dog_bark"):
			nah_pegel = maxf(nah_pegel, float(l[1]))
	_pruef("23 Hund bellt nah und Hecheln deutlich leiser",
		nah_laute.has("dog_bark_1.ogg") and hechel_pegel > 0.0 and nah_pegel > hechel_pegel * 3.0,
		"hechel=%.3f bark=%.3f %s" % [hechel_pegel, nah_pegel, nah_laute])
	# Held rennt am Tag -> Knurren (dog_growl)
	ap.play("Rennen")
	ap.advance(0.0)
	var renn_laute: Array = _hund_schritte(k, 1).map(func(l): return l[0])
	_pruef("23 Hund knurrt wenn Held rennt", renn_laute.has("dog_growl_1.ogg"), str(renn_laute))
	# Nacht -> Knurren (dog_growl) auch wenn Held steht
	ap.play("Stehen")
	ap.advance(0.0)
	lk.set("nacht", 1.0)
	var nacht_laute: Array = _hund_schritte(k, 300).map(func(l): return l[0])
	_pruef("23 Hund knurrt nachts", nacht_laute.has("dog_growl_1.ogg"), str(nacht_laute))
	k._held = held_alt
	k._tiere.clear()
	welt.queue_free()
