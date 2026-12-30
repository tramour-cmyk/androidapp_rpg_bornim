extends SceneTree
# Rudel auf der Karte im ganzen Spiel (spiel.tscn), was rudel_karte.gd mit Ersatz nicht sieht:
#  1. Ein Spielstand vom 11.11. (tests/golden, vor den Rudeln) lädt in den Tiefen Wald; Monster stehen da, der neue Spielstand enthält
#     keine Felder der Rudel (sie leben nur in der Sitzung), und ein Monster ohne Begleiterzahl bekommt eine wie die Kampfgruppe.
#  2. Das Betreten baut keine Figur eines Begleiters; danach entstehen sie nach und nach, geweckt wird nichts vor den Augen des Spielers.
#  3. Grimmzahn hat seine Leibwache bei sich, so viele wie im Kampf; Gespräch und Kampfgruppe bleiben; besiegt sind alle fort.
# Aufruf: im Ordner godot --headless --fixed-fps 30 -s res://tests/rudel_spiel.gd; maßgeblich ist die Zeile RUDELSPIEL.

const GOLDEN := "res://tests/golden/spielstand_v2_1111.json"
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print("RUDELSPIEL %s %s" % ["gut   " if ok else "FEHLER", was])
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func _begleiter(spiel: Node) -> Array:
	var r := []
	for s in spiel.herde.liste + spiel.herde.gaeste: r.append_array(s.gefolge)
	return r

## Zwei Lagen vom 30.12.: Ein Wolf klemmt hinter Grimmzahn an der Nordwand, der Held geht daran vorbei. Grimmzahn wartete 1,5 s und
## drehte dann langsam durch ihn hindurch (0,55 m tief). [Wolf, anderer Wolf (Ort bei Grimmzahn, Blick in Grad), Grimmzahns Blick, Weg des Helden]
const KLEMMEN := [
	[Vector3(-0.232, -2.585, 39.16), Vector3(4.575, 0.949, -106.53), 145.44, [Vector2(0.80, -1.16), Vector2(-3.48, -1.16)]],
	[Vector3(-0.236, -2.580, 39.16), Vector3(3.518, -0.458, 67.50), 144.58, [Vector2(0.82, -1.16), Vector2(0.0, -1.16), Vector2(0.0, -2.32), Vector2(-2.32, -2.32)]]]

func _klemme(spiel: Node, g: Streuner, grimm: Leute) -> void:
	var m := Vector2(grimm.position.x, grimm.position.z)
	var kd := Begleiter.leib("dire_wolf")
	for nr in KLEMMEN.size():
		var lage: Array = KLEMMEN[nr]
		var weg: Array = lage[3]
		var luft := INF
		var wartet := 0.0
		var laengst := 0.0
		var ab := INF      # so weit schaut er am Ende noch am Helden vorbei
		var stelle := func(p: Vector2) -> void:
			spiel.held.position = Vector3(m.x + p.x, spiel.held.position.y, m.y + p.y)
			spiel.held.kachel = spiel.karte.pos_kachel(spiel.held.position)
		stelle.call(weg[0])
		for i in 2:
			var b: Begleiter = g.gefolge[i]
			b._steh(spiel.herde.jetzt)
			b.schub = Vector2.ZERO
			b.tempo = 0.0
			b.ort = m + Vector2(lage[i].x, lage[i].y)
			b.gedreht = deg_to_rad(lage[i].z)
			b._stelle_hin()
		grimm.rotation.y = deg_to_rad(lage[2])
		var i_weg := 1
		var p: Vector2 = weg[0]
		for i in 360:
			if i_weg < weg.size():
				p = p.move_toward(weg[i_weg], 0.0258)      # 45 Bilder je Kachel
				if p == weg[i_weg]: i_weg += 1
			stelle.call(p)
			var vor := grimm.rotation.y
			await process_frame
			var d := Begleiter.achse(grimm.rotation.y)
			for b in g.gefolge:
				luft = minf(luft, b.luft_zu(b.ort, b.gedreht, m - d * float(kd["hinten"]), m + d * float(kd["vorn"]), float(kd["breit"])))
			var hin := atan2(p.x, p.y)
			ab = absf(angle_difference(grimm.rotation.y, hin))
			wartet = wartet + 1.0 / 30.0 if ab > 0.2 and absf(angle_difference(vor, grimm.rotation.y)) < 0.001 else 0.0
			laengst = maxf(laengst, wartet)
		pruefe(luft > 0.0, "Klemme %d: Grimmzahn dreht nie durch den Wolf an der Wand (%.2f m)" % [nr + 1, luft])
		pruefe(ab < 0.2 and laengst < 5.0, "Klemme %d: der Wolf geht heraus, Grimmzahn schaut wieder zum Helden (wartet höchstens %.1f s, am Ende %.0f Grad daneben)" % [nr + 1, laengst, rad_to_deg(ab)])

