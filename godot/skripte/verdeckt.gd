class_name Verdeckt
extends RefCounted
# Passform (Chef 12.12.: „einfach auszublenden, was drunter liegt“; 15.12., 14:57 „70 A“): EINE Regel für alle Teile des Helden.
# Was in der Ruhelage unter einem anderen Teil liegt, wird nicht gezeichnet: je Ecke ein Strahl entlang der Normale nach außen
# (held.json „verdeckt“ weit); trifft er die Innenseite eines anderen Netzes und liegt der Treffer nicht am offenen Rand dieses
# Netzes (rand: am Saum bleibt alles, sonst ginge in der Bewegung ein Loch auf), ist die Ecke verdeckt. Dreiecke aus drei
# verdeckten Ecken fallen weg. Keine Tabelle je Stück, keine Namen: gilt für jede Kombination aus Volk, Statur und Ausrüstung.
# Messkern wie tests/durchstich_1631.gd (_sammle, _strahl, _nah_rand). Ergebnis je Kombination gemerkt (Speicher und user://).

const AUSSER: Array[String] = ["Eye", "Brow", "Hair", "Haar", "Bart", "Beard", "Lash", "Teeth", "Tongue"]
const ZELLE := 0.04
const FASSUNG := 1
static var nur_merken := false          # Messwerkzeug: Netze bleiben ganz, nur meta „verdeckt“ (je Fläche ein Byte je Ecke)
static var _gemerkt: Dictionary = {}    # Schlüssel -> {Netzname: [je Fläche PackedInt32Array Dreiecke, PackedByteArray Ecken weg]}
static var _netze: Dictionary = {}      # Schlüssel + Netzname -> ArrayMesh

static func werte() -> Dictionary: return Beute.d_().get("verdeckt", {})

static func wende_an(m: Node3D, sk: Skeleton3D) -> void:
	var w := werte()
	if not bool(w.get("an", false)): return
	var netze: Array[MeshInstance3D] = []
	var kenn := "%d|%s|%s|%s" % [FASSUNG, str(w.get("weit")), str(w.get("rand")), str(m.get_meta("tracht", ""))]
	for me_: Node in sk.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin == null or me.mesh == null or not me.visible: continue
		var nm := String(me.name)
		if AUSSER.any(func(x: String) -> bool: return x in nm): continue
		netze.append(me)
		kenn += "|" + nm
		for s: int in me.mesh.get_surface_count(): kenn += ",%d" % me.mesh.surface_get_array_len(s)
		for i: int in me.get_blend_shape_count(): kenn += ";%.2f" % me.get_blend_shape_value(i)
	if netze.size() < 2: return
	var key := kenn.sha256_text()
	if not _gemerkt.has(key):
		var datei := "user://verdeckt/%s.bin" % key
		var erg: Dictionary = {}
		if FileAccess.file_exists(datei):
			var f := FileAccess.open(datei, FileAccess.READ)
			var v: Variant = f.get_var()
			if v is Dictionary: erg = v
		if erg.is_empty():
			erg = rechne(netze, sk, float(w.get("weit", 0.08)), float(w.get("rand", 0.05)))
			DirAccess.make_dir_recursive_absolute("user://verdeckt")
			var f2 := FileAccess.open(datei, FileAccess.WRITE)
			if f2: f2.store_var(erg)
		_gemerkt[key] = erg
	var erg2: Dictionary = _gemerkt[key]
	for me: MeshInstance3D in netze:
		var nm := String(me.name)
		if not erg2.has(nm): continue
		var e: Array = erg2[nm]
		me.set_meta("verdeckt", e[1])
		if nur_merken: continue
		var mk := key + nm
		if not _netze.has(mk): _netze[mk] = _baue(me.mesh as ArrayMesh, e[0])
		if _netze[mk] == null: continue
		var bw: Array[float] = []
		for i: int in me.get_blend_shape_count(): bw.append(me.get_blend_shape_value(i))
		me.mesh = _netze[mk]
		for i: int in bw.size(): me.set_blend_shape_value(i, bw[i])

