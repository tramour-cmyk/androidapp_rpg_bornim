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
const Mars = preload("res://regeln/mars.gd")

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
		pfeil_vor = ""
		gegner_grund = ""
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
	var neu := _pfeil_vor()
	if neu != "":     # K1-138: der gewählte Pfeilwechsel bleibt im Plan
		p["pfeil_vor"] = neu
	if tun == Kerbe.WAFFE and pfeil_text(f) != "":     # K1-135: das Schild am Ziel nennt Pfeilart und Zahl
		p["name"] = pfeil_text(f, neu)
	return p


## K1-138 (wie Chef 30.12., 23:40 beim Waffenwechsel: er verfiel, sobald er den Gegner antippte): die Pfeilart, die unter „Wechsel“
## gewählt, aber noch nicht bestätigt ist. Der Tipp auf einen Gegner oder Platz nimmt sie mit; ohne Vorschau gilt sie nicht mehr
var pfeil_vor := ""


func _pfeil_vor() -> String:
	var o: Array = vs.plan.get("order", [])
	if not vs.steht():
		pfeil_vor = ""
	elif not o.is_empty() and String(o[0]) == "arrow":
		pfeil_vor = String(o[1])
	return pfeil_vor


## so viele Schüsse oder Würfe hat „Angriff“ noch, mit der gewählten Pfeilart; die eine Zahl für Knopf, Feld und Menü am Gegner
func schuss_zahl(f: Variant) -> int:
	var neu := _pfeil_vor()
	return int(f.pfeile[neu]) if neu != "" else f.schuss_zahl()


## K1-135 (Chef 01.01.: „ich sehe auch nirgends, welche Pfeile ich überhaupt nutze“): Pfeilart [id] (sonst die eingelegte) und ihre
## Zahl, „Holzpfeil ×14“; die eine Stelle für Schild, Zeile und „Wechsel“. Leer, wenn die Waffe in der Hand keine gezählten Pfeile nutzt
func pfeil_text(f: Variant, id := "") -> String:
	var art: String = id if id != "" else f.pfeilart()
	return Pfeile.anzeige(art, ui.lang) + ui._anzahl(int(f.pfeile[art])) if art != "" else ""


## dazu die Zeile unten über den Lebensbalken: solange der Held wählt, schießt oder die Pfeilart wechselt (dann die neue)
func _pfeil_zeile(f: Variant) -> Array:
	var s := pfeil_text(f, _pfeil_vor())
	if ui.dice_on and not _angriff().is_empty():     # K1-138: die Zeile des Menüs am Gegner nennt den Pfeil
		return []
	if vs.steht():
		var o: Array = vs.plan.get("order", [])
		if not o.is_empty() and String(o[0]) == "arrow" or vs.plan.has("pfeil_vor"):
			pass
		elif not o.is_empty() or String(vs.plan.get("tun", "")) != Kerbe.WAFFE:
			s = ""
	return [[s, ZIFFER]] if s != "" else []


## K1-165: steht der Griff in die Nebenhand, sagt eine Zeile, was er statt wessen nimmt und was sich am Schutz ändert
func _nebenhand_zeile() -> Array:
	if not vs.r.has("ablegen"):
		return []
	var lang: int = ui.lang
	var s := []
	if vs.r.ablegen != null and vs.r.nehmen != null:
		s.append(Mars.fmt(Mars.X.MSG165_STATT, lang, [Beute.name(vs.r.nehmen, ["de", "en"][lang]), Beute.name(vs.r.ablegen, ["de", "en"][lang])]))
	var sw: Array = vs.r.schutz
	if sw.size() == 2 and sw[0] != sw[1]:
		s.append(Mars.fmt(Mars.X.MSG165_SCHUTZ, lang, ["%d → %d" % sw]))
	return [[" ".join(s), ZIFFER]] if not s.is_empty() else []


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
	return maxi(0, int(_m().gk.rest_nach_tun(f)) - zurueck_kerben(f) - (Kerbe._i("pfeil_wechseln") if _pfeil_vor() != "" else 0))


