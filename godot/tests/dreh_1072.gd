# 1072, Fund t293.1 (Chef 16.11., 17:39/17:41, Probekampf Wölfe auf Automatik: „der hat von der Seite halt angegriffen, aber dann hat
# er sich falsch ausgerichtet“; „gucken tut er ja. Orientiert sein.“): ein Gegner, der seinen Platz am Gegner hält (1072 Schritt 2,
# kampfort.platz_eigen), steht mit dem Rumpf zu seinem Ziel, sobald er angesagt hat oder angreift, nicht nur mit dem Kopf.
# Spielt den Probekampf wie reihe_1305 (Held und Söldner auf Automatik) und misst jede Ansage eines Wolfs am eigenen Platz: steht er
# eine Sekunde nach der Ansage in Ruhe, wie weit zeigt der Rumpf neben das Ziel? Über DREH_MAX Grad: eine Zeile „FEHLER 1072 Dreh“.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/dreh_1072.gd (SEED=7, GEGNER=WOLVES, SEKUNDEN=120,
# DURCHGAENGE=2: danach „Nochmal“ und derselbe Kampf noch einmal; je Durchgang die Bisse, nach denen ein Wolf zurück in die
# Aufstellung ging, Fund t293.1 a, nur Auskunft).
# Exit = Zahl der Fehler (nicht zurückgedreht; FLANKE: Drehung; die Bisse ohne Platz am Gegner zählen nicht mit).
# 2046: „am eigenen Platz“ heißt in der Arena „am Gegner“ (Rand des Ziels bis zur eigenen Mitte höchstens kampfort.KONTAKT_M,
# wie figur.gd _face), nicht mehr kampfort.platz_eigen der Reihen: Wartende gehen an ihren Angriffsplatz (Arena.rudel_platz,
# DESIGN-GEGNER.md 4, Chef 26.11., 10:29, 1589.4 d34b3fce9), dabei zum Weg drehen, vorwärts gehen, am Ziel zurückdrehen
# (DESIGN-GEGNER.md 5). Flanke misst darum erst, wenn der Wolf steht (höchstens RUHE_S nach der Ansage), nicht im Gehen.
# 2046: geprüft wird nur noch die Ankunft (Chef 29.11., 13:40: „wenn er bei seiner Position, zu der er wollte, wenn er dort
# angekommen ist, sich wieder zum Gegner drehen. Das ist der ganze Fehler. Nicht, dass er … irgendwo hinläuft. Das kann der machen,
# wie er lustig ist.“; DESIGN-GEGNER.md 5 „am Ziel zurückdrehen“): jeder Gegner jeder Art aller Probekämpfe (Probe.FOES wie dreh_2065,
# GEGNER=… nur diese; Art = monster id), der nach einem Weg steht (unter RUHE, kein Tween, nicht unterwegs(); auch nach Anlauf, Biss, Absetzen,
# Heimweg, an jedem Ziel), hat ab einer Sekunde danach bis zum nächsten Weg oder Angriff in jedem Bild den Rumpf höchstens DREH_MAX
# neben dem Gegner: dem Ziel der Ansage, ohne Ansage dem nächsten Feind (figur.gd „heim mit dem Gesicht zum Gegner“). Ausgenommen:
# auf der Flucht (figur.flieht), solange er Ziel eines Hiebs ist (bedroht, 900: dreht sich nicht), solange seine Drehung in Ruhe an
# eine andere Figur stieße (Regel 438, Chef 07.12., 21:47), die Fledermaus (Rumpf zur Kamera,
# wie dreh_2065). Wechselt der Gegner, gilt wieder eine Sekunde. Je Ankunft eine Zeile, „FEHLER 1072 nicht zurückgedreht“ mit Bild.
# Der Weg (Rücken, quer) und die alte Drehung je Ansage sind nur noch Auskunft (Zeile „Ansage“), kein Fehler. Bild = Bild des Kampfs.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const FPS := 30.0
const RECHNEN_MAX_MS := 60000     # so lange dürfen die Regeln am Stück rechnen, wie dreh_2065 (_takt_warten); länger ist ein FEHLER
const RUHE_S := 8.0       # 2046: so lange wartet die Flanke, bis der Wolf nach der Ansage steht (DESIGN-GEGNER.md 5)
const RUHE := 0.05        # m/s: darunter steht er (wie tausch_1041)
const DREH_MAX := 30.0     # Rumpf bis so weit neben dem Ziel gilt als zum Ziel gedreht (Ruhe halb seitlich: 12°)

