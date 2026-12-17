extends SceneTree
# 161 Schritt 0 (Umbauplan docs/entwurf/salzwedel/UMBAUPLAN-KATALOG-161.md): Abzug der Werte, die das Spiel je Figur und je Gegenstand
# liest, als JSON mit sortierten Schlüsseln. Vor und nach jedem Umbauschritt gleich (Vergleich tools/abzug_161.py). Werkzeug am
# Rechner, nicht im Bau (Chef 14.12., 17:19). Begleiter für jede Kennung (auch leere Paare), damit nichts unbemerkt wegfällt.
# Aufruf: im Ordner godot mit -s res://tests/abzug_161.gd -- --aus=<datei>

func _initialize() -> void:
	var aus := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="):
			aus = a.substr(6)
	var a := {"tabellen": Tabellen.lade(), "monster": {}, "begleiter": {},
		"laeden": _laeden(), "waffe_gruppe": _waffe_gruppe(), "kampf_tasche": _alt_oder_neu("res://skripte/spiel.gd", "KAMPF_TASCHE"), "dinge": _dinge(), "grundformen": BrsHeld.daten()["grundformen"], "grundform_folge": BrsHeld.daten()["grundformen"].keys(), "grundform_reihe": BrsHeld.daten()["grundform_reihe"],
		"laden_kurz": _alt_oder_neu("res://skripte/ladenschirm.gd", "KURZ"), "tragart": _alt_oder_neu("res://skripte/tragen.gd", "ARTEN")}
	var rudel: Dictionary = Brs.lade().get("merkmale", {}).get("rudel", {})
	for k in Brs.lade().get("kennungen", {}):
		if String(k).begins_with("_"):
			continue
		a.monster[k] = Brs.monster(String(k))
		for r in rudel:
			if not String(r).begins_with("_"):
				a.begleiter[String(r) + ":" + String(k)] = Brs.begleiter(String(r), String(k))
	a["einzelstuecke"] = _einzelstuecke()
	a["rezepte"] = Laden.rezepte()
	a["einzel_beute"] = _einzel_beute()
	for n in ["DORFTIERE", "TIERPAUSE", "FLIEHEN"]: a["leute_" + n] = _alt_oder_neu("res://skripte/leute.gd", n)
	a["je_kennung"] = _je_kennung()
	a["monster_roh"] = _monster_roh()
	var text := JSON.stringify(a, "\t", true)
	if aus != "":
		var f := FileAccess.open(aus, FileAccess.WRITE)
		f.store_string(text)
		f.close()
	print("ABZUG161 monster %d begleiter %d tabellen.monsters %d tabellen.items %d md5 %s" % [a.monster.size(), a.begleiter.size(),
		a.tabellen.monsters.size(), a.tabellen.items.size(), text.md5_text()])
	quit()

## Ladenvorräte je Person; alte Stände (vor 161 Schritt 1) haben die Konstanten *_STOCK in geschichte.gd, neue Katalog.laden()
func _laeden() -> Dictionary:
	var c: Dictionary = load("res://skripte/geschichte.gd").get_script_constant_map()
	if c.has("SHOP_STOCK"):
		return {"Thessa": c.SHOP_STOCK, "Osric": c.OSRIC_STOCK, "Morwen": c.HERBALIST_STOCK}
	var k = load("res://skripte/katalog.gd")
	return {"Thessa": k.call("laden", "Thessa"), "Osric": k.call("laden", "Osric"), "Morwen": k.call("laden", "Morwen")}

## Waffengruppe je Grundform; alte Stände const, ab 161 Schritt 1 static var aus dem Katalog
func _waffe_gruppe() -> Dictionary:
	var s = load("res://regeln/brs_held.gd")
	var c: Dictionary = s.get_script_constant_map()
	return c.WAFFE_GRUPPE if c.has("WAFFE_GRUPPE") else s.WAFFE_GRUPPE

## Wert [name] aus [pfad]: alte Stände const, neue static var
func _alt_oder_neu(pfad: String, name: String):
	var s = load(pfad)
	var c: Dictionary = s.get_script_constant_map()
	return c[name] if c.has(name) else s.get(name)

## Dinge, wie das Spiel sie zeigt (Sprache.texte „dinge“), mit Folge
func _dinge() -> Dictionary:
	Sprache.lade()
	var d: Dictionary = Sprache.texte.get("dinge", {})
	var out := {"folge": d.keys()}
	for id in d:
		var e: Dictionary = d[id].duplicate()
		e.erase("preis")     # Preis liest das Spiel nur aus dem Katalog (laden.gd preis); in texte.json war er ein totes Doppel
		out[id] = e
	return out

## 161 Schritt 1 (Einzelstücke): Regel, erzeugtes Stück, Name und Erhalten-Zeile je Einzelstück des Katalogs
func _einzelstuecke() -> Dictionary:
	var out := {}
	for id in Katalog.lade():
		if String(Katalog.eintrag(String(id)).get("art", "")) != "einzelstueck":
			continue
		var r := Beute.einzelstueck(String(id))
		var e := {"regel": r, "ding": Sprache.ding(String(id))}
		if r.has("grundform"):
			var st := Beute.einzel(String(id), 1, 3)
			e["stueck"] = st
			e["name"] = [Beute.name(st, "de"), Beute.name(st, "en")]
		out[id] = e
	return out

## 161 (Prüfer A, Fund 3): was das Spiel je Kennung direkt aus dem Katalog liest (Last, Preis, verkäuflich)
func _je_kennung() -> Dictionary:
	var out := {}
	for id in Katalog.lade():
		out[id] = {"last": Tragkraft.last_von(String(id)), "preis": Katalog.preis(String(id)), "verkaeuflich": Katalog.verkaeuflich(String(id))}
	return out

## 161 Schritt 2: Einzelstücke je Gegnerart; alte Stände lesen werte.json „monsterregeln“, neue Beute.einzel_beute()
func _einzel_beute() -> Dictionary:
	var neu := (load("res://skripte/beute.gd") as GDScript).get_script_method_list().any(func(m): return m.name == "einzel_beute")
	var out := {}
	for k in Brs.lade().get("kennungen", {}):
		if String(k).begins_with("_"):
			continue
		out[k] = (load("res://skripte/beute.gd") as GDScript).call("einzel_beute", String(k)) if neu else BrsHeld.lade().get("monsterregeln", {}).get(k, {}).get("einzelstueck", [])
	return out

## 161 Schritt 4a (Prüfer 2, Funde 2, 4, 5): die drei Monsterblöcke ganz, wie Brs.lade() sie liefert (jedes Feld, auch jaeger, kopf,
## ruhe, sitz, Notizen), dazu Namen je Kennung und der Erfahrungstopf je Gebiet (brs.gd topf_voll liest monster.gebiet)
func _monster_roh() -> Dictionary:
	var w := Brs.lade()
	var out := {"monster": w.get("monster", {}), "kennungen": w.get("kennungen", {}), "monsterregeln": w.get("monsterregeln", {}),
		"monster_folge": (w.get("monster", {}) as Dictionary).keys(), "kennungen_folge": (w.get("kennungen", {}) as Dictionary).keys(),
		"name": {}, "topf_voll": {}}
	for k in w.get("kennungen", {}):
		out.name[k] = [Brs.name(String(k)), Brs.name(String(k), 1)]
	for m in w.get("monster", {}):
		var e = w.monster[m]
		if e is Dictionary:
			for g in e.get("gebiet", []):
				out.topf_voll[g] = Brs.topf_voll(String(g))
	return out
