# Tiere mit Reichweite 0,0 (Riesenratte, Riesenfledermaus, Riesen-Hundertfüßer, Riesenegel, Wildschwein; Kontrolle Riesenspinne):
# Ursache (messung_tiere_rw0, 30.12.): kerbe.gd _schaut_an und _sucht_herum waren fest auf "Riesenspinne" gebunden.
# Da werte.json reichweite_je_figur = 0.0 für alle 6 Tiere führt, traf ebene.gd trifft() nur gegen den alten Laufblick t.blick
# (1/72 Richtungen beim Wachsoldaten), während platz_finden() beide Kapseln (kt und kg) freihielt.
#
# Prüft:
#  1. 72 Richtungen rund um den Wachsoldaten (alter Laufblick 0°/90°/180°/270°) nach _schaut_an: 72/72 nah für alle 5 Tiere + Spinne.
#  2. Echte Headless-Kämpfe (14 Runden) für alle 5 Einzeltiere inkl. früherer 0-Biss-Saaten: kein Stehen/Stoppen wegen altem Laufblick,
#     sowie Bisse > 0 (für Wildschwein wird zusätzlich min_gap_kg protokolliert).
#  3. Rudel RATS und BATS (Start + zufällige Startplätze): kein Blick-Hänger (0 Runden blick_hang bei freier Drehung).
#  5. K1-132 (Chef 01.01., 16:27: kein Gegner bleibt stehen, obwohl ein Weg frei ist): Wolfsrudel und Grimmzahn mit zwei Wölfen an jedem
#     Höhlenort, offen und im Hinterhalt; der Held wartet auf seinem Startplatz. Jeder kommt heran und beißt, keiner steht vier Runden untätig.
#  4. Kontrolle Riesenspinne: läuft weiterhin sauber durch _schaut_an/_sucht_herum (Detailbeleg bleibt tests/spinne_biss.gd).
#
# Aufruf: godot --headless --path godot -s res://tests/tiere_biss.gd   (Exit 0 = alles gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")

const LEBEN := 5000
const RUNDEN := 14

const TIERE_72 := [
	["Ratte", "RATTE"],
	["Wildschwein", "BOARS"],
	["Hundertfuesser", "CENTIPEDES"],
	["Egel", "LEECHES"],
	["Fledermaus", "FLEDERMAUS"],
	["Riesenspinne", "SPINNE"],
]

# [Label, aufruf_foe, [[ort, keim_von, keim_bis], ...], ist_gruppe, start_zufall]
const KAEMPFE := [
	["Ratte", "RATTE", [["wald:lichtung", 0, 12], ["hoehle:halle", 0, 8], ["hoehle:lager", 0, 8]], false, true],
	["Hundertfuesser", "CENTIPEDES", [["wald:lichtung", 0, 12], ["hoehle:halle", 0, 8], ["hoehle:lager", 0, 8]], false, true],
	["Egel", "LEECHES", [["wald:lichtung", 20, 32], ["hoehle:halle", 0, 8]], false, true],
	["Fledermaus", "FLEDERMAUS", [["wald:lichtung", 0, 12], ["hoehle:halle", 0, 8], ["hoehle:lager", 0, 8]], false, true],
	["Wildschwein", "BOARS", [["wald:lichtung", 0, 6], ["wald:lichtung", 27, 29], ["hoehle:halle", 0, 4]], false, true],
	["RATS_start", "RATS", [["wald:lichtung", 0, 5], ["hoehle:eingang", 0, 5], ["hoehle:lager", 0, 5]], true, false],
	["RATS_zufall", "RATS", [["wald:lichtung", 0, 5], ["wald:felsen", 0, 5], ["hoehle:lager", 0, 5]], true, true],
	["BATS_start", "BATS", [["wald:lichtung", 0, 5], ["hoehle:eingang", 0, 5], ["hoehle:lager", 0, 5]], true, false],
	["BATS_zufall", "BATS", [["wald:lichtung", 0, 5], ["wald:felsen", 0, 5], ["hoehle:lager", 0, 5]], true, true],
]

var tab: Dictionary = {}
var skills: Dictionary = {}
var monsters: Dictionary = {}
var gut := 0
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
	else:
		fehler += 1
	print("%s %s: %s" % ["gut" if bed else "FALSCH", was, wie])