## Kerben, wie sie der Spieler beim Planen sieht: das erste ins Tun, dann vertieft, der Rest in der Haltung
func _plan_marken(f) -> Array:
	var out := []
	for mk in f.gl.get("marken", []):     # 1266: schon geschlagen (Trank aus der Tasche) bleibt vorn stehen
		if mk == Kerbe.M_GESCHLAGEN:
			out.append(Kerbe.M_GESCHLAGEN)
	if vs.steht():     # (6) die stehende Vorschau: Kerben nach der gemeinsamen Rechnung (kerbe.gd rechnung)
		var vor := out.size()
		for i in int(vs.r.get("wechsel", 0)):
			out.append(Kerbe.M_GESCHLAGEN)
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

## K1-166: der Kampf ist aus und alles gezeigt (wie „ended“ in kampf_ui.gd _draw_overlay): keine Kerben und Haltungszeichen mehr
func _zu_ende() -> bool:
	return _m().outcome != "ONGOING" and not _k().busy


## Je Bild aus kampf_ui._draw_overlay vor dem Bau der Ringe: Stand der Plätze, frische Schnitte (mit Klang), Glanz der Waffe
func zeichnen(sr: Rect2) -> void:
	var k: Variant = _k()
	var m: Variant = _m()
	_oben.clear()
	_holz.clear()
	_versatz.clear()
	holz_rects.clear()
	if not m.kerbe or m.gk == null or _zu_ende():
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
	if not m.kerbe or m.gk == null or _zu_ende():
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
	for i in int(r.get("wechsel", 0)):
		aus.append(["wechsel", true])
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
		"wechsel":     # K1-138: der Pfeilwechsel vor dem Schuss, Wort wie sein Knopf
			return ui.t("Wechsel", "Switch")
		NACH:
			return text("name.vertiefen")
		"schuss":     # K1-135 (Chef 01.01.: „da sehe ich Schuss, da steht keine Zahl dabei“): beim Bogen mit Köcher die Zahl der Art
			var f: Variant = waehlender()
			return text("name.schuss") + (ui._anzahl(schuss_zahl(f)) if vs.steht() and f != null and f.pfeilart() != "" else "")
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
	pfeil_vor = ""
	gegner_grund = ""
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
		return aus_v + _nebenhand_zeile() + _pfeil_zeile(f)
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
	var tat := _gegner_zeichen_an(p)
	if tat != "":     # K1-138: dieselben Tipps wie „Angriff“ und die Knöpfe unter „Können“
		return text("tip.angriff") if tat == Kerbe.WAFFE else String((ui.koennen_tip(tat) + ["", ""])[clampi(int(ui.lang), 0, 1)])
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
	var tat := _gegner_zeichen_an(p)
	if tat != "":     # K1-138: das Menü am Gegner vor der Gegnersuche, ein Zeichen kann vor einer Figur liegen
		_gegner_wahl(f, tat)
		return true
	gegner_grund = ""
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
		offen = false     # K1-138: am Gegner geht sein Menü auf, das am Helden schließt; was dort gewählt ist, gilt
		if g.id in vom_geist:     # vom Geisterplatz aus: hingehen und zuschlagen
			var pg: Dictionary = plan(f, g.id)
			pg["hin"] = vs.plan["hin"]
			pg.erase("zurueck")
			return vs.tipp(f, pg, g.id)
		if ziele.has(g):
			return vs.tipp(f, plan(f, g.id), g.id)
		# Kampf lesbar (Chef 09.12., 14:15): ein Tipp auf einen Gegner, an den der Held nicht herankommt, sagt, wer davor steht;
		# 322.6 (Chef 14.12., 20:10): dazu die Vorschau wie beim Platz neben ihm (so weit heran wie möglich, Rest in der Haltung)
		# K1-166: führt der Plan um den Vorderen herum und schlägt zu, steht der Satz nicht da; reicht es nur für den Weg, bleibt er
		var r: Dictionary = m.gk.rechnung(f, plan(f, g.id))
		var vorn0 = _davor(f, g) if not m._ebene_an() or not bool(r.get("zu_nah", false)) and (not bool(r.get("heran", true)) or bool(r.get("ohne_tun", false))) else null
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
	_gegner_plaetze(sr, f)
	var ganz := [vs.plan, vs.r]
	if f != null and _ohne_schild():     # K1-138: Chance und Name sagt die Zeile unten; am Ziel steht nur noch, warum es nicht geht
		vs.plan = vs.plan.duplicate()
		vs.plan["name"] = ""
		vs.r = vs.r.duplicate()
		vs.r["aussicht"] = []
	for tun: String in gegner_rects:     # das Schild weicht den Kreisen aus wie den Namen (vorschau.gd belegt)
		ui.name_rects["menue:" + tun] = gegner_rects[tun]
	vs.zeichnen(sr, f)
	for tun: String in gegner_rects:
		ui.name_rects.erase("menue:" + tun)
	vs.plan = ganz[0]
	vs.r = ganz[1]
	_gegner_menue(f)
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

