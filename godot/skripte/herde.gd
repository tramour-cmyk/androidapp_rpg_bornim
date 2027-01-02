class_name Herde
extends Node3D
# 490 (Flüsterwald begehbar wie alt): die Monster einer Karte (Game.herd, spawnRoamer, respawnRoamers, updateRoamers, endBattle) und der
# Ueberfall im hohen Gras (Game.afterStep: enc.rate je Schritt, Perks.ambushFactor, nie am Schutzort, drei Schritte Schonzeit).
# spiel.gd haengt sie beim Betreten an, ruft jedes Bild schritt() und nach jedem Feld betreten(); greift ein Monster an oder laeuft
# der Held in eines, kommt das Signal kampf(monster, eroeffnung, streuner) (eroeffnung wie Opening: NORMAL, HERO_FIRST, AMBUSHED).

signal kampf(monster: String, eroeffnung: String, wer: Streuner)
signal bemerkt(wer: Streuner)      # Schleichen: dieser hat den geduckten Helden bemerkt und jagt ihn jetzt
signal gemeldet(text: String)     # Schutzort: Garrick schwenkt die Fackel (SafeZone.notice)
signal abgewehrt(schutz: Dictionary, wo: Vector3)   # 531: wer dort steht, schwenkt die Fackel gegen das Tier (lastWardOff)

static var bestand := {}          # Karte -> [Daten je Monster] (Game.herds; neues Spiel: leeren)
static var wiederkehr := {}       # Karte -> [Schritte, ab denen eines wiederkommt] (Game.respawns)

var karte: Karte
var spiel                         # spiel.gd: Held, Zustand, BrsHeld, Licht
var enc: Dictionary
var schutz: Array = []
var liste: Array[Streuner] = []
static var uhr := 0               # ms Spielzeit über alle Orte: ruhig_bis steht in „bestand“ und gälte sonst nach dem Ortswechsel falsch lang
var jetzt := 0                    # diese Uhr, so weit sie hier ist (Game.now)
var frieden_bis := 0              # Game.peaceUntil: nach dem Kampf 2,5 s
var schonzeit := 3                # Game.graceSteps
var zufall := RandomNumberGenerator.new()
var zufall_aufmerksam := RandomNumberGenerator.new()   # wie scharf ein Gegner auf einen Schleichenden achtet, eigener: sonst würfelte alles andere anders
var zufall_rudel := RandomNumberGenerator.new()   # der Begleiter, eigener: der Anführer würfelt wie ohne sie
var aus := false                  # Bilder: Monster lassen den Helden in Ruhe, auch Hineinlaufen kaempft nicht
# 554 (Chef 04.11., 00:27) wie alt Game.monstersIgnoreHero (Testmenue): Monster laufen und stehen wie sonst, jagen und greifen nicht an,
# auch kein Ueberfall im hohen Gras; wer selbst hineinlaeuft, kaempft
static var beachten_nicht := false

func _init(k: Karte, s) -> void:
	karte = k
	spiel = s
	jetzt = uhr
	name = "Herde"
	enc = k.daten.get("begegnungen", {})
	schutz = k.daten.get("schutz", [])

func _ready() -> void:
	zufall.randomize()
	zufall_rudel.randomize()
	zufall_aufmerksam.randomize()
	if not bestand.has(karte.id):
		bestand[karte.id] = []
		for i in int(enc.get("streuner", 0)):
			var d := neu(bestand[karte.id])
			if not d.is_empty(): bestand[karte.id].append(d)
	for d in bestand[karte.id]: _zeige(d)
	if not _spaeter_bauen(): _baue_alle()

static func neues_spiel() -> void:
	bestand.clear()
	wiederkehr.clear()
	uhr = 0
	Streuner.geste_zuletzt_ms = -Streuner.GESTE_ABSTAND_MS

func _zeige(d: Dictionary) -> Streuner:
	if not Begleiter.an(): d.erase("begleiter")
	elif int(d.get("begleiter", -1)) < 0: d["begleiter"] = maxi(0, Begleiter.gruppe(String(d["art"])).size() - 1)
	if not d.has("aufmerksam"): d["aufmerksam"] = zufall_aufmerksam.randf_range(Schleichen.werte()["aufmerksam"][0], Schleichen.werte()["aufmerksam"][1])
	var s := Streuner.aus_daten(d, karte)
	s.naechst_ms = jetzt + 500 + zufall.randi_range(0, 2000)
	s.verweilen_bis = jetzt
	add_child(s)
	liste.append(s)
	if d.has("krach"): zum_krach[s] = (d["krach"] as Dictionary).duplicate()     # der Held war kurz fort: er kommt weiter
	for i in maxi(0, s.begleiter):
		s.gefolge.append(Begleiter.neu(s, i, self))
		add_child(s.gefolge[i])
	if is_node_ready() and not _spaeter_bauen(): _baue_alle()     # Proben ohne spiel.gd
	return s

# ---------------------------------------------------------------- Figuren der Begleiter nach und nach (das Betreten baut nur die Anführer)
## spiel.gd sagt, wann der Schirm verdeckt ist; ohne es (Proben) entstehen alle gleich
func _spaeter_bauen() -> bool: return spiel != null and spiel.has_method("verdeckt")

func _baue_alle() -> void:
	for s in _rudel():
		for b in s.gefolge: b.baue_fertig()

func _process(_dt: float) -> void:
	_lade_weich()
	if _spaeter_bauen(): _baue_weiter(spiel.verdeckt(), spiel.held != null and not spiel.held.geht())

## je Bild höchstens eine Art (streuner.gd weich_vorladen)
func _lade_weich() -> void:
	for s in _rudel():
		if s.weich_vorladen(): return
		for b in s.gefolge:
			if b.weich_vorladen(): return

## ein Schritt je Bild, die nächsten Rudel zuerst: unter der Ortsblende auch das Teure (Modell lesen), im Spiel nur kleine Stücke;
## ein noch nie gelesenes Modell wartet dort, bis der Held steht
func _baue_weiter(verdeckt: bool, steht: bool) -> void:
	var offen: Array[Begleiter] = []
	for s in _rudel():
		for b in s.gefolge:
			if b.bau < Begleiter.FERTIG: offen.append(b)
	if offen.is_empty(): return
	var h: Vector2i = spiel.held.kachel
	var weit := func(b: Begleiter) -> int: return maxi(absi(b.anfuehrer.kachel.x - h.x), absi(b.anfuehrer.kachel.y - h.y))
	var nah_ab := int(Begleiter.werte()["wach_kacheln"])
	# erst die nahen Rudel, dann die Modelle, die noch keiner gelesen hat, dann der Rest; ein begonnener zuerst
	var rang := func(b: Begleiter) -> int:
		if weit.call(b) <= nah_ab: return weit.call(b) - (100 if b.bau > 0 else 0)
		if b.bau > 1: return 99
		return (100 if b.kalt() else 200) + weit.call(b)
	offen.sort_custom(func(a: Begleiter, b: Begleiter) -> bool: return rang.call(a) < rang.call(b))
	var t0 := Time.get_ticks_msec()
	for b in offen:
		if not verdeckt:
			if b.kalt() and not steht: continue
			b.baue_stueck(false)
			return
		# unter der Blende nur, was sonst zu sehen wäre oder ruckelte: nahe Rudel ganz, von den fernen die nie gelesenen Modelle; je
		# Bild so viel, wie sie an Zeit zählt (Bildzeit.DECKEL_MS), dann steht sie kaum länger. Der Rest entsteht in kleinen Stücken
		if weit.call(b) <= nah_ab: b.baue_fertig()
		elif b.kalt(): b.baue_stueck(true)
		else:
			b.baue_stueck(false)
			return
		if Time.get_ticks_msec() - t0 >= Bildzeit.DECKEL_MS: return

# ---------------------------------------------------------------- wie spawnRoamer
func nacht() -> bool: return spiel.licht.ist_nacht()   # 539 Game.isNight

## die Tabelle, aus der jetzt gezogen wird (nachts eigene), nur Monster mit Kampfgruppe und Modell (Streuner.da)
func tabelle() -> Array:
	var t: Array = enc.get("nacht", []) if nacht() and enc.has("nacht") else enc.get("tabelle", [])
	return t.filter(func(e): return Streuner.da(String(e[0])))

func ziehe(t: Array) -> String:
	var summe := 0
	for e in t: summe += int(e[1])
	if summe <= 0: return ""
	var w := zufall.randi_range(0, summe - 1)
	for e in t:
		w -= int(e[1])
		if w < 0: return String(e[0])
	return String(t[-1][0])

func sicher(t: Vector2i) -> Dictionary:
	for z in schutz:
		if absi(t.x - int(z["x"])) + absi(t.y - int(z["y"])) <= int(z["radius"]): return z
	return {}

func _braucht_frei(art: String) -> bool:
	return bool(Brs.kennung(art).get("platz_frei_nachbarn", false))