static func _ring_none(_t: Variant, _i: Variant) -> String:
	return Mars.NONE


func _baue(foe_key: String, keim: int, ort := "wald:lichtung", eroeffnung := "NORMAL") -> Mars:
	Kerbe.spinne_biss = true
	var dice := Wuerfel.new(keim)
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	var hb: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
	var gruppe := [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hb, LEBEN, hb.second, skills)]
	Mars.test_kerbe = true
	var m := Mars.new(gruppe, Aufruf.gegner(foe_key, monsters, dice), tab, dice, Wuerfel.new(keim + 999), 0, false, eroeffnung)
	m.kerbe = true
	m.kampfort = ort
	m.arena_an = true
	m.start(_ring_none)
	gruppe[0].max_hp = LEBEN
	gruppe[0].hp = LEBEN
	return m


func _platz(m: Mars, keim: int) -> Vector2:
	var e: RefCounted = m._ebene()
	e._sync()
	var f: Variant = e.finde("hero")
	var kasten := Rect2(e.rand[0], Vector2.ZERO)
	for q: Vector2 in e.rand:
		kasten = kasten.expand(q)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + keim
	for i in 400:
		var q := kasten.position + Vector2(rng.randf() * kasten.size.x, rng.randf() * kasten.size.y)
		if e.stellung_frei(f, q, f.blick) and e._angebunden(f, q):
			return q
	return f.p


func _tiere_alle(m: Mars) -> Array:
	return m.all.filter(func(x: Mars.Fighter) -> bool: return x.side == "FOES")


func _pruefe_72() -> void:
	for spec: Array in TIERE_72:
		var lbl: String = spec[0]
		var fk: String = spec[1]
		var m := _baue(fk, 1001, "wald:lichtung")
		var gf: Mars.Fighter = _tiere_alle(m)[0]
		var hf: Mars.Fighter = m.by_id("hero")
		var e: RefCounted = m._ebene()
		m.punkte_setzen({"hero": Vector2(0.0, 0.0), gf.id: Vector2(3.0, 0.0)})
		e._sync()
		var t: Variant = e.finde("hero")
		if not e.stellung_frei(t, Vector2(0.0, 0.0), 0.0):
			m.punkte_setzen({"hero": _platz(m, 1)})
			e._sync()
			t = e.finde("hero")
		var f: Variant = e.finde(gf.id)
		var a: Dictionary = e.bester(f)
		var zentrum: Vector2 = t.p
		var min_nah := 72
		var details := PackedStringArray()
		for fix_deg: float in [0.0, 90.0, 180.0, 270.0]:
			var nah_ok := 0
			for g_deg in range(0, 360, 5):
				var d := Vector2.from_angle(deg_to_rad(float(g_deg)))
				e._sync()
				f = e.finde(gf.id)
				t = e.finde("hero")
				t.blick = deg_to_rad(fix_deg)
				e.blicke["hero"] = t.blick
				f.p = zentrum + d * 3.0
				f.blick = (-d).angle()
				e.blicke[gf.id] = f.blick
				var lo := 0.0
				var hi := 8.0
				var kt: Array = e.kapsel(t)
				var kg: Array = e.kapsel_gezeigt(t)
				for j in 16:
					var mi := 0.5 * (lo + hi)
					var km: Array = e.kapsel_bei(f, zentrum + d * mi, (-d).angle())
					if minf(Arena.kapsel_abstand(km, kt), Arena.kapsel_abstand(km, kg)) < 0.0:
						lo = mi
					else:
						hi = mi
				var hinein: float = e._hinein(f, t, a, d, hi)
				var p_ang: Vector2 = zentrum + d * (hi + hinein)
				f.p = p_ang
				f.blick = (-d).angle()
				e.blicke[gf.id] = f.blick
				m.punkte_setzen({gf.id: p_ang, "hero": zentrum})
				m.gk._schaut_an(hf, gf)
				if e.nah(gf, hf, p_ang, zentrum):
					nah_ok += 1
			min_nah = mini(min_nah, nah_ok)
			details.append("%d°:%d/72" % [int(fix_deg), nah_ok])
		ok("72 Richtungen %s" % lbl, min_nah == 72, " ".join(details))