## Findet der Wolf keinen Weg hinaus, wartet Grimmzahn und schaut nur mit dem Kopf zum Helden: Ansprechen, Kampf und Rückkehr gehen trotzdem
func _wartet(spiel: Node, g: Streuner, grimm: Leute) -> void:
	var m := Vector2(grimm.position.x, grimm.position.z)
	var kd := Begleiter.leib("dire_wolf")
	var b: Begleiter = g.gefolge[0]
	var luft := [INF]
	var bild := func(fest: bool) -> void:
		if fest:
			b._steh(spiel.herde.jetzt)
			b._such_ab = spiel.herde.jetzt + 100000
			b.tempo = 0.0
			b.ort = m + Vector2(KLEMMEN[0][0].x, KLEMMEN[0][0].y)
			b.gedreht = deg_to_rad(KLEMMEN[0][0].z)
			b._stelle_hin()
		await process_frame
		var d := Begleiter.achse(grimm.rotation.y)
		luft[0] = minf(luft[0], b.luft_zu(b.ort, b.gedreht, m - d * float(kd["hinten"]), m + d * float(kd["vorn"]), float(kd["breit"])))
	spiel.held.position = Vector3(m.x - 2.32, spiel.held.position.y, m.y - 1.16)
	spiel.held.kachel = spiel.karte.pos_kachel(spiel.held.position)
	b.raus_weg.clear()
	grimm.rotation.y = deg_to_rad(KLEMMEN[0][2])
	for i in 90: await bild.call(true)
	var kopf: float = grimm.modell.neck.now
	var hin := rad_to_deg(angle_difference(grimm.rotation.y, atan2(-2.32, -1.16)))
	pruefe(luft[0] > 0.0 and absf(hin) > 45.0 and absf(kopf) > 45.0 and signf(kopf) == signf(hin), "kein Weg hinaus: Grimmzahn bleibt stehen (%.2f m), der Kopf folgt dem Helden (%.0f Grad, dorthin %.0f)" % [luft[0], kopf, hin])
	spiel.sprich(grimm)
	pruefe(spiel.ui.spricht(), "abgewandt lässt er sich ansprechen")
	for i in 40: await bild.call(true)
	pruefe(luft[0] > 0.0, "im Gespräch dreht er sich auch nicht durch den Wolf (%.2f m)" % luft[0])
	for i in 20:
		if spiel.im_kampf: break
		spiel.ui.weiter()
		await process_frame
	var geflohen := false
	for i in 1800:
		await process_frame
		if geflohen and not spiel.im_kampf: break
		if geflohen: continue
		for n in spiel.get_children():
			if n.get_script() == load("res://kampf/aufruf.gd") and n.kampf != null and n.kampf.mars != null and i > 30:
				n._fertig("FLED")
				geflohen = true
				break
	pruefe(geflohen and not spiel.im_kampf, "und der Kampf beginnt und endet")
	b._such_ab = 0
	luft[0] = INF
	for i in 240:
		spiel.held.position = Vector3(m.x - 2.32, spiel.held.position.y, m.y - 1.16)
		spiel.held.kachel = spiel.karte.pos_kachel(spiel.held.position)
		await bild.call(false)
	hin = rad_to_deg(angle_difference(grimm.rotation.y, atan2(-2.32, -1.16)))
	pruefe(luft[0] > 0.0 and absf(hin) < 12.0 and absf(grimm.modell.neck.now) < 1.0 and g.gefolge.all(func(x: Begleiter) -> bool: return x.wach), "danach geht der Wolf heraus und Grimmzahn wendet sich ganz zum Helden (%.0f Grad daneben, %.2f m)" % [hin, luft[0]])

