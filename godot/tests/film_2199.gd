# 2199 Film (Auftrag 2199 Umsetzen 4, Ü10): von der Seite, je Teil ein kurzer Ausschnitt; das Ziel wandert, die Figur wendet sich ihm
# zu. TEIL=dorf: eine stehende Dorfperson (die nächste mit Drehbewegung), ihr Blickziel springt dreimal um 15° hin und her. TEIL=WOLVES:
# Probekampf, der Held wird dreimal um 5° und dreimal um 15° um den ersten Gegner versetzt (er steht in Ruhe,
# der Kampf ruht). Je Moment MOMENT_S; oben im Bild FILM_TEXT (alt/neu, Commit) und Figur und Winkel.
# Aufruf im Ordner godot: TEIL=WOLVES FILM_TEXT="neu abc" --fixed-fps 30 --write-movie x.avi -s res://tests/film_2199.gd -- --film2199
# (TEIL=dorf braucht das Argument hinter „--“, sonst bricht spiel.gd mit 1062 ab; Film 18:15)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")
var MOMENT_S := float(OS.get_environment("MOMENT_S")) if OS.get_environment("MOMENT_S") != "" else 0.7     # 2199-Ü39: länger, damit die Wende mit bloßem Auge sichtbar ist

var schild: Label


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _deck() -> void:
	var deck := CanvasLayer.new()
	deck.layer = 100
	schild = Label.new()
	schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)     # Film 09:16: links abgeschnitten, jetzt über die ganze Breite
	schild.offset_top = 40.0
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	schild.add_theme_font_size_override("font_size", 26)
	schild.add_theme_color_override("font_outline_color", Color.BLACK)
	schild.add_theme_constant_override("outline_size", 8)
	var band := ColorRect.new()     # 2199-Ü37 (Sokrates 16:20): Beschriftung auf dunklem Band, vor hellem Laub lesbar
	band.color = Color(0.0, 0.0, 0.0, 0.7)
	band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	band.offset_top = 32.0
	band.offset_bottom = 32.0 + 3.0 * 26.0 * 1.4 + 16.0     # 2199-Ü45: drei Zeilen
	deck.add_child(band)
	deck.add_child(schild)
	root.add_child(deck)


func _sage(t: String) -> void:
	schild.text = _env("FILM_TEXT", "") + "\n" + t
	print("MOMENT %.2f s: %s" % [Engine.get_process_frames() / 30.0, t])


## Kamera von der Seite der Figur [f] (Blick quer zu ihrer Blickrichtung), [weit] m entfernt; die Seite, auf der zwischen Kamera und
## Figur am meisten Platz zu den [andere] ist (Film 09:16: ein zweiter Wolf verdeckte den gezeigten)
func _seite(f: Node3D, weit: float, hoch: float, andere: Array = [], suchen := false) -> void:
	var vor := Vector3(sin(f.rotation.y), 0.0, cos(f.rotation.y))
	var quer := vor.cross(Vector3.UP).normalized()
	var frei := func(q: Vector3) -> float:
		var m := INF
		for o in andere:
			if o == f: continue
			var a: Vector3 = f.global_position
			var b: Vector3 = f.global_position + q * weit
			var p: Vector3 = o.global_position
			var t := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			m = minf(m, Vector2((a + (b - a) * t - p).x, (a + (b - a) * t - p).z).length())
		return m
	if frei.call(-quer) > frei.call(quer):
		quer = -quer
	if suchen:     # 2199-Ü32 (Sokrates 16:08): gemessene Figur frei, keine Figur ausblenden; von der Seite bis Halbvorn (30°–90° von vorn), die freieste Linie
		var best := quer
		for s in [1.0, -1.0]:
			for d in range(-60, 61, 15):
				var q: Vector3 = (quer * s).rotated(Vector3.UP, deg_to_rad(d))
				var wink := absf(vor.signed_angle_to(q, Vector3.UP))
				if wink > deg_to_rad(91.0) or wink < deg_to_rad(60.0):     # nicht von hinten; 2199-Ü45 (Film 18:18: bei 30° von vorn verdeckte der Held den Kopf): 60°–90°
					continue
				if OS.get_environment("SPUR") != "":
					print("KAMERA %.0f° frei %.2f m" % [rad_to_deg(vor.signed_angle_to(q, Vector3.UP)), frei.call(q)])
				if frei.call(q) > frei.call(best) + 0.01:
					best = q
		quer = best
		print("FILM2199 Kamera %.0f° von vorn, Linie frei %.2f m" % [rad_to_deg(vor.signed_angle_to(quer, Vector3.UP)), frei.call(quer)])
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.global_position = f.global_position + quer * weit + Vector3.UP * hoch
	cam.look_at(f.global_position + Vector3.UP * hoch * 0.6)
	cam.fov = 40.0
	cam.make_current()