# ---------------------------------------------------------------- Menü am Gegner (K1-138, Chef 01.01., 👍 454514489)

## Chef 01.01., 17:35 („wenn Held oder Gefährte dran ist und ich habe aktiv die Steuerung“), 19:24 (halbrund wie am Helden, Mana und
## „welche Schadensrange habe ich denn?“): steht die Vorschau eines Angriffs, liegen um den Gegner im Bogen die Waffe und die
## Angriffszauber als Kreise; was das gewählte kostet und trifft, steht in einer festen Zeile über den Lebensbalken
const MANA := Color("#6EA5F0")
const MENUE_RADIUS := [90, 150]     # Abstand vom Gegner in dp: nah, höchstens (Bedienmaß wie MENUE_DP, keine Spielzahl)
const LISTE_MS := 500
const ZEILE_DP := 26.0     # feste Höhe einer Zeile des Menüs unten
## Linien der Zauberzeichen im Maß 1 um die Mitte: [Linien, Punkte]
const ZAUBER_LINIEN := {
	"Z_FUNKEN": [[[Vector2(-1, 1), Vector2(-0.35, 0.35)], [Vector2(-1.05, 0.4), Vector2(-0.6, -0.05)]], []],     # Geschoss, der Kopf ist die Flamme
	"Z_ARKAN": [[[Vector2(-1, 1), Vector2(0.1, -0.1)], [Vector2(0.1, -0.1), Vector2(0.2, -0.75), Vector2(0.95, -0.95), Vector2(0.75, -0.2), Vector2(0.1, -0.1)]], []],
	"Z_STRAHLEN": [[[Vector2(-1, 0.3), Vector2(0.1, -0.8)], [Vector2(-0.75, 0.9), Vector2(0.6, -0.45)], [Vector2(-0.15, 1), Vector2(0.95, -0.1)]],
		[Vector2(0.35, -1.05), Vector2(0.85, -0.7), Vector2(1.15, -0.3)]],
}
## Zeichen aus Wirkzeichen, [Kennung, Ecke, Größe] im selben Maß; Glutkugel und Gleißstrahl waren nicht im Entwurf: vorhandene Zeichen
const ZAUBER_WIRK := {"Z_FUNKEN": ["BURN", Vector2(-0.3, -1.15), 1.5], "Z_GLUT": ["BURN", Vector2(-1.15, -1.15), 2.3], "Z_GLEISS": ["BEISTAND", Vector2(-1.15, -1.15), 2.3]}

var gegner_rects := {}     # Tun -> Rect2 seines Kreises in diesem Bild, leer ohne Menü
var gegner_grund := ""     # Tun des zuletzt angetippten gesperrten Zeichens; die Zeile sagt, warum es nicht geht
var _gegner_liste: Array = []     # [Schlüssel, Zeit, Einträge], siehe _liste
var _gegner_ort: Array = []     # [Schlüssel, Mitte des Gegners, Mitten]: einmal gesucht, dann fest


## der Angriff der stehenden Vorschau: [Gegner, Tun]; leer, wenn sie keinen Gegner trifft
func _angriff() -> Array:
	var o: Array = vs.plan.get("order", [])
	var tun := String(vs.plan.get("tun", ""))
	if not o.is_empty():
		tun = String(o[1]) if String(o[0]) == "use" else ""
	var g: Variant = _m().by_id(vs.ziel_id() if not o.is_empty() else String(vs.plan.get("ziel", ""))) if vs.steht() else null
	return [g, tun] if g != null and g.side == "FOES" and g.standing() and not tun in ["", Kerbe.WARTEN, Kerbe.WURF, Kerbe.FLIEHEN] else []


