extends SceneTree
# 4.4.2 Bild je Figur (Chef 10.12., 11:58 „so ein kleines Bild vom Monster oder auch von NPCs“; 15:00 „Ja zu 2“): Leute und
# Dorftiere wie im Spiel (spiel.tscn, Spielshader, Tageslicht 12 Uhr), Spielkamera nah, Held ausgeblendet, Ausschnitt um die Figur.
# Monster fotografiert kampf/probe.tscn (NUR, NAH). Nur am Rechner mit Kaufmodellen, im Ordner godot:
#   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1080x2340x24" ~/godot/godot --rendering-driver vulkan
#     --rendering-method mobile --path . --resolution 1080x2340 -s res://tests/figurenbilder_442.gd -- --aus=<ordner> [--nur=pim,huhn]
var aus := "/tmp"
var nur: PackedStringArray = []
var zuerst := {}     # --ort=lyra:temple: diesen Ort zuerst (Chef 11.12., 09:26: Lyra im Tempel neben Osric)
var flaggen: PackedStringArray = []
var platz_von := {}     # --platz=borin:3:2: Figur fuers Bild auf diese Kachel stellen (Sokrates 11.12.: Borin ans Feuer)
var blick := {}     # --blick=borin:40:0,liska:0:15: Kamera um die Figur drehen und von oben neigen (Grad), am Vordergrund vorbei
var auge := false     # --auge: Leute auf Augenhoehe (Chef 11.12., 09:26), sonst Spielkamera schraeg von oben
var spiel: Node
const TIERHOEHE := {"huhn": 0.6, "kaninchen": 0.5, "ziege": 1.4, "hund": 0.7}     # m, nur fuer den Bildausschnitt

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--nur="): nur = a.substr(6).split(",")
		if a == "--auge": auge = true
		if a.begins_with("--blick="):
			for z in a.substr(8).split(","): blick[z.get_slice(":", 0)] = Vector2(float(z.get_slice(":", 1)), float(z.get_slice(":", 2)))
		if a.begins_with("--platz="):
			for z in a.substr(8).split(","): platz_von[z.get_slice(":", 0)] = Vector2i(int(z.get_slice(":", 1)), int(z.get_slice(":", 2)))
		if a.begins_with("--flagge="): flaggen = a.substr(9).split(",")     # Stand der Geschichte, z. B. lyra_rescued (Lyra im Tempel)
		if a.begins_with("--ort="):
			for z in a.substr(6).split(","): zuerst[z.get_slice(":", 0)] = z.get_slice(":", 1)
	_lauf.call_deferred()

func _warte(s: float) -> void:
	await create_timer(s).timeout

func _ui_aus() -> void:
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false

func _nah(k: Kamera) -> void:
	k.nah = true
	k.zoom = Kamera.NAH
	k.size = Kamera.NAH
	k.springe()

