class_name ModellSpeicher
## 1270.2 (1270 A, Chef 15.11., 10:51): Figuren, Waffen und der Kampfort-Wald wurden in jedem Kampf neu gelesen, entschlüsselt
## (gekaufte Modelle, 348.12i) und aus dem glTF gebaut (figur.gd _load_model, _hold; kampfort.gd _build_forest; HeldFigur.baue).
## Jetzt einmal je Spielstart: die gebaute Szene bleibt als Vorlage im Speicher, jeder Aufruf bekommt eine Kopie davon.
## Netze, Häute und Bilder teilen sich die Kopien (gleiche Gegner kosten keinen Grafikspeicher mehr je Stück); Stoffe setzen die
## Aufrufer ohnehin je Figur (surface_override: figur.gd _paint, Gebiet.male). Die Bewegungen bekommt jede Kopie eigen, weil Figuren
## sie umbauen (figur.gd _ohne_atem, Angriff_Gehen; HeldFigur.bewegungen). Wer ein Netz oder Bild selbst ändern will, lädt mit lade_neu.
## MODELLSPEICHER=0 schaltet ab (Vergleich der Ladezeit, 1270.1).
## 2086 (c): Bilder mit gleichen Bytes teilen sich alle Modelle (BildTeiler); BILDTEILER=0 schaltet das ab.

const GRENZE := 48     # Vorlagen höchstens; die am längsten unbenutzte geht zuerst
static var _vorlagen := {}     # Schlüssel (Pfad|Spuren) -> Node3D außerhalb des Baums
static var _folge: Array[String] = []
static var gebaut := 0     # Messung (tests/modellspeicher_1270.gd)
static var kopiert := 0


## Kopie des Modells aus [p] (glTF-Binärdatei, verschlüsselt oder nicht); null, wenn es fehlt oder nicht lesbar ist.
## [spuren_kuerzen] wie GLTFDocument.generate_scene remove_immutable_tracks (figur.gd _load_model braucht false, Runde 15).
static func kopie(p: String, spuren_kuerzen := true) -> Node3D:
	if OS.get_environment("MODELLSPEICHER") == "0":
		return lade_neu(p, spuren_kuerzen)
	var k := "%s|%s" % [p, spuren_kuerzen]
	Vorlader.notiere(p)   # Samuel: auch aus dem Speicher, damit die Liste des Orts vollständig bleibt (vorlader.gd)
	if not vorlage(p, spuren_kuerzen): return null
	kopiert += 1
	if _vorrat_k == k and _vorrat_offen.is_empty():     # stückweise vorbereitet (vorrat): schon mit eigenen Bewegungen
		var fertig := _vorrat
		_vorrat = null
		_vorrat_k = ""
		return fertig
	Messung.teil("Vorlauf")
	var kp := _eigen(_vorlagen[k].duplicate() as Node3D)
	Messung.teil("Kopie")
	return kp


## Rudel auf der Karte: liegt die Vorlage schon da (hat), lesen und bauen, ohne zu kopieren (vorlage; false: Datei fehlt)
static func hat(p: String, spuren_kuerzen := true) -> bool:
	return _vorlagen.has("%s|%s" % [p, spuren_kuerzen])

static func vorlage(p: String, spuren_kuerzen := true) -> bool:
	var k := "%s|%s" % [p, spuren_kuerzen]
	if not _vorlagen.has(k):
		var v := lade_neu(p, spuren_kuerzen)
		if v == null: return false
		_vorlagen[k] = v
		while _folge.size() >= GRENZE:
			var alt: String = _folge.pop_front()
			(_vorlagen[alt] as Node).free()
			_vorlagen.erase(alt)
	_folge.erase(k)
	_folge.append(k)
	return true

