# 2199 Film (Auftrag 2199 Umsetzen 4, Ü10): von der Seite, je Teil ein kurzer Ausschnitt; das Ziel wandert, die Figur wendet sich ihm
# zu. TEIL=dorf (2199-Ü51): eine stehende Dorfperson (die nächste mit Drehbewegung); der Held geht über den Spielweg (geh_zu) dreimal
# auf ein Feld in 3 Kacheln bei etwa 15° und über 25° heran und wieder fort, die Person wendet sich nach dem Spiel (schaut_her) zu. TEIL=WOLVES:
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
	schild.add_theme_font_size_override("font_size", 36 if NAH != "" else 26)     # 2199-Ü62: Beschriftung größer
	schild.add_theme_color_override("font_outline_color", Color.BLACK)
	schild.add_theme_constant_override("outline_size", 8)
	var band := ColorRect.new()     # 2199-Ü37 (Sokrates 16:20): Beschriftung auf dunklem Band, vor hellem Laub lesbar
	band.color = Color(0.0, 0.0, 0.0, 0.7)
	band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	band.offset_top = 32.0
	band.offset_bottom = 32.0 + 3.0 * (36.0 if NAH != "" else 26.0) * 1.4 + 16.0     # 2199-Ü45: drei Zeilen
	deck.add_child(band)
	deck.add_child(schild)
	root.add_child(deck)


func _sage(t: String) -> void:
	schild.text = _env("FILM_TEXT", "") + "\n" + t
	print("MOMENT %.2f s: %s" % [Engine.get_process_frames() / 30.0, t])


var spur: Node3D = null
var knipsen := false     # 2199-Ü51: STAND=<Ordner>: nur je Gruppe Moment 1, alle 4 Bilder ein PNG, kein Film (Standbild alt/neu zum Selbstansehen)
var STAND := OS.get_environment("STAND")
func _warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame
		if knipsen and STAND != "" and Engine.get_process_frames() % 4 == 0:     # 2199-Ü57: dichter, damit ein Bild mitten in der Wende liegt
			get_root().get_texture().get_image().save_png("%s/b%05d.png" % [STAND, Engine.get_process_frames()])
			if spur:
				print("BILD %d Rumpf %.1f° Tanz %s" % [Engine.get_process_frames(), rad_to_deg(spur.rotation.y), spur.anim.current_animation if spur.get("anim") else ""])
		if spur and OS.get_environment("SPUR") != "":
			print("SPUR %d %.1f° %s %s" % [Engine.get_process_frames(), rad_to_deg(spur.rotation.y), spur.anim.current_animation if spur.anim else "", spur.get("wende")])


## 2199 A (Chef 22:10, Votum Sokrates 22:04): Messlauf ohne Bild, ob der Wolf beim Drehen in Ruhe mit den Pfoten tritt. PFOTE=1:
## je Bild die vier Pfoten (pfotenhalt.gd PFOTEN) in Welt; je Moment: Rumpfdrehung, Tritte (halt.tritte), höchster Hub einer Pfote
## über ihrem tiefsten Stand, Weg jeder Pfote am Boden (unter 1 cm Hub, steif mitgedreht oder gleitend)
var PFOTE := OS.get_environment("PFOTE")
var NAH := OS.get_environment("NAH")
var _pf := {}
func _pfote_start() -> void:
	_pf = {"r0": spur.rotation.y, "tritte": spur.halt.tritte if spur.get("halt") else -1, "vor": [], "tief": [], "hub": 0.0, "gleit": [0.0, 0.0, 0.0, 0.0], "bilder": 0, "dreh_bilder": 0, "r_alt": spur.rotation.y}
	var sk := _skelett(spur)     # Pfoten nach den Modifikatoren (pfotenhalt.gd) lesen, also im Signal skeleton_updated
	if sk and not sk.skeleton_updated.is_connected(_pfote_bild): sk.skeleton_updated.connect(_pfote_bild)
