extends SceneTree
# 326 (Plan 4.5, Prüfpunkt „Reiter und Aktionszeichen“; Chef 23.10.: alle Reiter, 14 Aktionszeichen als Goldlinien) ohne Bild:
# (1) das Menü zeigt alle acht Reiter (mit Fertigkeiten und Testmodus) je als gezeichnetes Reiterzeichen, gewählt BRIGHT, sonst
#     GOLD; jede Art hat in reiterzeichen.gd einen eigenen Zweig mit Zeichnung;
# (2) die 14 Zeichen aus DESIGN-STIL „Zeichen“ haben je einen Zweig mit Zeichnung in der Datei, die sie zeichnet; was fehlt, steht
#     unten in OFFEN mit Grund und wird gemeldet, nicht behoben (ACT: offene Frage 13 an den Chef);
# (3) jedes Zeichen, das das Spiel dem Aktionsknopf anbietet (spiel.gd angebot, steuerung.gd Rennen), hat eine Zeichnung;
# (4) Farben: Aktionsknopf und Leiste zeichnen in Stil.GOLD und Stil.BRIGHT.
# Headless wird nicht gezeichnet; darum prüft der Test die Zweige der Zeichner im Quelltext und die gebauten Knöpfe im Menü.
# Aufruf: im Ordner godot mit -s res://tests/zeichen_alle_326.gd -> „ZEICHEN326 n Fehler“

var fehler := 0

