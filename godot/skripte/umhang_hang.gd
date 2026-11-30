class_name UmhangHang
extends Node
# 2126 (Chef 30.11., 11:5x: „Das muss mal so hängen, dass es einfach passt“, gleich an welchem Volk): ein Weg für jeden Körper, zur
# Laufzeit aus Skelett und Netz der Figur gerechnet, keine Werte je Volk, Statur oder Tracht (alle Maße in Oberarmlängen und
# Schulterbreiten dieser Figur). Form in „Stehen“ (Bild 0) bleibt die von main (breiter Umhang, Chef 30.11., 07:42).
# Wie andere es lösen (abgerufen 30.11.2026): Umhang an eigenen, wenigen Knochen statt an Körpergewichten (Neverwinter Nights EE,
# nwn.wiki „Cloaks - resizing dynamic cloak models“, Stand 02.11.2023: 17 Umhangknochen, ein Netz für alle Völker); Stoff weicht
# Kapseln der Arme aus und bleibt in einem Höchstabstand zur Haltung (Unreal Engine 5.9 „Clothing Tool“: Physics Asset, Max
# Distance, Backstop); Kleidung über einen Käfig an jeden Körper gelegt (Roblox Creator Hub „Layered accessories“, 2026).
# Hier ohne Simulation (Leistung am Handy, gleiches Bild in jedem Lauf):
#  (1) GEWICHTE: Der Umhang hängt am Rumpf. Arm- und Fingergewichte gehen an das Schlüsselbein der Seite; das Schlüsselbein trägt
#      nur die Schulterkappe um den Oberarm (bis OBEN unter dem Schultergelenk, nicht in der Rückenmitte), darunter spine_03: der
#      gehobene Arm hebt keine Flanke (861, 656). Beingewichte an den Seitenbahnen gehen an das Becken: die Bahn schwingt nicht mit dem Oberschenkel
#      vor den Unterarm (1676). Die Ecken werden so zurückgerechnet, dass die Form in „Stehen“ gleich bleibt.
#      PASSEN: ragt der Umhang in „Stehen“ zwischen Hüfte und Achsel weiter als UEBER über Schulter und Oberarm dieser Figur (am
#      Netz gemessen), rückt die Seite so weit zur Mitte (Zwerg an main: Wulst an der Hüfte).
#  (2) AUSWEICHEN: je Seite eine Korrekturform (FORM), die das Ende der Bahn (ab ANGEL nach außen zunehmend) nach hinten führt. Je
#      Bild so weit gesetzt, dass kein Stück Bahn vor der Rückseite von Oberarm, Unterarm und Hand derselben Seite liegt (Arm als
#      Kapseln, Dicke am Netz der Figur gemessen): der Arm liegt vor dem Umhang, sticht nicht durch und bleibt von der Seite frei.
# Gemessen: tests/umhang_1570.gd, tests/durchstich_1631.gd (beide lesen die Korrekturform je Bild).

const FORM := ["umhang_weicht_l", "umhang_weicht_r"]
const ARM := ["upperarm", "lowerarm", "hand", "thumb", "index", "middle", "ring", "pinky"]
const BEIN := ["thigh", "calf", "foot", "ball"]
const RUMPF := ["pelvis", "spine", "neck", "clavicle", "upperarm"]
const UEBER := 0.18                  # Oberarmlängen: so weit ragt der Umhang in „Stehen“ höchstens über Schulter und Oberarm (Mensch an main: 0,11 links, 0,22 rechts; Zwerg 0,26 und 0,33)
const OBEN := Vector2(1.3, 0.9)      # Oberarmlängen unter dem Schultergelenk: Schlüsselbein aus – voll (die Kappe um den Oberarm folgt ihm wie an main, sonst sticht der Ärmel durch)
const ACHSEL := Vector2(0.45, 0.9)  # Oberarmlängen um das Schultergelenk: Oberarmgewicht bleibt voll – geht ans Schlüsselbein (Schulterstück und Ärmel heben die Kappe mit, sonst stechen sie durch)
const MITTE := Vector2(0.1, 0.4)     # Schulterbreiten (halbe) von der Mitte: Schlüsselbein aus – voll
const SEITE := Vector2(0.8, 1.3)     # Schulterbreiten: Bein voll – Becken voll
const ANGEL := 0.5                   # Schulterbreiten: ab hier weicht die Bahn aus
const RAMPE := 0.6                   # Anteil des Wegs von der Angel zum Rand, ab dem die Bahn ganz mitgeht
const FEST := 0.3                    # Zellen mit kleinerem Anteil (Kappe, an der Angel) gelten als fest
const KAPPE := Vector2(0.9, 0.3)     # Oberarmlängen unter dem Schultergelenk: Ausweichen voll – aus (Schulterkappe bleibt liegen)
const WEG := 0.5                     # Oberarmlängen: weitester Weg des Rands nach hinten (mehr bläht den Umhang auf; der Arm bleibt dann darunter)
const INNEN := 0.27                  # der Rand geht beim Ausweichen so viel seines Wegs zur Mitte (wie eine Tür um die Angel): nie breiter als vorher
const LUFT := 0.07                   # Oberarmlängen hinter der Rückseite des Arms
const BAND := 0.12                   # Oberarmlängen je Band
const SPALTEN := 8
const BLICK := 0.577                 # tan 30 Grad: Spielkamera der Welt von oben (die Bahn über dem Arm deckt ihn sonst)

