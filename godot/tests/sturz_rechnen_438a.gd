# 438a Werkzeug (kein Test): rechnet vorab, wie Schwertarm und Schildarm in Sturz_* und Auf_* stehen müssen, damit Waffe und Schild
# weder durch Körper und Kleidung noch durch den Boden gehen, und schreibt das Ergebnis nach regeln/sturz_frei.json (figur.gd liest
# es beim Laden, mit_delta). Die Paketbewegungen (Sword & Shield) nehmen auf Waffe und Boden keine Rücksicht: roh gemessen steckt das
# Schwert bis 45 cm im Boden und geht durch Bein und Rumpf, der Schild durch den Oberarm.
# Weg: je Paar (Sturz und Aufstehen als eine Folge) und je Bild die Haut in der Pose des Bilds in ein Gitter (ZELLE), die Waffe als
# Punkte an der Hand. Gesucht je Bild die kleinste Drehung von Oberarm, Unterarm und Hand, bei der kein Punkt der Waffe in einer
# Zelle der Haut oder unter dem Boden liegt; die Hand soll bleiben, wo sie ist (am Boden streng), das Ergebnis darf von Bild zu Bild
# kaum springen. Danach über die Zeit geglättet und noch einmal gerechnet (DURCHGAENGE); das erste Bild der Folge (Kampfhaltung) ohne Drehung.
# Bezugsfigur: Wachsoldat (Mensch, Mann) mit Langschwert und Rundschild. Ob es an allen Helden stimmt, misst sturz_frei_438a.gd.
# Aufruf: godot --headless --path godot -s res://tests/sturz_rechnen_438a.gd [-- --paare=vorn,links --aus=<datei>]
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Haut = preload("res://tests/haut_438a.gd")
const Figur = preload("res://kampf/figur.gd")
var FPS := 30.0     # --fps=60: auch die Bilder dazwischen (das Spiel spielt schneller als die Quelle und trifft sie)
var von_datei := ""
var ende_ruhe := false     # --ende-ruhe: Versuch 11.12. (letztes Bild mit den Armen der Grundhaltung): 2 Bilder mit Durchstich mehr, nicht genommen
var kf_glatt := 1.0  # Glätten und Preis der Zeit gelten je 1/30 s
const ZELLE := 0.025
const PUNKT_M := 0.03          # Abstand der Punkte auf den Kanten der Waffe
const DURCHGAENGE := 5
const NACH := 4               # Durchgänge zum Nachbessern nach dem letzten Glätten
const BODEN_M := 0.03         # so hoch über dem Boden soll die Waffe bleiben
const W_DREH := [2.0, 1.0, 0.3]     # Oberarm, Unterarm, Hand: Preis je rad²
const W_ZEIT := 3.0
const W_ZEIT_NACH := 25.0       # beim Nachbessern hängt ein Bild fest an seinen Nachbarn (sonst springt es)
const NEUSTARTS := 40
const NEUSTART_RAD := 0.3
const GLATT := 2.5             # Bilder (Gauß)
const GLATT_ENDE := 1.2
const GLATT_NACH := 0.6        # nach dem Nachbessern noch einmal leicht glätten
const RUHE := "SS_IdleCombat"  # das letzte Bild des Aufstehens hält die Arme wie die Grundhaltung (der Übergang dorthin bewegt sie dann kaum)

var _posen := []
var sk: Skeleton3D
var anim: AnimationPlayer
var fg: Node
var boden := 0.0

# Zustand der Kostenrechnung (ein Bild, eine Waffe)
var k_gp := Transform3D()
var k_q0 := []
var k_pos := []
var k_rel := Transform3D()
var k_pkt := PackedVector3Array()
var k_gitter := {}
var k_maske := 0
var k_hand0 := Vector3.ZERO
var k_fest := 1.0
var k_vor = null
var k_nach = null
var k_welt := Transform3D()
var rechnungen := 0
var k_nachbessern := false


func _initialize() -> void:
	_run.call_deferred()


func _merk() -> void:
	_posen = []
	for i in sk.get_bone_count():
		_posen.append(sk.get_bone_global_pose(i))


