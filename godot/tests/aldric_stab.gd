extends SceneTree
# Aldrics Stab (Fund Rostock 26.12.; Chef 26.10., 11:19 „da bleiben wir bei A“: der lange Stab bleibt): die Übergabe an HeldFigur.baue
# trug nur den Namen, _modell nimmt nur ein Ding mit „base“; die Hand blieb leer, ohne Meldung. Geprüft im Spiel, ohne Bild: wer in
# leute.json „traegt“ hat, hält das Ding; bei Aldric liegt der Schaft in der Faust und steht auf dem Boden, im Stehen, im Gehen und
# wenn er ruft (Zeichen „!“, dann hebt er die freie Hand). Gemessen nach allen Knochenstellern (skeleton_updated). Nur mit gebauten
# Leuten (Bauserver). K1-076 (Chef 31.12., 19:52: „Ja, Jorin bekommt seinen Speer“): dazu Jorin am Schlagbaum, Speer etwa 2 m, Hand am
# Schaft, Ende am Boden, nichts im Körper; im Wenden und Gehen schleift er nicht. Ohne Kaufmodelle überspringt nur der Kerntest.
# Aufruf: im Ordner godot mit --fixed-fps 60 -s res://tests/aldric_stab.gd -> „ALDRICSTAB n Fehler“
const WER := "aldric"
const HELD := Vector2i(7, 5)
const FAUST := 0.03        # m: so weit darf die Faust höchstens neben dem Schaft liegen
const BODEN := 0.03        # m: so weit darf der Fuß des Stabs im Stehen höchstens über oder unter dem Boden sein
const WACHE := "jorin"
const WACHE_BODEN := 0.01  # m: Speerende im Stehen (Auftrag K1-076)
const LANG := Vector2(1.9, 2.1)   # m: „Speer überall etwa 2 m“ (Chef 13.10.)
const LEIB := 0.05         # m: so nah darf die Haut (außer Hand und Unterarm) der Schaftachse höchstens kommen
const HAND_UM := 0.2       # m: um die Faust zählt die Haut nicht
const AM_BODEN := 0.005  # m: darunter gilt das Ende als am Boden
const SCHLEIF := 0.01      # m je Bild: so weit darf das Ende wandern, solange es am Boden ist
const HOCH := 0.10         # m: so weit darf die rufende Hand höchstens unter der Kopfmitte liegen

var fehler := 0
var spiel
var r: Leute = null
var sk: Skeleton3D
var t: Tragen = null
var faust_weg := 0.0       # m, größter Abstand Faust zu Schaft seit _neu
var boden_weg := 0.0       # m, größter Abstand Stabfuß zu Boden seit _neu
var ende := Vector3.INF    # Welt, Speerende im letzten Bild
var schleif := 0.0         # m, größte Wanderung am Boden je Bild seit _neu
var tief := 0.0            # m, tiefste Stelle des Endes unter dem Boden seit _neu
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
	faust_weg = 0.0; boden_weg = 0.0; schleif = 0.0; tief = 0.0; ende = Vector3.INF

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
		if OS.get_environment("KERNTEST") == "1":
			print("ALDRICSTAB übersprungen (KERNTEST=1, ohne Kaufmodelle)"); quit(0); return
		pruefe(false, "gebaute Leute fehlen"); _ende(); return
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
	sk.skeleton_updated.disconnect(_miss)
	await _wache()
	_ende()

# K1-076: Jorins Speer. Gemessen an den Ecken des Modells in der Welt, nicht an den Zahlen von tragen.gd
func _miss_wache() -> void:
	var s := t.waffe.global_transform
	var b := _schaft()
	var faust := sk.global_transform * (sk.get_bone_global_pose(sk.find_bone("hand_r")) * t.griff)
	faust_weg = maxf(faust_weg, (faust - s.origin).cross(s.basis.y.normalized()).length())
	var h: float = b[0].y - r.global_position.y
	boden_weg = maxf(boden_weg, absf(h))
	tief = maxf(tief, -h)
	if h < AM_BODEN and ende.y - r.global_position.y < AM_BODEN: schleif = maxf(schleif, Vector2(b[0].x - ende.x, b[0].z - ende.z).length())
	ende = b[0]

# Ende und Spitze des Speers in der Welt
func _schaft() -> Array:
	var u := INF; var o := -INF
	for mi in t.waffe.find_children("*", "MeshInstance3D", true, false):
		var k: AABB = (mi as MeshInstance3D).get_aabb()
		u = minf(u, k.position.y); o = maxf(o, k.end.y)
	return [t.waffe.global_transform * Vector3(0, u, 0), t.waffe.global_transform * Vector3(0, o, 0)]

