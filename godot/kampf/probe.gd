# 348.7: Probekampf wie im Systemmenü des alten Spiels (Skirmish.probe): Held und Söldner der gewählten Klassen auf
# Stufe 3, zwei Heiltränke, gegen das Wolfsrudel (oder Grak, Spinne, Späher). Erste Szene des Prüf-APKs, bis Toms
# Projekt den Kampf aus der Welt aufruft (Kampfort.setup).
extends Control

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Figur = preload("res://kampf/figur.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Signatur = preload("res://kampf/signatur.gd")
const CLASSES := ["FIGHTER", "WIZARD", "ROGUE", "CLERIC"]
const NAMES := {"FIGHTER": "Wachsoldat", "WIZARD": "Zauberlehrling", "ROGUE": "Herumtreiber", "CLERIC": "Klosterschüler"}   # 870.13: Herkunft statt Klasse (held_klassen.py KLASSE_HERKUNFT)
const FOES := {"WOLVES": "Wolfsrudel", "RUDEL": "Wolf mit Jungwölfen", "GRAK": "Grak", "SPIDER": "Riesenspinne und Wolf", "SCOUT": "Goblin-Späher und Goblin", "RATS": "Ratten", "BATS": "Fledermäuse", "GRIMM": "Grimmzahn", "GOBLINS": "Goblins", "SCOUTS": "Goblin-Späher", "SHAMANS": "Goblin-Schamanen", "KOBOLDS": "Kobolde", "BOARS": "Wildschwein", "CENTIPEDES": "Hundertfüßer", "KROGG": "Krogg", "LEECHES": "Riesenegel", "SLUGS": "Säureschnecke", "RATTE": "Ratte", "FLEDERMAUS": "Fledermaus", "SPINNE": "Spinne allein", "SKELETONS": "Skelette", "WIEDERGAENGER3": "Wiedergänger", "GRABHUNDE": "Grabhunde"}
## 1512 (Chef 17.11., 06:54 zu t294.12): Knöpfe des Probekampfs auf Englisch (Testmodus.feinde); Namen wie werte.json „kennungen“ (1473)
const FOES_EN := {"WOLVES": "Wolf pack", "RUDEL": "Wolf with cubs", "GRAK": "Grak", "SPIDER": "Giant spider and wolf", "SCOUT": "Goblin scout and goblin", "RATS": "Rats", "BATS": "Bats", "GRIMM": "Grimfang", "GOBLINS": "Goblins", "SCOUTS": "Goblin scouts", "SHAMANS": "Goblin shamans", "KOBOLDS": "Kobolds", "BOARS": "Boar", "CENTIPEDES": "Centipedes", "KROGG": "Krogg", "LEECHES": "Giant leeches", "SLUGS": "Acid slug", "RATTE": "Rat", "FLEDERMAUS": "Bat", "SPINNE": "Spider alone", "SKELETONS": "Skeletons", "WIEDERGAENGER3": "Revenants", "GRABHUNDE": "Grave hounds"}

var tables: Dictionary
var hero_cls := "FIGHTER"
var merc_cls := "WIZARD"
var foe := "WOLVES"
var rauch := 0     # 1222: Morwens Rauchbündel in der Lage (kampfort.gd setup „rauch“), für den Film gegen Krogg
## 930.7: Proben im Kerbensystem (tests/film_kerbe_9307.gd): Schalter an, Held allein (DESIGN-GLUT.md 10 Stufe 2: Wachsoldat gegen zwei Wölfe)
var kerbe_an := false
var ohne_soeldner := false
var box: VBoxContainer
var fight: Node
## the hero's name on the comparison picture (MarsShot: "Mira")
var still_name := ""


func _ready() -> void:
	tables = Tabellen.lade()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var vs := get_viewport().get_visible_rect().size
	var th := Theme.new()
	th.default_font_size = int(vs.x / 412.0 * 16.0)
	theme = th
	box = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = vs.x * 0.06
	box.offset_right = -vs.x * 0.06
	box.offset_top = vs.y * 0.08
	box.add_theme_constant_override("separation", int(vs.y * 0.012))
	add_child(box)
	_menu()
	for a in OS.get_cmdline_user_args():
		if a == "--kampf":
			_start()
		elif a.begins_with("--bild="):     # Vergleichsbild alt/neu: wie MarsShot (Kleriker, Söldner Kämpfer, Wölfe)
			_still(a.substr(7))


func _still(path: String) -> void:
	hero_cls = "CLERIC"
	still_name = "Mira"
	merc_cls = "FIGHTER"
	if OS.get_environment("SOELDNER") != "":     # SOELDNER=WIZARD: Magier als Söldner (Zauberprobe: Strahl kam aus Miras Schild)
		merc_cls = OS.get_environment("SOELDNER")
	foe = OS.get_environment("GEGNER") if OS.has_environment("GEGNER") else "WOLVES"     # GEGNER=GRIMM, RATS …
	_start.call_deferred(7)
	var schau := OS.get_environment("SCHAU") != ""
	await get_tree().create_timer(1.0 if schau else 2.5).timeout
	# 457.2 (Chef 01.11., 11:49: „unsere Signatur muss sich wiederfinden“): kein Bild ohne Toon-Licht, Tusche nach Licht,
	# Schatten, außer mit Schalter (OHNE_SIGNATUR=1, TUSCHE=0, MASKE …)
	if not Signatur.wache(fight, get_tree(), "Probe"):
		return
	if schau:     # Kurzvideo: gleich anhalten, nicht auf den Zug der Gruppe warten
		if OS.get_environment("OHNEUI") != "" and fight.ui != null:
			fight.ui.visible = false
		if OS.get_environment("SCHAU") == "ort":
			await _ort()
			return
		if OS.get_environment("SCHAU") == "dreh":
			await _dreh()
			return
		await _schau()
		return
	# wie im alten Bild: der Held ist dran, die Knöpfe stehen (höchstens 10 s warten)
	# im Zeitraffer bis zum Zug der Gruppe (die Gegner sind oft zuerst dran; Schritte sonst rund eine Minute)
	Engine.time_scale = 8.0
	var until := Time.get_ticks_msec() + 240000     # unter Last (mehrere Proben zugleich) reichten 60 s nicht: Probe mitten im Zug der Gegner
	while Time.get_ticks_msec() < until and fight and (fight.busy or fight.playing or fight.mars.current().side != "PARTY"):
		await get_tree().process_frame
	Engine.time_scale = 1.0
	if fight:
		print("Dran %s, beschäftigt %s, spielt %s, %d ms" % [fight.mars.current().id, fight.busy, fight.playing, Time.get_ticks_msec()])
	await get_tree().create_timer(0.6).timeout
	# Würfelzeile ganz oder gar nicht (Prüfer Runde 4: „halb ausgeblendet“): beginnt gleich das Ausblenden, abwarten
	var ui = fight.ui
	if ui.roll_shown != null:
		var age: int = Time.get_ticks_msec() - ui.roll_at
		if age > ui.ROLL_MS - 300 and age < ui.ROLL_MS + ui.ROLL_FADE_MS:
			await get_tree().create_timer((ui.ROLL_MS + ui.ROLL_FADE_MS - age + 50) / 1000.0).timeout
	# 296.2: ZUSTAND=1 legt Zustände auf Held und ersten Wolf, um ihre Zeichen zu zeigen
	if OS.get_environment("ZUSTAND") != "":
		var fs: Array = fight.mars.fighters()
		fs[0].status = {"POISON": 2, "BLEED": 3}
		for f in fs:
			if f.side == "FOES" and f.standing():
				f.status = {"STUN": 1, "WEAK": 2}
				break
		# ein verwundeter Wolf, damit der Lebensbalken an der Ansage einen Rest zeigt
		for f in fs:
			if f.side == "FOES" and f.standing() and f.status.is_empty():
				f.hp = maxi(1, f.max_hp * 2 / 5)
				fight.shown.hp[f.id] = f.hp
				break
		fight.shown["status"] = fight.mars._statuses()
		await get_tree().create_timer(0.2).timeout
	# 296.2: SIEG=1 beendet den Kampf als Sieg und zeigt den Endschirm mit dem Lohn
	if OS.get_environment("SIEG") != "":
		fight.test_end(true)
		var stop := Time.get_ticks_msec() + 20000
		while Time.get_ticks_msec() < stop and (fight.busy or fight.playing or not fight.beats.is_empty()):
			await get_tree().process_frame
		await get_tree().create_timer(1.5).timeout
		print("Lohn ", fight.reward.get("lines", []))
	# 348.7: HALTUNG=Lefzen:0.5 hält alle Wölfe in dieser Bewegung an dieser Stelle (Sekunden), für Standbilder der Ruhebewegungen
	var hal := OS.get_environment("HALTUNG")
	# 348.12 Runde 6 (Prüfer 5e: im Blatt ragte der Nachbar abgeschnitten in die Kachel): NUR=gob2 blendet die übrigen Gegner aus
	if OS.get_environment("NUR") != "":
		for id in fight.figures:
			if fight.figures[id].fighter.monster != null and id != OS.get_environment("NUR"):
				fight.figures[id].visible = false
	# 4.4.2 Figurenbild (Sokrates 11.12.: Krogg freistellen, vorn stand der Held): OHNEHELD=1 blendet auch die Helden aus
	if OS.get_environment("OHNEHELD") != "":
		for id: Variant in fight.figures:
			if fight.figures[id].fighter.monster == null:
				fight.figures[id].visible = false
	if hal != "":
		for id in fight.figures:
			var fg = fight.figures[id]
			var hn: String = fg.scharren_name() if hal.get_slice(":", 0) == "Scharren" and fg.has_method("scharren_name") else hal.get_slice(":", 0)
			if fg.anim and fg.anim.has_animation(hn):
				fg.anim.play(hn, 0.0)
				fg.anim.seek(float(hal.get_slice(":", 1)), true)
				fg.anim.pause()
				fg.set_process(false)     # Runde 15: sonst zappelt der Wolf nach 4–9 s (Lefzen/Scharren) oder wechselt in die Hocke
				fg.fidget_at = 0
		await get_tree().create_timer(0.2).timeout
		for id in fight.figures:
			for sk in fight.figures[id].find_children("*", "Skeleton3D", true, false):
				var i: int = sk.find_bone("vpfoteL")
				if i >= 0:
					print("Pfote %s: %s, Kiefer %s" % [id, sk.get_bone_global_pose(i).origin.snapped(Vector3.ONE * 0.01), sk.get_bone_pose_rotation(sk.find_bone("kiefer")).get_euler().snapped(Vector3.ONE * 0.01)])
			for ps in fight.figures[id].find_children("Pfotenschatten", "MeshInstance3D", true, false):
				print("Pfotenschatten %s: %s sichtbar %s, Figur y %.3f" % [id, ps.global_position.snapped(Vector3.ONE * 0.01), ps.is_visible_in_tree(), fight.figures[id].global_position.y])
		await get_tree().create_timer(0.2).timeout
	if hal != "":     # Runde 15: unmittelbar vor dem Bild noch einmal an die Stelle (Kampfablauf kann umgeschaltet haben)
		for id in fight.figures:
			var fg = fight.figures[id]
			var hn: String = fg.scharren_name() if hal.get_slice(":", 0) == "Scharren" and fg.has_method("scharren_name") else hal.get_slice(":", 0)
			if fg.anim and fg.anim.has_animation(hn):
				fg.anim.play(hn, 0.0)
				fg.anim.seek(float(hal.get_slice(":", 1)), true)
				fg.anim.pause()
				if not fg.paws.is_empty():
					fg._paw_shadow_update()
				print("Haltung fest %s: %s" % [id, hn])
	_report_facing()
	_report_cover()
	_report_snout()
	_report_tail()
	if OS.get_environment("MASKE") != "":     # Kobold Runde 3b: Gegner flach magenta, als Maske für die Farbmessung gegen alt
		var mm := StandardMaterial3D.new()
		mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mm.albedo_color = Color(1, 0, 1)
		for id in fight.figures:
			if fig_of(id).fighter.monster != null:
				for mi in fig_of(id).find_children("*", "MeshInstance3D", true, false):
					mi.material_override = mm
	for id in fight.figures:
		var fg = fight.figures[id]
		print("Haltung %s: %s, Ansage %s" % [id, fg.anim.current_animation if fg.anim else "-", fight.shown.intents.get(id, [{}])[0].get("effect", "")])
	if OS.get_environment("NAH") != "":     # NAH=gob2: Nahaufnahme des Kopfes aus Richtung der Kampfkamera (Gesicht prüfen)
		var fg = fight.figures[OS.get_environment("NAH")]
		if OS.get_environment("AUGEPOS") != "":     # 4.4.2 (Sokrates 11.12.): Figur fuers Bild auf freien Weg stellen, x,z in m; sie bleibt dort stehen
			var xz := OS.get_environment("AUGEPOS").split(",")
			fg.set_process(false)
			fg.set_physics_process(false)
			fg.global_position = Vector3(float(xz[0]), fg.global_position.y, float(xz[1]))
			await get_tree().create_timer(0.3).timeout
		var kopf: Vector3 = fg.head() - Vector3(0, 0.12, 0)
		var sk_n := _skeleton(fig_of(OS.get_environment("NAH")))
		if sk_n != null and sk_n.find_bone("neck-neckTop") >= 0:     # Kobold Runde 3d (3c: NAH=gob1 zeigte nur Boden): der Kopf am Halsknochen
			var bn := sk_n.find_bone("neck-neckTop")
			var pn := sk_n.get_bone_global_pose(bn)
			var vn: Vector3 = (sk_n.global_basis * (pn.basis * sk_n.get_bone_global_rest(bn).basis.inverse() * Vector3(0, 0, 1))).normalized()
			kopf = sk_n.global_transform * pn.origin + vn * 0.06 * fg._scale()
		elif sk_n != null and sk_n.find_bone("Head") >= 0 and sk_n.find_bone("neck_01") >= 0:
			# 348.12 r2 (Prüfer Probe 2: NAH=grak zeigte die Brust, der Kopf abgeschnitten): CC0-Gerüst; Kopfmitte eine Halslänge über
			# dem Kopfgelenk, längs des Kopfknochens
			var hp := sk_n.get_bone_global_pose(sk_n.find_bone("Head"))
			var np_ := sk_n.get_bone_global_pose(sk_n.find_bone("neck_01"))
			var hw: Vector3 = sk_n.global_transform * hp.origin
			var hl: float = (hw - sk_n.global_transform * np_.origin).length()
			kopf = hw + (sk_n.global_basis * hp.basis.y).normalized() * hl
		var nah := Camera3D.new()
		fight.add_child(nah)
		nah.fov = 20.0
		var weg: Vector3 = (fight.cam.global_position - kopf).normalized()
		if OS.get_environment("NAHVORN") != "":     # Schamane Runde 3: von vorn auf das Gesicht (Blick des Kopfes, waagerecht)
			var fig = fig_of(OS.get_environment("NAH"))
			weg = fig.global_basis.z.normalized()
			if fig.neck:
				weg = weg.rotated(Vector3.UP, deg_to_rad(float(OS.get_environment("NAHVORN"))))
		var ziel := kopf
		if OS.get_environment("AUGE") != "":     # 4.4.2 (Chef 11.12., 09:26): aufrechte Figuren auf Augenhoehe, waagerecht auf die Mitte
			weg = Vector3(weg.x, 0, weg.z).normalized().rotated(Vector3.UP, deg_to_rad(float(OS.get_environment("AUGEDREH"))))     # AUGEDREH: Grad, z. B. am Schild vorbei
			var hoehe: float = float(OS.get_environment("NAHM")) * 1.55 / 12.0     # NAHM = 12 * Hoehe / 1,55 (figurenbilder.sh)
			ziel = Vector3(kopf.x, kopf.y - hoehe * 0.5, kopf.z)
			nah.fov = 30.0     # Figur etwa halbe Bildhoehe
			var neig := deg_to_rad(float(OS.get_environment("AUGENEIG")))     # AUGENEIG: Grad von oben, ueber das Gras
			weg = (weg * cos(neig) + Vector3.UP * sin(neig)).normalized()
			nah.position = ziel + weg * hoehe * 6.5     # 3,5 fuellte das ganze Bild, 5,5 schnitt den Schild des Goblins ab
			nah.near = hoehe * 6.5 - 1.2     # Gras und Blumen naeher als 1,2 m vor der Figur schneidet die Kamera weg
			nah.look_at(ziel)
		if OS.get_environment("AUGE") == "":
			nah.position = ziel + weg * float(OS.get_environment("NAHM") if OS.get_environment("NAHM") != "" else "1.4")
			nah.look_at(ziel)
			if OS.get_environment("NAHFREI") != "":     # 4.4.2 (Chef 16.12., 08:39 „Kriecher … von Gras und Pflanzen verdeckt“): Gras und Blumen
				_gras_weg(fg.global_position, weg, float(OS.get_environment("NAHFREI")))     # um die Figur und zur Kamera hin nur fuers Bild ausblenden
		nah.make_current()
		fight.ink_ziel = kopf     # 457.2: Tusche wie im Spiel in dieser Nähe (breite Linie, Strichstärke nach Bildbreite)
		if fight.ui != null:     # ui ist CanvasLayer, kein CanvasItem: die Anzeige blieb in der Nahaufnahme stehen
			fight.ui.visible = false
		await get_tree().process_frame
	if OS.get_environment("OHNEUI") != "" and fight.ui != null:     # Vergleichsblatt ohne Kampfanzeige (Schamane Runde 3; ui ist CanvasLayer)
		fight.ui.visible = false
		await get_tree().process_frame
	# 249: EFFEKT=KILL|CRIT|HARD (EFFEKTZIEL=<id>): der erste der Gruppe schlägt den ersten Gegner, Bildfolge ab dem Aufschlag
	# als <bild>-<ms>.png (Zoom, Ruck, Zittern, Blut); BLUT_TREFFER=0..1 wie schwer verwundet
	var fx := OS.get_environment("EFFEKT")
	# Helfer Lauf 126 (Zugleiste „▶ Bertram“, Ring unter dem Söldner, Balken ab 1100 wieder voll): es schlägt, wer dran ist, und
	# der Kampf spielt währenddessen keine weiteren Meldungen ab
	var dran = fight.mars.current() if fight.mars.current().side == "PARTY" else fight.mars.fighters().filter(func(x): return x.side == "PARTY")[0]
	if fx != "" or OS.get_environment("ZAUBER") != "":
		fight.playing = true
	if fx != "":
		var by = dran
		var foes: Array = fight.mars.fighters().filter(func(x): return x.side == "FOES" and x.standing())
		var on = foes[0]
		if OS.get_environment("EFFEKTZIEL") != "":
			on = fight.mars.find(OS.get_environment("EFFEKTZIEL"))
		var lunge: int = fight.figures[by.id].strike(fight.figures[on.id], {"spell": null})
		if OS.get_environment("PFAD") != "":     # Prüfer 3b: Heldin läuft durch Wolf 2 zurück; Abstand am Boden und am Schirm je Bild
			_pfad(fight.figures[by.id], on.id)
		await get_tree().create_timer(lunge * 0.42 / 1000.0).timeout
		# Leben wie nach dem echten Treffer (tödlich 0); die Ansage geht wie im Spiel erst mit der nächsten Meldung „fällt“
		var hp_now := {}
		for id in fight.shown.hp:
			hp_now[id] = fight.shown.hp[id]
		hp_now[on.id] = 0 if fx == "KILL" else maxi(1, int(hp_now[on.id]) - 6)
		fight.shown["hp"] = hp_now
		fight.ui.refresh()
		fight.hit = {"by": by.id, "on": on.id, "w": fx, "t0": fight.clock_ms}
		fight.figures[on.id].hurt(0, fx == "KILL")
		fight.ui.bleed(by.id, on.id, fx == "CRIT", float(OS.get_environment("BLUT_TREFFER")) if OS.get_environment("BLUT_TREFFER") != "" else 0.5, "")
		var t0: float = fight.clock_ms
		for at in [0, 50, 110, 200, 330, 500, 750, 1100, 1600]:
			while fight.clock_ms - t0 < at:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var fp := path.get_basename() + "-%04d.png" % at
			get_viewport().get_texture().get_image().save_png(fp)
			print("Bild ", fp, " Linse ", fight.cam.size, " ", fight.cam.frustum_offset)
		get_tree().quit()
		return
	# 348.7: ZAUBER=FIRE_BOLT,ARROW,… (ZAUBERDANEBEN=1 verfehlt): der erste der Gruppe wirkt auf den ersten Gegner (HEAL, BLESS
	# auf sich), Bildfolge als <bild>-<art>-<ms>.png
	if OS.get_environment("ZAUBER") != "":
		var by2 = dran
		var on2 = fight.mars.fighters().filter(func(x): return x.side == "FOES" and x.standing())[0]
		# Helfer Runde 2: Heilung auf einen Gefährten (sonst sieht man den Wirkenden nicht); Glutstrahlen dreimal, wie im
		# Spiel je Meldung einer (SAY_MS auseinander), Bilder je Strahl
		# Prüfer Runde 3: Bertram (Kämpfer) heilte; Heilung, Beistand, Gleißstrahl wirkt der Kleriker, wie im Spiel
		var party: Array = fight.mars.fighters().filter(func(x): return x.side == "PARTY" and x.standing())
		var cleric: Array = party.filter(func(x): return x.hero != null and x.hero.cls == "CLERIC")
		# Prüfer Runde 3b (Strahl aus der Schildmitte): Funkenpfeil, Arkanpfeil, Glutstrahlen, Glutkugel wirkt der Magier, wie im Spiel
		var wizard: Array = party.filter(func(x): return x.hero != null and x.hero.cls == "WIZARD")
		for kind in OS.get_environment("ZAUBER").split(","):
			by2 = cleric[0] if kind in ["HEAL", "BLESS", "SACRED_FLAME"] and not cleric.is_empty() else dran
			if kind in ["FIRE_BOLT", "MISSILES", "RAYS", "FIREBALL", "BURNING_HANDS"] and not wizard.is_empty():
				by2 = wizard[0]
			var mates: Array = party.filter(func(x): return x.id != by2.id)
			var on_id: String = on2.id
			if kind == "BLESS" or (kind == "HEAL" and mates.is_empty()):
				on_id = by2.id
			elif kind == "HEAL":
				on_id = mates[0].id
			for n in (3 if kind == "RAYS" else 1):
				# 348.7b: Bilder ab dem Loslassen (nach dem Seitenschritt), dazu eines mitten im Schritt
				var t_cast: float = fight.clock_ms
				var step: float = fight.ui.cast(kind, by2.id, on_id, false, OS.get_environment("ZAUBERDANEBEN") != "")
				if step > 0.0 and n == 0:
					var ts: float = fight.clock_ms
					while fight.clock_ms - ts < step * 0.6:
						await get_tree().process_frame
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png(path.get_basename() + "-%s-schritt.png" % kind.to_lower())
					print("Seitenschritt ", kind, " ", by2.id, " %.0f ms, steht bei " % step, fight.figures[by2.id].position, " Platz ", fight.figures[by2.id].home)
				var t1: float = t_cast + step
				while fight.clock_ms < t1:
					await get_tree().process_frame
				for at in ([0, 120, 250, 350, 500, 700] if n == 0 else [120]):
					# 348.7a Runde 7 (Prüfer r6: Feuerpfeil bei 0 ms unsichtbar): das Bild „0 ms“ war das letzte vor dem Wirken (Zauber
					# erst im nächsten Bild gemalt, beim ersten „Tafeln 0 Ecken“, sonst Reste des vorigen); jetzt das erste mit ihm
					while fight.clock_ms - t1 < maxf(at, 1.0):
						await get_tree().process_frame
					await RenderingServer.frame_post_draw
					var fz := path.get_basename() + "-%s%s-%04d.png" % [kind.to_lower(), "" if n == 0 else str(n + 1), at]
					get_viewport().get_texture().get_image().save_png(fz)
					print("Bild ", fz, " Tafeln ", fight.ui.tafel_ecken, " Ecken, ", fight.ui.tafel_us, " µs")
				while fight.clock_ms - t1 < (fight.SAY_MS if kind == "RAYS" and n < 2 else 1000):
					await get_tree().process_frame
		get_tree().quit()
		return
	# 348.13a (Tom: Goblins aufhellen): FILL_REIHE=0,0.3 hält den Kampf an und legt im selben Bild je Mindesthelligkeit der Goblins
	# im Schatten ein Bild ab (figur.gd GOB_FILL)
	if OS.get_environment("FILL_REIHE") != "":
		Engine.time_scale = 0.0
		for v in OS.get_environment("FILL_REIHE").split(","):
			for f in fight.figures.values():
				if f.fighter.monster != null and String(Mars.koerper_of(f.fighter.monster)).begins_with("goblin"):
					for m in f.mats:
						if m is ShaderMaterial:
							(m as ShaderMaterial).set_shader_parameter("fill", float(v))
			for _i in 3: await RenderingServer.frame_post_draw
			var ff := path.get_basename() + "-fill%s.png" % v
			get_viewport().get_texture().get_image().save_png(ff)
			print("Bild ", ff)
		get_tree().quit()
		return
	# 348.13a (Helfer: Fassungen aus getrennten Läufen zeigen verschiedene Augenblicke): TUSCHE_REIHE=1.0,1.6,2.2 hält den Kampf an
	# und legt im selben Bild je Stärke des Umrisses ein Bild ab, dazu eines mit Magenta-Tusche zum Messen
	if OS.get_environment("TUSCHE_REIHE") != "" and not fight._ink_mats.is_empty():
		Engine.time_scale = 0.0
		# Runde 8: SONNE_REIHE=-45,55;-40,70 im selben Augenblick je Sonnenstand (KAMPF_SONNE -65,25 stand am Schirm nur 11° schräg)
		var sonnen: Array = [""] if OS.get_environment("SONNE_REIHE") == "" else Array(OS.get_environment("SONNE_REIHE").split(";"))
		for so in sonnen:
			if so != "":
				var sv: PackedStringArray = so.split(",")
				fight._sun.rotation_degrees = Vector3(float(sv[0]), float(sv[1]), 0)
				fight._ink_licht()
				var lv: Vector3 = fight.cam.global_transform.basis.inverse() * fight._sun.global_transform.basis.z
				print("Sonne ", so, " Schirm ", Vector2(lv.x, -lv.y).normalized())
			for v in OS.get_environment("TUSCHE_REIHE").split(","):
				for mag in [false, true]:
					for m in fight._ink_mats:
						m.set_shader_parameter("umriss_dick", float(v))
						m.set_shader_parameter("ink", Color(1, 0, 1) if mag else Color(0.07, 0.05, 0.04))
					for _i in 3: await RenderingServer.frame_post_draw
					var fv := path.get_basename() + "-%s%s%s.png" % ["" if so == "" else "s" + so.replace(",", "_") + "-", v, "-m" if mag else ""]
					get_viewport().get_texture().get_image().save_png(fv)
					print("Bild ", fv)
				# Runde 9 (TUSCHE_TEIL=1): je Durchgang eine Farbe (Welt magenta, Held cyan, Gegner gelb), hell = breites Band, halb = Kante
				if OS.get_environment("TUSCHE_TEIL") != "":
					var farben := [Color(1, 0, 1), Color(0, 1, 1), Color(1, 1, 0)]
					for i in fight._ink_mats.size():
						fight._ink_mats[i].set_shader_parameter("ink", farben[mini(i, 2)])
						fight._ink_mats[i].set_shader_parameter("dbg", 1.0)
					for _i in 3: await RenderingServer.frame_post_draw
					var ft := path.get_basename() + "-%s%s-t.png" % ["" if so == "" else "s" + so.replace(",", "_") + "-", v]
					get_viewport().get_texture().get_image().save_png(ft)
					print("Bild ", ft)
					for m in fight._ink_mats:
						m.set_shader_parameter("dbg", 0.0)
						m.set_shader_parameter("ink", Color(0.07, 0.05, 0.04))
		if OS.get_environment("TUSCHE_TEIL") != "":
			_report_rects()
			# Runde 9 (Helfer: untere Hälfte des Langschwerts dunkel, keine Tusche): Bild ohne Schlagschatten der Gruppe und eines
			# ohne Sonnenschatten überhaupt, je mit Helligkeit der Klinge
			var aus: Array = []
			for id in fight.figures:
				if fig_of(id).fighter.side == "PARTY":
					for mi in fig_of(id).find_children("*", "MeshInstance3D", true, false):
						if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
							aus.append([mi, mi.cast_shadow])
							mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for _i in 3: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(path.get_basename() + "-ohne_gruppenschatten.png")
			fight._sun.shadow_enabled = false
			for _i in 3: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(path.get_basename() + "-ohne_schatten.png")
			print("Bild ohne Schatten (", aus.size(), " Teile)")
		get_tree().quit()
		return
	await RenderingServer.frame_post_draw
	if OS.get_environment("HELL") != "":     # 507 Messlauf ohne Bild (bild=nein): Helligkeit statt Standbild
		_hell_mess()
		get_tree().quit()
		return
	get_viewport().get_texture().get_image().save_png(path)
	print("Bild ", path)
	get_tree().quit()


## 507 (Prüfer Lauf 234: Halle und Teich fast schwarz, Wölfe verschwinden, Teich und Lager ohne Inhalt): Helligkeit (Luma 0–255)
## der Szene, je Figur (Rechteck ihrer Netze) gegen den Grund daneben, Bodenschatten unter den Füßen gegen den Boden daneben, und
## je Merkpunkt (hoehle-info-<ort>.json „merk“: Teich, Feuer, Kisten, Pilze …) gegen seine Umgebung. Kein Bild wird gespeichert.
func _hell_mess() -> void:
	var img := get_viewport().get_texture().get_image()
	# Messlauf 238: Bild 540 breit, Schirmkoordinaten (scene_rect, unproject) in der Grundgröße 1080; alles ins Bild umrechnen
	var kb: float = img.get_width() / get_viewport().get_visible_rect().size.x
	var sr: Rect2 = fight.scene_rect()
	sr = Rect2(sr.position * kb, sr.size * kb)
	print("HELL Bild %s, Schirm %s, Faktor %.2f" % [img.get_size(), get_viewport().get_visible_rect().size, kb])
	var tag := "%s/%s Licht %s%s" % [fight.ort, fight.platz, OS.get_environment("HOEHLE_LICHT") if OS.get_environment("HOEHLE_LICHT") != "" else "Vorgabe",
		" Nebel alt" if OS.get_environment("HOEHLE_NEBEL") == "alt" else ""]
	var werte: Array = []
	for y: int in range(int(sr.position.y), int(sr.end.y), 3):
		for x: int in range(0, img.get_width(), 3):
			werte.append(_luma(img, x, y))
	werte.sort()
	var n := werte.size()
	# 507 Lauf 287 (Prüfer: 44 % fast schwarz): Anteil der Szene unter 12 von 255, oben (erstes Drittel) und unten (letztes) getrennt
	var schwarz := 0
	for w: float in werte:
		if w < 12.0:
			schwarz += 1
	print("HELL %s Szene: p10 %.0f, p50 %.0f, p90 %.0f, Mittel %.1f, fast schwarz %.0f %%, oben %.0f %%, unten %.0f %%" % [tag, werte[n / 10],
		werte[n / 2], werte[n * 9 / 10], _mittel(werte), 100.0 * schwarz / n, _schwarz_anteil(img, sr, 0.0, 0.33), _schwarz_anteil(img, sr, 0.67, 1.0)])
	for id: Variant in fight.figures:
		var fg: Node3D = fight.figures[id]
		if not fg.visible:
			continue
		var lo := Vector2(1e9, 1e9)
		var hi := Vector2(-1e9, -1e9)
		for mi: MeshInstance3D in fg.find_children("*", "MeshInstance3D", true, false):
			if not mi.is_visible_in_tree() or mi.mesh == null or mi.name in ["Bodenschatten", "Pfotenschatten"]:
				continue
			var bb: AABB = mi.global_transform * mi.get_aabb()
			for k: int in 8:
				var q: Vector2 = fight.cam.unproject_position(bb.get_endpoint(k))
				lo = lo.min(q)
				hi = hi.max(q)
		var r := Rect2(lo * kb, (hi - lo) * kb).intersection(Rect2(Vector2.ZERO, Vector2(img.get_size())))
		var innen := _feld(img, r.grow(-r.size.x * 0.2))
		var links := _feld(img, Rect2(r.position.x - r.size.x * 0.5, r.position.y, r.size.x * 0.4, r.size.y))
		var rechts := _feld(img, Rect2(r.end.x + r.size.x * 0.1, r.position.y, r.size.x * 0.4, r.size.y))
		var fuss: Vector2 = fight.screen_of(fg.position) * kb
		var schatten := _feld(img, Rect2(fuss - Vector2(6, 3), Vector2(12, 6)))
		var boden := (_feld(img, Rect2(fuss + Vector2(-r.size.x * 0.9, -3), Vector2(12, 6))) + _feld(img, Rect2(fuss + Vector2(r.size.x * 0.9 - 12, -3), Vector2(12, 6)))) / 2.0
		print("HELL %s Figur %s: innen %.1f, Grund links %.1f, rechts %.1f; unter den Füßen %.1f, Boden daneben %.1f (Rechteck %d,%d-%d,%d)" % [
			tag, id, innen, links, rechts, schatten, boden, r.position.x, r.position.y, r.end.x, r.end.y])
	var ip := "res://kampf/daten/hoehle-info-%s.json" % fight.platz
	if fight.ort == "hoehle" and FileAccess.file_exists(ip):
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ip))
		for m: Dictionary in info.get("merk", []):
			var w: Vector3 = fight.forest.to_global(Vector3(m.pos[0], m.pos[1], m.pos[2]))
			var q: Vector2 = fight.cam.unproject_position(w) * kb
			var kern := _feld(img, Rect2(q - Vector2(5, 5), Vector2(10, 10)))
			var um := (_feld(img, Rect2(q + Vector2(-30, -5), Vector2(10, 10))) + _feld(img, Rect2(q + Vector2(20, -5), Vector2(10, 10))) +
				_feld(img, Rect2(q + Vector2(-5, -30), Vector2(10, 10))) + _feld(img, Rect2(q + Vector2(-5, 20), Vector2(10, 10)))) / 4.0
			print("HELL %s Merk %s bei %d,%d: %.1f, Umgebung %.1f" % [tag, m.name, q.x, q.y, kern, um])


