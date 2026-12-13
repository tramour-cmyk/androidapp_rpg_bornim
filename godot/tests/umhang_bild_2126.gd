extends SceneTree
# 2126: Prüfbild Umhang in der Spielkamera (Handy 540x1170, Spielshader, Tusche, Schatten wie im Spiel), je Aufruf ein Bild
# (aus tests/umhang_bild_1570.gd von claude/dana-1570-umhang, erweitert um Volk, Statur, Bewegung und alt gegen neu):
#   welt_ruecken: Held (Volk, Herkunft, M/W, Statur) mit Umhang geht im Dorf ohne Waffe, Rücken zur Spielkamera (nah)
#   welt_seite:   ebenso, die Seite --seite=l|r zur Spielkamera
#   kampf:        Held im Probekampf mit Handaxt und Schild, Rücken zur Kampfkamera, Bewegung --bewegung (Hieb)
# --alt: Umhang wie main (UmhangHang.aus). Zeit in der Bewegung: das Bild von 12, in dem die Hand der Seite am weitesten hinten
# (Welt) oder am höchsten (Kampf) steht; alt und neu gleich. Größe wahr: gleiche Kamera für jedes Volk (R46).
# Stelle: --stelle=arm_l|arm_r (Unterarm der Seite) oder Höhe in m auf der Körpermitte; Ausgabe STELLE2126 x y und RAHMEN2126
# (Fuß x y, Bildpunkte je Meter); Markieren und Zusammensetzen macht tools/pruef348/umhang_2126_lauf.sh.
# Aufruf: PROBE=2126 bash tools/pruef348/umhang_2126_lauf.sh (ein Lauf, alle Bilder)
const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")

var fall := "welt_ruecken"
var aus := ""
var volk := "Mensch"
var herkunft := "Wachsoldat"
var g := "m"
var statur := "normal"
var stelle := "1.2"
var seite := "r"
var bewegung := ""
var alt := false
var dreh := 0.0                       # Tango 13.12.: Grad zusätzlich (90: linke Seite zur Kamera)
var anteil := -1.0                    # Tango 13.12.: Zeitpunkt als Anteil der Bewegung statt höchster Hand

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fall="): fall = a.substr(7)
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--volk="): volk = a.substr(7)
		if a.begins_with("--herkunft="): herkunft = a.substr(11)
		if a.begins_with("--g="): g = a.substr(4)
		if a.begins_with("--statur="): statur = a.substr(9)
		if a.begins_with("--stelle="): stelle = a.substr(9)
		if a.begins_with("--seite="): seite = a.substr(8)
		if a.begins_with("--bewegung="): bewegung = a.substr(11)
		if a.begins_with("--dreh="): dreh = float(a.substr(7))
		if a.begins_with("--anteil="): anteil = float(a.substr(9))
		if a == "--alt": alt = true
	UmhangHang.aus = alt
	(_kampf if fall == "kampf" else _welt).call_deferred()

func _bilder(n: int) -> void:
	for i in n: await process_frame

func _look() -> Dictionary:
	var l := HeldFigur.vorgabe(herkunft, g, HeldFigur.volk_modell(volk))
	l["statur"] = statur
	return l

func _speichern(cam: Camera3D, sk: Skeleton3D, fuss: Vector3) -> void:
	var wo := _arm(sk, stelle.substr(4)) if stelle.begins_with("arm_") else _stelle(sk, float(stelle))
	await RenderingServer.frame_post_draw
	var bild := root.get_texture().get_image()
	bild.save_png(aus)
	# unproject_position rechnet im Ansichtsmaß (1080x2340, stretch canvas_items), das Bild hat Fenstergröße (540x1170)
	var f := Vector2(bild.get_size()) / root.get_visible_rect().size
	var p := cam.unproject_position(wo) * f
	var fu := cam.unproject_position(fuss) * f
	var m := (fu - cam.unproject_position(fuss + Vector3.UP) * f).length()
	var hang := sk.get_node_or_null("UmhangHang")
	print("STELLE2126 %d %d" % [int(p.x), int(p.y)])
	print("RAHMEN2126 %d %d %.1f" % [int(fu.x), int(fu.y), m])
	print("HANG2126 %s %s" % ["alt (wie main)" if alt else "neu", str(hang.weichen()) if hang else "ohne UmhangHang"])
	print("BILD ", aus)
	quit(0)