## Rudel auf der Karte: eine Kopie im laufenden Spiel stückweise vorbereiten, je Aufruf höchstens [us] Mikrosekunden (das Teure
## sind die eigenen Bewegungen); true, wenn sie bereitliegt, dann nimmt sie der nächste Aufruf von kopie
static var _vorrat: Node3D
static var _vorrat_k := ""
static var _vorrat_offen: Array = []     # [Spieler, Bibliothek, neue Bibliothek, noch offene Namen]
static func vorrat(p: String, spuren_kuerzen: bool, us: int) -> bool:
	var t0 := Time.get_ticks_usec()
	var k := "%s|%s" % [p, spuren_kuerzen]
	if _vorrat_k != k:
		if _vorrat != null: _vorrat.free()
		_vorrat = null
		_vorrat_k = ""
		_vorrat_offen.clear()
		if not vorlage(p, spuren_kuerzen): return true
		_vorrat = _vorlagen[k].duplicate() as Node3D
		_vorrat_k = k
		for ap: AnimationPlayer in _vorrat.find_children("*", "AnimationPlayer", true, false):
			for ln in ap.get_animation_library_list():
				_vorrat_offen.append([ap, ln, AnimationLibrary.new(), Array(ap.get_animation_library(ln).get_animation_list())])
	while not _vorrat_offen.is_empty():
		var o: Array = _vorrat_offen[0]
		var ap: AnimationPlayer = o[0]
		if (o[3] as Array).is_empty():
			ap.remove_animation_library(o[1])
			ap.add_animation_library(o[1], o[2])
			_vorrat_offen.pop_front()
		else:
			var a: StringName = (o[3] as Array).pop_front()
			(o[2] as AnimationLibrary).add_animation(a, ap.get_animation_library(o[1]).get_animation(a).duplicate())
		if Time.get_ticks_usec() - t0 >= us and not _vorrat_offen.is_empty(): return false     # wenigstens ein Stück je Aufruf
	return true


## wie bisher: lesen, entschlüsseln, bauen (jedes Mal neu, nichts geteilt)
static func lade_neu(p: String, spuren_kuerzen := true) -> Node3D:
	if not FileAccess.file_exists(p):
		return null
	Messung.teil("Vorlauf")   # 2086
	Vorlader.notiere(p)
	var doc := GLTFDocument.new()
	var roh := Vorlader.roh(p)   # Samuel: nebenher schon gelesen, während das Hauptmenü stand; 14.12.: nur die Bytes (vorlader.gd)
	if roh.is_empty(): roh = Gebiet.entschluessele(FileAccess.get_file_as_bytes(p), p)
	Messung.teil("Lesen")
	BildTeiler.anmelden()   # 2086 (c): gleiche Bilder (Haar, Auge, Stoff, Haut) einmal entpacken, geteilt
	var st := GLTFState.new()
	BildTeiler.an = OS.get_environment("BILDTEILER") != "0"
	var ok := doc.append_from_buffer(roh, "", st)
	BildTeiler.an = false
	if ok != OK:
		push_error("glTF %s nicht lesbar" % p)
		return null
	if OS.get_environment("BILDTEILER") != "0": BildTeiler.teile(st)
	Messung.teil("glTF lesen")
	gebaut += 1
	var sz := doc.generate_scene(st, 30.0, false, spuren_kuerzen) as Node3D
	Messung.teil("glTF-Bau")
	return sz


## jede Kopie mit eigenen Bewegungen (Animation je Figur kopiert, Bibliothek neu)
static func _eigen(n: Node3D) -> Node3D:
	for ap: AnimationPlayer in n.find_children("*", "AnimationPlayer", true, false):
		for ln in ap.get_animation_library_list():
			var alt := ap.get_animation_library(ln)
			var neu := AnimationLibrary.new()
			for a in alt.get_animation_list():
				neu.add_animation(a, alt.get_animation(a).duplicate())
			ap.remove_animation_library(ln)
			ap.add_animation_library(ln, neu)
	return n


## alle Vorlagen weg (Tests; Speicher knapp)
static func leeren() -> void:
	for k in _vorlagen:
		(_vorlagen[k] as Node).free()
	_vorlagen.clear()
	_folge.clear()
	if _vorrat != null: _vorrat.free()
	_vorrat = null
	_vorrat_k = ""
	_vorrat_offen.clear()
