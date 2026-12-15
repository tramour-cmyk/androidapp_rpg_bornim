# (5a) Durchbruch statt Sperre und Freischlag beim Vorbeifliehen (PROJEKTPLAN 2.3 (5a); docs/regeln/raum-flucht.md R3; Chef 13.12.,
# 22:05/22:08 „Durchbruch statt Sperre“, 16:39 Freischlag „für beide Seiten“; 14.12., 07:24 „Eine Regel für alle“; Held flieht mit Weg:
# Regelseite Frage 3, Chef 08.12., 10:20). Zahlen aus werte.json arena „durchbruch“ (Chef 14.12., 13:53–13:55 gebilligt).
#  1. Ebene: eingekreist → kein freier Weg, Durchbruch möglich, Sperrer am Weg, Stoßplätze neben dem Weg, Schritte bis hinaus; der
#     Plan verändert nichts (Punkte, Würfel der Ebene). Freier Weg: wer am Weg steht, schlägt frei, wer weit weg steht, nicht.
#  2. Chance von Hand nachgerechnet (Probe + Größe je Verdopplung − je weiterem Sperrer, begrenzt) = mars.gd durchbruch_chance =
#     Vorschau (kerbe.gd rechnung); Vorschau ohne Würfelverbrauch.
#  3. Ausführung: über viele Würfe gelingt der Durchbruch genau, wenn der Wurf unter der Chance liegt; gelungen: Held hinaus, FLED,
#     Sperrer beiseite; misslungen: Held bleibt; jeder Sperrer schlägt genau einmal frei (auch beim Scheitern), mit Wurf.
#  4. Gegner eingekreist: Durchbruch nach derselben Regel, der Held schlägt frei.
#  6. Befreien (Chef 14.12., 14:20): Tipp auf einen Platz hinter den Wölfen: die Vorschau zeigt Durchbruch und Chance wie der Plan;
#     über 40 Würfe steht er genau dann am Platz, wenn der Wurf unter der Chance liegt, bleibt im Kampf, die Sperrer schlagen je
#     einmal frei (nie dazu noch Nachsetzen), der Weg kostet Kerben wie Gehen.
#  5. Kein Platz zum Beiseitestoßen: kein Durchbruch, Chance 0, schnelle Sperrer setzen laut Vorschau nach.
# Gegenprobe: DURCHBRUCH_GEGENPROBE=1 verschiebt die Sollwerte (Chance +50, Sperrer schlagen nicht, Platz da) und zeigt so, dass
# die Prüfungen ansprechen; sie bricht nicht den Code. Der Test muss dann rot sein.
# Run: godot --headless --path godot -s res://tests/durchbruch_5a.gd   (Exit 0 = alles gut)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const HELD := "held:FIGHTER:longsword"
const EPS := 0.01     # Rechengenauigkeit in Metern, keine Spielzahl
const ORT := "test:5a"

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0
var gegenprobe := OS.get_environment("DURCHBRUCH_GEGENPROBE") == "1"