func _schwarz_anteil(img: Image, sr: Rect2, von: float, bis: float) -> float:
	var n := 0
	var s := 0
	for y: int in range(int(sr.position.y + sr.size.y * von), int(sr.position.y + sr.size.y * bis), 3):
		for x: int in range(0, img.get_width(), 3):
			n += 1
			if _luma(img, x, y) < 12.0:
				s += 1
	return 100.0 * s / maxf(n, 1.0)


static func _luma(img: Image, x: int, y: int) -> float:
	var c := img.get_pixel(clampi(x, 0, img.get_width() - 1), clampi(y, 0, img.get_height() - 1))
	return (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) * 255.0


static func _mittel(a: Array) -> float:
	var s := 0.0
	for v: float in a:
		s += v
	return s / maxf(a.size(), 1)


static func _feld(img: Image, r: Rect2) -> float:
	var s := 0.0
	var n := 0
	for y in range(int(r.position.y), int(r.end.y)):
		for x in range(int(r.position.x), int(r.end.x)):
			s += _luma(img, x, y)
			n += 1
	return s / maxf(n, 1)


## 348.12f, 368 (Chef 26.10., 16:23: Bewegungen als Kurzvideo): SCHAU=1 hält den Kampf an und spielt allen Gegnern dieselbe
## Bewegung nacheinander vor, Name oben (SCHAU_TITEL davor); mit --write-movie aufgenommen, Godot beendet sich am Ende
const SCHAU := [["Stehen", "Stehen"], ["Gehen", "Gehen"], ["Hocke", "Hocke"], ["Sprung", "Sprung"], ["Biss", "Biss"], ["Hieb", "Hieb"],
		["Treffer", "Treffer"], ["Ausweichen", "Ausweichen"], ["Lefzen", "Lefzen"], ["Drohen", "Drohen"], ["Tod", "Tod"]]

