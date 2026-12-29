extends SceneTree
# Garrick, Chef 29.12.: „hinterhergelaufen und dann haben sie einfach umgedreht … für den Spieler nicht nachvollziehbar“. Ohne Bild, im
# Flüsterwald: rennt der Held ans Feuer, folgt der Jäger bis an den Rand des Schutzkreises und Garrick wehrt ihn dort ab, kein Kampf im
# Kreis; geht der Held vorher wieder hinaus, geht die Jagd weiter. Entkommt er weit weg, bleibt das Tier stehen, sieht ihm mit seinem
# Rudel nach, gibt Laut und geht dann heim. Ebenso an Morwens Feuer im Tiefen Wald; Hineinlaufen am Feuer ist kein Kampf, der
# Aktionsknopf schon; bei zwei Verfolgern steht der Text einmal da. Aufruf: im Ordner godot mit --fixed-fps 30 -s res://tests/jagd_endet.gd; maßgeblich ist JAGDENDET.

var FEUER := Vector2i(10, 9)
var fehler := 0
var spiel
var h: Herde
var angriffe := []
var abwehr := []

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	if not FileAccess.file_exists("res://daten/forest.bin") and OS.get_environment("KERNTEST") == "1":
		print("ohne gebaute Modelle nicht geprüft"); print("JAGDENDET 0 Fehler"); quit(0); return
	Herde.beachten_nicht = false
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("forest", Vector2i(10, 10), "RIGHT")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	h = spiel.herde
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, _e, _w): angriffe.append(m))
	h.abgewehrt.connect(func(_z, wo): abwehr.append(wo))
	spiel.set_process(false)
	for art in ["wolf", "goblin"]:
		_ans_feuer(art)
		_wieder_hinaus(art)
		_weit_weg(art)
	_rudel_schaut("Heimgrenze", Vector2i(10, 15), Vector2i(10, 22), Vector2i(14, 25))
	_rudel_schaut("Feuer", Vector2i(10, 12), Vector2i(10, 19), Vector2i(9, 26))
	_kreis_ohne_text()
	_am_rand("Garrick")
	await _text_einmal()
	await _verschwindet()
	_hoechstens()
	await _im_gespraech()
	await _vorgeladen()
	spiel.betrete("deep_forest", Vector2i(21, 20), "DOWN")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	h = spiel.herde
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, _e, _w): angriffe.append(m))
	h.abgewehrt.connect(func(_z, wo): abwehr.append(wo))
	spiel.set_process(false)
	FEUER = Vector2i(21, 21)
	_am_rand("Morwen")
	print("JAGDENDET %d Fehler" % fehler)
	quit(1 if fehler else 0)

func feld(p: Vector2i) -> int: return absi(p.x - FEUER.x) + absi(p.y - FEUER.y)

## ein Jäger mitten in der Jagd, allein auf der Karte
func jaeger(art: String, wo: Vector2i, heim: Vector2i, rudel := 0) -> Streuner:
	for s in h.liste.duplicate(): h._raeume(s)
	h.liste.clear()
	Herde.bestand[spiel.karte.id] = []
	h.frieden_bis = 0
	h.zufall.seed = 1
	angriffe.clear(); abwehr.clear()
	var d := {"art": art, "kachel": wo, "heim": heim, "blick": Vector2i(-1, 0), "nr": 1, "jagt": true, "begleiter": rudel}
	Herde.bestand[spiel.karte.id].append(d)
	var s: Streuner = h._zeige(d)
	h._baue_alle()
	if rudel > 0:     # sein Rudel steht schon bei ihm
		s.sofort = true
		s.naechst_ms = 1 << 40
		for i in 40: h.schritt(0.05)
	s.naechst_ms = h.jetzt
	return s

func held(p: Vector2i) -> void: spiel.held.setze(p, "RIGHT")

## Länge des Wegs, -1: er führt durch einen anderen Schutzkreis (dort geht kein Monster)
func _frei_weg(von: Vector2i, p: Vector2i) -> int:
	var w: Array = spiel.karte.weg(von, p)
	return -1 if w.any(func(k): return not h.sicher(k).is_empty() and feld(k) > 4 or not spiel.karte.ausgang(k).is_empty()) else w.size() - 1

