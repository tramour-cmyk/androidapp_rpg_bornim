# t332.9 (Chef 24.12.: „vom Pfeil einlegen über Bogen anheben, Zielen, spannen, schießen und wo der Pfeil dann losfliegt vor allem
# (nämlich am Bogen)“): Probekampf, Held mit Kurzbogen gegen Wölfe, zwei Schüsse, je Bild gemessen:
# 1 Hand: ab dem Griff in den Köcher ist der Pfeil zu sehen, die Nocke an der Zughand; davor nicht. Der Griff ist am Bild gemessen,
#   nicht an der Regel: die Zughand war über KOPF_ANTEIL der Kopfhöhe und ist von ihrem höchsten Punkt SINKT_M gesunken.
# 2 Sehne: vom Auflegen (pfeil_sehne_s + sehne_zieht_s) bis zum Lösen liegt die Sehne an der Zughand (der Bogen zeigt das Netz ohne
#   gerade Sehne), danach wieder das ganze Netz.
#   Die gezeichnete Sehne reicht dabei von den Spitzen des Bogens bis an die Zughand (sehne_naehe_m).
# 3 Start: im ersten Bild des Flugs liegt die Nocke höchstens GRENZE_M von ihrer Lage im letzten Bild auf der Sehne.
# 4 Am Bogen (Chef: er fliegt los, „nämlich am Bogen“): auf der Sehne und im ersten Bild des Flugs liegt der Griff des Bogens
#   höchstens am_bogen_quer_m neben der Linie des Pfeils; beim Start liegt er zwischen Nocke und Spitze, und die Spitze ragt
#   höchstens ueber_bogen_m über ihn hinaus.
# 5 Zughand (Chef 24.12., Punkt 4; tools/blender348/v3/zugarm.py): solange der Pfeil fliegt, steigt die Zughand höchstens
#   zughand_steigt_m über ihre Höhe im Bild des Lösens (die gekaufte Bewegung hob sie 20 cm über den Kopf).
# Mit BOGEN_WER=spaeher für den Goblin-Späher (schuss.gd), Kämpfer gegen Späher: 3 (Start an der Lage auf der Sehne), 4 (am Bogen)
# und 6: auf der Sehne liegt die Nocke an der Zughand der Schussschicht und der Pfeil höchstens spaeher_sehne_quer_m neben dem
# Bogen (Chef-Mangel wie beim Helden; gemessen 25.12.: der Pfeil lag 26 bis 48 cm neben dem Bogen und sprang beim Lösen an ihn).
# 7 Der Flug endet am Ende seiner Bahn (höchstens 2 cm daneben), auch wenn er am Bogen in anderer Richtung losfliegt.
# Grenzen 2, 4, 5 und 6: tests/bogenschuss_332.json.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/bogenschuss_332.gd   (Exit 0 = gut)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const SchussHeld = preload("res://kampf/schuss_held.gd")
const GRENZE_M := 0.02
const KOPF_ANTEIL := 0.9
const SINKT_M := 0.05
const SCHUESSE := 2
const BILDER := 1500
const REGEL := "res://tests/bogenschuss_332.json"

var fehler := 0
var regel := {}
var am_bogen := {}     # Lage im letzten Bild auf der Sehne: quer, laengs, ueber (m)
var weit_quer := 0.0
var weit_ueber := 0.0
var weit_sehne := 0.0
var weit_ziel := 0.0
var im_ziel := 0
var hand_los := INF     # Höhe der Zughand im ersten Bild des Flugs
var weit_steigt := 0.0


func _initialize() -> void:
	_lauf.call_deferred()


func _falsch(text: String) -> void:
	fehler += 1
	print("FEHLER %s" % text)


## Prüfung 4 im ersten Bild des Flugs von [pf]: Lage des Bogengriffs von [fg] zum fliegenden Pfeil. quer: Abstand des Griffs von
## der Linie des Pfeils, wie er in diesem Bild liegt; längs ab dem Start (pf.von) in der Richtung, in der er losgeflogen ist;
## Überstand der Spitze über den Griff beim Start (m)
func _pruefe_am_bogen(pf: Variant, fg: Variant, grenze: float) -> void:
	var r: Vector3 = -pf.global_transform.basis.z.normalized()
	var v: Vector3 = fg.cast_point() - pf.global_position
	var weg: Vector3 = pf.global_position - pf.von
	var r0: Vector3 = weg.normalized() if weg.length() > 0.001 else r
	var laengs: float = (fg.cast_point() - pf.von).dot(r0)
	am_bogen = {"quer": (v - r * v.dot(r)).length(), "laengs": laengs, "ueber": pf.lang - laengs}     # im Flug ist pf.lang die ganze Länge (kampf_ui.gd _los)
	weit_quer = maxf(weit_quer, float(am_bogen["quer"]))
	weit_ueber = maxf(weit_ueber, float(am_bogen["ueber"]))
	if float(am_bogen["laengs"]) <= 0.0 or float(am_bogen["ueber"]) < 0.0:
		_falsch("beim Lösen liegt der Bogen nicht zwischen Nocke und Spitze (Griff %.0f cm vor der Nocke, Spitze %.0f cm über dem Griff)" % [float(am_bogen["laengs"]) * 100.0, float(am_bogen["ueber"]) * 100.0])
	if float(am_bogen["quer"]) > grenze:
		_falsch("beim Lösen liegt der Pfeil %.1f cm neben dem Griff des Bogens (höchstens %.0f cm)" % [float(am_bogen["quer"]) * 100.0, grenze * 100.0])
	if float(am_bogen["ueber"]) > float(regel["ueber_bogen_m"]):
		_falsch("beim Lösen ragt die Spitze %.0f cm über den Bogen (höchstens %.0f cm)" % [float(am_bogen["ueber"]) * 100.0, float(regel["ueber_bogen_m"]) * 100.0])


