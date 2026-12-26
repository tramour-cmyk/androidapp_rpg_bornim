extends SceneTree

const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Mars = preload("res://regeln/mars.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const BrsHeld = preload("res://regeln/brs_held.gd")

var fehler := 0


func _initialize() -> void:
	_run.call_deferred()


func _pruefe(ok: bool, text: String) -> void:
	if ok:
		print("gut: %s" % text)
	else:
		fehler += 1
		print("FEHLER 333.1b: %s" % text)


func _run() -> void:
	seed(1)
	var tables = Tabellen.lade()
	var skills := {}
	for s in tables.skills:
		skills[s.id] = s
	var dice = Wuerfel.new(1)
	var hw := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {
		"uid": 1,
		"base": "longsword",
		"rarity": "COMMON",
		"ilvl": 3,
		"guete": 0,
		"rolls": [],
		"unique": "",
	}
	hw.ausruestung.erase("OFF_HAND")
	var blatt: Dictionary = Aufruf.blatt(hw, null)
	blatt["brs"] = hw.kampfblatt(hw.stufe, hw.getragen(), hw.geuebt)
	var hero = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, int(hw.max_leben()), null, skills)
	hero.hp = int(hw.max_leben())
	var monsters := {}
	for mo in tables.monsters:
		monsters[mo.id] = mo
	var foes: Array = Aufruf.gegner("RATS", monsters, dice)
	var kf = Kampfort.new()
	kf.ort = "wald"
	kf.platz = "lichtung"
	kf.tageszeit = "tag"
	kf.tempo = 1.0
	Mars.held_immer_krit = true
	if not kf.setup([hero], foes, tables, {"potion": 2}, func(_o): pass, 1, {}):
		Mars.held_immer_krit = false
		print("FEHLER 333.1b: Kampfort.setup fehlgeschlagen")
		quit(1)
		return
	kf.mars.kerbe = true
	kf.mars.arena_an = true
	var w1 = kf.mars.find("wolf1")
	w1.max_hp = 30
	w1.hp = 30
	root.add_child(kf)
	for i in 5:
		await process_frame
	kf.verhuellt = false
	for i in 5:
		await process_frame
	if not kf.busy:
		kf.go_on()
	for i in 60:
		await process_frame
		if not kf.busy and not kf.playing and kf.beats.is_empty():
			break

	var start_dist: float = kf.mars.arena_punkte.get("hero", Vector2.ZERO).distance_to(kf.mars.arena_punkte.get("wolf1", Vector2.ZERO))
	var start_shown := int(kf.shown.get("hp", {}).get("wolf1", -1))
	print("PRE_ORDER wolf1 shown.hp=%d real.hp=%d/%d dist=%.2f" % [start_shown, w1.hp, w1.max_hp, start_dist])
	_pruefe(start_shown == 30, "Startwert shown.hp[wolf1] == 30 (war %d)" % start_shown)

	kf.order(["KERBE", {"tun": Kerbe.WAFFE, "ziel": "wolf1", "haltung": Kerbe.WEHR}])
	var prev_hp := start_shown
	var vorzeitig := 0
	var ruecksprung := 0
	var min_hp := start_shown
	var vorz_text := ""
	var rueck_text := ""
	var last_val := start_shown
	for f in 360:
		await process_frame
		var cur_hp := int(kf.shown.get("hp", {}).get("wolf1", -1))
		var hpos: Vector3 = kf.figures["hero"].position if kf.figures.has("hero") else Vector3.ZERO
		var wpos: Vector3 = kf.figures["wolf1"].position if kf.figures.has("wolf1") else Vector3.ZERO
		var dist3d := hpos.distance_to(wpos)
		if cur_hp != last_val:
			print("HP_TRANSITION f=%d shown=%d/30 real=%d/30 dist3d=%.2f beats=%d busy=%s playing=%s" % [f, cur_hp, w1.hp, dist3d, kf.beats.size(), str(kf.busy), str(kf.playing)])
			last_val = cur_hp
		if cur_hp < 30 and dist3d > 2.5:
			vorzeitig += 1
			if vorz_text == "":
				vorz_text = "f=%d shown=%d dist3d=%.2f" % [f, cur_hp, dist3d]
		if cur_hp > prev_hp:
			ruecksprung += 1
			if rueck_text == "":
				rueck_text = "f=%d %d->%d dist3d=%.2f" % [f, prev_hp, cur_hp, dist3d]
		prev_hp = cur_hp
		min_hp = mini(min_hp, cur_hp)
		if f > 30 and not kf.busy and not kf.playing and kf.beats.is_empty():
			break

	var end_shown := int(kf.shown.get("hp", {}).get("wolf1", -1))
	_pruefe(vorzeitig == 0, "Kein HP-Abfall bei dist3d > 2.5 m: %d Frames (%s)" % [vorzeitig, vorz_text])
	_pruefe(ruecksprung == 0, "Kein HP-Ruecksprung nach oben: %d mal (%s)" % [ruecksprung, rueck_text])
	_pruefe(end_shown < 30 and end_shown == w1.hp, "Nach Aufschlag zeigt shown.hp=%d == real.hp=%d (<30, cue=%s text=%s)" % [end_shown, w1.hp, str(kf.shown.get("cue", "")), str(kf.shown.get("text", ""))])

	# Pruefung else-Zweig (nicht-verzoegerte Meldung ohne lunge/fx, z.B. Gift/Text/Heilung):
	var sofort_ev: Dictionary = kf.shown.duplicate(true)
	var neu_hp: Dictionary = (sofort_ev["hp"] as Dictionary).duplicate()
	neu_hp["wolf1"] = maxi(0, end_shown - 3)
	sofort_ev["hp"] = neu_hp
	sofort_ev["actor"] = null
	sofort_ev["target"] = null
	sofort_ev["roll"] = null
	sofort_ev["spell"] = null
	sofort_ev["cue"] = "POISON"
	sofort_ev["text"] = "Gift"
	sofort_ev["wege"] = {}
	kf._play_say(sofort_ev)
	var nach_sofort := int(kf.shown.get("hp", {}).get("wolf1", -1))
	_pruefe(nach_sofort == int(neu_hp["wolf1"]), "Sofort-Meldung (else-Zweig) aktualisiert shown.hp sofort: %d (erwartet %d)" % [nach_sofort, int(neu_hp["wolf1"])])

	Mars.held_immer_krit = false
	kf.queue_free()
	await process_frame
	if fehler == 0:
		print("BALKEN333 gut (0 Fehler)")
	else:
		print("BALKEN333 %d Fehler" % fehler)
	quit(0 if fehler == 0 else 1)
