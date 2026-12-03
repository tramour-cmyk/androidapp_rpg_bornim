# 2188.3 (a): echter MARS-Kampf ohne Bild mit der Ebene (arena_an, keine Kerben), Autopilot bis Kampfende, je Probekampf-Schlüssel
# (GEGNER, Vorgabe WOLVES,GOBLINS; ALLE=1: jeder Schlüssel aus kampf/probe.gd FOES) und Seed (SEEDS, Vorgabe 1-20). Gibt je Kampf
# alle EBENE-Zeilen von mars.ebene und je MARS-Ereignis eine Zeile „MARS …“ in Reihenfolge aus (AUSGABE=1), daraus zeichnet
# tools/ebene_film_2188.py den Film. Behauptungen je Kampf und Bild (je Schritt der Ebene): nie zwei Formen überlappt (auch beim
# Start), Rand nur auf der Flucht, Weg je Zug ≤ Schritte, gleicher Seed gleiche Zeilen, jeder Angriff des MARS hat ein Urteil der Ebene
# (Zeile lage/schuss/kein_schuss über dieses Ziel; die MARS-Zeile trägt es als ebene=…). Treffer des MARS, bei denen die Ebene „trifft
# nicht“ sagt, zählt der Lauf (bekannt, DESIGN-GEGNER 11a Code folgt), kein Fehler.
# Gegenprobe FILM_GEGENPROBE=1: der erste Gegner steht beim Start im Helden, der Test muss rot sein. FILM_GEGENPROBE=2: die Urteile
# der Ebene zu Zaubern fehlen (Zeilen lage mit angriff=), der Test muss rot sein (jeder MARS-Angriff hat ein Urteil).
# Aufruf: godot --headless --path godot -s res://tests/film_ebene_2188.gd   (Exit 0 = alles gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Probe = preload("res://kampf/probe.gd")

var tables: Dictionary
var monsters := {}
var skills := {}
var gegenprobe := OS.get_environment("FILM_GEGENPROBE") == "1"
var gegenprobe_urteil := OS.get_environment("FILM_GEGENPROBE") == "2"     # Urteile der Ebene zu Zaubern fehlen: rot
var ausgabe := OS.get_environment("AUSGABE") == "1"


func _initialize() -> void:
	tables = Tabellen.lade()
	for m in tables.monsters:
		monsters[m.id] = m
	for s in tables.skills:
		skills[s.id] = s
	var schluessel: Array = Probe.FOES.keys() if OS.get_environment("ALLE") == "1" else \
		(OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "WOLVES,GOBLINS").split(",")
	var sv := OS.get_environment("SEEDS") if OS.get_environment("SEEDS") != "" else "1-20"
	var von := int(sv.get_slice("-", 0))
	var bis := int(sv.get_slice("-", 1)) if "-" in sv else von
	var z := {"kaempfe": 0, "figuren": 0, "schritte": 0, "mars_treffer": 0, "ebene_treffer": 0, "ohne_ebene": 0, "fluchten": 0,
		"verstoesse": 0}
	for k: String in schluessel:
		for sd in range(von, bis + 1):
			var r1 := _kampf(k, sd)
			var r2 := _kampf(k, sd)
			z.kaempfe += 1
			z.figuren += int(r1.figuren)
			for n in ["schritte", "mars_treffer", "ebene_treffer", "ohne_ebene", "fluchten"]:
				z[n] += int(r1[n])
			var v: Array = r1.verstoesse
			if r1.zeilen != r2.zeilen:
				v.append("gleicher Seed, andere Zeilen")
			z.verstoesse += v.size()
			for x: String in v.slice(0, 3):
				print("FALSCH %s Seed %d: %s" % [k, sd, x])
			if ausgabe:
				print("KAMPF schluessel=%s seed=%d name=%s ausgang=%s" % [k, sd, String(Probe.FOES[k]).replace(" ", "_"), r1.ausgang])
				for zl: String in r1.zeilen:
					print(zl)
				print("ENDE schluessel=%s seed=%d" % [k, sd])
	print("FILM2188 %d Kämpfe (%d Schlüssel × Seeds %d-%d), %d Figuren, %d Schritte, Treffer MARS %d, davon Ebene trifft %d, MARS ohne Ebene %d, Fluchten %d, %d Verstöße" % [
		z.kaempfe, schluessel.size(), von, bis, z.figuren, z.schritte, z.mars_treffer, z.ebene_treffer, z.ohne_ebene, z.fluchten, z.verstoesse])
	quit(1 if z.verstoesse > 0 else 0)


