extends SceneTree
# 2131 (Fund Karla 2121, 30.11.: Bram im Dorf, grauer Saum der Hemd-Innenseite rund um den Hals): je Kaufperson und Heldentracht von
# vorn im Stehen (Stehen, Bild 0, Haltung sofort) wie viele Bildpunkte der Spielkamera am Hals Innenseite der Kleidung zeigen. Ohne Bild
# gerechnet (Laufbremse 1766): die Netze des Spiels (HeldFigur.person/baue, gehäutet wie durchstich_1631) werden wie die Dorfkamera
# gesehen (orthogonal, Neigung 30 Grad, Bildbreite Kamera.NAH auf 1080 Punkte) und je Bildpunkt mit Tiefe gezeichnet; Rückseiten gehen
# wie in toon.gdshader (rueck, HeldFigur.RUECK) längs des Blicks zurück. Innenseite = Dreieck eines Kleidnetzes, dessen Normale vom Blick
# weg zeigt. Kasten Hals: Kopfknochen bis HALS_UNTEN unter neck_01, HALS_BREIT je Seite. Ursache des grauen Saums (2131 Ü3): die
# Innenseite liegt im Schatten des eigenen Körpers, das Spiel zeigte sie grau (toon.gdshader light, ATTENUATION). Fehler (grau) ist jede
# sichtbare Innenseite am Hals, deren Material innen_hell nicht setzt; mit innen_hell bekommt sie Licht wie die Außenseite (Stofffarbe).
# Rot (Ende 1), wenn eine Figur über GRENZE liegt. Spalten gesamt und Blick ins Kleid (nichts dahinter) nur zur Auskunft.
# --karte: Lagenbild (o Haut/anderes, = Kleid außen, # graue Innenseite vor Haut/Kleid, % graue Innenseite ohne etwas dahinter,
# + Innenseite in Stofffarbe, S Haut dichter als HAUT_SPALT vor Kleid außen).
# Ohne Kaufdateien „ohne Kauf“, Ende 0.
# Aufruf: godot --headless --path godot -s res://tests/kragen_2131.gd [-- --nur=L_bram --karte]
const GRENZE := 0
const HALS_UNTEN := 0.10
const HALS_BREIT := 0.13
const NEIGUNG := 30.0
const PUNKT := Kamera.NAH / 1080.0   # Meter je Bildpunkt (KEEP_WIDTH, Handy 1080 breit)
const HAUT_SPALT := 0.03   # Haut, die weniger als das vor einer Kleid-Außenseite liegt, sticht durch
const AUSSER := ["Eye", "Brow", "Lash", "Teeth", "Tongue"]   # liegen im Kopf, decken den Hals nicht

var nur := ""
var karte := false
var _posen: Array = []
var _warte := false

func _initialize() -> void: _lauf.call_deferred()

