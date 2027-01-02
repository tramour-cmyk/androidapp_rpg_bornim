extends SceneTree
## K1-149 (Stufe 1 Standbilder, Runde 2): Beschwoerungskreis in Graks Halle.
## Rendert in voller Aufloesung 1080x2340 (SubViewport), stimmt ausschliesslich den
## Beschwoerungskreis ueber TrefferFx.daempfe() (0 Lichter, Hoehle bleibt dunkel) auf
## das warme Bernstein der Glutstrahlen ab und speichert 4 identische scharfe Ausschnitte
## (Kreis, Erscheinen, Ausklingen, Glutstrahlen) samt 2x2-Tafel ohne Nummern/englische Namen.
## Aufruf im gestagten godot-Ordner (Vulkan mobile, --fixed-fps 30):
##   godot --rendering-driver vulkan --rendering-method mobile --resolution 540x540 --fixed-fps 30 -s res://probe/herbeirufen_k1_149.gd

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Figur = preload("res://kampf/figur.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const VfxZauberSkript = preload("res://kampf/vfx_zauber.gd")

const AUS_STANDARD := "C:/Bornim/ergebnisse/k1_149"
const RENDER_GROESSE := Vector2i(1080, 2340)
const GOBLIN_HOEHE_M := 1.08
const KREIS_RADIUS_M := 0.85

## Zeitpunkte des durchlaufenden Beschwoerungskreises (in Kampfsekunden)
const T_KREIS_S := 1.00
const T_GOBLIN_ZEIGEN_S := 2.00
const T_ERSCHEINEN_S := 2.12
const T_AUSKLINGEN_S := 2.80

const SUMMON_PFAD := "res://addons/reeboo_vfx/pack3_effects/summon_circle.tscn"
const SUMMON_FX: Dictionary = {
	"art": "teilchen",
	"pfad": SUMMON_PFAD,
	"lichter": false,
	"weg": ["Flash", "Shock", "Pillar"],
	"grau": 1.0,
	"ton": [1.0, 0.88, 0.62],
	"hell": 0.85,
	"glanz": 0.38,
	"groesse": 0.68,
	"teile": {
		"Smoke": {"anzahl": 20, "groesse": [0.9, 1.4]}
	}
}


func _initialize() -> void:
	_lauf.call_deferred()


func _warte_bilder(n: int) -> void:
	for _i: int in n:
		await process_frame


func _warte_kampfzeit(fight: Node, ziel_ms: float) -> void:
	var schutz := 0
	while float(fight.clock_ms) < ziel_ms and schutz < 600:
		schutz += 1
		await process_frame


func _zaehle_lichter(n: Node) -> int:
	var c := 0
	for ch: Node in n.find_children("*", "", true, false):
		if ch is Light3D:
			c += 1
	return c


func _goblin_rufen(fight: Node) -> Variant:
	var grak_f: Mars.Fighter = fight.mars.find("grak")
	if grak_f == null:
		return null
	fight.mars._summon(grak_f)
	var gob_f: Mars.Fighter = fight.mars.find("gob1")
	if gob_f == null:
		return null
	var fig := Figur.new()
	fig.setup(gob_f, fight)
	fight.add_child(fig)
	fight.figures[gob_f.id] = fig
	var pk: Vector2 = fight.mars.arena_punkte.get(gob_f.id, fight.mars._ebene().finde(gob_f.id).p if fight.mars._ebene_an() and fight.mars._ebene().finde(gob_f.id) != null else Vector2(3.1, 1.0))
	fig.snap_to(fight._ground(pk.x, pk.y))
	if fight.mars._ebene_an():
		var ef: Variant = fight.mars._ebene().finde(String(gob_f.id))
		fig.rotation.y = fight.ebene_yaw(ef.blick if ef != null else PI)
	else:
		fig.rotation.y = fight.ebene_yaw(PI)
	fight.fern_bereit([fig])
	return fig


func _berechne_ausschnitt(fight: Node, hero_fig: Figur, grak_fig: Figur, gob_fig: Figur) -> Rect2i:
	var punkte: Array[Vector3] = [
		gob_fig.global_position,
		gob_fig.global_position + Vector3(0.0, 1.25, 0.0),
		gob_fig.global_position + Vector3(KREIS_RADIUS_M, 0.0, 0.0),
		gob_fig.global_position + Vector3(-KREIS_RADIUS_M, 0.0, 0.0),
		gob_fig.global_position + Vector3(0.0, 0.0, KREIS_RADIUS_M),
		gob_fig.global_position + Vector3(0.0, 0.0, -KREIS_RADIUS_M),
	]
	if grak_fig != null:
		punkte.append(grak_fig.global_position)
		punkte.append(grak_fig.global_position + Vector3(0.0, 2.55, 0.0))

	var min_x := float(RENDER_GROESSE.x)
	var min_y := float(RENDER_GROESSE.y)
	var max_x := 0.0
	var max_y := 0.0
	for p: Vector3 in punkte:
		var s: Vector2 = fight.screen_of(p)
		min_x = minf(min_x, s.x)
		min_y = minf(min_y, s.y)
		max_x = maxf(max_x, s.x)
		max_y = maxf(max_y, s.y)

	# Links Raum fuer die einfallenden Glutstrahlen, oben Platz fuer Graks Axtkopf und Wandfackeln (kein Schwarz-Rand)
	var x0 := int(floor(min_x - 140.0))
	var x1 := int(ceil(max_x + 36.0))
	var y0 := int(floor(min_y - 165.0))
	var y1 := int(ceil(max_y + 42.0))

	# Auf ein kompaktes, ausgewogenes Seitenverhaeltnis bringen (ohne Grak oder den Kreis abzuschneiden)
	var breite := clampi(x1 - x0, 580, RENDER_GROESSE.x)
	var hoehe := clampi(y1 - y0, 600, RENDER_GROESSE.y)
	x0 = clampi(x0, 0, RENDER_GROESSE.x - breite)
	y0 = clampi(y0, 0, RENDER_GROESSE.y - hoehe)

	var hs: Vector2 = fight.screen_of(hero_fig.global_position + Vector3(0.0, 0.85, 0.0))
	var gs: Vector2 = fight.screen_of(gob_fig.global_position + Vector3(0.0, 0.55, 0.0))
	print("KAMERA_CHECK vp=%s hero_px=%s gob_px=%s abstand_px=%.1f ausschnitt=(%d,%d,%d,%d)" % [
		RENDER_GROESSE, hs.round(), gs.round(), hs.distance_to(gs), x0, y0, breite, hoehe
	])
	return Rect2i(x0, y0, breite, hoehe)


func _speichere_ausschnitt(sv: SubViewport, ausschnitt: Rect2i, pfad: String) -> Image:
	var voll: Image = sv.get_texture().get_image()
	print("VOLLBILD_GROESSE %s -> %s" % [pfad.get_file(), voll.get_size()])
	var teil: Image = voll.get_region(ausschnitt)
	teil.save_png(pfad)
	print("BILD_GESPEICHERT %s %s" % [pfad, teil.get_size()])
	return teil


func _tafel_bauen(aus_dir: String, eintraege: Array[Dictionary]) -> void:
	if eintraege.size() != 4:
		print("FEHLER_K1_149 Tafel braucht genau 4 Bilder")
		return
	var erst: Image = eintraege[0]["bild"] as Image
	var kachel_w := erst.get_width()
	var kachel_h := erst.get_height()
	var kopf_h := 58
	var beschrift_h := 44
	var luecke := 16
	var rand := 24
	var zelle_h := beschrift_h + kachel_h
	var gesamt_w := rand * 2 + kachel_w * 2 + luecke
	var gesamt_h := rand * 2 + kopf_h + 10 + zelle_h * 2 + luecke

	var sv := SubViewport.new()
	sv.size = Vector2i(gesamt_w, gesamt_h)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)

	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.055, 0.05)
	bg.size = Vector2(gesamt_w, gesamt_h)
	sv.add_child(bg)

	var schrift := FontFile.new()
	if FileAccess.file_exists("res://kampf/schrift/alegreya_regular.ttf"):
		schrift.load_dynamic_font("res://kampf/schrift/alegreya_regular.ttf")

	var kopf := Label.new()
	kopf.text = "Beschwörungskreis und Glutstrahlen"
	kopf.position = Vector2(rand, rand)
	kopf.size = Vector2(gesamt_w - rand * 2, kopf_h)
	kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kopf.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if schrift.data.size() > 0:
		kopf.add_theme_font_override("font", schrift)
	kopf.add_theme_font_size_override("font_size", 34)
	kopf.add_theme_color_override("font_color", Color(0.85, 0.74, 0.51))
	sv.add_child(kopf)

	for i: int in eintraege.size():
		var ent: Dictionary = eintraege[i]
		var col := i % 2
		var row := int(i / 2.0)
		var x0 := rand + col * (kachel_w + luecke)
		var y0 := rand + kopf_h + 10 + row * (zelle_h + luecke)

		var lb := Label.new()
		lb.text = String(ent["titel"])
		lb.position = Vector2(x0, y0)
		lb.size = Vector2(kachel_w, beschrift_h)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if schrift.data.size() > 0:
			lb.add_theme_font_override("font", schrift)
		lb.add_theme_font_size_override("font_size", 26)
		lb.add_theme_color_override("font_color", Color(0.95, 0.78, 0.45) if i == 3 else Color(0.90, 0.87, 0.80))
		sv.add_child(lb)

		var tr := TextureRect.new()
		tr.texture = ImageTexture.create_from_image(ent["bild"] as Image)
		tr.position = Vector2(x0, y0 + beschrift_h)
		tr.size = Vector2(kachel_w, kachel_h)
		tr.stretch_mode = TextureRect.STRETCH_KEEP
		sv.add_child(tr)

	await _warte_bilder(3)
	await RenderingServer.frame_post_draw
	var tafel_pfad := "%s/tafel_beschwoerungskreis.png" % aus_dir
	var tafel_img: Image = sv.get_texture().get_image()
	tafel_img.save_png(tafel_pfad)
	print("TAFEL_GESPEICHERT %s %s" % [tafel_pfad, tafel_img.get_size()])
	sv.queue_free()


