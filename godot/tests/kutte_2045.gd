# 2045 (Chef 26.11., 00:06): Kutte MH_KUTTE (suits02 donitz_monk_robe + _hood, CC0) fest am Gegenstand novice_habit
# (HeldFigur.MH_GEGENSTAND), Pruefung ueber alle Faelle ohne Bild; Kutten-Teil aus kutte_haut_2031.gd (2031) ohne Schalter.
# 5 Voelker x Mann/Frau, Klosterschueler, in Ruhe (Stehen), Gehen und Hieb-Endbild (letztes Bild von „Hieb“ aus
# kampf-bewegungen.bin, uebertragen wie kampf/figur.gd _kaufheld), gemessen am gezeichneten Netz der Endpose:
#  durch:  sichtbare Ecken (Haende, Beinkleid …) unter dem Hals und ueber dem Knoechel vor der Lage, die sie in der Ruhelage
#          deckt (Weg und Helfer wie durchstich_1631.gd) = 0
#  kopf:   Ecken des Kopfnetzes vor der Kapuze (ohne Hoehengrenze) = 0
#  haar:   sichtbare Kopfhaarnetze (Hair*, Zopf; ohne Bart, Brauen) = 0
#  flanke: Stoff am Rumpf seitlich weiter als halbe Schulterbreite + FLANKE_PLUS = 0
#  Lagen der Kutte untereinander (Guertel, Strick, Kragen): nur genannt
# Rueckfall (HeldFigur.mh_fehlt, wie ohne .glb): Held laedt, ohne Teil_MH_KUTTE, mit der Novizenkutte des Schranks wie heute.
# Ausgabe: „K2045 <Fall> …“, am Ende „K2045 Faelle N, falsch F“ (Ende 1 bei F > 0). Ohne Kaufdateien „ohne Kauf“, 0.
# Run: godot --headless --path godot -s res://tests/kutte_2045.gd
extends "res://tests/durchstich_1631.gd"

const VOELKER := ["HUMAN", "ELF", "DWARF", "HALFLING", "HALF_ORC"]
const HALS_UNTER := 0.10      # m unter dem Halsknochen (neck_01) zaehlt als „unter dem Hals“
const KNOECHEL_UEBER := 0.12  # m ueber dem Boden (Knoechel)
const FLANKE_PLUS := 0.10     # Stoffdicke und Falten seitlich ueber der halben Schulterbreite
const RUMPF := ["pelvis", "spine_01", "spine_02", "spine_03"]

var faelle := 0
var falsch := 0

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("K2045 ohne Kauf, 0 Fehler")
		quit(0)
		return
	await _kutten()
	_rueckfall()
	print("K2045 Faelle %d, falsch %d" % [faelle, falsch])
	quit(1 if falsch else 0)

func _fall(name: String, ok: bool, text: String) -> void:
	faelle += 1
	if not ok: falsch += 1
	print("K2045 %s %s: %s" % ["ok" if ok else "FALSCH", name, text])

static func hieb_dazu(m: Node3D) -> void:
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	if ap == null or sk == null or not FileAccess.file_exists("res://daten/kampf-bewegungen.bin"): return
	var sc := Gebiet.lade_glb("res://daten/kampf-bewegungen.bin")
	var ap0 := Gebiet.finde(sc, "AnimationPlayer") as AnimationPlayer
	if ap0 and ap0.has_animation("Hieb"):
		var an := ap0.get_animation("Hieb").duplicate(true) as Animation
		var f := sk.get_bone_rest(sk.find_bone("pelvis")).origin.length() / HeldFigur.bew_becken
		var pfad := str(HeldFigur._pfad(m, sk))
		for t in range(an.get_track_count() - 1, -1, -1):
			var bn := String(an.track_get_path(t)).get_slice(":", 1)
			an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
			var ty := an.track_get_type(t)
			if ty == Animation.TYPE_SCALE_3D or (ty == Animation.TYPE_POSITION_3D and bn not in ["pelvis", "root"]) or sk.find_bone(bn) < 0:
				an.remove_track(t)
			elif ty == Animation.TYPE_POSITION_3D:
				for i in an.track_get_key_count(t): an.track_set_key_value(t, i, an.track_get_key_value(t, i) * f)
		an.loop_mode = Animation.LOOP_NONE
		ap.get_animation_library("").add_animation("Hieb", an)
	sc.free()

