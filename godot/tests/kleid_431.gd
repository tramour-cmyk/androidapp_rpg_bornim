extends SceneTree
# 431h A (Chef 16.11., 10:08): der Held traegt genau das, was in den Ausruestungsplaetzen steht (heldfigur.gd kleide, held_klassen.py
# schrank). Je Herkunft und Geschlecht: (1) mit der Startausruestung (welt.start) sind die Teile jedes belegten Platzes zu sehen, der Leib
# dort nicht, und die Startausruestung belegt Oberkoerper, Arme (ausser Zauberlehrling: Robe mit Aermeln) und Beine; (2) ohne Kleidung kein Teil der Tracht, alle acht Leibstuecke
# sichtbar, kein „unter_“ an; (3) nur der Oberkoerper leer: Leibstuecke nach „leib“, Kleidung unter dem Oberkoerper („unter“) da.
# 2045: traegt der Gegenstand ein MakeHuman-Teil (Kutte), gilt dessen Platz und „deckt“ als verdeckt, der Leib nach seinem „leib“.
# Braucht daten/held_*.bin mit „teile“ (Bau nach 431h); sonst „KLEID431 ohne Daten“.
# godot --headless --path godot -s res://tests/kleid_431.gd   -> „KLEID431 0 Fehler“, Ende 0/1

var falsch := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)

func netze(m: Node3D) -> Dictionary:
	var d := {}
	for mi in m.find_children("*", "MeshInstance3D", true, false): d[String(mi.name)] = mi
	return d

func unter(mi: MeshInstance3D, p: String) -> float:
	var me := mi.mesh as ArrayMesh
	for i in me.get_blend_shape_count():
		if String(me.get_blend_shape_name(i)) == "unter_" + p: return mi.get_blend_shape_value(i)
	return -1.0

