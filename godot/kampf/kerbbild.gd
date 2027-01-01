extends RefCounted
## 930.7 (DESIGN-GLUT.md 7, 8; Bauplan 10 Stufe 2): Bedienung und Kerbmarken des Kerbensystems am Kampfort, nur mit dem Schalter
## Mars.kerbe (sonst ruft kampf_ui.gd nichts hiervon).
## 1266 (1260 D, Chef 15.11., 10:07: die Punkte heißen Kerbe; DESIGN-GLUT.md 8): Bild wie am Kerbholz, kein Feuer. Für jeden der
## Gruppe drei leere Plätze im Fußring an einer feinen Goldlinie (dem Holz); jede Tat schlägt eine Kerbe: schwarzer Schnitt mit
## Goldrand (Tuschelinie, Gold als einziger Glanz), dazu ein trockener Schnitt in Holz. Vertiefen: die Kerbe wird tiefer, das Gold
## zieht zur Waffe, die kurz golden aufscheint. Haltung: die Kerbe bleibt offen mit ihrem Zeichen (Klinge Gegenschlag, Pfeilspitze
## Wachschuss, Schild Wehr). Antwort: der Goldrand blitzt im Augenblick des Schlags. Ungeschlagene Kerben
## verstreichen mit dem Zug (1265 Verstreichen / Lapse): der Platz verblasst und sinkt. Goldkerbe: ein goldener Punkt sinkt vom Kopf in den Fußring und wird die
## vierte, ganz goldene Kerbe. Gegner zeigen ihre Kerben erst mit Stufe 3 (Bild der Ansage, nach dem Gespräch).
## Bedienung: ein Tipp auf den Gegner = Weg und Tun, die übrigen Kerben nach dem Vorschlag (7.1); ein Tipp auf den Helden öffnet am
## Daumen drei Zeichen (Gegenschlag oder Wachschuss, Wehr, Vertiefen), der Vorschlag vorgewählt, je Tipp wandert eine Kerbe dorthin
## (7.2); solange es offen ist, stehen über den Figuren die Ziffern der Schlagfolge (7.3, kerbe.gd vorschau). Bestätigt wird mit dem
## Tipp auf den Gegner oder „Angriff“; „Haltung“ (statt „Abwehr“, 7.5) legt alle Kerben in die gewählte Haltung.
## Langes Drücken bleibt die Erklärung (536): der Tipp gilt erst beim Loslassen, und nur, wenn er kürzer war.

const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
const Figur = preload("res://kampf/figur.gd")
const Vorschau = preload("res://kampf/vorschau.gd")

const GOLD := Color("#B59A6A")                  # kampf_ui GOLD: Rand einer geschlagenen Kerbe
const ZEICHEN := Color("#D9BC82")               # kampf_ui BRIGHT: geplant, offen, Goldkerbe
const ZEICHEN_MATT := Color("#948A78")          # kampf_ui DIM
const RAND := Color(0.710, 0.604, 0.416, 0.67)  # kampf_ui RIM: das Holz, leere Plätze
const HELL := Color(1.0, 0.95, 0.82)            # Blitz der Antwort, frischer Schnitt
const SCHNITT := Color(0.035, 0.03, 0.025, 0.96)     # das Schwarz im Schnitt
const TUSCHE := Color(0, 0, 0, 0.85)            # Umrandung, damit es auf Gras und Stein steht
const VERBLASST := Color(0.36, 0.34, 0.31)      # verstreichend
const ZIFFER := Color("#E6DDCB")                # gebrochenes Weiß (DESIGN-AKTIONSPUNKTE.md „Bild“ 7)
const SPREIZ_GRAD := 17.0                       # Abstand der Kerben vor dem Fußring
const VOR_RING_M := 0.22                        # so weit vor dem Fußring (vorn steht das Dreieck der Ansage bis 0,5 m)
const BLITZ_MS := 380.0                         # Antwort: der Goldrand blitzt
const SCHNITT_MS := 220.0                       # frischer Schnitt: Rand hell, die Kerbe setzt sich
const SCHNITT_FOLGE_MS := 110.0                 # mehrere Kerben eines Zugs nacheinander geschlagen (tak, tak, tak)
const VERSTREICHT_MS := 900.0                       # ungeschlagene Kerben verstreichen
const ZIEHT_MS := 380.0                         # Vertiefen: das Gold zieht zur Waffe
const GLANZ_MS := 1200.0                        # danach scheint die Waffe golden auf
const SINKT_MS := 700.0                         # Goldkerbe: vom Kopf in den Fußring
const NACH := "tief"                            # Zeichen Vertiefen am Daumen
const ZURUECK := "zurueck"                      # Zeichen Zurückweichen am Daumen (Raum und Flucht R1, Chef 08.12., 10:20)
const PEGEL := {"kerbe": 0.7, "kerbe_tief": 0.75, "kerbe_antwort": 0.75, "kerbe_verstreichen": 0.5, "kerbe_gold": 0.7,
	"haltung_klinge": 0.7, "haltung_sehne": 0.7, "haltung_schild": 0.7}
const HALTUNG_KLANG := {"GEGENSCHLAG": "haltung_klinge", "WACHSCHUSS": "haltung_sehne", "WEHR": "haltung_schild"}

var ui
var vs: Variant     # (6) Vorschau bei jedem Tipp, Bestätigen, Draufsicht (vorschau.gd)
## Plan des Zugs im Daumenmenü: offen, vertieft, Haltung; gilt für den Zug [fuer] (Kennung und Runde)
var offen := false
var nach := 0
var zurueck := 0     # Raum und Flucht R1: Felder zurück vor dem Tun, erst die freien, dann je Feld eine Kerbe
var haltung := ""
var gewaehlt := false     # der Spieler hat am Daumen etwas geändert (sonst spielt der Vorschlag, 7.1)
var gemerkt := {}         # Kennung -> Haltung, die der Spieler zuletzt gewählt hat; gilt in jedem weiteren Zug (Chef 14.12., 16:51: „Auswahl merken“)
var fuer := ""
var _start := ["", false, null]     # Haltung, gewählt, gemerkte Wahl zu Beginn des Zugs (Abbrechen)
var symbol_rects := {}    # Zeichen -> Rect2 des Daumenmenüs in diesem Bild
var name_rects := {}      # Zeichen -> Rect2 seines Namens darunter
var zeichen_rects := {}   # Zeichen -> Rect2 des Zeichens in seinem Kreis
var zeichen_rahmen := Rect2()     # Rahmen um die Linien und Flächen des zuletzt gezeichneten Zeichens
var menue_frei := Rect2()        # das freie Bild für den Bogen: unter der Leiste der Züge, über dem Feld
var menue_huelle := Rect2()      # Rahmen um alle Kreise (mit ihrem Rand) und Namen des Bogens
var menue_seite := 1.0           # der Bogen steht rechts (1) oder links (−1) vom Helden
var menue_folge: Array[String] = []     # was der Bogen in diesem Bild der Reihe nach zeichnet („kreis:<Zeichen>“, „name:<Zeichen>“)
var blitze: Array = []    # [Kennung, Platz, Beginn]: Antwort
var verstreichen: Array = []   # [Kennung, Platz, Beginn, Zahl der Plätze]
var ziehen: Array = []    # [Kennung, Platz, Beginn]
var glanz: Array = []     # [Figur, Beginn, Stufe, Material]
var sinken: Array = []    # [Kennung, Beginn]: Goldkerbe
var schnitte := {}        # „Kennung:Platz“ -> [Beginn, tief, gespielt]: frisch geschlagen
var _stand := {}          # „Kennung:Platz“ -> geschlagen im letzten Bild (der erste Blick schlägt nichts)
var druck_t0 := 0
var druck_p := Vector2.INF
var ziffer_rects := []    # Kampf lesbar: Rect2 der Ziffern der Schlagfolge (langer Druck: [1267.tip.ziffern], Chef 09.12., 13:42)
var holz_rects := {}      # Kampf lesbar: Kennung -> Rect2 der Kerben am Fuß (langer Druck: [1267.tip.kerben])
## Kampf lesbar: Texte mit „entwurf“ (texte.json „kerben“) zeigt das Spiel erst nach dem Wort des Chefs; nur Bildläufe setzen das
static var zeige_entwurf := false


## Kampf lesbar (PROJEKTPLAN 2.3 (i), Chef 08.12., 15:04): Text [key] aus daten/texte.json „kerben“ (Quelle STORY-BRS-KAMPF.md),
## Platzhalter aus werte.json; leer, wenn er fehlt oder Entwurf ist
func text(key: String) -> String:
	Sprache.lade()
	var e: Variant = (Sprache.texte.get("kerben", {}) as Dictionary).get(key)
	if not e is Dictionary or (bool(e.get("entwurf", false)) and not zeige_entwurf):
		return ""
	return Menue.platzhalter(String(e.get(["de", "en"][clampi(int(ui.lang), 0, 1)], e.get("de", ""))))


func _init(kampf_ui) -> void:
	ui = kampf_ui
	vs = Vorschau.new(kampf_ui, self)


func _k():
	return ui.kampfort


func _m():
	return ui.kampfort.mars


func _jetzt() -> float:
	return float(ui.uhr.call())


