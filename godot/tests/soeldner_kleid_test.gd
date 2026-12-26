# Prueft, dass aufruf.gd fuer jeden Soeldner (BrsHeld) das Feld "kleid" aus dessen eigener Ausruestung
# setzt (analog party[0].hero["kleid"], 431h) und dass bei jeder Tracht Leib_RUMPF sowie alle uebrigen
# durch angelegte Stuecke verdeckten Leibteile ausgeblendet sind.
# Aufruf: godot --headless --path godot -s res://tests/soeldner_kleid_test.gd -> "SOELDNERKLEID 0 Fehler"
extends SceneTree

const Aufruf = preload("res://kampf/aufruf.gd")

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruefe(ok: bool, was: String) -> void:
	if ok:
		print("gut  ", was)
	else:
		fehler += 1
		print("FEHLER SOELDNERKLEID ", was)


func _netze(m: Node3D) -> Dictionary:
	var d := {}
	for mi: Node in m.find_children("*", "MeshInstance3D", true, false):
		d[String(mi.name)] = mi
	return d


func _pruefe_leib(wo: String, n: Dictionary, tr: Dictionary, aus: Dictionary, g: String) -> void:
	var leib: Dictionary = tr.get("leib", {})
	if leib.is_empty():
		return
	var mhk := HeldFigur.mh_teil(String((aus["CHEST"] as Dictionary).get("base", "")) if aus.get("CHEST") is Dictionary else "", g.to_upper())
	var mh_weg: Array = []
	var mh_leib: Array = []
	if mhk != "":
		mh_weg = [String(HeldFigur.MH_SCHRANK[mhk]["platz"])] + Array(HeldFigur.MH_SCHRANK[mhk].get("deckt", []))
		mh_leib = Array(HeldFigur.MH_SCHRANK[mhk]["leib"])
	_pruefe(n.has("Leib_RUMPF") and not (n["Leib_RUMPF"] as MeshInstance3D).visible, "%s: Leib_RUMPF ausgeblendet" % wo)
	for ln: Variant in leib:
		var ln_s := String(ln)
		_pruefe(n.has(ln_s), "%s: %s vorhanden" % [wo, ln_s])
		if not n.has(ln_s):
			continue
		var soll: bool = not Array(leib[ln]).any(func(p: Variant) -> bool: return aus.get(String(p)) is Dictionary and not (String(p) in mh_weg)) and not (ln_s in mh_leib)
		_pruefe((n[ln_s] as MeshInstance3D).visible == soll, "%s: %s sichtbar %s statt %s" % [wo, ln_s, (n[ln_s] as MeshInstance3D).visible, soll])


func _lauf() -> void:
	var info: Dictionary = HeldFigur.lade_info()
	var mit_teile := 0
	for k: Variant in info.get("trachten", {}):
		if (info["trachten"][k] as Dictionary).has("teile"):
			mit_teile += 1
	var herkuenfte: Array = BrsHeld.herkuenfte()
	_pruefe(not herkuenfte.is_empty(), "Herkuenfte vorhanden (%d)" % herkuenfte.size())

	var trachten_geprueft := 0
	for hk_v: Variant in herkuenfte:
		var hk := String(hk_v)
		var held_hk := "Zauberlehrling" if hk == "Wachsoldat" else "Wachsoldat"
		var held := BrsHeld.fuer_spiel("Ansgar", "Mensch", held_hk)
		var merc := BrsHeld.fuer_spiel("Mira", "Mensch", hk)
		var a := Aufruf.new()
		root.add_child(a)
		var ok_start: bool = a.starte("WOLVES", held, merc, "wald", "tag", 2, -1, -1, 7)
		_pruefe(ok_start and a.kampf != null, "%s: Aufruf startet mit Soeldner" % hk)
		if ok_start and a.kampf != null:
			for _i: int in 3:
				await process_frame
			var mf: Variant = a.kampf.mars.find("merc")
			_pruefe(mf != null and mf.hero.has("kleid") and mf.hero["kleid"] is Dictionary, "%s: aufruf.gd setzt merc.hero['kleid']" % hk)
			if mf != null and mf.hero.has("kleid") and mf.hero["kleid"] is Dictionary:
				var kl: Dictionary = mf.hero["kleid"] as Dictionary
				_pruefe(not kl.is_empty() and kl == merc.ausruestung, "%s: merc.hero['kleid'] entspricht eigener Ausruestung" % hk)
				_pruefe(kl != held.ausruestung or hk == held_hk, "%s: merc.hero['kleid'] nicht vom Helden kopiert" % hk)
				if mit_teile > 0:
					for g: String in ["m", "w"]:
						if not HeldFigur.da(hk, g):
							_pruefe(false, "%s %s: Figur fehlt" % [hk, g])
							continue
						var modell := String(HeldFigur.tracht({"herkunft": hk, "aussehen": {"geschlecht": g}})["modell"])
						var tr: Dictionary = info.get("trachten", {}).get(modell, {})
						var m := HeldFigur.baue({"herkunft": hk, "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": {}, "kleid": kl}, [])
						_pruefe(m != null, "%s %s: HeldFigur gebaut" % [hk, g])
						if m != null:
							_pruefe_leib("%s %s (baue)" % [hk, g], _netze(m), tr, kl, g)
							trachten_geprueft += 1
							m.free()
					if a.kampf.figures.has("merc"):
						var fm: Variant = a.kampf.figures["merc"]
						if fm != null and fm.model != null and fm.model.has_meta("tracht"):
							var tname := String(fm.model.get_meta("tracht", ""))
							var tr_l: Dictionary = info.get("trachten", {}).get(tname, {})
							var g_l := "w" if tname.ends_with("_W") else "m"
							_pruefe_leib("%s (Kampf-Figur %s)" % [hk, tname], _netze(fm.model), tr_l, kl, g_l)
			a.kampf.queue_free()
		a.queue_free()
		await process_frame
		await process_frame

	if mit_teile == 0:
		print("SOELDNERKLEID ohne Modelle: nur aufruf.gd-Datenvertrag geprueft (trachten ohne teile)")
	else:
		print("SOELDNERKLEID %d Trachten geprueft" % trachten_geprueft)
	print("SOELDNERKLEID %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
