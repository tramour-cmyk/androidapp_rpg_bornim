class_name Abnutzung
extends RefCounted
# 3.5 Abnutzung (DESIGN-BRS.md 11; Chef 06.12.): jedes Stueck, das laut Gegenstandskatalog (Spalte „zustand“) abnutzt, hat
# Zustandspunkte von 100 („haltbar“ am Stueck, fehlt = 100). Am Kampfende verliert jedes angelegte Stueck je_kampf x Stufenfaktor
# x Guete. Zahlen in werte.json „wirtschaft“ „abnutzung“. Benutzt und Beschaedigt wirkt es schwaecher (leistung, Chef 28.12.); Defekt
# (0 Punkte): das Stueck zaehlt im Kampfblatt nicht (brs_held.gd).

const STUFEN := ["Makellos", "Benutzt", "Beschädigt", "Defekt"]
const GUETE := {-1: "Schlecht", 0: "Normal", 1: "Gut", 2: "Meisterhaft"}

static func w() -> Dictionary: return BrsHeld.lade().get("wirtschaft", {}).get("abnutzung", {})

## Zustandspunkte 0 bis 100
static func punkte(g: Variant) -> float:
	if not g is Dictionary: return 100.0
	return clampf(float(g.get("haltbar", 100)), 0.0, 100.0)

## 0 Makellos, 1 Benutzt, 2 Beschaedigt, 3 Defekt (Grenzen werte.json „zustand_ab“)
static func stufe_von(p: float) -> int:
	var ab: Dictionary = w().get("zustand_ab", {})
	if p >= float(ab.get("Makellos", 90)): return 0
	if p >= float(ab.get("Benutzt", 50)): return 1
	if p > float(ab.get("Defekt", 0)): return 2   # Beschaedigt ab 1 Punkt; Bruchteile darunter auch, defekt erst bei 0
	return 3

static func stufe(g: Variant) -> int: return stufe_von(punkte(g))
static func defekt(g: Variant) -> bool: return g is Dictionary and nutzt_ab(g) and stufe(g) == 3

## „Leistung sinkt“ (Chef 28.12.): Faktor des Zustands auf Grundschaden bzw. Schutzwert (werte.json „leistung“), 1 ohne Abnutzung
static func leistung(g: Variant) -> float:
	return float(w().get("leistung", {}).get(STUFEN[stufe(g)], 1.0)) if nutzt_ab(g) else 1.0

## Guete mal Zustand: der eine Faktor eines getragenen Stuecks, fuer Kampfblatt (brs_held.gd) und Anzeige (beute.gd)
static func faktor(g: Variant) -> float: return Beute.guete_faktor(g) * leistung(g)

## laut Katalog abnutzbar (Einzelstueck nach seinem Eintrag, sonst die Grundform)
static func nutzt_ab(g: Variant) -> bool:
	if not g is Dictionary: return false
	var u: Variant = g.get("unique")
	var id := String(u) if u != null and String(u) != "" and String(u) != "false" and Katalog.hat(String(u)) else String(g.get("base", ""))
	return bool(Katalog.eintrag(id).get("zustand", false))

## Stufenfaktor 1 + (Gegnerstufe - Heldenstufe) / faktor_teiler, zwischen faktor_min und faktor_max
static func stufenfaktor(gegnerstufe: int, heldstufe: int) -> float:
	var d := w()
	return clampf(1.0 + float(gegnerstufe - heldstufe) / float(d.get("faktor_teiler", 5)), float(d.get("faktor_min", 0.05)), float(d.get("faktor_max", 1.5)))

## Punkte, die [g] in einem Kampf verliert
static func verlust(g: Dictionary, gegnerstufe: int, heldstufe: int) -> float:
	var d := w()
	var gname := String(GUETE.get(clampi(int(g.get("guete", 0)), -1, 2), "Normal"))
	return float(d.get("je_kampf", 0)) * stufenfaktor(gegnerstufe, heldstufe) * float(d.get("guete", {}).get(gname, 1.0))

