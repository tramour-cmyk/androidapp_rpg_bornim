extends SceneTree
const Mars = preload("res://regeln/mars.gd")
# Rücken-Umhang 552 (Chef 24.12.: „Ich will den Umhang einfach mal … sehen“, 28.12.: „vor allem wenn du dich bewegst“): Film aus dem
# Spiel, Hochformat. Der Held (Wachsoldat mit Umhang) geht im Wald an, rennt, wendet, bleibt stehen; dann ein Kampf gegen das Rudel
# (spiel.kampf_im_wald, Kampfort und Kamera des Spiels), er schlägt zu (Figur.strike, das Ziel hurt, wie kampfort.gd bei einem Angriff).
# Umgebung: SCHILD=0 ohne Schild (Vorgabe: Startausrüstung, Schild auf dem Rücken), OHNE=1 ohne Umhang (Vergleich), VOLK, G (m/w),
#   HERKUNFT (Vorgabe Wachsoldat), SCHWERT=1 Langschwert in die Hand, KURZ=1 kurze Fassung, FREI=1 Hieb ohne Beruhigung (feder.hieb),
#   SAAT=<n> fester Hieb, LEBEN=<n> Leben des Helden (1: er fällt beim ersten Treffer), RING=0 der Spieler trifft den Ring nicht (der Held wird getroffen),
#   NUR=welt|kampf|schleichen (geduckt auf der Karte; DUCK=0 ohne fall.schleichen), GEGNER (Vorgabe RUDEL), UHR (Minuten, Vorgabe 600), BILDER=<ordner>: Einzelbilder an den Marken
# Zum Schneiden druckt er „FILM552 <Marke> Bild n“ (Bild = Bild des Films).
# Aufruf im Ordner godot, mit Kaufmodellen:
#   godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 --fixed-fps 30 --write-movie x.avi -s res://tests/film_umhang_552.gd
var b0 := 0
var bilder := OS.get_environment("BILDER")

func _initialize() -> void: _lauf.call_deferred()

func _marke(was: String) -> void:
	print("FILM552 %s Bild %d" % [was, Engine.get_process_frames() - b0])
	if bilder != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [bilder, was])

func _gehe(spiel, richtung: Vector3, rennen: bool, s: float) -> void:
	spiel.laufen_will = rennen
	for n in int(s * 30.0):
		spiel.held.richtung = richtung
		spiel.zustand.ausdauer = 1.0; spiel.zustand.atemlos = false
		await process_frame
	spiel.held.richtung = Vector3.ZERO
	spiel.laufen_will = false

