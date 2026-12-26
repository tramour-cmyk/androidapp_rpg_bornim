# Vorschlag mit Wirkung (Bello 25.12.; Bericht ergebnisse/grimmzahn-festgefahren): Der Vorschlag des Spiels (kerbe.gd vorschlag,
# ihn spielt der Autopilot) hieß am Rand zwischen Grimmzahns Wölfen jede Runde „Waffe auf Grimmzahn“ und bewirkte nichts, 60 Runden
# lang. Jetzt fragt er die eigene Rechnung: bewirkt der Zug nichts (kein Schritt beim Heranrücken oder Trefferchance 0), weicht er
# aus: wirksamer Zauber, Platz mit Trefferchance über 0, Durchbruch. Sonst bleibt er, wie er war.
#  1. Lage 1 (gemessen): ohne Zauber nennt er den Durchbruch; mit Gleißstrahl und Zauberkraft den Gleißstrahl; gegen Wölfe bei
#     vollem Leben kein Feuer (705a B).
#  2. Lage 2 (gemessen) mit der Deckung zur Form: der Schlag trifft, der Vorschlag bleibt der alte.
#  3. Lage 2 mit voller Deckung (alte Rechnung der Deckung, nur hier im Test gestellt): er nennt einen Platz, von dem der Schlag trifft.
#  4. Freies Feld: der Vorschlag bleibt der alte.
# Gegenprobe: VORSCHLAG_WIRKUNG_GEGENPROBE=1 stellt den Blick auf die Wirkung ab (kerbe.gd vorschlag_wirkung), der Test muss rot sein.
# Run: godot --headless --path godot -s res://tests/vorschlag_wirkung.gd   (Exit 0 = alles gut)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const ORT_FALL := "wald:lichtung"
const WAFFE := "quarterstaff"     # der gemessene Held trug den Stab (Form held:WIZARD:quarterstaff)
# gemessene Lage 1 (laeufe/lage-301.log) und Lage 2 (laeufe/zwei-311.log, Runde 13): Punkt, Blick in Grad
const LAGE1 := {"hero": [Vector2(-6.649435, -2.387373), 68.0], "g0": [Vector2(-2.855383, -3.029992), 170.0],
	"g1": [Vector2(-5.85169, -0.659765), -115.0], "g2": [Vector2(-5.297379, -3.564814), 139.0]}
const WACHE := ["g1", "g2"]     # Grimmzahns Wölfe sind seine Leibwache
const LAGE2 := {"hero": [Vector2(-6.078751, -1.982008), -18.0], "g0": [Vector2(-3.95, -0.10), 187.0]}
const FREI := {"hero": [Vector2(-2.0, 1.5), 0.0], "g0": [Vector2(2.0, 1.5), 180.0]}

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0


