extends SceneTree
# 397: Gebiet.ruhe_naechste ohne Bild: nach Stehen kommt eine andere Ruhebewegung einmal, danach wieder Stehen (zwei- bis viermal);
# K1-144: am gebauten Körper fasst sich der Held beim Umsehen nie an den Kopf, auch nicht Jorin; die Leute selten (pruefe_haende)
# ohne Stehen_2 (ohne Kauf) bleibt es Stehen; Stehen_3 (Muede) nie (592). Aufruf: im Ordner godot mit -s res://tests/ruhe_test.gd

func spieler(namen: Array) -> AnimationPlayer:
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for n in namen:
		var a := Animation.new()
		a.length = 2.5
		lib.add_animation(n, a)
	ap.add_animation_library("", lib)
	return ap

var fehler := 0

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var z := RandomNumberGenerator.new()
	z.seed = 397
	var ap := spieler(["Stehen", "Stehen_2", "Stehen_3"])
	var jetzt := "Stehen"
	var gesehen := {}
	for i in 200:
		var r := Gebiet.ruhe_naechste(ap, jetzt, z)
		var n: String = r[0]
		gesehen[n] = true
		if jetzt == "Stehen" and n == "Stehen": fehler += 1; print("FEHLER Stehen auf Stehen")
		if jetzt != "Stehen" and n != "Stehen": fehler += 1; print("FEHLER %s auf %s" % [n, jetzt])
		if n == "Stehen" and (float(r[1]) < 5.0 or float(r[1]) > 10.0): fehler += 1; print("FEHLER Dauer Stehen %s" % r[1])
		if n != "Stehen" and absf(float(r[1]) - 2.5) > 0.001: fehler += 1; print("FEHLER Dauer %s %s" % [n, r[1]])
		jetzt = n
	# 592 („592 so“): Stehen_3 (Muede, vornueber gebeugt) nur noch atemlos (held.gd), nie als Ruhe
	if gesehen.size() != 2 or gesehen.has("Stehen_3"): fehler += 1; print("FEHLER Ruhe: %s" % gesehen.keys())
	var nur := spieler(["Stehen"])
	if Gebiet.ruhe_naechste(nur, "Stehen", z)[0] != "Stehen": fehler += 1; print("FEHLER ohne Kauf")
	# 1044 zurueck (Chef 13.11., 09:35): je Person eigene Ruhebewegungen, keine zwei gleich, nie Muede, jede kommt vor
	var alle := spieler(["Stehen", "Stehen_2", "Stehen_3", "Gesten", "Ruhe_Tresen", "Ruhe_Trinken", "Ruhe_Weinen", "Ruhe_Greifen", "Hocken", "Waermen", "Spaehen", Gebiet.GEWICHT, Gebiet.RUECKEN, Gebiet.WINKEN])   # Hocken: Garrick (11.12.)
	var mengen := {}
	for id in HeldFigur.RUHE_JE:
		var l: Array = HeldFigur.ruhe_von(id)
		var sortiert: Array = []
		for x in l.slice(1): if not sortiert.has(x): sortiert.append(x)
		sortiert.sort()
		var k := ",".join(PackedStringArray(sortiert))
		if mengen.has(k): fehler += 1; print("FEHLER %s und %s haben dieselben Ruhebewegungen %s" % [id, mengen[k], k])
		mengen[k] = id
		if l[0] != "Stehen" or l.has("Stehen_3"): fehler += 1; print("FEHLER %s: %s" % [id, l])
		var seen := {}
		jetzt = "Stehen"
		for i in 200:
			var r := Gebiet.ruhe_naechste(alle, jetzt, z, l)
			jetzt = String(r[0]); seen[jetzt] = true
		for n in l:
			if not seen.has(n): fehler += 1; print("FEHLER %s: %s kommt nie" % [id, n])
		if seen.size() != sortiert.size() + 1: fehler += 1; print("FEHLER %s: fremde Ruhe %s" % [id, seen.keys()])
	ap.free(); nur.free(); alle.free()
	if FileAccess.file_exists("res://daten/bewegungen.bin"): await pruefe_haende()
	else: print("RUHE Hände übersprungen: ohne Kaufmodelle")
	print("RUHE %d Fehler" % fehler)
	quit(1 if fehler else 0)

# ---------------------------------------------------------------- K1-144 (Chef 02.01.: „Ich kratze mich mal am Kopf … mit Waffe in der Hand“)
# Abstand der Hände (Handgelenk, Spitze des Mittelfingers) zum Kopfknochen in der fertigen Pose (nach Atem, Haltung, Tragen, Fackelarm)
const AM_KOPF := 0.24      # m: so nah ist die Hand am Kopf (Stehen_2: 0,16 bis 0,20)
const NAEHER := 0.08       # m: so viel näher als im Stehen darf eine Hand beim Umsehen kommen (der Rumpf dreht sich)
const GEGENPROBE := "Gegenprobe Stehen_2 mit Schwert"     # dieselbe Messung sieht die alte Geste
const TEILE := ["hand_l", "hand_r", "middle_03_l", "middle_03_r"]

