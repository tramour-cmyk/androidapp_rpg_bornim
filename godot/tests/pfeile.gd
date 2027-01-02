extends SceneTree
# K1-120 Pfeile zählen (Chef 30.12.2026, 18:02 bis 18:57). Geprüft, ohne Bild; Zahlen kommen aus werte.json „pfeile“ (vorläufig):
# 1. Kampf: jeder Schuss (auch Wachschuss und Kampfhandlung) nimmt einen Pfeil der gewählten Art; ohne Köcher wird nicht gezählt
# 2. Art leer: die nächste der Folge mit Meldung; alles leer: Zweitwaffe, sonst Fäuste; zurück zum leeren Bogen geht es nicht
# 3. Pfeilart: Schaden, Rüstung, Gift und Brand beim selben Wurf; wer immun ist, bekommt den Zustand nicht
# 4. nach dem Kampf: Hälfte aufgerundet, Gift und Brand weg, ohne Sieg nichts
# 5. Spielstand: Köcher bleibt, alter Stand mit Bogen bekommt einmal Pfeile, ohne Bogen keine; der Köcher fasst nur so viel
# 6. Pfeile passen nie zur Armbrust und sind nicht verkäuflich
# 7. Kauf bei Thessa im Bündel, nur was in den Köcher passt; Schnitzen am Feuer (Zeit, Jagd, Obergrenze); Beute des Spähers
# 8. Ausrüstungsbild: Zeile nur mit Bogen, Felder klappen auf, Tippen wählt eine vorhandene Art, der Schaden folgt
# 9. Neues Spiel: Startpfeile nach der Herkunft
# Aufruf: im Ordner godot mit -s res://tests/pfeile.gd   (Exit 0 = gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Lohn = preload("res://regeln/lohn.gd")
const HOLZ := "arrow_wood"

var fehler := 0
var tab: Dictionary
var skills := {}
var monsters := {}


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(ok: bool, was: String) -> void:
	if ok:
		print("gut: ", was)
	else:
		fehler += 1
		print("FEHLER ", was)


func _stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}


## Jägerkind mit [haupt] und [zweite], Köcher [vorrat] (null: ohne Zählen), gewählt [art], gegen einen Gegner mit viel Leben
func _kampf(vorrat: Variant, art := "", haupt := "shortbow", zweite := "", gegner := "wolf", saat := 7) -> Mars:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	bh.zweite = _stueck(zweite) if zweite != "" else null
	bh.anlegen(_stueck(haupt))
	var sheet: Dictionary = Aufruf.blatt(bh, bh.zweite)
	sheet.brs = bh.kampfblatt(2, bh.getragen(), {"Bogen": 60})
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, sheet.second, skills)
	held.pfeile = vorrat.duplicate() if vorrat != null else null
	held.pfeil = art
	var g := Mars.monster_fighter("g0", Vector2i(0, 0), (monsters[gegner] as Dictionary).duplicate(true), 1)
	var m := Mars.new([held], [g], tab, Wuerfel.new(saat), Wuerfel.new(saat + 1), 0, true)
	m.kerbe = true
	m.start(func(_t, _i) -> String: return Mars.NONE)
	for f in [held, g]:
		f.max_hp = 9999
		f.hp = 9999
	return m


func _schuss(m: Mars) -> Array:
	return m.act(["KERBE", {"tun": Kerbe.WAFFE, "ziel": "g0", "haltung": Kerbe.WEHR}])


func _texte(l: Array) -> String:
	return " | ".join(l.map(func(e: Variant) -> String: return String(e.text)))


## der Schaden eines sicheren Treffers mit Art [art] bei gleicher Saat, Rüstung des Ziels [ruestung]
func _treffer(art: String, ruestung: float) -> int:
	var m := _kampf({art: 5}, art)
	var g := m.by_id("g0")
	g.b.ruestung = ruestung
	g.b.abwehr = -1000.0
	m.gk.held_schlag(m.lead(), g, Kerbe.WAFFE)
	return 9999 - g.hp


