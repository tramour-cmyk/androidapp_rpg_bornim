extends SceneTree
# Reichweite, Kapsel und Schwung richten sich nach der Waffe in der Hand (arena.gd modell; Fund 28.12.: wer den Bogen als Hauptwaffe trägt
# und die Zweitwaffe zieht, schlug nie zu, weil Arena die Hauptwaffe nahm). Jede Waffe des Katalogs als Haupt- und als Zweitwaffe:
# 1. Maße: nicht gezogen wie die Hauptwaffe, gezogen wie dieselbe Waffe als Hauptwaffe
# 2. Kampf, Ring immer perfekt: die Nahkampfwaffe in der Hand verwundet das Skelett, die Fernwaffe schießt schon aus der Ferne
# 3. Wechsel nah am Gegner: niemand springt, der nächste Schlag geht nicht ins Leere
# 4. Ebene, Bogen als Haupt- und jede Nahkampfwaffe gezogen: Modell, Klingenform und Nahangriffe, nah(), vorstoss() und wehr_am_platz()
#    wie mit derselben Waffe als Hauptwaffe am selben Platz
# Aufruf im Ordner godot: --headless --path . -s res://tests/reichweite_hand.gd   (Ende 0 = gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")

const LEBEN := 100000     # niemand fällt in der Prüfung
const ZUEGE := 12
const ABSTAND := 0.3     # Lücke in Metern bei 4., kürzer als jede Reichweite

var fehler := 0
var tab: Dictionary
var skills := {}
var monsters := {}

func _initialize() -> void: _lauf.call_deferred()

func pruefe(bed: bool, was: String) -> void:
	if not bed:
		fehler += 1
		print("FALSCH ", was)

func stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}

func held(haupt: String, zweit: String, schild := false) -> Mars.Fighter:
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Jägerkind")
	hw.ausruestung["MAIN_HAND"] = stueck(haupt)
	if schild:
		hw.ausruestung["OFF_HAND"] = stueck("round_shield")
	hw.zweite = stueck(zweit) if zweit != "" else null
	var b: Dictionary = Aufruf.blatt(hw, hw.zweite)
	return Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), b, LEBEN, b.second, skills)

func kampf(hero: Mars.Fighter) -> Mars:
	var dice := Wuerfel.new(28)
	var foes: Array = Aufruf.gegner("SKELETT", monsters, dice)
	var mars := Mars.new([hero], foes, tab, dice, Wuerfel.new(12))
	mars.brs_einrichten()
	mars.chosen = true
	mars.start(react)
	for f: Mars.Fighter in mars.all:
		f.max_hp = LEBEN
		f.hp = LEBEN
	return mars

func react(_t: Variant, _i: Variant) -> String: return Mars.PERFECT

func ende(mars: Mars) -> void:
	if mars.ebene != null:
		mars.ebene.mars = null
		mars.ebene = null

func feind_von(mars: Mars) -> Mars.Fighter:
	for f: Mars.Fighter in mars.all:
		if f.monster != null: return f
	return null

func masse(f: Mars.Fighter) -> String:
	return "%s %s %s" % [Arena.modell(f), Arena.reichweite(f), Arena.kapsel_figur(f)]

func punkte(mars: Mars) -> Dictionary:
	var out := {}
	for f: Mars.Fighter in mars.all: out[f.id] = Arena.punkt(mars, f)
	return out

## was die Ebene mit dem Helden an einem festen Platz vor dem Skelett rechnet
func ebene_werte(hero: Mars.Fighter, gezogen: bool) -> Dictionary:
	var mars := kampf(hero)
	if gezogen: mars.act(["draw"], react)
	var feind := feind_von(mars)
	var e: Variant = mars._ebene()
	e._sync()
	var f: Variant = e.finde(hero.id)
	var t: Variant = e.finde(feind.id)
	var von := Vector2.ZERO
	var nach := Vector2(float(f.k["vorn"]) + float(t.k["vorn"]) + ABSTAND, 0.0)
	var aus := {"modell": f.modell, "form": f.form, "angriffe": f.angriffe, "nah": e.nah(hero, feind, von, nach)}
	f = e.finde(hero.id)     # nah liest die Figuren neu
	t = e.finde(feind.id)
	f.p = von
	t.p = nach
	f.blick = 0.0
	t.blick = PI
	aus["vorstoss"] = e.vorstoss(f, t)
	aus["wehr_am_platz"] = e.wehr_am_platz(f, t)
	ende(mars)
	return aus

