extends SceneTree
# Beim Anzünden trifft die Flamme des Helden den Kopf der Wandfackel (Bello 29.12., 12:32): alle Völker, Mann und Frau, beide Fackeln der
# Höhle. Gemessen an der gezeichneten Figur (skeleton_updated) in dem Bild, in dem die Wandfackel anspringt: Abstand Flamme zum Docht, Ruhe der
# Hand davor, Ruck auf dem Weg, Füße am Boden, Platz zur Wand. Dazu: losgehen und Kampfbeginn beenden auch den Schritt heran.
# Braucht die Kaufkörper. Aufruf im Ordner godot: --fixed-fps 30 -s res://tests/wandfackel_treffen.gd -> „WANDFACKELTREFFEN n Fehler“.
# Gegenproben, beide müssen rot sein: GEGENPROBE=1 nimmt die Schicht weg (wie früher führt die Hand), GEGENPROBE=schritt verbietet
# Schritt und Zehenspitzen, GEGENPROBE=lampe lässt die Lampe der Fackel mit an den Fels.
const TREFF_M := 0.09      # Mitte der Flamme zum Docht; sie ist 0,22 m hoch und 0,11 m breit
const RUHE_M := 0.02       # so weit wandert die Hand in den letzten RUHE_BILDER vor dem Zünden höchstens
const RUHE_BILDER := 6
const RUCK_M := 0.12       # je Bild (1/30 s)
const BODEN_M := 0.03      # Ballen höchstens so tief im Boden oder so hoch darüber, solange er zündet
const LAMPE_M := 0.02      # so viel näher als zu Beginn kommt die Lampe der Fackel dem Kopf der Wandfackel höchstens; sonst wird der Fels dunkel
const LAMPE_RUCK_M := 0.08 # je Bild
const WAND_M := 0.3        # Körperachse zur Wand
var fehler := 0
var spiel
var h
var m := {}

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func _held(volk: String, g: String, f: Dictionary) -> void:
	var w := BrsHeld.neu(volk, "Wachsoldat")
	w.ausstatten(spiel.zustand.neue_uid); w.voll()
	w.ausruestung["OFF_HAND"] = Beute.fackel(9991)
	spiel.werte = w
	spiel.zustand.aussehen = HeldFigur.vorgabe("Wachsoldat", g, HeldFigur.volk_modell(volk))
	var vor := Wandfackeln.kachel(f["vor"]); var wand := Wandfackeln.kachel(f["wand"])
	var blick := "LEFT" if wand.x < vor.x else "RIGHT" if wand.x > vor.x else "UP" if wand.y < vor.y else "DOWN"
	spiel.zustand.flaggen.erase(Wandfackeln.merker(f))
	spiel.betrete("cave", vor, blick)
	h = spiel.held
	spiel.herde.aus = true
	h.neu_figur(HeldFigur.wahl(w, spiel.zustand))
	spiel.fackel_neu()
	if OS.get_environment("GEGENPROBE") == "1" and h.fackelarm: h.fackelarm.free(); h.fackelarm = null
	for i in 20: await process_frame

func _bild() -> void:
	var s := Gebiet.finde(h.modell, "Skeleton3D") as Skeleton3D
	var p := func(n: String) -> Vector3: return s.global_transform * s.get_bone_global_pose(s.find_bone(n)).origin
	var mess := func() -> void:
		m = {"hand": p.call("hand_l"), "flamme": h.flamme.global_position, "lampe": h.fackel.global_position, "ballen": [p.call("ball_l").y - h.global_position.y, p.call("ball_r").y - h.global_position.y],
			"ferse": p.call("foot_l").y - h.global_position.y}
	s.skeleton_updated.connect(mess)
	await process_frame
	if is_instance_valid(s) and s.skeleton_updated.is_connected(mess): s.skeleton_updated.disconnect(mess)

