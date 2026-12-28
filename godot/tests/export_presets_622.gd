extends SceneTree
# 622 (Release-Bau; Bello 26.12.): die Presets „Android“ (Testbuild) und „Android Release“ (AAB für den Store) laufen nicht auseinander.
# Anlass: figuren/*.bin stand nur im Testbuild, im AAB hätte die Katze gefehlt. paket_rohdateien liest nur das erste Preset,
# katze_gasthaus_test nur das letzte; sind beide gleich, gilt jede der zwei Prüfungen für beide Pakete.
# Prüft: jeder Eintrag steht in beiden Presets mit demselben Wert, außer den gewollten Unterschieden (GEWOLLT).
# Aufruf: im Ordner godot mit -s res://tests/export_presets_622.gd -> „EXPORTPRESETS622 0 Fehler“ (Exit 0)

const DATEI := "res://export_presets.cfg"
const TEST := "Android"
const RELEASE := "Android Release"
## gewollte Unterschiede, Begründung steht in export_presets.cfg über dem Release-Preset
const GEWOLLT: Array[String] = ["name", "runnable", "export_path", "gradle_build/use_gradle_build", "gradle_build/export_format",
	"architectures/x86_64", "package/unique_name", "package/name", "user_data_backup/allow"]
## Name unter dem Symbol (Chef 28.12.): Store-Paket deutsch „Chroniken“, sonst „Chronicles“; der Testbuild behält seinen
const NAME_TEST := "Bornim (Godot)"
const NAMEN := {"grund": "Chronicles", "de": "Chroniken"}
const NAMEN_DATEI := "res://../tools/android/app_name.json"

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER 622: ", was)

## alle Einträge des Presets mit diesem Namen, Kopf und Optionen zusammen; leer, wenn es fehlt
func preset(c: ConfigFile, name: String) -> Dictionary:
	var aus := {}
	for s in c.get_sections():
		if s.ends_with(".options") or String(c.get_value(s, "name", "")) != name: continue
		for teil: String in [s, s + ".options"]:
			if not c.has_section(teil): continue
			for k in c.get_section_keys(teil): aus[k] = c.get_value(teil, k)
	return aus

func _initialize() -> void:
	var c := ConfigFile.new()
	pruefe(c.load(DATEI) == OK, "%s lässt sich nicht lesen" % DATEI)
	var t := preset(c, TEST)
	var r := preset(c, RELEASE)
	pruefe(t.has("include_filter") and t.has("exclude_filter"), "Preset „%s“ fehlt oder hat keine Filter" % TEST)
	pruefe(r.has("include_filter") and r.has("exclude_filter"), "Preset „%s“ fehlt oder hat keine Filter" % RELEASE)
	var alle := t.duplicate()
	alle.merge(r)
	for k: String in alle:
		if GEWOLLT.has(k) or k.begins_with("launcher_icons/"): continue   # App-Symbol nur im Store-Paket, siehe symbol_622
		pruefe(t.has(k) and r.has(k) and t[k] == r[k], "%s: „%s“ hat %s, „%s“ hat %s" % [k, TEST, t.get(k, "nichts"), RELEASE, r.get(k, "nichts")])
	pruefe(t.get("package/name") == NAME_TEST, "Name im Testbuild ist „%s“ statt „%s“" % [t.get("package/name"), NAME_TEST])
	pruefe(r.get("package/name") == NAMEN["grund"], "Name im Store-Paket ist „%s“ statt „%s“" % [r.get("package/name"), NAMEN["grund"]])
	var n = JSON.parse_string(FileAccess.get_file_as_string(NAMEN_DATEI))
	pruefe(n == NAMEN, "%s nennt %s statt %s" % [NAMEN_DATEI, n, NAMEN])
	print("EXPORTPRESETS622 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