var spur: Node3D = null
func _warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame
		if spur and OS.get_environment("SPUR") != "":
			print("SPUR %d %.1f° %s %s" % [Engine.get_process_frames(), rad_to_deg(spur.rotation.y), spur.anim.current_animation if spur.anim else "", spur.get("wende")])


func _lauf() -> void:
	root.size = Vector2i(540, 960)
	_deck()
	var teil := _env("TEIL", "dorf")
	if teil == "dorf":
		await _dorf()
	else:
		await _kampf(teil)
	quit(0)


func _dorf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("village", Vector2i(11, 7), "DOWN")
	spiel.ui.mess.visible = false
	spiel.ui.oben.visible = false
	spiel.ui.leiste.visible = false
	await _warte(0.5)
	var wer: Leute = null     # die nächste stehende Person mit Drehbewegung, die nicht sitzt
	for l in spiel.leute_liste():
		if l.wende_kurve.is_empty() or not l.sitzt.is_empty() or l.daten.has("tier"): continue
		if wer == null or l.position.distance_to(spiel.held.position) < wer.position.distance_to(spiel.held.position): wer = l
	if wer == null:
		print("FILM2199 keine Person")
		return
	wer.warte = 999.0
	wer.ziel = Vector2i(-1, -1)
	wer.weg.clear()
	wer.position = spiel.karte.kachel_pos(wer.kachel)
	spur = wer
	var r0: float = wer.rotation.y
	wer.blick = r0
	_seite(wer, 3.2, 1.3)
	_sage("Dorfperson steht")
	await _warte(MOMENT_S)
	for w0 in [15.0, 40.0]:     # 2199-Ü45: unter der Grenze 25° (Kopf) und darüber (Schritte), je dreimal
		for i in 3:
			var w: float = w0 if i % 2 == 0 else 0.0
			var r_vor: float = wer.rotation.y
			wer.blick = r0 + deg_to_rad(w)
			_sage("Dorfperson: Ziel um %.0f° versetzt, %d/3" % [w0, i + 1])
			await _warte(MOMENT_S)
			print("FILM2199 dorf %.0f° Moment %d: Rumpf %.1f° gedreht" % [w0, i + 1, rad_to_deg(angle_difference(r_vor, wer.rotation.y))])
	print("FILM2199 dorf Rumpf %.1f° vom Anfang" % rad_to_deg(angle_difference(r0, wer.rotation.y)))


func _kampf(foe: String) -> void:
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = foe
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	if not Signatur.wache(kf, self, "Film 2199"):
		return
	kf.ui.visible = false
	while kf.verhuellt:
		await process_frame
	await _warte(2.0)
	kf.messpause = true     # 2199-Ü45: Kampf angehalten (keine Meldung läuft weiter), der Gegner steht in Ruhe
	await _warte(0.5)
	var f = null
	for id in kf.figures:
		if f == null and kf.figures[id].fighter.monster != null:
			f = kf.figures[id]
	var h = kf.figures["hero"]
	spur = f
	var name: String = "Wolf" if foe == "WOLVES" else Probe.FOES.get(foe, foe)
	if foe == "WOLVES":     # 2199-Ü32: Wolf frei, Kopf bis Pfoten (Standbild 16:05: zweiter Wolf davor, Kopf am Rand)
		_seite(f, 8.0, 2.2, kf.figures.values(), true)
	else:
		_seite(f, 5.5, 1.8, kf.figures.values())     # Film 12:50: Pflanzen vor dem Wolf, Skelett oben abgeschnitten; höher und weiter
	_sage("%s in Ruhe, Kampf angehalten" % name)
	await _warte(MOMENT_S)
	for w in [5.0, 15.0]:
		for i in 3:
			var d: float = w if i % 2 == 0 else -w
			var rel: Vector3 = h.position - f.position
			rel = rel.rotated(Vector3.UP, deg_to_rad(d))
			h.position = f.position + rel
			h.home = h.position
			_sage("%s in Ruhe, Kampf angehalten: Ziel um %.0f° versetzt, %d/3" % [name, w, i + 1])
			var r_vor: float = f.rotation.y
			await _warte(MOMENT_S)
			print("FILM2199 %s %.0f° Moment %d: Rumpf %.1f° gedreht" % [name, w, i + 1, rad_to_deg(angle_difference(r_vor, f.rotation.y))])
