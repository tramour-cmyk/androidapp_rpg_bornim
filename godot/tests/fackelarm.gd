extends SceneTree
# Der Held trägt die Fackel links erhoben (Bello 29.12., 11:15): alle Völker, Mann und Frau, im Stehen, Gehen und Rennen und in der
# Ausrüstung. Gemessen nach allen Schichten (skeleton_updated). Hand vor der Schulter und über dem Ellbogen, Flamme frei von Kopf und
# Rumpf, der Stiel in der Faust; An- und Ablegen, Schleichen und Essen ohne Sprung. Ohne Fackel bleibt jeder Knochen gleich, mit ihr
# bewegt die Schicht nur den linken Arm. Braucht die Kaufkörper. Aufruf im Ordner godot: --fixed-fps 30 -s res://tests/fackelarm.gd
# -> „FACKELARM n Fehler“. Gegenproben, beide müssen rot sein: GEGENPROBE=1 nimmt die Schicht weg, GEGENPROBE=menue hält die Fackel in
# der Ausrüstung wie in der Welt.
# Brennt die Flamme nicht (344.1: in Räumen), hängt der Arm: weich gesenkt und wieder gehoben, dazu einmal wirklich in die Schänke und
# hinaus. Dritte Gegenprobe GEGENPROBE=raum hebt den Arm auch ohne Flamme.
const KOPF_M := 0.22       # so weit bleibt die Mitte der Flamme mindestens von der Mitte des Kopfs
const RUMPF_M := 0.2       # und von der Achse des Rumpfs
const STIEL_M := 0.02      # so weit liegt die Mitte der Faust höchstens neben dem Stiel
const FINGER_M := 0.06     # und die Mittelglieder von seiner Achse, bei der Hand des Menschen
const RUCK_M := 0.12       # so weit rückt die Hand in einem Bild (1/30 s) höchstens gegen das Becken
# Ausrüstung: sichtbare Flamme (fackel.gd form, mit Flackern) um ihre Mitte, halbe Breite des Kopfs, Höhe des Gesichts über dem Kopfknochen
const FLAMME := Rect2(-0.055, -0.1, 0.11, 0.22)
const KOPF_HALB_M := 0.11
const KINN_M := 0.0
const FRONT := 60          # bis zu so viel Grad gedreht bleibt auch die Brust frei
const BRUST_M := 0.17      # so weit bleibt die Mitte der Flamme dann im Bild neben der Mitte der Brust
var fehler := 0
var spiel
var h
var m := {}                # Messung des letzten Bilds

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func sk() -> Skeleton3D: return Gebiet.finde(h.modell, "Skeleton3D") as Skeleton3D

func miss(s: Skeleton3D, figur: Node3D, f: Fackel) -> void:
	var p := func(n: String) -> Vector3: return s.global_transform * s.get_bone_global_pose(s.find_bone(n)).origin
	var hand: Vector3 = p.call("hand_l")
	var b := figur.global_basis.orthonormalized()
	var ab := hand - (p.call("upperarm_l") as Vector3)
	var lh: float = (hand - (p.call("middle_01_l") as Vector3)).length()
	m = {"vor": ab.dot(b.z), "seite": (hand - (p.call("spine_03") as Vector3)).dot(b.x), "ueber": hand.y - (p.call("lowerarm_l") as Vector3).y,
		"becken": b.inverse() * (hand - (p.call("pelvis") as Vector3))}
	if f == null or not f.is_visible_in_tree(): return
	var a := f.global_basis.y.normalized()
	var ab_stiel := func(q: Vector3) -> float: return (q - f.global_position - a * (q - f.global_position).dot(a)).length()
	var faust: Vector3 = s.global_transform * Tragen.faust_waffe(s, "l", Fackelarm.FAUST).origin
	var flamme := f.flamme.global_position
	var rumpf: Vector3 = p.call("spine_03")
	m["kopf"] = flamme.distance_to((p.call("Head") as Vector3) + Vector3.UP * 0.08)
	m["rumpf"] = Vector2(flamme.x - rumpf.x, flamme.z - rumpf.z).length()
	m["stiel"] = ab_stiel.call(faust)
	m["finger"] = maxf(ab_stiel.call(p.call("middle_02_l")), ab_stiel.call(p.call("ring_02_l"))) * 0.113 / lh

