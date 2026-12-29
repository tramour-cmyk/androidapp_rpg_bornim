class_name Schleichen
extends RefCounted
# Schleichen auf der Gebietskarte (Chef 28.12.2026, 15:46: „Ja, beides, Schleichen und Wurfmesser vor der Veröffentlichung“; Plan
# docs/STORY-K1-FERTIGKEITEN.md 1). Der Spieler schaltet um (spiel.gd schleichen_um), der Held geht geduckt und langsamer (held.gd).
# Ein Gegner, der ihn sieht, horcht erst auf: er bleibt stehen, dreht sich hin, das Herz schlägt, über ihm steht ein weißes „!“. Verliert
# er ihn aus der Sicht, beruhigt er sich wieder. Ist der Verdacht voll, hat er ihn entdeckt: das Zeichen wird rot, und nach horchen_ms
# jagt er, wenn er ihn dann noch sieht; wer nie jagt, geht wieder seiner Wege (herde.gd). Wer vor der Entdeckung angreift, beginnt den
# Kampf. Alle Zahlen in werte.json „welt“ „schleichen“, nichts steht im Spielstand.

const FERTIGKEIT := "Schleichen"
const KLIRRT := {"de": "Schwere Rüstung: darin kannst du nicht schleichen.", "en": "Heavy armor: you cannot sneak in it."}   # [870.14.ding.klirrt]
## was die Zeichen über den Gegnern heißen, einmal je Spielstand beim ersten Schleichen (Chef 29.12., 16:36); wortgetreu aus
## docs/STORY-SCHLEICHEN-ZEICHEN.md [954a.5.hinweis]
const HINWEIS := {"de": "Weißes Ausrufezeichen: Ein Gegner ahnt etwas. Rotes: Er hat dich entdeckt. Greifst du vorher an, bist du zuerst am Zug.",
	"en": "White exclamation mark: a foe suspects something. Red: you are found. Attack before that and you act first."}
const HINWEIS_FLAGGE := "kampf_hinweis_zeichen"     # im Spielstand (Zustand.flaggen) wie die Kampfhinweise (836); das Testmenü setzt sie mit zurück

static func werte() -> Dictionary: return BrsHeld.welt()["schleichen"]

## Wer hat die Schleichtaste? Jeder: alle Helden können schleichen und werden durch Übung besser (Chef 28.12., 20:10)
static func hat(_hw: BrsHeld) -> bool: return true

## warum er jetzt nicht schleichen kann (Text), sonst ""
static func hindernis(hw: BrsHeld, z: Zustand) -> String:
	if klirrt(hw.ruestung()): return Sprache.t(KLIRRT)
	# unter Last ist er zu laut (Chef 10.12., 07:32); Anzeige wie in der Tasche [2.9.last]: „Last 41 / 40“
	return "%s %s" % [Menue.last_wort(), Tragkraft.anzeige(hw, z)] if Tragkraft.last(hw, z) > Tragkraft.grenze(hw, z) else ""

## So auffällig ist sein Körper: Volk und Statur (Chef 16.12., 11:15: ein Halbling schleicht anders als ein Orkstämmiger)
static func koerper(volk: String, statur: String) -> float:
	return float(werte()["volk"].get(volk, 1.0)) * float(werte()["statur"].get(statur, 1.0))

## Was der Held kann, samt Ausrüstung und mal dem Gewinn seines Volks je Punkt (volk_gewinn; wer dort fehlt, gewinnt voll)
static func koennen(hw: BrsHeld) -> int:
	return roundi((hw.fertigkeit(FERTIGKEIT) + hw.fertigkeit_bonus(FERTIGKEIT)) * float(werte()["volk_gewinn"].get(hw.volk, 1.0)))

## Im Dunkeln ohne eigenes Licht sieht ihn schlechter, wer keine Nachtsicht hat
static func licht(art: String, dunkel: bool, leuchtet: bool) -> float:
	return float(werte()["nacht"]) if dunkel and not leuchtet and not art in werte()["nachtsicht"] else 1.0

## Bäume und Mauern zwischen [a] und [b] verdecken ihn; die Felder der beiden selbst zählen nicht
static func verdeckt(karte: Karte, a: Vector3, b: Vector3) -> bool:
	var ka := karte.pos_kachel(a)
	var kb := karte.pos_kachel(b)
	var n := maxi(1, ceili(a.distance_to(b) / Karte.TS * float(werte()["sicht_proben_je_feld"])))
	for i in range(1, n):
		var k := karte.pos_kachel(a.lerp(b, float(i) / n))
		if k != ka and k != kb and String(karte.kacheln.get(karte.zeichen(k), {}).get("name", "")) in werte()["verdeckt"]: return true
	return false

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
