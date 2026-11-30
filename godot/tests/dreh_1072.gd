# 1072, Fund t293.1 (Chef 16.11., 17:39/17:41, Probekampf Wölfe auf Automatik: „der hat von der Seite halt angegriffen, aber dann hat
# er sich falsch ausgerichtet“; „gucken tut er ja. Orientiert sein.“): ein Gegner, der seinen Platz am Gegner hält (1072 Schritt 2,
# kampfort.platz_eigen), steht mit dem Rumpf zu seinem Ziel, sobald er angesagt hat oder angreift, nicht nur mit dem Kopf.
# Spielt den Probekampf wie reihe_1305 (Held und Söldner auf Automatik) und misst jede Ansage eines Wolfs am eigenen Platz: steht er
# eine Sekunde nach der Ansage in Ruhe, wie weit zeigt der Rumpf neben das Ziel? Über DREH_MAX Grad: eine Zeile „FEHLER 1072 Dreh“.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/dreh_1072.gd (SEED=7, GEGNER=WOLVES, SEKUNDEN=120,
# DURCHGAENGE=2: danach „Nochmal“ und derselbe Kampf noch einmal; je Durchgang die Bisse, nach denen ein Wolf zurück in die
# Aufstellung ging, Fund t293.1 a, nur Auskunft).
# Exit = Zahl der Fehler (Drehung; die Bisse ohne Platz am Gegner zählen nicht mit).
# 2046: „am eigenen Platz“ heißt in der Arena „am Gegner“ (Rand des Ziels bis zur eigenen Mitte höchstens kampfort.KONTAKT_M,
# wie figur.gd _face), nicht mehr kampfort.platz_eigen der Reihen: Wartende gehen an ihren Angriffsplatz (Arena.rudel_platz,
# DESIGN-GEGNER.md 4, Chef 26.11., 10:29, 1589.4 d34b3fce9), dabei zum Weg drehen, vorwärts gehen, am Ziel zurückdrehen
# (DESIGN-GEGNER.md 5). Flanke misst darum erst, wenn der Wolf steht (höchstens RUHE_S nach der Ansage), nicht im Gehen.
# 2046 (Prüfer Fritz 28.11., 23:23; DESIGN-GEGNER.md 5, F7): im Kampf misst der Test jedes Bild von der Ansage bis zum Angriff
# (gang anlauf, hin, hieb) oder bis die Ansage weg ist, nicht ein Bild je Ansage: nie der Rücken zum Ziel (Rumpf über 90° neben
# ihm, F7); geht er, dann vorwärts (Weg und Rumpf höchstens Arena.QUER_GRAD auseinander) oder rückwärts mit dem Gesicht zum Ziel
# (Absetzen, F7), quer nur ein einzelner Seitschritt bis Figur.ZUR_SEITE_M (F4); steht er am Gegner, ab einer Sekunde nach der
# Ansage in jedem Bild der Rumpf höchstens DREH_MAX neben dem Ziel. Eine Zeile „FEHLER 1072 …“ je Ansage und Art.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const FPS := 30.0
const RUHE_S := 8.0       # 2046: so lange wartet die Flanke, bis der Wolf nach der Ansage steht (DESIGN-GEGNER.md 5)
const RUHE := 0.05        # m/s: darunter steht er (wie tausch_1041)
const DREH_MAX := 30.0     # Rumpf bis so weit neben dem Ziel gilt als zum Ziel gedreht (Ruhe halb seitlich: 12°)

var kf
var fehler := 0
var geprueft := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
	var s := int(_env("SEED", "7"))
	seed(s)
	var p = Probe.new()
	p.hero_cls = _env("KLASSE", "FIGHTER")
	p.merc_cls = _env("SOELDNER", "CLERIC")
	p.foe = _env("GEGNER", "WOLVES")
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	kf = p.fight
	kf.mars.find("merc").auto = true
	kf.mars.find("hero").auto = true
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame
	if _env("FLANKE", "") != "":
		await _flanke()
		return
	var zurueck_ges := 0
	for durchgang in int(_env("DURCHGAENGE", "1")):
		if durchgang > 0:     # „Nochmal“ wie im Probekampf (Kampfort.again, probe.gd _start)
			# 1556 (Lauf 552 rot, am Rechner zwei Läufe mit Seed 7 im 2. Durchgang verschieden): again_fn ist probe._start ohne Saat,
			# die Würfel des zweiten Kampfs waren je Lauf neu (Wuerfel.rng.randomize); mit fester Saat spielt er jedes Mal gleich
			kf.again_fn = p._start.bind(int(_env("NOCHMAL", str(s + durchgang * 1000))))
			kf.again()
			for i in 4:
				await process_frame
			kf = p.fight
			kf.mars.find("merc").auto = true
			kf.mars.find("hero").auto = true
			kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
			while kf.verhuellt:
				await process_frame
		var r := await _durchgang()
		zurueck_ges += r[1]
		print("Durchgang %d: %d Bisse, %d danach zurück in die Aufstellung" % [durchgang + 1, r[0], r[1]])
	print("DREH1072 Seed %s: %d Fehler bei %d Ansagen am eigenen Platz; %d Bisse ohne Platz am Gegner (nur Auskunft)" % [s, fehler, geprueft, zurueck_ges])
	quit(fehler)


