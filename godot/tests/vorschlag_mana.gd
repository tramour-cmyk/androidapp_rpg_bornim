# Vorschlag wählt den Angriffszauber nach dem Mana (Chef 25.12. über Bello: „zu den Fragen 6 und 7 bitte so machen“; Abgleich
# ergebnisse/faktoren/abgleich-930.md): Der Zauberlehrling folgte dem Vorschlag, schoss nur Funkenpfeile, stand gegen Grak ohne Mana
# da und schlug mit Stumpfe Waffen 0. Jetzt: reicht das Mana mit dem vorgeschlagenen Zauber nach der erwarteten Wirkung nicht für
# das Leben aller stehenden Gegner, nennt der Vorschlag den Angriffszauber mit der höchsten erwarteten Wirkung je Mana.
#  1. Mana reicht nicht (Grak mit vollem Leben): Arkanpfeil statt Funkenpfeil; die Wirkung je Mana ist beim Arkanpfeil höher.
#  2. Mana reicht (Grak fast besiegt): der Vorschlag bleibt der Funkenpfeil.
#  3. Nur Funkenpfeil gelernt: bleibt Funkenpfeil. Ohne Zauber: bleibt die Waffe.
#  5. Ein Plan, der vertieft (Politik „N“), bleibt beim Funkenpfeil: nur er lässt sich vertiefen (gemessen: mit Arkanpfeil 84 -> 70 %).
#  4. Gegen Wölfe bei vollem Leben kein Feuer (705a B), auch wenn das Mana knapp ist.
# Gegenproben: VORSCHLAG_MANA_GEGENPROBE=1 stellt die Wahl nach dem Mana ab (kerbe.gd vorschlag_mana), =2 lässt sie auch im
# vertieften Plan wechseln (vorschlag_mana_unvertieft); der Test muss beide Male rot sein.
# Run: godot --headless --path godot -s res://tests/vorschlag_mana.gd   (Exit 0 = alles gut)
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
	Kerbe.vorschlag_mana = OS.get_environment("VORSCHLAG_MANA_GEGENPROBE") != "1"
	Kerbe.vorschlag_mana_unvertieft = OS.get_environment("VORSCHLAG_MANA_GEGENPROBE") != "2"
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	_knapp()
	_reicht()
	_ohne_wahl()
	_woelfe()
	_vertieft()
	print("VORSCHLAGMANA %d gut, %d falsch" % [gut, fehler])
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
		"fert": {"Einhänder": 10, "Ausweichen": 10, "Evokation": 20}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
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


const BEIDE := ["Z_FUNKEN", "Z_ARKAN"]
const MANA := 36       # Zauberlehrling nach dem Bannschild (Mana 40, Bannschild 4)


func _kosten(c: String) -> int:
	return int(Brs.lade()["zauber"][Mars.ZAUBER[c]]["kosten"])


## 1. Mana reicht nicht für Graks Leben: Arkanpfeil
func _knapp() -> void:
	var s := _stand(["hobgoblin_captain"], FREI, BEIDE, MANA)
	var m: Mars = s[0]
	var h: Mars.Fighter = s[1]
	var g: Mars.Fighter = m.by_id("g0")
	var ef: float = m._erwartet_zauber(h, g, "Z_FUNKEN")
	var ea: float = m._erwartet_zauber(h, g, "Z_ARKAN")
	ok("Lage knapp", float(MANA / _kosten("Z_FUNKEN")) * ef < float(g.hp) and ea / _kosten("Z_ARKAN") > ef / _kosten("Z_FUNKEN"),
		"Funkenpfeil %.1f je Schuss, %d Schüsse, Grak %d Leben; je Mana Funkenpfeil %.2f, Arkanpfeil %.2f" % [ef, MANA / _kosten("Z_FUNKEN"), g.hp, ef / _kosten("Z_FUNKEN"), ea / _kosten("Z_ARKAN")])
	ok("alter Vorschlag", String(m.gk.vorschlag_roh(h)["tun"]) == "Z_FUNKEN", _text(m.gk.vorschlag_roh(h)))
	var p: Dictionary = m.gk.vorschlag(h)
	ok("Mana knapp", String(p["tun"]) == "Z_ARKAN" and String(p["ziel"]) == "g0", _text(p))
	var alt: Dictionary = m.gk.vorschlag_roh(h)
	alt["tun"] = p["tun"]
	ok("sonst gleich", p == alt, "Ziel, Lösen, Vertiefen, Haltung wie der alte Vorschlag")


## 2. Mana reicht: der Vorschlag bleibt
func _reicht() -> void:
	var s := _stand(["hobgoblin_captain"], FREI, BEIDE, MANA)
	var m: Mars = s[0]
	var h: Mars.Fighter = s[1]
	var g: Mars.Fighter = m.by_id("g0")
	g.hp = int(m._erwartet_zauber(h, g, "Z_FUNKEN"))     # ein Schuss genügt nach der Erwartung
	var p: Dictionary = m.gk.vorschlag(h)
	ok("Mana reicht", p == m.gk.vorschlag_roh(h) and String(p["tun"]) == "Z_FUNKEN", "%s, Grak %d Leben" % [_text(p), g.hp])


## 3. keine Wahl: nur Funkenpfeil, oder gar kein Zauber
func _ohne_wahl() -> void:
	var s := _stand(["hobgoblin_captain"], FREI, ["Z_FUNKEN"], MANA)
	var p: Dictionary = (s[0] as Mars).gk.vorschlag(s[1])
	ok("nur Funkenpfeil", p == (s[0] as Mars).gk.vorschlag_roh(s[1]) and String(p["tun"]) == "Z_FUNKEN", _text(p))
	s = _stand(["hobgoblin_captain"], FREI, [], 0)
	p = (s[0] as Mars).gk.vorschlag(s[1])
	ok("ohne Zauber", p == (s[0] as Mars).gk.vorschlag_roh(s[1]) and String(p["tun"]) == Kerbe.WAFFE, _text(p))


## 4. Wölfe, Held bei vollem Leben: kein Feuer, auch bei knappem Mana
func _woelfe() -> void:
	var s := _stand(["wolf"], FREI, BEIDE, MANA)
	var m: Mars = s[0]
	var p: Dictionary = m.gk.vorschlag(s[1])
	ok("Wölfe ohne Feuer", not m._feuer(String(p["tun"])), _text(p))


## 5. Der Plan vertieft: knappes Mana wie in 1., aber der Funkenpfeil bleibt
func _vertieft() -> void:
	var s := _stand(["hobgoblin_captain"], FREI, BEIDE, MANA)
	var m: Mars = s[0]
	var p: Dictionary = m.gk.vorschlag(s[1], "N")
	ok("vertieft bleibt", p == m.gk.vorschlag_roh(s[1], "N") and String(p["tun"]) == "Z_FUNKEN" and int(p["vertiefen"]) > 0, "%s, vertiefen %d" % [_text(p), int(p["vertiefen"])])