func _pfoten_welt() -> Array:
	var sk := _skelett(spur)
	var p: Array = []
	if sk == null: return p
	for n in ["vpfoteL", "vpfoteR", "hpfoteL", "hpfoteR"]:
		var i := sk.find_bone(n)
		if i >= 0: p.append(sk.global_transform * sk.get_bone_global_pose(i).origin)
	return p
func _pfote_bild() -> void:
	if _pf.is_empty(): return
	var p := _pfoten_welt()
	_pf.bilder += 1
	if absf(angle_difference(_pf.r_alt, spur.rotation.y)) > deg_to_rad(0.05): _pf.dreh_bilder += 1
	_pf.r_alt = spur.rotation.y
	if _pf.tief.is_empty():
		for q in p: _pf.tief.append(q.y)
	for i in p.size():
		_pf.tief[i] = minf(_pf.tief[i], p[i].y)
		_pf.hub = maxf(_pf.hub, p[i].y - _pf.tief[i])
		if _pf.vor.size() == p.size() and p[i].y - _pf.tief[i] < 0.01:
			_pf.gleit[i] += Vector2(p[i].x - _pf.vor[i].x, p[i].z - _pf.vor[i].z).length()
	_pf.vor = p
func _pfote_ende(was: String) -> void:
	if _pf.is_empty(): return
	var tr: int = (spur.halt.tritte - _pf.tritte) if spur.get("halt") else -1
	print("PFOTE %s: Rumpf %.1f° in %d Bildern gedreht, Tritte %d, Hub höchstens %.3f m, Weg am Boden (Hub unter 1 cm) je Pfote %s m" % [was, rad_to_deg(angle_difference(_pf.r0, spur.rotation.y)), _pf.dreh_bilder, tr, _pf.hub, "/".join(_pf.gleit.map(func(x): return "%.3f" % x))])
	_pf = {}


func _lauf() -> void:
	root.size = Vector2i(540, 960)
	_deck()
	var teil := _env("TEIL", "dorf")
	if teil == "dorf":
		await _dorf()
	else:
		await _kampf(teil)
	quit(0)


## 2199-Ü51 (Chef 19:13): Kamera je Moment selbst wählen: von der Seite bis Halbvorn (90° bis 45° von vorn, Blick [r0]), Höhe so, dass
## die Strahlen von der Kamera zu Kopf und allen Füßen/Pfoten von [f] frei sind: keine Figur aus [andere] (auch an den Stellen [plaetze])
## dazwischen und kein gesperrtes Feld der Karte [karte] unter 2,5 m; sonst die nächste Stellung
func _punkte(f: Node3D) -> Array:
	var sk := _skelett(f)
	var p: Array = []
	if sk:
		for i in sk.get_bone_count():
			var n := sk.get_bone_name(i).to_lower()
			if NAH != "" or n.contains("head") or n.contains("foot") or n.contains("paw") or n.contains("kopf") or n.contains("fuss"):     # 2199-Ü62: NAH alle Knochen (Rumpf, Brust frei)
				if NAH == "" and (n.contains("end") or n.contains("top")): continue
				p.append(sk.global_transform * sk.get_bone_global_pose(i).origin)
	if p.size() < 3:     # ohne erkennbare Knochen: Kopf und vier Ecken am Boden
		p = [f.global_position + Vector3.UP * 1.6]
		for d in [Vector3(0.3, 0, 0.3), Vector3(-0.3, 0, 0.3), Vector3(0.3, 0, -0.3), Vector3(-0.3, 0, -0.3)]:
			p.append(f.global_position + d + Vector3.UP * 0.05)
	return p