## Ein Kampf bis zum Ende oder SEKUNDEN: prüft die Drehung je Ansage am eigenen Platz und zählt Bisse, nach denen der Wolf nicht am
## Gegner bleibt (t293.1 a: „immer Angriff und völlig zurückweichen“); gibt [Bisse, zurück] zurück
func _durchgang() -> Array:
	var bisse := 0
	var zurueck := 0
	var gebissen := {}
	var letzte = null
	var seit := {}     # Kennung -> Fenster der Ansage (_fenster)
	var vor := {}      # Kennung -> Platz im vorigen Bild
	var hatte := {}    # 2065: Kennungen mit Ansage in der vorigen Meldung; seit kampfort das Ziel über die Meldung ohne Ansage
	                   # hält, ist eine neue Ansage auf dasselbe Ziel kein Zielwechsel mehr, sie zählt trotzdem neu
	var n := 0
	var ring_seit := -1
	while n < int(FPS) * int(_env("SEKUNDEN", "120")):
		await process_frame
		n += 1
		if not is_same(kf.shown, letzte) and kf.shown is Dictionary:
			letzte = kf.shown
			var jetzt: Dictionary = kf.shown.get("intents", {})
			for k in jetzt:
				if not hatte.has(k):
					seit.erase(k)
			hatte = jetzt
			var a = kf.shown.get("actor")
			if a != null and String(a).begins_with("wolf") and kf.shown.get("roll") != null and kf.shown.get("target") != null:
				gebissen[String(a)] = n
		for id in gebissen.keys():
			var fb = null
			for k in kf.figures:     # Kennungen der Figuren sind nicht immer String
				if String(k) == id:
					fb = kf.figures[k]
			if fb == null or fb.down or fb.dead_at >= 0:
				gebissen.erase(id)
			elif n - int(gebissen[id]) >= int(FPS / 2) and not fb.unterwegs() and not (fb.tween and fb.tween.is_running()):
				gebissen.erase(id)
				bisse += 1
				var rand := INF     # wie kampfort._platz_am_gegner: Rand des nächsten Gegners bis zur eigenen Mitte
				for o in kf.figures.values():
					if o.fighter.side != "FOES" and o.visible and not o.down and o.dead_at < 0:
						rand = minf(rand, o.clearance(fb.position))
				if rand > kf.KONTAKT_M * fb._scale():
					zurueck += 1
					print("ZURUECK 1072: %s %.1f s, nach dem Biss %.2f m vom nächsten Gegner" % [id, n / FPS, rand])
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			break
		if kf.ring_open:
			if ring_seit < 0:
				ring_seit = n
			elif n - ring_seit >= int(kf.RING_MS / 1000.0 * FPS):
				kf._answer_ring(Mars.GOOD)
		else:
			ring_seit = -1
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING" and kf.mars.pilot_next():
			kf.go_on()
		for id in kf.figures:
			var f = kf.figures[id]
			var p2 := Vector2(f.position.x, f.position.z)
			var d: Vector2 = p2 - vor.get(id, p2)
			vor[id] = p2
			if f.fighter.side != "FOES" or f.down or f.dead_at >= 0:
				if seit.has(id):
					_schluss(id, seit[id], n)
					seit.erase(id)
				continue
			var ziel = f.aim
			var greift: bool = f.gang in ["anlauf", "hin", "hieb"]
			if f.angesagt == null or ziel == null or not is_instance_valid(ziel) or greift:
				if seit.has(id):
					_schluss(id, seit[id], n)
					seit.erase(id)
				continue
			if seit.has(id) and seit[id].ziel != ziel:
				_schluss(id, seit[id], n)
				seit.erase(id)
			if not seit.has(id):
				seit[id] = {"n": n, "ziel": ziel, "rueck": 0.0, "rueck_n": -1, "quer": 0.0, "quer_max": 0.0, "quer_n": -1, "dreh": 0.0, "dreh_n": -1, "stand": 0, "bilder": 0}
			var fe: Dictionary = seit[id]
			fe.bilder += 1
			var vorn := Vector2(sin(f.rotation.y), cos(f.rotation.y))
			var zu := Vector2(ziel.position.x, ziel.position.z) - p2
			var w := rad_to_deg(absf(vorn.angle_to(zu)))
			if w > fe.rueck:     # F7: nie der Rücken zum Ziel
				fe.rueck = w
				fe.rueck_n = n
			if d.length() * FPS > RUHE:     # geht: vorwärts, rückwärts mit Gesicht zum Ziel oder ein Seitschritt
				var q := rad_to_deg(absf(vorn.angle_to(d)))
				if q > Arena.QUER_GRAD and q < 180.0 - Arena.QUER_GRAD:
					fe.quer += d.length()
					if fe.quer > fe.quer_max:
						fe.quer_max = fe.quer
						fe.quer_n = n
				else:
					fe.quer = 0.0
				continue
			fe.quer = 0.0
			if n - fe.n < int(FPS) or f.unterwegs() or (f.tween and f.tween.is_running()) or ziel.clearance(f.position) > kf.KONTAKT_M * f._scale():
				continue
			fe.stand += 1     # steht am Gegner: Rumpf zum Ziel
			if w > fe.dreh:
				fe.dreh = w
				fe.dreh_n = n
	for id in seit:
		_schluss(id, seit[id], n)
	return [bisse, zurueck]


