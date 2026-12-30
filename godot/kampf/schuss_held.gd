# (7) Teil B (Chef 06.12., 19:28: Schuss für Held und Söldner; 10.12., 20:49: „ein richtiger Pfeil. Und der surrt und fliegt.“):
# Held und Gefährten mit Bogen schießen sichtbar. Anders als der Späher (schuss.gd rechnet die Arme) spielen sie gekaufte
# Bewegungen aus Bow & Arrow (tools/blender348/v3/schuss_kampf.py, daten/schuss-bewegungen.bin). Dieses Stück hat nach außen dieselben
# Namen wie schuss.gd (LOS, DAUER, verschieben, schiessen, hand_welt, fertig), damit Pfeil, Klang und Kampfort (kampf_ui.gd
# _pfeil_flug, kampfort.gd, klang.gd) ohne Änderung mitgehen. Nur Bild: keine Regel, keine Trefferrechnung.
# Zahlen: regeln/schuss_held.json.
extends Node

signal fertig

const REGEL := "res://regeln/schuss_held.json"
static var regel: Dictionary = {}

## Zeit (s) ab Beginn der Bewegung, bis der Pfeil die Sehne verlässt, und Dauer der ganzen Bewegung (wie schuss.gd)
var LOS := 0.7
var DAUER := 1.2
## ab hier (s) liegt der Pfeil an der Zughand
var auf := 0.0
## ab hier (s) liegt er auf der Sehne; davor trägt ihn die Zughand vom Köcher zum Bogen
var sehne := 0.0
## so lange (s) greift die Hand die Sehne, bis sie an ihr liegt
var zieht := 0.0
## ab hier (s der Bewegung) spielt der Schuss, wenn der Pfeil in der Ruhehaltung schon auf der Sehne liegt (einstieg_s); sonst 0
var einstieg := 0.0
var figur: Node3D = null
var bewegung := ""
var tempo := 1.0
var vor := 0.0
var t := -1.0
## wie schuss.gd, damit der Schichten-Schlüssel der Figur sie lesen kann (figur.gd _schichten_schluessel; ohne sie warf er in jedem
## Bild mit Bogen einen Skriptfehler, gemessen 24.12.: 1227 in einem Testlauf). Dieses Stück rechnet keine Knochen: sie bleiben, wie sie sind
var active := false
var _wartet := false
var ziel := Vector3.ZERO


static func lade() -> Dictionary:
	if regel.is_empty() and FileAccess.file_exists(REGEL):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGEL))
		if j is Dictionary:
			regel = j
	return regel


## die erste Bewegung aus der Regel, die [ap] hat; sonst ""
static func waehle(ap: AnimationPlayer) -> String:
	if ap == null:
		return ""
	for e: Dictionary in lade().get("bewegungen", []):
		if ap.has_animation(String(e.get("name", ""))):
			return String(e["name"])
	return ""


## Godot schaltet _process beim Eintritt in den Baum selbst ein; bis zum ersten schiessen steht die Zeit still (sonst Leerschuss)
func _ready() -> void:
	set_process(t > -1.0)


func einrichten(f: Node3D, ap: AnimationPlayer) -> bool:
	figur = f
	bewegung = waehle(ap)
	if bewegung == "":
		return false
	for e: Dictionary in lade().get("bewegungen", []):
		if String(e.get("name", "")) == bewegung:
			tempo = float(e.get("tempo", 1.0))
			var l: float = ap.get_animation(bewegung).length
			LOS = float(e.get("los_s", l * 0.6)) / tempo
			auf = float(e.get("pfeil_auf_s", 0.0)) / tempo
			sehne = float(e.get("pfeil_sehne_s", e.get("pfeil_auf_s", 0.0))) / tempo
			zieht = float(e.get("sehne_zieht_s", 0.0)) / tempo
			DAUER = float(e.get("ende_s", l)) / tempo
			if ap.has_animation(f.BOGEN_RUHE) and float(e.get("einstieg_s", 0.0)) > 0.0:
				einstieg = float(e["einstieg_s"])
				LOS -= einstieg / tempo
				DAUER -= einstieg / tempo
				auf = 0.0
				sehne = 0.0
				zieht = 0.0
	return true