func _initialize() -> void:
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	# Ort: 14 × 10 m, Ausgang nur rechts (x = 7)
	Ebene.orte()[ORT] = {"rand": [[-7, -5], [7, -5], [7, 5], [-7, 5]], "ausgaenge": [1], "hindernisse": []}
	_ebene_plan()
	_ebene_vorbei()
	_chance_und_vorschau()
	_ausfuehrung()
	_gegner()
	_kein_platz()
	_befreien()
	_befreien_angriff()
	_befreien_offen()
	Ebene.orte().erase(ORT)
	print("DURCHBRUCH %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [was, wie])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, wie])


func _figur(id: String, platz: Vector2i) -> Mars.Fighter:
	var W := Brs.lade()
	var k := {"stufe": 2, "werte": {"kraft": 6, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4},
		"fert": {"Einhänder": 10, "Ausweichen": 10}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": "Einhänder", "art": W.waffen["Einhänder"].art}, "leben": 500, "mana": 40, "volk": "Mensch"}
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": "longsword", "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": false, "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = 2
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = k
	return Mars.hero_fighter(id, "PARTY", platz, sheet, 500, null, skills)


## Kampf am Ort mit Kerben; [lage] Kennung → Punkt (nach dem Aufstellen gesetzt), [blicke] Kennung → Blick
func _kampf(gruppe: Array, ids: Array, lage: Dictionary, seed_ := 7, blicke := {}, ort := ORT) -> Mars:
	var foes := []
	for i in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), mo, 999))
	var m := Mars.new(gruppe, foes, tab, Wuerfel.new(seed_), Wuerfel.new(seed_ + 1), 0, false, "NORMAL")
	m.kampfort = ort
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = func(_t, _i) -> String: return Mars.NONE
	m.gk._einrichten()
	m.gk.runde = 1
	var e: Ebene = m._ebene()
	for id: String in lage:
		m.arena_punkte[id] = lage[id]
	for id: String in blicke:
		e.blicke[id] = blicke[id]
	return m


## Held in der linken oberen Ecke, drei Wölfe im Halbkreis davor (Kopf zum Helden, 1,95 m von seiner Mitte; Ausgang nur rechts)
const ECKE_HELD := Vector2(-6.3, 4.3)
const ECKE_WINKEL := {"g0": 0.0, "g1": -PI / 4.0, "g2": -PI / 2.0}
static func ecke() -> Dictionary:
	var aus := {"hero": ECKE_HELD}
	for id: String in ECKE_WINKEL:
		aus[id] = ECKE_HELD + Vector2.from_angle(ECKE_WINKEL[id]) * 1.95
	return aus


static func ecke_blicke() -> Dictionary:
	var aus := {}
	for id: String in ECKE_WINKEL:
		aus[id] = float(ECKE_WINKEL[id]) + PI
	return aus


func _ebene_plan() -> void:
	var e := Ebene.new(3)
	e.ort_setzen(ORT)
	e.fall = "test"
	var h := e.neu("held", "PARTY", HELD, ECKE_HELD)
	for id: String in ECKE_WINKEL:
		e.neu(id, "FOES", "Wolf", ecke()[id], ecke_blicke()[id])
	var vorher := []
	for f: Ebene.Figur in e.figuren:
		vorher.append([f.p, f.blick])
	e._faden_schutz.lock()
	var plan: Dictionary = e._flucht_plan_in(h)
	e._faden_schutz.unlock()
	var unveraendert := true
	for i in e.figuren.size():
		var f: Ebene.Figur = e.figuren[i]
		unveraendert = unveraendert and f.p.distance_to(vorher[i][0]) < EPS and absf(f.blick - vorher[i][1]) < 0.001 and not f.fort
	var schritte: Array = plan["schritte"]
	var letzter: Vector2 = schritte[-1]["p"] if not schritte.is_empty() else h.p
	var neben := true
	for id: String in plan["stoss"]:
		var q: Vector2 = plan["stoss"][id][0]
		neben = neben and q.distance_to(e.finde(id).p) <= float(Arena.w()["durchbruch"]["stoss_weit_m"]) + EPS
		for s: Dictionary in schritte:
			neben = neben and (s["p"] as Vector2).distance_to(q) > float(h.k["r"])
	ok("Plan eingekreist", not bool(plan["frei"]) and bool(plan["moeglich"]) and not (plan["sperrer"] as Array).is_empty() and neben and letzter.x > 5.0 and unveraendert,
		"frei %s, Durchbruch möglich %s, Sperrer %s, Stoßplätze neben dem Weg %s, letzter Schritt bei (%.2f|%.2f), Figuren unverändert %s" % [
		plan["frei"], plan["moeglich"], plan["sperrer"], neben, letzter.x, letzter.y, unveraendert])
	var schlaeger: Array = (plan["schlaeger"] as Array).map(func(s: Dictionary) -> String: return String(s["id"]))
	var alle_sperrer := (plan["sperrer"] as Array).all(func(id: String) -> bool: return id in schlaeger)
	var einmal := true
	for id: String in schlaeger:
		einmal = einmal and schlaeger.count(id) == 1
	ok("Sperrer schlagen frei", alle_sperrer and einmal, "Freischläger %s (jeder Sperrer dabei %s, jeder einmal %s)" % [schlaeger, alle_sperrer, einmal])


