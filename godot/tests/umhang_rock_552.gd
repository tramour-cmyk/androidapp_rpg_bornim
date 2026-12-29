# Rücken-Umhang 552, Messwerkzeug (kein Test): Rocktiefe der Robe unter dem Becken. Der Glockensaum der Robe stellt im Stand nach
# hinten aus und stach durch das untere Viertel des Umhangs (Bello 28.12., Lösung 5b von Gemini: Rocktiefe messen, zweite Sperrfläche
# nur für die Robenkörper). In der Ruhelage des Baus steht der Rock der Frau nicht weiter hinten als die Hüfte, erst der Stand drückt
# ihn hinaus: gemessen wird deshalb hier, am Helden des Spiels ohne Umhang, über alle Bilder von „Stehen“, im Raum des Beckens.
# Ausgabe je Tracht aus daten/umhang.json feder.rock.trachten: „ROCK552 <Tracht> <oben> <unten>“ = Tiefe einer schrägen Fläche hinter
# dem Becken (m) auf Beckenhöhe und auf Saumhöhe des Umhangs, die alle Ecken des Rocks unter dem Becken vor sich lässt.
# tools/blender348/v3/umhang_rock.sh trägt die Werte als masse.<Tracht>.rock_d = [oben, unten] ein; skripte/umhang.gd legt die Sperrfläche danach.
#   godot --headless --path godot -s res://tests/umhang_rock_552.gd
extends SceneTree

const KEIN_KOERPER := ["Hauer", "Icosphere", "Leib_HAND", "Leib_FUSS"]
const ARM := ["arm", "hand", "clavicle"]
const KEIN_TEIL := ["eye", "brow", "hair", "haar", "bart", "beard", "regular", "zopf"]

func _initialize() -> void:
	_lauf.call_deferred()

func _ist_koerper(n: String) -> bool:
	if n in KEIN_KOERPER or n.begins_with("Cape_"): return false
	var nl := n.to_lower()
	for k in KEIN_TEIL:
		if nl.contains(k): return false
	return true

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("UMHANGROCK552 ohne Kaufdaten"); quit(1); return
	Beute.plaetze_aus_probe = []
	var d := Umhang.daten()
	var rock: Dictionary = d.get("feder", {}).get("rock", {})
	var n := 0
	for hk in ["Wachsoldat", "Zauberlehrling", "Jägerkind", "Klosterschüler", "Wanderer"]:
		for volk: String in HeldFigur.VOLK_MODELL:
			for g in ["m", "w"]:
				var kurz := String(HeldFigur.VOLK_MODELL[volk])
				var wahl := {"herkunft": hk, "volk": kurz, "aussehen": {"geschlecht": g}}
				var modell := ("" if kurz == "HUMAN" else kurz + "_") + String(HeldFigur.tracht(wahl).get("modell", ""))
				if not d["masse"].has(modell) or not (rock.get("trachten", []) as Array).any(func(t): return modell.contains(String(t))): continue
				var aus: Dictionary = BrsHeld.fuer_spiel("Test", volk, hk).ausruestung.duplicate()
				for p in ["CLOAK", "MAIN_HAND", "OFF_HAND"]: aus.erase(p)
				wahl["ausruestung"] = aus
				var m := HeldFigur.baue(wahl, [])
				if m == null: continue
				root.add_child(m)
				var r := _miss(m, d["masse"][modell], rock)
				print("ROCK552 %s %.4f %.4f" % [modell, r[0], r[1]])
				m.queue_free()
				await process_frame
				n += 1
	print("UMHANGROCK552 %d Trachten gemessen" % n)
	quit(0)

## [Tiefe auf Beckenhöhe, Tiefe auf Saumhöhe] der Fläche hinter dem Rock (m), siehe Kopf
func _miss(m: Node3D, ma: Dictionary, rock: Dictionary) -> Array:
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	var be := sk.find_bone("pelvis")
	var ruhe := sk.get_bone_global_rest(be)
	var ts := float(ma["torso_s"])
	var hueft := float(ma["max_hip_d"])
	var saum := float(ma["z_bottom"])
	var oben := ruhe.origin.y - float(rock.get("ab", 0.0)) * ts
	var unten := saum - float(rock.get("unter", 0.0)) * ts
	var breit := float(ma["half_w_bot"])
	var pkt: Array[Vector2] = []
	var an := ap.get_animation("Stehen")
	ap.play("Stehen", 0.0)
	var bilder := int(rock.get("bilder", 1))
	for bild in bilder:
		ap.seek(an.length * bild / bilder, true)
		sk.force_update_all_bone_transforms()
		var ins_becken := ruhe * sk.get_bone_global_pose(be).affine_inverse()
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var x := mi as MeshInstance3D
			if not x.visible or x.skin == null or not _ist_koerper(String(x.name)): continue
			var je := []
			je.resize(x.skin.get_bind_count())
			for i in x.skin.get_bind_count():
				var bi := x.skin.get_bind_bone(i)
				if bi < 0: bi = sk.find_bone(x.skin.get_bind_name(i))
				je[i] = (ins_becken * sk.get_bone_global_pose(bi) * x.skin.get_bind_pose(i)) if bi >= 0 else Transform3D.IDENTITY
			for s in x.mesh.get_surface_count():
				var arr := x.mesh.surface_get_arrays(s)
				var sv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				if arr[Mesh.ARRAY_BONES] == null or sv.is_empty(): continue
				var sb: PackedInt32Array = arr[Mesh.ARRAY_BONES]
				var sw: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
				var k := sb.size() / sv.size()
				for i in sv.size():
					var p := Vector3.ZERO
					for j in k:
						if sw[i * k + j] > 0.001: p += ((je[sb[i * k + j]] as Transform3D) * sv[i]) * sw[i * k + j]
					if p.y > oben or p.y < unten or absf(p.x) > breit: continue
					var gr := 0
					for j in range(1, k):
						if sw[i * k + j] > sw[i * k + gr]: gr = j
					var bn := String(x.skin.get_bind_name(sb[i * k + gr]))
					if bn == "": bn = sk.get_bone_name(x.skin.get_bind_bone(sb[i * k + gr]))
					if ARM.any(func(t): return bn.contains(t)): continue   # Ärmel hängen neben dem Rock, gehören nicht dazu
					pkt.append(Vector2(p.y, -p.z))   # Höhe, Tiefe (der Held blickt nach +Z, hinten ist -Z)
	if pkt.is_empty(): return [hueft, hueft]
	# Fläche hinter allen Ecken: Neigung aus der tiefsten Ecke der oberen und der unteren Hälfte, dann so weit hinaus, dass keine
	# Ecke dahinter liegt; angegeben als Tiefe auf Beckenhöhe und auf Saumhöhe
	var mitte := 0.5 * (oben + unten)
	var o := Vector2(oben, hueft); var u := Vector2(unten, hueft)
	for q: Vector2 in pkt:
		if q.x >= mitte and q.y > o.y: o = q
		if q.x < mitte and q.y > u.y: u = q
	var neig := maxf(0.0, (u.y - o.y) / maxf(0.01, o.x - u.x))   # Tiefe je Meter abwärts; ein Rock, der unten enger wird, zählt als gerade
	var tief := 0.0
	for q: Vector2 in pkt: tief = maxf(tief, q.y - neig * (ruhe.origin.y - q.x))
	return [tief, tief + neig * (ruhe.origin.y - saum)]
