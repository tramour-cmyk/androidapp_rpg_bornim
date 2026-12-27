extends SceneTree
# Beenden mit Spielstand (Bello 26.12., 23:58; Fund Rostock/Gemini): mit einem Spielstand liest das Hauptmenü das Ladebild für
# „Weiter“ im Hintergrund vor (ladebild.gd vorlade). Wer dann beendete, ohne „Weiter“ zu wählen, holte die Aufgabe nie ab, und
# Godot stürzte beim Beenden ab (Exit 139 unter Windows, 134 unter Linux), im Spiel bei „Spiel beenden“ wie in jedem Test, der
# ein Hauptmenü baut. Der Test legt einen Spielstand an und startet Godot zweimal als eigenen Lauf, weil nur der Elternlauf den
# Exit-Code sieht: „menue“ baut das Hauptmenü und beendet, „sofort“ beendet, während das Vorladen noch laufen kann (wie beim
# Gebietswechsel). Beide müssen mit 0 enden und melden, dass eine Aufgabe offen war (sonst prüfte der Test nichts).
# Aufruf: im Ordner godot mit -s res://tests/beenden_mit_stand.gd
const PLATZ := 4
const ICH := "res://tests/beenden_mit_stand.gd"
const OFFEN := "BEENDENKIND offen"

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if ist != soll:
		fehler += 1
		print("FEHLER ", was, ": ", ist, " statt ", soll)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var kind := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kind="): kind = a.get_slice("=", 1)
	if kind != "":
		await _kind(kind)
		return
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	Spielstand.platz = PLATZ
	Spielstand.speichere(z, hw, {"karte": "village", "x": 6, "y": 6, "blick": "UP"})
	for art in ["menue", "sofort"]:
		var aus := []
		var rc := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", ICH, "--", "--kind=" + art], aus, true)
		pruefe("Exit-Code beim Beenden (%s)" % art, rc, 0)
		pruefe("Vorladen war offen (%s)" % art, "\n".join(aus).contains(OFFEN), true)
	Spielstand.loesche(PLATZ)
	print("BEENDEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

func _kind(art: String) -> void:
	if art == "menue":
		root.add_child(Hauptmenue.new(null))
		for i in 5: await process_frame
	else:
		var stand := Spielstand.lade()
		Ladebild.vorlade(String(stand.get("ort", {}).get("karte", "")), 0, Hauptmenue.kachel(stand))
	if Ladebild._aufgabe >= 0 and Ladebild.wahl != "": print(OFFEN)
	quit(0)