func nachbarn_frei(p: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var n := p + Vector2i(dx, dy)
			if n.x < 0 or n.y < 0 or n.x >= karte.breite or n.y >= karte.hoehe or not karte.begehbar(n): return false
	return true

func _freie_orte(kacheln: Array, held: Vector2i, schon: Array, braucht: bool) -> Array[Vector2i]:
	var orte: Array[Vector2i] = []
	for y in karte.hoehe:
		for x in karte.breite:
			var p := Vector2i(x, y)
			if not karte.zeichen(p) in kacheln or not karte.begehbar(p) or not karte.ausgang(p).is_empty(): continue
			if absi(x - held.x) + absi(y - held.y) < 7: continue
			if schon.any(func(o): return absi(o["kachel"].x - x) + absi(o["kachel"].y - y) < 3): continue
			if not sicher(p).is_empty(): continue
			if braucht and not nachbarn_frei(p): continue
			orte.append(p)
	return orte

func neu(schon: Array) -> Dictionary:
	var t := tabelle()
	if t.is_empty(): return {}
	var held: Vector2i = spiel.held.kachel if spiel.held else Vector2i(-99, -99)
	var kacheln: Array = enc.get("kacheln", [])
	var art := ziehe(t)
	var braucht := _braucht_frei(art)
	var orte := _freie_orte(kacheln, held, schon, braucht)
	if orte.is_empty() and braucht:
		var ohne_breit := t.filter(func(e): return not _braucht_frei(String(e[0])))
		if ohne_breit.is_empty(): return {}
		art = ziehe(ohne_breit)
		orte = _freie_orte(kacheln, held, schon, false)
	if orte.is_empty(): return {}
	var p := orte[zufall.randi_range(0, orte.size() - 1)]
	var blicke := [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]
	return {"art": art, "kachel": p, "heim": p, "blick": blicke[zufall.randi_range(0, 3)], "nr": zufall.randi_range(1, 4)}

# ---------------------------------------------------------------- wie updateRoamers
func frei(p: Vector2i, ohne: Streuner = null) -> bool:
	if not karte.begehbar(p) or not karte.ausgang(p).is_empty(): return false
	var z := sicher(p)
	if not z.is_empty() and (z.has("text") or not zum_krach.has(ohne)): return false
	if ohne != null and not ohne.jagt and not ohne.heimweg and not ohne.flieht and not zum_krach.has(ohne) and _braucht_frei(ohne.art) and not nachbarn_frei(p): return false
	if p == spiel.held.kachel: return false
	for s in liste:
		if s == ohne: continue
		if s.kachel == p: return false
		if s.gang != null and s.gang.naechste(jetzt) == p: return false     # 744: im Gang ist die naechste Kachel belegt
	for l in spiel.leute.get_children():
		if l is Leute and l.kachel == p: return false
	return true

## [geduckt]: beim Schleichen für jeden Helden gleich; die Gewandtheit zählt nur aufrecht, sie steigt mit dem Schleichen und zählte sonst doppelt
func reichweite(geduckt := false) -> int:
	var hw: BrsHeld = spiel.held_werte()
	var r := int(BrsHeld.welt()["bemerken_felder"]) if geduckt else hw.bemerkt_aus()     # Perks.noticeRange (870.4: Gewandtheit)
	if spiel.im_dunkeln() and spiel.zustand.funke: r += Streuner.SPARK_NOTICE         # Light.noticeExtra
	if spiel.held.laeuft and spiel.held.geht(): r += Streuner.RUN_NOISE               # Stamina.RUN_NOISE
	return r

## Im Schein einer angezündeten Wandfackel fällt der Held weiter auf, geduckt wie aufrecht, auch wer Nachtsicht hat, auch im Rudel (Chef
## 29.12., 16:21). Bosse sehen ihn wie bisher
func _im_schein(s: Streuner) -> bool:
	return not Schleichen.wachsam(s.art) and Wandfackeln.im_schein(karte, spiel.held.position)

## So weit (Felder) sieht [s] den aufrechten Helden; im Schein aufgerundet, sonst merkte man ihn erst ab vier Feldern. Nie weiter, als
## er in der Jagd noch folgt: er gäbe sie sofort wieder auf
func sieht_weit(s: Streuner) -> int:
	var r := 2 if s.temper() == "LAUERER" else reichweite()
	return mini(ceili(r * float(Schleichen.werte()["schein"])), maxi(r, FOLGT)) if _im_schein(s) else r

const FOLGT := 7     # Kacheln: weiter weg gibt er die Jagd auf

## K1-157 (Chef 02.01., 17:54 und 19:25): Streuner -> {"ort", "ziele", "sucht", "ab"}; wen ein Krach geholt hat. Er läuft bis zur Truhe, auch am Heimkreis
## vorbei, und merkt unterwegs und dort wie jeder; sucht: 0 unterwegs, 1 steht und schaut, 2 geht eine Runde, 3 schaut noch einmal, 4 geht
## heim. ab: wo seine Jagd begann, von dort zählt ihre Grenze statt vom Heim. Durch einen Schutzort, an dem keiner den Helden abschirmt
## (an den Ausgängen), geht er hindurch: einer liegt in der einzigen Lücke zu forest_1, sonst käme dort nie einer hin. ziele: das Feld, von
## dem aus der Held sie aufbrach, oder das nächste dazu (deep_3 steht zwischen zwei Wegen, auf der anderen Seite käme er nie zu ihm), sonst jedes daneben
var zum_krach := {}
var _krach_netz: AStarGrid2D = null

## Lautes Geräusch an [ort] (Truhe mit Kraft aufgebrochen): der nächste Gegner, höchstens [radius] Felder Laufweg, kommt nachsehen; wer nie
## jagt, in Ruhe ist oder schon jagt, kommt nicht, Bosse nie. Steht der Held am Schutzort, keiner. Ergebnis: wer kommt (einer oder keiner)
func laerm(ort: Vector2i, radius: int) -> Array:
	if aus or beachten_nicht or jetzt < frieden_bis or radius < 0: return []
	if not sicher(spiel.held.kachel if spiel.held != null else ort).is_empty(): return []
	var ziele := _neben(ort)
	if spiel.held != null and maxi(absi(spiel.held.kachel.x - ort.x), absi(spiel.held.kachel.y - ort.y)) <= 1:     # auch schräg davor
		var seite := _weg(spiel.held.kachel, ziele)
		if not seite.is_empty(): ziele = [seite[-1]]
	var wer: Streuner = null
	var nah := radius + 1
	for s in liste:
		if s.temper() == "WANDERER" or Schleichen.wachsam(s.art) or s.jagt or s.flieht or jetzt < s.ruhig_bis: continue
		var w := _weg_zu(s, ziele, false)
		if w.is_empty() or w.size() - 1 >= nah: continue
		wer = s
		nah = w.size() - 1
	if wer == null: return []
	zum_krach[wer] = {"ort": ort, "ziele": ziele, "sucht": 0, "ab": wer.kachel}
	wer.heimweg = false
	wer.auf(jetzt)
	wer.blick = _richtung(ort - wer.kachel)
	wer.alarm_bis = jetzt + 800
	wer.naechst_ms = jetzt + 500
	_merke(wer)
	spiel.klang("effekt", ["alert", 0.8 * _gehoert(nah)])
	return [wer]

func _neben(p: Vector2i) -> Array[Vector2i]: return [p + Vector2i.DOWN, p + Vector2i.LEFT, p + Vector2i.RIGHT, p + Vector2i.UP]

## der kürzeste Weg von s auf eines der Felder [ziele], nie durch Ausgang, Leute oder ein bewachtes Feuer; [herum]: auch um die anderen Monster
## und den Helden. Leer: es gibt keinen
func _weg_zu(s: Streuner, ziele: Array[Vector2i], herum: bool) -> Array[Vector2i]:
	_krach_netz_da()
	var belegt: Array[Vector2i] = []
	for l in spiel.leute.get_children():
		if l is Leute and (herum or not l.kachel in ziele): belegt.append(l.kachel)     # steht einer auf dem Ziel, hält er davor
	if herum:
		belegt.append(spiel.held.kachel)
		for o in liste: belegt.append(o.kachel)
	belegt = belegt.filter(func(p: Vector2i) -> bool: return _krach_netz.is_in_boundsv(p) and p != s.kachel and not _krach_netz.is_point_solid(p))
	for p in belegt: _krach_netz.set_point_solid(p, true)
	var best := _weg(s.kachel, ziele)
	for p in belegt: _krach_netz.set_point_solid(p, false)
	return best

func _weg(von: Vector2i, ziele: Array[Vector2i]) -> Array[Vector2i]:
	_krach_netz_da()
	var best: Array[Vector2i] = []
	for z in ziele:
		if not _krach_netz.is_in_boundsv(z) or _krach_netz.is_point_solid(z): continue
		var w := _krach_netz.get_id_path(von, z)
		if not w.is_empty() and (best.is_empty() or w.size() < best.size()): best = w
	return best

func _krach_netz_da() -> void:
	if _krach_netz != null: return
	_krach_netz = AStarGrid2D.new()
	_krach_netz.region = Rect2i(0, 0, karte.breite, karte.hoehe)
	_krach_netz.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_krach_netz.update()
	for y in karte.hoehe:
		for x in karte.breite:
			var p := Vector2i(x, y)
			_krach_netz.set_point_solid(p, not karte.begehbar(p) or not karte.ausgang(p).is_empty() or sicher(p).has("text"))

## wen der Krach geholt hat, ein Stück weiter: hin, schauen, eine Runde um die Stelle, schauen, heim
func _geh_zum_krach(s: Streuner) -> void:
	var k: Dictionary = zum_krach[s]
	var ort: Vector2i = k["ort"]
	var w: Array[Vector2i] = []
	if k["sucht"] == 0:
		w = _weg_zu(s, k["ziele"], true)
		if w.is_empty(): w = _weg_zu(s, k["ziele"], false)     # zugestellt: so weit es geht, dort wartet er auf Platz
		var fehlt := w.size() - 1
		w = Gang.bis_belegt(w, _frei_fuer(s), w.size())
		if w.size() < 2:
			if fehlt < 0 or fehlt > 2: s.naechst_ms = jetzt + 250
			else:     # er ist da, oder vor der Truhe steht schon jemand
				k["sucht"] = 1
				_schau_am_krach(s, ort)
	elif k["sucht"] == 1:
		k["sucht"] = 2
		w = Gang.streife(s.kachel, s.gedreht, ort, 3, _frei_fuer(s), zufall)
	elif k["sucht"] == 2:
		k["sucht"] = 3
		_schau_am_krach(s, ort)
	else:
		_krach_vorbei(s)
	if w.size() < 2: return
	s.geh_gang(w, jetzt, _ms_kachel(w, _jagd_ms(s) if k["sucht"] == 0 else 420))
	s.naechst_ms = jetzt + 250

func _schau_am_krach(s: Streuner, ort: Vector2i) -> void:
	s.blick = _richtung(ort - s.kachel)
	s.naechst_ms = jetzt + int(BrsHeld.welt()["verfolgen"]["aufgeben_ms"])

func _krach_vorbei(s: Streuner) -> void:
	if not zum_krach.has(s): return
	zum_krach[s]["sucht"] = 4
	s.heimweg = true

## Ein Geholter kommt an Wänden vorbei, hinter denen der Held nah und doch weit zu laufen ist: er gäbe die Jagd gleich wieder auf und
## käme nie an. Darum jagt er nur, wen er in FOLGT Feldern Laufweg erreicht
func _erreicht(s: Streuner, h: Vector2i) -> bool:
	var w := _weg_zu(s, _neben(h), true)
	return not w.is_empty() and w.size() - 1 <= FOLGT

## Jagd eines Geholten: er kommt von weit her, oft stehen Wände dazwischen, darum auf dem Weg statt in Luftlinie. false: kein Weg
func _jagt_auf_weg(s: Streuner, h: Vector2i) -> bool:
	var w := _weg_zu(s, _neben(h), true)
	if w.size() < 2: return false
	var v := w[1] - s.kachel
	for d: Vector2i in [Vector2i(v.x, 0), Vector2i(0, v.y)]:
		if d == Vector2i.ZERO or not _geh(s, d, _jagd_ms(s)): continue
		s.naechst_ms = s.bewegt_ms + s.schritt_ms + 40
		return true
	return false

## der Held ist den Monstern dieser Karte weit überlegen: sie meiden ihn
func _stark() -> bool: return spiel.held_werte().stufe >= int(karte.daten.get("stufe", 1)) + 5

func schritt(dt: float) -> void:
	jetzt += int(dt * 1000.0)
	uhr = jetzt
	if spiel.held == null: return
	var h: Vector2i = spiel.held.kachel
	var stark := _stark()
	var am_schutz := sicher(h)
	var hp: Vector3 = spiel.held.position
	# Am bewachten Feuer beginnt ein jagendes Tier keinen Kampf, auch nicht, wenn der Held hineinläuft; der Aktionsknopf bleibt sein
	# bewusster Angriff (spiel.gd _aktion, greife_an)
	var getroffen := _gefolge(dt, hp)
	var bewacht := am_schutz.has("text")     # dort schirmt ihn jemand ab (Garrick, Morwen): wer ihn jagt, kommt nur bis an den Rand
	if getroffen != null and not aus and not (bewacht and getroffen.jagt):     # der Held läuft in einen Begleiter: er läuft in das Rudel
		greife_an(getroffen)
		return
	for s in liste.duplicate():
		if s.gang != null or not s.jagt and not s.flieht: _zuegle(s, dt)
		if jetzt < s.schaut_bis: _sieht_nach(s, hp)
		s.zeichne(jetzt, dt, hp)     # 1007: hp fuer den Ruhelaut
		var ahnt := _horche(s, dt, hp, am_schutz.is_empty())     # Schleichen: true, solange er den Helden nicht bemerkt hat
		var geholt := zum_krach.has(s)
		if geholt and not s.jagt and s.verdacht < 1.0 and jetzt < s.alarm_bis: s.ausruf.modulate = Stil.TEXT     # weißes „!“: er ahnt etwas, entdeckt hat er noch keinen
		# Held laeuft in ein Monster (Game.move: roamerAt): er greift an, von hinten zuerst; ein Lauerer in seinem Versteck auch
		if s.position.distance_to(hp) < 0.8 and not (bewacht and s.jagt) and (s.gang != null or jetzt >= s.bewegt_ms + s.schritt_ms / 2):
			_los(s, eroeffnung(s))
			return
		# 744: im Gang die Kachel nachziehen; bemerkt ein Jaeger den Helden (oder meidet ihn), endet der Gang weich auf der naechsten Kachel
		if s.gang != null:
			s.gang_takt(jetzt, _frei_fuer(s))
			if s.gang != null:
				if jetzt >= s.naechst_ms and not s.heimweg:
					s.naechst_ms = jetzt + 250
					var dg := absi(s.kachel.x - h.x) + absi(s.kachel.y - h.y)
					var rg: bool = aus or beachten_nicht or jetzt < s.ruhig_bis or jetzt < frieden_bis
					var sg: bool = am_schutz.is_empty() and dg <= sieht_weit(s) and not ahnt and (not geholt or _erreicht(s, h))
					if not rg and ((stark and not ahnt and dg <= 4 and am_schutz.is_empty()) or (not stark and (s.temper() == "JAEGER" or geholt) and sg)):
						s.brich_ab(jetzt)
				if geholt: _merke(s)     # geht der Held jetzt fort, steht er später dort, wo er war
				continue
			s.naechst_ms = maxi(s.naechst_ms, jetzt)
		if jetzt < s.naechst_ms: continue
		var dist := absi(s.kachel.x - h.x) + absi(s.kachel.y - h.y)
		var mitte: Vector2i = zum_krach[s]["ab"] if geholt and not s.heimweg else s.heim
		var vom_heim := absi(s.kachel.x - mitte.x) + absi(s.kachel.y - mitte.y)
		var ruhig: bool = aus or beachten_nicht or jetzt < s.ruhig_bis or jetzt < frieden_bis
		s.flieht = false
		var angst := stark and not ahnt                                                   # schwache Monster meiden einen viel staerkeren Helden
		var sieht: bool = am_schutz.is_empty() and dist <= sieht_weit(s) and not ahnt and (not geholt or s.jagt or _erreicht(s, h))
		if not ruhig and angst and dist <= 4 and am_schutz.is_empty():
			s.jagt = false
			_krach_vorbei(s)
			s.flieht = true
			s.auf(jetzt)
			_auf(s, h, true, 360)
		elif s.jagt:
			if not bewacht: s.folgt_bis = 0
			elif not ruhig and _ans_feuer(s, am_schutz, h): continue
			if not am_schutz.is_empty() or ruhig or dist > FOLGT or vom_heim > 9:
				s.jagt = false
				if not geholt: s.heimweg = true
				elif zum_krach[s]["sucht"] > 0: _krach_vorbei(s)     # sonst erst noch bis zur Truhe
				s.folgt_bis = 0
				if not am_schutz.is_empty() and dist <= FOLGT:
					if bewacht: gemeldet.emit(Sprache.t(am_schutz["text"]))
					abgewehrt.emit(am_schutz, s.position)
					_gib_auf(s, int(BrsHeld.welt()["verfolgen"]["am_feuer_ms"]), hp, dist)     # haelt kurz inne, waehrend die Fackel aus dem Feuer kommt, dann weicht es
				elif ruhig: s.naechst_ms = jetzt + 600
				else: _gib_auf(s, int(BrsHeld.welt()["verfolgen"]["aufgeben_ms"]), hp, dist)
			elif dist == 1:
				# daneben: Angriff; von hinten ist es ein Ueberfall
				var hb := _held_blick()
				var hinten: bool = s.kachel - h == -hb
				s.blick = h - s.kachel
				_los(s, "AMBUSHED" if hinten else "NORMAL")
				return
			elif not geholt or not _jagt_auf_weg(s, h):
				_auf(s, h, false, _jagd_ms(s))
		elif not ruhig and not angst and s.temper() != "WANDERER" and sieht and not s.heimweg:
			s.jagt = true
			if geholt: zum_krach[s]["ab"] = s.kachel
			s.ertappt = spiel.held.schleicht and not Schleichen.wachsam(s.art)
			if s.ertappt: bemerkt.emit(s)
			s.auf(jetzt)
			s.blick = _richtung(h - s.kachel)     # 560: bemerkt den Helden und wendet sich ihm zu, bevor es losgeht
			s.alarm_bis = jetzt + 800
			s.naechst_ms = jetzt + 500
			spiel.klang("effekt", ["alert", 0.8 * _gehoert(dist)])
		elif geholt and not s.heimweg:
			_geh_zum_krach(s)
		elif s.heimweg:
			if vom_heim <= 1:
				s.heimweg = false
				zum_krach.erase(s)
				_merke(s)
				s.naechst_ms = jetzt + 800
				s.verweilen_bis = jetzt + Gang.verweile_ms(zufall)     # 744: daheim erst verweilen
			else:
				# 744: heim als Bogen um Hindernisse (karte.weg, schraeg erlaubt), bis zur ersten belegten Kachel; sonst Schritt fuer Schritt
				var w := Gang.bis_belegt(_weg_zu(s, [s.heim], true) if geholt else karte.weg(s.kachel, s.heim), _frei_fuer(s), 6)
				if w.size() >= 2:
					s.geh_gang(w, jetzt, _ms_kachel(w, 420))
					s.naechst_ms = jetzt + 250
				else:
					_auf(s, s.heim, false, 420)
					s.naechst_ms = jetzt + 520
		elif s.temper() == "LAUERER":
			if dist <= 4 and not ahnt: s.blick = _richtung(h - s.kachel)        # 9i.2: bleibt, dreht sich zum Helden
			s.naechst_ms = jetzt + 1000
		else:
			_streife(s)
		_merke(s)

func _jagd_ms(s: Streuner) -> int: return 560 if s.art == "zombie" else 380

## Die Jagd ist vorbei, und der Spieler sieht es (Chef 29.12.): es bleibt stehen, sieht dem Helden mit seinem Rudel nach und gibt Laut
func _gib_auf(s: Streuner, ms: int, hp: Vector3, dist: int) -> void:
	s.naechst_ms = jetzt + ms
	s.schaut_bis = s.naechst_ms
	_sieht_nach(s, hp)
	spiel.klang("ruhelaut", [s.art, float(BrsHeld.welt()["verfolgen"]["laut_pegel"]) * _gehoert(dist)])

func _sieht_nach(s: Streuner, hp: Vector3) -> void:
	var zu := hp - s.position
	s.blick = Gang.RICHTUNGEN[Gang.richtung_nr(atan2(zu.x, zu.z))]
	var bis := s.schaut_bis + int(PI / 2.0 / Streuner.DREH * 1000.0)     # der Anführer wendet zuerst, dann gehen sie mit
	for b in s.gefolge:
		var z := hp - b.position
		b.blick = Gang.RICHTUNGEN[Gang.richtung_nr(atan2(z.x, z.z))]
		b.ruhe_ms = bis     # bis dahin keine Ruhebewegung, kein anderer Blick
		b.denk_ms = bis     # und er hält an: seinen Platz hinter dem Anführer sucht er erst danach wieder
		b.unterwegs = false
		b.soll = 0.0
		b.los_ms = 0
		b.ruhig = false
		b.sitzt = false

## Der Held steht im Schutzkreis z: ein Schritt weiter an dessen Rand. false: es ist da, kommt nicht hin, oder die Zeit ist um
func _ans_feuer(s: Streuner, z: Dictionary, h: Vector2i) -> bool:
	if s.folgt_bis == 0:
		s.folgt_bis = jetzt + int(BrsHeld.welt()["verfolgen"]["ans_feuer_ms"])
		s.folgt_weg = _weg_ans_feuer(s, z, h)
	if jetzt >= s.folgt_bis or s.folgt_weg.is_empty(): return false
	if not frei(s.folgt_weg[0], s):     # da steht jetzt jemand: außen herum
		s.folgt_weg = _weg_ans_feuer(s, z, h)
		if s.folgt_weg.is_empty(): return false
	_geh(s, s.folgt_weg.pop_front() - s.kachel, _jagd_ms(s))
	s.naechst_ms = s.bewegt_ms + s.schritt_ms + 40
	return true

## der kürzeste freie Weg vor den Kreis, dort möglichst nah am Helden; ohne die Kachel, auf der es steht. Leer: es ist da oder
## kommt nicht hin
func _weg_ans_feuer(s: Streuner, z: Dictionary, h: Vector2i) -> Array[Vector2i]:
	var woher := {s.kachel: s.kachel}
	var reihe: Array[Vector2i] = [s.kachel]
	var schritte := {s.kachel: 0}
	var ziel := s.kachel
	var best := 1 << 30
	var hoechstens := int(BrsHeld.welt()["verfolgen"]["ans_feuer_ms"]) / int(_jagd_ms(s) * Streuner.PACE)
	var rand_ := int(z["radius"]) + int(BrsHeld.welt()["verfolgen"]["rand_felder"])     # nicht Nase an Nase mit dem Helden am Rand
	if absi(s.kachel.x - int(z["x"])) + absi(s.kachel.y - int(z["y"])) <= rand_: return []
	while not reihe.is_empty():
		var p: Vector2i = reihe.pop_front()
		var n: int = schritte[p]
		if n >= mini(best, hoechstens): break
		if absi(p.x - int(z["x"])) + absi(p.y - int(z["y"])) == rand_:
			var wert := n + absi(p.x - h.x) + absi(p.y - h.y)
			if wert < best: best = wert; ziel = p
		for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
			if schritte.has(p + d) or not frei(p + d, s): continue
			schritte[p + d] = n + 1
			woher[p + d] = p
			reihe.append(p + d)
	var w: Array[Vector2i] = []
	while ziel != s.kachel:
		w.push_front(ziel)
		ziel = woher[ziel]
	return w

## Schleichen (schleichen.gd): sieht s oder einer seiner Begleiter den geduckten Helden, bleibt es stehen, wendet sich hin, und das Herz
## schlaegt; nach und nach wird daraus Gewissheit. true: er schleicht und ist (noch) nicht bemerkt; Bosse sind wachsam. Wer nicht jagt
## (Wanderer, oder der Held ist ihm zu stark), horcht nur bis zur Gewissheit; bis er ihn vergessen hat, tut er, was er sonst täte
func _horche(s: Streuner, dt: float, hp: Vector3, frei_: bool) -> bool:
	var sah := s.stutzt
	s.stutzt = false
	var auf_: bool = not spiel.held.schleicht
	if s.jagt: s.verdacht = 0.0
	if s.verdacht <= 0.0: s.weiss_es = false
	if s.jagt or Schleichen.wachsam(s.art) or (auf_ and s.verdacht <= 0.0):
		s.zeige_verdacht(jetzt)
		return false
	var hw: BrsHeld = spiel.held_werte()
	var fert := Schleichen.koennen(hw)
	var schein := _im_schein(s)
	var weit := float(Schleichen.werte()["lauerer_felder"]) if s.temper() == "LAUERER" else float(reichweite())
	if schein: weit = float(sieht_weit(s))
	var grad := 180.0
	var augen: Array = [s]
	augen.append_array(s.gefolge.filter(func(b): return b.wach and b.visible and not b.nachhall))     # Rudel auf der Karte
	if auf_:
		# aufrecht bleibt der Verdacht, solange ihn einer sieht (so weit wie ohne Schleichen), sonst vergeht er so langsam wie geduckt:
		# Aus- und Einschalten beruhigt niemanden
		if not frei_ or not augen.any(func(a): return _felder(a.position, hp) <= weit):
			s.verdacht = Schleichen.verdacht(s.verdacht, dt * 1000.0, false, grad, fert)
		s.zeige_verdacht(jetzt)
		return false
	var aufrecht := weit     # geduckt sieht ihn keiner weiter als aufrecht
	if s.temper() != "LAUERER": weit = float(reichweite(true))
	elif schein: weit = float(Schleichen.werte()["lauerer_felder"])
	if schein: weit *= float(Schleichen.werte()["schein"])
	weit *= s.aufmerksam * Schleichen.koerper(hw.volk, String(spiel.zustand.aussehen.get("statur", "normal"))) * Schleichen.licht(s.art, spiel.im_dunkeln(), schein or spiel.zustand.funke or Menue.fackel(hw))
	# rot heißt entdeckt, er jagt (Chef 29.12.): nur, wo er auch den aufrechten jagte, dieselbe Entfernung in Feldern vom Anführer aus
	# (schritt: „sieht“)
	var ab: Vector2i = spiel.held.kachel - s.kachel
	if frei_ and absi(ab.x) + absi(ab.y) <= aufrecht and not (aus or beachten_nicht or jetzt < s.ruhig_bis or jetzt < frieden_bis or s.heimweg):
		for a in augen:
			var g := Schleichen.winkel(a.position, a.gedreht, hp)
			if _felder(a.position, hp) <= minf(aufrecht, Schleichen.reichweite(weit, g, fert, spiel.held.geht())) and not Schleichen.verdeckt(karte, a.position, hp):
				s.stutzt = true
				grad = minf(grad, g)
	s.verdacht = Schleichen.verdacht(s.verdacht, dt * 1000.0, s.stutzt, grad, fert)
	if s.verdacht >= 1.0 and (s.temper() == "WANDERER" or _stark()): s.weiss_es = true
	if s.weiss_es: s.stutzt = false
	if s.stutzt:
		if not sah:
			s.auf(jetzt)     # ein Gang endet weich auf der naechsten Kachel
			s.plan.clear()
		s.blick = _richtung(spiel.held.kachel - s.kachel)
		if s.verdacht < 1.0: s.naechst_ms = maxi(s.naechst_ms, jetzt + int(Schleichen.werte()["horchen_ms"]))
		if jetzt >= s.herz_ab:
			s.herz_ab = jetzt + int(Schleichen.werte()["herzschlag_ms"])
			spiel.klang("effekt", ["heartbeat", float(Schleichen.werte()["herzschlag_pegel"])])
	s.zeige_verdacht(jetzt)
	return s.verdacht < 1.0 and not s.weiss_es

## Abstand in Feldern, Luftlinie
func _felder(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length() / Karte.TS

## wie der Kampf beginnt, wenn der Held angreift: von hinten (gleicher Blick) oder gegen einen Lauerer im Versteck er zuerst; ebenso,
## wenn er schleicht und nicht bemerkt ist
func eroeffnung(s: Streuner) -> String:
	if spiel.held.schleicht and Schleichen.wachsam(s.art): return "NORMAL"
	if erschlichen(s) or s.blick == _held_blick() or (s.temper() == "LAUERER" and not s.jagt and not zum_krach.has(s)): return "HERO_FIRST"
	return "NORMAL"

## K1-158: warum der Kampf so beginnt (Schlüssel von mars.gd EROEFFNUNG); "" nichts zu sagen, den Hinterhalt kennt der Kampf selbst
func eroeffnung_grund(s: Streuner, art: String) -> String:
	if s == null: return ""
	if art == "HERO_FIRST":
		if erschlichen(s): return "ANGESCHLICHEN"
		return "VON_HINTEN" if s.blick == _held_blick() else "LAUERER"
	if art == "NORMAL" and (s.ertappt if s.jagt else spiel.held.schleicht and not Schleichen.wachsam(s.art)): return "BEMERKT"
	return ""

func erschlichen(s: Streuner) -> bool:
	return s != null and spiel.held.schleicht and not s.jagt and s.verdacht < 1.0 and not s.weiss_es and not Schleichen.wachsam(s.art)

## Ein Gang wird langsamer oder hält inne, bevor er in einen Begleiter liefe, der nicht mehr ausweichen kann, und wenn eigene weit
## zurück sind (höchstens warte_auf_ms je Gang); im Stehen gilt es für die Wende. Nur im Streifen und auf dem Heimweg, nie in der Jagd
func _zuegle(s: Streuner, dt: float) -> void:
	var w := Begleiter.werte()
	var k := Begleiter.leib(s.art)
	var l := INF
	var gleich := INF
	var ms := int(dt * 1000.0)
	var jetzt_da := s.lage_in(jetzt, 0)
	var stufen := [s.lage_in(jetzt, ceili(ms * float(w["zuegle_kriechen"]))), s.lage_in(jetzt, int(w["zuegle_ms"]))]
	var d0 := Begleiter.achse(s.gedreht)
	for o in _leiber:
		if not o.wer is Begleiter or not o.wer.wach or o.mitte.distance_to(jetzt_da[0]) > float(w["blickweite"]) + float(k["vorn"]): continue
		var b: Begleiter = o.wer
		var ist := b.luft_zu(b.ort, b.gedreht, jetzt_da[0] - d0 * float(k["hinten"]), jetzt_da[0] + d0 * float(k["vorn"]), float(k["breit"]))
		for i in 2:
			var d := Begleiter.achse(stufen[i][1])
			var a := b.luft_zu(b.ort, b.gedreht, stufen[i][0] - d * float(k["hinten"]), stufen[i][0] + d * float(k["vorn"]), float(k["breit"]))
			if a >= ist: continue     # er entfernt sich
			if i == 0: gleich = minf(gleich, a)
			else: l = minf(l, a)
	# langsam weiter, bis sie zur Seite rücken (_schiebe ab „luft“); ganz halten nur unmittelbar vor der Berührung
	var soll := clampf(l / float(w["luft"]), float(w["zuegle_kriechen"]), 1.0)
	if s.gang != null and s.gewartet_ms < int(w["warte_auf_ms"]):
		for b in s.gefolge:
			if b.wach: soll = minf(soll, 1.0 - clampf(inverse_lerp(float(w["zuegle_weit"][0]), float(w["zuegle_weit"][1]), b.position.distance_to(s.position)), 0.0, 1.0))
	s.fluss = move_toward(s.fluss, soll, float(w["zuegle_tempo"]) * dt)
	# geprüft mit dem Schritt, den er dabei wirklich macht: mit dem vollen hielt er schon, bevor der andere ihn spürte und wegrückte
	s.stoss_ms = s.stoss_ms + ms if gleich < float(w["toleranz"]) else 0
	if s.stoss_ms > 0: s.fluss = 0.0
	if s.gang == null: return
	# er hält schon so lange, und keiner kommt weg: er geht ein Stück zurück und dann woanders hin; steht hinter ihm der Held oder ein
	# anderer, wartet er weiter
	if s.stoss_ms >= int(w["warte_auf_ms"]) and s.gang.kacheln.size() >= 2 and frei(s.gang.dahinter(jetzt), s):
		s.stoss_ms = 0
		s.geh_zurueck(jetzt, _ms_kachel(s.gang.kacheln, 420) / float(w["zurueck_tempo"]))
		s.verweilen_bis = s.gang.ende_ms() + Gang.verweile_ms(zufall)
		s.plan_kehrt = true
		return
	var halt := roundi(ms * (1.0 - s.fluss))
	s.gang.start_ms += halt
	s.verweilen_bis += halt
	s.geste_ab += halt
	s.gewartet_ms += halt

func _gehoert(dist: int) -> float: return clampf(1.0 - (dist - 2) / 10.0, 0.15, 1.0)   # wie Ambience.heardAt, grob

func _held_blick() -> Vector2i:
	var r: float = spiel.held.rotation.y
	return Vector2i(roundi(sin(r)), roundi(cos(r)))

func _richtung(d: Vector2i) -> Vector2i:
	if d == Vector2i.ZERO: return Vector2i(0, 1)
	return Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))

