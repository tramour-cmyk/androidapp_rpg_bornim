class_name Flicken
extends RefCounted
# K1-075 (gebilligt 11.11. „954a.3“, Chef 31.12., 20:57: „schmieden können halt dann nur Leute, die halt Schmiedelehrling sind“): der
# Schmiedelehrling flickt seine Metallsachen selbst am Amboss vor Borins ausgebrannter Schmiede, ohne Gold, je Schlag ein Ring (bratring.gd wie beim Braten und Brauen). STORY-K1-FERTIGKEITEN.md „Schmiedelehrling“. Zahlen werte.json „welt“
# „flicken“, Werkstoff und Rang je Art „wirtschaft“ „ausruestung“, Raenge „reparatur“ „rang_ab“.

# die Wortlaute ohne Borin: am Amboss draussen steht er nicht dabei
const GUT := [["Du schreckst das Eisen ab. Es zischt, und es hält.", "You quench the iron. It hisses, and it holds."]]
const DANEBEN := [["Der Hammer prallt ab. Das Stück bleibt, wie es war.", "The hammer glances off. The piece stays as it was."]]
const LEICHT := [["Ein paar Schläge, und es sitzt.", "A few blows, and it's done."]]
# Chef 31.12., 👍 454514464
const ZU_SCHWER := {"de": "Daran verdirbst du mehr, als du rettest. Noch.", "en": "You'd ruin more than you'd save. For now."}
const NICHTS := {"de": "Der Amboss ist kalt. Du hast nichts, was ihn braucht.", "en": "The anvil is cold. You have nothing that needs it."}

static func w() -> Dictionary: return BrsHeld.welt()["flicken"]

## Art des Stuecks in „ausruestung“: Waffengruppe, Schild oder Ruestung nach Gewicht; "" ohne (Fokus)
static func art(g: Dictionary) -> String:
	var k := Katalog.eintrag(String(g.get("base", "")))
	match String(k.get("art", "")):
		"waffe": return String(k["gruppe"])
		"schild": return "Schild"
		"ruestung": return String((w()["gewicht"] as Dictionary).get(String(k["form"]["gewicht"]), w()["gewicht"]["_sonst"]))
	return ""

static func _daten(g: Dictionary) -> Dictionary: return (BrsHeld.lade()["wirtschaft"]["ausruestung"] as Dictionary).get(art(g), {})

## Metall: Ruestung nach ihrem Werkstoff im Katalog, Waffen und Schilde nach ihrer Art, ohne die hoelzernen
static func metall(g: Dictionary) -> bool:
	var id := String(g.get("base", ""))
	var stoff: Variant = Katalog.eintrag(id).get("material")
	if stoff != null: return (w()["metall"] as Array).has(String(stoff))
	return String(_daten(g).get("material", "")) == "Metall" and not (w()["holz"] as Array).has(id)

## Rang, den das Stueck verlangt (0 Anfaenger …); ein Meisterwerk mindestens Meister (DESIGN-BRS.md)
static func rang(g: Dictionary) -> int:
	var namen: Array = (Reparatur.w()["rang_ab"] as Dictionary).keys()
	var r := namen.find(String(_daten(g).get("rang", namen[0])))
	return maxi(r, namen.find(String(w()["meisterwerk_rang"]))) if Beute.guete_von(g) >= int(w()["meisterwerk_guete"]) else r

## was er selbst flicken koennte: Metall, nicht makellos, nichts Magisches
static func stuecke(hw: BrsHeld, z: Zustand) -> Array:
	return Reparatur.alle_stuecke(hw, z).filter(func(g: Dictionary) -> bool: return Abnutzung.nutzt_ab(g) and Abnutzung.stufe(g) > 0 and metall(g) and not Reparatur.magisch(g))

## der Schmiedelehrling; für alle anderen ist der Amboss nur ein Ding im Weg
static func lehrling(hw: BrsHeld) -> bool: return hw != null and hw.herkunft == String(w()["herkunft"])
static func kann(hw: BrsHeld, z: Zustand) -> bool: return lehrling(hw) and not stuecke(hw, z).is_empty()
static func zu_schwer(hw: BrsHeld, g: Dictionary) -> bool: return rang(g) > BrsFertigkeit.rang(hw.fertigkeit("Schmieden"))
## unter seinem Rang: ohne Ring, uebt nichts
static func leicht(hw: BrsHeld, g: Dictionary) -> bool: return rang(g) < BrsFertigkeit.rang(hw.fertigkeit("Schmieden"))
## so viele Schlaege (Ringe) braucht das Stueck, nach seinem Zustand
static func schlaege(g: Dictionary) -> int: return int(w()["schlaege"][Abnutzung.stufe(g)])
static func ring(hw: BrsHeld) -> float: return float(w()["ring_ms"]) + float(w()["ring_je_schmieden"]) * hw.fertigkeit("Schmieden")
static func fenster(hw: BrsHeld) -> float: return float(w()["fenster_ms"]) + float(w()["fenster_je_schmieden"]) * hw.fertigkeit("Schmieden")

## Ausgang: gelungen makellos und einmal geuebt, daneben bleibt das Stueck, wie es war; der Satz dazu
static func fertig(z: Zustand, hw: BrsHeld, g: Dictionary, gut: bool) -> String:
	if not gut: return Rast._wortlaut(z, "954a.4.borin.daneben", DANEBEN)
	var l := leicht(hw, g)
	if not l: z.uebe("Schmieden", float(w()["uebung"][rang(g)]))
	g.erase("haltbar")
	var t := Rast._wortlaut(z, "954a.4.borin.leicht", LEICHT) if l else Rast._wortlaut(z, "954a.4.borin.geflickt", GUT)
	var auf := z.fert_notiz()
	return t + ("\n" + auf if auf != "" else "")