func _lauf() -> void:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGEL)) if FileAccess.file_exists(REGEL) else null
	if not (j is Dictionary):
		print("BOGENSCHUSS332 FEHLER: %s fehlt" % REGEL)
		quit(1)
		return
	regel = j
	var spaeher := OS.get_environment("BOGEN_WER") == "spaeher"
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER" if spaeher else "ROGUE"
	p.ohne_soeldner = true
	p.foe = "SCOUT" if spaeher else "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("BOGENSCHUSS332 FEHLER: kein Kampf")
		quit(1)
		return
	var fg: Variant = kf.figures["hero"]
	if spaeher:
		fg = null
		for f: Variant in kf.figures.values():
			if fg == null and f.fighter.side == "FOES" and f.schuss != null:
				fg = f
		if fg == null:
			print("BOGENSCHUSS332 FEHLER: kein Späher mit Schuss im Kampf")
			quit(1)
			return
	elif fg.anim == null or SchussHeld.waehle(fg.anim) == "":
		print("übersprungen BOGENSCHUSS332: der Held hat keine gekaufte Schussbewegung (daten/schuss-bewegungen.bin fehlt)")
		quit(0)
		return
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	for f: Variant in kf.mars.all:
		if f.side == "PARTY":
			f.auto = true
		f.max_hp = 999
		f.hp = 999
	if spaeher:
		await _spaeher(kf, fg)
		return
	var sk := fg._find(fg.model, "Skeleton3D") as Skeleton3D
	var bogen: MeshInstance3D = null
	var wk: Node = fg.model.find_child("Waffe", true, false)
	for k: Node in (wk.find_children("*", "MeshInstance3D", true, false) if wk != null else []):
		if bogen == null:
			bogen = k
	if sk == null or bogen == null or bogen.mesh == null:
		print("BOGENSCHUSS332 FEHLER: der Held hat die Schussbewegung, aber kein Netz am Knoten „Waffe“ (Waffennetz fehlt)")
		quit(1)
		return
	var ganz: Mesh = bogen.get_meta("mit_sehne") if bogen.has_meta("mit_sehne") else bogen.mesh     # in der Bogenhaltung liegt schon ein Pfeil auf
	var enden: Dictionary = kf.ui.bogen_ohne_sehne(ganz)
	var n := 0
	var fertig := 0
	var lief := false
	var nocke_sehne := Vector3.INF     # Lage der Nocke im letzten Bild auf der Sehne
	var flieger: Variant = null
	var war_phase := ""
	var gesehen := {"hand": 0, "sehne": 0, "start": 0}
	var weit_hand := 0.0
	var gipfel := 0.0     # höchster Punkt der Zughand in diesem Schuss (über dem Boden der Figur)
	var kopf: float = fg.head().y - fg.global_position.y
	var weit_start := 0.0
	while n < BILDER and fertig < SCHUESSE:
		await sk.skeleton_updated     # die Pose, die das Bild zeigt (Atem, gehaltene Arme); der Pfeil liegt nach ihr auf
		n += 1
		var sh: Variant = fg.schuss_held
		var an: bool = sh != null and sh.t >= 0.0
		var pf: Variant = null
		for x: Variant in kf.ui.pfeile:
			if is_instance_valid(x) and x.by == fg and x.phase in ["warten", "sehne", "flug"]:
				pf = x
		if pf != null and pf.phase == "flug":
			flieger = pf
		elif flieger != null and is_instance_valid(flieger) and flieger.phase == "steckt":     # 7 der Flug endet am Ende der Bahn
			var daneben: float = flieger.global_position.distance_to(flieger.ende)
			im_ziel += 1
			weit_ziel = maxf(weit_ziel, daneben)
			if daneben > GRENZE_M:
				_falsch("der Pfeil landet %.1f cm neben dem Ende seiner Bahn (höchstens %.0f cm)" % [daneben * 100.0, GRENZE_M * 100.0])
			flieger = null
		if an and pf != null:
			var hand: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_r")).origin
			var finger: Vector3 = SchussHeld.zughand(sk)     # K1-021: Nocke und Sehne liegen an den Fingern, nicht am Handgelenk
			var bild: float = 1.0 / 30.0
			if pf.phase != "flug":
				if sh.t < sh.auf and pf.visible:
					_falsch("Pfeil zu sehen bei %.2f s, vor dem Griff in den Köcher (%.2f s)" % [sh.t, sh.auf])
				var hoch: float = hand.y - fg.global_position.y
				gipfel = maxf(gipfel, hoch)
				if gipfel >= kopf * KOPF_ANTEIL and hoch < gipfel - SINKT_M and not pf.visible:
					_falsch("kein Pfeil bei %.2f s, die Hand kommt schon vom Köcher zurück" % sh.t)
				if sh.t >= sh.auf + bild and sh.t < sh.LOS - bild:
					gesehen["hand"] += 1
					var ab: float = pf.global_position.distance_to(finger)
					weit_hand = maxf(weit_hand, ab)
					if not pf.visible:
						_falsch("kein Pfeil bei %.2f s, die Hand hat ihn ab %.2f s" % [sh.t, sh.auf])
					elif ab > GRENZE_M:
						_falsch("Nocke %.1f cm von der Zughand bei %.2f s" % [ab * 100.0, sh.t])
				if sh.t >= sh.sehne + sh.zieht + bild and sh.t < sh.LOS - bild:
					gesehen["sehne"] += 1
					if bogen.mesh == ganz or not is_instance_valid(pf.sehne_bild):
						_falsch("Sehne nicht an der Zughand bei %.2f s" % sh.t)
					else:
						var huelle: AABB = (pf.sehne_bild.mesh as ImmediateMesh).get_aabb().grow(float(regel["sehne_naehe_m"]))
						for pt: Vector3 in [bogen.to_local(finger), enden["oben"], enden["unten"]]:
							if not huelle.has_point(pt):
								_falsch("die gezeichnete Sehne reicht bei %.2f s nicht an Hand und Bogenspitzen" % sh.t)
				elif sh.t < sh.sehne and bogen.mesh != ganz:
					_falsch("Sehne schon gezogen bei %.2f s, vor dem Auflegen (%.2f s)" % [sh.t, sh.sehne])
				if pf.phase == "sehne" and pf.visible:
					nocke_sehne = pf.global_position
					if sh.t >= sh.sehne + sh.zieht:     # 4 schon auf der Sehne: der Pfeil liegt am Griff des Bogens
						var rs: Vector3 = -pf.global_transform.basis.z.normalized()
						var vs: Vector3 = fg.cast_point() - pf.global_position
						var qs: float = (vs - rs * vs.dot(rs)).length()
						if qs > float(regel["am_bogen_quer_m"]) and weit_sehne <= float(regel["am_bogen_quer_m"]):
							_falsch("der Pfeil liegt auf der Sehne %.1f cm neben dem Griff des Bogens (höchstens %.0f cm)" % [qs * 100.0, float(regel["am_bogen_quer_m"]) * 100.0])
						weit_sehne = maxf(weit_sehne, qs)
			elif war_phase != "flug":
				gesehen["start"] += 1
				if nocke_sehne == Vector3.INF:
					_falsch("der Pfeil lag vor dem Flug nie auf der Sehne")
				else:
					var sprung: float = pf.global_position.distance_to(nocke_sehne)
					weit_start = maxf(weit_start, sprung)
					if sprung > GRENZE_M:
						_falsch("Start des Flugs %.1f cm von der Lage auf der Sehne (höchstens %.0f cm)" % [sprung * 100.0, GRENZE_M * 100.0])
				_pruefe_am_bogen(pf, fg, float(regel["am_bogen_quer_m"]))
				hand_los = hand.y
				if bogen.mesh != ganz:
					_falsch("Sehne nach dem Lösen nicht wieder am Bogen")
				nocke_sehne = Vector3.INF
			elif hand_los < INF:
				if hand.y - hand_los > float(regel["zughand_steigt_m"]) and weit_steigt <= float(regel["zughand_steigt_m"]):
					_falsch("die Zughand steigt im Flug des Pfeils %.0f cm über ihre Höhe beim Lösen (höchstens %.0f cm)" % [(hand.y - hand_los) * 100.0, float(regel["zughand_steigt_m"]) * 100.0])
				weit_steigt = maxf(weit_steigt, hand.y - hand_los)
			war_phase = pf.phase
		if lief and not an:
			fertig += 1
			hand_los = INF
			war_phase = ""
			gipfel = 0.0
		lief = an
		if kf.mars.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		kf.go_on()
	for k: String in gesehen:
		if int(gesehen[k]) == 0:
			_falsch("nichts gemessen: %s" % k)
	print("BOGENSCHUSS332 Kopfhöhe %.2f m" % kopf)
	print("BOGENSCHUSS332 %d Schüsse, Bilder mit Pfeil in der Hand %d (Nocke höchstens %.1f cm von der Hand), mit gezogener Sehne %d, Starts %d (höchstens %.1f cm von der Lage auf der Sehne)" % [fertig, gesehen["hand"], weit_hand * 100.0, gesehen["sehne"], gesehen["start"], weit_start * 100.0])
	if im_ziel == 0:
		_falsch("nichts gemessen: kein Pfeil ist gelandet")
	print("BOGENSCHUSS332 auf der Sehne: Pfeil höchstens %.1f cm neben dem Griff; %d Pfeile gelandet, höchstens %.1f cm neben dem Ende der Bahn" % [weit_sehne * 100.0, im_ziel, weit_ziel * 100.0])
	print("BOGENSCHUSS332 beim Lösen: Pfeil höchstens %.1f cm neben dem Griff, Spitze höchstens %.0f cm über dem Bogen; Zughand steigt im Flug höchstens %.0f cm" % [weit_quer * 100.0, weit_ueber * 100.0, weit_steigt * 100.0])
	print("BOGENSCHUSS332 %s" % ("gut" if fehler == 0 else "FEHLER %d" % fehler))
	quit(1 if fehler else 0)