static var speicher := {}            # je Modell und Netz: Netz mit neuen Gewichten und Formen, Gitter
static var spur := false             # Ursachensuche: nennt die Zelle, die das Ausweichen bestimmt
static var aus := false              # Vergleich alt (Test, Bild): Umhang wie main

var sk: Skeleton3D
var netze: Array = []                # [MeshInstance3D, Form links, Form rechts]
var d: Dictionary = {}

static func ist_umhang(n: String) -> bool:
	return n.begins_with("Kleid_CLOAK") or n.begins_with("Teil_UMHANG")

# Nach dem Ankleiden und den Bewegungen (HeldFigur.baue): alle Umhangnetze der Figur umhängen, Treiber an das Skelett
static func haenge(m: Node3D, sk_: Skeleton3D) -> void:
	if aus or sk_ == null: return
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if ap == null or not ap.has_animation("Stehen"): return
	var caps := []
	for x in sk_.find_children("*", "MeshInstance3D", true, false):
		var mi := x as MeshInstance3D
		if mi.visible and mi.skin != null and mi.mesh is ArrayMesh and ist_umhang(String(mi.name)): caps.append(mi)
	if caps.is_empty(): return
	for n in ["pelvis", "spine_03", "clavicle_l", "clavicle_r", "upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "hand_l", "hand_r"]:
		if sk_.find_bone(n) < 0: return
	var modell := String(m.get_meta("tracht", m.name))
	var ref := _stehen(ap.get_animation("Stehen"), sk_)
	var land := _land(sk_, ref)
	if float(land["u"]) < 0.01 or float(land["xs"]) < 0.01: return
	var rk := "%s|radien" % modell
	if not speicher.has(rk): speicher[rk] = _radien(sk_, ref, land)
	land["breit"] = speicher[rk]["breit"]
	var h := UmhangHang.new()
	h.name = "UmhangHang"
	h.sk = sk_
	for mi_ in caps:
		var mi := mi_ as MeshInstance3D
		var key := "%s|%s|%d" % [modell, mi.name, mi.mesh.get_rid().get_id()]
		if not speicher.has(key): speicher[key] = _bau(mi, sk_, ref, land)
		var r: Dictionary = speicher[key]
		if r.is_empty(): continue
		var alt := mi.mesh as ArrayMesh
		var werte := {}
		for i in alt.get_blend_shape_count(): werte[String(alt.get_blend_shape_name(i))] = mi.get_blend_shape_value(i)
		var ueber := []
		for s in alt.get_surface_count(): ueber.append(mi.get_surface_override_material(s))
		mi.set_meta("umhang_alt", alt)   # Ruhebezug der Tests (durchstich_1631, umhang_1570): Netz vor dem Umhängen
		mi.mesh = r["netz"]
		var neu := mi.mesh as ArrayMesh
		for i in neu.get_blend_shape_count(): mi.set_blend_shape_value(i, float(werte.get(String(neu.get_blend_shape_name(i)), 0.0)))
		for s in ueber.size(): mi.set_surface_override_material(s, ueber[s])
		h.netze.append([mi, mi.find_blend_shape_by_name(FORM[0]), mi.find_blend_shape_by_name(FORM[1])])
		if h.d.is_empty(): h.d = r
	if h.netze.is_empty():
		h.free()
		return
	h.d = h.d.duplicate()
	h.d["land"] = land
	h.d["ref"] = [ref[sk_.find_bone("pelvis")], ref[sk_.find_bone("spine_03")]]
	h.d["radien"] = speicher[rk]
	h._proben()
	sk_.add_child(h)
	sk_.skeleton_updated.connect(h._setze)

# Knochenlagen im Raum des Skeletts in „Stehen“, Bild 0 (Eltern vor Kindern), Beine gerade
static func _stehen(an: Animation, sk_: Skeleton3D) -> Array:
	var sp := HeldFigur._spuren(an)
	var ref := []
	ref.resize(sk_.get_bone_count())
	for b in sk_.get_bone_count():
		var rest := sk_.get_bone_rest(b)
		var bn := sk_.get_bone_name(b)
		# Beine in der Ruhelage des Skeletts (gerade, geschlossen): im breiten Stand von „Stehen“ spreizen die Bahnen, die an main dem
		# Oberschenkel folgen; diese Spreizung bliebe sonst in jeder Bewegung stehen
		var s: Dictionary = {} if BEIN.any(func(x): return bn.begins_with(x)) else sp.get(bn, {})
		var q: Quaternion = an.rotation_track_interpolate(s["rot"], 0.0) if s.has("rot") else rest.basis.get_rotation_quaternion()
		var p: Vector3 = an.position_track_interpolate(s["pos"], 0.0) if s.has("pos") else rest.origin
		var pa := sk_.get_bone_parent(b)
		var l := Transform3D(Basis(q), p)
		ref[b] = (ref[pa] as Transform3D) * l if pa >= 0 else l   # Knochen stehen im Skelett nach ihren Eltern
	return ref

# Maße der Figur in „Stehen“: Oberarmlänge u, halbe Schulterbreite xs, Mitte xm, Höhen
static func _land(sk_: Skeleton3D, ref: Array) -> Dictionary:
	var sl: Vector3 = (ref[sk_.find_bone("upperarm_l")] as Transform3D).origin
	var sr: Vector3 = (ref[sk_.find_bone("upperarm_r")] as Transform3D).origin
	var el: Vector3 = (ref[sk_.find_bone("lowerarm_l")] as Transform3D).origin
	return {"sl": sl, "sr": sr, "u": sl.distance_to(el), "xs": absf(sl.x - sr.x) * 0.5, "xm": (sl.x + sr.x) * 0.5, "ys": (sl.y + sr.y) * 0.5,
		"yh": (ref[sk_.find_bone("pelvis")] as Transform3D).origin.y, "y3": (ref[sk_.find_bone("spine_03")] as Transform3D).origin.y}

static func _seite(n: String) -> String:
	return "l" if n.ends_with("_l") else ("r" if n.ends_with("_r") else "")

static func _misch(M: Array, bs, ws, i: int, nb: int) -> Transform3D:
	var bx := Vector3.ZERO; var by := Vector3.ZERO; var bz := Vector3.ZERO; var bo := Vector3.ZERO
	for k in nb:
		var w: float = ws[i * nb + k]
		if w <= 0.0: continue
		var t: Transform3D = M[bs[i * nb + k]]
		bx += t.basis.x * w; by += t.basis.y * w; bz += t.basis.z * w; bo += t.origin * w
	return Transform3D(Basis(bx, by, bz), bo)

# Ein Umhangnetz: neue Gewichte, Ecken und Formen zurückgerechnet (Form in „Stehen“ bleibt), zwei Korrekturformen, Gitter der Bahn
static func _bau(mi: MeshInstance3D, sk_: Skeleton3D, ref: Array, land: Dictionary) -> Dictionary:
	var alt := mi.mesh as ArrayMesh
	var u: float = land["u"]; var xs: float = land["xs"]; var xm: float = land["xm"]; var ys: float = land["ys"]
	var name_bind := {}   # Knochenname -> Bindung
	var M := []
	var bname := []
	for k in mi.skin.get_bind_count():
		var bn := String(mi.skin.get_bind_name(k))
		var b := sk_.find_bone(bn) if bn != "" else mi.skin.get_bind_bone(k)
		if bn == "" and b >= 0: bn = sk_.get_bone_name(b)
		name_bind[bn] = k
		bname.append(bn)
		M.append((ref[b] as Transform3D) * mi.skin.get_bind_pose(k) if b >= 0 else Transform3D.IDENTITY)
	for n in ["pelvis", "spine_03", "clavicle_l", "clavicle_r"]:
		if not name_bind.has(n): return {}
	var neu := ArrayMesh.new()
	neu.resource_name = alt.resource_name
	neu.blend_shape_mode = alt.blend_shape_mode
	for i in alt.get_blend_shape_count(): neu.add_blend_shape(alt.get_blend_shape_name(i))
	for f in FORM: neu.add_blend_shape(f)
	# Ecken in „Stehen“ (alle Flächen), danach Bänder: Rand der Bahn je Band und Seite
	var teile := []
	var y_min := INF
	for s in alt.get_surface_count():
		var a := alt.surface_get_arrays(s)
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bs = a[Mesh.ARRAY_BONES]; var ws = a[Mesh.ARRAY_WEIGHTS]
		if bs == null or ws == null or vs.is_empty(): return {}
		var nb := int(bs.size() / vs.size())
		var A := []; var S := PackedVector3Array()
		A.resize(vs.size()); S.resize(vs.size())
		for i in vs.size():
			var t := _misch(M, bs, ws, i, nb)
			A[i] = t; S[i] = t * vs[i]
			y_min = minf(y_min, S[i].y)
		teile.append([a, nb, A, S, S.duplicate(), alt.surface_get_blend_shape_arrays(s)])
	var hb := BAND * u
	var baender := maxi(1, int(ceil((ys - y_min) / hb)))
	var x_h := ANGEL * xs
	# PASSEN: größte Breite zwischen Hüfte und Achsel gegen Schulter und Oberarm der Figur
	var breit: Array = land.get("breit", [0.0, 0.0])
	# je Form des Netzes (Statur …) und Seite: Stauchung, mit der auch die Form bei vollem Wert in der Grenze bleibt (1 = keine)
	var f_form := []
	for fi in alt.get_blend_shape_count(): f_form.append([1.0, 1.0])
	for sd in 2:
		if float(breit[sd]) <= 0.0: continue
		var weit := 0.0
		for tl in teile:
			for p in (tl[3] as PackedVector3Array):
				if (p.x >= xm) == (sd == 0) and p.y >= float(land["yh"]) and p.y <= ys - OBEN.y * u: weit = maxf(weit, absf(p.x - xm))
		var grenze := float(breit[sd]) + UEBER * u
		for fi in alt.get_blend_shape_count():
			var weit_f := 0.0
			for tl in teile:
				var vs0: PackedVector3Array = tl[0][Mesh.ARRAY_VERTEX]; var S0: PackedVector3Array = tl[4]
				var fv0: PackedVector3Array = tl[5][fi][Mesh.ARRAY_VERTEX]
				for i in S0.size():
					if (S0[i].x >= xm) != (sd == 0): continue
					var pf: Vector3 = S0[i] + (tl[2][i] as Transform3D).basis * (fv0[i] - vs0[i])
					if pf.y >= float(land["yh"]) and pf.y <= ys - OBEN.y * u: weit_f = maxf(weit_f, absf(pf.x - xm))
			if weit_f > grenze and weit_f - x_h >= 0.01: f_form[fi][sd] = (grenze - x_h) / (weit_f - x_h)
			if spur: print("SPUR PASSEN Seite %d Form %s: %.3f m, Stauchung %.2f" % [sd, alt.get_blend_shape_name(fi), weit_f, f_form[fi][sd]])
		if spur: print("SPUR PASSEN Seite %d: Umhang %.3f m, Körper %.3f m, Oberarmlänge %.3f m, über %.2f Oberarmlängen" % [sd, weit, float(breit[sd]), u, (weit - float(breit[sd])) / u])
		if weit <= grenze or weit - x_h < 0.01: continue
		var f := (grenze - x_h) / (weit - x_h)
		for tl in teile:
			var S: PackedVector3Array = tl[3]
			for i in S.size():
				var ax := absf(S[i].x - xm)
				if (S[i].x >= xm) == (sd == 0) and ax > x_h: S[i].x = xm + (x_h + (ax - x_h) * f) * (1.0 if sd == 0 else -1.0)
			tl[3] = S
	var rand := [PackedFloat32Array(), PackedFloat32Array()]   # je Seite (0 links +X, 1 rechts) und Band: größter Abstand von der Mitte
	for sd in 2:
		rand[sd].resize(baender); rand[sd].fill(0.0)
	for tl in teile:
		var S: PackedVector3Array = tl[3]
		for i in S.size():
			var k := clampi(int((S[i].y - y_min) / hb), 0, baender - 1)
			var sd := 0 if S[i].x >= xm else 1
			rand[sd][k] = maxf(rand[sd][k], absf(S[i].x - xm))
	# Rand glätten (ein Band ohne Ecken außen soll die Rampe nicht stauchen): größter der drei Nachbarn
	for sd in 2:
		var r0: PackedFloat32Array = rand[sd].duplicate()
		for k in baender: rand[sd][k] = maxf(r0[k], maxf(r0[maxi(k - 1, 0)], r0[mini(k + 1, baender - 1)]))
	var x_max := 0.0
	for sd in 2:
		for k in baender: x_max = maxf(x_max, rand[sd][k])
	var sb := maxf((x_max - x_h) / float(SPALTEN), 0.001)
	var zvorn := [PackedFloat32Array(), PackedFloat32Array()]   # je Seite, Band * SPALTEN: vorderste Ecke der Bahn (z), -INF leer
	var zug := [PackedFloat32Array(), PackedFloat32Array()]     # größter Anteil des Ausweichens in der Zelle
	for sd in 2:
		zvorn[sd].resize(baender * SPALTEN); zvorn[sd].fill(-INF)
		zug[sd].resize(baender * SPALTEN); zug[sd].fill(0.0)
	var weg := WEG * u
	for s in alt.get_surface_count():
		var tl: Array = teile[s]
		var a: Array = tl[0]; var nb: int = tl[1]; var A: Array = tl[2]; var S: PackedVector3Array = tl[3]
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var ns = a[Mesh.ARRAY_NORMAL]
		var bs = a[Mesh.ARRAY_BONES]; var ws = a[Mesh.ARRAY_WEIGHTS]
		var formen: Array = tl[5]
		var S0: PackedVector3Array = tl[4]
		var n_bs = (bs as Variant).duplicate(); var n_ws = (ws as Variant).duplicate()
		var n_vs := vs.duplicate()
		var n_ns = (ns as PackedVector3Array).duplicate() if ns is PackedVector3Array else ns
		var n_formen := []
		for f in formen: n_formen.append((f as Array).duplicate(true))
		var weicht := [vs.duplicate(), vs.duplicate()]
		for i in vs.size():
			var p := S[i]
			var ax := absf(p.x - xm)
			# (1) Gewichte
			var g := {}   # Bindung -> Gewicht
			var schl := {"l": 0.0, "r": 0.0}
			var s_ := smoothstep(SEITE.x * xs, SEITE.y * xs, ax)
			for k in nb:
				var w: float = ws[i * nb + k]
				if w <= 0.0: continue
				var bi: int = bs[i * nb + k]
				var bn: String = bname[bi]
				var sd_ := _seite(bn)
				if sd_ != "" and (bn.begins_with("clavicle") or ARM.any(func(x): return bn.begins_with(x))) and name_bind.has("clavicle_" + sd_):
					var bleibt := (1.0 - smoothstep(ACHSEL.x * u, ACHSEL.y * u, p.distance_to(land["s" + sd_]))) if bn.begins_with("upperarm") else 0.0
					schl[sd_] += w * (1.0 - bleibt)
					if bleibt > 0.0: g[bi] = g.get(bi, 0.0) + w * bleibt
				elif BEIN.any(func(x): return bn.begins_with(x)):
					g[bi] = g.get(bi, 0.0) + w * (1.0 - s_)
					g[name_bind["pelvis"]] = g.get(name_bind["pelvis"], 0.0) + w * s_
				else:
					g[bi] = g.get(bi, 0.0) + w
			var k_top := smoothstep(ys - OBEN.x * u, ys - OBEN.y * u, p.y) * smoothstep(MITTE.x * xs, MITTE.y * xs, ax)
			for sd_ in ["l", "r"]:
				if schl[sd_] <= 0.0: continue
				var kc: int = name_bind["clavicle_" + sd_]; var k3: int = name_bind["spine_03"]
				g[kc] = g.get(kc, 0.0) + schl[sd_] * k_top
				g[k3] = g.get(k3, 0.0) + schl[sd_] * (1.0 - k_top)
			var ord := g.keys()
			ord.sort_custom(func(x, y): return g[x] > g[y])
			var sum := 0.0
			for k in mini(nb, ord.size()): sum += g[ord[k]]
			for k in nb:
				n_bs[i * nb + k] = ord[k] if k < ord.size() and g[ord[k]] > 0.0 else 0
				n_ws[i * nb + k] = g[ord[k]] / sum if k < ord.size() and sum > 0.0 else 0.0
			# zurückrechnen: Form in „Stehen“ bleibt
			var An := _misch(M, n_bs, n_ws, i, nb)
			if absf(An.basis.determinant()) < 1e-6:
				for k in nb:
					n_bs[i * nb + k] = bs[i * nb + k]; n_ws[i * nb + k] = ws[i * nb + k]
				An = A[i]
			var Ai := An.affine_inverse()
			var um: Transform3D = Ai * (A[i] as Transform3D)
			n_vs[i] = Ai * p
			if n_ns is PackedVector3Array: n_ns[i] = (um.basis * (ns[i] as Vector3)).normalized()
			for fi in formen.size():
				var fv: PackedVector3Array = n_formen[fi][Mesh.ARRAY_VERTEX]
				# Form in „Stehen“ (vor PASSEN) mit ihrer eigenen Stauchung zur Mitte, dann zurückgerechnet
				var pf: Vector3 = S0[i] + (A[i] as Transform3D).basis * (fv[i] - vs[i])
				var axf := absf(pf.x - xm)
				var sdf := 0 if S0[i].x >= xm else 1
				if axf > x_h: pf.x = xm + (x_h + (axf - x_h) * float(f_form[fi][sdf])) * signf(pf.x - xm)
				fv[i] = Ai * pf
				n_formen[fi][Mesh.ARRAY_VERTEX] = fv
			# (2) Ausweichen: Anteil (Rampe ab der Angel bis zum Rand des Bands, über der Kappe aus)
			var k_ := clampi(int((p.y - y_min) / hb), 0, baender - 1)
			var sd := 0 if p.x >= xm else 1
			var bahn := float(rand[sd][k_]) - x_h
			var anteil := clampf((ax - x_h) / (bahn * RAMPE), 0.0, 1.0) if bahn > 0.02 * u else 0.0
			anteil *= 1.0 - smoothstep(ys - KAPPE.x * u, ys - KAPPE.y * u, p.y)
			weicht[0][i] = n_vs[i]; weicht[1][i] = n_vs[i]
			if anteil > 0.0:
				weicht[sd][i] = n_vs[i] + Ai.basis * Vector3((-1.0 if sd == 0 else 1.0) * INNEN * weg * anteil, 0.0, -weg * anteil)
				var j := clampi(int((ax - x_h) / sb), 0, SPALTEN - 1)
				var z := k_ * SPALTEN + j
				zvorn[sd][z] = maxf(zvorn[sd][z], p.z)
				zug[sd][z] = maxf(zug[sd][z], anteil)
		a[Mesh.ARRAY_VERTEX] = n_vs
		a[Mesh.ARRAY_NORMAL] = n_ns
		a[Mesh.ARRAY_BONES] = n_bs
		a[Mesh.ARRAY_WEIGHTS] = n_ws
		for sd in 2:
			var fa := []
			fa.resize(3)   # Ecke, Normale, Tangente
			fa[Mesh.ARRAY_VERTEX] = weicht[sd]
			fa[Mesh.ARRAY_NORMAL] = n_ns
			fa[Mesh.ARRAY_TANGENT] = a[Mesh.ARRAY_TANGENT]
			n_formen.append(fa)
		for fi in formen.size():   # Normalen der alten Formen bleiben wie im alten Netz (gedreht wie die Basis reicht dem Toon-Licht)
			if n_formen[fi].size() > Mesh.ARRAY_NORMAL and n_formen[fi][Mesh.ARRAY_NORMAL] == null: n_formen[fi][Mesh.ARRAY_NORMAL] = n_ns
		var flags := (Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if nb == 8 else 0)
		neu.add_surface_from_arrays(alt.surface_get_primitive_type(s), a, n_formen, {}, flags)
		neu.surface_set_material(s, alt.surface_get_material(s))
		neu.surface_set_name(s, alt.surface_get_name(s))
	return {"netz": neu, "y_min": y_min, "hb": hb, "baender": baender, "x_h": x_h, "sb": sb, "zvorn": zvorn, "zug": zug, "weg": weg}

# Dicke von Ober- und Unterarm am Netz der Figur: Abstand der Ecken (Gewicht ab 0,8) von der Knochenachse in „Stehen“, 75. Perzentil
static func _radien(sk_: Skeleton3D, ref: Array, land: Dictionary) -> Dictionary:
	var r := {"upperarm": [], "lowerarm": []}
	var breit := [0.0, 0.0]   # links, rechts: Rumpf, Schulter und Oberarm ab dem Becken aufwärts, Abstand von der Mitte
	var achse := {}
	for sd in ["l", "r"]:
		var a: Vector3 = (ref[sk_.find_bone("upperarm_" + sd)] as Transform3D).origin
		var b: Vector3 = (ref[sk_.find_bone("lowerarm_" + sd)] as Transform3D).origin
		var c: Vector3 = (ref[sk_.find_bone("hand_" + sd)] as Transform3D).origin
		achse["upperarm_" + sd] = [a, b, 0.3]; achse["lowerarm_" + sd] = [b, c, 0.0]
	for x in sk_.find_children("*", "MeshInstance3D", true, false):
		var mi := x as MeshInstance3D
		if not mi.visible or mi.skin == null or mi.mesh == null or ist_umhang(String(mi.name)): continue
		var ziel := {}   # Bindung -> Achse
		var M := {}
		var rumpf := {}  # Bindung -> Lage (Rumpf, Schlüsselbein, Oberarm): Körperbreite
		for k in mi.skin.get_bind_count():
			var bn := String(mi.skin.get_bind_name(k))
			var b := sk_.find_bone(bn) if bn != "" else mi.skin.get_bind_bone(k)
			if b < 0: continue
			if bn == "": bn = sk_.get_bone_name(b)
			if achse.has(bn):
				ziel[k] = bn
				M[k] = (ref[b] as Transform3D) * mi.skin.get_bind_pose(k)
			if RUMPF.any(func(x_): return bn.begins_with(x_)): rumpf[k] = (ref[b] as Transform3D) * mi.skin.get_bind_pose(k)
		if ziel.is_empty() and rumpf.is_empty(): continue
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bs = a[Mesh.ARRAY_BONES]; var ws = a[Mesh.ARRAY_WEIGHTS]
			if bs == null or ws == null or vs.is_empty(): continue
			var nb := int(bs.size() / vs.size())
			for i in vs.size():
				for k in nb:
					if ws[i * nb + k] > 0.5 and rumpf.has(bs[i * nb + k]):
						var pr: Vector3 = (rumpf[bs[i * nb + k]] as Transform3D) * vs[i]
						if pr.y >= float(land["yh"]):
							var sd := 0 if pr.x >= float(land["xm"]) else 1
							breit[sd] = maxf(breit[sd], absf(pr.x - float(land["xm"])))
					if ws[i * nb + k] < 0.8: continue
					var bi: int = bs[i * nb + k]
					if not ziel.has(bi): continue
					var ax: Array = achse[ziel[bi]]
					var p: Vector3 = (M[bi] as Transform3D) * vs[i]
					var ab: Vector3 = (ax[1] as Vector3) - (ax[0] as Vector3)
					var t := (p - (ax[0] as Vector3)).dot(ab) / maxf(ab.length_squared(), 1e-8)
					if t < float(ax[2]) or t > 1.0: continue
					var art := String(ziel[bi]).get_slice("_", 0)
					(r[art] as Array).append((p - ((ax[0] as Vector3) + ab * t)).length())
	var aus_ := {}
	for art in r:   # drei Viertel der Ecken liegen innerhalb (Schulterstück und Stulpe ragen einzeln weiter hinaus)
		var l: Array = r[art]
		l.sort()
		aus_[art] = float(l[int(l.size() * 0.75)]) if not l.is_empty() else 0.0
	# Körperbreite für beide Seiten gleich (die breitere: der Körper ist gleich gebaut, nur die Arme stehen in „Stehen“ ungleich)
	var b := maxf(breit[0], breit[1])
	aus_["breit"] = [b, b]
	return aus_

# Proben am Arm je Seite: [Knochen a, Knochen b, Anteil, Radius, auch seitlich davor (Unterarm, Hand: von der Seite frei)]
var proben := [[], []]
var b_becken := -1
var b_brust := -1

func _proben() -> void:
	b_becken = sk.find_bone("pelvis"); b_brust = sk.find_bone("spine_03")
	var u: float = d["land"]["u"]
	var ro: float = maxf(float(d["radien"]["upperarm"]), 0.1 * u)
	var ru: float = maxf(float(d["radien"]["lowerarm"]), 0.1 * u)
	for sd in 2:
		var e := "_l" if sd == 0 else "_r"
		var el := sk.find_bone("lowerarm" + e); var ha := sk.find_bone("hand" + e)
		var fi := ha
		for n in ["middle_03", "middle_02", "middle_01"]:
			if sk.find_bone(n + e) >= 0:
				fi = sk.find_bone(n + e)
				break
		# nur Unterarm und Hand: den Oberarm umschließt die Schulterkappe wie an main (er liegt unter dem Umhang, nicht davor)
		proben[sd] = [[el, ha, 0.35, ru, true], [el, ha, 0.7, ru, true], [el, ha, 1.0, ru, true], [ha, fi, 0.6, ru, true], [ha, fi, 1.0, ru * 0.7, true]]

# Je Bild nach Bewegung und Haltung: Ausweichen je Seite so weit, dass keine Zelle der Bahn vor der Rückseite des Arms liegt
func _setze() -> void:
	if netze.is_empty() or not (netze[0][0] as MeshInstance3D).is_visible_in_tree(): return
	var w := weichen()
	for nz in netze:
		var mi := nz[0] as MeshInstance3D
		if int(nz[1]) >= 0: mi.set_blend_shape_value(int(nz[1]), w.x)
		if int(nz[2]) >= 0: mi.set_blend_shape_value(int(nz[2]), w.y)

## Anteil der Korrekturform links und rechts (0 bis 1) zur Lage des Skeletts jetzt
func weichen() -> Vector2:
	var land: Dictionary = d["land"]
	var u: float = land["u"]; var xm: float = land["xm"]
	var zu_b: Transform3D = (d["ref"][0] as Transform3D) * sk.get_bone_global_pose(b_becken).affine_inverse()
	var zu_3: Transform3D = (d["ref"][1] as Transform3D) * sk.get_bone_global_pose(b_brust).affine_inverse()
	var y_min: float = d["y_min"]; var hb: float = d["hb"]; var baender: int = d["baender"]
	var x_h: float = d["x_h"]; var sb: float = d["sb"]
	var luft := LUFT * u
	var aus_ := Vector2.ZERO
	for sd in 2:
		var zv: PackedFloat32Array = d["zvorn"][sd]; var zg: PackedFloat32Array = d["zug"][sd]
		var brauch := 0.0
		for pr in proben[sd]:
			var p: Vector3 = sk.get_bone_global_pose(int(pr[0])).origin.lerp(sk.get_bone_global_pose(int(pr[1])).origin, float(pr[2]))
			var q3 := zu_3 * p
			var q := (zu_b * p).lerp(q3, smoothstep(float(land["yh"]), float(land["y3"]), q3.y))
			var ax := (q.x - xm) * (1.0 if sd == 0 else -1.0)
			var r: float = pr[3]
			if ax + r < x_h: continue   # Arm vor oder hinter dem Rumpf: dort weicht nichts
			var j0 := clampi(int((ax - r - x_h) / sb), 0, SPALTEN - 1)
			var j1 := SPALTEN - 1 if bool(pr[4]) else clampi(int((ax + r - x_h) / sb), 0, SPALTEN - 1)
			var k0 := int(floor((q.y - r - y_min) / hb))
			var k1 := int(floor((q.y + r + (BLICK * maxf(x_h + sb * SPALTEN - ax, 0.0) if bool(pr[4]) else 0.0) - y_min) / hb))
			var hinten := q.z - r - luft
			for k in range(maxi(k0, 0), mini(k1, baender - 1) + 1):
				for j in range(j0, j1 + 1):
					var z := k * SPALTEN + j
					if zg[z] < FEST or zv[z] <= hinten: continue
					if spur and (zv[z] - hinten) / zg[z] > brauch: print("SPUR Seite %d Probe %s q %s Radius %.3f Band %d (y %.2f) Spalte %d: vorn %.3f, hinten %.3f, Anteil %.2f" % [sd, pr, q, r, k, y_min + k * hb, j, zv[z], hinten, zg[z]])
					brauch = maxf(brauch, (zv[z] - hinten) / zg[z])
		aus_[sd] = clampf(brauch / float(d["weg"]), 0.0, 1.0)
	return aus_