## Wählt der Spieler gerade (kein Zug spielt, kein Ring, Hauptauswahl)? Dann der, der am Zug ist, sonst null
## [auch_ziel]: auch solange die Zielliste eines Zaubers, einer Kampfhandlung oder eines Wurfs offen ist
func waehlender(auch_ziel := false):
	var k: Variant = _k()
	var m: Variant = _m()
	if not m.kerbe or m.gk == null or k.busy or k.playing or m.outcome != "ONGOING" or k.ring_open or k.tor != "" \
			or (ui.pick != "main" and not (auch_ziel and ui.pick in ["skill_at", "throw_at"])):
		return null
	var f: Variant = m.current()
	if f == null or f.side != "PARTY" or not f.standing() or m.pilot_next():
		return null
	var key := "%s:%d" % [f.id, int(m.gk.runde)]
	if key != fuer:     # neuer Zug: der Vorschlag (7.1), Daumenmenü zu
		fuer = key
		offen = false
		gewaehlt = false
		nach = 0
		zurueck = 0
		haltung = m.gk.vorschlag_haltung(f)
		var wahl := String(gemerkt.get(f.id, ""))
		if wahl != "" and (wahl != Kerbe.WACHSCHUSS or m.gk.wacht_lohnt(f)):     # die Wahl bleibt, solange sie geht
			haltung = wahl
			gewaehlt = true
		_start = [haltung, gewaehlt, gemerkt.get(f.id)]     # Abbrechen stellt diesen Stand wieder her
		vs.leeren()     # (6) jede Figur plant in ihrem eigenen Zug (Chef 13.12., 22:06)
	return f


## Wachschuss ohne Wirkung ist grau und nicht wählbar (Chef 28.12.; 31.12., 12:02 „Wachschuss scheint anscheinend nichts zu bringen“): alle
## Gegner stehen schon nah. Geht der Held in diesem Zug von ihnen weg, rücken sie wieder vor, dann ist er wählbar
func gesperrt(f: Variant, art: String) -> bool:
	return art == Kerbe.WACHSCHUSS and zurueck == 0 and not (vs.steht() and vs.plan.has("hin")) and not _m().gk.wacht_lohnt(f)


## Der Plan, den ein Tipp auf [ziel_id] spielt (kerbe.gd held_zug); ohne Änderung am Daumen die Haltung nach dem Vorschlag (AUTO)
func plan(f, ziel_id: String, tun := Kerbe.WAFFE) -> Dictionary:
	var p := {"tun": tun, "ziel": ziel_id, "vertiefen": 0, "haltung": Kerbe.AUTO}
	if gewaehlt:
		p = {"tun": tun, "ziel": ziel_id, "vertiefen": nach, "haltung": haltung}
		if zurueck > 0:
			p["zurueck"] = zurueck
	if tun == Kerbe.WAFFE and pfeil_text(f) != "":     # K1-135: das Schild am Ziel nennt Pfeilart und Zahl
		p["name"] = pfeil_text(f)
	return p


## K1-135 (Chef 01.01.: „ich sehe auch nirgends, welche Pfeile ich überhaupt nutze“): Pfeilart [id] (sonst die eingelegte) und ihre
## Zahl, „Holzpfeil ×14“; die eine Stelle für Schild, Zeile und „Wechsel“. Leer, wenn die Waffe in der Hand keine gezählten Pfeile nutzt
func pfeil_text(f: Variant, id := "") -> String:
	var art: String = id if id != "" else f.pfeilart()
	return Pfeile.anzeige(art, ui.lang) + ui._anzahl(int(f.pfeile[art])) if art != "" else ""


## dazu die Zeile unten über den Lebensbalken: solange der Held wählt, schießt oder die Pfeilart wechselt (dann die neue)
func _pfeil_zeile(f: Variant) -> Array:
	var s := pfeil_text(f)
	if vs.steht():
		var o: Array = vs.plan.get("order", [])
		if not o.is_empty() and String(o[0]) == "arrow":
			s = pfeil_text(f, String(o[1]))
		elif not o.is_empty() or String(vs.plan.get("tun", "")) != Kerbe.WAFFE:
			s = ""
	return [[s, ZIFFER]] if s != "" else []


## „Haltung“ (7.5, statt „Abwehr“): kein Tun, alle Kerben in die gewählte Haltung (ohne Wahl: Wehr wie die alte Abwehr)
func plan_haltung(_f) -> Dictionary:
	var p := {"tun": Kerbe.WARTEN, "haltung": haltung if gewaehlt else Kerbe.WEHR}
	if gewaehlt and zurueck > 0:
		p["zurueck"] = zurueck
	return p


## Raum und Flucht R1: Kerben, die das Zurückweichen nimmt (Felder über die freien hinaus), und was danach fürs Vertiefen und die
## Haltung bleibt
## (6): aus der gemeinsamen Rechnung (kerbe.gd rechnung), nicht mehr hier nachgerechnet
func zurueck_kerben(f: Variant) -> int:
	if zurueck <= 0:
		return 0
	var r: Dictionary = _m().gk.rechnung(f, {"tun": Kerbe.WARTEN, "zurueck": zurueck})
	return int(r["loesen"]) + int(r["weg_kerben"])


## Fund Kampf lesbar (08.12., 12:21): aus nah kostet das Lösen vor dem Zurückweichen eine Kerbe (kerbe.gd _zurueckweichen), auch im Bild;
## (6) aus der gemeinsamen Rechnung
func _loesen_kerben(f: Variant) -> int:
	return int(_m().gk.rechnung(f, {"tun": Kerbe.WARTEN, "loesen": true})["loesen"])


func _rest(f: Variant) -> int:
	return maxi(0, int(_m().gk.rest_nach_tun(f)) - zurueck_kerben(f))


## Kerben, wie sie der Spieler beim Planen sieht: das erste ins Tun, dann vertieft, der Rest in der Haltung
func _plan_marken(f) -> Array:
	var out := []
	for mk in f.gl.get("marken", []):     # 1266: schon geschlagen (Trank aus der Tasche) bleibt vorn stehen
		if mk == Kerbe.M_GESCHLAGEN:
			out.append(Kerbe.M_GESCHLAGEN)
	if vs.steht():     # (6) die stehende Vorschau: Kerben nach der gemeinsamen Rechnung (kerbe.gd rechnung)
		var vor := out.size()
		for e: Array in vs.marken_plan(f):
			out.append(e[0])
		while out.size() - vor < int(f.gl.kerben):
			out.append(Kerbe.M_FREI)
		return out
	var n := int(f.gl.kerben)
	var zk := zurueck_kerben(f)
	var rest: int = _rest(f)
	var nl := mini(nach, rest)
	for i in n:
		if i < zk:
			out.append(Kerbe.M_GESCHLAGEN)
		elif i < n - rest:
			out.append(Kerbe.M_TUN)
		elif i < n - rest + nl:
			out.append(Kerbe.M_TIEF)
		else:
			out.append(Kerbe.M_HALT)
	return out


# ---------------------------------------------------------------- Meldungen (kampfort.gd _play_say)

## Die Meldung [e] wird gespielt; [vor] die Kerben der vorigen: Antwort blitzt, ungeschlagene verstreichen, Vertiefen zieht zur Waffe,
## Haltung gesetzt und Goldkerbe klingen
func meldung(vor: Dictionary, e: Dictionary) -> void:
	var neu: Dictionary = e.get("gl", {})
	var cue := String(e.get("cue")) if e.get("cue") != null else ""
	var t0 := _jetzt()
	var antwort := false
	var verstrichen := false
	for id in neu:
		var a: Array = (vor.get(id, {}) as Dictionary).get("m", [])
		var b: Array = neu[id].get("m", [])
		var fig: Variant = _k().figures.get(id)
		if fig == null:
			continue
		for i in mini(a.size(), b.size()):
			if a[i] == b[i]:
				continue
			var key := "%s:%d" % [id, i]
			if a[i] == Kerbe.M_HALT and b[i] == Kerbe.M_GESCHLAGEN:
				_stand[key] = true     # kein Schnitt: die Haltung antwortet oder verfällt
				if cue == "KERBE_VERSTREICHT":
					verstreichen.append([id, i, t0, a.size()])
					verstrichen = true
				else:
					blitze.append([id, i, t0])
					antwort = true
			elif b[i] == Kerbe.M_TIEF:
				ziehen.append([id, i, t0])
		if cue == "KERBE_VERTIEFEN" and String(e.get("actor")) == String(id):
			_glanz(fig, t0 + ZIEHT_MS, b.count(Kerbe.M_TIEF))
	if antwort:
		_klang("kerbe_antwort")
	if verstrichen:
		_klang("kerbe_verstreichen")
	if cue.begins_with("KERBE_HALTUNG_"):
		_klang(String(HALTUNG_KLANG.get(cue.trim_prefix("KERBE_HALTUNG_"), "")))
	elif cue == "KERBE_GOLD" and e.get("actor") != null:
		sinken.append([String(e.get("actor")), t0])
		_klang("kerbe_gold")


func _klang(id: String) -> void:
	if id == "":
		return
	if OS.get_environment("DBG9307") != "":
		print("KLANG %s bei %.2f s" % [id, _jetzt() / 1000.0])
	var klang: Variant = Engine.get_main_loop().root.get_node_or_null("Klang") if Engine.get_main_loop() is SceneTree else null
	if klang != null:
		klang.effekt(id, float(PEGEL.get(id, 0.7)))


