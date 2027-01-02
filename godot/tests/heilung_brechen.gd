# Regel 19 für die Heilung (Chef 28.12., 15:43, Daumen): verliert Grak nach „Kraft sammeln“ oder der
# Schamane nach dem Wundsegen taumeln_anteil seines Lebens, bleibt die Heilung aus und der Bericht sagt „Kraft sammeln vereitelt“;
# darunter heilt er; Hilfe rufen und der kleine Schlag brechen nie; der große Schlag bricht wie bisher.
# Dazu der Tipp je Ansage wortgleich aus docs/STORY-BRS-KAMPF.md: Grak heilt sich, der Schamane heilt oder stärkt einen anderen.
# Und der Name (Fund Testbuild 335): gebrochen wird, was angesagt war. „Netz werfen“, „Anspringen“, „Prankenhieb“ hießen im Bericht
# „Schwerer Hieb“. Gegen die Ansage gehalten, wie planen() sie stellt, über viele Runden je Gruppe.
# Und K1-150 (Kampfbericht des Chefs 02.01.: „Goblin-Schamane 2 heilt Goblin-Schamane 3: +0 Leben.“): ist beim Zug niemand mehr
# verletzt, heilt der Schamane nicht, sondern greift an; ein anderer Verletzter bekommt die Heilung wie bisher.
# Aufruf: godot --headless --path godot -s res://tests/heilung_brechen.gd
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Tips = preload("res://kampf/marstips.gd")
const X = preload("res://regeln/mars_texte.gd")
const LEBEN := 500

var fehler := 0
var tab: Dictionary = {}


func _initialize() -> void:
	_lauf.call_deferred()


func _ok(b: bool, was: String) -> void:
	if not b:
		fehler += 1
	print(("gut    " if b else "FEHLER ") + was)