func _initialize() -> void:
	Kerbe.vorschlag_wirkung = OS.get_environment("VORSCHLAG_WIRKUNG_GEGENPROBE") != "1"
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	_lage1()
	_lage2()
	_frei()
	print("VORSCHLAGWIRKUNG %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [was, wie])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, wie])


## [waffe]: Kennung der Waffe; sie bestimmt die Form der Figur in der Ebene (arena.gd modell)
func _figur(id: String, platz: Vector2i, waffe := WAFFE) -> Mars.Fighter:
	var W := Brs.lade()
	var k := {"stufe": 2, "werte": {"kraft": 6, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4},
		"fert": {"Einhänder": 10, "Ausweichen": 10}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": "Einhänder", "art": W.waffen["Einhänder"].art}, "leben": 500, "mana": 40, "volk": "Mensch"}
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": waffe, "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": false, "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = 2
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = k
	return Mars.hero_fighter(id, "PARTY", platz, sheet, 500, null, skills)


## Kampf am Ort mit Kerben; [lage] Kennung → [Punkt, Blick in Grad]
func _kampf(h: Mars.Fighter, ids: Array, lage: Dictionary, ort: String) -> Mars:
	var foes := []
	for i in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), mo, 999))
	var m := Mars.new([h], foes, tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	m.kampfort = ort
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = func(_t, _i) -> String: return Mars.NONE
	m.gk._einrichten()
	m.gk.runde = 1
	var e: Ebene = m._ebene()
	for id: String in lage:
		m.arena_punkte[id] = lage[id][0]
		e.blicke[id] = deg_to_rad(float(lage[id][1]))
	for f: Variant in e.figuren:     # _sync nimmt den Blick der stehenden Figur, nicht den der Liste
		if lage.has(f.id):
			f.blick = deg_to_rad(float(lage[f.id][1]))
	return m


## Held am Zug in [lage] mit den Zaubern [zauber] und der Zauberkraft [sp]; [wache]: Kennungen der Leibwache (nicht angreifbar, brs.gd)
func _stand(ids: Array, lage: Dictionary, zauber: Array, sp: int, wache := []) -> Array:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf(h, ids, lage, ORT_FALL)
	for g: Variant in m.all:
		if g.id in wache:
			g.b.angreifbar = false
	h.zauber = zauber
	h.max_sp = maxi(h.max_sp, sp)
	h.sp = sp
	m.gk.zug_beginnen(h)
	m._ebene()._sync()
	return [m, h]


static func _text(p: Dictionary) -> String:
	return "%s auf %s%s" % [p.get("tun", ""), p.get("ziel", "-"), (" über %s" % p["hin"]) if p.has("hin") else ""]


## 1. Lage 1: am Rand zwischen den Wölfen
func _lage1() -> void:
	var ids := ["dire_wolf", "wolf", "wolf"]
	var s := _stand(ids, LAGE1, [], 0, WACHE)
	var m: Mars = s[0]
	var h: Mars.Fighter = s[1]
	var roh: Dictionary = m.gk.vorschlag_roh(h)
	var v: Dictionary = m.gk.vorschlag(h)
	var r: Dictionary = m.gk.rechnung(h, v)
	ok("Lage 1 alt wirkungslos", m.gk.wirkungslos(h, roh), "der alte Vorschlag „%s“ bewirkt nichts" % _text(roh))
	ok("Lage 1 ohne Zauber", bool(r.get("durchbruch", false)) and int(r.get("chance", 0)) > 0 and not m.gk.wirkungslos(h, v),
		"Vorschlag „%s“: Durchbruch %s, Chance %s %%" % [_text(v), r.get("durchbruch", false), r.get("chance", 0)])
	s = _stand(ids, LAGE1, ["Z_GLEISS"], 20, WACHE)
	m = s[0]
	h = s[1]
	roh = m.gk.vorschlag_roh(h)
	v = m.gk.vorschlag(h)
	ok("Lage 1 mit Gleißstrahl", String(v.get("tun", "")) == "Z_GLEISS" and int(m.gk.rechnung(h, v)["tun"]) > 0 and not m.gk.wirkungslos(h, v),
		"alt „%s“, Vorschlag „%s“" % [_text(roh), _text(v)])
	ok("Gleißstrahl aus den Daten", m.gk.fernzauber("Z_GLEISS") and m.gk.fernzauber("Z_FUNKEN") and m.gk.fernzauber("Z_ARKAN")
		and not m.gk.fernzauber("Z_WUND") and not m.gk.fernzauber("Z_BANN") and not m.gk.fernzauber("Z_GLUT"),
		"Fernzauber sind die Zauber mit Schaden auf einen Gegner; Wundsegen, Bannschild und der Reihenzauber Glutkugel nicht")
	s = _stand(ids, LAGE1, ["Z_FUNKEN"], 20, WACHE)
	m = s[0]
	h = s[1]
	v = m.gk.vorschlag(h)
	r = m.gk.rechnung(h, v)
	ok("Lage 1 kein Feuer gegen Wölfe", String(v.get("tun", "")) != "Z_FUNKEN" and bool(r.get("durchbruch", false)),
		"bei vollem Leben nur mit Funkenpfeil: Vorschlag „%s“ (705a B bleibt)" % _text(v))


## 2. und 3. Lage 2: Grimmzahn nah, der Stamm auf der Linie Punkt zu Punkt
func _lage2() -> void:
	var s := _stand(["dire_wolf"], LAGE2, [], 0)
	var m: Mars = s[0]
	var h: Mars.Fighter = s[1]
	var roh: Dictionary = m.gk.vorschlag_roh(h)
	var v: Dictionary = m.gk.vorschlag(h)
	var r: Dictionary = m.gk.rechnung(h, v)
	ok("Lage 2 wirksam und unverändert", v == roh and r.has("treffer") and int(r["treffer"]["chance"]) > 0,
		"Vorschlag „%s“ wie alt, Trefferchance %s %%" % [_text(v), (r.get("treffer", {}) as Dictionary).get("chance", "-")])
	var an: bool = Ebene.deckung_zur_form
	Ebene.deckung_zur_form = false     # volle Deckung im Nahkampf stellen: die alte Rechnung der Deckung, nur für diesen Fall
	s = _stand(["dire_wolf"], LAGE2, [], 0)
	m = s[0]
	h = s[1]
	roh = m.gk.vorschlag_roh(h)
	var r0: Dictionary = m.gk.rechnung(h, roh)
	v = m.gk.vorschlag(h)
	r = m.gk.rechnung(h, v)
	ok("volle Deckung: Platz", int(r0["treffer"]["chance"]) == 0 and v.has("hin") and r.has("treffer") and int(r["treffer"]["chance"]) > 0
		and not bool(r.get("durchbruch", false)) and bool(r["reicht"]),
		"alt „%s“ mit %s %%, Vorschlag „%s“ mit %s %%, %s Felder" % [_text(roh), r0["treffer"]["chance"], _text(v),
		(r.get("treffer", {}) as Dictionary).get("chance", "-"), r["felder"]])
	# 5. (Gemini 25.12., Hinweise a und b): der Zauber ohne eigene Trefferrechnung (Arkanpfeil statt Feuer gegen den Wolf, 705a B) bei
	# voller Deckung: auch er bekommt einen Platz, und die Deckung zählt von dort, wo der Held nach dem Weg steht
	s = _stand(["wolf"], LAGE2, ["Z_FUNKEN", "Z_ARKAN"], 20)
	m = s[0]
	h = s[1]
	roh = m.gk.vorschlag_roh(h)
	v = m.gk.vorschlag(h)
	r = m.gk.rechnung(h, v)
	ok("volle Deckung: Platz für den Arkanpfeil", String(roh.get("tun", "")) == "Z_ARKAN" and m.gk.wirkungslos(h, roh)
		and String(v.get("tun", "")) == "Z_ARKAN" and v.has("hin") and int(r["tun"]) > 0 and bool(r["reicht"]) and not m.gk.wirkungslos(h, v),
		"alt „%s“ (wirkungslos %s), Vorschlag „%s“ (wirkungslos %s), %s Felder" % [_text(roh), m.gk.wirkungslos(h, roh), _text(v),
		m.gk.wirkungslos(h, v), r.get("felder", "-")])
	Ebene.deckung_zur_form = an


## 4. freies Feld: nichts ändert sich
func _frei() -> void:
	for z: Array in [[[], 0], [["Z_FUNKEN"], 20], [["Z_GLEISS"], 20]]:
		var s := _stand(["goblin"], FREI, z[0], z[1])
		var m: Mars = s[0]
		var h: Mars.Fighter = s[1]
		var roh: Dictionary = m.gk.vorschlag_roh(h)
		var v: Dictionary = m.gk.vorschlag(h)
		ok("freies Feld unverändert", v == roh and not m.gk.wirkungslos(h, roh), "Zauber %s: Vorschlag „%s“ wie alt" % [z[0], _text(v)])
