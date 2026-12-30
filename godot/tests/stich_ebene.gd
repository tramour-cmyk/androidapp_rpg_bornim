extends SceneTree
# Stoß in der Ebene (Chef 30.12.: „Wir berechnen in der Ebene und stellen es 3D dar … Und da gehören alle Waffen rein.“ „Das System
# muss per se abstrakt genug sein, um es auf jeden zu treffenden Körper und jede zu treffende Höhe anzupassen.“; 29.12.: die Spitze
# dringt ein; zu nah heißt kein Stoß, erst zurückweichen oder die Waffe wechseln). Geprüft wird die Rechnung, ohne Modelle:
# A. Erfundene Körper anderer Höhe (kein Monster des Spiels, kein neuer Code): flach am Boden, kniehoch, mannshoch, schwebend. Für
#    jeden gibt es einen Abstand, aus dem der Stoß ankommt; dort steckt die Spitze im Körper und der Schaft bleibt draußen (hier
#    unabhängig von der Ebene nachgerechnet); näher heran nennt die Ebene „zu nah“ und keinen Stoß; die Neigung folgt der Höhe.
#    Ein Körper außerhalb der Neigung der Waffe (zu hoch) wird von nirgends erreicht: die Ebene erfindet keinen Treffer.
# B. Kämpfe des Helden mit dem Speer gegen acht Gegner, Automatik, fester Seed: jeder Stoß, den die Regel würfelt, kommt aus einer
#    Lage, in der die Ebene ihn ankommen sieht (aus den Punkten der Meldung nachgerechnet); steht der Held zu nah und weicht nicht
#    zurück, würfelt er in seinem Zug nicht.
# Die anderen Waffen: tests/stich_ebene_gleich.gd. Das Bild: tests/stich_ebene_kampf.gd (braucht Modelle).
# Aufruf im Ordner godot: --headless --path . -s res://tests/stich_ebene.gd   -> „STICHEBENE n Prüfungen, 0 Fehler“

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")

const WAFFE := "spear"
const GEGNER := ["GOBLINS", "KOBOLDS", "WOLVES", "SPINNE", "CENTIPEDES", "RATTE", "KROGG", "SKELETT"]
const ZUEGE := 30
const LEBEN := 400
## erfundene Körper: Name, Kapseln [vor, seit, hoch, vor, seit, hoch, Halbmesser] im Raum der Figur, ob ein Stoß ankommen muss
const KOERPER := [
	["flach am Boden", [[-0.5, 0.0, 0.12, 0.5, 0.0, 0.12, 0.12]], true],
	["kniehoch", [[0.0, 0.0, 0.35, 0.0, 0.0, 0.35, 0.3]], true],
	["mannshoch", [[0.0, 0.0, 0.9, 0.0, 0.0, 1.5, 0.25]], true],
	["schwebend", [[0.0, 0.0, 1.5, 0.0, 0.0, 1.5, 0.3]], true],
	["zu hoch", [[0.0, 0.0, 3.2, 0.0, 0.0, 3.2, 0.3]], false],
]
const WEIT_M := 4.5     # von hier an sucht Teil A nach innen
const SCHRITT_M := 0.1

var tab: Dictionary
var skills := {}
var monsters := {}
var n := 0
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruefe(ok: bool, was: String) -> void:
	n += 1
	if not ok:
		fehler += 1
		print("FALSCH ", was)


func _kampf(gegner: String) -> Mars:
	seed(7)
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": WAFFE, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	hw.ausruestung.erase("OFF_HAND")
	var b: Dictionary = Aufruf.blatt(hw, null)
	var hero := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), b, LEBEN, null, skills)
	var dice := Wuerfel.new(28)
	var mars := Mars.new([hero], Aufruf.gegner(gegner, monsters, dice), tab, dice, Wuerfel.new(12))
	mars.kerbe = true
	mars.kampfort = "wald:lichtung"
	mars.arena_an = true
	mars.brs_einrichten()
	mars.chosen = true
	mars.start(func(_t: Variant, _i: Variant) -> String: return Mars.GOOD)
	for f: Mars.Fighter in mars.all:
		f.max_hp = LEBEN
		f.hp = LEBEN
	return mars


func _ende(mars: Mars) -> void:
	if mars.ebene != null:
		mars.ebene.mars = null
		mars.ebene = null