func _glanz(fig, ab: float, stufe: int) -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(ZEICHEN, 0.0)
	glanz.append([fig, ab, stufe, mat])


func _waffe_meshes(fig) -> Array:
	if fig == null or not is_instance_valid(fig) or fig.model == null:
		return []
	var w: Variant = fig.model.find_child("Waffe", true, false)
	if w == null:
		return []
	return w.find_children("*", "MeshInstance3D", true, false)


# ---------------------------------------------------------------- Bild

func _kerben_cfg() -> Dictionary:
	var k: Variant = _k()
	if k != null and k.has_method("ruhe_daten"):
		return (k.ruhe_daten() as Dictionary).get("kamera_fahrt", {})
	return {}


## Ort des Platzes [i] von [n] am Fußring von [fig]: zur Kamera hin, nebeneinander
func _stein(fig, i: int, n: int) -> Vector3:
	var k: Variant = _k()
	var vor_m: float = float(_kerben_cfg().get("kerben_vor_ring_m", VOR_RING_M))
	var r := (0.75 if Figur.vier(fig.fighter) else 0.55) + vor_m
	var cam_l: Vector3 = k.to_local(k.cam.global_position) if k.cam != null else fig.position + Vector3(0, 0, 10)
	var d := Vector3(cam_l.x - fig.position.x, 0.0, cam_l.z - fig.position.z)
	d = d.normalized() if d.length() > 0.01 else Vector3(0, 0, 1)
	var a := deg_to_rad(SPREIZ_GRAD) * (float(i) - (n - 1) * 0.5)
	return fig.position + d.rotated(Vector3.UP, a) * r


var _oben: Array = []     # Plätze dieses Bilds für zeichnen_oben: [Bildpunkt, Art, Zeichen, Goldkerbe, Blitz, tief, Schnitt, Verstreichen]
var _holz: Array = []     # je Figur die Bildpunkte ihrer Plätze (die Goldlinie des Kerbholzes)
var _versatz: Dictionary = {}        # Kennung -> Schirm-Versatz (dp-Klemme, ohne die Kamera wegzurücken)

## Je Bild aus kampf_ui._draw_overlay vor dem Bau der Ringe: Stand der Plätze, frische Schnitte (mit Klang), Glanz der Waffe
func zeichnen(sr: Rect2) -> void:
	var k: Variant = _k()
	var m: Variant = _m()
	_oben.clear()
	_holz.clear()
	_versatz.clear()
	holz_rects.clear()
	if not m.kerbe or m.gk == null:
		return
	var t := _jetzt()
	var wer = waehlender()
	var gl: Dictionary = m.gk.bild() if not k.busy else k.shown.get("gl", {})
	var kf_cfg: Dictionary = _kerben_cfg()
	var clamp_an: bool = bool(kf_cfg.get("kerben_clamp_an", false))
	var rand_u: float = float(kf_cfg.get("kerben_clamp_unten_dp", 0.0)) * ui.dp
	var rand_s: float = float(kf_cfg.get("kerben_clamp_seite_dp", 0.0)) * ui.dp
	for id in gl:
		var fig = k.figures.get(id)
		if fig == null or not fig.visible or fig.down or k.shown.hp.get(id, fig.fighter.hp) <= 0:
			continue
		var mk: Array = gl[id].get("m", [])
		var h := String(gl[id].get("h", ""))
		if wer != null and wer.id == id:     # Chef 15.12., 09:45 („1 Nur unten“): wer plant, sieht seine Kerben nur unten im Kerbholz
			continue
		var i0 := _oben.size()
		var folge := 0     # frische Schnitte dieses Bilds an dieser Figur, nacheinander
		var punkte := PackedVector2Array()
		for i in mk.size():
			folge = _stein_zeichnen(fig, id, i, mk.size(), String(mk[i]), h, bool(gl[id].get("f", false)) and i == 3, t, folge)
			punkte.append(_oben[-1][0])
		if clamp_an and punkte.size() > 0:
			var x_lo := INF
			var x_hi := -INF
			var y_hi := -INF
			var z_y_dp: float = float(kf_cfg.get("kerben_zeichen_y_dp", 17.0))
			var z_r_dp: float = float(kf_cfg.get("kerben_zeichen_r_dp", 7.0))
			for j: int in range(i0, _oben.size()):
				var e: Array = _oben[j]
				var p: Vector2 = e[0]
				var art_e := String(e[1])
				var tief_e := bool(e[5])
				var unten_dp := (_tiefe(tief_e) - _tiefe(false) * 0.5) + 2.5
				if art_e == Kerbe.M_HALT and String(e[2]) != "":
					unten_dp = z_y_dp + z_r_dp + 2.5
				elif art_e == Kerbe.M_TIEF:
					unten_dp = minf(16.0, z_y_dp) + minf(6.0, z_r_dp) + 2.5
				x_lo = minf(x_lo, p.x - 9.0 * ui.dp)
				x_hi = maxf(x_hi, p.x + 9.0 * ui.dp)
				y_hi = maxf(y_hi, p.y + unten_dp * ui.dp)
			var vx := 0.0
			if x_lo < rand_s:
				vx = rand_s - x_lo
			elif x_hi > sr.size.x - rand_s:
				vx = (sr.size.x - rand_s) - x_hi
			var vy := minf(0.0, (sr.size.y - rand_u) - y_hi)
			if vx != 0.0 or vy != 0.0:
				var vv := Vector2(vx, vy)
				_versatz[id] = vv
				for j: int in range(i0, _oben.size()):
					_oben[j][0] = (_oben[j][0] as Vector2) + vv
				for j: int in punkte.size():
					punkte[j] = punkte[j] + vv
		_holz.append(punkte)
		if fig.fighter.side == "PARTY" and punkte.size() > 0:     # Kampf lesbar: Fläche für den langen Druck, mit den Zeichen darunter
			var r := Rect2(punkte[0], Vector2.ZERO)
			for q in punkte:
				r = r.expand(q)
			holz_rects[id] = [r.grow_individual(14 * ui.dp, 12 * ui.dp, 14 * ui.dp, 26 * ui.dp), punkte.size()]
	_glanz_pflegen(t)


## Danach (über den Dreiecken der Ansage): Kerbholz und Kerben im Bild (am Boden flach gestaucht wären sie im Hochformat nur
## Striche), ihre Zeichen, ziehendes Gold, sinkende Goldkerbe, Daumenmenü und Vorschau
func zeichnen_oben(sr: Rect2) -> void:
	symbol_rects.clear()
	var m = _m()
	if not m.kerbe or m.gk == null:
		return
	var t := _jetzt()
	var o: CanvasItem = ui.overlay
	var dp: float = ui.dp
	if not ui.dice_on:     # freier Schirm: keine Kerben im Bild (gerechnet und geklungen wird weiter)
		_holz.clear()
		_oben.clear()
		holz_rects.clear()
	for punkte in _holz:     # das Holz: eine feine Goldlinie über den Plätzen, über den Rand hinaus
		if punkte.size() == 0:
			continue
		var linie := PackedVector2Array()
		var oben := Vector2(0, -_tiefe(false) * 0.5 * dp)
		var dx: Vector2 = (punkte[-1] - punkte[0]).normalized() if punkte.size() > 1 else Vector2.RIGHT
		linie.append(punkte[0] + oben - dx * 7.0 * dp)
		for p in punkte:
			linie.append(p + oben)
		linie.append(punkte[-1] + oben + dx * 7.0 * dp)
		o.draw_polyline(linie, TUSCHE, 3.2 * dp, true)
		o.draw_polyline(linie, RAND, 1.2 * dp, true)
	for e in _oben:
		_kerbe_zeichnen(o, dp, e)
	_ziehen_zeichnen(t)     # auch bei freiem Schirm: Abgelaufenes geht, gemalt wird dann nichts
	_sinken_zeichnen(t)
	var wer = waehlender()
	ziffer_rects.clear()
	if wer != null:
		_menue(sr, wer)
		if offen and ui.dice_on:
			_vorschau(wer)


## Tiefe einer Kerbe in dp (Vertiefen: tiefer)
func _tiefe(tief: bool) -> float:
	return 14.0 if tief else 9.0


## Umriss einer Kerbe um [c]: oben offen an der Linie, unten spitz, leicht schräg wie ein Messerschnitt; [s] Maß (1 = normal)
func _form(c: Vector2, tief: bool, s: float, dp: float) -> PackedVector2Array:
	var w := (12.0 if tief else 10.0) * s * dp
	var d := _tiefe(tief) * s * dp
	var o := c + Vector2(0, -_tiefe(false) * 0.5 * dp)     # alle hängen an derselben Linie
	return PackedVector2Array([o + Vector2(-w * 0.5, 0), o + Vector2(w * 0.5, 0), o + Vector2(w * 0.12, d)])