func _gruppe() -> Array:
	var hs: Dictionary = tables.probe.FIGHTER.hero
	var ms: Dictionary = tables.probe.CLERIC.merc
	return [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs.hero, int(hs.hp), hs.hero.second, skills),
		Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.BACK, 0), ms.hero, int(ms.hp), ms.hero.second, skills)]


## Formen der Stehenden in [e] (gerade gesetzte Punkte): erster Verstoß oder ""
func _lage(m, e) -> String:
	var fs: Array = e.figuren.filter(func(f) -> bool: return m.by_id(f.id) != null and m.by_id(f.id).standing() and not f.fort)
	for i in fs.size():
		for j in range(i + 1, fs.size()):
			var l := Arena.kapsel_abstand(Ebene.kapsel(fs[i]), Ebene.kapsel(fs[j]))
			if l < -Ebene.GLEICH:
				return "%s und %s überlappen %.2f m" % [fs[i].id, fs[j].id, -l]
	return ""


func _kampf(k: String, sd: int) -> Dictionary:
	var foes: Array = Aufruf.gegner(k, monsters, Wuerfel.new(sd))
	var m = Mars.new(_gruppe(), foes, tables, Wuerfel.new(sd + 1), Wuerfel.new(sd + 279))
	m.arena_an = true
	m.kerbe = false
	if gegenprobe and k == "WOLVES" and sd == 1:
		m.arena_punkte["hero"] = Arena.punkt(m, m.by_id("hero"))
		m.arena_punkte[foes[0].id] = m.arena_punkte["hero"]
	var verstoesse := []
	# Start: die Ebene des Kampfs stellt alle auf wie MARS (Arena.punkt), noch vor dem ersten Zug geprüft
	var e = m._ebene()
	e._sync()
	var v0 := _lage(m, e)
	if v0 != "":
		verstoesse.append("beim Start: " + v0)
	e.bei_schritt = func(f, _p) -> bool:
		var v := _lage(m, e)
		if v != "" and verstoesse.size() < 5:
			verstoesse.append("Schritt %s: %s" % [f.id, v])
		if not f.fort and not e.im_rand(Ebene.kapsel(f)) and not e.protokoll[-1].contains("handlung=flucht") and verstoesse.size() < 5:
			verstoesse.append("%s außerhalb des Rands ohne Flucht" % f.id)
		return false
	m.set_autopilot(true)
	for f in m.all:
		if f.side == "PARTY":
			f.auto = true
	var zeilen := []
	var gelesen := [0]     # Array: ein Lambda fängt Zahlen als Wert, nicht als Verweis
	# Reihenfolge: jede MARS-Meldung merkt beim Entstehen, wie viele EBENE-Zeilen es schon gibt (Rückruf listener); so stehen die
	# Zeilen der Ebene vor der Meldung, zu deren Zug sie gehören, auch wenn ein Aufruf mehrere Züge spielt (Rudel)
	m.listener = func(ev: Dictionary) -> void:
		ev["ebene_n"] = e.protokoll.size()
		ev["runde_film"] = 1 + int(m.zuege / maxi(1, m.order.size()))
	var sammle := func(log: Array) -> void:
		for ev: Dictionary in log:
			while gelesen[0] < mini(int(ev.get("ebene_n", 0)), e.protokoll.size()):
				zeilen.append(e.protokoll[gelesen[0]])
				gelesen[0] += 1
			var a = ev.get("actor")
			var t = ev.get("target")
			var hp: Dictionary = ev.get("hp", {})
			zeilen.append("MARS runde=%d figur=%s ziel=%s tat=%s wurf=%s schaden=%d leben=%s" % [int(ev.get("runde_film", 1 + int(m.zuege / maxi(1, m.order.size())))), "-" if a == null else str(a),
				"-" if t == null else str(t), "-" if ev.get("cue") == null else str(ev.cue), "nein" if ev.get("roll") == null else "ja",
				int(ev.get("damage", 0)),
				",".join(hp.keys().map(func(id): return "%s:%d/%d" % [id, int(hp[id]), m.by_id(id).max_hp if m.by_id(id) != null else 0]))])
		while gelesen[0] < e.protokoll.size():
			zeilen.append(e.protokoll[gelesen[0]])
			gelesen[0] += 1
	sammle.call(m.start())
	var n := 0
	while m.outcome == "ONGOING" and n < 400:
		n += 1
		if m.current().side == "PARTY" and m.current().standing():
			sammle.call(m.act(m._auto_order(m.current())))
		else:
			sammle.call(m.proceed())
	sammle.call([])
	# Weg je Zug: Schritte einer Figur bis zu ihrer Zeile lage/schuss ≤ Weg ihres Tempos (die Flucht hat keine Grenze)
	var schritte := 0
	var lauf := {}
	var weg_max := {}
	for f in e.figuren:
		weg_max[f.id] = Arena.weg_schritte(f.tempo)
	# 2188.3 (Nein Fritz 02:36): jeder Angriff des MARS (Wurf zwischen den Seiten) hat ein Urteil der Ebene über dieses Ziel, seit dem
	# letzten Angriff dieser Figur auf dieses Ziel (lage, schuss, kein_schuss; schuss statt=Ziel heißt: die Ebene schoss auf ein
	# anderes). Fehlt es, ist das ein Verstoß. Die MARS-Zeile bekommt ebene=ja|nein[:grund], daraus färbt der Film rot
	var mars_treffer := 0
	var ebene_treffer := 0
	var ohne_ebene := 0
	var fluchten := 0
	var urteil := {}
	if gegenprobe_urteil:
		zeilen = zeilen.filter(func(x: String) -> bool: return not (x.contains(" handlung=lage ") and x.contains(" angriff=")))
	for i in zeilen.size():
		var zl: String = zeilen[i]
		var d := _felder(zl)
		if zl.begins_with("EBENE"):
			var h := String(d.get("handlung", ""))
			var id := String(d.get("figur", ""))
			if h in ["heranruecken", "ausweichen"]:
				lauf[id] = int(lauf.get(id, 0)) + 1
				schritte += 1
				if int(lauf[id]) > int(weg_max.get(id, Arena.weg_schritte("schnell"))):
					verstoesse.append("%s geht %d Schritte, Weg %d" % [id, lauf[id], weg_max.get(id, 0)])
			elif h in ["lage", "schuss", "kein_schuss", "start"]:
				lauf[id] = 0
			var x = m.by_id(id)
			if h == "start" and x != null and x.hero != null:     # Hinweis Fritz 02:36: Modell nach Rolle und Klasse der Figur
				var soll := "%s:%s:" % ["held" if id == "hero" else "soeldner", String(x.hero.get("cls", ""))]
				if not String(d.get("modell", "")).begins_with(soll):
					verstoesse.append("%s Modell %s, Figur %s…" % [id, d.get("modell", ""), soll])
			if h == "lage":
				urteil[id + ">" + String(d.ziel)] = "ja" if d.get("treffer") == "ja" else "nein" + (":" + String(d.grund) if d.has("grund") else "")
			elif h == "schuss":
				urteil[id + ">" + String(d.ziel)] = "ja"
				if d.has("statt"):
					urteil[id + ">" + String(d.statt)] = "nein:anderes_ziel"
			elif h == "kein_schuss":
				urteil[id + ">" + String(d.ziel)] = "nein:kein_schuss"
			elif h == "fort":
				fluchten += 1
		elif zl.begins_with("MARS") and d.get("wurf") == "ja" and d.get("figur", "-") != "-" and d.get("ziel", "-") != "-" \
				and m.by_id(d.figur) != null and m.by_id(d.ziel) != null and m.by_id(d.figur).side != m.by_id(d.ziel).side:
			var u: String = urteil.get(d.figur + ">" + d.ziel, "fehlt")
			urteil.erase(d.figur + ">" + d.ziel)
			zeilen[i] = zl + " ebene=" + u
			if u == "fehlt":
				verstoesse.append("Angriff ohne Urteil der Ebene: " + zl)
			if int(d.get("schaden", 0)) > 0:
				mars_treffer += 1
				if u == "ja":
					ebene_treffer += 1
				else:
					ohne_ebene += 1
	return {"zeilen": zeilen, "verstoesse": verstoesse, "figuren": m.all.size(), "schritte": schritte, "mars_treffer": mars_treffer,
		"ebene_treffer": ebene_treffer, "ohne_ebene": ohne_ebene, "fluchten": fluchten, "ausgang": m.outcome}


func _felder(zl: String) -> Dictionary:
	var d := {}
	for t: String in zl.split(" "):
		if "=" in t:
			d[t.get_slice("=", 0)] = t.substr(t.find("=") + 1)
	return d