## unabhängig von der Ebene: steckt beim Stoß [hn] aus der Lage von [f] gegen [t] die Spitze im Körper und bleibt der Schaft draußen?
## Nimmt von der Ebene nur, was sie dem Bild nennt (Weite, Versatz) und das geneigte Bild der Waffe (stoss_bild)
func _im_koerper(e: Ebene, f: Ebene.Figur, t: Ebene.Figur, hn: String, v: Dictionary) -> Array:
	var fb := (t.p - f.p).angle()
	var leib: Array = Ebene.form_bei((t.form.get("koerper", []) as Array) + (t.form.get("glieder", []) as Array), t.p, e._bild_blick(t))
	var a: Dictionary = Ebene.stoss_bild(f.form["angriffe"][hn], Arena.stoss_regel(f.modell), leib, f.p, fb)
	var ab: Vector2 = f.p + Vector2.from_angle(fb) * float(v[hn][0]) + (v.get("seit", {}) as Dictionary).get(hn, Vector2.ZERO)
	var linie: Array = Ebene.form_bei(a["spitze"], ab, fb)[0]
	var griff: Vector3 = linie[0]
	var spitze: Vector3 = linie[1]
	var wurzel := griff.lerp(spitze, Ebene._klinge_ab(f.modell))
	var tief := -INF
	var schaft := INF
	for c: Array in leib:
		tief = maxf(tief, float(c[2]) - Geometry3D.get_closest_point_to_segment(spitze, c[0], c[1]).distance_to(spitze))
		var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(griff, wurzel, c[0], c[1])
		schaft = minf(schaft, pq[0].distance_to(pq[1]) - float(c[2]))
	return [tief, schaft]


func _teil_a() -> void:
	var mars := _kampf("GOBLINS")
	var e: Ebene = mars._ebene()
	e._sync()
	var f: Ebene.Figur = e.finde("hero")
	var t: Ebene.Figur = e.finde(String(mars.feinde(mars.by_id("hero"))[0].id))
	for x: Ebene.Figur in e.figuren.duplicate():     # nur die beiden
		if x != f and x != t:
			x.p = Vector2(40.0, 40.0)
	_pruefe(not Arena.stoss_regel(f.modell).is_empty(), "Teil A: %s hat keine Stoßregel (werte.json arena.vorstoss.stoss)" % f.modell)
	var neig_je := {}
	for k: Array in KOERPER:
		t.form = {"koerper": k[1]}
		t.p = Vector2.ZERO
		t.blick = PI
		var band := []
		var d := WEIT_M
		while d >= 0.5:
			f.p = Vector2(-d, 0.0)
			f.blick = 0.0
			e._reicht_merk.clear()
			e._stoss_merk.clear()
			var v: Dictionary = e._vorstoss_in(f, t, 0.0, false)
			var reicht: Array = v.get("reicht", [])
			for hn: String in (v.get("neig", {}) as Dictionary):     # die Neigung nennt die Ebene für jede Stoßbewegung, ob sie reicht oder nicht
				neig_je[[k[0], hn]] = float(v["neig"][hn])
			if e.trifft(f, e.bester(f), t) and not reicht.is_empty():
				band.append(d)
				for hn: String in reicht:
					var m := _im_koerper(e, f, t, hn, v)
					_pruefe(float(m[0]) > 0.0 and float(m[1]) >= 0.0, "Teil A %s, %.1f m, %s: Spitze %.3f m im Körper, Schaft %.3f m davor" % [k[0], d, hn, m[0], m[1]])
					_pruefe(float((v.get("eindring", {}) as Dictionary).get(hn, 0.0)) > 0.0, "Teil A %s, %.1f m, %s: die Ebene nennt dem Bild keine Tiefe" % [k[0], d, hn])
			d -= SCHRITT_M
		_pruefe(band.is_empty() != bool(k[2]), "Teil A %s: Stoß kommt an aus %s, erwartet %s" % [k[0], band, "ein Abstand" if k[2] else "keiner"])
		if not band.is_empty():
			# näher als der nächste Abstand, aus dem es geht: zu nah, kein Stoß; die Ebene nennt, wie weit er zurück muss
			f.p = Vector2(-(float(band[band.size() - 1]) - 3.0 * SCHRITT_M), 0.0)
			e._stoss_merk.clear()
			var zn: float = e._zu_nah_fig(f, t)
			_pruefe(zn > 0.0 and not e._reicht_hier(f, t), "Teil A %s: %.1f m vor dem Körper nicht zu nah (zurück %.2f m)" % [k[0], f.p.length(), zn])
			f.p += Vector2(-zn, 0.0)
			_pruefe(e._reicht_hier(f, t), "Teil A %s: nach %.2f m zurück kommt der Stoß nicht an" % [k[0], zn])
			print("  %s: Stoß aus %.1f bis %.1f m" % [k[0], band[band.size() - 1], band[0]])
	# je Bewegung: je höher der Körper, desto mehr hebt die Ebene die Waffe (oben bis an die Grenze der Waffe)
	for hn: String in (f.form["angriffe"] as Dictionary):
		var fl := float(neig_je.get(["flach am Boden", hn], NAN))
		var ma := float(neig_je.get(["mannshoch", hn], NAN))
		var sw := float(neig_je.get(["schwebend", hn], NAN))
		_pruefe(fl < ma and ma <= sw, "Teil A %s: die Neigung folgt der Höhe nicht (flach %.1f°, mannshoch %.1f°, schwebend %.1f°)" % [hn, fl, ma, sw])
		print("  %s: Neigung flach %.1f°, mannshoch %.1f°, schwebend %.1f°" % [hn, fl, ma, sw])
	_ende(mars)