## e: [Bildpunkt, Art, Zeichen, Goldkerbe, Blitz q oder -1, tief, Schnitt q oder -1, Verstreichen q oder -1]
func _kerbe_zeichnen(o: CanvasItem, dp: float, e: Array) -> void:
	var s: Vector2 = e[0]
	var art: String = e[1]
	var gold: bool = e[3]
	var blitz: float = e[4]
	var tief: bool = e[5]
	var schnitt: float = e[6]
	var vf: float = e[7]
	if vf >= 0.0:     # verfällt: verblasst, wird kleiner, sinkt
		var f := _form(s + Vector2(0, vf * 5.0 * dp), false, 1.0 - 0.4 * vf, dp)
		var c := (ZEICHEN if gold else RAND).lerp(VERBLASST, minf(1.0, vf * 1.6))
		_seiten(o, f, Color(c, 1.0 - vf), 1.1 * dp, dp)
		return
	var f := _form(s, tief, 1.0 + (0.25 * (1.0 - schnitt) if schnitt >= 0.0 else 0.0), dp)
	match art:
		Kerbe.M_GESCHLAGEN:
			var rand := GOLD
			var breite := 1.3
			if blitz >= 0.0:     # Antwort: der Goldrand blitzt
				var a := sin(PI * minf(blitz * 1.3, 1.0))
				rand = GOLD.lerp(HELL, a)
				breite += 1.4 * a
				o.draw_circle(s, (7.0 + 7.0 * a) * dp, Color(ZEICHEN, 0.22 * a))
			elif schnitt >= 0.0:     # frisch geschlagen
				rand = HELL.lerp(GOLD, schnitt)
				breite += 0.8 * (1.0 - schnitt)
			if gold:     # Goldkerbe: ganz golden, ein schwarzer Strich im Grund
				o.draw_colored_polygon(f, ZEICHEN)
				o.draw_polyline(PackedVector2Array([f[0].lerp(f[2], 0.35), f[2]]), SCHNITT, 1.0 * dp, true)
				_seiten(o, f, rand.lerp(HELL, 0.3), breite * dp, dp)
			else:
				o.draw_colored_polygon(f, SCHNITT)
				_seiten(o, f, rand, breite * dp, dp)
		Kerbe.M_TUN, Kerbe.M_TIEF:     # beim Planen: wird geschlagen (hell umrissen, noch kein Schwarz)
			_seiten(o, f, ZEICHEN, 1.7 * dp, dp)
			if art == Kerbe.M_TIEF:
				var kf_c: Dictionary = _kerben_cfg()
				var ty: float = minf(16.0, float(kf_c.get("kerben_zeichen_y_dp", 16.0)))
				var tr: float = minf(6.0, float(kf_c.get("kerben_zeichen_r_dp", 6.0)))
				_zeichen(NACH, s + Vector2(0, ty * dp), tr * dp, ZEICHEN, true)
		Kerbe.M_HALT:     # offen, mit dem Zeichen der Haltung
			if gold:
				o.draw_colored_polygon(f, Color(ZEICHEN, 0.35))
			_seiten(o, f, ZEICHEN, 1.6 * dp, dp)
			if String(e[2]) != "":
				var kf_h: Dictionary = _kerben_cfg()
				var hy: float = float(kf_h.get("kerben_zeichen_y_dp", 17.0))
				var hr: float = float(kf_h.get("kerben_zeichen_r_dp", 7.0))
				_zeichen(String(e[2]), s + Vector2(0, hy * dp), hr * dp, ZEICHEN, true)     # unter der Kerbe: darüber steht das Dreieck
		_:     # frei: ein leerer Platz am Holz
			if gold:
				o.draw_colored_polygon(f, Color(ZEICHEN, 0.45))
				_seiten(o, f, ZEICHEN, 1.4 * dp, dp)
			else:
				_seiten(o, f, Color(RAND, 0.55), 1.0 * dp, dp)


## Die beiden Schnittkanten einer Kerbe (oben bleibt sie offen an der Linie), schwarz unterlegt
func _seiten(o: CanvasItem, f: PackedVector2Array, c: Color, w: float, dp: float) -> void:
	var l := PackedVector2Array([f[0], f[2], f[1]])
	o.draw_polyline(l, Color(TUSCHE, TUSCHE.a * c.a), w + 2.0 * dp, true)
	o.draw_polyline(l, c, w, true)


## Ein Platz: wie er im Bild steht; ein frisch geschlagener klingt (mehrere eines Zugs nacheinander, [folge] zählt sie). Gibt [folge]
func _stein_zeichnen(fig, id: String, i: int, n: int, art: String, h: String, gold: bool, t: float, folge: int) -> int:
	var p := _stein(fig, i, n)
	var key := "%s:%d" % [id, i]
	var blitz := -1.0
	for b in blitze:
		if b[0] == id and b[1] == i and t - float(b[2]) < BLITZ_MS:
			blitz = (t - float(b[2])) / BLITZ_MS
	var vf := -1.0
	for v in verstreichen:
		if v[0] == id and v[1] == i and t - float(v[2]) < VERSTREICHT_MS:
			vf = (t - float(v[2])) / VERSTREICHT_MS
	for s in sinken:     # die Goldkerbe ist erst golden, wenn der Punkt vom Kopf angekommen ist
		if s[0] == id and t - float(s[1]) < SINKT_MS:
			gold = false
	var tief := art == Kerbe.M_TIEF
	var zieht := false
	for z in ziehen:
		if z[0] == id and z[1] == i and t - float(z[2]) < ZIEHT_MS:
			zieht = true
			tief = true
	if zieht or ((art == Kerbe.M_TIEF or art == Kerbe.M_TUN) and _k().busy):     # mit dem Befehl geschlagen
		art = Kerbe.M_GESCHLAGEN
	var geschlagen := art == Kerbe.M_GESCHLAGEN
	if geschlagen and _stand.has(key) and not _stand[key] and not schnitte.has(key):     # eben geschlagen: tak
		schnitte[key] = [t + folge * SCHNITT_FOLGE_MS, tief, false]
		folge += 1
	if not geschlagen:
		schnitte.erase(key)
	_stand[key] = geschlagen
	var sq := -1.0
	if schnitte.has(key):
		var sch: Array = schnitte[key]
		tief = tief or bool(sch[1])
		if t < float(sch[0]):     # noch nicht dran: steht wie geplant
			art = Kerbe.M_TIEF if tief else Kerbe.M_TUN
		else:
			if not sch[2]:
				sch[2] = true
				_klang("kerbe_tief" if tief else "kerbe")
			sq = (t - float(sch[0])) / SCHNITT_MS
			if sq >= 1.0:
				sq = -1.0
	var zeichen := h if art == Kerbe.M_HALT else ""
	_oben.append([_k().screen_of(p), art, zeichen, gold, blitz, tief, sq, vf])
	return folge


func _ziehen_zeichnen(t: float) -> void:
	var k = _k()
	var rest := []
	for z in ziehen:
		var q := (t - float(z[2])) / ZIEHT_MS
		if q >= 1.0:
			continue
		rest.append(z)
		var fig = k.figures.get(z[0])
		if fig == null or not ui.dice_on:
			continue
		var gl: Dictionary = k.shown.get("gl", {}).get(z[0], {})
		var von: Vector2 = k.screen_of(_stein(fig, int(z[1]), (gl.get("m", [0, 0, 0]) as Array).size())) + (_versatz.get(z[0], Vector2.ZERO) as Vector2)
		var nach_p := _waffe_bild(fig)
		var at := von.lerp(nach_p, q * q * (3.0 - 2.0 * q)) + Vector2(0, -sin(PI * q) * 16.0 * ui.dp)
		ui.overlay.draw_circle(at, 5.0 * ui.dp, Color(ZEICHEN, 0.25))
		ui.overlay.draw_circle(at, 2.2 * ui.dp, HELL)
	ziehen = rest


## Goldkerbe: ein goldener Punkt sinkt vom Kopf in den vierten Platz
func _sinken_zeichnen(t: float) -> void:
	var k = _k()
	var rest := []
	for s in sinken:
		var q := (t - float(s[1])) / SINKT_MS
		if q >= 1.0:
			continue
		rest.append(s)
		var fig = k.figures.get(s[0])
		if fig == null or not fig.visible or not ui.dice_on:
			continue
		var gl: Dictionary = (k.shown.get("gl", {}) as Dictionary).get(s[0], {})
		var n := maxi(4, (gl.get("m", []) as Array).size())
		var von: Vector2 = k.screen_of(fig.head() + Vector3(0, 0.25, 0))
		var nach_p: Vector2 = k.screen_of(_stein(fig, mini(3, n - 1), n)) + (_versatz.get(s[0], Vector2.ZERO) as Vector2)
		var e := q * q * (3.0 - 2.0 * q)
		var at := von.lerp(nach_p, e)
		for j in 4:     # kurze Spur nach oben
			var sp := von.lerp(nach_p, maxf(0.0, e - 0.05 * (j + 1)))
			ui.overlay.draw_circle(sp, (2.0 - 0.4 * j) * ui.dp, Color(ZEICHEN, 0.4 - 0.09 * j))
		ui.overlay.draw_circle(at, 6.0 * ui.dp, Color(ZEICHEN, 0.25))
		ui.overlay.draw_circle(at, 2.6 * ui.dp, HELL)
	sinken = rest