## frei begehbare Kachel in [n] Feldern Wegs vom Feuer, östlich
func fern(n: int, von := Vector2i(10, 10)) -> Vector2i:
	for y in spiel.karte.hoehe:
		for x in range(FEUER.x, spiel.karte.breite):
			var p := Vector2i(x, y)
			if spiel.karte.begehbar(p) and spiel.karte.ausgang(p).is_empty() and h.sicher(p).is_empty() and _frei_weg(von, p) == n: return p
	return Vector2i(-1, -1)

func _ans_feuer(art: String) -> void:
	# neun Felder Wegs hinter dem Rennenden, neun vom Heim: nach den alten Grenzen (7 und 9) kehrte er unterwegs um
	held(Vector2i(10, 10))
	var wo := fern(9)
	var s := jaeger(art, wo, wo)
	var t := 0.0
	while t < 14.0 and s.jagt:
		h.schritt(0.05); t += 0.05
	print("%s: Ende nach %.1f s auf %s, %d Felder vom Feuer" % [art, t, s.kachel, feld(s.kachel)])
	pruefe(not s.jagt and s.heimweg and abwehr.size() == 1 and feld(s.kachel) == 4 + int(BrsHeld.welt()["verfolgen"]["rand_felder"]), "%s folgt bis an den Rand des Schutzkreises, dort Abwehr (%d mal)" % [art, abwehr.size()])
	pruefe(angriffe.is_empty(), "%s: kein Kampf im Schutzkreis" % art)
	# kommt er nicht hin, endet es mit der Zeit, sichtbar
	s = jaeger(art, wo, wo)
	t = 0.0
	while t < 14.0 and s.jagt:
		s.kachel = wo; s.von = wo; s.naechst_ms = mini(s.naechst_ms, h.jetzt + 200)
		h.schritt(0.05); t += 0.05
	pruefe(not s.jagt and t <= float(BrsHeld.welt()["verfolgen"]["ans_feuer_ms"]) / 1000.0 + 0.5, "%s: kommt er nicht hin, gibt er nach der Zeitgrenze auf (%.1f s)" % [art, t])

func _wieder_hinaus(art: String) -> void:
	held(Vector2i(10, 10))
	var wo := fern(7)
	var s := jaeger(art, wo, wo)
	for i in 10: h.schritt(0.05)
	pruefe(s.jagt and abwehr.is_empty(), "%s folgt, solange er nicht am Rand ist" % art)
	var p := s.kachel
	for d in [Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2), Vector2i(2, 0), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
		if h.frei(p + d): held(p + d); break
	for i in 100:
		if angriffe.is_empty(): h.schritt(0.05)
	pruefe(angriffe == [art], "%s: verlässt der Held den Kreis vorher, geht die Jagd weiter bis zum Kampf %s" % [art, angriffe])

func _weit_weg(art: String) -> void:
	var wo := Vector2i(16, 9)
	held(fern(9, wo))
	var ab: Vector2i = spiel.held.kachel - wo
	pruefe(absi(ab.x) + absi(ab.y) > 7 and h.sicher(spiel.held.kachel).is_empty(), "der Held ist weiter als 7 Felder weg (%s)" % ab)
	var s := jaeger(art, wo, fern(3, wo), 2)
	h.schritt(0.05)
	var vorher := s.kachel
	var steht := 0.0
	var schaut := 0.0
	var rudel_schaut := 0
	var zeichen := false
	while steht < 5.0 and s.kachel == vorher and s.gang == null:
		h.schritt(0.05); steht += 0.05
		if s.ausruf.visible: zeichen = true
		var zu: Vector3 = s.position.direction_to(spiel.held.position)
		if absf(angle_difference(s.gedreht, atan2(zu.x, zu.z))) < PI / 6.0: schaut += 0.05
		if steht > 1.2 and steht < 1.25:
			for b in s.gefolge:
				var z2: Vector3 = b.position.direction_to(spiel.held.position)
				if absf(angle_difference(b.gedreht, atan2(z2.x, z2.z))) < PI * 0.4: rudel_schaut += 1     # acht Richtungen, unter 45 Grad dreht keiner nach (begleiter.gd)
	print("%s: steht %.2f s, sieht ihm davon %.2f s nach, %d von %d Begleitern auch" % [art, steht, schaut, rudel_schaut, s.gefolge.size()])
	pruefe(not s.jagt and s.heimweg and abwehr.is_empty() and angriffe.is_empty(), "%s gibt auf, ohne Abwehr und Kampf" % art)
	pruefe(steht >= 1.5 and schaut >= 1.0, "%s bleibt stehen und sieht dem Helden nach" % art)
	pruefe(s.gefolge.size() == 2 and rudel_schaut == 2, "%s: sein Rudel sieht mit hin" % art)
	pruefe(not zeichen, "%s: kein rotes Zeichen, die Jagd ist vorbei" % art)
	for i in 160: h.schritt(0.05)
	pruefe(absi(s.kachel.x - s.heim.x) + absi(s.kachel.y - s.heim.y) <= 1, "%s geht danach heim" % art)

