# 2170 Stufe 1 (Abstände A, Chef 01.12., 11:42; DESIGN-GEGNER.md 1): misst je Figur in einem Lauf, nur Messung, kein Spielcode:
# KAPSEL  Halbmesser, Länge, Achse (Welt, m) und Vorderkante (vom Punkt der Figur in Blickrichtung, m)
# ANGRIFF je Angriffsbewegung: Spitze (Waffe: Klinge nach _hieb_bahn; Tier: Kopf, Kiefer, Zunge nach BISS_TEILE, mit Dicke) im
#         Trefferbild (Tier: bite [1], Zweibeiner: hieb [1], Held: kampf_info „kontakt“ sonst HELD_AUFSCHLAG) und weiteste im ganzen
#         Angriff, in Blickrichtung (nach Drehung bite/hieb [2]); Reichweite = Spitze minus Vorderkante
# GANG    Gehen und Rennen (m/s, figur._mps), Länge der Gehschleife (s), Weg je Schleife (m), Schritt = Weg je Schleife / 2
# FERN    wer schießt oder zaubert (fighter.ranged, Zauber): Schussweite am Modell nicht messbar
# START   Lücke Rand zu Rand zwischen nächstem Paar Held/Gegner zu Kampfbeginn (Arena.luecke)
# Aufruf: godot --headless --path godot -s res://tests/abstand_2170.gd   (mit Kaufmodellen; ohne: FEHLT)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const KAEMPFE := ["RATS", "WOLVES", "GRIMM", "SPIDER", "SCOUT", "GOBLINS", "KOBOLDS", "SHAMANS", "BOARS", "CENTIPEDES",
	"LEECHES", "SLUGS", "BATS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE", "KROGG", "GRAK"]
# Held und Söldner: jede Klasse einmal als Held, einmal als Söldner
const PAARE := [["FIGHTER", "CLERIC"], ["WIZARD", "ROGUE"], ["ROGUE", "WIZARD"], ["CLERIC", "FIGHTER"]]
const ANGRIFFE := ["Biss", "Sprungbiss", "Bisskette", "Hauer", "Hieb", "Stich", "Schlag", "Ansturm", "Klaue", "Stachel",
	"SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3"]

var gesehen := {}
var n_fig := 0
var n_ang := 0
var fehlt := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var i := 0
	for k in KAEMPFE:
		for pa in (PAARE if i == 0 else [PAARE[0]]):
			await _kampf(k, pa[0], pa[1])
		i += 1
	print("ABSTAND2170 %d Figuren, %d Angriffe, %d ohne Messung" % [n_fig, n_ang, fehlt])
	quit(0)


func _kampf(k: String, held: String, soeldner: String) -> void:
	var p = Probe.new()
	p.hero_cls = held
	p.merc_cls = soeldner
	p.foe = k
	root.add_child(p)
	await process_frame
	p._start(7)
	for j in 21:
		await process_frame
	var kf = p.fight
	if kf == null:
		print("FEHLT Kampf %s" % k)
		fehlt += 1
	else:
		_start(k, kf)
		for o in kf.figures.values():
			var art: String = _art(o)
			if gesehen.has(art):
				continue
			gesehen[art] = true
			_figur(art, o)
		kf.queue_free()
	p.queue_free()
	for j in 3:
		await process_frame


func _art(o) -> String:
	var f = o.fighter
	if f.monster != null:
		return String(f.monster.get("id", ""))
	var w = o._in_hand() if o.has_method("_in_hand") else null
	return "%s:%s:%s" % ["held" if f.id == "hero" else "soeldner", String(f.hero.get("cls", "")) if f.hero != null else "", String(w.id) if w != null else "-"]


## Vorderkante: weitester Punkt des Kastens (Welt) in Blickrichtung vor dem Punkt der Figur; Held und Söldner HERO_R
func _vorn(o) -> float:
	if o.fighter.monster == null:
		return o.HERO_R
	var b: AABB = o.kapsel_kasten()
	var fw := Basis(Vector3.UP, o.rotation.y) * Vector3.BACK
	var m := -INF
	for c in 8:
		var q: Vector3 = o.global_transform * b.get_endpoint(c) - o.global_position
		m = maxf(m, q.x * fw.x + q.z * fw.z)
	return m


