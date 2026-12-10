extends SceneTree
# Viktor (Chef 09.12., 21:33 zum Zwerg im Hauptmenü: „als ob ihm eigentlich bloß die Beine abgeschnitten worden sind, weil seine Arme
# auch so unendlich lang sind“): je Volk und Geschlecht am Helden in „Stehen“ (Arme hängen), wie weit die Hand am Bein hinabreicht.
# Maß: tiefstes Fingerglied der Hände zwischen Hüftgelenk (0) und Kniegelenk (1). Gemessen 09.12.: Mensch 0,26/0,22, Elf 0,21/0,18,
# Hügelvolk 0,33/0,27, Orkblütiger 0,32/0,26; Zwerg vorher 0,90/0,69 (Hand am Knie), mit dem Armziel (voelker.py 'arm') 0,28/0,20.
# Richtig: die Hand endet am Oberschenkel über seiner Mitte (0 bis GRENZE), bei jedem Volk.
# Aufruf: godot --headless --path . -s res://tests/arm_volk.gd   (ohne Kaufmodelle 0 Fehler)
const VOELKER := ["Mensch", "Elf", "Zwerg", "Hügelvolk", "Orkblütiger"]
const GRENZE := 0.5
var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	if not HeldFigur.da():
		print("ARMVOLK ohne Kaufmodelle, 0 Fehler"); quit(0); return
	for v in VOELKER:
		for g in ["m", "w"]:
			var b := BrsHeld.neu(v, "Wachsoldat")
			b.ausstatten()
			var vm := HeldFigur.volk_modell(v)
			var mats := []
			var m := HeldFigur.baue({"herkunft": "Wachsoldat", "volk": vm, "aussehen": HeldFigur.vorgabe("Wachsoldat", g, vm), "ausruestung": {}}, mats)
			if m == null: print("FEHLER ARMVOLK Figur fehlt ", v, " ", g); fehler += 1; continue
			root.add_child(m)
			var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
			if ap and ap.has_animation("Stehen"): ap.play("Stehen"); ap.seek(0.4, true); ap.pause()
			for k in 3: await process_frame
			var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
			if OS.get_environment("KNOCHEN") != "" and v == "Mensch" and g == "m":
				var namen := []
				for i in sk.get_bone_count(): namen.append(sk.get_bone_name(i))
				print("KNOCHEN ", namen)
			var P := func(n: String) -> Vector3: return (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n))).origin
			var R := func(n: String) -> Vector3: return (sk.global_transform * sk.get_bone_global_rest(sk.find_bone(n))).origin
			var tief := 9.0
			var kopf := (P.call("Head") as Vector3).y
			for i in sk.get_bone_count():
				var n := sk.get_bone_name(i)
				if n.begins_with("middle") or n.begins_with("index") or n.begins_with("ring"):
					tief = minf(tief, (sk.global_transform * sk.get_bone_global_pose(i)).origin.y)
			var huefte: float = ((P.call("thigh_l") as Vector3).y + (P.call("thigh_r") as Vector3).y) / 2.0
			var knie: float = ((P.call("calf_l") as Vector3).y + (P.call("calf_r") as Vector3).y) / 2.0
			var schulter: float = (P.call("upperarm_l") as Vector3).y
			var arm: float = (R.call("upperarm_l") as Vector3).distance_to(R.call("lowerarm_l")) + (R.call("lowerarm_l") as Vector3).distance_to(R.call("hand_l"))
			var hand: float = (R.call("hand_l") as Vector3).distance_to(R.call("middle_03_l")) if sk.find_bone("middle_03_l") >= 0 else -1.0
			var spann: float = (R.call("hand_l") as Vector3).distance_to(R.call("hand_r"))
			var am_bein: float = (huefte - tief) / (huefte - knie)
			if am_bein < 0.0 or am_bein > GRENZE:
				fehler += 1
				print("FEHLER ARMVOLK %s %s: Hand am Bein %.2f, richtig 0 bis %.1f" % [v, g, am_bein, GRENZE])
			print("ARMMASS %-12s %s Kopfgelenk %.3f Schulter %.3f Huefte %.3f Knie %.3f Finger %.3f | Hand am Bein %.2f (0 Huefte, 1 Knie) | Arm %.3f Hand %.3f Spanne Handgelenke %.3f" % [v, g, kopf, schulter, huefte, knie, tief, am_bein, arm, hand, spann])
			m.queue_free()
			await process_frame
	print("ARMVOLK %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