## Zwei Verfolger, der Held steht am Rand des Kreises und läuft in den ersten hinein: kein Kampf, beide werden abgewehrt; mit dem
## Aktionsknopf greift er an
func _am_rand(wer: String) -> void:
	var paar := []
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var p := Vector2i(x, y)
			if feld(p) != 4 or not spiel.karte.begehbar(p): continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				held(p)
				if paar.is_empty() and feld(p + d) == 5 and h.sicher(p + d).is_empty() and spiel.karte.begehbar(p + d) and spiel.karte.ausgang(p + d).is_empty(): paar = [p, p + d]
	pruefe(not paar.is_empty(), "%s: Platz am Rand des Kreises" % wer)
	if paar.is_empty(): return
	held(paar[0])
	var s := jaeger("goblin", paar[1], paar[1])
	var zweiter := Vector2i(-1, -1)
	for y in range(-4, 5):
		for x in range(-4, 5):
			var q: Vector2i = paar[1] + Vector2i(x, y)
			if absi(x) + absi(y) in [2, 3] and h.frei(q): zweiter = q
	var d := {"art": "wolf", "kachel": zweiter, "heim": zweiter, "blick": Vector2i(-1, 0), "nr": 2, "jagt": true, "begleiter": 0}
	Herde.bestand[spiel.karte.id].append(d)
	var s2: Streuner = h._zeige(d)
	h._baue_alle()
	s2.naechst_ms = h.jetzt
	s.naechst_ms = h.jetzt + 1000
	spiel.held.position = s.position + Vector3(0.3, 0, 0)     # mitten hinein, gezählt wird er noch im Kreis
	for i in 10: h.schritt(0.05)
	pruefe(s.jagt and angriffe.is_empty(), "%s: Hineinlaufen in den Jäger am Feuer ist kein Kampf %s" % [wer, angriffe])
	held(paar[0])
	h.greife_an(s)
	pruefe(angriffe == ["goblin"], "%s: der bewusste Angriff bleibt %s" % [wer, angriffe])
	angriffe.clear()
	for i in 240: h.schritt(0.05)
	pruefe(abwehr.size() == 2 and not s.jagt and not s2.jagt and angriffe.is_empty(), "%s: beide Verfolger abgewehrt (%d), kein Kampf %s" % [wer, abwehr.size(), angriffe])

