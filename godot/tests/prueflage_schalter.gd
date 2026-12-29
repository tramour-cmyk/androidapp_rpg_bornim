extends SceneTree
# Prüflage, Reiter „Test“, Neustart (Chef 29.12.: „kommt kein Rufezeichen … greift mich auch keiner an“): „Lage herstellen“ verstellt
# Unsterblich, Schnell und „Monster beachten nicht“ nur für diese Lage. Gespeichert bleibt, was von Hand gesetzt ist; ein neues oder
# geladenes Spiel beendet die Lage. Solange einer an ist, steht es auf der Karte. Aufruf: im Ordner godot mit
# -s res://tests/prueflage_schalter.gd -> „PRUEFLAGESCHALTER n Fehler“

const Mars = preload("res://regeln/mars.gd")
const LAGE := {"ort": "village:8:9:DOWN", "ruhig": "", "schnell": "", "unsterblich": ""}
var fehler := 0
var spiel

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func stand() -> Array: return [Mars.held_unsterblich, Held.schnell > 1.0, Herde.beachten_nicht]
func setze(a: bool, b: bool, c: bool) -> void:
	Mars.held_unsterblich = a; Held.schnell = 3.0 if b else 1.0; Herde.beachten_nicht = c

## speichern wie der Reiter am Gerät, App neu: nur die Datei bleibt
func neustart() -> void:
	Testmodus.schalter_speichern(true)
	setze(false, false, false)
	Testmodus.vor_lage.clear()
	var c := ConfigFile.new()
	c.load(Testmodus.DATEI)
	Testmodus._schalter_laden(c)

func warte(n: int) -> void:
	for i in n: await process_frame

func _lauf() -> void:
	var gab := FileAccess.file_exists(Testmodus.DATEI)
	var vorher := FileAccess.get_file_as_string(Testmodus.DATEI) if gab else ""
	Sprache.setze("de")
	Testmodus.geladen = true; Testmodus.an = true
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await warte(5)
	while spiel.ui.spricht(): spiel.ui.weiter()
	setze(false, false, false)
	await spiel.lage_herstellen(LAGE)
	pruefe(stand() == [true, true, true], "die Lage gilt: %s" % [stand()])
	await warte(20)
	var zeile = spiel.ui.get("warnung")
	pruefe(zeile != null and zeile.visible and zeile.text == "Unsterblich + Schnell an, Monster beachten nicht: verfälscht Prüfpunkte", "auf der Karte steht: %s" % [zeile.text if zeile else "nichts"])
	if zeile: print("Zeile %s, Ort %s, Windrose %s" % [zeile.get_global_rect(), spiel.ui.ort.get_global_rect(), spiel.ui.windrose.get_global_rect()]); pruefe(not zeile.get_global_rect().intersects(spiel.ui.windrose.get_global_rect()) and not zeile.get_global_rect().intersects(spiel.ui.ort.get_global_rect()), "die Zeile verdeckt weder Ortsnamen noch Windrose")
	spiel.oeffne_menue("test")
	await warte(3)
	var m: Array = spiel.find_children("*", "Menue", true, false)
	pruefe(m.size() == 1, "der Reiter „Test“ ist offen")
	neustart()
	if m.size() == 1: m[0].zu.emit()
	await warte(5)
	pruefe(stand() == [false, false, false], "Prüflage, Reiter, Neustart: alle aus %s" % [stand()])
	# von Hand gesetzt überlebt die Lage, eine zweite Lage und den Neustart
	setze(false, false, true)
	await spiel.lage_herstellen({"ort": "village:8:9:DOWN"})
	pruefe(stand() == [false, false, false], "die Lage ohne „ruhig“ schaltet ihn aus")
	await spiel.lage_herstellen(LAGE)
	neustart()
	pruefe(stand() == [false, false, true], "von Hand gesetzt bleibt nach Lage und Neustart %s" % [stand()])
	# in der Lage angetippt: ab da gilt die Hand
	setze(false, false, false)
	await spiel.lage_herstellen(LAGE)
	Held.schnell = 3.0
	Testmodus.von_hand("schnell")     # wie der Knopf im Reiter
	neustart()
	pruefe(stand() == [false, true, false], "in der Lage von Hand angetippt bleibt %s" % [stand()])
	# neues Spiel beendet die Lage
	setze(false, false, false)
	await spiel.lage_herstellen(LAGE)
	await spiel.starte(Testmodus.schnellstart())
	pruefe(stand() == [false, false, false], "neues Spiel: die Lage ist vorbei %s" % [stand()])
	await warte(20)
	if zeile: pruefe(not zeile.visible, "keine Zeile mehr")
	# geladenes Spiel ebenso
	spiel.speichere()
	await spiel.lage_herstellen(LAGE)
	await spiel.starte({"laden": true, "platz": Spielstand.platz})
	pruefe(stand() == [false, false, false], "geladenes Spiel: die Lage ist vorbei %s" % [stand()])
	Spielstand.loesche(Spielstand.platz)
	if gab:
		var f := FileAccess.open(Testmodus.DATEI, FileAccess.WRITE)
		f.store_string(vorher); f.close()
	elif FileAccess.file_exists(Testmodus.DATEI): DirAccess.remove_absolute(ProjectSettings.globalize_path(Testmodus.DATEI))
	print("PRUEFLAGESCHALTER %d Fehler" % fehler)
	quit(1 if fehler else 0)