func _schau() -> void:
	fight.set_process(false)
	var foes: Array = []
	for id in fight.figures:
		var fg = fight.figures[id]
		fg.set_process(false)
		if fg.fighter.monster != null and fg.anim:
			foes.append(fg)
	var cl := CanvasLayer.new()
	add_child(cl)
	var lb := Label.new()
	var vs := get_viewport().get_visible_rect().size
	lb.position = Vector2(vs.x * 0.05, vs.y * 0.05)
	lb.add_theme_font_size_override("font_size", int(vs.x / 14.0))
	lb.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", int(vs.x / 90.0))
	cl.add_child(lb)
	var titel := OS.get_environment("SCHAU_TITEL")
	# Kobold auf gekauftem Körper (Chef 10.12., 14:46: Bewegungen zur Abnahme): SCHAU_NAH=<m> stellt die Kamera so nah an den Gegner
	# SCHAU_ZIEL (Vorgabe gob1), ganzer Körper, aus Richtung der Kampfkamera, um SCHAU_WINKEL Grad um die Hochachse gedreht
	var nah: Camera3D = null
	var zsk: Skeleton3D = null
	if OS.get_environment("SCHAU_NAH") != "":
		var zid := OS.get_environment("SCHAU_ZIEL") if OS.get_environment("SCHAU_ZIEL") != "" else "gob1"
		zsk = _skeleton(fig_of(zid)) if fight.figures.has(zid) else null
		if zsk != null and zsk.find_bone("Head") >= 0:
			nah = Camera3D.new()
			fight.add_child(nah)
			nah.fov = 20.0
			nah.make_current()
			if OS.get_environment("SCHAU_ALLEIN") != "":
				for fg in foes:
					fg.visible = fg == fight.figures[zid]
	# 348.12f Restrunde: SCHAU_LISTE=Biss,Sprungbiss,… zeigt diese Bewegungen statt der festen Folge
	var liste: Array = SCHAU
	if OS.get_environment("SCHAU_LISTE") != "":
		liste = []
		for nm in OS.get_environment("SCHAU_LISTE").split(","):
			liste.append([nm, nm])
	for z in liste:
		var nm: String = z[0]
		var lang := 0.0
		for fg in foes:
			fg.down = nm == "Tod"     # wie die(): liegend ohne Pfotenschatten
			if fg.anim.has_animation(nm):
				fg.anim.play(nm, 0.15)
				fg.anim.seek(0.0, true)
				lang = maxf(lang, fg.anim.get_animation(nm).length)
		if lang == 0.0:
			print("Schau: %s fehlt" % nm)
			continue
		lb.text = (titel + ": " if titel != "" else "") + z[1]
		if nah != null and z == liste[0]:     # einmal ausrichten, wenn die Figur in der ersten Bewegung steht (Kopfgelenk, SCHAU_TIEF m darunter)
			await get_tree().process_frame
			await get_tree().process_frame
			var mitte: Vector3 = zsk.global_transform * zsk.get_bone_global_pose(zsk.find_bone("Head")).origin - Vector3(0, float(OS.get_environment("SCHAU_TIEF")), 0)
			var weg: Vector3 = (fight.cam.global_position - mitte).normalized().rotated(Vector3.UP, deg_to_rad(float(OS.get_environment("SCHAU_WINKEL"))))
			nah.global_position = mitte + weg * float(OS.get_environment("SCHAU_NAH"))
			nah.look_at(mitte)
			fight.ink_ziel = mitte
			print("Schau nah: Mitte %s" % mitte)
		# 348.12f r7 (Prüfer r6: „Ausweichen zurück“ rechts abgeschnitten): Schrift so klein, dass der Titel in 90 % der Breite passt
		var fs := int(vs.x / 14.0)
		while fs > 12 and lb.get_theme_font("font").get_string_size(lb.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > vs.x * 0.9:
			fs -= 2
		lb.add_theme_font_size_override("font_size", fs)
		var loop: bool = foes[0].anim.get_animation(nm).loop_mode != Animation.LOOP_NONE if foes[0].anim.has_animation(nm) else false
		var warte := clampf(lang, 1.6, 2.4) if loop else clampf(lang + 0.3, 0.8, 3.0)
		print("Schau %s: %.2f s, gezeigt %.2f s, Bild %d" % [nm, lang, warte, Engine.get_process_frames()])
		# 348.7 (Helfer 26.10., Film Lauf 118: beim Tod der Ratte blieben die Pfotenschatten stehen): die Figuren laufen hier
		# ohne _process, die Pfotenschatten darum je Bild von Hand nachführen
		var t_ende := get_tree().create_timer(warte)
		var bild := 0
		while t_ende.time_left > 0.0:
			for fg: Variant in foes:
				if not fg.paws.is_empty():
					fg._paw_shadow_update()
				if OS.get_environment("RUTE_MESS") != "" and fg == foes[0]:
					_rute_mess(fg, nm, bild)
					_pfoten_mess(fg, nm, bild)
				# 348.12 Runde 5 (Prüfer sah den Hieb anders, als das GLB misst): SCHAU_MESS=1 schreibt je Bild Griff, Klingenachse und
				# Spitze der Waffe in der Figur (+Z vorn, +Y oben, +X links), in m über dem Boden
				if OS.get_environment("SCHAU_MESS") != "" and fg == foes[0]:
					for w in fg.find_children("Waffe", "", true, false):
						var inv: Transform3D = fg.global_transform.affine_inverse()
						var g: Vector3 = inv * (w as Node3D).global_position
						var ax: Vector3 = (fg.global_transform.basis.inverse() * (w as Node3D).global_transform.basis.y).normalized()
						var kopf := Vector3.ZERO
						for sk in fg.find_children("*", "Skeleton3D", true, false):
							var hb: int = (sk as Skeleton3D).find_bone("Head")
							if hb >= 0:
								kopf = inv * ((sk as Skeleton3D).global_transform * (sk as Skeleton3D).get_bone_global_pose(hb).origin)
						print("Mess %s %2d Griff %s Achse %s Kopf %s" % [nm, bild, g.snapped(Vector3.ONE * 0.01), ax.snapped(Vector3.ONE * 0.01), kopf.snapped(Vector3.ONE * 0.01)])
						# am Schirm (px): Griff, Spitze (Säbel 0,52 m), Kopfmitte; sichtbare Klingenlänge und Abstand Griff–Kopf
						var cam := get_viewport().get_camera_3d()
						var gw: Vector3 = (w as Node3D).global_position
						var tw: Vector3 = gw + (w as Node3D).global_transform.basis.y.normalized() * 0.52
						var kw: Vector3 = fg.global_transform * (kopf + Vector3(0, 0.1, 0))
						var gs := cam.unproject_position(gw); var ts := cam.unproject_position(tw); var ks := cam.unproject_position(kw)
						print("Schirm %s %2d Griff %s Spitze %s Kopf %s Klinge %.0f px, Griff-Kopf %.0f px" % [nm, bild, gs.round(), ts.round(), ks.round(), gs.distance_to(ts), gs.distance_to(ks)])
					if bild == 0:
						for f2 in foes:
							var c: Vector3 = (f2.global_transform.affine_inverse() * get_viewport().get_camera_3d().global_position).normalized()
							print("Mess Kamera in der Figur %s %s" % [f2.name, c.snapped(Vector3.ONE * 0.01)])
			if OS.get_environment("SCHAU_MESS") != "":     # Helfer: die Helden springen mitten im Hieb kurz in eine andere Haltung
				for id in fight.figures:
					var hf = fight.figures[id]
					if hf.fighter.monster == null and hf.anim:
						print("Held %s %s %2d %s %.2f %s" % [hf.name, nm, bild, hf.anim.current_animation, hf.anim.current_animation_position, hf.position.snapped(Vector3.ONE * 0.01)])
			bild += 1
			await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout
	get_tree().quit()


## 348.12 Gestalt (Chef 28.10., 08:09: „Nahaufnahme auf Augenhöhe, ganzer Körper, drehend auf der Stelle“): SCHAU=dreh zeigt jeden
## Gegner allein auf der Lichtung im Spiellicht mit Tusche, Kamera waagerecht auf Augenhöhe, Linse nach unten verschoben, so dass der
## ganze Körper 80 % der Bildhöhe füllt (15–95 %, darüber Titel und Zeile); eine volle Drehung in DREH_S Sekunden (Stehen läuft), danach der Kopf nah, noch eine Drehung.
## SCHAU_TITEL oben, DREH_ZEILE darunter (Modell, Texturen); DREH_BILDER=<ordner>: Standbilder bei 0°, 45°, 90°, 180° und Kopf 0°, 30°
func _dreh() -> void:
	var bis0 := Time.get_ticks_msec() + 15000
	while fight.playing and Time.get_ticks_msec() < bis0:
		await get_tree().process_frame
	fight.playing = true     # keine Meldungen der Regeln mehr; _process des Kampforts läuft weiter (Tusche nach Licht)
	var foes: Array = []
	for id in fight.figures:
		var fg = fight.figures[id]
		fg.set_process(false)
		if fg.fighter.monster != null:
			foes.append(fg)
		fg.visible = false
	var cam: Camera3D = fight.cam
	var vs := get_viewport().get_visible_rect().size
	var cl := CanvasLayer.new()
	add_child(cl)
	var lb := Label.new()     # oben der Titel, darunter klein Modell und Texturen (r2, Prüfer r1: unten lag die Zeile über den Füßen)
	lb.position = Vector2(vs.x * 0.04, vs.y * 0.02)
	lb.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", int(vs.x / 90.0))
	lb.add_theme_font_size_override("font_size", int(vs.x / 16.0))
	cl.add_child(lb)
	var lz := Label.new()
	lz.position = Vector2(vs.x * 0.04, vs.y * 0.075)
	lz.size = Vector2(vs.x * 0.92, vs.y * 0.07)
	lz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lz.add_theme_color_override("font_color", Color(0.92, 0.88, 0.80))
	lz.add_theme_color_override("font_outline_color", Color.BLACK)
	lz.add_theme_constant_override("outline_size", int(vs.x / 120.0))
	lz.add_theme_font_size_override("font_size", int(vs.x / 34.0))
	cl.add_child(lz)
	var titel := OS.get_environment("SCHAU_TITEL")
	var zeile := OS.get_environment("DREH_ZEILE")
	var dauer := float(OS.get_environment("DREH_S")) if OS.get_environment("DREH_S") != "" else 8.0
	var ordner := OS.get_environment("DREH_BILDER")
	var mitte: Vector3 = fight._ground(0, 0)
	# von der Seite der Kampfkamera her (dort ist die Lichtung frei), Bild 0° zeigt die Figur von vorn
	var vorn: Vector3 = cam.global_position - mitte
	vorn.y = 0.0
	vorn = vorn.normalized()
	var grund := atan2(vorn.x, vorn.z)
	for fg in foes:
		fg.visible = true
		fg.position = mitte
		fg.rotation = Vector3(0, grund, 0)
		if fg.anim and fg.anim.has_animation("Stehen"):
			fg.anim.play("Stehen")
		await get_tree().process_frame
		# Ausmaß der Figur im Stehen (alle Netze, auch die Waffe), Augenhöhe = 93 % der Körperhöhe ohne Waffe
		var lo := INF; var hi := -INF; var hk := -INF
		for mi in fg.find_children("*", "MeshInstance3D", true, false):
			var ab: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
			lo = minf(lo, ab.position.y); hi = maxf(hi, ab.end.y)
			if not String(mi.get_path()).contains("Waffe"):
				hk = maxf(hk, ab.end.y)
		var boden := mitte.y
		var koerper := hk - boden
		var auge := boden + koerper * 0.93
		var hoch := hi - minf(lo, boden)
		print("Dreh %s: Boden %.2f, Scheitel %.2f, mit Waffe %.2f, Augen %.2f, Maßstab %.2f" % [fg.name, boden, hk, hi, auge, fg._scale()])
		if fg == foes[0]:     # r2 (Prüfer r1: Sekunde 1 zeigte den Kampf): ab hier schneidet das Probeskript den Film
			print("Dreh Start Bild %d" % Engine.get_frames_drawn())
		for teil in [["ganz", hoch / 0.80, boden + hoch * 0.5 + 0.05 * hoch / 0.80], ["kopf", koerper * 0.36, boden + koerper * 0.86]]:
			var fov := 24.0
			var weit: float = teil[1] / (2.0 * tan(deg_to_rad(fov / 2.0)))
			var hz: float = auge if teil[0] == "ganz" else teil[2]
			cam.position = mitte + Vector3(0, hz - mitte.y, 0) + vorn * weit
			cam.look_at(Vector3(mitte.x, hz, mitte.z))
			cam.size = 2.0 * cam.near * tan(deg_to_rad(fov / 2.0))
			cam.frustum_offset = Vector2(0, (float(teil[2]) - hz) * cam.near / weit)
			fight.base_size = cam.size
			fight.base_off = cam.frustum_offset
			lb.text = titel + (" (Kopf nah)" if teil[0] == "kopf" else "")
			lz.text = zeile
			lz.visible = teil[0] == "ganz"
			var t := 0.0
			var lang := dauer if teil[0] == "ganz" else dauer * 0.75
			var bilder := [0.0, 45.0, 90.0, 180.0] if teil[0] == "ganz" else [0.0, 30.0]
			while t < lang:
				var grad := 360.0 * t / lang
				fg.rotation.y = grund + deg_to_rad(grad)
				if ordner != "" and not bilder.is_empty() and grad >= bilder[0]:
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/dreh-%s-%s-%03d.png" % [ordner, fg.name, teil[0], int(bilder[0])])
					bilder.pop_front()
				await get_tree().process_frame
				t += get_process_delta_time()
		if fg != foes[-1]:
			fg.visible = false
	get_tree().quit()     # r2 (Prüfer r1: letzte Sekunde ohne Figur): gleich beenden


## 348.12f (Chef 27.10., 18:01, Archiv: „Bewegungen mit Ortswechsel im Kampfort, nicht auf der Stelle“): SCHAU=ort spielt Gegner 1
## die Wege vor, wie figur.gd sie im Kampf fährt (glide_to, strike, dodge, hurt, die): aus der Tiefe auf den Platz, Biss, Ausweichen
## zur Seite und zurück, Sprung, Treffer der Heldin, Platzwechsel, Tod. Die Regeln laufen nicht. SCHAU_MESS=1: je Bild Ort, Schnauze
## gegen das Ziel (Abstand zum Rand, Winkel am Boden)
func _ort() -> void:
	# Uhr, Kamera und Gras laufen, Meldungen der Regeln nicht: die laufende zu Ende, danach jede verwerfen (Lauf 1: die Regeln
	# ließen Ratte 1 mitten in der Probe beißen und hocken)
	var bis0 := Time.get_ticks_msec() + 15000
	while fight.playing and Time.get_ticks_msec() < bis0:
		await get_tree().process_frame
	fight.playing = true
	var cl := CanvasLayer.new()
	add_child(cl)
	var lb := Label.new()
	var vs := get_viewport().get_visible_rect().size
	lb.position = Vector2(vs.x * 0.05, vs.y * 0.05)
	lb.add_theme_font_size_override("font_size", int(vs.x / 16.0))
	lb.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", int(vs.x / 90.0))
	cl.add_child(lb)
	var titel := OS.get_environment("SCHAU_TITEL")
	# 348.12 Grak (Chef 27.10., 18:01 „mit Ortswechsel“ gilt für jedes Modell): ORT_ID=grak spielt diesen Gegner statt wolf1
	var oid := OS.get_environment("ORT_ID") if OS.get_environment("ORT_ID") != "" else "wolf1"
	var rat = fig_of(oid)
	var held = fig_of("hero")
	for id in fight.figures:     # die übrigen Gegner sehen zu (Gegner 1 steht sonst hinter ihnen)
		if fight.figures[id].fighter.monster != null and id != oid:
			fight.figures[id].aim = held
	var h0: Vector3 = rat.home
	var mess := OS.get_environment("SCHAU_MESS") != ""
	var warte := func(s: float) -> void:
		var bis: float = fight.clock_ms + s * 1000.0
		while fight.clock_ms < bis:
			fight.playing = true
			fight.beats_lock.lock()
			fight.beats.clear()
			fight.beats_lock.unlock()
			if mess:
				_ort_mess(rat, held)
			_ort_bild += 1
			await get_tree().process_frame
	var zeig := func(nm: String) -> void:
		if mess:
			_pfoten_bilanz(rat)
		_ort_schritt = nm
		_ort_bild = 0
		lb.text = (titel + ": " if titel != "" else "") + nm
		# 387 r5 (Prüfer: „Hundertfüßer: Ausweichen zurü“ rechts abgeschnitten): wie in SCHAU=1 in 90 % der Breite
		var fs := int(vs.x / 16.0)
		while fs > 12 and lb.get_theme_font("font").get_string_size(lb.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > vs.x * 0.9:
			fs -= 2
		lb.add_theme_font_size_override("font_size", fs)
		print("Ort %s ab %.0f ms" % [nm, fight.clock_ms])
	# Start des Anlaufs 3 m hinter dem Platz, frei von den anderen (Prüfer Lauf 148: genau dahinter steckte das Hinterteil im Kopf der
	# hinteren Ratte), schon vom ersten Bild an dort (Lauf 148: Sprung um 3 m beim Start des Anlaufs)
	if mess:
		_ort_mess(rat, held)     # Schnauze in Ruhe am Platz eichen (footprint gilt für den Platz)
	var start: Vector3 = h0 + fight.facing(true) * -3.0
	for wi in [0, 25, -25, 45, -45, 65, -65]:
		var c: Vector3 = h0 + (fight.facing(true) * -3.0).rotated(Vector3.UP, deg_to_rad(wi))
		var frei := true
		for id in fight.figures:
			var o = fight.figures[id]
			if o != rat and Vector2(o.position.x - c.x, o.position.z - c.z).length() < o.body_r() + rat.body_r() + 0.5:
				frei = false
		if frei:
			start = c
			break
	rat.position = start
	rat.home = start
	rat._face(h0 - start)
	await warte.call(0.4)
	zeig.call("Anlauf")
	rat.glide_to(h0, true)
	await warte.call(2.2)
	# 387 r3 (Prüfer r2: Huhn rutscht beim Fressen über den Boden): Huhn und Kaninchen brauchen für 3 m 3,9–4,8 s, das Fressen begann
	# nach 2,2 s mitten im Lauf; bis es angekommen ist, höchstens 8 s
	var bis_a: float = fight.clock_ms + 8000.0
	while rat.tween and rat.tween.is_running() and fight.clock_ms < bis_a:
		await warte.call(0.1)
	if OS.get_environment("SCHAU_DORF") != "":     # 387 Runde 2: Dorftiere (Rind, Ziege, Huhn, Kaninchen) kämpfen nicht: fressen, Platzwechsel, Tod
		zeig.call("Fressen")
		rat._play("Fressen", 0.2)
		await warte.call(minf(rat.anim.get_animation("Fressen").length, 4.0) if rat.anim and rat.anim.has_animation("Fressen") else 1.0)
		rat._idle()
		await _ort_rest(rat, held, h0, zeig, warte)
		return
	if rat.anim and not rat.anim.has_animation("Biss") and rat.anim.has_animation("Hieb"):     # 348.12 Grak: Zweibeiner ohne Sprung
		zeig.call("Stehen")
		await warte.call(2.0)
		zeig.call("Hieb")
		rat.announce(null, held)
		await warte.call(0.4)
		var mh: int = rat.strike(held, {"spell": null})
		held.hurt(int(mh * 0.42), false)
		await warte.call(rat.busy_ms / 1000.0 + 0.6)
		for nm in ["Ausweichen", "Ausweichen links"]:     # 348.12 nachbessern (Chef 15:23): Seitenlauf der UAL Pro, dann heim
			if rat.weg.has(nm):
				zeig.call(nm)
				rat.dodge(0, nm)
				await warte.call(1.0)
				var bis_w: float = fight.clock_ms + 6000.0
				while rat.tween and rat.tween.is_running() and fight.clock_ms < bis_w:
					await warte.call(0.1)
				await warte.call(0.4)
		zeig.call("Treffer")
		mh = held.strike(rat, {"spell": null})
		rat.hurt(int(mh * 0.42), false)
		await warte.call(held.busy_ms / 1000.0 + 0.6)
		await _ort_rest(rat, held, h0, zeig, warte)
		return
	zeig.call("Biss")
	rat.announce(null, held)
	await warte.call(0.4)
	var ms: int = rat.strike(held, {"spell": null})
	held.hurt(int(ms * 0.42), false)
	await warte.call(rat.busy_ms / 1000.0 + 0.6)
	for nm in ["Ausweichen", "Ausweichen zurück"]:
		zeig.call(nm)
		rat.dodge(0, nm)
		await warte.call(3.4)     # mit Umdrehen (TURN_DPS_TRITT, r4: 180° in 0,75 s)
	zeig.call("Sprung")
	rat.announce({"effect": "POUNCE"}, held)
	await warte.call(1.0)
	ms = rat.strike(held, {"spell": null})
	held.hurt(int(ms * 0.42), false)
	await warte.call(rat.busy_ms / 1000.0 + 0.6)
	zeig.call("Treffer")
	ms = held.strike(rat, {"spell": null})
	rat.hurt(int(ms * 0.42), false)
	await warte.call(held.busy_ms / 1000.0 + 0.6)
	await _ort_rest(rat, held, h0, zeig, warte)


## Platzwechsel (weg und zurück), Tod
func _ort_rest(rat, held, h0: Vector3, zeig: Callable, warte: Callable) -> void:
	var mess := OS.get_environment("SCHAU_MESS") != ""
	var ms := 0
	zeig.call("Platzwechsel")
	# Kaufwolf r1 (Prüfer: Platz (1,1) liegt beim Wolf zwischen zwei Rudelwölfen, Wolf in Wolf 20–35 cm): Ziel 2,4 m zur Seite oder
	# nach hinten in der Richtung, deren Weg und Ziel am weitesten von den anderen frei sind (im Kampf wechselt er nur auf freie Plätze)
	var pw: Vector3 = fight._spot_pos(rat.fighter, Vector2i(1, 1))
	var luft := -INF
	for wi in range(-90, 91, 15):     # zur Seite oder nach hinten, nicht auf die Gruppe zu
		var c: Vector3 = h0 + (fight.facing(true) * -2.4).rotated(Vector3.UP, deg_to_rad(wi))
		var g: float = rat._seg_gap(h0, c, null)
		if g > luft:
			luft = g
			pw = c
	print("Ort Platzwechsel nach %.2f,%.2f, Luft %.2f m" % [pw.x, pw.z, luft])
	# 387 Runde 2: bis es angekommen ist (Hundertfüßer 0,35 m/s; vorher fest 2,4 s), höchstens 9 s
	for ziel in [pw, h0]:
		rat.glide_to(ziel, true)
		await warte.call(0.6)
		var bis: float = fight.clock_ms + 8400.0
		while rat.tween and rat.tween.is_running() and fight.clock_ms < bis:
			await warte.call(0.1)
		await warte.call(0.3)
	zeig.call("Tod")
	ms = held.strike(rat, {"spell": null})
	rat.hurt(int(ms * 0.42), true)
	# 348.12: Grak bleibt liegen (Tod 2,5 s); bis er liegt und noch kurz danach
	var td: float = rat.anim.get_animation("Tod").length if rat.anim and rat.anim.has_animation("Tod") else 0.0
	await warte.call(maxf(held.busy_ms / 1000.0 + 1.8, ms * 0.42 / 1000.0 + td + 1.2))
	if mess:
		_pfoten_bilanz(rat)
	get_tree().quit()


func _ort_mess(rat, ziel) -> void:
	var schritt := _ort_schritt
	var bild := _ort_bild
	var sk: Skeleton3D = _skeleton(rat)
	if sk == null:
		return
	var kb := sk.find_bone("kopf")
	var hb := sk.find_bone("hals")
	if kb < 0 or hb < 0:     # 387 r3: Kauftiere ohne „kopf“/„hals“: Bewegung, Ort, Drehung je Bild (Kaninchen gleitet sitzend)
		print("Ortlauf %s %3d %s %.2f Ort %.2f,%.2f Gier %.1f° tween %s" % [schritt, bild, rat.anim.current_animation if rat.anim else "-",
			rat.anim.current_animation_position if rat.anim and rat.anim.current_animation != "" else 0.0, rat.position.x, rat.position.z,
			rad_to_deg(rat.rotation.y), rat.tween != null and rat.tween.is_running()])
		print("Hülle %s %3d %s Pfotenhalt %s" % [schritt, bild, _huelle(rat), "-" if rat.halt == null else "wirkt" if rat.halt.wirkt else "aus"])
		return
	var kopf: Vector3 = sk.global_transform * sk.get_bone_global_pose(kb).origin
	var hals: Vector3 = sk.global_transform * sk.get_bone_global_pose(hb).origin
	if _ort_nase < 0.0:     # Schnauzenspitze in Ruhe: Vorderkante des Umrisses vor dem Kopfknochen
		_ort_nase = maxf(0.05, rat.footprint().end.z - (rat.global_transform.affine_inverse() * kopf).z)
		print("Ortmess Nase %.3f m vor dem Kopf, Umriss vorn %.3f m, Modellmaßstab %.3f, Rand Ziel %.2f m" % [_ort_nase, rat.footprint().end.z, rat.model.scale.x, ziel.body_r()])
	var nase: Vector3 = kopf + (kopf - hals).normalized() * _ort_nase
	var zu: Vector3 = ziel.position - rat.position
	zu.y = 0.0
	var sn: Vector3 = nase - rat.position
	sn.y = 0.0
	var rand: float = Vector2(ziel.position.x - nase.x, ziel.position.z - nase.z).length() - ziel.body_r()
	print("Ortmess %s %3d %s %s Lauf %s Ort %.2f,%.2f Nase-Rand %.2f m Winkel %.0f° Nase hoch %.2f Gier %.1f° Leib %s" % [schritt, bild, rat.anim.current_animation,
		"%.2f" % rat.anim.current_animation_position, rat.lunging(), rat.position.x, rat.position.z, rand, rad_to_deg(zu.signed_angle_to(sn, Vector3.UP)), nase.y - rat.position.y,
		rad_to_deg(rat.rotation.y), _leib(ziel, nase)])
	_pfoten_gleiten(rat, schritt, bild)


## 348.12f r4 (Prüfer r2: „Schnauze ragt im Bild 10 cm über den Umriss der Heldin, gemessen 11–13 cm vor ihr“): Abstand der Nase zum
## Körper der Heldin (Beine und Rumpf als Strecken mit halber Dicke wie _bogen_schnitt: Oberschenkel 6, Wade 5, Rumpf 14 cm), m und Glied
func _leib(ziel, nase: Vector3) -> String:
	var sk: Skeleton3D = _skeleton(ziel)
	if sk == null or sk.find_bone("hipL-thighL") < 0:
		return "-"
	var at := func(n: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n)).origin
	var best := INF
	var wo := ""
	for gl in [["hipL-thighL", "kneeL-calfL", 0.06, "OschL"], ["kneeL-calfL", "ankleL-ballL", 0.05, "WadeL"], ["hipR-thighR", "kneeR-calfR", 0.06, "OschR"],
			["kneeR-calfR", "ankleR-ballR", 0.05, "WadeR"], ["pelvis-waist", "neck-neckTop", 0.14, "Rumpf"]]:
		if sk.find_bone(gl[0]) < 0 or sk.find_bone(gl[1]) < 0:
			continue
		var q: Vector3 = Geometry3D.get_closest_point_to_segment(nase, at.call(gl[0]), at.call(gl[1]))
		var d: float = nase.distance_to(q) - gl[2]
		if d < best:
			best = d
			wo = gl[3]
	return "%.2f m %s" % [best, wo]


## 348.12f r4 (Prüfer r2/r3c: beim Umdrehen auf der Stelle drehen die Pfoten 15–25 cm mit): je Pfote, wie weit sie am Boden gleitet
## (Höhe höchstens 3 cm über ihrer im Stehen), mit Pfotenhalt (gehaltener Ort) und wie die Bewegung allein sie hätte (ohne); je Schritt
## der Probe die Summe (_pfoten_bilanz)
func _pfoten_gleiten(rat, schritt: String, bild: int) -> void:
	var sk: Skeleton3D = _skeleton(rat)
	if sk == null:
		return
	var s := ""
	for nm in ["vpfoteL", "vpfoteR", "hpfoteL", "hpfoteR"]:
		var bi := sk.find_bone(nm)
		if bi < 0:
			continue
		var ohne: Vector3 = sk.global_transform * sk.get_bone_global_pose(bi).origin
		var mit: Vector3 = rat.halt.ort[nm] if rat.halt != null and rat.halt.wirkt and rat.halt.ort.has(nm) else ohne
		var y0: float = rat.global_position.y
		if not _pf_h0.has(nm):
			_pf_h0[nm] = mit.y - y0
		for art in ["mit", "ohne"]:
			var p: Vector3 = mit if art == "mit" else ohne
			var k: String = nm + art
			if _pf_vor.has(k) and p.y - y0 < _pf_h0[nm] + 0.03 and (_pf_vor[k] as Vector3).y - y0 < _pf_h0[nm] + 0.03:
				_pf_sum[k] = _pf_sum.get(k, 0.0) + Vector2(p.x - _pf_vor[k].x, p.z - _pf_vor[k].z).length()
			_pf_vor[k] = p
		s += " %s %.2f" % [nm, mit.y - y0]
	if rat.halt != null and rat.halt.wirkt:
		print("Pfotenhalt %s %3d Gier %.1f° Tritte %d |%s" % [schritt, bild, rad_to_deg(rat.rotation.y), rat.halt.tritte, s])


func _pfoten_bilanz(rat) -> void:
	if _pf_sum.is_empty() or _ort_schritt == "":
		_pf_sum.clear()
		return
	var s := ""
	for nm in ["vpfoteL", "vpfoteR", "hpfoteL", "hpfoteR"]:
		s += " %s %.0f/%.0f cm" % [nm, _pf_sum.get(nm + "mit", 0.0) * 100.0, _pf_sum.get(nm + "ohne", 0.0) * 100.0]
	print("Pfotenmess %s: am Boden geglitten mit/ohne Pfotenhalt%s; Tritte bisher %d" % [_ort_schritt, s, rat.halt.tritte if rat.halt != null else 0])
	_pf_sum.clear()


var _pf_h0 := {}
var _pf_vor := {}
var _pf_sum := {}


var _ort_nase := -1.0
var _hu := {}     # 387 r4: Netz je MeshInstance3D für _huelle (Ecken, Knochen, Gewichte, Knochen je Bindung)
var _ort_schritt := ""
var _ort_bild := 0


## 387 r4 (Prüfer r3: Huhn ein heller Fleck ohne Kopf und Beine, Kaninchen sitzt beim Platzwechsel, Hundertfüßer wirkt 1 m lang; in
## Blender sind dieselben Bewegungen richtig): Umriss des Netzes so, wie Godot es verformt (Haut auf der CPU nachgerechnet), in der
## Figur (x breit, z lang, y hoch, m); dazu die Bindungen, deren Knochen fehlt
func _huelle(rat) -> String:
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var fehlt := 0
	var inv: Transform3D = rat.global_transform.affine_inverse()
	for n in rat.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.skin == null or mi.mesh == null or not mi.visible:
			continue
		var sk := mi.get_node_or_null(mi.skeleton) as Skeleton3D
		if sk == null:
			continue
		if not _hu.has(mi):
			var a: Array = mi.mesh.surface_get_arrays(0)
			var kb: Array = []
			for i in mi.skin.get_bind_count():
				var b: int = mi.skin.get_bind_bone(i)
				if b < 0:
					b = sk.find_bone(mi.skin.get_bind_name(i))
				kb.append(b)
			_hu[mi] = [a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_BONES], a[Mesh.ARRAY_WEIGHTS], kb]
		var d: Array = _hu[mi]
		var v: PackedVector3Array = d[0]
		var nb: int = d[1].size() / maxi(v.size(), 1)
		var m: Array[Transform3D] = []
		for i in mi.skin.get_bind_count():
			if d[3][i] < 0:
				fehlt += 1
				m.append(Transform3D())
			else:
				m.append(inv * sk.global_transform * sk.get_bone_global_pose(d[3][i]) * mi.skin.get_bind_pose(i))
		for k in range(0, v.size(), 2):
			var p := Vector3.ZERO
			for j in nb:
				var w: float = d[2][k * nb + j]
				if w > 0.0:
					var bi: int = d[1][k * nb + j]
					p += w * (m[bi] * v[k])
			lo = lo.min(p)
			hi = hi.max(p)
	if lo.x == INF:
		return "-"
	var e := hi - lo
	var rest := " Bindungen ohne Knochen %d" % fehlt if fehlt > 0 else ""
	return "breit %.2f lang %.2f hoch %.2f Boden %.2f vorn %.2f hinten %.2f%s" % [e.x, e.z, e.y, lo.y, hi.z, lo.z, rest]