## Mitten aus dem Lauf: das ganze Rudel steht und schaut zum Helden, bis der Anführer wendet; dann geht es heim, ohne dass er durch
## einen der Seinen läuft
func _rudel_schaut(wo: String, hp: Vector2i, von: Vector2i, heim: Vector2i) -> void:
	held(hp)
	var s := jaeger("goblin", von, heim, 2)
	var t := 0.0
	while t < 14.0 and s.jagt:
		h.schritt(0.05); t += 0.05
	pruefe(not s.jagt and s.gefolge.size() == 2 and s.gefolge.all(func(b): return b.wach), "%s: das Rudel gibt auf (%.1f s)" % [wo, t])
	var zum := func(n: Node3D, grad: float) -> bool:
		var zu: Vector3 = n.position.direction_to(spiel.held.position)
		return absf(angle_difference(n.gedreht, atan2(zu.x, zu.z))) < deg_to_rad(grad)
	var bis := 0.0
	var weg := []
	t = 0.0
	while t < 4.0 and (t < 0.7 or zum.call(s, 45.0)):
		var alt := s.gefolge.map(func(b): return b.position)
		h.schritt(0.05); t += 0.05
		if t < 0.7: continue     # auslaufen und hinwenden
		bis = t
		for i in 2:
			var b: Begleiter = s.gefolge[i]
			if not zum.call(b, 70.0) or b.position.distance_to(alt[i]) > 0.02: weg.append("%.2f s Nr. %d %.0f Grad %.2f m" % [t, i, rad_to_deg(b.gedreht), b.position.distance_to(alt[i])])
	pruefe(bis >= 1.0 and weg.is_empty(), "%s: alle stehen und schauen zum Helden, bis der Anführer wendet (%.2f s), %d Verstöße %s" % [wo, bis, weg.size(), weg.slice(0, 4)])
	var eng := INF
	for i in 120:
		h.schritt(0.05)
		for b in s.gefolge:
			var k := Begleiter.leib(s.art)
			var d := Begleiter.achse(s.gedreht)
			var m := Vector2(s.position.x, s.position.z)
			eng = minf(eng, b.luft_zu(b.ort, b.gedreht, m - d * float(k["hinten"]), m + d * float(k["vorn"]), float(k["breit"])))
	pruefe(eng > -0.05, "%s: auf dem Heimweg läuft er durch keinen der Seinen (engste Stelle %.2f m)" % [wo, eng])

## wie weit die Flächen einer Figur im Bild ausgeblendet sind, jeder Wert einmal; 9: im Raster der Toten, das zerfällt sichtbar in Punkte
func _fort_anteile(f: Streuner) -> Array:
	var r := []
	for mi: MeshInstance3D in f.figur.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i) as ShaderMaterial
			if m == null: continue
			var farbe := m
			while farbe.next_pass is ShaderMaterial: farbe = farbe.next_pass
			var x := 0.0
			if farbe != m:
				x = float(farbe.get_shader_parameter("weg"))
				if m.shader.code.count("#define SCHATTEN") != 1 or m.get_shader_parameter("weg") != farbe.get_shader_parameter("weg"): x = 8.0     # ohne seinen Schlagschatten
			elif m.get_shader_parameter("weg") != null and float(m.get_shader_parameter("weg")) > 0.0: x = 9.0
			if not r.has(x): r.append(x)
	for mi: MeshInstance3D in f.figur.find_children("*schatten", "MeshInstance3D", true, false):     # unter Leib und Pfoten
		var y = (mi.material_override as ShaderMaterial).get_shader_parameter("weg")
		if not r.has(float(y if y != null else 0.0)): r.append(float(y if y != null else 0.0))
	return r

## ein Begleiter außer Sicht bleibt mit dem Anführer nur eine Weile zu sehen, und danach sieht er auch den Schleichenden nicht
func _hoechstens() -> void:
	var n: Nebel = spiel.nebel
	held(Vector2i(10, 12))
	var s := jaeger("wolf", Vector2i(10, 15), Vector2i(10, 15), 1)
	var b: Begleiter = s.gefolge[0]
	for x in [s, b]: x.kachel = Vector2i(10, 15)
	n.schritt(1.0)
	h.zeige_sicht(n, 1.0)
	pruefe(s.visible and b.visible and not b.nachhall, "Obergrenze: beide in Sicht")
	b.kachel = Vector2i(10, 24)
	pruefe(n.zeigt(s.kachel) and not n.zeigt(b.kachel), "Obergrenze: nur der Anführer ist noch in Sicht")
	var grenze := int(BrsHeld.welt()["verfolgen"]["sicht_rudel_ms"])
	var halt := int(Begleiter.werte()["sicht_halten_ms"])
	var weg_nach := -1
	var auge_bis := 0
	var stufe := 0.0
	var sprung := 0.0
	for t in range(50, 8000, 50):
		h.jetzt += 50
		h.zeige_sicht(n, 0.05)
		if b.visible and not b.nachhall: auge_bis = t
		if not b.visible and weg_nach < 0: weg_nach = t
		if b.visible: sprung = maxf(sprung, b.schwund - stufe); stufe = b.schwund
	pruefe(weg_nach > halt and weg_nach <= grenze + halt + 50 and s.visible, "Obergrenze: der Begleiter verschwindet nach %d ms (höchstens %d), der Anführer bleibt" % [weg_nach, grenze + halt])
	pruefe(sprung <= 0.25 and stufe >= 0.75, "Obergrenze: auch dann blendet er aus (Sprung %.2f, zuletzt %.2f)" % [sprung, stufe])
	pruefe(auge_bis <= halt, "Obergrenze: als Auge zählt er nur %d ms nach dem letzten Blick auf ihn" % auge_bis)

