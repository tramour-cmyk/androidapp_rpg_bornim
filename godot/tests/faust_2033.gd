# 2033 (Knut, Fund Prüfer 2028-Ü5, 25.11.: Thessas rechte Faust zeigt mit Tusche ein fast schwarzes Loch, ohne Tusche nicht).
# Für alle Figuren mit Kaufkleid (Liste wie durchstich_1631) in Stehen, Bild 0, mit Haltung: Strahlen der Spielkamera (orthogonal,
# 30 Grad von oben, von vorn, ein Strahl je Bildpunkt bei Kamera.NAH 3,4 m auf 1080 Punkte) über ein Feld um jede Faust. Daraus die
# Tiefe je Bildpunkt und die Tusche wie tusche.gdshader 99–105 (Laplace der Tiefe im Abstand e, Linie ab knick, hintere Seite ab
# hinten_ab frei), Schattenseite (dicker Abstand, ungünstigster Fall). Gezählt werden Bildpunkte innerhalb der Faust (in allen vier
# Richtungen liegt Haut der Hand), die die Tusche fast schwarz deckt (Deckung ab DECKT) und deren Farbe ohne Tusche (Textur mal
# Eckfarbe) nicht schwarz ist. Rot (Ende 1), wenn eine Faust mehr als GRENZE solche Bildpunkte hat. Ohne Kaufdateien: „ohne Kauf“, Ende 0.
# Run: godot --headless --path godot -s res://tests/faust_2033.gd [-- --nur=<Figur>] [--mess] [--beugen=<Grad>] [--knick=<m>]
#   --mess: je Faust Öffnung (Bildpunkte, Tiefe), Fingerbeugung je Gelenk; --beugen: Finger beider Hände um so viel Grad weiter
#   gebeugt (Versuch Pose); --knick: Schwelle der Tusche (Versuch Tusche)
extends "res://tests/zerleg_2028.gd"

const FELD := 34          # halbe Seitenlänge des Felds um die Faustmitte, Bildpunkte der Spielkamera
const DECKT := 0.8        # Deckung der Tusche, ab der Haut (197/109/52) fast schwarz wird (Leuchtdichte unter etwa 0,15)
const HELL := 0.12        # Farbe ohne Tusche darüber gilt als nicht schwarz (Leuchtdichte der Textur mal Eckfarbe)
const GRENZE := 4
# Tusche wie kamera.gd: Welt (Leute, Schablone 0) px 1,3, dick 1,7, hinten_ab 0,25; Held (Schablone 2) px 0,8, dick 1,5, hinten nah 0,05
const TU_LEUTE := {"px": 1.3, "dick": 1.7, "hinten": 0.25}
const TU_HELD := {"px": 0.8, "dick": 1.5, "hinten": 0.05}

var ergebnis := {}
var mess := false
var beugen := 0.0
var daumen := 0.0
var luecke := 0.0
var knick_m := 0.06

class Beuge extends SkeletonModifier3D:
	var grad := 0.0
	var daumen := 0.0
	func _process_modification_with_delta(_d: float) -> void:
		var sk := get_skeleton()
		if sk == null: return
		for e in ["_l", "_r"]:
			var zf := sk.find_bone("index_01" + e); var kf := sk.find_bone("pinky_01" + e)
			if zf < 0 or kf < 0: continue
			var quer := (sk.get_bone_global_pose(zf).origin - sk.get_bone_global_pose(kf).origin).normalized()
			var vz := -1.0 if e == "_l" else 1.0   # wie figur.gd SchildFaust (FAUST_GRAD -50 links), rechts gespiegelt
			for f in ["index", "middle", "ring", "pinky", "thumb"]:
				for n in ["01", "02", "03"]:
					var b := sk.find_bone("%s_%s%s" % [f, n, e])
					if b < 0: continue
					var gr := daumen if f == "thumb" else grad
					if gr == 0.0 or (f == "thumb" and n == "01"): continue
					var pg := sk.get_bone_global_pose(sk.get_bone_parent(b))
					var achse := (pg.basis.inverse() * quer).normalized()
					sk.set_bone_pose_rotation(b, Quaternion(achse, deg_to_rad(gr * vz)) * sk.get_bone_pose_rotation(b))

func _initialize() -> void:
	_faust.call_deferred()