func _kampf(gruppe: String) -> Mars:
	var skills := {}
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	var monsters := {}
	for mo: Dictionary in tab.monsters:
		monsters[mo.id] = mo
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	var hb: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
	var hf: Mars.Fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hb, LEBEN, hb.second, skills)
	hf.max_hp = LEBEN
	hf.hp = LEBEN
	Mars.test_kerbe = true
	var m := Mars.new([hf], Aufruf.gegner(gruppe, monsters, Wuerfel.new(3)), tab, Wuerfel.new(4), Wuerfel.new(5), 0, false, "NORMAL")
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.start(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	for g: Mars.Fighter in m.gk.gegner():
		g.max_hp = 100
		g.hp = 40
		g.gl.plan = {"gross": false, "art": "schlag", "zeigt_gross": false, "ziel": "hero"}
	return m


## [art] ansagen, [schaden] nehmen, Gegnerzug: [Leben des Geheilten vor und nach dem Zug, Art des Plans, Zeilen]
func _zug(gruppe: String, art: String, schaden: int, gross := false) -> Dictionary:
	var m := _kampf(gruppe)
	var g: Mars.Fighter = m.gk.gegner()[0]
	g.gl.plan = {"gross": gross, "art": art, "zeigt_gross": gross, "ziel": "hero"}
	g.gl.verlust_seit_ansage = 0
	m._log.clear()
	m._hurt(g, schaden, "hero", "x")
	var bruch: Array = m._log.map(func(e: Dictionary) -> String: return String(e.text))
	var plan := String(g.gl.plan.art)
	m._log.clear()
	m.gk.gegner_zug()
	return {"plan": plan, "bruch": bruch, "heilt": m._log.any(func(e: Dictionary) -> bool: return str(e.cue) in ["GATHER", "HEAL"]),
		"name": g.name(0), "zahl": m.all.size()}


func _sagt(r: Dictionary, was: String) -> bool:
	return X.MSG72_BROKEN.any(func(v: Array) -> bool: return String(v[0]).format([r.name, was]) in r.bruch)


## [gruppe] sagt an (planen), jeder brechbare Zug wird gebrochen: angesagte Namen -> [richtig, falsch]. Täuschungen (Regel 20) zeigen
## den großen Schlag nicht und zählen nicht mit
func _namen(gruppe: String, abstand := -1) -> Dictionary:
	var e := {}
	for saat in 60:
		var m := _kampf(gruppe)
		m.dice = Wuerfel.new(1000 + saat)
		for g: Mars.Fighter in m.gk.gegner():
			g.gl.kerben = 9
			if abstand >= 0:
				m.gk.stelle(g, abstand)
		m.gk.planen()
		for g: Mars.Fighter in m.gk.gegner():
			if g.gl.taeuscht or not m.intents.has(g.id):
				continue
			var was := String(m.intents[g.id][0].name[0])
			m._log.clear()
			if m.gk.brechen(g):
				var ok: bool = m._log.size() == 1 and _sagt({"name": g.name(0), "bruch": [String(m._log[0].text)]}, was)
				e[was] = [int(e.get(was, [0, 0])[0]) + int(ok), int(e.get(was, [0, 0])[1]) + int(not ok)]
	return e


## Drei Schamanen, [leben] je Schamane (0: fällt nach der Ansage), die in [heiler] haben den Wundsegen angesagt; ein Gegnerzug:
## [Heilungen „wer>wen“, Angriffe je Kennung, Zeilen mit +0]
func _wundsegen(leben: Array, heiler: Array) -> Dictionary:
	var m := _kampf("SHAMANS")
	var gs: Array = m.gk.gegner()
	for i in gs.size():
		gs[i].hp = int(leben[i]) if int(leben[i]) > 0 else 1
		gs[i].gl.chance = 1.0
		gs[i].gl.plan = {"gross": false, "art": "heilen" if i in heiler else "stab", "zeigt_gross": false, "ziel": "hero"}
	for i in gs.size():
		if int(leben[i]) == 0:
			m._hurt(gs[i], 1, "hero", "x")
	m._log.clear()
	m.gk.gegner_zug()
	var e := {"heilt": [], "greift": [], "leer": 0}
	for z: Dictionary in m._log:
		for i in gs.size():
			if z.actor != gs[i].id:
				continue
			if str(z.cue) == "HEAL":
				e.heilt.append("%d>%d" % [i, gs.map(func(g: Mars.Fighter) -> String: return g.id).find(z.target)])
				e.leer += int(String(z.text).contains("+0"))
			elif z.target == "hero" and z.roll != null:
				e.greift.append(i)
	return e


func _lauf() -> void:
	tab = Tabellen.lade()
	var grenze := roundi(100.0 * float(Brs.lade()["kerbe"]["taumeln_anteil"])) if (Brs.lade()["kerbe"] as Dictionary).has("taumeln_anteil") else 20
	for f: Array in [["GRAK", "sammeln", "Grak, Kraft sammeln"], ["SHAMANS", "heilen", "Schamane, Wundsegen"]]:
		var heil := _zug(f[0], f[1], grenze - 1)
		_ok(heil.plan == f[1] and heil.heilt and not _sagt(heil, "Kraft sammeln"), "%s: %d von 100 Leben genügen nicht, er heilt" % [f[2], grenze - 1])
		var bricht := _zug(f[0], f[1], grenze)
		_ok(bricht.plan == "gebrochen" and not bricht.heilt, "%s: %d von 100 brechen, die Heilung bleibt aus" % [f[2], grenze])
		_ok(_sagt(bricht, "Kraft sammeln"), "%s: Zeile „Kraft sammeln vereitelt“" % f[2])
	var tot := _wundsegen([100, 100, 0], [0])
	_ok(tot.heilt == [] and tot.leer == 0 and 0 in tot.greift, "Wundsegen, der Verletzte fällt vorher: keine Heilung, er greift an %s" % tot)
	var voll := _wundsegen([100, 100, 97], [0, 1])
	_ok(voll.heilt == ["0>2"] and voll.leer == 0 and 1 in voll.greift, "Wundsegen, ein anderer heilte ihn schon voll: der Zweite greift an %s" % voll)
	var anderer := _wundsegen([100, 90, 0], [0])
	_ok(anderer.heilt == ["0>1"] and anderer.leer == 0, "Wundsegen, ein anderer ist noch verletzt: der wird geheilt %s" % anderer)
	var ruf := _zug("GRAK", "rufen", grenze)
	_ok(ruf.plan == "rufen" and ruf.zahl == 3, "Hilfe rufen bricht nicht")
	_ok(_zug("GRAK", "schlag", grenze).plan == "schlag", "kleiner Schlag bricht nicht")
	var gross := _zug("GRAK", "schlag", grenze, true)
	_ok(gross.plan == "gebrochen" and _sagt(gross, "Schwerer Hieb"), "großer Schlag bricht wie bisher, Zeile „Schwerer Hieb vereitelt“")
	for f: Array in [["SPINNE", "Netz werfen", 1], ["WOLVES", "Anspringen", -1], ["KROGG", "Prankenhieb", -1], ["GRAK", "Schwerer Hieb", -1],
			["SHAMANS", "Kraft sammeln", -1], ["SCOUTS", "Anlegen", -1]]:
		var n := _namen(f[0], f[2])
		_ok(n.has(f[1]) and n.values().all(func(x: Array) -> bool: return x[1] == 0), "%s: Bericht nennt die Ansage (richtig, falsch) %s" % [f[0], n])
	var quelle := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/STORY-BRS-KAMPF.md"))
	var m := _kampf("GRAK")
	for f: Array in [["sammeln", "870.14.ansage.gather"], ["heilen", "1601.ansage.segen"], ["kraft", "870.14.ansage.gather.kraft"]]:
		var a: Dictionary = m.gk._absicht({"gross": false, "zeigt_gross": false, "art": f[0]})
		var tipp: Array = Tips.INTENTS.get(String(a.get("tipp", a.id)), ["", ""])
		var zeile := ""
		for z: String in quelle.split("\n"):
			if z.begins_with("- `[%s]`" % f[1]):
				zeile = z
		_ok(String(a.id) == "gather" and tipp[0] != "" and zeile.contains(" %s / EN: %s" % [tipp[0], tipp[1]]), "Tipp zu „%s“ == [%s]" % [f[0], f[1]])
	print("HEILUNGBRECHEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