func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	_zaehlen()
	_leer()
	_arten()
	_danach()
	_stand()
	_daten()
	_kauf()
	_schnitzen()
	_start()
	_beute()
	await _bild_ausruestung()
	print("PFEILE %d Fehler" % fehler)
	quit(0 if fehler == 0 else 1)


func _zaehlen() -> void:
	var m := _kampf({HOLZ: 3, "arrow_steel": 2}, "arrow_steel")
	var h := m.lead()
	pruefe(h.wuerfe() == 5 and h.pfeilart() == "arrow_steel", "fünf Pfeile, gewählt Stahlspitze")
	_schuss(m)
	pruefe(h.pfeile["arrow_steel"] == 1 and h.pfeile[HOLZ] == 3 and h.verschossen == {"arrow_steel": 1}, "ein Schuss nimmt einen Pfeil der gewählten Art")
	h.gl.bereit = 1
	h.gl.haltung = Kerbe.WACHSCHUSS
	m.gk._wachschuss(h, m.by_id("g0"))
	pruefe(h.wuerfe() == 3, "der Wachschuss nimmt einen Pfeil (%d)" % h.wuerfe())
	m._weapon_attack(h, m.by_id("g0"))
	pruefe(h.wuerfe() == 2 and h.verschossen == {"arrow_steel": 2, HOLZ: 1}, "eine Kampfhandlung mit dem Bogen nimmt einen Pfeil")
	m = _kampf(null)
	_schuss(m)
	pruefe(m.lead().wuerfe() == -1 and m.lead().verschossen.is_empty(), "Gegenprobe: ohne Köcher (Söldner, Probekampf) wird nicht gezählt")
	m = _kampf({HOLZ: 3}, HOLZ, "light_crossbow")
	_schuss(m)
	pruefe(m.lead().wuerfe() == -1 and m.lead().pfeile[HOLZ] == 3, "die Armbrust verschießt keine Pfeile")
	m = _kampf({HOLZ: 3}, HOLZ, "throwing_knife")
	_schuss(m)
	pruefe(m.lead().wuerfe() == 2 and m.lead().pfeile[HOLZ] == 3, "Wurfmesser zählen weiter für sich")


func _leer() -> void:
	var m := _kampf({"arrow_poison": 1, "arrow_whittled": 1}, "arrow_poison", "shortbow", "throwing_knife")
	var h := m.lead()
	_schuss(m)
	pruefe(h.pfeilart() == "arrow_whittled", "Giftpfeile leer: weiter mit geschnitzten")
	var l := m.act(["KERBE", {"tun": Kerbe.WAFFE, "ziel": "g0", "haltung": Kerbe.WACHSCHUSS}])
	var t := _texte(l)
	pruefe(t.contains("Keine Giftpfeile mehr. Weiter mit geschnitzten Pfeilen."), "der Wechsel der Art wird gesagt")
	pruefe(h.wuerfe() == 0 and l.any(func(e: Variant) -> bool: return e.cue == "KERBE_HALTUNG_WEHR") and not l.any(func(e: Variant) -> bool: return e.cue == "KERBE_HALTUNG_WACHSCHUSS"), "Köcher leer, der Rest wartet in der Wehr")
	t = _texte(_schuss(m))
	pruefe(t.contains("Der Köcher ist leer.") and h.drawn and h.weapon().id == "throwing_knife", "Köcher leer: die Zweitwaffe, mit Meldung")
	pruefe(h.main_weapon() != null and h.main_weapon().id == "shortbow" and not m.can_draw(h) and not m.gk.kann_wechseln(h), "zurück zum leeren Bogen geht es nicht")
	for i in 3:
		_schuss(m)
	pruefe(h.weapon() == null or h.wuerfe() != 0, "Messer und Pfeile fort: die Fäuste")
	m = _kampf({HOLZ: 1}, HOLZ)
	h = m.lead()
	_schuss(m)
	m.leere_ablegen(h)
	pruefe(h.weapon() == null and m.gk._waffe(h).gruppe == "Faustkampf", "ohne Zweitwaffe bleiben die Fäuste")
	m = _kampf({}, "", "dagger", "shortbow")
	pruefe(not m.can_draw(m.lead()), "ein Bogen ohne Pfeile lässt sich nicht als Zweitwaffe ziehen")
	pruefe(_kampf({HOLZ: 1}, "", "dagger", "shortbow").lead().kann_ziehen(), "Gegenprobe: mit Pfeilen schon")
	m = _kampf({}, "", "shortbow", "shortbow")
	m.leere_ablegen(m.lead())
	pruefe(m.lead().weapon() == null, "zwei Bögen, kein Pfeil: kein endloser Wechsel")