func _zuendet(wer: String, f: Dictionary) -> void:
	var ort := Wandfackeln.flamme_ort(spiel.gebiet, f)
	var halter: Vector3 = Wandfackeln.halter(spiel.gebiet, f).position
	var los: Vector3 = h.position
	var kachel: Vector2i = h.kachel
	await _bild()
	var ferse: float = m["ferse"]
	spiel.zuende_an(f)
	var wege: Array[Vector3] = []
	var ruck := 0.0
	var ab := 0.0
	var her := Wandfackeln.halter(spiel.gebiet, f).basis.z
	var lampe: Array[Vector3] = [m["lampe"]]
	var soll := minf((lampe[0] - ort).dot(her), Fackelarm.z("lampe_ab_m"))
	for i in 120:
		await _bild()
		wege.append((m["hand"] as Vector3) - h.position)
		if wege.size() > 1: ruck = maxf(ruck, wege[-1].distance_to(wege[-2]))
		lampe.append(m["lampe"])
		ab = (m["flamme"] as Vector3).distance_to(ort)
		if Wandfackeln.brennt(spiel.karte, f): break
	pruefe(Wandfackeln.brennt(spiel.karte, f), wer + ": zündet nicht")
	var ruhe := 0.0
	for q in wege.slice(-RUHE_BILDER): ruhe = maxf(ruhe, q.distance_to(wege[-1]))
	var platz := Vector2(h.position.x - halter.x, h.position.z - halter.z).length()
	print("TREFFEN %s: Flamme zum Docht %.3f m, Hand wandert %.3f m, Ruck %.3f m, Schritt %.2f m, Boden %.2f m, Ferse +%.3f m, Wand %.2f m, Bilder %d" % [wer, ab, ruhe, ruck,
		Vector2(h.position.x - los.x, h.position.z - los.z).length(), h.position.y, float(m["ferse"]) - ferse, platz, wege.size()])
	pruefe(ab <= TREFF_M, "%s: Flamme trifft nicht (%.3f m)" % [wer, ab])
	var nah: float = lampe.map(func(q: Vector3) -> float: return (q - ort).dot(her)).min()
	pruefe(nah >= soll - LAMPE_M, "%s: Lampe zu nah am Fels (%.2f statt %.2f m vor dem Docht)" % [wer, nah, soll])
	pruefe(ruhe <= RUHE_M, "%s: Hand unruhig (%.3f m)" % [wer, ruhe])
	pruefe(ruck <= RUCK_M, "%s: Hand springt (%.3f m)" % [wer, ruck])
	pruefe((m["ballen"] as Array).all(func(y: float) -> bool: return absf(y) <= BODEN_M), "%s: Ballen nicht am Boden %s" % [wer, m["ballen"]])
	pruefe(platz >= WAND_M and h.kachel == kachel, "%s: zu nah an der Wand (%.2f m) oder andere Kachel" % [wer, platz])
	# danach trägt er sie weiter, ohne Sprung
	ruck = 0.0
	for i in 70:
		await _bild()
		wege.append((m["hand"] as Vector3) - h.position)
		lampe.append(m["lampe"])
		ruck = maxf(ruck, wege[-1].distance_to(wege[-2]))
	var sprung := 0.0
	for i in range(1, lampe.size()): sprung = maxf(sprung, lampe[i].distance_to(lampe[i - 1]))
	pruefe(sprung <= LAMPE_RUCK_M, "%s: Lampe springt (%.3f m)" % [wer, sprung])
	print("LAMPE %s: nächste %.2f m vor dem Docht (zu Beginn %.2f), größter Schritt %.3f m" % [wer, nah, (lampe[0] - ort).dot(her), sprung])
	pruefe(h.position.distance_to(los) < 0.01, "%s: nicht zurück getreten (%.2f m)" % [wer, h.position.distance_to(los)])
	_lampe_vorn(wer)
	pruefe(ruck <= RUCK_M and not h.sammelt(), "%s: danach Sprung der Hand (%.3f m) oder nicht fertig" % [wer, ruck])
	spiel.zustand.flaggen.erase(Wandfackeln.merker(f))