## Bildpunkt der Waffe (Mitte ihrer Meshes), sonst die Brust
func _waffe_bild(fig) -> Vector2:
	var k = _k()
	var ms := _waffe_meshes(fig)
	if ms.is_empty():
		return k.screen_of(fig.position + Vector3(0, 1.0, 0))
	var c := Vector3.ZERO
	for mi in ms:
		c += (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb().get_center()
	return k.screen_of(k.to_local(c / ms.size()))


## Vertiefen: die Waffe scheint golden auf und klingt ab (je Kerbe stärker), kein Glühen
func _glanz_pflegen(t: float) -> void:
	var rest := []
	for g in glanz:
		var fig = g[0]
		var q := (t - float(g[1])) / GLANZ_MS
		var mat: StandardMaterial3D = g[3]
		var ms := _waffe_meshes(fig)
		if q >= 1.0 or ms.is_empty():
			for mi in ms:
				if (mi as MeshInstance3D).material_overlay == mat:
					(mi as MeshInstance3D).material_overlay = null
			continue
		rest.append(g)
		var stark := 0.22 + 0.1 * float(int(g[2]) - 1)
		var a := 0.0 if q < 0.0 else stark * minf(q / 0.1, 1.0) * (1.0 - maxf(0.0, (q - 0.35) / 0.65))
		mat.albedo_color = Color(ZEICHEN, a)
		for mi in ms:
			(mi as MeshInstance3D).material_overlay = mat
	glanz = rest


## Ein Zeichen in der Größe [r] um [c]: Klinge, Pfeilspitze, Schild, Vertiefen (schwarz umrandet, damit es auf Gras und Stein steht)
func _zeichen(art: String, c: Vector2, r: float, col: Color, rand: bool, flaeche: CanvasItem = null) -> void:
	var o: CanvasItem = flaeche if flaeche != null else ui.overlay
	var w := maxf(1.0, r * 0.22)
	var pts: Array = []     # [Polylinie oder Fläche, ist Fläche]
	match art:
		Kerbe.GEGENSCHLAG:     # Klinge mit Parierstange
			pts.append([PackedVector2Array([c + Vector2(0, r), c + Vector2(0, -r)]), false])
			pts.append([PackedVector2Array([c + Vector2(-r * 0.5, r * 0.45), c + Vector2(r * 0.5, r * 0.45)]), false])
		Kerbe.WACHSCHUSS:     # Pfeilspitze am Schaft
			pts.append([PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.55, -r * 0.15), c + Vector2(-r * 0.55, -r * 0.15)]), true])
			pts.append([PackedVector2Array([c + Vector2(0, -r * 0.15), c + Vector2(0, r)]), false])
		Kerbe.WEHR:     # Schild
			pts.append([PackedVector2Array([c + Vector2(-r * 0.75, -r * 0.8), c + Vector2(r * 0.75, -r * 0.8), c + Vector2(r * 0.7, 0),
				c + Vector2(0, r), c + Vector2(-r * 0.7, 0)]), true])
		NACH:     # Vertiefen: eine tiefe Kerbe unter der Linie, darunter ein Pfeil in die Tiefe
			pts.append([PackedVector2Array([c + Vector2(-r * 0.9, -r), c + Vector2(r * 0.9, -r)]), false])
			pts.append([PackedVector2Array([c + Vector2(-r * 0.55, -r), c + Vector2(r * 0.08, r * 0.35), c + Vector2(r * 0.55, -r)]), true])
			pts.append([PackedVector2Array([c + Vector2(-r * 0.4, r * 0.6), c + Vector2(0, r), c + Vector2(r * 0.4, r * 0.6)]), false])
		ZURUECK:     # Zurückweichen: Fußspur mit Pfeil nach unten (nach hinten, zum Spieler)
			pts.append([PackedVector2Array([c + Vector2(0, -r), c + Vector2(0, r * 0.7)]), false])
			pts.append([PackedVector2Array([c + Vector2(-r * 0.55, r * 0.15), c + Vector2(0, r), c + Vector2(r * 0.55, r * 0.15)]), true])
	zeichen_rahmen = Rect2(c, Vector2.ZERO)
	for pl in pts:
		for q: Vector2 in pl[0]:     # eine Linie reicht um ihre halbe Breite über ihre Punkte hinaus, eine Fläche nicht
			zeichen_rahmen = zeichen_rahmen.merge(Rect2(q, Vector2.ZERO).grow(0.0 if pl[1] else w * 0.5))
	for pl in pts:
		var line: PackedVector2Array = pl[0]
		if pl[1]:
			if rand:
				var z := line.duplicate()
				z.append(line[0])
				o.draw_polyline(z, TUSCHE, w + 2.0 * ui.dp, true)
			o.draw_colored_polygon(line, col)
		else:
			if rand:
				o.draw_polyline(line, TUSCHE, w + 2.0 * ui.dp, true)
			o.draw_polyline(line, col, w, true)

## 7.2: das Menü der Zeichen; Chef 14.12., 18:15 („ich habe mein B und kann aber auch C nutzen“): es öffnet am Helden, zur freien
## Seite hin, im Bild wie in der Draufsicht, und jede Wahl füllt die Kerben unten in der Leiste (kampf_ui _kerbholz); Abbrechen und
## Bestätigen gibt es nur dort (Chef 18:17). Je Zeichen darunter je Kerbe eine kleine Kerbe, darunter sein Name.
func _menue(sr: Rect2, f) -> void:
	name_rects.clear()
	zeichen_rects.clear()
	menue_folge.clear()
	menue_huelle = Rect2()
	if not offen:
		return
	var dp: float = ui.dp
	var luft: float = 30 * dp     # so weit bleibt die Mitte eines Kreises vom Rand des freien Bilds
	var oben := maxf(sr.position.y, ui.oben_frei())
	menue_frei = Rect2(sr.position.x, oben, sr.size.x, minf(sr.end.y, ui.overlay.get_viewport_rect().size.y - ui.panel_height()) - oben)
	var mm: Array = _mitte_mass(f)
	var c0: Vector2 = mm[0] if mm[0] != Vector2.INF else sr.get_center()
	var seite := 1.0 if c0.x <= sr.get_center().x else -1.0     # zur Seite mit mehr Platz
	menue_seite = seite
	var rest: int = _rest(f)
	var arten: Array = [_m().gk.haltungen(f)[0], Kerbe.WEHR, NACH, ZURUECK]
	var winkel := [-60.0, -15.0, 30.0, 75.0]     # Bogen um den Helden, von oben nach unten
	# Bello 28.12., 00:50 (Gegenprüfung Gemini): mit großer Schrift wächst der Namenskasten in das Zeichen des Nachbarn. Der Bogen
	# wächst darum mit der Schrift des Handys; bei Schrift 1,0 und kleiner bleibt er, wie er abgenommen ist. Runde 2 (28.12.,
	# 01:50): er wächst nur so weit, wie er von oben bis unten ins freie Bild passt (oberster Kreis mit Rand, unterster Name)
	var hoch: float = sin(deg_to_rad(float(winkel[-1]))) - sin(deg_to_rad(float(winkel[0])))
	var passt: float = (menue_frei.size.y - luft - _name_feld(arten[-1], Vector2.ZERO).end.y) / hoch
	var weite: float = maxf(MENUE_DP * dp, minf(MENUE_DP * dp * Stil.schriftfaktor, passt))
	# Runde 2: nicht jeder Kreis einzeln an den Rand geklemmt (sie rückten zusammen, der Name deckte das Zeichen des Nachbarn zu),
	# der ganze Bogen rückt ins freie Bild; reicht der Platz nicht, gilt oben vor unten und die Seite des Helden vor der anderen
	var mitten: Array[Vector2] = []
	for j in arten.size():
		var a := deg_to_rad(float(winkel[j]))
		var c := c0 + Vector2(cos(a) * seite, sin(a)) * weite
		mitten.append(c)
		var feld := Rect2(c - Vector2(luft, luft), Vector2(luft, luft) * 2.0).merge(_name_feld(arten[j], c))
		menue_huelle = feld if j == 0 else menue_huelle.merge(feld)
	var versatz := Vector2.ZERO
	if menue_huelle.end.y > menue_frei.end.y:
		versatz.y = menue_frei.end.y - menue_huelle.end.y
	if menue_huelle.position.y + versatz.y < menue_frei.position.y:
		versatz.y = menue_frei.position.y - menue_huelle.position.y
	if seite > 0:
		versatz.x = minf(0.0, menue_frei.end.x - menue_huelle.end.x)
		versatz.x = maxf(versatz.x, menue_frei.position.x - menue_huelle.position.x)
	else:
		versatz.x = maxf(0.0, menue_frei.position.x - menue_huelle.position.x)
		versatz.x = minf(versatz.x, menue_frei.end.x - menue_huelle.end.x)
	menue_huelle.position += versatz
	var namen: Array = []     # [Zeichen, Mitte, an]: die Namen kommen nach allen Kreisen
	for j in arten.size():
		var art: String = arten[j]
		var c: Vector2 = mitten[j] + versatz
		var zahl := (zurueck + (_loesen_kerben(f) if zurueck > 0 else 0)) if art == ZURUECK \
				else (mini(nach, rest) if art == NACH else (rest - mini(nach, rest) if art == haltung else 0))
		var an := zahl > 0
		menue_folge.append("kreis:" + art)
		ui.overlay.draw_circle(c, 24 * dp, Color(0, 0, 0, 0.82))
		ui.overlay.draw_arc(c, 24 * dp, 0, TAU, 48, ZEICHEN if an else RAND, (2.0 if an else 1.2) * dp, true)
		_zeichen(art, c - Vector2(0, 3 * dp), 9.5 * dp, ZEICHEN if an else _matt(f, art), false)
		zeichen_rects[art] = zeichen_rahmen
		# Chef 15.12., 09:45 („1 Nur unten“): keine kleinen Kerben mehr unter dem Zeichen; gewählt zeigt der helle Ring, die Kerben unten
		symbol_rects[art] = Rect2(c - Vector2(26, 26) * dp, Vector2(52, 52) * dp)
		namen.append([art, c, an, _matt(f, art)])
	# Chef 27.12. (Weg A): die Namen zuletzt, über dem Rand des Nachbarkreises; vorher deckte der nächste Kreis das Wortende zu
	for n: Array in namen:
		_name_am_zeichen(n[0], n[1], n[2], n[3])


