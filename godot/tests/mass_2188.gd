# 2188.4 (Chef 05.12.: „messen alles mal sauber durch“): Maße der Kaufmodelle für die Ebene, nur Messung, kein Spielcode.
# Je Figur das Netz (CPU-Skinning wie abstand_2170 _netz) im eigenen Raum (Blick +z, Boden y 0):
# FORM    in Haltung Stehen (Ruhelage): Körper ohne Ausrüstung von oben (breite, vorn, hinten), daraus Kapsel wie kapsel_kasten
#         (r = halbe kurze Seite, laenge = Differenz, achse, vorn); dazu mit Schild (vorn, seitlich); daneben die Form der Ebene heute
# ANGRIFF je Angriffsbewegung Bild für Bild (30/s): Spitze (weitester Punkt in Blickrichtung, Ausrüstung oder Körper) im Trefferbild
#         und weiteste, Reichweite = Spitze minus vorn (neu); Körper ohne Ausrüstung: wie weit er über vorn hinaus vorschießt;
#         Winkel (Grad, 0 vorn, + links) der Spitze über alle Bilder, in denen sie vor der Form liegt
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/mass_2188.gd   (mit Kaufmodellen)
# WAFFE=<Kennung>: nur der Held mit dieser Waffe (tools/sim444/waffe_messen.py). Ende mit Fehlercode, wenn etwas nicht gemessen ist
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Haut = preload("res://tests/haut_438a.gd")
const Figur = preload("res://kampf/figur.gd")
const KAEMPFE := ["WOLVES", "RATS", "GRIMM", "SPIDER", "SCOUT", "GOBLINS", "KOBOLDS", "SHAMANS", "BOARS", "CENTIPEDES",
	"LEECHES", "SLUGS", "BATS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE", "KROGG", "GRAK"]
const PAARE := [["FIGHTER", "CLERIC"], ["WIZARD", "ROGUE"], ["ROGUE", "WIZARD"], ["CLERIC", "FIGHTER"], ["ROGUE", "WIZARD", "dagger"], ["FIGHTER", "CLERIC", "spear"], ["FIGHTER", "CLERIC", "greatsword"], ["FIGHTER", "CLERIC", "greataxe"], ["FIGHTER", "CLERIC", "maul"], ["FIGHTER", "CLERIC", "halberd"]]
const KITS := {"SKELETONS": 3, "WIEDERGAENGER3": 3}
const ANGRIFFE := ["Biss", "Sprungbiss", "Bisskette", "Hauer", "Hieb", "Stich", "Schlag", "Ansturm", "Klaue", "Stachel",
	"Prankenhieb", "SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3", "Dolch_oben", "Stab_vor", "Stab_sprung", "P1_AttackA", "P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz", "P1_AttackC"]
const MAX_PUNKTE := 3000     # Netzpunkte je Fläche (Rechenzeit); Waffen und Schilde haben weniger, ganz gezählt
var gesehen := {}
var formen := {}     # Schlüssel -> die in diesem Lauf gemessene Form (FORMJ)
var nicht_gemessen := 0
var nur_waffe := OS.get_environment("WAFFE")
var diag := OS.get_environment("DIAG") != ""


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	if nur_waffe != "":
		await _kampf("WOLVES", held_mit(PAARE, nur_waffe), "CLERIC", 7, nur_waffe)
		_ende()
		return
	var i := 0
	var liste: Array = KAEMPFE if OS.get_environment("GEGNER") == "" else OS.get_environment("GEGNER").split(",")
	for k in liste:
		for pa in (PAARE if i == 0 else [PAARE[0]]):
			await _kampf(k, pa[0], pa[1], 7, pa[2] if pa.size() > 2 else "")
		i += 1
		if KITS.has(k):
			for sd in range(8, 20):
				var pre := "skeleton:" if k == "SKELETONS" else "zombie:"
				if gesehen.keys().filter(func(x): return String(x).begins_with(pre)).size() >= int(KITS[k]):
					break
				await _kampf(k, PAARE[0][0], PAARE[0][1], sd)
	_ende()


func _ende() -> void:
	print("MASS2188 %d Figuren, %d nicht gemessen" % [gesehen.size(), nicht_gemessen])
	quit(1 if nicht_gemessen > 0 else 0)


func _fehlt(was: String) -> void:
	nicht_gemessen += 1
	print("FEHLT ", was)


## die Klasse, mit der die Waffe [waffe] gemessen wird: wie in [paare], sonst der Kämpfer
static func held_mit(paare: Array, waffe: String) -> String:
	for pa: Array in paare:
		if pa.size() > 2 and pa[2] == waffe:
			return pa[0]
	return "FIGHTER"


func _kampf(k: String, held: String, soeldner: String, seed := 7, waffe := "") -> void:
	var p = Probe.new()
	p.hero_cls = held
	p.merc_cls = soeldner
	p.foe = k
	root.add_child(p)
	await process_frame
	if waffe != "":
		var h := BrsHeld.fuer_spiel("Probe", "Mensch", String(load("res://regeln/brs_kampf.gd").KLASSE_HERKUNFT[held]))
		var b2: Dictionary = Aufruf.blatt(h, {"uid": -9, "base": waffe, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null})
		var bl: Dictionary = p.tables.probe[held].hero.hero.duplicate()
		bl["main"] = b2["second"]
		p.tables.probe[held].hero.hero = bl
	p._start(seed)
	for j in 21:
		await process_frame
	var kf = p.fight
	if kf == null:
		_fehlt("Kampf %s" % k)
	else:
		for o in kf.figures.values():
			var art := _art(o)
			if gesehen.has(art) or (nur_waffe != "" and o.fighter.id != "hero"):
				continue
			gesehen[art] = true
			_figur(art, o)
		if waffe != "":     # ohne Waffe in der Hand misst der Lauf nur den Körper und die Faust
			var kh := "held:%s:%s" % [held, waffe]
			if not formen.has(kh):
				_fehlt("%s: keine Form, gesehen %s" % [kh, gesehen.keys()])
			elif (formen[kh]["kampf"]["waffe"] as Array).is_empty():
				_fehlt("%s: keine Waffe in der Hand" % kh)
			elif (formen[kh]["angriffe"] as Dictionary).is_empty():
				_fehlt("%s: kein Hieb" % kh)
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
	return "%s:%s:%s" % ["held" if f.id == "hero" else "soeldner", String(f.hero.get("cls", "")) if f.hero != null else "",
		String(w.id) if w != null else "-"]


