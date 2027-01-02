class_name Streuner
extends Node3D
# 490 (Flüsterwald begehbar wie alt): Monster auf der Karte wie Game.herd, spawnRoamer, updateRoamers (Roamers.kt Temper):
# so viele wie „streuner“ der Karte (karten.json „begegnungen“, MapExport.kt), auf hohem Gras, weg vom Helden und von Schutzorten;
# Jaeger bemerken den Helden in ihrer Reichweite (Perks.noticeRange, Fackelfunke, Rennen), zeigen „!“ und jagen ihn, Lauerer warten
# und drehen sich zu ihm, Wanderer streifen um ihren Platz. Ein Jaeger neben dem Helden greift an (von hinten: Ueberfall), wer in ein
# Monster laeuft, greift es an (von hinten zuerst). Am Schutzort (Garricks Feuer) geben sie auf und gehen heim. Nach dem Sieg ist es
# fort und kommt nach 60 Schritten wieder (endBattle), nach der Flucht laesst es den Helden 12 s in Ruhe.
# Bild: das Modell des Kampforts (kampf/figur.gd, Jerry), Gehen und Stehen; Kampfgruppe je Monster in GRUPPE (494 Jerry: jeder Gegner
# aufrufbar). Ein Monster ohne Gruppe oder ohne Modell kommt nicht auf die Karte.