## zweiter Druck auf „Anzünden“ im Schritt heran, mit der Hand am Docht und im Schritt zurück, dazu mitten im Schritt eine andere Fackel:
## danach steht er wieder, wo er stand, und auf der Höhe der Kachel (Fund der Code-Prüfung 29.12.)
func _noch_einmal(f: Dictionary) -> void:
	await _held("Hügelvolk", "m", f)
	for nach: int in [4, 10, 25, 60, 4]:
		var andere := nach == 4 and Wandfackeln.brennt(spiel.karte, f)
		spiel.zustand.flaggen.erase(Wandfackeln.merker(f))
		var los: Vector3 = h.position
		spiel.zuende_an(f)
		for i in nach: await process_frame
		var da: Vector3 = h.position
		if andere: h.zuende(h.zuend_ort + Vector3(0.05, 0.0, 0.0), "Ruhe_Greifen", 0.3, 0.92, Wandfackeln.boden.bind(spiel.gebiet, f))
		else: spiel.zuende_an(f)
		await process_frame
		pruefe(h.position.distance_to(da) < 0.1, "zweiter Druck nach %d Bildern: Sprung (%.2f m)" % [nach, h.position.distance_to(da)])
		for i in 150: await process_frame
		var ab: Vector3 = h.position - los
		print("NOCHMAL nach %d Bildern%s: vor %.3f m, hoch %.3f m" % [nach, ", andere Fackel" if andere else "", Vector2(ab.x, ab.z).length(), ab.y])
		pruefe(ab.length() < 0.01 and not h.sammelt(), "zweiter Druck nach %d Bildern: steht falsch %s" % [nach, ab])
		pruefe(andere or Wandfackeln.brennt(spiel.karte, f), "zweiter Druck nach %d Bildern: Fackel bleibt dunkel" % nach)
		h.position = los

## aus der Tasche gegessen oder getrunken, während er zündet: erst zündet er fertig und tritt zurück, dann isst oder trinkt er auf seinem
## alten Stand (Bello 29.12., 13:31: er blieb am Fels stehen, die Fackel dunkel)
func _dabei_gegessen(f: Dictionary) -> void:
	await _held("Hügelvolk", "m", f)
	while spiel.ui.spricht(): spiel.ui.weiter()   # sonst öffnet das Menü nicht
	for was: String in ["isst", "trinkt"]:
		for nach: int in [10, 25, 60]:
			spiel.zustand.flaggen.erase(Wandfackeln.merker(f))
			var los: Vector3 = h.position
			spiel.zuende_an(f)
			for i in nach: await process_frame
			spiel.oeffne_menue()
			var m: Menue = spiel.find_children("*", "Menue", true, false)[-1]
			if was == "isst": m.gegessen = true
			else: m.getrunken = "healing_potion"
			m.zu.emit()
			var dran := -1
			for i in 150:
				await process_frame
				if (h.essen_bis if was == "isst" else h.trinken_bis) >= 0.0: dran = i; break
			var ab: Vector3 = h.position - los
			for i in 5: await process_frame
			print("%s nach %d Bildern: beginnt %d Bilder später, %.3f m daneben" % [was, nach, dran, ab.length()])
			pruefe(dran >= 0 and ab.length() < 0.01 and h.position.distance_to(los) < 0.01, "%s nach %d Bildern: gar nicht oder am falschen Ort %s" % [was, nach, ab])
			pruefe(Wandfackeln.brennt(spiel.karte, f), "%s nach %d Bildern: Fackel bleibt dunkel" % [was, nach])
			h.haende_frei()
			for i in 30: await process_frame
			h.position = los