## 2046: Ende eines Fensters (Angriff, Ansage weg, Zielwechsel, Ende): eine Zeile je Ansage, ein Fehler je verletzter Regel
func _schluss(id, fe: Dictionary, n: int) -> void:
	var f = kf.figures.get(id)
	var seite: float = f.ZUR_SEITE_M * f._scale() if f != null and is_instance_valid(f) else 0.5
	geprueft += 1
	var zeile := "%s %.1f–%.1f s an %s, %d Bilder: Rücken höchstens %.0f° (Bild %d), quer höchstens %.2f m (Bild %d), am Gegner stehend %d Bilder, Rumpf höchstens %.0f° neben dem Ziel (Bild %d)" % [id, fe.n / FPS, n / FPS, fe.ziel.fighter.id if is_instance_valid(fe.ziel) else "?", fe.bilder, fe.rueck, fe.rueck_n, fe.quer_max, fe.quer_n, fe.stand, fe.dreh, fe.dreh_n]
	var gut := true
	if fe.rueck > 90.0:
		fehler += 1; gut = false
		print("FEHLER 1072 Rücken: " + zeile)
	if fe.quer_max > seite + 0.01:
		fehler += 1; gut = false
		print("FEHLER 1072 quer: " + zeile)
	if fe.dreh > DREH_MAX:
		fehler += 1; gut = false
		print("FEHLER 1072 Dreh: " + zeile)
	if gut:
		print("  " + zeile)


## FLANKE=1: der Fall des Chefs ohne Kaufwolf nachgestellt (am Rechner stehen die Ersatzwölfe nach dem Biss fast vorn): Wolf 1 hält
## seinen Platz am Gegner neben dem Helden (2,4 m Mitte zu Mitte, FLANKE_M; näher verweigert der Kaufwolf die Drehung zu Recht, sein
## Rumpf schwänge durch den Helden), 30° bis 120° neben der Achse des Kampforts, und sagt auf den Helden an
func _flanke() -> void:
	var h = kf.figures["hero"]
	var f = kf.figures["wolf1"]
	var achse: Vector3 = kf.facing(false)
	for id in kf.figures:     # nur Held und Wolf 1: die Drehung soll nur an der Luft zum Helden hängen, nicht an Gedränge
		if String(id) != "hero" and String(id) != "wolf1":
			kf.figures[id].visible = false
	for w in [30.0, 60.0, 90.0, 120.0]:
		for seite in [1.0, -1.0]:
			var p: Vector3 = h.position + achse.rotated(Vector3.UP, deg_to_rad(w * seite)) * float(_env("FLANKE_M", "2.4"))
			if f.tween and f.tween.is_running():
				f.tween.kill()
			f.position = Vector3(p.x, f.position.y, p.z)
			kf.platz_eigen["wolf1"] = Mars.FRONT
			f.aim = null
			f.announce(f.angesagt, h)
			for i in int(FPS * 2.0):
				await process_frame
			var warte := 0     # 2046: geht er an seinen Angriffsplatz (DESIGN-GEGNER.md 4, 5), gilt die Drehung erst im Stehen
			while (f.unterwegs() or (f.tween and f.tween.is_running())) and warte < int(FPS * (RUHE_S - 2.0)):
				await process_frame
				warte += 1
			geprueft += 1
			var vor := Vector3(sin(f.rotation.y), 0.0, cos(f.rotation.y))
			var zu := Vector3(h.position.x - f.position.x, 0.0, h.position.z - f.position.z)
			var g := rad_to_deg(absf(vor.signed_angle_to(zu, Vector3.UP)))
			var zeile := "wolf1 %+.0f° neben der Achse: Rumpf %.0f° neben dem Helden (steht nach %.1f s, Rand %.2f m)" % [w * seite, g, 2.0 + warte / FPS, h.clearance(f.position)]
			if g > DREH_MAX:
				fehler += 1
				print("FEHLER 1072 Dreh: " + zeile)
			else:
				print("  " + zeile)
	print("DREH1072 Flanke: %d Fehler bei %d Stellungen" % [fehler, geprueft])
	quit(fehler)
