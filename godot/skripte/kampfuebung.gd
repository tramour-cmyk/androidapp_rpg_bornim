class_name Kampfuebung
extends RefCounted
# 471 (Chef 09.11., 20:54: „471 A“): Fertigkeiten steigen durch Tun, im Kampf. Hoert die Meldungen des MARS mit (mars.listener, wie der
# Kampfort) und zaehlt, welche Fertigkeit der Held benutzt hat, wie die Simulation 444 (tools/sim444/sim.py kampf: Treffer mit der
# Waffe uebt die Waffe, Treffer mit einem Zauber dessen Schule, ein Treffer auf den Helden Ruestung und Schild, ein Fehlschlag gegen ihn
# seine Abwehr). Gutgeschrieben wird erst am Kampfende und nur nach einem Sieg (Votum 471 A: Rundenablauf unberuehrt), danach die
# Bewaehrungsprobe (BrsFertigkeit.nach_sieg). Uebung je Schlag sichtbar im Kampf uebernimmt Jerry nach t272.

const BrsKampf = preload("res://regeln/brs_kampf.gd")
const Mars = preload("res://regeln/mars.gd")

## Schule des Zaubers mit Schaden, dessen Bild [fx] ist (mars.gd ZAUBER_FX), aus werte.json „zauber“; "" ohne einen solchen. Bello
## 25.12.: vorher stand die Schule hier je Bild, und der Gleißstrahl (Heilmagie, DESIGN-BRS.md) übte Evokation
static func schule_von(fx: String) -> String:
	for s: String in Mars.ZAUBER_FX:
		if String(Mars.ZAUBER_FX[s]) == fx:
			var z: Dictionary = BrsKampf.w()["zauber"].get(String(Mars.ZAUBER[s]), {})
			if z.has("schaden"):
				return str(z["schule"])
	return ""

## Zauber ohne Schaden, die beim Wirken ihre Schule üben, wie tools/sim444/sim.py kampf (Bannschild, Wundsegen): einmal je Wirken,
## mit der Stufe des Gegners, und nur, wenn der Zauber wirkt (mars.gd _brs_wirke: Wundsegen heilt, Bannschild zum ersten Mal).
## Arkanhaut und Beistand nach derselben Regel wie der Bannschild: beim ersten Wirken im Kampf (Bello 25.12.). Bello 25.12.: vorher stiegen Heil- und Schutzmagie nie (Heilung hing am Feld „cls“, das das Blatt des
## Helden nicht hat; Bannschild meldet im Kampf nichts). Die Schule steht in werte.json „zauber“
const WIRKEN_UEBT := ["Z_WUND", "Z_BANN", "Z_HAUT", "Z_BEISTAND"]

## Spähen übt, wer am Gegner etwas Neues erkennt (DESIGN-BRS.md 8 „steigt nur, wenn wirklich etwas Neues entdeckt wird“; 954a.3, Chef
## 11.11.: je Entdecktem einmal): das Merkmal, das seinen Namen im Kampf begleitet (kampf_ui.gd merkmal_name, ab Lesestufe 1)
const SPAEHEN := "Spähen"

var zaehler := {}     # "Fertigkeit|Gegnerstufe" -> Benutzungen
var erkannt := {}     # Kennung des Gegners -> sein Merkmal hat Spähen schon geübt
var gewirkt_gezaehlt := {}     # Zauber aus WIRKEN_UEBT -> wie oft schon gezählt (mars.gd Fighter.gewirkt)
var gegner_hoechst := 0
var erschlichen := false     # der Held kam unbemerkt heran: Schleichen ist geübt (spiel.gd schleichen_geuebt), zählt hier nur für die Probe

## Eine Meldung (mars._say) mit dem, was in dem Augenblick gilt; [mars] fuer Kaempfer und Waffe in der Hand, [daten] der Held nach BRS
func hoere(e: Dictionary, mars, daten := {}) -> void:
	var held = mars.find("hero")
	if held == null: return
	var b: Dictionary = held.b if not (held.b as Dictionary).is_empty() else BrsKampf.held(held.hero, daten)
	for f in mars.all:
		if f.side == "FOES" and f.monster != null: gegner_hoechst = maxi(gegner_hoechst, stufe_von(f))
		if not erkannt.has(f.id) and erkennt(held.b, f, mars):
			erkannt[f.id] = true
			var ks := "%s|%d" % [SPAEHEN, stufe_von(f)]
			zaehler[ks] = int(zaehler.get(ks, 0)) + 1
	var ziel = mars.find(str(e.get("target", ""))) if e.get("target") != null else null
	var wer = mars.find(str(e.get("actor", ""))) if e.get("actor") != null else null
	var wt = held.weapon()
	var lage := {"waffe": BrsKampf.waffe_von(wt if wt != null else held.hero.main), "in_hand": held.schild_in_hand(),
		"art": str(wer.b.get("art", "fern" if wer.ranged() else "nah")) if wer != null and wer.monster != null else "nah",
		"feind": wer != null and wer.side == "FOES"}
	for s: String in WIRKEN_UEBT:
		var neu := int(held.gewirkt.get(s, 0)) - int(gewirkt_gezaehlt.get(s, 0))
		if neu > 0:
			gewirkt_gezaehlt[s] = int(held.gewirkt[s])
			var kw := "%s|%d" % [str(BrsKampf.w()["zauber"][mars.ZAUBER[s]]["schule"]), gegner_hoechst]
			zaehler[kw] = int(zaehler.get(kw, 0)) + neu
	var gs := stufe_von(ziel) if wer == held else (stufe_von(wer) if wer != null else 0)
	for f in benutzt(e, b, lage):
		var k := "%s|%d" % [f, gs]
		zaehler[k] = int(zaehler.get(k, 0)) + 1