## [bilder] laufen lassen; je Wert der schlechteste, dazu der größte Ruck der Hand
func schau(bilder: int, ab := 0) -> Dictionary:
	var r := {"ruck": 0.0}
	var vor = null
	for i in bilder:
		var s := sk()
		var f := func() -> void: miss(s, h.modell, h.fackel_teil)
		s.skeleton_updated.connect(f)
		m = {}
		await process_frame
		if is_instance_valid(s) and s.skeleton_updated.is_connected(f): s.skeleton_updated.disconnect(f)
		if m.is_empty(): continue
		if vor != null: r["ruck"] = maxf(r["ruck"], ((m["becken"] as Vector3) - (vor as Vector3)).length())
		vor = m["becken"]
		if i < ab: continue
		for k: String in m:
			if k == "becken": continue
			r[k] = maxf(r.get(k, -INF), m[k]) if k in ["stiel", "finger"] else minf(r.get(k, INF), m[k])
	return r

func erhoben(r: Dictionary, wer: String) -> void:
	pruefe(r.get("vor", 0.0) > 0.1 and r.get("ueber", 0.0) > 0.0 and r.get("seite", 0.0) > 0.08, "%s: Arm nicht links erhoben %s" % [wer, r])
	pruefe(r.get("kopf", 0.0) > KOPF_M and r.get("rumpf", 0.0) > RUMPF_M, "%s: Flamme an Kopf oder Rumpf %s" % [wer, r])
	pruefe(r.get("stiel", INF) < STIEL_M and r.get("finger", INF) < FINGER_M, "%s: Stiel nicht in der Faust %s" % [wer, r])

func neu(w: BrsHeld) -> void:
	h.neu_figur(HeldFigur.wahl(w, spiel.zustand))
	if OS.get_environment("GEGENPROBE") == "1" and h.fackelarm: h.fackelarm.free(); h.fackelarm = null
	spiel.fackel_neu()

