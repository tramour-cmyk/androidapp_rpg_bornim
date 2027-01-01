class_name Flicken
extends RefCounted
# K1-075 (gebilligt 11.11. „954a.3“): der Held flickt seine Metallsachen selbst am Amboss vor Borins ausgebrannter Schmiede, ohne Gold, je
# Schlag ein Ring (bratring.gd wie beim Braten und Brauen). STORY-K1-FERTIGKEITEN.md „Schmiedelehrling“. Zahlen werte.json „welt“
# „flicken“, Werkstoff und Rang je Art „wirtschaft“ „ausruestung“, Raenge „reparatur“ „rang_ab“.
# K1-141 (Chef 01.01., 19:26: „Jeder kann alles machen in diesem Spiel.“, 👍 454514487 und 454514490; ersetzt „nur Leute, die halt
# Schmiedelehrling sind“ vom 31.12.): der Lehrling darf sofort, jeder andere, sobald Borin ihm davon erzählt hat. Misslingt es, ist das
# Stück eine Stufe schlechter und gesperrt, bis Borin es richtet (reparatur.gd).

# die Wortlaute ohne Borin: am Amboss draussen steht er nicht dabei
const GUT := [["Du schreckst das Eisen ab. Es zischt, und es hält.", "You quench the iron. It hisses, and it holds."]]
const DANEBEN := [["Der Hammer rutscht ab. Jetzt ist es schlimmer als vorher. Das kann nur noch Borin richten.", "The hammer slips. Now it's worse than before. Only Borin can put this right."],
	["Ein Schlag zu viel, das Eisen verzieht sich. Bring es zu Borin.", "One blow too many, and the iron warps. Take it to Borin."],
	["Daneben. Der Riss läuft weiter. Hier hilft nur noch Borin.", "A miss. The crack runs on. Only Borin can help now."]]
const LEICHT := [["Ein paar Schläge, und es sitzt.", "A few blows, and it's done."]]
# Chef 31.12., 👍 454514464
const ZU_SCHWER := {"de": "Daran verdirbst du mehr, als du rettest. Noch.", "en": "You'd ruin more than you'd save. For now."}
const GESPERRT := {"de": "Daran hast du genug verdorben. Das muss Borin richten.", "en": "You've ruined enough of this one. Borin has to put it right."}
const HINWEIS := {"de": "Misslingt es, wird es schlimmer.", "en": "If it fails, it gets worse."}   # vor dem ersten Schlag
# wer nicht am Amboss arbeiten darf, sieht ihn an
const ANSEHEN := [["Borins Amboss. Das Haus ist verbrannt, er nicht.", "Borin's anvil. The house burned down. The anvil didn't."],
	["Kaltes Eisen, voller Ruß. Borin wüsste, wie man darauf schlägt.", "Cold iron, thick with soot. Borin would know how to strike it."],
	["Der Amboss hat das Feuer überstanden. Borin lässt hier bestimmt nicht jeden ran.", "The anvil survived the fire. Borin surely won't let just anyone near it."]]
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

const GESAGT := "amboss_gesagt"   # Flagge: Borin hat vom Amboss erzählt (geschichte.gd mit_amboss)
static func lehrling(hw: BrsHeld) -> bool: return hw != null and hw.herkunft == String(w()["herkunft"])
## der Lehrling sofort, jeder andere nach Borins Satz
static func darf(hw: BrsHeld, z: Zustand) -> bool: return lehrling(hw) or z.has(GESAGT)
static func kann(hw: BrsHeld, z: Zustand) -> bool: return darf(hw, z) and not stuecke(hw, z).is_empty()
## was er liest, wenn er den Amboss antippt und dort nichts zu tun hat
static func ansehen(hw: BrsHeld, z: Zustand) -> String: return Sprache.t(NICHTS) if darf(hw, z) else Rast._wortlaut(z, "k1_141.amboss", ANSEHEN)

## Die Sperre steht als Flagge mit der Kennung des Stücks im Spielstand: sie übersteht Anlegen, Verkauf und Rückkauf, und zwei gleiche
## Stücke bleiben zwei
static func _sperre(g: Dictionary) -> String: return "verdorben_%d" % int(g.get("uid", 0))
static func gesperrt(z: Zustand, g: Dictionary) -> bool: return z.has(_sperre(g))
static func entsperre(z: Zustand, g: Dictionary) -> void: z.flaggen.erase(_sperre(g))
static func zu_schwer(hw: BrsHeld, g: Dictionary) -> bool: return rang(g) > BrsFertigkeit.rang(hw.fertigkeit("Schmieden"))
## unter seinem Rang: ohne Ring, uebt nichts
static func leicht(hw: BrsHeld, g: Dictionary) -> bool: return rang(g) < BrsFertigkeit.rang(hw.fertigkeit("Schmieden"))
## so viele Schlaege (Ringe) braucht das Stueck, nach seinem Zustand
static func schlaege(g: Dictionary) -> int: return int(w()["schlaege"][Abnutzung.stufe(g)])
static func ring(hw: BrsHeld) -> float: return float(w()["ring_ms"]) + float(w()["ring_je_schmieden"]) * hw.fertigkeit("Schmieden")
static func fenster(hw: BrsHeld) -> float: return float(w()["fenster_ms"]) + float(w()["fenster_je_schmieden"]) * hw.fertigkeit("Schmieden")

## misslungen: eine Zustandsstufe schlechter (Punkte der Stufe aus werte.json „ersatz_punkte“), höchstens Defekt, und gesperrt
static func _verdirb(z: Zustand, g: Dictionary) -> void:
	if int(g.get("uid", 0)) <= 0: g["uid"] = z.neue_uid()
	g["haltbar"] = float(Abnutzung.w()["ersatz_punkte"][Abnutzung.STUFEN[mini(Abnutzung.stufe(g) + 1, Abnutzung.STUFEN.size() - 1)]])
	z.setze(_sperre(g))

## Ausgang: gelungen makellos und einmal geuebt, misslungen schlechter und gesperrt; der Satz dazu
static func fertig(z: Zustand, hw: BrsHeld, g: Dictionary, gut: bool) -> String:
	if not gut:
		_verdirb(z, g)
		return Rast._wortlaut(z, "954a.4.borin.daneben", DANEBEN)
	var l := leicht(hw, g)
	if not l: z.uebe("Schmieden", float(w()["uebung"][rang(g)]))
	g.erase("haltbar")
	var t := Rast._wortlaut(z, "954a.4.borin.leicht", LEICHT) if l else Rast._wortlaut(z, "954a.4.borin.geflickt", GUT)
	var auf := z.fert_notiz()
	return t + ("\n" + auf if auf != "" else "")