## 348.12f Rutenursache (Chef 27.10., 09:57; Prüfer: Haken im Film, obwohl kaufratte.py die Rute flach misst): Steigung jedes
## Rutenglieds (Kopf zu Kopf, Grad, + aufwärts) je Bild, wie die Zeile „RUTE STEIGUNG“ im Bau-Log
func _rute_mess(fg, nm: String, bild: int) -> void:
	for node in fg.find_children("*", "Skeleton3D", true, false):
		var sk := node as Skeleton3D
		var kette: Array = []
		for bi in sk.get_bone_count():
			if sk.get_bone_name(bi).contains("Tail"):
				kette.append(bi)
		if kette.size() < 2:
			continue
		kette.sort_custom(func(a, b): return _rute_nr(sk.get_bone_name(a)) < _rute_nr(sk.get_bone_name(b)))
		var inv: Transform3D = fg.global_transform.affine_inverse() * sk.global_transform
		var txt := ""
		var knick := ""     # 348.12f Runde 4 (Prüfer r3: „Messung nur senkrecht“): Winkel zwischen Nachbargliedern im Raum
		var vor := Vector3.ZERO
		for i in kette.size() - 1:
			var v: Vector3 = inv * sk.get_bone_global_pose(kette[i + 1]).origin - inv * sk.get_bone_global_pose(kette[i]).origin
			txt += " %+.0f" % rad_to_deg(asin(clampf(v.y / maxf(v.length(), 1e-6), -1.0, 1.0)))
			if i > 0:
				knick += " %.0f" % rad_to_deg(vor.angle_to(v))
			vor = v
		print("Rute %s %2d %.2f Steigung je Glied%s | Knick räumlich%s" % [nm, bild, fg.anim.current_animation_position, txt, knick])
		# Runde 7 (Prüfer r6: Strähnen über der Schulter, Rute meist unsichtbar): Glieder am Schirm (px) und Tiefe gegen das Becken
		# (m, + = weiter von der Kamera als das Becken); Kopf und Becken zum Vergleich
		var cam := get_viewport().get_camera_3d()
		var ort := func(bi: int) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(bi).origin
		var tief := func(p: Vector3) -> float: return -(cam.global_transform.affine_inverse() * p).z
		var becken: int = sk.find_bone("GIANT_RAT_ Pelvis")
		var kopf: int = sk.find_bone("kopf")
		if becken < 0 or kopf < 0:
			continue
		var d0: float = tief.call(ort.call(becken))
		var s := ""
		for bi in kette:
			var p: Vector3 = ort.call(bi)
			s += " %s%+.2f" % [cam.unproject_position(p).round(), tief.call(p) - d0]
		print("Rutenschirm %s %2d Kopf %s Becken %s |%s" % [nm, bild, cam.unproject_position(ort.call(kopf)).round(), cam.unproject_position(ort.call(becken)).round(), s])


