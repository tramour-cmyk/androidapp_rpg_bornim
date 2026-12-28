class_name Schleichen
extends RefCounted
# Schleichen auf der Gebietskarte (Chef 28.12.2026, 15:46: „Ja, beides, Schleichen und Wurfmesser vor der Veröffentlichung“; Plan
# docs/STORY-K1-FERTIGKEITEN.md 1). Der Spieler schaltet um (spiel.gd schleichen_um), der Held geht geduckt und langsamer (held.gd).
# Ein Gegner, der ihn sieht, horcht erst auf: er bleibt stehen, dreht sich hin, das Herz schlägt; hält der Held an oder weicht er
# aus, beruhigt er sich wieder, sonst jagt er (herde.gd). Wer vorher angreift, beginnt den Kampf. Alle Zahlen in werte.json „welt“
# „schleichen“, nichts steht im Spielstand.

const FERTIGKEIT := "Schleichen"
const KLIRRT := {"de": "Schwere Rüstung: darin kannst du nicht schleichen.", "en": "Heavy armor: you cannot sneak in it."}   # [870.14.ding.klirrt]

static func werte() -> Dictionary: return BrsHeld.welt()["schleichen"]

## warum er jetzt nicht schleichen kann (Text), sonst ""
static func hindernis(hw: BrsHeld) -> String:
	return Sprache.t(KLIRRT) if klirrt(hw.ruestung()) else ""

static func klirrt(ruestung: String) -> bool: return ruestung == "Schwere Rüstung"

## Bosse sind wachsam ([423.kampf.schleichen]): sie bemerken wie ohne Schleichen und lassen sich nicht überraschen
static func wachsam(art: String) -> bool: return art in werte()["wachsam"]

## Winkel (Grad) zwischen dem Blick eines Gegners bei [von] mit Drehung [gedreht] und dem Helden bei [held]
static func winkel(von: Vector3, gedreht: float, held: Vector3) -> float:
	return rad_to_deg(absf(angle_difference(gedreht, atan2(held.x - von.x, held.z - von.z))))

## So weit (Kacheln) sieht ihn ein Gegner, der sonst [weit] Kacheln weit sieht: nach Blickwinkel, Fertigkeit und ob er stillhält
static func reichweite(weit: float, grad: float, fertigkeit: int, geht: bool) -> float:
	var w := werte()
	var seite: String = "vorn" if grad <= float(w["vorn_grad"]) else ("hinten" if grad >= float(w["hinten_grad"]) else "seite")
	var r := weit * float(w[seite]) * (1.0 - float(w["je_fertigkeit"]) * fertigkeit) * (1.0 if geht else float(w["still"]))
	return maxf(r, minf(weit, float(w["vor_der_nase"]))) if seite == "vorn" else r     # dicht vor ihm hilft kein Können und kein Stillhalten

## Verdacht (0 bis 1) nach [ms]: wächst, solange er ihn sieht, von vorn schneller; sonst vergisst er langsam
static func verdacht(vor: float, ms: float, sieht: bool, grad: float, fertigkeit: int) -> float:
	var w := werte()
	var je := ms / (float(w["verdacht_ms"]) + float(w["verdacht_je_fertigkeit_ms"]) * fertigkeit)
	if not sieht: return maxf(0.0, vor - je * float(w["vergessen"]))
	return minf(1.0, vor + je * (float(w["vorn_eile"]) if grad <= float(w["vorn_grad"]) else 1.0))