## Farbe eines Zeichens, das nicht gewählt ist; gesperrt noch schwächer
func _matt(f: Variant, art: String) -> Color:
	return Color(ZEICHEN_MATT, ZEICHEN_MATT.a * 0.4) if gesperrt(f, art) else ZEICHEN_MATT


const MENUE_DP := 90.0     # Abstand der Zeichen von der Mitte des Helden (Bedienmaß wie FINGER_DP, keine Spielzahl)


## Kampf lesbar (Entwurf A ohne Zahl, Chef 08.12., 15:04): unter jedem Zeichen sein Name aus der Quelle (1267 Namen)
func _name_am_zeichen(art: String, c: Vector2, an: bool, matt: Color) -> void:
	var wort := text("name." + ("vertiefen" if art == NACH else art))
	if wort == "":
		return
	var dp: float = ui.dp
	var fs: int = ui.sp(12)
	var r := _name_feld(art, c)
	name_rects[art] = r
	menue_folge.append("name:" + art)
	ui.overlay.draw_rect(r, Color(0, 0, 0, 0.82))
	ui.overlay.draw_string(ui.font, Vector2(r.position.x + 5 * dp, r.position.y + fs * 1.0), wort, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ZEICHEN if an else matt)


## der Kasten des Namens unter dem Zeichen [art] mit der Mitte [c]
func _name_feld(art: String, c: Vector2) -> Rect2:
	var wort := text("name." + ("vertiefen" if art == NACH else art))
	var dp: float = ui.dp
	var fs: int = ui.sp(12)
	var w: float = ui.font.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	return Rect2(c.x - w * 0.5 - 5 * dp, c.y + 25 * dp, w + 10 * dp, fs * 1.35)


# ---------------------------------------------------------------- Kerbholz in der Leiste (Chef 14.12., 18:15–18:26)

## Die Kerben des Zugs, wie sie die Leiste zeigt: [[Art, fest], …]. Fest ist, was die Rechnung setzt (Lösen, Weg, das Tun, eine
## Handlung, Flucht); wählbar sind die übrigen (Vertiefen, Reaktion). Ohne Vorschau: was „Zug beenden“ täte (alle in der Reaktion).
func felder(f: Variant) -> Array:
	var aus := []
	if f == null or f.gl.is_empty():
		return aus
	var gk: Variant = _m().gk
	var r: Dictionary = vs.r if vs.steht() else gk.rechnung(f, plan(f, "", Kerbe.WARTEN))
	var n := int(f.gl.kerben)
	var handlung: bool = vs.steht() and vs.plan.has("order")
	if bool(r.get("flucht", false)):
		for i in n:
			aus.append(["flucht", true])
		return aus
	if bool(r.get("weiter", false)):     # vorweg (Trank, Tausch, Waffe): der Rest bleibt frei, der Zug geht weiter
		for i in n:
			aus.append(["handlung", true] if i < int(r.get("vorweg", 0)) else ["frei", true])
		return aus
	for i in int(r.get("loesen", 0)):
		aus.append(["loesen", true])
	for i in int(r.get("weg_kerben", 0)):
		aus.append(["weg", true])
	var tat := "handlung" if handlung else ("schuss" if gk.aktion_fern(f) == Kerbe.WAFFE else "schlag")
	if not handlung and String(vs.plan.get("tun", Kerbe.WAFFE)) != Kerbe.WAFFE:
		tat = "handlung"
	for i in int(r.get("tun", 0)):
		aus.append([tat, true])
	for i in int(r.get("vertiefen", 0)):
		aus.append([NACH, handlung])
	for i in int(r.get("halt", 0)):
		aus.append([String(r.get("haltung", "")), handlung])
	while aus.size() < n:
		aus.append(["frei", handlung])
	while aus.size() > n:
		aus.pop_back()
	return aus


## Wort eines Feldes aus der Quelle (1267 Namen); eine Handlung trägt den Namen ihres Knopfs
func feld_wort(e: Array) -> String:
	match String(e[0]):
		"handlung":
			return String(vs.plan.get("name", "")) if vs.steht() else ""
		"flucht":
			return ui.t("Flucht", "Run")
		"frei":
			return ui.t("frei", "free")
		NACH:
			return text("name.vertiefen")
		"schuss":     # K1-135 (Chef 01.01.: „da sehe ich Schuss, da steht keine Zahl dabei“): beim Bogen mit Köcher die Zahl der Art
			var f: Variant = waehlender()
			return text("name.schuss") + (ui._anzahl(f.schuss_zahl()) if vs.steht() and f != null and f.pfeilart() != "" else "")
	return text("name." + String(e[0]))


## Tipp auf das Feld [i]: eine freie oder wartende Kerbe wechselt Gegenschlag (Wachschuss) → Wehr → Vertiefen (nur mit einem Tun);
## eine Art der Reaktion je Zug (GLUT 3.7, Chef 14.12., 18:09 „Macht das Sinn?“): die Wahl gilt für alle wartenden Kerben, Vertiefen
## füllt bis zu diesem Feld. Ohne Vorschau stellt der Tipp die Vorschau „Zug beenden“
func feld_tipp(f: Variant, i: int) -> void:
	var fl := felder(f)
	if i < 0 or i >= fl.size() or bool(fl[i][1]):
		return
	var erste := i
	while erste > 0 and not bool(fl[erste - 1][1]):
		erste -= 1
	var haupt: String = _m().gk.haltungen(f)[0]
	var folge := [Kerbe.WEHR] if gesperrt(f, haupt) else [haupt, Kerbe.WEHR]
	if vs.steht() and int(vs.r.get("tun", 0)) > 0:
		folge.append(NACH)
	var art := String(fl[i][0])
	var nx: String = folge[(folge.find(art) + 1) % folge.size()] if art in folge else String(folge[0])
	gewaehlt = true
	if nx == NACH:
		nach = i - erste + 1
	else:
		haltung = nx
		gemerkt[f.id] = nx
		nach = mini(nach, i - erste)
	_plan_sicher(f)
	vs.neu_rechnen(f)
	ui.refresh()


## der Knopf „Zurück“ der Leiste: wie das Zeichen am Helden, je Tipp ein Feld mehr
func zurueck_tipp(f: Variant) -> void:
	_symbol(f, ZURUECK)
	_plan_sicher(f)
	vs.neu_rechnen(f)
	ui.refresh()


## „Zug beenden“: die Vorschau „alle Kerben in die Reaktion“, ausgelöst wird mit Bestätigen
func zug_beenden(f: Variant) -> void:
	_plan_sicher(f)
	ui.refresh()


## „Abbrechen“: Vorschau weg, Wahl dieses Zugs zurück auf den Stand zu Zugbeginn
func abbrechen(f: Variant) -> void:
	vs.leeren()
	offen = false
	nach = 0
	zurueck = 0
	haltung = String(_start[0]) if String(_start[0]) != "" else _m().gk.vorschlag_haltung(f)
	gewaehlt = bool(_start[1])
	if _start[2] == null:
		gemerkt.erase(f.id)
	else:
		gemerkt[f.id] = _start[2]
	ui.refresh()


## steht keine Vorschau, wird die Reaktion des Zugs eine (kein Tun, alle übrigen Kerben warten), damit Bestätigen sie auslöst
func _plan_sicher(f: Variant) -> void:
	if not vs.steht():
		vs.setzen(f, {"tun": Kerbe.WARTEN, "ziel": ""}, "reaktion")


## Zeichen eines Feldes auf [o] in [r] (links im Feld): Reaktion und Vertiefen mit ihrem Zeichen, sonst eine Kerbe (geschlagen, wenn fest)
func feld_zeichnen(o: CanvasItem, e: Array, r: Rect2, an: bool) -> void:
	var dp: float = ui.dp
	var c := Vector2(r.position.x + 15 * dp, r.get_center().y)
	var art := String(e[0])
	var col := ZEICHEN if an else ZEICHEN_MATT
	if art in [Kerbe.GEGENSCHLAG, Kerbe.WACHSCHUSS, Kerbe.WEHR, NACH]:
		_zeichen(art, c, 8.0 * dp, col, false, o)
		return
	var kf := _form(c + Vector2(0, -2 * dp), false, 1.0, dp)
	if art != "frei":
		o.draw_colored_polygon(kf, SCHNITT)
	_seiten(o, kf, col, 1.3 * dp, dp)