## 348.12f r7 (Prüfer r6: Schattenscheiben lösen sich bei Sprüngen; Hinterfuß über dem Rücken beim Rennen): je Pfote Höhe des
## Knochenursprungs und der geschätzten Sohle (figur.gd) über dem Boden, Dichte des Flecks; Rücken = höchster Rumpfknochen (m)
func _pfoten_mess(fg, nm: String, bild: int) -> void:
	var s := ""
	var ruecken := -9.0
	for pw in fg.paws:
		var sk: Skeleton3D = pw[0]
		var g: Transform3D = sk.global_transform * sk.get_bone_global_pose(pw[1])
		var tip: Vector3 = g.origin + g.basis.y.normalized() * pw[2] * fg._scale()
		if pw.size() > 4 and pw[4] != INF:     # figur.gd: Knochenursprung über seiner Höhe im Stehen
			tip.y = g.origin.y - pw[4]
		var mi: MeshInstance3D = pw[3]
		var d: float = (mi.material_override as ShaderMaterial).get_shader_parameter("dichte") if mi.material_override is ShaderMaterial else -1.0
		s += " %s %.2f/%.2f/%.2f" % [sk.get_bone_name(pw[1]), g.origin.y - fg.global_position.y, tip.y - fg.global_position.y, d]
		for bi in sk.get_bone_count():
			if sk.get_bone_name(bi).contains("Spine") or sk.get_bone_name(bi).contains("Pelvis"):
				ruecken = maxf(ruecken, (sk.global_transform * sk.get_bone_global_pose(bi)).origin.y - fg.global_position.y)
	print("Pfoten %s %2d Rücken %.2f |%s" % [nm, bild, ruecken, s])


