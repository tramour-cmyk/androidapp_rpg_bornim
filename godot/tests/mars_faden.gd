# Wettlauf der Kämpferliste (30.12.): die Regeln rechnen im Faden (kampfort.gd _run) und ändern dort mars.all und mars.order (Hilferuf
# _summon, geteilter Schleim _gegenwirkung), während das Bild dieselben Listen liest. Geändert werden darf nie die gelesene Liste.
#  1. Hilferuf und Teilen lassen eine vorher geholte Liste unberührt (mit altem Code immer rot).
#  2. Ein Faden ruft und teilt in Schleife, der Hauptfaden liest find(), fighters(), all und current(): jedes Element ist ein Kämpfer
#     (mit altem Code falsche Elemente oder Absturz).
#  3. Dasselbe für die Punkte der Figuren (mars.arena_punkte, 30.12.): jeder Schreibweg lässt das gelesene Verzeichnis unberührt, und
#     der gedachte Platz einer Vorschau (ebene.gd treffer_lage, geh_probe) steht nie darin.
#  4. Niemand im Spielcode ändert die Listen an Ort und Stelle.
# Aufruf im Ordner godot: --headless -s res://tests/mars_faden.gd   -> „MARSFADEN 0 Fehler“
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Arena = preload("res://regeln/arena.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const RUNDEN := 3000
const RUNDEN_PUNKTE := 400
const PROBE := Vector2(1.25, 2.5)     # gedachter Platz, an dem nie jemand steht
const ORDNER := ["regeln", "kampf", "klang", "skripte", "probe"]
const AENDERT := "(append|append_array|assign|clear|erase|fill|insert|merge|pop_at|pop_back|pop_front|push_back|push_front|remove_at|resize|reverse|shuffle|sort|sort_custom)"

var fehler := 0
var laeuft := true


func _initialize() -> void:
	var tab: Dictionary = Tabellen.lade()
	_unberuehrt(tab)
	_faden(tab)
	_punkte_unberuehrt(tab)
	_punkte_faden(tab)
	_quelltext()
	print("MARSFADEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


func _pruefe(was: String, gut: bool, wie := "") -> void:
	if not gut:
		fehler += 1
	print("%s %s %s" % ["gut" if gut else "FALSCH", was, wie])


## Held und Söldner gegen Hauptmann und Schleim: vier Kämpfer, der fünfte lässt die Liste wachsen
func _kampf(tab: Dictionary) -> Mars:
	var skills := {}
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	var monster := {}
	for x: Dictionary in tab.monsters:
		monster[x.id] = x
	var blatt: Dictionary = tab.probe.FIGHTER.hero.hero
	var gruppe := [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, 999, blatt.second, skills),
		Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.FRONT, 1), blatt, 999, blatt.second, skills)]
	var feinde := [Mars.monster_fighter("chef", Vector2i(Mars.FRONT, 0), monster["hobgoblin_captain"], 999),
		Mars.monster_fighter("schleim", Vector2i(Mars.FRONT, 1), monster["ochre_jelly"], 999)]
	return Mars.new(gruppe, feinde, tab, Wuerfel.new(7), Wuerfel.new(8))


func _rufen(m: Mars) -> void:
	m._summon(m.by_id("chef"))


func _teilen(m: Mars) -> void:
	var t := m.by_id("schleim")
	t.hp = t.max_hp
	t.geteilt = false
	m._gegenwirkung(m.by_id("hero"), t, "schnitt")


## Der zuletzt Dazugekommene fällt: der nächste Ruf, die nächste Teilung nimmt ihn aus der Liste und setzt einen neuen auf seinen Platz
func _faellt(m: Mars) -> void:
	for f: Mars.Fighter in m.all:
		if f.id not in ["hero", "merc", "chef", "schleim"]:
			f.hp = 0


