extends SceneTree
## K1-149 (Stufe 1 Standbilder): Erscheinen des gerufenen Goblins in Graks Halle.
## Zeigt 3 gedaempfte Paketeffekte (summon_circle, teleport, smoke_poof) ueber die
## vorhandene Daempfung TrefferFx.daempfe() und werte.json-Struktur fx jeweils neben
## den Glutstrahlen (VfxZauber) am selben Ort aus der Spielkamera.
## Aufruf im gestagten godot-Ordner (Vulkan mobile, 540x1170, --fixed-fps 30):
##   godot --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 --fixed-fps 30 -s res://probe/herbeirufen_k1_149.gd

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Figur = preload("res://kampf/figur.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Signatur = preload("res://kampf/signatur.gd")
const VfxZauberSkript = preload("res://kampf/vfx_zauber.gd")

const AUS_STANDARD := "C:/Bornim/ergebnisse/k1_149"
const GOBLIN_HOEHE_M := 1.08

## 3 gedaempfte Kandidaten (Maß: Glutstrahlen & Flammenfaecher, kein Neon/Leuchtbunt, 0 Lichter)
const KANDIDATEN: Array[Dictionary] = [
	{
		"id": "summon_circle",
		"titel": "1. Beschwörungskreis (summon_circle)",
		"pfad": "res://addons/reeboo_vfx/pack3_effects/summon_circle.tscn",
		"zeit_s": 2.08,
		"fx": {
			"art": "teilchen",
			"pfad": "res://addons/reeboo_vfx/pack3_effects/summon_circle.tscn",
			"lichter": false,
			"weg": ["Flash", "Shock", "Pillar"],
			"grau": 1.0,
			"ton": [1.0, 0.64, 0.20],
			"hell": 0.85,
			"glanz": 0.36,
			"groesse": 0.64,
			"teile": {
				"Smoke": {"anzahl": 20, "groesse": [0.9, 1.4]}
			}
		}
	},
	{
		"id": "teleport",
		"titel": "2. Lichtsäule (teleport)",
		"pfad": "res://addons/reeboo_vfx/effects/teleport.tscn",
		"zeit_s": 0.50,
		"fx": {
			"art": "teilchen",
			"pfad": "res://addons/reeboo_vfx/effects/teleport.tscn",
			"lichter": false,
			"weg": ["Flare"],
			"grau": 1.0,
			"ton": [1.0, 0.54, 0.15],
			"hell": 0.72,
			"glanz": 0.28,
			"groesse": 0.62
		}
	},
	{
		"id": "smoke_poof",
		"titel": "3. Rauch & Glutring (smoke_poof)",
		"pfad": "res://addons/reeboo_vfx/effects/smoke_poof.tscn",
		"zeit_s": 0.09,
		"fx": {
			"art": "teilchen",
			"pfad": "res://addons/reeboo_vfx/effects/smoke_poof.tscn",
			"lichter": false,
			"weg": ["Stars"],
			"grau": 0.60,
			"ton": [1.0, 0.58, 0.20],
			"hell": 0.72,
			"glanz": 0.65,
			"groesse": 0.75,
			"teile": {
				"Puffs": {"anzahl": 18, "groesse": [0.85, 1.30]}
			}
		}
	}
]


func _initialize() -> void:
	_lauf.call_deferred()


func _warte_bilder(n: int) -> void:
	for _i: int in n:
		await process_frame


func _warte_kampfzeit(fight: Node, sekunden: float) -> void:
	var ziel_ms: float = float(fight.clock_ms) + sekunden * 1000.0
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


func _verdeckt_pruefen(fight: Node, hero_fig: Figur, gob_fig: Figur) -> void:
	var hs: Vector2 = fight.screen_of(hero_fig.global_position + Vector3(0.0, 0.85, 0.0))
	var gs: Vector2 = fight.screen_of(gob_fig.global_position + Vector3(0.0, 0.55, 0.0))
	var ab: float = hs.distance_to(gs)
	print("KAMERA_CHECK vp=%s hero_pos=%s gob_pos=%s hero_px=%s gob_px=%s abstand_px=%.1f" % [
		root.get_visible_rect().size,
		hero_fig.global_position.snapped(Vector3.ONE * 0.01),
		gob_fig.global_position.snapped(Vector3.ONE * 0.01),
		hs.round(), gs.round(), ab
	])


func _tafel_bauen(aus_dir: String, vergleich_bild: Image, eintraege: Array[Dictionary]) -> void:
	var spalte_w := 540
	var spalte_h := 1170
	var kopf_h := 64
	var zeile_titel_h := 46
	var luecke := 16
	var rand := 24
	var gesamt_w := rand * 2 + spalte_w * 2 + luecke
	var zeile_h := zeile_titel_h + spalte_h
	var gesamt_h := rand * 2 + kopf_h + eintraege.size() * zeile_h + (eintraege.size() - 1) * luecke

	var sv := SubViewport.new()
	sv.size = Vector2i(gesamt_w, gesamt_h)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)

	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.075, 0.07)
	bg.size = Vector2(gesamt_w, gesamt_h)
	sv.add_child(bg)

	var schrift := FontFile.new()
	if FileAccess.file_exists("res://kampf/schrift/alegreya_regular.ttf"):
		schrift.load_dynamic_font("res://kampf/schrift/alegreya_regular.ttf")

	var kopf := Label.new()
	kopf.text = "K1-149 Herbeirufen (Graks Halle) — Entwurf vs. Glutstrahlen am selben Ort"
	kopf.position = Vector2(rand, rand)
	kopf.size = Vector2(gesamt_w - rand * 2, kopf_h)
	kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kopf.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if schrift.data.size() > 0:
		kopf.add_theme_font_override("font", schrift)
	kopf.add_theme_font_size_override("font_size", 32)
	kopf.add_theme_color_override("font_color", Color(0.92, 0.80, 0.45))
	sv.add_child(kopf)

	var tex_vgl := ImageTexture.create_from_image(vergleich_bild)
	for i: int in eintraege.size():
		var ent: Dictionary = eintraege[i]
		var y0 := rand + kopf_h + i * (zeile_h + luecke)
		for col: int in 2:
			var x0 := rand + col * (spalte_w + luecke)
			var lb := Label.new()
			lb.text = String(ent["titel"]) if col == 0 else "Vergleich: Glutstrahlen (am selben Ort)"
			lb.position = Vector2(x0, y0)
			lb.size = Vector2(spalte_w, zeile_titel_h)
			lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if schrift.data.size() > 0:
				lb.add_theme_font_override("font", schrift)
			lb.add_theme_font_size_override("font_size", 24)
			lb.add_theme_color_override("font_color", Color(0.95, 0.92, 0.86) if col == 0 else Color(0.95, 0.72, 0.42))
			sv.add_child(lb)

			var tr := TextureRect.new()
			tr.texture = ImageTexture.create_from_image(ent["bild"] as Image) if col == 0 else tex_vgl
			tr.position = Vector2(x0, y0 + zeile_titel_h)
			tr.size = Vector2(spalte_w, spalte_h)
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			sv.add_child(tr)

	await _warte_bilder(3)
	await RenderingServer.frame_post_draw
	var tafel_pfad := "%s/tafel_effekte_mit_glutstrahlen.png" % aus_dir
	sv.get_texture().get_image().save_png(tafel_pfad)
	print("TAFEL_GESPEICHERT ", tafel_pfad)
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

	root.add_child(fight)
	await _warte_bilder(6)
	if fight._ink_mats.is_empty():
		print("FEHLER_K1_149 Tusche fehlt in Graks Halle")
		quit(1)
		return

	fight.playing = true
	if fight.ui != null:
		fight.ui.visible = false

	var gob_fig: Variant = _goblin_rufen(fight)
	if gob_fig == null:
		print("FEHLER_K1_149 Goblin konnte nicht gerufen werden")
		quit(1)
		return
	var hero_fig: Figur = fight.figures.get("hero")
	if hero_fig == null:
		print("FEHLER_K1_149 Held fehlt")
		quit(1)
		return

	# Auf Wunsch des Chefs/Bello: Kamera & Ausleuchtung sauber einschwingen
	await _warte_bilder(15)
	_verdeckt_pruefen(fight, hero_fig, gob_fig as Figur)

	if DisplayServer.get_name() == "headless":
		for k_cfg: Dictionary in KANDIDATEN:
			var fx_e: Dictionary = k_cfg["fx"]
			var sz_t: PackedScene = load(String(k_cfg["pfad"])) as PackedScene
			if sz_t != null:
				var inst := sz_t.instantiate()
				TrefferFx.daempfe(String(k_cfg["id"]), inst, fx_e)
				print("TROCKEN_CHECK %s lichter=%d" % [k_cfg["id"], _zaehle_lichter(inst)])
				inst.free()
		print("K1_149_HEADLESS_OK")
		quit(0)
		return

	# 1. Vergleichsbild: Glutstrahlen (VfxZauber Kind.RAYS) am selben Ort (auf den gerufenen Goblin)
	if hero_fig.anim and hero_fig.anim.has_animation("Wiz_Cast02"):
		hero_fig.anim.play("Wiz_Cast02", 0.0)
		hero_fig.anim.seek(2.9667, true)
		hero_fig.anim.pause()
	await _warte_bilder(2)

	var zd: Dictionary = Figur.zauber_cast_daten("RAYS")
	var hand: Variant = hero_fig.hand_welt(String(zd.get("knochen", "hand_r")))
	if hand == null:
		hand = hero_fig.cast_point()
	var von: Vector3 = hand as Vector3 if hand != null else hero_fig.global_position + Vector3(0.0, 1.15, 0.0)
	var ziel: Vector3 = (gob_fig as Figur).global_position + Vector3(0.0, 0.56, 0.0)
	var vfx_rays: Node3D = VfxZauberSkript.new()
	fight.add_child(vfx_rays)
	vfx_rays.setup(VfxZauberSkript.Kind.RAYS, von, ziel, 149 * 7919, float(zd["dauer_s"]), float(zd["arrive_share"]), 0.0, hero_fig.position.y)
	vfx_rays.set_progress(0.45)
	vfx_rays.orient_billboards(fight.cam)
	await _warte_bilder(2)
	await RenderingServer.frame_post_draw
	var rays_img: Image = root.get_texture().get_image()
	var rays_pfad := "%s/01_glutstrahlen_vergleich.png" % aus_dir
	rays_img.save_png(rays_pfad)
	print("BILD_GESPEICHERT ", rays_pfad)
	vfx_rays.queue_free()

	# Held wieder in ruhige Kampfhaltung fuer die Beschwoerungseffekte
	if hero_fig.anim and hero_fig.anim.has_animation("Stehen"):
		hero_fig.anim.play("Stehen", 0.0)
	await _warte_bilder(3)

	# 2. Die 3 gedaempften Paket-Effekte ueber TrefferFx.daempfe() am selben Goblin-Ort
	var gesammelt: Array[Dictionary] = []
	for idx: int in KANDIDATEN.size():
		var k_cfg: Dictionary = KANDIDATEN[idx]
		var fx_id := String(k_cfg["id"])
		var fx_pfad := String(k_cfg["pfad"])
		var fx_e: Dictionary = k_cfg["fx"]
		if not ResourceLoader.exists(fx_pfad):
			print("FEHLER_K1_149 Paket fehlt: ", fx_pfad)
			quit(1)
			return
		var sz: PackedScene = load(fx_pfad) as PackedScene
		var fx_node: Node = sz.instantiate()
		TrefferFx.daempfe(fx_id, fx_node, fx_e)
		var lichter_rest := _zaehle_lichter(fx_node)
		print("KANDIDAT %s lichter_nach_daempfe=%d" % [fx_id, lichter_rest])
		if "auto_free" in fx_node:
			fx_node.set("auto_free", false)
		fight.add_child(fx_node)
		var fx3 := fx_node as Node3D
		fx3.position = (gob_fig as Figur).position
		fx3.scale = Vector3.ONE * float(fx_e.get("groesse", 1.0)) * clampf(GOBLIN_HOEHE_M / 1.8, 0.5, 2.0)

		await _warte_kampfzeit(fight, float(k_cfg["zeit_s"]))
		await RenderingServer.frame_post_draw
		var bild: Image = root.get_texture().get_image()
		var einzel_pfad := "%s/%02d_%s_gedaempft.png" % [aus_dir, idx + 2, fx_id]
		bild.save_png(einzel_pfad)
		print("BILD_GESPEICHERT ", einzel_pfad)
		gesammelt.append({"titel": k_cfg["titel"], "bild": bild})

		fx_node.queue_free()
		await _warte_bilder(3)

	await _tafel_bauen(aus_dir, rays_img, gesammelt)
	print("K1_149_FERTIG")
	quit(0)