## Kleidnetz: Name „Kleid…“ oder ein Kaufteil der Tracht (Male_Peasant_Body …); nicht Haut, Kopf, Haar
static func ist_kleid(n: String) -> bool:
	if n.begins_with("Kleid"): return true
	if not (n.begins_with("Male_") or n.begins_with("Female_")): return false
	for a in ["_Body", "_Arms", "_Legs", "_Feet", "_Head_Hood", "_Acc", "_Bracer", "Belt"]:
		if a in n: return true
	return false

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("KRAGEN2131 ohne Kauf"); quit(0); return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = a.substr(6)
		if a == "--karte": karte = true
	var faelle: Array = []   # [Name, Bauweise]
	var d := DirAccess.open("res://daten")
	var ids: Array = []
	for f in d.get_files():
		if f.begins_with("held_L_") and f.ends_with(".bin"): ids.append(f.trim_prefix("held_L_").get_slice("_", 0))
	ids.sort()
	for id in ids: faelle.append(["L_" + id, id])
	for h in ["Wachsoldat", "Zauberlehrling", "Jägerkind", "Klosterschüler", "Wanderer"]:
		for g in ["m", "w"]:
			if HeldFigur.da(h, g): faelle.append([String(HeldFigur.tracht({"herkunft": h, "aussehen": {"geschlecht": g}})["modell"]), [h, g]])
	var rot := 0
	var zeilen: Array = []
	for fall in faelle:
		if nur != "" and not String(fall[0]).begins_with(nur): continue
		var m: Node3D
		if fall[1] is String: m = HeldFigur.person(fall[1], [])
		else:
			var hw := BrsHeld.fuer_spiel("Test", "Mensch", fall[1][0])
			m = HeldFigur.baue({"herkunft": fall[1][0], "volk": "HUMAN", "aussehen": {"geschlecht": fall[1][1]}, "ausruestung": hw.ausruestung}, [])
		if m == null:
			print("KRAGEN2131 FEHLER %s nicht gebaut" % fall[0]); rot += 1; continue
		var e: Array = await _figur(String(fall[0]), m)
		var gr := GRENZE
		var ok: bool = e[0] >= 0 and e[0] <= gr
		if not ok: rot += 1
		zeilen.append("| %s | %d | %d | %d | %d | %s |" % [fall[0], e[0], gr, e[1], e[2], "gut" if ok else "ROT"])
	print("KRAGEN2131 TABELLE\n| Figur | graue Innenseite am Hals (Punkte) | Grenze | Innenseite am Hals gesamt | davon Blick ins Kleid | Urteil |\n|---|---|---|---|---|---|\n" + "\n".join(zeilen))
	print("KRAGEN2131 ENDE %d Figuren, %d rot" % [zeilen.size(), rot])
	quit(1 if rot > 0 else 0)

func _nach_update(sk: Skeleton3D) -> void:
	if not _warte: return
	_warte = false
	_posen = []
	for i in sk.get_bone_count(): _posen.append(sk.get_bone_global_pose(i))

