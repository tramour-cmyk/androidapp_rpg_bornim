class_name Reparatur
extends RefCounted
# 3.5 Reparatur (DESIGN-BRS.md 11; Chef 06.12.): Borin repariert im Gasthaus ueber das Gespraech „Alles reparieren“: angelegte Stuecke
# und Ausruestung in der Tasche, nichts Magisches (episch, goettlich), auf 100 Punkte; Preis handwerker_anteil des Ladenpreises
# (beute.gd preis), anteilig, weniger Nachlass je Rufstufe (3.3, ansehen.gd). Reparaturset: +set_plus, hoechstens bis
# set_bis. Zahlen in werte.json „wirtschaft“ „reparatur“ und „ruf“.

static func w() -> Dictionary: return BrsHeld.lade().get("wirtschaft", {}).get("reparatur", {})

## alle Stuecke des Helden: angelegt und in der Tasche
static func alle_stuecke(hw: BrsHeld, z: Zustand) -> Array:
	var r: Array = []
	if hw != null:
		for g: Variant in hw.ausruestung.values():
			if g is Dictionary: r.append(g)
		if hw.zweite is Dictionary: r.append(hw.zweite)   # der Platz „Zweitwaffe“
	if z != null:
		for g: Variant in z.beutel:
			if g is Dictionary: r.append(g)
	return r

static func braucht(g: Dictionary) -> bool: return Abnutzung.nutzt_ab(g) and Abnutzung.punkte(g) < 100.0
static func magisch(g: Dictionary) -> bool: return (w().get("nicht_magisch", []) as Array).has(String(g.get("rarity", "COMMON")))

## Preis eines Stuecks auf 100 Punkte (ohne Nachlass, nicht gerundet)
static func preis_stueck(g: Dictionary) -> float:
	return float(Beute.preis(g)) * float(w().get("handwerker_anteil", 0.3)) * (100.0 - Abnutzung.punkte(g)) / 100.0

## Preis eines Stuecks beim Handwerker [wer] in Gold, mit Nachlass der Rufstufe im Spielstand [z] (3.3), aufgerundet
static func preis(g: Dictionary, wer := "borin", z: Zustand = null) -> int:
	return ceili(preis_stueck(g) * (1.0 - Ansehen.rabatt(z, wer)) - 0.0001)

## Angebot des Handwerkers [wer]: {"stuecke": was er repariert, "preis": Summe der Stueckpreise, "magisch": ob Magisches liegen bleibt}
static func angebot(hw: BrsHeld, z: Zustand, wer := "borin") -> Dictionary:
	var st: Array = []
	var summe := 0
	var mag := false
	for g: Dictionary in alle_stuecke(hw, z):
		if not braucht(g): continue
		if magisch(g):
			mag = true
			continue
		st.append(g)
		summe += preis(g, wer, z)
	return {"stuecke": st, "preis": summe, "magisch": mag}

## „Alles reparieren“: zahlt und setzt alles aus dem Angebot auf 100; false, wenn das Gold nicht reicht (dann bleibt alles)
static func alles(hw: BrsHeld, z: Zustand, wer := "borin") -> bool:
	var a := angebot(hw, z, wer)
	if (a["stuecke"] as Array).is_empty() or z.gold < int(a["preis"]): return false
	z.gold -= int(a["preis"])
	for g: Dictionary in a["stuecke"]: _wie_neu(z, g)
	return true

## auf 100, und der Held darf selbst wieder daran (K1-141, flicken.gd)
static func _wie_neu(z: Zustand, g: Dictionary) -> void:
	g.erase("haltbar")
	Flicken.entsperre(z, g)

## ein Stueck (Chef 07.12. ueber Sokrates 11:28: Einzelreparatur): zahlt und setzt es auf 100; false, wenn das Gold nicht reicht
static func einzeln(z: Zustand, g: Dictionary, wer := "borin") -> bool:
	if not braucht(g) or magisch(g) or z.gold < preis(g, wer, z): return false
	z.gold -= preis(g, wer, z)
	_wie_neu(z, g)
	return true

## Reparaturset: welche Stuecke es heben kann (unter set_bis)
static func set_ziele(hw: BrsHeld, z: Zustand) -> Array:
	var bis := float(w().get("set_bis", 50))
	return alle_stuecke(hw, z).filter(func(g: Dictionary) -> bool: return Abnutzung.nutzt_ab(g) and Abnutzung.punkte(g) < bis)

## Reparaturset auf [g]: +set_plus, hoechstens set_bis, ein Set weniger in der Tasche
static func set_flicken(z: Zustand, g: Dictionary) -> void:
	var d := w()
	g["haltbar"] = minf(float(d.get("set_bis", 50)), Abnutzung.punkte(g) + float(d.get("set_plus", 25)))
	z.weg(String(d.get("set_id", "repair_kit")))