# Klosterschueler mit Startausruestung (novice_habit); ohne: Rueckfall wie ohne Datei
static func kutte_held(volk: String, g: String, ohne := false) -> Node3D:
	HeldFigur.mh_fehlt = ohne
	var hw := BrsHeld.fuer_spiel("Test", "Mensch", "Klosterschüler")
	var m := HeldFigur.baue({"herkunft": "Klosterschüler", "volk": volk, "aussehen": {"geschlecht": g}, "ausruestung": hw.ausruestung.duplicate()}, [])
	HeldFigur.mh_fehlt = false
	if m: hieb_dazu(m)
	return m

static func haare(m: Node3D) -> Array:
	var l := []
	for x in m.find_children("*", "MeshInstance3D", true, false):
		var n := String(x.name)
		if n.contains("Beard") or n.contains("Moustache") or n.contains("Eyebrow"): continue   # Bart bleibt im Gesicht (Kapuze deckt Kopfhaar)
		if (n.begins_with("Hair") or n.contains("Zopf") or n.contains("zopf")) and (x as MeshInstance3D).is_visible_in_tree(): l.append(n)
	return l

func _rueckfall() -> void:
	for g in ["m", "w"]:
		var m := kutte_held("HUMAN", g, true)
		if m == null:
			_fall("Rueckfall %s" % g, false, "Figur fehlt")
			continue
		root.add_child(m)
		var ku := m.find_child("Teil_MH_KUTTE", true, false)
		var hw := BrsHeld.fuer_spiel("Test", "Mensch", "Klosterschüler")
		var brust := String((hw.ausruestung.get("CHEST", {}) as Dictionary).get("base", ""))
		var sicht := []
		for x in m.find_children("*", "MeshInstance3D", true, false):
			if (x as MeshInstance3D).is_visible_in_tree(): sicht.append(String(x.name))
		_fall("Rueckfall ohne .glb %s" % g, ku == null and brust == "novice_habit" and sicht.size() > 0,
			"Held laedt, Brust %s, Teil_MH_KUTTE %s, sichtbar: %s" % [brust, "da" if ku else "nicht da", ",".join(sicht)])
		m.free()