var kf
var fehler := 0
var geprueft := 0
var ankuenfte := 0
var arten_ges := {}     # gemessene Arten (figur.art)
var leer_max := 0      # längster Leerlauf am Stück in ms, zum Vergleich mit RECHNEN_MAX_MS (Auskunft)


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
	var s := int(_env("SEED", "7"))
	var flanke := _env("FLANKE", "") != ""
	var arten: Array = Array(_env("GEGNER", "WOLVES" if flanke else ",".join(Probe.FOES.keys())).split(","))
	var zurueck_ges := 0
	for g in arten:
		seed(s)
		var p = Probe.new()
		p.hero_cls = _env("KLASSE", "FIGHTER")
		p.merc_cls = _env("SOELDNER", "CLERIC")
		p.foe = g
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
		if flanke:
			await _flanke()
			return
		for durchgang in int(_env("DURCHGAENGE", "1")):
			if durchgang > 0:     # „Nochmal“ wie im Probekampf (Kampfort.again, probe.gd _start)
				# 1556 (Lauf 552 rot, am Rechner zwei Läufe mit Seed 7 im 2. Durchgang verschieden): again_fn ist probe._start ohne Saat,
				# die Würfel des zweiten Kampfs waren je Lauf neu (Wuerfel.rng.randomize); mit fester Saat spielt er jedes Mal gleich
				var ns := int(_env("NOCHMAL", str(s + durchgang * 1000)))
				seed(ns)     # auch globaler Godot-RNG (randi/randf in figur.gd) reproduzierbar wie in Durchgang 1
				kf.again_fn = p._start.bind(ns)
				kf.again()
				for i in 4:
					await process_frame
				kf = p.fight
				kf.mars.find("merc").auto = true
				kf.mars.find("hero").auto = true
				kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
				while kf.verhuellt:
					await process_frame
			var r := await _durchgang(g)
			zurueck_ges += r[1]
			print("Durchgang %d %s: %d Bisse, %d danach zurück in die Aufstellung, %d Ankünfte" % [durchgang + 1, g, r[0], r[1], r[2]])
		if is_instance_valid(kf):
			kf.queue_free()
		kf = null
		p.queue_free()
		await process_frame
	print("DREH1072 Seed %s: %d Fehler bei %d Ankünften (%d Arten in %d Probekämpfen); %d Ansagen, %d Bisse ohne Platz am Gegner (nur Auskunft); längster Leerlauf %.1f s" % [s, fehler, ankuenfte, arten_ges.size(), arten.size(), geprueft, zurueck_ges, leer_max / 1000.0])
	quit(fehler)


func _beats_leer() -> bool:
	kf.beats_lock.lock()
	var leer: bool = kf.beats.is_empty()
	kf.beats_lock.unlock()
	return leer


## Leerlauf: das Bild hat alles gezeigt, und nur der Hintergrundfaden der Regeln rechnet (kampfort.worker, echte Zeit). Solche Bilder
## zählen nicht als Spielzeit, sonst prüft der Test auf einem schnellen Rechner weniger Kampf. beats nur unter der Sperre lesen
func _leerlauf() -> bool:
	return _beats_leer() and kf.busy and not kf.playing and not kf.ring_open and kf.worker != null and kf.worker.is_alive()


