# Gift der Riesenspinne (Testbuild 334.7; Chef 28.12., 14:45: „vergiften auf jeden Fall“; ersetzt den Entwurf auf
# claude/gemini-spinne-gift-334): jeder Biss im Kerbenkampf, der trifft, vergiftet nach den vorhandenen Regeln
# (figuren.json „monsterregeln“ sonder, gift) oder wird abgewehrt; Zeilen, Zustand, Schaden je Zug, Steinblut des Zwergs,
# Kräutertrank wie beim Riesen-Hundertfüßer; das Netz vergiftet nicht; die Ansage des Bisses sagt es (werte.json „grund_je_art“).
# Aufruf: godot --headless --path godot -s res://tests/spinne_gift_334.gd
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Tips = preload("res://kampf/marstips.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const BISSE := 60
const LEBEN := 500

var fehler := 0
var tab: Dictionary = {}


func _initialize() -> void:
	_lauf.call_deferred()


func _ok(b: bool, was: String) -> void:
	if not b:
		fehler += 1
	print(("gut    " if b else "FEHLER ") + was)


func _kampf(gruppe: String, volk: String, sd: int) -> Mars:
	var skills := {}
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	var monsters := {}
	for mo: Dictionary in tab.monsters:
		monsters[mo.id] = mo
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, volk)
	var hb: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
	var hf: Mars.Fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hb, LEBEN, hb.second, skills)
	hf.max_hp = LEBEN
	hf.hp = LEBEN
	Mars.test_kerbe = true
	var m := Mars.new([hf], Aufruf.gegner(gruppe, monsters, Wuerfel.new(sd)), tab, Wuerfel.new(sd + 1), Wuerfel.new(sd + 2), 0, false, "NORMAL")
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.start(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	return m


func _hat(evs: Array, vorlage: Array, name: String) -> bool:
	return evs.any(func(e: Dictionary) -> bool: return String(e.text).begins_with(String(vorlage[0]).format([name])))


## Bisse gegen einen Helden des [volk]: wie viele treffen, vergiften, abgewehrt werden (Probe, Steinblut)
func _bisse(gruppe: String, volk: String) -> Dictionary:
	var z := {"treffer": 0, "gift": 0, "probe": 0, "steinblut": 0, "staerke": -1.0, "zuege": 0, "zustand": true}
	for i in BISSE:
		var m := _kampf(gruppe, volk, i * 13 + 1)
		var h: Mars.Fighter = m.by_id("hero")
		var g: Mars.Fighter = m.gk.gegner()[0]
		g.gl.plan = {"gross": false, "art": "schlag", "zeigt_gross": false, "ziel": h.id}
		h.status.clear()
		m._log.clear()
		var anteil: Variant = m.gk.auf_held(g, h)
		var evs: Array = m._log.duplicate()
		if anteil == null or float(anteil) == 0.0:     # verfehlt oder ausgewichen
			continue
		z.treffer += 1
		var nm := h.name(0)
		if _hat(evs, Mars.ST_GAINED["POISON"], nm):
			z.gift += 1
			z.staerke = h.gift
			z.zuege = int(h.status.get("POISON", 0))
			z.zustand = z.zustand and (evs[-1].status.get(h.id, {}) as Dictionary).has("POISON")
		elif _hat(evs, Mars.ST_DWARF, nm):
			z.steinblut += 1
		elif _hat(evs, Mars.ST_SHRUGS, nm):
			z.probe += 1
	print("%s gegen %s: %s" % [gruppe, volk, z])
	return z


func _lauf() -> void:
	tab = Tabellen.lade()
	var regel: Dictionary = {}
	for mo: Dictionary in tab.monsters:
		if mo.id == Mars.SPIDER:
			regel = mo
	_ok(String(regel.get("special", "")) == "POISON", "Daten: Sonderregel der Riesenspinne ist Gift")
	var mensch := _bisse("SPINNE", "Mensch")
	_ok(int(mensch.treffer) > 0 and int(mensch.gift) > 0, "Biss vergiftet")
	_ok(int(mensch.probe) > 0, "Abwehrprobe wehrt manches Gift ab")
	_ok(int(mensch.gift) + int(mensch.probe) == int(mensch.treffer), "jeder Biss, der trifft: Gift oder Abwehr")
	_ok(is_equal_approx(float(mensch.staerke), float(regel.get("gift", 1.0))), "Stärke des Gifts aus den Daten")
	_ok(bool(mensch.zustand), "Meldung trägt den Zustand (Zeichen an der Figur)")
	var tier := _bisse("CENTIPEDES", "Mensch")
	_ok(int(mensch.zuege) == int(tier.zuege) and int(tier.zuege) > 0, "Dauer wie beim Riesen-Hundertfüßer")
	var zwerg := _bisse("SPINNE", "Zwerg")
	_ok(int(zwerg.steinblut) > 0, "Steinblut des Zwergs wirkt")

	# Schaden je Zug und Kräutertrank
	var m := _kampf("SPINNE", "Mensch", 5)
	var h: Mars.Fighter = m.by_id("hero")
	var sp: Mars.Fighter = m.gk.gegner()[0]
	for i in BISSE:
		if h.status.has("POISON"):
			break
		m._foe_wounds(sp, h)
	m._log.clear()
	var vor := h.hp
	m._tick(h)
	_ok(h.hp < vor and _hat(m._log, Mars.ST_HURTS["POISON"], h.name(0)), "Gift zehrt zu Beginn des Zugs, mit Zeile")
	var kraut := ""
	for id: String in m.items:
		if bool(m.items[id].get("cures", false)):
			kraut = id
	m._foe_wounds(sp, h)
	h.status["POISON"] = maxi(1, int(h.status.get("POISON", 0)))
	m.potions[kraut] = 1
	m._log.clear()
	m._drink(h, kraut, h)
	_ok(kraut != "" and not h.status.has("POISON") and _hat(m._log, Mars.MSG532_CURED, h.name(0)), "Kräutertrank nimmt das Gift (%s)" % kraut)

	# das Netz allein vergiftet nicht
	var netz_gift := 0
	for i in 20:
		var n := _kampf("SPINNE", "Mensch", i * 11 + 1)
		n.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}], func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
		netz_gift += 1 if n.by_id("hero").status.has("POISON") else 0
	_ok(netz_gift == 0, "Netz vergiftet nicht")

	# Ansage des Bisses und ihr Tipp ([1057.ansage.poison_claws])
	var a: Dictionary = m.gk._absicht({"gross": false, "zeigt_gross": false, "art": "schlag"}, false, Mars.SPIDER)
	_ok(String(a.id) == "poison_claws" and String((Tips.INTENTS.get(a.id, [""]) as Array)[0]).contains("vergiften"), "Ansage des Bisses: %s, Tipp nennt das Gift" % a.name[0])
	print("SPINNEGIFT334 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
