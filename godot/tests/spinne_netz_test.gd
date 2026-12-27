# Netz der Riesenspinne (Chef-Abnahme 27.12., 14:30-14:35; Bello 14:50):
# - Texte A (zieht heran), B (verfehlt), C (perfekter Ring), D (haftet ohne Bewegung), E (marstips web), F (EINGEBUNG web)
#   wortgleich (DE/EN) gegen docs/STORY-BRS-KAMPF.md
# - Keine unersetzten Platzhalter ({0}, {1}) im Kampfbericht (insbesondere C nutzt {1}!)
# - Endlosschleife FERN bei 2,110 m behoben: sobald Held in eigener Nahdistanz steht, plant die Spinne Biss, rueckt heran und beisst.
# Aufruf: godot --headless --path godot -s res://tests/spinne_netz_test.gd   (Exit 0 = alles gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Tips = preload("res://kampf/marstips.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")
const Kerbe = preload("res://regeln/kerbe.gd")

var fehler := 0
var faelle := 0
var quelle := ""


func _initialize() -> void:
	_lauf.call_deferred()


func _noop(_e) -> void:
	pass


func _ok(b: bool, was: String) -> void:
	faelle += 1
	if not b:
		fehler += 1
		print("FEHLER " + was)
	else:
		print("gut    " + was)


func _baue(seed_val: int, start_hp := 500) -> Dictionary:
	var tabellen: Dictionary = Tabellen.lade()
	var dice := Wuerfel.new(seed_val + 1)
	var skills := {}
	for s in tabellen.skills:
		skills[s.id] = s
	var monsters := {}
	for mo in tabellen.monsters:
		monsters[mo.id] = mo
		if Brs.name(String(mo.id)) != "":
			mo.de = Brs.name(String(mo.id))
			mo.en = Brs.name(String(mo.id), 1)
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	h.name = "Alrik"
	var hb: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
	var hf: Mars.Fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hb, start_hp, hb.second, skills)
	hf.max_hp = start_hp
	hf.hp = start_hp
	var foes: Array = Aufruf.gegner("SPINNE", monsters, dice)
	Mars.held_unsterblich = false
	Mars.test_kerbe = true
	Mars.test_gegnerzug = ""
	Mars.test_ausweichen = false
	var m := Mars.new([hf], foes, tabellen, dice, Wuerfel.new(seed_val + 999), 0, false, "NORMAL")
	m.kerbe = true
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.listener = Callable(self, "_noop")
	return {"mars": m, "hero": hf, "foe": foes[0]}


func _marke_einzeln(marke: String) -> Array:
	for zeile in quelle.split("\n"):
		var a := zeile.find("`[" + marke + "]`")
		if not zeile.begins_with("- ") or a < 0 or a > 3:
			continue
		var rest := zeile.substr(a + marke.length() + 4).strip_edges()
		if rest.begins_with("("):
			rest = rest.substr(rest.find(")") + 1).strip_edges()
		var t := rest.split(" / EN: ")
		return [t[0], t[1]] if t.size() == 2 else []
	return []


func _marke_drei(marke: String) -> Array:
	for zeile in quelle.split("\n"):
		var a := zeile.find("`[" + marke + "]`")
		if not zeile.begins_with("- ") or a < 0 or a > 3:
			continue
		var rest := zeile.substr(a + marke.length() + 4).strip_edges()
		var teile := rest.split(" · ")
		var out := []
		for i in teile.size():
			var s := String(teile[i]).strip_edges()
			var praefix := "%d " % (i + 1)
			if s.begins_with(praefix):
				s = s.substr(praefix.length())
			var t := s.split(" / EN: ")
			if t.size() == 2:
				out.append([t[0], t[1]])
		return out
	return []


func _passt_muster(txt: String, vorlagen: Array, lang: int, foe_nm: String, hero_nm: String) -> bool:
	for v in vorlagen:
		var soll := String(v[lang]).format([foe_nm, hero_nm])
		if txt == soll:
			return true
	return false


func _kein_platzhalter(txt: String) -> bool:
	return not txt.contains("{0}") and not txt.contains("{1}")


func _pruefe_quelle() -> void:
	quelle = FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/STORY-BRS-KAMPF.md"))
	_ok(quelle != "", "Quelle docs/STORY-BRS-KAMPF.md lesbar")
	var tx_map: Dictionary = load("res://regeln/mars_texte.gd").get_script_constant_map()
	var d3 := [
		["netz.trifft", "MSG130_WEBHOLDS"],
		["netz.fehl", "MSG_NETZ_FEHL"],
		["netz.ring", "MSG_NETZ_RING"],
		["netz.haftet", "MSG_NETZ_HAFTET"],
	]
	for pair in d3:
		var soll := _marke_drei(pair[0])
		var ist: Variant = tx_map.get(pair[1], [])
		_ok(soll.size() == 3 and ist is Array and ist == soll, "Marke [%s] == %s (%d Fassungen)" % [pair[0], pair[1], soll.size()])
	var e := _marke_einzeln("870.14.ansage.web")
	_ok(e.size() == 2 and Tips.INTENTS.get("web", []) == e, "marstips.gd web == [870.14.ansage.web]")
	var f := _marke_einzeln("986.web")
	_ok(f.size() == 2 and Mars.EINGEBUNG.get("web", []) == f, "mars.gd EINGEBUNG web == [986.web]")