## Ein Kampf bis zum Ende oder SEKUNDEN: prüft die Drehung je Ansage am eigenen Platz und zählt Bisse, nach denen der Wolf nicht am
## Gegner bleibt (t293.1 a: „immer Angriff und völlig zurückweichen“); 2046: prüft jede Ankunft (_ankunft); gibt [Bisse, zurück,
## Ankünfte] zurück
func _durchgang(g: String) -> Array:
	var an := {}       # Kennung -> Stand der Ankunft (_ankunft)
	var an_vor := ankuenfte
	var bisse := 0
	var zurueck := 0
	var gebissen := {}
	var letzte = null
	var seit := {}     # Kennung -> Fenster der Ansage (_fenster)
	var vor := {}      # Kennung -> Platz im vorigen Bild
	var hatte := {}    # 2065: Kennungen mit Ansage in der vorigen Meldung; seit kampfort das Ziel über die Meldung ohne Ansage
	                   # hält, ist eine neue Ansage auf dasselbe Ziel kein Zielwechsel mehr, sie zählt trotzdem neu
	var n := 0     # jedes Bild (alle Zeitmarken)
	var spiel := 0     # Bilder ohne Leerlauf, bis SEKUNDEN
	var leer_ab := -1
	var ring_seit := -1
	while spiel < int(FPS) * int(_env("SEKUNDEN", "120")):
		await process_frame
		n += 1
		if _leerlauf():
			if leer_ab < 0:
				leer_ab = Time.get_ticks_msec()
			var leer_ms := Time.get_ticks_msec() - leer_ab
			leer_max = maxi(leer_max, leer_ms)
			if leer_ms > RECHNEN_MAX_MS:
				fehler += 1
				print("FEHLER 1072 %s: die Regeln rechnen länger als %d s" % [g, RECHNEN_MAX_MS / 1000])
				break
		else:
			leer_ab = -1
			spiel += 1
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
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and _beats_leer():
			break
		if kf.ring_open:
			if ring_seit < 0:
				ring_seit = n
			elif n - ring_seit >= int(kf.RING_MS / 1000.0 * FPS):
				kf._answer_ring(Mars.GOOD)
		else:
			ring_seit = -1
		if not kf.busy and not kf.playing and _beats_leer() and kf.mars.outcome == "ONGOING" and kf.mars.pilot_next():
			kf.go_on()
		for id in kf.figures:
			var f = kf.figures[id]
			var p2 := Vector2(f.position.x, f.position.z)
			var d: Vector2 = p2 - vor.get(id, p2)
			vor[id] = p2
			_ankunft(g, id, f, d, an, n)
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
	for id in an:
		_an_schluss(g, id, an[id], n, "Ende")
	return [bisse, zurueck, ankuenfte - an_vor]


## 2046 (Chef 29.11., 13:40): Ankunft je Bild. Ein Weg ist jedes Bild, in dem der Gegner geht (über RUHE oder unterwegs()) oder
## angreift (gang anlauf, hin, hieb); steht er danach (unter RUHE, kein Tween), ist er angekommen. Ab einer Sekunde danach misst
## jedes Bild den Rumpf zum Gegner, bis zum nächsten Weg, Angriff, Flucht, Fall oder Ende
func _ankunft(g: String, id, f, d: Vector2, an: Dictionary, n: int) -> void:
	if f.fighter.side != "FOES":
		return
	var st: Dictionary = an.get(id, {"weg": false, "n": -1})
	an[id] = st
	if f.down or f.dead_at >= 0 or not f.visible or f.flieht:
		if st.n >= 0:
			_an_schluss(g, id, st, n, "Flucht" if f.flieht else "aus dem Kampf")
		st.weg = false
		return
	if d.length() * FPS > RUHE or f.unterwegs() or f.gang in ["anlauf", "hin", "hieb"]:
		if st.n >= 0:
			_an_schluss(g, id, st, n, "Weg")
		st.weg = true
		return
	if st.n < 0:
		if not st.weg or (f.tween and f.tween.is_running()):
			return
		st.weg = false
		st.n = n
		st.ab = n + int(FPS)
		st.gegner = null
		st.max = 0.0
		st.max_n = -1
		st.max_gegner = ""
		st.bilder = 0
		st.bedroht = 0
		st.vorbei = 0
		if f.art() == "giant_bat":
			st.n = -1     # hält den Rumpf zur Kamera (figur.gd _face, Fledermaus Runde 4), wie dreh_2065 nicht gemessen
		return
	var ziel = f.aim if f.angesagt != null and f.aim != null and is_instance_valid(f.aim) and not f.aim.down and f.aim.dead_at < 0 else null
	if ziel == null:     # ohne Ansage: der nächste Feind (Rand bis zur eigenen Mitte, wie kampfort._platz_am_gegner)
		var rand := INF
		for o in kf.figures.values():
			if o.fighter.side != "FOES" and o.visible and not o.down and o.dead_at < 0 and o.clearance(f.position) < rand:
				rand = o.clearance(f.position)
				ziel = o
	if ziel == null:
		return
	if not is_same(ziel, st.gegner):     # neuer Gegner: wieder eine Sekunde zum Drehen
		if st.gegner != null:
			st.ab = maxi(st.ab, n + int(FPS))
		st.gegner = ziel
	if n < st.ab:
		return
	if f.bedroht():     # 900: das Ziel eines Hiebs dreht sich nicht; danach wieder eine Sekunde zum Drehen (wie 438)
		st.bedroht += 1
		st.ab = maxi(st.ab, n + int(FPS))
		return
	# Chef 07.12., 21:47 (über Sokrates, Regel 438: figur.gd _face_sanft „nur, wenn der Rumpf dabei frei bleibt, auch gegen die Bahnen der
	# Laufenden“): stößt die Drehung in Ruhe an eine andere Figur (figur.dreh_gesperrt_bild in diesem oder dem vorigen Bild), zählt das
	# Bild nicht; danach wieder eine Sekunde zum Drehen
	if f.dreh_gesperrt_bild >= Engine.get_process_frames() - 1:
		st.vorbei += 1
		st.ab = maxi(st.ab, n + int(FPS))
		return
	var vorn := Vector2(sin(f.rotation.y), cos(f.rotation.y))
	var zu := Vector2(ziel.position.x - f.position.x, ziel.position.z - f.position.z)
	var w := rad_to_deg(absf(vorn.angle_to(zu)))
	st.bilder += 1
	if w > st.max or st.max_n < 0:
		st.max = w
		st.max_n = n
		st.max_gegner = String(ziel.fighter.id)


