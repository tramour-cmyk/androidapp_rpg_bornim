extends SceneTree
# 334 (Bello 26.12., 13:16): Riesenspinne vergiftet bei intent.id == "venom" gemäß figuren.json (sonder: POISON, gift: 1.0).
# Vorher-Rot auf origin/main (0 POISON nach venom-Treffer, nur Text + VENOM-Klang wegen SPIDER in OWN_INTENTS).
# Aufruf: im Ordner godot --headless -s res://tests/spinne_gift_334.gd

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")

var fehler := 0


func _initialize() -> void:
	Sprache.lade()
	var tab: Dictionary = Tabellen.lade()
	var monsters := {}
	for mo: Dictionary in tab.monsters:
		monsters[String(mo.id)] = mo
	var skills := {}
	for sk: Dictionary in tab.skills:
		skills[String(sk.id)] = sk

	if not monsters.has("giant_spider"):
		_fehler("giant_spider fehlt in tab.monsters")
		print("SPINNE_GIFT_334 %d Fehler" % fehler)
		quit(1)
		return

	var sp_data: Dictionary = monsters["giant_spider"]
	if String(sp_data.get("special", "")) != "POISON":
		_fehler("giant_spider special=%s statt POISON" % String(sp_data.get("special", "")))

	# 1) statuses = true: über 30 Seeds muss venom treffen, VENOM-Cue senden und POISON auflegen (oder per Abwehrprobe widerstanden werden)
	var treffer := 0
	var venom_cues := 0
	var gift_ok := 0
	var abgewehrt := 0
	var gift_staerke_falsch := 0
	var gift_dauer_falsch := 0
	var kein_reaktion := func(_t: Variant, _i: Variant) -> String: return Mars.NONE
	for s in 30:
		var m = _kampf(tab, monsters, skills, 100 + s, true)
		var h = m.by_id("hero")
		var sp = m.by_id("sp0")
		m.intents[sp.id] = [m.I_VENOM, [h.id]]
		m._log = []
		m._foe_turn(sp, kein_reaktion)
		var events: Array = m._log
		var hat_venom := false
		var hat_shrug := false
		for ev: Dictionary in events:
			var cue_v: Variant = ev.get("cue")
			if cue_v != null and str(cue_v) == "VENOM":
				hat_venom = true
			var txt := str(ev.get("text", ""))
			if txt.contains("widersteht") or txt.contains("standhaft"):
				hat_shrug = true
		if hat_venom:
			treffer += 1
			venom_cues += 1
			if h.status.has("POISON"):
				gift_ok += 1
				if not is_equal_approx(float(h.gift), float(sp_data.get("gift", 1.0))):
					gift_staerke_falsch += 1
				if int(h.status["POISON"]) != 3:
					gift_dauer_falsch += 1
			elif hat_shrug:
				abgewehrt += 1

	print("Venom (statuses=true, 30 Seeds): Treffer=%d Cue=%d Gift=%d Abgewehrt=%d" % [treffer, venom_cues, gift_ok, abgewehrt])
	if treffer == 0:
		_fehler("kein venom-Treffer in 30 Seeds")
	if gift_ok == 0:
		_fehler("0 POISON nach %d venom-Treffern (Riesenspinne vergiftet nicht!)" % treffer)
	if gift_ok + abgewehrt != treffer:
		_fehler("bei %d venom-Treffern weder Gift (%d) noch Widerstand (%d)" % [treffer, gift_ok, abgewehrt])
	if gift_staerke_falsch > 0:
		_fehler("falsche Giftstärke in %d Fällen" % gift_staerke_falsch)
	if gift_dauer_falsch > 0:
		_fehler("falsche Giftdauer in %d Fällen (erwartet 3)" % gift_dauer_falsch)

	# 2) statuses = false: kein POISON trotz venom-Treffer
	var gift_aus := 0
	var treffer_aus := 0
	for s in 20:
		var m2 = _kampf(tab, monsters, skills, 200 + s, false)
		var h2 = m2.by_id("hero")
		var sp2 = m2.by_id("sp0")
		m2.intents[sp2.id] = [m2.I_VENOM, [h2.id]]
		m2._log = []
		m2._foe_turn(sp2, kein_reaktion)
		for ev: Dictionary in m2._log:
			var cue_v: Variant = ev.get("cue")
			if cue_v != null and str(cue_v) == "VENOM":
				treffer_aus += 1
		if h2.status.has("POISON"):
			gift_aus += 1
	print("Venom (statuses=false, 20 Seeds): Treffer=%d Gift=%d" % [treffer_aus, gift_aus])
	if gift_aus > 0:
		_fehler("POISON aufgelegt trotz statuses=false (%d)" % gift_aus)

	# 3) Tödlicher venom-Treffer: gefallener Held darf kein POISON bekommen
	var tot_faelle := 0
	var tot_gift := 0
	for s in 30:
		var m3 = _kampf(tab, monsters, skills, 300 + s, true)
		var h3 = m3.by_id("hero")
		var sp3 = m3.by_id("sp0")
		h3.hp = 1
		m3.intents[sp3.id] = [m3.I_VENOM, [h3.id]]
		m3._log = []
		m3._foe_turn(sp3, kein_reaktion)
		if not h3.standing():
			tot_faelle += 1
			if h3.status.has("POISON"):
				tot_gift += 1
	print("Venom (tödlich, 30 Seeds): Tode=%d GiftAufLeiche=%d" % [tot_faelle, tot_gift])
	if tot_faelle == 0:
		_fehler("kein tödlicher Treffer bei hp=1")
	if tot_gift > 0:
		_fehler("POISON auf gefallenen Helden gelegt (%d)" % tot_gift)

	print("SPINNE_GIFT_334 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


func _fehler(was: String) -> void:
	fehler += 1
	print("FEHLER " + was)


func _kampf(tab: Dictionary, monsters: Dictionary, skills: Dictionary, sd: int, mit_zustaenden: bool):
	var held: Dictionary = tab.probe.FIGHTER.hero.hero.duplicate(true)
	var h = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), held, 100, held.second, skills)
	var sp = Mars.monster_fighter("sp0", Mars.SPOTS[0], monsters["giant_spider"], 60)
	var m = Mars.new([h], [sp], tab, Wuerfel.new(sd), Wuerfel.new(7), 0, false, "NORMAL")
	m.chosen = true
	m.statuses = mit_zustaenden
	m.brs_einrichten()
	h.hp = h.max_hp
	return m