## am Kampfende: alle angelegten Stuecke nutzen ab, die Zweitwaffe nur, wenn der Held mit ihr geschlagen hat, Wurfwaffen nur, wenn er geworfen hat; Rueckgabe die Warnungen [[Marke, Stueck], …] (Wechsel nach Beschaedigt,
## unter warnung_unter)
## [aendern] false: nur vorausrechnen (Siegfenster), die Stuecke bleiben
static func nach_kampf(hw: BrsHeld, gegnerstufe: int, heldstufe: int, aendern := true) -> Array:
	var r: Array = []
	var unter := float(w().get("warnung_unter", 10))
	for g: Variant in hw.ausruestung.values() + ([hw.zweite] if zweite_benutzt() else []):
		if not nutzt_ab(g) or (is_same(g, hw.waffe()) and Beute.grundform(String(g["base"])).has("wuerfe") and not haupt_geworfen()): continue
		var alt := punkte(g)
		var neu := maxf(0.0, alt - verlust(g, gegnerstufe, heldstufe))
		if aendern: g["haltbar"] = snappedf(neu, 0.01)
		if alt >= unter and neu < unter: r.append(["3.5.warn.fast", g])
		elif stufe_von(alt) < 2 and stufe_von(neu) == 2: r.append(["3.5.warn.beschaedigt", g])
	return r

## Zeile einer Warnung ([3.5.warn.…] STORY-AUSRUESTUNG.md, Chef 07.12.: „der Textentwurf passt soweit“) fuer ui.sage
static func warnung(marke: String, g: Dictionary) -> Dictionary:
	var t := {"de": "{ding} ist beschädigt. Lass es bald reparieren.", "en": "{ding} is damaged. Have it repaired soon."}
	if marke == "3.5.warn.fast":
		t = {"de": "{ding} hält nicht mehr lange. Ist es defekt, wirkt es nicht mehr.", "en": "{ding} won't hold much longer. Once broken, it does nothing."}
	return {"text": {"de": t["de"].replace("{ding}", Beute.name(g, "de")), "en": t["en"].replace("{ding}", Beute.name(g, "en"))}}

# ---------------------------------------------------------------- Siegfenster (Chef 07.12. ueber Sokrates 10:05: „erstens machen wir A“)
# Die Warnung steht im Siegfenster als eigene Zeile unter der Beute. Das Siegfenster (kampf/kampfort.gd, baut Kampf ein) fragt nur
# Abnutzung.sieg_zeilen(held) ab; spiel.gd meldet zu Kampfbeginn die Stufen (kampf_beginn) und rechnet am Kampfende ab. Hat das
# Siegfenster die Zeilen gezeigt (gezeigt), entfaellt der Textkasten danach.
static var gegner_stufe := 0
static var held_stufe := 1
static var gezeigt := false
static var _kaempfer: WeakRef = null   # der Held im Kampf (Mars.Fighter), weiss, ob er mit der Zweitwaffe geschlagen hat

## hat der Held in diesem Kampf mit der Zweitwaffe geschlagen (getroffen oder nicht)?
static func zweite_benutzt() -> bool:
	var f: Variant = _kaempfer.get_ref() if _kaempfer != null else null
	return f != null and bool(f.zweite_benutzt)

## hat er mit einer Wurfwaffe als Hauptwaffe geworfen?
static func haupt_geworfen() -> bool:
	var f: Variant = _kaempfer.get_ref() if _kaempfer != null else null
	return f != null and int(f.geworfen[0]) > 0

## spiel.gd zu Kampfbeginn: Stufe des staerksten Gegners und des Helden fuer diesen Kampf, dazu der Held im Kampf
static func kampf_beginn(gegnerstufe: int, heldstufe: int, kaempfer: Variant = null) -> void:
	_kaempfer = weakref(kaempfer) if kaempfer != null else null
	gegner_stufe = gegnerstufe
	held_stufe = heldstufe
	gezeigt = false

## fuer das Siegfenster: null bis n Zeilen {"de": …, "en": …}, was dieser Kampf an Warnungen bringt (vorausgerechnet, nichts geaendert)
static func sieg_zeilen(held: BrsHeld) -> Array:
	if held == null or gegner_stufe <= 0: return []
	var r: Array = []
	for x: Array in nach_kampf(held, gegner_stufe, held_stufe, false): r.append(warnung(String(x[0]), x[1])["text"])
	gezeigt = true
	return r
