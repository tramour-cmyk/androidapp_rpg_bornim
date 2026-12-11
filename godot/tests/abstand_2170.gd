# 2170 Stufe 1 (Abstände A, Chef 01.12., 11:42; DESIGN-GEGNER.md 1): misst je Figur in einem Lauf, nur Messung, kein Spielcode:
# KAPSEL  Halbmesser, Länge, Achse (Welt, m) und Vorderkante (vom Punkt der Figur in Blickrichtung, m)
# ANGRIFF je Angriffsbewegung: Spitze (Waffe: Klinge nach _hieb_bahn; Tier: Kopf, Kiefer, Zunge nach BISS_TEILE, mit Dicke) im
#         Trefferbild (Tier: bite [1], Zweibeiner: hieb [1], Held: kampf_info „kontakt“ sonst HELD_AUFSCHLAG) und weiteste im ganzen
#         Angriff, in Blickrichtung (nach Drehung bite/hieb [2]); Reichweite = Spitze minus Vorderkante
# GANG    Gehen und Rennen (m/s, figur._mps), Länge der Gehschleife (s), Weg je Schleife (m), Schritt = Weg je Schleife / 2
# FERN    wer schießt oder zaubert (fighter.ranged, Zauber): Schussweite am Modell nicht messbar
# START   Lücke Rand zu Rand zwischen nächstem Paar Held/Gegner zu Kampfbeginn (Arena.luecke)
# HOEHE   2188.1: höchster Punkt des gezeichneten Netzes (Haut nach Knochen der jetzigen Pose) im Stand über dem Boden (m), mit
#         und ohne Waffe; KOERPER (Krogg, Grak, Speer): Kasten des Netzes ohne Waffe von oben und Vorderkante daraus, Reichweite
#         neu = Spitze im Trefferbild minus diese Vorderkante (Regelseite 2188, 3 und 9.1)
# Aufruf: godot --headless --path godot -s res://tests/abstand_2170.gd   (mit Kaufmodellen; ohne: FEHLT)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const KAEMPFE := ["RATS", "WOLVES", "GRIMM", "SPIDER", "SCOUT", "GOBLINS", "KOBOLDS", "SHAMANS", "BOARS", "CENTIPEDES",
	"LEECHES", "SLUGS", "BATS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE", "KROGG", "GRAK"]
# Held und Söldner: jede Klasse einmal als Held, einmal als Söldner
const PAARE := [["FIGHTER", "CLERIC"], ["WIZARD", "ROGUE"], ["ROGUE", "WIZARD"], ["CLERIC", "FIGHTER"], ["ROGUE", "WIZARD", "dagger"]]
# Arten mit Kits (figur.gd SKELETT_KITS, WIEDERGAENGER_KITS): so viele Seeds, bis jedes Kit einmal gemessen ist
const KITS := {"SKELETONS": 3, "WIEDERGAENGER3": 3}
const Aufruf = preload("res://kampf/aufruf.gd")
const ANGRIFFE := ["Biss", "Sprungbiss", "Bisskette", "Hauer", "Hieb", "Stich", "Schlag", "Ansturm", "Klaue", "Stachel",
	"SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3"]

const NEU_MESSEN := ["bugbear", "hobgoblin_captain", "skeleton:speer", "kobold", "goblin", "goblin_archer", "goblin_shaman"]     # 2188.1 (c): Krogg, Grak, Speer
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
			await _kampf(k, pa[0], pa[1], 7, pa[2] if pa.size() > 2 else "")
		i += 1
		if KITS.has(k):
			for sd in range(8, 20):
				if gesehen.keys().filter(func(x): return String(x).begins_with(_kit_art(k) + ":")).size() >= int(KITS[k]):
					break
				await _kampf(k, PAARE[0][0], PAARE[0][1], sd)
	print("ABSTAND2170 %d Figuren, %d Angriffe, %d ohne Messung" % [n_fig, n_ang, fehlt])
	quit(0)


func _kit_art(k: String) -> String:
	return "skeleton" if k == "SKELETONS" else "zombie"


