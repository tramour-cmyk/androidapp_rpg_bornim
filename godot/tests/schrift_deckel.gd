extends SceneTree
# Deckel der Handyschrift (Chef im Chat, 28.12., auf die Frage „Soll das Spiel die Handyschrift bei 1,3-fach deckeln?“: „Ja, Deckel
# ist bei 1,3-fach.“; davor: „man kann jetzt nicht für jeden eine Sonderregel einbauen“). Das Spiel liest die Schrift des Handys an
# einer Stelle (skripte/stil.gd _geraet) und begrenzt sie dort auf den Wert aus werte.json „anzeige“ „schrift_hoechstens“.
#  1 der Wert steht in den Daten. 2 Handy 2,0 ergibt denselben Faktor wie Handy 1,3; bis zum Deckel bleibt jeder Wert, wie er ist.
#  3 der Deckel folgt den Daten. 4 die Lesestelle geht durch den Deckel, und sonst liest niemand die Schrift des Handys.
# Das Bild dazu (Handy 2,0 wie 1,3) prüft tests/haltungsbogen_namen.gd an 12 Lagen des Kampfs.
# Ohne Bild, Ende 0 oder 1. Maßgeblich ist die Zeile SCHRIFTDECKEL.
# Aufruf: im Ordner godot mit -s res://tests/schrift_deckel.gd (vorher werte.json in daten/)

const CHEF := 1.3          # Chefwort 28.12.
const HANDY_GROSS := 2.0   # größte Stufe, die stil.gd vom Handy annimmt
const STIL := "res://skripte/stil.gd"

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut    " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _init() -> void:
	var a: Variant = Brs.lade().get("anzeige", {})
	var hat: bool = a is Dictionary and (a as Dictionary).has("schrift_hoechstens")
	pruefe(hat, "werte.json „anzeige“ hat „schrift_hoechstens“")
	var da: bool = FileAccess.get_file_as_string(STIL).contains("static func schrift_vom_handy(")
	pruefe(da, "stil.gd hat die eine Stelle für die Schrift des Handys (schrift_vom_handy)")
	if not hat or not da:
		print("SCHRIFTDECKEL %d Fehler" % fehler)
		quit(1)
		return
	var deckel := float(a["schrift_hoechstens"])
	pruefe(is_equal_approx(deckel, CHEF), "der Deckel ist der des Chefs (%.2f)" % deckel)
	var stil: Object = load(STIL)
	pruefe(is_equal_approx(float(stil.call("schrift_vom_handy", HANDY_GROSS)), float(stil.call("schrift_vom_handy", CHEF))), "Handy 2,0 ergibt denselben Faktor wie Handy 1,3 (%.2f)" % float(stil.call("schrift_vom_handy", HANDY_GROSS)))
	for roh: float in [1.0, 1.15, CHEF]:
		pruefe(is_equal_approx(float(stil.call("schrift_vom_handy", roh)), roh), "Handy %.2f bleibt %.2f" % [roh, roh])
	for roh: float in [1.31, 1.5, HANDY_GROSS]:
		pruefe(is_equal_approx(float(stil.call("schrift_vom_handy", roh)), deckel), "Handy %.2f wird %.2f" % [roh, deckel])
	a["schrift_hoechstens"] = 1.15
	pruefe(is_equal_approx(float(stil.call("schrift_vom_handy", HANDY_GROSS)), 1.15), "Deckel in den Daten gesenkt: die Schrift folgt")
	a["schrift_hoechstens"] = deckel
	# am Rechner gibt es kein Handy: der Faktor ist 1, der Deckel ändert daran nichts
	pruefe(is_equal_approx(Stil.schriftfaktor, 1.0), "am Rechner Faktor 1")
	# die Lesestelle: _geraet rechnet den Faktor des Handys nur durch schrift_vom_handy; kein anderes Skript fragt das Handy
	var quelle := FileAccess.get_file_as_string(STIL)
	var i := quelle.find("static func _geraet():")
	var j := quelle.find("\nstatic ", i + 1)
	var rumpf := quelle.substr(i, j - i) if i >= 0 else ""
	pruefe(rumpf.contains("\"faktor\": schrift_vom_handy("), "stil.gd _geraet: der Faktor geht durch schrift_vom_handy")
	var andere: Array = []
	for ordner: String in ["res://skripte", "res://kampf", "res://regeln"]:
		for d: String in DirAccess.get_files_at(ordner):
			if d.ends_with(".gd") and ordner.path_join(d) != STIL and FileAccess.get_file_as_string(ordner.path_join(d)).contains("COMPLEX_UNIT_SP"): andere.append(d)
	pruefe(andere.is_empty(), "kein anderes Skript liest die Schrift des Handys (%s)" % str(andere))
	print("SCHRIFTDECKEL %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