func _lauf() -> void:
	var aus_dir := AUS_STANDARD
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--aus="):
			aus_dir = a.substr(6)
	DirAccess.make_dir_recursive_absolute(aus_dir)

	var tables: Dictionary = Tabellen.lade()
	var dice := Wuerfel.new(149)
	var skills := {}
	for s: Dictionary in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m: Dictionary in tables.monsters:
		monsters[m.id] = m

	var hs: Dictionary = tables.probe["WIZARD"].hero
	var party := [
		Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs.hero, int(hs.hp), hs.hero.second, skills),
	]
	party[0].hero = party[0].hero.duplicate()
	party[0].hero["kleid"] = BrsHeld.fuer_spiel(String(party[0].hero["name"]), "Mensch", String(party[0].hero["herkunft"])).ausruestung

	var foes: Array = Aufruf.gegner("GRAK", monsters, dice, -1, false)
	var fight: Node = Kampfort.new()
	fight.ort = "hoehle"
	fight.platz = "halle"
	if not fight.setup(party, foes, tables, {"potion": 2}, func(_outcome: Variant) -> void: pass, 149, {}):
		print("FEHLER_K1_149 fight.setup fehlgeschlagen")
		quit(1)
		return

	# Native 1080x2340 Offscreen-Renderflaeche, unabhaengig von der Windows-Fensterhoehe
	var sv_szene := SubViewport.new()
	sv_szene.size = RENDER_GROESSE
	sv_szene.own_world_3d = true
	sv_szene.transparent_bg = false
	sv_szene.scaling_3d_scale = 1.0
	sv_szene.msaa_3d = root.msaa_3d
	sv_szene.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv_szene)
	sv_szene.add_child(fight)

	await _warte_bilder(6)
	if fight._ink_mats.is_empty():
		print("FEHLER_K1_149 Tusche fehlt in Graks Halle")
		quit(1)
		return

	fight.playing = true
	if fight.ui != null:
		fight.ui.visible = false

	var gob_fig_v: Variant = _goblin_rufen(fight)
	if gob_fig_v == null:
		print("FEHLER_K1_149 Goblin konnte nicht gerufen werden")
		quit(1)
		return
	var gob_fig: Figur = gob_fig_v as Figur
	var hero_fig: Figur = fight.figures.get("hero")
	var grak_fig: Figur = fight.figures.get("grak")
	if hero_fig == null:
		print("FEHLER_K1_149 Held fehlt")
		quit(1)
		return

	await _warte_bilder(15)
	var ausschnitt: Rect2i = _berechne_ausschnitt(fight, hero_fig, grak_fig, gob_fig)

	if DisplayServer.get_name() == "headless":
		var sz_t: PackedScene = load(SUMMON_PFAD) as PackedScene
		if sz_t != null:
			var inst := sz_t.instantiate()
			TrefferFx.daempfe("summon_circle", inst, SUMMON_FX)
			print("TROCKEN_CHECK summon_circle lichter=%d" % _zaehle_lichter(inst))
			inst.free()
		print("K1_149_HEADLESS_OK")
		quit(0)
		return

	if not ResourceLoader.exists(SUMMON_PFAD):
		print("FEHLER_K1_149 Paket fehlt: ", SUMMON_PFAD)
		quit(1)
		return

	# 1. Durchlaufender Beschwoerungskreis in drei Augenblicken (Hoehle bleibt dunkel, 0 Lichter)
	if hero_fig.anim and hero_fig.anim.has_animation("Stehen"):
		hero_fig.anim.play("Stehen", 0.0)

	var sz: PackedScene = load(SUMMON_PFAD) as PackedScene
	var fx_node: Node = sz.instantiate()
	TrefferFx.daempfe("summon_circle", fx_node, SUMMON_FX)
	print("BESCHWOERUNGSKREIS lichter_nach_daempfe=%d" % _zaehle_lichter(fx_node))
	if "auto_free" in fx_node:
		fx_node.set("auto_free", false)

	gob_fig.visible = false
	var start_ms: float = float(fight.clock_ms)
	fight.add_child(fx_node)
	var fx3 := fx_node as Node3D
	fx3.position = gob_fig.position
	fx3.scale = Vector3.ONE * float(SUMMON_FX.get("groesse", 1.0)) * clampf(GOBLIN_HOEHE_M / 1.8, 0.5, 2.0)

	# (a) Kreis leer
	await _warte_kampfzeit(fight, start_ms + T_KREIS_S * 1000.0)
	await RenderingServer.frame_post_draw
	var bild_kreis: Image = _speichere_ausschnitt(sv_szene, ausschnitt, "%s/a_kreis.png" % aus_dir)

	# (b) Goblin erscheint im aktiven Kreis
	await _warte_kampfzeit(fight, start_ms + T_GOBLIN_ZEIGEN_S * 1000.0)
	gob_fig.visible = true
	await _warte_kampfzeit(fight, start_ms + T_ERSCHEINEN_S * 1000.0)
	await RenderingServer.frame_post_draw
	var bild_erscheinen: Image = _speichere_ausschnitt(sv_szene, ausschnitt, "%s/b_erscheinen.png" % aus_dir)

	# (c) Effekt verklingt, Goblin steht frei
	await _warte_kampfzeit(fight, start_ms + T_AUSKLINGEN_S * 1000.0)
	await RenderingServer.frame_post_draw
	var bild_ausklingen: Image = _speichere_ausschnitt(sv_szene, ausschnitt, "%s/c_ausklingen.png" % aus_dir)

	fx_node.queue_free()
	await _warte_bilder(6)

	# (d) Glutstrahlen am selben Ort im identischen Ausschnitt zum direkten Farbvergleich
	if hero_fig.anim and hero_fig.anim.has_animation("Wiz_Cast02"):
		hero_fig.anim.play("Wiz_Cast02", 0.0)
		hero_fig.anim.seek(2.9667, true)
		hero_fig.anim.pause()
	await _warte_bilder(3)

	var zd: Dictionary = Figur.zauber_cast_daten("RAYS")
	var hand: Variant = hero_fig.hand_welt(String(zd.get("knochen", "hand_r")))
	if hand == null:
		hand = hero_fig.cast_point()
	var von: Vector3 = hand as Vector3 if hand != null else hero_fig.global_position + Vector3(0.0, 1.15, 0.0)
	var ziel: Vector3 = gob_fig.global_position + Vector3(0.0, 0.56, 0.0)
	var vfx_rays: Node3D = VfxZauberSkript.new()
	fight.add_child(vfx_rays)
	vfx_rays.setup(VfxZauberSkript.Kind.RAYS, von, ziel, 149 * 7919, float(zd["dauer_s"]), float(zd["arrive_share"]), 0.0, hero_fig.position.y)
	vfx_rays.set_progress(0.45)
	vfx_rays.orient_billboards(fight.cam)
	await _warte_bilder(3)
	await RenderingServer.frame_post_draw
	var bild_glutstrahlen: Image = _speichere_ausschnitt(sv_szene, ausschnitt, "%s/d_glutstrahlen.png" % aus_dir)
	vfx_rays.queue_free()

	await _tafel_bauen(aus_dir, [
		{"titel": "Kreis", "bild": bild_kreis},
		{"titel": "Erscheinen", "bild": bild_erscheinen},
		{"titel": "Ausklingen", "bild": bild_ausklingen},
		{"titel": "Glutstrahlen", "bild": bild_glutstrahlen},
	])
	sv_szene.queue_free()
	print("K1_149_FERTIG")
	quit(0)
