## rapier_schwenk_333 (26.12.): In Drehen_L/R hielt figur.gd:2157 nur SCHILD_ARM, nicht den Waffenarm.
## Dadurch schwenkten lange Einhandwaffen (Rapier bis -0.153 m, Kriegshammer bis -0.011 m) beim Drehen vor dem Schlag durch den Wolf.
## Mit WAFFEN_ARME bleiben beide Arme in SS_IdleCombat@0.0, Beine und Rumpf drehen weiter. Beim Verlassen von Drehen* über _play()
## blendet AnimationPlayer Rumpf/Beine weich über (DREH_AUS_BLENDE_S = 0.2 s), während schild_halt die Arme direkt aus SS_IdleCombat@0.0
## in die reine Zielpose führt (kein ~20-cm-Sprung N->N+1, kein falsches Blut auf Bild 0 durch verdeckte Drehen-Arme).
## Aufruf (mit Kaufmodellen): godot --headless --fixed-fps 30 --path godot -s res://tests/dreh_waffen_333.gd   (Exit = Fehlerzahl)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const MIN_ABSTAND_M := 0.0     # Klinge darf den Wolfkörper während Drehen_L/R und Übergangsstart nie durchdringen
const MAX_UEBERGANG_SPRUNG_M := 0.06     # Waffenspitze zwischen N -> N+1 und N+1 -> N+2 bei 30 fps (alt bei blend=0.0: ~0.20 m)

var fehler: int = 0
var geprueft: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _pruefe_fall(hero: Variant, wolf: Variant, waffe: String, anim_name: String, start_yaw_deg: float, end_yaw_deg: float) -> void:
	hero.position = Vector3(-0.192317, 0.0, -15.24034)
	wolf.position = Vector3(1.781904, 0.0, -15.60086)
	wolf.rotation.y = deg_to_rad(-79.7)
	if wolf.anim != null and wolf.anim.has_animation("Stehen"):
		wolf.anim.play("Stehen", 0.0)
		wolf.anim.seek(0.0, true)
	if hero.tween != null and hero.tween.is_running():
		hero.tween.kill()
	hero.gang = ""
	hero.wende = ""
	hero.blick_soll = NAN
	hero.rotation.y = deg_to_rad(start_yaw_deg)
	hero._wende_da()
	var k_dict: Dictionary = hero._wende_kurve if hero._wende_kurve != null else {}
	if hero.anim == null or not hero.anim.has_animation(anim_name) or not k_dict.has(anim_name):
		print("SKIP %s %s (ohne Wende-Bewegung)" % [waffe, anim_name])
		return
	var k: PackedFloat32Array = k_dict[anim_name]
	var anim_len: float = hero.anim.get_animation(anim_name).length
	var rest: float = angle_difference(deg_to_rad(start_yaw_deg), deg_to_rad(end_yaw_deg))
	var wende_mass: float = clampf(absf(rest) / absf(k[k.size() - 1]), 0.0, 1.0)
	hero._schild_dreht = false
	hero._schild_halten(false)
	hero.anim.play(anim_name, 0.0)
	hero.anim.speed_scale = 0.0     # speed_scale=0 statt pause(), damit anim.current_animation gesetzt bleibt wie im Spiel
	hero.anim.seek(0.0, true)
	# Echtes _partei_blick durchlaufen lassen, damit genau die Spiel-Logik aus figur.gd:2154-2158 geprüft wird
	hero.wende = anim_name
	hero.wende_start = deg_to_rad(start_yaw_deg)
	hero.wende_mass = wende_mass
	hero.wende_ende = anim_len
	hero._partei_blick(0.0)
	var min_d: float = INF
	var min_t: float = -1.0
	var min_yaw: float = 0.0
	var steps: int = 18
	for i: int in range(steps + 1):
		var t: float = minf(anim_len * float(i) / float(steps), anim_len - 0.001)
		var yaw: float = deg_to_rad(start_yaw_deg) + Leute.kurve(k, t) * wende_mass
		hero.rotation.y = yaw
		hero.anim.seek(t, true)
		await process_frame
		hero.rotation.y = yaw
		var kw: Array = hero._waffe_kapseln(false)
		var leib: Array = wolf.koerper()
		if kw.is_empty() or leib.is_empty():
			continue
		var m: Array = hero._stopp_stelle(kw, leib)
		var d: float = float(m[0])
		if d < min_d:
			min_d = d
			min_t = t
			min_yaw = rad_to_deg(yaw)
	geprueft += 1
	var sk_ok: bool = hero.schild_halt != null and hero.schild_halt.active and hero.schild_halt.poses.size() >= 8
	if min_d < MIN_ABSTAND_M:
		fehler += 1
		print("FEHLER DREHWAFFEN333 %s %s (%.1f->%.1f): min_d=%.3f m < %.3f m @ t=%.2f (yaw=%.1f)" % [
			waffe, anim_name, start_yaw_deg, end_yaw_deg, min_d, MIN_ABSTAND_M, min_t, min_yaw
		])
	else:
		print("ok     DREHWAFFEN333 %s %s (%.1f->%.1f): min_d=%.3f m @ t=%.2f (yaw=%.1f), arme_gehalten=%s" % [
			waffe, anim_name, start_yaw_deg, end_yaw_deg, min_d, min_t, min_yaw, str(sk_ok)
		])
	# Übergang in Angriff muss schild_halt wieder freigeben
	hero.wende = ""
	if hero.anim.has_animation("SS_SwordAttack3"):
		hero.anim.play("SS_SwordAttack3", 0.0)
		hero.anim.seek(0.0, true)
		hero._partei_blick(0.0)
		geprueft += 1
		if hero.schild_halt != null and hero.schild_halt.active:
			fehler += 1
			print("FEHLER DREHWAFFEN333 %s %s -> SS_SwordAttack3: schild_halt blieb aktiv!" % [waffe, anim_name])
	hero.anim.speed_scale = 1.0
	hero._schild_halten(false)