func _arm(sk: Skeleton3D, s: String) -> Vector3:
	var a := sk.get_bone_global_pose(sk.find_bone("lowerarm_" + s)).origin
	var b := sk.get_bone_global_pose(sk.find_bone("hand_" + s)).origin
	return sk.global_transform * a.lerp(b, 0.6)

# Zeit der Bewegung, in der die Hand der Seite am weitesten hinten (achse 2) oder am höchsten (achse 1) steht
func _zeit(ap: AnimationPlayer, sk: Skeleton3D, bew: String, achse: int, vz: float) -> float:
	var l := ap.get_animation(bew).length
	var b := sk.find_bone("hand_" + seite)
	var best := 0.0; var wert := -INF
	ap.play(bew, 0.0)
	for i in 12:
		ap.seek(l * i / 12.0, true)
		var w: float = sk.get_bone_global_pose(b).origin[achse] * vz
		if w > wert: wert = w; best = l * i / 12.0
	ap.seek(best, true)
	ap.pause()
	var hang := sk.get_node_or_null("UmhangHang")
	if hang: hang._setze()
	return best

# Stelle in Höhe h (Skelettraum) auf der Körpermitte: Becken, Rücken, Hals, Kopf
func _stelle(sk: Skeleton3D, h: float) -> Vector3:
	var kette := []
	for n in ["pelvis", "spine_02", "spine_03", "neck_01", "head"]:
		if sk.find_bone(n) >= 0: kette.append(sk.get_bone_global_pose(sk.find_bone(n)).origin)
	var p: Vector3 = kette[0]
	if h <= p.y: p = Vector3(p.x, h, p.z)
	for i in range(1, kette.size()):
		var a: Vector3 = kette[i - 1]; var b: Vector3 = kette[i]
		if h > a.y and h <= b.y: p = a.lerp(b, (h - a.y) / maxf(b.y - a.y, 1e-4))
		elif h > b.y and i == kette.size() - 1: p = Vector3(b.x, h, b.z)
	return sk.global_transform * p

# ---- Welt: Gehen ----
func _welt() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await _bilder(5)
	spiel.zustand.minuten = 12 * 60
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	var w := BrsHeld.fuer_spiel("Test", volk, herkunft)
	spiel.werte = w
	spiel.zustand.aussehen = _look()
	w.ausruestung.erase("MAIN_HAND")
	w.ausruestung.erase("OFF_HAND")
	w.ausruestung["CLOAK"] = {"base": "cloak"}
	spiel.held_figur_neu("")
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	if spiel.herde:
		spiel.herde.aus = true
		spiel.herde.process_mode = Node.PROCESS_MODE_DISABLED
	var h = spiel.held
	# 1570 (29.11.): freier Platz ohne Hausdach (19,15; dort endete die Klosterschülerin im Bild vom 23.11.)
	h.setze(Vector2i(19, 15), "DOWN")
	spiel.kamera.nah = true
	spiel.kamera.zoom = spiel.kamera.NAH
	spiel.kamera.springe()
	await _bilder(20)
	var cam := root.get_camera_3d()
	var f := -cam.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	# Rücken: Blick wie die Kamera; Seite: rechte Seite (Figur -X) zur Kamera, Blick (-f.z, f.x)
	var d: Vector3 = f if fall == "welt_ruecken" else Vector3(-f.z, 0.0, f.x) * (1.0 if seite == "r" else -1.0)
	h.rotation.y = atan2(d.x, d.z)
	spiel.kamera.springe()
	await _bilder(30)
	h.process_mode = Node.PROCESS_MODE_DISABLED
	var ap := Gebiet.finde(h, "AnimationPlayer") as AnimationPlayer
	var sk := Gebiet.finde(h, "Skeleton3D") as Skeleton3D
	var bew := bewegung if bewegung != "" else "Gehen"
	var t := _zeit(ap, sk, bew, 2, -1.0)
	await _bilder(3)
	print("WELT2126 %s %s %s %s %s Bewegung %s bei %.2f s, Umhang %s" % [volk, herkunft, g, statur, fall, bew, t, w.ausruestung.has("CLOAK")])
	await _speichern(cam, sk, h.global_position)

