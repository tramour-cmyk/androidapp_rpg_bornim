extends SceneTree

const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Mars = preload("res://regeln/mars.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")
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
		print("FEHLER 333.1: %s" % text)


func _make_mars(seed_val: int) -> Mars:
	var tab = Tabellen.lade()
	var skills := {}
	for s in tab.skills:
		skills[s.id] = s
	var monsters := {}
	for mo in tab.monsters:
		monsters[mo.id] = mo
	var dice = Wuerfel.new(seed_val)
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
	var hero = Mars.hero_fighter("hero", "PARTY", Vector2i(0, 0), blatt, int(hw.max_leben()), null, skills)
	hero.hp = int(hw.max_leben())
	var foes: Array = Aufruf.gegner("RATS", monsters, dice)
	var m = Mars.new([hero], foes, tab, dice, Wuerfel.new(7), 0)
	m.kerbe = true
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	return m


func _parse_ebene_line(line: String) -> Dictionary:
	var d := {}
	for tok in line.split(" "):
		var eq := tok.find("=")
		if eq > 0:
			d[tok.substr(0, eq)] = tok.substr(eq + 1)
	return d


func _pruefe_kaempfe() -> void:
	var nah_zuege := 0
	var bisse := 0
	var zuck_fehler := 0
	var zuck_beispiele: Array[String] = []
	for sv: int in [1, 7, 42]:
		seed(sv)
		var m := _make_mars(sv)
		var hero = m.find("hero")
		var msgs: Array = []
		m.listener = func(ev: Dictionary) -> void: msgs.append(ev)
		m.start()
		var e = m._ebene()
		var seed_bisse := 0
		var seed_nah := 0
		var seed_zk := 0
		for r in 5:
			if m.outcome != "ONGOING":
				break
			var vor_dist := {}
			var start_pos := {}
			for g in m.all:
				if g.side == "FOES" and g.standing():
					var p := Arena.punkt(m, g)
					vor_dist[g.id] = p.distance_to(Arena.punkt(m, hero))
					start_pos[g.id] = p
			e.protokoll.clear()
			msgs.clear()
			m.gk.handeln(hero, {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR})
			var r_bisse := {}
			var r_im_protokoll := {}
			var letzte_pos: Dictionary = start_pos.duplicate()
			var klemme_vor_pos := {}
			for ev in msgs:
				var aid := "" if ev.get("actor") == null else String(ev.get("actor"))
				if aid.begins_with("wolf") and ev.get("roll") != null:
					r_bisse[aid] = true
			for line in e.protokoll:
				if not String(line).begins_with("EBENE "):
					continue
				var info := _parse_ebene_line(String(line))
				var fid := String(info.get("figur", ""))
				var h := String(info.get("handlung", ""))
				if not fid.begins_with("wolf"):
					continue
				r_im_protokoll[fid] = true
				if not info.has("x") or not info.has("y"):
					continue
				var cur := Vector2(float(info["x"]), float(info["y"]))
				if h == "zurueck" and String(info.get("klemme", "")) == "ja":
					seed_zk += 1
					if letzte_pos.has(fid):
						klemme_vor_pos[fid] = letzte_pos[fid]
				elif h in ["heranruecken", "ausweichen"] and klemme_vor_pos.has(fid):
					var ref_p: Vector2 = klemme_vor_pos[fid]
					if cur.distance_to(ref_p) < 0.05:
						zuck_fehler += 1
						if zuck_beispiele.size() < 5:
							zuck_beispiele.append("seed=%d R%d %s ref=%s cur=%s" % [sv, r + 1, fid, str(ref_p), str(cur)])
						klemme_vor_pos.erase(fid)
				letzte_pos[fid] = cur
			if r >= 1:
				for fid: String in vor_dist.keys():
					if float(vor_dist[fid]) <= 2.5 and (r_bisse.has(fid) or r_im_protokoll.has(fid)):
						nah_zuege += 1
						seed_nah += 1
						if r_bisse.has(fid):
							bisse += 1
							seed_bisse += 1
		print("RATTEN_SEED seed=%d nah_bisse=%d/%d zurueck_klemme=%d hero_hp=%d/%d" % [
			sv, seed_bisse, seed_nah, seed_zk, hero.hp, hero.max_hp
		])
	var quote := float(bisse) / float(maxi(nah_zuege, 1))
	_pruefe(nah_zuege >= 6 and quote >= 0.80, "Biss-Quote ab R2 (dist<=2.5 m): %d/%d (%.1f%%, Ziel >=80%%)" % [bisse, nah_zuege, quote * 100.0])
	_pruefe(zuck_fehler == 0, "Kein zurueck(klemme=ja) -> heranruecken an denselben Punkt (<0.05 m): %d Fehler %s" % [zuck_fehler, str(zuck_beispiele)])


func _pruefe_platz_finden() -> void:
	seed(1)
	var m := _make_mars(1)
	var e = m._ebene()
	e._sync()
	var ht = e.finde("hero")
	var r1 = e.finde("wolf1")
	var r2 = e.finde("wolf2")
	var r3 = e.finde("wolf3")
	ht.p = Vector2.ZERO
	ht.blick = 0.0
	# wolf1 steht auf der Gegenseite (-1.6, 0), damit _bild_blick(hero) ~ 180° zu hero.blick = 0° widerspricht
	r1.p = Vector2(-1.6, 0.0)
	r1.blick = 0.0
	r3.fort = true
	var a := Ebene.bester(r2)
	var inf_zahl := 0
	var gegenseite_zahl := 0
	var inf_winkel: Array[int] = []
	var geg_winkel: Array[String] = []
	for i in 36:
		var deg := i * 10
		var d0 := Vector2.RIGHT.rotated(deg_to_rad(float(deg)))
		r2.p = ht.p + d0 * 2.0
		r2.blick = (-d0).angle()
		if not e.frei_fuer(r2, Ebene.kapsel(r2)):
			continue
		var platz: Vector2 = e.platz_finden(r2, ht, a)
		if platz == Vector2.INF:
			inf_zahl += 1
			inf_winkel.append(deg)
			continue
		var diff_deg := absf(rad_to_deg(angle_difference(d0.angle(), (platz - ht.p).angle())))
		if diff_deg > 135.0:
			gegenseite_zahl += 1
			geg_winkel.append("%d->%.0f(diff=%.0f)" % [deg, rad_to_deg((platz - ht.p).angle()), diff_deg])
	_pruefe(inf_zahl == 0, "platz_finden bei widerspruechlichem _bild_blick liefert nie INF: %d Fehler %s" % [inf_zahl, str(inf_winkel)])
	_pruefe(gegenseite_zahl == 0, "platz_finden waehlt nie die Gegenseite (>135°): %d Fehler %s" % [gegenseite_zahl, str(geg_winkel)])


func _run() -> void:
	_pruefe_kaempfe()
	_pruefe_platz_finden()
	if fehler == 0:
		print("RATTEN333 gut (0 Fehler)")
	else:
		print("RATTEN333 %d Fehler" % fehler)
	quit(0 if fehler == 0 else 1)