func _rute_nr(bn: String) -> int:
	var rest := bn.get_slice("Tail", 1)
	return int(rest) if rest.is_valid_int() else 0


## For the Prüflauf: which way each figure looks (heel to toe, or its +Z) against the way it should face.
## 348.7 Grimmzahn Runde 7 (Prüfer Runde 6: „Wolf auf Wolf“): Umriss jeder Figur am Schirm aus den Ecken ihrer Netze in
## Ruhelage, in Zellen zu 12 px; „Deckung a b“ = Anteil der Zellen von a, die b verdeckt (b näher an der Kamera)
func _report_cover() -> void:
	if fight == null:
		return
	const C := 12
	var cells := {}
	for id in fight.figures:
		var fig = fig_of(id)
		var own := {}
		var r := Rect2()
		for mi in fig.find_children("*", "MeshInstance3D", true, false):
			var m: Mesh = (mi as MeshInstance3D).mesh
			if m == null:
				continue
			for si in m.get_surface_count():
				var vs: PackedVector3Array = m.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
				for i in range(0, vs.size(), 3):
					var p: Vector2 = fight.screen_of((mi as MeshInstance3D).global_transform * vs[i])
					r = Rect2(p, Vector2.ZERO) if r.size == Vector2.ZERO and r.position == Vector2.ZERO else r.expand(p)
					own[Vector2i(int(p.x) / C, int(p.y) / C)] = true
		cells[id] = own
		print("Rahmen %s: %d,%d-%d,%d, %d Zellen" % [id, r.position.x, r.position.y, r.end.x, r.end.y, own.size()])
	for a in cells:
		for b in cells:
			if a == b or fight.figures[a].fighter.side != fight.figures[b].fighter.side:
				continue
			if fight.cam.global_position.distance_to(fig_of(b).global_position) >= fight.cam.global_position.distance_to(fig_of(a).global_position):
				continue
			var n := 0
			for c in cells[a]:
				if cells[b].has(c):
					n += 1
			if n > 0:
				print("Deckung %s %s: %d%%" % [a, b, 100 * n / maxi(1, cells[a].size())])


