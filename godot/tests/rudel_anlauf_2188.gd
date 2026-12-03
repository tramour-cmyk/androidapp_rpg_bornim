# 2188.4 (Sokrates 03.12., 09:52 zu Ü10 (b); Ü8 (2): „das Rudel macht dem Angreifer Platz, nicht umgekehrt“; Ü12 10:42 Weg (1): das
# Rudel rückt in einem eigenen Zug davor, mars._foe_turn): kein Rudelrücken vor dem Anlauf des Angreifers. In jeder Meldung, in der ein Gegner mit Anlauf angreift (Schritt „angriff“ in seinem
# Weg), steht kein Weg eines anderen Gegners vor dem des Angreifers (mars.gd „wege“ in der Reihenfolge, in der die Ebene rechnet;
# kampfort.gd _vor_dem_zug: wer vorher ging, lässt den Angreifer warten). Alle Probekämpfe (Probe.FOES) mit Held und Söldner
# (Autopilot), je SEEDS Seeds, ohne Bild.
# Run: godot --headless --path godot -s res://tests/rudel_anlauf_2188.gd   (Exit 0 = gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Probe = preload("res://kampf/probe.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const SEEDS := 5


func _initialize() -> void:
	var tables: Dictionary = Tabellen.lade()
	var skills := {}
	for s in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m in tables.monsters:
		monsters[m.id] = m
	var anlaeufe := 0
	var mit_rudel := 0
	var falsch := 0
	for foe: String in Probe.FOES:
		for sd in range(1, SEEDS + 1):
			var dice = Wuerfel.new(sd + 1)
			var hs: Dictionary = tables.probe["FIGHTER"].hero
			var ms: Dictionary = tables.probe["CLERIC"].merc
			var party := [
				Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs.hero, int(hs.hp), hs.hero.second, skills),
				Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.FRONT, 1), ms.hero, int(ms.hp), ms.hero.second, skills),
			]
			var foes: Array = Aufruf.gegner(foe, monsters, dice)
			var m = Mars.new(party, foes, tables, dice, Wuerfel.new(7))
			for p in party:
				p.auto = true
			m.chosen = true
			var log: Array = m.start()
			var n := 0
			while m.outcome == "ONGOING" and n < 200:
				log += m.proceed()
				n += 1
			for e: Dictionary in log:
				var w: Dictionary = e.get("wege", {})
				var a: Variant = e.get("actor")
				if a == null or not w.has(a) or m.find(a) == null or m.find(a).side != "FOES":
					continue
				if not (w[a] as Array).any(func(st: Array) -> bool: return st[2] == "angriff"):
					continue
				anlaeufe += 1
				var vor := []
				var nach := 0
				var vorbei := false
				for id in w:
					if id == a:
						vorbei = true
					elif m.find(id) != null and m.find(id).side == "FOES":
						if vorbei:
							nach += 1
						else:
							vor.append(id)
				if nach > 0:
					mit_rudel += 1
				if not vor.is_empty():
					falsch += 1
					if falsch <= 10:
						print("FALSCH %s Seed %d: %s rückt vor dem Anlauf von %s (%s)" % [foe, sd, vor, a, String(e.get("text", "")).left(40)])
	print("RUDEL2188 %d Kämpfe, %d Anläufe, %d mit Rudelrücken danach, %d falsch" % [Probe.FOES.size() * SEEDS, anlaeufe, mit_rudel, falsch])
	quit(1 if falsch > 0 or anlaeufe == 0 else 0)