## 744 A (Chef 09.11., 11:18): statt alle 0,9–2,5 s ein Schritt oder eine Drehung auf der Stelle (Game.kt wander): ein Gang von 2–5
## Kacheln als Bogen um den Heimplatz (Radius 3 wie alt), danach verweilen (meist 3–12 s) mit Ruhebewegungen der Art (streuner.gd)
func _streife(s: Streuner) -> void:
	s.jagt = false
	s.naechst_ms = jetzt + 300
	if s.gang != null: return
	if jetzt < s.verweilen_bis:
		# Rudel: der nächste Gang steht schon kurz vorher fest, damit Begleiter ihm rechtzeitig Platz machen; los geht es wie ohne sie
		if s.plan.is_empty() and not s.sitzt and jetzt >= s.verweilen_bis - int(Begleiter.werte()["vorlauf_ms"]):
			var v := Gang.streife(s.kachel, s.gedreht, s.heim, 3, _frei_fuer(s), zufall)
			if v.size() >= 2: _im_weg(s, v, true)
		if s.plan.is_empty(): s.verweile(jetzt, zufall)
		return
	# ein Rudel bricht erst auf, wenn alle da sind (nicht länger als warte_auf_ms)
	if jetzt < s.verweilen_bis + int(Begleiter.werte()["warte_auf_ms"]) and s.gefolge.any(func(b: Begleiter) -> bool:
			return b.wach and b.position.distance_to(s.position) > float(Begleiter.werte()["warte_auf_ab"])):
		s.plan.clear()
		s.verweile(jetzt, zufall)
		return
	var w: Array[Vector2i] = s.plan.duplicate()
	if w.is_empty():
		w = Gang.streife(s.kachel, s.gedreht + (PI if s.plan_kehrt else 0.0), s.heim, 3, _frei_fuer(s), zufall)
		if not s.gefolge.is_empty() and w.size() >= 2 and _im_weg(s, w): return     # ein Rudel wartet, bis die eigenen aus dem Weg sind
	elif not s.gefolge.is_empty():     # Einzelgänger gehen immer los, wie ohne Rudel in der Nähe
		if jetzt < s.plan_ab: return
		if _im_weg(s, w):     # sie sind noch nicht aus dem Weg: er bleibt eine Weile dabei (ein neuer Weg alle 0,7 s schickte sie hin und her)
			if jetzt >= s.plan_seit + int(Begleiter.werte()["plan_geduld_ms"]):     # es ging nicht: gleich sucht er sich einen anderen, in der Gegenrichtung
				s.plan.clear()
				s.plan_kehrt = not s.plan_kehrt
			else: s.plan_ab = jetzt
			return
	s.plan.clear()
	s.plan_kehrt = false
	w = Gang.bis_belegt(w, _frei_fuer(s), w.size())
	if w.size() >= 2:
		s.geh_gang(w, jetzt, _ms_kachel(w, 420))
		s.verweilen_bis = s.gang.ende_ms() + Gang.verweile_ms(zufall)
		s.geste_ab = s.gang.ende_ms() + zufall.randi_range(800, 2500)
	else:
		s.verweilen_bis = jetzt + Gang.verweile_ms(zufall)