func _report_facing() -> void:
	if fight == null:
		return
	for id in fight.figures:
		var fig = fig_of(id)
		var want: Vector3 = fight.facing(fig.fighter.side == "FOES")
		var got: Vector3 = fig.global_basis.z
		var sk := _skeleton(fig)
		if sk:
			var a := sk.find_bone("ankleR-heelR")
			var b := sk.find_bone("ballR-toeR")
			if a >= 0 and b >= 0:
				got = sk.global_transform * sk.get_bone_global_pose(b).origin - sk.global_transform * sk.get_bone_global_pose(a).origin
		got.y = 0
		if fig.neck:
			print("Hals %s: %.0f° gegen den Rumpf (soll %.0f°)" % [id, fig.neck.turned, fig.neck.want])
			if fig.aim != null:
				var ta: Vector3 = fig.aim.position - fig.position
				print("Ziel %s: %s, %.0f° vom Rumpf" % [id, fig.aim.fighter.id if "id" in fig.aim.fighter else fig.aim.name, rad_to_deg(fig.global_basis.z.signed_angle_to(ta, Vector3.UP))])
		if sk and sk.find_bone("foR-wrR") >= 0:
			var hb := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("foR-wrR"))
			print("Hand %s: Ort %s, x %s, y %s, z %s" % [id, hb.origin, hb.basis.x.normalized(), hb.basis.y.normalized(), hb.basis.z.normalized()])
			for s_ in ["L", "R"]:     # Schamane: Hände gegen die Figur (vorn = Blickrichtung, Höhe über dem Boden)
				var hp: Vector3 = (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("fo%s-wr%s" % [s_, s_]))).origin - fig.global_position
				print("Hand%s %s: vor %.2f, hoch %.2f, seitlich %.2f m" % [s_, id, hp.dot(fig.global_basis.z.normalized()), hp.y, hp.dot(fig.global_basis.x.normalized())])
		for w in fig.find_children("Waffe", "", true, false) + fig.find_children("Schild", "", true, false):
			var gb: Basis = (w as Node3D).global_basis.orthonormalized()
			print("%s %s: Achse (Klinge) %s, Fläche %s, Ort %s" % [w.name, id, gb.y.snapped(Vector3.ONE * 0.01), gb.z.snapped(Vector3.ONE * 0.01), (w as Node3D).global_position.snapped(Vector3.ONE * 0.01)])
			if w.name == "Waffe" and sk and sk.find_bone("hand_l") >= 0 and fig.fighter.monster != null and Mars.koerper_of(fig.fighter.monster) == Mars.GRAK:
				# 348.12 Grak: die linke Faust am Stiel (Großaxt, 38 cm hinter der rechten Faust); Handknochen plus Griff wie _hold
				var hl := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_l"))
				var gl: Vector3 = hl * (w.get_meta("links") if w.has_meta("links") else Vector3(0, 0.085, 0))     # Runde 2: Griff aus figur.gd
				var d: Vector3 = gl - (w as Node3D).global_position
				var entlang: float = d.dot(gb.y)
				print("Zweihand %s: linke Faust %.1f cm vom Stiel, %.1f cm hinter der rechten (soll 38)" % [id, (d - gb.y * entlang).length() * 100.0, -entlang * 100.0])
		if sk and fig.fighter.monster != null and Mars.koerper_of(fig.fighter.monster) == Mars.SCOUT:
			_bogen_schnitt(id, fig, sk)
		if sk and sk.find_bone("handL") >= 0 and sk.find_bone("handR") >= 0:     # Fledermaus Runde 4: Flügel am Schirm schräg?
			var hl: Vector2 = fight.screen_of(sk.global_transform * sk.get_bone_global_pose(sk.find_bone("handL")).origin)
			var hr: Vector2 = fight.screen_of(sk.global_transform * sk.get_bone_global_pose(sk.find_bone("handR")).origin)
			var hv: Vector2 = hl - hr if hl.x > hr.x else hr - hl
			print("Flügel %s: am Schirm %.0f° (+ rechts tiefer), Spanne %d px" % [id, rad_to_deg(hv.angle()), hv.length()])
		var foot: Vector2 = fight.screen_of(fig.global_position)
		var top: Vector2 = fight.screen_of(fig.head())
		print("Schirm %s: Fuß %d,%d Kopf %d,%d" % [id, foot.x, foot.y, top.x, top.y])
		for oid in fight.figures:
			if fight.figures[oid].fighter.side != fig.fighter.side:
				var to: Vector3 = fight.figures[oid].position - fig.position
				print("  zu %s: %.0f°" % [oid, rad_to_deg(want.signed_angle_to(to, Vector3.UP))])
		print("Blick %s: soll %s, ist %s, Winkel %.0f°" % [id, want.normalized(), got.normalized(), rad_to_deg(want.signed_angle_to(got, Vector3.UP))])


## 348.7 Späher Runde 4 (Sokrates: Schnitt von oberem Wurfarm und Arm vorher nachstellen): kleinster Abstand des oberen
## Wurfarms (Griff bis Spitze, Achse des Bogens) zu Ober- und Unterarm links, im Raum (cm) und am Schirm (Bildpunkte)
func _bogen_schnitt(id, fig, sk: Skeleton3D) -> void:
	var bow: Node3D = null
	for w in fig.find_children("Schild", "", true, false) + fig.find_children("Waffe", "", true, false):
		bow = w
	if bow == null or sk.find_bone("foL-wrL") < 0:
		return
	var g := sk.global_transform
	var at := func(n: String) -> Vector3: return g * sk.get_bone_global_pose(sk.find_bone(n)).origin
	var hand: Vector3 = bow.global_position     # _hold: Ursprung des Bogens = Mitte der Faust
	var x: Vector3 = fig.global_basis.x.normalized()
	var px_cm: float = fight.screen_of(hand).distance_to(fight.screen_of(hand + x * 0.01))
	# Glieder als Strecken mit halber Dicke (cm): Arm 4, Bein 6
	var arm := [[at.call("upL-elL"), at.call("elL-foL"), 4.0, "Oberarm"], [at.call("elL-foL"), hand, 4.0, "Unterarm"]]
	var leg := [[at.call("hipL-thighL"), at.call("kneeL-calfL"), 6.0, "Oberschenkel"], [at.call("kneeL-calfL"), at.call("ankleL-ballL"), 5.0, "Wade"]]
	for wa in [[1.0, arm, "oberer"], [-1.0, leg, "unterer"]]:
		var tip: Vector3 = bow.global_transform * Vector3(0, 0.505 * wa[0], 0)
		var grip: Vector3 = bow.global_transform * Vector3(0, 0.12 * 0.505 * wa[0], 0)
		var worst := INF
		var where := ""
		for seg in wa[1]:
			for k in range(6, 21):     # ab 30 % der Länge: unten steckt er in der Faust
				var p: Vector3 = hand.lerp(tip, k / 20.0)
				var s2: Vector2 = fight.screen_of(p)
				var q: Vector2 = Geometry2D.get_closest_point_to_segment(s2, fight.screen_of(seg[0]), fight.screen_of(seg[1]))
				var m: float = s2.distance_to(q) - (seg[2] + 2.0) * px_cm
				if m < worst:
					worst = m
					where = "%s bei %d %%" % [seg[3], k * 5]
		if wa[0] > 0.0:     # der obere Wurfarm soll auch nicht quer über Rumpf und Kopf liegen
			var rumpf := [at.call("pelvis-waist"), at.call("neck-neckTop")]
			var r_frei := INF
			for k in range(6, 21):
				var s3: Vector2 = fight.screen_of(hand.lerp(tip, k / 20.0))
				r_frei = minf(r_frei, s3.distance_to(Geometry2D.get_closest_point_to_segment(s3, fight.screen_of(rumpf[0]), fight.screen_of(rumpf[1]))) - 14.0 * px_cm)
			var view: Vector3 = (bow.global_position - fight.cam.global_position).normalized()
			print("Bogen %s: oberer Wurfarm zum Rumpf frei %.1f cm; Krümmung zur Kamera %.0f° (90° = ganz sichtbar), Neigung am Schirm %.0f°" % [id, r_frei / px_cm, rad_to_deg(acos(absf(bow.global_basis.x.normalized().dot(view)))), rad_to_deg((fight.screen_of(tip) - fight.screen_of(hand)).angle_to(Vector2.UP))])
		print("Bogen %s: %s Wurfarm frei %.1f px (%.1f cm; enger: %s)" % [id, wa[2], worst, worst / px_cm, where])


func fig_of(id):
	return fight.figures[id]


## 348.13a Runde 9: Lage jedes Teils am Schirm (Bildpunkte) und Höhe der Unterkante, um Tuschefehler einem Teil zuzuordnen
func _report_rects() -> void:
	for id in fight.figures:
		for mi in fig_of(id).find_children("*", "MeshInstance3D", true, false):
			if not mi.is_visible_in_tree() or mi.mesh == null:
				continue
			var bb: AABB = mi.global_transform * mi.get_aabb()
			var lo := Vector2(1e9, 1e9)
			var hi := Vector2(-1e9, -1e9)
			for k in 8:
				var p: Vector2 = fight.cam.unproject_position(bb.get_endpoint(k))
				lo = lo.min(p)
				hi = hi.max(p)
			print("Teil %s/%s/%s: %d,%d-%d,%d unten %.2f m" % [id, mi.get_parent().name, mi.name, lo.x, lo.y, hi.x, hi.y, bb.position.y])


func _skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _skeleton(c)
		if r:
			return r
	return null


func _menu() -> void:
	for c in box.get_children():
		c.queue_free()
	_title("Probekampf (MARS, Godot)")
	_title("Held")
	box.add_child(_pick_row(CLASSES, NAMES, hero_cls, func(v): hero_cls = v; _menu()))
	_title("Söldner")
	box.add_child(_pick_row(CLASSES, NAMES, merc_cls, func(v): merc_cls = v; _menu()))
	_title("Gegner")
	box.add_child(_pick_row(FOES.keys(), FOES, foe, func(v): foe = v; _menu()))
	var go := Button.new()
	go.text = "Kämpfen"
	go.custom_minimum_size = Vector2(0, get_viewport().get_visible_rect().size.y * 0.06)
	go.pressed.connect(_start)
	box.add_child(go)


func _title(s: String) -> void:
	var l := Label.new()
	l.text = s
	l.add_theme_color_override("font_color", Color(0.86, 0.68, 0.30))
	box.add_child(l)


func _pick_row(keys: Array, names: Dictionary, now: String, set_it: Callable) -> HBoxContainer:
	var r := HBoxContainer.new()
	for k in keys:
		var b := Button.new()
		b.text = names[k]
		b.toggle_mode = true
		b.button_pressed = k == now
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, get_viewport().get_visible_rect().size.y * 0.05)
		var key: String = k
		b.pressed.connect(func(): set_it.call(key))
		r.add_child(b)
	return r