## Chance und Name stehen in der Zeile; mehrere Ziele und Deckung zeigt weiter das Schild am Ziel
func _ohne_schild() -> bool:
	var a: Array = vs.r.get("aussicht", [])
	return ui.dice_on and not _angriff().is_empty() and (a.is_empty() or (a.size() == 1 and not bool(a[0]["deckung"])))


## was [f] gegen [g] wählen kann: [[Tun, Grund der Sperre oder „“], …], die Waffe zuerst, dann die Angriffszauber
func gegner_eintraege(f: Variant, g: Variant) -> Array:
	var m: Variant = _m()
	var aus := [[Kerbe.WAFFE, ""]]
	for s: String in f.zauber:
		if not (Mars.BrsKampf.w()["zauber"][m.ZAUBER[s]] as Dictionary).has("schaden"):
			continue
		var zu: Array = ui._grund_koennen(f, s)
		if zu.is_empty() and not g in ui._zauberziele(f, s):
			zu = Mars.X.MSG72_NOTARGET
		var wort := String(zu[clampi(int(ui.lang), 0, 1)]) if not zu.is_empty() else ""
		if wort == "" and not bool(m.gk.rechnung(f, m.gk.plan_aus(f, ["use", s, g.id]))["reicht"]):
			wort = text("vorschau.reicht_nicht")
		aus.append([s, wort])
	return aus


## dieselbe Liste fürs Zeichnen: Chance und Weg je Zauber zu rechnen kostet am Rechner rund 1 ms, darum nur neu, wenn ein Zug etwas
## geändert hat, sonst alle LISTE_MS
func _liste(f: Variant, g: Variant) -> Array:
	var key := "%s %s %d %d %d %d" % [f.id, g.id, int(_m().gk.runde), int(f.sp), int(f.gl.kerben), int(ui.lang)]
	if _gegner_liste.is_empty() or _gegner_liste[0] != key or Time.get_ticks_msec() - int(_gegner_liste[1]) > LISTE_MS:
		_gegner_liste = [key, Time.get_ticks_msec(), gegner_eintraege(f, g)]
	return _gegner_liste[2]


func _tun_name(f: Variant, tun: String) -> String:
	if tun == Kerbe.WAFFE:
		return text("name.schuss" if _m().gk._waffe(f).art == "fern" else "name.schlag")
	return String(_m().skills[tun][["de", "en"][clampi(int(ui.lang), 0, 1)]])


func _mana(tun: String) -> int:
	var sk: Dictionary = _m().skills.get(tun, {})
	return int(sk["amount"]) if String(sk.get("cost", "")) == "SPELL_POINTS" else 0


## die Zeile zur Vorschau: [[Text oder Zahl der Kerben, Farbe], …]; leer ohne Angriff und bei freiem Schirm
func gegner_zeile() -> Array:
	var f: Variant = waehlender()
	var a := _angriff()
	if f == null or a.is_empty() or not ui.dice_on:
		return []
	var g: Variant = a[0]
	var tun: String = a[1]
	var r: Dictionary = vs.r
	var name := _tun_name(f, tun)
	var aus := [[name, ZEICHEN]]
	if tun == Kerbe.WAFFE and f.pfeilart() != "":
		aus.append([Pfeile.anzeige(_pfeil_vor() if _pfeil_vor() != "" else f.pfeilart(), ui.lang), ZIFFER])
	for x: Dictionary in r.get("aussicht", []):
		if x["id"] != g.id:
			continue
		aus.append([vs.prozente(x["chancen"]), ZIFFER])
		var s: Array = _m().gk.spanne(f, g, tun, int(r.get("vertiefen", 0)), _pfeil_vor() if tun == Kerbe.WAFFE else "")
		if not s.is_empty():
			var mal: int = (x["chancen"] as Array).size()
			aus.append(["%s%s %s" % ["%d × " % mal if mal > 1 else "", "%d–%d" % s if s[0] != s[1] else str(s[0]), ui.t(ui.MERKMAL_WORT["schaden"][0], ui.MERKMAL_WORT["schaden"][1])], ZIFFER])
	var davor := aus.size()
	for teil: Array in [["wechsel", "wechsel"], ["loesen", "loesen"], ["weg_kerben", "weg"]]:
		if int(r.get(teil[0], 0)) > 0:
			aus.append_array([[feld_wort([teil[1]]), ZEICHEN_MATT], [int(r[teil[0]]), GOLD]])
	if r.get("heran", true) and not bool(r.get("ohne_tun", false)):
		if aus.size() > davor:
			aus.append([name, ZEICHEN_MATT])
		aus.append([Kerbe.tun_kosten(String(_m().ZAUBER.get(tun, _m().HANDLUNG.get(tun, "")))), ZEICHEN])
		if int(r.get("vertiefen", 0)) > 0:
			aus.append_array([[text("name.vertiefen"), ZEICHEN_MATT], [int(r["vertiefen"]), ZEICHEN]])
	if _mana(tun) > 0:
		aus.append(["%d %s" % [_mana(tun), Sprache.texte["ui"]["sp"][["de", "en"][clampi(int(ui.lang), 0, 1)]]], MANA])
	return aus


