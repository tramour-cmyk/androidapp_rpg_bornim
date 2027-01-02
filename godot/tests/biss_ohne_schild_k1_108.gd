# K1-108 (Chef 11.11., „709c A“; 31.12. „Biss ohne Schild nachbessern“): beißen Wolf und Grimmzahn einen Helden ohne Schild, sitzt das
# Maul beim Aufschlag am Unterarm oder Oberschenkel, das Blut kommt erst, wenn es dort ist, und der Held reißt die Stelle nicht vorher
# weg; der Ruck (Chef 13.12.) kommt danach. Echte Kämpfe wie im Spiel (Regeln, Ebene, Kampfort), gemessen am Netz beider Figuren.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/biss_ohne_schild_k1_108.gd [-- --gegner=WOLF,GRIMM --volk=Mensch,Elf
#   --geschlecht=m,w --herkunft=Wachsoldat --saaten=2 --bisse=1 --laut]; Ende 1 bei einem Fehler oder wenn ein Kampf keinen Biss brachte
extends SceneTree

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const HeldFigur = preload("res://skripte/heldfigur.gd")
const Haut = preload("res://tests/haut_438a.gd")

const LUFT_M := 0.03         # Maul bis Haut beim Blut und solange er hält
const HALTEN_BILDER := 4     # so viele Bilder nach dem Blut sitzt das Maul noch
const VORHER := 6            # Bilder vor dem Blut
const WEG_M := 0.03          # so weit darf die gebissene Stelle sich in ihnen von selbst bewegen (Atmen der Grundhaltung)
const RUCK_BILDER := 45      # bis dahin muss der Ruck nach dem Blut kommen
const BILDER := 1500         # Obergrenze je Kampf
const KOPF := ["Head", "Jaw", "Tongue", "kopf"]
const STELLEN := ["lowerarm", "thigh"]
const MITTEN := ["lowerarm", "thigh", "upperarm"]     # was mitten im Maul sein darf: die Stelle oder, am Ellbogen, der Oberarm desselben Arms

var gegner := ["WOLF", "GRIMM"]
var volk := ["Mensch", "Elf", "Zwerg", "Hügelvolk", "Orkblütiger"]
var geschlecht := ["m", "w"]
var herkunft := ["Wachsoldat"]
var saaten := [2]
var bisse_je := 1
var laut := false
var posen := {}
var fehler := 0
var bisse := 0
var weiteste := 0.0


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	for a: String in OS.get_cmdline_user_args():
		var w := a.get_slice("=", 1)
		if a.begins_with("--gegner="):
			gegner = Array(w.split(","))
		elif a.begins_with("--volk="):
			volk = Array(w.split(","))
		elif a.begins_with("--geschlecht="):
			geschlecht = Array(w.split(","))
		elif a.begins_with("--herkunft="):
			herkunft = Array(w.split(","))
		elif a.begins_with("--saaten="):
			saaten = Array(w.split(",")).map(func(x: String) -> int: return int(x))
		elif a.begins_with("--bisse="):
			bisse_je = int(w)
		elif a == "--laut":
			laut = true
	root.size = Vector2i(1080, 2340)
	for g: String in gegner:
		for v: String in volk:
			for gs: String in geschlecht:
				for hk: String in herkunft:
					for s: int in saaten:
						await _kampf(g, v, gs, hk, s)
	print("BISS108 %d Bisse, %d Fehler, Maul höchstens %.3f m von der Haut" % [bisse, fehler, weiteste])
	quit(1 if fehler > 0 else 0)


func _falsch(t: String) -> void:
	fehler += 1
	print("BISS108 FEHLER " + t)


func _merk(sk: Skeleton3D, id: String) -> void:
	var p := []
	for i in sk.get_bone_count():
		p.append(sk.get_bone_global_pose(i))
	posen[id] = p


func _sk(n: Node) -> Skeleton3D:
	return n.find_children("*", "Skeleton3D", true, false)[0]