func _faust() -> void:
	if not HauptmenueHelden.da():
		print("FAUST2033 ohne Kauf, 0 Fehler")
		quit(0)
		return
	var nur := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = a.substr(6)
		if a.begins_with("--beugen="): beugen = float(a.substr(9))
		if a.begins_with("--knick="): knick_m = float(a.substr(8))
		if a.begins_with("--daumen="): daumen = float(a.substr(9))
		if a.begins_with("--luecke="): luecke = float(a.substr(9))
	mess = "--mess" in OS.get_cmdline_user_args()
	for h in ["Wachsoldat", "Zauberlehrling", "Jägerkind", "Klosterschüler", "Wanderer"]:
		for g in ["m", "w"]:
			if not HeldFigur.da(h, g): continue
			var hw := BrsHeld.fuer_spiel("Test", "Mensch", h)
			var modell := String(HeldFigur.tracht({"herkunft": h, "aussehen": {"geschlecht": g}})["modell"])
			var start_netze := ""
			for um in [false, true]:
				var aus := hw.ausruestung.duplicate()
				if um: aus["CLOAK"] = {"base": "cloak"}
				var name := modell + ("+Umhang" if um else "")
				if nur != "" and not name.begins_with(nur): continue
				var m := HeldFigur.baue({"herkunft": h, "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": aus}, [])
				if m == null: continue
				var sicht := ",".join(m.find_children("*", "MeshInstance3D", true, false).filter(func(x): return (x as MeshInstance3D).visible).map(func(x): return String(x.name)))
				if um and sicht == start_netze:
					m.free()
					continue
				start_netze = sicht
				await _eine(name, m, TU_HELD)
	var d := DirAccess.open("res://daten")
	if d:
		for f in d.get_files():
			if not (f.begins_with("held_L_") and f.ends_with(".bin")): continue
			var id := f.trim_prefix("held_L_").get_slice("_", 0)
			var name := "L_" + id
			if nur != "" and not name.begins_with(nur): continue
			var m := HeldFigur.person(id, [])
			if m == null: continue
			await _eine(name, m, TU_LEUTE)
	var rot := 0
	var summe := 0
	for k in ergebnis:
		summe += int(ergebnis[k])
		if int(ergebnis[k]) > GRENZE:
			print("FEHLER %s: %d Bildpunkte in der Faust fast schwarz nur durch die Tusche (Grenze %d)" % [k, ergebnis[k], GRENZE])
			rot += 1
	print("FAUST2033 %d Fäuste, %d Bildpunkte, %d Fehler" % [ergebnis.size(), summe, rot])
	quit(1 if rot else 0)