## im Gespräch steht die Uhr der Tiere; das Blenden steht mit und läuft danach weiter
func _im_gespraech() -> void:
	held(Vector2i(10, 12))
	var s := jaeger("goblin", Vector2i(10, 15), Vector2i(10, 15))
	s.naechst_ms = 1 << 40
	spiel.set_process(true)
	for i in 40: await process_frame
	s.kachel = Vector2i(10, 24); s.von = s.kachel; s.position = spiel.karte.kachel_pos(s.kachel); s.gang = null; s.bewegt_ms = -100000
	for i in 100:
		await process_frame
		if s.schwund > 0.3: break
	var vor := s.schwund
	var uhr: int = h.jetzt
	spiel.ui.sage([{"text": "…"}])
	for i in 30: await process_frame
	pruefe(spiel.ui.spricht() and vor > 0.3 and vor < 1.0 and s.schwund == vor and s.visible and h.jetzt == uhr, "im Gespräch stehen Uhr und Blenden (%.2f, dann %.2f)" % [vor, s.schwund])
	while spiel.ui.spricht(): spiel.ui.weiter()
	for i in 30: await process_frame
	pruefe(not s.visible and h.jetzt > uhr, "nach dem Gespräch blendet es zu Ende")
	spiel.set_process(false)

## der durchscheinende Stoff gilt je Art erst als geladen, wenn er vor der Kamera gezeichnet ist; das Tier selbst steht im Nebel
func _vorgeladen() -> void:
	held(Vector2i(10, 12))
	h.set_process(false)
	for a in ["wolf", "giant_spider", "kobold"]:
		Streuner._weich_geladen.erase(a); Streuner._weich_wartet.clear()
		var s := jaeger(a, Vector2i(10, 24), Vector2i(10, 24))
		s.visible = false
		var kam := root.get_viewport().get_camera_3d()
		pruefe(s.weich_vorladen() and not Streuner._weich_geladen.has(a), "%s im Nebel: vor dem Zeichnen nicht abgehakt" % a)
		var probe: Node3D = Streuner._weich_wartet.get(a)
		pruefe(probe != null and probe.get_parent() == kam and probe.is_visible_in_tree() and kam.is_position_in_frustum(probe.global_position) and probe.get_child_count() > 0, "%s: seine Netze liegen im Bild der Kamera" % a)
		if probe == null: continue
		probe.visible = false
		Streuner._weich_gezeichnet()
		pruefe(not Streuner._weich_geladen.has(a), "%s: eine unsichtbare Probe zählt nicht" % a)
		s.weich_vorladen()
		Streuner._weich_gezeichnet()
		pruefe(Streuner._weich_geladen.has(a) and not s.weich_vorladen(), "%s: gezeichnet ist sie geladen, nur einmal" % a)
		pruefe(_fort_anteile(s) == [0.0], "%s: das Tier selbst behält dabei seinen Stoff" % a)
	h.set_process(true)
	await process_frame