## frei fuer den Gang von s: die eigene Kachel zaehlt als frei (schraege Schritte an ihr vorbei)
func _frei_fuer(s: Streuner) -> Callable:
	return func(p: Vector2i) -> bool: return p == s.kachel or frei(p, s)

## Zeit je Kachel fuer einen Gang: Grundtempo wie ein Schritt (ms * PACE), im Mittel des Bodens (Terrain.stepFactor)
func _ms_kachel(w: Array[Vector2i], ms: int) -> float:
	var f := 0.0
	for i in range(1, w.size()): f += karte.schritt(w[i])
	return ms * Streuner.PACE * f / maxf(1.0, w.size() - 1.0)

## ein Schritt zu (oder weg von) ziel entlang der besseren Achse, sonst die andere (stepTowards)
func _auf(s: Streuner, ziel: Vector2i, weg: bool, ms: int) -> void:
	var dx := (ziel.x - s.kachel.x) * (-1 if weg else 1)
	var dy := (ziel.y - s.kachel.y) * (-1 if weg else 1)
	var hz := Vector2i(1 if dx > 0 else -1, 0)
	var vt := Vector2i(0, 1 if dy > 0 else -1)
	var folge: Array = [hz, vt] if absi(dx) >= absi(dy) else [vt, hz]
	folge = folge.filter(func(d): return (dx if d == hz else dy) != 0)
	var rest := [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]
	rest.shuffle()
	var ging := false
	for d in folge + rest:
		if _geh(s, d, ms): ging = true; break
	s.naechst_ms = (s.bewegt_ms + s.schritt_ms if ging else jetzt + int(ms * Streuner.PACE)) + 40     # 560: nach der Wende

