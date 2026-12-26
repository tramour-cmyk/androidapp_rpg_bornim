class_name Tragkraft
extends RefCounted
# 2.9 Tragkraft (DESIGN-BRS.md 10, E 41; Chef 06.12.): Kraft bestimmt, wie viel der Held traegt; der Nimmersatt-Beutel hebt die Grenze;
# wer mehr traegt, geht unterwegs langsamer (Gehen und Rennen), aufnehmen kann er trotzdem; im Kampf ohne Wirkung.
# Alle Zahlen in werte.json „tragkraft“; Abweichung je Stueck nur mit Spalte „last“ im Gegenstandskatalog.

static func t() -> Dictionary: return BrsHeld.lade().get("tragkraft", {})

## Grenze: grund + je_kraft x Kraft (mit Uebung und Ausruestung), mit Nimmersatt-Beutel in der Tasche + nimmersatt
static func grenze(hw: BrsHeld, z: Zustand) -> int:
	var d := t()
	var g := int(d.get("grund", 0)) + int(d.get("je_kraft", 0)) * hw.wert("kraft")
	if z != null and z.anzahl(String(d.get("nimmersatt_id", ""))) > 0: g += int(d.get("nimmersatt", 0))
	return g

## Last eines Dings nach Kennung im Gegenstandskatalog (Tasche, Grundform einer Ausruestung); unbekannt: 0
static func last_von(id: String) -> float:
	var k := Katalog.eintrag(id)
	if k.is_empty(): return 0.0
	if k.get("last") != null: return float(k["last"])
	if k.get("grundform") != null: return last_von(String(k["grundform"]))   # Einzelstueck wie seine Grundform
	var d := t()
	var art := String(k.get("art", ""))
	var platz: Variant = k.get("platz")
	if art == "ruestung" and BrsHeld.daten()["grundformen"].has(id):
		var gew := String(BrsHeld.grundform(id).get("gewicht", "NONE"))
		if gew != "NONE": return float(d["last_ruestung"]["oberkoerper" if platz == "oberkoerper" else "teil"].get(gew, 0))
	if platz == null and k.get("material") != null and d["last_stoff"].has(String(k["material"])):
		return float(d["last_stoff"][String(k["material"])])
	var la: Dictionary = d.get("last_art", {})
	if art == "waffe": return float(la.get("waffe_" + String(platz), 0))
	if la.has(art): return float(la[art])
	return float(la.get(String(platz), 0))

## Last eines Stuecks Ausruestung (Gear: base, unique)
static func last_gear(g: Variant) -> float:
	if not g is Dictionary: return 0.0
	var u: Variant = g.get("unique")
	if u != null and String(u) != "" and String(u) != "false" and Katalog.hat(String(u)): return last_von(String(u))
	return last_von(String(g.get("base", "")))

## alles, was der Held traegt: Tasche, Ausruestung in der Tasche, Angelegtes
static func last(hw: BrsHeld, z: Zustand) -> float:
	var n := 0.0
	if z != null:
		for id: Variant in z.taschen: n += last_von(String(id)) * int(z.taschen[id])
		for g: Variant in z.beutel: n += last_gear(g)
	if hw != null:
		for g: Variant in hw.ausruestung.values(): n += last_gear(g)
		if hw.zweite != null: n += last_gear(hw.zweite)
	return n

## Faktor aufs Tempo unterwegs: 1 bis zur Grenze, darueber Grenze / Last, mindestens tempo_min
static func tempo(last_: float, grenze_: int) -> float:
	if last_ <= grenze_: return 1.0
	return maxf(float(t().get("tempo_min", 1.0)), float(grenze_) / last_)

## wie er unter Last läuft (held.gd last_art): „heute“, „tempo“, „schwer“, „deckel“
static func gang() -> String: return String(t().get("gang", "heute"))

## Anzeige „33 / 55“ (Chef 06.12.: ohne Einheit); aufgerundet, so steht ueber der Grenze nie eine Zahl, die noch passt
static func anzeige(hw: BrsHeld, z: Zustand) -> String:
	return "%d / %d" % [ceili(last(hw, z) - 0.001), grenze(hw, z)]