## Kampf lesbar (Entwurf B, Chef 08.12., 15:04): Zeilen im Kampfbericht, solange der Held plant: was der Plan kostet (je Teil Name
## und Kerben, Rechnung wie kerbe.gd held_zug: Lösen, Weg zurück, Schlag, Vertiefen, Rest in der Haltung) und die Warnung, wenn
## ein schneller naher Gegner beim Lösen nachsetzt (GLUT Regel 3; nicht in Wehr). [[Text, Farbe], …]
func planzeilen() -> Array:
	var f: Variant = waehlender()
	if f == null or f.gl.is_empty():
		return []
	var gk: Variant = _m().gk
	if vs.steht() and bool(vs.r.get("flucht", false)):     # (6) Flucht: Chance und Nachsetzen stehen am Schild; Wehr schützt hier nicht, darum eigener Satz
		return [[text("warnung_flucht"), ZEICHEN]] if not (vs.r.get("nachsetzen", []) as Array).is_empty() and text("warnung_flucht") != "" else []
	if vs.steht():     # (6) die stehende Vorschau: Zeilen aus der gemeinsamen Rechnung
		var r: Dictionary = vs.r
		var aus_v := []     # Chef 15.12., 09:45 („1 Nur unten“): die Kerben stehen nur in der Leiste, keine Zeile „Lösen 1 · …“ mehr
		if not (r.get("nachsetzen", []) as Array).is_empty() and text("warnung") != "":
			aus_v.append([text("warnung"), ZEICHEN])
		return aus_v + _pfeil_zeile(f)
	var n := int(f.gl.kerben)
	var nahe: Array = gk.gegner().filter(func(g: Variant) -> bool: return g.standing() and gk.ab(g, f) == Kerbe.NAH)
	var loesen := 1 if zurueck > 0 and not nahe.is_empty() and n >= Kerbe._i("loesen") else 0
	var zk := maxi(0, zurueck_kerben(f) - loesen * Kerbe._i("loesen"))     # zurueck_kerben zählt das Lösen mit (Raum und Flucht 0e781c1)
	var h: String = haltung if gewaehlt else gk.vorschlag_haltung(f)
	var out := []     # Chef 15.12., 09:45 („1 Nur unten“): keine Zeile „Lösen 1 · …“, die Leiste zeigt die Kerben
	if zurueck > 0 and zk == 0 and text("zurueck_frei") != "":
		out.append([text("zurueck_frei"), ZEICHEN_MATT])
	if loesen > 0 and h != Kerbe.WEHR and nahe.any(func(g: Variant) -> bool: return String(g.gl.get("tempo", "")) == "schnell"):
		out.append([text("warnung"), ZEICHEN])     # helles Gold wie die Zeile darüber (Chef 08.12., 17:2x); Warnfarbe nur für Zerstörendes
	return out.filter(func(z: Array) -> bool: return String(z[0]) != "") + _pfeil_zeile(f)


## Kampf lesbar: langer Druck auf ein Zeichen am Daumen oder auf die Kerben am Fuß: Tipp aus der Quelle ([1267.tip.*]); sonst leer
func tip_an(p: Vector2) -> String:
	var m: Variant = _m()
	if not m.kerbe or m.gk == null:
		return ""
	for art: Variant in symbol_rects:
		if (symbol_rects[art] as Rect2).has_point(p):
			return text("tip." + ("vertiefen" if art == NACH else String(art)))
	for r: Rect2 in ziffer_rects:
		if r.grow(8 * ui.dp).has_point(p):
			return text("tip.ziffern")
	for id: Variant in holz_rects:
		if (holz_rects[id][0] as Rect2).has_point(p):
			var s := text("tip.kerben")
			if int(holz_rects[id][1]) > 3 and text("tip.goldkerbe") != "":     # die vierte Kerbe ist die Goldkerbe
				s += "\n" + text("tip.goldkerbe")
			return s
	return ""


## 7.3: Ziffern der Schlagfolge über den Figuren
func _vorschau(f) -> void:
	var k = _k()
	var m = _m()
	var ziel = m.gk.vorschlag_ziel(f)
	var folge: Array = m.gk.vorschau(f, plan(f, ziel.id if ziel != null else ""))
	var je := {}
	for i in folge.size():
		if not je.has(folge[i]):
			je[folge[i]] = []
		je[folge[i]].append(str(i + 1))
	for id in je:
		var fig = k.figures.get(id)
		if fig == null or not fig.visible:
			continue
		var text := " ".join(je[id])
		var fs: int = ui.sp(13)
		var w: float = ui.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var kopf: Vector2 = k.screen_of(fig.head())
		var at := Vector2(kopf.x + ui._tall(fig) * 0.32, kopf.y + 4 * ui.dp)
		if OS.get_environment("DBG9307") != "":
			print("VORSCHAU %s %s kopf %s fuss %s pos %s" % [id, text, kopf, ui._foot(fig), fig.position])
		var feld := Rect2(at.x - 4 * ui.dp, at.y - fs * 0.85, w + 8 * ui.dp, fs * 1.1)
		# Kampf lesbar (Chef 09.12., 14:15): die Ziffern zweier Figuren überlappen sich nicht; ein späteres Feld weicht nach oben aus
		var weiter := true
		while weiter:
			weiter = false
			for r: Rect2 in ziffer_rects:
				if r.grow(1.0 * ui.dp).intersects(feld):
					feld.position.y = r.position.y - feld.size.y - 2.0 * ui.dp
					weiter = true
			# Kampfkamera im eigenen Zug (Chef 25.12., 10:21): die nähere Linse rückt Figuren unter das Daumenmenü; die Ziffer weicht
			# auch dessen Zeichen nach oben aus (kampf_lesbar: der lange Druck auf die Ziffer träfe sonst das Zeichen)
			# und den Namen darunter (28.12.: mit großer Schrift ist der Bogen weiter, die Ziffer fiel auf „Gegenschlag“)
			for zr: Rect2 in symbol_rects.values() + name_rects.values():
				if zr.grow(1.0 * ui.dp).intersects(feld):
					feld.position.y = zr.position.y - feld.size.y - 2.0 * ui.dp
					weiter = true
		# Runde 2 (28.12., 01:50): die Ziffer bleibt im freien Bild. Ist über dem Bogen kein Platz, steht sie auf ihrer Höhe neben
		# ihm, auf der Seite des Helden, unter schon gesetzten Ziffern
		if menue_huelle.has_area() and feld.position.y < menue_frei.position.y:
			feld.position.y = maxf(at.y - fs * 0.85, menue_frei.position.y)
			feld.position.x = menue_huelle.position.x - feld.size.x - 2.0 * ui.dp if menue_seite > 0 else menue_huelle.end.x + 2.0 * ui.dp
			for r: Rect2 in ziffer_rects:
				if r.grow(1.0 * ui.dp).intersects(feld):
					feld.position.y = r.end.y + 2.0 * ui.dp
		if menue_frei.has_area():
			feld.position.x = clampf(feld.position.x, menue_frei.position.x, menue_frei.end.x - feld.size.x)
			feld.position.y = clampf(feld.position.y, menue_frei.position.y, menue_frei.end.y - feld.size.y)
		at = Vector2(feld.position.x + 4 * ui.dp, feld.position.y + fs * 0.85)
		ziffer_rects.append(feld)
		ui.overlay.draw_rect(feld, Color(0, 0, 0, 0.55))
		ui.overlay.draw_string(ui.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ZIFFER)


# ---------------------------------------------------------------- Tippen (kampf_ui._scene_input)

const TIPP_DP := 24.0     # so weit darf der Finger beim Tipp wandern (und ein zweiter Tipp neben dem Geisterplatz liegen)


func gedrueckt(p: Vector2) -> void:
	druck_t0 = int(ui.uhr.call())     # Uhr des Kampforts: im Film die Bildzeit (ein langsam gerechnetes Bild ist kein langes Drücken)
	druck_p = p


## Losgelassen an [p]: war es ein kurzer Tipp (kein langes Drücken, 536), wirkt er; true, wenn er etwas tat
func losgelassen(p: Vector2) -> bool:
	var kurz: bool = druck_t0 > 0 and int(ui.uhr.call()) - druck_t0 < int(ui.LANG_S * 1000.0) and p.distance_to(druck_p) < TIPP_DP * ui.dp
	druck_t0 = 0
	return kurz and tippen(p)