func _geh(s: Streuner, d: Vector2i, ms: int) -> bool:
	var n := s.kachel + d
	if not frei(n, s): return false
	s.von = s.kachel
	s.kachel = n
	s.bewegt_ms = jetzt + s.wende_ms(d)     # 560: weite Wende erst auf der Stelle (Roamers.step)
	s.blick = d
	s.schritt_ms = int(ms * Streuner.PACE * karte.schritt(n))
	return true

# 541 Game.roamerAt: das Monster auf Kachel t oder null
func bei(t: Vector2i) -> Streuner:
	for s in liste:
		if s.kachel == t: return s
	for s in liste:
		for b in s.gefolge:
			if b.wach and b.visible and b.kachel == t: return s     # ein Begleiter steht für sein Rudel
	return null

# ---------------------------------------------------------------- Rudel auf der Karte (begleiter.gd, regeln/rudel.json)
## Monster der Geschichte mit Gefolge (Grimmzahn, leute.gd): ein unsichtbarer Stellvertreter führt seine Leibwache, er selbst bleibt,
## wie er ist (Gespräch, Kampf). Nicht in liste: er streift nicht, jagt nicht, greift nicht an
var gaeste: Array[Streuner] = []
var _gast_von := {}                       # Stellvertreter -> Leute

func _rudel() -> Array[Streuner]: return liste + gaeste