func _blick_hang(m: Mars, g: Mars.Fighter, ziel: Mars.Fighter, bew: float, dist_nach: float) -> Dictionary:
	var e: RefCounted = m._ebene()
	e._sync()
	var f: Variant = e.finde(g.id)
	var t: Variant = e.finde(ziel.id)
	if f == null or t == null:
		return {"hang": false, "gap_kg": 0.0}
	var gap_kg := Arena.kapsel_abstand(e.kapsel(f), e.kapsel_gezeigt(t))
	var ap: float = e._angriffsplatz_in(f, t, false)
	var nah_akt: bool = e.nah(g, ziel)
	if nah_akt or dist_nach > ap + 0.25 or bool(g.gl.get("abgebrochen", false)):
		return {"hang": false, "gap_kg": gap_kg}
	e._sync()
	f = e.finde(g.id)
	t = e.finde(ziel.id)
	var alt_tb: float = t.blick
	var bild_b: float = e._bild_blick(t)
	t.blick = bild_b
	e.blicke[ziel.id] = bild_b
	var nah_zug: bool = e.nah(g, ziel)
	e._sync()
	f = e.finde(g.id)
	t = e.finde(ziel.id)
	var dreh_frei: bool = e.frei_fuer(t, e.kapsel_bei(t, t.p, bild_b), [f]) and e.im_rand(e.kapsel_bei(t, t.p, bild_b))
	t.blick = alt_tb
	e.blicke[ziel.id] = alt_tb
	return {"hang": (not nah_akt and nah_zug and dreh_frei), "steht": bew <= 0.05, "gap_kg": gap_kg}


func _pruefe_kaempfe() -> void:
	var warten := ["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}]
	for spec: Array in KAEMPFE:
		var lbl: String = spec[0]
		var fk: String = spec[1]
		var bloecke: Array = spec[2]
		var ist_gruppe: bool = spec[3]
		var zufall: bool = spec[4]
		var kaempfe := 0
		var blick_haenger_kaempfe := 0
		var blick_haenger_runden := 0
		var ohne_biss := 0
		var bisse_sum := 0
		var min_gap_kg := INF
		var beispiele := PackedStringArray()
		var nur_ein_beisser := 0
		for b: Array in bloecke:
			var ort: String = b[0]
			for idx in range(int(b[1]), int(b[2])):
				var keim := 1000 + idx
				var m := _baue(fk, keim, ort)
				if zufall:
					m.punkte_setzen({"hero": _platz(m, idx)})
					m.gk.planen()
				var tiere := _tiere_alle(m)
				var k_bisse := 0
				var k_hang := false
				var beisser := {}
				for r in RUNDEN:
					if m.outcome != "ONGOING":
						break
					var vor_pos := {}
					var vor_plan := {}
					for g: Mars.Fighter in tiere:
						vor_pos[g.id] = Arena.punkt(m, g)
						vor_plan[g.id] = str(g.gl.plan.get("art", ""))
					var evs: Array = m.act(warten, _ring_none)
					for g: Mars.Fighter in tiere:
						if not g.standing() or m.outcome != "ONGOING":
							continue
						var e_now: RefCounted = m._ebene()
						e_now._sync()
						var fn: Variant = e_now.finde(g.id)
						var tn: Variant = e_now.finde("hero")
						if fn != null and tn != null:
							min_gap_kg = minf(min_gap_kg, Arena.kapsel_abstand(e_now.kapsel(fn), e_now.kapsel_gezeigt(tn)))
						var nach_p: Vector2 = Arena.punkt(m, g)
						var g_bew: float = (vor_pos[g.id] as Vector2).distance_to(nach_p)
						var hat_wurf := evs.any(func(ev: Dictionary) -> bool:
							return str(ev.get("actor", "")) == g.id and ev.get("roll", null) != null
						)
						if hat_wurf and vor_plan[g.id] != "netz":
							k_bisse += 1
							bisse_sum += 1
							beisser[g.id] = true
						elif not hat_wurf:
							var hf: Mars.Fighter = m.by_id("hero")
							var dist_nach: float = nach_p.distance_to(Arena.punkt(m, hf))
							var bh := _blick_hang(m, g, hf, g_bew, dist_nach)
							if bool(bh["hang"]):
								k_hang = true
								blick_haenger_runden += 1
				kaempfe += 1
				if k_hang:
					blick_haenger_kaempfe += 1
					if beispiele.size() < 4:
						beispiele.append("%s:%d" % [ort, keim])
				if k_bisse == 0:
					ohne_biss += 1
					if beispiele.size() < 4:
						beispiele.append("%s:%d(0B)" % [ort, keim])
				if ist_gruppe and beisser.size() <= 1:
					nur_ein_beisser += 1
		var bed := blick_haenger_kaempfe == 0 and (ohne_biss == 0 if lbl != "Wildschwein" else min_gap_kg >= -Arena.GLEICH)
		var info := "%d Kämpfe, %d Bisse, %d ohne Biss, %d Blick-Hänger (%d Runden)" % [
			kaempfe, bisse_sum, ohne_biss, blick_haenger_kaempfe, blick_haenger_runden
		]
		if ist_gruppe:
			info += ", nur_1_Beisser=%d" % nur_ein_beisser
		if lbl == "Wildschwein":
			info += ", min_gap_kg=%.4f m" % min_gap_kg
		if not beispiele.is_empty():
			info += " [%s]" % " ".join(beispiele)
		ok("Kämpfe %s" % lbl, bed, info)


func _pruefe_spinne_kontrolle() -> void:
	var m := _baue("SPINNE", 1008, "wald:lichtung")
	var sp: Mars.Fighter = _tiere_alle(m)[0]
	var h: Mars.Fighter = m.by_id("hero")
	m.punkte_setzen({"hero": Vector2(0.994, 0.117)})
	m.gk.planen()
	var evs: Array = m.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}], _ring_none)
	var biss := evs.any(func(e: Dictionary) -> bool: return str(e.get("actor", "")) == sp.id and e.get("roll", null) != null)
	ok("Kontrolle Riesenspinne", m.gk.ab(sp, h) == Kerbe.NAH and biss, "nah=%s biss=%s" % [m.gk.ab(sp, h) == Kerbe.NAH, biss])