func _eine(name: String, m: Node3D, tu: Dictionary) -> void:
	root.add_child(m)
	await process_frame
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if sk == null or ap == null or not ap.has_animation("Stehen"):
		m.queue_free()
		return
	farben = PackedColorArray(); uvs = PackedVector2Array(); bilder = []; texte = []
	var netz := _sammle(sk)
	if netz.is_empty():
		m.queue_free()
		return
	_sammle_farben_still(sk)
	var haltung: Node = null
	for c in sk.get_children():
		if c is HeldFigur.Haltung: haltung = c
	if beugen != 0.0 or daumen != 0.0:
		var bg := Beuge.new(); bg.grad = beugen; bg.daumen = daumen
		sk.add_child(bg)
	ap.speed_scale = 0.0
	ap.play("Stehen", 0.0)
	ap.seek(0.0, true)
	if haltung:
		haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
	sk.skeleton_updated.connect(_nach_update.bind(sk))
	_posen = []
	_warte = true
	await process_frame
	await process_frame
	sk.skeleton_updated.disconnect(_nach_update)
	if _posen.is_empty():
		m.queue_free()
		return
	var lage := _haut(netz, _posen)
	var V: PackedVector3Array = lage[0]; var N: PackedVector3Array = lage[1]
	var dir := Vector3(0, -sin(deg_to_rad(NEIGUNG)), -cos(deg_to_rad(NEIGUNG)))
	var rueck := float(HeldFigur.RUECK)
	for i in V.size(): V[i] += dir * rueck * smoothstep(0.0, 0.2, N[i].dot(dir))
	var g := _gitter(V, netz["tri"])
	var quer := Vector3.RIGHT; var hoch := quer.cross(dir).normalized()
	var px := 3.4 / 1080.0 / maxf(m.scale.x, 0.01)
	var e := int(round(float(tu["px"]) * 2.0 * float(tu["dick"])))   # 1080 Punkte: e1 = px * 2, Schattenseite mal dick (NAH: zs 1)
	for s in ["_r", "_l"]:
		var hb := sk.find_bone("hand" + s); var mb := sk.find_bone("middle_02" + s)
		if hb < 0 or mb < 0: continue
		var mitte: Vector3 = ((_posen[hb] as Transform3D).origin + (_posen[mb] as Transform3D).origin) * 0.5
		var tief := {}; var hand := {}; var hell := {}; var wer := {}
		for iy in range(-FELD, FELD + 1):
			for ix in range(-FELD, FELD + 1):
				var von := mitte + quer * (ix * px) + hoch * (iy * px) - dir
				var h := _erster(V, netz, g, von, dir, 2.0)
				if h.is_empty(): continue
				var t: int = h[0]; var bc: Vector3 = h[1]
				var i0: int = netz["tri"][t]; var i1: int = netz["tri"][t + 1]; var i2: int = netz["tri"][t + 2]
				var p := V[i0] * bc.x + V[i1] * bc.y + V[i2] * bc.z
				var k := Vector2i(ix, iy)
				tief[k] = (p - von).dot(dir)
				var kn := _knochen(netz, sk, i0)
				hand[k] = kn.ends_with(s) and ["lowerarm", "hand", "index", "middle", "ring", "pinky", "thumb"].any(func(x): return kn.begins_with(x))
				hell[k] = _hell(i0, i1, i2, bc)
				wer[k] = "%s %s" % [String(netz["lname"][netz["lage"][i0]]), kn]
		# Öffnung in der Faust: zusammenhängende Bildpunkte, die nicht die Hand treffen (Kleid dahinter oder nichts), ringsum von der Hand
		# umschlossen (berühren den Rand des Felds nicht). Eine Bucht zwischen Daumen und Fingern, die nach außen offen ist, zählt nicht
		var loch_px := {}
		var gesehen := {}
		for iy in range(-FELD, FELD + 1):
			for ix in range(-FELD, FELD + 1):
				var k0 := Vector2i(ix, iy)
				if gesehen.has(k0) or hand.get(k0, false): continue
				var teil := [k0]; gesehen[k0] = true
				var offen := false; var i := 0
				while i < teil.size():
					var k: Vector2i = teil[i]; i += 1
					if absi(k.x) == FELD or absi(k.y) == FELD: offen = true
					for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var q: Vector2i = k + o
						if absi(q.x) > FELD or absi(q.y) > FELD or gesehen.has(q) or hand.get(q, false): continue
						gesehen[q] = true; teil.append(q)
				if not offen:
					for k in teil: loch_px[k] = true
		var loch := 0; var schwarz_alle := 0; var oeff := loch_px.size(); var oeff_tief := 0.0; var sprung := 0.0
		var karte := {}
		for k in loch_px:
			if not tief.has(k): continue
			var rand := INF
			for qy in range(-4, 5):
				for qx in range(-4, 5):
					var q: Vector2i = k + Vector2i(qx, qy)
					if hand.get(q, false): rand = minf(rand, float(tief[q]))
			if rand < INF: oeff_tief = maxf(oeff_tief, float(tief[k]) - rand)
		# fast schwarz nur durch die Tusche: in der Öffnung selbst oder an der Hand, wenn der tiefste Nachbar im Abstand e (Ursache der
		# Linie) in der Öffnung liegt
		for k in tief:
			var a := _tusche(tief, k, e, float(tu["hinten"]))
			if a < DECKT: continue
			schwarz_alle += 1
			if float(hell[k]) < HELL: continue
			var tq: Vector2i = k; var tz := float(tief[k])
			for q in [k + Vector2i(e, 0), k - Vector2i(e, 0), k + Vector2i(0, e), k - Vector2i(0, e)]:
				var qz := float(tief[q]) if tief.has(q) else tz + 5.0
				if qz > tz: tz = qz; tq = q
			if loch_px.has(k) or (hand[k] and loch_px.has(tq)):
				loch += 1; karte[k] = true
				sprung = maxf(sprung, tz - float(tief[k]))
		var fall: String = name + " hand" + s
		ergebnis[fall] = loch
		print("FAUST2033 %s: %d Bildpunkte fast schwarz nur durch Tusche (Öffnung %d Bildpunkte)" % [fall, loch, oeff])
		if mess:
			print("MESS2033 %s: e %d px, knick %.3f m, Öffnung %d Bildpunkte, Öffnung bis %.1f cm hinter dem Rand, Tiefensprung an Tusche bis %.1f cm, deckend %d (auch auf Dunklem)" % [fall, e, knick_m, oeff, oeff_tief * 100.0, sprung * 100.0, schwarz_alle])
			var um := {}
			for k in karte:
				um[wer[k]] = um.get(wer[k], 0) + 1
			for k in loch_px:
				var w: String = wer.get(k, "nichts")
				um["Öffnung: " + w] = um.get("Öffnung: " + w, 0) + 1
			print("MESS2033 %s Loch an: %s" % [fall, ", ".join(um.keys().map(func(x): return "%s %d" % [x, um[x]]))])
			var bz := []
			for f in ["thumb", "index", "middle", "ring", "pinky"]:
				var w := []
				var vor := hb
				for n in ["01", "02", "03"]:
					var b := sk.find_bone("%s_%s%s" % [f, n, s])
					if b < 0: continue
					w.append("%.0f" % rad_to_deg((_posen[vor] as Transform3D).basis.y.angle_to((_posen[b] as Transform3D).basis.y)))
					vor = b
				bz.append("%s %s" % [f, "/".join(w)])
			print("MESS2033 %s Beugung je Gelenk (Grad, Grund/Mittel/End): %s" % [fall, ", ".join(bz)])
			if "--karte" in OS.get_cmdline_user_args():
				for iy in range(FELD, -FELD - 1, -1):
					var z := ""
					for ix in range(-FELD, FELD + 1):
						var k := Vector2i(ix, iy)
						if not tief.has(k): z += " "; continue
						var c := "H" if hand[k] else "."
						if loch_px.has(k): c = "o"
						if karte.has(k): c = "#"
						z += c
					print("KARTE2033 %s |%s|" % [fall, z])
	m.queue_free()
	await process_frame

