# Weg A Kampf (Bello 27.12., 17:09 & 17:46; ergebnisse/astc/weg_a_plan.md):
# Bilder des Kampforts (kampfort.gd mit_mipmaps) liegen nur einmal im Grafikspeicher.
# Vorher legte mit_mipmaps die Mipmaps in ein zweites ImageTexture und hielt das erste per Meta fest
# (Wald 9,0 MiB, Höhle Halle 9,0 MiB, Höhle Lager 23,1 MiB doppelt).
# Geprüft: in-place ImageTexture.set_image(img), resource_name erhalten, oberste Stufe unverändert,
# kein Meta-Zyklus, kleine Bilder (<16 px) unverändert, null sicher; mit gebauten Kampfort-Modellen
# (wald, hoehle:halle) 0 doppelt gehaltene Bilder und mip_tausch leer.
# Run: godot --headless --path godot -s res://tests/bild_einmal_kampf.gd   (letzte Zeile „BILD EINMAL KAMPF gut, 0 Fehler“)
extends SceneTree

const Kampfort = preload("res://kampf/kampfort.gd")
const Probe = preload("res://kampf/probe.gd")

var fehler := 0


func pruef(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)


func _muster(sz: int) -> Image:
	var b := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y in b.get_height():
		for x in b.get_width():
			b.set_pixel(x, y, Color.WHITE if (x + y) % 2 else Color.DARK_BLUE)
	return b


func _pruefe_ort(ort: String, platz: String, datei: String) -> void:
	if not FileAccess.file_exists(datei):
		return
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES" if ort == "wald" else "KROGG"
	root.add_child(p)
	await process_frame
	var kf = Kampfort.new()
	kf.ort = ort
	kf.platz = platz
	var dice = preload("res://regeln/wuerfel.gd").new(8)
	var skills := {}
	for s in p.tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m in p.tables.monsters:
		monsters[m.id] = m
	var hs: Dictionary = p.tables.probe[p.hero_cls].hero
	var party := [preload("res://regeln/mars.gd").hero_fighter("hero", "PARTY", Vector2i(preload("res://regeln/mars.gd").FRONT, 0), hs.hero, int(hs.hp), hs.hero.second, skills)]
	var foes: Array = preload("res://kampf/aufruf.gd").gegner(p.foe, monsters, dice)
	kf.setup(party, foes, p.tables, {"potion": 1}, func(_o): pass, 7, {})
	root.add_child(kf)
	await process_frame
	var doppelt := {}
	var flaechen := 0
	var ohne_mip := 0
	if kf.forest != null:
		for n in kf.forest.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh == null:
				continue
			for i in mi.mesh.get_surface_count():
				var q := mi.mesh.surface_get_material(i) as BaseMaterial3D
				var s := mi.get_surface_override_material(i) as ShaderMaterial
				if q == null or s == null or q.albedo_texture == null:
					continue
				flaechen += 1
				var sh_tex = s.get_shader_parameter("tex")
				if sh_tex != q.albedo_texture:
					doppelt[q.albedo_texture] = true
				var im: Image = q.albedo_texture.get_image()
				if im != null and not im.is_compressed() and im.get_width() >= 16 and not im.has_mipmaps():
					ohne_mip += 1
	print("%s/%s: %d Flächen mit Bild, %d doppelt, %d ohne Mipmaps, mip_tausch=%d" % [ort, platz, flaechen, doppelt.size(), ohne_mip, kf.mip_tausch.size()])
	pruef(flaechen > 0, "%s/%s ohne Bildflächen" % [ort, platz])
	pruef(doppelt.is_empty(), "%s/%s: %d Bilder doppelt gehalten" % [ort, platz, doppelt.size()])
	pruef(ohne_mip == 0, "%s/%s: %d große Bilder ohne Mipmaps" % [ort, platz, ohne_mip])
	pruef(kf.mip_tausch.is_empty(), "%s/%s: mip_tausch nicht leer (%d)" % [ort, platz, kf.mip_tausch.size()])
	kf.queue_free()
	p.queue_free()
	await process_frame


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	pruef(Kampfort.mit_mipmaps(null) == null, "mit_mipmaps(null) != null")
	var vorlage := _muster(64)
	var t := ImageTexture.create_from_image(vorlage)
	t.resource_name = "test_muster"
	var r := Kampfort.mit_mipmaps(t)
	pruef(r == t, "mit_mipmaps legt ein zweites Bild an")
	pruef(r.resource_name == "test_muster", "resource_name verloren")
	var nach := r.get_image()
	pruef(nach != null and nach.has_mipmaps(), "Bild ohne Mipmaps")
	if nach != null:
		var kopie := nach.duplicate() as Image
		kopie.clear_mipmaps()
		pruef(kopie.get_data() == vorlage.get_data(), "oberste Stufe des Bilds verändert")
	pruef(Kampfort.mit_mipmaps(t) == t, "zweiter Aufruf gibt ein anderes Bild")
	pruef(not t.has_meta("mit_mip"), "mit_mip Meta erzeugt unnötigen Referenzzyklus")

	var klein := ImageTexture.create_from_image(_muster(8))
	var rk := Kampfort.mit_mipmaps(klein)
	pruef(rk == klein, "kleines Bild ersetzt")
	pruef(not rk.get_image().has_mipmaps(), "kleines Bild (<16 px) erhielt Mipmaps")

	await _pruefe_ort("wald", "lichtung", "res://kampf/daten/kampfort-wald.bin")
	await _pruefe_ort("hoehle", "halle", "res://kampf/daten/kampfort-hoehle-halle.bin")
	print("BILD EINMAL KAMPF %s, %d Fehler" % ["gut" if fehler == 0 else "rot", fehler])
	quit(1 if fehler else 0)