const Figur = preload("res://kampf/figur.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const AufrufS = preload("res://kampf/aufruf.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")

const JAEGER := ["wolf", "goblin", "kobold", "boar", "ghoul", "skeleton", "zombie", "goblin_shaman", "goblin_archer"]
const LAUERER := ["giant_spider", "great_spider", "giant_bat", "ochre_jelly"]
## Kampfgruppe (kampf/aufruf.gd gegner) je Monster der Karte; Jerry ergaenzt mit 494
## 494 (Jerry): Ratte, Fledermaus, Spinne je allein wie alt (Roamers.kt ein Monster, Packs.kt ohne Rudel für sie; drei Ratten gaben
## 75 EP statt 25), Wildschwein, Hundertfüßer, Riesenegel (stirge), Säureschnecke (ochre_jelly) allein; Krogg und Grak aus der
## Geschichte (geschichte.gd fight, spiel.gd „kampf“ fragt GRUPPE)
static var GRUPPE := {"wolf": "RUDEL", "giant_rat": "RATTE", "goblin": "GOBLINS", "goblin_archer": "SCOUTS", "kobold": "KOBOLDS",
	"goblin_shaman": "SHAMANS", "giant_bat": "FLEDERMAUS", "giant_spider": "SPINNE", "great_spider": "SPINNE2", "dire_wolf": "GRIMM",   # 491: Grimmzahn mit Leibwache (Packs.guard)
	"boar": "BOARS", "giant_centipede": "CENTIPEDES", "stirge": "LEECHES", "ochre_jelly": "SLUGS", "bugbear": "KROGG", "hobgoblin_captain": "GRAK",
	# 506: die Untoten der Nacht und der Höhle (Story.kt night, Höhle), je allein; Wiedergänger statt Zombie, Grabhund statt Ghul
	"skeleton": "SKELETT", "zombie": "WIEDERGAENGER", "ghoul": "GRABHUND"}
const PACE := 1.6                 # Terrain.PACE
const FLED_CALM_MS := 12000       # Game.FLED_CALM_MS
const WIEDER_SCHRITTE := 60       # endBattle: kommt nach einem guten Weg wieder
const RUN_NOISE := 2              # Stamina.RUN_NOISE
const SPARK_NOTICE := 2           # Light.SPARK_NOTICE
## 560 (Chef 04.11., 16:22: „wenn sich die Monster … alles zum Held drehen … nicht wieder so auf der Scheibe drehen, sondern gerne mit
## Bewegung drehen“): Wenden mit fester Rate wie die Leute (leute.gd DREH_ZU, 416.8), nicht weich in einem Augenblick; wer im Stehen
## wendet, tritt dabei (Gehen auf der Stelle, langsamer); eine weite Wende kommt vor dem Schritt (alt Roamers.step TURN_FREE)
const DREH := 2.5                 # rad/s, 180 Grad in 1,3 s (leute.gd DREH_ZU)
const DREH_JAGD := 5.0            # rad/s, wer jagt oder flieht, kommt schneller herum (leute.gd: rennend doppelt)
const DREH_FREI := PI / 4.0       # Roamers.TURN_FREE 45 Grad: so weit wendet es im Gehen, darueber erst auf der Stelle
const DREH_TRITT := 0.12          # rad: ab dieser Abweichung tritt es beim Wenden
const TRITT_TEMPO := 0.6          # Gehen beim Wenden auf der Stelle, Anteil des Tempos
const DREH_GANG := 4.0            # rad/s: im Bogen folgt der Blick dem Weg (der Bogen selbst dreht 45° auf etwa einer Kachel)
## 744: Ruhebewegungen beim Verweilen auf der Karte, je Art nur ruhige (keine Drohung); Bestand aus den Bauskripten (kaufwolf.py
## 430–496, kaufratte.py 51–53, fledermaus.py 366–368, kaufspinne.py 47–50, kauftier.py 31/90–100, kaufuntoter.py 57–59,
## kaufgrabhund.py 53–55). Goblins, Kobold, Skelett, Krogg, Grak haben keine eigene Ruhebewegung (nur Stehen): sie sehen sich um.
const RUHE_KARTE := {"wolf": ["Lefzen", "UmsehenL", "UmsehenR", "Scharren", "Hecheln", "Knurren"],
	"dire_wolf": ["Lefzen", "UmsehenL", "UmsehenR", "Scharren", "Hecheln", "Knurren"], "giant_rat": ["Lefzen"], "giant_bat": ["Lefzen"],
	"giant_spider": ["Lefzen"], "great_spider": ["Lefzen"], "boar": ["Fressen"], "stirge": ["Umsehen"], "ochre_jelly": ["Umsehen"], "zombie": ["Lauern"],
	"ghoul": ["Lefzen", "Umsehen"]}
## sitzend (Hocke) beim langen Verweilen, mit den Gesten der Hocke
const SITZ_KARTE := {"wolf": ["HockeUmsehenL", "HockeUmsehenR", "HockeHecheln", "HockeKnurren"],
	"dire_wolf": ["HockeUmsehenL", "HockeUmsehenR", "HockeHecheln", "HockeKnurren"]}
const GESTE_BLENDE := 0.4
const GESTE_ABSTAND_MS := 900     # C3 kein Gleichtakt: zwei Monster beginnen nie zugleich eine Ruhebewegung
static var geste_zuletzt_ms := -100000
## 1040 (Chef 12.11., 15:12, Grimmzahn: „wenn ich um den rumlaufe, dann dreht er sich … wie als ob er ein Playmobil-Männchen wäre“):
## wer dem gehenden Helden mit dem Blick folgt, holt ihn je Bild ein, der Rest blieb unter 1 Grad und nie über DREH_TRITT, es drehte
## ohne Tritt wie auf dem Drehteller; jetzt tritt es, sobald es sich merklich dreht (über TRITT_RATE), und noch TRITT_NACH_MS danach
const TRITT_RATE := 0.15          # rad/s, gut 8 Grad je Sekunde
const TRITT_NACH_MS := 400        # ein halber Schritt, damit die Pfoten nicht mitten im Tritt stehen bleiben
static func tritt_bis(bis: int, gedreht: float, dt: float, jetzt: int) -> int:
	return jetzt + TRITT_NACH_MS if absf(gedreht) > TRITT_RATE * dt else bis

# ---------------------------------------------------------------- Daten eines Monsters (bleiben je Karte, solange das Spiel laeuft)
var art := ""
var kachel := Vector2i.ZERO
var heim := Vector2i.ZERO
var von := Vector2i.ZERO          # Beginn des letzten Schritts (gleiten)
var blick := Vector2i(0, 1)
var nr := 1
var bewegt_ms := 0
var schritt_ms := 300
var naechst_ms := 0
var alarm_bis := 0
var gesehen_bis := 0     # so lange bleibt es nach dem letzten Blick auf es zu sehen (herde.gd zeige_sicht)
var erblickt := -(1 << 30)   # zuletzt selbst in Sicht
var nachhall := false    # nur noch mit seinem Rudel zu sehen: zählt beim Schleichen nicht als Auge (herde.gd _horche)
var schwund := 0.0       # 0 ganz da, 1 ausgeblendet (blende)
var _schwund_bild := 0.0
var jagt := false
var heimweg := false
var schaut_bis := 0               # gibt auf und sieht dem Helden so lange nach (herde.gd _gib_auf)
var folgt_bis := 0                # der Held ist am Feuer: folgt höchstens so lange bis an den Rand des Schutzkreises; 0: nicht
var folgt_weg: Array[Vector2i] = []
var ruhig_bis := 0
var verdacht := 0.0               # schleichen.gd: 0 ahnt nichts, 1 hat den schleichenden Helden bemerkt
var stutzt := false               # sieht ihn gerade
var ertappt := false              # K1-158: die laufende Jagd begann, weil er den geduckten Helden bemerkte (herde.gd eroeffnung_grund)
var weiss_es := false             # hat ihn bemerkt und jagt nicht (herde.gd _horche), bis er ihn vergessen hat
var herz_ab := 0

var figur: Node3D
var ausruf: Label3D
const AUSRUF_ROT := Color(0.85, 0.12, 0.08)       # Gegner rot (DESIGN-STIL Oberflaeche)
var karte: Karte
var gedreht := 0.0
var tritt_dreht := false          # 2199: eine Wende auf der Stelle tritt bis zum Ziel
# 744 A (Bewegungsbaustein gang.gd): Gang über mehrere Kacheln als Bogen, danach verweilen mit Ruhebewegungen der Art
var gang: Gang = null
var fluss := 1.0                  # Anteil des Tempos im Gang (herde.gd _zuegle: vor einem Begleiter langsamer)
var gewartet_ms := 0
var stoss_ms := 0                  # so lange hält er schon unmittelbar vor einem Begleiter
var gang_i := 0                   # Kachel des Gangs, auf der es gerade zählt
var verweilen_bis := 0
var geste_ab := 0
var geste_vor := ""
var sitzt := false                # Wölfe setzen sich beim langen Verweilen (Hocke)

# Rudel auf der Karte (begleiter.gd, regeln/rudel.json): Begleiter wie in der Kampfgruppe, -1: keine gezeigt, der Kampf würfelt selbst
var begleiter := -1
var aufmerksam := 1.0   # so scharf achtet dieser auf einen Schleichenden (Faktor auf seine Sicht, herde.gd _zeige)
var geuebt := false     # Schleichen hat an diesem schon geübt (spiel.gd schleichen_geuebt); wer neu erscheint, zählt wieder
var gefolge: Array[Begleiter] = []
var spur: Array[Vector2] = []     # wo er ging (m), für das Einreihen an Engstellen
var pfad: Array[Vector2] = []     # wohin er noch geht (m), ab hier: die Begleiter bleiben aus diesem Weg
var wendet := false               # dreht vor dem Losgehen erst auf der Stelle
var dreht_bis := 0                # Stellvertreter eines Monsters der Geschichte: so lange gilt es nach einer Drehung noch als drehend
var gleich_yaw := 0.0             # Stellvertreter: der Blick, den es am Ende dieses Bildes hat
var plan: Array[Vector2i] = []    # Streifgang, der gleich beginnt: erst machen ihm seine Begleiter Platz
var plan_ab := 0
var rueck := false                # geht den Gang rückwärts, den Blick nach vorn: dort steckt einer fest
var plan_kehrt := false           # der letzte fiel aus, weil sie im Weg blieben: jetzt in die Gegenrichtung
var plan_seit := 0                # seit wann er für diesen Gang auf sie wartet
var lauf_v := Vector2.ZERO        # m/s
var lauf_yaw := 0.0               # Blick beim letzten Gehen: der Platz der Begleiter schwenkt nicht mit, wenn er sich im Stehen umsieht
var sofort := false               # neben den Helden geholt (Testmenü): sein Rudel darf vor seinen Augen erscheinen
var flieht := false               # meidet den viel stärkeren Helden

var laut_ab := 0                  # vorher kein Ruhelaut; 0: noch keine Pause gezogen
var laut_vor := ""                # Ruhegeste des letzten Bilds: der Laut kommt nur mit ihrem Beginn
static var _laut_werte := {}      # kampfklang.json „ruhelaut_karte“
static func laut_werte() -> Dictionary:
	if _laut_werte.is_empty(): _laut_werte = JSON.parse_string(FileAccess.get_file_as_string("res://daten/klang/kampfklang.json"))["ruhelaut_karte"]
	return _laut_werte

static var helfer: Node3D         # Kampfort ohne Baum: nur foe_scale fuer die Groesse der Figur

func temper() -> String:
	var k := Brs.kennung(art)
	if bool(k.get("jaeger", false)): return "JAEGER"
	if bool(k.get("lauerer", false)): return "LAUERER"
	if art in JAEGER: return "JAEGER"
	if art in LAUERER: return "LAUERER"
	return "WANDERER"

func als_daten() -> Dictionary:
	return {"art": art, "kachel": kachel, "heim": heim, "blick": blick, "nr": nr, "jagt": jagt, "heimweg": heimweg, "ruhig_bis": ruhig_bis, "begleiter": begleiter, "geuebt": geuebt, "aufmerksam": aufmerksam}

static func aus_daten(d: Dictionary, k: Karte) -> Streuner:
	var s := Streuner.new()
	s.art = String(d["art"]); s.kachel = d["kachel"]; s.heim = d["heim"]; s.von = s.kachel; s.blick = d["blick"]; s.nr = int(d["nr"])
	s.jagt = bool(d.get("jagt", false)); s.heimweg = bool(d.get("heimweg", false)); s.ruhig_bis = int(d.get("ruhig_bis", 0))
	s.begleiter = int(d.get("begleiter", -1))
	s.geuebt = bool(d.get("geuebt", false))
	s.aufmerksam = float(d.get("aufmerksam", 1.0))
	s.karte = k
	return s

## Kampffigur dieses Monsters (wie aufruf.gd gegner die erste), oder null, wenn es keine Gruppe oder kein Modell gibt
static func kaempfer(monster: String, nummer: int):
	var gruppe := String(Brs.kennung(monster).get("kartengruppe", GRUPPE.get(monster, "")))
	if gruppe == "": return null
	var tab: Dictionary = Tabellen.lade()
	var monsters := {}
	for m in tab.monsters: monsters[m.id] = m
	var fs: Array = AufrufS.gegner(gruppe, monsters, Wuerfel.new(null))
	if fs.is_empty(): return null
	var f = fs[0]
	f.nr = nummer
	return f

## Gibt es dieses Monster auf der Karte (Gruppe und Modell)?
static var gibt := {}
static func da(monster: String) -> bool:
	if gibt.has(monster): return gibt[monster]
	var f = kaempfer(monster, 1)
	var ja := false
	if f != null:
		var fig = Figur.new()
		fig.fighter = f
		ja = FileAccess.file_exists(String(fig._model_path()))
		fig.free()
	gibt[monster] = ja
	return ja

func _kaempfer(): return kaempfer(art, nr)

func _ready() -> void:
	name = "Streuner_" + art
	position = karte.kachel_pos(kachel)
	_baue()
	ausruf = Label3D.new()
	ausruf.text = "!"
	ausruf.font_size = 96
	ausruf.outline_size = 18
	ausruf.modulate = AUSRUF_ROT
	ausruf.outline_modulate = Color(0, 0, 0)
	ausruf.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	ausruf.no_depth_test = true
	ausruf.position = Vector3(0, 1.9, 0)
	ausruf.visible = false
	add_child(ausruf)
	gedreht = atan2(float(blick.x), float(blick.y))
	lauf_yaw = gedreht
	rotation.y = gedreht

## Am Rand der Sicht ein- und ausblenden, je Bild um [anteil]; nur solange es blendet, trägt die Figur den durchscheinenden Stoff
func blende(fort: bool, anteil: float) -> void:
	schwund = move_toward(schwund, 1.0 if fort else 0.0, anteil) if visible else 1.0
	if figur == null or not visible or schwund == _schwund_bild: return
	_schwund_bild = schwund
	if schwund > 0.0 and _weich.is_empty(): _weich_baue()
	for w in _weich:
		(w[0] as MeshInstance3D).set_surface_override_material(w[1], w[3] if schwund > 0.0 else w[2])
		for d: ShaderMaterial in w[4]: d.set_shader_parameter("weg", schwund)
	for m in _flecken: m.set_shader_parameter("weg", schwund)

var _weich: Array = []            # je Fläche: Netz, Nummer, eigener Stoff, durchscheinender Stoff, alle seine Durchgänge
var _flecken: Array[ShaderMaterial] = []     # weicher Schatten unter Leib und Pfoten (figur.gd), blendet mit
static var _weich_shader: Array[Shader] = []
static var _fleck_shader: Shader
static var _weich_geladen := {}   # Arten, deren durchscheinender Stoff schon einmal gezeichnet ist
static var _weich_wartet := {}    # Art -> ihre Probe, die gerade vor der Kamera hängt

## Den durchscheinenden Stoff je Art einmal zeichnen, sonst ruckelt das erste Blenden (am Rechner 0,7 s): das Tier selbst steht meist
## ungesehen im Nebel, darum eine Probe seiner Netze vor der Kamera, kleiner als ein Bildpunkt. Erst wenn sie gezeichnet ist, gilt die
## Art als geladen, sonst kommt sie wieder dran (herde.gd _process). true: die Probe hängt jetzt
func weich_vorladen() -> bool:
	if figur == null or _weich_geladen.has(art) or _weich_wartet.has(art): return false
	var kam := get_viewport().get_camera_3d()
	if kam == null: return false
	if _weich.is_empty(): _weich_baue()
	var probe := Node3D.new()
	probe.name = "Weichprobe_" + art
	probe.position.z = -lerpf(kam.near, kam.far, 0.5)
	probe.scale = Vector3.ONE * PROBE_KLEIN
	kam.add_child(probe)
	var netze := {}
	for w in _weich:
		var mi: MeshInstance3D = w[0]
		if not netze.has(mi):
			var k := MeshInstance3D.new()
			k.mesh = mi.mesh
			k.skin = mi.skin
			probe.add_child(k)
			var sk := mi.get_node_or_null(mi.skeleton)
			if sk != null: k.skeleton = k.get_path_to(sk)
			netze[mi] = k
		(netze[mi] as MeshInstance3D).set_surface_override_material(w[1], w[3])
	_weich_wartet[art] = probe
	if not RenderingServer.frame_post_draw.is_connected(_weich_gezeichnet): RenderingServer.frame_post_draw.connect(_weich_gezeichnet, CONNECT_ONE_SHOT)
	return true

const PROBE_KLEIN := 0.0001

static func _weich_gezeichnet() -> void:
	for a: String in _weich_wartet:
		var probe = _weich_wartet[a]
		if not is_instance_valid(probe) or not probe.is_inside_tree(): continue     # der Ort ist gewechselt
		var kam: Camera3D = probe.get_parent()
		if kam.current and probe.is_visible_in_tree() and kam.is_position_in_frustum(probe.global_position): _weich_geladen[a] = true
		probe.queue_free()
	_weich_wartet.clear()

## wie die Durchsicht des Laubs (gebiet.gd durch_shaders): erst nur die Tiefe, dann halbdurchsichtig die vorderste Lage; nach der Tusche
## (kamera.gd, 126) und vor dem Nebel, sonst lägen die Linien dahinter mit dem ersten Bild auf dem Tier. Der erste Durchgang wirft den Schatten
func _weich_baue() -> void:
	if _weich_shader.is_empty():
		for zusatz: String in ["\n#define SCHWUND\n#define SCHATTEN\n", "depth_draw_always, unshaded,\n#define SCHWUND\n#define TIEFE\n", "depth_draw_never,\n#define SCHWUND\n"]:
			var sh := Shader.new()
			sh.code = (load("res://kampf/toon.gdshader") as Shader).code.replace("render_mode cull_disabled,", "render_mode cull_disabled, " + zusatz)
			_weich_shader.append(sh)
	for mi: MeshInstance3D in figur.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null: continue
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i) as ShaderMaterial
			if m == null or not m in figur.mats: continue
			var lagen: Array[ShaderMaterial] = []
			for k in _weich_shader.size():
				var d := m.duplicate() as ShaderMaterial
				d.shader = _weich_shader[k]
				if k > 0:
					d.render_priority = Material.RENDER_PRIORITY_MAX - _weich_shader.size() + 1 + k
					lagen[k - 1].next_pass = d
				lagen.append(d)
			_weich.append([mi, i, m, lagen[0], lagen])