func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills: skills[s.id] = s
	for m: Dictionary in tab.monsters: monsters[m.id] = m
	var waffen: Array = BrsHeld.WAFFE_GRUPPE.keys().filter(func(w: String) -> bool: return w != "")
	var gezaehlt := 0
	var allein := {}
	for w: String in waffen: allein[w] = masse(held(w, ""))
	for haupt: String in waffen:
		for zweit: String in waffen:
			var was := "Haupt %s, Zweit %s" % [haupt, zweit]
			for gezogen: bool in [false, true]:
				var hero := held(haupt, zweit)
				pruefe(hero.second != null, was + ": die Zweitwaffe kommt in den Kampf")
				var mars := kampf(hero)
				if gezogen: mars.act(["draw"], react)
				pruefe(hero.zweite() == gezogen, was + ": gezogen")
				var hand := zweit if gezogen else haupt
				var wie := "%s, in der Hand %s" % [was, hand]
				pruefe(masse(hero) == allein[hand], "%s: Maße %s statt %s" % [wie, masse(hero), allein[hand]])
				var feind: Mars.Fighter = feind_von(mars)
				var fern: bool = hero.weapon().ranged
				var zug := 0
				var nah := false
				while feind.hp == LEBEN and zug < ZUEGE:
					zug += 1
					nah = mars.gk.ab(feind, hero) == mars.gk.NAH
					if fern and nah: break
					mars.act(["attack", feind.id], react)
				pruefe(feind.hp < LEBEN, "%s: %s in %d Zügen" % [wie, "kein Schuss aus der Ferne" if fern else "kein Treffer im Nahkampf", zug])
				gezaehlt += 1
				ende(mars)
	# Wechsel nah am Gegner: erst mit der Hauptwaffe, bis er heran ist, dann ziehen
	for haupt: String in ["shortbow", "longbow", "light_crossbow", "longsword", "dagger"]:
		for zweit: String in waffen:
			var was := "Wechsel %s zu %s" % [haupt, zweit]
			var hero := held(haupt, zweit)
			var mars := kampf(hero)
			var feind: Mars.Fighter = feind_von(mars)
			var zug := 0
			while mars.gk.ab(feind, hero) != mars.gk.NAH and zug < ZUEGE:
				zug += 1
				mars.act(["wait"], react)
			pruefe(mars.gk.ab(feind, hero) == mars.gk.NAH, was + ": der Gegner kommt heran")
			var vorher := punkte(mars)
			mars.act(["draw"], react)
			pruefe(punkte(mars) == vorher, "%s: Sprung %s -> %s" % [was, vorher, punkte(mars)])
			if not bool(hero.weapon().ranged):
				var hp := feind.hp
				var ab := punkte(mars)
				if zweit == "spear" and mars._ebene().zu_nah(hero, feind):
					# Chef 29.12., 20:24 & 20:38: Speer zu nah -> kein Stoß, kein Schritt zurück; erst normal zurückweichen, dann Treffer
					mars.act(["attack", feind.id], react)
					pruefe(feind.hp == hp and punkte(mars)["hero"].distance_to(ab["hero"]) <= Arena.GLEICH, was + ": zu nah darf nicht treffen oder zurückspringen")
					var v_sp: Dictionary = mars.gk.vorschlag(hero)
					pruefe(v_sp.has("hin"), was + ": Vorschlag weicht bei zu nah zurück (ist %s)" % str(v_sp))
					if v_sp.has("hin"):
						mars.act(["KERBE", v_sp], react)
						pruefe(feind.hp < hp and punkte(mars)["hero"].distance_to(ab["hero"]) >= 0.5, was + ": nach normalem Zurückweichen Angriff und Treffer")
				else:
					for i in 3:
						if feind.hp == hp: mars.act(["attack", feind.id], react)
					pruefe(feind.hp < hp, was + ": Schlag ins Leere")
				if OS.get_environment("ZEIGE") == "1": print(was, " Weg Held ", ab["hero"].distance_to(punkte(mars)["hero"]), " Feind ", ab[feind.id].distance_to(punkte(mars)[feind.id]))
			ende(mars)
	for w: String in waffen:
		if bool(held(w, "").weapon().ranged): continue
		var soll := ebene_werte(held(w, ""), false)
		var ist := ebene_werte(held("shortbow", w), true)
		if w == "spear":
			# Chef 29.12., 20:24 & 20:38: beim Speer ist 0,3 m zu nah (kein Angriff, weder nach Wechsel vom Bogen noch mit Speer in der Hand);
			# erst nach normalem Zurückweichen gibt es Angriff und Treffer. Alle anderen Waffen bleiben unten unverändert.
			pruefe(not bool(ist["nah"]), "Ebene, spear neben dem Bogen gezogen (0,3 m): nah() muss nein sagen")
			pruefe(not bool(soll["nah"]), "Ebene, spear schon in der Hand (0,3 m): nah() muss nein sagen")
			for mit_sh: bool in [false, true]:
				for fall: Array in [["Bogen->Speer", "shortbow", "spear", true], ["Speer in der Hand", "spear", "", false]]:
					var lbl_sp := "Speer 0,3 m (%s, schild=%s)" % [fall[0], mit_sh]
					var h_sp := held(fall[1], fall[2], mit_sh)
					var m_sp := kampf(h_sp)
					if bool(fall[3]):
						m_sp.act(["draw"], react)
					var f_sp := feind_von(m_sp)
					var e_sp: Variant = m_sp._ebene()
					e_sp._sync()
					var d03 := float(e_sp.finde(h_sp.id).k["vorn"]) + float(e_sp.finde(f_sp.id).k["vorn"]) + ABSTAND
					m_sp.arena_punkte[h_sp.id] = Vector2.ZERO
					m_sp.arena_punkte[f_sp.id] = Vector2(d03, 0.0)
					e_sp.blicke[h_sp.id] = 0.0
					e_sp.blicke[f_sp.id] = PI
					e_sp._sync()
					pruefe(not e_sp.nah(h_sp, f_sp) and e_sp.zu_nah(h_sp, f_sp), lbl_sp + ": nah()=false und zu_nah()=true")
					var k_vor := int(h_sp.gl.kerben)
					var rech_sp: Dictionary = m_sp.gk.rechnung(h_sp, {"tun": m_sp.gk.WAFFE, "ziel": f_sp.id, "haltung": m_sp.gk.AUTO})
					pruefe(not bool(rech_sp.get("reicht", true)) and bool(rech_sp.get("zu_nah", false)) and int(rech_sp.get("tun", -1)) == 0
							and int(rech_sp.get("weg_kerben", -1)) == 0 and int(rech_sp.get("frei", -1)) == 0 and int(rech_sp.get("halt", -1)) == k_vor,
						lbl_sp + ": direkter Angriff gesperrt ohne Kerben-/Schrittverlust (%s)" % str(rech_sp))
					var hp_vor := f_sp.hp
					var p_vor := Arena.punkt(m_sp, h_sp)
					var log_sp: Array = m_sp.act(["KERBE", {"tun": m_sp.gk.WAFFE, "ziel": f_sp.id, "haltung": m_sp.gk.WEHR}], react)
					var mv_sp: float = Arena.punkt(m_sp, h_sp).distance_to(p_vor)
					var cues_sp := log_sp.map(func(e: Dictionary) -> String: return "" if e.get("cue") == null else str(e.get("cue")))
					var erster_cue := String(cues_sp[0]) if not cues_sp.is_empty() else ""
					pruefe(f_sp.hp == hp_vor and mv_sp <= Arena.GLEICH and erster_cue == "KERBE_HALTUNG_WEHR" and not ("KERBE_GEHEN" in cues_sp),
						lbl_sp + ": direkter Angriff trifft nicht, tritt nicht zurück und verbraucht keinen Schritt (hp=%d->%d, mv=%.3f, erster=%s)" % [hp_vor, f_sp.hp, mv_sp, erster_cue])
					ende(m_sp)
					# Gegenprobe: mit normalem Zurückweichen danach Angriff und Treffer
					var h_r := held(fall[1], fall[2], mit_sh)
					var m_r := kampf(h_r)
					if bool(fall[3]):
						m_r.act(["draw"], react)
					var f_r := feind_von(m_r)
					var e_r: Variant = m_r._ebene()
					e_r._sync()
					var d03_r := float(e_r.finde(h_r.id).k["vorn"]) + float(e_r.finde(f_r.id).k["vorn"]) + ABSTAND
					m_r.arena_punkte[h_r.id] = Vector2.ZERO
					m_r.arena_punkte[f_r.id] = Vector2(d03_r, 0.0)
					e_r.blicke[h_r.id] = 0.0
					e_r.blicke[f_r.id] = PI
					e_r._sync()
					var v_r: Dictionary = m_r.gk.vorschlag(h_r)
					var vr_r: Dictionary = m_r.gk.rechnung(h_r, v_r)
					var p_r0 := Arena.punkt(m_r, h_r)
					var hp_r0 := f_r.hp
					pruefe(v_r.has("hin") and bool(vr_r.get("reicht", false)) and int(vr_r.get("tun", 0)) == 1,
						lbl_sp + ": Vorschlag weicht zurück und greift an (%s)" % str(v_r))
					if v_r.has("hin"):
						m_r.act(["KERBE", v_r], react)
						pruefe(Arena.punkt(m_r, h_r).distance_to(p_r0) >= 0.6 and f_r.hp < hp_r0,
							lbl_sp + ": nach normalem Zurückweichen Angriff und Treffer (%d->%d)" % [hp_r0, f_r.hp])
					ende(m_r)
		else:
			pruefe(bool(ist["nah"]), "Ebene, %s neben dem Bogen gezogen: nah() sagt nein" % w)
		pruefe(not (ist["form"].get("angriffe", {}) as Dictionary).is_empty(), "Ebene, %s: keine Klingenform" % w)
		pruefe(not (ist["vorstoss"] as Dictionary).is_empty(), "Ebene, %s: kein Vorstoß" % w)
		for was: String in soll:
			pruefe(str(ist[was]) == str(soll[was]), "Ebene, %s neben dem Bogen gezogen: %s anders als als Hauptwaffe" % [w, was])
		if OS.get_environment("ZEIGE") == "1": print("EBENE %s %s nah %s Hiebe %s reicht %s, am Platz %s" % [w, ist["modell"], ist["nah"], (ist["form"]["angriffe"] as Dictionary).keys(), ist["vorstoss"].get("reicht"), ist["wehr_am_platz"].get("reicht")])
	print("REICHWEITEHAND %d Kämpfe, %d Fehler" % [gezaehlt, fehler])
	quit(1 if fehler else 0)