func _arten() -> void:
	var r := 6.0
	var holz := _treffer(HOLZ, r)
	pruefe(_treffer("arrow_whittled", r) < holz and holz < _treffer("arrow_steel", r), "geschnitzt trifft schwächer, Stahlspitze härter als Holz")
	var ohne := _treffer("arrow_steel", 0.0) - _treffer(HOLZ, 0.0)
	pruefe(_treffer("arrow_steel", r) - holz > ohne, "der Vorsprung der Stahlspitze ist gegen Rüstung größer")
	for a: Array in [["arrow_poison", "POISON"], ["arrow_fire", "BURN"], [HOLZ, ""]]:
		var m := _kampf({a[0]: 5}, a[0])
		var g := m.by_id("g0")
		g.b.abwehr = -1000.0
		m.gk.held_schlag(m.lead(), g, Kerbe.WAFFE, 0.0, 1.0, true)     # Antwort: nie kritisch, keine Blutung
		pruefe(int(g.status.get(a[1], 0)) == int(Pfeile.art(a[0]).get("runden", 0)) and g.status.size() == (1 if a[1] != "" else 0), "%s: Zustand „%s“" % [a[0], a[1]])
		g.b.abwehr = 1000.0
		g.status.clear()
		if not m.gk.held_schlag(m.lead(), g, Kerbe.WAFFE, 0.0, 1.0, true):
			pruefe(g.status.is_empty(), "%s: daneben bleibt ohne Wirkung" % a[0])
	var sk := _kampf({"arrow_poison": 5}, "arrow_poison", "shortbow", "", "skeleton")
	sk.by_id("g0").b.abwehr = -1000.0
	sk.gk.held_schlag(sk.lead(), sk.by_id("g0"), Kerbe.WAFFE, 0.0, 1.0, true)
	pruefe(sk.by_id("g0").hp < 9999 and not sk.by_id("g0").status.has("POISON"), "das Skelett bleibt gegen Gift immun")


func _danach() -> void:
	var z := Zustand.new()
	z.koecher = {HOLZ: 10, "arrow_steel": 4, "arrow_poison": 3, "arrow_fire": 3}
	var v := {HOLZ: 5, "arrow_steel": 4, "arrow_poison": 2, "arrow_fire": 3}
	pruefe(z.pfeile_abrechnen(v, true) == 5 and z.koecher == {HOLZ: 8, "arrow_steel": 2, "arrow_poison": 1}, "nach dem Sieg die Hälfte, aufgerundet; Gift und Brand sind weg (%s)" % str(z.koecher))
	pruefe(z.pfeile_abrechnen({HOLZ: 5}, false) == 0 and z.anzahl(HOLZ) == 3, "ohne Sieg bleiben sie liegen")