## der weiche Schatten am Boden (figur.gd) mit einem Anteil „weg“ mehr; seine Dichte stellt figur.gd weiter selbst
func _flecken_baue() -> void:
	for mi: MeshInstance3D in figur.find_children("*", "MeshInstance3D", true, false):
		var m := mi.material_override as ShaderMaterial
		if m == null or m.shader != Figur.shadow_shader: continue
		if _fleck_shader == null:
			_fleck_shader = Shader.new()
			_fleck_shader.code = Figur.shadow_shader.code.replace("uniform float dichte", "uniform float weg = 0.0;\nuniform float dichte").replace("ALPHA = dichte", "ALPHA = (1.0 - weg) * dichte")
		m.shader = _fleck_shader
		_flecken.append(m)

## die Figur des Kampforts dazu (Begleiter erst später, herde.gd _baue_weiter)
func _baue() -> void:
	var f = _kaempfer()
	if f == null: return
	if helfer == null: helfer = Kampfort.new()
	figur = Figur.new()
	figur.fighter = f
	figur.kampfort = Stub.new(helfer)
	add_child(figur)
	figur.setup(f, figur.kampfort)
	figur.rotation.y = 0.0     # die Figur blickt nach +z; gedreht wird dieser Knoten
	if String(karte.daten.get("art", "")) == "CAVE": Hoehlenlicht.figur_grenze(figur)
	figur.set_process(true)
	_flecken_baue()
	_atme()