## spiel.gd sichtbar_neu: wer nach der Geschichte da ist, hat sein Gefolge bei sich; ist er fort, sind sie es auch
func gaeste_neu() -> void:
	for l in spiel.leute.get_children():
		if not l is Leute or not l.monster or l.is_queued_for_deletion(): continue
		var g: Streuner = _gast_von.find_key(l)
		if g != null and not l.da:
			gaeste.erase(g)
			_gast_von.erase(g)
			l.dreh_frage = Callable()
			_raeume(g)
		elif g == null and l.da and Begleiter.an():
			var art := String(l.daten["aussehen"]).trim_prefix("monster:")
			var zahl := Begleiter.gruppe(art).size() - 1
			if zahl <= 0: continue
			g = Streuner.new()
			g.art = art
			g.karte = karte
			g.kachel = l.kachel
			g.von = l.kachel
			g.heim = l.kachel
			g.begleiter = zahl
			g.position = l.position
			g.gedreht = l.rotation.y
			g.lauf_yaw = l.rotation.y
			g.blick = Gang.RICHTUNGEN[Gang.richtung_nr(g.gedreht)]
			gaeste.append(g)
			_gast_von[g] = l
			l.dreh_frage = _dreh_frei.bind(g)
			for i in zahl:
				var b := Begleiter.neu(g, i, self)
				b.wache_steht = true
				g.gefolge.append(b)
				add_child(b)
			if not _spaeter_bauen(): _baue_alle()

func _gast_lage(dt: float) -> void:
	for g in gaeste:
		var l: Leute = _gast_von[g]
		g.position = l.position
		if absf(angle_difference(g.gedreht, l.rotation.y)) > float(Begleiter.werte()["wache_dreht_ab"]): g.dreht_bis = jetzt + int(Begleiter.werte()["wache_ruhe_ms"])
		g.gedreht = l.rotation.y
		g.blick = Gang.RICHTUNGEN[Gang.richtung_nr(g.gedreht)]
		# leute.gd dreht ihn erst nach der Herde: Seine Leibwache weicht der Lage, die er in diesem Bild noch einnimmt (stehen). Sonst war
		# sie ein Bild zu spät, seine Nase schwenkt dabei 0,15 m (30.12., bis 0,03 m in ihm)
		var hin: Vector3 = spiel.held.position - l.position
		var soll := atan2(hin.x, hin.z) if l.zugewandt_bis == 0 and l.held_abstand() <= Leute.MONSTER_SIEHT else l.blick
		g.gleich_yaw = Leute.drehe(g.gedreht, soll, Streuner.DREH * l.dreh_frei * dt)
		if l.held_abstand() <= Leute.MONSTER_SIEHT: g.alarm_bis = jetzt + int(Begleiter.werte()["wach_takt_ms"])     # sie sehen mit ihm zum Helden

## Grimmzahn dreht langsamer oder wartet, solange ihm einer seiner Leibwache im Weg steht (seine Nase schwenkt sonst mit 4,6 m/s, so
## schnell geht keiner beiseite): 1 frei, 0 wartet. Durch ihn hindurch dreht er nie: Der Wolf geht heraus (begleiter.gd _geh_raus), so
## lange folgt Grimmzahn dem Helden mit dem Kopf. leute.gd stehen fragt erst beim Drehen selbst: Vorher ist der Held in diesem Bild noch
## nicht gegangen, und auch im Gespräch, wenn die Herde steht, gilt es. ist: sein Blick, yaw: nach dem nächsten Schritt
func _dreh_frei(ist: float, yaw: float, dt: float, g: Streuner) -> float:
	var w := Begleiter.werte()
	var k := Begleiter.leib(g.art)
	var m := Vector2(g.position.x, g.position.z)
	var frei := 1.0
	for b in g.gefolge:
		if not b.wach:
			b.im_weg_ms = 0
			continue
		var l: Array[float] = []
		for y: float in [ist, yaw]:
			var d := Begleiter.achse(y)
			l.append(b.luft_zu(b.ort, b.gedreht, m - d * float(k["hinten"]), m + d * float(k["vorn"]), float(k["breit"])))
		var f := clampf(l[1] / float(w["wache_brems"]), 0.0, 1.0) if l[1] < l[0] else 1.0
		if f < float(w["wache_dreh_langsam"]): f = 0.0
		b.im_weg_ms = b.im_weg_ms + int(dt * 1000.0) if f == 0.0 else 0
		frei = minf(frei, f)
	return frei

func _exit_tree() -> void:
	for g in gaeste: g.free()     # nie im Baum
	gaeste.clear()

## Gefolge und Stellvertreter fort
func _raeume(s: Streuner) -> void:
	zum_krach.erase(s)
	for b in s.gefolge:
		_leib_von.erase(b)
		b.queue_free()
	_leib_von.erase(s)
	for o in _rudel():
		for b in o.gefolge: b.nah.clear()
	s.queue_free()

var _zu := PackedByteArray()          # je Kachel: 1 kein Platz für Begleiter (Baum, Fels, Wasser, Ausgang, Schutzort)
var _netz := AStarGrid2D.new()
var _wach_ms := 0
var _tausch_ms := 0
var _leiber: Array[Begleiter.Leib] = []   # alle, denen ein Begleiter ausweicht; je Bild die Lage, die Vorausschau nur bei Bedarf
var _leib_von := {}                       # Knoten -> Leib

func _zu_neu() -> void:
	_zu.resize(karte.breite * karte.hoehe)
	_netz.region = Rect2i(0, 0, karte.breite, karte.hoehe)
	_netz.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_netz.update()
	for y in karte.hoehe:
		for x in karte.breite:
			var p := Vector2i(x, y)
			_zu[y * karte.breite + x] = 0 if karte.begehbar(p) and karte.ausgang(p).is_empty() and sicher(p).is_empty() else 1
			_netz.set_point_solid(p, _zu[y * karte.breite + x] == 1)

## Abstand von q (m) zum Rand der nächsten gesperrten Kachel, höchstens eine Kachel; in einer gesperrten unter 0
func wandluft(q: Vector2) -> float:
	var tx := floori(q.x / Karte.TS)
	var ty := floori(q.y / Karte.TS)
	var l := Karte.TS
	for y in range(ty - 1, ty + 2):
		for x in range(tx - 1, tx + 2):
			if x >= 0 and y >= 0 and x < karte.breite and y < karte.hoehe and _zu[y * karte.breite + x] == 0: continue
			var dx := maxf(x * Karte.TS - q.x, q.x - (x + 1) * Karte.TS)
			var dy := maxf(y * Karte.TS - q.y, q.y - (y + 1) * Karte.TS)
			l = minf(l, maxf(dx, dy) if dx <= 0.0 and dy <= 0.0 else Vector2(maxf(dx, 0.0), maxf(dy, 0.0)).length())
	return l

