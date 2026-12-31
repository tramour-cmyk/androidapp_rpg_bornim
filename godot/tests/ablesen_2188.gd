## 2188.5 (a): Liste jeder Stelle in godot/kampf/, die heute einen Endpunkt einer Figur rechnet, je mit Zeile (Stand cd5d8557a1)
## und Ersatz (Auftrag 5b: die Figur geht zu ihrem Punkt in mars.arena_punkte, Welt über _ground, die Umkehrung von _arena 937).
##
## kampfort.gd
##   947  arena_punkte_setzen: schreibt die Bildpunkte (_arena der Weltlage) in mars.arena_punkte.
##        Ersatz: raus; arena_punkte schreibt nur die Ebene (ebene.gd _zurueck 527).
##   1265 Aufruf vor dem Zug der Regeln.               Ersatz: raus (Regeln lesen nur ihre eigenen Punkte).
##   1381 Aufruf in jedem Bild ohne Zug.                Ersatz: raus.
##   1896 Aufruf nach dem Zug, vor ui.refresh.          Ersatz: raus; danach geht jede Figur zu _welt(arena_punkte[id]).
##   1624 Endpunkt nach einer Meldung: Rudelplatz (_rudel_plaetze) oder _platz_am_gegner (Platz der Reihe).
##        Ersatz: Ziel = _welt(Arena.punkt(mars, f)); Tote und Fliehende wie heute.
##   1617 Arena.platz_machen (1526, einer rückt nach hinten).  Ersatz: Punkt der Ebene wie 1624.
##   1656 _rudel_plaetze mit Arena.rudel_platz 1687.    Ersatz: raus (Endpunkt aus der Ebene).
##   Start: Figuren stehen auf dem Stellplatz der Reihe.  Ersatz: Start auf _welt(Arena.punkt) (Ebene, start_punkt).
##
## figur.gd (Hilfen auf dem Weg; Entfernen der Hilfen selbst ist 2188.4)
##   1824 Arena.seitlich: Seitschritt, wenn der Weg heim versperrt ist.  Ersatz: Endpunkt bleibt der Ebene-Punkt (home);
##        der Seitschritt ist nur Zwischenhalt, danach weiter zu home (2188.4 entfernt ihn).
##   2094 Arena.beiseite: Verbündeter tritt beiseite.  Ersatz wie 1824 (Zwischenhalt, Rückkehr nach home).
##   2465, 2824, 3059, 3699 Arena.absetzen nach Biss oder Hieb: Endpunkt aus dem Bild.
##        Ersatz: mars.gd ruft nach dem Nahangriff eines Gegners ebene.absetzen (nie Untote, nie Krogg: Arena.setzt_ab);
##        figur.gd geht danach zum neuen Ebene-Punkt (home) statt zu ab2/q2/z2.
##
## Umgestellt (2188.5 b): 947/1265/1381/1896 raus; 1624/1617/1656 raus, Ziel = _ebene_ort (Meldung „punkte“, mars._say);
## Start und Hilfe rufen auf _ebene_ort; 2465/2824/3059/3699 Endpunkt = ebene_ziel (figur.gd _ebene_ab); mars.gd _strike ruft
## ebene.setze_ab; 1824/2094 bleiben Zwischenhalt (2188.4). Arena.rudel_platz und Arena.platz_machen (arena.gd) ohne Aufrufer im Bild,
## arena.gd nicht in diesem Auftrag (Fund an den Prüfer).
##
## Achsen: Ebene (x zum Gegner, arena.gd 49) = kampfort (a, b) aus _stand 976: werte.json start_je_platz trägt genau die
## Stellplätze (FOES:vorn:0 [1.95, -1.65] = FRONT_M 1.4 + FOE_LEFT_BACK_M 0.55, -(FOE_HALF_M 1.2 + FOE_LEFT_OUT_M 0.45);
## PARTY:vorn -2.4 = -(FRONT_M + NEAR_M 1.0)); also Welt = _ground(p.x, p.y), Ebene = _arena(Welt), ohne Umrechnung.
##
## Prüfung (Auftrag 5c): am echten Kampfort ohne Spieler (Autopilot, wie ansage_597), jeder Probekampf (Probe.FOES) × 5 Seeds,
## Held und Söldner je Seed andere Klasse. Am Ende jedes Zugs (Regeln fertig, nichts mehr abzuspielen, keine Figur mehr unterwegs):
## Abstand jeder stehenden Figur (Bodenpunkt) zu ihrem Punkt der Ebene (Arena.punkt, Welt über kampfort._ground) ≤ GRENZE_M; jeder
## Punkt in mars.arena_punkte ist der, den die Ebene zuletzt hielt (nie aus dem Bild); Seed 1 je Probekampf zweimal: gleiche Punkte.
## Aufruf: im Ordner godot mit --fixed-fps 30 -s res://tests/ablesen_2188.gd (Exit 0 = gut). ABLESEN_GEGENPROBE=1: im ersten
## Kampf wird nach dem ersten Zug der Held 0,3 m versetzt, Exit 1. ABLESEN_FOES=WOLVES,RUDEL, ABLESEN_SEEDS=1,2 sowie
## ABLESEN_VON / ABLESEN_BIS (0-basierter halboffener Kampfbereich [von, bis), Default = alle Kämpfe) schränken ein.
##
## Kassel 24.12. (Auftrag Bello 16:44; rot bei BATS und KROGG ohne Abstandsverstoß, zwei Fehler des Tests, Belege
## C:\Bornim\ergebnisse\taktikspieler\ablesen-2188.md):
## (a) Der Autopilot wurde erst vier Bilder nach _start gesetzt. Die Regeln rechnen dann schon im Faden (kampfort._run); je nach
##     Rechenzeit sah die erste Ansage den Helden noch als Spieler (Meldung RING_ERSTER, Ring) oder nicht, und der Kampf lief
##     anders (KROGG Seed 1: 63 gegen 65 Meldungen, Punkte verschieden). Jetzt gleich nach _start, vor dem Einhängen des Kampforts
##     (probe.gd: add_child verzögert), also vor dem ersten Schritt der Regeln.
## (b) Ein Kampf, der an DAUER_BILDER endet, kommt je nach Rechenzeit des Fadens verschieden weit (BATS Seed 1: 137 gegen 142
##     Meldungen, die gemeinsamen 137 gleich). Verglichen wird dann bis zur kürzeren Spur; endeten beide Läufe von selbst, wie bisher
##     die ganze Spur samt Länge. Der Merker ebene._reicht_merk bleibt im zweiten Lauf mit Absicht gefüllt: gleiche Saat muss auch
##     dann gleiche Punkte geben.
## ABLESEN_GEGENPROBE=spur: im zweiten Lauf von Seed 1 wird eine Meldung in der Mitte der Spur verfälscht, Exit 1.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const GRENZE_M := 0.05
const DAUER_BILDER := 30 * 240
const RUHE_MAX := 30 * 12
const HAENGT_BILDER := 30 * 20     # Chef 07.12., 17:10: ohne neue Meldung so lange gilt ein Kampf als hängend (Fehler); längste Lücke steht in der Summe
const HELD := ["FIGHTER", "ROGUE", "WIZARD", "CLERIC", "FIGHTER"]
const SOELDNER := ["CLERIC", "FIGHTER", "ROGUE", "WIZARD", "WIZARD"]

