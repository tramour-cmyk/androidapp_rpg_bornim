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
	var faelle := 0; var fehler := 0; var daumen_f := 0
	var je_art := {}   # Art -> [Fälle, gut]
	var WAFFEN := _waffen()
	var trachten: Array = HeldFigur.lade_info().get("trachten", {}).keys()
	for tr in trachten:
		if OS.get_environment("WELT") == "0": break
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
					# 2182: die linke Hand zählt, wo die Bewegung beide Fäuste an den Schaft führt (Tragen.zwei_haende); in „Stehen“ hängt sie frei
					var seiten := ["r", "l"] if tg.gang == "axt" and tg.get("zwei_haende") != false else [tg.seite]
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
						var df := NetzMess.daumen_fehler(w)   # 2182 Fassung 2: Daumen gegen die Finger
						var gut := NetzMess.griff_gut(w) and df == ""
						var gf := NetzMess.glieder_fehler(w) + ([df] if df != "" else [])
						if df != "": daumen_f += 1
						print("FAUST1694 %s %s %-10s %d %-15s %s Griff %.1f cm (Faust %.1f), Handfläche %.1f, Umschlingung %d°, Glieder min %.1f, Kuppen %.1f%s%s" % [
							"gut   " if gut else "FEHLER", name, wf[0], wf[1], bew, s, 2.0 * float(w.radius), 200.0 * tg.griff_halb(sk, s), w.kontakt, int(w.umschl), w.tief, w.kuppe,
							("; " + ", ".join(gf)) if not gf.is_empty() else "", "" if gut else ""])
						if not gut: fehler += 1
						else: je_art[wf[0]][1] += 1
				m.queue_free()
				await process_frame
	# 2182: Hieb im Kampfort (Probe, Wachsoldat ohne Schild, Volk je Körper), dieselbe Messung beim Aufschlag (Bogen: Schuss vor dem
	# Lösen), Bewegung angehalten; Waffe ohne Kampfmodell (kampf/daten/<art>.bin fehlt): Zeile „OHNE“, kein Fall
	if OS.get_environment("HIEB") != "0":
		for vo in VOELKER:
			if OS.get_environment("NUR").begins_with("=") and vo != "HUMAN": continue
			var je: Dictionary = await _hieb(vo)
			for a in je:
				var w: Dictionary = je[a]
				faelle += 1
				if not je_art.has(a): je_art[a] = [0, 0]
				je_art[a][0] += 1
				var df := NetzMess.daumen_fehler(w) if float(w.kontakt) < 90.0 else ""
				var gut := NetzMess.griff_gut(w) and df == ""
				var gf := NetzMess.glieder_fehler(w) + ([df] if df != "" else [])
				if df != "": daumen_f += 1
				print("FAUST1694 %s WACHE_%s %-10s Hieb Griff %.1f cm, Handfläche %.1f, Umschlingung %d°, Glieder min %.1f, Kuppen %.1f%s" % [
					"gut   " if gut else "FEHLER", vo, a, 2.0 * float(w.radius), w.kontakt, int(w.umschl), w.tief, w.kuppe, ("; " + ", ".join(gf)) if not gf.is_empty() else ""])
				if gut: je_art[a][1] += 1
				else: fehler += 1
	for a in je_art: print("FAUST1694 ART %-12s %3d Fälle, %3d gut, %3d Fehler" % [a, je_art[a][0], je_art[a][1], je_art[a][0] - je_art[a][1]])
	print("FAUST1694 %d Fälle, %d Fehler (davon Daumen %d)" % [faelle, fehler, daumen_f])
	quit(1 if fehler > 0 or faelle == 0 else 0)

