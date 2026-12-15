# Berta (12.12., Ursachenanalyse Kleidung/Ausrüstung; Auftrag sokrates/berta-auftrag.md): ein Messwerkzeug für alle Familien, kein Test
# (Ende immer 0, keine Grenzen). Misst den Helden je Volk, Statur und Geschlecht mit denselben Stücken in ALLEN Bewegungen des
# AnimationPlayers, mit dem Messkern von durchstich_1631.gd (Ecken, die durch die Lage darüber stechen; gezogene Dreiecke), dazu
# starre Teile (Rückenschild, Waffe: Netze ohne Hautbindung): Ecken von Körper/Kleid im Teil (innen, Tiefe cm) und kleinster Abstand der übrigen zur Wand des Teils (Spalt, cm), je entlang der dünnen Achse des Teils.
# Run: godot --headless --path godot -s res://tests/passform_mess.gd -- [--volk=HUMAN,DWARF,HALFLING,HALF_ORC,ELF]
#   [--statur=schlank,normal,kraeftig] [--g=m,w] [--herkunft=Wanderer] [--stuecke=hood,chain_mail,cloak,shield] [--bew=<Anfang>,…]
#   [--loch=Female_Peasant,… (Loch-Maß, Emil 13.12.: Ecken der genannten Netze, die in der Bewegung keine andere Lage deckt; blendete man
#   diese Netze aus, stünde dort ein Loch. Ohne --weg laufen lassen. Je Bewegung der größte Wert der Bilder, PASSLOCH und loch_sum;
#   loch_maske: nur die Ecken, die in der Ruhelage gedeckt sind, also mit einer Maske aus der Ruhelage wegfielen)]
#   [--dehnung=1 (nur Ruhelage: Netzmaße, Dehnung jeder Figur gegen die erste)] [--bilder=4] [--mix=0.5 (Statur-Schlüssel anteilig, Reglerwert zwischen normal und Rand)] [--weg=Male_Peasant_Legs,… (Gegenprobe Lagen: Netze mit diesem Namensanfang ausblenden)]
# Ausgabe: je Figur und Bewegung eine Zeile PASS …; am Ende PASSSUMME je Figur (JSON).
extends "res://tests/durchstich_1631.gd"

var bilder := 4
const SZELLE := 0.02
const TIEF_WEIT := 0.10
var summe := {}
var ruhe_je := {}
var nur_ruhe := false
var arm_ruhe := false
var loch_namen := []
var regel := false

# Ecken, die die Regel „Verdecktes wird nicht gezeichnet“ wegnimmt (meta „verdeckt“ je Netz), in der Zählung von _sammle
func _weg(sk: Skeleton3D) -> Dictionary:
	var weg := {}; var b0 := 0
	for me_ in sk.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin == null or me.mesh == null or not me.is_visible_in_tree(): continue
		var nm := String(me.name)
		if AUSSER.any(func(x): return x in nm): continue
		var meta: Array = me.get_meta("verdeckt", [])
		for s in me.mesh.get_surface_count():
			var a := me.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			if vs.is_empty() or a[Mesh.ARRAY_BONES] == null or a[Mesh.ARRAY_WEIGHTS] == null or a[Mesh.ARRAY_NORMAL] == null: continue
			if meta.size() > s:
				for i in vs.size():
					if meta[s][i] == 1: weg[b0 + i] = true
			b0 += vs.size()
	return weg