var fehler := []
var kaempfe := 0
var zuege := 0
var messungen := 0
var abspruenge := 0    # K1-093: davon am Absprung eines angesagten Sprungs
var figuren := {}
var groesster := [0.0, ""]
var pruef_punkte := 0   # wie oft mars.arena_punkte gegen die Ebene geprüft
var bewegt := 0        # wie oft ein Punkt der Ebene sich mit einer Meldung änderte
var weg_m := 0.0
var gegenprobe := not OS.get_environment("ABLESEN_GEGENPROBE") in ["", "spur"]
var gegen_spur := OS.get_environment("ABLESEN_GEGENPROBE") == "spur"
var bildgrenze := false       # der letzte Kampf lief noch, als DAUER_BILDER erreicht war
var luecke_max := [0, ""]     # längste Spanne ohne neue Meldung (Bilder), wo
var lang := []                # Kämpfe, die nach DAUER_BILDER noch laufen (Auskunft, 2188.6 Kampfdauer)


func _initialize() -> void:
	_run.call_deferred()


func _fehler(msg: String) -> void:
	fehler.append(msg)
	print("FEHLER " + msg)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	var foes: Array = Probe.FOES.keys()
	if OS.get_environment("ABLESEN_FOES") != "":
		foes = OS.get_environment("ABLESEN_FOES").split(",")
	var seeds := [1, 2, 3, 4, 5]
	if OS.get_environment("ABLESEN_SEEDS") != "":
		seeds = Array(OS.get_environment("ABLESEN_SEEDS").split(",")).map(func(x: String) -> int: return int(x))
	var schritt_liste: Array = seeds + ([1] if 1 in seeds else [])
	var gesamt: int = foes.size() * schritt_liste.size()
	var von_env: String = OS.get_environment("ABLESEN_VON")
	var bis_env: String = OS.get_environment("ABLESEN_BIS")
	var von: int = clampi(int(von_env), 0, gesamt) if von_env != "" else 0
	var bis: int = clampi(int(bis_env), von, gesamt) if bis_env != "" else gesamt
	if von_env != "" or bis_env != "":
		print("ABLESEN2188 Bereich %d..%d von %d Kämpfen" % [von, bis, gesamt])
	var idx := 0
	for foe: String in foes:
		var erst := ""
		var erst_grenze := false
		for pos: int in schritt_liste.size():
			var cur: int = idx
			idx += 1
			if cur < von or cur >= bis:
				continue
			var s: int = int(schritt_liste[pos])
			var spur: String = await _kampf(foe, s, seeds.find(s) if pos < seeds.size() else 0)
			if s == 1 and erst == "":
				erst = spur
				erst_grenze = bildgrenze
			elif s == 1:
				var a := erst.split("\n")
				var b := spur.split("\n")
				if gegen_spur:
					b[b.size() >> 1] += " verfälscht"
					print("ABLESEN2188 Gegenprobe: Meldung %d der zweiten Spur verfälscht" % (b.size() >> 1))
				# (b) an der Bildgrenze abgeschnitten: bis zur kürzeren Spur, nie ohne gemeinsame Meldung
				var g := mini(a.size(), b.size()) if erst_grenze or bildgrenze else maxi(a.size(), b.size())
				var gleich := erst != "" and spur != "" and a.slice(0, g) == b.slice(0, g)
				if not gleich:
					_fehler("%s Seed 1: zweiter Lauf andere Punkte" % foe)
				print("ABLESEN2188 %s Seed 1 zweimal: %s%s" % [foe, "gleiche Punkte" if gleich else "ANDERE Punkte",
						" (Bildgrenze: %d und %d Meldungen, verglichen %d)" % [a.size(), b.size(), g] if erst_grenze or bildgrenze else ""])
	for f in fehler.slice(0, 20):
		print("FEHLER " + f)
	print("ABLESEN2188 Auskunft: nach %d Bildern noch im Gang (Kampfdauer, 2188.6): %d %s; längste Spanne ohne Meldung %.1f s (%s), hängend ab %.0f s" % [DAUER_BILDER, lang.size(), ", ".join(lang), float(luecke_max[0]) / 30.0, luecke_max[1], HAENGT_BILDER / 30.0])
	print("ABLESEN2188 %d Kämpfe, %d Züge, %d Figuren (%d Messungen), größter Abstand %.3f m (%s), %d Verstöße; Punkte der Ebene %d-mal versetzt, zusammen %.1f m; arena_punkte %d-mal gegen die Ebene geprüft" % [kaempfe, zuege,
			figuren.size(), messungen, groesster[0], groesster[1], fehler.size(), bewegt, weg_m, pruef_punkte])
	print("ABLESEN2188 Auskunft: %d Messungen am Absprung" % abspruenge)
	print("ABLESEN2188 " + ("gut" if fehler.is_empty() else "FEHLER"))
	quit(1 if not fehler.is_empty() else 0)