## Der Grundsatz der Leute gilt auch hier (453.1: „jede lebende Figur atmet immer“, kampf/atem.gd wie Gebiet.atem_an): Goblins und Kobolde
## haben keine eigene Ruhebewegung, im Stehen wirkten sie aus der Entfernung des Spiels wie eingefroren (29.12.). Je Figur eigener Takt,
## nach dem Gehen tiefer
const ATMET := ["goblin", "goblin_archer", "goblin_shaman", "kobold"]
var atem: Node = null
func _atme() -> void:
	if not String(figur.fighter.monster["id"]) in ATMET: return
	var sk := Gebiet.finde(figur, "Skeleton3D") as Skeleton3D
	if sk == null or sk.find_bone("spine_03") < 0 or sk.find_bone("upperarm_l") < 0: return
	atem = load("res://kampf/atem.gd").new()
	atem.name = "Atem"
	atem.eigen(hash(get_instance_id()))
	sk.add_child(atem)
	if sk.has_node("Faustgriff"): sk.move_child(sk.get_node("Faustgriff"), -1)

# Kampfort-Ersatz fuer figur.gd ausserhalb des Kampfs: Groesse wie im Kampf, kein Zittern
# 1007 (Tom 977): die Uhr blieb bei 0, figur._ruhebewegung wartete ewig, kein Monster der Karte zeigte im Stehen eine Ruhegeste.
# Jetzt laeuft sie mit der Spielzeit, fuer jeden Nutzer des Ersatzes (Streuner, Leute). Ruhelaut wie alt (Game.hearIdle,
# MonsterIdle.volume): nur nah, voll bis voll_bis Kacheln, bei still_ab still (laut_werte); ohne Hoerer voll
class Stub:
	extends RefCounted
	var clock_ms: float:
		get: return float(Time.get_ticks_msec())
	var hoerer := Vector3.INF      # wo der Held steht (herde.gd je Bild), INF: keiner
	var hoerweite: Dictionary = Streuner.laut_werte()     # voll_bis, still_ab; ein Boss trägt weiter (leute.gd)
	# 1012 (Lauf 373, wald_490 „Invalid access 'figures' on Stub“): figur._versatz_frei (1006) zählt die anderen Figuren des Kampforts;
	# seit 1007 die Uhr läuft, endet eine Ruhegeste der Karte in _idle und fragt danach. Außerhalb des Kampfs keine anderen
	var figures := {}
	var k
	func _init(kf) -> void: k = kf
	## Anteil des Ruhelauts an der Stelle wo (figur.gd _ruhebewegung): Kacheln wie alt quer und laengs gezaehlt
	func ruhe_pegel(wo: Vector3) -> float:
		if not hoerer.is_finite(): return 1.0
		var d := roundi((absf(wo.x - hoerer.x) + absf(wo.z - hoerer.z)) / Karte.TS)
		var nah := int(hoerweite["voll_bis"])
		var fern := int(hoerweite["still_ab"])
		return clampf(float(fern - maxi(d, nah)) / float(fern - nah), 0.0, 1.0)
	func foe_scale(f) -> float: return k.foe_scale(f)
	func facing(_foe: bool) -> Vector3: return Vector3(0, 0, 1)
	func m_per_dp(_q: Vector3) -> float: return 0.0