func _skelett(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.get_children():
		var s := _skelett(c)
		if s: return s
	return null


func _frei(von: Vector3, zu: Vector3, f: Node3D, andere: Array, plaetze: Array, karte, rad := 0.45) -> bool:
	# Sperren: freie Plätze (Held unterwegs) 1,9 m hoch; jede andere Figur an ihrem Ort und an Kopf und Füßen (Lauf 21:14: ein Wolf
	# ist länger als 0,55 m, sein Kopf verdeckte die Beine des gemessenen), so hoch wie ihr Kopf plus 0,2 m
	var stellen: Array = []
	for pl in plaetze: stellen.append([pl, 1.9])
	for o in andere:
		if o == f or not is_instance_valid(o): continue
		var pk := _punkte(o)
		var hoch := 0.0
		for q in pk: hoch = maxf(hoch, q.y - o.global_position.y)
		hoch += o.global_position.y + 0.2
		stellen.append([o.global_position, hoch])
		for q in pk: stellen.append([q, hoch])
	for i in 41:
		var q := von.lerp(zu, i / 40.0)
		if i < 40:
			for s in stellen:
				if q.y < s[1] and Vector2(q.x - s[0].x, q.z - s[0].z).length() < rad: return false
		if karte and q.y < 2.5 and q.distance_to(zu) > 0.4 and not karte.begehbar(karte.pos_kachel(q)): return false
	return true


func _kamera(f: Node3D, r0: float, andere: Array, plaetze: Array = [], karte = null, seite := 1.0, hoehen := [1.4, 1.9, 2.5, 3.2], rad := 0.45) -> void:
	var vor := Vector3(sin(r0), 0.0, cos(r0))
	var pkt := _punkte(f)
	if NAH != "":     # 2199 A (Chef 22:10): Nahbild in Kopfhöhe, von Kopfhöhe bis höchstens 1 m darüber
		var kopf := 0.0
		for q in pkt: kopf = maxf(kopf, q.y)
		hoehen = [kopf + 0.1, kopf + 0.4, kopf + 0.7, kopf + 1.0, kopf + 1.4]
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for q in pkt:
		lo = lo.min(q)
		hi = hi.max(q)
	lo.y = minf(lo.y, f.global_position.y)
	var mitte := (lo + hi) * 0.5
	var gross := maxf(hi.y - lo.y + 0.25, Vector2(hi.x - lo.x, hi.z - lo.z).length())     # Kopf bis Fuß mit Rand, oder die Länge (Wolf)
	var weit := maxf(2.0 if NAH != "" else 3.0, (gross * 0.5 + 0.5) / tan(deg_to_rad(20.0)) * 1.15)     # fov 40° senkrecht; Hochformat: Breite 0,56 davon
	var wahl := Vector3.ZERO
	var text := "keine freie Stellung, Seite 2,2 m"
	for w in ([90, 75, 60, 45, 30, 15, 0] if NAH != "" else [90, 75, 60, 45]):     # Seite bis Halbvorn (NAH: bis von vorn); zuerst die Seite, zu der sie sich wendet
		for sg in [seite, -seite]:
			for h in hoehen:
				if wahl != Vector3.ZERO: continue
				var c: Vector3 = mitte + vor.rotated(Vector3.UP, deg_to_rad(w * sg)) * weit
				c.y = h
				var ok := true
				for q in pkt:
					if not _frei(c, q, f, andere, plaetze, karte, rad): ok = false
				if ok:
					wahl = c
					text = "%d° von vorn, %.1f m hoch, %.1f m weit" % [w, h, weit]
	if wahl == Vector3.ZERO:
		wahl = mitte + vor.rotated(Vector3.UP, PI / 2 * seite) * weit
		wahl.y = 2.2
	var KAM := OS.get_environment("KAM")     # 2199-Ü62: dieselbe Kamera für alt und neu: „x,y,z,mx,my,mz“ aus dem neuen Lauf
	if KAM != "":
		var z := KAM.split_floats(",")
		wahl = Vector3(z[0], z[1], z[2])
		mitte = Vector3(z[3], z[4], z[5])
		text = "fest aus KAM"
	print("FILM2199 Kamera %s, %d Punkte (Kopf, Füße); KAM=%.3f,%.3f,%.3f,%.3f,%.3f,%.3f" % [text, pkt.size(), wahl.x, wahl.y, wahl.z, mitte.x, mitte.y, mitte.z])
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.global_position = wahl
	cam.look_at(mitte)
	cam.fov = 40.0
	cam.make_current()


func _bis_da(h) -> void:
	for i in 300:
		await _warte(1.0 / 30.0)
		if h.weg.is_empty(): break
	await _warte(0.3)


func _dorf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("village", Vector2i(11, 7), "DOWN")
	spiel.ui.mess.visible = false
	spiel.ui.oben.visible = false
	spiel.ui.leiste.visible = false
	await _warte(0.5)
	var k = spiel.karte
	var held = spiel.held
	var wer: Leute = null     # die nächste stehende Person mit Drehbewegung, die nicht sitzt
	for l in spiel.leute_liste():
		if l.wende_kurve.is_empty() or not l.sitzt.is_empty() or l.daten.has("tier"): continue
		if wer == null or l.position.distance_to(held.position) < wer.position.distance_to(held.position): wer = l
	if wer == null:
		print("FILM2199 keine Person")
		return
	wer.warte = 999.0     # sie geht nicht fort; ihren Blick setzt nur das Spiel (2199-Ü51: Held tritt heran)
	wer.ziel = Vector2i(-1, -1)
	wer.weg.clear()
	spur = wer
	var pn := String(wer.daten.get("id", "")).capitalize()     # Name aus Spieldaten: kartenblatt.json name.de (liska: „Liska“)
	# erst fort mit dem Helden (er stand schon nah, sie schaute her), dann ihren eigenen Blick lesen
	for r in range(6, 9):
		if held.kachel.distance_to(wer.kachel) >= 6.0: break
		for dx in range(-r, r + 1):
			for dy in [-r, r]:
				var t: Vector2i = wer.kachel + Vector2i(dx, dy)
				if held.kachel.distance_to(wer.kachel) < 6.0 and k.begehbar(t) and not k.weg(t, wer.kachel).is_empty():
					held.setze(t, "UP")
	await _warte(1.0)
	for i in 240:     # bis sie wieder in ihren eigenen Blick (blick) steht
		if absf(angle_difference(wer.rotation.y, wer.blick)) < deg_to_rad(3.0): break
		await _warte(1.0 / 30.0)
	var r0: float = wer.blick
	print("FILM2199 dorf Anfang: Rumpf %.1f°, blick %.1f°, schaut %s, Held %s, Person %s" % [rad_to_deg(r0), rad_to_deg(wer.blick), wer.schaut, held.kachel, wer.kachel])
	var vor := Vector2(sin(r0), cos(r0))
	# Felder: innen (bis 3 Kacheln, Spielweg schaut_her) bei etwa 15° und über 25°, außen (4–5 Kacheln) in derselben Richtung
	var felder := {}
	for soll in [15.0, 40.0]:
		var best := Vector2i(-99, -99)
		var fehl := 99.0
		for dx in range(-3, 4):
			for dy in range(-3, 4):
				var d := Vector2i(dx, dy)
				if maxi(absi(dx), absi(dy)) < 2 or not k.begehbar(wer.kachel + d): continue
				var wi := rad_to_deg(absf(vor.angle_to(Vector2(dx, dy))))
				if (soll < 25.0 and wi > 22.0) or (soll > 25.0 and wi < 30.0): continue
				if absf(wi - soll) < fehl:
					fehl = absf(wi - soll)
					best = d
		var aussen := Vector2i(-99, -99)
		var fa := 99.0
		for dx in range(-6, 7):
			for dy in range(-6, 7):
				var d := Vector2i(dx, dy)
				if maxi(absi(dx), absi(dy)) < 4 or maxi(absi(dx), absi(dy)) > 5 or not k.begehbar(wer.kachel + d): continue
				var a := rad_to_deg(absf(Vector2(best).angle_to(Vector2(d))))
				if a < fa and not k.weg(wer.kachel + best, wer.kachel + d).is_empty():
					fa = a
					aussen = d
		felder[soll] = [wer.kachel + best, wer.kachel + aussen]
		print("FILM2199 dorf %.0f°: innen %s (%.1f°), außen %s" % [soll, best, rad_to_deg(absf(vor.angle_to(Vector2(best)))), aussen])
	_sage("%s steht, der Held ist weiter als 3 Felder" % pn)
	await _warte(MOMENT_S)
	for w0 in [15.0, 40.0]:
		var innen: Vector2i = felder[w0][0]
		var aussen: Vector2i = felder[w0][1]
		if held.kachel != aussen:
			held.geh_zu(k.kachel_pos(aussen))
			await _bis_da(held)
		var zu: float = atan2(k.kachel_pos(innen).x - wer.global_position.x, k.kachel_pos(innen).z - wer.global_position.z)
		for j in 150:     # Lauf 21:14: sie war dem Helden ausgewichen (weiche) und kam erst zurück; erst wenn sie wieder auf ihrem Feld steht
			if wer.global_position.distance_to(k.kachel_pos(wer.kachel)) < 0.05 and wer.weg.is_empty(): break
			await _warte(1.0 / 30.0)
		_kamera(wer, r0, spiel.leute_liste(), [k.kachel_pos(innen), k.kachel_pos(aussen), held.global_position], k, signf(angle_difference(r0, zu)))
		for i in (1 if STAND != "" else 3):
			var r_vor: float = wer.rotation.y
			_sage("Held tritt heran, %s wendet sich um etwa %.0f° zu, %d/3" % [pn, w0, i + 1])
			held.geh_zu(k.kachel_pos(innen))
			knipsen = true
			await _bis_da(held)
			await _warte(MOMENT_S)
			knipsen = false
			print("FILM2199 dorf %.0f° Moment %d: Rumpf %.1f° zum Helden gedreht" % [w0, i + 1, rad_to_deg(angle_difference(r_vor, wer.rotation.y))])
			var zum: float = atan2(held.global_position.x - wer.global_position.x, held.global_position.z - wer.global_position.z)
			print("FILM2199 dorf   Held liegt %.1f° neben dem Anfangsblick, Rumpf jetzt %.1f° neben dem Helden; blick %.1f°, Kachel %s Held %s" % [rad_to_deg(angle_difference(r0, zum)), rad_to_deg(angle_difference(zum, wer.rotation.y)), rad_to_deg(angle_difference(r0, wer.blick)), wer.kachel, held.kachel])
			r_vor = wer.rotation.y
			_sage("Held geht fort, %s blickt wieder wie vorher, %d/3" % [pn, i + 1])
			held.geh_zu(k.kachel_pos(aussen))
			await _bis_da(held)
			await _warte(MOMENT_S)
			print("FILM2199 dorf %.0f° Moment %d: Rumpf %.1f° zurück" % [w0, i + 1, rad_to_deg(angle_difference(r_vor, wer.rotation.y))])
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
	var r0: float = f.rotation.y
	_kamera(f, r0, kf.figures.values(), [], null, 1.0, [2.4, 3.2, 4.0, 5.0, 6.0, 7.0], 0.45)
	_sage("%s in Ruhe, Kampf angehalten" % name)
	await _warte(MOMENT_S)
	for w in [5.0, 15.0]:
		for i in (1 if STAND != "" else 3):
			var d: float = w if i % 2 == 0 else -w
			var rel: Vector3 = h.position - f.position
			rel = rel.rotated(Vector3.UP, deg_to_rad(d))
			h.position = f.position + rel
			h.home = h.position
			_kamera(f, r0, kf.figures.values(), [], null, signf(d), [2.4, 3.2, 4.0, 5.0, 6.0, 7.0], 0.45)     # 2199-Ü51: je Moment neu gewählt, der Held steht schon am neuen Platz; Sperre 0,45 m um Ort, Kopf und Füße jeder Figur, über die Pflanzen
			_sage("%s in Ruhe, Kampf angehalten: Ziel um %.0f° versetzt, %d/3" % [name, w, i + 1])
			var r_vor: float = f.rotation.y
			knipsen = true
			if PFOTE != "": _pfote_start()
			await _warte(MOMENT_S)
			if PFOTE != "": _pfote_ende("%s %.0f° Moment %d" % [name, w, i + 1])
			knipsen = false
			print("FILM2199 %s %.0f° Moment %d: Rumpf %.1f° gedreht" % [name, w, i + 1, rad_to_deg(angle_difference(r_vor, f.rotation.y))])
