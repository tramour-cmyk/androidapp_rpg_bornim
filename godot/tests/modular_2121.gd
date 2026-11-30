extends SceneTree
# 2121 (b, c) Probe „Figuren modular“, kein Spielweg: Grundkörper je Geschlecht einmal (grund_<G>.glb: Kopf mit Formreglern, Augen, Brauen,
# Leib in Stücken aus der Heldentracht BAUER), geteilte Kaufteile (teil_<G>_<Netz>.glb, z. B. Stiefel) und je Person nur ihr Kleid mit
# Zuschnitt der Leibstücke, die die Kleidung zum Teil deckt (kleid_<Modell>.glb); Godot-Weg wie der Kleiderschrank 431h (schrank_an): ein
# Skelett, je Teil ein MeshInstance3D mit eigener Haut (Bindung über Knochennamen). Dateien aus tools/messung_2121/zerlege.py in
# res://daten/modular_2121/ (ignoriert). Die zusammengesetzte Figur wird als Vorlage des Modells in den ModellSpeicher gelegt; danach baut
# das Spiel die Person auf seinem gewohnten Weg (HeldFigur.person: Kleiden, Haltung, Haare, Gesicht, Statur, Töne, Bewegungen).
# Aufruf im Ordner godot, mit Kaufmodellen:
#   Zeit:  xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . -s res://tests/modular_2121.gd -- --zeit --art=alt|modular
#   Bild:  xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 1080x2340 -s res://tests/modular_2121.gd -- --bild --art=alt|modular --aus=<ordner>
const DIR := "res://daten/modular_2121/"
const PROBE := ["bram", "gwenna"]
const WARM := ["pim", "liska"]   # wärmen Bewegungen, Haare je Geschlecht, Stoffe vor (wie im Dorf: die Probeperson ist nicht die erste)

func _initialize() -> void: _lauf.call_deferred()


static func modell(id: String) -> String:
	return HeldFigur.person_modell(id)


## setzt die Figur id aus den Teilen zusammen und legt sie als Vorlage von held_<Modell>.bin in den ModellSpeicher
static func modular_vorlage(id: String) -> bool:
	var mo := modell(id)
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "modular.json"))
	var p: Dictionary = info["personen"].get(mo, {})
	if p.is_empty(): return false
	var g := mo.right(1)
	Messung.teil("Vorlauf")
	var m := ModellSpeicher.kopie(DIR + "grund_%s.glb" % g)   # Grundkörper: einmal je Spielstart gelesen, danach Kopie
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name) in Array(p["leib_weg"]): mi.get_parent().remove_child(mi); mi.free()
	Messung.teil("Zusammenbau")
	var kleid := ModellSpeicher.lade_neu(DIR + "kleid_%s.glb" % mo)   # je Person einmal
	_haenge(sk, kleid)
	kleid.free()
	for t in Array(p["teile"]):
		var tz := ModellSpeicher.kopie(DIR + "teil_%s_%s.glb" % [g, t])   # geteilt
		_haenge(sk, tz)
		tz.free()
	Messung.teil("Zusammenbau")
	var k := "res://daten/held_%s.bin|true" % mo
	if ModellSpeicher._vorlagen.has(k): (ModellSpeicher._vorlagen[k] as Node).free()
	ModellSpeicher._vorlagen[k] = m
	ModellSpeicher._folge.erase(k)
	ModellSpeicher._folge.append(k)
	return true


## Netze aus q (eigene Szene mit eigenem Skelett gleicher Knochen) an das Skelett sk, Bindung über Knochennamen (wie HeldFigur.schrank_an)
static func _haenge(sk: Skeleton3D, q: Node3D) -> void:
	var qsk := Gebiet.finde(q, "Skeleton3D") as Skeleton3D
	for x in q.find_children("*", "MeshInstance3D", true, false):
		var mi := x as MeshInstance3D
		if mi.skin == null: continue
		var skin := Skin.new()
		for i in mi.skin.get_bind_count():
			var bn := String(mi.skin.get_bind_name(i))
			if bn == "" and qsk: bn = qsk.get_bone_name(mi.skin.get_bind_bone(i))
			skin.add_named_bind(bn, mi.skin.get_bind_pose(i))
		var neu := MeshInstance3D.new()
		neu.name = mi.name
		neu.mesh = mi.mesh
		neu.skin = skin
		for i in mi.get_surface_override_material_count():
			if mi.get_surface_override_material(i): neu.set_surface_override_material(i, mi.get_surface_override_material(i))
		sk.add_child(neu)
		neu.skeleton = NodePath("..")


