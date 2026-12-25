extends SceneTree
# W3 Hühner im Regen (Release-Plan Block A; Altquelle docs/LISTE-ABGLEICH-ALT.md Zeile 49, MapHen.kt: „bei Regen … ziehen sie sich
# unter die Bäume zurück“; Bello 24.12.: Unterstand Bäume). Regeln in skripte/leute.gd (unterstand_pruefe, unterstand_platz,
# unterstand_schritt), Zahlen in daten/wetter.json „unterstand“.
# Prüft im Dorf, Held weit weg: trocken bleibt jedes Huhn an seinem Platz, auch bei einer Regenstärke zwischen bis_stand und
# ab_stand; bei Regen läuft jedes rennend auf eine eigene freie Tierkachel unter der Krone eines Baums aus den Daten (höchstens
# krone_kacheln vom Stamm), die Hühner eines Baums stehen dicht beieinander und still (Stehen, kein Picken), auch wenn der Regen
# auf einen Wert zwischen bis_stand und ab_stand nachlässt; hört er auf, geht jedes zurück in seinen Streifen. Jedes Bild: kein
# Huhn steht auf Gesperrtem oder außerhalb des Tierbodens (keine Wand, kein Zaun, kein Wasser), keines kommt einem anderen näher
# als DURCH_M (liefe durch ihn hindurch).
# Gegenprobe (am Rechner): ohne den Ruf unterstand_pruefe in leute.gd _process wird der Test rot.
# Ausgabe „HUEHNERREGENW3 n Fehler“, Ende 1 bei Fehlern.
#   ~/godot/godot --headless --path . -s res://tests/huehner_regen_w3.gd

const SCHNELL := 8.0                   # die Uhr des Tests läuft so viel schneller
const GANG_OHNE_MODELL := 0.25        # m/s, nur am Rechner ohne Kaufmodelle
# so nah (m, Körpermitten) kommt kein Huhn einem anderen oder einem Bewohner: darunter liefe es durch ihn hindurch. Die Gleichheit
# der Kachel taugt als Maß nicht: wer schräg tritt, streift die Ecke der Nachbarkachel (gemessen 1,2 m Abstand)
const DURCH_M := 0.35
var naechster := INF
const HELD := Vector2i(28, 28)         # Dorf, vier Kacheln westlich des Heus
var spiel
var fehler := 0
var verstoesse := []

func pruefe(ok: bool, was: String) -> void:
	if not ok: fehler += 1
	print(("ok      " if ok else "FEHLER  ") + was)

func _initialize() -> void:
	_lauf.call_deferred()

func huehner() -> Array:
	return spiel.leute.get_children().filter(func(l): return l is Leute and String(l.daten.get("tier", "")) == "huhn")

## ein Bild weiter; merkt sich jedes Huhn auf Gesperrtem, außerhalb des Tierbodens oder auf der Kachel eines anderen
func bild(regen: float) -> void:
	Wetter.stand = regen
	await process_frame
	var k: Karte = spiel.karte
	for h in huehner():
		if not Leute.tierboden(k, h.kachel): verstoesse.append("%s auf %s (%s)" % [h.daten["id"], h.kachel, k.zeichen(h.kachel)])
		for l in spiel.leute.get_children():
			if not (l is Leute) or l == h or not l.da or l.drinnen: continue
			var m := Vector2(h.position.x - l.position.x, h.position.z - l.position.z).length()
			naechster = minf(naechster, m)
			if m < DURCH_M:
				verstoesse.append("%s (Kachel %s, Ziel %s) und %s (Kachel %s, Ziel %s) nur %.2f m auseinander bei Regen %.2f" % [h.daten["id"], h.kachel, h.ziel,
					l.daten["id"], l.kachel, l.ziel, m, regen])

## läuft, bis fertig() wahr ist, höchstens s Sekunden der Testuhr; gibt die verbrauchten Sekunden zurück, -1: nicht fertig
func warte(regen: float, s: float, fertig: Callable) -> float:
	var ab := Time.get_ticks_msec()
	while (Time.get_ticks_msec() - ab) * 0.001 * SCHNELL < s:
		await bild(regen)
		if fertig.call(): return (Time.get_ticks_msec() - ab) * 0.001 * SCHNELL
	return -1.0