func _run() -> void:
	var paare := []
	var aus := "res://regeln/sturz_frei.json"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--paare="):
			paare = Array(a.substr(8).split(","))
		elif a == "--ende-ruhe":
			ende_ruhe = true
		elif a.begins_with("--fps="):
			FPS = float(a.substr(6))
			kf_glatt = FPS / 30.0
		elif a.begins_with("--aus="):
			aus = a.substr(6)
		elif a.begins_with("--von="):     # von diesem Ergebnis aus nur nachbessern (gleiche --fps), mit Neustarts an Bildern, die noch stoßen
			von_datei = a.substr(6)
	Figur.sturz_roh = true
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	var bis := Time.get_ticks_msec() + 15000
	while kf.playing and Time.get_ticks_msec() < bis:
		await process_frame
	kf.playing = true
	for id in kf.figures:
		kf.figures[id].set_process(false)
	fg = kf.figures["hero"]
	if not fg.kauf:
		print("STURZRECHNEN ohne Kauf")
		quit(0)
		return
	sk = _find(fg.model, "Skeleton3D") as Skeleton3D
	anim = fg.anim
	sk.skeleton_updated.connect(_merk)
	boden = fg.global_position.y
	var netz := Haut.sammle(sk)
	var waffen := Haut.waffen(fg, sk)
	# je Ecke: 1 Körper, 2 rechte Hand und Unterarm, 4 linke Hand und Unterarm (die haltende Seite zählt für ihre Waffe nicht)
	var art := PackedByteArray()
	art.resize(netz.V.size())
	for i in netz.V.size():
		var kn: String = netz.knochen[i]
		var arm: bool = ["hand", "thumb", "index", "middle", "ring", "pinky", "lowerarm"].any(func(x): return kn.begins_with(x))
		art[i] = (2 if kn.ends_with("_r") else 4) if arm else 1
	if paare.is_empty():
		for n in anim.get_animation_list():
			if String(n).begins_with("Sturz_") and anim.has_animation("Auf_" + String(n).substr(6)):
				paare.append(String(n).substr(6))
	paare.sort()
	var ergebnis := {}
	for lage in paare:
		var folge := []     # [Bewegung, Zeit]
		var roh := {}
		for n in ["Sturz_" + lage, "Auf_" + lage]:
			var an := anim.get_animation(n)
			roh[n] = an.duplicate(true)
			for i in int(round(an.length * FPS)) + 1:
				folge.append([n, minf(i / FPS, an.length)])
		var N := folge.size()
		var pkt := []
		var rel0 := []
		var rel_weit := []
		for w in waffen:
			pkt.append(_punkte(w[2]))
			rel_weit.append(0.0)
		var x := []     # je Waffe je Bild 9 Zahlen (Drehvektoren Oberarm, Unterarm, Hand)
		for w in waffen:
			var r := []
			for i in N:
				r.append(PackedFloat64Array([0, 0, 0, 0, 0, 0, 0, 0, 0]))
			x.append(r)
		var ende := []     # je Waffe: Drehungen des letzten Bilds, mit denen die Arme wie in der Grundhaltung stehen
		var ruhe_an := anim.get_animation(RUHE) if anim.has_animation(RUHE) else null
		var letzt_an: Animation = roh["Auf_" + lage]
		for w in waffen:
			var v := PackedFloat64Array([0, 0, 0, 0, 0, 0, 0, 0, 0])
			if ruhe_an != null and ende_ruhe:
				for k in 3:
					var b := sk.find_bone(["upperarm", "lowerarm", "hand"][k] + String(w[4]))
					var dq: Quaternion = _roh_dreh(letzt_an, b, letzt_an.length).inverse() * _roh_dreh(ruhe_an, b, 0.0)
					var av := dq.get_axis() * dq.get_angle() if dq.get_angle() > 1e-6 else Vector3.ZERO
					if dq.get_angle() > PI:
						av = -dq.get_axis() * (TAU - dq.get_angle())
					v[k * 3] = av.x; v[k * 3 + 1] = av.y; v[k * 3 + 2] = av.z
			ende.append(v)
			print("STURZRECHNEN %s %s: Ende wie %s, Drehung %.0f°/%.0f°/%.0f°" % [lage, w[0], RUHE, rad_to_deg(Vector3(v[0], v[1], v[2]).length()),
				rad_to_deg(Vector3(v[3], v[4], v[5]).length()), rad_to_deg(Vector3(v[6], v[7], v[8]).length())])
			x[ende.size() - 1][N - 1] = v
		var haupt := DURCHGAENGE
		if von_datei != "":
			haupt = 0
			var alt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(von_datei))["bewegungen"]
			for wi in waffen.size():
				for k in 3:
					var bn: String = ["upperarm", "lowerarm", "hand"][k] + String(waffen[wi][4])
					var j := {}
					for i in N:
						var n: String = folge[i][0]
						j[n] = int(j.get(n, -1)) + 1
						var q: Array = alt[n][bn][mini(j[n], alt[n][bn].size() - 1)]
						var qq := Quaternion(q[0], q[1], q[2], q[3]).normalized()
						var av := qq.get_axis() * qq.get_angle() if qq.get_angle() > 1e-6 else Vector3.ZERO
						if qq.get_angle() > PI:
							av = -qq.get_axis() * (TAU - qq.get_angle())
						x[wi][i][k * 3] = av.x; x[wi][i][k * 3 + 1] = av.y; x[wi][i][k * 3 + 2] = av.z
		for durchgang in haupt + NACH:
			var nach: bool = durchgang >= haupt     # Nachbessern: nur Bilder, die nach dem Glätten wieder stoßen, Nachbarn fest
			k_nachbessern = nach
			var x_alt := []
			for wi in waffen.size():
				x_alt.append(x[wi].duplicate())
			_schreiben(roh, folge, waffen, x)
			var rest := 0.0
			var t0 := Time.get_ticks_msec()
			for i in N:
				var n: String = folge[i][0]
				if anim.current_animation != n:
					anim.play(n, 0.0)
				anim.speed_scale = 0.0     # sonst läuft die Bewegung im Bild weiter und die Pose gehört zu einer späteren Zeit
				anim.seek(folge[i][1], true)
				await process_frame
				var V := Haut.haut(netz, _posen)
				var gitter_haut := _gitter(V, netz.tri, art)
				k_welt = sk.global_transform
				# Chef 11.12., 06:58 („oder das Schwert durch das Schild stecke“): für jede Waffe steht die andere, wo sie nach dem letzten
				# Durchgang ist, als Hindernis im Gitter (wie Körper)
				var gitter_je := []
				for wi in waffen.size():
					var gz: Dictionary = gitter_haut.duplicate()
					for wj in waffen.size():
						if wj == wi or waffen[wj].size() < 6:
							continue
						var mm: Transform3D = k_welt.affine_inverse() * (waffen[wj][1] as Node3D).global_transform
						var D: PackedVector3Array = waffen[wj][5]
						var VV := PackedVector3Array()
						VV.resize(D.size())
						for q in D.size():
							VV[q] = mm * D[q]
						var tt := PackedInt32Array(range(D.size()))
						var aa := PackedByteArray()
						aa.resize(D.size())
						aa.fill(1)
						var g2 := _gitter(VV, tt, aa)
						for z in g2:
							gz[z] = int(gz.get(z, 0)) | int(g2[z])
					gitter_je.append(gz)
				for wi in waffen.size():
					var w: Array = waffen[wi]
					k_gitter = gitter_je[wi]
					var seite: String = w[4]
					var kette := [sk.find_bone("upperarm" + seite), sk.find_bone("lowerarm" + seite), sk.find_bone("hand" + seite)]
					k_gp = _posen[sk.get_bone_parent(kette[0])]
					k_q0 = []
					k_pos = []
					for b in kette:
						k_q0.append(_roh_dreh(roh[n], b, folge[i][1]))
						k_pos.append(sk.get_bone_pose_position(b))
					var at: BoneAttachment3D = w[1]
					var jetzt: PackedFloat64Array = x[wi][i]
					var gh := _hand(jetzt)
					if OS.get_environment("DBG") != "" and i % 20 == 0 and durchgang == 0:
						var g := k_gp
						for k in 3:
							g = g * Transform3D(Basis((k_q0[k] as Quaternion) * _dq(jetzt, k)), k_pos[k])
							var soll: Transform3D = _posen[kette[k]]
							print("DBG %s %d %s: Ort %.3f, Dreh %.3f, pose-rot gegen roh %.3f, Skala %s" % [w[0], i, sk.get_bone_name(kette[k]), g.origin.distance_to(soll.origin), (g.basis.x - soll.basis.orthonormalized().x).length(), (Basis(sk.get_bone_pose_rotation(kette[k])).x - Basis(k_q0[k]).x).length(), soll.basis.get_scale()])
						print("DBG at gegen Hand: %.3f" % (k_welt.affine_inverse() * at.global_transform).origin.distance_to(_posen[kette[2]].origin))
					k_rel = gh.affine_inverse() * (k_welt.affine_inverse() * at.global_transform)
					k_pkt = pkt[wi]
					if rel0.size() <= wi:
						rel0.append(k_rel)
					rel_weit[wi] = maxf(rel_weit[wi], k_rel.origin.distance_to(rel0[wi].origin) + (k_rel.basis.x - rel0[wi].basis.x).length() * 0.3)
					k_maske = 1 | (4 if seite == "_r" else 2)
					k_fern = []
					k_hoch = (k_welt.basis.inverse() * Vector3.UP).normalized()
					if seite == "_r":
						for fn in FERN:
							var fb := sk.find_bone(fn)
							if fb >= 0:
								var ft: Transform3D = _posen[fb]
								var fm: Vector3 = ft.origin + ft.basis.y.normalized() * float(FERN[fn][1])
								k_fern.append([fm, float(FERN[fn][0]), (k_welt * fm).y - boden < FERN_LIEGT_M])
					k_hand0 = _hand(PackedFloat64Array([0, 0, 0, 0, 0, 0, 0, 0, 0])).origin
					k_fest = 1.0 / (0.04 * 0.04) if (k_welt * k_hand0).y - boden < 0.15 else 1.0 / (0.3 * 0.3)
					k_vor = (x_alt[wi][i - 1] if nach else x[wi][i - 1]) if i > 0 else null
					k_nach = (x_alt[wi][i + 1] if nach else x[wi][i + 1]) if (durchgang > 0 or (ende_ruhe and i + 1 == N - 1)) and i + 1 < N else null
					if i == N - 1 and ende_ruhe:
						rest += _stoss(jetzt)
						continue     # das Ende steht fest
					if nach and (i == 0 or _stoss(jetzt) <= 0.0):
						continue
					var best := jetzt
					var kb := _kosten(best)
					for kand in [k_vor, PackedFloat64Array([0, 0, 0, 0, 0, 0, 0, 0, 0])]:
						if kand != null:
							var kk := _kosten(kand)
							if kk < kb:
								kb = kk
								best = kand
					best = _suche(best, kb) if i > 0 else PackedFloat64Array([0, 0, 0, 0, 0, 0, 0, 0, 0])     # Anfang: Kampfhaltung
					# stößt das Bild beim Nachbessern noch, von zufällig versetzten Anfängen neu suchen; es zählt zuerst, dass nichts stößt
					if nach and i > 0 and _stoss(best) > 0.0:
						var zufall := RandomNumberGenerator.new()
						zufall.seed = i * 977 + wi
						for versuch in NEUSTARTS:
							var kand := best.duplicate()
							for j in 9:
								kand[j] += zufall.randf_range(-NEUSTART_RAD, NEUSTART_RAD)
							kand = _suche(kand, _kosten(kand))
							var sk_ := _stoss(kand)
							var sb := _stoss(best)
							if sk_ < sb or (sk_ == sb and _kosten(kand) < _kosten(best)):
								best = kand
							if _stoss(best) <= 0.0:
								break
					x[wi][i] = best
					var st := _stoss(best)
					rest += st
					if st > 0.0 and durchgang == haupt + NACH - 1:
						print("STURZRECHNEN   Rest %s %.2f s %s: %.1f" % [n, folge[i][1], w[0], st])
			print("STURZRECHNEN %s Durchgang %d: %d Bilder, Rest %.1f Punkte in Haut oder Boden, %d Rechnungen, %.0f s" % [lage, durchgang + 1, N, rest, rechnungen,
				(Time.get_ticks_msec() - t0) / 1000.0])
			for wi in waffen.size():
				if durchgang < haupt or ende_ruhe:
					x[wi] = _glaetten(x[wi], kf_glatt * (GLATT_NACH if durchgang >= haupt else (GLATT if durchgang < haupt - 1 else GLATT_ENDE)))
				if ende_ruhe:
					x[wi][N - 1] = ende[wi]
			var gs := 0.0
			for wi in waffen.size():
				for i in range(1, N):
					for k in 3:
						gs = maxf(gs, rad_to_deg(Vector3(x[wi][i][k * 3], x[wi][i][k * 3 + 1], x[wi][i][k * 3 + 2]).distance_to(Vector3(x[wi][i - 1][k * 3], x[wi][i - 1][k * 3 + 1], x[wi][i - 1][k * 3 + 2]))))
			print("STURZRECHNEN %s Durchgang %d: größter Schritt %.1f°" % [lage, durchgang + 1, gs])
			print("STURZRECHNEN %s: Waffe an der Hand fest bis auf %s m (Punkte %s)" % [lage, rel_weit, pkt.map(func(q): return q.size())])
		for wi in waffen.size():
			for k in 9:
				x[wi][0][k] = 0.0
		var wo := ""
		var sprung := 0.0     # größte Änderung einer Drehung von Bild zu Bild (Grad): das Maß gegen das Springen von damals
		var weit := 0.0
		for wi in waffen.size():
			for i in N:
				for k in 3:
					var a := Vector3(x[wi][i][k * 3], x[wi][i][k * 3 + 1], x[wi][i][k * 3 + 2])
					weit = maxf(weit, rad_to_deg(a.length()))
					if i > 0:
						var sch := rad_to_deg(a.distance_to(Vector3(x[wi][i - 1][k * 3], x[wi][i - 1][k * 3 + 1], x[wi][i - 1][k * 3 + 2])))
						if sch > sprung:
							sprung = sch
							wo = "%s %.2f s %s %s" % [folge[i][0], folge[i][1], waffen[wi][0], ["Oberarm", "Unterarm", "Hand"][k]]
		print("STURZRECHNEN %s: größte Drehung %.0f°, größter Schritt von Bild zu Bild %.1f° (%s)" % [lage, weit, sprung, wo])
		# als Drehungen je Knochen und Bild, je Bewegung
		for n in ["Sturz_" + lage, "Auf_" + lage]:
			var d := {}
			for wi in waffen.size():
				var seite: String = waffen[wi][4]
				for k in 3:
					var reihe := []
					for i in N:
						if folge[i][0] != n:
							continue
						var q := _dq(x[wi][i], k)
						reihe.append([snappedf(q.x, 0.0001), snappedf(q.y, 0.0001), snappedf(q.z, 0.0001), snappedf(q.w, 0.0001)])
					d[["upperarm", "lowerarm", "hand"][k] + seite] = reihe
			ergebnis[n] = d
		_schreiben(roh, folge, waffen, x)
	var f := FileAccess.open(aus, FileAccess.WRITE)
	f.store_string(JSON.stringify({"fps": FPS, "bezug": "Wachsoldat, Langschwert, Rundschild", "bewegungen": ergebnis}))
	f.close()
	print("STURZRECHNEN geschrieben %s (%s)" % [aus, ", ".join(ergebnis.keys())])
	quit(0)


