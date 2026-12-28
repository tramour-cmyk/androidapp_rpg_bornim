extends SceneTree
# Speichern bei der Rast und nach dem Fallen (Bello 27.12., 18:10; Handbuch texte.json „speichert von selbst, wenn du rastest“,
# „wenn du fällst“): bisher speicherte die Rast gar nicht und das Erwachen nur beim Wechsel der Karte (betrete).
# Der Test geht die Schritte des Spiels (spiel.gd rast_fertig, erwache) mit einem Spiel, das die Aufrufe von speichere() zählt;
# es wird kein Spielstand geschrieben. Gespeichert wird nach dem Erwachen, wenn die Folgen im Zustand stehen, nie im Kampf.
# Aufruf: godot --headless --path godot -s res://tests/speichern_rast_erwachen.gd   Maßgeblich ist die Zeile SPEICHERNRASTERWACHEN.

class Zaehlt extends "res://skripte/spiel.gd":
	var gespeichert := 0
	var rauch_beim_speichern := false
	func speichere() -> void:
		gespeichert += 1
		rauch_beim_speichern = zustand.has(Geschichte.SMOKE_DUE)

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)

func spiel() -> Zaehlt:
	var s := Zaehlt.new()
	s.zustand = Zustand.new()
	s.karte = Karte.lade("forest")
	return s

func _initialize() -> void:
	Sprache.lade()
	# 1 Rast: nach der gelungenen Rast wird gespeichert
	var s := spiel()
	s.rast_ort = "feuer"
	s.rast_fertig({"zeilen": []})
	pruefe(s.gespeichert == 1, "Rast: einmal gespeichert (%d)" % s.gespeichert)
	pruefe(s.rast_ort == "", "Rast: der Ort der Rast ist geräumt")
	# 2 Erwachen nach der Niederlage auf derselben Karte (kein betrete, also bisher kein Speichern)
	s = spiel()
	var zeilen: Array = s.erwache("", false, [{"text": "x"}])
	pruefe(s.gespeichert == 1, "Erwachen: einmal gespeichert (%d)" % s.gespeichert)
	pruefe(zeilen.size() == 2, "Erwachen: die Zeile zum Erwachen und die Warnung bleiben (%d Zeilen)" % zeilen.size())
	# 3 Erwachen nach der Niederlage gegen Krogg mit Rauch: gespeichert wird erst, wenn das neue Bündel fällig steht
	s = spiel()
	zeilen = s.erwache("KROGG", true, [])
	pruefe(s.gespeichert == 1 and s.rauch_beim_speichern, "Erwachen nach Krogg: gespeichert mit „neues Bündel fällig“ (%d, %s)" % [s.gespeichert, s.rauch_beim_speichern])
	pruefe(zeilen.size() == 2, "Erwachen nach Krogg: zwei Zeilen (%d)" % zeilen.size())
	print("SPEICHERNRASTERWACHEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
