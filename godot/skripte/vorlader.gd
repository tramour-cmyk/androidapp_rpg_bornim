class_name Vorlader
## Samuel (Pico 09.12., 19:01: „Weiter (cave): erstes Bild nach 6087 ms … Ortsaufbau 3443 ms“): gut die Hälfte des Ortsaufbaus war
## das Lesen der Modelle (Datei, Entschlüsseln, glTF mit seinen Bildern; tests/hoehle_laden.gd: Höhle 2,1 von 3,5 s), alles im
## Hauptfaden, während das Spiel steht. Jetzt merkt sich jedes Betreten eines Orts, welche Modelle es gelesen hat (user://vorlader.cfg);
## steht das Hauptmenü, liest Vorlader die des gespeicherten Orts nebenher auf mehreren Kernen. Gebiet.lade_glb und
## ModellSpeicher.lade_neu nehmen das Gelesene, statt selbst zu lesen. Was Gebiet.lade_glb lädt (Höhle, Haare, Bewegungen, Waffen),
## baut Vorlader nebenher auch gleich zur Szene (außerhalb des Baums, wie Godots Thread-safe APIs es erlauben); was ModellSpeicher lädt,
## baut der Hauptfaden, weil BildTeiler vorher die Bilder tauscht.
## Fehlt die Liste (erstes Betreten) oder ein Modell darin, wird wie bisher gelesen. VORLADER=0 schaltet ab (Vergleich).

const MERKER := "user://vorlader.cfg"

static var _gelesen := {}          # Pfad -> GLTFState, nebenher fertig gelesen
static var _szenen := {}           # Pfad -> Node3D, nebenher fertig gebaut (Gebiet.lade_glb)
static var _offen := {}            # Pfade der laufenden Aufgabe
static var _aufgabe := -1
static var _mutex := Mutex.new()
static var _ort := ""              # der Ort, der gerade betreten wird ("" = keiner)
static var _liste := {}            # Pfad -> bauen (true: Gebiet.lade_glb), die sein Betreten liest


static func an() -> bool:
	return OS.get_environment("VORLADER") != "0"


## liest nebenher die Modelle, die das letzte Betreten von [karte] gelesen hat
static func starte(karte: String) -> void:
	_freigeben()
	if not an() or karte == "": return
	var cfg := ConfigFile.new()
	if cfg.load(MERKER) != OK: return
	var liste = cfg.get_value("orte", karte, {})
	if not liste is Dictionary: return
	var pfade: Array = (liste as Dictionary).keys().filter(func(p): return FileAccess.file_exists(String(p)))
	if pfade.is_empty(): return
	BildTeiler.anmelden()   # im Hauptfaden; nebenher merkt er nur die Kennung der Bilder (bildteiler.gd)
	for p in pfade: _offen[String(p)] = true
	_aufgabe = WorkerThreadPool.add_group_task(func(i: int): _lies(String(pfade[i]), bool(liste[pfade[i]])), pfade.size(), -1, false, "Vorlader " + karte)


static func _lies(p: String, bauen: bool) -> void:
	var roh := Gebiet.entschluessele(FileAccess.get_file_as_bytes(p), p)
	if roh.is_empty(): return
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_buffer(roh, "", st) != OK: return
	var sz: Node3D = doc.generate_scene(st) as Node3D if bauen else null   # wie Gebiet.lade_glb
	_mutex.lock()
	if sz: _szenen[p] = sz
	else: _gelesen[p] = st
	_mutex.unlock()


static func warte() -> void:
	if _aufgabe < 0: return
	WorkerThreadPool.wait_for_group_task_completion(_aufgabe)
	_aufgabe = -1


## das nebenher gelesene glTF zu [p] (einmal), sonst null: dann liest der Aufrufer selbst
static func nimm(p: String) -> GLTFState:
	if not _offen.has(p): return null
	warte()
	_offen.erase(p)
	var st: GLTFState = _gelesen.get(p)
	_gelesen.erase(p)
	return st


## die nebenher gebaute Szene zu [p] (einmal, außerhalb des Baums), sonst null
static func szene(p: String) -> Node3D:
	if not _offen.has(p): return null
	warte()
	var sz: Node3D = _szenen.get(p)
	if sz == null: return null   # nur gelesen: nimm()
	_offen.erase(p)
	_szenen.erase(p)
	return sz


## Aufzeichnung: welche Modelle das Betreten von [karte] braucht (spiel.gd betrete)
static func betreten(karte: String) -> void:
	_ort = karte
	_liste = {}


static func notiere(p: String, bauen := false) -> void:
	if _ort != "": _liste[p] = bauen or bool(_liste.get(p, false))


## Ende des Betretens: Liste ablegen, Ungenutztes freigeben
static func betreten_fertig() -> void:
	if _ort != "" and not _liste.is_empty():
		var cfg := ConfigFile.new()
		cfg.load(MERKER)
		cfg.set_value("orte", _ort, _liste)
		cfg.save(MERKER)
	_ort = ""
	_liste = {}
	_freigeben()


static func _freigeben() -> void:
	warte()
	for p in _szenen: (_szenen[p] as Node).free()
	_szenen.clear()
	_gelesen.clear()
	_offen.clear()
