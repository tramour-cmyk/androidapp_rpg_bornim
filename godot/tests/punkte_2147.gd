# 2147 (DESIGN-GEGNER.md 1, Chef 17.11., 22:33: „die Regeln rechnen mit den Punkten in der Arena“; Stufe 3 „Figuren in die Arena“,
# Abschnitt 11, 1589.4; Chef 29.11., 17:50: „Ich konnte eben den Wolf nicht angreifen, den einen, obwohl er an mir dran stand.“):
# Arena.punkt jeder lebenden Figur beider Seiten ist ihr Standort im Kampfort (a längs, b quer; Umkehrung von kampfort._ground),
# nicht ihr Stellplatz. Geprüft nach der Aufstellung, vor jeder Wahl des Spielers (Zielwahl) und bei jedem Befehl (wenn die Regeln
# den nächsten Zug rechnen), im
# Probekampf Wolfsrudel Seed 7 wie bild_nahziel_15896 (Held greift das erste erlaubte Ziel an, Söldner Autopilot) und an jeder
# Gegnerart Kapitel 1 und den gemischten Gruppen (probe.gd FOES, wie wege_15894), dort die ersten WAHLEN Wahlen.
# Dazu (Sokrates 30.11., 21:47, 2147-Ü2): ein Gegner an seinem Angriffsplatz ist „nah“ (Arena.abstand), wer weiter weg steht nicht.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/punkte_2147.gd (Exit 0 = gut); PUNKTE=WOLVES nur diese.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const Figur = preload("res://kampf/figur.gd")
const FPS := 30.0
const ZEIT := 3.0          # Engine.time_scale wie wege_15894
const GENAU := 0.05        # Abweichung in Metern (Auftrag 2147, Umsetzen 2)
## Probekämpfe wie wege_15894: jede Art Kapitel 1, gemischt SPIDER (Spinne und Wolf), SCOUT (Späher und Goblin), RUDEL, GRIMM
const KAEMPFE := ["WOLVES", "RATS", "RUDEL", "GRIMM", "SPIDER", "SCOUT", "GOBLINS", "KOBOLDS", "SHAMANS", "BOARS", "CENTIPEDES",
	"LEECHES", "SLUGS", "BATS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE", "KROGG", "GRAK"]
const WAHLEN := 4          # Wahlen je Kampf außer dem Wolfsrudel (das läuft bis zum Ende)

var fehler := 0
var proben := 0
var figuren := {}
var nah_ja := 0       # Paare am Angriffsplatz (müssen „nah“ sein)
var nah_nein := 0     # Paare weiter weg und außer Reichweite (dürfen nicht „nah“ sein)


func _initialize() -> void:
	Engine.time_scale = ZEIT
	_lauf.call_deferred()


## Standort der Figur in Arena-Metern: Umkehrung von kampfort._ground (x = a·sin + b·cos, z = −(d0 + a·cos − b·sin))
func _standort(kf, p: Vector3) -> Vector2:
	var ax := sin(deg_to_rad(kf.AXIS))
	var ad := cos(deg_to_rad(kf.AXIS))
	var t: float = -p.z - kf.d0
	return Vector2(p.x * ax + t * ad, p.x * ad - t * ax)


## [spiel]: so weit ging jede Figur in den letzten zwei Bildern (vor der Wahl rechnet kampfort._process die Punkte im Bild davor,
## vor den Figuren, die nach ihm an der Reihe sind); beim Befehl 0, da setzt kampfort._run sie im selben Augenblick
func _pruefe(kf, wann: String, spiel := {}) -> void:
	for f in kf.mars.fighters():
		if f.hp <= 0 or not kf.figures.has(f.id):
			continue
		var fig = kf.figures[f.id]
		var s := _standort(kf, fig.position)
		var g: Vector3 = kf._ground(s.x, s.y)
		if Vector2(g.x, g.z).distance_to(Vector2(fig.position.x, fig.position.z)) > 0.001:
			fehler += 1
			print("FEHLER %s %s: Umkehrung von _ground falsch" % [wann, f.id])
		var a: Vector2 = Arena.punkt(kf.mars, f)
		proben += 1
		figuren[wann.get_slice(" ", 0) + ":" + f.id] = true
		if a.distance_to(s) > GENAU + float(spiel.get(f.id, 0.0)):
			fehler += 1
			print("FEHLER %s %s: Arena.punkt (%.2f, %.2f), Standort (%.2f, %.2f), %.2f m daneben" % [wann, f.id, a.x, a.y, s.x, s.y, a.distance_to(s)])