## Netzpunkte in der jetzigen Pose im eigenen Raum: {koerper: [], schild: [], waffe: []}. Ausrüstung = Netze unter einem
## BoneAttachment3D, deren Name nach Waffe oder Schild klingt (Haare und Hüte zählen zum Körper)
func _netz(o) -> Dictionary:
	var out := {"koerper": [], "schild": [], "waffe": [], "schwanz": []}
	var inv: Transform3D = Transform3D(Basis(Vector3.UP, o.rotation.y), o.global_position).affine_inverse()
	for mi in o.model.find_children("*", "MeshInstance3D", true, false):
		var x := mi as MeshInstance3D
		if not x.is_visible_in_tree() or x.mesh == null:
			continue
		var teil := "koerper"
		var at: BoneAttachment3D = null
		var n: Node = x
		while n != null and n != o.model:
			if n is BoneAttachment3D:
				at = n
				break
			n = n.get_parent()
		var nm := (String(x.name) + " " + (String(at.name) if at else "")).to_lower()
		if at != null:
			if at.has_meta("was"):
				teil = "schild" if String(at.get_meta("was")).contains("shield") or String(at.get_meta("was")).contains("schild") else "waffe"
			if nm.contains("shield") or nm.contains("schild"):
				teil = "schild"
			elif teil == "koerper" and (nm.contains("sword") or nm.contains("speer") or nm.contains("spear") or nm.contains("staff")
					or nm.contains("waffe") or nm.contains("axe") or nm.contains("dagger") or nm.contains("bow") or nm.contains("scimitar")
					or nm.contains("club") or nm.contains("mace")):
				teil = "waffe"
		var sk := x.get_node_or_null(x.skeleton) as Skeleton3D if x.skin != null else null
		var tr := []
		var schwanz := []
		if sk != null:
			for i in x.skin.get_bind_count():
				var bn := String(x.skin.get_bind_name(i))
				var bi := sk.find_bone(bn) if bn != "" else x.skin.get_bind_bone(i)
				var bname := sk.get_bone_name(maxi(bi, 0)).to_lower()
				schwanz.append(bname.contains("tail") or bname.contains("schwanz"))
				tr.append(inv * sk.global_transform * sk.get_bone_global_pose(maxi(bi, 0)) * x.skin.get_bind_pose(i))
		# starre Teile an einem Knochen: Lage aus der Pose des Knochens (der Anhang folgt dem Seek erst im nächsten Bild)
		var starr := inv * x.global_transform
		if sk == null and at != null:
			var ask := at.get_parent() as Skeleton3D
			if ask == null and at.has_method("get_external_skeleton"):
				ask = at.get_node_or_null(at.get_external_skeleton()) as Skeleton3D
			if ask != null and at.bone_idx >= 0:
				starr = inv * ask.global_transform * ask.get_bone_global_pose(at.bone_idx) * (at.global_transform.affine_inverse() * x.global_transform)
		var n0: int = out[teil].size()
		for s in x.mesh.get_surface_count():
			var a := x.mesh.surface_get_arrays(s)
			var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var schritt := maxi(1, V.size() / MAX_PUNKTE)
			var B = a[Mesh.ARRAY_BONES]
			var W = a[Mesh.ARRAY_WEIGHTS]
			if sk == null or B == null or W == null or tr.is_empty():
				for j in range(0, V.size(), schritt):
					out[teil].append(starr * V[j])
				continue
			var kk := int(B.size() / maxi(V.size(), 1))
			for j in range(0, V.size(), schritt):
				var p := Vector3.ZERO
				var ws := 0.0
				var wmax := 0.0
				var ist_schwanz := false
				for e in kk:
					var wt: float = W[j * kk + e]
					if wt <= 0.0:
						continue
					p += (tr[B[j * kk + e]] as Transform3D) * V[j] * wt
					ws += wt
					if wt > wmax:
						wmax = wt
						ist_schwanz = schwanz[B[j * kk + e]]
				if ws > 0.0:
					out["schwanz" if ist_schwanz and teil == "koerper" else teil].append(p / ws)
		if diag:
			var kb := _kasten(out[teil].slice(n0))
			print("DIAG %s %s skin=%s sk=%s x %.2f..%.2f z %.2f..%.2f" % [teil, x.name, x.skin != null, sk != null, kb[0].x, kb[1].x, kb[0].y, kb[1].y])
	return out


func _kasten(pts: Array) -> Array:
	var lo := Vector2(INF, INF)
	var hi := -lo
	for q in pts:
		var v := q as Vector3
		if v.y < 0.02:
			continue
		lo = lo.min(Vector2(v.x, v.z))
		hi = hi.max(Vector2(v.x, v.z))
	return [lo, hi]


const MESS_STELLE_S := 0.0     # Stelle der Bewegung, an der _halte misst
const HALTUNGEN := {"POUNCE": "Hocke"}
func _halte(o, name: String) -> bool:
	if o.anim == null or not o.anim.has_animation(name):
		return false
	o.anim.play(name, 0.0)
	o.anim.seek(MESS_STELLE_S, true)
	var sk = o._find(o.model, "Skeleton3D")
	if sk:
		sk.force_update_all_bone_transforms()
	return true


func _figur(art: String, o) -> void:
	var halt := "Stehen"
	for h in (["SS_IdleCombat"] if o.fighter.monster == null and o._ss() else []) + ([o._zwei_ruhe()] if o.fighter.monster == null and o.has_method("_zweihand_schwert") and o._zweihand_schwert() else []) + ([o.BOGEN_RUHE] if o._bogen_haltung() else []) + ["Kampfstehen", "Pro_Sword_Idle", "Stehen", "Ruhelage"]:
		if o.anim and o.anim.has_animation(h):
			halt = h
			break
	# Hülle über die ganze Schleife der Haltung (Atmen, Wiegen), 8 Bilder
	var nz := {"koerper": [], "schild": [], "waffe": [], "schwanz": []}
	if _halte(o, halt):
		var lz: float = o.anim.get_animation(halt).length
		var skh = o._find(o.model, "Skeleton3D")
		for i in 8:
			o.anim.seek(lz * i / 8.0, true)
			if skh:
				skh.force_update_all_bone_transforms()
			var n1 := _netz(o)
			for t in nz:
				nz[t].append_array(n1[t])
	else:
		halt = "jetzige Haltung"
		nz = _netz(o)
	var kb := _kasten(nz["koerper"])
	var lo: Vector2 = kb[0]
	var hi: Vector2 = kb[1]
	if lo.x == INF:
		_fehlt("FORM %s: kein Netz" % art)
		return
	var sx := hi.x - lo.x
	var sz := hi.y - lo.y
	var r := 0.5 * minf(sx, sz)
	var vorn := hi.y
	var mit := _kasten(nz["koerper"] + nz["schild"])
	var key := Arena.modell(o.fighter)
	var kk: Dictionary = Arena.kapsel_von(String(Arena.w().get("kit_wie", {}).get(key, key))) if key != "" else {}
	var heute := "keine" if kk.is_empty() else "r %.2f laenge %.2f achse %s vorn %.2f" % [float(kk["r"]), float(kk["laenge"]), kk["achse"], float(kk["vorn"])]
	var sw := _kasten(nz["schwanz"])
	var schw := "-" if (sw[0] as Vector2).x == INF else "hinten %.2f" % (sw[0] as Vector2).y
	print("FORM %s haltung %s | koerper breite %.2f (x %.2f..%.2f) vorn %.2f hinten %.2f -> kapsel r %.2f laenge %.2f achse %s vorn %.2f | mit schild vorn %.2f x %.2f..%.2f | ebene heute %s | skala %.2f" % [
		art, halt, sx, lo.x, hi.x, vorn, lo.y, r, absf(sx - sz), "quer" if sx >= sz else "laengs", vorn,
		(mit[1] as Vector2).y, (mit[0] as Vector2).x, (mit[1] as Vector2).x, heute, absf(o.scale.x)])
	print("FORMX %s schwanz %s" % [art, schw])
	_ruhe(art, o, nz["koerper"], vorn)
	_formj(art, o, halt)     # zuerst die Form: die Reichweite gilt beim Aufschlag, den dieser Lauf gemessen hat
	_angriffe(art, o, vorn)