## die zweite Zeile: warum das angetippte Zeichen gesperrt ist, sonst warum die Vorschau nicht geht
func gegner_warum() -> String:
	var a := _angriff()
	if a.is_empty() or not ui.dice_on:
		return ""
	var f: Variant = waehlender()
	for e: Array in _liste(f, a[0]) if f != null and gegner_grund != "" else []:
		if e[0] == gegner_grund and e[1] != "":
			return "%s: %s" % [_tun_name(f, e[0]), e[1]]
	if bool(vs.r.get("zu_nah", false)):
		return text("grund.zu_nah")
	return "" if vs.reicht() else text("vorschau.reicht_nicht")


func _teil_breit(t: Array, fs: int) -> float:
	return float(t[0]) * 13.0 * ui.dp if t[0] is int else ui.font.get_string_size(t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x


## die Zeile in Reihen umbrochen, die in [breit] passen (große Schrift); eine Kerbenzahl bleibt bei ihrem Wort
func _reihen(zeile: Array, breit: float, fs: int) -> Array:
	var aus := [[]]
	var x := 0.0
	for i in zeile.size():
		var w: float = _teil_breit(zeile[i], fs) + 7.0 * ui.dp
		var mit: float = _teil_breit(zeile[i + 1], fs) + 7.0 * ui.dp if i + 1 < zeile.size() and zeile[i + 1][0] is int else 0.0
		if x > 0.0 and x + w + mit - 7.0 * ui.dp > breit and not zeile[i][0] is int:
			aus.append([])
			x = 0.0
		aus[-1].append(zeile[i])
		x += w
	return aus


## malt Zeile und Grund mittig an den Fuß von [o] (der Bericht, kampf_ui.gd _draw_log) und gibt ihre Höhe zurück; der Platz für den
## Grund bleibt frei, damit beim Tippen nichts springt
func zeile_malen(o: Control) -> float:
	var zeile := gegner_zeile()
	if zeile.is_empty():
		return 0.0
	var dp: float = ui.dp
	var fs: int = ui.sp(15)
	var reihen := _reihen(zeile, o.size.x, fs)
	var warum := gegner_warum()
	var hoch: float = (maxi(2, reihen.size() + (1 if warum != "" else 0))) * ZEILE_DP * dp
	var y: float = o.size.y - hoch + ZEILE_DP * dp * 0.5
	for reihe: Array in reihen:
		var x: float = -7.0 * dp
		for t: Array in reihe:
			x += _teil_breit(t, fs) + 7.0 * dp
		x = (o.size.x - x) * 0.5
		for t: Array in reihe:
			if t[0] is int:
				for i: int in t[0]:
					var kf := _form(Vector2(x + (6.0 + i * 13.0) * dp, y - 1.0 * dp), false, 1.0, dp)
					o.draw_colored_polygon(kf, SCHNITT)
					_seiten(o, kf, t[1], 1.3 * dp, dp)
			else:
				o.draw_string(ui.font, Vector2(x, y + fs * 0.33), t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, t[1])
			x += _teil_breit(t, fs) + 7.0 * dp
		y += ZEILE_DP * dp
	if warum != "":
		o.draw_string(ui.font, Vector2(0, y + fs * 0.33), warum, HORIZONTAL_ALIGNMENT_CENTER, o.size.x, fs, ZEICHEN_MATT)
	return hoch


## das Zeichen des Menüs am Gegner unter dem Finger [p]: das nächste, dessen Kreis ihn deckt; „“ ohne
func _gegner_zeichen_an(p: Vector2) -> String:
	var best := ""
	var nah: float = 26.0 * ui.dp
	for tun: String in gegner_rects:
		var d: float = (gegner_rects[tun] as Rect2).get_center().distance_to(p)
		if d <= nah:
			nah = d
			best = tun
	return best


## Tipp auf das Zeichen [tun]: gesperrt nennt es den Grund und lässt den Plan, sonst wird es die Vorschau; ausgelöst wird wie überall mit
## „Bestätigen“ oder dem zweiten Tipp auf den Gegner
func _gegner_wahl(f: Variant, tun: String) -> void:
	var a := _angriff()
	gegner_grund = ""
	_gegner_liste = []
	if a.is_empty():
		return
	for e: Array in gegner_eintraege(f, a[0]):
		if e[0] == tun and e[1] != "":
			gegner_grund = tun
	if gegner_grund == "" and tun != a[1]:
		if tun == Kerbe.WAFFE:
			vs.setzen(f, plan(f, a[0].id), a[0].id)
		else:
			_pfeil_vor()
			ui._handlung(f, ["use", tun, a[0].id], _tun_name(f, tun))
	ui.refresh()


## die Kreise dieses Bilds: gegner_rects, leer ohne Angriff, bei offenem Menü am Helden und bei freiem Schirm
func _gegner_plaetze(sr: Rect2, f: Variant) -> void:
	gegner_rects.clear()
	var a := _angriff()
	if f == null or offen or a.is_empty() or not ui.dice_on:
		return
	var eintraege := _liste(f, a[0])
	var mitten := _gegner_mitten(sr, f, a[0], eintraege.size())
	for j in mitten.size():
		gegner_rects[eintraege[j][0]] = Rect2(mitten[j] - Vector2(26, 26) * ui.dp, Vector2(52, 52) * ui.dp)


func _gegner_menue(f: Variant) -> void:
	if gegner_rects.is_empty():
		return
	var a := _angriff()
	var o: CanvasItem = ui.overlay
	var dp: float = ui.dp
	var zahl := schuss_zahl(f)
	for e: Array in _liste(f, a[0]):
		var tun: String = e[0]
		if not gegner_rects.has(tun):
			continue
		var zu: bool = e[1] != ""
		var an: bool = tun == a[1]
		var c: Vector2 = (gegner_rects[tun] as Rect2).get_center()
		var wort := ui._anzahl(zahl).strip_edges() as String if tun == Kerbe.WAFFE else (str(_mana(tun)) if _mana(tun) > 0 else "")
		o.draw_circle(c, 24 * dp, Color(0, 0, 0, 0.82))
		o.draw_arc(c, 24 * dp, 0, TAU, 48, ZEICHEN if an else RAND, (2.0 if an else 1.2) * dp, true)
		_gegner_zeichen(f, tun, c - Vector2(0, (7.5 if wort != "" else 0.0) * dp), 9.0 * dp, Color(ZEICHEN_MATT, 0.45) if zu else (ZEICHEN if an else ZEICHEN_MATT))
		if wort != "":     # im Kreis ist für größere Schrift kein Platz: die Zeile unten wächst mit
			var fs := int(15 * dp)
			o.draw_string(ui.font, c + Vector2(-_teil_breit([wort], fs) * 0.5, 18 * dp), wort, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(ZIFFER if tun == Kerbe.WAFFE else MANA, 0.6 if zu else 1.0))


func _gegner_zeichen(f: Variant, tun: String, c: Vector2, r: float, col: Color) -> void:
	var o: CanvasItem = ui.overlay
	if tun == Kerbe.WAFFE:
		_zeichen(Kerbe.WACHSCHUSS if _m().gk._waffe(f).art == "fern" else Kerbe.GEGENSCHLAG, c, r, col, false)
		return
	if ZAUBER_WIRK.has(tun):
		Wirkzeichen.mal(o, ZAUBER_WIRK[tun][0], c + ZAUBER_WIRK[tun][1] * r, ZAUBER_WIRK[tun][2] * r, col, ui.dp)
	var linien: Array = (ZAUBER_LINIEN.get(tun, [[], []]) as Array)[0]
	if tun == "Z_FAECHER":     # Fächer aus der Hand
		var b := Wirkzeichen.bogen(Vector2(0, 1), 1.75, -144, -36, 12)
		linien = [b, [Vector2(0, 1), b[0]], [Vector2(0, 1), b[6]], [Vector2(0, 1), b[12]]]
	for l: Variant in linien:
		var q := PackedVector2Array()
		for p: Vector2 in l:
			q.append(c + p * r)
		o.draw_polyline(q, col, maxf(1.6 * ui.dp, r * 0.2), true)
	for p: Vector2 in (ZAUBER_LINIEN.get(tun, [[], []]) as Array)[1]:
		o.draw_circle(c + p * r, r * 0.14, col)


## Umriss einer Figur im Bild, in der Draufsicht ihr Kreis
func _umriss(x: Variant) -> Rect2:
	var mr := _mitte_mass(x)
	if vs.karte:
		return Rect2(mr[0], Vector2.ZERO).grow(mr[1])
	var fig: Variant = _k().figures.get(x.id)
	if fig == null or not fig.visible:
		return Rect2()
	var h: float = ui._tall(fig)
	var breit: bool = Figur.vier(fig.fighter) or (x.monster != null and _m().hat_merkmal(x.monster, "netz"))
	var halb: float = h * (0.95 if breit else 0.45)
	return Rect2(ui._foot(fig) - Vector2(halb, h), Vector2(halb * 2.0, h * 1.1))


const BEIM_HELDEN := 20000.0     # teurer als alles, was ein Bogen verdecken kann

## die Mitten der [n] Kreise um den Gegner [g]: derselbe Bogen wie am Helden, immer am Ziel (K1-166, Chef 02.01.: „Das Kontextmenü sollte
## natürlich immer am Ziel sein und nicht am Helden selbst, aber das, was verdeckt wird, ist ja kein Problem“): er dreht sich und rückt
## höchstens bis MENUE_RADIUS[1] hinaus, um nicht beim Helden zu liegen und möglichst wenig zu verdecken (Ansagen, Gegner,
## Geisterfigur, Weg). Geht so kein Bogen (Bildrand, Held dicht davor), liegen die Kreise einzeln auf den nächsten freien Plätzen um
## das Ziel. Schalter und Bildrand bleiben immer frei.
## Einmal gesucht, dann fest, bis der Gegner im Bild wandert (Kamera)
func _gegner_mitten(sr: Rect2, f: Variant, g: Variant, n: int) -> Array:
	var dp: float = ui.dp
	var c0: Vector2 = _mitte_mass(g)[0]
	var oben := maxf(sr.position.y, ui.oben_frei())
	var frei := Rect2(sr.position.x, oben, sr.size.x, minf(sr.end.y, ui.overlay.get_viewport_rect().size.y - ui.panel_height()) - oben)
	var key := "%s %s %d %d %s %s" % [f.id, g.id, int(_m().gk.runde), n, vs.karte, frei.size.round()]
	if not _gegner_ort.is_empty() and _gegner_ort[0] == key and (_gegner_ort[1] as Vector2).distance_to(c0) < 12.0 * dp:
		return _gegner_ort[2]
	var innen := frei.grow(-27 * dp)
	var schalter: Array = [ui.karte_rect, ui.tempo_rect, ui.dice_rect, ui.hilfe_rect, ui.win_rect, ui.lose_rect]     # sie nähmen dem Kreis den Tipp
	if ui.schnell_knopf != null and ui.schnell_knopf.is_visible_in_tree():
		schalter.append(ui.schnell_knopf.get_global_rect())
	var sperren: Array = vs.belegt()
	for x: Variant in _m().gk.gegner():
		if x.standing():
			sperren.append(_umriss(x))
	var gruppe: Array = _m().fighters().filter(func(x: Variant) -> bool: return x.side == "PARTY" and x.standing()).map(_umriss)
	var weg := PackedVector2Array()
	if not vs.karte and _k().figures.has(f.id):
		for q: Vector2 in vs.r.get("pfad", PackedVector2Array()):
			weg.append(vs.bild_von(q))
		if weg.size() > 1:
			var h: float = ui._tall(_k().figures[f.id])
			sperren.append(Rect2(weg[-1].x - h * 0.16, weg[-1].y - h, h * 0.32, h * 1.06))
	var mitte := c0.clamp(innen.position, innen.end)     # steht der Gegner außerhalb des Bilds, liegen sie am Rand neben ihm
	var wer: Vector2 = _mitte_mass(f)[0]
	var da := func(q: Rect2) -> bool: return q.has_area()
	schalter = schalter.filter(da)
	sperren = sperren.filter(da)
	var auf := func(c: Vector2, q: Rect2, rand: float) -> bool: return c.distance_to(c.clamp(q.position, q.end)) < rand * dp
	var preis := func(c: Vector2) -> float:     # was ein Kreis bei [c] verdeckt; INF: dort geht keiner
		if not innen.has_point(c) or schalter.any(func(q: Rect2) -> bool: return auf.call(c, q, 26.0)):
			return INF
		var k := BEIM_HELDEN if c.distance_to(wer) < c.distance_to(mitte) else 0.0     # näher am Helden als am Ziel
		for q: Rect2 in sperren:
			k += 1000.0 if auf.call(c, q, 26.0) else 0.0
		for q: Rect2 in gruppe:
			k += 25.0 if auf.call(c, q, 24.0) else 0.0
		for i in range(1, weg.size()):
			if c.distance_to(Geometry2D.get_closest_point_to_segment(c, weg[i - 1], weg[i])) < 26.0 * dp:
				return k + 1000.0
		return k
	var schritt := 36.0 if n > 4 else 45.0
	var wunsch := 20.0 if mitte.x <= frei.get_center().x else 160.0     # zur Seite mit mehr Platz
	var schief := func(grad: float) -> float: return absf(rad_to_deg(angle_difference(deg_to_rad(wunsch), deg_to_rad(grad))))
	var best := []
	var kosten := INF
	for rad in range(MENUE_RADIUS[0], MENUE_RADIUS[1] + 1, 10):
		for dreh in range(0, 360, 6):
			var k: float = (rad - MENUE_RADIUS[0]) * 2.0 + schief.call(dreh)
			var mitten := []
			for i in n:
				if k >= kosten:
					break
				var w: float = deg_to_rad(dreh + (i - (n - 1) * 0.5) * schritt * (float(MENUE_RADIUS[0]) / rad))
				var c := mitte + Vector2(cos(w), sin(w)) * rad * dp
				mitten.append(c)
				k += preis.call(c)
			if k < kosten:
				kosten = k
				best = mitten
	if kosten >= BEIM_HELDEN:
		best = _einzeln(mitte, n, preis, schief)
	if n > 1 and not best.is_empty() and best[0].y > best[-1].y:     # von oben nach unten wie am Helden
		best.reverse()
	_gegner_ort = [key, c0, best]
	return best


## die [n] nächsten Plätze um [mitte], auf denen ein Kreis geht ([preis] kleiner INF) und die einander nicht überlappen, der Reihe nach
## herum, beginnend hinter der größten Lücke; verdeckt wird, was dort steht
func _einzeln(mitte: Vector2, n: int, preis: Callable, schief: Callable) -> Array:
	var plaetze := []
	for rad in range(50, 301, 10):
		for dreh in range(0, 360, 9):
			var c: Vector2 = mitte + Vector2.from_angle(deg_to_rad(dreh)) * rad * ui.dp
			if preis.call(c) < INF:
				plaetze.append([rad * 2.0 + schief.call(dreh) * 0.2 + (1000.0 if preis.call(c) >= BEIM_HELDEN else 0.0), c])
	plaetze.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var aus := []
	for e: Array in plaetze:
		if aus.size() < n and aus.all(func(c: Vector2) -> bool: return c.distance_to(e[1]) >= 50.0 * ui.dp):
			aus.append(e[1])
	aus.sort_custom(func(a: Vector2, b: Vector2) -> bool: return (a - mitte).angle() < (b - mitte).angle())
	var ab := 0
	var weit := -1.0
	for i in aus.size():
		var l := fposmod((aus[i] - mitte).angle() - (aus[i - 1] - mitte).angle(), TAU)
		if l > weit:
			weit = l
			ab = i
	return aus.slice(ab) + aus.slice(0, ab)
