extends SceneTree
# Chef 25.12. zu Testbuild 333.8 („Keine Katze“): am Handy fehlte das Katzenmodell, weil gasthausleben.gd es als Rohdatei las
# (FileAccess), im Paket aber nur die importierte Fassung lag. Am Rechner faellt das nie auf, dort liegt jede Datei da.
# Prueft die Fehlerart allgemein: jeder Pfad „res://…“ in den Spielskripten (ohne tests, probe, addons) muss so im Handy-Paket
# liegen, wie das Skript ihn liest. Drei Regeln, nach der Dateiendung:
# 1. kein Pfad zeigt in einen Ordner, den export_presets.cfg „exclude_filter“ aus dem Paket nimmt;
# 2. eine Datei, die Godot importiert (IMPORT), liegt im Paket nur importiert: sie darf nicht roh gelesen werden (ROH_LESER),
#    weder in der Zeile selbst noch ueber den Namen, dem der Pfad in der Zeile zugewiesen wird;
# 3. jede andere Datei, die keine Godot-Ressource ist (RESSOURCE), kommt nur ueber „include_filter“ ins Paket.
# Zwei Grenzen, die der Test nicht sieht:
# a) zusammengesetzte Pfade: ein Pfad ohne Endung im Text (Ordner und Name erst zur Laufzeit zusammengesetzt) wird uebergangen;
# b) weitergereichte Namen: der Pfad wandert ueber mehr als einen Namen oder ueber einen Aufruf zum Leser (Regel 2 folgt nur dem
#    Namen aus der Zeile des Pfads innerhalb derselben Datei).
# Schliesst die Luecke von schrift_544 (das rohes Lesen einer Schrift aus daten/ erlaubt): Regel 2 gilt in jedem Ordner.
# Aufruf: im Ordner godot mit -s res://tests/paket_rohdateien.gd

const ORDNER_AUS: Array[String] = ["tests", "probe", "addons", ".godot"]
const RESSOURCE: Array[String] = ["gd", "tscn", "tres", "res", "scn", "gdshader", "gdshaderinc", "json"]
const IMPORT: Array[String] = ["glb", "gltf", "fbx", "obj", "png", "jpg", "jpeg", "webp", "svg", "exr", "hdr", "ttf", "otf", "woff", "woff2", "ogg", "wav", "mp3"]
const ROH_LESER: Array[String] = ["FileAccess.", "append_from_file", "load_dynamic_font"]

var fehler := 0
var pfade := 0


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		print("FEHLER " + was)
		fehler += 1


func filter(name: String) -> PackedStringArray:
	for z in FileAccess.get_file_as_string("res://export_presets.cfg").split("\n"):
		if z.begins_with(name + "="): return z.trim_prefix(name + "=").strip_edges().trim_prefix("\"").trim_suffix("\"").split(",", false)
	return PackedStringArray()


func passt(rel: String, muster: PackedStringArray) -> bool:
	for m in muster:
		if rel.match(m): return true
	return false


func skripte(ordner: String, aus: Array[String]) -> void:
	for d in DirAccess.get_directories_at(ordner):
		if ordner == "res://" and ORDNER_AUS.has(d): continue
		skripte(ordner.path_join(d), aus)
	for d in DirAccess.get_files_at(ordner):
		if d.ends_with(".gd"): aus.append(ordner.path_join(d))


func _initialize() -> void:
	var rein := filter("include_filter")
	var raus := filter("exclude_filter")
	pruefe(not rein.is_empty(), "export_presets.cfg hat einen include_filter")
	var pfad := RegEx.create_from_string("\"res://([^\"]+)\"")
	var platz := RegEx.create_from_string("%[0-9]*[sd]")
	var zuweisung := RegEx.create_from_string("^\\s*(?:static\\s+)?(?:const|var)\\s+(\\w+)")
	var dateien: Array[String] = []
	skripte("res://", dateien)
	for datei in dateien:
		var zeilen := FileAccess.get_file_as_string(datei).split("\n")
		for i in zeilen.size():
			var z := zeilen[i]
			if z.strip_edges().begins_with("#"): continue
			for m in pfad.search_all(z):
				var rel := platz.sub(m.get_string(1), "*", true)
				var endung := rel.get_extension().to_lower()
				if endung == "" or endung.contains("*") or rel.ends_with("/"): continue
				pfade += 1
				var wo := "%s:%d „%s“" % [datei.trim_prefix("res://"), i + 1, rel]
				pruefe(not passt(rel, raus), "%s zeigt in einen Ordner, der nicht im Paket liegt (exclude_filter)" % wo)
				if IMPORT.has(endung):
					var name := zuweisung.search(z)
					var roh := ""
					for l in ROH_LESER:
						if z.contains(l): roh = "in der Zeile selbst"
					if roh == "" and name != null:
						var wort := RegEx.create_from_string("\\b%s\\b" % name.get_string(1))
						for j in zeilen.size():
							if j == i or wort.search(zeilen[j]) == null: continue
							for l in ROH_LESER:
								if zeilen[j].contains(l): roh = "Zeile %d ueber %s" % [j + 1, name.get_string(1)]
					pruefe(roh == "", "%s wird roh gelesen (%s), liegt im Paket aber nur importiert" % [wo, roh])
				elif not RESSOURCE.has(endung):
					pruefe(passt(rel, rein), "%s ist eine Rohdatei und steht nicht im include_filter" % wo)
	pruefe(pfade > 0, "Pfade in den Spielskripten gefunden")
	print("PAKETROHDATEIEN %s, %d Pfade in %d Skripten, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", pfade, dateien.size(), fehler])
	quit(1 if fehler > 0 else 0)
