extends SceneTree
# 1694 D (Chef 29.11., 17:40, Telegram 5174: feste Faust je Griffart, Waffe am festen Haltepunkt; Probe Langschwert Stufe 5 und 11,
# Großaxt Stufe 1): jeder Held-Körper (Tracht je Geschlecht mal Volk, wie Halt.KORREKTUR) mit der Waffe wie im Spiel (HeldFigur.bewaffne,
# Tragen) in „Stehen“ und „Gehen_<gang>“; gemessen am gezeichneten Netz in der Endpose (NetzMess.griff im Signal skeleton_updated):
# Handfläche und jedes Glied zum Griff (cm, negativ: im Holz), Umschlingung; gut nach NetzMess.griff_gut. Großaxt: beide Hände.
#   xvfb-run -a godot --rendering-driver opengl3 --path . --resolution 540x1170 -s res://tests/faust_1694.gd   (Exit 1 bei Fehler; NUR=<Körper>)
# 1694 Teil 2 (Auftrag 30.11., 19:32): alle Arten und Formen aus daten/waffen/staffel.json (Form ab ihrer Stufe, COMMON); ERSTE=1 nur
# die erste Form je Art; WAFFE=<art><stufe> eine
func _waffen() -> Array:
	var aus := []
	var w: Dictionary = Staffel.daten().get("waffen", {})
	for a in w:
		for i in (w[a] as Array).size():
			if OS.get_environment("ERSTE") != "" and i > 0: break
			aus.append([String(a), int(w[a][i]["ab"]), "COMMON", String(w[a][i]["datei"])])
	return aus
const VOELKER := ["HUMAN", "DWARF", "ELF", "HALFLING", "HALF_ORC"]

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var faelle := 0; var fehler := 0
	var je_art := {}   # Art -> [Fälle, gut]
	var WAFFEN := _waffen()
	var trachten: Array = HeldFigur.lade_info().get("trachten", {}).keys()
	for tr in trachten:
		var t := String(tr)
		var vo := "HUMAN"
		for v in VOELKER: if t.begins_with(v + "_"): vo = v
		if not FileAccess.file_exists("res://daten/held_%s.bin" % t): continue
		var name := t
		if true:
			var nur := OS.get_environment("NUR")   # „=WACHE_M“: genau dieser Körper
			if nur != "" and not (name == nur.substr(1) if nur.begins_with("=") else name.contains(nur)): continue
			for wf in WAFFEN:
				if OS.get_environment("WAFFE") != "" and "%s%d" % [wf[0], wf[1]] != OS.get_environment("WAFFE"): continue
				var m := HeldFigur.baue({"klasse": "", "modell": t, "aussehen": {"geschlecht": t.right(1).to_lower()}, "volk": vo}, [])
				if m == null: continue
				root.add_child(m)
				var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
				var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
				var g := {"uid": 1, "base": wf[0], "rarity": wf[2], "ilvl": wf[1], "guete": 0, "rolls": [], "unique": null, "name_seed": 1}
				HeldFigur.bewaffne(m, sk, {"MAIN_HAND": g})
				var tg: Tragen = null
				for c in sk.get_children(): if c is Tragen and c.gang != "schildarm": tg = c
				if tg == null or ap == null:
					print("FAUST1694 FEHLER %s %s %d: nicht in der Hand" % [name, wf[0], wf[1]]); fehler += 1; m.free(); continue
				if OS.get_environment("KINDER") != "": print("KINDER ", sk.get_children().map(func(c): return "%s:%s" % [c.name, c.get_class()]))
				var seiten := ["r", "l"] if tg.gang == "axt" else [tg.seite]
				for bew in ["Stehen", ("Gehen_" + tg.gang) if tg.gang != "" else "Gehen"]:
					if not ap.has_animation(bew) or (OS.get_environment("BEW") != "" and bew != OS.get_environment("BEW")): continue
					ap.speed_scale = 1.0
					ap.play(bew, 0.0)
					for f in 10: await process_frame
					# STILL=<Anteil>: Bewegung an dieser Stelle angehalten (1694 Teil 2: im Signal skeleton_updated zeigt das gebackene Netz die
					# Pose des vorigen Aufrufs, die Waffe die jetzige; in Bewegung misst das den Versatz eines Bilds mit, nicht den Griff)
					if OS.get_environment("STILL") != "":
						ap.seek(ap.current_animation_length * float(OS.get_environment("STILL")), true); ap.speed_scale = 0.0
						for f in 3: await process_frame
					for s in seiten:
						var werte := []
						var cb := func(): werte.append(NetzMess.griff(sk, s, tg.waffe, tg.halt))
						sk.skeleton_updated.connect(cb)
						for f in 6: await process_frame
						sk.skeleton_updated.disconnect(cb)
						var gl := werte.filter(func(e): return e.ecken > 0 and not e.has("leer"))
						faelle += 1
						if not je_art.has(wf[0]): je_art[wf[0]] = [0, 0]
						je_art[wf[0]][0] += 1
						if gl.is_empty():
							print("FAUST1694 FEHLER %s %s %d %s %s: nicht in der Hand (kein Netz am Griff)" % [name, wf[0], wf[1], bew, s]); fehler += 1; continue
						var w: Dictionary = NetzMess.median(gl)
						var gut := NetzMess.griff_gut(w)
						var gf := NetzMess.glieder_fehler(w)
						print("FAUST1694 %s %s %-10s %d %-15s %s Griff %.1f cm (Faust %.1f), Handfläche %.1f, Umschlingung %d°, Glieder min %.1f, Kuppen %.1f%s%s" % [
							"gut   " if gut else "FEHLER", name, wf[0], wf[1], bew, s, 2.0 * float(w.radius), 200.0 * tg.griff_halb(sk, s), w.kontakt, int(w.umschl), w.tief, w.kuppe,
							("; " + ", ".join(gf)) if not gf.is_empty() else "", "" if gut else ""])
						if not gut: fehler += 1
						else: je_art[wf[0]][1] += 1
				m.queue_free()
				await process_frame
	for a in je_art: print("FAUST1694 ART %-12s %3d Fälle, %3d gut, %3d Fehler" % [a, je_art[a][0], je_art[a][1], je_art[a][0] - je_art[a][1]])
	print("FAUST1694 %d Fälle, %d Fehler" % [faelle, fehler])
	quit(1 if fehler > 0 or faelle == 0 else 0)