func _arg(n: String, vor: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + n + "="): return a.substr(n.length() + 3)
	return vor

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("PASS ohne Kauf")
		quit(0)
		return
	Beute.plaetze_aus_probe = [] if _arg("umhang", "1") == "1" else null   # Messwerkzeug: alle Plätze, auch den ruhenden Umhang; --umhang=0 misst den Spielstand
	var voelker := _arg("volk", "HUMAN,DWARF,HALFLING,HALF_ORC").split(",")
	var staturen := _arg("statur", "schlank,normal,kraeftig").split(",")
	var gs := _arg("g", "m").split(",")
	var herkunft := _arg("herkunft", "Wanderer")
	var stuecke := _arg("stuecke", "hood,chain_mail,cloak,shield").split(",")
	var bew_nur := Array(_arg("bew", "").split(",", false))
	var mix := float(_arg("mix", "1.0"))
	bilder = int(_arg("bilder", "4"))
	arm_ruhe = _arg("armruhe", "") == "1"
	loch_namen = Array(_arg("loch", "").split(",", false))
	Verdeckt.nur_merken = true   # Netze bleiben ganz; --regel=1 zählt ohne die Ecken, die skripte/verdeckt.gd nicht zeichnet, und ihre Löcher
	regel = _arg("regel", "0") == "1"
	HeldFigur.probe_schildpose = _arg("schildpose", "Stehen")   # Gegenprobe: Haltung, in der der Rückenschild angelegt wird
	HeldFigur.probe_formen = _arg("schildformen", "") == "1"    # Gegenprobe: Formschlüssel (Statur) beim Anlegen mitrechnen
	nur_ruhe = _arg("dehnung", "") != ""   # --dehnung=1: nur Ruhelage, Netzmaße und Dehnung jeder Figur gegen die erste
	var platz := {"hood": "HEAD", "chain_mail": "CHEST", "cloak": "CLOAK", "shield": "OFF_HAND"}
	for volk in voelker:
		for g in gs:
			for st in staturen:
				var hw := BrsHeld.fuer_spiel("Test", String(HeldFigur.VOLK_MODELL.find_key(volk)), herkunft)
				var aus: Dictionary = hw.ausruestung.duplicate()
				for s in stuecke:
					if s == "": continue
					var e := Katalog.eintrag(s)
					var p := String(platz.get(s, ""))
					if p == "": p = {"kopf": "HEAD", "oberkoerper": "CHEST", "arme": "ARMS", "beine": "LEGS", "umhang": "CLOAK"}.get(String(e.get("platz", "")), "MAIN_HAND")
					aus[p] = {"base": s}
				var m := HeldFigur.baue({"herkunft": herkunft, "volk": volk, "aussehen": {"geschlecht": g, "statur": st}, "ausruestung": aus}, [])
				if m == null:
					print("PASS %s %s %s: kein Modell" % [volk, g, st])
					continue
				if absf(mix - 1.0) > 0.001 and st != "normal":
					for mi in m.find_children("*", "MeshInstance3D", true, false):
						var me := (mi as MeshInstance3D).mesh as ArrayMesh
						if me == null: continue
						for i in me.get_blend_shape_count():
							if String(me.get_blend_shape_name(i)) == "statur_" + st: (mi as MeshInstance3D).set_blend_shape_value(i, mix)
				for wn in Array(_arg("weg", "").split(",", false)):   # Gegenprobe Lagen (Prüfer 12.12.): untere Lage ausblenden
					for mi in m.find_children("*", "MeshInstance3D", true, false):
						if String(mi.name).begins_with(wn): (mi as MeshInstance3D).visible = false
				var name := "%s_%s_%s" % [volk, g, st] + ("" if absf(mix - 1.0) < 0.001 else "@%.2f" % mix)
				var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
				var bew := []
				if ap:
					for b in ap.get_animation_list():
						if b == "RESET": continue
						if bew_nur.is_empty() or bew_nur.any(func(x): return String(b).begins_with(x)): bew.append(String(b))
				bew.sort()
				await _mess(name, m, bew)
	if nur_ruhe and ruhe_je.size() > 1:
		var erste: String = ruhe_je.keys()[0]
		for n in ruhe_je.keys().slice(1): _dehnung(ruhe_je[erste], ruhe_je[n], erste, n)
	print("PASSSUMME " + JSON.stringify(summe))
	quit(0)

# je Netz (Name der Lage ohne Stücknummer) in der Ruhelage: Breite x, Höhe y (von–bis), Tiefe z (von–bis), m
func _netzname(l: String) -> String:
	return l.get_slice("#", 0).get_slice(".", 0)