## 560: wie lange es vor einem Schritt in Richtung d erst auf der Stelle wendet (ms; Roamers.step: Wende ueber TURN_FREE)
func wende_ms(d: Vector2i) -> int:
	var w := absf(angle_difference(gedreht, atan2(float(d.x), float(d.y))))
	return int((w - DREH_FREI) / (DREH_JAGD if jagt else DREH) * 1000.0) if w > DREH_FREI else 0

## 744: einen Gang beginnen (weg mit Startkachel); weite Wende vor dem ersten Schritt erst auf der Stelle (560), aus dem Sitzen erst
## aufstehen
func geh_gang(weg: Array[Vector2i], jetzt: int, ms_kachel: float) -> void:
	var ab := jetzt + wende_ms(weg[1] - weg[0]) + (450 if sitzt else 0)
	sitzt = false
	gang = Gang.neu(weg, ab, ms_kachel)
	rueck = false
	fluss = 1.0
	gewartet_ms = 0
	gang_i = 0
	von = kachel
	bewegt_ms = ab
	schritt_ms = int(ms_kachel)

## vorn steckt einer fest: rückwärts auf die Kachel davor, ohne zu wenden
func geh_zurueck(jetzt: int, ms_kachel: float) -> void:
	gang = gang.zurueck(jetzt, ms_kachel)
	gang_i = gang.index_bei(jetzt)
	rueck = not rueck
	fluss = 0.0