## Ein Tipp an [p] während der Wahl: ✗, Zeichen am Daumen, der Held (Menü auf, zu), ein Gegner oder ein Platz. (6) Ein Tipp auf
## einen Gegner oder Platz stellt die Vorschau, erst ein zweiter Tipp aufs selbe Ziel (oder „Bestätigen“) löst aus (Chef 13.12.,
## 22:09); ein Tipp außerhalb der Kampffläche nimmt die Vorschau weg
func tippen(p: Vector2) -> bool:
	var f = waehlender(true)
	if f == null:
		return false
	if ui.pick != "main":     # Chef 31.12., 11:55: das Ziel eines Zaubers ist auch die Figur im Bild, nicht nur die Zeile der Liste
		var z: Variant = _am_finger(ui._waehlbare(f), p)
		if z != null:
			ui.ziel_gewaehlt(f, z.id)
		return z != null
	var k = _k()
	var m = _m()
	if vs.weg_rect.has_area() and vs.weg_rect.has_point(p):
		vs.leeren()
		ui.refresh()
		return true
	if offen:
		for art in symbol_rects:
			if (symbol_rects[art] as Rect2).has_point(p):
				_symbol(f, String(art))
				if String(art) != NACH and String(art) != ZURUECK:     # Chef 14.12., 18:19: das Menü schließt nach der Wahl der Reaktion
					offen = false
				_plan_sicher(f)     # die Wahl steht unten in der Leiste, Bestätigen löst sie aus
				vs.neu_rechnen(f)
				ui.refresh()
				return true
	# 322.6 (Chef 14.12., 14:18: „wenn die … Gegner eng beieinander stehen zu dritt, da den richtigen zu erwischen“): unter allen
	# Figuren, die der Finger trifft, zählt die, deren Mitte ihm am nächsten liegt (gemessen an ihrer Größe), nicht die erste der Liste
	var g: Variant = _am_finger(m.gk.gegner().filter(func(x: Variant) -> bool: return x.standing()), p)
	if vs.zielt():     # Chef 31.12., 14:37 (nicht nur auf Gegner): wer Ziel sein kann, wird es, das gewählte Ziel löst aus; das gilt auch für Gefährten und ihn selbst
		var o: Array = vs.plan["order"].duplicate()
		var wen: Array = ui.ziele_von(f, o).filter(func(x: Variant) -> bool: return x != f or _trifft_selbst(f, p))
		var z: Variant = _am_finger(wen, p)
		if z != null and g != null and not g in wen and _naehe(g, p) < _naehe(z, p):     # der Finger meint den Gegner dahinter
			z = null
		if z != null and (f in wen or not _trifft_selbst(f, p) or _naehe(z, p) < _naehe(f, p)):
			if vs.ziel_id() == z.id:
				vs.bestaetigen(f)
			else:
				o[2] = z.id
				vs.handlung(f, o, String(vs.plan["name"]))
			return true
	if _trifft_selbst(f, p) and (g == null or _naehe(f, p) <= _naehe(g, p)):
		offen = not offen
		ui.refresh()
		return true
	if g != null and vs.zielt():     # ein Gegner, der kein Ziel sein kann: der gewählte Zauber bleibt gewählt (vorher wurde daraus der Waffenschlag)
		return true
	var ziele: Array = m.targets(f)
	var vom_geist: Array = vs.r.get("ziele", []) if vs.steht() and vs.plan.get("hin") is Vector2 else []
	if g != null:
		if g.id in vom_geist:     # vom Geisterplatz aus: hingehen und zuschlagen
			var pg: Dictionary = plan(f, g.id)
			pg["hin"] = vs.plan["hin"]
			pg.erase("zurueck")
			return vs.tipp(f, pg, g.id)
		if ziele.has(g):
			return vs.tipp(f, plan(f, g.id), g.id)
		# Kampf lesbar (Chef 09.12., 14:15): ein Tipp auf einen Gegner, an den der Held nicht herankommt, sagt, wer davor steht;
		# 322.6 (Chef 14.12., 20:10): dazu die Vorschau wie beim Platz neben ihm (so weit heran wie möglich, Rest in der Haltung)
		var vorn0 = _davor(f, g)
		if vorn0 != null:
			ui.log_line(text("nicht_heran").replace("{ziel}", g.name(ui.lang)).replace("{vorn}", vorn0.name(ui.lang)))
		if m._ebene_an():
			return vs.tipp(f, plan(f, g.id), g.id)
		if vorn0 != null:
			ui.refresh()
		return true
	var q: Vector2 = vs.ebene_von(p) if m._ebene_an() else Vector2.INF
	if q == Vector2.INF:     # außerhalb der Kampffläche: Vorschau weg, nichts bezahlt
		if vs.steht():
			vs.leeren()
			ui.refresh()
			return true
		return false
	var pp: Dictionary = plan(f, "", Kerbe.WARTEN)
	pp.erase("zurueck")
	pp["hin"] = q
	return vs.tipp(f, pp, "platz")


const FINGER_DP := 28.0     # 322.6: so weit um die Mitte einer Figur trifft der Finger sie auch neben ihrem Umriss (halbe Fingerkuppe)


## 322.6: von [liste] die Figur, die der Tipp [p] trifft und deren Mitte ihm am nächsten ist (null: keine)
func _am_finger(liste: Array, p: Vector2) -> Variant:
	var best: Variant = null
	var nah := INF
	for x: Variant in liste:
		if not _trifft_figur(x, p):
			continue
		var d := _naehe(x, p)
		if d < nah:
			nah = d
			best = x
	return best


## Abstand des Tipps [p] zur Mitte von [x], geteilt durch ihre halbe Größe im Bild (1 = am Rand)
func _naehe(x: Variant, p: Vector2) -> float:
	var mr := _mitte_mass(x)
	return mr[0].distance_to(p) / maxf(float(mr[1]), 1.0)


## Mitte und halbe Größe der Figur [x] im Bild: in der Draufsicht ihr Kreis, sonst die Mitte des Körpers über den Füßen
func _mitte_mass(x: Variant) -> Array:
	if vs.karte:
		var fe: Variant = _m()._ebene().finde(x.id)
		return [vs.bild_von(vs._punkt(x)), maxf((float(fe.k["r"]) if fe != null else 0.35) * vs._s, 16.0 * ui.dp)]
	var fig: Variant = _k().figures.get(x.id)
	if fig == null:
		return [Vector2.INF, 1.0]
	var h: float = ui._tall(fig)
	return [ui._foot(fig) - Vector2(0.0, h * 0.5), h * 0.5]


## trifft der Tipp [p] die Figur von [x] (im Bild ihr Umriss oder FINGER_DP um ihre Mitte, in der Draufsicht ihr Kreis, mindestens 16 dp)?
func _trifft_figur(x: Variant, p: Vector2) -> bool:
	if vs.karte:
		var e: Variant = _m()._ebene()
		var fe: Variant = e.finde(x.id)
		var rad: float = maxf((float(fe.k["r"]) if fe != null else 0.35) * vs._s, 16.0 * ui.dp)     # in der Draufsicht wie bisher: sonst schluckt der Kreis die Plätze daneben (Prüfer 14.12.)
		return vs.bild_von(vs._punkt(x)).distance_to(p) <= rad
	var fig = _k().figures.get(x.id)
	return fig != null and fig.visible and not fig.down and (_trifft(fig, p) or (_mitte_mass(x)[0] as Vector2).distance_to(p) <= FINGER_DP * ui.dp)


## (6) zuletzt, über allem: Draufsicht, Geisterfigur, Kosten, ✗; in der Draufsicht das Daumenmenü darüber
func oberste(sr: Rect2) -> void:
	var f = waehlender()
	vs.zeichnen(sr, f)
	if f != null and vs.karte:
		symbol_rects.clear()
		_menue(sr, f)


## Wer den Weg von [f] zu [t] versperrt (Anzeige zu Arena.frei, dieselbe Prüfung): der Nächste auf der Strecke, sonst null
func _davor(f, t):
	var m = _m()
	var a: Vector2 = Arena.punkt(m, f)
	var b: Vector2 = Arena.punkt(m, t)
	var best = null
	for x in m.all:
		if x == f or x == t or x.side != t.side or not x.standing():
			continue
		var c: Vector2 = Arena.punkt(m, x)
		if c.distance_to(Geometry2D.get_closest_point_to_segment(c, a, b)) < Arena.umriss(x) + Arena.umriss(f) - Arena.GLEICH:
			if best == null or c.distance_to(a) < Arena.punkt(m, best).distance_to(a):
				best = x
	return best


## 322.6 (Chef 14.12., 14:18: „dieser Tipp ist halt in 3D echt schwierig auf dem Boden“): der eigene Held nimmt im Bild nur seinen
## Körper (halb so breit wie hoch, oder FINGER_DP um die Mitte), sonst schluckt sein Umriss die Plätze gleich neben ihm
func _trifft_selbst(f: Variant, p: Variant) -> bool:
	if vs.karte:
		return _trifft_figur(f, p)
	var fig: Variant = _k().figures.get(f.id)
	if fig == null or not fig.visible:
		return false
	var h: float = ui._tall(fig)
	var ft: Vector2 = ui._foot(fig)
	return Rect2(ft.x - h * 0.25, ft.y - h * 1.1, h * 0.5, h * 1.2).has_point(p) or (_mitte_mass(f)[0] as Vector2).distance_to(p) <= FINGER_DP * ui.dp


func _trifft(fig, p: Vector2) -> bool:
	var h: float = ui._tall(fig)
	var ft: Vector2 = ui._foot(fig)
	return Rect2(ft.x - h * 0.5, ft.y - h * 1.1, h, h * 1.2).has_point(p)


## 7.2: je Tipp auf ein Zeichen wandert eine Kerbe dorthin; eine Art der Haltung je Zug (Regel 7): ein Tipp auf die andere Haltung
## nimmt deren Art und eine Kerbe aus dem Vertiefen dazu; Vertiefen nimmt eine aus der Haltung, ist sie leer, fällt alles zurück
func _symbol(f, art: String) -> void:
	if gesperrt(f, art):
		return
	gewaehlt = true
	if art == ZURUECK:     # Raum und Flucht R1: je Tipp ein Feld mehr, bis die Kerben nach dem Tun alle im Weg sind, dann wieder 0
		zurueck = zurueck + 1 if zurueck < int(f.gl.get("frei", 0)) + int(_m().gk.rest_nach_tun(f)) - _loesen_kerben(f) else 0
		nach = mini(nach, _rest(f))
		return
	var rest: int = _rest(f)
	nach = mini(nach, rest)
	if art == NACH:
		nach = nach + 1 if nach < rest else 0
	elif art != haltung:
		haltung = art
		gemerkt[f.id] = art
		if nach >= rest and nach > 0:
			nach -= 1
	elif nach > 0:
		nach -= 1