## zählt die Innenseiten-Punkte am Hals einer Figur (-1: nicht messbar)
func _figur(name: String, m: Node3D) -> Array:
	root.add_child(m)
	await process_frame
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if sk == null or ap == null or not ap.has_animation("Stehen"):
		print("KRAGEN2131 FEHLER %s ohne Skelett oder Stehen" % name)
		m.queue_free(); return [-1, 0]
	var haltung: Node = null
	for c in sk.get_children():
		if c is HeldFigur.Haltung: haltung = c
	sk.skeleton_updated.connect(_nach_update.bind(sk))
	ap.speed_scale = 0.0
	ap.play("Stehen", 0.0)
	ap.seek(0.0, true)
	if haltung:
		haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
	_posen = []
	_warte = true
	for i in 3: await process_frame
	sk.skeleton_updated.disconnect(_nach_update)
	if _posen.is_empty():
		print("KRAGEN2131 FEHLER %s ohne Pose" % name)
		m.queue_free(); return [-1, 0]
	# Blick der Dorfkamera im Raum des Skeletts (Figur rotation.y 0 schaut zur Kamera; kamera.gd rotation (neigung, gieren 0, 0))
	var zu_sk := sk.global_transform.affine_inverse().basis
	var blick := (zu_sk * Vector3(0.0, -sin(deg_to_rad(NEIGUNG)), -cos(deg_to_rad(NEIGUNG)))).normalized()
	var oben := (zu_sk * Vector3(0.0, cos(deg_to_rad(NEIGUNG)), -sin(deg_to_rad(NEIGUNG)))).normalized()
	var rechts := (zu_sk * Vector3.RIGHT).normalized()
	var senk := (zu_sk * Vector3.UP).normalized()
	var kopf: Vector3 = (_posen[sk.find_bone("Head")] as Transform3D).origin
	var hals: Vector3 = (_posen[sk.find_bone("neck_01")] as Transform3D).origin
	var x0 := hals.dot(rechts) - HALS_BREIT
	var y1 := kopf.dot(oben)
	var y0 := (hals - senk * HALS_UNTEN).dot(oben)
	var bw := int(ceil(2.0 * HALS_BREIT / PUNKT)); var bh := int(ceil((y1 - y0) / PUNKT))
	var tiefe := PackedFloat32Array(); tiefe.resize(bw * bh); tiefe.fill(INF)
	var art := PackedByteArray(); art.resize(bw * bh); art.fill(0)   # 0 nichts, 1 Kleid außen, 2 Kleid innen, 3 Haut/anderes
	var roh := PackedFloat32Array(); roh.resize(bw * bh)
	var tiefe2 := PackedFloat32Array(); tiefe2.resize(bw * bh); tiefe2.fill(INF)
	var art2 := PackedByteArray(); art2.resize(bw * bh); art2.fill(0)   # dasselbe ohne Kleid-Innenseiten: was läge dahinter
	var tiefe3 := PackedFloat32Array(); tiefe3.resize(bw * bh); tiefe3.fill(INF)   # vorderste Kleid-Außenseite
	var grau := PackedByteArray(); grau.resize(bw * bh); grau.fill(0)   # Innenseite, die das Spiel im Schatten zeigt (innen_hell aus)
	var netze := PackedStringArray()
	for me_ in sk.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin == null or me.mesh == null or not me.is_visible_in_tree(): continue
		var nm := String(me.name)
		if AUSSER.any(func(x): return x in nm): continue
		var kl := ist_kleid(nm)
		netze.append(nm + ("*" if kl else ""))
		var M := []
		for k in me.skin.get_bind_count():
			var bn := me.skin.get_bind_name(k)
			var bi := sk.find_bone(bn) if bn != "" else me.skin.get_bind_bone(k)
			M.append((_posen[bi] as Transform3D) * me.skin.get_bind_pose(k) if bi >= 0 else Transform3D.IDENTITY)
		for s in me.mesh.get_surface_count():
			var mat_ = me.get_active_material(s)
			var ih = (mat_ as ShaderMaterial).get_shader_parameter("innen_hell") if mat_ is ShaderMaterial else null
			var hell: bool = ih != null and float(ih) > 0.5
			var a := me.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ns = a[Mesh.ARRAY_NORMAL]; var bs = a[Mesh.ARRAY_BONES]; var ws = a[Mesh.ARRAY_WEIGHTS]; var ix = a[Mesh.ARRAY_INDEX]
			if vs.is_empty() or bs == null or ws == null or ns == null: continue
			if ix == null: ix = PackedInt32Array(range(vs.size()))
			var formen := me.mesh.surface_get_blend_shape_arrays(s)
			if not formen.is_empty():   # Formschlüssel, wie sie an der Figur stehen (Gesicht, Statur)
				vs = vs.duplicate(); ns = (ns as PackedVector3Array).duplicate()
				for fi in formen.size():
					var w := me.get_blend_shape_value(fi)
					if absf(w) < 0.001: continue
					var fv: PackedVector3Array = formen[fi][Mesh.ARRAY_VERTEX]
					var fn = formen[fi][Mesh.ARRAY_NORMAL]
					for i in vs.size():
						vs[i] += (fv[i] - a[Mesh.ARRAY_VERTEX][i]) * w
						if fn is PackedVector3Array and not (fn as PackedVector3Array).is_empty(): ns[i] += (fn[i] - a[Mesh.ARRAY_NORMAL][i]) * w
			var nb := int(bs.size() / vs.size())
			var P := PackedVector3Array(); P.resize(vs.size())
			var Q := PackedVector3Array(); Q.resize(vs.size())
			for i in vs.size():
				var p := Vector3.ZERO; var q := Vector3.ZERO
				for k in nb:
					var w: float = ws[i * nb + k]
					if w <= 0.0: continue
					var t: Transform3D = M[bs[i * nb + k]]
					p += (t * vs[i]) * w; q += (t.basis * ns[i]) * w
				P[i] = Vector3(p.dot(rechts) - x0, p.dot(oben) - y0, p.dot(blick)); Q[i] = q.normalized()
			for t in range(0, ix.size(), 3):
				var A := P[ix[t]]; var B := P[ix[t + 1]]; var C := P[ix[t + 2]]
				var lo := Vector2(minf(A.x, minf(B.x, C.x)), minf(A.y, minf(B.y, C.y))) / PUNKT
				var hi := Vector2(maxf(A.x, maxf(B.x, C.x)), maxf(A.y, maxf(B.y, C.y))) / PUNKT
				if hi.x < 0 or hi.y < 0 or lo.x > bw or lo.y > bh: continue
				var nv := (Q[ix[t]] + Q[ix[t + 1]] + Q[ix[t + 2]]).normalized().dot(blick)   # > 0: Normale vom Blick weg (Rückseite)
				var zur := HeldFigur.RUECK * smoothstep(0.0, 0.2, nv)   # toon.gdshader rueck
				var innen := nv > 0.0
				var den := (B.y - C.y) * (A.x - C.x) + (C.x - B.x) * (A.y - C.y)
				if absf(den) < 1e-12: continue
				for py in range(maxi(0, int(lo.y)), mini(bh, int(hi.y) + 1)):
					for px in range(maxi(0, int(lo.x)), mini(bw, int(hi.x) + 1)):
						var x := (px + 0.5) * PUNKT; var y := (py + 0.5) * PUNKT
						var l1 := ((B.y - C.y) * (x - C.x) + (C.x - B.x) * (y - C.y)) / den
						var l2 := ((C.y - A.y) * (x - C.x) + (A.x - C.x) * (y - C.y)) / den
						var l3 := 1.0 - l1 - l2
						if l1 < 0.0 or l2 < 0.0 or l3 < 0.0: continue
						var z := l1 * A.z + l2 * B.z + l3 * C.z + zur
						var j := py * bw + px
						if kl and not innen and z < tiefe3[j]: tiefe3[j] = z
						if not (kl and innen) and z < tiefe2[j]:
							tiefe2[j] = z; art2[j] = 1 if kl else 3
						if z >= tiefe[j]: continue
						tiefe[j] = z
						roh[j] = z - zur
						art[j] = (2 if innen else 1) if kl else 3
						grau[j] = 1 if kl and innen and not hell else 0
	var innen := 0
	var g := 0
	for j in grau.size(): g += grau[j]
	var hinter := [0, 0, 0, 0]
	for j in art.size():
		if art[j] == 2:
			innen += 1; hinter[art2[j]] += 1
	var n: int = hinter[0]
	if karte:
		var spalt := []
		for j in art.size(): if art[j] == 2 and art2[j] == 3: spalt.append(snappedf(tiefe2[j] - roh[j], 0.005))
		spalt.sort()
		print("KRAGEN2131 %s Abstand Innenseite bis Haut dahinter (m), sortiert: %s" % [name, spalt.slice(0, 200, 10)])
	print("KRAGEN2131 %s: grau %d, Blick ins Kleid %d Punkte (Innenseite am Hals %d, dahinter Kleid außen %d, Haut/anderes %d; Kasten %dx%d, Netze %s; * Kleid)" % [
		name, g, n, innen, hinter[1], hinter[3], bw, bh, ",".join(netze)])
	if karte:   # Bild von oben nach unten: # Innenseite, = Kleid außen, o Haut/anderes, . nichts
		var z := PackedStringArray()
		for py in range(bh - 1, -1, -1):
			var s := ""
			for px in bw:
				var j := py * bw + px
				if art[j] == 3 and tiefe3[j] - tiefe[j] < HAUT_SPALT: s += "S"   # Haut dicht vor Kleid-Außenseite: Haut durch Stoff
				elif art[j] == 2 and grau[j] == 0: s += "+"   # Innenseite in Stofffarbe (innen_hell)
				elif art[j] == 2: s += "%" if art2[j] == 0 else "#"   # % Blick ins Kleid (nichts dahinter), # Innenseite vor Haut/Kleid
				else: s += ".=#o"[art[j]]
			z.append(s)
		print("\n".join(z))
	m.queue_free()
	await process_frame
	return [g, innen, n]