## freier Weg nach rechts; Wolf 1 dicht am Weg, Wolf 2 weit weg: nur Wolf 1 schlägt frei, unterwegs (Schritt > 0)
func _ebene_vorbei() -> void:
	var e := Ebene.new(5)
	e.ort_setzen(ORT)
	e.fall = "test"
	var h := e.neu("held", "PARTY", HELD, Vector2(0.0, 0.0))
	var w1 := e.neu("w1", "FOES", "Wolf", Vector2(3.0, 1.0), -PI / 2.0)
	var w2 := e.neu("w2", "FOES", "Wolf", Vector2(-5.0, -4.0), 0.0)
	e._faden_schutz.lock()
	var plan: Dictionary = e._flucht_plan_in(h)
	e._faden_schutz.unlock()
	var s1: Array = (plan["schlaeger"] as Array).filter(func(s: Dictionary) -> bool: return s["id"] == w1.id)
	var s2: Array = (plan["schlaeger"] as Array).filter(func(s: Dictionary) -> bool: return s["id"] == w2.id)
	ok("Vorbeifliehen", bool(plan["frei"]) and s1.size() == 1 and int(s1[0]["i"]) > 0 and s2.is_empty(),
		"frei %s, Wolf am Weg schlägt frei ab Schritt %s, Wolf weit weg schlägt nicht (%d)" % [plan["frei"], str(s1[0]["i"]) if not s1.is_empty() else "-", s2.size()])


## Chance von Hand: proben basis + je_punkt × (Kraft − gegner_grundwert) + je_stufe × (Stufe − Stufe Wolf) + je_verdopplung ×
## log2(Fläche Held / Fläche Wolf), schwerster Sperrer, − je_weiterer_sperrer × (n − 1), erst die Summe begrenzt
func _chance_und_vorschau() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["wolf", "wolf", "wolf"], ecke(), 7, ecke_blicke())
	var e: Ebene = m._ebene()
	var zustand := e.rng.state
	var fv: Dictionary = m.flucht_vorschau(h)
	var gleich_wuerfel := e.rng.state == zustand
	var P: Dictionary = Brs.lade()["proben"]
	var D: Dictionary = Arena.w()["durchbruch"]
	var schwer := INF
	var n := 0
	for id: String in fv["sperrer"]:
		var g = m.by_id(id)
		# Fläche selbst gemessen, an den Plätzen vor dem Durchbruch (nicht aus dem Plan)
		var fl := [e.sichtflaeche_frei(e.finde(id), e.finde(h.id)), e.sichtflaeche_frei(e.finde(h.id), e.finde(id))]
		var c := float(P["basis"]) + float(P["je_punkt"]) * (6.0 - float(P["gegner_grundwert"])) + float(P["je_stufe"]) * float(2 - int(g.b.get("stufe", 1)))
		c += float(D["je_verdopplung"]) * log(float(fl[0]) / float(fl[1])) / log(2.0)
		schwer = minf(schwer, c)     # begrenzt wird erst die Summe
		n += 1
	var soll := roundi(clampf(schwer - float(D["je_weiterer_sperrer"]) * (n - 1), float(P["min"]), float(P["max"]))) + (50 if gegenprobe else 0)
	m.gk.zug_beginnen(h)
	var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.FLIEHEN})
	ok("Chance von Hand", n > 0 and int(fv["chance"]) == soll and int(r["chance"]) == soll and bool(r["sackgasse"]) and r["sperrer"] == fv["sperrer"] and gleich_wuerfel,
		"%d Sperrer, Chance %d %% (von Hand %d, Vorschau %d), Vorschau zeigt Durchbruch %s, Würfel der Ebene unberührt %s" % [n, int(fv["chance"]), soll, int(r["chance"]), r["sackgasse"], gleich_wuerfel])


