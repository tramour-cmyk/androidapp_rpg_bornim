extends SceneTree
# 399.1 ohne Bild: Leiste (TP, ZP, EP, Tag und Uhr, Zustaende, freie Punkte) und Menue (Held, Tasche, Punkte verteilen) wie im
# alten Spiel. Aufruf: im Ordner godot mit -s res://tests/menue_test.gd
# Tests sichten (Chef 08.12.): Fach zeigt seit 1309 (a7b6f0e0d4) Bild statt Namen (menue.gd:1701-1704); System hat seit 698 (ef8a61e73a) „Grafik“ (menue.gd:1764)

func _initialize() -> void: _lauf.call_deferred()

func texte(n: Node) -> String:
	return " | ".join(PackedStringArray(n.find_children("*", "Label", true, false).map(func(l): return l.text.replace("\u00a0", " "))))

const KH := preload("res://tests/knopf_hilfe.gd")

func _lauf() -> void:
	var fehler := 0
	Sprache.lade()
	var z := Zustand.new()
	z.gold = 37; z.dazu("potion", 2); z.tag = 3; z.minuten = 21 * 60 + 5
	z.leiden["POISON"] = 2
	var hw := BrsHeld.fuer_spiel("Mira", "Elf", "Zauberlehrling", z.neue_uid)
	Testmodus.stufe_setzen(hw, z, 4)   # 870.4: Heldenstufe 4 nach BRS
	hw.leben = 5
	z.beutel.append(Beute.erzeuge_mit_uid(KotlinZufall.new(42), z.neue_uid, 3, "RARE", ""))
	var l := Leiste.new()
	root.add_child(l)
	l.zeige(hw, z, true)
	await process_frame
	var t := texte(l)
	print("Leiste: ", t)
	for soll in ["5/%d" % hw.max_leben(), "Tag 3 · 21:05" if Sprache.aktiv() == "de" else "Day 3 · 21:05"]:
		if not t.contains(soll): fehler += 1; print("FEHLER Leiste ohne ", soll)
	if l.zeichen.art != "mond": fehler += 1; print("FEHLER Leiste: nachts kein Mond")
	# 1448 A (Chef 16.11., 14:47): keine Wörter Leben/Mana/EP vor den Balken, alle Balken beginnen bündig, Erfahrung mit der Stufe
	var anfang := []
	for k in ["tp", "zp", "ep"]:
		if l.balken[k][3].visible: fehler += 1; print("FEHLER 1448 Leiste: Wort vor dem Balken ", k, " sichtbar")
		anfang.append(roundi(l.balken[k][1].global_position.x))
	if anfang.min() != anfang.max(): fehler += 1; print("FEHLER 1448 Leiste: Balken beginnen versetzt ", anfang)
	if not l.balken["ep"][2].text.ends_with(str(hw.stufe)): fehler += 1; print("FEHLER 1448 Leiste: hinter Erfahrung keine Stufe: ", l.balken["ep"][2].text)
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	t = texte(m)
	for soll in ["MIRA", ": 37", "%d / %d" % [5, hw.max_leben()]]:
		if not t.contains(soll): fehler += 1; print("FEHLER Held ohne ", soll)
	# 1448 A: im Heldenmenü kein Wort vor den Balken, Balken gleich lang und bündig, hinter Erfahrung die Stufe
	var zeilen: Array = m.inhalt.find_children("Balken_*", "HBoxContainer", true, false)
	if zeilen.size() != 3: fehler += 1; print("FEHLER 1448 Held: ", zeilen.size(), " Balkenzeilen statt 3")
	var lagen := []
	for r in zeilen:
		var b: Control = r.get_child(0)
		if not b is Leiste.Balken: fehler += 1; print("FEHLER 1448 Held: vor dem Balken steht ", b.get_class())
		lagen.append("%d:%d" % [roundi(b.global_position.x), roundi(b.size.x)])
	if lagen.size() > 0 and lagen.count(lagen[0]) != lagen.size(): fehler += 1; print("FEHLER 1448 Held: Balken versetzt oder verschieden lang ", lagen)
	var ep_text: String = zeilen[-1].get_child(1).text if zeilen.size() == 3 else ""
	if not ep_text.ends_with(" " + str(hw.stufe)): fehler += 1; print("FEHLER 1448 Held: hinter Erfahrung keine Stufe: ", ep_text)
	print("1448 Leiste ", anfang, " Held ", lagen, " ", ep_text)
	# 870.4: Heldenstufe und die sechs Grundwerte nach BRS, keine Attributspunkte mehr
	for soll in [ErschaffungBrs.heldenstufe(4), ErschaffungBrs.tx(ErschaffungBrs.GRUNDWERT["wille"]), ErschaffungBrs.herkunft_name("Zauberlehrling")]:
		if not t.contains(soll): fehler += 1; print("FEHLER Held ohne ", soll)
	if not m.inhalt.find_children("*", "Button", true, false).filter(func(b): return b.text == "+").is_empty(): fehler += 1; print("FEHLER Held mit Punkteknopf +")
	# Tasche
	var reiter: Array = m.leiste.find_children("*", "Button", true, false)
	reiter[1].pressed.emit()
	await process_frame; await process_frame
	t = texte(m)
	print("Tasche: ", t.substr(0, 300))
	for soll in [Laden.name("potion"), "×2", "37", Beute.name(z.beutel[0])]:
		if not t.contains(soll): fehler += 1; print("FEHLER Tasche ohne ", soll)
	# 399.1 Benutzen (Game.useItemOutside): Heiltrank fest nach BRS (870.4), Kraeutertrank heilt das Gift, voll heisst voll
	var vier := func(n: int, w: int) -> int: return n * 3
	var tp_vor := hw.leben
	var s1 := Menue.benutze(z, hw, "potion", vier)
	if hw.leben != mini(hw.max_leben(), tp_vor + int(BrsHeld.welt()["heilung"]["potion"])) or z.anzahl("potion") != 1 or not s1.contains(str(hw.leben - tp_vor)): fehler += 1; print("FEHLER Heiltrank: ", s1, " TP ", hw.leben)   # 870.4: fest nach „welt“
	z.dazu("remedy")
	var s2 := Menue.benutze(z, hw, "remedy", vier)
	if not z.leiden.is_empty() or z.anzahl("remedy") != 0: fehler += 1; print("FEHLER Kräutertrank: ", s2)
	hw.leben = hw.max_leben()
	var s3 := Menue.benutze(z, hw, "potion", vier)
	if z.anzahl("potion") != 1 or s3 != Sprache.u("alreadyFull"): fehler += 1; print("FEHLER voll: ", s3)
	z.dazu("spark_potion")
	Menue.benutze(z, hw, "spark_potion", vier)
	if not z.funke or z.anzahl("spark_potion") != 0: fehler += 1; print("FEHLER Leuchtfunke")
	print("Benutzen: ", s1, " | ", s2, " | ", s3)
	# Tasche: Antippen des Heiltranks zeigt den Kasten mit Benutzen
	var zeilen_: Array = m.inhalt.get_children().filter(func(c): return c is HBoxContainer and texte(c).contains(Laden.name("potion")))
	if zeilen_.is_empty(): fehler += 1; print("FEHLER Heiltrank-Zeile fehlt")
	else:
		var los := InputEventMouseButton.new(); los.button_index = MOUSE_BUTTON_LEFT; los.pressed = true
		zeilen_[0].gui_input.emit(los)
		var hoch := InputEventMouseButton.new(); hoch.button_index = MOUSE_BUTTON_LEFT; hoch.pressed = false
		zeilen_[0].gui_input.emit(hoch)
		await process_frame
		var knoepfe: Array = Array(KH.texte(m))   # 630: Knoepfe ohne Kasten (549a)
		if Sprache.u("use").to_upper() not in knoepfe: fehler += 1; print("FEHLER kein Benutzen-Knopf: ", knoepfe)
		for c in m.get_children(): if c is ColorRect and (c.color.a < 0.9 or c.find_child("Fenster", true, false)): c.queue_free()
		await process_frame
	# Ausruestung: anlegen aus der Tasche, Platz zeigt es, ablegen bringt es zurueck
	var g: Dictionary = z.beutel[0]
	var platz := String(Beute.grundform(String(g["base"]))["slot"])
	var meld := m.lege_an(g)
	if hw.ding(platz) == null or int(hw.ding(platz)["uid"]) != int(g["uid"]) or m.im_beutel(g) >= 0: fehler += 1; print("FEHLER anlegen: ", meld)
	m.reiter = "ausruestung"; m.baue()
	await process_frame; await process_frame
	t = texte(m)
	print("Ausrüstung: ", t.substr(0, 400))
	for soll in [m.platzname("HEAD"), m.platzname("OFF_HAND"), Menue.KAMPFWERT["schutz"][0 if Sprache.aktiv() == "de" else 1]]:   # 870.4: Kampfwerte nach BRS
		if not t.contains(soll): fehler += 1; print("FEHLER Ausrüstung ohne ", soll)
	# 1309: das Fach zeigt das Bild des Stuecks (stueck-<base>-<rarity>) ueber dem Platz, den Namen erst beim Antippen
	var bild_soll := Kartenreiter.bild("stueck-%s-%s" % [g["base"], g["rarity"]])
	var im_fach := false
	for pl in m.inhalt.find_children("*", "Label", true, false):
		if pl.text == m.platzname(platz):
			for b in pl.get_parent().find_children("*", "TextureRect", true, false):
				if bild_soll != null and (b as TextureRect).texture == bild_soll: im_fach = true
	if not im_fach: fehler += 1; print("FEHLER Fach %s ohne Bild stueck-%s-%s" % [platz, g["base"], g["rarity"]])
	m.lege_ab(platz)
	if hw.ding(platz) != null or m.im_beutel(g) < 0: fehler += 1; print("FEHLER ablegen")
	if m.passend(platz).is_empty(): fehler += 1; print("FEHLER passend leer fuer ", platz)
	# System (425): Zeichen wie alt (SystemSigns): Speichern meldet sich, die Zeichen senden; Gedrueckthalten erklaert
	var gesendet := []
	m.speichern.connect(func(): gesendet.append("speichern"))
	m.hauptmenue.connect(func(): gesendet.append("hauptmenue"))
	Bedienung.lade(); Bedienung.zeichen_gesehen = false
	m.reiter = "system"; m.baue()
	await process_frame; await process_frame
	# Chef 27.12. (ein Stil für alle Einstellungen; Bello 21:25): kein Hinweis „Halte ein Zeichen gedrückt …“ mehr, keine runden Zeichen,
	# sondern Einstellzeilen in den Gruppen Spielstand, Spiel, Kampf, Bedienung, … Hilfe und Ausgang
	if m.meldung_.visible: fehler += 1; print("FEHLER Hinweis beim Öffnen des Reiters System: ", m.meldung_.text)
	if not m.inhalt.find_children("*", "Zeichenknopf", true, false).is_empty(): fehler += 1; print("FEHLER runde Zeichen im Reiter System")
	var zk_knoten: Array = Spielstaende.einstell_zeilen(m.inhalt)
	var zk: Array = zk_knoten.map(func(n): return n.get_meta("einstell"))
	var namen: Array = zk.map(func(b): return b.wort)
	print("System: ", namen)
	var de_ := Sprache.aktiv() == "de"
	var soll_ := (["Spielstand", "Sprache", "Schwierigkeit", "Grafik", "Blut", "Tempo", "Rückfragen", "Joystick"] if de_ else
		["Saved game", "Language", "Difficulty", "Graphics", "Blood", "Pace", "Confirmations", "Joystick"])   # 698: Grafik; 39: Schwierigkeit
	if namen.slice(0, soll_.size()) != soll_: fehler += 1; print("FEHLER System Zeichen ", namen)
	var ende_ := ["Handbuch", "Über", "Hauptmenü"] if de_ else ["Handbook", "About", "Main menu"]
	if namen.slice(namen.size() - 3) != ende_: fehler += 1; print("FEHLER System Ende ", namen)
	var bedienung := 2 + 1   # 663: Joystick, Aktion; Karte (Rennen ist weg, Chef 28.12.; die Wahl „Steuerung“ ist weg; Rütteln ist ausgebaut, Chef 25.12.)
	if zk.size() != 7 + 3 + bedienung + (1 if root.has_node("Klang") else 0): fehler += 1; print("FEHLER System: %d Zeichen" % zk.size())
	# keine Saetze mehr im Menue: nur Name und Wert unter den Zeichen (426 „Zeichen statt Textwände“)
	for b in zk_knoten:
		if texte(b).length() > 30: fehler += 1; print("FEHLER Zeichen mit Text: ", texte(b))
	var lang_: Dictionary = zk.filter(func(b): return b.wort == ("Blut" if de_ else "Blood"))[0]
	lang_.lang.call(lang_.wort, lang_.erklaerung)
	await process_frame
	if not is_instance_valid(m.erklaer_fenster) or not texte(m.erklaer_fenster).contains(lang_.erklaerung) or Zeichenknopf.offen != lang_.wort:
		fehler += 1; print("FEHLER Gedrückthalten erklärt nicht")
	m.schliesse_erklaerung()
	await process_frame
	if Zeichenknopf.offen != "": fehler += 1; print("FEHLER Erklärung bleibt offen")
	# 352 Anleitung, 870.13 Handbuch nach dem BRS: alle Absaetze, fette Eroeffnung als Ueberschrift, keine Sternchen, jeder Platzhalter gefuellt,
	# kein Wort des alten Regelwerks
	var teile := Menue.anleitung_teile()
	var alle: Array = Sprache.texte["anleitung"]["teile"]
	# Ida Kampftexte (Chef 09.12., 17:14): Absätze mit „kerbe“ nur passend zum Schalter; mit Kerben [1267.handbuch.*] statt [870.15.kampf]
	var kerbe_an := bool(BrsHeld.lade().get("kerbe", {}).get("an", false))
	var gelten := alle.filter(func(p_): return not (p_ is Dictionary and p_.has("kerbe")) or bool(p_["kerbe"]) == kerbe_an)
	if teile.size() != gelten.size() or teile.size() < 30: fehler += 1; print("FEHLER Handbuch %d Absätze, %d erwartet" % [teile.size(), gelten.size()])
	if kerbe_an != teile.any(func(t_): return t_.begins_with("**Drei Kerben.**") or t_.begins_with("**Three notches.**")) or (kerbe_an and teile.any(func(t_): return t_.contains("ein halber Zug") or t_.contains("half a turn") or t_.contains("kostet den Zug") or t_.contains("costs your turn"))):
		fehler += 1; print("FEHLER Handbuch passt nicht zum Schalter der Kerben (an: %s)" % kerbe_an)
	for t_ in teile:
		if "{" in t_ or "SRD" in t_ or "Rüstungsklasse" in t_ or "Zauberpunkte" in t_ or "Kämpfer" in t_ or RegEx.create_from_string("\\d+[Wd]\\d+|\\bTP\\b|\\bHP\\b").search(t_) != null: fehler += 1; print("FEHLER Handbuch: ", t_.substr(0, 80))
	if not teile.any(func(t_): return t_.contains("40 %") or t_.contains("40%")) or not teile.any(func(t_): return t_.contains("25 %") or t_.contains("25%")):
		fehler += 1; print("FEHLER Handbuch: Platzhalter Erfahrungsdeckel oder weiche Grenze nicht in Prozent")
	var ueber_ := [0]
	m.ueber.connect(func(): ueber_[0] += 1)
	for b in zk:
		if b.wort in ["Über", "About", "Handbuch", "Handbook"]: b.tat.call()
	await process_frame
	if ueber_[0] != 1: fehler += 1; print("FEHLER Über sendet nicht")
	var rts: Array = m.find_children("*", "RichTextLabel", true, false)
	if rts.size() != teile.size() or rts.any(func(r): return r.get_parsed_text().contains("**")): fehler += 1; print("FEHLER Anleitung zeigt %d Absätze" % rts.size())
	else: print("Anleitung: ", rts[1].get_parsed_text().substr(0, 80))
	for c in m.get_children():
		if c.find_children("*", "RichTextLabel", true, false).size() > 0: c.free()
	if not Menue.geraeteangaben().contains("Version:"): fehler += 1; print("FEHLER Geräteangaben")
	else:
		m.reiter = "system"; m.baue()
		await process_frame
		zk = Spielstaende.einstell_zeilen(m.inhalt).map(func(n): return n.get_meta("einstell"))
		zk[0].tat.call(); zk[-1].tat.call()   # „Spielstand · Speichern“ zuerst, „Hauptmenü“ zuletzt
		if gesendet != ["speichern", "hauptmenue"] or not m.meldung_.visible: fehler += 1; print("FEHLER System sendet ", gesendet)
	if m.leiste.get_child_count() != 6: fehler += 1; print("FEHLER %d Reiter: %s" % [m.leiste.get_child_count(), m.leiste.get_children().map(func(c): return c.text if c is Button else c.name)])
	# 399.3.1 Lautstaerke: drei Regler, Antippen in der Mitte stellt Musik auf 50 % (Klang.stelle)
	var kl: Node = root.get_node_or_null("Klang")   # der Autoload, gibt es ihn mit -s nicht, ein eigener
	var eigener := kl == null
	if eigener:
		kl = load("res://klang/klang.gd").new()
		kl.name = "Klang"
		root.add_child(kl)
	m.reiter = "system"; m.baue()
	await process_frame; await process_frame
	var regler: Array = m.inhalt.find_children("*", "", true, false).filter(func(n): return n is Menue.Regler)
	if regler.size() != 4: fehler += 1; print("FEHLER %d Regler" % regler.size())   # Gesamt, Musik, Effekte, Dunkle Töne
	else:
		var tipp := InputEventScreenTouch.new()
		tipp.position = Vector2(regler[1].linie.size.x * 0.5, 10); tipp.pressed = true
		regler[1]._eingabe(tipp)
		if int(kl.lautstaerke["music"]) != 50 or regler[1].zahl.text != "50 %": fehler += 1; print("FEHLER Musik ", kl.lautstaerke["music"], " ", regler[1].zahl.text)
		kl.stelle("music", 100)
		var hell := Helligkeit.lade()
		var t2 := InputEventScreenTouch.new()
		t2.position = Vector2(regler[3].linie.size.x * 0.5, 10); t2.pressed = true
		regler[3]._eingabe(t2)
		if Helligkeit.lade() != 50 or not is_equal_approx(Helligkeit.hebung(50), 0.05): fehler += 1; print("FEHLER Helligkeit ", Helligkeit.lade())
		Helligkeit.setze(hell)
		var schritte: Array = Spielstaende.einstell_zeilen(m.inhalt).map(func(n): return n.get_meta("einstell")).filter(func(b): return b.wort in ["Schritte", "Steps"])
		if schritte.is_empty(): fehler += 1; print("FEHLER kein Schalter Schritte")
		else:
			schritte[0].tat.call()
			if kl.schritte_an: fehler += 1; print("FEHLER Schritte bleiben an")
			kl.schritte_an = true; kl.stelle("all", 100)
	if eigener: kl.queue_free()
	await process_frame
	# Chronik: Hauptauftrag, Auftrag der Geschichte, Bisher geschehen (das Neueste oben), Stern bis zum Lesen
	z.setze(Geschichte.QUEST_STARTED); z.setze(Geschichte.KROGG_HINT)
	m.reiter = "held"; m.baue()
	await process_frame
	if not Chronik.frisch(z): fehler += 1; print("FEHLER Chronik nicht frisch")
	m.reiter = "chronik"; m.baue()
	await process_frame; await process_frame
	t = texte(m)
	print("Chronik: ", t.substr(0, 300))
	for soll in [Sprache.t(Geschichte.ziel(z)), Sprache.t(Chronik.auftraege()[0]["titel"])]:
		if not t.contains(soll): fehler += 1; print("FEHLER Chronik ohne ", soll)
	if Chronik.frisch(z): fehler += 1; print("FEHLER Chronik nach dem Lesen noch frisch")
	m.bisher = true; m.baue()
	await process_frame; await process_frame
	t = texte(m)
	var e: Array = Chronik.eintraege()
	if not t.contains(Sprache.t(e[1]["titel"])) or t.find(Sprache.t(e[1]["titel"])) > t.find(Sprache.t(e[0]["titel"])) or t.contains("{name}"):
		fehler += 1; print("FEHLER Bisher: ", t.substr(0, 300))
	# 399.1 Karte (MapTab): das Dorf mit dem Helden, Schalter, Zeichen nach dem, was er kennt; Haus oeffnet den Grundriss, der
	# Knopf oben geht zur Gebietskarte, dann zur Landkarte
	if Kartenreiter.blatt().is_empty(): fehler += 1; print("FEHLER kartenblatt.json fehlt (exportMapSheets)")
	else:
		z.setze("met_rowena"); z.setze("besucht:inn")
		m.ort = {"karte": "village", "x": 15, "y": 12, "blick": "UP"}
		m.reiter = "karte"; m.baue()
		await process_frame; await process_frame
		var kr: Kartenreiter = m.inhalt.get_child(0)
		t = texte(m)
		print("Karte: ", t.substr(0, 200))
		if not t.contains("Bornim"): fehler += 1; print("FEHLER Karte ohne Bornim")
		var bl: Kartenreiter.Kartenblatt = kr.flaeche
		if bl.tex == null or not bl.hier: fehler += 1; print("FEHLER Dorfblatt fehlt oder ohne Held")
		var arten := bl.marken.map(func(x): return x["art"])
		for soll in ["GIVER", "PERSON", "INN", "SHOP", "TEMPLE"]:
			if not soll in arten: fehler += 1; print("FEHLER Karte ohne Zeichen ", soll, " ", arten)
		if bl.haus.size() < 1: fehler += 1; print("FEHLER kein bekanntes Haus")
		var schenke: Dictionary = bl.haus.filter(func(h): return h["innen"] == "inn")[0]
		bl.tippe(bl.an(int(schenke["x"]), int(schenke["y"]) - 2))
		await process_frame; await process_frame
		kr = m.inhalt.get_child(0)
		if kr.gezeigt != "inn" or not (kr.flaeche is Kartenreiter.Kartenblatt) or (kr.flaeche as Kartenreiter.Kartenblatt).tex == null: fehler += 1; print("FEHLER Grundriss Schenke: ", kr.gezeigt)
		var hoch := KH.finde(kr, "↑", true)
		if hoch == null: fehler += 1; print("FEHLER Knopf ↑ zur Gebietskarte fehlt")
		else: KH.tippe(hoch)
		await process_frame
		if kr.gezeigt != "village": fehler += 1; print("FEHLER nicht zurueck im Dorf")
		hoch = KH.finde(kr, "↑", true)
		if hoch == null: fehler += 1; print("FEHLER Knopf ↑ zur Landkarte fehlt")
		else: KH.tippe(hoch)
		await process_frame; await process_frame
		if not kr.uebersicht or (kr.flaeche as Kartenreiter.Landblatt).tex == null: fehler += 1; print("FEHLER Landkarte")
		if (kr.flaeche as Kartenreiter.Landblatt).hier() != "village": fehler += 1; print("FEHLER Landkarte: Held nicht im Dorf")
		var lb: Kartenreiter.Landblatt = kr.flaeche
		var dorf: Dictionary = lb.land["orte"][0]
		lb.tippe(lb.an(float(dorf["x"]), float(dorf["y"])))
		await process_frame; await process_frame
		if kr.uebersicht or kr.gezeigt != "village": fehler += 1; print("FEHLER Landkarte oeffnet das Dorf nicht")
	# 399.1 Vergleich (GearCompare): ein besseres Schwert zeigt ▲, der Held bleibt, wie er ist
	var hw2 := BrsHeld.fuer_spiel("Vera", "Mensch", "Wachsoldat", z.neue_uid)
	var rk_vor := hw2.schutzwert()
	var stueck: Dictionary = Beute.erzeuge_mit_uid(KotlinZufall.new(7), z.neue_uid, 5, "EPIC", "")
	var vg := Vergleich.von(hw2, stueck)
	print("Vergleich: ", vg.satz(), " ", vg.zeilen.map(func(r): return "%s %s→%s" % [r["wort"], r["vorher"], r["nachher"]]))
	if vg.zeilen.is_empty() or vg.urteil() == null: fehler += 1; print("FEHLER Vergleich leer bei ", Beute.name(stueck))
	if hw2.schutzwert() != rk_vor or hw2.ausruestung.values().has(stueck): fehler += 1; print("FEHLER Vergleich aendert den Helden")
	# 399.1, 870.4 Antippen eines Grundwerts ([870.14.wert.…]): Kopfzeile mit dem Wert, Wille mit dem Mana je Punkt
	var erk := Menue.erklaerung(hw, "wille")
	print("Erklärung Wille: ", erk)
	if erk.size() < 3 or not (erk[0].contains(str(hw.wert("wille")))) or not (erk[1].contains("Mana")): fehler += 1; print("FEHLER Erklärung Wille")
	# 399.1 (Test 139: Anleitung rollt nicht): in der Anleitung haelt kein Text das Wischen fest, nur Knoepfe nehmen es (wie im System)
	m.anleitung()
	await process_frame
	var seite: Node = m.get_child(m.get_child_count() - 1)
	var rollen := seite.find_children("*", "ScrollContainer", true, false)
	if rollen.is_empty(): fehler += 1; print("FEHLER Anleitung ohne Rolle")
	for r in rollen:
		var haelt := r.find_children("*", "Control", true, false).filter(func(c): return c.is_visible_in_tree() and c.mouse_filter == Control.MOUSE_FILTER_STOP and not c is BaseButton)
		print("Anleitung: %d Teile, %d halten das Wischen" % [r.find_children("*", "Control", true, false).size(), haelt.size()])
		if not haelt.is_empty(): fehler += 1; print("FEHLER Anleitung rollt nicht: ", haelt.map(func(c): return c.get_class()))
	seite.queue_free()
	# Satt wird gespeichert
	z.satt = true
	if not Zustand.aus_daten(z.als_daten()).satt: fehler += 1; print("FEHLER satt nicht gespeichert")
	print("MENUE %d Fehler" % fehler)
	quit(1 if fehler else 0)