## 2188.4 Sichtung (Chef 07.12., 17:04, Punkt 7, wolf_mess_438 „Wolf in Wolf“): die Form über alle Ruhehaltungen, der größte Umriss gilt;
## vorn bleibt die Kampfhaltung (Reichweiten der Angriffe aus der Kampfhaltung, Spitze minus vorn): Zeile FORMRUHE
## Chef 07.12., 17:23 (b): die Haltungen, die die Figur im Kampf in Ruhe zeigt (figur.gd _ruhebewegung: Grundhaltung Stehen oder Hocke,
## dazu RUHE, RUHE_HECHELN, RUHE_DAZU), ohne Umsehen (der Kopf schwenkt zur Seite, das Bild prüft die Seite, figur.gd _umsehen_frei);
## Held und Söldner zeigen nur ihre Kampfhaltung (Form unverändert)
const UMSEHEN := ["Umsehen", "HockeUmsehenL", "HockeUmsehenR"]
func _ruhe(art: String, o, kampf_pts: Array, vorn_kampf: float) -> void:
	var pts: Array = kampf_pts.duplicate()
	var hs: Array = []
	var hs_pts := {}
	var skh = o._find(o.model, "Skeleton3D")
	var ruhe: Array = []
	if o.fighter.monster != null and o.anim and (o.anim.has_animation("Lefzen") or o.anim.has_animation("Umsehen") or o.anim.has_animation("Lauern")):
		for g in ["Stehen", "Hocke"]:
			ruhe += [g] + o.RUHE[g] + [o.RUHE_HECHELN[g]]
		ruhe += o.RUHE_DAZU.get(o.art(), [])
		if o.anim.has_animation(o.scharren_name()):
			ruhe.append(o.scharren_name())
	for h in ruhe:
		if h in UMSEHEN or h == "Scharren":
			continue
		if not _halte(o, h):
			continue
		hs.append(h)
		var lz: float = o.anim.get_animation(h).length
		for i in 8:
			o.anim.seek(lz * i / 8.0, true)
			if skh:
				skh.force_update_all_bone_transforms()
			var nk: Array = _netz(o)["koerper"]
			pts.append_array(nk)
			if OS.get_environment("RUHE_JE") != "" and i == 0:
				hs_pts[h] = []
			if OS.get_environment("RUHE_JE") != "":
				hs_pts[h].append_array(nk)
	for h in hs_pts:
		var kh := _kasten(hs_pts[h])
		print("RUHEJE %s %s x %.2f..%.2f z %.2f..%.2f" % [art, h, (kh[0] as Vector2).x, (kh[1] as Vector2).x, (kh[0] as Vector2).y, (kh[1] as Vector2).y])
	var kb := _kasten(pts)
	var lo: Vector2 = kb[0]
	var hi: Vector2 = kb[1]
	if lo.x == INF:
		return
	var sx := hi.x - lo.x
	# vorn bleibt die Kampfhaltung; die Länge reicht von vorn bis zur hintersten Stelle aller Ruhehaltungen
	var sz := vorn_kampf - lo.y
	var r := 0.5 * minf(sx, sz)
	print("FORMRUHE %s haltungen %s | breite %.2f (x %.2f..%.2f) vorn %.2f (ruhe %.2f) hinten %.2f -> kapsel r %.2f laenge %.2f achse %s vorn %.2f" % [
		art, ",".join(hs), sx, lo.x, hi.x, vorn_kampf, hi.y, lo.y, r, absf(sx - sz), "quer" if sx >= sz else "laengs", vorn_kampf])


func _angriffe(art: String, o, vorn: float) -> void:
	var sk = o._find(o.model, "Skeleton3D")
	var hat := false
	for hn in ANGRIFFE:
		if o.anim == null or not o.anim.has_animation(hn):
			continue
		var t_hit := -1.0
		if o.fighter.monster == null:
			t_hit = float(o.kampf_info.get("kontakt", {}).get(hn, o.HELD_AUFSCHLAG))
			# Zweihandwaffen (Bello 31.12.): im Spiel gilt für sie der Aufschlag der Ebene (figur.gd _ebene_angriff, form_je_art „t“), nicht
			# die Kontaktzeit des Stabs (stab.json: sein tiefster Punkt, 0,07 bis 0,10 s später)
			if o._zweihand_schwert() and hn in o._zwei_hiebe():
				var an: Dictionary = (formen.get(art, Arena.form_figur(o.fighter)) as Dictionary).get("angriffe", {})
				if not an.has(hn):
					_fehlt("%s %s: kein Aufschlag gemessen" % [art, hn])
					continue
				t_hit = float(an[hn]["t"])
		elif o.bite.has(hn) or (hn == "Hauer" and o.bite.has("Biss")):
			t_hit = float(o.bite[hn if o.bite.has(hn) else "Biss"][1])
		elif o.hieb.size() >= 3 and hn == "Hieb":
			t_hit = float(o.hieb[1])
		var l: float = o.anim.get_animation(hn).length
		o.anim.play(hn, 0.0)
		var t := 0.0
		var sp_t := -INF
		var dt_best := INF
		var sp_max := -INF
		var t_max := 0.0
		var koerper_max := -INF
		var w_lo := INF
		var w_hi := -INF
		while t <= l + 0.001:
			o.anim.seek(t, true)
			if sk:
				sk.force_update_all_bone_transforms()
			var nz := _netz(o)
			var spitze := -INF
			var spitze_p := Vector3.ZERO
			for teil in ["koerper", "waffe", "schwanz"]:
				for q in nz[teil]:
					var v := q as Vector3
					if v.y < 0.02:
						continue
					if v.z > spitze:
						spitze = v.z
						spitze_p = v
					if teil != "waffe":
						koerper_max = maxf(koerper_max, v.z)
					# Winkel: Punkte der Ausrüstung (oder bei Tieren des Körpers), die vor der Form liegen
					if v.z > vorn + 0.05 and (teil == "waffe" or nz["waffe"].is_empty()):
						var wg := rad_to_deg(atan2(v.x, v.z))
						w_lo = minf(w_lo, wg)
						w_hi = maxf(w_hi, wg)
			if spitze > sp_max:
				sp_max = spitze
				t_max = t
			if t_hit >= 0.0 and absf(t - t_hit) < dt_best:
				dt_best = absf(t - t_hit)
				sp_t = spitze
			t += 1.0 / 30.0
		var winkel := "-" if w_lo == INF else "%d..%d" % [roundi(w_lo), roundi(w_hi)]
		print("ANGRIFF %s %s treffer %.2f s reichweite_treffer %.2f | weiteste %.2f bei %.2f s | koerper_vor %.2f | winkel %s" % [
			art, hn, t_hit, sp_t - vorn if sp_t > -INF else NAN, sp_max - vorn, t_max, koerper_max - vorn, winkel])
		hat = true
	if not hat:
		print("ANGRIFF %s: kein Nahangriff" % art)


