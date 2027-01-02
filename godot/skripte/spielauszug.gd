class_name Spielauszug
extends RefCounted
# K1-156 (Chef 02.01., 16:20 „so ein Heldendump“, 16:30 Ja zum Bau): der Auszug aus dem laufenden Spiel, den ein Tester freiwillig im
# Menü kopiert. Nur lesen: nichts wird gespeichert, nichts verschickt. Ohne Namen des Helden, Datum, Gerät und Pfad. Die Wörter kommen
# aus dem Spiel; hier stehen nur die, die es noch nicht gibt (WORT). Aushänge, die der Spieler nie gesehen hat, nur als Zahl.

const WORT := {
	"titel": {"de": "Dein Spielbericht", "en": "Your game report"},
	"bau": {"de": "Testbuild", "en": "Test build"},
	"volk": {"de": "Volk", "en": "People"},
	"herkunft": {"de": "Herkunft", "en": "Origin"},
	"erfahrung": {"de": "Erfahrung: %d von %d", "en": "Experience: %d of %d"},
	"hoechst": {"de": "Erfahrung: Höchststufe erreicht", "en": "Experience: maximum level reached"},
	"ort": {"de": "Ort", "en": "Place"},
	"tag": {"de": "Tag", "en": "Day"},
	"siege": {"de": "Siege", "en": "Victories"},
	"feld": {"de": "%s, Feld %d/%d", "en": "%s, tile %d/%d"},
	"schritte": {"de": "Schritte", "en": "Steps"},
	"kampftempo": {"de": "Kampftempo", "en": "Combat pace"},
	"kaempfe": {"de": "Kämpfe", "en": "Battles"},
	"gesamt": {"de": "Insgesamt", "en": "In total"},
	"gesamt_ab": {"de": "Gezählt ab Sieg %d", "en": "Counted from victory %d"},
	"bilanz": {"de": "%d gewonnen, %d verloren, %d geflohen", "en": "%d won, %d lost, %d fled"},
	"ausgang": [{"de": "Gewonnen – %s: %d (%s)", "en": "Won – %s: %d (%s)"}, {"de": "Verloren – %s: %d (%s)", "en": "Lost – %s: %d (%s)"},
		{"de": "Geflohen – %s: %d (%s)", "en": "Fled – %s: %d (%s)"}],
	"stufen": {"de": "Stufe %d gegen %d", "en": "level %d vs %d"},
	"gegner": {"de": ", %d Gegner", "en": ", %d foes"},
	"rest": {"de": "Hier nicht genannt", "en": "Not listed here"},
	"nie_besiegt": {"de": "Begegnet, nie besiegt", "en": "Met, never beaten"},
	"testmodus": {"de": "Im Testmodus zählen Kämpfe nicht.", "en": "Battles do not count in test mode."},
	"grundwerte": {"de": "Grundwerte", "en": "Attributes"},
	"fertigkeiten": {"de": "Fertigkeiten", "en": "Skills"},
	"bisher": {"de": "Bisher geschehen", "en": "Story so far"},
	"haupt": {"de": "Hauptauftrag", "en": "Main quest"},
	"erledigt": {"de": "Aufträge, erledigt", "en": "Quests, done"},
	"offen": {"de": "Aufträge, offen", "en": "Quests, open"},
	"liegt": {"de": "Aufträge, nicht angenommen", "en": "Quests, not accepted"},
	"bereit": {"de": "bereit zur Abgabe", "en": "ready to turn in"},
	"von": {"de": "%d von %d", "en": "%d of %d"},
	"unentdeckt": {"de": "Noch nicht entdeckt: %d", "en": "Not yet discovered: %d"},
	"keine": {"de": "keine", "en": "none"},
}

static func _w(k: String) -> String: return Sprache.t(WORT[k])

static func _paar(k: String, wert: Variant) -> String: return "%s: %s" % [k, str(wert)]