func _stand() -> void:
	var z := Zustand.new()
	z.dazu(HOLZ, 7)
	z.pfeil = HOLZ
	var neu := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z.als_daten())))
	pruefe(neu.koecher == {HOLZ: 7} and neu.pfeil == HOLZ and not neu.koecher_fehlt and neu.taschen.is_empty(), "der Köcher steht im Spielstand, nicht im Rucksack")
	z.dazu("arrow_steel", 1000)
	pruefe(z.anzahl(HOLZ) + z.anzahl("arrow_steel") == Pfeile.hoechstens() and z.koecher_platz() == 0, "der Köcher fasst nur %d" % Pfeile.hoechstens())
	var alt := z.als_daten()
	alt.erase("koecher")
	alt.erase("pfeil")
	for fall: Array in [["angelegt", true], ["Zweitwaffe", true], ["Rucksack", true], ["Armbrust", true], ["ohne", false]]:
		var h := BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat")
		var a := Zustand.aus_daten(JSON.parse_string(JSON.stringify(alt)))
		match fall[0]:
			"angelegt": h.anlegen(_stueck("shortbow"))
			"Zweitwaffe": h.zweite = _stueck("longbow")
			"Rucksack": a.beutel.append(_stueck("shortbow"))
			"Armbrust": h.zweite = _stueck("light_crossbow")
		var vorher := Zustand.aus_daten(a.als_daten())     # noch einmal gespeichert, bevor nachgetragen ist: gilt weiter als alt
		a.koecher_nachtragen(h)
		var soll: Dictionary = Pfeile.w()["alter_stand"] if fall[1] else {}
		if fall[0] == "Armbrust": soll = {"bolt_wood": soll[HOLZ]}     # K1-121: seit es Bolzen gibt, ebenso viele davon und keine Pfeile
		pruefe(a.koecher.size() == soll.size() and soll.keys().all(func(k: String) -> bool: return a.anzahl(k) == int(soll[k])) and vorher.koecher_fehlt, "alter Stand, Bogen %s: %s" % [fall[0], str(a.koecher)])
		a.koecher.clear()
		var wieder := Zustand.aus_daten(JSON.parse_string(JSON.stringify(a.als_daten())))
		wieder.koecher_nachtragen(h)
		pruefe(wieder.koecher.is_empty(), "nur einmal (%s)" % fall[0])


func _daten() -> void:
	pruefe(Pfeile.arten().size() == 5 and (Pfeile.w()["ersatz"] as Array).size() == 5, "fünf Arten, alle in der Ersatzfolge")
	for id: String in Pfeile.arten():
		pruefe(Katalog.hat(id) and Pfeile.passt(id, "Bogen") and not Pfeile.passt(id, "Armbrust") and not Laden.verkaeuflich(id), "%s: im Katalog, nur für den Bogen, nicht verkäuflich" % id)
		for lang in 2:
			pruefe(Pfeile.name_form(id, "keine", lang) != "" and Pfeile.name_form(id, "mit", lang) != "", "%s: Wortformen" % id)
	pruefe(BrsHeld.WAFFE_GRUPPE["light_crossbow"] != "Bogen", "die Armbrust ist eine eigene Gruppe")
	pruefe(Laden.pfeile_text(1) == "1 Pfeil aufgesammelt." and Laden.pfeile_text(3) == "3 Pfeile aufgesammelt.", "Einzahl und Mehrzahl")


