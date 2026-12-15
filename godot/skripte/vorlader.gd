class_name Vorlader
## Samuel (Pico 09.12., 19:01: „Weiter (cave): erstes Bild nach 6087 ms … Ortsaufbau 3443 ms“): gut die Hälfte des Ortsaufbaus war
## das Lesen der Modelle (Datei, Entschlüsseln, glTF mit seinen Bildern; tests/hoehle_laden.gd: Höhle 2,1 von 3,5 s), alles im
## Hauptfaden, während das Spiel steht. Jetzt merkt sich jedes Betreten eines Orts, welche Modelle es gelesen hat (user://vorlader.cfg);
## steht das Hauptmenü, liest Vorlader die des gespeicherten Orts nebenher auf mehreren Kernen. Gebiet.lade_glb und
## ModellSpeicher.lade_neu nehmen das Gelesene, statt selbst zu lesen. Was Gebiet.lade_glb lädt (Höhle, Haare, Bewegungen, Waffen),
## baute Vorlader bis 14.12. nebenher auch gleich zur Szene (siehe unten: jetzt nur noch Bytes).
## Fehlt die Liste (erstes Betreten) oder ein Modell darin, wird wie bisher gelesen. VORLADER=0 schaltet ab (Vergleich).
## 14.12. (Otto; Chef 14.12., 10:20, Build 322: nach „Weiter“ im Wald nur Garricks Bogen und Köcher, sein Körper fehlte; nach
## „Stoppen erzwingen“ und „Weiter“ wieder, nach Verlassen und Wiederkommen da; ebenso Build 320, 11.12., Projektplan 2.16): der
## Vorlader las das glTF mit seinem eigenen GLTFDocument, ModellSpeicher.lade_neu baute die Szene mit einem neuen Dokument. So baut
## Godot 4.7.2 keine Netze (für sich belegt: dieselbe Datei im Hauptfaden mit Dokument A gelesen, mit B gebaut ergibt 0 Netze, mit A
## gebaut 6; am Rechner nachgestellt: Garrick ohne Körper, Kleid, Augen, Gurt; Bart, Bogen, Köcher kamen über
## Gebiet.lade_glb, das las und baute mit einem Dokument). Jetzt liest Vorlader nebenher nur Datei, Entschlüsseln und Entpacken (Bytes);
## glTF lesen und bauen immer im Hauptfaden mit einem Dokument, wie beim zweiten Betreten. Chef 14.12., 10:41: „Ist egal, wenn der
## langsamer läuft, weil dafür haben wir ja die Ladeblende.“ Prüfung: tests/vorlader_hauptfaden.gd.

const MERKER := "user://vorlader.cfg"

static var _roh := {}              # Pfad -> PackedByteArray, nebenher gelesen und entschlüsselt
static var _offen := {}            # Pfade der laufenden Aufgabe
static var _aufgabe := -1
static var _mutex := Mutex.new()
static var _ort := ""              # der Ort, der gerade betreten wird ("" = keiner)
static var _liste := {}            # Pfade, die sein Betreten liest (Wert „bauen“ aus der Zeit vor 14.12., nicht mehr gelesen)


static func an() -> bool:
	return OS.get_environment("VORLADER") != "0"


## liest nebenher die Dateien der Modelle, die das letzte Betreten von [karte] gelesen hat
static func starte(karte: String) -> void:
	_freigeben()
	if not an() or karte == "": return
	var cfg := ConfigFile.new()
	if cfg.load(MERKER) != OK: return
	var liste = cfg.get_value("orte", karte, {})
	if not liste is Dictionary: return
	var pfade: Array = (liste as Dictionary).keys().filter(func(p): return FileAccess.file_exists(String(p)))
	if pfade.is_empty(): return
	for p in pfade: _offen[String(p)] = true
	_aufgabe = WorkerThreadPool.add_group_task(func(i: int): _lies(String(pfade[i])), pfade.size(), -1, false, "Vorlader " + karte)


## nebenher: nur Bytes (Datei, Entschlüsseln, Entpacken), kein glTF, kein Bild, kein Knoten
static func _lies(p: String) -> void:
	var roh := Gebiet.entschluessele(FileAccess.get_file_as_bytes(p), p)
	if roh.is_empty(): return
	_mutex.lock()
	_roh[p] = roh
	_mutex.unlock()


static func warte() -> void:
	if _aufgabe < 0: return
	WorkerThreadPool.wait_for_group_task_completion(_aufgabe)
	_aufgabe = -1


## die nebenher gelesenen, entschlüsselten Bytes zu [p] (einmal), sonst leer: dann liest der Aufrufer selbst
static func roh(p: String) -> PackedByteArray:
	if not _offen.has(p): return PackedByteArray()
	warte()
	_offen.erase(p)
	var b: PackedByteArray = _roh.get(p, PackedByteArray())
	_roh.erase(p)
	return b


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
	_roh.clear()
	_offen.clear()