class Messer extends RefCounted:
	var sk: Skeleton3D
	var nah := INF
	var stab: Tragen
	var hub := 0.0       # m: so hoch hebt sich der Fuß des Stabs
	func _init(m: Node) -> void:
		sk = Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		for c in sk.get_children(): if c is Tragen and c.art == "stab": stab = c
		sk.skeleton_updated.connect(miss)
	func miss() -> void:
		if stab != null: hub = maxf(hub, stab.stab_fuss.y - stab.modell.global_position.y)
		var k := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin
		for n in TEILE:
			var b := sk.find_bone(n)
			if b >= 0: nah = minf(nah, k.distance_to(sk.global_transform * sk.get_bone_global_pose(b).origin))
	func seit() -> float:
		var n := nah
		nah = INF
		return n

const FUSS_RUTSCH := 0.01  # m: Knöchel waagerecht gegen den Anfang
const KOPF_RUCK := 0.02    # m je Bild (beim Wechsel sprang er 3 cm)
const BECKEN_WEG := 0.07   # m: so weit wandert das Becken mindestens, sonst sieht man nichts
const STAB_HUB := 0.01     # m
const BEIN_NAEHER := 0.02  # m: so viel näher als am Anfang darf die Waffenhand ihrem Bein kommen, sonst steckt die Waffe darin
class Stand extends RefCounted:
	var sk: Skeleton3D
	var erst := {}
	var fuss := 0.0
	var becken := 0.0
	var bein := INF      # m: rechte Hand zum rechten Ober- und Unterschenkel
	var bein_erst := -1.0
	var kopf := Vector3.INF
	var ruck := 0.0      # m je Bild: so weit springt der Kopf höchstens
	var haende := Vector2.ZERO   # die vordere Hand hinter dem Becken, Hände auseinander (m), in der fertigen Pose
	func _init(m: Node) -> void:
		sk = Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		sk.skeleton_updated.connect(miss)
	func ort(n: String) -> Vector3: return sk.global_basis * sk.get_bone_global_pose(sk.find_bone(n)).origin
	func miss() -> void:
		for n in ["foot_l", "foot_r", "pelvis"]:
			var o := ort(n)
			if not erst.has(n): erst[n] = o
			var weg := Vector2(o.x - erst[n].x, o.z - erst[n].z).length()
			if n == "pelvis": becken = maxf(becken, weg)
			else: fuss = maxf(fuss, weg)
		var h := ort("hand_r")
		var d := INF
		for k in [["thigh_r", "calf_r"], ["calf_r", "foot_r"]]: d = minf(d, h.distance_to(Geometry3D.get_closest_point_to_segment(h, ort(k[0]), ort(k[1]))))
		if bein_erst < 0.0: bein_erst = d
		bein = minf(bein, d)
		if kopf != Vector3.INF: ruck = maxf(ruck, kopf.distance_to(ort("Head")))
		kopf = ort("Head")
		var vorn := (ort("ball_l") - ort("foot_l")).normalized() + (ort("ball_r") - ort("foot_r")).normalized()
		vorn = Vector3(vorn.x, 0.0, vorn.z).normalized()
		haende = Vector2(minf((ort("pelvis") - ort("hand_l")).dot(vorn), (ort("pelvis") - ort("hand_r")).dot(vorn)), ort("hand_l").distance_to(ort("hand_r")))

func pruefe(ok: bool, was: String) -> void:
	if not ok: fehler += 1
	print(("ok " if ok else "FEHLER ") + was)

func warte(s: float) -> void:
	while s > 0.0:
		await process_frame
		s -= root.get_process_delta_time()

# Gewichtsverlagerung eines Dorfbewohners, mitten im Ausschlag unterbrochen: die Füße stehen
func pruefe_gewicht(l: Leute, id: String) -> void:
	l.set_process(false)
	l.anim.speed_scale = 1.0
	l.anim.play("Stehen", 0.3); await warte(1.8)
	var s := Stand.new(l.modell)
	l.anim.play(Gebiet.GEWICHT, 0.3); await warte(2.2)
	l.anim.play("Stehen", 0.3); await warte(1.6)
	pruefe(s.ruck < KOPF_RUCK, "%s: Kopf höchstens %.1f cm je Bild" % [id, s.ruck * 100.0])
	pruefe(s.fuss < FUSS_RUTSCH and s.becken > BECKEN_WEG * l.modell.scale.x * 0.7, "%s: Füße rutschen %.1f cm, Becken wandert %.1f cm" % [id, s.fuss * 100.0, s.becken * 100.0])