func _netzmasse(netz: Dictionary, V: PackedVector3Array) -> Array:
	var lo := {}; var hi := {}
	for i in V.size():
		var n := _netzname(netz["lname"][netz["lage"][i]])
		if not lo.has(n):
			lo[n] = V[i]; hi[n] = V[i]
		else:
			lo[n] = (lo[n] as Vector3).min(V[i]); hi[n] = (hi[n] as Vector3).max(V[i])
	var aus := []
	for n in lo:
		aus.append("%s: breit %.3f, y %.3f–%.3f, z %.3f–%.3f" % [n, hi[n].x - lo[n].x, lo[n].y, hi[n].y, lo[n].z, hi[n].z])
	return aus

# Dehnung je Netz zwischen zwei Figuren mit gleichen Netzen (Ruhelage): je Dreieck die Streckung längs der größten und der kleinsten
# Richtung (Wurzeln der Eigenwerte von g⁻¹G aus den Kanten), Median je Netz. 1,00/1,00 = unverändert; s_groß/s_klein = Verzerrung
func _dehnung(a: Array, b: Array, na: String, nb: String) -> void:
	var netz: Dictionary = a[0]; var Va: PackedVector3Array = a[1]; var Vb: PackedVector3Array = b[1]
	var nb_netz: Dictionary = b[0]
	if Va.size() != Vb.size() or netz["tri"].size() != nb_netz["tri"].size():
		print("PASSREIHE %s -> %s: Eckenzahl %d gegen %d, Dreiecke %d gegen %d (je Netz unten geprüft)" % [na, nb, Va.size(), Vb.size(), netz["tri"].size() / 3, nb_netz["tri"].size() / 3])
	var je_a := {}; var je_b := {}
	for x in [[netz, je_a], [nb_netz, je_b]]:
		var tri: PackedInt32Array = x[0]["tri"]
		for t in range(0, tri.size(), 3):
			var n := _netzname(x[0]["lname"][x[0]["lage"][tri[t]]])
			if not x[1].has(n): x[1][n] = PackedInt32Array()
			x[1][n].append(t)
	for n in je_a:
		if not je_b.has(n) or je_a[n].size() != je_b[n].size(): continue
		var gross := []; var klein := []
		var ta: PackedInt32Array = netz["tri"]; var tb: PackedInt32Array = nb_netz["tri"]
		# Prüfer 12.12.: gleiche Reihenfolge belegen: je Dreieck dieselben Eckennummern (ab der kleinsten Nummer des Netzes)
		var ba := 1 << 30; var bb := 1 << 30
		for j in je_a[n].size():
			for c in 3: ba = mini(ba, ta[int(je_a[n][j]) + c]); bb = mini(bb, tb[int(je_b[n][j]) + c])
		var gleich := 0
		for j in je_a[n].size():
			var i0 := int(je_a[n][j]); var k0 := int(je_b[n][j])
			if ta[i0] - ba == tb[k0] - bb and ta[i0 + 1] - ba == tb[k0 + 1] - bb and ta[i0 + 2] - ba == tb[k0 + 2] - bb: gleich += 1
		print("PASSREIHE %s -> %s %s: %d von %d Dreiecken mit denselben Eckennummern" % [na, nb, n, gleich, je_a[n].size()])
		for j in je_a[n].size():
			var i := int(je_a[n][j]); var k := int(je_b[n][j])
			var e1 := Va[ta[i + 1]] - Va[ta[i]]; var e2 := Va[ta[i + 2]] - Va[ta[i]]
			var f1 := Vb[tb[k + 1]] - Vb[tb[k]]; var f2 := Vb[tb[k + 2]] - Vb[tb[k]]
			var g11 := e1.dot(e1); var g12 := e1.dot(e2); var g22 := e2.dot(e2)
			var det := g11 * g22 - g12 * g12
			if det < 1e-16: continue
			var h11 := f1.dot(f1); var h12 := f1.dot(f2); var h22 := f2.dot(f2)
			# M = g⁻¹ H
			var m11 := (g22 * h11 - g12 * h12) / det; var m12 := (g22 * h12 - g12 * h22) / det
			var m21 := (-g12 * h11 + g11 * h12) / det; var m22 := (-g12 * h12 + g11 * h22) / det
			var sp := m11 + m22; var dt := m11 * m22 - m12 * m21
			var w := sqrt(maxf(0.0, sp * sp * 0.25 - dt))
			gross.append(sqrt(maxf(0.0, sp * 0.5 + w))); klein.append(sqrt(maxf(0.0, sp * 0.5 - w)))
		if gross.is_empty(): continue
		gross.sort(); klein.sort()
		var verz := []
		for j in gross.size(): verz.append(0.0)
		print("PASSDEHNUNG %s -> %s %s: %d Dreiecke, Median groß %.2f klein %.2f (Verhältnis %.2f), 90 %% groß %.2f, 10 %% klein %.2f" % [na, nb, n, gross.size(),
			gross[gross.size() / 2], klein[klein.size() / 2], gross[gross.size() / 2] / maxf(klein[klein.size() / 2], 1e-6), gross[int(gross.size() * 0.9)], klein[int(klein.size() * 0.1)]])