## Sokrates 30.11., 21:47 (2147-Ü2, Archiv „2147 nah = am eigenen Angriffsplatz“; Chef 29.11., 17:50 „obwohl er an mir dran stand“):
## ein Gegner an seinem Angriffsplatz (figur.angriffsplatz_m mit Absetzen, plus der halbe Schritt, den kampfort._rudel_plaetze und
## wege_15894 „hinten“ dort gelten lassen) ist „nah“, in beiden Richtungen; wer weiter weg steht und außer Reichweite der Arena, nicht
func _pruefe_nah(kf, wann: String) -> void:
	for f in kf.mars.fighters():
		if f.side != "FOES" or f.hp <= 0 or f.monster == null or not kf.figures.has(f.id) or not kf.figures[f.id].visible:
			continue
		var fig = kf.figures[f.id]
		for t in kf.mars.fighters():
			if t.side != "PARTY" or t.hp <= 0 or not kf.figures.has(t.id):
				continue
			var tf = kf.figures[t.id]
			var platz: float = fig.angriffsplatz_m(tf)
			if platz == INF:
				continue
			var d := Vector2(fig.position.x - tf.position.x, fig.position.z - tf.position.z).length()
			var halb: float = Figur.ZUR_SEITE_M * fig._scale()
			var ab1: String = Arena.abstand(kf.mars, f, t)
			var ab2: String = Arena.abstand(kf.mars, t, f)
			if d <= platz + halb - 0.01:
				nah_ja += 1
				if ab1 != "nah" or ab2 != "nah":
					fehler += 1
					print("FEHLER %s %s an %s: am Angriffsplatz (%.2f m, Platz %.2f + %.2f), Arena %s / %s" % [wann, f.id, t.id, d, platz, halb, ab1, ab2])
			elif d > platz + halb + 0.01 and Arena.luecke(kf.mars, f, t) > maxf(Arena.reichweite_nah(f), Arena.reichweite_nah(t)) + 0.01:
				nah_nein += 1
				if ab1 == "nah" or ab2 == "nah":
					fehler += 1
					print("FEHLER %s %s an %s: weg vom Angriffsplatz (%.2f m, Platz %.2f + %.2f), Arena %s / %s" % [wann, f.id, t.id, d, platz, halb, ab1, ab2])


func _lauf() -> void:
	var nur := OS.get_environment("PUNKTE")
	for k in KAEMPFE:
		if nur != "" and not k in nur.split(","):
			continue
		await _kampf(k)
	if nah_ja == 0 or nah_nein == 0:
		fehler += 1
		print("FEHLER: nah geprüft %d-mal, nicht nah %d-mal (beides muss vorkommen)" % [nah_ja, nah_nein])
	print("PUNKTE2147 %d Proben, %d Figuren, am Angriffsplatz %d Paare (nah), weiter weg %d, %s" % [proben, figuren.size(), nah_ja, nah_nein, "0 Fehler" if fehler == 0 else "%d FEHLER" % fehler])
	quit(1 if fehler > 0 else 0)


func _kampf(foe: String) -> void:
	seed(7)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = foe
	root.add_child(p)
	await process_frame
	p._start(7)
	var kf = p.fight
	if kf == null:
		fehler += 1
		print("FEHLER %s: kein Kampfort" % foe)
		return
	_pruefe(kf, "%s Aufstellung" % foe)
	for i in 4:
		await process_frame
	kf.mars.find("merc").auto = true
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame
	var ring_seit := -1
	var vorher := [{}, {}]     # Standorte der letzten zwei Bilder
	var n := 0
	var wahlen := 0
	var max_wahlen := 1000 if foe == "WOLVES" else WAHLEN
	while n < int(FPS) * 400 and wahlen < max_wahlen:
		await process_frame
		n += 1
		var jetzt := {}
		var spiel := {}
		for id in kf.figures:
			jetzt[id] = kf.figures[id].position
			if vorher[1].has(id):
				spiel[id] = Vector2(jetzt[id].x, jetzt[id].z).distance_to(Vector2(vorher[1][id].x, vorher[1][id].z))
		vorher = [jetzt, vorher[0]]
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			break
		if kf.ring_open:
			if ring_seit < 0:
				ring_seit = n
			elif n - ring_seit >= int(kf.RING_MS / 1000.0 * FPS):
				kf._answer_ring(Mars.GOOD)
		else:
			ring_seit = -1
		if kf.busy or kf.playing or not kf.beats.is_empty() or kf.mars.outcome != "ONGOING":
			continue
		if kf.mars.pilot_next():
			kf.go_on()
			if kf.busy:
				_pruefe(kf, "%s Autopilot (%.1f s)" % [foe, n / FPS])
			continue
		wahlen += 1
		_pruefe(kf, "%s vor Wahl %d (%.1f s)" % [foe, wahlen, n / FPS], spiel)     # was der Spieler zur Wahl sieht (kampf_ui: mars.targets)
		var c = kf.mars.current()
		var ts: Array = kf.mars.targets(c)
		kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
		# im selben Bild wie der Befehl: so stehen die Figuren, wenn die Regeln den Zug rechnen (kampfort._run)
		_pruefe(kf, "%s Wahl %d (%.1f s)" % [foe, wahlen, n / FPS])
		_pruefe_nah(kf, "%s Wahl %d (%.1f s)" % [foe, wahlen, n / FPS])
	if wahlen == 0:
		fehler += 1
		print("FEHLER %s: keine Wahl" % foe)
	print("%s: %d Wahlen geprüft" % [foe, wahlen])
	p.queue_free()
	await process_frame
