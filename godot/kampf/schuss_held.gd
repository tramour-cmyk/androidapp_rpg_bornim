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
			DAUER = float(e.get("ende_s", l)) / tempo
	set_process(false)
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
	figur._play(bewegung, float(lade().get("blende_s", 0.15)))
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


## wie schuss.gd: Lage der Hand in der Welt; die Zughand erst, wenn der Pfeil an der Sehne liegt (vorher null: kein Pfeil zu sehen)
func hand_welt(sk: Skeleton3D, sd: String) -> Variant:
	var rechts := sd == "arm_r"
	if rechts and (t < auf or t < 0.0):
		return null
	var b := sk.find_bone("hand_r" if rechts else "hand_l")
	if b < 0:
		return null
	return sk.global_transform * sk.get_bone_global_pose(b).origin