# Netz ohne die verdeckten Dreiecke; Ecken, Formschlüssel, Stoffe bleiben
static func _baue(alt: ArrayMesh, tri_je: Array) -> ArrayMesh:
	if alt == null: return null
	var neu := ArrayMesh.new()
	for i: int in alt.get_blend_shape_count(): neu.add_blend_shape(alt.get_blend_shape_name(i))
	neu.blend_shape_mode = alt.blend_shape_mode
	for s: int in alt.get_surface_count():
		var a := alt.surface_get_arrays(s)
		var ix: PackedInt32Array = tri_je[s]
		if ix.is_empty(): ix = PackedInt32Array([0, 0, 0])   # ganz verdeckt: Fläche bleibt (Stoffe behalten ihre Nummer), zeichnet nichts
		a[Mesh.ARRAY_INDEX] = ix
		var formen: Array = []
		for fa: Array in alt.surface_get_blend_shape_arrays(s):
			var f: Array = []
			f.resize(Mesh.ARRAY_MAX)
			for q: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT]: f[q] = fa[q]
			formen.append(f)
		neu.add_surface_from_arrays(alt.surface_get_primitive_type(s), a, formen)
		neu.surface_set_material(neu.get_surface_count() - 1, alt.surface_get_material(s))
		neu.surface_set_name(neu.get_surface_count() - 1, alt.surface_get_name(s))
	neu.custom_aabb = alt.custom_aabb
	return neu

static func _zelle(p: Vector3) -> Vector3i:
	return Vector3i(floori(p.x / ZELLE), floori(p.y / ZELLE), floori(p.z / ZELLE))