func _unberuehrt(tab: Dictionary) -> void:
	for weg: Array in [["Hilferuf", _rufen], ["Teilen", _teilen]]:
		var m := _kampf(tab)
		for fall: String in ["kommt dazu", "ersetzt einen Gefallenen"]:
			var alle: Array = m.all
			var folge: Array = m.order
			var alle_vor := alle.duplicate()
			var folge_vor := folge.duplicate()
			(weg[1] as Callable).call(m)
			_pruefe("%s, %s: gelesene Listen bleiben" % [weg[0], fall], alle == alle_vor and folge == folge_vor)
			_pruefe("%s, %s: der Neue steht in beiden Listen" % [weg[0], fall], m.all.size() == 5 and m.order.size() == 5 and m.all != alle_vor
					and m.all[4] in m.order, "%d und %d" % [m.all.size(), m.order.size()])
			_faellt(m)


func _faden(tab: Dictionary) -> void:
	var m := _kampf(tab)
	var t := Thread.new()
	t.start(func() -> void:
		for i in RUNDEN:
			_rufen(m) if i % 2 == 0 else _teilen(m)
			_faellt(m)
			m._take_log()
		laeuft = false)
	var gelesen := 0
	var falsch := {}
	while laeuft:
		for liste: Array in [m.all, m.fighters(), m.order]:
			for f: Variant in liste:
				gelesen += 1
				if not is_instance_of(f, Mars.Fighter):
					falsch[type_string(typeof(f))] = int(falsch.get(type_string(typeof(f)), 0)) + 1
		if m.find("hero") == null or m.find("gibt es nicht") != null or not is_instance_of(m.current(), Mars.Fighter):
			falsch["find, current"] = int(falsch.get("find, current", 0)) + 1
	t.wait_to_finish()
	_pruefe("Lesen neben %d Rufen und Teilungen" % RUNDEN, falsch.is_empty() and gelesen > 0, "%d gelesen, falsch %s" % [gelesen, falsch])


## Kampf mit Punkten in der Ebene und Stand im Kerbensystem
func _kampf_ebene(tab: Dictionary) -> Mars:
	var m := _kampf(tab)
	m.kerbe = true
	m._ebene()
	m.gk = Kerbe.new(m)
	m.gk._einrichten()
	return m


func _punkte_unberuehrt(tab: Dictionary) -> void:
	var m := _kampf_ebene(tab)
	var e: RefCounted = m._ebene()
	var held := m.by_id("hero")
	var chef := m.by_id("chef")
	var hier: Vector2 = Arena.punkt(m, held)
	var dort: Vector2 = Arena.punkt(m, chef)
	var pfad := PackedVector2Array([hier, hier + (hier - dort).normalized() * 1.5])
	var wege := {
		"Teilen": func() -> void: _teilen(m),
		"Hilferuf": func() -> void: _rufen(m),
		"Zurückweichen (gehe)": func() -> void: e.gehe(held, pfad, 3),
		"Gehen ohne Zuwenden": func() -> void: e.gehe(held, PackedVector2Array([Arena.punkt(m, held), hier]), 3, false),
		"ein Feld (Kerben)": func() -> void: m.gk._gehe(chef, m.gk._stueck_ziel(chef, held)),
		"Stellen": func() -> void: m.gk.stelle(chef, Kerbe.NAH),
		"Platztausch": func() -> void: m._perform(held, ["swap", m.by_id("merc").place, false]),
	}
	for weg: String in wege:
		var gelesen: Dictionary = m.arena_punkte
		var vorher := gelesen.duplicate()
		(wege[weg] as Callable).call()
		_pruefe("Punkte, %s: gelesenes Verzeichnis bleibt, neuer Stand gilt" % weg, gelesen == vorher and m.arena_punkte != vorher)
	var stand: Dictionary = m.arena_punkte
	var davor := stand.duplicate()
	var probe: Array = e.geh_probe(held, PackedVector2Array([Arena.punkt(m, held), Arena.punkt(m, held) + Vector2(-1.0, 0.0)]), 2, 2)
	e.treffer_lage(held, chef, PROBE)
	_pruefe("Punkte, Vorschau: nichts bleibt zurück", int(probe[2]) > 0 and stand == davor and m.arena_punkte == davor, str(probe))
	_pruefe("Punkte, Vorschau: die Ebene steht wieder am echten Punkt", (e.finde("hero").p as Vector2) == Arena.punkt(m, held))


