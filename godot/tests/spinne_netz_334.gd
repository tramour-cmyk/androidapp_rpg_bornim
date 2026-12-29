# Testbuild 334.7, Netz der Riesenspinne (nach Geminis Test auf claude/gemini-spinne-fix; Chef-Abnahme der Sätze 27.12.):
# - Texte A (zieht heran), B (verfehlt), C (perfekter Ring), D (haftet ohne Bewegung), Tipp und Eingebung wortgleich (DE/EN) gegen
#   docs/STORY-BRS-KAMPF.md
# - jedes angesagte Netz meldet einen Wurf auf das Ziel (damit spielt das Bild den Netzwurf und das Netz fliegt), auch der Treffer;
#   erst danach kommt der Weg des Getroffenen mit Satz A oder D; beide nehmen eine Kerbe
# - kein leerer Platzhalter, deutsch und englisch
# Aufruf: godot --headless --path godot -s res://tests/spinne_netz_334.gd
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


func _text(ev: Dictionary) -> String:
	return "" if ev.get("text") == null else String(ev.get("text"))


## ein Zug der Spinne mit angesagtem Netz; [ring]: Antwort auf den Ring; [platz]: Punkt des Helden (INF: Startplatz)
func _netzzug(sd: int, lang: int, ring: String, platz := Vector2.INF) -> Dictionary:
	var c := _baue(sd, 500)
	var m = c["mars"]
	m.lang = lang
	var h = c["hero"]
	var sp = c["foe"]
	var react := func(_t: Variant, _i: Variant) -> String: return ring
	m.start(react)
	m.gk.planen()
	if platz != Vector2.INF:     # der Held geht nach der Ansage selbst heran: steht er schon nah, sagt die Spinne kein Netz mehr an (tests/spinne_biss.gd)
		m.arena_punkte[h.id] = platz
	var netz: bool = String((sp.gl.plan as Dictionary).get("art", "")) == "netz"
	var vor: Vector2 = Arena.punkt(m, h)
	var evs: Array = m.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}], react)
	return {"netz": netz, "evs": evs, "weg": Arena.punkt(m, h).distance_to(vor), "kerben": int(h.gl.kerben), "hero": h, "foe": sp}


func _pruefe_kampf(lang: int) -> void:
	var tx: Dictionary = load("res://regeln/mars_texte.gd").get_script_constant_map()
	var sah := {"A": 0, "B": 0, "C": 0, "D": 0}
	var schlecht := {"ohne Wurf": 0, "falscher Satz": 0, "Platzhalter": 0, "Weg vor dem Netz": 0, "Kerbe": 0}
	for art: String in ["fern", "nah", "perfekt"]:
		for s in range(1, 13):
			var z := _netzzug(s * 11, lang, Mars.PERFECT if art == "perfekt" else Mars.NONE, Vector2(0.994, 0.117) if art == "nah" else Vector2.INF)
			if not z["netz"]:
				continue
			var wuerfe := []
			var folge := {}
			for ev: Dictionary in z["evs"]:
				if not _kein_platzhalter(_text(ev)):
					schlecht["Platzhalter"] += 1
				if ev.actor == z["foe"].id and ev.target == z["hero"].id and ev.roll != null:
					wuerfe.append(ev)
				elif String(ev.cue if ev.cue != null else "") == "KERBE_NETZ":
					folge = ev
			if wuerfe.size() != 1:
				schlecht["ohne Wurf"] += 1
				continue
			var w: Dictionary = wuerfe[0]
			var nm := [z["foe"].name(lang), z["hero"].name(lang)]
			var satz := ""
			if String(w.cue if w.cue != null else "") == "EVADED":
				satz = "C"
			elif not bool(w.roll[4]):
				satz = "B"
			else:
				satz = "A" if float(z["weg"]) > Arena.GLEICH else "D"
			sah[satz] += 1
			var txt := _text(folge) if satz in ["A", "D"] else _text(w)
			if not _passt_muster(txt, tx.get({"A": "MSG130_WEBHOLDS", "B": "MSG_NETZ_FEHL", "C": "MSG_NETZ_RING", "D": "MSG_NETZ_HAFTET"}[satz], []), lang, nm[0], nm[1]):
				schlecht["falscher Satz"] += 1
			if satz in ["A", "D"] and (w.get("wege", {}) as Dictionary).has(z["hero"].id):
				schlecht["Weg vor dem Netz"] += 1
			if satz == "A" and not (folge.get("wege", {}) as Dictionary).has(z["hero"].id):
				schlecht["Weg vor dem Netz"] += 1
			if (int(z["kerben"]) != Kerbe.zug_kerben(1) if satz in ["A", "D"] else int(z["kerben"]) < Kerbe.zug_kerben(0)) or (satz in ["B", "C"] and float(z["weg"]) > Arena.GLEICH):
				schlecht["Kerbe"] += 1
	print("Sprache %d: %s" % [lang, sah])
	for k: String in sah:
		_ok(int(sah[k]) > 0, "Sprache %d: Fall %s kommt vor" % [lang, k])
	for k: String in schlecht:
		_ok(int(schlecht[k]) == 0, "Sprache %d: %s 0-mal (%d)" % [lang, k, schlecht[k]])


func _lauf() -> void:
	_pruefe_quelle()
	_pruefe_kampf(0)
	_pruefe_kampf(1)
	print("SPINNENETZ334 %d Fälle, %d Fehler" % [faelle, fehler])
	quit(1 if fehler > 0 else 0)
