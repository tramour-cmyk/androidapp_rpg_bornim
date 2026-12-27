class_name Ansehen
extends RefCounted
# 3.3 Ruf je Person (DESIGN-BRS.md 9; Regel docs/regeln/fortschritt-und-handwerk.md 3). Der Name „Ruf“ gehoert skripte/ruf.gd (das „!“).
# Stufen aus den Daten (Chef 23.12. ueber Sokrates: „B, wie in den Daten“); jeder abgegebene Auftrag vom Anschlagbrett (Flagge
# job_<id>_done, Geber aus texte.json „auftraege“) hebt die Stufe bei seinem Geber um je_auftrag (Chef 23.12., „Nummer 4. Ja.“).
# Nachlass je Stufe beim Kaufen bei Handwerker und Haendler, ein Wert (rabatt). Zahlen in werte.json „wirtschaft“ „ruf“.

static func w() -> Dictionary: return BrsHeld.lade().get("wirtschaft", {}).get("ruf", {})

## hat [wer] einen Ruf? Wer einen Auftrag gibt (nur dort steigen die Punkte); alle anderen zeigen keinen (Bestiarium)
static func gilt(wer: String) -> bool:
	return Auftraege.alle().any(func(j: Dictionary) -> bool: return String(j.get("geber", "")) == wer)

## Rufpunkte des Helden bei [wer]: abgegebene Auftraege dieser Person mal je_auftrag (ohne Spielstand 0)
static func punkte(z: Zustand, wer: String) -> int:
	if z == null: return 0
	var n := 0
	for j: Dictionary in Auftraege.alle():
		if String(j.get("geber", "")) == wer and Auftraege.erledigt(z, j): n += 1
	return n * int(w().get("je_auftrag", 1))

## Stufe zu [n] Punkten, begrenzt auf die erste und letzte Stufe
static func stufe_zu(n: int) -> String:
	var st: Array = w().get("stufen", [])
	return "" if st.is_empty() else String(st[clampi(n, 0, st.size() - 1)])

## Rufstufe des Helden bei [wer]
static func stufe(z: Zustand, wer: String) -> String: return stufe_zu(punkte(z, wer))

## Nachlass beim Kaufen bei [wer] (0 bis 1)
static func rabatt(z: Zustand, wer: String) -> float: return float(w().get("rabatt", {}).get(stufe(z, wer), 0.0))

## ab der zweiten Stufe: Ruf-Gruss, Preissatz, Auskunft (STORY-RUF-K1.md „Ruf (3.3)“)
static func bekannt(z: Zustand, wer: String) -> bool: return stufe(z, wer) != stufe_zu(0)

## steigt die Stufe bei [wer], wenn jetzt ein Auftrag dazukommt? (Meldung „Ruf bei {person} ↑“)
static func steigt(z: Zustand, wer: String) -> bool: return stufe_zu(punkte(z, wer) + int(w().get("je_auftrag", 1))) != stufe(z, wer)