func _punkte_faden(tab: Dictionary) -> void:
	var m := _kampf_ebene(tab)
	var e: RefCounted = m._ebene()
	var held := m.by_id("hero")
	var chef := m.by_id("chef")
	laeuft = true
	var t := Thread.new()
	t.start(func() -> void:
		for i in RUNDEN_PUNKTE:
			_rufen(m)     # jeder Gerufene bringt einen neuen Eintrag
			e.treffer_lage(held, chef, PROBE)
			m.gk._gehe(chef, Arena.punkt(m, chef))
			_faellt(m)
			m._take_log()
		laeuft = false)
	var gelesen := 0
	var falsch := {}
	while laeuft:
		var punkte: Dictionary = m.arena_punkte
		for id: Variant in punkte:
			gelesen += 1
			if typeof(id) != TYPE_STRING or typeof(punkte.get(id)) != TYPE_VECTOR2:
				falsch["Eintrag"] = int(falsch.get("Eintrag", 0)) + 1
		for i in 50:
			if Arena.punkt(m, held) == PROBE:
				falsch["gedachter Platz"] = int(falsch.get("gedachter Platz", 0)) + 1
	t.wait_to_finish()
	_pruefe("Punkte lesen neben %d Runden" % RUNDEN_PUNKTE, falsch.is_empty() and gelesen > 0, "%d gelesen, falsch %s" % [gelesen, falsch])


func _quelltext() -> void:
	# von außen „mars.all.append(“, „m.order[0] =“, „fighters().erase(“; in mars.gd auch ohne Punkt davor
	var aussen := RegEx.create_from_string("(\\.(all|order|arena_punkte)|\\bfighters\\(\\))(\\.%s\\(|\\[[^\\]]*\\]\\s*=[^=])" % AENDERT)
	var innen := RegEx.create_from_string("(^|[^.\\w])(all|order|arena_punkte|fighters\\(\\))(\\.%s\\(|\\[[^\\]]*\\]\\s*=[^=])" % AENDERT)
	_pruefe("Suche findet Verstöße", aussen.search("	mars.all.append(g)") != null and innen.search("	all.erase(g)") != null and innen.search("	order[0] = g") != null
			and aussen.search("	m.arena_punkte[f.id] = p") != null and aussen.search("	mars.arena_punkte.erase(x.id)") != null
			and aussen.search("	if m.all[0] == g:") == null and innen.search("	order[turn].moved = false") == null)
	var dateien := 0
	for ordner: String in ORDNER:
		for datei: String in _dateien("res://" + ordner):
			dateien += 1
			var z := FileAccess.get_file_as_string(datei).split("\n")
			for i in z.size():
				var code := z[i].get_slice("#", 0)
				if datei.ends_with("kampf/kampfort.gd") and "= stelle_fest[" in code:
					continue     # Aufstellung in _ready, der Faden der Regeln läuft noch nicht
				if aussen.search(code) != null or (datei.ends_with("regeln/mars.gd") and innen.search(code) != null):
					_pruefe("Liste an Ort und Stelle geändert", false, "%s:%d %s" % [datei, i + 1, code.strip_edges()])
	_pruefe("Spielcode durchsucht", dateien > 100, "%d Dateien" % dateien)


func _dateien(ordner: String) -> Array:
	var aus: Array = Array(DirAccess.get_files_at(ordner)).filter(func(d: String) -> bool: return d.ends_with(".gd")).map(func(d: String) -> String: return ordner + "/" + d)
	for u: String in DirAccess.get_directories_at(ordner):
		aus += _dateien(ordner + "/" + u)
	return aus
