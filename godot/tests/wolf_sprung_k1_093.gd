# K1-093: Wolf springt beim Anspringen sichtbar (Sprungbiss + Parabelbogen + Rueckweg).
#
# Teil A (laeuft immer, auch in logik.txt ohne Kaufmodelle):
#   1. Prueft res://daten/wolf_sprung.json (Vollstaendigkeit & gueltige Werte).
#   2. Prueft Sprung-Kurven (flug, hoehe, neigung) an Start, Scheitel und Landung.
#   3. Prueft Sprung.bauen() am Eigenbau-Wolf (res://tiere/wolf.glb) -> Animation „Sprungbiss“ mit biss_t == duck_s + flug_s.
#   4. Gegenprobe: Nicht-Wolf (Ratte/Goblin) nutzt bei POUNCE/Angriff niemals Sprungbiss.
#
# Teil B (sperrend mit Kaufmodellen; ohne Modelle nur bei KERNTEST=1 ueberspringbar):
#   1. Echter Kampf „WOLVES“ (Kaufwolf + Kaufheld, test_gegnerzug="pounce"):
#      Wolf hockt bei Ansage („Hocke“), fliegt in „Sprungbiss“ sichtbar ab (Scheitel >= 0,20 m, Vorwaertsweg >= 0,45 m,
#      Rumpfneigung im Flug), Bodenschatten bleibt am Boden, Zähne erreichen das Ziel bei Treffer, danach sauber am Boden/Heim.
#   2. Echter Kampf „GRIMM“ (Grimmzahn dire_wolf): springt bei „Anspringen“ ebenfalls in „Sprungbiss“ (Scheitel >= 0,30 m).
#   3. Chef 31.12., 11:12/11:14: vor und im Sprung geht es nie zurueck (Ducken und Flug, hoechstens 2 cm); steht der Wolf schon am
#      Ziel, beisst er am Boden. Der Sprung ist der letzte Satz des Anlaufs.
#
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/wolf_sprung_k1_093.gd -> "WOLF_SPRUNG_K1_093 0 Fehler"
extends SceneTree

const Sprung = preload("res://kampf/sprung.gd")
const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Figur = preload("res://kampf/figur.gd")

const FPS := 30.0
var falsch := 0
var gesehen := {}     # Kampf -> [Hocke gesehen, Sprünge, Bilder Biss aus der Nähe], über alle Kämpfe dieser Art


## je nach Bildtakt läuft der Kampf anders: höchstens so viele Kämpfe, bis Sprung und (beim Rudel) Biss aus der Nähe vorkamen;
## bleibt eines davon in allen aus, ist der Test rot. Geprüft wird jeder Sprung in jedem Kampf
func _pruefe_kaempfe(foe: String, min_hoehe: float, saaten: Array) -> void:
	gesehen[foe] = [false, 0, 0]
	for saat: int in saaten:
		await _pruefe_kampf(foe, min_hoehe, 30 * 40, saat)
		if gesehen[foe][1] > 0 and (gesehen[foe][2] > 0 or foe != "WOLVES"):
			break
	pruefe(gesehen[foe][0], "%s: Wolf ging bei POUNCE-Ansage nicht in Hocke" % foe)
	pruefe(gesehen[foe][1] > 0, "%s: kein Sprungbiss ausgefuehrt" % foe)
	pruefe(gesehen[foe][2] > 0 or foe != "WOLVES", "%s: wer schon am Ziel steht, muss am Boden beissen" % foe)


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)


