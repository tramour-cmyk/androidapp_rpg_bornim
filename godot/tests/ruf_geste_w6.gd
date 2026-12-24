extends SceneTree
# W6 Leute machen auf sich aufmerksam, Geste (alt MapFolk.kt:216-229 „Geste bei Neuem“, Normalfall Hand): ohne Bild. Solange über
# jemandem das Zeichen „!“ steht (spiel.gd rufe_neu, leute.gd rufe), hebt er die rechte Hand neben den Kopf (feuerhaende.gd
# „ruf_hand“, Werte daten/ruhe.json arme); ist das Zeichen weg, sinkt sie. Gemessen an der Hand nach den Armposen
# (Skeleton3D.skeleton_updated). Nur mit gebauten Leuten (Bauserver).
# Aufruf: im Ordner godot mit -s res://tests/ruf_geste_w6.gd -> „RUFGESTEW6 n Fehler“
const HELD := Vector2i(2, 4)
const WER := "rowena"
const OBEN := 0.10        # m: so weit darf die gehobene Hand höchstens unter der Kopfmitte liegen
const UNTEN := 0.30       # m: so weit liegt die ruhende Hand mindestens unter der Kopfmitte
const SEITE := 0.15       # m: so weit steht die gehobene Hand mindestens neben dem Kopf (nicht vor dem Gesicht)

var fehler := 0
var spiel
var sk: Skeleton3D
var hand := Vector3.ZERO
var kopf := Vector3.ZERO

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	print(("gut " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _ende() -> void:
	print("RUFGESTEW6 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _merke() -> void:
	hand = sk.get_bone_global_pose(sk.find_bone("hand_r")).origin
	kopf = sk.get_bone_global_pose(sk.find_bone("Head")).origin

func _ruft(r: Leute, an: bool, bilder: int) -> void:
	for i in bilder:
		spiel.rufe[WER] = Time.get_ticks_msec() if an else -1
		await physics_frame

func _lauf() -> void:
	if HeldFigur.person_modell(WER) == "":
		print("ohne gebaute Leute: nur auf dem Bauserver")
		_ende(); return
	var arme: Dictionary = Leute.ruhe_daten().get("arme", {})
	pruefe(arme.has("ruf_hoch_m") and arme.has("ruf_quer_m") and arme.get("blende_s_je", {}).has("ruf_hand"), "ruhe.json: Werte der Geste stehen in den Daten")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("inn", HELD, "UP")
	for i in 30: await physics_frame
	for i in 40:   # der Text beim Betreten: solange jemand spricht, ruft niemand (spiel.gd rufe_neu)
		if not spiel.ui.spricht(): break
		spiel.ui.naechste()
		await physics_frame
	pruefe(not spiel.ui.spricht(), "kein Text offen")
	var r: Leute = null
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == WER: r = l
	pruefe(r != null and r.feuerhaende != null, "%s ist da" % WER)
	if r == null or r.feuerhaende == null: _ende(); return
	sk = Gebiet.finde(r.modell, "Skeleton3D")
	sk.skeleton_updated.connect(_merke)
	var m := sk.global_transform.basis.get_scale().y
	await _ruft(r, false, 60)
	pruefe(r.ruf_zeichen == null or not r.ruf_zeichen.visible, "ohne Neues: kein Zeichen")
	pruefe((kopf.y - hand.y) * m > UNTEN, "ohne Neues: die Hand ruht %.2f m unter dem Kopf" % ((kopf.y - hand.y) * m))
	await _ruft(r, true, 60)
	pruefe(r.ruf_zeichen != null and r.ruf_zeichen.visible, "mit Neuem: das Zeichen steht")
	pruefe(r.feuerhaende.pose == "ruf_hand", "mit Neuem: Arme „%s“" % r.feuerhaende.pose)
	pruefe((kopf.y - hand.y) * m < OBEN, "mit Neuem: die Hand ist gehoben, %.2f m unter der Kopfmitte" % ((kopf.y - hand.y) * m))
	var seit := Vector2(hand.x - kopf.x, hand.z - kopf.z).length() * m
	pruefe(r.feuerhaende.pose == "ruf_hand" and seit > SEITE, "die gehobene Hand steht neben dem Kopf: %.2f m" % seit)
	await _ruft(r, false, 90)
	pruefe(r.feuerhaende.pose != "ruf_hand" and (kopf.y - hand.y) * m > UNTEN, "Zeichen weg: die Hand sinkt wieder, %.2f m unter dem Kopf" % ((kopf.y - hand.y) * m))
	_ende()