## Drehung des Knochens [b] in der rohen Bewegung zur Zeit [t]
func _roh_dreh(an: Animation, b: int, t: float) -> Quaternion:
	var bn := sk.get_bone_name(b)
	for tr in an.get_track_count():
		if an.track_get_type(tr) == Animation.TYPE_ROTATION_3D and String(an.track_get_path(tr)).get_slice(":", 1) == bn:
			return an.rotation_track_interpolate(tr, t)
	return sk.get_bone_pose_rotation(b)


## die laufende Bewegung = roh mal Drehungen aus [x]
func _schreiben(roh: Dictionary, folge: Array, waffen: Array, x: Array) -> void:
	for n in roh:
		var an := anim.get_animation(n)
		var r: Animation = roh[n]
		for t in an.get_track_count():
			if an.track_get_type(t) == Animation.TYPE_ROTATION_3D:
				for i in an.track_get_key_count(t):
					an.track_set_key_value(t, i, r.track_get_key_value(t, i))
		var d := {}
		for wi in waffen.size():
			for k in 3:
				var reihe := []
				for i in folge.size():
					if folge[i][0] == n:
						var q := _dq(x[wi][i], k)
						reihe.append([q.x, q.y, q.z, q.w])
				d[["upperarm", "lowerarm", "hand"][k] + String(waffen[wi][4])] = reihe
		Figur.mit_delta(an, d, FPS)