## 2.3 Vorstoß B (Chef 10.12., 06:09): die Körperform je Figur für die Ebene (werte.json arena.form_je_art, eingetragen von
## tools/sim444/form_eintragen.py). Zeile FORMJ <Schlüssel wie kapsel_je_art> <JSON>. Kapseln [vor, seit, hoch, vor, seit, hoch, r]
## in m im eigenen Raum (vor = Blickrichtung, seit = eigenes +x, hoch über dem Boden), gemessen wie das Bild sie bisher selbst
## las (figur.gd koerper, schild_kapseln, klingen_kapseln, stab_kapseln, _hieb_bahn):
## koerper: Körper als Ziel in der Kampfhaltung, ab KOERPER_AB Halbmesser (Rumpf, Kopf, Schenkel; ohne Läufe, Finger, Schwanz); glieder: Unterschenkel und Arme des Menschen (438a)
## schild, waffe: je Haltung „kampf“ (Grundhaltung) und „abwehr“ (Schild vorgestoßen, Mitte von SS_BlockMedium1)
## angriffe: je Angriffsbewegung das Bild, in dem die Spitze am weitesten vorn ist: spitze (Klinge oder Kopf, Kiefer, Zunge) und
## leib (der eigene Körper mit Schild in diesem Bild)
const KOERPER_AB := 0.075
## 438a (Chef 11.12., 08:30: „Würfel und Geometrie der Ebene müssen eins sein“; Fund: der Körper des Helden endete bei 0,44 m, Ratte,
## Spinne, Hundertfüßer und Egel erreichten ihn nie): die Glieder des Menschen als Ziel, Unterschenkel und Arme; der Schildarm nicht
## (er liegt hinter dem Schild). Knochen und Dicke wie figur.gd MENSCH_KAPSELN
const GLIEDER := [["calf_l", "foot_l", 0.06], ["calf_r", "foot_r", 0.06], ["upperarm_r", "lowerarm_r", 0.06], ["lowerarm_r", "hand_r", 0.05]]
const GLIEDER_OHNE_SCHILD := [["upperarm_l", "lowerarm_l", 0.06], ["lowerarm_l", "hand_l", 0.05]]
const BEINE_SONST := {
	"skeleton": [["SkeletonKnight_ L Thigh", "SkeletonKnight_ L Calf", 0.08], ["SkeletonKnight_ R Thigh", "SkeletonKnight_ R Calf", 0.08],
		["SkeletonKnight_ L Calf", "SkeletonKnight_ L Foot", 0.06], ["SkeletonKnight_ R Calf", "SkeletonKnight_ R Foot", 0.06]],
	"zombie": [["thigh_l", "calf_l", 0.08], ["thigh_r", "calf_r", 0.08], ["calf_l", "foot_l", 0.06], ["calf_r", "foot_r", 0.06]],
}
const MAUL_SEIT := 0.15     # so weit seitlich der Mitte zählt das Netz als Maul (Messvorschrift, aufschlag_438a.gd)


## Netz der Figur im Bild [t] der Bewegung [hn]: [vorderster Punkt in der Mitte (seit, hoch, vor), halbe Breite dort auf 2 cm Tiefe]
func _maul(o, hn: String, t: float) -> Array:
	o.anim.play(hn, 0.0)
	o.anim.seek(t, true)
	var sk = o._find(o.model, "Skeleton3D")
	if sk:
		sk.force_update_all_bone_transforms()
	var pts: Array = _netz(o)["koerper"]
	var vorn := Vector3(0, 0, -INF)
	for q in pts:
		if absf((q as Vector3).x) <= MAUL_SEIT and (q as Vector3).z > vorn.z:
			vorn = q
	var halb := 0.0
	for q in pts:
		if absf((q as Vector3).x) <= MAUL_SEIT and (q as Vector3).z >= vorn.z - 0.02:
			halb = maxf(halb, absf((q as Vector3).x))
	return [vorn, halb]


## Stoß (Chef 30.12.): der Drehpunkt, um den die Ebene die Waffenlinie neigt (Knochen regeln/stich.json neigung.knochen), im Bild des
## Aufschlags [t] der Bewegung [hn] samt ihrem Höhenprofil, im Raum der Form [vor, seit, hoch] (um [bw] gedreht wie die Bahn)
func _dreh(o, hn: String, t: float, bw: float, halt: String) -> Array:
	var sk := o._find(o.model, "Skeleton3D") as Skeleton3D
	o.anim.play(hn, 0.0)
	o.anim.seek(t, true)
	sk.force_update_all_bone_transforms()
	if o.stoss_hoehe != null and bool(o.stoss_hoehe.active):
		o.stoss_hoehe.anwenden(sk, hn, o.stoss_hoehe.gewicht_bei(hn, t))
	var b := sk.find_bone(String((o.stich_regel.get("neigung", {}) as Dictionary).get("knochen", "")))
	var p: Vector3 = Transform3D(Basis(Vector3.UP, o.rotation.y - bw), o.global_position).affine_inverse() * (sk.global_transform * sk.get_bone_global_pose(b).origin)
	_halte(o, halt)
	return [snappedf(p.z, 0.01), snappedf(p.x, 0.01), snappedf(p.y, 0.01)]