# kleinster Abstand der Haut und Kleidung zur Achse des Speers, ohne die Hand
func _leib() -> float:
	t.merken = true
	await sk.skeleton_updated
	var b := _schaft()
	var M := r.modell.global_transform
	var nah := INF
	for p in HeldFigur.haut_punkte(r.modell, sk, true, null, t.posen, INF):
		var q := M * p
		if q.distance_to(t.faust_welt) < HAND_UM: continue
		nah = minf(nah, q.distance_to(Geometry3D.get_closest_point_to_segment(q, b[0], b[1])))
	t.merken = false
	return nah

func _wache() -> void:
	spiel.betrete("village", Vector2i(17, 7), "UP")
	for i in 30: await physics_frame
	r = null; t = null
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == WACHE: r = l
	pruefe(r != null, "%s ist da" % WACHE)
	if r == null: return
	sk = Gebiet.finde(r.modell, "Skeleton3D")
	for c in sk.get_children():
		if c is Tragen: t = c
	pruefe(t != null and t.art == "stab" and t.waffe != null, "Wache: der Speer steht neben ihm wie ein Wanderstab")
	if t == null or t.waffe == null: return
	print("     Wache auf %s, sichtbar %s, drinnen %s" % [r.kachel, r.visible, r.drinnen])
	r.set_process(false)
	r.anim.play("Stehen")
	for i in 60: await physics_frame
	sk.skeleton_updated.connect(_miss_wache)
	_neu()
	for i in 120: await physics_frame
	var b := _schaft()
	var lang: float = b[0].distance_to(b[1])
	var kopf := (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head"))).origin.y
	pruefe(lang > LANG.x and lang < LANG.y, "Wache: Speer %.2f m lang" % lang)
	pruefe(b[1].y > kopf, "Wache: Spitze %.2f m über der Kopfmitte" % (b[1].y - kopf))
	pruefe(faust_weg < FAUST, "Wache, Stehen: Faust höchstens %.3f m neben dem Schaft" % faust_weg)
	pruefe(boden_weg < WACHE_BODEN, "Wache, Stehen: Speerende höchstens %.3f m neben dem Boden" % boden_weg)
	pruefe(schleif < SCHLEIF, "Wache, Stehen: Speerende wandert höchstens %.4f m je Bild" % schleif)
	var nah := await _leib()
	pruefe(nah > LEIB, "Wache, Stehen: Körper mindestens %.3f m neben dem Schaft" % nah)
	for seite in [PI / 2, -PI / 2, PI]:
		_neu()
		nah = INF
		var vorher := r.rotation.y
		r.blick = r.rotation.y + seite
		for i in 150:
			await process_frame
			r.drehe_stehend(r.get_process_delta_time(), Leute.DREH_ZU)
			if i % 30 == 15: nah = minf(nah, await _leib())
		var weg := rad_to_deg(absf(angle_difference(vorher, r.rotation.y)))
		pruefe(weg > 45.0, "Wache, Wenden: dreht %.0f Grad" % weg)
		pruefe(faust_weg < FAUST, "Wache, Wenden: Faust höchstens %.3f m neben dem Schaft" % faust_weg)
		pruefe(tief < WACHE_BODEN and schleif < SCHLEIF, "Wache, Wenden: Ende höchstens %.3f m im Boden, schleift höchstens %.4f m je Bild" % [tief, schleif])
		pruefe(nah > LEIB, "Wache, Wenden: Körper mindestens %.3f m neben dem Schaft" % nah)
	_neu()
	nah = INF
	r.anim.play(r.geh_anim)
	for i in 150:
		await process_frame
		r.position += r.global_basis.z.normalized() * r.gang * r.get_process_delta_time()
		if i % 15 == 7: nah = minf(nah, await _leib())
	pruefe(String(r.anim.current_animation) == "Gehen", "Wache, Gehen: „%s“ läuft" % r.anim.current_animation)
	pruefe(faust_weg < FAUST, "Wache, Gehen: Faust höchstens %.3f m neben dem Schaft" % faust_weg)
	pruefe(tief < WACHE_BODEN and schleif < SCHLEIF, "Wache, Gehen: Ende höchstens %.3f m im Boden, schleift höchstens %.4f m je Bild" % [tief, schleif])
	pruefe(nah > LEIB, "Wache, Gehen: Körper mindestens %.3f m neben dem Schaft" % nah)

func _ruft(an: bool, bilder: int) -> void:
	for i in bilder:
		spiel.rufe[WER] = Time.get_ticks_msec() if an else -1
		await physics_frame
