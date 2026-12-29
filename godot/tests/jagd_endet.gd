extends SceneTree
# Garrick, Chef 29.12.: „hinterhergelaufen und dann haben sie einfach umgedreht … für den Spieler nicht nachvollziehbar“. Ohne Bild, im
# Flüsterwald: rennt der Held ans Feuer, folgt der Jäger bis an den Rand des Schutzkreises und Garrick wehrt ihn dort ab, kein Kampf im
# Kreis; geht der Held vorher wieder hinaus, geht die Jagd weiter. Entkommt er weit weg, bleibt das Tier stehen, sieht ihm mit seinem
# Rudel nach, gibt Laut und geht dann heim. Aufruf: im Ordner godot mit --fixed-fps 30 -s res://tests/jagd_endet.gd; maßgeblich ist JAGDENDET.

const FEUER := Vector2i(10, 9)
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
	_kreis_ohne_text()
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
	var am_rand := false
	var t := 0.0
	while t < 14.0 and s.jagt:
		h.schritt(0.05); t += 0.05
		if s.jagt and feld(s.kachel) == 5: am_rand = true
	print("%s: Ende nach %.1f s auf %s, %d Felder vom Feuer" % [art, t, s.kachel, feld(s.kachel)])
	pruefe(not s.jagt and s.heimweg and abwehr.size() == 1 and feld(s.kachel) == 5, "%s folgt bis an den Rand des Schutzkreises, dort Abwehr (%d mal)" % [art, abwehr.size()])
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
