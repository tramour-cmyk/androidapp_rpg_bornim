extends SceneTree
# 622 (Spielstand-Sicherung, Chef 25.12.): Android sichert im Store-Paket genau die Spielstände, keine Einstellungen, Protokolle
# oder Pipeline-Ablage. Prüft: (1) jede Regel in tools/android nennt genau die Dateien aus spielstand.gd; (2) der Schalter ist nur
# im Preset „Android Release“ an (der Testbuild ohne Gradle kennt keine Regeln, er sicherte alles).
# Aufruf: im Ordner godot mit -s res://tests/sicherung_622.gd -> „SICHERUNG622 0 Fehler“ (Exit 0)

const ORDNER := "res://../tools/android"
## Regeldatei -> Abschnitte, die je alle Spielstände nennen
const REGELN := {"sicherung_bis11.xml": ["full-backup-content"], "sicherung_ab12.xml": ["cloud-backup", "device-transfer"]}

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER 622: ", was)

## Abschnitt -> Einträge „Art Bereich Pfad“ aller include und exclude darin
func eintraege(datei: String) -> Dictionary:
	var aus := {}
	var x := XMLParser.new()
	pruefe(x.open(ORDNER.path_join(datei)) == OK, "%s lässt sich nicht lesen" % datei)
	var abschnitt := ""
	while x.read() == OK:
		if x.get_node_type() != XMLParser.NODE_ELEMENT: continue
		if x.get_node_name() in ["include", "exclude"]:
			aus[abschnitt].append("%s %s %s" % [x.get_node_name(), x.get_named_attribute_value_safe("domain"), x.get_named_attribute_value_safe("path")])
		else:
			abschnitt = x.get_node_name()
			aus[abschnitt] = []
	return aus

func _initialize() -> void:
	var soll := []
	for n in range(1, Spielstand.PLAETZE + 1): soll.append("include file " + Spielstand.datei(n).trim_prefix("user://"))
	for datei: String in REGELN:
		var ist := eintraege(datei)
		for a: String in REGELN[datei]:
			pruefe(ist.get(a, []) == soll, "%s, %s: %s statt %s" % [datei, a, ist.get(a, "fehlt"), soll])
	var c := ConfigFile.new()
	pruefe(c.load("res://export_presets.cfg") == OK, "export_presets.cfg lässt sich nicht lesen")
	for s in c.get_sections():
		if s.ends_with(".options"): continue
		var name := String(c.get_value(s, "name", ""))
		var an := bool(c.get_value(s + ".options", "user_data_backup/allow", false))
		pruefe(an == (name == "Android Release"), "Preset „%s“: Sicherung %s" % [name, "an" if an else "aus"])
	print("SICHERUNG622 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