func _kauf() -> void:
	var hw := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	var waren := Katalog.laden("Thessa")
	for id: String in Pfeile.arten():
		pruefe((id in waren) == (Pfeile.buendel(id) > 1), "%s: %s bei Thessa" % [id, "zu kaufen" if id in waren else "nicht"])
	var laden := Laden.new(waren, false)
	var b := Pfeile.buendel(HOLZ)
	var z := Zustand.new()
	z.gold = 1000
	var p := Laden.kaufpreis(hw, HOLZ)
	laden.kaufe(z, hw, HOLZ, 2)
	pruefe(z.anzahl(HOLZ) == 2 * b and z.gold == 1000 - 2 * p and z.taschen.is_empty(), "zwei Bündel: %d Pfeile für %d Gold, im Köcher" % [z.anzahl(HOLZ), 1000 - z.gold])
	pruefe(Laden.kann_kaufen(z, hw, HOLZ) == (Pfeile.hoechstens() - 2 * b) / b, "nur so viele Bündel, wie noch hineinpassen")
	z.dazu(HOLZ, Pfeile.hoechstens())
	z.weg(HOLZ, b - 1)
	var vor := [z.gold, z.anzahl(HOLZ)]
	pruefe(laden.kaufe(z, hw, HOLZ, 1) == "Der Köcher ist voll." and [z.gold, z.anzahl(HOLZ)] == vor and Laden.koecher_voll(z, HOLZ) and Laden.kann_kaufen(z, hw, HOLZ) == 0, "passt kein ganzes Bündel: kein Kauf, kein Gold weg")
	z.weg(HOLZ, 1)
	pruefe(Laden.kann_kaufen(z, hw, HOLZ) == 1 and not Laden.koecher_voll(z, HOLZ), "Gegenprobe: genau ein Bündel Platz")
	z.gold = p - 1
	pruefe(Laden.kann_kaufen(z, hw, HOLZ) == 0 and laden.kaufe(z, hw, HOLZ, 1) == Sprache.u("notEnoughGold"), "ohne Gold kein Kauf")
	z.gold = 1000
	pruefe(Laden.kann_kaufen(z, hw, "potion") == 1000 / Laden.kaufpreis(hw, "potion") and not Laden.koecher_voll(z, "potion"), "andere Waren hängen nicht am Köcher")


