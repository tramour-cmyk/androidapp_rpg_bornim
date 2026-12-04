# 4.4.1 Weg 2 (Chef 04.12.2026, Anlauf 2: „es sieht jetzt mal nach einem Griff aus. Ja, bitte.“): im Kampf hält der Held eine
# Einhandwaffe in der festen Faust wie unterwegs (skripte/tragen.gd faust_feste, faust_waffe; daten/faust_einhand.json): die Finger aus
# der Datei, die Waffe im Loch der Faust. Läuft als letzte Schicht (wie faustgriff.gd), nach Ausholen und Haltung.
extends SkeletonModifier3D

var waffe: Node3D = null     # Waffe an ihrer Halterung (BoneAttachment3D am Knochen [knochen])
var knochen := -1
var seite := "r"

func _process(_dt: float) -> void:
	if get_parent() != null and get_index() != get_parent().get_child_count() - 1: get_parent().move_child(self, -1)

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or waffe == null or not is_instance_valid(waffe) or knochen < 0: return
	if not Tragen.faust_feste(sk, seite): return
	waffe.transform = sk.get_bone_global_pose(knochen).affine_inverse() * Tragen.faust_waffe(sk, seite)