## ein Abschnitt: Leerzeile, Überschrift, je Eintrag eine Zeile; ohne Eintrag „keine“
static func _teil(kopf: String, zeilen: Array[String]) -> Array[String]:
	var r: Array[String] = ["", kopf.to_upper().replace("ß", "SS")]
	r.append_array(zeilen if not zeilen.is_empty() else [_w("keine")] as Array[String])
	return r

const KAMPFZEILEN := 15                           # so lang wird der Abschnitt „Kämpfe“ höchstens, solange nicht allein die Niederlagen mehr brauchen

## der ganze Auszug in der Sprache des Spiels; [karte]: Kennung der Karte, auf der der Held steht (Menue.ort „karte“); [feld]: seine
## Kachel darauf („x“, „y“), leer ohne Angabe
static func text(hw: BrsHeld, z: Zustand, karte: String, feld := {}) -> String:
	Sprache.lade()
	var r: Array[String] = [_w("titel"), ""]
	r.append_array(_lage(hw, z, karte, feld))
	r.append_array(_teil(_w("kaempfe"), _kaempfe(z)))
	r.append_array(_teil(_w("grundwerte"), _grundwerte(hw)))
	r.append_array(_teil(_w("fertigkeiten"), _fertigkeiten(z)))
	r.append_array(_teil(Sprache.u("equipment"), _ausruestung(hw)))
	var bisher: Array[String] = []
	for e: Dictionary in Chronik.eintraege():
		if Chronik.erreicht(String(e["id"]), z): bisher.append(Sprache.t(e["titel"]))
	r.append_array(_teil(_w("bisher"), bisher))
	r.append_array(_teil(_w("haupt"), [Sprache.t(Geschichte.ziel(z))]))
	r.append_array(_teil(_w("erledigt"), _erledigt(z)))
	r.append_array(_teil(_w("offen"), _offen(z)))
	r.append_array(_teil(_w("liegt"), _nicht_angenommen(z)))
	return "\n".join(PackedStringArray(r))

static func _lage(hw: BrsHeld, z: Zustand, karte: String, feld: Dictionary) -> Array[String]:
	var de := Sprache.aktiv() == "de"
	var bau := Hauptmenue.fassung().trim_prefix("Build ")
	var r: Array[String] = [
		_paar(_w("bau"), bau if bau != "" else "–"),
		_paar(Schwierigkeit.titel(), Schwierigkeit.name_stufe(z.schwierigkeit)),
		_paar(_w("volk"), ErschaffungBrs.volk_name(hw.volk)),
		_paar(_w("herkunft"), ErschaffungBrs.herkunft_name(hw.herkunft)),
		ErschaffungBrs.heldenstufe(z.stufe()),
	]
	var st := z.stufe_brs()
	r.append(_w("hoechst") if z.stufe() >= Brs.hoechste_stufe() else _w("erfahrung") % [int(st["ep"]), roundi(Brs.bedarf(z.stufe()))])
	r.append(_paar(Sprache.u("gold"), z.gold))
	var ort := _ortsname(karte)
	if ort != "": r.append(_paar(_w("ort"), _w("feld") % [ort, int(feld["x"]), int(feld["y"])] if feld.has("x") and feld.has("y") else ort))
	r.append(_paar(_w("tag"), z.tag))
	r.append(Spielstaende.gespielt(z.gespielt_ms, de))
	r.append(_paar(_w("siege"), z.siege))
	r.append(_paar(_w("schritte"), z.schritte))
	r.append(_paar(_w("kampftempo"), Menue.KAMPFTEMPO[0 if de else 1][Bedienung.tempo]))
	# Leben, Schutzwert und Schaden mit der Haupthand: Wörter und Zahlen des Heldenblatts (Menue.held)
	r.append(_paar(Sprache.u("hp"), "%d / %d" % [hw.leben, hw.max_leben()]))
	var i := 0 if de else 1
	r.append(_paar(String(Menue.KAMPFWERT["schutz"][i]), hw.schutzwert()))
	r.append(_paar(String(Menue.KAMPFWERT["schaden"][i]), Menue.schaden_gezeigt(hw, z, hw.waffe())))
	return r