## der Gang endet: vorwärts weich auf der nächsten Kachel, rückwärts gleich auf der Mitte der eigenen (der Held ist da, er muss herum)
func brich_ab(jetzt: int) -> void:
	if gang == null: return
	if not rueck:
		gang.kuerze(jetzt)
		return
	if gang.kacheln.size() < 2: return      # schon dabei
	var hier := gang.lage(jetzt)
	var hin := Vector2(kachel) - hier
	rueck = hin.length() > 0.01 and hin.dot(Vector2(sin(gedreht), cos(gedreht))) < 0.0
	gang = Gang.auf_mitte(hier, kachel, jetzt, schritt_ms)
	gang_i = 0
	fluss = 1.0
	blick = Gang.RICHTUNGEN[Gang.richtung_nr(gedreht)]

## 744: die Kachel nachziehen, auf der es im Gang zählt; ist die übernächste belegt (frei: Callable), endet es auf dieser.
## Am Ende steht es auf der letzten Kachel, Blick in Richtung des letzten Schritts.
func gang_takt(jetzt: int, frei: Callable) -> void:
	if gang == null: return
	var i := gang.index_bei(jetzt)
	while gang_i < i and gang_i + 1 < gang.kacheln.size():
		gang_i += 1
		von = kachel
		kachel = gang.kacheln[gang_i]
		if gang_i + 1 < gang.kacheln.size() and not frei.call(gang.kacheln[gang_i + 1]):
			gang.kuerze_hier(jetzt)
	if not gang.laeuft(jetzt):
		var n := gang.kacheln.size()
		if n >= 2: blick = (gang.kacheln[n - 1] - gang.kacheln[n - 2]) * (-1 if rueck else 1)
		kachel = gang.kacheln[n - 1]
		von = kachel
		bewegt_ms = jetzt - schritt_ms - 1
		gang = null

## Schleichen: das Zeichen „!“, blass und mit dem Verdacht kräftiger; rot, sobald er ihn entdeckt hat (die Jagd beginnt etwas später), und zu
## Beginn der Jagd (alarm_bis)
func zeige_verdacht(jetzt: int) -> void:
	if stutzt: ausruf.visible = true
	if jetzt < alarm_bis or not stutzt or verdacht >= 1.0:
		ausruf.modulate = AUSRUF_ROT
		ausruf.outline_modulate.a = 1.0
		return
	ausruf.modulate = Color(Stil.TEXT, lerpf(float(Schleichen.werte()["zeichen_blass"]), 1.0, verdacht))
	ausruf.outline_modulate.a = ausruf.modulate.a

## 744: hört auf zu verweilen (Jagd, Flucht, Heimweg); ein laufender Gang endet weich auf der nächsten Kachel
func auf(jetzt: int) -> void:
	plan.clear()
	verweilen_bis = 0
	sitzt = false
	brich_ab(jetzt)

func _grund() -> String:
	return "Hocke" if sitzt and figur and figur.anim and figur.anim.has_animation("Hocke") else "Stehen"

func _gesten() -> Array:
	var k := Brs.kennung(art)
	var l: Array = k.get("sitz", SITZ_KARTE.get(art, [])) if sitzt else k.get("ruhe", RUHE_KARTE.get(art, []))
	return l.filter(func(g): return figur.anim.has_animation(g))