func _kampf(g: String, v: String, gs: String, hk: String, saat: int) -> void:
	var wer := "%s beißt %s %s (%s), Saat %d" % [g, v, gs, hk, saat]
	seed(saat)
	posen = {}
	var t: Variant = Tabellen.lade()
	var monsters := {}
	for m: Variant in t.monsters:
		monsters[m.id] = m
	var skills := {}
	for s: Variant in t.skills:
		skills[s.id] = s
	var hw := BrsHeld.fuer_spiel("Alrik", v, hk)
	hw.stufe = 3
	hw.ausruestung.erase("OFF_HAND")
	hw.voll()
	var blatt: Dictionary = Aufruf.blatt(hw)
	blatt["kleid"] = hw.ausruestung.duplicate(true)
	blatt["look"] = HeldFigur.vorgabe(hk, gs, HeldFigur.volk_modell(v))
	blatt["brs"] = hw.kampfblatt(hw.stufe, hw.getragen(), hw.geuebt)
	var hf: Variant = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, int(hw.max_leben()), null, skills)
	hf.max_hp = 400     # er soll mehrere Bisse überstehen; Regeln und Bild bleiben gleich
	hf.hp = 400
	var ff: Variant = Aufruf.gegner("GRIMM" if g == "GRIMM" else "WOLF2", monsters, Wuerfel.new(saat + 1), -1, false)[0]
	var kf: Variant = Kampfort.new()
	kf.ort = "wald"
	kf.platz = "lichtung"
	kf.tageszeit = "tag"
	kf.flaggen = {Mars.GESEHEN_RING: true, Mars.GESEHEN_RING_JETZT: true, Mars.GESEHEN_GEGEN_WOLF: true, "kampf_hinweis_reihe": true, "kampf_hinweis_kerben": true}
	if not kf.setup([hf], [ff], t, {"potion": 2}, func(_o: Variant) -> void: pass, saat, {"eroeffnung": "HERO_FIRST"}):
		_falsch(wer + ": kein Kampf")
		return
	kf.mars.kerbe = true
	root.add_child(kf)
	for i in 8:
		await process_frame
	kf.ui.uhr = func() -> int: return int(kf.clock_ms)
	var h: Variant = kf.figures["hero"]
	var w: Variant = kf.figures[ff.id]
	var skh := _sk(h.model)
	var skw := _sk(w.model)
	skh.skeleton_updated.connect(_merk.bind(skh, "h"))
	skw.skeleton_updated.connect(_merk.bind(skw, "w"))
	var nh := Haut.sammle(skh)
	var nw := Haut.sammle(skw)
	var maul := PackedInt32Array()
	for i: int in (nw["knochen"] as PackedStringArray).size():
		if KOPF.any(func(x: String) -> bool: return String(nw["knochen"][i]).contains(x)):
			maul.append(i)
	var n := 0
	var nr := 0
	var blut_t: float = float((kf.ui.bleeding as Dictionary).get("t0", -1.0))
	var biss := {}     # der laufende Biss: ab, name, tn (Bild des Bluts), ruck
	var vor := []
	var letzte: Variant = null
	while n < BILDER and (nr < bisse_je or not biss.is_empty()):
		await process_frame
		n += 1
		if kf.ring_open:
			kf._answer_ring(Mars.NONE)
		if not (posen.has("h") and posen.has("w")):
			continue
		var nm := String(w.anim.current_animation)
		var beisst := nm in ["Biss", "Sprungbiss"]
		var stellen := {}     # Lage der beißbaren Stellen (Welt)
		for b: String in ["lowerarm_l", "lowerarm_r", "thigh_l", "thigh_r"]:
			stellen[b] = skh.global_transform * (posen["h"][skh.find_bone(b)] as Transform3D).origin
		vor.append(stellen)
		if vor.size() > VORHER + 1:
			vor.pop_front()
		var bl: Dictionary = kf.ui.bleeding
		var neu: bool = not bl.is_empty() and float(bl.get("t0", -1.0)) != blut_t and str(bl.get("on", "")) == "hero"
		if not bl.is_empty():
			blut_t = float(bl.get("t0", -1.0))
		if neu and beisst:
			var m := _messen(nh, nw, maul, skh, skw)
			nr += 1
			bisse += 1
			var was := "%s, Biss %d (%s %.2f s, Bild %d)" % [wer, nr, nm, w.anim.current_animation_position, n]
			weiteste = maxf(weiteste, m[0])
			var weg := 0.0
			for b: String in stellen:
				if String(m[1]).begins_with(b):
					weg = (vor[maxi(vor.size() - 2, 0)][b] as Vector3).distance_to(vor[0][b])     # bis zum Bild davor; das Zittern beginnt mit dem Blut
			print("BISS108 %s: Maul %.3f m an %s, Höhe %.2f m, mitten im Maul %s, Stelle vorher %.3f m bewegt, Held %s" % [was, m[0], m[1], m[2], m[3], weg, String(h.anim.current_animation)])
			if m[0] > LUFT_M or not MITTEN.any(func(x: String) -> bool: return String(m[3]).begins_with(x)):
				_falsch(was + ": beim Blut sitzt das Maul nicht an Unterarm oder Oberschenkel")
			if weg > WEG_M:
				_falsch(was + ": der Held riss die Stelle vor dem Blut weg")
			if h.stoss_off.length() > 0.001:
				_falsch(was + ": der Ruck kam vor dem Blut")
			biss = {"ab": n, "was": was, "ruck": false}
		elif not biss.is_empty():
			var da: int = n - int(biss["ab"])
			if h.stoss_off.length() > 0.01:
				biss["ruck"] = true
			if da <= HALTEN_BILDER:
				var m2 := _messen(nh, nw, maul, skh, skw)
				if laut:
					print("BISS108   +%d: Maul %.3f m am Teil %s, Held %s, Ruck %.3f" % [da, m2[0], m2[1], String(h.anim.current_animation), h.stoss_off.length()])
				if m2[0] > LUFT_M:
					_falsch("%s: %d Bilder nach dem Blut ist das Maul schon %.3f m weg" % [biss["was"], da, m2[0]])
			if da >= RUCK_BILDER or bool(biss["ruck"]) and da > HALTEN_BILDER:
				if not bool(biss["ruck"]) and h.liegt_lage == "":
					_falsch(String(biss["was"]) + ": kein Ruck nach dem Biss")
				biss = {}
		if laut and not is_same(kf.shown, letzte) and kf.shown != null:
			letzte = kf.shown
			print("BISS108     Bild %d [%s] %s" % [n, str(kf.shown.get("cue", "")), str(kf.shown.get("text", ""))])
		if kf.mars.outcome != "ONGOING":
			break
		if not kf.busy and not kf.playing and kf.beats.is_empty():
			kf.order(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.AUTO}])
	if nr == 0:
		_falsch(wer + ": in %d Bildern kein blutender Biss, nichts gemessen" % n)
	kf.queue_free()
	for i in 4:
		await process_frame