func _schnitzen() -> void:
	var s: Dictionary = Pfeile.w()["schnitzen"]
	var id := String(s["art"])
	var grund := int(s["grund"])
	pruefe(Pfeile.schnitzbar(0, 0, 50) == grund and Pfeile.schnitzbar(int(s["jagd_je"]) * 2, 0, 50) == grund + 2, "je %d Punkte Jagd ein Pfeil mehr" % int(s["jagd_je"]))
	pruefe(Pfeile.schnitzbar(100, 0, 50) == int(s["hoechstens"]) and Pfeile.schnitzbar(100, int(s["hoechstens"]), 40) == 0 and Pfeile.schnitzbar(100, 0, 2) == 2, "höchstens %d geschnitzte, nie mehr als Platz" % int(s["hoechstens"]))
	var hw := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	var z := Zustand.new()
	var n := Rast.schnitzbar(z, hw)
	var t := z.tag * 1440 + z.minuten
	pruefe(Rast.schnitzen_info(z, hw) == "2 Stunden, %d Pfeile" % n, "der Knopf nennt Zeit und Zahl")
	var notiz := Rast.schnitze(z, hw)
	pruefe(n > 0 and z.anzahl(id) == n and z.tag * 1440 + z.minuten == t + int(s["minuten"]) and notiz.begins_with(Laden.mit_anzahl(id, n)), "geschnitzt: %s" % notiz)
	z.koecher = {id: int(s["hoechstens"])}
	t = z.tag * 1440 + z.minuten
	Rast.schnitze(z, hw)
	pruefe(z.anzahl(id) == int(s["hoechstens"]) and z.tag * 1440 + z.minuten == t, "genug geschnitzte: keine Zeit vergeht")
	pruefe(not z.hat_bogen(BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat")), "ohne Bogen kein Schnitzen")


func _start() -> void:
	var start: Dictionary = Pfeile.w()["start"]
	pruefe(start.has("Jägerkind"), "das Jägerkind hat Startpfeile")
	for hk: String in ["Jägerkind", "Wachsoldat"]:
		var z := Zustand.new()
		z.brs = {"herkunft": hk}
		load("res://skripte/spiel.gd").startvorrat(z)
		var soll: Dictionary = start.get(hk, {})
		pruefe(z.koecher.size() == soll.size() and soll.keys().all(func(k: String) -> bool: return z.anzahl(k) == int(soll[k])), "neues Spiel, %s: %s" % [hk, str(z.koecher)])


## wie viele von 200 gewonnenen Kämpfen gegen [gegner] Pfeile bringen
func _mit_pfeilen(gegner: String, vorrat: Variant) -> int:
	var n := 0
	for i in 200:
		var m := _kampf(vorrat, "", "shortbow", "", gegner)
		m.outcome = "WON"
		m.by_id("g0").hp = 0
		var r: Dictionary = Lohn.reward(m, {}, Wuerfel.new(i))
		var p: Array = r.items.filter(func(x: Variant) -> bool: return Pfeile.ist(String(x)))
		if p.is_empty(): continue
		n += 1
		if n == 1:
			var soll := int(Pfeile.beute(gegner)[HOLZ][1])
			pruefe(p.size() == soll and r.lines.count("Beute: Holzpfeil ×%d!" % soll) == 1, "die Beute nennt %d Pfeile in einer Zeile" % soll)
	return n


func _beute() -> void:
	var oft := _mit_pfeilen("goblin_archer", {HOLZ: 5})
	var chance := float(Pfeile.beute("goblin_archer")[HOLZ][0])
	pruefe(absf(oft / 200.0 - chance) < 0.12, "der Späher lässt Pfeile da: %d von 200" % oft)
	pruefe(_mit_pfeilen("goblin_archer", null) == 0, "ohne Köcher (Probekampf) keine Pfeile als Beute")
	pruefe(_mit_pfeilen("wolf", {HOLZ: 5}) == 0, "der Wolf trägt keine")


func _tippe(c: Control) -> void:
	for unten: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = unten
		c.gui_input.emit(e)
	await create_timer(0.4).timeout


func _alle_texte(n: Node) -> String:
	return " | ".join(PackedStringArray(n.find_children("*", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text.replace(char(0xA0), " "))))


func _bild_ausruestung() -> void:
	var z := Zustand.new()
	z.koecher = {HOLZ: 18, "arrow_steel": 12}
	var hw := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind", z.neue_uid)
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	m.reiter = "ausruestung"
	m.baue()
	await process_frame
	pruefe(_alle_texte(m).contains("Pfeile: Holzpfeil | Tippen: Pfeilart wählen | 18"), "die Zeile nennt Art und Zahl")
	pruefe(m.find_child("Pfeil_arrow_steel", true, false) == null, "die Felder sind erst zu")
	await _tippe(m.find_child("Pfeilzeile", true, false))
	pruefe(m.find_children("Pfeil_*", "", true, false).size() == 5, "antippen klappt fünf Felder auf")
	var gespeichert := [0]
	m.speichern.connect(func() -> void: gespeichert[0] += 1)
	var holz := m.schaden_mit_pfeil(hw.waffe())
	await _tippe(m.find_child("Pfeil_arrow_poison", true, false))
	pruefe(z.pfeil == "" and gespeichert[0] == 0, "eine Art ohne Vorrat ist nicht wählbar")
	await _tippe(m.find_child("Pfeil_arrow_steel", true, false))
	pruefe(z.pfeil == "arrow_steel" and gespeichert[0] == 1 and _alle_texte(m).contains("Pfeile: Pfeil mit Stahlspitze"), "ein Feld wählt die Art und speichert")
	pruefe(m.schaden_mit_pfeil(hw.waffe()) > holz and m.schaden_mit_pfeil(_stueck("dagger")) == hw.schaden_mit(_stueck("dagger")), "der angezeigte Schaden folgt der Pfeilart, nur beim Bogen")
	z.koecher = {}
	m.baue()
	pruefe(_alle_texte(m).contains("Köcher leer") and m.find_child("Pfeil*", true, false) == null and m.schaden_mit_pfeil(hw.waffe()) == hw.schaden(), "leerer Köcher wird gesagt")
	m.queue_free()
	m = Menue.new(BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat", z.neue_uid), Zustand.new())
	root.add_child(m)
	await process_frame
	m.reiter = "ausruestung"
	m.baue()
	pruefe(m.find_child("Pfeilzeile", true, false) == null, "ohne Bogen keine Zeile")
	m.queue_free()
	await process_frame