## über 60 Würfe: FLED genau, wenn der erste Wurf unter der Chance liegt; Sperrer schlagen je einmal frei, auch beim Scheitern
func _ausfuehrung() -> void:
	var gleich := 0
	var gelungen := 0
	var schlaege_gut := 0
	var beiseite := 0
	var faelle := 60
	for i in faelle:
		var h := _figur("hero", Vector2i(Mars.FRONT, 0))
		var m := _kampf([h], ["wolf", "wolf", "wolf"], ecke(), 100 + i, ecke_blicke())
		var fv: Dictionary = m.flucht_vorschau(h)
		var vorher := {}
		for id: String in fv["sperrer"]:
			vorher[id] = m.arena_punkte[id]
		var w := Wuerfel.new(100 + i)
		var soll: bool = w.next_int(0, 100) < int(fv["chance"]) + (50 if gegenprobe else 0)
		m._take_log()
		m.dice = Wuerfel.new(100 + i)
		m._flee(h)
		var log := m._take_log()
		if (m.outcome == "FLED") == soll:
			gleich += 1
		if m.outcome == "FLED":
			gelungen += 1
			var weg := true
			for id: String in vorher:
				weg = weg and (m.arena_punkte[id] as Vector2).distance_to(vorher[id]) > EPS
			if weg:
				beiseite += 1
		var je := true
		for id: String in fv["sperrer"]:
			var n := log.filter(func(ev: Dictionary) -> bool: return ev.get("actor") == id and ev.get("target") == h.id and ev.get("roll") != null).size()
			je = je and n == (0 if gegenprobe else 1)
		if je and (fv["sperrer"] as Array).all(func(id: String) -> bool: return m.freigeschlagen.has(id)):
			schlaege_gut += 1
	ok("Durchbruch wie gewürfelt", gleich == faelle and gelungen > 0 and gelungen < faelle,
		"%d von %d Würfen wie die Chance, %d gelungen" % [gleich, faelle, gelungen])
	ok("Sperrer beiseite", beiseite == gelungen, "bei %d von %d gelungenen Durchbrüchen alle Sperrer beiseitegestoßen" % [beiseite, gelungen])
	ok("Freischlag je Sperrer einmal", schlaege_gut == faelle, "in %d von %d Fluchten schlug jeder Sperrer genau einmal frei (mit Wurf)" % [schlaege_gut, faelle])


