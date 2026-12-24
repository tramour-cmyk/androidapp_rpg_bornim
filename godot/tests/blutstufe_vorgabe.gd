extends SceneTree
# Release-Plan Kapitel 1, Block E (Altersfreigabe ab 16; Chef 24.12.: Standard-Blutstufe beim allerersten Spielstart ist „Dezent“).
# Hält fest: ein frisch installiertes Spiel (keine user://bedienung.cfg) hat die Blutstufe „Dezent“ (Bedienung.blut, Stufen
# Aus, Dezent, Deutlich wie im Menü System „Blut“); das Menü System zeigt sie so an; eine schon getroffene Wahl des Spielers bleibt;
# eine alte bedienung.cfg ohne den Eintrag „blut“ bekommt „Dezent“.
# Aufruf: im Ordner godot mit -s res://tests/blutstufe_vorgabe.gd -> „BLUTSTUFE 0 Fehler“ (Exit 0)

const STUFEN := ["Aus", "Dezent", "Deutlich"]   # Reihenfolge wie menue.gd system() „Blut“
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER Blutstufe: ", was)

func _initialize() -> void:
	# vor allem anderen: der Wert, mit dem das Skript startet, bevor irgendetwas geladen ist
	var start := Bedienung.blut
	var vor_laden := not Bedienung.geladen
	_lauf.call_deferred(start, vor_laden)

func schreibe(werte: Dictionary) -> void:
	var c := ConfigFile.new()
	for k in werte: c.set_value("bedienung", k, werte[k])
	c.save(Bedienung.DATEI)

## wie ein neuer Start der App: nichts geladen, dann die Stufe wie der Kampfort sie fragt
func neu_gestartet() -> int:
	Bedienung.geladen = false
	return Bedienung.blut_stufe()

func _lauf(start: int, vor_laden: bool) -> void:
	Sprache.lade()
	Sprache.setze("de")
	var dezent := STUFEN.find("Dezent")
	# Stand des Rechners merken: bedienung.cfg steht am Ende wie vorher
	var gab_datei := FileAccess.file_exists(Bedienung.DATEI)
	var vorher := FileAccess.get_file_as_string(Bedienung.DATEI) if gab_datei else ""

	# 1. frisch installiert: keine Datei
	pruefe(vor_laden, "Bedienung war beim Start des Tests schon geladen, Vorgabe nicht prüfbar")
	pruefe(start == dezent, "Vorgabe im Skript ist %d statt %d (Dezent)" % [start, dezent])
	if gab_datei: DirAccess.remove_absolute(Bedienung.DATEI)
	Bedienung.blut = start
	pruefe(neu_gestartet() == dezent, "erster Start ohne bedienung.cfg: Stufe %d statt Dezent" % Bedienung.blut)

	# 2. das Menü System zeigt bei dieser Vorgabe „Dezent“ und kennt genau die drei Stufen
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Mira", "Elf", "Zauberlehrling", z.neue_uid)
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	m.reiter = "system"
	m.baue()
	await process_frame
	var texte := " | ".join(PackedStringArray(m.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)))
	pruefe(texte.contains("Dezent"), "Menü System zeigt bei der Vorgabe nicht „Dezent“")
	pruefe(not texte.contains("Deutlich"), "Menü System zeigt bei der Vorgabe eine andere Blutstufe")

	# 3. eine schon getroffene Wahl bleibt über den Neustart
	for wahl: int in [STUFEN.find("Aus"), STUFEN.find("Deutlich")]:
		Bedienung.blut = wahl
		Bedienung.speichere()
		Bedienung.blut = dezent
		pruefe(neu_gestartet() == wahl, "gewählte Stufe %s nach Neustart nicht wieder da (%d)" % [STUFEN[wahl], Bedienung.blut])

	# 4. alte bedienung.cfg ohne „blut“ (Stand vor dem Schalter): Dezent
	schreibe({"ring": 1})
	Bedienung.blut = STUFEN.find("Deutlich")
	pruefe(neu_gestartet() == dezent, "alte bedienung.cfg ohne „blut“: Stufe %d statt Dezent" % Bedienung.blut)

	# zurück auf den Stand des Rechners
	if gab_datei:
		var f := FileAccess.open(Bedienung.DATEI, FileAccess.WRITE)
		f.store_string(vorher)
		f.close()
	else:
		DirAccess.remove_absolute(Bedienung.DATEI)
	Bedienung.geladen = false
	Bedienung.lade()
	m.queue_free()
	for i in 2: await process_frame
	print("BLUTSTUFE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