func _waffe_spitze_und_abstand(hero: Variant, wolf: Variant) -> Array:
	var kw: Array = hero._waffe_kapseln(false)
	var leib: Array = wolf.koerper()
	if kw.is_empty():
		return [Vector3.ZERO, INF]
	var tip: Vector3 = kw[kw.size() - 1][1]
	var d: float = float(hero._stopp_stelle(kw, leib)[0]) if not leib.is_empty() else INF
	return [tip, d]


func _pruefe_uebergang(hero: Variant, wolf: Variant, waffe: String, anim_name: String, start_yaw_deg: float, end_yaw_deg: float, atk_name: String) -> void:
	if hero.anim == null or not hero.anim.has_animation(anim_name) or not hero.anim.has_animation(atk_name):
		print("SKIP UEBERGANG %s %s -> %s" % [waffe, anim_name, atk_name])
		return
	hero.position = Vector3(-0.192317, 0.0, -15.24034)
	wolf.position = Vector3(1.781904, 0.0, -15.60086)
	wolf.rotation.y = deg_to_rad(-79.7)
	if wolf.anim != null and wolf.anim.has_animation("Stehen"):
		wolf.anim.play("Stehen", 0.0)
		wolf.anim.seek(0.0, true)
	if hero.tween != null and hero.tween.is_running():
		hero.tween.kill()
	hero.set_process(true)
	hero.gang = ""
	hero.wende = ""
	hero.blick_soll = NAN
	hero._schild_dreht = false
	hero._schild_halten(false)
	hero.rotation.y = deg_to_rad(start_yaw_deg)
	hero.anim.speed_scale = 1.0
	hero.anim.play("SS_IdleCombat", 0.0)
	hero.anim.seek(0.0, true)
	await process_frame
	var dir := Vector3(sin(deg_to_rad(end_yaw_deg)), 0.0, cos(deg_to_rad(end_yaw_deg)))
	hero._drehe_vor(dir, 0.50)
	var m_n: Array = [Vector3.ZERO, INF]
	for _f: int in range(15):
		await process_frame
		m_n = _waffe_spitze_und_abstand(hero, wolf)
	# Echter Spiel-Übergang: _play(atk_name, 0.08)
	await process_frame
	hero._play(atk_name, 0.08)
	await process_frame
	var m_n1: Array = _waffe_spitze_und_abstand(hero, wolf)
	await process_frame
	var m_n2: Array = _waffe_spitze_und_abstand(hero, wolf)
	await process_frame
	var m_n3: Array = _waffe_spitze_und_abstand(hero, wolf)
	# Abwarten bis die kurze Überblendung (0.20 s) sicher beendet ist und schild_halt sauber abschaltet
	for _k: int in range(7):
		await process_frame
	var tip_n_n1: float = (m_n1[0] as Vector3).distance_to(m_n[0] as Vector3)
	var tip_n1_n2: float = (m_n2[0] as Vector3).distance_to(m_n1[0] as Vector3)
	var min_d_ueb: float = minf(minf(float(m_n[1]), float(m_n1[1])), minf(float(m_n2[1]), float(m_n3[1])))
	var sh_aus: bool = hero.schild_halt == null or not hero.schild_halt.active
	geprueft += 1
	if tip_n_n1 > MAX_UEBERGANG_SPRUNG_M or tip_n1_n2 > MAX_UEBERGANG_SPRUNG_M or min_d_ueb < MIN_ABSTAND_M or not sh_aus:
		fehler += 1
		print("FEHLER DREHWAFFEN333 UEBERGANG %s %s->%s: N->N+1=%.3f m, N+1->N+2=%.3f m (max %.3f m), min_d=%.3f m, sh_aus=%s" % [
			waffe, anim_name, atk_name, tip_n_n1, tip_n1_n2, MAX_UEBERGANG_SPRUNG_M, min_d_ueb, str(sh_aus)
		])
	else:
		print("ok     DREHWAFFEN333 UEBERGANG %s %s->%s: N->N+1=%.3f m, N+1->N+2=%.3f m, min_d=%.3f m, sh_aus=%s" % [
			waffe, anim_name, atk_name, tip_n_n1, tip_n1_n2, min_d_ueb, str(sh_aus)
		])
	hero.set_process(false)
	hero.anim.speed_scale = 1.0
	hero._schild_halten(false)