# ---- Kampf ----
func _kampf() -> void:
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	p.ohne_soeldner = true
	root.add_child(p)
	await process_frame
	var blatt: Dictionary = p.tables.probe["FIGHTER"].hero.hero
	var main: Dictionary = (blatt["main"] as Dictionary).duplicate()
	main["id"] = "handaxe"
	blatt["main"] = main
	# 1570 (30.11.): Herkunft und Geschlecht wie umhang_1570 Kampf (Tracht ganz, dazu der Umhang)
	blatt["herkunft"] = herkunft
	blatt["look"] = _look()
	blatt["race"] = HeldFigur.volk_modell(volk)
	var kl := BrsHeld.fuer_spiel("Test", volk, herkunft).ausruestung.duplicate()
	kl["CLOAK"] = {"base": "cloak"}
	blatt["kleid"] = kl
	p._start(7)
	await _bilder(4)
	var kf = p.fight
	if kf.ui != null: kf.ui.visible = false
	var bis := Time.get_ticks_msec() + 15000
	while kf.playing and Time.get_ticks_msec() < bis:
		await process_frame
	kf.playing = true
	# 1570 (29.11.): der Held heißt „hero“ (probe.gd _start); die erste Nicht-Monster-Figur war im Bild main 18:13 die Begleiterin mit Stab
	var fg = kf.figures.get("hero")
	for id in kf.figures:
		var f = kf.figures[id]
		f.set_process(false)
		if f != fg: f.visible = false
	var sk := Gebiet.finde(fg, "Skeleton3D") as Skeleton3D
	var mitte: Vector3 = kf._ground(0, 0)
	var cam: Camera3D = kf.cam
	var vorn: Vector3 = cam.global_position - mitte
	vorn.y = 0.0
	vorn = vorn.normalized()
	fg.position = mitte
	fg.rotation = Vector3(0, atan2(vorn.x, vorn.z) + PI + deg_to_rad(dreh), 0)   # Rücken zur Kamera (dazu --dreh)
	var halt := bewegung if bewegung != "" and fg.anim.has_animation(bewegung) else "SS_IdleCombat"
	if bewegung == "?": print("BEW2126 ", ",".join(Array(fg.anim.get_animation_list()).filter(func(x): return not String(x).contains("/") or true)))
	var t := _zeit(fg.anim, sk, halt, 1, 1.0)
	if anteil >= 0.0: t = anteil * fg.anim.get_animation(halt).length
	await process_frame
	var vs: Vector2 = root.get_visible_rect().size
	var fuss := cam.unproject_position(mitte)
	var kopf := cam.unproject_position(mitte + Vector3(0, 1.85, 0))   # gleiche Kamera für jedes Volk: Größe wahr (R46)
	var z := clampf(vs.y * 0.40 / maxf(fuss.y - kopf.y, 1.0), 1.0, 6.0)
	var c := Vector2(fuss.x, (fuss.y + kopf.y) * 0.5 + (fuss.y - kopf.y) * 0.05)
	var per: float = kf.base_size / vs.y
	cam.size = kf.base_size / z
	cam.frustum_offset = Vector2(kf.base_off.x + (c.x - vs.x / 2.0) * per, kf.base_off.y - (c.y - vs.y / 2.0) * per)
	kf.base_size = cam.size
	kf.base_off = cam.frustum_offset
	if not Signatur.wache(kf, self, "Bild 2126"):
		return
	await _bilder(10)
	# 1570 (29.11., Bild main 18:13: Bedienung sichtbar, Ausschnitt nicht vergrößert): Bedienung ganz aus, Ausschnitt nach dem Warten neu
	for n in kf.find_children("*", "CanvasLayer", true, false): n.visible = false
	if kf.ui != null: kf.ui.visible = false
	cam.size = kf.base_size
	cam.frustum_offset = kf.base_off
	await _bilder(2)
	fg.anim.seek(t, true)
	var hang := sk.get_node_or_null("UmhangHang")
	if hang: hang._setze()
	await _bilder(2)
	print("KAMPF2126 %s %s %s %s Haltung %s bei %.2f s, Waffe %s, Herkunft %s" % [volk, herkunft, g, statur, halt, fg.anim.current_animation_position, fg._waffe_id(), fg._herkunft()])
	await _speichern(cam, sk, mitte)