## was Zustand.kampf_zaehlen gezählt hat: alles zusammen, bei mehreren Schwierigkeiten je eine Zeile, dann je Gegner eine Zeile mit den
## Stufen (Held gegen Gegner): erst Niederlagen (immer alle), dann Fluchten, dann Siege, das Häufigste zuerst; was nicht mehr passt, als Summe
static func _kaempfe(z: Zustand) -> Array[String]:
	var summe := [0, 0, 0]
	var je_schwierigkeit := {}                    # Schwierigkeit -> Summe
	var je_art: Array[Dictionary] = [{}, {}, {}]  # gewonnen, verloren, geflohen: Art -> {Stufenpaar -> Anzahl}
	var zahl: Dictionary = z.kaempfe["zahl"]
	for k: String in zahl:
		var t := k.split("|")
		var paar := [int(t[1]), int(t[2]), int(t[3])]
		if not je_schwierigkeit.has(t[4]): je_schwierigkeit[t[4]] = [0, 0, 0]
		for i in 3:
			var n := int(zahl[k][i])
			if n == 0: continue
			summe[i] += n
			je_schwierigkeit[t[4]][i] += n
			if not je_art[i].has(t[0]): je_art[i][t[0]] = {}
			je_art[i][t[0]][paar] = int(je_art[i][t[0]].get(paar, 0)) + n
	var ab := int(z.kaempfe["ab"])
	var r: Array[String] = [_paar(_w("gesamt_ab") % ab if ab > 0 else _w("gesamt"), _w("bilanz") % summe)]
	if Testmodus.ist_an(): r.append(_w("testmodus"))
	if not je_schwierigkeit.is_empty() and je_schwierigkeit.keys() != [z.schwierigkeit_stufe()]:
		for s: String in Schwierigkeit.block()["reihenfolge"]:
			if je_schwierigkeit.has(s): r.append(_paar("%s %s" % [Schwierigkeit.titel(), Schwierigkeit.name_stufe(s)], _w("bilanz") % je_schwierigkeit[s]))
	var nie: Array[String] = []
	for f: String in z.flaggen:                    # kampfort.gd „gesehen:<art>“, „besiegt:<art>“
		var art := f.trim_prefix("gesehen:")
		if art != f and not z.has("besiegt:" + art) and _gegner(art) != "": nie.append(_gegner(art))
	nie.sort()
	var platz := KAMPFZEILEN - r.size() - 1 - (0 if nie.is_empty() else 1)   # eine Zeile bleibt für den Rest
	var rest := [0, 0, 0]
	for i: int in [1, 2, 0]:
		var anzahl := func(art: String) -> int: return je_art[i][art].values().reduce(func(a: int, b: int) -> int: return a + b, 0)
		var arten := je_art[i].keys()
		arten.sort_custom(func(a: String, b: String) -> bool: return anzahl.call(a) > anzahl.call(b) or (anzahl.call(a) == anzahl.call(b) and a < b))
		for art: String in arten:
			if platz <= 0 and i != 1:
				rest[i] += anzahl.call(art)
				continue
			platz -= 1
			r.append(Sprache.t(WORT["ausgang"][i]) % [_gegner(art), anzahl.call(art), _stufen(je_art[i][art])])
	if rest != [0, 0, 0]: r.append(_paar(_w("rest"), _w("bilanz") % rest))
	if not nie.is_empty(): r.append(_paar(_w("nie_besiegt"), ", ".join(nie)))
	return r

static func _gegner(art: String) -> String: return Brs.name(art, 0 if Sprache.aktiv() == "de" else 1)