## zeigt der Kampf dem Helden mit dem Blatt [b] ein Merkmal des Gegners [f]? Dieselbe Frage wie kampf_ui.gd merkmal_name
static func erkennt(b: Dictionary, f: Variant, mars: Variant) -> bool:
	return not b.is_empty() and f.side == "FOES" and f.b is Dictionary and (f.b as Dictionary).has("merkmal") \
		and Mars.Kerbe.lesestufe(b, mars.merkmal_art(f), false) > 0

static func stufe_von(f) -> int:
	if f == null or f.monster == null: return 0
	var s := Brs.stufe(str(f.monster.id))
	return s if s > 0 else int(f.monster.get("level", 1))

## Welche Fertigkeiten eine Meldung uebt (ohne Kaempfer, fuer den Test): [b] BrsKampf.held, [lage] {waffe, in_hand, art, feind}
static func benutzt(e: Dictionary, b: Dictionary, lage: Dictionary) -> Array:
	var roll = e.get("roll")
	var wurf: bool = roll is Array and (roll as Array).size() > 4 and str(roll[0]) in ["ATTACK", "BRS"]
	var schaden := int(e.get("damage", 0))
	var spell = e.get("spell")
	if str(e.get("cue")) == "INTIMIDATE":     # 841: den Späher verjagen, gelungen oder nicht (Mars._einschuechtern)
		return ["Einschüchtern"] if e.get("actor") == "hero" else []
	if str(e.get("cue")) == "HEAL":     # Wundsegen zählt beim Wirken (hoere, WIRKEN_UEBT), nicht über die Meldung
		return []
	if e.get("actor") == "hero" and e.get("target") != null and e.get("target") != "hero":
		if not (schaden > 0 or (wurf and bool(roll[4]))): return []
		if e.has("zauber"):     # Zauber, den der Kerbenkampf selbst rechnet (Funkenpfeil): die Meldung trägt seine Kennung statt des Bilds
			return [str(BrsKampf.w()["zauber"][Mars.ZAUBER[str(e["zauber"])]]["schule"])]
		if spell != null: return [schule_von(str(spell))] if schule_von(str(spell)) != "" else []
		return [str(lage["waffe"])]
	if e.get("target") == "hero" and bool(lage.get("feind", false)):
		if schaden > 0:
			var r := []
			var rs = BrsKampf.w()["ruestungen"].get(str(b.get("ruestung", "keine")), {}).get("fertigkeit")
			if rs != null: r.append(str(rs))
			if bool(b.get("schild", false)) and bool(lage["in_hand"]): r.append("Schild")
			return r
		if wurf:
			return [str(BrsKampf.held_abwehr(b, str(lage["art"]), str(lage["waffe"]), bool(lage["in_hand"]))[0])]
	return []

## Am Kampfende: [ende] „WON“ schreibt die Uebung gut und prueft die Bewaehrung. [s] BrsFertigkeit-Stand, [h] Brs-Stand (Heldenstufe).
## Ereignisse wie BrsFertigkeit.uebe.
func gutschreiben(ende: String, s: Dictionary, h: Dictionary) -> Array:
	var ev := []
	if ende != "WON": return ev
	var namen := [Schleichen.FERTIGKEIT] if erschlichen else []
	var keys := zaehler.keys()
	keys.sort()
	for k in keys:
		var t := str(k).split("|")
		for i in int(zaehler[k]):
			ev.append_array(BrsFertigkeit.uebe(s, h, t[0], int(t[1])))
		if not namen.has(t[0]): namen.append(t[0])
	ev.append_array(BrsFertigkeit.nach_sieg(s, h, namen, gegner_hoechst))
	return ev

## Zum ersten Mal geübt (DESIGN-BRS.md 3); Mehrzahl und Englisch stehen in keiner Quelle, Vorschlag
const NEU := {"de": "Neue Fertigkeit: ", "en": "New skill: "}
const NEUE := {"de": "Neue Fertigkeiten: ", "en": "New skills: "}

## Die kurze Notiz nach dem Kampf: je gestiegene Fertigkeit „Bogen ↑ 12“, in der Reihenfolge des Steigens; danach einmal
## „Neue Fertigkeit: Schleichen“, mehrere mit Komma (der erste Kampf bringt bis zu drei), ohne Wert wie in der Quelle.
## Ein Name aus zwei Wörtern bricht nicht um („Leichte Rüstung“, geschütztes Leerzeichen)
static func notiz(ev: Array) -> String:
	var hoch := {}
	var neu := []
	var folge := []
	for e in ev:
		var f := str(e["fert"])
		if str(e["art"]) == "neu":
			if not neu.has(f): neu.append(f)
		elif str(e["art"]) == "auf":
			if not folge.has(f): folge.append(f)
			hoch[f] = int(e["wert"])
	var fert := func(f: String) -> String: return ErschaffungBrs.fert_name(f).replace(" ", "\u00a0")
	var teile := folge.filter(func(f): return not neu.has(f)).map(func(f): return "%s ↑ %d" % [fert.call(f), hoch[f]])
	if not neu.is_empty(): teile.append(Sprache.t(NEU if neu.size() == 1 else NEUE) + ", ".join(neu.map(fert)))
	return "  ·  ".join(teile)
