extends SceneTree
# Zweite Waffe (Chef 25.12., Daumen auf „B“: der Spieler wählt im Ausrüstungsbild eine zweite Waffe, jede Art erlaubt; das Spiel
# sucht sie nicht mehr selbst aus). Geprüft, ohne Bild, mit Tippen wie am Handy:
# 1. ohne Wahl keine zweite Waffe, auch wenn ein Bogen im Gepäck liegt
# 2. der Platz im Reiter Ausrüstung: leeren Platz antippen, Waffe aus der Liste wählen (auch gleiche Art), „Wechseln“, „Ablegen“;
#    die Last bleibt dabei gleich
# 3. der Kampf bekommt die gewählte Waffe (aufruf.gd blatt)
# 4. Spielstand: die Wahl bleibt; ein alter Stand ohne das Feld lädt ohne zweite Waffe
# 5. zwei Waffen gleicher Grundform: die gezogene zählt als zweite (Fund Gemini, kerbe.gd _waffe)
# Aufruf: im Ordner godot mit -s res://tests/zweite_waffe.gd   (Exit 0 = gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const KH := preload("res://tests/knopf_hilfe.gd")

const PLATZ := "ZWEITE"

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(bed: bool, was: String) -> void:
	if bed: print("gut: ", was)
	else:
		fehler += 1
		print("FEHLER ", was)

func tippe(c: Control) -> void:
	if c == null: return
	for gedrueckt in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT; e.pressed = gedrueckt; e.position = Vector2(5, 5)
		c.gui_input.emit(e)
	await process_frame
	await process_frame

func druecke(m: Node, anfang: String) -> void:
	var gefunden: Control = null
	for b in KH.alle(m):
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and KH.text(b).begins_with(anfang.to_upper()): gefunden = b
	if gefunden == null: fehler += 1; print("FEHLER kein Knopf ", anfang)
	else: KH.tippe(gefunden)
	await process_frame
	await process_frame

# der Platz im Reiter: das VBox mit dem Namen des Platzes darunter
func fach(m: Menue) -> Control:
	var wort = BrsHeld.daten()["plaetze"].get(PLATZ)
	if wort != null:
		for l in m.inhalt.find_children("*", "Label", true, false):
			if l.text == Sprache.t(wort): return l.get_parent()
	fehler += 1; print("FEHLER kein Platz für die zweite Waffe im Reiter Ausrüstung")
	return null

func zeile_mit(m: Node, text: String) -> Control:
	for l in m.find_children("*", "Label", true, false):
		if not l.is_queued_for_deletion() and l.text == text and l.is_visible_in_tree():
			var p: Node = l.get_parent()
			while p and not (p is PanelContainer and (p as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE): p = p.get_parent()
			return p
	fehler += 1; print("FEHLER keine Zeile ", text)
	return null

func zweite(hw: BrsHeld): return hw.get("zweite")

func basis(g) -> String: return String(g["base"]) if g is Dictionary else "keine"

func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Vera", "Mensch", "Wachsoldat", z.neue_uid)
	var haupt = hw.waffe()
	if haupt == null: print("FEHLER Wachsoldat ohne Waffe"); quit(1); return
	var stueck := func(base: String) -> Dictionary:
		return z.ausruestung_dazu({"uid": 0, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0})
	var bogen: Dictionary = stueck.call("shortbow")
	var dolch: Dictionary = stueck.call("dagger")
	var last0 := Tragkraft.last(hw, z)

	# 1. ohne Wahl keine zweite Waffe
	pruefe(Aufruf.blatt(hw, Aufruf.ersatzwaffe(hw)).second == null, "ohne Wahl keine zweite Waffe, obwohl ein Bogen im Gepäck liegt")

	# 2. der Platz im Ausrüstungsbild
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	m.reiter = "ausruestung"
	m.baue()
	await process_frame
	await tippe(fach(m))
	var zl := zeile_mit(m, Beute.name(dolch))
	pruefe(zl != null and zeile_mit(m, Beute.name(bogen)) != null, "die Liste bietet Nah- und Fernwaffe an (jede Art)")
	await tippe(zl)
	pruefe(basis(zweite(hw)) == "dagger" and not z.beutel.has(dolch) and z.beutel.has(bogen), "Dolch gewählt: im Platz (%s), nicht mehr im Gepäck" % basis(zweite(hw)))
	pruefe(hw.waffe() == haupt, "die Hauptwaffe bleibt in der Hand")
	pruefe(is_equal_approx(Tragkraft.last(hw, z), last0), "die Last bleibt gleich (%s, vorher %s)" % [Tragkraft.last(hw, z), last0])

	# 3. der Kampf bekommt die gewählte
	var b: Dictionary = Aufruf.blatt(hw, Aufruf.ersatzwaffe(hw))
	pruefe(b.second != null and String(b.second.id) == "dagger", "der Kampf führt die gewählte zweite Waffe (%s)" % str(b.second))

	await tippe(fach(m))
	await druecke(m, "Wechseln")
	await tippe(zeile_mit(m, Beute.name(bogen)))
	pruefe(basis(zweite(hw)) == "shortbow" and z.beutel.has(dolch) and not z.beutel.has(bogen), "Wechseln: Bogen im Platz (%s), Dolch zurück im Gepäck" % basis(zweite(hw)))

	# 4. Spielstand
	var stand: Dictionary = JSON.parse_string(JSON.stringify(hw.spiel_daten()))
	pruefe(basis(zweite(BrsHeld.aus_spiel_daten(stand))) == "shortbow", "Spielstand: die Wahl bleibt")
	stand.erase("zweite")
	var alt := BrsHeld.aus_spiel_daten(stand)
	pruefe(zweite(alt) == null and Aufruf.blatt(alt, Aufruf.ersatzwaffe(alt)).second == null, "alter Spielstand ohne das Feld: keine zweite Waffe, kein Absturz")

	await tippe(fach(m))
	await druecke(m, Sprache.u("unequip"))
	pruefe(zweite(hw) == null and z.beutel.has(bogen) and z.beutel.has(dolch), "Ablegen: Platz leer, beide Waffen im Gepäck")
	pruefe(is_equal_approx(Tragkraft.last(hw, z), last0), "die Last ist wieder wie am Anfang")

	# 5. gleiche Grundform: die gezogene zählt als zweite
	var gleich: Dictionary = stueck.call(String(haupt["base"]))
	hw.set("zweite", gleich)
	z.beutel.erase(gleich)
	var blatt: Dictionary = Aufruf.blatt(hw, Aufruf.ersatzwaffe(hw))
	var tab: Dictionary = Tabellen.lade()
	var mon := {}
	for mo in tab.monsters: mon[mo.id] = mo
	var f = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, 99, blatt.second, {})
	var g = Mars.monster_fighter("g0", Vector2i(0, 0), (mon["wolf"] as Dictionary).duplicate(true), 1)
	var kampf := Mars.new([f], [g], tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	kampf.kerbe = true
	var gk = Kerbe.new(kampf)
	pruefe(f.second != null and not bool(gk._waffe(f).zweite), "gleiche Grundform, Hauptwaffe in der Hand: zählt als Hauptwaffe")
	f.drawn = true
	pruefe(bool(gk._waffe(f).zweite), "gleiche Grundform, zweite gezogen: zählt als zweite Waffe")

	print("ZWEITEWAFFE %s (%d Fehler)" % ["gut" if fehler == 0 else "FALSCH", fehler])
	quit(1 if fehler else 0)
