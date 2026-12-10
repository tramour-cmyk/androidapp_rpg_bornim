extends SceneTree
# Größe beim Treffen (Chef 10.12., 07:38 und 16:36 „Mittel … aber das betrifft ja auch Zwerge“): nur Messung, kein Prüfwert.
# MARS-Kämpfe nach BRS ohne Bild wie brs_kampf_478 Teil 2 (Held allein, Stufe 1, Züge wie „Held Auto“), je Klasse, Volk und Gegner
# einmal ohne Größe (Wirkung 0) und einmal mit WIRKUNG (Vorgabe: arena.groesse.wirkung aus werte.json, sonst 10): Siegquote und
# Leben am Ende. Zeilen „GROESSE …“.
# Aufruf im Ordner godot: [WIRKUNG=10] [KAEMPFE=200] [KLASSEN=FIGHTER,…] [GEGNER=…] --headless -s res://tests/groesse_mess.gd

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Brs = preload("res://regeln/brs.gd")
const Arena = preload("res://regeln/arena.gd")
const VOELKER := ["HUMAN", "DWARF", "HALFLING"]


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	if Brs.lade().is_empty():
		print("GROESSE FALSCH daten/werte.json fehlt")
		quit(1)
		return
	var tables: Dictionary = Tabellen.lade()
	var skills := {}
	for s in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m in tables.monsters:
		monsters[m.id] = m
	var G: Dictionary = Arena.w()["groesse"]
	var w0 := float(G["wirkung"])
	var mit := float(_env("WIRKUNG", str(w0 if w0 != 0.0 else 10.0)))
	var n := int(_env("KAEMPFE", "200"))
	for cls: String in _env("KLASSEN", "FIGHTER,ROGUE,WIZARD,CLERIC").split(","):
		for foe: String in _env("GEGNER", "RATTE,RATS,BOARS,CENTIPEDES,FLEDERMAUS,SPINNE,LEECHES,SLUGS,WOLF2,GOBLINS,KOBOLDS,KROGG").split(","):
			for volk: String in VOELKER:
				var erg := []
				for wirkung: float in [0.0, mit]:
					G["wirkung"] = wirkung
					var siege := 0
					var leben := 0.0
					for k in n:
						var dice := Wuerfel.new(4780 + k)
						var foes: Array = Aufruf.gegner(foe, monsters, dice)
						var hs: Dictionary = (tables.probe[cls].hero.hero as Dictionary).duplicate(true)
						hs.level = 1
						hs.race = volk
						if hs.get("brs") is Dictionary:
							hs.brs.erase("volk")
						var party := [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs, int(tables.probe[cls].hero.hp), hs.second, skills)]
						var mars = Mars.new(party, foes, tables, dice, Wuerfel.new(77 + k))
						mars.brs_einrichten()
						mars.chosen = true
						var react := func(_t, _i) -> String: return Mars.NONE
						mars.start(react)
						var zuege := 0
						while mars.outcome == "ONGOING" and zuege < 200:
							zuege += 1
							mars.act(mars._auto_order(mars.current()), react)
						if k == 0 and wirkung == 0.0 and foe == "RATTE":
							print("GROESSE Volk %s gelesen als „%s“" % [volk, mars._volk(party[0])])
						if mars.outcome == "WON":
							siege += 1
							leben += float(party[0].hp) / party[0].max_hp
					erg.append([float(siege) / n, (100.0 * leben / siege) if siege > 0 else 0.0])
				G["wirkung"] = w0
				print("GROESSE %s %s gegen %s: Siegquote %.2f -> %.2f, Leben am Ende %.0f %% -> %.0f %%" % [cls, volk, foe, erg[0][0], erg[1][0], erg[0][1], erg[1][1]])
	quit(0)