func _kutten() -> void:
	for volk in VOELKER:
		for g in ["m", "w"]:
			var m := kutte_held(volk, g)
			if m == null:
				_fall("Kutte %s %s" % [volk, g], false, "Figur fehlt")
				continue
			root.add_child(m)
			await process_frame
			var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
			var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
			var ku := sk.find_child("Teil_MH_KUTTE", true, false) as MeshInstance3D
			if ku == null:
				_fall("Kutte %s %s" % [volk, g], false, "Teil_MH_KUTTE fehlt (Datei)")
				m.queue_free()
				continue
			var haar := haare(m)
			var netz := _sammle(sk)
			netz_lage = netz["lage"]
			var rest := []
			for i in sk.get_bone_count(): rest.append(sk.get_bone_global_rest(i))
			var lage0 := _haut(netz, rest)
			var V0: PackedVector3Array = lage0[0]; var N0: PackedVector3Array = lage0[1]
			var gitter0 := _gitter(V0, netz["tri"])
			var deckt := {}
			for i in V0.size():
				var h := _strahl(V0, netz, gitter0, V0[i] + N0[i] * 0.001, N0[i], WEIT, netz["lage"][i], false)
				if h[0] >= 0: deckt[i] = h[1]
			var hals := (sk.get_bone_global_rest(sk.find_bone("neck_01"))).origin.y - HALS_UNTER
			var schulter := absf(sk.get_bone_global_rest(sk.find_bone("upperarm_l")).origin.x - sk.get_bone_global_rest(sk.find_bone("upperarm_r")).origin.x) / 2.0
			sk.skeleton_updated.connect(_nach_update.bind(sk))
			var haltung: Node = null
			for c in sk.get_children():
				if c is HeldFigur.Haltung: haltung = c
			ap.speed_scale = 0.0
			for bew in [["Ruhe", "Stehen", 0.0], ["Gehen", "Gehen", 0.5], ["Hieb-Endbild", "Hieb", 0.999]]:
				var name := "Kutte %s %s %s" % [volk, g, bew[0]]
				if not ap.has_animation(bew[1]):
					_fall(name, false, "Bewegung %s fehlt" % bew[1])
					continue
				var an := ap.get_animation(bew[1])
				ap.play(bew[1], 0.0)
				ap.seek(an.length * float(bew[2]), true)
				if haltung:
					haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
				_posen = []
				_warte = true
				await process_frame
				await process_frame
				var lage := _haut(netz, _posen)
				var V: PackedVector3Array = lage[0]; var N: PackedVector3Array = lage[1]
				var gitter := _gitter(V, netz["tri"])
				var rand := _rand_gitter(V, netz["rand"])
				var durch := 0; var kopf := 0; var lagen := 0; var wo := {}
				for i in deckt:
					var l: int = deckt[i]
					var h := _strahl(V, netz, gitter, V[i] - N[i] * 0.001, -N[i], DURCH_WEIT, l, true)
					if h[0] < 0 or h[2] < DURCH_MIN: continue
					if _nah_rand(rand, V, h[3], l): continue
					var ln := String(netz["lname"][netz["lage"][i]])
					if ln.begins_with("Teil_MH_KUTTE"):
						lagen += 1
						continue
					if ln.contains("Regular") or ln.contains("Head"): kopf += 1
					elif V0[i].y < hals and V0[i].y > KNOECHEL_UEBER: durch += 1
					else: continue
					var k := "%s>%s %.2f m" % [ln, netz["lname"][l], V[i].y]
					wo[k] = wo.get(k, 0) + 1
				var flanke := _flanke(ku, sk, schulter)
				var oben := wo.keys()
				oben.sort_custom(func(x, y): return wo[x] > wo[y])
				_fall(name, durch == 0 and kopf == 0 and haar.is_empty() and flanke[0] == 0, "durch %d, Kopf vor Kapuze %d, Haar sichtbar %d%s, Flanke %d (weiteste %.3f m, Grenze %.3f m); Lagen der Kutte %d  %s" % [
					durch, kopf, haar.size(), (" " + ",".join(haar)) if haar.size() else "", flanke[0], flanke[1], schulter + FLANKE_PLUS, lagen,
					", ".join(oben.slice(0, 4).map(func(x): return "%s: %d" % [x, wo[x]]))])
			sk.skeleton_updated.disconnect(_nach_update)
			m.queue_free()
			await process_frame
# Stoff am Rumpf (Gewicht der Rumpfknochen >= 0,8) seitlich von der Linie Becken–Hals, im Raum des Beckens; [Anzahl, weiteste]
func _flanke(ku: MeshInstance3D, sk: Skeleton3D, schulter: float) -> Array:
	var a := ku.mesh.surface_get_arrays(0)
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var bo: PackedInt32Array = a[Mesh.ARRAY_BONES]; var we: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var n := bo.size() / vs.size()
	var M := []
	var rumpf := []
	for k in ku.skin.get_bind_count():
		var bi := sk.find_bone(ku.skin.get_bind_name(k))
		M.append(_posen[bi] * ku.skin.get_bind_pose(k))
		rumpf.append(String(ku.skin.get_bind_name(k)) in RUMPF)
	var pb: Transform3D = _posen[sk.find_bone("pelvis")]
	var hals: Vector3 = (_posen[sk.find_bone("neck_01")] as Transform3D).origin
	var achse := (hals - pb.origin).normalized()
	var anz := 0; var weit := 0.0
	for i in vs.size():
		var p := Vector3.ZERO; var wr := 0.0
		for k in n:
			var w := we[i * n + k]
			if w <= 0.0: continue
			p += (M[bo[i * n + k]] as Transform3D) * vs[i] * w
			if rumpf[bo[i * n + k]]: wr += w
		if wr < 0.8: continue
		var d := p - pb.origin
		var u := d.dot(achse)
		if u < 0.0 or u > (hals - pb.origin).length(): continue
		# nur seitlich: Abstand quer zur Blickrichtung des Beckens
		var quer := absf(d.dot(pb.basis.x.normalized()))
		weit = maxf(weit, quer)
		if quer > schulter + FLANKE_PLUS: anz += 1
	return [anz, weit]