## der Baum aus den Daten (wetter.json unterstand.baeume), der t am nächsten ist: [Kachel, Abstand in Kacheln]
func baum_bei(u: Dictionary, k: Karte, t: Vector2i) -> Array:
	var best := [Vector2i(-1, -1), INF]
	for b in u.get("baeume", {}).get(k.id, []):
		var bk := Vector2i(int(b[0]), int(b[1]))
		var d := Vector2(t - bk).length()
		if d < float(best[1]): best = [bk, d]
	return best

func _lauf() -> void:
	var leer := not DirAccess.dir_exists_absolute("res://daten/dorftiere")
	if leer:
		# ohne Kaufmodelle (am Rechner): ein leeres Fell, damit dorftiere() Hühner setzt (Modell fehlt, die Regeln laufen)
		DirAccess.make_dir_recursive_absolute("res://daten/dorftiere")
		FileAccess.open("res://daten/dorftiere/kauf_huhn-test.bin", FileAccess.WRITE).close()
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 10 * 60
	# im Nebel weichen Leute einander nicht aus (frei_fuer_mich zählt nur, wer zu sehen ist): die Sichtlinie ist aus wie im Testmodus,
	# so gilt die Prüfung „nie auf der Kachel eines anderen“ für alle Hühner und den ganzen Lauf; der Held steht weiter weg als die Fluchtweite
	Testmodus.alles_sichtbar = true
	spiel.betrete("village", HELD, "RIGHT")
	for i in 10: await process_frame
	Engine.time_scale = SCHNELL
	var k: Karte = spiel.karte
	var u: Dictionary = Wetter.daten().get("unterstand", {})
	pruefe(not u.is_empty() and "huhn" in u.get("tiere", []), "Daten: wetter.json „unterstand“ nennt das Huhn")
	var alle := huehner()
	pruefe(alle.size() >= 2, "Hühner im Dorf: %d" % alle.size())
	# ohne Kaufmodell hätte das Huhn den Gang eines Menschen (rennend 2,8 m/s) und umkreiste die Nachbarkachel; hier ein Gang wie mit Modell
	if leer:
		for h in alle: h.gang = GANG_OHNE_MODELL
	var sicht := alle.filter(func(h): return h.visible)
	pruefe(sicht.size() == alle.size(), "alle Hühner zu sehen (Sichtlinie aus): %d" % sicht.size())
	pruefe(alle.all(func(h): return h.held_abstand() > Leute.FLUCHT_NAH), "kein Huhn in Fluchtweite des Helden")
	if u.is_empty() or alle.is_empty():
		print("HUEHNERREGENW3 %d Fehler" % fehler)
		quit(1)
		return
	var art := String(u["kachel"])
	var ab := float(u["ab_stand"]); var bis := float(u["bis_stand"])
	var voll := float(Wetter.daten()["stufen"]["REGEN"])
	var zwischen := (ab + bis) * 0.5
	var platz := {}
	for h in alle: platz[h] = [h.heim, h.streifen_n]
	var im_streifen := func(h): return absi(h.kachel.x - platz[h][0].x) + absi(h.kachel.y - platz[h][0].y) <= int(platz[h][1])

	# 1. trocken, und bei schwachem Regen unter ab_stand: keines stellt sich unter
	await warte(0.0, 4.0, func(): return false)
	pruefe(alle.all(func(h): return not h.unter), "trocken: kein Huhn stellt sich unter")
	await warte(zwischen, 4.0, func(): return false)
	pruefe(alle.all(func(h): return not h.unter), "Regenstärke %.2f (unter ab_stand %.2f): kein Huhn stellt sich unter" % [zwischen, ab])

	# 2. Regen: jedes rennt auf seinen Platz am Baum
	var rannte := {}
	var da := func():
		for h in alle:
			if h.unter_eile and h.ziel.x >= 0: rannte[h] = true
		return alle.all(func(h): return h.unter and h.kachel == h.heim and h.ziel.x < 0)
	var t := await warte(voll, 60.0, da)
	pruefe(t >= 0.0, "Regen: alle Hühner stehen am Unterstand (nach %.1f s)" % t)
	var krone := float(u["krone_kacheln"])
	var gruppen := {}                   # Baum -> Hühner darunter
	for h in alle:
		var b := baum_bei(u, k, h.heim)
		if not gruppen.has(b[0]): gruppen[b[0]] = []
		gruppen[b[0]].append(h)
		print("HUEHNERREGENW3 %s: Platz %s -> Unterstand %s, %.2f Kacheln vom Baum %s (%s), steht auf %s%s" % [h.daten["id"], platz[h][0], h.heim,
			b[1], b[0], k.zeichen(b[0]), h.kachel, "" if t >= 0.0 else " (unter %s, Ziel %s, wartet %.1f s, Flucht %s, zu sehen %s)" % [h.unter,
			h.ziel, h.warte, h.flucht, h.visible]])
	pruefe(alle.all(func(h): return h.unter and float(baum_bei(u, k, h.heim)[1]) <= krone), "Regen: jeder Unterstand liegt unter der Krone eines Baums aus den Daten (höchstens %.1f Kacheln vom Stamm)" % krone)
	pruefe(gruppen.keys().all(func(b): return k.kacheln.has(k.zeichen(b)) and String(k.kacheln[k.zeichen(b)]["name"]) == art), "Daten: jeder genannte Baum ist eine Kachel der Art %s" % art)
	var dicht := true
	for b in gruppen:
		for h in gruppen[b]:
			if gruppen[b].size() > 1 and not gruppen[b].any(func(o): return o != h and maxi(absi(o.heim.x - h.heim.x), absi(o.heim.y - h.heim.y)) <= 1): dicht = false
	pruefe(dicht, "Regen: die Hühner eines Baums stehen dicht beieinander (jedes hat einen Nachbarn auf der Nachbarkachel): %s" % [gruppen.keys().map(func(b): return "%s: %d" % [b, gruppen[b].size()])])
	pruefe(alle.all(func(h): return Leute.tierboden(k, h.heim)), "Regen: jeder Unterstand ist freier Tierboden")
	var eigene := {}
	for h in alle: eigene[h.heim] = true
	pruefe(eigene.size() == alle.size(), "Regen: jedes Huhn hat einen eigenen Unterstand (%d für %d)" % [eigene.size(), alle.size()])
	var gewechselt := alle.filter(func(h): return h.heim != platz[h][0])
	pruefe(not gewechselt.is_empty(), "Regen: Hühner haben den Platz gewechselt: %d von %d" % [gewechselt.size(), alle.size()])
	pruefe(gewechselt.all(func(h): return rannte.has(h)), "Regen: wer den Platz wechselt, rennt dorthin (%d)" % rannte.size())

	# 3. es regnet weiter, dann lässt es nach bis zwischen bis_stand und ab_stand: sie bleiben, still und ohne Picken
	var pickt := {}
	await warte(voll, 3.0, func(): return false)   # wer eben ankam, hört auf zu picken
	await warte(voll, 8.0, func():
		for h in alle:
			if h.pause != "Stehen": pickt[h.daten["id"]] = h.pause
		return false)
	pruefe(alle.all(func(h): return h.unter and h.kachel == h.heim), "Regen hält an: alle bleiben am Unterstand")
	pruefe(pickt.is_empty(), "Regen hält an: alle stehen still (Stehen), keines pickt: %s" % pickt)
	await warte(zwischen, 6.0, func(): return false)
	pruefe(alle.all(func(h): return h.unter and h.kachel == h.heim), "Regen lässt nach auf %.2f (über bis_stand %.2f): alle bleiben" % [zwischen, bis])

	# 4. Regen vorbei: jedes geht zurück in seinen Streifen
	t = await warte(0.0, 240.0, func(): return alle.all(func(h): return not h.unter and not h.unter_zurueck and h.ziel.x < 0 and im_streifen.call(h)))
	pruefe(t >= 0.0, "Regen vorbei: alle Hühner sind zurück in ihrem Streifen (nach %.1f s)" % t)
	pruefe(alle.all(func(h): return h.heim == platz[h][0] and h.streifen_n == int(platz[h][1])), "Regen vorbei: Platz und Streifen wie vor dem Regen")
	pruefe(alle.all(func(h): return not h.unter_eile), "Regen vorbei: keines rennt mehr")

	# 5. unterwegs nie auf Gesperrtem und nie auf der Kachel eines anderen
	pruefe(verstoesse.is_empty(), "kein Huhn auf Wand, Zaun, Wasser oder Weg und keines durch einen anderen hindurch (nächster Abstand %.2f m, Grenze %.2f m): %d Verstöße %s" % [naechster, DURCH_M, verstoesse.size(), verstoesse.slice(0, 3)])
	Engine.time_scale = 1.0
	Wetter.stand = 0.0
	print("HUEHNERREGENW3 %d Fehler" % fehler)
	if leer:
		DirAccess.remove_absolute("res://daten/dorftiere/kauf_huhn-test.bin")
		DirAccess.remove_absolute("res://daten/dorftiere")
	quit(1 if fehler else 0)