func _lauf() -> void:
	var eigene := {}   # die Spielstände des Rechners
	for n in range(1, Spielstand.PLAETZE + 1):
		if FileAccess.file_exists(Spielstand.datei(n)): eigene[n] = FileAccess.get_file_as_string(Spielstand.datei(n))
		Spielstand.loesche(n)
	var alt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(GOLDEN))
	alt["ort"]["karte"] = "deep_forest"
	alt["ort"]["x"] = 22
	alt["ort"]["y"] = 11
	var text := JSON.stringify(alt)
	pruefe(not text.contains("begleiter"), "der alte Stand kennt keine Begleiter")

	# 1. laden
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	Spielstand.platz = 1
	var q := FileAccess.open(Spielstand.datei(1), FileAccess.WRITE)
	q.store_string(text)
	q.close()
	Herde.neues_spiel()
	Herde.beachten_nicht = true
	spiel.starte({"laden": true, "platz": 1})
	for i in 400:
		await process_frame
		if spiel.karte.id == "deep_forest" and spiel.herde != null: break
	pruefe(spiel.karte.id == "deep_forest" and spiel.held.kachel == Vector2i(22, 11), "alter Spielstand lädt im Tiefen Wald: %s %s" % [spiel.karte.id, spiel.held.kachel])
	pruefe(spiel.zustand.name == String(alt["zustand"]["name"]) and spiel.zustand.gold == int(alt["zustand"]["gold"]), "Name und Gold wie im alten Stand")
	pruefe(not spiel.herde.liste.is_empty() and spiel.herde.liste.all(func(s: Streuner) -> bool: return s.gefolge.size() == s.begleiter and s.begleiter == Begleiter.gruppe(s.art, s.begleiter).size() - 1), "jedes Monster dort hat sein Rudel")
	Herde.bestand["deep_forest"] = [{"art": "wolf", "kachel": Vector2i(12, 30), "heim": Vector2i(12, 30), "blick": Vector2i(0, 1), "nr": 2},
		{"art": "goblin", "kachel": Vector2i(10, 7), "heim": Vector2i(10, 7), "blick": Vector2i(0, 1), "nr": 1},
		{"art": "boar", "kachel": Vector2i(34, 9), "heim": Vector2i(34, 9), "blick": Vector2i(0, 1), "nr": 1}]
	spiel.betrete("deep_forest", Vector2i(22, 12), "UP")
	var zahlen: Array = spiel.herde.liste.map(func(s: Streuner) -> int: return s.begleiter)
	pruefe(zahlen.size() == 3 and zahlen[0] in [1, 2] and zahlen[1] == 2 and zahlen[2] == 0, "ohne Begleiterzahl: Wolf 1 oder 2, Goblin 2, Keiler keiner: %s" % [zahlen])
	pruefe(spiel.herde.liste.all(func(s: Streuner) -> bool: return s.gefolge.size() == s.begleiter), "so viele stehen auf der Karte")

	# 2. nach und nach, nichts taucht vor den Augen auf
	spiel.zustand.flaggen.erase(Geschichte.GRIMFANG_DEFEATED)
	Herde.bestand["deep_forest"].clear()
	for d in [["wolf", Vector2i(12, 30)], ["goblin", Vector2i(10, 7)], ["wolf", Vector2i(23, 9)]]:
		Herde.bestand["deep_forest"].append({"art": d[0], "kachel": d[1], "heim": d[1], "blick": Vector2i(0, 1), "nr": 2, "begleiter": 2})
	ModellSpeicher.leeren()
	spiel.blende.color.a = 1.0
	spiel.betrete("deep_forest", Vector2i(22, 12), "UP")
	var alle := _begleiter(spiel)
	pruefe(alle.size() == 8 and alle.all(func(b: Begleiter) -> bool: return b.bau == 0 and b.figur == null), "das Betreten baut keine Figur der %d Begleiter" % alle.size())
	var nahe := alle.filter(func(b: Begleiter) -> bool: return maxi(absi(b.anfuehrer.kachel.x - 22), absi(b.anfuehrer.kachel.y - 12)) <= int(Begleiter.werte()["wach_kacheln"]))
	for i in 24: await process_frame     # so viele Bilder zählt die kürzeste Ortstafel etwa
	pruefe(nahe.size() >= 4 and nahe.all(func(b: Begleiter) -> bool: return b.bau == Begleiter.FERTIG and b.figur != null), "unter der Blende stehen die %d nahen" % nahe.size())
	pruefe(alle.all(func(b: Begleiter) -> bool: return not b.kalt()), "und alle Modelle sind gelesen, im Spiel liest keiner mehr")
	spiel.blende.color.a = 0.0
	for i in 400:
		await process_frame
		if alle.all(func(b: Begleiter) -> bool: return b.bau == Begleiter.FERTIG): break
	pruefe(alle.all(func(b: Begleiter) -> bool: return b.bau == Begleiter.FERTIG and b.figur != null), "die fernen entstehen im Spiel in kleinen Stücken")
	pruefe(spiel.herde.liste[2].gefolge.all(func(b: Begleiter) -> bool: return b.wach), "das nahe Rudel ist da, bevor die Blende aufgeht")
	var kopie := ModellSpeicher.kopie("res://kampf/daten/kaufwolf-grau.bin", false)
	pruefe(kopie != null, "Kaufwolf da")
	if kopie != null:
		kopie.free()
		var stuecke := 0
		while not ModellSpeicher.vorrat("res://kampf/daten/kaufwolf-grau.bin", false, 0) and stuecke < 5000: stuecke += 1
		var teil := ModellSpeicher.kopie("res://kampf/daten/kaufwolf-grau.bin", false)
		var a := teil.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var ganz := ModellSpeicher.kopie("res://kampf/daten/kaufwolf-grau.bin", false)
		var c := ganz.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		pruefe(stuecke > 3 and stuecke < 5000 and a.get_animation_list() == c.get_animation_list() and a.get_animation("Gehen") != c.get_animation("Gehen"), "stückweise Kopie wie die ganze, eigene Bewegungen (%d Stücke)" % stuecke)
		teil.free()
		ganz.free()

	# 3. Grimmzahn
	pruefe(spiel.herde.gaeste.size() == 1, "Grimmzahn führt ein Rudel")
	if spiel.herde.gaeste.size() == 1:
		var g: Streuner = spiel.herde.gaeste[0]
		pruefe(g.gefolge.size() == Begleiter.gruppe("dire_wolf").size() - 1 and g.gefolge.size() == 2, "so viele Wölfe wie im Kampf: %d" % g.gefolge.size())
		var grimm: Leute
		for l in spiel.leute.get_children():
			if l is Leute and String(l.daten["id"]) == "grimfang": grimm = l
		var ort := grimm.position
		pruefe(not g in spiel.herde.liste and Herde.bestand["deep_forest"].size() == 3, "er zählt nicht als Streuner")
		pruefe(g.gefolge.all(func(b: Begleiter) -> bool: return b.wach and b.position.distance_to(grimm.position) < 4.0), "beide wach bei ihm: %s" % [g.gefolge.map(func(b: Begleiter) -> float: return snappedf(b.position.distance_to(grimm.position), 0.1))])
		for x in spiel.herde.liste.duplicate():      # die anderen Rudel hier streunen dem Helden in den Weg, dann beginnt deren Kampf
			spiel.herde.liste.erase(x)
			spiel.herde._raeume(x)
		# der Held kommt heran und geht um ihn herum: niemand steckt ineinander, kein Kampf durch die Wölfe
		var kaempfe := [0]
		spiel.herde.kampf.connect(func(_m: String, _e: String, _w: Streuner) -> void: kaempfe[0] += 1)
		var bahn: Array[Vector2i] = [Vector2i(22, 8), Vector2i(22, 6), Vector2i(24, 5), Vector2i(24, 4), Vector2i(23, 6), Vector2i(20, 6), Vector2i(20, 4), Vector2i(22, 6)]
		# gemächlich und im Lauf: die Leibwache darf nie erst warten, bis sie Platz macht (29.12., im Lauf -0.06 m)
		for schritte: int in [45, 30]:
			var luft := INF
			for i in range(1, bahn.size()):
				for k in schritte:
					spiel.held.position = spiel.karte.kachel_pos(bahn[i - 1]).lerp(spiel.karte.kachel_pos(bahn[i]), k / float(schritte))
					spiel.held.kachel = spiel.karte.pos_kachel(spiel.held.position)
					await process_frame
					var kd := Begleiter.leib("dire_wolf")
					var d := Begleiter.achse(grimm.rotation.y)
					var m := Vector2(grimm.position.x, grimm.position.z)
					for b in g.gefolge:
						luft = minf(luft, b.luft_zu(b.ort, b.gedreht, m - d * float(kd["hinten"]), m + d * float(kd["vorn"]), float(kd["breit"])))
					luft = minf(luft, g.gefolge[0].luft_zu(g.gefolge[0].ort, g.gefolge[0].gedreht, g.gefolge[1].ort - Begleiter.achse(g.gefolge[1].gedreht) * g.gefolge[1].hinten, g.gefolge[1].ort + Begleiter.achse(g.gefolge[1].gedreht) * g.gefolge[1].vorn, g.gefolge[1].breit))
			pruefe(luft > 0.0, "Grimmzahn wendet, der Held geht um ihn herum (%d Bilder je Stück): nie ineinander (%.2f m)" % [schritte, luft])
		pruefe(kaempfe[0] == 0 and grimm.position.is_equal_approx(ort), "kein Kampf durch die Leibwache, er steht, wo er stand")
		var gespraech := Geschichte.gespraech("grimfang", spiel.zustand)
		pruefe(gespraech.any(func(c: Dictionary) -> bool: return String(c.get("art", "")) == "kampf"), "angesprochen kämpft er wie bisher")
		# am Rand der Sicht blinkt keiner: eben gesehen bleibt er kurz, danach und schlafend ist er fort
		var rand: Begleiter = g.gefolge[0]
		var halt := int(Begleiter.werte()["sicht_halten_ms"])
		var folge := []
		for x in [[true, 0], [false, halt - 1], [false, halt + 1], [true, 2 * halt]]:
			rand.zeige(x[0], spiel.herde.jetzt + x[1])
			folge.append(rand.visible)
		rand.wach = false
		rand.zeige(false, spiel.herde.jetzt)
		folge.append(rand.visible)
		rand.wach = true
		pruefe(folge == [true, true, false, true, false], "Rand der Sicht: kein Blinken %s" % [folge])
		# Flucht: der echte Kampf der Szene beginnt und endet mit FLED; Grimmzahn und seine Wölfe stehen danach wieder da, kein neuer Kampf
		var beendet := [false]
		var kampf_lauf := func() -> void:
			await spiel._szenenkampf("dire_wolf", Geschichte.GRIMFANG_DEFEATED)
			beendet[0] = true
		kampf_lauf.call()
		var geflohen := false
		for i in 1800:
			await process_frame
			if beendet[0]: break
			if geflohen: continue
			for n in spiel.get_children():
				if n.get_script() == load("res://kampf/aufruf.gd") and n.kampf != null and n.kampf.mars != null and i > 30:
					pruefe(n.kampf.mars.all.filter(func(f) -> bool: return f != null and f.side == "FOES").size() == 1 + g.gefolge.size(), "im Kampf stehen ebenso viele")
					n._fertig("FLED")
					geflohen = true
					break
		pruefe(geflohen and beendet[0] and not spiel.zustand.has(Geschichte.GRIMFANG_DEFEATED), "der Held ist aus Grimmzahns Kampf geflohen")
		for i in 90: await process_frame
		pruefe(spiel.herde.gaeste == [g] and g.gefolge.size() == 2 and grimm.visible and g.gefolge.all(func(b: Begleiter) -> bool: return b.wach and b.position.distance_to(grimm.position) < 4.0), "nach der Flucht stehen er und seine zwei Wölfe wieder da")
		pruefe(kaempfe[0] == 0 and not spiel.im_kampf, "und kein Kampf beginnt von selbst")
		# der Held umrundet ihn nah (29.12.: seine Wölfe drehten sich dabei bis 24 von 53 s im Kreis und steckten bis 0,57 m in ihm)
		var ring: Array[Vector2i] = []
		for r in [2, 3, 4]:
			for i in 16:
				var p := Vector2i(roundi(g.kachel.x + r * sin(i * TAU / 16)), roundi(g.kachel.y + r * cos(i * TAU / 16)))
				if not spiel.karte.begehbar(p) or not ring.is_empty() and ring[-1] == p: continue
				if ring.is_empty(): ring.append(p)
				else:      # Kachel für Kachel wie der Held; über gesperrte Ringpunkte hinweg glitt er durch den Fels und mitten durch die Wölfe; nie durch Grimmzahn
					for qk: Vector2i in spiel.karte.weg_ohne(ring[-1], p, g.kachel):
						if qk != ring[-1]: ring.append(qk)
		for schritte: int in [45, 25, 25, 25, 25]:
			spiel.held.position = spiel.karte.kachel_pos(ring[0])
			spiel.held.kachel = ring[0]
			for i in 60: await process_frame
			var luft := INF
			var kreist := 0.0
			var rutscht := 0.0      # m/s, die er schneller vom Fleck kommt als seine Schritte (30.12.: bis 3,9)
			var pendelt := 0        # so oft kehrt er mit über 1 m/s um (bis 20)
			var akte := {}
			var zeit := 0.0
			for i in range(1, ring.size()):
				for k in schritte:
					spiel.held.position = spiel.karte.kachel_pos(ring[i - 1]).lerp(spiel.karte.kachel_pos(ring[i]), k / float(schritte))
					spiel.held.kachel = spiel.karte.pos_kachel(spiel.held.position)
					var vor: int = spiel.herde.jetzt
					await process_frame
					var dt: float = (spiel.herde.jetzt - vor) / 1000.0
					zeit += dt
					var kd := Begleiter.leib("dire_wolf")
					var d := Begleiter.achse(grimm.rotation.y)
					var m := Vector2(grimm.position.x, grimm.position.z)
					for b in g.gefolge:
						luft = minf(luft, b.luft_zu(b.ort, b.gedreht, m - d * float(kd["hinten"]), m + d * float(kd["vorn"]), float(kd["breit"])))
						if not akte.has(b): akte[b] = [b.gedreht, b.ort, [], Vector2.ZERO, false]
						var z: Array = akte[b]
						var v: Vector2 = (b.ort - z[1]) / dt
						var gang: String = b.figur.anim.current_animation
						if b.is_visible_in_tree() and z[4]: rutscht = maxf(rutscht, v.length() - (absf(b.figur.anim.speed_scale) * b.figur._mps(gang) if gang in Begleiter.GANGARTEN else 0.0))
						z[4] = b.is_visible_in_tree()
						if v.length() > 1.0 and z[3].length() > 1.0 and v.dot(z[3]) < 0.0: pendelt += 1
						z[3] = v
						z[2].append([zeit, absf(angle_difference(z[0], b.gedreht)), b.ort.distance_to(z[1])])
						z[0] = b.gedreht
						z[1] = b.ort
						while zeit - float(z[2][0][0]) > 4.0: z[2].pop_front()
						var sd := 0.0
						var sw := 0.0
						for x in z[2]:
							sd += x[1]
							sw += x[2]
						if sd > deg_to_rad(270.0) and sw < 3.5: kreist += dt
			pruefe(luft > 0.0 and kreist < 0.1 * zeit, "der Held umrundet Grimmzahn auf 2 bis 4 Kacheln (%d Bilder je Kachel): seine Wölfe drehen %.1f von %.0f s im Kreis (unter einem Zehntel), nie in ihm (%.2f m)" % [schritte, kreist, zeit, luft])
			pruefe(rutscht < 0.5 and pendelt <= 5, "und rücken sie ab, passen ihre Schritte zum Tempo: höchstens %.1f m/s schneller (unter 0.5), %d-mal kehren sie dabei im Lauf um (höchstens 5)" % [rutscht, pendelt])
		await _klemme(spiel, g, grimm)
		await _wartet(spiel, g, grimm)
		spiel.zustand.setze(Geschichte.GRIMFANG_DEFEATED)
		spiel.sichtbar_neu()
		await process_frame
		await process_frame
		pruefe(spiel.herde.gaeste.is_empty() and _begleiter(spiel).is_empty() and not grimm.visible, "besiegt: er und seine Leibwache sind fort")

	# der neue Spielstand trägt nichts von den Rudeln
	Spielstand.speichere(spiel.zustand, spiel.held_werte(), spiel.platz())
	pruefe(not FileAccess.get_file_as_string(Spielstand.datei(1)).contains("begleiter"), "gespeichert wird nichts von den Rudeln")
	for n in range(1, Spielstand.PLAETZE + 1):
		Spielstand.loesche(n)
		if eigene.has(n):
			var f := FileAccess.open(Spielstand.datei(n), FileAccess.WRITE)
			f.store_string(eigene[n])
			f.close()
	print("RUDELSPIEL %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