# die 14 Zeichen nach DESIGN-STIL „Zeichen“ -> [Datei, Name des Zweigs dort]
const ZEICHEN := {
	"TALK": ["res://skripte/aktionsknopf.gd", "TALK"], "OPEN": ["res://skripte/aktionsknopf.gd", "OPEN"],
	"READ": ["res://skripte/aktionsknopf.gd", "READ"], "REST": ["res://skripte/aktionsknopf.gd", "REST"],
	"UNLOCK": ["res://skripte/aktionsknopf.gd", "UNLOCK"], "LOOK": ["res://skripte/aktionsknopf.gd", "LOOK"],
	"FIGHT": ["res://skripte/aktionsknopf.gd", "FIGHT"], "ENTER": ["res://skripte/aktionsknopf.gd", "ENTER"],
	"NEXT": ["res://skripte/rastzeichen.gd", "NEXT"], "MENU": ["res://skripte/leiste.gd", "tasche"],
	"RUN": ["res://skripte/aktionsknopf.gd", "RUN"], "ACT": ["res://skripte/aktionsknopf.gd", "ACT"],
	"SUN": ["res://skripte/leiste.gd", "sonne"], "MOON": ["res://skripte/leiste.gd", "mond"],
}
# bekannt fehlend, mit Grund; steht ein Zeichen hier und ist doch gezeichnet, ist der Test rot (Liste nachziehen)
const OFFEN := {"ACT": "„Handeln“ ist in Godot nicht gezeichnet; nachbauen oder streichen entscheidet der Chef (offene Frage 13)"}
const REITER := ["held", "fertigkeiten", "tasche", "ausruestung", "karte", "chronik", "system", "test"]

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	print(("gut " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

## Zweige eines match in der Datei: Name -> Zahl der Zeilen mit einem Aufruf (Zeichnung) bis zum nächsten Zweig gleicher Tiefe
func zweige(pfad: String) -> Dictionary:
	var aus := {}
	var zeilen := FileAccess.get_file_as_string(pfad).split("\n")
	var re := RegEx.create_from_string("^(\\t+)\"([A-Za-z_]+)\":")
	var name := ""; var tiefe := 0
	for z in zeilen:
		var m := re.search(z)
		if m:
			name = m.get_string(2); tiefe = m.get_string(1).length()
			aus[name] = 0
			if z.contains("("): aus[name] += 1   # Zweig in einer Zeile
			continue
		if name == "": continue
		var t := z.length() - z.lstrip("\t").length()
		if z.strip_edges() != "" and t <= tiefe: name = ""; continue
		if z.contains("(") and not z.strip_edges().begins_with("#"): aus[name] += 1
	return aus

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	Bedienung.lade()
	# (1) Reiter im gebauten Menü
	var z := Zustand.new()
	z.name = "Mira"
	var hw := BrsHeld.fuer_spiel("Mira", "Elf", "Zauberlehrling", z.neue_uid)
	z.brs = {"fertigkeiten": {"Schwerter": 30}}   # damit der Reiter „Fertigkeiten“ erscheint
	Testmodus.an = true; Testmodus.geladen = true
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	var gezeigt := []
	for b in m.leiste.get_children():
		var rz: Array = b.find_children("*", "Reiterzeichen", true, false)
		pruefe(rz.size() == 1, "Reiterknopf %s hat ein gezeichnetes Zeichen" % b.tooltip_text)
		if rz.is_empty(): continue
		var r: Reiterzeichen = rz[0]
		gezeigt.append(r.art)
		var soll := Stil.BRIGHT if r.art == m.reiter else Stil.GOLD
		pruefe(r.farbe == soll, "Reiter %s in %s (%s)" % [r.art, "BRIGHT" if r.art == m.reiter else "GOLD", r.farbe.to_html(false)])
	pruefe(gezeigt == REITER, "alle Reiter im Menü in dieser Folge: %s" % [gezeigt])
	var rzw := zweige("res://skripte/reiterzeichen.gd")
	for r in REITER:
		pruefe(int(rzw.get(r, 0)) > 0, "Reiterzeichen %s gezeichnet (%d Zeilen)" % [r, int(rzw.get(r, 0))])
	# (2) die 14 Zeichen
	var da := 0
	for k in ZEICHEN:
		var zw := zweige(ZEICHEN[k][0])
		var n := int(zw.get(ZEICHEN[k][1], 0))
		if OFFEN.has(k):
			pruefe(n == 0, "Zeichen %s bekannt offen: %s" % [k, OFFEN[k]])
			print("OFFEN Zeichen ", k, ": ", OFFEN[k])
			continue
		pruefe(n > 0, "Zeichen %s gezeichnet in %s (%d Zeilen)" % [k, ZEICHEN[k][0].get_file(), n])
		if n > 0: da += 1
	print("Zeichen da: %d von %d, offen: %s" % [da, ZEICHEN.size(), OFFEN.keys()])
	# (3) was das Spiel dem Aktionsknopf anbietet, ist gezeichnet
	var spiel := FileAccess.get_file_as_string("res://skripte/spiel.gd")
	var a := spiel.find("func angebot(")
	var koerper := spiel.substr(a, spiel.find("\nfunc ", a + 1) - a)
	var angeboten := ["RUN"]   # steuerung.gd lauf_knopf.setze("RUN")
	for t in RegEx.create_from_string("\"([A-Z]{3,})\"").search_all(koerper):
		if not t.get_string(1) in angeboten: angeboten.append(t.get_string(1))
	pruefe(angeboten.size() >= 9, "spiel.gd angebot gelesen: %s" % [angeboten])
	pruefe(FileAccess.get_file_as_string("res://skripte/steuerung.gd").contains("lauf_knopf.setze(\"RUN\")"), "Rennknopf zeigt RUN")
	var akz := zweige("res://skripte/aktionsknopf.gd")
	for k in angeboten:
		pruefe(int(akz.get(k, 0)) > 0, "angebotenes Zeichen %s hat im Aktionsknopf eine Zeichnung" % k)
	# (4) Farben
	pruefe(AktionsKnopf.RAND.to_html(false) == Stil.GOLD.to_html(false) and AktionsKnopf.HELL.to_html(false) == Stil.BRIGHT.to_html(false), "Aktionsknopf: Rand GOLD, Zeichen BRIGHT")
	pruefe(FileAccess.get_file_as_string("res://skripte/leiste.gd").contains("var c := Stil.BRIGHT"), "Leiste: Sonne, Mond, Tasche in BRIGHT")
	print("ZEICHEN326 %d Fehler" % fehler)
	quit(1 if fehler else 0)
