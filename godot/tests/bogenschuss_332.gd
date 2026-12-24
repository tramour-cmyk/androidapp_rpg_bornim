# t332.9 (Chef 24.12.: „vom Pfeil einlegen über Bogen anheben, Zielen, spannen, schießen und wo der Pfeil dann losfliegt vor allem
# (nämlich am Bogen)“): Probekampf, Held mit Kurzbogen gegen Wölfe, zwei Schüsse, je Bild gemessen:
# 1 Hand: ab dem Griff in den Köcher ist der Pfeil zu sehen, die Nocke an der Zughand; davor nicht. Der Griff ist am Bild gemessen,
#   nicht an der Regel: die Zughand war über KOPF_ANTEIL der Kopfhöhe und ist von ihrem höchsten Punkt SINKT_M gesunken.
# 2 Sehne: vom Auflegen (pfeil_sehne_s + sehne_zieht_s) bis zum Lösen liegt die Sehne an der Zughand (der Bogen zeigt das Netz ohne
#   gerade Sehne), danach wieder das ganze Netz.
# 3 Start: im ersten Bild des Flugs liegt die Nocke höchstens GRENZE_M von ihrer Lage im letzten Bild auf der Sehne.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/bogenschuss_332.gd   (Exit 0 = gut)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const SchussHeld = preload("res://kampf/schuss_held.gd")
const GRENZE_M := 0.02
const KOPF_ANTEIL := 0.9
const SINKT_M := 0.05
const SCHUESSE := 2
const BILDER := 1500

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _falsch(text: String) -> void:
	fehler += 1
	print("FEHLER %s" % text)


func _lauf() -> void:
	var p: Variant = Probe.new()
	p.hero_cls = "ROGUE"
	p.ohne_soeldner = true
	p.foe = "WOLVES"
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
	if fg.anim == null or SchussHeld.waehle(fg.anim) == "":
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
	var sk := fg._find(fg.model, "Skeleton3D") as Skeleton3D
	var bogen: MeshInstance3D = null
	for k: Node in fg.model.find_child("Waffe", true, false).find_children("*", "MeshInstance3D", true, false):
		if bogen == null:
			bogen = k
	var ganz: Mesh = bogen.mesh
	var n := 0
	var fertig := 0
	var lief := false
	var nocke_sehne := Vector3.INF     # Lage der Nocke im letzten Bild auf der Sehne
	var war_phase := ""
	var gesehen := {"hand": 0, "sehne": 0, "start": 0}
	var weit_hand := 0.0
	var gipfel := 0.0     # höchster Punkt der Zughand in diesem Schuss (über dem Boden der Figur)
	var kopf: float = fg.head().y - fg.global_position.y
	var weit_start := 0.0
	while n < BILDER and fertig < SCHUESSE:
		await process_frame
		n += 1
		var sh: Variant = fg.schuss_held
		var an: bool = sh != null and sh.t >= 0.0
		var pf: Variant = null
		for x: Variant in kf.ui.pfeile:
			if is_instance_valid(x) and x.by == fg and x.phase in ["warten", "sehne", "flug"]:
				pf = x
		if an and pf != null:
			var hand: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_r")).origin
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
					var ab: float = pf.global_position.distance_to(hand)
					weit_hand = maxf(weit_hand, ab)
					if not pf.visible:
						_falsch("kein Pfeil bei %.2f s, die Hand hat ihn ab %.2f s" % [sh.t, sh.auf])
					elif ab > GRENZE_M:
						_falsch("Nocke %.1f cm von der Zughand bei %.2f s" % [ab * 100.0, sh.t])
				if sh.t >= sh.sehne + sh.zieht + bild and sh.t < sh.LOS - bild:
					gesehen["sehne"] += 1
					if bogen.mesh == ganz or not is_instance_valid(pf.sehne_bild):
						_falsch("Sehne nicht an der Zughand bei %.2f s" % sh.t)
				elif sh.t < sh.sehne and bogen.mesh != ganz:
					_falsch("Sehne schon gezogen bei %.2f s, vor dem Auflegen (%.2f s)" % [sh.t, sh.sehne])
				if pf.phase == "sehne" and pf.visible:
					nocke_sehne = pf.global_position
			elif war_phase != "flug":
				gesehen["start"] += 1
				if nocke_sehne == Vector3.INF:
					_falsch("der Pfeil lag vor dem Flug nie auf der Sehne")
				else:
					var sprung: float = pf.global_position.distance_to(nocke_sehne)
					weit_start = maxf(weit_start, sprung)
					if sprung > GRENZE_M:
						_falsch("Start des Flugs %.1f cm von der Lage auf der Sehne (höchstens %.0f cm)" % [sprung * 100.0, GRENZE_M * 100.0])
				if bogen.mesh != ganz:
					_falsch("Sehne nach dem Lösen nicht wieder am Bogen")
				nocke_sehne = Vector3.INF
			war_phase = pf.phase
		if lief and not an:
			fertig += 1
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
	print("BOGENSCHUSS332 %s" % ("gut" if fehler == 0 else "FEHLER %d" % fehler))
	quit(1 if fehler else 0)