func _glieder(o) -> Array:
	var out := []
	var sk := o._find(o.model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return out
	var s: float = absf(o.model.global_transform.basis.get_scale().x) if o.fighter.monster != null else 1.0
	var liste: Array = GLIEDER + ([] if o._ss() else GLIEDER_OHNE_SCHILD) if o.fighter.monster == null \
			else BEINE_SONST.get(String(o.fighter.monster.get("id", "")), [])
	for c: Array in liste:
		var i0 := sk.find_bone(c[0])
		var i1 := sk.find_bone(c[1])
		if i0 >= 0 and i1 >= 0:
			out.append([sk.global_transform * sk.get_bone_global_pose(i0).origin, sk.global_transform * sk.get_bone_global_pose(i1).origin, float(c[2]) * s])
	return out
const BISS_BAHN_BILDER := 8.0
const GANG_BILDER := 4     # 438a Teil 2: so viele Bilder des Gangs zählen mit ihrer Schnauze zur Spitze des Bisses
const BISS_BAHN_M := 0.25     # 438a Teil 2: so weit hinter der weitesten Stelle zählt die Schnauze eines Beißers noch zur Spitze
const STICHE := ["P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz"]     # Chef 20.12.: nur die letzten STICH_M der Klinge treffen
const STICH_M := 0.15
const NUR_DOLCH := ["Dolch_oben"]     # (9) 170 (Chef 16.12., 16:37): nur Held und Gefährten mit Dolch
const NUR_STAB := ["Stab_vor", "Stab_sprung"]     # Paderborn 175 C (Chef 17.12., 08:15 „beides genau als Abwechslung“): wer einen Stab führt, nur diese
const FORM_ANGRIFFE := ["Biss", "Sprungbiss", "Bisskette", "Hauer", "Hieb", "Prankenhieb", "SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3", "Dolch_oben", "Stab_vor", "Stab_sprung", "P1_AttackA", "P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz", "P1_AttackC"]     # Hauer: Mannheim 16.12. (Wildschwein hatte keine Angriffsform)
## Waffe und Glieder von [o] in der jetzigen Haltung mit gesenkter Klinge; danach steht die Haltung wieder wie vorher
func _tief(o, sk, lok: Callable, inv: Transform3D) -> Dictionary:
	var vorher := []
	for bi in (sk as Skeleton3D).get_bone_count():
		vorher.append((sk as Skeleton3D).get_bone_pose(bi))
	o.klinge_tief.senke(sk, 1.0)
	(sk as Skeleton3D).force_update_all_bone_transforms()
	var out := {"waffe": lok.call(o.klingen_kapseln() + o.stab_kapseln(), inv), "glieder": lok.call(_glieder(o), inv)}
	for bi in (sk as Skeleton3D).get_bone_count():
		(sk as Skeleton3D).set_bone_pose(bi, vorher[bi])
	(sk as Skeleton3D).force_update_all_bone_transforms()
	return out


## (9) Oldenburg 16.12. (Chef 16.12., 13:44 „der Rumpf von Grimmzahn … eine Tonne, wo dann die Beine dran hängen“; 13:46 „wenn ich ihn
## mit dem Dolch treffe und es spritzt Blut, ist mir das ziemlich wurscht wo“): bei diesen Figuren ist das Ziel nicht der Knochen mit
## festem Halbmesser (figur.gd ZIEL_DICKE), sondern das Netz: jeder Netzpunkt des Körpers (ohne Schwanz) zählt zum nächsten Knochen;
## dessen Kapsel bekommt als Halbmesser ZIEL_NETZ_ANTEIL der Abstände und reicht längs nur so weit wie seine Punkte. Beine zählen mit
## Chef 16.12., 15:19 zu 160 („also ist die Antwort ja“): alle Tiere
const ZIEL_NETZ := ["Grabhund", "Grimmzahn", "Riesen-Hundertfüßer", "Riesenegel", "Riesenfledermaus", "Riesenratte", "Riesenspinne",
	"Säureschnecke", "Wildschwein", "Wolf"]
const ZIEL_NETZ_ANTEIL := 0.9
const ZIEL_NETZ_PUNKTE := 3     # Knochen mit weniger Netzpunkten sind kein Ziel
func _ziel(o, key: String, s: float) -> Array:
	if not key in ZIEL_NETZ:
		var am_netz: Array = Arena.ziel_dicke(key.get_slice(":", 0))     # dünne Knochen des Rumpfs bleiben Ziel
		return o.koerper().filter(func(c): return float(c[2]) >= KOERPER_AB * s \
				or (c.size() > 3 and am_netz.any(func(d: Array) -> bool: return String(c[3]).to_lower().contains(String(d[0])))))
	var inv: Transform3D = Transform3D(Basis(Vector3.UP, o.rotation.y), o.global_position).affine_inverse()
	var welt := inv.affine_inverse()
	var ks: Array = []
	for c in o.kapseln():
		if c.size() > 3 and (String(c[3]).to_lower().contains("tail") or String(c[3]).to_lower().contains("schwanz")):
			continue
		ks.append([inv * (c[0] as Vector3), inv * (c[1] as Vector3), String(c[3]) if c.size() > 3 else ""])
	var je: Array = []
	for i in ks.size():
		je.append([])
	# die Haut in derselben Haltung wie die Knochen: kapseln() rechnet mit Kopfdrehung und den übrigen Schichten (figur.gd _mit_schichten)
	var haut: Array = o._mit_schichten(func() -> Array: return _netz(o)["koerper"])
	var enden: Array = Figur.ziel_ende(key)
	for q: Vector3 in haut:
		var best := -1
		var bd := INF
		for i in ks.size():
			var ab: Vector3 = ks[i][1] - ks[i][0]
			var t := 0.0 if ab.length_squared() < 1e-8 else clampf((q - ks[i][0]).dot(ab) / ab.length_squared(), 0.0, 1.0)
			var d := q.distance_to(ks[i][0] + ab * t)
			if d < bd:
				bd = d
				best = i
		if best >= 0:
			var ab: Vector3 = ks[best][1] - ks[best][0]
			var tq: float = 0.0 if ab.length_squared() < 1e-8 else (q - ks[best][0]).dot(ab) / ab.length_squared()
			# Oldenburg 16.12. (Seitenbild Grabhund, Hundertfüßer): Punkte jenseits der Enden (Beine, Kopf am Kettenende)
			# zählen nicht, sonst wird die Kugel am Ende einer Knochenkette zu dick
			if tq >= 0.0 and tq <= 1.0:
				je[best].append([bd, tq])
	var out: Array = []
	for i in ks.size():
		if je[i].size() < ZIEL_NETZ_PUNKTE:
			continue
		var ds: Array = je[i].map(func(x): return x[0])
		ds.sort()
		var ts: Array = je[i].map(func(x): return x[1])
		var ab: Vector3 = ks[i][1] - ks[i][0]
		var r: float = ds[int(ZIEL_NETZ_ANTEIL * ds.size()) - 1]
		var l: float = maxf(ab.length(), 0.001)
		var weit := [-INF, -INF]     # so weit reicht die Haut in der Dicke der Kapsel über Anfang und Ende des Knochens hinaus
		for q: Vector3 in haut:
			var lang: float = (q - ks[i][0]).dot(ab) / l
			if q.distance_to(ks[i][0] + ab / l * lang) <= r:
				weit = [maxf(weit[0], -lang), maxf(weit[1], lang - l)]
		print("ZIELENDE %s %s r %.3f: Haut über den Anfang %.3f m, über das Ende %.3f m hinaus (Maßstab 1)" % [key, ks[i][2], r / s, weit[0] / s, weit[1] / s])
		var w: Array = Figur.ziel_rueck(ks[i][2], r, s, enden).map(func(x: float) -> float: return maxf(0.0, x))     # länger als das Netz wird sie hier nie
		var t0: float = minf(maxf(ts.min(), float(w[0]) / l), 1.0)
		out.append([welt * (ks[i][0] + ab * t0), welt * (ks[i][0] + ab * maxf(minf(ts.max(), 1.0 - float(w[1]) / l), t0)), r])
	return out


func _formj(art: String, o, halt: String) -> void:
	var key := Arena.modell(o.fighter)
	if o.fighter.monster != null and art.contains(":"):
		key = "%s:%s" % [key, art.get_slice(":", 1)]
	if key == "":
		return
	# die Regeln führen Held und Gefährten nur unter „held:…“ mit ihrer Waffe (Arena.modell): die Form misst die Figur, die so heißt
	if o.fighter.monster == null and art != key:
		return
	var inv: Transform3D = Transform3D(Basis(Vector3.UP, o.rotation.y), o.global_position).affine_inverse()
	var lok := func(ks: Array, tr: Transform3D) -> Array:
		var out := []
		for c in ks:
			var a: Vector3 = tr * (c[0] as Vector3)
			var b: Vector3 = tr * (c[1] as Vector3)
			out.append([snappedf(a.z, 0.01), snappedf(a.x, 0.01), snappedf(a.y, 0.01), snappedf(b.z, 0.01), snappedf(b.x, 0.01), snappedf(b.y, 0.01), snappedf(float(c[2]), 0.01)])
		return out
	_halte(o, halt)
	var s: float = absf(o.model.global_transform.basis.get_scale().x) if o.fighter.monster != null else 1.0
	var form := {"haltung": halt, "koerper": lok.call(_ziel(o, key, s), inv),
		"kampf": {"schild": lok.call(o.schild_kapseln(), inv), "waffe": lok.call(o.klingen_kapseln() + o.stab_kapseln(), inv)}, "angriffe": {}}
	var gl_ := _glieder(o)
	if not gl_.is_empty():
		form["glieder"] = lok.call(gl_, inv)
	# 438a Teil 2 (Sokrates 12.12., 22:08: die gesenkte Klinge auch in der Ebene führen): wer die Klinge gegen Größere senkt
	# (kampf/klinge_tief.gd, regeln/klinge.json), bekommt je Haltung zusätzlich „tief“: Waffe und Glieder mit gesenkter Klinge
	var tief_an: bool = o.fighter.monster == null and o.get("klinge_tief") != null and o._in_hand() != null \
			and String(o._in_hand().id) in o.klinge_regel.get("waffen", []) and o._schild() in o.klinge_regel.get("schilde", [])
	if tief_an:
		form["kampf"]["tief"] = _tief(o, o._find(o.model, "Skeleton3D"), lok, inv)
	if o.fighter.monster == null and o._ss() and _halte(o, "SS_BlockMedium1"):
		o.anim.seek(o.anim.get_animation("SS_BlockMedium1").length * 0.5, true)
		var sk = o._find(o.model, "Skeleton3D")
		if sk:
			sk.force_update_all_bone_transforms()
		form["abwehr"] = {"schild": lok.call(o.schild_kapseln(), inv), "waffe": lok.call(o.klingen_kapseln() + o.stab_kapseln(), inv)}
		if tief_an:
			form["abwehr"]["tief"] = _tief(o, sk, lok, inv)
		# 438a (Chef 11.12., 08:26/08:28: Treffer sichtbar am Schild vorbei, Fehlangriff sichtbar am Schild; die Ebene rechnet, das Bild
		# spielt ab): je Abwehrbewegung (kampf-bewegungen.json kontakt, SS_Block…, SS_Parry…) im Bild des Kontakts Körper, Schild und
		# Waffe; ebene.gd vorstoss wählt daraus die Abwehr, die den Angriff fängt, oder die, an der er vorbeikommt
		form["wehr"] = {}
		var kt: Dictionary = o.kampf_info.get("kontakt", {})
		var wn: Array = kt.keys().filter(func(n: String) -> bool: return n.begins_with("SS_Block") or n.begins_with("SS_Parry"))
		wn.sort()
		for nm: String in wn:
			if not _halte(o, nm):
				continue
			o.anim.seek(float(kt[nm]), true)
			if sk:
				sk.force_update_all_bone_transforms()
				# nur Abwehrbewegungen, in deren Bild des Kontakts Schild und Waffe nicht in der eigenen Haut stecken (wie
				# sturz_kampf_438a misst; Chef 11.12., 06:58: „kann es nicht sein, dass ich mir Schilder oder Schwerter durch meine
				# Körperteile stecke“): die Ebene nennt die anderen nicht
				var hp := []
				for bi in (sk as Skeleton3D).get_bone_count():
					hp.append((sk as Skeleton3D).get_bone_global_pose(bi))
				var hr: Dictionary = Haut.bild(Haut.sammle(sk), Haut.waffen(o, sk), hp, sk, o.global_position.y)
				if hr.n > 0:
					print("WEHR-AUS %s %s: %s" % [key, nm, hr.teile])
					continue
			form["wehr"][nm] = {"t": float(kt[nm]), "koerper": lok.call(_ziel(o, key, s), inv),
				"glieder": lok.call(_glieder(o), inv), "schild": lok.call(o.schild_kapseln(), inv), "waffe": lok.call(o.klingen_kapseln() + o.stab_kapseln(), inv)}
			if tief_an:
				form["wehr"][nm]["tief"] = _tief(o, sk, lok, inv)
	# K1-038: die Haltungen, die eine Ansage zeigt (figur.gd announce): derselbe Körper wie oben, in ihrer Grundschleife an derselben Stelle
	form["stelle_s"] = MESS_STELLE_S
	for wirkung: String in HALTUNGEN:
		if o.fighter.monster != null and _halte(o, HALTUNGEN[wirkung]):
			form.get_or_add("haltungen", {})[wirkung] = {"haltung": HALTUNGEN[wirkung], "koerper": lok.call(_ziel(o, key, s), inv), "stelle_s": MESS_STELLE_S}
	_halte(o, halt)
	for hn in FORM_ANGRIFFE:
		if o.anim == null or not o.anim.has_animation(hn):
			continue
		# (9) 170: der Schlag von oben ist ein Dolchhieb (dolch_kampf.py); Neuss 196: auch das Langschwert (werte.json
		# arena.vorstoss.hieb.nur_niedrig_waffen)
		var von_oben: Array = ((load("res://regeln/ebene.gd").W().get("vorstoss", {}) as Dictionary).get("hieb", {}) as Dictionary).get("nur_niedrig_waffen", ["dagger"])
		if hn in NUR_DOLCH and not von_oben.any(func(w: Variant) -> bool: return key.ends_with(":" + String(w))):
			continue
		# 175 C: Stabschläge nur mit dem Stab, und wer sie hat (figur.gd stab_schlaege), schlägt nur sie
		var st: Array = o._zwei_hiebe() if o.has_method("_zweihand_schwert") and o._zweihand_schwert() else o.stab_schlaege()
		if (hn in NUR_STAB and not st.has(hn)) or (not st.is_empty() and not hn in NUR_STAB):
			continue
		# Stoß (Chef 30.12.): wer eine Waffe mit Stoßregel führt (werte.json arena.vorstoss.stoss), stößt nur; gemessen wird die ganze
		# Waffenlinie vom Griff bis zur Spitze (die Ebene teilt sie bei klinge_ab in Klinge und Schaft) und der Drehpunkt der Neigung
		var stoss := o.fighter.monster == null and not Arena.stoss_regel(key).is_empty()
		if stoss and not hn in STICHE:
			continue
		# Chef 20.12.: die gekauften Einhand-Hiebe nur mit einer Einhandwaffe, gemessen ohne Schild (sie gehören dem Schildlosen)
		var p1 := String(hn).begins_with("P1_")
		if p1 and (not o.stab_schlaege().is_empty() or not String(o.parade_liste(Vector3.INF)[0] if not o.parade_liste(Vector3.INF).is_empty() else ("P1_" if o._ss() else "")).begins_with("P1_")):
			continue
		# Großschwert und Großaxt (Bello 31.12.): die weiteste Stelle der Stabhiebe liegt im Rückschwung nach dem Schlag; der Aufschlag ist
		# wie bei den Einhand-Hieben das erste Höchstmaß. Stab und Speer bleiben, wie sie gemessen sind
		p1 = p1 or (hn in NUR_STAB and o._zweihand_schwert())
		var schilde: Array = o.find_children("*", "BoneAttachment3D", true, false).filter(func(x: Variant) -> bool: return p1 and String(x.get_meta("was", "")).contains("shield"))
		var was: Array = schilde.map(func(x: Variant) -> String: return String(x.get_meta("was")))
		for x: Variant in schilde:
			x.set_meta("was", "")
		var bw := 0.0
		if o.bite.has(hn):
			bw = deg_to_rad(float(o.bite[hn][2]))
		elif hn == "Hieb" and o.fighter.monster != null and o.hieb.size() >= 3:
			bw = deg_to_rad(float(o.hieb[2]))
		o.hieb_bahn.erase(hn)
		var bahn: Array = o._hieb_bahn(hn, bw)
		var best := -1
		var weit := -INF
		for i in bahn.size():
			for w in bahn[i][1]:
				var z := maxf((w[0] as Vector3).z, (w[1] as Vector3).z) + float(w[2])
				if z > weit:
					weit = z
					best = i
		if best < 0:
			continue
		# Aufschlag wie bei Krogg (18.12.): das erste Höchstmaß ab 90 % der Weite; P1_AttackC hebt die Klinge danach vorn wieder an
		if p1:
			var zs: Array = bahn.map(func(b: Array) -> float: return (b[1] as Array).map(func(w: Array) -> float: return maxf((w[0] as Vector3).z, (w[1] as Vector3).z) + float(w[2])).max())
			for i in range(1, zs.size() - 1):
				if zs[i] >= 0.9 * weit and zs[i] >= zs[i - 1] and zs[i] > zs[i + 1]:
					best = i
					break
			# die Klinge landet geradeaus vor ihm, wenn er sich um den Winkel der Spitze beim Aufschlag dreht (wie bite, hieb [2] der
			# Gegner; P1_AttackC endet 0,61 m neben der Mitte): die Form gilt gedreht, das Bild dreht mit (figur.gd _ebene_angriff „winkel“)
			var sp: Array = bahn[best][1][0]
			var vorn_p: Vector3 = sp[0] if (sp[0] as Vector3).z > (sp[1] as Vector3).z else sp[1]
			bw = -atan2(vorn_p.x, vorn_p.z)
			o.hieb_bahn.erase(hn)
			bahn = o._hieb_bahn(hn, bw)
			o.hieb_bahn.erase(hn)
			if hn in STICHE and not stoss:     # ein Stich trifft nur mit der Spitze; mit der ganzen Klinge glitt er über den Kopf des Goblins
				for b: Array in bahn:
					for w: Array in b[1]:
						var e := 0 if (w[0] as Vector3).z > (w[1] as Vector3).z else 1
						w[1 - e] = (w[e] as Vector3).move_toward(w[1 - e], STICH_M)
		for i in schilde.size():
			schilde[i].set_meta("was", was[i])
		var spitze_roh: Array = bahn[best][1]
		# 438a (Chef 11.12., 08:30; treffer_koerper_438a: Graks Hieb endete 0,6–0,9 m neben dem Ziel, im Bild der weitesten Spitze
		# schwingt die Axt noch seitlich aus; Skelett und Wiedergänger tragen keine benannte Waffe, _hieb_bahn nahm den Kopf): der Hieb
		# eines Gegners mit gemessenem Aufschlag zählt dort, wo das Bild ihn seit 348.12 ins Ziel dreht (figur.gd hieb, pranke:
		# [Weite vor dem Ursprung, Aufschlag s, Winkel, Höhe], mal Maßstab des Modells): ein Punkt in Blickrichtung
		var hp: Array = o.hieb if hn == "Hieb" else (o.pranke if hn == "Prankenhieb" else [])
		if o.fighter.monster != null and hp.size() >= 4:
			var pt := Vector3(0.0, float(hp[3]) * s, float(hp[0]) * s)
			# mit benannter Waffe (Grak, Kobold, Goblin) bleibt die gemessene Klinge, der Punkt des Aufschlags kommt dazu; ohne
			# (Skelett, Wiedergänger, Krogg: _hieb_bahn nahm den Kopf) zählt nur der Punkt, im Bild des Aufschlags
			# Offenbach 18.12. (Chef 07:57: Krogg „trifft beim Rückschlag und nicht beim Hinschlag“): auch die Klinge im Bild des Aufschlags,
			# nicht im Bild der weitesten Spitze (Kroggs Morgenstern ist dort im Rückschwung)
			for i in bahn.size():
				if absf(float(bahn[i][0]) - float(hp[1])) < absf(float(bahn[best][0]) - float(hp[1])):
					best = i
			if o.traegt().any(func(g): return g[2] != "" and not String(g[2]).to_lower().contains("shield")):
				spitze_roh = (bahn[best][1] as Array) + [[pt, pt, 0.0]]
			else:
				spitze_roh = [[pt, pt, 0.0]]
		# 438a (Sokrates 11.12., 10:39 „Die Maße aus dem Bild gelten, also das, was der Spieler sieht“; aufschlag_438a.gd: die
		# Kopfkapsel des Grabhunds endet 1,04 m vor ihm, seine Schnauze im Netz 1,29 m): beim Biss eines Tiers zählt auch der
		# vorderste Punkt des Netzes in der Mitte (seitlich höchstens MAUL_SEIT), wenn er vor den Kapseln liegt
		if o.fighter.monster != null and (o.bite.has(hn) or hn.to_lower().contains("biss")):
			var mv: Vector3 = _maul(o, hn, float(bahn[best][0]))[0]
			if mv.z > weit + 0.02:
				print("MAUL %s %s %.2f s: Kapseln bis %.2f, Netz bis %.2f (hoch %.2f)" % [key, hn, float(bahn[best][0]), weit, mv.z, mv.y])
				spitze_roh = spitze_roh + [[mv, mv, 0.0]]
		# 438a Teil 2 (Sokrates 13.12., 00:48: „Die Ebene misst den Biss am tiefsten Punkt der Bewegung“; sturz_kampf_438a --nah: die
		# Schnauze des Wolfs stand 0,1 s vor dem Bild der weitesten Spitze 7 cm tiefer im Helden und 3 Bilder 16 cm im Schild): beim Biss
		# eines Tiers zählt die Schnauze in allen Bildern der Bewegung, in denen sie höchstens BISS_BAHN_M hinter der weitesten Stelle
		# liegt; so steht sie in keinem Bild tiefer im Ziel oder im Schild, als die Ebene rechnet
		if o.fighter.monster != null and (o.bite.has(hn) or hn.to_lower().contains("biss")) and (o.hieb if hn == "Hieb" else []).is_empty():
			var dazu := 0
			var da := {}
			for w in spitze_roh:
				da[str(lok.call([w], Transform3D.IDENTITY))] = true
			var nahe := []
			for i in bahn.size():
				if i == best:
					continue
				var wz := -INF
				for w in bahn[i][1]:
					wz = maxf(wz, maxf((w[0] as Vector3).z, (w[1] as Vector3).z) + float(w[2]))
				if wz >= weit - BISS_BAHN_M:
					nahe.append(i)
			# höchstens BISS_BAHN_BILDER Bilder, gleichmäßig über die Bewegung (Rechenzeit der Ebene)
			var schritt := maxi(1, ceili(float(nahe.size()) / BISS_BAHN_BILDER))
			for ni in range(0, nahe.size(), schritt):
				var i: int = nahe[ni]
				for w in bahn[i][1]:
					var k := str(lok.call([w], Transform3D.IDENTITY))
					if not da.has(k):
						da[k] = true
						spitze_roh = spitze_roh + [w]
						dazu += 1
			# das Tier geht seinen Vorstoß in Schritten und beißt dann am Platz (figur.gd _ebene_angriff): auch die Schnauze im Gang
			# zählt (Messung: am Ende des Hingehens stand sie 2 Bilder 8 cm im Körper und 17 cm im Schild)
			var gang := 0
			if o.anim.has_animation("Gehen"):
				var invb := Transform3D(Basis(Vector3.UP, o.rotation.y - bw), o.global_position).affine_inverse()
				var gl: float = o.anim.get_animation("Gehen").length
				var skg = o._find(o.model, "Skeleton3D")
				o.anim.play("Gehen", 0.0)
				for gi in GANG_BILDER:
					o.anim.seek(gl * gi / GANG_BILDER, true)
					if skg:
						skg.force_update_all_bone_transforms()
					for c in o.kapseln():
						var cn := String(c[3]).to_lower() if c.size() > 3 else ""
						if not o.BISS_TEILE.any(func(x: String) -> bool: return cn.contains(x)):
							continue
						var w := [invb * (c[0] as Vector3), invb * (c[1] as Vector3), c[2]]
						var k := str(lok.call([w], Transform3D.IDENTITY))
						if not da.has(k):
							da[k] = true
							spitze_roh = spitze_roh + [w]
							gang += 1
				_halte(o, halt)
			print("BISSBAHN %s %s: %d Kapseln aus anderen Bildern dazu, %d aus dem Gang" % [key, hn, dazu, gang])
		if diag:
			print("BAHN %s %s hieb %s pranke %s tempo %s beste %d" % [key, hn, str(o.hieb), str(o.pranke), str(o.tempo.get(hn, 1.0)), best])
			for i in bahn.size():
				print("BAHN   %.2f %s" % [bahn[i][0], str(lok.call(bahn[i][1], Transform3D.IDENTITY))])
		form["angriffe"][hn] = {"t": snappedf(float(bahn[best][0]), 0.01), "biss": o.bite.has(hn) or hn.to_lower().contains("biss"), "spitze": lok.call(spitze_roh, Transform3D.IDENTITY),
			"leib": lok.call((bahn[best][2] as Array).filter(func(c): return float(c[2]) >= KOERPER_AB * s or o.fighter.monster == null), Transform3D.IDENTITY)}
		if p1:
			form["angriffe"][hn]["winkel"] = snappedf(rad_to_deg(bw), 0.1)
			if hn in STICHE and not stoss:
				form["angriffe"][hn]["stich"] = true
		if stoss:
			form["angriffe"][hn]["dreh"] = _dreh(o, hn, float(bahn[best][0]), bw, halt)
		# Theo (Chef 14.12., 20:04: gegen bodennahe Gegner „müssen wir von oben nach unten drauf schlagen“; 595, Chef 11.11., 20:09):
		# für Held und Gefährten dazu das Bild, in dem die Klinge am tiefsten ist („tief“: t, spitze, leib). Die Ebene rechnet gegen
		# ein niedriges Ziel damit (ebene.gd _vorstoss_in), das Bild schlägt zu dieser Zeit auf
		if o.fighter.monster == null and not stoss:     # wer stößt, braucht das tiefe Bild nicht: die Ebene neigt den Stoß auf das Ziel
			var ti := -1
			var unten := INF
			for i in bahn.size():
				# P1_: nur im Schlag selbst (Spitze ab 90 % der Weite), nicht im Rückschwung neben dem Körper (AttackA 0,57 s)
				if p1 and (bahn[i][1] as Array).all(func(w: Array) -> bool: return maxf((w[0] as Vector3).z, (w[1] as Vector3).z) + float(w[2]) < 0.9 * weit):
					continue
				for w in bahn[i][1]:
					# nur ein Ende, das vor ihm liegt und mindestens die halbe Länge der Waffe von seiner Achse entfernt ist: der Stab
					# steht in Ruhe mit dem unteren Ende am Fuß, das ist kein Schlag nach unten (Verhältnis, keine Spielzahl)
					var e: Vector3 = w[0] if (w[0] as Vector3).y < (w[1] as Vector3).y else w[1]
					if e.z <= 0.0 or Vector2(e.x, e.z).length() < 0.5 * (w[0] as Vector3).distance_to(w[1]):
						continue
					var y := e.y - float(w[2])
					if y < unten:
						unten = y
						ti = i
				# 332.5: erreicht die Klinge den Boden (y <= 0), zählt dieser erste Bodenaufschlag und nicht späteres Ruhen im Boden
				# (Dolch_oben Langschwert: 0,63 s bei -0,02 m statt 1,23 s bei -0,16 m)
				if unten <= 0.0:
					break
			if ti >= 0:
				form["angriffe"][hn]["tief"] = {"t": snappedf(float(bahn[ti][0]), 0.01), "spitze": lok.call(bahn[ti][1], Transform3D.IDENTITY),
					"leib": lok.call(bahn[ti][2], Transform3D.IDENTITY)}
	# ohne messbaren Weg der Zähne (kein Gerüst mit Kopfkapseln, etwa die Spinne): die Reichweite des Bisses aus den Daten der Figur
	# (bite: [Reichweite, Zeit, Winkel], wie figur.gd _vorstoss vor Vorstoß B) als Punkt auf halber eigener Höhe, „ohne_weg“
	if o.fighter.monster != null:
		for hn in o.bite:
			if form["angriffe"].has(hn) or o.anim == null or not o.anim.has_animation(hn):
				continue
			# 438a (Sokrates 11.12., 10:39; aufschlag_438a.gd: die Bissweite der Daten liegt bei der Spinne 0,78 m vor ihr, ihr Netz
			# reicht in der Mitte nur bis 0,63 m; als Punkt fuhr der Biss zwischen den Unterschenkeln des Helden durch): es gilt das
			# Bild, in dem das Netz in der Mitte am weitesten vorn ist; die Spitze ist dort eine Strecke quer, so breit wie das Netz
			# in der Mitte auf den letzten 2 cm
			var l2: float = o.anim.get_animation(hn).length
			var bt := 0.0
			var bm := [Vector3(0, 0, -INF), 0.0]
			var t2 := 0.0
			while t2 <= l2 + 0.001:
				var m2: Array = _maul(o, hn, t2)
				if (m2[0] as Vector3).z > (bm[0] as Vector3).z:
					bm = m2
					bt = t2
				t2 += 1.0 / 30.0
			var d := snappedf((bm[0] as Vector3).z, 0.01)
			var h := snappedf((bm[0] as Vector3).y, 0.01)
			var halb := snappedf(float(bm[1]), 0.01)
			print("MAUL %s %s %.2f s: Daten %.2f m, Netz Mitte vorn %.2f (hoch %.2f), halbe Breite %.2f" % [key, hn, bt, float(o.bite[hn][0]) * s, d, h, halb])
			form["angriffe"][hn] = {"t": snappedf(bt, 0.01), "biss": true, "ohne_weg": true, "spitze": [[d, -halb, h, d, halb, h, 0.0]], "leib": []}
	_halte(o, halt)
	formen[key] = form
	print("FORMJ %s %s" % [key, JSON.stringify(form)])