## BOGEN_WER=spaeher: Flugstart (3), Lage am Bogen (4) und Lage auf der Sehne (6) für den Schützen mit schuss.gd
func _spaeher(kf: Variant, fg: Variant) -> void:
	var n := 0
	var starts := 0
	var nocke_sehne := Vector3.INF
	var war_phase := ""
	var weit_start := 0.0
	var bilder_sehne := 0
	var bogen: Node3D = fg.schuss.get("_bogen")
	if bogen == null:
		print("BOGENSCHUSS332 FEHLER: der Späher hat kein Bogennetz an der Hand")
		quit(1)
		return
	while n < BILDER and starts < SCHUESSE:
		await process_frame
		n += 1
		var pf: Variant = null
		for x: Variant in kf.ui.pfeile:
			if is_instance_valid(x) and x.by == fg and x.phase in ["warten", "sehne", "flug"]:
				pf = x
		if pf != null:
			if pf.phase == "sehne" and pf.visible:
				nocke_sehne = pf.global_position
				bilder_sehne += 1
				var r: Vector3 = -pf.global_transform.basis.z.normalized()
				var v: Vector3 = bogen.global_position - pf.global_position
				var quer: float = (v - r * v.dot(r)).length()
				if quer > float(regel["spaeher_sehne_quer_m"]) and weit_sehne <= float(regel["spaeher_sehne_quer_m"]):
					_falsch("Späher: der Pfeil liegt auf der Sehne %.0f cm neben dem Bogen (höchstens %.0f cm)" % [quer * 100.0, float(regel["spaeher_sehne_quer_m"]) * 100.0])
				weit_sehne = maxf(weit_sehne, quer)
			elif pf.phase == "flug" and war_phase != "flug":
				starts += 1
				if nocke_sehne == Vector3.INF:
					_falsch("der Pfeil des Spähers lag vor dem Flug nie auf der Sehne")
				else:
					var sprung: float = pf.von.distance_to(nocke_sehne)
					weit_start = maxf(weit_start, sprung)
					if sprung > GRENZE_M:
						_falsch("Späher: Start des Flugs %.1f cm von der Lage auf der Sehne (höchstens %.0f cm)" % [sprung * 100.0, GRENZE_M * 100.0])
				_pruefe_am_bogen(pf, fg, float(regel["spaeher_sehne_quer_m"]))
				nocke_sehne = Vector3.INF
			war_phase = pf.phase
		else:
			war_phase = ""
		if kf.mars.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		kf.go_on()
	if starts == 0:
		_falsch("nichts gemessen: kein Schuss des Spähers")
	print("BOGENSCHUSS332 Späher: %d Schüsse, %d Bilder auf der Sehne (höchstens %.1f cm neben dem Bogen), Start höchstens %.1f cm von der Lage auf der Sehne; beim Lösen Pfeil höchstens %.1f cm neben dem Griff, Spitze höchstens %.0f cm über dem Bogen" % [starts, bilder_sehne, weit_sehne * 100.0, weit_start * 100.0, weit_quer * 100.0, weit_ueber * 100.0])
	print("BOGENSCHUSS332 %s" % ("gut" if fehler == 0 else "FEHLER %d" % fehler))
	quit(1 if fehler else 0)