## 744: beim Verweilen (herde.gd ruft es etwa alle 0,3 s): eine Ruhebewegung der Art, nie zweimal dieselbe hintereinander und nie zwei
## Monster zugleich; oder es sieht sich um (wendet 45–90° mit Tritten); beim langen Verweilen setzt sich ein Wolf
func verweile(jetzt: int, zufall: RandomNumberGenerator) -> void:
	if jetzt < geste_ab or gang != null: return
	if figur == null or figur.anim == null:
		geste_ab = jetzt + 1000
		return
	var gr := _grund()
	if figur.anim.current_animation != gr and figur.anim.current_animation != "Gehen":
		geste_ab = jetzt + 400        # eine Geste läuft noch
		return
	if jetzt - geste_zuletzt_ms < GESTE_ABSTAND_MS:
		geste_ab = jetzt + zufall.randi_range(500, 1400)
		return
	var rest := verweilen_bis - jetzt
	var liste := _gesten()
	if liste.size() > 1: liste = liste.filter(func(g): return g != geste_vor)
	var w := zufall.randf()
	if not sitzt and SITZ_KARTE.has(art) and rest > 6000 and w < 0.3 and figur.anim.has_animation("Hocke"):
		sitzt = true
		geste_ab = jetzt + zufall.randi_range(2500, 4500)
		return
	if not sitzt and rest > 1500 and (w < 0.6 or liste.is_empty()):
		var dr: int = [-2, -1, 1, 2][zufall.randi_range(0, 3)]
		blick = Gang.RICHTUNGEN[posmod(Gang.richtung_nr(gedreht) + dr, 8)]
		geste_ab = jetzt + zufall.randi_range(2000, 4500)
		return
	if liste.is_empty():
		geste_ab = jetzt + zufall.randi_range(1500, 3000)
		return
	var g: String = liste[zufall.randi_range(0, liste.size() - 1)]
	geste_vor = g
	if g == "Scharren" and figur.anim.has_animation("ScharrenR") and zufall.randf() < 0.5: g = "ScharrenR"
	geste_zuletzt_ms = jetzt
	figur._play(g, GESTE_BLENDE)
	figur.anim.set_blend_time(g, gr, GESTE_BLENDE)
	figur.anim.queue(gr)
	geste_ab = jetzt + zufall.randi_range(2500, 5500)

## Ruhelaut wie alt (Game.hearIdle): wer nicht jagt, klingt mit seiner Ruhegeste, gleich ob sie von hier oder aus figur.gd kommt; wer
## keine hat (Goblin, Kobold, Skelett, Hundertfuesser), wenn er sich umsieht. Nur nah, selten, nie zwei zugleich, auch nicht mit dem
## Knurren und Hecheln, das figur.gd selbst spielt (Figur.ruhe_laut_ms)
func _ruhelaut(jetzt: int) -> void:
	var klang := get_node_or_null("/root/Klang")
	if klang == null or figur == null or figur.anim == null: return
	var geste := String(figur.anim.current_animation).trim_prefix("Hocke").trim_suffix("L").trim_suffix("R")
	if klang.ruhelaut_geste(geste).is_empty(): geste = "Umsehen" if tritt_dreht and _gesten().is_empty() else ""
	if jagt or gang != null: geste = ""
	if geste == laut_vor: return
	laut_vor = geste
	var w := laut_werte()
	if geste == "" or not is_visible_in_tree() or not String(karte.daten.get("art", "")) in w["orte"]: return
	var pause: Array = w["pause_ms"]
	if laut_ab == 0: laut_ab = jetzt + randi_range(0, int(pause[1]))   # nicht alle zugleich, wenn der Held kommt
	if jetzt < laut_ab or not gib_laut(klang, art, geste, figur.kampfort, global_position): return
	laut_ab = jetzt + randi_range(int(pause[0]), int(pause[1]))

## der Ruhelaut selbst, für Monster der Karte und Bosse der Geschichte (leute.gd): so laut, wie der Held ihn an der Stelle [wo] hört;
## false: zu weit weg, oder eben klang ein anderer
static func gib_laut(klang: Node, id: String, geste: String, ersatz: Stub, wo: Vector3) -> bool:
	var l: Array = klang.ruhelaut_geste(geste)
	var pegel := float(l[1]) * ersatz.ruhe_pegel(wo)
	if pegel <= 0.0 or Time.get_ticks_msec() - Figur.ruhe_laut_ms < int(laut_werte()["abstand_ms"]): return false
	Figur.ruhe_laut_ms = Time.get_ticks_msec()
	klang.ruhelaut(id, pegel, int(l[0]))
	return true

## wo er in ms steht und wohin er dann schaut [Vector2 m, Blick], wie zeichne: danach weichen ihm seine Begleiter aus
func lage_in(jetzt: int, ms: int) -> Array:
	var t := jetzt + ms
	if gang != null:
		var p := gang.lage(t)
		return [(p + Vector2(0.5, 0.5)) * Karte.TS, Leute.drehe(gedreht, gang.blick_bei(maxi(t, gang.start_ms)) + (PI if rueck else 0.0), DREH_GANG * ms / 1000.0)]
	var q := karte.kachel_pos(von).lerp(karte.kachel_pos(kachel), clampf(float(t - bewegt_ms) / maxf(1.0, float(schritt_ms)), 0.0, 1.0))
	return [Vector2(q.x, q.z), Leute.drehe(gedreht, atan2(float(blick.x), float(blick.y)), (DREH_JAGD if jagt else DREH) * ms / 1000.0)]