## die Lampe der erhobenen Fackel sitzt nicht weiter vor ihm als bei hängendem Arm: am Fels würden sonst die Buckel daneben schwarz
func _lampe_vorn(wer: String) -> void:
	var vor: float = (h.fackel.global_position - h.global_position).dot(h.global_basis.z.normalized())
	pruefe(vor <= Fackelarm.z("lampe_vor_m") + 0.01, "%s: Lampe %.2f m vor ihm" % [wer, vor])

func _lauf() -> void:
	if HeldFigur.lade_info().is_empty() or not HeldFigur.da("Wachsoldat"):
		if OS.get_environment("KERNTEST") == "1": print("WANDFACKELTREFFEN ohne gebaute Modelle, nicht geprüft"); quit(0)
		else: print("FEHLER die gebauten Modelle fehlen; überspringen darf nur der Kerntest (KERNTEST=1)"); quit(1)
		return
	if OS.get_environment("GEGENPROBE") == "schritt":
		Fackelarm.daten()["zuenden_nah_m"] = 9.0
		Fackelarm.daten()["zehen_grad"] = 0.0
	if OS.get_environment("GEGENPROBE") == "lampe": Fackelarm.daten()["lampe_ab_m"] = -9.0
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("cave", Vector2i(10, 13), "LEFT")
	var alle: Array = Wandfackeln.an(spiel.karte)
	var weg: Array = spiel.gebiet.raumlicht.waende.filter(func(w: Array) -> bool: return w[1] is MeshInstance3D and (w[1] as MeshInstance3D).layers == 0)
	var namen: Array = weg.map(func(w: Array) -> String: return String((w[1] as MeshInstance3D).name))
	print("SIMSE ", namen)
	pruefe(weg.size() == 2, "nur die zwei Simse am Teich sind unsichtbar, nicht %s" % [namen])
	for volk: String in HeldFigur.VOLK_MODELL:
		for g in ["m", "w"]:
			for f: Dictionary in alle:
				await _held(volk, g, f)
				if Wandfackeln.halter(spiel.gebiet, f) == null: pruefe(false, "kein Halter"); continue
				await _zuendet("%s %s %s" % [volk, g, f["id"]], f)
	if OS.get_environment("GEGENPROBE") == "": await _dabei_gegessen(alle[1])   # vor dem Kampf, danach öffnet das Menü nicht
	# mitten im Schritt heran: losgehen und Kampfbeginn beenden es, die Fackel bleibt dunkel
	if OS.get_environment("GEGENPROBE") == "":
		for was: String in ["losgegangen", "Kampfbeginn"]:
			var f: Dictionary = alle[0]
			await _held("Hügelvolk", "m", f)
			var von: Vector3 = h.position
			spiel.zuende_an(f)
			for i in 5: await process_frame
			pruefe(h.zuendet() and h.feuerhaende.pose == "" and h.position.distance_to(von) > 0.02, was + ": er tritt nicht heran")
			if was == "losgegangen": h.richtung = Vector3.RIGHT
			else: spiel._kampf_auf_karte("goblin", "", null)
			for i in 3: await process_frame
			pruefe(not h.zuendet() and h.sammeln_bis < 0.0, was + ": zündet weiter")
			for i in 60: await process_frame
			h.richtung = Vector3.ZERO
			pruefe(absf(h.position.y - von.y) < 0.001, was + ": steht nicht auf der Kachel (%.3f m)" % h.position.y)
			pruefe(not Wandfackeln.brennt(spiel.karte, f), was + ": Fackel brennt trotzdem")
			if was == "Kampfbeginn": pruefe(h.feuerhaende.pose == "" and not h.fackelarm.ziel.is_finite(), "Kampfbeginn: Hand nicht frei")
	if OS.get_environment("GEGENPROBE") == "":
		await _noch_einmal(alle[1])
	print("WANDFACKELTREFFEN %d Fehler" % fehler)
	quit(1 if fehler else 0)