func _kampf(foe: String, s: int, k: int) -> String:
	seed(s)
	var p = Probe.new()
	p.hero_cls = HELD[k % HELD.size()]
	p.merc_cls = SOELDNER[k % SOELDNER.size()]
	p.foe = foe
	root.add_child(p)
	await process_frame
	p._start(s)
	var kf = p.fight
	if kf == null:
		_fehler("%s Seed %d: kein Kampf" % [foe, s])
		p.queue_free()
		return ""
	# (a) vor dem ersten Schritt der Regeln: der Kampfort hängt erst am Ende dieses Bilds im Baum (probe.gd _start)
	for id in ["hero", "merc"]:     # beide wie der Söldner (auch wo der Autopilot gesperrt ist: Boss, wenig Leben)
		if kf.mars.find(id) != null:
			kf.mars.find(id).auto = true
	kf.mars.set_autopilot(true)
	for i in 4:
		await process_frame
	kaempfe += 1
	if not kf.busy:
		kf.go_on()
	var spur := []
	var zug := 0
	var n := 0
	var letzter = null
	var gezeigt = null
	var gezeigt_n := 0
	var vorher := {}
	var ring_bilder := 0
	while n < DAUER_BILDER:
		await process_frame
		n += 1
		if not is_same(kf.shown, gezeigt) and kf.shown is Dictionary:     # jede Meldung: ihre Punkte (gleicher Seed, gleiche Punkte)
			if n - gezeigt_n > int(luecke_max[0]):
				luecke_max = [n - gezeigt_n, "%s Seed %d Bild %d" % [foe, s, n]]
			gezeigt_n = n
			gezeigt = kf.shown
			# 2.3 (09.12.: „zweiter Lauf andere Punkte“, Unterschied nur Zeile 0 „{  }“ gegen die erste Meldung): der Stand vor der ersten
			# Meldung (kampfort.gd _state_now, ohne Punkte) ist keine Meldung; ob ein Bild ihn noch sieht, hängt am Faden der Regeln
			if gezeigt.has("punkte"):
				spur.append(str(gezeigt.punkte))
			for id in gezeigt.get("punkte", {}):
				if vorher.has(id) and not (vorher[id] as Vector2).is_equal_approx(gezeigt.punkte[id]):
					bewegt += 1
					weg_m += (vorher[id] as Vector2).distance_to(gezeigt.punkte[id])
				vorher[id] = gezeigt.punkte[id]
		if not kf.playing and kf.shown is Dictionary and kf.shown.get("actor") != null:
			letzter = kf.shown.actor
		# Ende eines Zugs: die nächste Meldung hat einen anderen Handelnden (oder der Kampf ist aus); das Abspielen hält an
		# (messpause), bis keine Figur mehr geht (höchstens RUHE_MAX Bilder), dann wird gemessen
		var naechst = null
		if not kf.playing and not kf.beats.is_empty():
			var b: Dictionary = kf.beats[0]
			naechst = b.say.get("actor") if b.has("say") else ("ende" if b.has("done") else null)
		var aus: bool = kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty()
		# Kampfzweig (07.12.): die Zeile des Rings (Handelnder der Verteidiger) bringt die Schritte des Angreifers, die erst mit seiner
		# Zeile des Angriffs spielen (kampfort.wege_offen); bis dahin ist kein Zug zu Ende
		if letzter != null and ((naechst != null and naechst != letzter and kf.wege_offen.is_empty()) or aus):
			kf.messpause = true
			var w := 0
			while w < RUHE_MAX and _unterwegs(kf):
				await process_frame
				w += 1
				n += 1
			zug += 1
			zuege += 1
			if gegenprobe and kaempfe == 1 and zug == 1:
				kf.figures["hero"].position += Vector3(0.3, 0, 0)
				print("ABLESEN2188 Gegenprobe: hero nach dem Zug 0,3 m versetzt")
			_messen(kf, foe, s, zug, w, letzter)
			letzter = null
			kf.messpause = false
		if aus:
			break
		if kf.ring_open:     # der Ring wartet auf den Spieler: nach 3 s ohne Antwort (wie am_zug_565)
			ring_bilder += 1
			if ring_bilder > 90:
				kf._answer_ring("NONE")
		else:
			ring_bilder = 0
		var ruhig: bool = not kf.busy and not kf.playing and kf.beats.is_empty() and not kf.ring_open
		if ruhig and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
	if OS.get_environment("ABLESEN_SCHAU") != "" and kf.mars.ebene != null and "protokoll" in kf.mars.ebene:
		print("\n".join(kf.mars.ebene.protokoll))
	print("ABLESEN2188 %s Seed %d (Held %s, Söldner %s): %s nach %d Zügen, %d Bildern" % [foe, s, p.hero_cls, p.merc_cls, kf.mars.outcome, zug, n])
	bildgrenze = kf.mars.outcome == "ONGOING"
	if kf.mars.outcome == "ONGOING":
		# Chef 07.12., 17:10: ein Kampf, der noch läuft, ist Auskunft (Kampfdauer, 2188.6); ein hängender (seit HAENGT_BILDER keine neue
		# Meldung) bleibt Fehler
		if n - gezeigt_n >= HAENGT_BILDER:
			print("ABLESEN2188 hängt: busy %s playing %s beats %d ring %s pause %s unterwegs %s" % [kf.busy, kf.playing, kf.beats.size(), kf.ring_open, kf.messpause, _unterwegs(kf)])
			_fehler("%s Seed %d: Kampf hängt, seit %d Bildern keine Meldung" % [foe, s, n - gezeigt_n])
		else:
			lang.append("%s S%d" % [foe, s])
	kf.queue_free()
	p.queue_free()
	await process_frame
	return "\n".join(spur)