func _lauf() -> void:
	if HeldFigur.lade_info().is_empty() or not HeldFigur.da("Wachsoldat"):
		if OS.get_environment("KERNTEST") == "1": print("FACKELARM ohne gebaute Modelle, nicht geprüft"); quit(0)
		else: print("FEHLER die gebauten Modelle fehlen; überspringen darf nur der Kerntest (KERNTEST=1)"); quit(1)
		return
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	for volk: String in HeldFigur.VOLK_MODELL:
		for g in ["m", "w"]: await _held(volk, g)
	await _schaenke()
	_speer()
	print("FACKELARM %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _held(volk: String, g: String) -> void:
	var wer := volk + " " + g
	var w := BrsHeld.neu(volk, "Wachsoldat")
	w.ausstatten(spiel.zustand.neue_uid); w.voll()
	w.ausruestung.erase("OFF_HAND")
	spiel.werte = w
	spiel.zustand.aussehen = HeldFigur.vorgabe("Wachsoldat", g, HeldFigur.volk_modell(volk))
	spiel.betrete("forest", Vector2i(7, 7), "DOWN")
	h = spiel.held
	spiel.herde.aus = true
	neu(w)
	await schau(20)
	if h.fackelarm: _nur_der_arm(wer)
	# anlegen: derselbe Körper, der Arm hebt sich weich
	w.ausruestung["OFF_HAND"] = Beute.fackel(9991)
	neu(w)
	var r: Dictionary = await schau(30, 20)
	pruefe(r["ruck"] < RUCK_M, "%s: Sprung beim Anlegen (%.3f m)" % [wer, r["ruck"]])
	erhoben(r, wer + " steht")
	for t: String in ["geht", "rennt"]:
		h.setze(Vector2i(7, 7), "RIGHT")
		h.richtung = Vector3.RIGHT
		spiel.laufen_will = t == "rennt"
		r = await schau(45, 10)
		pruefe(h.anim.current_animation.begins_with("Gehen" if t == "geht" else "Rennen"), "%s %s nicht: %s" % [wer, t, h.anim.current_animation])
		erhoben(r, "%s %s" % [wer, t])
		pruefe(r["ruck"] < RUCK_M, "%s %s: Hand ruckt (%.3f m)" % [wer, t, r["ruck"]])
		h.richtung = Vector3.ZERO
		spiel.laufen_will = false
		await schau(10)
	# Schleichen und Essen führen den Arm selbst, hin und zurück weich
	if h.fackelarm:
		for was in ["schleichen", "essen"]:
			if was == "schleichen": h.schleicht = true
			else: h.iss()
			r = await schau(20)
			pruefe(h.fackelarm.w == 0.0, "%s %s: die Schicht hält den Arm" % [wer, was])
			pruefe(r["ruck"] < RUCK_M, "%s %s: Sprung (%.3f m)" % [wer, was, r["ruck"]])
			h.schleicht = false
			h.haende_frei()
			r = await schau(30, 25)
			erhoben(r, "%s nach %s" % [wer, was])
	# Flamme aus, der Arm sinkt; Flamme an, er steigt
	if h.fackelarm:
		h.fackel_neu(true, true)
		r = await kalt(20)
		pruefe(h.fackelarm.w == 0.0, "%s: Arm ohne Flamme erhoben (%.2f)" % [wer, h.fackelarm.w])
		pruefe(r["ruck"] < RUCK_M, "%s: Sprung beim Löschen (%.3f m)" % [wer, r["ruck"]])
		h.fackel_neu(true, false)
		r = await schau(30, 25)
		erhoben(r, wer + " nach dem Raum")
		pruefe(r["ruck"] < RUCK_M, "%s: Sprung beim Anbrennen (%.3f m)" % [wer, r["ruck"]])
	# ablegen
	w.ausruestung.erase("OFF_HAND")
	neu(w)
	r = await schau(20)
	pruefe(r["ruck"] < RUCK_M, "%s: Sprung beim Ablegen (%.3f m)" % [wer, r["ruck"]])
	pruefe(h.fackelarm == null or h.fackelarm.w == 0.0, wer + ": Arm bleibt ohne Fackel oben")
	# Ausrüstung im Menü
	var a: Dictionary = HeldFigur.wahl(w, spiel.zustand)
	a["ausruestung"] = w.ausruestung.duplicate()
	a["ausruestung"]["OFF_HAND"] = Beute.fackel(9991)
	var d := Drehteller.new()
	root.add_child(d)
	d.zeige(a)
	for i in 3: await process_frame
	var fk := d.find_children("*", "Fackel", true, false)
	pruefe(fk.size() == 1, wer + ": Ausrüstung ohne Fackel")
	if fk.size() == 1:
		var f := fk[0] as Fackel
		for x in d.find_children("Fackelarm", "", true, false):
			if OS.get_environment("GEGENPROBE") == "1": x.free()
			elif OS.get_environment("GEGENPROBE") == "menue": (x as Fackelarm).lage = ""
		var s := f.get_parent().get_parent() as Skeleton3D
		m = {}
		s.skeleton_updated.connect(func() -> void: miss(s, f.koerper, f), CONNECT_ONE_SHOT)
		await process_frame
		await process_frame
		pruefe(m.get("seite", 0.0) > 0.25 and m.get("stiel", INF) < STIEL_M, "%s: Ausrüstung, Arm nicht erhoben %s" % [wer, m])
		_teller(wer, d, s, f)
	d.free()

## Bild des Drehtellers, eine ganze Drehung (Bello 29.12., 11:59): die Flamme verdeckt nie das Gesicht, von vorn auch nicht die Brust, und
## bleibt im schmalsten Rahmen (150 zu 230, Reiter Held und Spielstände). Wo die Flamme hinter dem Körper steht, verdeckt sie nichts
func _teller(wer: String, d: Drehteller, s: Skeleton3D, f: Fackel) -> void:
	var ort := func(n: String) -> Vector3: return s.global_transform * s.get_bone_global_pose(s.find_bone(n)).origin
	var ms := s.global_basis.get_scale().y
	var kopf: Vector3 = ort.call("Head")
	var brust: Vector3 = ort.call("spine_03")
	var flamme := f.flamme.global_position
	var abstand := d._kam.position.z
	var halb := Vector2(150.0 / 230.0, 1.0) * abstand * tan(deg_to_rad(d._kam.fov) * 0.5)
	var bild := func(p: Vector3, grad: int) -> Vector3:   # Meter in der Ebene der Drehachse, z zur Kamera
		var q := p.rotated(Vector3.UP, deg_to_rad(grad)) - Vector3(0, d._kam.position.y, 0)
		return Vector3(q.x * abstand / (abstand - q.z), q.y * abstand / (abstand - q.z), q.z)
	var gesicht := -INF
	var rand := INF
	var vorn := INF
	for grad in range(-180, 180, 5):
		var fl: Vector3 = bild.call(flamme, grad)
		var k: Vector3 = bild.call(kopf, grad)
		rand = minf(rand, minf(halb.x - absf(fl.x) + FLAMME.position.x, halb.y - fl.y - FLAMME.end.y))
		if fl.z > k.z and absf(fl.x - k.x) < KOPF_HALB_M * ms + FLAMME.end.x: gesicht = maxf(gesicht, fl.y + FLAMME.end.y - k.y)
		if absi(grad) <= FRONT and fl.z > 0.0: vorn = minf(vorn, absf(fl.x - (bild.call(brust, grad) as Vector3).x))
	print("TELLER %s Gesicht %.3f Rand %.3f vorn %.3f" % [wer, gesicht, rand, vorn])
	pruefe(gesicht <= KINN_M, "%s: Ausrüstung, Flamme %.3f m über dem Kinn vor dem Gesicht" % [wer, gesicht])
	pruefe(vorn > BRUST_M, "%s: Ausrüstung, Flamme vor der Brust (%.3f m daneben)" % [wer, vorn])
	pruefe(rand > 0.0, "%s: Ausrüstung, Flamme %.3f m aus dem Bild" % [wer, -rand])

## Bilder ohne Flamme; die Gegenprobe hält die Schicht dabei oben
func kalt(bilder: int) -> Dictionary:
	if OS.get_environment("GEGENPROBE") == "raum": h.flamme.visible = true
	return await schau(bilder)

## durch die Tür der Schänke und zurück ins Dorf, mit der Fackel in der Hand
func _schaenke() -> void:
	var w: BrsHeld = spiel.werte
	w.ausruestung["OFF_HAND"] = Beute.fackel(9991)
	for ort: String in ["village", "inn", "village"]:
		spiel.betrete(ort, Vector2i(7, 3) if ort == "inn" else Vector2i(11, 7), "DOWN")
		h = spiel.held
		await kalt(30) if ort == "inn" else await schau(30)
		pruefe(h.fackelarm != null, ort + ": keine Schicht am Arm")
		if h.fackelarm == null: continue
		var brennt := ort == "village"
		if OS.get_environment("GEGENPROBE") != "raum": pruefe(h.flamme.visible == brennt, "%s: Flamme %s" % [ort, h.flamme.visible])
		pruefe(h.fackelarm.w == (1.0 if brennt else 0.0), "%s: Arm %.2f, Flamme brennt %s" % [ort, h.fackelarm.w, brennt])

## Speer und Fackel: die linke Hand ist belegt, der Speer geht einhändig wie mit Schild; ohne beides beidhändig. Erst mit gebautem Speer
func _speer() -> void:
	if not FileAccess.file_exists("res://daten/waffen/spear.bin"):
		print("SPEER ohne Modell am Helden, nicht geprüft")
		return
	var w: BrsHeld = spiel.werte
	w.ausruestung["MAIN_HAND"] = {"uid": 9993, "base": "spear", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	for mit: bool in [true, false]:
		if mit: w.ausruestung["OFF_HAND"] = Beute.fackel(9991)
		else: w.ausruestung.erase("OFF_HAND")
		h.neu_figur(HeldFigur.wahl(w, spiel.zustand))
		var gang := String(h.modell.get_meta("gang", ""))
		pruefe(gang == ("einhand" if mit else "axt"), "Speer %s Fackel: Gang „%s“" % ["mit" if mit else "ohne", gang])

## unten ändert die Schicht nichts, oben nur den linken Arm und die linke Hand, Zahl für Zahl
func _nur_der_arm(wer: String) -> void:
	var s := sk()
	var lage := func() -> Array: return range(s.get_bone_count()).map(func(i: int) -> Transform3D: return s.get_bone_pose(i))
	var arm: Fackelarm = h.fackelarm
	pruefe(arm.w == 0.0 and not arm.oben, wer + ": ohne Fackel ist die Schicht an")
	var vor: Array = lage.call()
	arm._process_modification_with_delta(0.1)
	pruefe(lage.call() == vor, wer + ": ohne Fackel bewegt die Schicht Knochen")
	arm.oben = true; arm.w = 1.0
	arm._process_modification_with_delta(0.1)
	var da: Array = lage.call()
	var andere := range(vor.size()).filter(func(i: int) -> bool: return da[i] != vor[i]).map(func(i: int) -> String: return s.get_bone_name(i))
	pruefe(andere.size() > 3 and andere.all(func(n: String) -> bool: return n.ends_with("_l") and n.get_slice("_", 0) in ["upperarm", "lowerarm", "hand", "thumb", "index", "middle", "ring", "pinky"]),
		"%s: die Schicht bewegt andere Knochen: %s" % [wer, andere])
	arm.oben = false; arm.w = 0.0
	for i in vor.size(): s.set_bone_pose(i, vor[i])