## [Abstand Maul–Haut von Unterarm oder Oberschenkel (m), Knochen dort, Höhe über dem Boden (m), Knochen der Haut mitten im Maul]: das vordere Maul (vordere 45 % des Kopfs) gegen die Haut
func _messen(nh: Dictionary, nw: Dictionary, maul: PackedInt32Array, skh: Skeleton3D, skw: Skeleton3D) -> Array:
	var vw := Haut.haut(nw, posen["w"])
	var vh := Haut.haut(nh, posen["h"])
	var zu: Transform3D = skh.global_transform.affine_inverse() * skw.global_transform
	var hals: Vector3 = zu * (posen["w"][skw.find_bone("hals") if skw.find_bone("hals") >= 0 else skw.find_bone("kopf")] as Transform3D).origin
	var mitte := Vector3.ZERO
	var p := PackedVector3Array()
	for i: int in maul:
		p.append(zu * vw[i])
		mitte += p[p.size() - 1] / maul.size()
	var r := (mitte - hals).normalized()
	var lo := INF
	var hi := -INF
	for q: Vector3 in p:
		lo = minf(lo, (q - hals).dot(r))
		hi = maxf(hi, (q - hals).dot(r))
	var vorn := PackedVector3Array()
	var kasten := AABB()
	for q: Vector3 in p:
		if (q - hals).dot(r) > hi - 0.45 * (hi - lo):
			kasten = AABB(q, Vector3.ZERO) if vorn.is_empty() else kasten.expand(q)
			vorn.append(q)
	var schritt := maxi(1, vorn.size() / 250)
	var best := INF
	var teil := ""
	var hoch := 0.0
	var innen := Vector3.ZERO     # Mitte des vorderen Mauls, zwischen Ober- und Unterkiefer; was ihr am nächsten ist, hat er im Maul
	for q: Vector3 in vorn:
		innen += q / vorn.size()
	var tief := INF
	var mitten := ""
	var tri: PackedInt32Array = nh["tri"]
	var skala := skh.global_basis.get_scale().x
	for weit: float in [0.1, 0.5, 2.0]:
		var kg := kasten.grow(weit / skala)
		for k in range(0, tri.size(), 3):
			if String(nh["name"][tri[k]]).begins_with("Cape"):
				continue
			var a := vh[tri[k]]
			if not kg.has_point(a):
				continue
			var b := vh[tri[k + 1]]
			var c := vh[tri[k + 2]]
			var kn := String(nh["knochen"][tri[k]])
			var di := innen.distance_to(_punkt_dreieck(innen, a, b, c))
			if di < tief:
				tief = di
				mitten = kn
			if not STELLEN.any(func(x: String) -> bool: return kn.begins_with(x)):
				continue
			for i in range(0, vorn.size(), schritt):
				if vorn[i].distance_to(a) - a.distance_to(b) - a.distance_to(c) >= best:
					continue
				var d := vorn[i].distance_to(_punkt_dreieck(vorn[i], a, b, c))
				if d < best:
					best = d
					teil = kn
					hoch = (skh.global_transform * vorn[i]).y
		if best < INF:
			break
	return [best * skala, teil, hoch, mitten]


static func _punkt_dreieck(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var nrm := (b - a).cross(c - a)
	if nrm.length_squared() > 1e-16:
		var q := p - nrm * (p - a).dot(nrm) / nrm.length_squared()
		if (b - a).cross(q - a).dot(nrm) >= 0.0 and (c - b).cross(q - b).dot(nrm) >= 0.0 and (a - c).cross(q - c).dot(nrm) >= 0.0:
			return q
	var best := a
	for s: Array in [[a, b], [b, c], [c, a]]:
		var e := Geometry3D.get_closest_point_to_segment(p, s[0], s[1])
		if p.distance_squared_to(e) < p.distance_squared_to(best):
			best = e
	return best