## 2046: Ende einer Ankunft, eine Zeile je Ankunft; Fehler, wenn ein Bild ab einer Sekunde den Rumpf über DREH_MAX neben dem Gegner hat
func _an_schluss(g: String, id, st: Dictionary, n: int, warum: String) -> void:
	if st.n < 0:
		return
	var f = kf.figures.get(id)
	var art: String = String(f.fighter.monster.get("id", "?")) if f != null and is_instance_valid(f) and f.fighter.monster != null else "?"
	arten_ges[art] = true
	ankuenfte += 1
	var zeile := "%s %s (%s) angekommen Bild %d (%.1f s), bis Bild %d (%s): %d Bilder gemessen, Rumpf höchstens %.0f° neben %s (Bild %d)%s" % [g, id, art, st.n, st.n / FPS, n, warum, st.bilder, st.max, st.max_gegner if st.max_n >= 0 else "-", st.max_n, (", %d Bilder bedroht" % st.bedroht if st.bedroht > 0 else "") + (", %d Bilder Drehung gesperrt (438)" % st.vorbei if st.vorbei > 0 else "")]
	if st.max > DREH_MAX:
		fehler += 1
		print("FEHLER 1072 nicht zurückgedreht: " + zeile)
	else:
		print("  Ankunft " + zeile)
	st.n = -1


## 2046: Ende eines Fensters der Ansage (Angriff, Ansage weg, Zielwechsel, Ende): eine Zeile je Ansage, seit Chef 29.11., 13:40 nur
## Auskunft (Weg frei; geprüft wird die Ankunft, _ankunft)
func _schluss(id, fe: Dictionary, n: int) -> void:
	geprueft += 1
	print("  Ansage %s %.1f–%.1f s an %s, %d Bilder: Rücken höchstens %.0f° (Bild %d), quer höchstens %.2f m (Bild %d), am Gegner stehend %d Bilder, Rumpf höchstens %.0f° neben dem Ziel (Bild %d)" % [id, fe.n / FPS, n / FPS, fe.ziel.fighter.id if is_instance_valid(fe.ziel) else "?", fe.bilder, fe.rueck, fe.rueck_n, fe.quer_max, fe.quer_n, fe.stand, fe.dreh, fe.dreh_n])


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
				await _bild_flanke(f)
			var warte := 0     # 2046: geht er an seinen Angriffsplatz (DESIGN-GEGNER.md 4, 5), gilt die Drehung erst im Stehen
			while (f.unterwegs() or (f.tween and f.tween.is_running())) and warte < int(FPS * (RUHE_S - 2.0)):
				await _bild_flanke(f)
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
	for id in fl_an:
		_an_schluss("WOLVES", id, fl_an[id], fl_n, "Ende")
	print("DREH1072 Flanke: %d Fehler bei %d Stellungen, %d Ankünfte" % [fehler, geprueft, ankuenfte])
	quit(fehler)


## 2046: ein Bild in FLANKE mit der Ankunft von Wolf 1 (das Versetzen zählt als Weg)
var fl_an := {}
var fl_vor = null
var fl_n := 0
func _bild_flanke(f) -> void:
	await process_frame
	fl_n += 1
	var p2 := Vector2(f.position.x, f.position.z)
	var d: Vector2 = p2 - (fl_vor if fl_vor != null else p2)
	fl_vor = p2
	_ankunft("WOLVES", "wolf1", f, d, fl_an, fl_n)