func _arg(n: String, vor: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % n): return a.substr(n.length() + 3)
	return vor


func _lauf() -> void:
	if not FileAccess.file_exists(DIR + "modular.json") or modell("bram") == "":
		print("MODULAR2121 ohne Kauf oder ohne Teile (tools/messung_2121/zerlege.py)")
		quit(1)
		return
	if "--skelett" in OS.get_cmdline_user_args(): _skelett()
	elif "--bild" in OS.get_cmdline_user_args(): await _bild()
	else: _zeit()


## Ruhelagen der Skelette: Grundkörper gegen die Datei der Person (gleich, sonst verzieht die Bindung über Namen)
func _skelett() -> void:
	for id in PROBE:
		var mo := modell(id)
		var a := Gebiet.finde(ModellSpeicher.lade_neu("res://daten/held_%s.bin" % mo), "Skeleton3D") as Skeleton3D
		var b := Gebiet.finde(ModellSpeicher.lade_neu(DIR + "grund_%s.glb" % mo.right(1)), "Skeleton3D") as Skeleton3D
		var gr := 0.0
		var wo := ""
		for i in a.get_bone_count():
			var j := b.find_bone(a.get_bone_name(i))
			if j < 0: print("MODULAR2121 SKELETT %s fehlt %s" % [id, a.get_bone_name(i)]); continue
			var ta := a.get_bone_global_rest(i)
			var tb := b.get_bone_global_rest(j)
			var d := (ta.origin - tb.origin).length() + (ta.basis.x - tb.basis.x).length() + (ta.basis.y - tb.basis.y).length() + (ta.basis.z - tb.basis.z).length()
			if i < 3: print("MODULAR2121 SKELETT %s Knochen %d %s / %d %s" % [id, i, a.get_bone_name(i), j, b.get_bone_name(j)])
			if d > gr: gr = d; wo = a.get_bone_name(i)
		print("MODULAR2121 SKELETT %s %d/%d Knochen, groesste Abweichung %.5f m (%s), Kennung %s %s, Pfad %s %s" % [id, a.get_bone_count(), b.get_bone_count(), gr, wo,
			HeldFigur.skelett_kennung(a), HeldFigur.skelett_kennung(b), a.name, b.name])
	quit(0)


func _zeit() -> void:
	var art := _arg("art", "alt")
	var t0 := Time.get_ticks_usec()
	Messung.teil("")
	for w in WARM: HeldFigur.person(w, []).free()
	print("MODULAR2121 %s warm %s %.0f ms" % [art, WARM, (Time.get_ticks_usec() - t0) / 1000.0])
	if art == "modular":
		for g in ["M", "W"]:   # Grundkörper je Geschlecht einmal je Spielstart (die erste Person des Geschlechts trägt das)
			Messung.teil("")
			var gk := ModellSpeicher.kopie(DIR + "grund_%s.glb" % g)
			Gebiet.male(gk, null, 2, [])   # Mipmaps der Bilder des Grundkörpers (Gebiet.mip, einmal je Bild); bei den warmen Personen schon geschehen
			Messung.teil("Stoffe, Mipmaps")
			gk.free()
			print("MODULAR2121 modular grund_%s %s" % [g, JSON.stringify(Messung.teile)])
		# Bewegungen gelten je Skelett (2086): beim vollen Bau tragen alle Personen das Skelett des Grundkörpers. Die Skelette sind gleich
		# (--skelett: Ruhelagen bis 0,00001 m), nur die Kennung (Text der Zahlen) nicht; darum die schon gebauten Bewegungen der warmen
		# Personen auch unter der Kennung des Grundkörpers, wie sie im vollen Bau die erste Person anlegt
		for w in WARM:
			var mo := modell(w)
			var ka := HeldFigur.skelett_kennung(Gebiet.finde(ModellSpeicher.kopie("res://daten/held_%s.bin" % mo), "Skeleton3D"))
			var kb := HeldFigur.skelett_kennung(Gebiet.finde(ModellSpeicher.kopie(DIR + "grund_%s.glb" % mo.right(1)), "Skeleton3D"))
			for k in HeldFigur.bew_vorlagen.keys():
				if String(k).begins_with(ka): HeldFigur.bew_vorlagen[String(k).replace(ka, kb)] = HeldFigur.bew_vorlagen[k]
	for id in PROBE:
		Messung.teil("")
		if art == "modular": modular_vorlage(id)
		var m := HeldFigur.person(id, [])
		var t := Messung.teile.duplicate()
		var ganz := 0.0
		for k in t: ganz += float(t[k])
		print("MODULAR2121 %s %s ganz %.0f ms %s" % [art, id, ganz, JSON.stringify(t)])
		root.add_child(m)
		m.free()
	quit(0)