func _pruefe_waffe(waffe: String) -> void:
	seed(7)
	var p: Node = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	p.ohne_soeldner = true
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	var blatt: Dictionary = p.tables["probe"]["FIGHTER"]["hero"]["hero"]
	blatt["main"] = {
		"id": waffe, "de": waffe, "en": waffe, "atk": 0, "dmg": [1, 6, 0],
		"ranged": false, "reach": false, "two": false,
		"type": "PIERCING" if waffe == "rapier" else "BLUDGEONING" if waffe == "warhammer" else "SLASHING",
	}
	blatt["second"] = null
	blatt["schild"] = "shield"
	p._start(7)
	for _i: int in range(6):
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("SKIP %s (kein Kampf)" % waffe)
		p.queue_free()
		await process_frame
		return
	while kf.verhuellt:
		await process_frame
	kf.mars.set_autopilot(false)
	for f: Variant in kf.mars.all:
		f.auto = false
		f.max_hp = 99999
		f.hp = 99999
	var hero: Variant = kf.figures.get("hero")
	var wolf: Variant = kf.figures.get("wolf2")
	if hero == null or wolf == null or not hero.kauf or not hero._ss():
		print("DREHWAFFEN333 ohne Kauf (%s)" % waffe)
		if is_instance_valid(kf):
			kf.queue_free()
		p.queue_free()
		await process_frame
		return
	for id: String in kf.figures:
		kf.figures[id].visible = (id == "hero" or id == "wolf2")
	hero.set_process(false)
	wolf.set_process(false)
	var end_yaw: float = rad_to_deg(atan2(1.781904 - (-0.192317), -15.60086 - (-15.24034)))
	await _pruefe_fall(hero, wolf, waffe, "Drehen_L", 53.4, end_yaw)
	await _pruefe_fall(hero, wolf, waffe, "Drehen_L", 28.3, end_yaw)
	await _pruefe_fall(hero, wolf, waffe, "Drehen_R", 147.0, end_yaw)
	await _pruefe_uebergang(hero, wolf, waffe, "Drehen_L", 53.4, end_yaw, "SS_SwordAttack1")
	await _pruefe_uebergang(hero, wolf, waffe, "Drehen_L", 53.4, end_yaw, "SS_SwordAttack2")
	await _pruefe_uebergang(hero, wolf, waffe, "Drehen_L", 53.4, end_yaw, "SS_SwordAttack3")
	await _pruefe_uebergang(hero, wolf, waffe, "Drehen_R", 147.0, end_yaw, "SS_SwordAttack3")
	if is_instance_valid(kf):
		kf.queue_free()
	p.queue_free()
	await process_frame
	await process_frame


func _run() -> void:
	for w: String in ["rapier", "warhammer", "longsword"]:
		await _pruefe_waffe(w)
	print("DREHWAFFEN333 %d geprüft, %d Fehler" % [geprueft, fehler])
	quit(fehler)