## Gang 3 m breit, Ausgang rechts; der Wolf links, Held und Söldner sperren den Gang; Wolf hat Flucht angesagt: Durchbruch nach
## derselben Regel, die Sperrer schlagen frei
func _gegner() -> void:
	var fort := 0
	var held_schlug := 0
	var faelle := 30
	Ebene.orte()[ORT + "_gang"] = {"rand": [[-7, -1.5], [7, -1.5], [7, 1.5], [-7, 1.5]], "ausgaenge": [1], "hindernisse": []}
	for i in faelle:
		var h := _figur("hero", Vector2i(Mars.FRONT, 0))
		var s := _figur("soeldner", Vector2i(Mars.FRONT, 1))
		var m := _kampf([h, s], ["wolf"], {"g0": Vector2(-5.5, 0.0), "hero": Vector2(-3.4, 0.6), "soeldner": Vector2(-3.4, -0.6)}, 300 + i, {"g0": 0.0, "hero": PI, "soeldner": PI}, ORT + "_gang")
		var g = m.all[2]
		var fv: Dictionary = m.flucht_vorschau(g)
		m.flucht_grund[g.id] = "allein"
		m.intents[g.id] = [m.I_FLEE, []]
		m._take_log()
		m._foe_turn(g, Callable())
		var log := m._take_log()
		if g.fled:
			fort += 1
		if i == 0:
			print("  Gegner: frei %s, möglich %s, Sperrer %s, Chance %d, Zeilen %s" % [fv["frei"], fv["moeglich"], fv["sperrer"], int(fv["chance"]), log.map(func(ev: Dictionary) -> String: return "%s>%s %s" % [ev.get("actor"), ev.get("target"), ev.get("cue")])])
		var einmal := [h.id, s.id].all(func(id: String) -> bool: return log.filter(func(ev: Dictionary) -> bool: return ev.get("target") == g.id and ev.get("actor") == id and ev.get("roll") != null).size() <= 1)
		if not bool(fv["frei"]) and einmal and log.any(func(ev: Dictionary) -> bool: return ev.get("target") == g.id and ev.get("actor") in fv["sperrer"]):
			held_schlug += 1
	Ebene.orte().erase(ORT + "_gang")
	ok("Gegner bricht durch", fort > 0 and fort < faelle and held_schlug == (0 if gegenprobe else faelle),
		"eingekreister Wolf: %d von %d Mal durchgebrochen, die Sperrer schlugen in %d Fällen frei, jeder höchstens einmal" % [fort, faelle, held_schlug])


## stoss_weit_m 0 (in den Daten zur Probe): kein Platz zum Beiseitestoßen, kein Durchbruch, Chance 0
func _kein_platz() -> void:
	var D: Dictionary = Arena.w()["durchbruch"]
	var alt: float = float(D["stoss_weit_m"])
	D["stoss_weit_m"] = alt if gegenprobe else 0.0
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["wolf", "wolf", "wolf"], ecke(), 7, ecke_blicke())
	var fv: Dictionary = m.flucht_vorschau(h)
	m.gk.zug_beginnen(h)
	var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.FLIEHEN})
	D["stoss_weit_m"] = alt
	var schnell := (fv["sperrer"] as Array).filter(func(id: String) -> bool: return String(m.by_id(id).gl.get("tempo", "")) == "schnell")
	var setzt := schnell.all(func(id: String) -> bool: return id in r["nachsetzen"])
	var keiner := (fv["schlaeger"] as Array).is_empty() and not bool(r["sackgasse"])
	ok("Kein Platz", not bool(fv["moeglich"]) and int(fv["chance"]) == 0 and setzt and not schnell.is_empty() and keiner,
		"ohne Platz zum Beiseitestoßen: möglich %s, Chance %d, schnelle Sperrer %s setzen laut Vorschau nach %s, kein Freischlag und kein „nur per Durchbruch“ %s" % [fv["moeglich"], int(fv["chance"]), schnell, setzt, keiner])
	# Befreien ohne Platz: kein Weg, das Schild bestätigt nicht
	D["stoss_weit_m"] = alt if gegenprobe else 0.0
	var h2 := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m2 := _kampf([h2], ["wolf", "wolf", "wolf"], ecke(), 7, ecke_blicke())
	m2.gk.zug_beginnen(h2)
	var r2: Dictionary = m2.gk.rechnung(h2, {"tun": Kerbe.WARTEN, "hin": ECKE_HELD + Vector2.from_angle(-PI / 4.0) * 4.0})
	D["stoss_weit_m"] = alt
	ok("Befreien ohne Platz", bool(r2["kein_weg"]) and not bool(r2["reicht"]) and not bool(r2.get("durchbruch", false)),
		"Tipp hinter die Wölfe ohne Platz zum Beiseitestoßen: kein Weg %s, reicht %s" % [r2["kein_weg"], r2["reicht"]])


