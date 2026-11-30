extends SceneTree
# 1570: Prüfbild Umhang in der Spielkamera (Handy 540x1170, Spielshader, Tusche, Schatten wie im Spiel), je Aufruf ein Bild:
#   stehen_ruecken: Held (Herkunft, M/W) mit Umhang steht im Dorf ohne Waffe, Rücken zur Spielkamera (nah)
#   stehen_seite:   ebenso, rechte Seite zur Spielkamera
#   kampf:          Held im Probekampf mit Handaxt und Schild, Rücken zur Kampfkamera, Kampfhaltung (SS_IdleCombat)
# Stelle (30.11., Auftrag 1570 A): Höhe in m (Skelettraum wie umhang_1570) des Falls mit dem größten Durchstechen; das Skript legt sie
# auf die Körpermitte (Becken bis Kopf) und gibt sie als Bildpunkt aus (STELLE1570 <fall> x y); Markieren und Zusammensetzen macht der Aufrufer.
# Aufruf: PROBE=1570 xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 540x1170 --fixed-fps 30
#   -s res://tests/umhang_bild_1570.gd -- --fall=stehen_ruecken|stehen_seite|kampf --herkunft=Wachsoldat --g=m|w --stelle_h=1.4 --aus=<datei.png>
const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")

var fall := "stehen_ruecken"
var aus := ""
var herkunft := "Wachsoldat"
var g := "m"
var stelle_h := 1.4
var bewegung := ""     # Kampf: Bewegung des Falls mit dem größten Durchstechen (umhang_1570), sonst Kampfhaltung
var zeit := 0.0        # Kampf: Zeitpunkt in der Bewegung (s), Bild mit dem größten Durchstechen

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fall="): fall = a.substr(7)
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--herkunft="): herkunft = a.substr(11)
		if a.begins_with("--g="): g = a.substr(4)
		if a.begins_with("--stelle_h="): stelle_h = float(a.substr(11))
		if a.begins_with("--bewegung="): bewegung = a.substr(11)
		if a.begins_with("--zeit="): zeit = float(a.substr(7))
	(_kampf if fall == "kampf" else _welt).call_deferred()

func _bilder(n: int) -> void:
	for i in n: await process_frame

func _speichern(stelle: Vector2) -> void:
	await RenderingServer.frame_post_draw
	var bild := root.get_texture().get_image()
	bild.save_png(aus)
	# 1570 (29.11.): unproject_position rechnet im Ansichtsmaß (1080x2340, stretch canvas_items), das Bild hat Fenstergröße (540x1170)
	stelle *= Vector2(bild.get_size()) / root.get_visible_rect().size
	print("STELLE1570 %s %d %d" % [fall, int(stelle.x), int(stelle.y)])
	print("BILD ", aus)
	quit(0)

func _knochen(sk: Skeleton3D, n: String) -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n)).origin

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

# ---- Welt: Stehen ----
func _welt() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await _bilder(5)
	spiel.zustand.minuten = 12 * 60
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	var w := BrsHeld.fuer_spiel("Test", "Mensch", herkunft)
	spiel.werte = w
	spiel.zustand.aussehen = HeldFigur.vorgabe(herkunft, g)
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
	var d: Vector3 = f if fall == "stehen_ruecken" else Vector3(-f.z, 0.0, f.x)
	h.rotation.y = atan2(d.x, d.z)
	spiel.kamera.springe()
	await _bilder(30)
	var ap := Gebiet.finde(h, "AnimationPlayer") as AnimationPlayer
	var bew: String = String(ap.current_animation) if ap else "?"
	# 1570 (Sokrates 30.11., 02:19 „Stehbild aus echtem Stehen“): Standbewegung am Anfang, nicht mitten in der Gewichtsverlagerung
	if ap and ap.current_animation != "":
		ap.seek(0.0, true)
		ap.pause()
	h.process_mode = Node.PROCESS_MODE_DISABLED
	await _bilder(2)
	var sk := Gebiet.finde(h, "Skeleton3D") as Skeleton3D
	print("WELT1570 %s %s %s Bewegung %s bei 0,0 s, Umhang %s" % [herkunft, g, fall, bew, w.ausruestung.has("CLOAK")])
	await _speichern(cam.unproject_position(_stelle(sk, stelle_h)))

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
	blatt["look"] = HeldFigur.vorgabe(herkunft, g)
	var kl := BrsHeld.fuer_spiel("Test", "Mensch", herkunft).ausruestung.duplicate()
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
	fg.rotation = Vector3(0, atan2(vorn.x, vorn.z) + PI, 0)   # Rücken zur Kamera
	var halt := "SS_IdleCombat" if fg.anim.has_animation("SS_IdleCombat") else "Kampfstehen"
	# 1570 (Sokrates 30.11., 02:19): Haltung des Falls mit dem größten Durchstechen (Hieb, Abwehr …) zu dessen Zeitpunkt
	if bewegung != "" and fg.anim.has_animation(bewegung): halt = bewegung
	fg.anim.play(halt, 0.0)
	fg.anim.seek(zeit if halt == bewegung else 0.0, true)
	fg.anim.pause()
	await process_frame
	var vs: Vector2 = root.get_visible_rect().size
	var fuss := cam.unproject_position(mitte)
	var kopf := cam.unproject_position(mitte + Vector3(0, 1.85 * fg.scale.y, 0))
	var z := clampf(vs.y * 0.40 / maxf(fuss.y - kopf.y, 1.0), 1.0, 6.0)
	var c := Vector2(fuss.x, (fuss.y + kopf.y) * 0.5 + (fuss.y - kopf.y) * 0.05)
	var per: float = kf.base_size / vs.y
	cam.size = kf.base_size / z
	cam.frustum_offset = Vector2(kf.base_off.x + (c.x - vs.x / 2.0) * per, kf.base_off.y - (c.y - vs.y / 2.0) * per)
	kf.base_size = cam.size
	kf.base_off = cam.frustum_offset
	if not Signatur.wache(kf, self, "Bild 1570"):
		return
	await _bilder(10)
	# 1570 (29.11., Bild main 18:13: Bedienung sichtbar, Ausschnitt nicht vergrößert): Bedienung ganz aus, Ausschnitt nach dem Warten neu
	for n in kf.find_children("*", "CanvasLayer", true, false): n.visible = false
	if kf.ui != null: kf.ui.visible = false
	cam.size = kf.base_size
	cam.frustum_offset = kf.base_off
	await _bilder(2)
	print("KAMPF1570 %s %s Haltung %s bei %.3f s, Waffe %s, Herkunft %s" % [herkunft, g, halt, fg.anim.current_animation_position, fg._waffe_id(), fg._herkunft()])
	await _speichern(cam.unproject_position(_stelle(sk, stelle_h)))
