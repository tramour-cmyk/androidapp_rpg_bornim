extends SceneTree
# 14.12. (Otto; Chef 14.12., 10:20, Build 322: nach „Weiter“ im Flüsterwald nur Garricks Bogen und Köcher, der Körper fehlte; Probe
# 10:41 nach „Stoppen erzwingen“ und „Weiter“ wieder, nach Verlassen und Wiederkommen nicht). Ursache (am Rechner nachgestellt): der
# Vorlader las das glTF mit einem eigenen GLTFDocument, ModellSpeicher.lade_neu baute die Szene mit einem neuen; so baut Godot 4.7.2
# keine Netze (Körper, Kleid, Augen, Gurt fehlten; Bart, Bogen, Köcher kommen über Gebiet.lade_glb und blieben). Geprüft wie im Spiel:
# Garrick einmal ohne Vorlader, dann nach Hauptmenü (Vorlader liest) und „Weiter“; beide Male dieselben Netze mit Stoff.
#   im Ordner godot: godot --headless --path . -s res://tests/vorlader_hauptfaden.gd   (ohne Kaufdaten „ohne Kauf“, 0)

const KOERPER := "res://daten/held_L_garrick_M.bin"
const ORT := "test_vorlader_hauptfaden"

func _initialize() -> void: _lauf.call_deferred()

## Netze der Figur: Name -> Zahl der Flächen mit Stoff
func netze(g: Node) -> Dictionary:
	var aus := {}
	for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null: continue
		var n := 0
		for s in mi.mesh.get_surface_count():
			if mi.get_active_material(s) != null: n += 1
		aus[String(mi.name)] = n
	return aus

func _lauf() -> void:
	if not FileAccess.file_exists(KOERPER):
		print("VORLADER ohne Kauf, 0 Fehler"); quit(0); return
	var fehler := 0
	# 1: wie das zweite Betreten (ohne Vorlader)
	var g0 := HeldFigur.person("garrick", [])
	var soll := netze(g0) if g0 else {}
	if g0: g0.free()
	ModellSpeicher.leeren()
	# 2: wie Hauptmenü und „Weiter“: der Vorlader liest die Liste des Orts nebenher, dann baut das Spiel Garrick
	Vorlader.betreten(ORT)
	Vorlader.notiere(KOERPER)
	Vorlader.betreten_fertig()
	Vorlader.starte(ORT)
	Vorlader.warte()
	var t := Time.get_ticks_usec()
	var g := HeldFigur.person("garrick", [])
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	var ist := netze(g) if g else {}
	if not Vorlader._offen.is_empty():   # der Bau hat die vorgelesenen Bytes genommen (sonst prüft der Durchgang nichts)
		fehler += 1; print("FEHLER Vorlader-Bytes nicht genommen: %s" % [Vorlader._offen.keys()])
	if g: g.free()
	print("VORLADER ohne Vorlader %d Netze %s" % [soll.size(), soll.keys()])
	print("VORLADER mit Vorlader  %d Netze %s, gebaut in %.0f ms" % [ist.size(), ist.keys(), ms])
	if soll.size() < 6:
		fehler += 1; print("FEHLER Garrick ohne Vorlader unvollständig")
	for k in soll:
		if not ist.has(k): fehler += 1; print("FEHLER mit Vorlader fehlt %s" % k)
		elif int(ist[k]) != int(soll[k]): fehler += 1; print("FEHLER %s: %d statt %d Flächen mit Stoff" % [k, ist[k], soll[k]])
	var cfg := ConfigFile.new()   # eigene Zeile wieder aus der Liste
	if cfg.load(Vorlader.MERKER) == OK and cfg.has_section_key("orte", ORT):
		cfg.erase_section_key("orte", ORT); cfg.save(Vorlader.MERKER)
	print("VORLADER %d Fehler" % fehler)
	quit(1 if fehler else 0)
