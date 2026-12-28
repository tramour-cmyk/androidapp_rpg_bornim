extends SceneTree
# Essbewegung (Chef 28.12., 21:08): Film im Spiel, erst am Lagerfeuer (Essen im Rastfeld), dann in der Welt (Essen aus der Tasche).
# Umgebung: VOLK, GESCHLECHT (m, w), HERKUNFT, AUS (Ordner der Bilder), TEILE „feuer,welt,trinken“, BLICK (Blick des Helden am Feuer), ZOOM (m Bildbreite, nur im Film näher).
# Aufruf im Ordner godot, mit Kaufmodellen: godot --path . --resolution 1080x2340 --fixed-fps 30 --write-movie x.avi -s res://tests/film_essen.gd -- --film=essen
var spiel
var bilder := 0

func _e(k: String, sonst: String) -> String: return OS.get_environment(k) if OS.get_environment(k) != "" else sonst
func _initialize() -> void: _lauf.call_deferred()

func warte(s: float) -> void:
	for i in int(s * 30.0): await process_frame

func nah(s: float) -> void:   # die Spielkamera, nur näher und auf der Brust
	var m := float(_e("ZOOM", "0"))
	for i in int(s * 30.0):
		if m > 0.0:
			var k: Kamera = spiel.kamera
			k.rand_weit = 0.0   # sonst schrumpft kamera.gd am_rand unter NAH den Ausschnitt immer weiter
			k.zoom = m; k.size = lerpf(k.size, m, 0.12)
			var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
			var kopf: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin
			var ab: Vector3 = k.global_basis.inverse() * (kopf - k.global_position)
			k.h_offset = lerpf(k.h_offset, ab.x, 0.12)
			k.v_offset = lerpf(k.v_offset, ab.y - m * 0.15, 0.12)
		await process_frame

func weit() -> void:
	spiel.kamera.h_offset = 0.0
	spiel.kamera.v_offset = 0.0

func _lauf() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var volk := _e("VOLK", "HUMAN")
	var her := _e("HERKUNFT", "Wachsoldat")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 1080
	var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(volk)), her)
	b.ausstatten()
	b.leben = 3
	spiel.werte = b
	spiel.zustand.dazu("roast_meat", 3)
	spiel.betrete("forest", Vector2i(12, 25), "LEFT")
	var k: Karte = spiel.karte
	var platz := Vector2i(-1, -1); var blick := ""
	var will := _e("BLICK", "RIGHT")
	for y in k.hoehe:
		for x in k.breite:
			if platz.x >= 0 or spiel.rast_kachel(Vector2i(x, y)) != "feuer": continue
			for d: Array in [[Vector2i(-1, 0), "RIGHT"], [Vector2i(1, 0), "LEFT"], [Vector2i(0, 1), "UP"], [Vector2i(0, -1), "DOWN"]]:
				var t: Vector2i = Vector2i(x, y) + d[0]
				if d[1] == will and k.begehbar(t): platz = t; blick = d[1]
	spiel.held.neu_figur({"herkunft": her, "volk": volk, "aussehen": HeldFigur.vorgabe(her, _e("GESCHLECHT", "m"), volk), "ausruestung": b.ausruestung})
	spiel.held.setze(platz, blick)
	for l in spiel.leute_liste(): if l.kachel.distance_to(platz) < 3.0: l.visible = false; l.da = false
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
	print("ESSENFILM Platz ", platz, " ", blick, " Start ", Engine.get_frames_drawn())
	if "feuer" in _e("TEILE", "feuer,welt"):
		spiel.oeffne_rast("feuer")
		await warte(0.8)
		spiel._rast_wahl("essen")
		while spiel.ess_flaeche: await nah(0.034)
		weit()
		await warte(0.9)
		spiel._rast_wahl("")
		await warte(1.2)
	if "welt" in _e("TEILE", "feuer,welt"):
		var h: Held = spiel.held
		h.setze(platz, "DOWN")
		await nah(0.7)
		print("ESSENFILM Welt ", Engine.get_frames_drawn())
		spiel.oeffne_menue("tasche")
		await process_frame
		var m := root.find_children("*", "Menue", true, false)
		(m[0] as Menue).benutze_mit_klang("roast_meat", "FOOD")
		await warte(0.6)
		(m[0] as Menue).zu.emit()
		await nah(3.6)
	if "trinken" in _e("TEILE", "feuer,welt"):
		spiel.held.setze(platz, "DOWN")
		await nah(0.7)
		print("ESSENFILM Trinken ", Engine.get_frames_drawn())
		spiel.held.trinke("potion")
		await nah(4.0)
	print("ESSENFILM Ende ", Engine.get_frames_drawn(), " ", spiel.zustand.anzahl("roast_meat"), " ", b.leben)
	quit(0)