func pruefe_haende() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	spiel.betrete("village", Vector2i(20, 12), "DOWN")
	for i in 5: await process_frame
	var ding := func(b: String) -> Dictionary: return {"uid": 9000, "base": b, "rarity": "COMMON", "ilvl": 1, "rolls": []}
	var helden := []
	for f in [["ohne Waffe", {}], ["Schwert und Schild", {"MAIN_HAND": "longsword", "OFF_HAND": "round_shield"}], ["Zweihänder", {"MAIN_HAND": "greatsword"}],
			["Stab", {"MAIN_HAND": "quarterstaff"}], ["Bogen", {"MAIN_HAND": "longbow"}], ["Schwert und Fackel", {"MAIN_HAND": "longsword", "OFF_HAND": "torch"}], [GEGENPROBE, {"MAIN_HAND": "longsword"}]]:
		var aus := {}
		for p in f[1]: aus[p] = ding.call(f[1][p])
		var h := Held.new(spiel.karte, {"herkunft": "Wachsoldat", "volk": "HUMAN", "aussehen": HeldFigur.vorgabe("Wachsoldat", "m", "HUMAN"), "ausruestung": aus})
		root.add_child(h)
		h.position = spiel.held.position
		h.ruhe_bis = 1e9     # steht, bis gemessen ist
		if aus.has("OFF_HAND") and aus["OFF_HAND"]["base"] == "torch": h.fackel_neu(true, false)
		helden.append([f[0], h, Messer.new(h.modell), 0.0])
	await warte(1.0)
	for e in helden: e[2].seit()
	await warte(1.0)
	for e in helden:
		e[3] = e[2].seit(); e[2].hub = 0.0
		if e[0] == GEGENPROBE: e[1].ruhe = Gebiet.KOPFGESTE
		else: e[1].ruhe = Gebiet.UMSEHEN
	await warte(4.4)
	for e in helden:
		var h: Held = e[1]
		var n: float = e[2].seit()
		if e[0] == GEGENPROBE:
			pruefe(n < AM_KOPF, "%s: Hand zum Kopf %.2f m" % [e[0], n])
			continue
		pruefe(h.ruhe == Gebiet.UMSEHEN, "Held %s sieht sich um (%s, %s)" % [e[0], h.ruhe, h.anim.current_animation])
		pruefe(n > AM_KOPF and n > float(e[3]) - NAEHER, "Held %s: Hand zum Kopf %.2f m, im Stehen %.2f m" % [e[0], n, e[3]])
		if e[0] == "Stab": pruefe(e[2].stab != null and e[2].hub < STAB_HUB, "Held Stab: sein Fuß hebt sich beim Umsehen %.1f cm" % (e[2].hub * 100.0))
	# Gewichtsverlagerung: die Hände bleiben bei der Waffe, die Füße stehen, das Becken wandert
	for e in helden:
		if e[0] == GEGENPROBE: continue
		e[1].ruhe = "Stehen"; e[1].ruhe_bis = 1e9
	await warte(1.6)
	var stand := {}
	for e in helden:
		if e[0] == GEGENPROBE: continue
		e[2].seit(); stand[e[0]] = Stand.new(e[1].modell); e[1].ruhe = Gebiet.GEWICHT
	await warte(8.0)
	for e in helden:
		if e[0] == GEGENPROBE: continue
		var n: float = e[2].seit()
		var s: Stand = stand[e[0]]
		if e[0] == "Schwert und Fackel":     # mit brennender Fackel steht er nur (held.gd, Fackelhaltung)
			pruefe(n > AM_KOPF, "Held %s: Hand zum Kopf %.2f m" % [e[0], n]); continue
		if e[0] == "Stab":     # der Fuß des Stabs hüpfte sonst mit
			pruefe(not e[1].anim.has_animation(Gebiet.GEWICHT), "Held Stab: keine Gewichtsverlagerung"); continue
		pruefe(e[1].anim.current_animation == Gebiet.GEWICHT and n > float(e[3]) - NAEHER, "Held %s verlagert das Gewicht: Hand zum Kopf %.2f m" % [e[0], n])
		pruefe(s.bein > s.bein_erst - BEIN_NAEHER, "Held %s: Waffenhand zum Bein %.1f cm, im Stehen %.1f cm" % [e[0], s.bein * 100.0, s.bein_erst * 100.0])
		pruefe(s.fuss < FUSS_RUTSCH and s.becken > BECKEN_WEG, "Held %s: Füße rutschen %.1f cm, Becken wandert %.1f cm" % [e[0], s.fuss * 100.0, s.becken * 100.0])
	for e in helden: e[1].free()
	# Leute: fällig macht sie die Geste einmal, danach lange nicht; wer etwas in der Hand hält, nie; nicht im Gleichtakt
	var p := Leute.kopf_pause()
	pruefe(p.x >= 60.0 and p.y > p.x, "Pause der Kopfgeste %.0f bis %.0f s" % [p.x, p.y])
	var wann := {}
	var leute := []
	for l in spiel.leute.get_children():
		if not (l is Leute) or l.anim == null or not l.anim.has_animation(Gebiet.UMSEHEN): continue
		wann[snappedf(l.kopf_warte, 0.1)] = true
		var id := String(l.daten.get("person", l.daten["id"]))
		l.set_process(false)     # nur die Bewegung zählt, nicht ihre Tätigkeit oder das Winken beim „!“
		if l.feuerhaende: l.feuerhaende.pose = ""
		var traegt: bool = l.haltung != null and String(l.haltung.arme.get("R", "")) == "traegt"
		if id == "jorin": pruefe(traegt, "Jorin hält seinen Speer")
		l.anim.play("Stehen"); l.kopf_warte = 0.0
		var erst: String = l.stand_anim(Gebiet.KOPFGESTE)
		l.anim.play(erst); l.stand_anim(Gebiet.KOPFGESTE); l.anim.play("Stehen")
		var dann: String = l.stand_anim(Gebiet.KOPFGESTE)
		pruefe(erst == (Gebiet.UMSEHEN if traegt else Gebiet.KOPFGESTE) and dann == Gebiet.UMSEHEN and (traegt or l.kopf_warte >= p.x),
			"%s: fällig %s, danach %s, wieder in %.0f s" % [id, erst, dann, l.kopf_warte])
		l.anim.play("Stehen")
		leute.append([id, l, Messer.new(l.modell), 0.0, traegt])
	await warte(1.0)
	for e in leute: e[2].seit()
	await warte(0.4)
	for e in leute:
		e[3] = e[2].seit()
		e[1].anim.play(Gebiet.UMSEHEN, 0.3); e[1].anim.speed_scale = 3.0
	await warte(1.6)
	for e in leute:
		var n: float = e[2].seit()
		pruefe(n > AM_KOPF and n > float(e[3]) - NAEHER, "%s beim Umsehen: Hand zum Kopf %.2f m, im Stehen %.2f m" % [e[0], n, e[3]])
		e[1].anim.play(Gebiet.KOPFGESTE, 0.3)
	await warte(1.6)
	for e in leute:     # die seltene Geste kommt wirklich am Kopf an (keine Haltung der Arme darüber)
		var n: float = e[2].seit()
		if not e[4]: pruefe(n < AM_KOPF, "%s Kopfgeste: Hand zum Kopf %.2f m" % [e[0], n])
	pruefe(leute.size() >= 4, "%d Leute gemessen" % leute.size())
	pruefe(wann.size() >= 3, "Leute nicht im Gleichtakt: %s" % [wann.keys()])
	for e in leute:
		if e[4]: pruefe(not e[1].anim.has_animation(Gebiet.GEWICHT), "%s: am Stab keine Gewichtsverlagerung" % e[0])
		else: await pruefe_gewicht(e[1], e[0])
	# Osric (Chef 02.01., 12:29: „Hände hinterm Körper verschränken“): beide Hände hinter dem Becken, seine häufigste Ruhe; Pim winkt selten
	var o: Array = HeldFigur.ruhe_von("osric")
	for n in o: if n != Gebiet.RUECKEN: pruefe(o.count(n) < o.count(Gebiet.RUECKEN), "Osric: %s seltener als Hände auf dem Rücken" % n)
	spiel.betrete("temple", Vector2i(-1, -1), "DOWN")
	for i in 5: await process_frame
	for l in spiel.leute.get_children():
		if l is Leute and l.anim != null and l.anim.has_animation(Gebiet.GEWICHT): await pruefe_gewicht(l, String(l.daten.get("person", l.daten["id"])))
	for l in spiel.leute.get_children():
		if not (l is Leute) or String(l.daten.get("person", l.daten["id"])) != "osric" or l.anim == null: continue
		l.set_process(false)
		l.anim.play("Stehen"); await warte(1.6)
		l.anim.play(Gebiet.RUECKEN, 0.5); await warte(1.0)
		var s := Stand.new(l.modell); await warte(1.5)
		pruefe(s.haende.x > 0.08 and s.haende.y < 0.2, "Osric: Hände %.0f cm hinter dem Becken, %.0f cm auseinander" % [s.haende.x * 100.0, s.haende.y * 100.0])
		pruefe(s.fuss < FUSS_RUTSCH, "Osric: Füße rutschen %.1f cm" % (s.fuss * 100.0))
		leute.append(["osric"])
	pruefe(leute[-1][0] == "osric", "Osric gemessen")
	spiel.queue_free()
	for i in 3: await process_frame