func _teil_b(gegner: String) -> void:
	var mars := _kampf(gegner)
	var gut := func(_t: Variant, _i: Variant) -> String: return Mars.GOOD
	var stoesse := 0
	var zu_nah_zuege := 0
	var zug := 0
	while mars.outcome == "ONGOING" and zug < ZUEGE:
		zug += 1
		var cur: Mars.Fighter = mars.current()
		var o: Array = mars._auto_order(cur)
		var steht_zu_nah := false     # der Held am Zug, zu nah an seinem Ziel, und sein Plan weicht nicht zurück
		if cur.id == "hero" and o.size() > 1 and o[1] is Dictionary and String(o[1].get("tun", "")) == "waffe" and not o[1].has("hin"):
			var z: Variant = mars.by_id(String(o[1].get("ziel", "")))
			steht_zu_nah = z != null and float(mars._ebene().zu_nah(cur, z)) > 0.0
		zu_nah_zuege += int(steht_zu_nah)
		var eigen := true     # bis zur ersten Meldung eines Gegners ist es der eigene Zug
		for ev: Variant in mars.act(o, gut):
			if not ev is Dictionary:
				continue
			if ev.get("actor") != "hero":
				eigen = eigen and ev.get("actor") == null
				continue
			if ev.get("roll") == null or ev.get("target") == null or not ev.has("punkte"):
				continue
			stoesse += 1
			_pruefe(not (steht_zu_nah and eigen), "Teil B %s Zug %d: zu nah und doch gestoßen" % [gegner, zug])
			# die Lage der Meldung nachstellen: kommt aus ihr ein Stoß an?
			var e: Ebene = mars._ebene()
			var f: Ebene.Figur = e.finde("hero")
			var t: Ebene.Figur = e.finde(String(ev["target"]))
			if f == null or t == null:
				continue
			var alt := [f.p, f.blick, t.p, t.blick]
			f.p = ev["punkte"]["hero"]
			t.p = ev["punkte"][String(ev["target"])]
			t.blick = float((ev.get("blicke", {}) as Dictionary).get(String(ev["target"]), t.blick))
			e._stoss_merk.clear()
			var v: Dictionary = e._vorstoss_in(f, t, (t.p - f.p).angle(), false)
			var reicht: Array = v.get("reicht", [])
			_pruefe(not reicht.is_empty(), "Teil B %s Zug %d: gewürfelt, aber aus %.2f m kommt kein Stoß an" % [gegner, zug, f.p.distance_to(t.p)])
			for hn: String in reicht:
				var m := _im_koerper(e, f, t, hn, v)
				_pruefe(float(m[0]) > 0.0 and float(m[1]) >= 0.0, "Teil B %s Zug %d, %s: Spitze %.3f m im Körper, Schaft %.3f m davor" % [gegner, zug, hn, m[0], m[1]])
			f.p = alt[0]
			f.blick = alt[1]
			t.p = alt[2]
			t.blick = alt[3]
			e._stoss_merk.clear()
	_pruefe(stoesse > 0, "Teil B %s: kein Stoß in %d Zügen" % [gegner, zug])
	print("  %s: %d Stöße gewürfelt, %d Züge zu nah ohne Stoß" % [gegner, stoesse, zu_nah_zuege])
	_ende(mars)


func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	for m: Dictionary in tab.monsters:
		monsters[m.id] = m
	_teil_a()
	for g: String in GEGNER:
		_teil_b(g)
	print("STICHEBENE %d Prüfungen, %d Fehler" % [n, fehler])
	quit(1 if fehler else 0)