# starre Teile: sichtbare Netze ohne Hautbindung unter der Figur -> [Name, Knoten, AABB im eigenen Raum]
func _starre(m: Node3D) -> Array:
	var aus := []
	for me_ in m.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin != null or me.mesh == null or not me.is_visible_in_tree(): continue
		var nm := String(me.name)
		if AUSSER.any(func(x): return x in nm): continue
		var p := me.get_parent(); var kette := nm
		while p != null and p != m and not (p is Skeleton3D):
			kette = String(p.name) + "/" + kette
			p = p.get_parent()
		var bx := me.mesh.get_aabb()
		var ax := bx.size.min_axis_index(); var a1 := (ax + 1) % 3; var a2 := (ax + 2) % 3
		var sv := PackedVector3Array(); var sg := {}
		for su in me.mesh.get_surface_count():
			var a := me.mesh.surface_get_arrays(su)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ix = a[Mesh.ARRAY_INDEX]
			if ix == null: ix = PackedInt32Array(range(vs.size()))
			for t in range(0, ix.size(), 3):
				var b0 := sv.size()
				var A := vs[ix[t]]; var B := vs[ix[t + 1]]; var C := vs[ix[t + 2]]
				sv.append(A); sv.append(B); sv.append(C)
				for x in range(floori(minf(A[a1], minf(B[a1], C[a1])) / SZELLE), floori(maxf(A[a1], maxf(B[a1], C[a1])) / SZELLE) + 1):
					for y in range(floori(minf(A[a2], minf(B[a2], C[a2])) / SZELLE), floori(maxf(A[a2], maxf(B[a2], C[a2])) / SZELLE) + 1):
						var k := Vector2i(x, y)
						if sg.has(k): sg[k].append(b0)
						else: sg[k] = [b0]
		aus.append([kette, me, bx, sg, sv])
	return aus