# -> {Netzname: [[je Fläche bleibende Dreiecke], [je Fläche Byte je Ecke: 1 = alle ihre Dreiecke sind weg]]}
static func rechne(netze: Array[MeshInstance3D], sk: Skeleton3D, weit: float, rand_weit: float) -> Dictionary:
	var V := PackedVector3Array(); var N := PackedVector3Array()
	var tri := PackedInt32Array(); var lage := PackedInt32Array()
	var teile: Array = []   # [Netz-Nr., Fläche, erste Ecke, Anzahl, erstes Dreieck (Stelle in tri), Länge]
	var rand := PackedInt32Array()
	var ruhe: Array[Transform3D] = []
	for i: int in sk.get_bone_count(): ruhe.append(sk.get_bone_global_rest(i))
	for li: int in netze.size():
		var me := netze[li]
		var M: Array[Transform3D] = []
		for k: int in me.skin.get_bind_count():
			var bn := me.skin.get_bind_name(k)
			var b: int = sk.find_bone(bn) if bn != "" else me.skin.get_bind_bone(k)
			M.append(ruhe[b] * me.skin.get_bind_pose(k) if b >= 0 else Transform3D.IDENTITY)
		for s: int in me.mesh.get_surface_count():
			var a := me.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ns: Variant = a[Mesh.ARRAY_NORMAL]
			var bs: Variant = a[Mesh.ARRAY_BONES]; var ws: Variant = a[Mesh.ARRAY_WEIGHTS]; var ix: Variant = a[Mesh.ARRAY_INDEX]
			var b0 := V.size(); var t0 := tri.size()
			if vs.is_empty() or bs == null or ws == null or ns == null or ix == null:
				teile.append([li, s, b0, 0, t0, 0])
				continue
			var nn: PackedVector3Array = ns
			var formen := me.mesh.surface_get_blend_shape_arrays(s)
			if not formen.is_empty():
				vs = vs.duplicate(); nn = nn.duplicate()
				var basis_v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var basis_n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
				for fi: int in formen.size():
					var g := me.get_blend_shape_value(fi)
					if absf(g) < 0.001: continue
					var fv: PackedVector3Array = formen[fi][Mesh.ARRAY_VERTEX]
					var fn: Variant = formen[fi][Mesh.ARRAY_NORMAL]
					var hat_n: bool = fn is PackedVector3Array and not (fn as PackedVector3Array).is_empty()
					for i: int in vs.size():
						vs[i] += (fv[i] - basis_v[i]) * g
						if hat_n: nn[i] += (fn[i] - basis_n[i]) * g
			var je: int = int(bs.size()) / vs.size()
			for i: int in vs.size():
				var p := Vector3.ZERO; var q := Vector3.ZERO
				for k: int in je:
					var g: float = ws[i * je + k]
					if g <= 0.0: continue
					var t: Transform3D = M[bs[i * je + k]]
					p += (t * vs[i]) * g
					q += (t.basis * nn[i]) * g
				V.append(p); N.append(q.normalized()); lage.append(li)
			var ixp: PackedInt32Array = ix
			for t: int in ixp.size(): tri.append(b0 + ixp[t])
			# offene Ränder: Kanten (Ecken mit gleichem Ort verschweißt) an nur einem Dreieck
			var schweiss: Dictionary = {}
			var wid := PackedInt32Array(); wid.resize(vs.size())
			for i: int in vs.size():
				var kk := Vector3i((vs[i] * 10000.0).round())
				if not schweiss.has(kk): schweiss[kk] = schweiss.size()
				wid[i] = schweiss[kk]
			var kanten: Dictionary = {}
			for t: int in range(0, ixp.size(), 3):
				for q2: int in 3:
					var x := wid[ixp[t + q2]]; var y := wid[ixp[t + (q2 + 1) % 3]]
					var k2 := Vector2i(mini(x, y), maxi(x, y))
					kanten[k2] = int(kanten.get(k2, 0)) + 1
			var am_rand: Dictionary = {}
			for k3: Vector2i in kanten:
				if kanten[k3] == 1: am_rand[k3.x] = true; am_rand[k3.y] = true
			for i: int in vs.size():
				if am_rand.has(wid[i]): rand.append(b0 + i)
			teile.append([li, s, b0, vs.size(), t0, ixp.size()])
	# Gitter der Dreiecke und der Randecken
	var gitter: Dictionary = {}
	for t: int in range(0, tri.size(), 3):
		var a := V[tri[t]]; var b := V[tri[t + 1]]; var c := V[tri[t + 2]]
		var lo := _zelle(a.min(b).min(c)); var hi := _zelle(a.max(b).max(c))
		if (hi - lo).length_squared() > 75: continue
		for x: int in range(lo.x, hi.x + 1):
			for y: int in range(lo.y, hi.y + 1):
				for z: int in range(lo.z, hi.z + 1):
					var k := Vector3i(x, y, z)
					if gitter.has(k): (gitter[k] as Array).append(t)
					else: gitter[k] = [t]
	var rgitter: Dictionary = {}
	for i: int in rand:
		var k := _zelle(V[i])
		if rgitter.has(k): (rgitter[k] as Array).append(i)
		else: rgitter[k] = [i]
	# je Ecke: verdeckt?
	var weg := PackedByteArray(); weg.resize(V.size())
	var rr := int(ceil(rand_weit / ZELLE))
	for i: int in V.size():
		var von := V[i] + N[i] * 0.001
		var bis := von + N[i] * weit
		var lo := _zelle(von.min(bis)); var hi := _zelle(von.max(bis))
		var best_d := INF; var best_l := -1; var best_p := Vector3.ZERO; var best_innen := false
		for x: int in range(lo.x, hi.x + 1):
			for y: int in range(lo.y, hi.y + 1):
				for z: int in range(lo.z, hi.z + 1):
					var k := Vector3i(x, y, z)
					if not gitter.has(k): continue
					for t: int in (gitter[k] as Array):
						var lt := lage[tri[t]]
						if lt == lage[i]: continue
						var a := V[tri[t]]; var b := V[tri[t + 1]]; var c := V[tri[t + 2]]
						var hit: Variant = Geometry3D.segment_intersects_triangle(von, bis, a, b, c)
						if hit == null: continue
						var d := von.distance_to(hit)
						if d >= best_d: continue
						best_d = d; best_l = lt; best_p = hit; best_innen = (b - a).cross(c - a).dot(N[i]) > 0.0
		if best_l < 0 or not best_innen: continue   # frei, oder die nächste Wand zeigt ihre Außenseite (die Lage liegt darunter)
		var c0 := _zelle(best_p)
		var am_saum := false
		for x: int in range(c0.x - rr, c0.x + rr + 1):
			for y: int in range(c0.y - rr, c0.y + rr + 1):
				for z: int in range(c0.z - rr, c0.z + rr + 1):
					var k := Vector3i(x, y, z)
					if am_saum or not rgitter.has(k): continue
					for j: int in (rgitter[k] as Array):
						if lage[j] == best_l and V[j].distance_to(best_p) < rand_weit:
							am_saum = true
							break
		if not am_saum: weg[i] = 1
	# Dreiecke aus drei verdeckten Ecken fallen weg; Ecke gilt als weg, wenn keines ihrer Dreiecke bleibt
	var erg: Dictionary = {}
	for tl: Array in teile:
		var me := netze[int(tl[0])]
		var nm := String(me.name)
		if not erg.has(nm): erg[nm] = [[], []]
		var b0: int = tl[2]; var anz: int = tl[3]; var t0: int = tl[4]; var tn: int = tl[5]
		var bleibt := PackedInt32Array()
		var ecke := PackedByteArray(); ecke.resize(anz); ecke.fill(1)
		for t: int in range(t0, t0 + tn, 3):
			if weg[tri[t]] == 1 and weg[tri[t + 1]] == 1 and weg[tri[t + 2]] == 1: continue
			for q: int in 3:
				bleibt.append(tri[t + q] - b0)
				ecke[tri[t + q] - b0] = 0
		if tn == 0:
			var ix0: Variant = me.mesh.surface_get_arrays(int(tl[1]))[Mesh.ARRAY_INDEX]
			bleibt = ix0 if ix0 is PackedInt32Array else PackedInt32Array(range(me.mesh.surface_get_array_len(int(tl[1]))))
			ecke.fill(0)
		(erg[nm][0] as Array).append(bleibt)
		(erg[nm][1] as Array).append(ecke)
	return erg