func _init() -> void:
	Beute.plaetze_aus_probe = []   # prüft den Umhang, der in den Daten bleibt (Umhang ruht, Chef 14.12., 20:24): alle Plätze an
	Umhang.aus_probe = true   # 552 (Chef 19.12.): der Held trägt jetzt den Rücken-Umhang (umhang.gd, geprüft in umhang_552); hier bleibt der alte Weg geprüft, der für Körper ohne Rücken-Umhang weiter gilt
	var info := HeldFigur.lade_info()
	var mit := 0
	for k in info.get("trachten", {}): mit += int((info["trachten"][k] as Dictionary).has("teile"))
	if mit == 0:
		print("KLEID431 ohne Daten (held-klassen.json ohne teile)")
		quit(0)
		return
	for h in ["Wachsoldat", "Zauberlehrling", "Jägerkind", "Herumtreiber", "Klosterschüler", "Kräutersammler", "Schmiedelehrling", "Wanderer"]:
		for g in ["m", "w"]:
			if not HeldFigur.da(h, g): pruefe(false, "%s %s: Figur fehlt" % [h, g]); continue
			var hw := BrsHeld.fuer_spiel("Test", "Mensch", h)
			# 431h: Robe mit Aermeln (Arme leer); Wachsoldat: Aermel am Kettenhemd, die Armwickel zeigen an seiner Tracht kein eigenes Teil
			var pflicht := ["CHEST", "LEGS"] if h == "Zauberlehrling" else ["CHEST", "ARMS", "LEGS"]
			var mit_teil := ["CHEST", "LEGS"] if h in ["Zauberlehrling", "Wachsoldat", "Klosterschüler"] else ["CHEST", "ARMS", "LEGS"]
			for p in pflicht: pruefe(hw.ausruestung.has(p), "%s: Start ohne %s" % [h, p])
			var modell := String(HeldFigur.tracht({"herkunft": h, "aussehen": {"geschlecht": g}})["modell"])
			var teile: Dictionary = info["trachten"].get(modell, {}).get("teile", {})
			pruefe(not teile.is_empty(), "%s: keine Teile je Platz" % modell)
			for p in mit_teil: pruefe(teile.has(p), "%s: kein Teil fuer %s" % [modell, p])
			var faelle := {"start": hw.ausruestung.duplicate(), "nackt": {"MAIN_HAND": hw.ausruestung.get("MAIN_HAND")},
				"ohne_rumpf": hw.ausruestung.duplicate()}
			(faelle["ohne_rumpf"] as Dictionary).erase("CHEST")
			for f in faelle:
				var aus: Dictionary = faelle[f]
				var m := HeldFigur.baue({"herkunft": h, "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": aus}, [])
				if m == null: pruefe(false, "%s %s %s: keine Figur" % [h, g, f]); continue
				var n := netze(m)
				var wo := "%s %s %s" % [h, g, f]
				# Stufe 2: Robe ohne Rock zeigt die Hose aus dem Kleiderschrank (kleid_stufe2_431 prueft das)
				var rock := String(info["trachten"][modell].get("rock", ""))
				var hose := rock != "" and info.has("schrank") and not (aus.get(rock) is Dictionary) and aus.get("LEGS") is Dictionary
				# 2045: MakeHuman-Teil des Gegenstands (HeldFigur.MH_GEGENSTAND, Kutte): deckt seinen Platz und „deckt“, Leib nach „leib“
				var mhk := HeldFigur.mh_teil(String(aus["CHEST"].get("base", "")) if aus.get("CHEST") is Dictionary else "", g.to_upper())
				var mh_weg := []; var mh_leib := []
				if mhk != "":
					mh_weg = [String(HeldFigur.MH_SCHRANK[mhk]["platz"])] + Array(HeldFigur.MH_SCHRANK[mhk].get("deckt", []))
					mh_leib = Array(HeldFigur.MH_SCHRANK[mhk]["leib"])
					for nm in HeldFigur.MH_SCHRANK[mhk]["netze"]:
						pruefe(n.has(nm) and (n[nm] as MeshInstance3D).visible, "%s: %s fehlt oder unsichtbar" % [wo, nm])
				for p in teile:
					for nm in teile[p]:
						pruefe(n.has(nm), "%s: Netz %s fehlt" % [wo, nm])
						if n.has(nm): pruefe((n[nm] as MeshInstance3D).visible == (aus.get(p) is Dictionary and not (hose and p == "LEGS") and not (p in mh_weg)), "%s: %s (%s) sichtbar %s" % [wo, nm, p, (n[nm] as MeshInstance3D).visible])
				# Leib: jedes Stueck da, wenn kein gezeigter Platz es deckt; ausgezogen alle acht da, kein unter_ an; Start: Rumpf weg
				var leib: Dictionary = info["trachten"][modell].get("leib", {})
				pruefe(leib.size() == 8, "%s: %d Leibstuecke statt 8" % [modell, leib.size()])
				for ln in leib:
					pruefe(n.has(ln), "%s: %s fehlt" % [wo, ln])
					if not n.has(ln) or hose: continue
					var soll: bool = not Array(leib[ln]).any(func(p): return aus.get(p) is Dictionary and not (p in mh_weg)) and not (ln in mh_leib)
					pruefe((n[ln] as MeshInstance3D).visible == soll, "%s: %s sichtbar %s statt %s" % [wo, ln, (n[ln] as MeshInstance3D).visible, soll])
					if f == "nackt":
						pruefe((n[ln] as MeshInstance3D).visible, "%s: %s ausgezogen nicht da" % [wo, ln])
						for q in ["CHEST", "ARMS", "LEGS", "CLOAK", "HEAD"]: pruefe(unter(n[ln], q) <= 0.0, "%s: %s unter_%s an" % [wo, ln, q])
				if f == "start" and n.has("Leib_RUMPF"): pruefe(not (n["Leib_RUMPF"] as MeshInstance3D).visible, "%s: Rumpf unter der Kleidung zu sehen" % wo)
				for un in info["trachten"][modell].get("unter", {}):
					var pp: Array = info["trachten"][modell]["unter"][un]
					if n.has(un): pruefe((n[un] as MeshInstance3D).visible == (aus.get(pp[0]) is Dictionary and not (aus.get(pp[1]) is Dictionary)), "%s: %s sichtbar falsch" % [wo, un])
				m.free()
	print("KLEID431 %d Fehler" % falsch)
	quit(1 if falsch > 0 else 0)
