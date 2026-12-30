# K1-004 Tiefwaldspinne (WEG 1): prüft Daten/Katalog, allgemeine Merkmale (ohne Monsternamen-Sonderfälle),
# Herden-Platzwahl (124 hindernisfreie / 121 gültige Kacheln in deep_forest, Spawn + ruhiges Streunen),
# Netz-/Gift-/Feuer-Regeln im Kerbenkampf sowie optional das gebaute Modell (great_spider-schwarzgelb.bin).
# Aufruf: godot --headless --path godot -s res://tests/grosse_spinne_k1_004.gd
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")
const Figur = preload("res://kampf/figur.gd")

var fehler := 0
var gut := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _ok(bed: bool, was: String) -> void:
	if bed:
		gut += 1
	else:
		fehler += 1
		print("FEHLER " + was)


func _noop(_e) -> void:
	pass


func _baue_kampf(foe_group: String, keim: int, start_hp := 500) -> Mars:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for s in tab.skills:
		skills[s.id] = s
	var monsters := {}
	for mo in tab.monsters:
		monsters[mo.id] = mo
		if Brs.name(String(mo.id)) != "":
			mo.de = Brs.name(String(mo.id))
			mo.en = Brs.name(String(mo.id), 1)
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 5, "Mensch")
	h.name = "Alrik"
	var hb: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
	var hf: Mars.Fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hb, start_hp, hb.second, skills)
	hf.max_hp = start_hp
	hf.hp = start_hp
	Mars.test_kerbe = true
	var dice := Wuerfel.new(keim)
	var foes: Array = Aufruf.gegner(foe_group, monsters, dice)
	var m := Mars.new([hf], foes, tab, dice, Wuerfel.new(keim + 999), 0, false, "NORMAL")
	m.kerbe = true
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.listener = Callable(self, "_noop")
	m.start(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	return m


func _daten() -> void:
	var kg := Brs.kennung("great_spider")
	var ks := Brs.kennung("giant_spider")
	_ok(String(kg.get("de", "")) == "Tiefwaldspinne" and String(kg.get("en", "")) == "Deepwood Spider", "Name Tiefwaldspinne / Deepwood Spider")
	_ok(bool(kg.get("lauerer", false)) and bool(kg.get("spinnentier", false)) and bool(kg.get("netz", false)) and bool(kg.get("platz_frei_nachbarn", false)), "Merkmale great_spider")
	_ok(bool(ks.get("lauerer", false)) and bool(ks.get("spinnentier", false)) and bool(ks.get("netz", false)) and not bool(ks.get("platz_frei_nachbarn", false)), "Merkmale giant_spider unverändert ohne 8-Nachbar-Sperre")

	var mg := Brs.monster("great_spider")
	var ms := Brs.monster("giant_spider")
	_ok(int(mg.get("stufe", 0)) == 5 and int(mg.get("leben", 0)) == 56 and int(mg.get("ruestung", 0)) == 2 and int(mg.get("schaden", 0)) == 8 and int(mg.get("angriff", 0)) == 28 and int(mg.get("abwehr", 0)) == 27, "Werte Stufe 5 (56/2/8/28/27)")
	_ok(is_equal_approx(float(mg.get("schwaeche", {}).get("feuer", 0)), 1.5) and is_equal_approx(float(mg.get("schwaeche", {}).get("gift", 0)), 0.5), "Schwäche Feuer 1,5 / Gift 0,5")
	_ok(int(ms.get("stufe", 0)) == 4 and int(ms.get("leben", 0)) == 43, "giant_spider Werte unverändert (St 4 / 43 HP)")

	var kat := FigurenKatalog.figur("monster", "great_spider")
	_ok(String(kat.get("modell", {}).get("koerper", "")) == "great_spider", "Katalog koerper=great_spider")
	_ok(kat.get("modell", {}).get("aussehen", []) == ["schwarzgelb"], "Katalog aussehen=[schwarzgelb]")
	_ok("netz" in (kat.get("handlungen", []) as Array), "Katalog handlungen enthält netz (%s)" % [kat.get("handlungen", [])])
	_ok(String(kat.get("stimme", "")) == "giant_spider" and is_equal_approx(float(kat.get("stimme_tempo", 0)), 0.80), "Klang stimme=giant_spider tempo=0.80")
	_ok(String(kat.get("hintergrund", {}).get("de", "")) != "" and String(kat.get("hintergrund", {}).get("en", "")) != "", "Hintergrund DE/EN vorhanden")

	var a: Dictionary = Brs.lade().get("arena", {})
	var kap: Dictionary = a.get("kapsel_je_art", {}).get("Tiefwaldspinne", {})
	_ok(is_equal_approx(float(kap.get("r", 0)), 1.0935) and is_equal_approx(float(kap.get("laenge", 0)), 0.1215) and String(kap.get("achse", "")) == "quer" and is_equal_approx(float(kap.get("vorn", 0)), 1.215), "Kapsel 1,35x")
	_ok(is_equal_approx(float(a.get("hoehe_je_art", {}).get("Tiefwaldspinne", 0)), 0.6075), "Höhe 0,6075 m")
	_ok((a.get("form_je_art", {}) as Dictionary).has("Tiefwaldspinne"), "form_je_art enthält Tiefwaldspinne")
	_ok(String(a.get("fern_je_art", {}).get("Tiefwaldspinne", "")) == "great_spider_netz" and is_equal_approx(float(a.get("schussweite_je", {}).get("great_spider_netz", 0)), 6.0), "Fernangriff great_spider_netz 6 m")

	var karten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	var df_tag: Array = karten["deep_forest"]["begegnungen"]["tabelle"]
	var df_nacht: Array = karten["deep_forest"]["begegnungen"]["nacht"]
	var cave_tab: Array = karten["cave"]["begegnungen"]["tabelle"]
	var sum_d := 0
	var g_d := 0
	var s_d := 0
	for e in df_tag:
		sum_d += int(e[1])
		if e[0] == "great_spider": g_d = int(e[1])
		if e[0] == "giant_spider": s_d = int(e[1])
	var sum_n := 0
	var g_n := 0
	var s_n := 0
	for e in df_nacht:
		sum_n += int(e[1])
		if e[0] == "great_spider": g_n = int(e[1])
		if e[0] == "giant_spider": s_n = int(e[1])
	var g_c := 0
	var s_c := 0
	for e in cave_tab:
		if e[0] == "great_spider": g_c = int(e[1])
		if e[0] == "giant_spider": s_c = int(e[1])
	_ok(sum_d == 100 and g_d == 6 and s_d == 2, "deep_forest Tag: great=6, giant=2, sum=100 (ist %d/%d/%d)" % [g_d, s_d, sum_d])
	_ok(sum_n == 100 and g_n == 8 and s_n == 2, "deep_forest Nacht: great=8, giant=2, sum=100 (ist %d/%d/%d)" % [g_n, s_n, sum_n])
	_ok(g_c == 0 and s_c == 5, "cave unverändert: great=0, giant=5 (ist %d/%d)" % [g_c, s_c])
	_ok("great_spider" in (Brs.lade()["welt"]["schleichen"]["nachtsicht"] as Array), "Nachtsicht enthält great_spider")


func _kampf_und_merkmale() -> void:
	var f_g = Streuner.kaempfer("great_spider", 1)
	_ok(f_g != null and String(f_g.monster.id) == "great_spider" and int(f_g.max_hp) == 56, "Streuner.kaempfer(great_spider) liefert 56 HP")
	var st := Streuner.aus_daten({"art": "great_spider", "kachel": Vector2i(17, 5), "heim": Vector2i(17, 5), "blick": Vector2i(0, 1), "nr": 1}, Karte.lade("deep_forest"))
	_ok(st.temper() == "LAUERER", "Streuner temper() == LAUERER aus Kennungsdaten")
	_ok(Mars.hat_merkmal(f_g.monster, "netz") and Mars.hat_merkmal(f_g.monster, "spinnentier"), "Mars.hat_merkmal netz+spinnentier")
	_ok(f_g.ranged(), "great_spider ranged() == true über Merkmal netz")
	st.free()

	var m := _baue_kampf("SPINNE2", 8)
	var sp: Mars.Fighter = m.gk.gegner()[0]
	var h: Mars.Fighter = m.by_id("hero")
	m.gk.planen()
	_ok(String(sp.gl.plan.get("art", "")) == "netz" and bool(sp.gl.plan.get("gross", false)), "Tiefwaldspinne plant Netz aus fern")

	# Feuer verbrennt angesagtes Netz + Seide
	var burnt: bool = m.gk.netz_verbrennt(h, sp)
	_ok(burnt and sp.seide_weg, "Feuer verbrennt Netz und Seide der Großen Spinne")

	# Wissenstext DE/EN ohne Einzelfall-Monstername
	m.schwaeche_gesagt["great_spider|feuer"] = true
	m.schwaeche_gesagt["gegen|great_spider"] = true
	_ok(m.wissen(sp, 0).contains("Feuer verbrennt die Seide") and m.wissen(sp, 1).contains("fire burns the silk"), "wissen() DE/EN nennt Seiden-Gegenwirkung (ist: %s / %s)" % [m.wissen(sp, 0), m.wissen(sp, 1)])

	# Biss vergiftet (wie giant_spider)
	var gift := 0
	var probe := 0
	for i in 40:
		var m2 := _baue_kampf("SPINNE2", i * 13 + 3)
		var h2: Mars.Fighter = m2.by_id("hero")
		var sp2: Mars.Fighter = m2.gk.gegner()[0]
		sp2.gl.plan = {"gross": false, "art": "schlag", "zeigt_gross": false, "ziel": h2.id}
		h2.status.clear()
		m2._log.clear()
		var anteil: Variant = m2.gk.auf_held(sp2, h2)
		if anteil == null or float(anteil) == 0.0:
			continue
		if h2.status.has("POISON"):
			gift += 1
		else:
			probe += 1
	_ok(gift > 0 and probe >= 0, "Giftbiss Tiefwaldspinne wirkt (%d gift, %d abgewehrt)" % [gift, probe])


class DummyHeld extends Node3D:
	var kachel := Vector2i(0, 18)

class DummySpiel extends Node3D:
	var held: DummyHeld
	var leute: Node3D
	func _init() -> void:
		held = DummyHeld.new()
		leute = Node3D.new()
		add_child(held)
		add_child(leute)


func _herde_kacheln() -> void:
	var k := Karte.lade("deep_forest")
	var ds := DummySpiel.new()
	var h := Herde.new(k, ds)
	var tall := 0
	var frei8 := 0
	var eng_kachel := Vector2i(-1, -1)
	var frei_kachel := Vector2i(-1, -1)
	for y in k.hoehe:
		for x in k.breite:
			var p := Vector2i(x, y)
			if k.zeichen(p) == ",":
				tall += 1
				if h.nachbarn_frei(p):
					frei8 += 1
					if frei_kachel.x < 0 and h.sicher(p).is_empty():
						frei_kachel = p
				elif eng_kachel.x < 0 and k.begehbar(p) and k.ausgang(p).is_empty() and h.sicher(p).is_empty():
					eng_kachel = p
	var gueltig := h._freie_orte([","], Vector2i(0, 18), [], true)
	_ok(tall == 317 and frei8 == 124 and gueltig.size() == 121, "deep_forest Kacheln: gesamt=%d (317), frei8=%d (124), gueltig=%d (121)" % [tall, frei8, gueltig.size()])

	# Spawn-Pool prüft alle 8 Nachbarn für great_spider
	var s := Streuner.aus_daten({"art": "great_spider", "kachel": frei_kachel, "heim": frei_kachel, "blick": Vector2i(0, 1), "nr": 1}, k)
	s.jagt = false
	s.heimweg = false
	s.flieht = false
	_ok(eng_kachel.x >= 0 and not h.frei(eng_kachel, s), "Ruhiges Streunen sperrt enge Kachel %s" % eng_kachel)
	_ok(frei_kachel.x >= 0 and h.frei(frei_kachel, s), "Ruhiges Streunen erlaubt freie Kachel %s" % frei_kachel)
	s.jagt = true
	_ok(h.frei(eng_kachel, s), "Jagd erlaubt enge Kachel %s" % eng_kachel)
	s.jagt = false
	s.heimweg = true
	_ok(h.frei(eng_kachel, s), "Heimweg erlaubt Verlassen enger Kachel %s" % eng_kachel)
	s.free()
	h.free()
	ds.free()


func _modell_optional() -> void:
	var ip := "res://kampf/daten/great_spider-info.json"
	if not FileAccess.file_exists(ip):
		if OS.get_environment("KERNTEST") == "1":
			print("Hinweis: ohne Daten (great_spider-info.json fehlt bei KERNTEST=1)")
			return
		_ok(false, "great_spider-info.json fehlt (ohne Kaufpakete / KERNTEST!=1)")
		return
	var j = JSON.parse_string(FileAccess.get_file_as_string(ip))
	_ok(j is Dictionary and j.has("schwarzgelb"), "great_spider-info.json enthält schwarzgelb")
	if not (j is Dictionary and j.has("schwarzgelb")):
		return
	_ok(FileAccess.file_exists("res://kampf/daten/great_spider-schwarzgelb.bin"), "great_spider-schwarzgelb.bin vorhanden")
	var d: Dictionary = j["schwarzgelb"]
	var b := float(d.get("breite_m", 0.0))
	var k := float(d.get("koerper_hoch_m", 0.0))
	_ok(b >= 2.02 and b <= 2.35, "Spannweite 1,35x im Rahmen: %.3f m" % b)
	_ok(k >= 0.53 and k <= 0.75, "Körperhöhe 1,35x im Rahmen: %.3f m" % k)
	_ok(int(d.get("dreiecke", 0)) <= 6000, "Dreiecke <= 6000: %d" % int(d.get("dreiecke", 0)))
	for nm in d.get("tiefster_punkt_m", {}):
		_ok(float(d.tiefster_punkt_m[nm]) >= -0.01, "Boden %s >= -0,01 m (%.3f)" % [nm, float(d.tiefster_punkt_m[nm])])
	_ok(Figur._kauf_felle("great_spider") == ["schwarzgelb"], "Figur._kauf_felle(great_spider) == [schwarzgelb]")
	_ok(Streuner.da("great_spider"), "Streuner.da(great_spider) == true im Staging")


func _lauf() -> void:
	_daten()
	_kampf_und_merkmale()
	_herde_kacheln()
	_modell_optional()
	print("GROSSE_SPINNE_K1_004 %d gut, %d Fehler" % [gut, fehler])
	quit(1 if fehler > 0 else 0)