func _pruefe_rudel() -> void:
	for ort: String in ["hoehle:eingang", "hoehle:gang", "hoehle:halle", "hoehle:teich", "hoehle:lager"]:
		for fk: String in ["WOLVES", "GRIMM"]:
			var schlecht := PackedStringArray()
			for eroeffnung: String in ["NORMAL", "AMBUSHED"]:
				for keim: int in [1000, 1001]:
					var m := _baue(fk, keim, ort, eroeffnung)
					var tiere := _tiere_alle(m)
					var bisse := {}
					var still := {}
					var laengste := {}
					for r in RUNDEN:
						if m.outcome != "ONGOING":
							break
						var vor := {}
						for g: Mars.Fighter in tiere:
							vor[g.id] = Arena.punkt(m, g)
						var evs: Array = m.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}], _ring_none)
						for g: Mars.Fighter in tiere:
							var seine := evs.filter(func(ev: Dictionary) -> bool: return str(ev.get("actor", "")) == g.id)
							var biss := seine.any(func(ev: Dictionary) -> bool: return ev.get("roll", null) != null)
							bisse[g.id] = int(bisse.get(g.id, 0)) + int(biss)
							var tut := biss or (vor[g.id] as Vector2).distance_to(Arena.punkt(m, g)) > 0.05 \
									or seine.any(func(ev: Dictionary) -> bool: return str(ev.get("text", "")) != "")
							still[g.id] = 0 if tut else int(still.get(g.id, 0)) + 1
							laengste[g.id] = maxi(int(laengste.get(g.id, 0)), int(still[g.id]))
					for g: Mars.Fighter in tiere:
						if int(bisse[g.id]) == 0 or int(laengste[g.id]) >= 4:
							schlecht.append("%s %d %s: %d Bisse, steht %d Runden" % [eroeffnung, keim, g.id, bisse[g.id], laengste[g.id]])
			ok("Rudel %s %s" % [fk, ort], schlecht.is_empty(), "4 Kämpfe %s" % ", ".join(schlecht))


func _lauf() -> void:
	Sprache.setze("de")
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	_pruefe_72()
	_pruefe_kaempfe()
	_pruefe_spinne_kontrolle()
	_pruefe_rudel()
	print("TIEREBISS %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)