func _unterwegs(kf) -> bool:
	for fig in kf.figures.values():
		if fig.visible and not fig.down and fig.dead_at < 0 and (fig.unterwegs() or (fig.tween and fig.tween.is_running())):
			return true
	return false


func _messen(kf, foe: String, s: int, zug: int, w: int, wer) -> void:
	var m = kf.mars
	var pk_e: Dictionary = kf.shown.get("punkte", {})
	for f in m.fighters():
		if not pk_e.has(f.id) or kf.shown.hp.get(f.id, 0) <= 0 or f.fled or not kf.figures.has(f.id):
			continue
		var fig = kf.figures[f.id]
		if not fig.visible or fig.down or fig.dead_at >= 0:
			continue
		var pk: Vector2 = pk_e[f.id]
		var ziel: Vector3 = kf._ground(pk.x, pk.y)
		# K1-093: ein Wolf, der seinen Sprung angesagt hat, wartet zwischen Weg und Schlag an der Absprungstelle (figur.gd satz_ab). Dort
		# muss sein Landepunkt der Punkt der Ebene sein, er steht genau am Absprung, und die nächste Meldung, die ihn nennt, ist sein Schlag
		if fig.satz_ab != Vector3.INF:
			abspruenge += 1
			var wo_ab := "%s Seed %d Zug %d (von %s) %s am Absprung" % [foe, s, zug, wer, f.id]
			var land := Vector2(fig.satz_an.x - ziel.x, fig.satz_an.z - ziel.z).length()
			if land > GRENZE_M:
				_fehler("%s: Landepunkt %.3f m neben dem Punkt der Ebene" % [wo_ab, land])
			if not _schlag_folgt(kf, f.id):
				_fehler("%s: auf den Anlauf folgt kein Schlag" % wo_ab)
			ziel = fig.satz_ab
		var d := Vector2(fig.position.x - ziel.x, fig.position.z - ziel.z).length()
		messungen += 1
		figuren["%s|%d|%s" % [foe, s, f.id]] = true
		var wo := "%s Seed %d Zug %d (von %s) %s" % [foe, s, zug, wer, f.id]
		if d > groesster[0]:
			groesster = [d, wo]
		if d > GRENZE_M:
			_fehler("%s: %.3f m neben seinem Punkt der Ebene %s (Bild %s, %s)" % [wo, d, pk, kf._arena(fig.position),
					"noch unterwegs" if w >= RUHE_MAX else "steht"])
	_punkte_pruefen(kf, foe, s, zug)