## Am Rand der Sicht: kein Tier ist im selben Augenblick weg, in dem es aus der Sicht tritt; das Rudel verschwindet zusammen. Wen der
## Spieler noch nicht gesehen hat, den zeigt auch ein Gefährte in Sicht nicht
func _verschwindet() -> void:
	var n: Nebel = spiel.nebel
	var halt := int(Begleiter.werte()["sicht_halten_ms"])
	held(Vector2i(10, 12))
	var s := jaeger("goblin", Vector2i(10, 16), Vector2i(9, 26), 2)
	spiel.set_process(true)
	for i in 5: await process_frame
	s.heimweg = true
	s.naechst_ms = h.jetzt
	var alle: Array = [s] + s.gefolge
	var zuletzt := alle.map(func(_f): return -1)
	var fort := alle.map(func(_f): return -1)
	var stufen := alle.map(func(_f): return {})
	for i in 400:
		await process_frame
		for k in alle.size():
			if n.zeigt(alle[k].kachel): zuletzt[k] = h.jetzt
			if alle[k].visible:
				fort[k] = -1
				for x in _fort_anteile(alle[k]): stufen[k][snappedf(x, 0.01)] = true
			elif fort[k] < 0: fort[k] = h.jetzt
		if not fort.has(-1): break
	var rest := range(alle.size()).map(func(k): return fort[k] - zuletzt[k])
	pruefe(not zuletzt.has(-1) and not fort.has(-1) and rest.min() >= halt, "Rand der Sicht: keiner ist schlagartig weg (nach dem letzten Blick noch %s ms)" % [rest])
	pruefe(fort.max() == fort.min(), "Rand der Sicht: das Rudel verschwindet zusammen (%s)" % [fort.map(func(x): return x - fort.min())])
	var grob := stufen.map(func(d):
		var w: Array = d.keys()
		w.sort()
		w.append(1.0)
		return range(1, w.size()).map(func(i): return w[i] - w[i - 1]).max())
	pruefe(grob.max() <= 0.25, "Rand der Sicht: jeder blendet aus, größter Sprung %s" % [grob])
	# wieder in Sicht: er blendet ein und ist dann ganz da
	s.position = spiel.karte.kachel_pos(Vector2i(10, 15)); s.kachel = Vector2i(10, 15); s.von = s.kachel; s.gang = null
	s.naechst_ms = 1 << 40; s.bewegt_ms = -100000
	await process_frame
	var erst: float = s.schwund
	for i in 30: await process_frame
	pruefe(s.visible and erst > 0.5 and _fort_anteile(s) == [0.0], "Rand der Sicht: taucht er auf, blendet er ein (%.2f, dann %.2f)" % [erst, s.schwund])
	# neu im Nebel, ein Begleiter in Sicht: der Anführer bleibt verborgen
	spiel.set_process(false)
	var neu := jaeger("goblin", Vector2i(10, 21), Vector2i(10, 21), 2)
	var b: Begleiter = neu.gefolge[0]
	b.wach = true
	var p: Vector3 = spiel.karte.kachel_pos(Vector2i(10, 15))
	b.ort = Vector2(p.x, p.z)
	b.position = p
	spiel._process(0.0)
	pruefe(b.visible and not neu.visible and not n.zeigt(neu.kachel), "Rand der Sicht: ein Ungesehener bleibt im Nebel verborgen")

## zwei Tiere kurz nacheinander: derselbe Satz beginnt nicht von vorn
func _text_einmal() -> void:
	var satz: String = Sprache.t(h.sicher(FEUER)["text"])
	h.gemeldet.emit(satz)
	for i in 3: await process_frame
	var bis: int = spiel.ui.notiz_bis
	OS.delay_msec(50)
	h.gemeldet.emit(satz)
	pruefe(spiel.ui.zeigt_kurz(satz) and spiel.ui.notiz_bis == bis, "der Satz am Feuer steht einmal da und beginnt nicht neu")

## Schutzorte, an denen niemand etwas sagt (kein Text): wie bisher keine Verfolgung bis an den Rand
func _kreis_ohne_text() -> void:
	held(Vector2i(10, 10))
	var wo := fern(6)
	var schutz: Array = h.schutz
	h.schutz = schutz.map(func(z): var o: Dictionary = z.duplicate(); o.erase("text"); return o)
	var s := jaeger("wolf", wo, wo)
	h.schritt(0.05)
	pruefe(not s.jagt and s.kachel == wo, "ohne Text am Schutzort endet die Jagd gleich")
	h.schutz = schutz