## „Stufe 3 gegen 4: 3×; Stufe 1 gegen 1, 3 Gegner: 1×“ aus {[Heldenstufe, Gegnerstufe, Anzahl der Gegner] -> wie oft}
static func _stufen(paare: Dictionary) -> String:
	var folge := paare.keys()
	folge.sort()
	return "; ".join(folge.map(func(p: Array) -> String:
		return "%s%s: %d×" % [_w("stufen") % [p[0], p[1]], _w("gegner") % p[2] if int(p[2]) > 1 else "", paare[p]]))

static func _ortsname(karte: String) -> String:
	var alle: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	return Sprache.t(alle["karten"][karte]["name"]) if alle is Dictionary and (alle["karten"] as Dictionary).has(karte) else ""

static func _grundwerte(hw: BrsHeld) -> Array[String]:
	var r: Array[String] = []
	for g: String in BrsHeld.grundwerte(): r.append(_paar(ErschaffungBrs.tx(ErschaffungBrs.GRUNDWERT[g]), hw.wert(g)))
	return r

## was der Held kann, das Höchste zuerst, mit Rang (wie im Reiter „Fertigkeiten“)
static func _fertigkeiten(z: Zustand) -> Array[String]:
	var f: Dictionary = z.brs.get("fertigkeiten", {})
	var namen := f.keys()
	namen.sort_custom(func(a: String, b: String) -> bool: return int(f[a]) > int(f[b]) or (int(f[a]) == int(f[b]) and a < b))
	var r: Array[String] = []
	for n: String in namen:
		var rang := Menue.rang_von(int(f[n]))
		r.append("%s: %d, %s" % [ErschaffungBrs.fert_name(n), int(f[n]), String(rang[1] if Sprache.aktiv() == "de" else rang[2])])
	return r

static func _ausruestung(hw: BrsHeld) -> Array[String]:
	var r: Array[String] = []
	var plaetze: Dictionary = BrsHeld.daten()["plaetze"]
	for p: String in plaetze:
		var g: Variant = hw.zweite if p == BrsHeld.ZWEITE else hw.ding(p)
		if g == null or not Beute.platz_an(p): continue
		var zustand := Menue.zustand_von(g)
		r.append(_paar(Sprache.t(plaetze[p]), Menue.name_mit_seltenheit(g))
			+ (", " + String(Menue.ZUSTAND[zustand][0 if Sprache.aktiv() == "de" else 1]).to_lower() if zustand > 0 else ""))
	return r

static func _erledigt(z: Zustand) -> Array[String]:
	var r: Array[String] = []
	for t: Dictionary in Chronik.fertig(z): r.append(Sprache.t(t["titel"]))
	for j: Dictionary in Auftraege.alle():
		if Auftraege.erledigt(z, j): r.append(Sprache.t(j["titel"]))
	return r

static func _offen(z: Zustand) -> Array[String]:
	var r: Array[String] = []
	for t: Dictionary in Chronik.offen(z): r.append(Sprache.t(t["titel"]))
	for j: Dictionary in Auftraege.getragen(z):
		var hat := Auftraege.stand(z, j)
		var soll := Auftraege.anzahl(j)
		r.append(_paar(Sprache.t(j["titel"]), _w("bereit") if hat >= soll else _w("von") % [hat, soll]))
	return r

## am Brett gelesen, aber nicht genommen: mit Namen; was der Spieler noch nicht gefunden hat, nur als Zahl
static func _nicht_angenommen(z: Zustand) -> Array[String]:
	var r: Array[String] = []
	var unentdeckt := 0
	for j: Dictionary in Auftraege.alle():
		if Auftraege.erledigt(z, j) or Auftraege.angenommen(z, j): continue
		if z.has("job_%s_seen" % j["id"]): r.append(Sprache.t(j["titel"]))
		else: unentdeckt += 1
	for t: Dictionary in Chronik.auftraege():
		if not Chronik.gegeben(String(t["id"]), z) and not Chronik.erledigt(String(t["id"]), z): unentdeckt += 1
	if unentdeckt > 0: r.append(_w("unentdeckt") % unentdeckt)
	return r