# Deckung der Tusche an k wie tusche.gdshader 99–105 (Schattenseite, a_licht 1)
func _tusche(tief: Dictionary, k: Vector2i, e: int, hinten_ab: float) -> float:
	var z := float(tief[k])
	var nb := []
	for o in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
		var q: Vector2i = k + o * e
		var n := float(tief[q]) if tief.has(q) else z + 5.0   # dahinter nichts: Hintergrund weit
		# Versuch Tusche (--luecke=f): eine Lücke schmaler als f * e (dahinter wieder vorn) zieht keine Linie
		if luecke > 0.0 and n - z > knick_m:
			var q2: Vector2i = k + o * int(round(e * luecke))
			var n2 := float(tief[q2]) if tief.has(q2) else z + 5.0
			if n2 - z < (n - z) * 0.5: n = z
		nb.append(n)
	var lap := absf(nb[0] + nb[1] + nb[2] + nb[3] - 4.0 * z)
	var vorn := minf(minf(nb[0], nb[1]), minf(nb[2], nb[3]))
	var hinten := smoothstep(hinten_ab, hinten_ab * 1.6, z - vorn)
	return smoothstep(knick_m, knick_m * 2.5, lap) * (1.0 - hinten)

# Leuchtdichte der Farbe ohne Licht und Tusche: Textur am UV mal Eckfarbe
func _hell(i0: int, i1: int, i2: int, bc: Vector3) -> float:
	if i0 >= farben.size(): return 1.0
	var c: Color = farben[i0] * bc.x + farben[i1] * bc.y + farben[i2] * bc.z
	var bi: int = bilder[i0]
	if bi >= 0:
		var im: Image = texte[bi]
		var uv: Vector2 = uvs[i0] * bc.x + uvs[i1] * bc.y + uvs[i2] * bc.z
		var x := int(posmod(int(uv.x * im.get_width()), im.get_width())); var y := int(posmod(int(uv.y * im.get_height()), im.get_height()))
		c = c * im.get_pixel(x, y)
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b

# wie zerleg_2028 _sammle_farben, ohne Ausgabe
func _sammle_farben_still(sk: Skeleton3D) -> void:
	for me_ in sk.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin == null or me.mesh == null or not me.is_visible_in_tree(): continue
		var nm := String(me.name)
		if AUSSER.any(func(x): return x in nm): continue
		for s in me.mesh.get_surface_count():
			var a := me.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			if vs.is_empty() or a[Mesh.ARRAY_BONES] == null or a[Mesh.ARRAY_WEIGHTS] == null or a[Mesh.ARRAY_NORMAL] == null: continue
			var cs = a[Mesh.ARRAY_COLOR]; var us = a[Mesh.ARRAY_TEX_UV]
			var mat := me.get_active_material(s)
			var tx: Texture2D = null
			if mat is ShaderMaterial: tx = mat.get_shader_parameter("tex")
			elif mat is BaseMaterial3D: tx = mat.albedo_texture
			var bi := -1
			if tx:
				var im := tx.get_image()
				if im:
					if im.is_compressed(): im.decompress()
					texte.append(im); bi = texte.size() - 1
			for i in vs.size():
				farben.append(cs[i] if cs != null and not (cs as PackedColorArray).is_empty() else Color(1, 1, 1))
				uvs.append(us[i] if us != null and not (us as PackedVector2Array).is_empty() else Vector2.ZERO)
				bilder.append(bi)
