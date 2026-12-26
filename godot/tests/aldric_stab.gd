extends SceneTree
# Aldrics Stab (Fund Rostock 26.12.; Chef 26.10., 11:19 „da bleiben wir bei A“: der lange Stab bleibt): die Übergabe an HeldFigur.baue
# trug nur den Namen, _modell nimmt nur ein Ding mit „base“; die Hand blieb leer, ohne Meldung. Geprüft im Spiel, ohne Bild: wer in
# leute.json „traegt“ hat, hält das Ding; bei Aldric liegt der Schaft in der Faust und steht auf dem Boden, im Stehen, im Gehen und
# wenn er ruft (Zeichen „!“, dann hebt er die freie Hand). Gemessen nach allen Knochenstellern (skeleton_updated). Nur mit gebauten
# Leuten (Bauserver).
# Aufruf: im Ordner godot mit -s res://tests/aldric_stab.gd -> „ALDRICSTAB n Fehler“
const WER := "aldric"
const HELD := Vector2i(7, 5)
const FAUST := 0.03        # m: so weit darf die Faust höchstens neben dem Schaft liegen
const BODEN := 0.03        # m: so weit darf der Fuß des Stabs im Stehen höchstens über oder unter dem Boden sein
const HOCH := 0.10         # m: so weit darf die rufende Hand höchstens unter der Kopfmitte liegen

var fehler := 0
var spiel
var r: Leute = null
var sk: Skeleton3D
var t: Tragen = null
var faust_weg := 0.0       # m, größter Abstand Faust zu Schaft seit _neu
var boden_weg := 0.0       # m, größter Abstand Stabfuß zu Boden seit _neu
var links_tief := 0.0      # m, linke Hand unter der Kopfmitte, letztes Bild

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	print(("gut " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _ende() -> void:
	print("ALDRICSTAB %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _neu() -> void:
	faust_weg = 0.0; boden_weg = 0.0

func _miss() -> void:
	var G := sk.global_transform
	var faust := G * (sk.get_bone_global_pose(sk.find_bone("hand_r")) * t.griff)
	var s := t.waffe.global_transform
	var y := s.basis.y.normalized()
	faust_weg = maxf(faust_weg, (faust - s.origin).cross(y).length())
	boden_weg = maxf(boden_weg, absf((s.origin - y * t.unten * t.mass()).y - r.global_position.y))
	links_tief = ((G * sk.get_bone_global_pose(sk.find_bone("Head"))).origin - (G * sk.get_bone_global_pose(sk.find_bone("hand_l"))).origin).y

func _lauf() -> void:
	if HeldFigur.person_modell(WER) == "":
		print("ohne gebaute Leute: nur auf dem Bauserver")
		_ende(); return
	# jede Person mit „traegt“ hält ihr Ding
	HeldFigur.person_daten(WER)
	var mit := 0
	for id in HeldFigur.leute_liste:
		var d = HeldFigur.leute_liste[id]
		if not d is Dictionary or String(d.get("traegt", "")) == "" or HeldFigur.person_modell(id) == "": continue
		mit += 1
		var m := HeldFigur.person(id, [])
		pruefe(m != null and m.find_child("Getragen", true, false) != null, "%s hält „%s“" % [id, d["traegt"]])
		if m: m.free()
	pruefe(mit > 0, "Personen mit „traegt“ in leute.json: %d" % mit)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("elder", HELD, "UP")
	for i in 30: await physics_frame
	for i in 40:   # solange jemand spricht, ruft niemand (spiel.gd rufe_neu)
		if not spiel.ui.spricht(): break
		spiel.ui.naechste()
		await physics_frame
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == WER: r = l
	pruefe(r != null, "%s ist da" % WER)
	if r == null: _ende(); return
	sk = Gebiet.finde(r.modell, "Skeleton3D")
	for c in sk.get_children():
		if c is Tragen: t = c
	pruefe(t != null and t.art == "stab" and t.waffe != null, "im Haus trägt er den Stab als Wanderstab")
	if t == null or t.waffe == null: _ende(); return
	sk.skeleton_updated.connect(_miss)
	await _ruft(false, 60)
	_neu()
	await _ruft(false, 90)
	pruefe(faust_weg < FAUST, "Stehen: Faust höchstens %.3f m neben dem Schaft" % faust_weg)
	pruefe(boden_weg < BODEN, "Stehen: Stabfuß höchstens %.3f m neben dem Boden" % boden_weg)
	await _ruft(true, 60)
	_neu()
	await _ruft(true, 60)
	pruefe(r.ruf_zeichen != null and r.ruf_zeichen.visible, "Rufen: das Zeichen steht")
	pruefe(faust_weg < FAUST, "Rufen: Faust höchstens %.3f m neben dem Schaft" % faust_weg)
	pruefe(links_tief < HOCH, "Rufen: die freie Hand ist gehoben, %.2f m unter der Kopfmitte" % links_tief)
	await _ruft(false, 90)
	_neu()
	r.anim.play(r.geh_anim)
	r.set_process(false)
	for i in 120: await physics_frame
	pruefe(String(r.anim.current_animation).begins_with("Gehen"), "Gehen: „%s“ läuft" % r.anim.current_animation)
	pruefe(faust_weg < FAUST, "Gehen: Faust höchstens %.3f m neben dem Schaft" % faust_weg)
	_ende()

func _ruft(an: bool, bilder: int) -> void:
	for i in bilder:
		spiel.rufe[WER] = Time.get_ticks_msec() if an else -1
		await physics_frame
