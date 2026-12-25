class_name PipelineAblage
## Samuel (Pico 09.12.: nach dem Ortsaufbau gut 2 s bis zum ersten Bild): das erste Bild eines Orts wartet, bis der Grafiktreiber die
## Pipelines gebaut hat. Godot legt sie in user://vulkan/pipelines.<Verfahren>.<Gerät>.cache ab, damit der nächste Start sie nicht neu
## baut. In Godot 4.7.2 ist diese Ablage auf Android fast immer unbrauchbar (godotengine/godot#124983, #125523, kein Fix gemischt): wird
## gespeichert, während noch Pipelines entstehen, schreibt der Treiber weniger, als Godot vorher abgefragt hat, und die Datei ist länger,
## als ihr Kopf sagt; beim nächsten Start verwirft Godot sie ganz. Hier wird sie, wenn das Spiel ruht (Pause, nach dem Betreten), auf
## Kopf plus angegebene Länge gekürzt; so lädt Godot sie wieder (Umgehung aus #124983). Kopf wie PipelineCacheHeader in
## drivers/vulkan/rendering_device_driver_vulkan.h (4.7.2): magic, data_size (je 32 Bit), data_hash (64), vendor, device, driver (je 32),
## uuid (16 Byte), driver_abi (8 Bit), auf 48 Byte aufgefüllt. Prüfung: tests/pipelineablage_test.gd.

const ORDNER := "user://vulkan"
const KOPF := 48
const MAGIE := 869                 # 868 + VK_PIPELINE_CACHE_HEADER_VERSION_ONE
static var beim_start := ""        # Befund beim Start, für die Feedback-Zeile (messung.gd)


## Befund jeder Ablage: [Pfad, Länge, Länge laut Kopf] (Länge laut Kopf -1: kein Kopf von Godot)
static func ablagen() -> Array:
	var r := []
	var d := DirAccess.open(ORDNER)
	if d == null: return r
	for n in d.get_files():
		if not (n.begins_with("pipelines.") and n.ends_with(".cache")): continue
		var p := ORDNER.path_join(n)
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null: continue
		var laenge := f.get_length()
		var soll := -1
		if laenge > KOPF and f.get_32() == MAGIE: soll = KOPF + f.get_32()
		r.append([p, laenge, soll])
	return r


## eine Zeile für das Feedback: Größe und ob Godot die Ablage laden kann
static func befund() -> String:
	var t := PackedStringArray()
	for a in ablagen():
		var zustand := "gültig" if a[1] == a[2] else ("zu lang, verworfen" if a[2] > 0 and a[1] > a[2] else "unbekannt")
		t.append("%s %d KB %s" % [String(a[0]).get_file(), int(a[1]) / 1024, zustand])
	return ", ".join(t) if not t.is_empty() else "keine"


static func start() -> void:
	beim_start = befund()


## Rostock 24.12. (Technikbericht Build 332, A56: Ablage beim Start und danach zu lang): Godot speichert die Ablage jedes Mal neu, wenn
## sie um ein Stück gewachsen ist, also auch lange nach dem Betreten; einmal heilen reicht nicht. Der Zeitgeber sieht alle „wieder_s“
## (daten/pipelineablage.json) nach und kürzt, was zu lang ist (heile schreibt nur dann). Dazu heilt spiel.gd bei Pause und nach jedem Kampf.
const DATEN := "res://daten/pipelineablage.json"

static func wieder_s() -> float:
	var j = JSON.parse_string(FileAccess.get_file_as_string(DATEN)) if FileAccess.file_exists(DATEN) else null
	return float(j.get("wieder_s", 0.0)) if j is Dictionary else 0.0

static func wache(eltern: Node) -> Timer:
	var s := wieder_s()
	if s <= 0.0: return null
	var t := Timer.new()
	t.wait_time = s
	t.autostart = true
	t.timeout.connect(heile)
	eltern.add_child(t)
	return t


## kürzt jede zu lange Ablage auf Kopf plus angegebene Länge; gibt die Zahl der gekürzten zurück.
## Rostock 25.12. (Build 333, A56: Ablage 19 Minuten lang „zu lang, verworfen“, trotz Zeitgeber): bis dahin schrieb heile eine
## Nebendatei „.neu“ und benannte sie mit DirAccess.rename_absolute um. Das geht in Godot 4.7.2 immer über ACCESS_FILESYSTEM
## (core/io/dir_access.cpp), auf Android also über DirAccessJAndroid und die Java-Schicht, nicht über DirAccessUnix wie alles andere
## unter user:// (platform/android/os_android.cpp); der Rückgabewert blieb ungenutzt. Jetzt wird die Datei an Ort und Stelle
## gekürzt (FileAccess.resize, unter user:// FileAccessUnix, ftruncate): keine Nebendatei, kein Umbenennen. Jeder Schritt steht
## im Protokoll (Zeilen PIPELINEABLAGE), auch ein Fehlschlag.
static func heile() -> int:
	var n := 0
	_reste_weg()
	for a in ablagen():
		if int(a[2]) <= KOPF or int(a[1]) <= int(a[2]): continue   # gültig, zu kurz (wird gerade geschrieben) oder fremd
		var f := FileAccess.open(String(a[0]), FileAccess.READ_WRITE)
		if f == null:
			print("PIPELINEABLAGE FEHLER öffnen %s: %s" % [String(a[0]).get_file(), error_string(FileAccess.get_open_error())])
			continue
		var e := f.resize(int(a[2]))
		f.close()
		if e == OK:
			n += 1
			print("PIPELINEABLAGE gekürzt %s: %d auf %d Byte" % [String(a[0]).get_file(), int(a[1]), int(a[2])])
		else:
			print("PIPELINEABLAGE FEHLER kürzen %s: %s" % [String(a[0]).get_file(), error_string(e)])
	return n


## räumt Nebendateien „.neu“ der früheren Fassung weg (bleiben liegen, wo das Umbenennen scheiterte)
static func _reste_weg() -> void:
	var d := DirAccess.open(ORDNER)
	if d == null: return
	for r in d.get_files():
		if not (r.begins_with("pipelines.") and r.ends_with(".cache.neu")): continue
		var e := d.remove(r)
		print("PIPELINEABLAGE Rest %s: %s" % [r, "gelöscht" if e == OK else "FEHLER " + error_string(e)])