func verschieben(s: float) -> void:
	vor = maxf(s, 0.0)


func schiessen(_auf: Vector3) -> void:
	t = -vor
	vor = 0.0
	set_process(true)
	if t >= 0.0:
		_spiele()


func _spiele() -> void:
	if figur == null or not is_instance_valid(figur) or figur.anim == null:
		return
	figur._play(bewegung, float(lade().get("blende_s", 0.15)), einstieg)
	figur.anim.speed_scale = tempo


func _process(delta: float) -> void:
	var war := t
	t += delta
	if war < 0.0 and t >= 0.0:
		_spiele()
	if t >= DAUER:
		t = -1.0
		set_process(false)
		fertig.emit()


## die Zughand hat den Pfeil aus dem Köcher und trägt ihn zum Bogen (kampf_ui.gd Pfeil: noch nicht auf der Sehne)
func pfeil_in_hand() -> bool:
	return t >= auf and t < sehne


## Länge des Pfeils (m) nach dem Körper des Schützen: Arm (Schulter bis Hand) und Schulterbreite mal pfeil_je_spanne, so ragt er im
## vollen Auszug eine Handbreit über den Bogen (gemessen 24.12.: Auszug Mensch 0,82 m, Zwerg 0,81, Hügelvolk 0,48, Elf 0,70,
## Orkblütiger 0,90). 0, wenn das Gerüst die Knochen nicht hat oder die Regel fehlt
func pfeil_lang() -> float:
	var sk := figur.find_child("Skeleton3D", true, false) as Skeleton3D if figur != null else null
	var je: float = float(lade().get("pfeil_je_spanne", 0.0))
	if sk == null or je <= 0.0:
		return 0.0
	var b := [sk.find_bone("upperarm_r"), sk.find_bone("upperarm_l"), sk.find_bone("lowerarm_l"), sk.find_bone("hand_l")]
	if b.min() < 0:
		return 0.0
	var spanne := 0.0
	for i in range(1, b.size()):
		spanne += sk.get_bone_global_rest(b[i]).origin.distance_to(sk.get_bone_global_rest(b[i - 1]).origin)
	return spanne * je * absf(sk.global_transform.basis.get_scale().x)


## wie weit die Sehne zur Zughand gezogen ist: 0 gerade am Bogen, 1 an der Hand (vom Auflegen bis zum Lösen)
func sehne_zug() -> float:
	if t < sehne or t >= LOS:
		return 0.0
	return 1.0 if zieht <= 0.0 else clampf((t - sehne) / zieht, 0.0, 1.0)


## wo Nocke und Sehne an der Zughand liegen (Welt): zwischen den Mittelgliedern von Zeige- und Mittelfinger, wie
## bogen_ruhe_pfeil.py finger_anker_r; ohne Fingerknochen das Handgelenk, ohne Hand null
static func zughand(sk: Skeleton3D) -> Variant:
	var z := sk.find_bone("index_02_r")
	var m := sk.find_bone("middle_02_r")
	if z >= 0 and m >= 0:
		return sk.global_transform * ((sk.get_bone_global_pose(z).origin + sk.get_bone_global_pose(m).origin) * 0.5)
	var b := sk.find_bone("hand_r")
	return null if b < 0 else sk.global_transform * sk.get_bone_global_pose(b).origin


## wie schuss.gd: Lage der Hand in der Welt; die Zughand erst, wenn sie den Pfeil hat (vorher null: kein Pfeil zu sehen)
func hand_welt(sk: Skeleton3D, sd: String) -> Variant:
	var rechts := sd == "arm_r"
	if rechts and (t < auf or t < 0.0):
		return null
	if rechts:
		return zughand(sk)
	var b := sk.find_bone("hand_l")
	if b < 0:
		return null
	return sk.global_transform * sk.get_bone_global_pose(b).origin