## Figur festhalten, der Kamera zuwenden, Ausschnitt um sie speichern
func _knips(wer: Node3D, name: String, hoehe: float) -> void:
	var held: Node3D = spiel.held
	# Kamera folgt dem Helden: er steht unsichtbar auf der Kachel der Figur. In der Hoehle gibt nur seine Fackel Licht (Signatur:
	# nie ohne Quelle aufhellen): dort steht er sichtbar daneben
	var hoehle: bool = spiel.licht.hoehle
	if name in platz_von:
		wer.kachel = platz_von[name]
		wer.position = spiel.karte.kachel_pos(wer.kachel)
	var platz: Vector2i = wer.kachel
	if hoehle:
		# Sokrates 11.12.: eine Kachel neben ihr ueberstrahlt die Fackel Lyras Gewand; auf Augenhoehe steht der Held zwei Kacheln weg
		var nb: Array = [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(1, 1), Vector2i(-1, 1)]
		if auge: nb = [Vector2i(-2, 1), Vector2i(2, 1), Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, 2)] + nb
		for d in nb:
			if platz == wer.kachel and spiel.karte.begehbar(wer.kachel + d): platz = wer.kachel + d
	held.setze(platz, "UP")
	if hoehle: held.fackel_neu(true, false, true)     # Sokrates 11.12.: Lyra war fast schwarz; Fackel in der Hand wie beim Spieler mit Fackel
	var k: Kamera = spiel.kamera
	_nah(k)
	await _warte(0.5)
	held.visible = hoehle
	wer.visible = true     # Leute sind ausser Sichtweite des Helden unsichtbar; hier steht er daneben
	wer.set("warte", 999.0)
	wer.set("ziel", Vector2i(-1, -1))
	wer.set_process(false)     # stehen bleiben (Liska ging aus dem Bild)
	wer.set_physics_process(false)
	wer.position = spiel.karte.kachel_pos(wer.kachel)
	var ap = wer.get("anim")
	if ap and ap.has_animation("Stehen"): ap.play("Stehen")
	var r := atan2(k.global_position.x - wer.global_position.x, k.global_position.z - wer.global_position.z)
	wer.set("blick", r)
	wer.rotation.y = r
	await _warte(1.5)
	wer.rotation.y = r
	_nah(k)
	var ak: Camera3D = null
	if auge:     # waagerecht aus der Richtung der Spielkamera, Mitte der Figur
		var w := Vector3(k.global_position.x - wer.global_position.x, 0, k.global_position.z - wer.global_position.z).normalized()
		var bl: Vector2 = blick.get(name, Vector2.ZERO)
		w = w.rotated(Vector3.UP, deg_to_rad(bl.x))
		w = (w * cos(deg_to_rad(bl.y)) + Vector3.UP * sin(deg_to_rad(bl.y))).normalized()
		var m := wer.global_position + Vector3(0, hoehe * 0.5, 0)
		ak = Camera3D.new()
		ak.fov = 30.0
		root.add_child(ak)
		ak.global_position = m + w * hoehe * 3.5
		ak.near = hoehe * 3.5 - 0.8     # was naeher als 0,8 m vor der Figur steht (Baum, Gras), schneidet die Kamera weg
		ak.look_at(m)
		ak.make_current()
		var rk := atan2(ak.global_position.x - wer.global_position.x, ak.global_position.z - wer.global_position.z)
		wer.set("blick", rk)     # Sokrates 11.12.: Aldric war abgewandt; die Figur schaut in die Augenkamera
		wer.rotation.y = rk
		await _warte(0.3)
		wer.rotation.y = rk
	await _warte(0.3)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var c := root.get_camera_3d()
	var fuss := c.unproject_position(wer.global_position)
	var kopf := c.unproject_position(wer.global_position + Vector3(0, hoehe, 0))
	var f: float = float(img.get_width()) / root.get_visible_rect().size.x     # Bild kleiner als die Sicht (Fenster gestreckt)
	fuss *= f
	kopf *= f
	var h: float = maxf(absf(fuss.y - kopf.y), 40.0) * 1.35
	var mitte := (fuss + kopf) * 0.5
	var r2 := Rect2i(Vector2i(int(mitte.x - h * 0.4), int(mitte.y - h * 0.5)), Vector2i(int(h * 0.8), int(h)))
	r2 = r2.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	var p := "%s/%s.png" % [aus, name]
	img.get_region(r2).save_png(p)
	img.save_png("%s/ganz_%s.png" % [aus, name])
	print("FIGURENBILD %s %s Ausschnitt %s" % [name, wer.kachel, r2])
	if ak: ak.queue_free()
	held.visible = true

func _lauf() -> void:
	DirAccess.make_dir_recursive_absolute(aus)
	var kat: Dictionary = FigurenKatalog.daten()
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	for f in flaggen: spiel.zustand.setze(f)
	var reiter: Dictionary = kat.get("reiter", {})
	var leute: Dictionary = reiter.get("leute", {})
	var tiere: Dictionary = reiter.get("dorftiere", {})
	var offen: Array = []
	for id in leute:
		var orte: Array = leute[id].get("orte", []).duplicate()
		var g := String(leute[id].get("gebiet", ""))
		if g in orte:     # zuerst das Gebiet der ersten Begegnung (Lyra in der Hoehle, nicht im dunklen Tempel)
			orte.erase(g)
			orte.push_front(g)
		if id in zuerst and zuerst[id] in orte:
			orte.erase(zuerst[id])
			orte.push_front(zuerst[id])
		if nur.is_empty() or id in nur: offen.append([id, orte, false])
	for id in tiere:
		if nur.is_empty() or id in nur: offen.append([id, ["village"], true])
	for o in offen:
		var gefunden := false
		for ort in o[1]:
			if gefunden: break
			spiel.betrete(ort, Vector2i(2, 2), "UP")
			await _warte(1.5)
			_ui_aus()
			for l in spiel.leute.get_children():
				if gefunden or not bool(l.get("da")): continue
				var d: Dictionary = l.daten
				var passt: bool = String(d.get("tier", "")) == o[0] if o[2] else (String(d.get("id", "")) == o[0] or String(d.get("aussehen", "")) == o[0])
				if passt:
					gefunden = true
					await _knips(l, o[0], float(TIERHOEHE.get(o[0], 0.9)) if o[2] else 1.9)
		if not gefunden: print("FIGURENBILD fehlt ", o[0], " in ", o[1])
	quit(0)