func _pruefe_teil_a() -> void:
	pruefe(FileAccess.file_exists(Sprung.DATEN_PFAD), "wolf_sprung.json fehlt")
	var d: Dictionary = Sprung.daten()
	pruefe(not d.is_empty(), "wolf_sprung.json nicht ladbar")
	for k: String in ["duck_s", "flug_s", "satz_m", "anlauf_min_m", "winkel_max_grad", "krumm_max_m", "bezug_weite_m", "hoch_m", "k_min", "k_max", "neigung", "ab_vor_s", "ab_nach_s", "biss_vor_s", "biss_da_s", "rand_an_s", "rand_aus_s"]:
		pruefe(d.has(k), "wolf_sprung.json Schluessel '%s' fehlt" % k)
	var duck := Sprung.duck_s()
	var flug := Sprung.flug_s()
	pruefe(duck > 0.1 and flug > 0.2, "duck_s/flug_s unplausibel: %.2f / %.2f" % [duck, flug])
	pruefe(is_zero_approx(Sprung.hoehe(duck, 1.2, 1.0)), "hoehe bei Absprung != 0")
	pruefe(Sprung.hoehe(duck + flug * 0.5, 1.2, 1.0) > 0.25, "Scheitelhoehe zu flach: %.2f" % Sprung.hoehe(duck + flug * 0.5, 1.2, 1.0))
	pruefe(is_zero_approx(Sprung.hoehe(duck + flug, 1.2, 1.0)), "hoehe bei Landung != 0")
	pruefe(Sprung.neigung(duck + flug * 0.25, 1.2, 1.0) < -0.05, "Steigflug muss Nase heben (rotation.x < 0)")
	pruefe(Sprung.neigung(duck + flug * 0.75, 1.2, 1.0) > 0.05, "Sinkflug muss Nase senken (rotation.x > 0)")
	pruefe(is_zero_approx(Sprung.neigung(duck + flug, 1.2, 1.0)), "Landung muss waagerecht sein")
	# Eigenbau-Wolf aus godot/tiere/wolf.glb
	var wolf_scn: Node3D = Gebiet.lade_glb("res://tiere/wolf.glb")
	pruefe(wolf_scn != null, "tiere/wolf.glb nicht ladbar")
	if wolf_scn != null:
		var ap := Gebiet.finde(wolf_scn, "AnimationPlayer") as AnimationPlayer
		var sk := Gebiet.finde(wolf_scn, "Skeleton3D") as Skeleton3D
		pruefe(ap != null and ap.has_animation("Biss"), "wolf.glb hat keine Biss-Animation")
		if ap != null:
			var erg: Dictionary = Sprung.bauen(ap.get_animation_library(""), sk, 0.5, 1.0, 30.0, 1.0)
			pruefe(not erg.is_empty() and ap.has_animation("Sprungbiss"), "Sprung.bauen auf wolf.glb fehlgeschlagen")
			if not erg.is_empty():
				pruefe(absf(float(erg["biss_t"]) - (duck + flug)) < 0.001, "biss_t != duck_s + flug_s")
		wolf_scn.free()
	# Gegenprobe Nicht-Wolf
	pruefe(not Mars.wolfig({"id": "giant_rat"}), "giant_rat darf nicht als wolfig zaehlen")
	pruefe(not Mars.wolfig({"id": "giant_spider"}), "giant_spider darf nicht als wolfig zaehlen")
	pruefe(not Mars.wolfig({"id": "goblin"}), "goblin darf nicht als wolfig zaehlen")
	pruefe(Mars.wolfig({"id": "wolf"}) and Mars.wolfig({"id": "dire_wolf"}), "wolf & dire_wolf muessen wolfig sein")