func _dq(v: PackedFloat64Array, k: int) -> Quaternion:
	var r := Vector3(v[k * 3], v[k * 3 + 1], v[k * 3 + 2])
	var l := r.length()
	return Quaternion(r / l, l) if l > 1e-6 else Quaternion.IDENTITY


## Hand im Raum des Gerüsts mit den Drehungen [v]
func _hand(v: PackedFloat64Array) -> Transform3D:
	var g := k_gp
	for k in 3:
		g = g * Transform3D(Basis((k_q0[k] as Quaternion) * _dq(v, k)), k_pos[k])
	return g


## Punkte der Waffe im Raum ihres Anhängers, auf den Kanten alle PUNKT_M, jeder Ort einmal
func _punkte(seg: PackedVector3Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	var da := {}
	for i in range(0, seg.size(), 2):
		var a := seg[i]
		var b := seg[i + 1]
		var n := maxi(1, int(ceil(a.distance_to(b) / PUNKT_M)))
		for j in n + 1:
			var p := a.lerp(b, j / float(n))
			var key := Vector3i((p / (PUNKT_M * 0.7)).round())
			if not da.has(key):
				da[key] = true
				out.append(p)
	return out


## Haut als Gitter: Zelle -> Art (Bits wie [art])
func _gitter(V: PackedVector3Array, tri: PackedInt32Array, art: PackedByteArray) -> Dictionary:
	var g := {}
	var inv := 1.0 / ZELLE
	for k in range(0, tri.size(), 3):
		var a := V[tri[k]]
		var b := V[tri[k + 1]]
		var c := V[tri[k + 2]]
		var bit: int = art[tri[k]]
		var lang := maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a)))
		var n := clampi(int(ceil(lang / (ZELLE * 0.8))), 1, 8)
		for i in n + 1:
			for j in n + 1 - i:
				var p := a + (b - a) * (i / float(n)) + (c - a) * (j / float(n))
				var z := Vector3i(int(floor(p.x * inv)), int(floor(p.y * inv)), int(floor(p.z * inv)))
				g[z] = int(g.get(z, 0)) | bit
	# Rand: die sechs Nachbarzellen zählen halb (Bits um 3 verschoben), so bleibt Luft zwischen Waffe und Haut
	var nachbarn := [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
	for z in g.keys():
		var bit: int = (int(g[z]) & 7) << 3
		if bit == 0:
			continue
		for d in nachbarn:
			var y: Vector3i = z + d
			g[y] = int(g.get(y, 0)) | bit
	return g


## Punkte der Waffe in der Haut oder unter dem Boden (gewichtet); dazu der eigene Oberarm als Kapsel aus der gesuchten Pose (im
## Gitter steht er noch, wo er im letzten Durchgang war)
const OBERARM_R := 0.10
## 438a Teil 2 (Film 37, zwei Prüfer: im Liegen lag das Schwert quer über Brust, Kinn und Hals, beim Aufrichten stand es im Nacken;
## Chef 10.12.: ohne sich „mit dem Schwert abzustechen“): die Klinge (Waffe der rechten Hand) hält Abstand von Kopf und Brust.
## Kugeln um Kopf und Brust (Raum des Gerüsts), je Punkt darin ein Preis, kleiner als ein Durchstich
## Rechenlauf 1 (Kugeln): die Klinge stand danach schräg ÜBER Brust und Gesicht, im Bild von oben lag sie weiter quer darüber.
## Liegt der Körper (Mitte der Kugel tiefer als FERN_LIEGT_M über dem Boden), zählt darum nur der waagerechte Abstand: die Klinge
## darf auch nicht über Kopf, Brust und Bauch stehen, sie liegt daneben
const FERN := {"head": [0.30, 0.08], "spine_03": [0.26, 0.0], "spine_01": [0.22, 0.0], "pelvis": [0.20, 0.0]}     # Knochen: [Radius m, so weit über dem Gelenk]
const FERN_LIEGT_M := 0.5
const FERN_PREIS := 0.5
var k_fern := []     # [Mitte, Radius, liegt] je Kugel, leer für den Schild
var k_hoch := Vector3.UP
func _stoss(v: PackedFloat64Array) -> float:
	var gu := k_gp * Transform3D(Basis((k_q0[0] as Quaternion) * _dq(v, 0)), k_pos[0])
	var gl := gu * Transform3D(Basis((k_q0[1] as Quaternion) * _dq(v, 1)), k_pos[1])
	var oa := k_welt * gu.origin
	var ob := k_welt * gl.origin
	var oab := ob - oa
	var ol := oab.length_squared()
	var m := k_welt * gl * Transform3D(Basis((k_q0[2] as Quaternion) * _dq(v, 2)), k_pos[2]) * k_rel
	var mi := k_welt.affine_inverse()
	var inv := 1.0 / ZELLE
	var s := 0.0
	for p in k_pkt:
		var w := m * p
		var tief := boden + BODEN_M - w.y
		if tief > 0.0:
			s += minf(4.0, 0.25 + (tief / 0.02) * (tief / 0.02))
		var u := clampf((w - oa).dot(oab) / ol, 0.0, 0.9)     # bis kurz vor den Ellbogen (dort sitzt der Schild am Unterarm)
		if w.distance_squared_to(oa + oab * u) < OBERARM_R * OBERARM_R:
			s += 1.0
		var q := mi * w
		var z := Vector3i(int(floor(q.x * inv)), int(floor(q.y * inv)), int(floor(q.z * inv)))
		var zelle := int(k_gitter.get(z, 0))
		if zelle & k_maske != 0:
			s += 1.0
		elif (zelle >> 3) & k_maske != 0:
			s += 0.4
		for f in k_fern:
			var dq3: Vector3 = q - f[0]
			if f[2]:
				dq3 -= k_hoch * dq3.dot(k_hoch)
			var df: float = dq3.length()
			if df < float(f[1]):
				s += FERN_PREIS * (1.0 - df / float(f[1]))
	return s


func _kosten(v: PackedFloat64Array) -> float:
	rechnungen += 1
	var s := _stoss(v)
	for k in 3:
		s += float(W_DREH[k]) * (v[k * 3] * v[k * 3] + v[k * 3 + 1] * v[k * 3 + 1] + v[k * 3 + 2] * v[k * 3 + 2])
	for nb in [k_vor, k_nach]:
		if nb != null:
			var d := 0.0
			for j in 9:
				d += (v[j] - nb[j]) * (v[j] - nb[j])
			s += (W_ZEIT_NACH if k_nachbessern else W_ZEIT) * d * kf_glatt * kf_glatt
	var h := _hand(v).origin
	s += k_fest * h.distance_squared_to(k_hand0)
	var hy := (k_welt * h).y - boden
	if hy < 0.03:
		s += ((0.03 - hy) / 0.01) * ((0.03 - hy) / 0.01)
	return s


## Mustersuche: je Zahl ein Schritt vor und zurück, bei Erfolg behalten, sonst Schritt halbieren
func _suche(start: PackedFloat64Array, k0: float) -> PackedFloat64Array:
	var best := start.duplicate()
	var kb := k0
	var schritt := 0.25
	var n := 0
	while schritt > 0.012 and n < 400:
		var besser := false
		for j in 9:
			for vz in [1.0, -1.0]:
				var kand := best.duplicate()
				kand[j] += vz * schritt
				var kk := _kosten(kand)
				n += 1
				if kk < kb - 1e-6:
					kb = kk
					best = kand
					besser = true
					break
		if not besser:
			schritt *= 0.5
	return best


func _glaetten(r: Array, glatt: float) -> Array:
	var out := []
	var breit := int(ceil(glatt * 3.0))
	for i in r.size():
		var v := PackedFloat64Array([0, 0, 0, 0, 0, 0, 0, 0, 0])
		var sum := 0.0
		for d in range(-breit, breit + 1):
			var j := clampi(i + d, 0, r.size() - 1)
			var g := exp(-0.5 * (d / glatt) * (d / glatt))
			sum += g
			for k in 9:
				v[k] += r[j][k] * g
		for k in 9:
			v[k] /= sum
		out.append(v)
	return out


func _find(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r:
			return r
	return null
