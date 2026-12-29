extends SceneTree
# Chef 29.12., 16:15 („dass es ab Stufe X tragbar ist erst. Weil ansonsten verkaufe ich Sachen, die mir vielleicht was bringen würden,
# wenn ich eine Stufe mehr hätte“): fehlt nur die Stufe, steht sie in der Zeile (Tasche, Wechselliste, Laden Kaufen und Verkaufen);
# ein Stück an einem ausgeblendeten Platz (Umhang ruht) bleibt „nicht tragbar“. Im Laden zwei Gruppen. Handyschrift 1,0 und 1,3.
# Aufruf: im Ordner godot mit -s res://tests/stufe_tragbar.gd -> „STUFETRAGBAR n Fehler“

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func schilder(n: Node) -> Array:
	return n.find_children("*", "Label", true, false).filter(func(l: Node) -> bool: return not l.is_queued_for_deletion())

func texte(n: Node) -> String:
	return " | ".join(PackedStringArray(schilder(n).map(func(l: Label) -> String: return l.text.replace("\u00a0", " "))))

func zeichen(n: Node) -> int: return n.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c.has_meta("kein_zeichen")).size()

## die Zeile (HBoxContainer) mit dem Namen [name_] darin
func zeile_mit(n: Node, name_: String) -> Node:
	for h in n.find_children("*", "HBoxContainer", true, false):
		if not h.is_queued_for_deletion() and texte(h).contains(name_): return h
	return null

func ganz_da(n: Node, wort: String, wo: String) -> void:
	for l: Label in schilder(n):
		if not l.text.replace("\u00a0", " ").containsn(wort): continue
		if wort.contains("6"): pruefe(l.text.contains(wort.replace(" ", "\u00a0")), "%s: „%s“ kann mitten in der Angabe umbrechen" % [wo, l.text])
		var r := l.get_global_rect()
		pruefe(not l.clip_text and l.get_visible_line_count() == l.get_line_count() and r.size.y >= l.get_minimum_size().y - 1.0, "%s: „%s“ abgeschnitten" % [wo, l.text])
		pruefe(r.position.x >= 0.0 and r.end.x <= root.get_visible_rect().size.x + 1.0, "%s: „%s“ ragt aus dem Bild %s" % [wo, l.text, r])

func _lauf() -> void:
	Sprache.lade()
	root.size = Vector2i(1080, 2340)
	Beute.plaetze_aus_probe = ["CLOAK"]   # der Platz ist seit 28.12. an (held.json plaetze_aus leer): hier ausgeblendet
	for faktor: float in [1.0, 1.3]:
		Stil.SP = AktionsKnopf.DP * 1.04 * faktor
		for sp: String in ["de", "en"]: await _runde(sp, faktor)
	print("STUFETRAGBAR %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _runde(sp: String, faktor: float) -> void:
	Sprache.setze(sp)
	var de := sp == "de"
	var ab := "ab Stufe 6 tragbar" if de else "wearable from Level 6"
	var nie := "nicht tragbar" if de else "can't wear"
	var spaeter := "SPÄTER TRAGBAR (1)" if de else "WEARABLE LATER (1)"
	var nie_gruppe := "NICHT TRAGBAR (1)" if de else "CAN'T WEAR (1)"
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat", z.neue_uid)
	var ding := func(base: String, stufe: int, rar: String) -> Dictionary:
		return z.ausruestung_dazu({"uid": 0, "base": base, "rarity": rar, "ilvl": stufe, "guete": 0, "rolls": [["CRIT", 3], ["HP", 5]] if rar != "COMMON" else [], "unique": null, "name_seed": 4})
	var hoch: Dictionary = ding.call("greatsword", 6, "EPIC")
	var passt: Dictionary = ding.call("shortsword", 1, "UNCOMMON")
	var ruht: Dictionary = ding.call("cloak", 1, "RARE")
	var ruht_hoch := {"uid": 99, "base": "cloak", "rarity": "COMMON", "ilvl": 6, "guete": 0, "rolls": [], "unique": null}
	pruefe(hw.stufe == 1 and not Beute.stueck_an(ruht), "Probe: Held Stufe 1, Umhang ruht")
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	var m := Menue.new(hw, z)
	ebene.add_child(m)
	await process_frame
	m.reiter = "tasche"; m.baue()
	for i in 3: await process_frame
	_zeilen(m, "Tasche %s %.1f" % [sp, faktor], [hoch, passt, ruht], ab, nie)
	var a := m.ausruestungszeile(ruht_hoch)
	pruefe(texte(a).contains(nie) and not texte(a).contains(ab), "ausgeblendeter Platz und Stufe zu hoch: %s" % texte(a))
	a.free()
	m.waehle("MAIN_HAND")
	for i in 3: await process_frame
	var w := m.get_child(m.get_child_count() - 1)
	_zeilen(w, "Wechselliste %s %.1f" % [sp, faktor], [hoch, passt], ab, nie)
	m.free()
	for kauf: bool in [true, false]:
		var wo := "%s %s %.1f" % ["Kaufen" if kauf else "Verkaufen", sp, faktor]
		var l := LadenSchirm.new(hw, z, Laden.new(["potion"], false))
		ebene.add_child(l)
		await process_frame
		l.seite = "kaufen" if kauf else "verkaufen"; l.baue()
		if kauf:   # der Händler führt sonst nur Tragbares (644a): hier die Liste mit denselben drei Stücken
			for c in l.inhalt.get_children(): c.free()
			l.ware_liste([hoch, passt, ruht], true)
		for i in 3: await process_frame
		_zeilen(l.inhalt, wo, [hoch, passt, ruht], ab, nie)
		var t := texte(l.inhalt)
		pruefe(t.contains(spaeter) and t.contains(nie_gruppe) and t.find(spaeter) < t.find(nie_gruppe), "%s: zwei Gruppen, erst „%s“, dann „%s“: %s" % [wo, spaeter, nie_gruppe, t])
		pruefe(zeichen(l.inhalt) == 2 and zeichen(zeile_mit(l.inhalt, Beute.name(hoch))) == 0, "%s: Verbotszeichen nur an „Nicht tragbar“ (%d)" % [wo, zeichen(l.inhalt)])
		ganz_da(l.inhalt, spaeter, wo)
		l.free()
	ebene.free()

## [stuecke]: Stufe zu hoch, passend, dazu (wo er vorkommt) der ruhende Platz
func _zeilen(n: Node, wo: String, stuecke: Array, ab: String, nie: String) -> void:
	for i in stuecke.size():
		var h := zeile_mit(n, Beute.name(stuecke[i]))
		pruefe(h != null, "%s: Zeile fehlt für %s" % [wo, Beute.name(stuecke[i])])
		if h == null: continue
		var t := texte(h)
		pruefe(t.contains(ab) == (i == 0), "%s: „%s“ %s: %s" % [wo, ab, "fehlt" if i == 0 else "zu viel", t])
		pruefe(t.contains(nie) == (i == 2), "%s: „%s“ %s: %s" % [wo, nie, "fehlt" if i == 2 else "zu viel", t])
	ganz_da(n, ab, wo)