func _pruefe_kampf(foe: String, min_hoehe: float, max_frames: int, saat: int) -> void:
	seed(saat)
	var p := Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = foe
	root.add_child(p)
	await process_frame
	Mars.test_gegnerzug = "pounce"
	p._start(saat)
	for i in 6:
		await process_frame
	var kf: Variant = p.fight
	pruefe(kf != null, "%s: Kampfort fehlt" % foe)
	if kf == null:
		p.queue_free()
		return
	kf.mars.find("merc").auto = true
	kf.mars.set_autopilot(true)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame
	var spruenge := []
	var aktiv := {}
	var sah_hocke := false
	var schatten_ab := 0.0
	var biss_nah_min := INF
	var biss_treffer := 0
	var boden_biss := 0     # Bilder, in denen ein angesagtes Anspringen am Boden gebissen wird (er stand schon am Ziel)
	var n := 0
	var letzte_sh: Variant = null
	var treffer_liefen := {}
	while n < max_frames and kf.mars.outcome == "ONGOING":
		await process_frame
		n += 1
		if Mars.test_gegnerzug == "":
			Mars.test_gegnerzug = "pounce"
		var sh_ev: Dictionary = kf.shown
		if not sh_ev.is_empty() and sh_ev != letzte_sh:
			letzte_sh = sh_ev
			var ak = sh_ev.get("actor")
			var ro = sh_ev.get("roll")
			if ak != null and ro is Array and Mars.ist_angriff(ro) and bool(ro[4]) and kf.figures.has(ak) and kf.figures[ak].fighter.monster != null and int(sh_ev.get("damage", 0)) > 0:
				treffer_liefen[String(ak)] = [n, sh_ev.get("target")]
		for f: Variant in kf.figures.values():
			if f.fighter.monster == null or not f.visible or f.down or not Mars.wolfig(f.fighter.monster):
				continue
			var fid := String(f.fighter.id)
			var anim_n := String(f.anim.current_animation) if f.anim != null else ""
			if f.pouncing and anim_n == "Hocke":
				sah_hocke = true
			if anim_n == "Sprungbiss":
				if not aktiv.has(fid):
					aktiv[fid] = {
						"start_pos": Vector2(f.position.x, f.position.z),
						"min_pos": Vector2(f.position.x, f.position.z),
						"max_pos": Vector2(f.position.x, f.position.z),
						"max_dy": 0.0,
						"max_pitch": 0.0,
						"flug_start": Vector2.INF,
						"flug_ende": Vector2.INF,
						"home": f.home,
						"schatten_err": 0.0,
						"rueck": 0.0,
						"vorn": -INF,
						"dir": Vector2(f._stoss_ziel.x - f.position.x, f._stoss_ziel.z - f.position.z).normalized(),
					}
				var st: Dictionary = aktiv[fid]
				var dy: float = f.position.y - f.home.y
				st["max_dy"] = maxf(float(st["max_dy"]), dy)
				if f.model != null:
					st["max_pitch"] = maxf(float(st["max_pitch"]), absf(f.model.rotation.x))
				var p2 := Vector2(f.position.x, f.position.z)
				if f.sprung_fliegt:
					var vorn := p2.dot(st["dir"])
					st["vorn"] = maxf(float(st["vorn"]), vorn)
					st["rueck"] = maxf(float(st["rueck"]), float(st["vorn"]) - vorn)
				if dy > 0.03:
					if st["flug_start"] == Vector2.INF:
						st["flug_start"] = p2
					st["flug_ende"] = p2
				var sh_node := f.get_node_or_null("Bodenschatten") as MeshInstance3D
				if sh_node != null and dy > 0.05:
					var diff_y: float = absf(sh_node.global_position.y - (f.home.y + 0.02))
					schatten_ab = maxf(schatten_ab, diff_y)
					st["schatten_err"] = maxf(float(st["schatten_err"]), diff_y)
				if treffer_liefen.has(fid):
					var tg_id: Variant = treffer_liefen[fid][1]
					if tg_id != null and kf.figures.has(tg_id):
						biss_nah_min = minf(biss_nah_min, f.schnauze_luecke(kf.figures[tg_id]))
			else:
				if anim_n.begins_with("Biss") and f.pouncing:
					boden_biss += 1
					pruefe(absf(f.position.y - f.home.y) < 0.02, "%s %s: Biss aus der Naehe hebt ab" % [foe, fid])
			if anim_n != "Sprungbiss" and aktiv.has(fid):
				var st: Dictionary = aktiv[fid]
				aktiv.erase(fid)
				if not f.down:
					pruefe(absf(f.position.y - f.home.y) < 0.02, "%s %s: nach Sprungbiss nicht am Boden (dy=%.3f)" % [foe, fid, f.position.y - f.home.y])
					pruefe(f.model == null or absf(f.model.rotation.x) < 0.02, "%s %s: nach Sprungbiss nicht waagerecht (rx=%.3f)" % [foe, fid, f.model.rotation.x if f.model else 0.0])
				var flug_weit := (st["flug_ende"] as Vector2).distance_to(st["flug_start"]) if st["flug_start"] != Vector2.INF else 0.0
				spruenge.append([fid, float(st["max_dy"]), flug_weit, float(st["max_pitch"]), float(st["rueck"])])
				if treffer_liefen.has(fid):
					biss_treffer += 1
					treffer_liefen.erase(fid)
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
			else:
				kf.order(["wait"])
		if spruenge.size() >= 1 and aktiv.is_empty() and (boden_biss > 0 or foe != "WOLVES"):
			break
	# Nachlauf: warten bis heimgekehrt
	for i in 90:
		await process_frame
		if aktiv.is_empty() and not kf.busy:
			break
	gesehen[foe] = [gesehen[foe][0] or sah_hocke, gesehen[foe][1] + spruenge.size(), gesehen[foe][2] + boden_biss]
	for sp in spruenge:
		pruefe(float(sp[1]) >= min_hoehe, "%s %s: Sprunghoehe zu flach (%.2f m < %.2f m)" % [foe, sp[0], float(sp[1]), min_hoehe])
		pruefe(float(sp[2]) >= 0.45, "%s %s: Flugweite zu kurz (%.2f m < 0.45 m)" % [foe, sp[0], float(sp[2])])
		pruefe(float(sp[3]) >= 0.08, "%s %s: Rumpfneigung im Flug fehlt (%.3f rad)" % [foe, sp[0], float(sp[3])])
		pruefe(float(sp[4]) <= 0.02, "%s %s: rutscht vor dem Sprung zurueck (%.2f m)" % [foe, sp[0], float(sp[4])])
	pruefe(schatten_ab < 0.03, "%s: Bodenschatten hob beim Sprung ab (abw=%.3f m)" % [foe, schatten_ab])
	if biss_treffer > 0:
		pruefe(biss_nah_min <= 0.08, "%s: Schnauze bei Treffer zu weit weg (min=%.3f m)" % [foe, biss_nah_min])
	for f: Variant in kf.figures.values():
		if f.fighter.monster != null and not f.down and Mars.wolfig(f.fighter.monster) and not f.unterwegs():
			pruefe(Vector2(f.position.x - f.home.x, f.position.z - f.home.z).length() < 0.15, "%s %s: nach Sprung nicht wieder daheim" % [foe, f.fighter.id])
	print("INFO %s: %d Sprungbisse %s, schatten_ab=%.3f, biss_min=%.3f" % [foe, spruenge.size(), spruenge, schatten_ab, biss_nah_min])
	kf.queue_free()
	p.queue_free()
	await process_frame


func _lauf() -> void:
	_pruefe_teil_a()
	var hat_modelle := FileAccess.file_exists("res://kampf/daten/kaufwolf-info.json") and FileAccess.file_exists("res://kampf/daten/dire_wolf-info.json") and FileAccess.file_exists("res://daten/held_WALD_M.bin")
	if hat_modelle:
		await _pruefe_kaempfe("WOLVES", 0.20, [2, 12, 7, 14, 21, 33])
		await _pruefe_kaempfe("GRIMM", 0.30, [5, 9, 11])
	elif OS.get_environment("KERNTEST") == "1":
		print("WOLF_SPRUNG_K1_093 Teil B uebersprungen (KERNTEST=1, ohne Kaufmodelle)")
	else:
		pruefe(false, "Kaufmodelle fehlen (kaufwolf-info.json / dire_wolf-info.json / held_WALD_M.bin)")
	print("WOLF_SPRUNG_K1_093 %d Fehler" % falsch)
	quit(0 if falsch == 0 else 1)