func _pruefe_kampf_und_211() -> void:
	var tx_map: Dictionary = load("res://regeln/mars_texte.gd").get_script_constant_map()
	var a_list: Array = tx_map.get("MSG130_WEBHOLDS", [])
	var b_list: Array = tx_map.get("MSG_NETZ_FEHL", [])
	var c_list: Array = tx_map.get("MSG_NETZ_RING", [])
	var d_list: Array = tx_map.get("MSG_NETZ_HAFTET", [])
	var sah_a := false
	var sah_b := false
	var sah_biss := false
	var min_dist := 99.0
	var biss_dist := 99.0
	var raw_ph := 0
	var ctx := _baue(1, 500)
	var m = ctx["mars"]
	var h = ctx["hero"]
	var sp = ctx["foe"]
	m.start(func(_t, _i) -> String: return Mars.NONE)
	for r in range(1, 16):
		if m.outcome != "ONGOING":
			break
		var evs: Array = m.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}], func(_t, _i) -> String: return Mars.NONE)
		var d: float = Arena.punkt(m, h).distance_to(Arena.punkt(m, sp))
		min_dist = minf(min_dist, d)
		for ev in evs:
			var t := "" if ev.get("text") == null else String(ev.get("text"))
			var cue := "" if ev.get("cue") == null else String(ev.get("cue"))
			if t != "" and not _kein_platzhalter(t):
				raw_ph += 1
				print("  Platzhalter in: " + t)
			if cue == "KERBE_NETZ":
				if _passt_muster(t, a_list, 0, sp.name(0), h.name(0)):
					sah_a = true
			if cue == "KERBE_NETZ_FEHL":
				if _passt_muster(t, b_list, 0, sp.name(0), h.name(0)):
					sah_b = true
			if ev.actor == sp.id and ev.target == h.id and ev.roll != null and cue != "KERBE_NETZ_FEHL":
				if d < 2.0:
					sah_biss = true
					biss_dist = minf(biss_dist, d)
	_ok(sah_a, "Netz-Treffer mit Bewegung liefert Satz A (MSG130_WEBHOLDS)")
	_ok(sah_b, "Netz-Fehlwurf liefert Satz B (MSG_NETZ_FEHL)")
	_ok(sah_biss, "Spinne bricht 2,110-m-Schleife, rueckt heran (min %.2f m) und beisst (bei %.2f m)" % [min_dist, biss_dist])
	_ok(raw_ph == 0, "Keine unersetzten Platzhalter {0}/{1} im Kampfbericht (fand %d)" % raw_ph)

	# Satz D (ohne Bewegung: Held steht schon in eigener Nahdistanz 2,110 m, Netz ist noch angesagt)
	var sah_d := false
	for s in range(1, 30):
		if sah_d:
			break
		var c2 := _baue(s * 11, 500)
		var m2 = c2["mars"]
		var h2 = c2["hero"]
		var sp2 = c2["foe"]
		m2.start(func(_t, _i) -> String: return Mars.NONE)
		m2.arena_punkte[h2.id] = Vector2(0.994, 0.117)
		m2.arena_punkte[sp2.id] = Vector2(3.100, 0.000)
		sp2.gl.plan = {"gross": true, "art": "netz", "zeigt_gross": true, "ziel": h2.id}
		var ev2: Array = m2.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}], func(_t, _i) -> String: return Mars.NONE)
		for ev in ev2:
			var cue2 := "" if ev.get("cue") == null else String(ev.get("cue"))
			if cue2 == "KERBE_NETZ":
				var t := "" if ev.get("text") == null else String(ev.get("text"))
				_ok(_kein_platzhalter(t), "Satz D ohne Platzhalter: %s" % t)
				if _passt_muster(t, d_list, 0, sp2.name(0), h2.name(0)):
					sah_d = true
	_ok(sah_d, "Netz-Treffer ohne Bewegung liefert Satz D (MSG_NETZ_HAFTET)")

	# Satz C (perfekter Ring -> {1} ersetzt!)
	var sah_c := false
	for s in range(1, 30):
		if sah_c:
			break
		var c3 := _baue(s * 13, 500)
		var m3 = c3["mars"]
		var h3 = c3["hero"]
		var sp3 = c3["foe"]
		m3.start(func(_t, _i) -> String: return Mars.PERFECT)
		var p0: Vector2 = Arena.punkt(m3, h3)
		var ev3: Array = m3.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}], func(_t, _i) -> String: return Mars.PERFECT)
		for ev in ev3:
			var cue3 := "" if ev.get("cue") == null else String(ev.get("cue"))
			if cue3 == "EVADED":
				var t := "" if ev.get("text") == null else String(ev.get("text"))
				_ok(_kein_platzhalter(t), "Satz C ohne Platzhalter: %s" % t)
				if _passt_muster(t, c_list, 0, sp3.name(0), h3.name(0)) and Arena.punkt(m3, h3).distance_to(p0) < Arena.GLEICH and int(h3.gl.minus) == 0:
					sah_c = true
	_ok(sah_c, "Perfekter Ring gegen Netz liefert Satz C (MSG_NETZ_RING), 0 Bewegung, 0 Kerbe weg")


func _lauf() -> void:
	_pruefe_quelle()
	_pruefe_kampf_und_211()
	print("SPINNE_NETZ %d Fälle, %d Fehler" % [faelle, fehler])
	quit(1 if fehler > 0 else 0)
