extends SceneTree
# 966 (Chef 28.12., 18:46): Film und Bilder vom Braten am Lagerfeuer im Spiel (spiel.tscn, Spielkamera): Rastfeld mit „Braten (Kochen)“,
# hinhocken, Ring (AUSGANG=gut: auf den Schlag getippt, sonst läuft er durch), Ausgang im Rastfeld, dann „Essen“.
# Umgebung: AUS = Ordner der Bilder, AUSGANG gut|verkohlt, VOLK (HUMAN), HERKUNFT (Jägerkind), UHR (Minuten, 1290), NAMEN = Vorsatz der Bilder, KOCHEN = Fertigkeit (0).
# Aufruf im Ordner godot, mit Kaufmodellen: godot --path . --resolution 1080x2340 --fixed-fps 30 --write-movie x.avi -s res://tests/film_braten_966.gd -- --film=966
var spiel

func _e(k: String, sonst: String) -> String: return OS.get_environment(k) if OS.get_environment(k) != "" else sonst
func _initialize() -> void: _lauf.call_deferred()

func warte(s: float) -> void:
	for i in int(s * 30.0): await process_frame

func bild(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s%s.png" % [_e("AUS", "."), _e("NAMEN", "braten-"), n])

func _lauf() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)   # sonst kürzt Windows das Fenster auf den Schirm
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var volk := _e("VOLK", "HUMAN")
	var her := _e("HERKUNFT", "Jägerkind")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = int(_e("UHR", "1290"))
	var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(volk)), her)
	b.ausstatten()
	b.leben = int(b.max_leben() * 0.4)
	spiel.werte = b
	spiel.zustand.brs = {"fertigkeiten": {"Kochen": int(_e("KOCHEN", "0"))}}
	b.geuebt = spiel.zustand.fertigkeiten_stand()["werte"]
	spiel.zustand.dazu("raw_meat", 3)
	# neben dem ersten Lagerfeuer des Waldes
	spiel.betrete("forest", Vector2i(12, 25), "LEFT")
	var k: Karte = spiel.karte
	var platz := Vector2i(-1, -1); var blick := "UP"
	for y in k.hoehe:
		for x in k.breite:
			if platz.x >= 0 or spiel.rast_kachel(Vector2i(x, y)) != "feuer": continue
			for d: Array in [[Vector2i(-1, 0), "RIGHT"], [Vector2i(1, 0), "LEFT"], [Vector2i(0, 1), "UP"], [Vector2i(0, -1), "DOWN"]]:
				var t: Vector2i = Vector2i(x, y) + d[0]
				if platz.x < 0 and k.begehbar(t) and spiel.leute_liste().all(func(l: Leute) -> bool: return l.kachel.distance_to(t) >= 1.5): platz = t; blick = d[1]
	print("FILM966 Platz ", platz, " ", blick, " ", root.size)
	spiel.held.neu_figur({"herkunft": her, "volk": volk, "aussehen": HeldFigur.vorgabe(her, "m", volk), "ausruestung": b.ausruestung})
	spiel.held.setze(platz, blick)
	spiel.licht_nach_uhr(true)
	if spiel.herde:
		spiel.herde.aus = true
		for st in spiel.herde.liste.duplicate(): st.visible = false
		spiel.herde.liste.clear()
	spiel.kamera.springe()
	var kl = root.get_node_or_null("Klang")
	for i in 200:
		await process_frame
		if i > 20 and (kl == null or kl.schleier_pegel() >= 1.0): break
	if spiel.ui.get("mess"): spiel.ui.mess.visible = false
	await warte(0.4)
	print("FILM966 Start Bild ", Engine.get_frames_drawn(), " hockt ", spiel.held.hat_bewegung("Hocken_rein"), spiel.held.hat_bewegung("Hocken"))
	spiel.oeffne_rast("feuer")
	await warte(1.2)
	await bild("1-rast")
	spiel._rast_wahl("braten")
	var satz_bild := -1
	for i in 200:
		await process_frame
		if satz_bild < 0 and spiel.bratring and spiel.bratring.satz.is_visible_in_tree(): satz_bild = Engine.get_frames_drawn()
		if spiel.bratring and spiel.bratring.laeuft: break
	var br: Bratring = spiel.bratring
	print("FILM966 Satz Bild ", satz_bild, " Ring Bild ", Engine.get_frames_drawn(), " Kochen ", spiel.held_werte().fertigkeit("Kochen"), " Ring ", br.ring_ms, " Fenster ", br.fenster)
	while br.t_ms < br.ring_ms * 0.5: await process_frame
	await bild("2-ring")
	if _e("AUSGANG", "gut") == "gut":
		while br.t_ms < br.ring_ms - 20.0: await process_frame
		br.tippe()
	else:
		while br.laeuft: await process_frame
	await warte(0.55)
	await bild("3-getippt")
	print("FILM966 Tipp Bild ", Engine.get_frames_drawn())
	while spiel.bratring: await process_frame
	await warte(1.4)
	await bild("4-ausgang")
	print("FILM966 ", spiel.rast_notiz, " | ", spiel.zustand.taschen, " | ", b.leben)
	if spiel.zustand.anzahl("roast_meat") > 0:
		spiel._rast_wahl("essen")
		await warte(1.2)
		await bild("5-gegessen")
		print("FILM966 ", spiel.rast_notiz, " | ", b.leben)
	spiel._rast_wahl("")
	await warte(0.4)
	await bild("6-danach")
	print("FILM966 Ende Bild ", Engine.get_frames_drawn())
	quit(0)