func _lauf() -> void:
	var volk := OS.get_environment("VOLK") if OS.get_environment("VOLK") != "" else "HUMAN"
	var g := OS.get_environment("G") if OS.get_environment("G") != "" else "m"
	var nur := OS.get_environment("NUR")
	var hk := OS.get_environment("HERKUNFT") if OS.get_environment("HERKUNFT") != "" else "Wachsoldat"
	var kurz := OS.get_environment("KURZ") != ""   # KURZ=1: nur angehen und rennen, ein Hieb (drei Helden in einem Film)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = int(OS.get_environment("UHR")) if OS.get_environment("UHR") != "" else 600
	spiel.betrete("forest", Vector2i(12, 25), "LEFT")
	var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(volk)), hk)
	b.ausstatten()
	if OS.get_environment("OHNE") == "": b.ausruestung["CLOAK"] = {"uid": 9001, "base": "cloak", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	if OS.get_environment("SCHILD") == "0": b.ausruestung.erase("OFF_HAND")
	if OS.get_environment("SCHWERT") != "": b.ausruestung["MAIN_HAND"] = {"uid": 9002, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	b.name = spiel.zustand.name
	b.leben = b.max_leben(); b.mana = b.max_mana()
	if OS.get_environment("LEBEN") != "": b.leben = int(OS.get_environment("LEBEN"))
	spiel.werte = b
	spiel.zustand.aussehen = HeldFigur.vorgabe(hk, g, volk)
	var w: Dictionary = spiel.figur_wahl()
	w["aussehen"] = HeldFigur.vorgabe(hk, g, volk)
	w["volk"] = volk
	spiel.held.neu_figur(w)
	if spiel.herde:   # kein Überfall im Film
		spiel.herde.aus = true
		for st in spiel.herde.liste.duplicate(): st.visible = false
		spiel.herde.liste.clear()
	var kl = root.get_node_or_null("Klang")
	for i in 150:
		await process_frame
		if i > 20 and (kl == null or kl.schleier_pegel() >= 1.0): break
	spiel.held.setze(Vector2i(12, 25), "LEFT")
	var k: Kamera = spiel.kamera
	k.nah = true
	k.zoom = Kamera.NAH * 1.1
	k.springe()
	for i in 30: await process_frame
	b0 = Engine.get_process_frames()
	print("FILM552 b0 %d" % b0)
	if nur == "schleichen":   # geduckt auf der Karte: stehen, seitlich gehen, von der Kamera weg gehen, stehen
		var ssk := Gebiet.finde(spiel.held, "Skeleton3D") as Skeleton3D
		if OS.get_environment("DUCK") == "0" and ssk and ssk.has_node("CapeDrape"):   # Vergleich: ohne den Fall für das Schleichen (fall.schleichen)
			var fw: Dictionary = (ssk.get_node("CapeDrape").werte as Dictionary).duplicate()
			fw.erase("schleichen")
			ssk.get_node("CapeDrape").werte = fw
		spiel.schleichen_an()
		await _marke("schleicht_steht")
		for i in 45: await process_frame
		await _gehe(spiel, Vector3(-1, 0, 0), false, 2.0)
		await _marke("schleicht_seite")
		await _gehe(spiel, Vector3(0, 0, -1), false, 2.0)
		await _marke("schleicht_weg")
		for i in 45: await process_frame
		await _marke("schleicht_steht_wieder")
		spiel.schleichen_aus()
		for i in 20: await process_frame
		await _marke("fertig")
		quit(0)
		return
	if nur != "kampf":
		await _marke("welt_steht")
		for i in 15: await process_frame
		await _gehe(spiel, Vector3(-1, 0, 0), false, 1.3 if kurz else 2.0)
		await _marke("welt_geht")
		await _gehe(spiel, Vector3(0, 0, -1), true, 1.5 if kurz else 2.0)     # von der Kamera weg, der Rücken im Bild
		await _marke("welt_rennt")
		await _marke("welt_rennt_weg")
		if not kurz:
			await _gehe(spiel, Vector3(0, 0, 1), true, 1.3)      # Wende: zurück, auf die Kamera zu
			await _marke("welt_wende")
		for i in (12 if kurz else 40): await process_frame                     # Stehenbleiben: das Tuch schwingt aus
		await _marke("welt_steht_wieder")
	if nur != "welt":
		spiel.kampf_im_wald(spiel.held.kachel, OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "RUDEL")
		for i in 600:
			await process_frame
			if spiel.get("kampf") != null and spiel.kampf.is_inside_tree() and spiel.kampf.figures.has("hero"): break
			if i % 60 == 0 and OS.get_environment("LAUT") != "": print("FILM552 wartet ", i, " ", spiel.kampf, " laeuft ", spiel.kampf_laeuft, " ", spiel.kampf.figures.keys() if spiel.kampf and spiel.kampf.get("figures") != null else "")
		var kf = spiel.kampf
		if kf == null:
			print("FILM552 FEHLER kein Kampf"); quit(1); return
		while kf.verhuellt: await process_frame
		var held = kf.figures.get("hero")
		var hsk := Gebiet.finde(held, "Skeleton3D") as Skeleton3D
		if OS.get_environment("FREI") != "" and hsk and hsk.has_node("CapeDrape"): hsk.get_node("CapeDrape").hieb = {}   # Vergleich: ohne Beruhigung im Hieb
		var hap := Gebiet.finde(held, "AnimationPlayer") as AnimationPlayer
		var saat := int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else -1
		var schlaegt := false
		var hiebe := 0
		var seit := -1
		for i in 1200:
			await process_frame
			if kf.ring_open:     # der Spieler trifft den Ring
				if seit < 0: seit = i
				elif i - seit >= int(kf.RING_MS * kf.ring_faktor / 1000.0 * 30.0) and OS.get_environment("RING") != "0": kf._answer_ring(Mars.GOOD)
			else: seit = -1
			if kf.mars.outcome != "ONGOING": break
			if hiebe > 0 and saat >= 0 and not schlaegt:   # SAAT: derselbe Hieb in jedem Lauf (wie tests/umhang_hieb_552.gd)
				schlaegt = hap != null and String(hap.current_animation).contains("Attack")
				if schlaegt: print("FILM552 hieb %s Bild %d" % [hap.current_animation, Engine.get_process_frames() - b0])
				else: seed(saat)
			if kf.busy or kf.playing or not kf.beats.is_empty(): continue
			if kf.mars.current().side != "PARTY": continue   # erst wenn der Held am Zug ist
			if hiebe >= (1 if kurz else 2):
				if OS.get_environment("RING") != "0" or hiebe >= 4: break
				kf.order(["wait"])   # RING=0: der Held wartet, bis die Gegner ihn getroffen haben
				hiebe += 1
				print("FILM552 warten%d Bild %d" % [hiebe, Engine.get_process_frames() - b0])
				continue
			if hiebe == 0:
				await _marke("kampf_steht")
				for w2 in 20: await process_frame
			var ts: Array = kf.mars.targets(kf.mars.current())
			if saat >= 0: seed(saat)
			kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
			hiebe += 1
			print("FILM552 kampf_befehl%d Bild %d" % [hiebe, Engine.get_process_frames() - b0])
			if bilder != "":
				for nr in 28:
					for q in 8: await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("%s/kampf_h%d_%02d.png" % [bilder, hiebe, nr])
		await _marke("kampf_ende")
		for i in (300 if OS.get_environment("LEBEN") != "" else 20): await process_frame   # LEBEN: bis der Held liegt
	print("FILM552 fertig Bild %d" % (Engine.get_process_frames() - b0))
	quit(0)
