# 438a: Haut einer Figur von Hand gerechnet (wie durchstich_1631), für sturz_frei_438a (Messung) und sturz_rechnen_438a (Werkzeug)
extends RefCounted


## Kanten eines Netzes als Streckenpaare im Raum [rel]; jede Kante einmal
static func kanten(mesh: Mesh, rel: Transform3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	var gesehen := {}
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var ix = a[Mesh.ARRAY_INDEX]
		if ix == null:
			ix = PackedInt32Array(range(vs.size()))
		for k in range(0, ix.size(), 3):
			for e in 3:
				var p := vs[ix[k + e]]
				var q := vs[ix[k + (e + 1) % 3]]
				var key := [p.snapped(Vector3.ONE * 0.001), q.snapped(Vector3.ONE * 0.001)]
				if key[0] > key[1]:
					key = [key[1], key[0]]
				if gesehen.has(key):
					continue
				gesehen[key] = true
				out.append(rel * p)
				out.append(rel * q)
	return out


## Haut der Figur: Ecken, Dreiecke, je Ecke der Knochen mit dem größten Gewicht und der Name des Netzes, Bindungen je Netz
static func sammle(sk: Skeleton3D) -> Dictionary:
	var V := PackedVector3Array()
	var tri := PackedInt32Array()
	var knochen := PackedStringArray()
	var name := PackedStringArray()
	var teile := []
	for me_ in sk.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin == null or me.mesh == null or not me.is_visible_in_tree():
			continue
		var bb := PackedInt32Array()
		var bp := []
		for k in me.skin.get_bind_count():
			var bn := me.skin.get_bind_name(k)
			bb.append(sk.find_bone(bn) if bn != "" else me.skin.get_bind_bone(k))
			bp.append(me.skin.get_bind_pose(k))
		for s in me.mesh.get_surface_count():
			var a := me.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bs = a[Mesh.ARRAY_BONES]
			var ws = a[Mesh.ARRAY_WEIGHTS]
			var ix = a[Mesh.ARRAY_INDEX]
			if vs.is_empty() or bs == null or ws == null:
				continue
			if ix == null:
				ix = PackedInt32Array(range(vs.size()))
			var formen := me.mesh.surface_get_blend_shape_arrays(s)
			if not formen.is_empty():
				vs = vs.duplicate()
				var basis_v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				for fi in formen.size():
					var w := me.get_blend_shape_value(fi)
					if absf(w) < 0.001:
						continue
					var fv: PackedVector3Array = formen[fi][Mesh.ARRAY_VERTEX]
					for i in vs.size():
						vs[i] += (fv[i] - basis_v[i]) * w
			var n: int = bs.size() / vs.size()
			var b0 := V.size()
			V.append_array(vs)
			for i in vs.size():
				var best := 0
				for k in n:
					if ws[i * n + k] > ws[i * n + best]:
						best = k
				var bi: int = bb[bs[i * n + best]]
				knochen.append(sk.get_bone_name(bi) if bi >= 0 else "")
				name.append(String(me.name))
			for k in ix.size():
				tri.append(b0 + ix[k])
			teile.append([b0, vs.size(), bs, ws, n, bb, bp])
	return {"V": V, "tri": tri, "knochen": knochen, "name": name, "teile": teile}


## Ecken in der Pose [posen] (Knochen im Raum des Gerüsts)
static func haut(netz: Dictionary, posen: Array) -> PackedVector3Array:
	var V0: PackedVector3Array = netz["V"]
	var V := PackedVector3Array()
	V.resize(V0.size())
	for tl in netz["teile"]:
		var b0: int = tl[0]
		var anz: int = tl[1]
		var bs = tl[2]
		var ws = tl[3]
		var n: int = tl[4]
		var bb: PackedInt32Array = tl[5]
		var bp: Array = tl[6]
		var M := []
		for k in bb.size():
			M.append((posen[bb[k]] as Transform3D) * (bp[k] as Transform3D) if bb[k] >= 0 else Transform3D.IDENTITY)
		for i in anz:
			var p := Vector3.ZERO
			var v := V0[b0 + i]
			for k in n:
				var w: float = ws[i * n + k]
				if w <= 0.0:
					continue
				p += ((M[bs[i * n + k]] as Transform3D) * v) * w
			V[b0 + i] = p
	return V


## Waffe und Schild in den Händen: [was, Anhänger, Kanten im Raum des Anhängers, Knochen der Seite, die nicht zählen, Seite]
static func waffen(f: Node, sk: Skeleton3D) -> Array:
	var out := []
	for at_ in f.find_children("*", "BoneAttachment3D", true, false):
		var at := at_ as BoneAttachment3D
		var bn := sk.get_bone_name(at.bone_idx)
		if not (bn.begins_with("hand") or bn.begins_with("lowerarm")):
			continue     # Haar und Bart hängen am Kopf
		var seg := PackedVector3Array()
		var drei := PackedVector3Array()     # Dreiecke des Netzes im Raum des Anhängers (Chef 11.12., 06:58: Schwert nie durch den Schild)
		for mm_ in at.find_children("*", "MeshInstance3D", true, false):
			var mm := mm_ as MeshInstance3D
			if mm.mesh == null or not mm.is_visible_in_tree():
				continue
			var rel_m: Transform3D = at.global_transform.affine_inverse() * mm.global_transform
			seg.append_array(kanten(mm.mesh, rel_m))
			for si in mm.mesh.get_surface_count():
				var arr := mm.mesh.surface_get_arrays(si)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var ix = arr[Mesh.ARRAY_INDEX]
				if ix == null or ix.is_empty():
					for v in vs:
						drei.append(rel_m * v)
				else:
					for j in ix:
						drei.append(rel_m * vs[j])
		if seg.is_empty():
			continue
		var was := String(at.get_meta("was", at.name))
		var frei := ["hand", "thumb", "index", "middle", "ring", "pinky"]
		if was.contains("shield") or bn.begins_with("lowerarm"):
			frei.append("lowerarm")
		out.append([was, at, seg, frei, "_l" if bn.ends_with("_l") else "_r", drei])
	return out


## ein Bild prüfen: Kanten von Waffe und Schild gegen die Dreiecke der Haut in [posen]; {n: Zahl der Schnitte, teile: {Text: Zahl},
## tief: cm im Boden unter [boden] (Welt-y), tief_was}. Die haltende Hand zählt nicht, beim Schild auch der Unterarm nicht.
static func bild(netz: Dictionary, waffen: Array, posen: Array, sk: Skeleton3D, boden: float) -> Dictionary:
	var V := haut(netz, posen)
	var zu_sk: Transform3D = sk.global_transform.affine_inverse()
	var r := {"n": 0, "teile": {}, "tief": 0.0, "tief_was": ""}
	# Waffe gegen Waffe: die Kanten der einen gegen die Dreiecke der anderen (Schwert durch Schild)
	for w in waffen:
		for w2 in waffen:
			if is_same(w, w2) or w.size() < 6 or w2.size() < 6:
				continue
			var m: Transform3D = (w2[1] as Node3D).global_transform.affine_inverse() * (w[1] as Node3D).global_transform
			var D: PackedVector3Array = w2[5]
			var kasten2 := AABB(D[0], Vector3.ZERO) if not D.is_empty() else AABB()
			for q in D:
				kasten2 = kasten2.expand(q)
			var treffer := 0
			for i in range(0, w[2].size(), 2):
				var p0: Vector3 = m * w[2][i]
				var p1: Vector3 = m * w[2][i + 1]
				if not kasten2.intersects_segment(p0, p1):
					continue
				for k in range(0, D.size(), 3):
					if Geometry3D.segment_intersects_triangle(p0, p1, D[k], D[k + 1], D[k + 2]) != null:
						treffer += 1
			if treffer > 0:
				r.n += treffer
				var key2 := "%s durch %s" % [w[0], w2[0]]
				r.teile[key2] = int(r.teile.get(key2, 0)) + treffer
	for w in waffen:
		var at: BoneAttachment3D = w[1]
		var rel: Transform3D = zu_sk * at.global_transform
		var S := PackedVector3Array()
		S.resize(w[2].size())
		var kasten := AABB()
		for i in w[2].size():
			S[i] = rel * w[2][i]
			if i == 0:
				kasten = AABB(S[i], Vector3.ZERO)
			else:
				kasten = kasten.expand(S[i])
			var y: float = (sk.global_transform * S[i]).y - boden
			if -y * 100.0 > r.tief:
				r.tief = -y * 100.0
				r.tief_was = w[0]
		kasten = kasten.grow(0.01)
		var tri: PackedInt32Array = netz.tri
		for k in range(0, tri.size(), 3):
			var a := V[tri[k]]
			var b := V[tri[k + 1]]
			var c := V[tri[k + 2]]
			if not (kasten.has_point(a) or kasten.has_point(b) or kasten.has_point(c)):
				continue
			var kn: String = netz.knochen[tri[k]]
			if kn.ends_with(w[4]) and (w[3] as Array).any(func(x): return kn.begins_with(x)):
				continue
			for i in range(0, S.size(), 2):
				if Geometry3D.segment_intersects_triangle(S[i], S[i + 1], a, b, c) != null:
					r.n += 1
					var key := "%s durch %s/%s" % [w[0], netz.name[tri[k]], kn]
					r.teile[key] = int(r.teile.get(key, 0)) + 1
	return r
