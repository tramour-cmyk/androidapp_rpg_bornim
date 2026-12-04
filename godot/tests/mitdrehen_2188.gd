# 2188.4 (Sokrates 04.12., 06:46 in Vertretung, 2188.4 A: „erst Mitdrehen wartender Gegner“; Frage Erna 03.12., 23:54 (b): GRIMM wolf1
# steht 9 s mit 162° Rücken zum Helden, der um ihn herumging; F7, Entscheid 03.12., 12:35: Rücken nie über 90° zum nächsten Helden
# außer Flucht): die Regel liegt in der Ebene. Nach jedem Schritt des Kampfs (mars.proceed) steht kein Gegner, der noch im Kampf ist,
# mit dem Blick der Ebene mehr als ruecken_max_grad (werte.json) neben der Richtung zu seinem Ziel (Ansage), ohne Ziel zum nächsten
# Helden (Ziel vor nächstem Helden: dreh_1072 GRIMM, Chef 29.11., 13:40). Alle Probekämpfe (Probe.FOES) mit Held und
# Söldner (Autopilot), je SEEDS Seeds, ohne Bild (wie rudel_anlauf_2188). Ausgenommen, wer zuletzt ausgewichen ist (Meldung „weicht“
# mit Schritten, bis zu seinem nächsten eigenen Weg): er behält den Blick zum Angreifer (Sokrates 04.12., 07:23 zu 2188.4-Ü64 (a)).
# Gegenprobe: MITDREHEN_GEGENPROBE=1 schaltet das Mitdrehen der Ebene aus (Regel gebrochen), der Test muss rot sein.
# Run: godot --headless --path godot -s res://tests/mitdrehen_2188.gd   (Exit 0 = gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Probe = preload("res://kampf/probe.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")
const SEEDS := 5


func _initialize() -> void:
	var tables: Dictionary = Tabellen.lade()
	var skills := {}
	for s in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m in tables.monsters:
		monsters[m.id] = m
	var proben := 0
	var falsch := 0
	var kaempfe_falsch := {}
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
			m.start()
			var n := 0
			var ausgewichen := {}
			while m.outcome == "ONGOING" and n < 200:
				if m.ebene != null and OS.get_environment("MITDREHEN_GEGENPROBE") == "1":
					m.ebene.mitdrehen_an = false
				var text := ""
				for e: Dictionary in m.proceed():
					text = String(e.get("text", text))
					for id in e.get("wege", {}):
						ausgewichen.erase(id)
					var wk: Dictionary = e.get("weicht", {})
					for id in wk:
						if not (wk[id] as Array).is_empty():
							ausgewichen[id] = true
				n += 1
				if m.ebene == null or m.outcome != "ONGOING":
					continue
				var helden: Array = m.all.filter(func(x) -> bool: return x.side == "PARTY" and x.standing())
				if helden.is_empty():
					continue
				for x in m.all:
					if x.side != "FOES" or not x.standing() or not m.ebene.blicke.has(x.id) or ausgewichen.has(x.id):
						continue
					var p := Arena.punkt(m, x)
					helden.sort_custom(func(a, b) -> bool: return Arena.punkt(m, a).distance_to(p) < Arena.punkt(m, b).distance_to(p))
					var gegen = helden[0]
					var z = m.find(String(m.arena_ziel.get(x.id, "")))
					if z != null and z.side == "PARTY" and z.standing():
						gegen = z     # das Ziel der Ansage geht vor (F7 „Er schaut zu seinem Ziel“; dreh_1072, Chef 29.11., 13:40)
					var zum := (Arena.punkt(m, gegen) - p).angle()
					var d := absf(rad_to_deg(angle_difference(float(m.ebene.blicke[x.id]), zum)))
					proben += 1
					if d > float(Arena.w()["ruecken_max_grad"]) + 0.5:
						falsch += 1
						kaempfe_falsch["%s %d" % [foe, sd]] = true
						if falsch <= 15:
							print("FALSCH %s Seed %d Schritt %d: %s steht %.0f° neben %s (%s)" % [foe, sd, n, x.id, d, gegen.id, text.left(40)])
	print("MITDREHEN2188 %d Kämpfe, %d Proben, %d falsch in %d Kämpfen" % [Probe.FOES.size() * SEEDS, proben, falsch, kaempfe_falsch.size()])
	quit(1 if falsch > 0 or proben == 0 else 0)