func _figur(art: String, o) -> void:
	n_fig += 1
	var s := absf(o.scale.x)
	var r: float = o.umriss_r() * s
	var l: float = o.kapsel_laenge() * s
	var b: AABB = o.kapsel_kasten() if o.fighter.monster != null else AABB()
	var achse := "kreis" if o.fighter.monster == null else ("quer" if b.size.x >= b.size.z else "laengs")
	var vorn := _vorn(o)
	print("KAPSEL %s r %.2f laenge %.2f achse %s vorn %.2f massstab %.2f" % [art, r, l, achse, vorn, s])
	# Gang
	if o.anim != null and o.anim.has_animation("Gehen"):
		var lz: float = o.anim.get_animation("Gehen").length
		var vg: float = o._mps("Gehen")
		var vr: float = o._mps("Rennen") if o.anim.has_animation("Rennen") else 0.0
		var tg: float = float(o.tempo.get("Gehen", 1.0))
		var zyk := vg * lz / tg
		print("GANG %s gehen %.2f m/s rennen %.2f m/s schleife %.2f s weg_je_schleife %.2f m schritt %.2f m" % [art, vg, vr, lz / tg, zyk, zyk / 2.0])
	else:
		print("GANG %s ohne Gehen" % art)
		fehlt += 1
	# Fern
	var rw = o._in_hand() if o.fighter.monster == null and o.has_method("_in_hand") else null
	if o.fighter.ranged() or (rw != null and bool(rw.ranged)):
		print("FERN %s %s: Schussweite am Modell nicht messbar" % [art, String(rw.id) if rw != null else "Fernangriff"])
	if o.fighter.hero != null and o.fighter.hero.get("spells") is Array and not (o.fighter.hero.spells as Array).is_empty():
		print("FERN %s Zauber %s: Schussweite am Modell nicht messbar" % [art, o.fighter.hero.spells])
	# Angriffe
	var hat := false
	for hn in ANGRIFFE:
		if o.anim == null or not o.anim.has_animation(hn):
			continue
		var t_hit := -1.0
		var vers := 0.0
		var quelle := ""
		var stand := NAN     # Stand im Spiel beim Aufschlag: Punkt der Figur bis Rand des Ziels (angriffsplatz_m ohne Absetzen)
		if o.fighter.monster == null:
			t_hit = float(o.kampf_info.get("kontakt", {}).get(hn, o.HELD_AUFSCHLAG))
			quelle = "kontakt" if o.kampf_info.get("kontakt", {}).has(hn) else "HELD_AUFSCHLAG"
		elif o.bite.has(hn) or (hn == "Hauer" and o.bite.has("Biss")):
			var bk: String = hn if o.bite.has(hn) else "Biss"     # figur ALIAS: Biss spielt Hauer
			t_hit = float(o.bite[bk][1])
			vers = deg_to_rad(float(o.bite[bk][2]))
			quelle = "bite " + bk
			stand = float(o.bite[bk][0]) * o.model.scale.x - float(o.SCHNAUZE_NAEHER.get(o.art(), 0.0))
		elif o.hieb.size() >= 3 and hn == "Hieb":
			t_hit = float(o.hieb[1])
			vers = deg_to_rad(float(o.hieb[2]))
			quelle = "hieb"
			stand = float(o.hieb[0]) * o.model.scale.x - o.AXT_IM_RAND
		var bahn: Array = o._hieb_bahn(hn, vers)
		var spitze_t := -INF
		var spitze_max := -INF
		var t_max := 0.0
		var best_dt := INF
		for st in bahn:
			var vor := -INF
			for w in st[1]:
				vor = maxf(vor, maxf((w[0] as Vector3).z, (w[1] as Vector3).z) + float(w[2]))
			if vor == -INF:
				continue
			if vor > spitze_max:
				spitze_max = vor
				t_max = float(st[0])
			if t_hit >= 0.0 and absf(float(st[0]) - t_hit) < best_dt:
				best_dt = absf(float(st[0]) - t_hit)
				spitze_t = vor
		var st_txt := "stand -" if is_nan(stand) else "stand %.2f reichweite_stand %.2f" % [stand, stand - vorn]
		if spitze_max == -INF:
			print("ANGRIFF %s %s treffer %.2f s (%s) keine Spitze (Bahn %d Bilder, keine Kopf- oder Kieferknochen) | %s" % [art, hn, t_hit, quelle, bahn.size(), st_txt])
			if is_nan(stand):
				fehlt += 1
				continue
		elif t_hit < 0.0:
			print("ANGRIFF %s %s ohne Trefferzeit | weiteste %.2f bei %.2f s reichweite %.2f | %s" % [art, hn, spitze_max, t_max, spitze_max - vorn, st_txt])
		else:
			print("ANGRIFF %s %s treffer %.2f s (%s) spitze %.2f reichweite %.2f | weiteste %.2f bei %.2f s reichweite %.2f | %s" % [
				art, hn, t_hit, quelle, spitze_t, spitze_t - vorn, spitze_max, t_max, spitze_max - vorn, st_txt])
		hat = true
		n_ang += 1
	if not hat:
		print("ANGRIFF %s: kein Nahangriff gemessen" % art)


func _start(k: String, kf) -> void:
	var held := []
	var feind := []
	for o in kf.figures.values():
		(feind if o.fighter.monster != null else held).append(o)
	var best := INF
	for a in held:
		for b in feind:
			best = minf(best, Arena.kapsel_abstand(a.umriss_kapsel(), b.umriss_kapsel()))
	print("START %s luecke %.2f m (Kapsel zu Kapsel, nächstes Paar, %d gegen %d)" % [k, best, held.size(), feind.size()])