func _start(seed := -1) -> void:
	var dice = Wuerfel.new(null if seed < 0 else seed + 1)
	var skills := {}
	for s in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m in tables.monsters:
		monsters[m.id] = m
	var hs: Dictionary = tables.probe[hero_cls].hero
	var ms: Dictionary = tables.probe[merc_cls].merc
	var merc_back: bool = ms.hero.main.ranged or merc_cls == "WIZARD" or merc_cls == "CLERIC"
	var party := [
		Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs.hero, int(hs.hp), hs.hero.second, skills),
		Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.BACK, 0) if merc_back else Vector2i(Mars.FRONT, 1), ms.hero, int(ms.hp), ms.hero.second, skills),
	]
	if ohne_soeldner:
		party.pop_back()
	# Kleidung wie im Spiel (aufruf.gd „kleid“): die Startausrüstung der Herkunft, sonst zeigte heldfigur.gd die ganze Tracht mit altem Umhang
	for f: Mars.Fighter in party:
		f.hero = f.hero.duplicate()
		f.hero["kleid"] = BrsHeld.fuer_spiel(String(f.hero["name"]), "Mensch", String(f.hero["herkunft"])).ausruestung
	if still_name != "":
		party[0].hero = party[0].hero.duplicate()
		party[0].hero.name = still_name
	if OS.get_environment("FACKEL") != "":     # 999.1: Held mit Fackel statt Schild in der Nebenhand (Bild bild_fackel_9991)
		party[0].hero = party[0].hero.duplicate()
		party[0].hero["fackel"] = true
		party[0].hero["schild"] = ""
	if OS.get_environment("FUNKE") != "":     # Chef 14.12., 10:28: Held mit Leuchtfunke (Bild bild_funke_kampf)
		party[0].hero = party[0].hero.duplicate()
		party[0].hero["funke"] = true
	var foes: Array = Aufruf.gegner(foe, monsters, dice, -1, party.size() > 1)
	visible = false
	fight = Kampfort.new()
	if OS.get_environment("TAGESZEIT") != "":     # 999.1: „abend“, „nacht“ wie aufruf.gd starte
		fight.tageszeit = OS.get_environment("TAGESZEIT")
	if OS.get_environment("PLATZ") != "":     # 493: Standbild je Kampfort im Wald (PLATZ=teich …)
		fight.platz = OS.get_environment("PLATZ")
	if OS.get_environment("ORT") != "":     # 507: ORT=hoehle mit PLATZ=eingang|gang|halle|teich|lager
		fight.ort = OS.get_environment("ORT")
	# 296.2: der Held der Probe steht am Anfang seiner Stufe (870.5: lohn.gd ohne Stand); ohne LP kein Kampf
	var lage := {"rauch": rauch} if rauch > 0 else {}
	if OS.get_environment("EROEFFNUNG") != "":     # 2188.4: Überfall nachstellen (EROEFFNUNG=AMBUSHED, wie die Lage im Reiter Test)
		lage["eroeffnung"] = OS.get_environment("EROEFFNUNG")
	if not fight.setup(party, foes, tables, {"potion": 2}, func(_outcome): visible = true, seed, lage):
		visible = true
		fight.free()
		fight = null
		return
	if kerbe_an:
		fight.mars.kerbe = true
	if foe == "GRIMM":     # Grimmzahn ohne Nummer, die Wölfe 1 und 2 (die Regeln zählen nach Art)
		for i in foes.size():
			foes[i].nr = i
	fight.again_fn = _start
	get_tree().root.add_child.call_deferred(fight)


## 348.7 Kobold Runde 2 (Sokrates, billigen/3487-kobold-r1 (b): Schnauze im Bild schräg nach unten, Ursache nachstellen): die
## Schnauze liegt in Ruhelage entlang +Z des Modells und hängt fest am Knochen „neck-neckTop“; seine Drehung gegen die Ruhelage gibt
## ihre Richtung jetzt. Am Schirm Winkel (0° waagerecht, + nach unten) und Länge von 15 cm, im Raum der Winkel zum Blick der
## Kamera (90° = Profil)
func _report_snout() -> void:
	if fight == null:
		return
	for id in fight.figures:
		var fig = fig_of(id)
		if fig.fighter.monster == null:
			continue
		var sk := _skeleton(fig)
		if sk == null:
			continue
		var b := sk.find_bone("neck-neckTop")
		if b < 0:
			continue
		var pose := sk.get_bone_global_pose(b)
		var rest := sk.get_bone_global_rest(b)
		var v: Vector3 = (sk.global_basis * (pose.basis * rest.basis.inverse() * Vector3(0, 0, 1))).normalized()
		var p: Vector3 = sk.global_transform * pose.origin
		var a: Vector2 = fight.screen_of(p)
		var e: Vector2 = fight.screen_of(p + v * 0.15)
		var ray: Vector3 = (p - fight.cam.global_position).normalized()
		print("Schnauze %s: Schirm %.0f° unter der Waagerechten, %.0f px je 15 cm; zur Kamera %.0f° (90 = Profil), im Raum %.0f° unter der Waagerechten" % [id, rad_to_deg(atan2(e.y - a.y, absf(e.x - a.x))), a.distance_to(e), rad_to_deg(acos(clampf(absf(v.dot(ray)), 0, 1))), rad_to_deg(asin(clampf(-v.y, -1, 1)))])


## 348.7 Kobold Runde 3b (Prüfer 3a: im Spielbild liegt der Schwanz waagerecht, die Spitze 30–40 % der Höhe über dem Boden; in Blender
## liegt er auf): die Ecken, die ganz am Knochen „pelvis-hipR“ hängen und in Ruhelage hinter dem Becken liegen, selbst gehäutet, Höhe
## über dem Fuß der Figur (Ruhelage und jetzt), in Zentimetern und als Anteil der Figurhöhe
func _report_tail() -> void:
	if fight == null:
		return
	for id in fight.figures:
		var fig = fig_of(id)
		if fig.fighter.monster == null:
			continue
		var sk := _skeleton(fig)
		if sk == null or sk.find_bone("pelvis-hipR") < 0:
			continue
		var hb := sk.find_bone("pelvis-hipR")
		for mi in fig.find_children("*", "MeshInstance3D", true, false):
			if mi.skin == null or mi.mesh == null:
				continue
			var bind := -1
			for i in mi.skin.get_bind_count():
				if mi.skin.get_bind_bone(i) == hb or mi.skin.get_bind_name(i) == "pelvis-hipR":
					bind = i
			if bind < 0:
				continue
			var bp: Transform3D = mi.skin.get_bind_pose(bind)
			var rest: Transform3D = sk.get_bone_global_rest(hb)
			var pose: Transform3D = sk.get_bone_global_pose(hb)
			for s in mi.mesh.get_surface_count():
				var arr: Array = mi.mesh.surface_get_arrays(s)
				var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var B = arr[Mesh.ARRAY_BONES]
				var W = arr[Mesh.ARRAY_WEIGHTS]
				if B == null or W == null or V.is_empty():
					continue
				var nb: int = B.size() / V.size()
				var ys: Array = []
				var zr_min := 1e9
				var tip := Vector3.ZERO
				var tip_now := Vector3.ZERO
				var hip_rest: Vector3 = rest.origin
				var sel := 0
				var vmin := 1e9
				var vmax := -1e9
				for i in V.size():
					if int(B[i * nb]) != bind or float(W[i * nb]) < 0.99:
						continue
					var r: Vector3 = rest * (bp * V[i])
					if r.z > hip_rest.z - 0.02:     # nur hinter dem Becken (Schnauze entlang +Z)
						continue
					var w: Vector3 = sk.global_transform * (pose * (bp * V[i]))
					sel += 1
					vmin = minf(vmin, w.y)
					vmax = maxf(vmax, w.y)
					var dxz: float = Vector2(r.x - hip_rest.x, r.z - hip_rest.z).length()     # Spitze: am weitesten von der Hüfte
					if dxz > zr_min or zr_min > 1e8:
						zr_min = dxz
						tip = r
						tip_now = w
				if sel == 0:
					continue
				var foot: float = fig.global_position.y
				var hgt := 0.80     # Kobold: Doll 80 cm
				var sf: Vector2 = fight.screen_of(Vector3(fig.global_position.x, foot, fig.global_position.z))
				var st: Vector2 = fight.screen_of(tip_now)
				var sw: Vector2 = fight.screen_of(sk.global_transform * pose.origin)
				print("Schwanz %s am Schirm: Fuß %s, Wurzel (Hüfte) %s, Spitze %s" % [id, sf.round(), sw.round(), st.round()])
				var g0: Vector3 = Vector3(fig.global_position.x, foot, fig.global_position.z)
				print("Schwanz %s Achsen am Schirm je 30 cm am Boden: +X %s, −Z (hinten) %s" % [id, (fight.screen_of(g0 + sk.global_basis.x.normalized() * 0.3) - sf).round(), (fight.screen_of(g0 - sk.global_basis.z.normalized() * 0.3) - sf).round()])
				print("Schwanz %s: %d Ecken, Spitze Ruhelage %.1f cm über 0, jetzt %.1f cm über dem Fuß (%.0f %%), tiefste %.1f, höchste %.1f cm; Animation %s %.2f s" % [id, sel, tip.y * 100.0, (tip_now.y - foot) * 100.0, (tip_now.y - foot) / hgt * 100.0, (vmin - foot) * 100.0, (vmax - foot) * 100.0, fig.anim.current_animation if fig.anim else "-", fig.anim.current_animation_position if fig.anim else 0.0])


## PFAD=1: je Bild bis 2,5 s, wie weit der Schlagende am Boden vom Rand jeder anderen stehenden Figur ist (Rand an Rand, < 0
## heißt hindurch) und ob sich die Fußpunkte am Schirm näher als 60 px kommen
func _pfad(fg, on_id: String) -> void:
	var t0: float = fight.clock_ms
	while fight.clock_ms - t0 < 2500:
		await get_tree().process_frame
		var zeile := "Pfad %4d ms (%.2f, %.2f)" % [fight.clock_ms - t0, fg.position.x, fg.position.z]
		for id in fight.figures:
			var o = fight.figures[id]
			if o == fg or not o.visible or o.down or id == on_id:
				continue
			var gap: float = Vector2(o.position.x - fg.position.x, o.position.z - fg.position.z).length() - o.body_r() - fg.body_r()
			var px: float = fight.screen_of(o.position).distance_to(fight.screen_of(fg.position))
			# Umriss am Boden: Abstand des Fußpunkts zum Rechteck der Netze im eigenen Raum der Figur (Wolf lang, nicht rund)
			var box := _netzkasten(o)
			var loc: Vector3 = o.global_transform.affine_inverse() * fg.global_position
			var dx := maxf(0.0, maxf(box.position.x - loc.x, loc.x - box.end.x))
			var dz := maxf(0.0, maxf(box.position.z - loc.z, loc.z - box.end.z))
			var rand: float = Vector2(dx, dz).length() - fg.body_r()
			if gap < 0.6 or px < 60 or rand < 0.3:
				zeile += "  %s Rand %.2f m, Umriss %.2f m, Schirm %.0f px" % [id, gap, rand, px]
		var sk := _skeleton(fg)
		if sk:
			for at in sk.find_children("*", "BoneAttachment3D", false, false):
				var bi := sk.find_bone(at.bone_name)
				var bp: Vector3 = sk.global_transform * sk.get_bone_global_pose(bi).origin
				zeile += "  %s an %s: Knochen (%.2f %.2f %.2f) Halter %.3f m" % [at.get_child(0).name if at.get_child_count() else "?", at.bone_name, bp.x, bp.y, bp.z, at.global_position.distance_to(bp)]
		print(zeile)


func _netzkasten(o) -> AABB:
	var box := AABB()
	var first := true
	var inv: Transform3D = o.global_transform.affine_inverse()
	for m in o.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (inv * m.global_transform) * m.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


## 4.4.2 Figurenbild (Chef 16.12., 08:39): blendet Gras- und Blumenhalme (MultiMesh) im Umkreis r um die Figur und im Streifen
## zur Kamera hin aus (Skalierung 0); nur fuer Standbilder, das Spiel ruft es nie
func _gras_weg(mitte: Vector3, weg: Vector3, r: float) -> void:
	var zur_kamera := Vector3(weg.x, 0, weg.z).normalized()
	var stapel: Array[Node] = [fight]
	while not stapel.is_empty():
		var n: Node = stapel.pop_back()
		stapel.append_array(n.get_children())
		if not (n is MultiMeshInstance3D) or n.multimesh == null:
			continue
		var mm: MultiMesh = n.multimesh
		for i in mm.instance_count:
			var t: Transform3D = mm.get_instance_transform(i)
			var d: Vector3 = (n.global_transform * t.origin) - mitte
			d.y = 0
			var vor := d.dot(zur_kamera)
			if d.length() < r or (vor > 0 and vor < 2.0 * r and (d - zur_kamera * vor).length() < r):
				mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), t.origin))