## Befreien: der Held in der Ecke tippt auf einen Platz hinter den Wölfen (4 m schräg vor ihm); der Weg geht nur durch sie
func _befreien() -> void:
	var hin := ECKE_HELD + Vector2.from_angle(-PI / 4.0) * 4.0
	var faelle := 40
	var gleich := 0
	var da_n := 0
	var einmal_n := 0
	var vorschau_gut := 0
	var kosten_gut := 0
	for i in faelle:
		var h := _figur("hero", Vector2i(Mars.FRONT, 0))
		var m := _kampf([h], ["wolf", "wolf", "wolf"], ecke(), 500 + i, ecke_blicke())
		m.gk.zug_beginnen(h)
		var plan := {"tun": Kerbe.WARTEN, "hin": hin}
		var r: Dictionary = m.gk.rechnung(h, plan)
		var bv: Dictionary = m.befreien_vorschau(h, hin)
		# Nachsetzen wie bei der Flucht: schnelle Nahe ohne die Sperrer (die schlagen vorher frei)
		var nach_soll: Array = m.gk.gegner().filter(func(g: RefCounted) -> bool: return g.standing() and m.gk.ab(g, h) == Kerbe.NAH and String(g.gl.get("tempo", "")) == "schnell" \
				and not g.id in bv["sperrer"]).map(func(g: RefCounted) -> String: return g.id)
		if bool(r.get("durchbruch", false)) and not bool(r["kein_weg"]) and int(r["chance"]) == int(bv["chance"]) and int(r["chance"]) > 0 \
				and r["sperrer"] == bv["sperrer"] and not (bv["sperrer"] as Array).is_empty() and r["nachsetzen"] == nach_soll:
			vorschau_gut += 1
		var k0 := int(h.gl.kerben)
		# vor dem Durchbruch können schnelle Nahe nachsetzen (Würfel); entschieden hat der Wurf des Durchbruchs gegen die Chance der Vorschau
		m.dice = Wuerfel.new(900 + i)
		m.letzter_durchbruch = {}
		m._take_log()
		m.gk.held_zug(h, plan)
		var ld: Dictionary = m.letzter_durchbruch
		var soll: bool = not ld.is_empty() and int(ld["chance"]) == int(r["chance"]) and int(ld["wurf"]) < int(r["chance"]) + (50 if gegenprobe else 0)
		var log := m._take_log()
		var da: bool = Arena.punkt(m, h).distance_to(hin) < EPS
		if da == soll and m.outcome == "ONGOING" and h.standing():
			gleich += 1
		if da:
			da_n += 1
		var je := true
		for id: String in bv["sperrer"]:
			var n := log.filter(func(ev: Dictionary) -> bool: return ev.get("actor") == id and ev.get("target") == h.id and ev.get("roll") != null).size()
			je = je and n == (0 if gegenprobe else 1)
		if je:
			einmal_n += 1
		if k0 - int(h.gl.bereit) == int(r["weg_kerben"]) + int(r["loesen"]) and int(r["weg_kerben"]) + int(r["loesen"]) > 0:     # der Rest wartet in der Haltung
			kosten_gut += 1
	ok("Befreien Vorschau", vorschau_gut == faelle, "in %d von %d Fällen zeigt die Vorschau Durchbruch mit der Chance des Plans" % [vorschau_gut, faelle])
	ok("Befreien wie gewürfelt", gleich == faelle and da_n > 0 and da_n < faelle, "%d von %d wie die Chance, %d Mal am Platz, immer noch im Kampf" % [gleich, faelle, da_n])
	ok("Befreien je Sperrer einmal", einmal_n == faelle and kosten_gut == faelle, "jeder Sperrer schlug in %d von %d Fällen genau einmal; Kerben wie Gehen in %d Fällen" % [einmal_n, faelle, kosten_gut])


