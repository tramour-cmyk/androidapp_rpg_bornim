extends SceneTree
# W12 Schenken-Sync (Release-Plan Kapitel 1, Block A; Chef 23.12., 11:17: Borin soll eine Trinkbewegung bekommen): ohne Bild.
# Borin sitzt in der Schenke und hebt ab und zu den Becher (leute.gd sitzen, daten/ruhe.json „sitz_ruhe“, Arme feuerhaende.gd
# „trinken_sitz“ über „Sitzen“). Gemessen: er bleibt sitzen, der Krug vom Tisch (raum.py Klein_Krug_borin; Chef 25.12.: kein
# zweiter Krug, nichts erscheint oder verschwindet) kommt an den Kopf und steht danach wieder an seinem Platz, in der Hand entsteht
# kein Becher, der Klang hängt an derselben Ruhe (daten/klang/umgebung.json). Steht der Held zwei Kacheln entfernt,
# trinkt er weiter; steht der Held neben ihm (ruhe.json „schaut_kacheln“), schaut er her und trinkt nicht. Nur mit gebauten Leuten (Bauserver). Aufruf: im Ordner godot mit -s res://tests/schenke_w12.gd -> „SCHENKEW12 n Fehler“
const FERN := Vector2i(3, 6)             # Kachel des Helden, weiter weg als Leute.SCHAUT_KACHELN
const ZWEI := Vector2i(5, 3)             # zwei Kacheln von Borin: näher als Leute.SCHAUT_KACHELN, weiter als sein „schaut_kacheln“
const NAH := Vector2i(6, 3)              # Kachel neben Borin
const FOTO := Vector2i(5, 4)             # Kachel „leute“ in tests/raum_ort_fertig_bild.gd (Held steht dort für das Raumbild)
const HAND_NAH := 0.25                   # m: so nah kommt der Krug dem Kopf mindestens
const HAND_WEG := 0.15                   # m: so viel weiter weg ist er, wenn er auf dem Tisch steht
const KRUG_STEHT := 0.001                # m: so genau steht der Krug vor und nach dem Trinken an seinem Platz

