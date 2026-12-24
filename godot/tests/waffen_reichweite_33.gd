# Auftrag 33: Erreichbarkeit aller Nahwaffen × aller Gegner (und umgekehrt Gegner → Held) prüfen,
# insbesondere Stab (quarterstaff / Klosterschüler, Schmiedelehrling) gegen Skelett & Wiedergänger.
# Aufruf: godot --headless --path godot -s res://tests/waffen_reichweite_33.gd (Exit 0 = alle Paare erreichbar)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")

const WAFFEN := ["", "dagger", "shortsword", "scimitar", "handaxe", "mace", "spear", "quarterstaff", "rapier",
	"longsword", "battleaxe", "morningstar", "warhammer", "wand", "greatsword", "greataxe", "maul", "halberd", "staff"]
const ZWEIHAENDIG := ["quarterstaff", "spear", "greatsword", "greataxe", "maul", "halberd", "staff"]


func _initialize() -> void:
	var tab: Dictionary = Tabellen.lade()
	var skills: Dictionary = {}
	for s: Dictionary in (tab["skills"] as Array):
		skills[s["id"]] = s
	var fehler := 0
	var held_paare := 0
	var gegner_paare := 0
	for wid: String in WAFFEN:
		var h_sheet: Dictionary = ((tab["probe"] as Dictionary)["FIGHTER"]["hero"]["hero"] as Dictionary).duplicate(true)
		h_sheet["main"] = {"id": wid, "de": wid, "en": wid, "atk": 0, "dmg": [1, 6, 0], "ranged": false,
			"reach": wid == "halberd", "two": wid in ZWEIHAENDIG, "type": "BLUDGEONING"}
		h_sheet["second"] = null
		h_sheet["schild"] = ""
		for m: Dictionary in (tab["monsters"] as Array):
			var gid := String(m["id"])
			var max_nr := 3 if gid in ["skeleton", "zombie"] else 1
			for nr: int in range(1, max_nr + 1):
				var hf: Mars.Fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), h_sheet.duplicate(true), 50, null, skills)
				var gf: Mars.Fighter = Mars.monster_fighter("foe1", Vector2i(Mars.FRONT, 0), m.duplicate(true), nr)
				var mars := Mars.new([hf], [gf], tab, Wuerfel.new(1), Wuerfel.new(2))
				mars.kerbe = true
				var e: Ebene = Ebene.new(1)
				e.mars = mars
				held_paare += 1
				var hr: Array = e.heran_felder(hf, gf, 3, 9)
				e._sync()
				var eh: Ebene.Figur = e.finde("hero")
				var eg: Ebene.Figur = e.finde("foe1")
				e.heranruecken(eh, eg, 27)
				var tr: bool = e.trifft(eh, Ebene.bester(eh), eg)
				var rh: bool = e._reicht_hier(eh, eg)
				if not bool(hr[1]) or not tr or not rh:
					fehler += 1
					print("FEHLER WAFFEN33 Held %s vs %s#%d: hr=%s trifft=%s reicht=%s dist=%.2f" % [
						wid if wid != "" else "FAUST", gid, nr, str(hr.slice(0, 2)), str(tr), str(rh), eh.p.distance_to(eg.p)])
				if not gf.ranged() and wid in ["longsword", "quarterstaff", "dagger", "halberd"]:
					gegner_paare += 1
					var hrg: Array = e.heran_felder(gf, hf, 3, 9)
					e._sync()
					eh = e.finde("hero")
					eg = e.finde("foe1")
					e.heranruecken(eg, eh, 27)
					var trg: bool = e.trifft(eg, Ebene.bester(eg), eh)
					var rhg: bool = e._reicht_hier(eg, eh)
					if not bool(hrg[1]) or not trg or not rhg:
						fehler += 1
						print("FEHLER WAFFEN33 Gegner %s#%d vs %s: hr=%s trifft=%s reicht=%s dist=%.2f" % [
							gid, nr, wid, str(hrg.slice(0, 2)), str(trg), str(rhg), eg.p.distance_to(eh.p)])
	# Live-Gegenprobe: Klosterschüler (CLERIC + quarterstaff) & Schmiedelehrling (FIGHTER + quarterstaff) schlagen Skelette
	var monsters: Dictionary = {}
	for m: Dictionary in (tab["monsters"] as Array):
		monsters[String(m["id"])] = m
	for cls: String in ["CLERIC", "FIGHTER"]:
		var h: Dictionary = ((tab["probe"] as Dictionary)[cls]["hero"]["hero"] as Dictionary).duplicate(true)
		h["main"] = {"id": "quarterstaff", "de": "Kampfstab", "en": "Quarterstaff", "atk": 0, "dmg": [1, 8, 0],
			"ranged": false, "reach": false, "two": true, "type": "BLUDGEONING"}
		h["schild"] = ""
		var hf: Mars.Fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), h, int((tab["probe"] as Dictionary)[cls]["hero"]["hp"]), null, skills)
		var foes: Array = Aufruf.gegner("SKELETONS", monsters, Wuerfel.new(7))
		var mars := Mars.new([hf], foes, tab, Wuerfel.new(7), Wuerfel.new(7))
		mars.kerbe = true
		var sta := {"schlaege": 0}
		mars.listener = func(ev: Dictionary) -> void:
			if str(ev.get("actor")) == "hero" and ev.get("roll") != null:
				sta["schlaege"] = int(sta["schlaege"]) + 1
		mars.start(func(_t: Variant, _i: Variant) -> String: return Mars.GOOD)
		var zuege := 0
		while mars.outcome == "ONGOING" and zuege < 8:
			zuege += 1
			var ts: Array = mars.targets(hf)
			if ts.is_empty():
				break
			mars.act(["attack", ts[0].id], func(_t: Variant, _i: Variant) -> String: return Mars.GOOD)
		if int(sta["schlaege"]) == 0:
			fehler += 1
			print("FEHLER WAFFEN33 %s+quarterstaff vs SKELETONS: 0 Schläge" % cls)
		else:
			print("  ok %s+quarterstaff vs SKELETONS: %d Schläge (%s)" % [cls, int(sta["schlaege"]), mars.outcome])
	print("WAFFEN33 Held-Paare=%d Gegner-Paare=%d Fehler=%d" % [held_paare, gegner_paare, fehler])
	quit(1 if fehler > 0 else 0)
