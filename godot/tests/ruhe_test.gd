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
	var alle := spieler(["Stehen", "Stehen_2", "Stehen_3", "Gesten", "Ruhe_Tresen", "Ruhe_Trinken", "Ruhe_Weinen", "Ruhe_Greifen", "Hocken", "Waermen", "Spaehen"])   # Hocken: Garrick (11.12.)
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
	func _init(m: Node) -> void:
		sk = Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		sk.skeleton_updated.connect(miss)
	func miss() -> void:
		var k := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin
		for n in TEILE:
			var b := sk.find_bone(n)
			if b >= 0: nah = minf(nah, k.distance_to(sk.global_transform * sk.get_bone_global_pose(b).origin))
	func seit() -> float:
		var n := nah
		nah = INF
		return n

func pruefe(ok: bool, was: String) -> void:
	if not ok: fehler += 1
	print(("ok " if ok else "FEHLER ") + was)

func warte(s: float) -> void:
	while s > 0.0:
		await process_frame
		s -= root.get_process_delta_time()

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
		e[3] = e[2].seit()
		if e[0] == GEGENPROBE: e[1].ruhe = Gebiet.KOPFGESTE
		else: e[1].ruhe_bis = 0.0       # jetzt zieht er seine nächste Ruhebewegung
	await warte(4.4)
	for e in helden:
		var h: Held = e[1]
		var n: float = e[2].seit()
		if e[0] == GEGENPROBE:
			pruefe(n < AM_KOPF, "%s: Hand zum Kopf %.2f m" % [e[0], n])
			continue
		pruefe(h.ruhe == Gebiet.UMSEHEN, "Held %s sieht sich um (%s, %s)" % [e[0], h.ruhe, h.anim.current_animation])
		pruefe(n > AM_KOPF and n > float(e[3]) - NAEHER, "Held %s: Hand zum Kopf %.2f m, im Stehen %.2f m" % [e[0], n, e[3]])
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
	spiel.queue_free()
	for i in 3: await process_frame