## Befreien mit Angriff: Platz hinter den Wölfen und Hieb auf einen Sperrer; was die Vorschau als erreichbar zeigt, wird nach dem
## Durchbruch ohne Heranrücken geschlagen (die Vorschau rechnet vom beiseitegedrückten Platz aus)
func _befreien_angriff() -> void:
	var hin := ECKE_HELD + Vector2.from_angle(-PI / 4.0) * 4.0
	var gleich := 0
	var da_n := 0
	var faelle := 20
	for i in faelle:
		var h := _figur("hero", Vector2i(Mars.FRONT, 0))
		var m := _kampf([h], ["wolf", "wolf", "wolf"], ecke(), 700 + i, ecke_blicke())
		m.gk.zug_beginnen(h)
		h.gl.kerben = 6     # zur Probe genug Kerben für Lösen, Weg und Hieb
		while (h.gl.marken as Array).size() < 6:
			h.gl.marken.append(Kerbe.M_FREI)
		var bv: Dictionary = m.befreien_vorschau(h, hin)
		var r0: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WARTEN, "hin": hin})
		var sp: Array = (r0["ziele"] as Array).filter(func(id: String) -> bool: return id in bv["sperrer"])
		var ziel := String(sp[0]) if not sp.is_empty() else String((bv["sperrer"] as Array)[0])
		var plan := {"tun": Kerbe.WAFFE, "hin": hin, "ziel": ziel}
		var r: Dictionary = m.gk.rechnung(h, plan)
		var zeigt: bool = ziel in r["ziele"]
		m.dice = Wuerfel.new(950 + i)
		m._take_log()
		m.gk.held_zug(h, plan)
		var log := m._take_log()
		var da: bool = Arena.punkt(m, h).distance_to(hin) < EPS
		var schlug := log.any(func(ev: Dictionary) -> bool: return ev.get("actor") == h.id and ev.get("target") == ziel and ev.get("roll") != null)
		if da:
			da_n += 1
			if schlug == (zeigt != gegenprobe) and Arena.punkt(m, h).distance_to(hin) < EPS:
				gleich += 1
	ok("Befreien mit Angriff", da_n > 0 and gleich == da_n, "%d Mal am Platz; Hieb wie die Vorschau zeigt in %d Fällen, ohne Heranrücken" % [da_n, gleich])


## Build 329 (Chef 15.12., 10:09 „ich kann da nicht hinter die Wölfe klicken, dass ich da irgendwie einen Durchbruch kriegen kann“):
## nicht eingekreist, drei Wölfe auf einer Seite; die Wegsuche fand einen Umweg, auf dem er keinen Schritt weit kam, und es geschah nichts.
## Hinter den Wölfen bietet die Vorschau jetzt den Durchbruch mit Chance; zur freien Seite geht er wie immer
func _befreien_offen() -> void:
	var held := Vector2(-2.0, 0.0)
	var lage := {"hero": held}
	var bl := {}
	var w := {"g0": -PI / 4.0, "g1": 0.0, "g2": PI / 4.0}
	for id: String in w:
		lage[id] = held + Vector2.from_angle(w[id]) * 1.95
		bl[id] = float(w[id]) + PI
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["wolf", "wolf", "wolf"], lage, 7, bl)
	m.gk.zug_beginnen(h)
	var hinter := held + Vector2(4.5, 0.0)
	var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WARTEN, "hin": hinter})
	var frei_seite := held + Vector2(-2.5, 0.0)
	var r2: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WARTEN, "hin": frei_seite})
	var p2: PackedVector2Array = r2.get("pfad", PackedVector2Array())
	ok("Befreien nicht eingekreist", bool(r.get("durchbruch", false)) and bool(r["reicht"]) and int(r.get("chance", 0)) > 0 and not (r.get("sperrer", []) as Array).is_empty() \
			and not bool(r2.get("durchbruch", false)) and p2.size() > 0 and p2[p2.size() - 1].distance_to(frei_seite) < 0.01,
		"hinter den Wölfen: Durchbruch %s, Chance %s, Sperrer %s, bestätigbar %s; zur freien Seite ohne Durchbruch bis ans Ziel %s" % [r.get("durchbruch", false),
		r.get("chance", 0), r.get("sperrer", []), r["reicht"], p2.size() > 0 and p2[p2.size() - 1].distance_to(frei_seite) < 0.01])