func _mess(name: String, m: Node3D, bewegungen: Array) -> void:
	root.add_child(m)
	await process_frame
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if sk == null or ap == null:
		m.queue_free()
		return
	var netz := _sammle(sk)
	if netz.is_empty():
		m.queue_free()
		return
	netz_lage = netz["lage"]
	var weg := _weg(sk) if regel else {}
	var regel_loch_sum := 0
	var rest := []
	for i in sk.get_bone_count(): rest.append(sk.get_bone_global_rest(i))
	var lage0 := _haut(netz, rest)
	var V0: PackedVector3Array = lage0[0]
	var N0: PackedVector3Array = lage0[1]
	var hoehe := 0.0
	for v in V0: hoehe = maxf(hoehe, v.y)
	var gitter0 := _gitter(V0, netz["tri"])
	var deckt := {}
	for i in V0.size():
		var h := _strahl(V0, netz, gitter0, V0[i] + N0[i] * 0.001, N0[i], WEIT, netz["lage"][i], false)
		if h[0] >= 0: deckt[i] = h[1]
	var laengen := _kanten(V0, netz["tri"])
	var starr := _starre(m)
	var hand_lage := {}
	for li in netz["lname"].size():
		if "HAND" in String(netz["lname"][li]).to_upper(): hand_lage[li] = true
	var loch_lage := {}; var loch_ecken := 0; var loch_maske := 0
	var war_loch := {}; var stich_je := {}   # je Ecke der Ruhemaske: je Loch gewesen; Zahl der Bilder mit Durchstich
	for li in netz["lname"].size():
		if loch_namen.any(func(x): return _netzname(netz["lname"][li]).begins_with(x)): loch_lage[li] = true
	if not loch_lage.is_empty():
		for i in V0.size():
			if loch_lage.has(netz["lage"][i]):
				loch_ecken += 1
				if deckt.has(i) and not loch_lage.has(deckt[i]): loch_maske += 1
	print("PASSFIGUR %s: Höhe %.3f m, %d Ecken, davon %d bedeckt, Lagen %d, starr %s" % [name, hoehe, V0.size(), deckt.size(), netz["lname"].size(), ", ".join(starr.map(func(x): return x[0]))])
	for z in _netzmasse(netz, V0): print("PASSNETZ %s %s" % [name, z])
	ruhe_je[name] = [netz, V0]
	if nur_ruhe:
		m.queue_free()
		await process_frame
		return
	sk.skeleton_updated.connect(_nach_update.bind(sk))
	var haltung: Node = null
	for c in sk.get_children():
		if c is HeldFigur.Haltung: haltung = c
	ap.speed_scale = 0.0
	var su := {"hoehe": snappedf(hoehe, 0.001), "ecken": V0.size(), "durch_max": 0, "durch_bew": "", "durch_sum": 0, "zug_max": 0, "zug_bew": "", "bew": bewegungen.size(), "starr": {}, "wo": {}, "paare": {}, "tief_sum": 0, "tief_cm": 0.0, "loch_sum": 0, "loch_ecken": loch_ecken, "loch_maske_sum": 0, "loch_maske_durch_sum": 0, "loch_maske_ecken": loch_maske}
	for bew in bewegungen:
		if not ap.has_animation(bew): continue
		var an := ap.get_animation(bew)
		var durch := 0; var zug := 0; var wo := {}
		var tief_n := 0; var tief_m := 0.0   # Prüfer 12.12.: Durchstiche tiefer als DURCH_WEIT (3 cm) bis TIEF_WEIT mitmessen
		var st_zeile := {}
		var loch := 0; var loch_m := 0; var loch_d := 0
		var rloch := 0
		for b in bilder:
			var t := an.length * float(b) / float(bilder)
			ap.play(bew, 0.0)
			ap.seek(t, true)
			if haltung:
				haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
			_posen = []
			_warte = true
			await process_frame
			await process_frame
			if _posen.is_empty(): continue
			if arm_ruhe:   # Gegenprobe: Arme bleiben wie in der Ruhelage am Schlüsselbein (nur die Armbewegung fällt weg)
				for bi in sk.get_bone_count():
					var bn := sk.get_bone_name(bi)
					if not (bn.begins_with("upperarm") or bn.begins_with("lowerarm") or bn.begins_with("hand") or bn.begins_with("thumb") or bn.begins_with("index") or bn.begins_with("middle") or bn.begins_with("ring") or bn.begins_with("pinky")): continue
					var pa := sk.get_bone_parent(bi)
					if pa >= 0: _posen[bi] = (_posen[pa] as Transform3D) * sk.get_bone_rest(bi)
			var lage := _haut(netz, _posen)
			var V: PackedVector3Array = lage[0]
			var N: PackedVector3Array = lage[1]
			var gitter := _gitter(V, netz["tri"])
			var rand := _rand_gitter(V, netz["rand"])
			if not loch_lage.is_empty():   # Loch-Maß: Ecken der Lochnetze, über denen (entlang der Normale, bis WEIT) keine andere Lage liegt
				var lf := 0; var lm := 0; var ld := 0
				for i in V.size():
					if not loch_lage.has(netz["lage"][i]): continue
					var hl := _strahl(V, netz, gitter, V[i] + N[i] * 0.001, N[i], WEIT, netz["lage"][i], false)
					if hl[0] < 0 or loch_lage.has(hl[1]):
						lf += 1
						# in Ruhe gedeckt (fiele mit einer Ruhemaske weg), jetzt frei; sticht die Ecke nur durch ihre Decklage (die liegt
						# bis TIEF_WEIT hinter ihr), ist das kein Loch, sondern der Durchstich, den die Maske entfernt
						if deckt.has(i) and not loch_lage.has(deckt[i]):
							if _strahl(V, netz, gitter, V[i] - N[i] * 0.001, -N[i], TIEF_WEIT, deckt[i], true)[0] < 0:
								lm += 1; war_loch[i] = true
							else:
								ld += 1; stich_je[i] = int(stich_je.get(i, 0)) + 1
				loch = maxi(loch, lf); loch_m = maxi(loch_m, lm); loch_d = maxi(loch_d, ld)
			if regel:   # Löcher der Regel: nicht gezeichnete Ecken, über denen in diesem Bild nichts liegt
				var rl := 0
				for i in weg:
					if _strahl(V, netz, gitter, V[i] + N[i] * 0.001, N[i], WEIT, netz["lage"][i], false)[0] < 0: rl += 1
				rloch = maxi(rloch, rl)
			var n := 0; var nt := 0; var tm := 0.0
			var wo_b := {}
			for i in deckt:
				if weg.has(i): continue
				var l: int = deckt[i]
				var h := _strahl(V, netz, gitter, V[i] - N[i] * 0.001, -N[i], DURCH_WEIT, l, true)
				if h[0] < 0:
					var h2 := _strahl(V, netz, gitter, V[i] - N[i] * 0.001, -N[i], TIEF_WEIT, l, true)
					if h2[0] >= 0 and not _nah_rand(rand, V, h2[3], l):
						nt += 1; tm = maxf(tm, float(h2[2]))
					continue
				if h[2] < DURCH_MIN: continue
				if _nah_rand(rand, V, h[3], l): continue
				n += 1
				var k := "%s>%s" % [netz["lname"][netz["lage"][i]], netz["lname"][l]]
				wo_b[k] = wo_b.get(k, 0) + 1
			if n > durch:
				durch = n; wo = wo_b
			if nt > tief_n: tief_n = nt
			tief_m = maxf(tief_m, tm)
			zug = maxi(zug, _zug(V, netz["tri"], laengen))
			# starre Teile: Ecken von Körper/Kleid im Raum des Teils; innen = ungerade Zahl von Wänden des Teils über der Ecke
			# (entlang seiner dünnen Achse), Tiefe und Spalt = Abstand zur nächsten Wand entlang dieser Achse
			for s in starr:
				var me := s[1] as MeshInstance3D
				var rel := sk.global_transform.affine_inverse() * me.global_transform
				var inv := rel.affine_inverse()
				var bx: AABB = s[2]
				var ax := bx.size.min_axis_index()
				var a1 := (ax + 1) % 3; var a2 := (ax + 2) % 3
				var lo := bx.position; var hi := bx.position + bx.size
				var skal: float = rel.basis.get_scale()[ax]
				var sg: Dictionary = s[3]
				var sv: PackedVector3Array = s[4]
				# je Ecke im Umriss des Teils: Abstand unter der untersten (dm) und über der obersten Wand (dp), m; beide negativ = zwischen den Wänden
				var dm := PackedFloat32Array(); var dp := PackedFloat32Array(); var di := PackedInt32Array()
				var in_hand: bool = not String(s[0]).begins_with("Ruecken")
				for i in V.size():
					if in_hand and hand_lage.has(netz["lage"][i]): continue   # die Faust um den Griff zählt nicht
					var p: Vector3 = inv * V[i]
					if p[a1] < lo[a1] or p[a1] > hi[a1] or p[a2] < lo[a2] or p[a2] > hi[a2]: continue
					if p[ax] < lo[ax] - 0.3 / skal or p[ax] > hi[ax] + 0.3 / skal: continue
					var k := Vector2i(floori(p[a1] / SZELLE), floori(p[a2] / SZELLE))
					if not sg.has(k): continue
					var hmin := INF; var hmax := -INF
					for ti in sg[k]:
						var A := sv[ti]; var B := sv[ti + 1]; var C := sv[ti + 2]
						var d := (B[a2] - C[a2]) * (A[a1] - C[a1]) + (C[a1] - B[a1]) * (A[a2] - C[a2])
						if absf(d) < 1e-12: continue
						var u := ((B[a2] - C[a2]) * (p[a1] - C[a1]) + (C[a1] - B[a1]) * (p[a2] - C[a2])) / d
						var w := ((C[a2] - A[a2]) * (p[a1] - C[a1]) + (A[a1] - C[a1]) * (p[a2] - C[a2])) / d
						if u < 0.0 or w < 0.0 or u + w > 1.0: continue
						var h: float = u * A[ax] + w * B[ax] + (1.0 - u - w) * C[ax]
						hmin = minf(hmin, h); hmax = maxf(hmax, h)
					if hmin == INF: continue
					dm.append((hmin - p[ax]) * skal); dp.append((p[ax] - hmax) * skal); di.append(i)
				# Körperseite: wo mehr Ecken außerhalb liegen
				var n_m := 0; var n_p := 0
				for j in dm.size():
					if dm[j] > 0.0: n_m += 1
					elif dp[j] > 0.0: n_p += 1
				var innen := 0; var tief := 0.0; var spalt := INF; var von := {}
				for j in dm.size():
					var nah: float = dm[j] if n_m >= n_p else dp[j]     # Abstand vor der körpernahen Wand (negativ: dahinter)
					var fern: float = dp[j] if n_m >= n_p else dm[j]    # hinter der fernen Wand (positiv: ganz durch)
					if nah > 0.0: spalt = minf(spalt, nah)
					elif in_hand:
						# in der Hand (geschlossener Körper: Klinge, Stab): nur zwischen den Wänden zählt, sonst läge alles jenseits der
						# Klingenebene (Bein hinter dem hängenden Schwert) mit im Teil
						if fern < 0.0:
							innen += 1; tief = maxf(tief, minf(-nah, -fern))
							var q := _netzname(netz["lname"][netz["lage"][di[j]]]); von[q] = int(von.get(q, 0)) + 1
					elif fern < 0.10:
						innen += 1; tief = maxf(tief, -nah)
						var q := _netzname(netz["lname"][netz["lage"][di[j]]]); von[q] = int(von.get(q, 0)) + 1
				var z: Dictionary = st_zeile.get(s[0], {"innen": 0, "tief": 0.0, "spalt_min": INF, "spalt_max": 0.0, "von": {}})
				if innen > z["innen"]: z["von"] = von
				z["innen"] = maxi(z["innen"], innen); z["tief"] = maxf(z["tief"], tief)
				if spalt < INF:
					z["spalt_min"] = minf(z["spalt_min"], spalt); z["spalt_max"] = maxf(z["spalt_max"], spalt)
				st_zeile[s[0]] = z
		var oben := wo.keys()
		oben.sort_custom(func(x, y): return wo[x] > wo[y])
		var st_txt := []
		for k in st_zeile:
			var z: Dictionary = st_zeile[k]
			var vk: Array = z["von"].keys()
			vk.sort_custom(func(x, y): return z["von"][x] > z["von"][y])
			st_txt.append("%s innen %d tief %.1f cm Spalt %.1f–%.1f cm von [%s]" % [k, z["innen"], z["tief"] * 100.0, (z["spalt_min"] if z["spalt_min"] < INF else -0.01) * 100.0, z["spalt_max"] * 100.0,
				", ".join(vk.slice(0, 4).map(func(x): return "%s %d" % [x, z["von"][x]]))])
			var g: Dictionary = su["starr"].get(k, {"innen_max": 0, "innen_bew": "", "tief_max": 0.0, "spalt_max": 0.0, "spalt_bew": "", "bew_innen": 0})
			if z["innen"] > g["innen_max"]:
				g["innen_max"] = z["innen"]; g["innen_bew"] = bew
			g["tief_max"] = snappedf(maxf(g["tief_max"], z["tief"] * 100.0), 0.1)
			if z["spalt_max"] * 100.0 > g["spalt_max"]:
				g["spalt_max"] = snappedf(z["spalt_max"] * 100.0, 0.1); g["spalt_bew"] = bew
			if z["innen"] > 0: g["bew_innen"] += 1
			su["starr"][k] = g
		print("PASS %s %s: durch %d, tiefer %d (bis %.1f cm), Zug %d | %s | %s" % [name, bew, durch, tief_n, tief_m * 100.0, zug, ", ".join(oben.slice(0, 3).map(func(x): return "%s: %d" % [x, wo[x]])), "; ".join(st_txt)])
		su["durch_sum"] += durch
		if regel:
			su["regel_weg"] = weg.size(); su["regel_loch_sum"] = int(su.get("regel_loch_sum", 0)) + rloch; su["regel_loch_max"] = maxi(int(su.get("regel_loch_max", 0)), rloch)
			if rloch > 0: print("PASSREGELLOCH %s %s: %d" % [name, bew, rloch])
		if not loch_lage.is_empty():
			su["loch_sum"] += loch; su["loch_maske_sum"] += loch_m; su["loch_maske_durch_sum"] += loch_d
			print("PASSLOCH %s %s: %d von %d Ecken frei; von %d in Ruhe gedeckten %d Loch, %d Durchstich" % [name, bew, loch, loch_ecken, loch_maske, loch_m, loch_d])
		su["tief_sum"] += tief_n; su["tief_cm"] = snappedf(maxf(su["tief_cm"], tief_m * 100.0), 0.1)
		for k in wo:   # je Paar (Netzname ohne Stücknummer), Summe über alle Bewegungen: das Hauptmaß
			var kk := " > ".join(Array(String(k).split(">")).map(func(x): return _netzname(x)))
			su["paare"][kk] = int(su["paare"].get(kk, 0)) + int(wo[k])
		if durch > su["durch_max"]:
			su["durch_max"] = durch; su["durch_bew"] = bew
		if zug > su["zug_max"]:
			su["zug_max"] = zug; su["zug_bew"] = bew
		for k in wo: su["wo"][k] = maxi(int(su["wo"].get(k, 0)), int(wo[k]))
	# nur die fünf größten Lagenpaare behalten
	var ks: Array = su["wo"].keys()
	ks.sort_custom(func(x, y): return su["wo"][x] > su["wo"][y])
	var w5 := {}
	for k in ks.slice(0, 5): w5[k] = su["wo"][k]
	su["wo"] = w5
	if not loch_lage.is_empty():
		# Maske „immer gedeckt“: Ecken der Ruhemaske, die in keinem Bild ein Loch waren; wie viele Durchstiche (je Bild gezählt) sie nimmt
		var st_alle := 0; var st_immer := 0
		for i in stich_je:
			st_alle += int(stich_je[i])
			if not war_loch.has(i): st_immer += int(stich_je[i])
		su["loch_immer_ecken"] = loch_maske - war_loch.size(); su["loch_stich_bilder"] = st_alle; su["loch_stich_bilder_immer"] = st_immer
		print("PASSLOCHMASKE %s: Ruhemaske %d Ecken, davon nie Loch %d; Durchstiche je Bild gezählt %d, davon an Ecken, die nie Loch waren, %d" % [name, loch_maske, loch_maske - war_loch.size(), st_alle, st_immer])
	summe[name] = su
	print("PASSFIGURSUMME %s %s" % [name, JSON.stringify(su)])
	sk.skeleton_updated.disconnect(_nach_update)
	m.queue_free()
	await process_frame