## Spielkamera in Handygröße, Dorf, Person von vorn: Stehen Bild 0, dann beide Arme seitlich gehoben (ArmHoch); je ein Bild
func _bild() -> void:
	var art := _arg("art", "alt")
	var aus := _arg("aus", "/tmp")
	DirAccess.make_dir_recursive_absolute(aus)
	if art == "modular":
		for id in PROBE: modular_vorlage(id)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var platz: Vector3 = spiel.held.global_position + Vector3(-1.0, 0.0, 2.0)   # beim Startplatz, auf freiem Pflaster, nichts davor
	spiel.held.visible = false
	var alle: Array = spiel.leute.get_children().filter(func(l): return l is Leute)
	for id in PROBE:
		var wer: Leute = null
		for l in alle:
			if String(l.daten.get("id", "")) == id: wer = l
		if wer == null or wer.anim == null:
			print("MODULAR2121 FEHLER %s fehlt" % id); continue
		for l in alle:
			l.da = l == wer   # spiel.gd setzt visible je Bild aus da, drinnen, Nebel
			l.visible = l == wer
		wer.set_process(false)
		wer.set_physics_process(false)
		wer.global_position = platz
		wer.kachel = spiel.held.kachel   # Nebel (spiel.gd: nebel.zeigt(kachel)) zeigt sonst nur Erkundetes
		wer.drinnen = false
		wer.da = true
		wer.show()
		for i in 3: await process_frame
		if not wer.is_visible_in_tree(): print("MODULAR2121 FEHLER %s nicht sichtbar" % id)
		wer.rotation.y = 0.0
		var ap := wer.anim
		ap.speed_scale = 0.0
		ap.play("Stehen", 0.0)
		ap.seek(0.0, true)
		var k: Kamera = spiel.kamera
		k.ziel = wer
		k.nah = true
		k.zoom = Kamera.NAH
		k.gieren_ziel = 0.0
		k.springe()
		var sk := Gebiet.finde(wer, "Skeleton3D") as Skeleton3D
		var netze := PackedStringArray()
		for mi in wer.find_children("*", "MeshInstance3D", true, false): if (mi as MeshInstance3D).is_visible_in_tree(): netze.append(String(mi.name))
		print("MODULAR2121 %s %s Netze %s" % [art, id, ",".join(netze)])
		for pose in ["vorn", "arm"]:
			var hoch: ArmHoch = null
			if pose == "arm":
				hoch = ArmHoch.new()
				sk.add_child(hoch)
			for i in 6: await process_frame
			await RenderingServer.frame_post_draw
			var p := "%s/%s_%s_%s.png" % [aus, id, art, pose]
			root.get_texture().get_image().save_png(p)
			var f := k.unproject_position(wer.global_position)
			var s := k.unproject_position(wer.global_position + Vector3(0, 1.8, 0))
			print("MODULAR2121 BILD %s Fuss %d %d Scheitel %d %d" % [p, int(f.x), int(f.y), int(s.x), int(s.y)])
			if hoch: hoch.free()
	quit(0)


## beide Oberarme seitlich über die Waagrechte (Prüfung „gehobener Arm“, Profil Figur), Unterarme gestreckt
class ArmHoch extends SkeletonModifier3D:
	const GRAD := 150.0
	func _process_modification() -> void:
		var sk := get_skeleton()
		for s in [["upperarm_l", 1.0], ["upperarm_r", -1.0]]:
			var i := sk.find_bone(s[0])
			if i < 0: continue
			var g := sk.get_bone_global_pose(i)
			var pa := sk.get_bone_parent(i)
			var pg := sk.get_bone_global_pose(pa) if pa >= 0 else Transform3D.IDENTITY
			# Ziel: Arm von der Schulter nach außen-oben; gedreht um die Blickachse der Figur (Z), so weit, dass er GRAD vom Hängen steht
			var ist := (sk.get_bone_global_pose(sk.find_bone(s[0].replace("upper", "lower"))).origin - g.origin).normalized()
			var soll := Vector3(s[1] * sin(deg_to_rad(GRAD)), -cos(deg_to_rad(GRAD)), 0.0)
			var r := Quaternion(ist, soll)
			sk.set_bone_pose_rotation(i, (pg.basis.orthonormalized().inverse() * (Basis(r) * g.basis.orthonormalized())).get_rotation_quaternion())