const Probe = preload("res://kampf/probe.gd")
# je Volk ein Kampf (Probe, Wachsoldat ohne Schild), darin jede Art mit Kampfmodell: Art -> Messwerte
func _hieb(volk: String) -> Dictionary:
	var aus := {}
	var p = Probe.new()
	p.hero_cls = "FIGHTER"; p.merc_cls = "CLERIC"; p.foe = "WOLVES"; p.ohne_soeldner = true
	root.add_child(p)
	await process_frame
	p.tables = p.tables.duplicate(true)
	var blatt: Dictionary = p.tables.probe["FIGHTER"].hero.hero
	blatt["second"] = null; blatt["schild"] = ""; blatt["race"] = volk
	p._start(7)
	for i in 4: await process_frame
	var kf = p.fight
	var n := 0
	while (kf.verhuellt or kf.busy) and n < 30 * 40:
		await process_frame
		n += 1
	kf.set_process(false)
	for i in 10: await process_frame
	var fig = kf.figures["hero"]
	var sk := Gebiet.finde(fig.model, "Skeleton3D") as Skeleton3D
	for art in Staffel.daten().get("waffen", {}):
		if OS.get_environment("WAFFE") != "" and not OS.get_environment("WAFFE").begins_with(String(art)): continue
		await _waffe_wechsel(fig, sk, String(art))
		# 2182 Fassung 2, Test „Waffe in der Hand im Kampf“ je Art: figur.gd _waffe_id leer = der Held schlägt mit leerer Hand (Fehler)
		if fig._waffe_id() == "":
			print("FAUST1694 FEHLER WACHE_%s %-10s Hieb: im Kampf keine Waffe in der Hand (kein Modell, figur.gd _waffe_id)" % [volk, art])
			aus[art] = {"kontakt": 99.0, "umschl": 0.0, "tief": 0.0, "kuppe": 0.0, "radius": 0.0}
			continue
		print("FAUST1694 KAMPF  WACHE_%s %-10s in der Hand, Schaft %d° zur Faustachse" % [volk, art, int(_winkel(sk))])
		var s := "l" if fig._waffenhand() == "L" else "r"
		var waffe: Node3D = null
		for at in sk.find_children("*", "BoneAttachment3D", true, false):
			if at.has_meta("was") and String(at.get_meta("was")) == art and at.get_child_count() > 0: waffe = at.get_child(0)
		if waffe == null:
			print("FAUST1694 FEHLER WACHE_%s %-10s Hieb: Waffe nicht angelegt" % [volk, art])
			aus[art] = {"kontakt": 99.0, "umschl": 0.0, "tief": 0.0, "kuppe": 0.0, "radius": 0.0}
			continue
		# Fernwaffe: der Held schießt mit „Ausholen“ (figur.gd strike: schuss.gd hat nur der Späher), Mitte der Bewegung
		if fig.fighter.ranged() and fig.anim.has_animation("Ausholen"):
			fig.anim.play("Ausholen", 0.0)
			fig.anim.seek(0.3, true)
		else:
			fig.anim.play("Hieb", 0.0)
			fig.anim.seek(fig.HELD_AUFSCHLAG, true)
		Engine.time_scale = 0.0
		for i in 4: await process_frame
		var werte := []
		var cb := func(): werte.append(NetzMess.griff(sk, s, waffe, {}))
		sk.skeleton_updated.connect(cb)
		for f in 6: await process_frame
		sk.skeleton_updated.disconnect(cb)
		Engine.time_scale = 1.0
		var gl := werte.filter(func(e): return e.ecken > 0 and not e.has("leer"))
		if gl.is_empty():
			print("FAUST1694 FEHLER WACHE_%s %-10s Hieb: nicht in der Hand (kein Netz am Griff)" % [volk, art])
			aus[art] = {"kontakt": 99.0, "umschl": 0.0, "tief": 0.0, "kuppe": 0.0, "radius": 0.0}
		else: aus[art] = NetzMess.median(gl)
	kf.queue_free(); p.queue_free()
	for i in 4: await process_frame
	return aus

func _winkel(sk: Skeleton3D) -> float:
	for c in sk.get_children():
		if c is Tragen and c.gang == "kampf": return c.kampf_winkel
	return -1.0

# Waffe der Kampffigur wechseln wie figur.gd waffe_ziehen (ein Kampfaufbau für alle Arten: der Aufbau kostet am Rechner Minuten)
func _waffe_wechsel(fig, sk: Skeleton3D, art: String) -> void:
	var d: Dictionary = BrsHeld.daten()["grundformen"][art]
	fig.fighter.hero["main"] = {"id": art, "de": String(d.get("de", "")), "en": String(d.get("en", "")), "ranged": bool(d.get("fern", false)),
		"reach": bool(d.get("reichweite", false)), "two": bool(d.get("zweihaendig", false)), "type": String(d.get("schadensart", "BLUDGEONING"))}
	for at in sk.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")) != "waffe-im-modell":
			at.get_parent().remove_child(at)
			at.queue_free()
	fig.hieb_bahn.clear()
	fig._arm_kauf(true)
	for i in 8: await process_frame