func _kampf(k: String, held: String, soeldner: String, seed := 7, waffe := "") -> void:
	var p = Probe.new()
	p.hero_cls = held
	p.merc_cls = soeldner
	p.foe = k
	root.add_child(p)
	await process_frame
	if waffe != "":     # Held mit dieser Waffe (Herkunft der Klasse, Waffe wie aufruf.gd blatt)
		var h := BrsHeld.fuer_spiel("Probe", "Mensch", String(load("res://regeln/brs_kampf.gd").KLASSE_HERKUNFT[held]))
		var b2: Dictionary = Aufruf.blatt(h, {"uid": -9, "base": waffe, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": false})
		var bl: Dictionary = p.tables.probe[held].hero.hero.duplicate()
		bl["main"] = b2["second"]
		p.tables.probe[held].hero.hero = bl
	p._start(seed)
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
		var id := String(f.monster.get("id", ""))
		if id in ["skeleton", "zombie"]:
			return id + ":" + String(o._model_path()).get_file().get_basename().get_slice("-", 1)
		return id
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
	_hoehe(art, o)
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
	# 2170 (Prüfer 15:49): Waffe im Modell, die figur.gd nicht als Waffe kennt (Skelett SM_Sword, SPEER, SM_Shield): nur hier markiert
	if o.fighter.monster != null:
		var mk := 0
		for at in o.model.find_children("*", "BoneAttachment3D", true, false):
			if at.has_meta("was"):
				continue
			for mm in at.find_children("*", "MeshInstance3D", true, false):
				var nm := String(mm.name).to_lower()
				if nm.contains("sword") or nm.contains("speer") or nm.contains("spear") or nm.contains("shield"):
					at.set_meta("was", "shield-im-modell" if nm.contains("shield") else "waffe-im-modell")
					mk += 1
					break
		if mk > 0:
			o.hieb_bahn = {}
			print("WAFFE %s: %d Teile im Modell als Waffe oder Schild markiert" % [art, mk])
	# Angriffe
	var vorn_netz := _koerper(art, o) if art in NEU_MESSEN else NAN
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
		var bahn: Array = _krallen(o, hn, vers) if art.begins_with("zombie") else o._hieb_bahn(hn, vers)
		if art.begins_with("zombie"):
			quelle += ", Krallen (Hand- und Fingerknochen)"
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
			if not is_nan(vorn_netz):
				print("NEU %s %s spitze %.2f vorn_netz %.2f reichweite_neu %.2f (Kapsel: %.2f)" % [art, hn, spitze_t, vorn_netz, spitze_t - vorn_netz, spitze_t - vorn])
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


## Wiedergänger (figur.gd 86–88: Krallen statt Waffe): Weg der Hand- und Fingerknochen je Bild wie _hieb_bahn (Kapseln mit Dicke)
func _krallen(o, hn: String, vers: float) -> Array:
	var out: Array = []
	var sk = o._find(o.model, "Skeleton3D")
	if sk == null or not o.anim.has_animation(hn):
		return out
	var inv := Transform3D(Basis(Vector3.UP, o.rotation.y - vers), o.global_position).affine_inverse()
	var l: float = o.anim.get_animation(hn).length
	o.anim.play(hn, 0.0)
	var t := 0.0
	while t <= l + 0.001:
		o.anim.seek(t, true)
		sk.force_update_all_bone_transforms()
		var kl: Array = []
		for c in o.kapseln():
			var nm := String(c[3]).to_lower() if c.size() > 3 else ""
			if nm.contains("hand") or nm.contains("finger") or nm.contains("claw"):
				kl.append([inv * (c[0] as Vector3), inv * (c[1] as Vector3), c[2]])
		out.append([t, kl, []])
		t += 1.0 / 30.0
	return out


## 2188.1 (c): Netzpunkte der Figur in der jetzigen Pose im eigenen Raum (Blick +z, Boden y 0); ohne_waffe: ohne Teile an
## BoneAttachment3D mit Meta „was“ (Waffe, Schild; figur.gd 822, 853)
func _netz(o, ohne_waffe: bool) -> Array:
	var out: Array = []
	var inv: Transform3D = Transform3D(Basis(Vector3.UP, o.rotation.y), o.global_position).affine_inverse()
	for mi in o.model.find_children("*", "MeshInstance3D", true, false):
		var x := mi as MeshInstance3D
		if not x.is_visible_in_tree() or x.mesh == null:
			continue
		if ohne_waffe:
			var waffe := false
			var n: Node = x
			while n != null and n != o.model:
				if n is BoneAttachment3D and n.has_meta("was"):
					waffe = true
					break
				n = n.get_parent()
			if waffe:
				continue
		var sk := x.get_node_or_null(x.skeleton) as Skeleton3D if x.skin != null else null
		var tr := []
		if sk != null:
			for i in x.skin.get_bind_count():
				var bn := String(x.skin.get_bind_name(i))
				var bi := sk.find_bone(bn) if bn != "" else x.skin.get_bind_bone(i)
				tr.append(inv * sk.global_transform * sk.get_bone_global_pose(maxi(bi, 0)) * x.skin.get_bind_pose(i))
		for s in x.mesh.get_surface_count():
			var a := x.mesh.surface_get_arrays(s)
			var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var B = a[Mesh.ARRAY_BONES]
			var W = a[Mesh.ARRAY_WEIGHTS]
			if sk == null or B == null or W == null or tr.is_empty():
				for v in V:
					out.append(inv * x.global_transform * v)
				continue
			var k := int(B.size() / maxi(V.size(), 1))
			for j in V.size():
				var p := Vector3.ZERO
				var ws := 0.0
				for e in k:
					var wt: float = W[j * k + e]
					if wt <= 0.0:
						continue
					p += (tr[B[j * k + e]] as Transform3D) * V[j] * wt
					ws += wt
				if ws > 0.0:
					out.append(p / ws)
	return out


func _hoehe(art: String, o) -> void:
	var h := -INF
	var ho := -INF
	for p in _netz(o, false):
		h = maxf(h, (p as Vector3).y)
	for p in _netz(o, true):
		ho = maxf(ho, (p as Vector3).y)
	print("HOEHE %s %.2f m (ohne Waffe %.2f m)" % [art, h, ho])


## Krogg, Grak, Speer neu (Regelseite 2188, 9.1): Kasten des Netzes ohne Waffe von oben, Vorderkante = weitester Punkt in Blickrichtung
func _koerper(art: String, o) -> float:
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for p in _netz(o, true):
		lo = lo.min(p)
		hi = hi.max(p)
	if lo.x == INF:
		return NAN
	print("KOERPER %s breite %.2f laenge %.2f vorn_netz %.2f hinten %.2f (Netz ohne Waffe, von oben)" % [art, hi.x - lo.x, hi.z - lo.z, hi.z, lo.z])
	return hi.z