## Lage zwischen von und kachel (gleitet in schritt_ms); Blick mit fester Rate, im Stehen mit Tritten (560)
func zeichne(jetzt: int, dt: float, held_pos := Vector3.INF) -> void:
	if figur and figur.kampfort is Stub: figur.kampfort.hoerer = held_pos
	_ruhelaut(jetzt)
	if gang != null:
		_zeichne_gang(jetzt, dt)
		return
	var t := clampf(float(jetzt - bewegt_ms) / maxf(1.0, float(schritt_ms)), 0.0, 1.0)
	position = karte.kachel_pos(von).lerp(karte.kachel_pos(kachel), t)
	var ziel := atan2(float(blick.x), float(blick.y))
	var rest := absf(angle_difference(gedreht, ziel))
	# 2199 (Chef 02.12., 21:37: „Drehen mit Schritten“): auf der Stelle dreht es nur, solange es tritt; ein Rest unter DREH_TRITT
	# bleibt stehen, eine begonnene Wende tritt bis zum Ziel (vorher drehte der Rest unter DREH_TRITT ohne Tritt)
	var stelle := t >= 1.0 or jetzt < bewegt_ms
	var mittel: bool = figur != null and figur.anim != null and figur.weg.has("Gehen")
	if stelle and mittel:
		tritt_dreht = rest > DREH_TRITT or (tritt_dreht and rest > 0.001)
	if not (stelle and mittel) or tritt_dreht:
		gedreht = Leute.drehe(gedreht, ziel, (DREH_JAGD if jagt else DREH * (1.0 if flieht else fluss)) * dt)
	rotation.y = gedreht
	ausruf.visible = jetzt < alarm_bis
	if figur and figur.anim:
		# auf der Stelle: steht (t = 1) oder wendet vor dem Schritt (bewegt_ms liegt noch vorn)
		var tritt := stelle and tritt_dreht
		if tritt and figur.weg.has("Gehen"):
			if figur.anim.current_animation != "Gehen": figur._play("Gehen", 0.2)
			figur.anim.speed_scale = TRITT_TEMPO
			return
		var gr := _grund()
		var soll := "Gehen" if t < 1.0 else gr
		var ruht: bool = figur.anim.current_animation in Brs.kennung(art).get("ruhe", RUHE_KARTE.get(art, [])) + Brs.kennung(art).get("sitz", SITZ_KARTE.get(art, [])) + ["Lefzen", "Scharren", "ScharrenR"] + Figur.RUHE_GESTEN   # 1007: auch Knurren, Hecheln
		if figur.anim.current_animation != soll and not (soll == gr and ruht):
			figur._play(soll, GESTE_BLENDE if soll == "Hocke" or figur.anim.current_animation == "Hocke" else 0.2)
		# Gehen so schnell abgespielt, wie es geht (sonst gleiten die Pfoten): Kachel je Schritt durch die Schrittzeit
		if soll == "Gehen" and figur.weg.has("Gehen"):
			var mps: float = figur._mps("Gehen")
			if mps > 0.05: figur.anim.speed_scale = clampf(Karte.TS / (schritt_ms / 1000.0) / mps, 0.5, 2.5)
		else: figur.anim.speed_scale = 1.0

## 744: im Gang folgt die Lage dem Bogen, der Blick dem Weg; Gehen im Takt des Tempos (Anlaufen, Bremsen), vor dem Losgehen wendet es
## auf der Stelle mit Tritten (560)
func _zeichne_gang(jetzt: int, dt: float) -> void:
	var p := gang.lage(jetzt)
	position = Vector3((p.x + 0.5) * Karte.TS, 0.0, (p.y + 0.5) * Karte.TS)
	var vor := jetzt < gang.start_ms
	var ziel := gang.blick_bei(gang.start_ms if vor else jetzt) + (PI if rueck else 0.0)
	var rest := absf(angle_difference(gedreht, ziel))
	var mittel: bool = figur != null and figur.anim != null and figur.weg.has("Gehen")
	if vor and mittel:     # 2199: vor dem Losgehen nur mit Tritten (wie stehen)
		tritt_dreht = rest > DREH_TRITT or (tritt_dreht and rest > 0.001)
	if not (vor and mittel) or tritt_dreht:
		gedreht = Leute.drehe(gedreht, ziel, (DREH if vor else DREH_GANG) * fluss * dt)
	rotation.y = gedreht
	ausruf.visible = jetzt < alarm_bis
	if figur == null or figur.anim == null: return
	if atem != null and not vor: atem.anstrengen(1.0)
	if vor:
		if tritt_dreht and figur.weg.has("Gehen"):
			if figur.anim.current_animation != "Gehen": figur._play("Gehen", 0.2)
			figur.anim.speed_scale = TRITT_TEMPO
		elif figur.anim.current_animation != "Stehen":
			figur._play("Stehen", GESTE_BLENDE)
			figur.anim.speed_scale = 1.0
		return
	if figur.anim.current_animation != "Gehen": figur._play("Gehen", 0.3)
	if figur.weg.has("Gehen"):
		var mps: float = figur._mps("Gehen")
		var v := gang.tempo_bei(jetzt) * fluss * Karte.TS / (gang.ms_je_kachel / 1000.0)
		if mps > 0.05: figur.anim.speed_scale = clampf(v / mps, 0.15, 2.5) * (-1.0 if rueck else 1.0)