func _leib(wer: Node3D) -> Begleiter.Leib:
	var o: Begleiter.Leib = _leib_von.get(wer)
	if o == null:
		o = Begleiter.Leib.new()
		o.wer = wer
		_leib_von[wer] = o
	_leiber.append(o)
	return o

func _leiber_neu(hp: Vector3) -> void:
	_leiber.clear()
	var w := Begleiter.werte()
	for s in _rudel():
		var k := Begleiter.leib(s.art)
		var o := _leib(s)
		o.breit = float(k["breit"])
		o.setze(Vector2(s.position.x, s.position.z), s.gleich_yaw if _gast_von.has(s) else s.gedreht, float(k["vorn"]), float(k["hinten"]))
		for b in s.gefolge:
			if b.wach: _leib_neu(b)
	# Held und Leute stehen für die Vorausschau; dem Helden geht ein Begleiter nie von selbst nahe (kein Kampf durch ihn), er weicht
	# ihm auch nicht aus, außer in der Ruhe nach einem Kampf
	var h := _leib(spiel.held)
	h.breit = float(w["held_breit"])
	h.extra = float(w["held_luft"])
	h.schiebt = jetzt < frieden_bis
	h.setze(Vector2(hp.x, hp.z), 0.0, 0.0, 0.0)
	for l in spiel.leute.get_children():
		if l is Leute and l.visible and not l in _gast_von.values():
			var o := _leib(l)
			o.breit = float(w["held_breit"])
			o.setze(Vector2(l.position.x, l.position.z), 0.0, 0.0, 0.0)

func _leib_neu(b: Begleiter) -> void:
	var o := _leib(b)
	o.breit = b.breit
	o.setze(b.ort, b.gedreht, b.vorn, b.hinten)

## wo der Leib in „voraus_ms“ sein wird (Enden je Stufe): der Anführer nach seinem Gang, ein Begleiter geradeaus, andere stehen
func spaeter(o: Begleiter.Leib) -> Array[PackedVector2Array]:
	if jetzt - o.stand_ms < int(Begleiter.werte()["voraus_alt_ms"]) and o.stand_ms >= 0: return o.spaeter
	o.stand_ms = jetzt
	o.spaeter.clear()
	for ms: float in Begleiter.werte()["voraus_ms"]:
		if o.wer is Begleiter:
			var b: Begleiter = o.wer
			var v := (b.richtung if b.weicht else Begleiter.achse(b.gedreht)) * b.tempo * ms / 1000.0
			o.spaeter.append(PackedVector2Array([o.a + v, o.b + v]))
		elif o.wer is Streuner:
			var s: Streuner = o.wer
			var k := Begleiter.leib(s.art)
			var l := s.lage_in(jetzt, int(ms))
			var d := Begleiter.achse(l[1])
			o.spaeter.append(PackedVector2Array([l[0] - d * float(k["hinten"]), l[0] + d * float(k["vorn"])]))
		else: o.spaeter.append(PackedVector2Array([o.a, o.b]))
	return o.spaeter

## die Leiber in der Nähe von b, ohne ihn selbst
func leiber_um(b: Begleiter) -> Array[Begleiter.Leib]:
	var r: Array[Begleiter.Leib] = []
	var weit := float(Begleiter.werte()["blickweite"]) + b.vorn
	for o in _leiber:
		if o.wer != b and b.ort.distance_to(o.mitte) - o.halb < weit: r.append(o)
	return r

## der Weg, den s noch vor sich hat: im Gang die Kacheln bis zum Ende, sonst der laufende Schritt; in der Jagd eine Kachel weiter
func _pfad(s: Streuner) -> void:
	s.pfad.clear()
	s.wendet = false
	var p := Vector2(s.position.x, s.position.z)
	if jetzt < s.dreht_bis:      # Grimmzahn folgt dem Helden mit dem Blick: seine Leibwache bleibt so lange aus dem ganzen Kreis, den er dabei streift
		s.pfad.append(p)
		s.pfad.append(p)
		s.wendet = true
		return
	if s.gang == null and not s.plan.is_empty():
		s.pfad.append(p)
		for i in range(1, s.plan.size()): s.pfad.append((Vector2(s.plan[i]) + Vector2(0.5, 0.5)) * Karte.TS)
	elif s.gang != null:
		s.pfad.append(p)
		for i in range(s.gang.index_bei(jetzt) + 1, s.gang.kacheln.size()): s.pfad.append((Vector2(s.gang.kacheln[i]) + Vector2(0.5, 0.5)) * Karte.TS)
		if s.pfad.size() == 1: s.pfad.append((Vector2(s.gang.kacheln[-1]) + Vector2(0.5, 0.5)) * Karte.TS)
	elif jetzt < s.bewegt_ms + s.schritt_ms and s.von != s.kachel:
		var z := (Vector2(s.kachel) + Vector2(0.5, 0.5)) * Karte.TS
		s.pfad.append(p)
		s.pfad.append(z + (Vector2(s.kachel - s.von) * Karte.TS if s.jagt or s.flieht else Vector2.ZERO))
	if s.pfad.size() > 1 and s.lauf_v.length() < 0.1:
		var d := s.pfad[1] - s.pfad[0]
		s.wendet = absf(angle_difference(s.gedreht, atan2(d.x, d.y))) > Streuner.DREH_FREI

## welche Rudel wach sind: in Sicht oder nahe, ganze Rudel, die nächsten zuerst, höchstens „hoechstens“ Begleiter
func _wecke() -> void:
	var w := Begleiter.werte()
	var h: Vector2i = spiel.held.kachel
	var rudel := _rudel().filter(func(s): return not s.gefolge.is_empty())
	var zu: bool = not _spaeter_bauen() or spiel.verdeckt()
	var weit := func(s: Streuner) -> int: return maxi(absi(s.kachel.x - h.x), absi(s.kachel.y - h.y))
	# wer zu sehen ist, bleibt; sonst nach der Entfernung
	var sieht := func(s: Streuner) -> bool: return s.gefolge.any(func(b): return b.wach and b.is_visible_in_tree())
	rudel.sort_custom(func(a, b): return (0 if sieht.call(a) else 1000) + weit.call(a) < (0 if sieht.call(b) else 1000) + weit.call(b))
	var frei_noch := int(w["hoechstens"])
	for s in rudel:
		var soll: bool = s.gefolge.size() <= frei_noch and (weit.call(s) <= int(w["wach_kacheln"]) or _gesehen(s) or sieht.call(s))
		if soll: frei_noch -= s.gefolge.size()
		for b in s.gefolge:
			# ein Nachzügler, dem lange der Weg versperrt ist, steht wieder bei den Seinen, wenn der Spieler weder ihn noch sie sieht
			if not b.wach or b.ort.distance_to(b._platz()) < float(w["weit_ab"]): b.fern_ab = jetzt
			elif jetzt - b.fern_ab > int(w["nachsetzen_ms"]) and not b.is_visible_in_tree() and not _im_blick(s): b.schlafe()
			if not soll: b.schlafe()
			elif not b.wach and s.gefolge.all(func(c: Begleiter) -> bool: return c.bau == Begleiter.FERTIG) and (zu or s.sofort or not _im_blick(s)):
				b.ort = Vector2(s.position.x, s.position.z)
				b.wache(jetzt)
				_leib_neu(b)

## Je Bild (spiel.gd): wer in Sicht ist, ist zu sehen. Ein eben Gesehener ist am Rand der Sicht nicht schlagartig weg (Bello 29.12.): er geht
## noch „sicht_halten_ms“ ins Dunkle weiter, blendet dort aus, und sein Rudel verschwindet zusammen. Wen der Spieler nicht gesehen hat, der bleibt verborgen
func zeige_sicht(n: Nebel, dt: float) -> void:
	var w: Dictionary = BrsHeld.welt()["verfolgen"]
	var blende := int(w["sicht_blende_ms"])
	var anteil := 1.0 if _spaeter_bauen() and spiel.verdeckt() else dt * 1000.0 / blende     # hinter der Ortsblende gleich ganz
	var halten := int(Begleiter.werte()["sicht_halten_ms"])
	for s in _rudel():
		var alle: Array = [s] + s.gefolge.filter(func(b: Begleiter) -> bool: return b.wach)
		var einer := false
		for f: Streuner in alle:
			if n.zeigt(f.kachel):
				f.erblickt = jetzt
				einer = true
			f.nachhall = jetzt >= f.erblickt + halten
		var mit := func(f: Streuner, bis: int) -> bool: return f.erblickt == jetzt or einer and jetzt < bis and jetzt < f.erblickt + int(w["sicht_rudel_ms"])
		if not _gast_von.has(s):     # Leute der Geschichte zeigt spiel.gd
			if mit.call(s, s.gesehen_bis): s.gesehen_bis = jetzt + halten
			s.visible = jetzt < s.gesehen_bis
			s.blende(jetzt >= s.gesehen_bis - blende, anteil)
		for b in s.gefolge:
			b.zeige(b.wach and mit.call(b, b.sicht_bis), jetzt)
			b.blende(jetzt >= b.sicht_bis - blende, anteil)

func _gesehen(s: Streuner) -> bool: return _gast_von[s].visible if _gast_von.has(s) else s.is_visible_in_tree()