var fehler := 0
var spiel

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	print(("gut " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _ende() -> void:
	print("SCHENKEW12 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func borin() -> Leute:
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == "borin": return l
	return null

func warte(s: float) -> void:
	for i in int(s * 60.0): await physics_frame

## Abstand des Krugs zum Kopf (m); die Arme setzt feuerhaende.gd nur für das Bild (von außen liest man am Geruest die Bewegung
## „Sitzen“), der Krug geht aber mit der gehobenen Hand
func krug_kopf(b: Leute) -> float:
	var sk := Gebiet.finde(b.modell, "Skeleton3D") as Skeleton3D
	return b.feuerhaende.krug_ort().distance_to(sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin)

## Welt: Mitte des Krugnetzes im Raum
func krug_mitte(k: MeshInstance3D) -> Vector3:
	return k.global_transform * k.get_aabb().get_center()

func _lauf() -> void:
	if HeldFigur.person_modell("borin") == "":
		print("ohne gebaute Leute: nur auf dem Bauserver")
		_ende(); return
	var sr: Dictionary = Leute.ruhe_daten().get("sitz_ruhe", {}).get("borin", {})
	pruefe(not sr.is_empty(), "daten/ruhe.json sitz_ruhe hat Borin")
	if sr.is_empty(): _ende(); return
	var ruhe := String(sr["ruhe"])
	var dauer := float(sr["dauer_s"])
	var tafel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/klang/umgebung.json")).get("bewegung", {}).get("TAVERN", {})
	pruefe(not tafel.get(ruhe, []).is_empty(), "Klang zur Ruhe %s steht in umgebung.json: %s" % [ruhe, tafel.get(ruhe, [])])
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("inn", FERN, "UP")
	await warte(0.5)
	var b := borin()
	pruefe(b != null and not b.sitzt.is_empty(), "Borin sitzt")
	if b == null or b.sitzt.is_empty() or b.feuerhaende == null: _ende(); return
	pruefe(b.pause == "Stehen" and b.anim.current_animation == "Sitzen", "vor dem Trinken: Ruhe %s, Bewegung %s" % [b.pause, b.anim.current_animation])
	var krug := root.find_child("Klein_Krug_borin", true, false) as MeshInstance3D
	pruefe(krug != null, "Borins Krug steht als eigenes Netz im Raum (raum.py Klein_Krug_borin)")
	if krug == null: _ende(); return
	var platz := krug_mitte(krug)
	pruefe(b.feuerhaende.becher == null, "vor dem Trinken kein Becher in der Hand")
	# die Pause läuft ab: er zieht die Sitz-Ruhe
	b.ruhe_bis = 0.05
	await warte(0.2)
	pruefe(b.pause == ruhe and b.feuerhaende.pose == "trinken_sitz", "er trinkt: Ruhe %s, Arme %s" % [b.pause, b.feuerhaende.pose])
	var erst := krug_kopf(b)   # Abstand, solange der Krug auf dem Tisch steht
	var nah := INF
	var becher_da := false
	var bleibt := true
	var t := 0.0
	while t < dauer - 0.3:
		await physics_frame
		t += 1.0 / 60.0
		if b.feuerhaende.becher: becher_da = true
		nah = minf(nah, krug_kopf(b))
		if b.anim.current_animation != "Sitzen" or b.sitzt.is_empty(): bleibt = false
	pruefe(nah < HAND_NAH and erst - nah > HAND_WEG, "der Krug vom Tisch kommt an den Kopf: %.2f m (auf dem Tisch %.2f m)" % [nah, erst])
	pruefe(not becher_da and krug.visible, "es bleibt bei dem einen Krug: kein Becher in der Hand, der Krug ist zu sehen")
	pruefe(bleibt, "er bleibt dabei sitzen (Bewegung Sitzen)")
	await warte(2.5)
	pruefe(b.pause == "Stehen" and b.feuerhaende.pose == "", "danach wieder Ruhe %s, Arme „%s“" % [b.pause, b.feuerhaende.pose])
	pruefe(krug_mitte(krug).distance_to(platz) < KRUG_STEHT and krug.visible, "der Krug steht wieder an seinem Platz: %.3f m daneben" % krug_mitte(krug).distance_to(platz))
	# die Kacheln des Tests passen zu Karte und Daten: FERN und ZWEI außerhalb seines „schaut_kacheln“, NAH innerhalb
	var weit := int(sr.get("schaut_kacheln", Leute.SCHAUT_KACHELN))
	var ab := func(k: Vector2i) -> int: return maxi(absi(k.x - b.kachel.x), absi(k.y - b.kachel.y))
	pruefe(ab.call(FERN) > Leute.SCHAUT_KACHELN and ab.call(ZWEI) == 2 and ab.call(ZWEI) > weit and ab.call(NAH) == 1 and ab.call(NAH) <= weit,
		"Abstände zu Borin auf %s: fern %d, zwei %d, nah %d Kacheln; er schaut ab %d her" % [b.kachel, ab.call(FERN), ab.call(ZWEI), ab.call(NAH), weit])
	# das Kartenblatt zeigt Borin im Gasthaus dort, wo er sitzt (kartenblatt.json „leute“ innen_x, innen_y; kartenreiter.gd)
	for f in JSON.parse_string(FileAccess.get_file_as_string("res://daten/kartenblatt.json")).get("leute", []):
		if String(f["id"]) == "borin":
			pruefe(String(f.get("innen", "")) == "inn" and Vector2i(int(f["innen_x"]), int(f["innen_y"])) == b.kachel, "Kartenblatt: Borin im Gasthaus auf %s wie in der Karte %s" % [Vector2i(int(f["innen_x"]), int(f["innen_y"])), b.kachel])
	# die Fotokachel „leute“ des Werkzeugs raum_ort_fertig_bild.gd (5, 4) ist keine Katzenstelle
	# NAH ist die einzige Kachel, von der man Borin anspricht: dort liegt keine Stelle der Gasthaus-Katze (figuren/katze-info.json)
	var katze: Array = Gasthausleben.lade_daten().get("plaetze", [])
	pruefe(not katze.is_empty() and not katze.any(func(p): return Vector2i(int(p[0]), int(p[1])) in [NAH, FOTO]), "keine Katzenstelle auf der Ansprech-Kachel %s und der Fotokachel %s: %s" % [NAH, FOTO, katze])
	# steht der Held zwei Kacheln entfernt, schaut Borin nicht her und trinkt weiter
	spiel.betrete("inn", ZWEI, "RIGHT")
	await warte(0.5)
	b = borin()
	pruefe(b.kopf_dreher.ziel == Vector3.INF, "Held zwei Kacheln entfernt: er schaut nicht her")
	b.ruhe_bis = 0.05
	await warte(0.2)
	pruefe(b.pause == ruhe and b.feuerhaende.pose == "trinken_sitz", "Held zwei Kacheln entfernt: er trinkt (Ruhe %s, Arme %s)" % [b.pause, b.feuerhaende.pose])
	nah = INF
	t = 0.0
	while t < dauer - 0.3:
		await physics_frame
		t += 1.0 / 60.0
		nah = minf(nah, krug_kopf(b))
	pruefe(nah < HAND_NAH, "Held zwei Kacheln entfernt: der Krug kommt an den Kopf: %.2f m" % nah)
	# steht der Held neben ihm, schaut Borin her und trinkt nicht
	spiel.betrete("inn", NAH, "RIGHT")
	await warte(0.5)
	b = borin()
	b.ruhe_bis = 0.05
	await warte(1.0)
	pruefe(b.pause == "Stehen" and b.feuerhaende.pose == "", "Held daneben: er trinkt nicht (Ruhe %s)" % b.pause)
	krug = root.find_child("Klein_Krug_borin", true, false) as MeshInstance3D
	pruefe(krug != null and krug_mitte(krug).distance_to(platz) < KRUG_STEHT, "Held daneben: der Krug steht auf dem Tisch")
	pruefe(b.kopf_dreher.ziel != Vector3.INF, "Held daneben: er schaut her")
	pruefe(spiel.person_vorn()[0] == b, "Held daneben mit Blick zu ihm: Borin ist ansprechbar")
	_ende()