func _schlag_folgt(kf, id: String) -> bool:
	for b: Dictionary in kf.beats:
		if not b.has("say"):
			continue
		if b.say.get("actor") == id or b.say.get("target") == id:
			return b.say.get("actor") == id and b.say.get("roll") != null and b.say.has("schlag")
	return false


func _punkte_pruefen(kf, foe: String, s: int, zug: int) -> void:
	var m = kf.mars
	# nie liest MARS einen Punkt, den nicht die Ebene schrieb (nur, wenn die Regeln nicht gerade im Hintergrund rechnen)
	if kf.worker and kf.worker.is_alive():
		return
	pruef_punkte += 1
	for id in m.arena_punkte:
		# Kampfzweig (07.12.): die Ebene baut ihre Figuren je Handlung aus arena_punkte neu (ebene._sync) und schreibt sie zurück
		# (_zurueck); geprüft wird, ob die zuletzt gerechneten Figuren der Ebene mit arena_punkte übereinstimmen
		var ef = m._ebene().finde(id) if m.arena_an else null
		if ef == null:
			continue
		if not (m.arena_punkte[id] as Vector2).is_equal_approx(ef.p):
			_fehler("%s Seed %d Zug %d: arena_punkte[%s] = %s nicht von der Ebene (%s)" % [foe, s, zug, id, m.arena_punkte[id], ef.p if ef != null else "-"])