## taucht das Gefolge von s jetzt auf, sähe es der Spieler
func _im_blick(s: Streuner) -> bool:
	if _gesehen(s): return true
	var n = spiel.get("nebel")
	return n != null and s.gefolge.any(func(b: Begleiter) -> bool:
		var p := b._platz()
		return n.zeigt(karte.pos_kachel(Vector3(p.x, 0.0, p.y))))

## alle wachen Begleiter ein Bild weiter; Ergebnis: der Anführer, in dessen Begleiter der Held gerade läuft, sonst null
func _gefolge(dt: float, hp: Vector3) -> Streuner:
	var rudel := _rudel()
	if not rudel.any(func(s): return not s.gefolge.is_empty()):
		_leiber.clear()     # das letzte Rudel ist fort, seine Leiber gibt es nicht mehr (_zuegle)
		return null
	var w := Begleiter.werte()
	_gast_lage(dt)
	for s in rudel:
		var p := Vector2(s.position.x, s.position.z)
		if s.spur.is_empty() or s.spur[-1].distance_to(p) >= float(w["spur_schritt"]):
			s.spur.append(p)
			if s.spur.size() > int(w["spur_lang"]): s.spur.pop_front()
		var l: Array = s.lage_in(jetzt, 100)
		s.lauf_v = (l[0] - p) / 0.1 * (s.fluss if s.gang != null else 1.0)     # hält er im Gang an, geht er nicht
		if s.lauf_v.length() > float(w["tempo_min"]): s.lauf_yaw = s.gedreht
		_pfad(s)
	if _zu.is_empty(): _zu_neu()
	_leiber_neu(hp)
	if jetzt >= _wach_ms:
		_wach_ms = jetzt + int(w["wach_takt_ms"])
		_wecke()
	var getroffen: Streuner = null
	var tausch := jetzt >= _tausch_ms
	if tausch: _tausch_ms = jetzt + int(w["wach_takt_ms"])
	var geht: bool = spiel.held.geht()
	var hv := Begleiter.achse(spiel.held.rotation.y)
	for s in rudel:
		if tausch and s.gefolge.size() == 2 and s.gefolge[0].wach: _seiten(s)
		for b in s.gefolge:
			if not b.wach: continue
			b.geh(jetzt, dt, hp)
			_leib_von[b].setze(b.ort, b.gedreht, b.vorn, b.hinten)
			var zu_b := b.ort - Vector2(hp.x, hp.z)
			if geht and jetzt >= frieden_bis and jetzt >= s.ruhig_bis and zu_b.length() < float(w["held_stoss"]) and zu_b.dot(hv) > 0.0 and not _gast_von.has(s): getroffen = s
	return getroffen

## steht ein Begleiter auf dem Weg w, den s gerade gehen will? Dann merkt er ihn vor (plan), sie machen Platz, und er geht
func _im_weg(s: Streuner, w: Array[Vector2i], merke := false) -> bool:
	var nahe: Array[Begleiter] = []
	for o in _rudel():
		for b in o.gefolge:
			if b.wach and b.position.distance_to(s.position) < Karte.TS * (w.size() + 2): nahe.append(b)
	if nahe.is_empty(): return false
	if s.plan.is_empty(): s.plan_seit = jetzt
	s.plan = w.duplicate()
	s.plan_ab = jetzt + int(Begleiter.werte()["vorlauf_ms"])
	_pfad(s)
	for b in nahe:
		if float(b.weg_vor(s, b.ort, b.gedreht)[0]) < float(Begleiter.werte()["luft_weg"]): return true
	if not merke: s.plan.clear()     # merke: der Gang beginnt erst gleich, er bleibt vorgemerkt
	return false

## Weg für einen Begleiter: nur über Kacheln, auf denen er stehen darf, möglichst um die herum, die gerade im Weg stehen
func weg_rudel(a: Vector2i, b: Vector2i, nah: Array[Begleiter.Leib]) -> Array[Vector2i]:
	if not _netz.is_in_boundsv(a) or not _netz.is_in_boundsv(b): return [] as Array[Vector2i]
	for o in nah:
		var t := Vector2i(floori(o.mitte.x / Karte.TS), floori(o.mitte.y / Karte.TS))
		if t != a and t != b and _netz.is_in_boundsv(t): _netz.set_point_weight_scale(t, 8.0)
	var r := _netz.get_id_path(a, b, true)
	for o in nah:
		var t := Vector2i(floori(o.mitte.x / Karte.TS), floori(o.mitte.y / Karte.TS))
		if _netz.is_in_boundsv(t): _netz.set_point_weight_scale(t, 1.0)
	return r

## kehrt der Anführer um, tauschen die zwei die Seiten, wenn beide so kürzer gehen (sonst liefen sie über Kreuz)
func _seiten(s: Streuner) -> void:
	var a := s.gefolge[0]
	var b := s.gefolge[1]
	var gerade := a.ort.distance_to(a._platz()) + b.ort.distance_to(b._platz())
	var na := a.platz_nr
	a.platz_nr = b.platz_nr
	b.platz_nr = na
	if a.ort.distance_to(a._platz()) + b.ort.distance_to(b._platz()) < gerade - float(Begleiter.werte()["seitenwechsel"]): return
	b.platz_nr = a.platz_nr
	a.platz_nr = na

# 541 Game.interact -> engage: mit dem Aktionsknopf angreifen; von hinten (gleicher Blick) oder ein Lauerer im Versteck: Held zuerst
func greife_an(s: Streuner) -> void:
	_los(s, eroeffnung(s))

func _merke(s: Streuner) -> void:
	var i := liste.find(s)
	if i < 0 or i >= bestand[karte.id].size(): return
	bestand[karte.id][i] = s.als_daten()
	if zum_krach.has(s): bestand[karte.id][i]["krach"] = zum_krach[s].duplicate()

func _los(s: Streuner, eroeffnung: String) -> void:
	if aus: return
	_merke(s)
	kampf.emit(s.art, eroeffnung, s)

## Game.endBattle: nach dem Sieg fort, kommt nach 60 Schritten wieder; nach der Flucht geht es heim und laesst den Helden 12 s
func nach_kampf(s: Streuner, ende: String) -> void:
	frieden_bis = jetzt + 2500
	schonzeit = 3
	if s == null or not is_instance_valid(s): return
	var i := liste.find(s)
	if ende == "WON":
		if i >= 0:
			liste.remove_at(i)
			bestand[karte.id].remove_at(i)
		if Wetter.jetzt: Wetter.jetzt.blut(s.global_position, s.get_instance_id())   # W4 (Quelle 10.12.): Blut, wo er fiel
		if not wiederkehr.has(karte.id): wiederkehr[karte.id] = []
		wiederkehr[karte.id].append(int(spiel.zustand.schritte) + Streuner.WIEDER_SCHRITTE)
		_raeume(s)
	else:
		s.jagt = false
		_krach_vorbei(s)
		s.heimweg = true
		s.ruhig_bis = jetzt + Streuner.FLED_CALM_MS
		s.gang = null     # 744: ein Gang vor dem Kampf geht nicht weiter
		s.plan.clear()
		s.von = s.kachel
		s.verweilen_bis = 0
		s.sitzt = false
		_merke(s)

# 555 wie alt Game.cheatBring (Testmenue „neben den Helden holen“): ein Monster der Art auf ein freies Feld neben dem Helden, friedlich
# fuer ms (Rudel: die Kampfgruppe kommt erst im Kampf dazu, wie auf der Karte); false, wenn kein Feld frei ist
func hole(art: String, ms := 120000) -> bool:
	var h: Vector2i = spiel.held.kachel
	for r in [1, 2, 3]:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r: continue
				var p := h + Vector2i(dx, dy)
				if not frei(p): continue
				var d := {"art": art, "kachel": p, "heim": p, "blick": h - p if absi(dx) + absi(dy) == 1 else Vector2i(0, 1), "nr": zufall.randi_range(1, 4),
					"ruhig_bis": jetzt + ms}
				bestand[karte.id].append(d)
				var s := _zeige(d)
				s.sofort = true
				for b in s.gefolge: b.baue_fertig()
				return true
	return false

# ---------------------------------------------------------------- nach jedem Feld (afterStep): wiederkommen, Ueberfall im hohen Gras
func betreten(t: Vector2i) -> void:
	var faellig: Array = wiederkehr.get(karte.id, [])
	var bereit := faellig.filter(func(x): return int(x) <= int(spiel.zustand.schritte))
	for x in bereit:
		faellig.erase(x)
		var d := neu(bestand[karte.id])
		if not d.is_empty():
			bestand[karte.id].append(d)
			_zeige(d)
	if schonzeit > 0:
		schonzeit -= 1
		return
	if aus or beachten_nicht or enc.is_empty() or not karte.zeichen(t) in enc.get("kacheln", []) or not sicher(t).is_empty(): return
	var weise: float = spiel.held_werte().hinterhalt_faktor()   # Perks.ambushFactor (870.4: Wahrnehmung)
	if zufall.randf() < float(enc.get("rate", 0.0)) * weise:
		var m := ziehe((enc.get("tabelle", []) as Array).filter(func(e): return Streuner.da(String(e[0]))))   # alt: immer die Tagestabelle
		if m != "": kampf.emit(m, "AMBUSHED", null)
