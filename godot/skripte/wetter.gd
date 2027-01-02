class_name Wetter
extends Node3D
# W3/W4 Wetter und Spuren (Quelle 10.12.; Chef 10.12., 18:34 über Sokrates: „Ja zu einem Thread Wetter und Spuren“). Vorbild ist die
# alte Kotlin-Fassung (Weather.kt, WorldScreen.kt drawRain, Tracks.kt): Regen kommt und geht weich (9 s), Böen machen ihn dichter und
# schräger, Spritzer am Boden, Ringe auf dem Wasser, ein graues Tuch über den Farben; im Gewitter ab und zu ein Blitz, der Donner
# 1,8 bis 4,2 s danach; keine Falter, keine Glühwürmchen im Regen. Spuren: Fußabdrücke im nassen Gras und Weg, mit Schlamm an den
# Stiefeln ein paar blasse auf Stein und Dielen, eine Blutlache, wo ein Gegner fiel (Logik regeln/spuren.gd, hier nur gezeichnet).
# Aus dem Kauf R8 Weather FX (nie ins Repo, nur im Bau, godot.yml „Effekt-Pakete“): rain.gdshader, ripples.gdshader, splash.gd,
# lightning.gd mit bolt.gdshader; ohne die Wettersteuerung (die griffe in Himmel und Licht ein). Fehlt das Paket, regnet es nicht,
# die Spuren bleiben. Signatur: der Blitz steht im Bild (am oberen Rand) und sein Licht kommt von ihm; Regen, Spritzer und Ringe
# werden nachts so dunkel wie die Nacht, nie heller ohne Quelle. Zahlen in daten/wetter.json.
# Erst ein Schalter im Testmodus („Wetter“: aus, Regen, Gewitter), damit die Bildrate am A56 gemessen werden kann.
# W3 „Wetter im normalen Spiel“ (Release-Plan Kapitel 1, Block A; Chef 24.12. über Bello): im normalen Spiel regnet es von selbst
# (von_selbst, uhr), Regel wie alt Game.tickClock, Zahlen in daten/wetter.json „von_selbst“; der Testschalter stellt es von Hand.

const DATEN := "res://daten/wetter.json"
const WFX := "res://addons/weather_fx/"
const Spuren = preload("res://regeln/spuren.gd")
const SPUR_SHADER := "res://shader/spuren.gdshader"

# Chef 10.12., 19:53 (über Sokrates): „dass ein Regen grundsätzlich langsam anfängt und dann ausklingt … dann bleibt es ein leichter
# Schauer oder es wird halt heftig, aber nicht … von einer Sekunde auf die andere Vollregen“: Stufen in daten/wetter.json „stufen“,
# jeder Wechsel gleitet in „ein_s“ / „aus_s“ je ganzer Stärke
enum Art { AUS, SCHAUER, REGEN, GEWITTER }
static var art := Art.AUS                 # was es gerade soll: von selbst (uhr) oder vom Testschalter (weiter), nicht gespeichert
static var von_selbst := false            # W3: es regnet von selbst; spiel.gd stellt es im normalen Spiel an (im_spiel)
static var rest_min := 0                  # wie viele Spielminuten der Regen von selbst noch dauert (alt Game.rainLeft)
static var _minute := -1                  # Spieluhr beim letzten Ruf von uhr
static var stand := 0.0                   # wie stark es gerade regnet, 0 bis 1 (alt Game.rainLevel), für Klang und Licht
static var jetzt: Wetter = null
static var _d := {}

## für R8 lightning.gd (es meldet jeden Blitz hier)
signal lightning_struck(strength: float)

# was die Ebenen aus R8 von ihrem Wirt lesen (WeatherController3D)
var ground_height := 0.0
var quality := 1.0
var light_level := 1.0
var flash := 0.0
var rng := RandomNumberGenerator.new()

var spuren = Spuren.new()
var karte: Karte
var gebiet: Gebiet
var held: Node3D
var kamera: Camera3D
var licht: Licht
var leute: Node3D
var nebel: Node            # 505 Nebel des Krieges: Regen nur, wo der Boden darunter zu sehen ist; Blitz nur dort
var draussen := false
var mitte := Vector3.ZERO
var regen_mi: MeshInstance3D
var ringe_mi: MeshInstance3D
var spritzer: GPUParticles3D
var blitz: Node3D
var himmel: DirectionalLight3D
var _blitz_fern: Shader
var blitz_in := 0.0
var donner: Array = []                   # [ms, Pegel]
var wind_weg := Vector3.ZERO
var marken: MultiMeshInstance3D
var blutlachen: MultiMeshInstance3D
var _hoehe := {}                          # Spur -> Höhe des Bodens (m), wo sie entstand
var _marken_uhr := 0.0
var _blut_waechst := false
var _spritzer_uhr := 0.0
var _licht_stand := -1.0
var _tritt_ph := -1.0
var _tritt_vor := Vector3.INF
var _leute_vor := {}

static func daten() -> Dictionary:
	if _d.is_empty() and FileAccess.file_exists(DATEN):
		_d = JSON.parse_string(FileAccess.get_file_as_string(DATEN))
	return _d

## ob das Paket R8 im Bau liegt
static func da() -> bool:
	for p in ["shaders_3d/rain.gdshader", "shaders_3d/ripples.gdshader", "shaders_3d/bolt.gdshader", "layers_3d/splash.gd",
			"layers_3d/lightning.gd", "layers_3d/wfx_field_3d.gd", "shaders_3d/wfx_field.gdshaderinc"]:
		if not ResourceLoader.exists(WFX + p): return false
	return true

## wie viel Sonne und Farbe der Regen nimmt (licht.gd stelle): Teil [was] aus „truebe“ mal Regen, draußen
static func truebe(was: String) -> float:
	var d := daten()
	if d.is_empty() or jetzt == null or not jetzt.draussen: return 0.0
	var t: Dictionary = d["truebe"]
	return float(t[was]) * minf(stand, 1.0) + float(t.get("heftig", {}).get(was, 0.0)) * heftig()

## Pegel der Regenschleife (klang.gd), draußen
## 0 bis 1: wie weit der Regen über „Regen“ hinaus zum Gewitter geworden ist (stufen REGEN bis GEWITTER)
static func heftig() -> float:
	var st: Dictionary = daten().get("stufen", {})
	var r := float(st.get("REGEN", 1.0)); var g := float(st.get("GEWITTER", 1.0))
	return clampf((stand - r) / (g - r), 0.0, 1.0) if g > r else 0.0

## 1 bis 0: wie laut Vögel, Grillen und Eule noch sind; 0 ab der Regenstärke klang.tiere_still_ab (klang.gd _wildlaute)
static func tiere_still() -> float:
	var d := daten()
	return 1.0 if d.is_empty() else clampf(1.0 - stand / float(d["klang"]["tiere_still_ab"]), 0.0, 1.0)

## W3 Hühner im Regen: die Regeln des Unterstands (daten/wetter.json „unterstand“) für dieses Tier an einem Ort dieser Art; leer,
## wenn es sich nicht unterstellt (anderes Tier, drinnen, keine Daten)
static func unterstand(tier: String, ortsart: String) -> Dictionary:
	var u: Dictionary = daten().get("unterstand", {})
	return u if tier in u.get("tiere", []) and ortsart in daten().get("draussen", []) else {}

static func regen_pegel() -> float:
	var d := daten()
	return 0.0 if d.is_empty() else float(d["klang"]["regen"]) * stand

static func regen_hoechst() -> float:
	var d := daten()
	return 0.0 if d.is_empty() else float(d["klang"]["regen"]) * float(d["stufen"]["GEWITTER"])

## W3: ob das Wetter von selbst läuft: im normalen Spiel, nicht in Probeläufen am Rechner (Bilder, Filme, Tests ohne Fenster), wie
## spiel.gd das Hauptmenü entscheidet; so bleibt es in allen Tests und Bildläufen klar, bis sie selbst Wetter stellen
static func im_spiel(args: PackedStringArray, anzeige: String) -> bool:
	return args.is_empty() and anzeige != "headless"

## W3 Regen von selbst (alt Game.tickClock): spiel.gd ruft es nach der Spieluhr (minuten des Tages). Der Regen dauert rest_min
## Spielminuten, auch über Rast und Schlaf hinweg (die Uhr springt, die Zeit vergeht); zu jeder vollen Stunde, wenn es trocken ist,
## fängt es mit Chance 1 zu eins_zu an: Dauer aus dauer_min, Art nach den Gewichten in arten. Kommen und Gehen bleibt weich (_process).
static func uhr(minuten: int, r: RandomNumberGenerator) -> void:
	var vor := _minute
	_minute = minuten
	var d: Dictionary = daten().get("von_selbst", {})
	if not von_selbst or d.is_empty() or vor < 0 or vor == minuten: return
	var vergangen := posmod(minuten - vor, 24 * 60)
	if rest_min > 0:
		rest_min = maxi(rest_min - vergangen, 0)
		if rest_min == 0: art = Art.AUS
	if vergangen != 1 or minuten % 60 != 0 or rest_min > 0 or r.randi_range(1, int(d["eins_zu"])) != 1: return
	var dm: Array = d["dauer_min"]
	rest_min = r.randi_range(int(dm[0]), int(dm[1]))
	var arten: Dictionary = d["arten"]
	var summe := 0.0
	for a in arten: summe += float(arten[a])
	var wurf := r.randf() * summe
	for a in arten:
		wurf -= float(arten[a])
		if wurf < 0.0 or a == arten.keys()[-1]:
			art = Art[a]
			break

## W3 Testschalter „Wetter“ (spiel.gd test_tat), reihum: von selbst, klar, Schauer, Regen, Gewitter; von Hand gestellt bleibt es so
static func weiter() -> void:
	rest_min = 0
	if von_selbst:
		von_selbst = false
		art = Art.AUS
	elif int(art) == Art.size() - 1:
		von_selbst = true
		art = Art.AUS
	else:
		art = (int(art) + 1) as Art

## für R8 lightning.gd und splash.gd
func get_camera() -> Camera3D:
	return kamera

static func farbe(a: Array) -> Color:
	return Color(float(a[0]), float(a[1]), float(a[2]), float(a[3]) if a.size() > 3 else 1.0)

func _init() -> void:
	name = "Wetter"
	rng.randomize()

func _enter_tree() -> void:
	jetzt = self

func _exit_tree() -> void:
	if jetzt == self: jetzt = null

## spiel.gd nach dem Bau eines Orts
func ort(k: Karte, g: Gebiet, h: Node3D, kam: Camera3D, l: Licht, lt: Node3D, nb: Node = null) -> void:
	karte = k; gebiet = g; held = h; kamera = kam; licht = l; leute = lt; nebel = nb
	draussen = String(k.daten.get("art", "")) in daten().get("draussen", [])
	_tritt_ph = -1.0
	_tritt_vor = Vector3.INF
	_leute_vor.clear()
	donner.clear()
	blitz_in = float(daten().get("gewitter", {}).get("erster_s", 4.0))
	if ringe_mi: ringe_mi.queue_free(); ringe_mi = null   # die Maske gehört zum Ort
	_licht_stand = -1.0
	_marken_uhr = 0.0

# ---------------------------------------------------------------- Lauf
func _process(dt: float) -> void:
	var d := daten()
	if d.is_empty() or karte == null or not is_instance_valid(held): return
	var ziel := float(d["stufen"].get(Art.keys()[art], 0.0))
	stand = move_toward(stand, ziel, dt / float(d["ein_s"] if ziel > stand else d["aus_s"]))
	var now := Time.get_ticks_msec()
	spuren.weather(minf(stand, 1.0), int(dt * 1000.0))
	_tritt(now)
	_leute_spuren(now)
	_marken_uhr -= dt
	if _marken_uhr <= 0.0:
		_marken_uhr = 0.0 if _blut_waechst else 0.25   # breitet sich Blut aus: jedes Bild zeichnen
		_marken_zeichnen(now)
	if absf(stand - _licht_stand) > 0.01 or (stand == 0.0 and _licht_stand != 0.0):
		_licht_stand = stand
		if licht: licht.tuch()   # graues Tuch (licht.gd fragt truebe)
		if gebiet:
			for f in gebiet.falter: (f["n"] as Node3D).visible = licht.nacht < 0.5 and stand < 0.05   # wie gebiet.nacht, im Regen keine
	var sichtbar := draussen and stand > 0.001 and da()
	if sichtbar: _regnen(d, dt, now)
	else: _verstecke()
	_donnern(now)

func _verstecke() -> void:
	for n in [regen_mi, ringe_mi, spritzer]:
		if n: n.visible = false
	if spritzer: spritzer.emitting = false
	if blitz: blitz.call("tick", get_process_delta_time()); _blitzlicht()
	if himmel: himmel.visible = false

## Mitte des Bildes am Boden (Kamera schräg, rechtwinklig): dort steht das Feld des Regens, nicht um die Kamera wie bei R8
func _mitte() -> Vector3:
	ground_height = held.global_position.y
	var vp := get_viewport().get_visible_rect().size
	var o := kamera.project_ray_origin(vp * 0.5)
	var n := kamera.project_ray_normal(vp * 0.5)
	if absf(n.y) < 0.01: return held.global_position
	var t := (ground_height - o.y) / n.y
	return o + n * t

func _regnen(d: Dictionary, dt: float, now: int) -> void:
	_baue(d)
	mitte = _mitte()
	var r: Dictionary = d["regen"]
	# Böen wie alt: gust aus zwei Sinus, dichter und schräger, dann wieder ruhiger
	var takt: Array = r["boe_takt_ms"]
	var boe := 0.5 + 0.5 * sin(now / float(takt[0])) * sin(now / float(takt[1]) + 1.3)
	# Chef 10.12., 21:26 („Gewitter regnet heftiger und dunkler als Regen“): über Stärke 1 (stufen.GEWITTER) mehr Tropfen, stärkere
	# Böen und mehr Wind (schräger); dunkler über truebe (wächst mit stand)
	var hf: Dictionary = d["gewitter"]["heftiger"]
	var h := heftig()
	boe = clampf(0.5 + (boe - 0.5) * (1.0 + float(hf["boe"]) * h), 0.0, 1.0)
	var k := minf(stand, 1.0) * (1.0 - float(r["dichte_boe"]) + float(r["dichte_boe"]) * boe)
	var w: Array = r["wind"]
	var wind := Vector3(float(w[0]), float(w[1]), float(w[2])) * (0.5 + float(r["wind_boe"]) * boe) * (1.0 + float(hf["wind"]) * h)
	(regen_mi.material_override as ShaderMaterial).set_shader_parameter("density", minf(float(r["dichte"]) * (1.0 + float(hf["tropfen"]) * h), 1.0) * quality)
	var feld := float(r["feld"])
	wind_weg = Vector3(fposmod(wind_weg.x + wind.x * dt, feld), 0.0, fposmod(wind_weg.z + wind.z * dt, feld))
	# Licht: am Tag voll, nachts so dunkel wie die Nacht (Signatur); der Blitz hellt kurz auf
	light_level = lerpf(1.0, float(r["licht_nacht"]), licht.nacht if licht else 0.0) * (1.0 - 0.5 * truebe("sonne"))
	var hell := light_level + flash * 1.5
	var rm := regen_mi.material_override as ShaderMaterial
	regen_mi.visible = true
	rm.set_shader_parameter("intensity", k)
	rm.set_shader_parameter("wind", wind)
	rm.set_shader_parameter("wind_weg", wind_weg)
	rm.set_shader_parameter("mitte", mitte)
	rm.set_shader_parameter("ground", ground_height)
	rm.set_shader_parameter("scene_light", hell)
	# nur über dem Ort: jenseits des Rands ist es schwarz (Nebel, Randwald), dort hellte der Regen ohne Quelle auf
	var rand := float(r["rand_kacheln"]) * Karte.TS
	rm.set_shader_parameter("ort_feld", Vector4(rand, rand, karte.breite * Karte.TS - rand, karte.hoehe * Karte.TS - rand))
	rm.set_shader_parameter("rand_m", rand)
	var nt = nebel.get("tex") if nebel and is_instance_valid(nebel) and nebel.get("an") else null
	rm.set_shader_parameter("nebel_an", 1.0 if nt and not Testmodus.alles_sichtbar else 0.0)
	if nt: rm.set_shader_parameter("nebel_karte", nt)
	if ringe_mi:
		var gm := ringe_mi.material_override as ShaderMaterial
		ringe_mi.visible = true
		gm.set_shader_parameter("intensity", k)
		gm.set_shader_parameter("mitte", mitte)
		gm.set_shader_parameter("ground", ground_height + float(d["ringe"]["hoehe"]))
		gm.set_shader_parameter("scene_light", hell)
	_spritzer_uhr -= dt
	if spritzer and _spritzer_uhr <= 0.0:
		_spritzer_uhr = 0.2
		var s: Dictionary = d["spritzer"]
		var c := farbe(s["farbe"])
		spritzer.call("apply", {"density": float(s["dichte"]), "intensity": k, "color": Color(c.r * hell, c.g * hell, c.b * hell, c.a),
			"splash_size": float(s["groesse"]), "bounce": float(s["sprung"]), "area": float(s["feld"])})
	if spritzer: spritzer.global_position = Vector3(mitte.x, ground_height + 0.02, mitte.z)
	# Gewitter: Blitz am oberen Bildrand, wenn es richtig regnet
	if blitz:
		var g: Dictionary = d["gewitter"]
		if art == Art.GEWITTER and stand > float(g["ab_stand"]):
			blitz_in -= dt
			if blitz_in <= 0.0:
				var a: Array = g["abstand_s"]
				blitz_in = rng.randf_range(float(a[0]), float(a[1]))
				blitzen(g)
		blitz.call("tick", dt)
		_blitzlicht()
		if himmel:
			# Wetterleuchten (A, B): die ganze Szene kurz kalt aufgehellt, mit dem Aufblitzen des Pakets (flash)
			himmel.light_energy = flash / maxf(float(g["aufblitz"]), 0.01) * float(g["himmel_licht"]) if variante() != "C" else 0.0
			himmel.visible = himmel.light_energy > 0.01

## Chef 10.12., 21:23 („Der Blitz muss ja nicht einschlagen, da geht es ja um die Erhellung … Kann man ja mal gucken, wenn du eine
## Probe dazu hinkriegst“): drei Fassungen (Daten gewitter.variante, Testmodus/Film): A nur Wetterleuchten, ohne Strahl;
## B Wetterleuchten und ein ferner Strahl oben im Bild; C Einschlag hinter dem Helden mit Lampe
static var variante_test := ""
func variante() -> String:
	return variante_test if variante_test != "" else String(daten()["gewitter"].get("variante", "C"))

func blitzen(g: Dictionary) -> void:
	var v := variante()
	var pa: Dictionary = blitz.get("params")
	pa["bolt_chance"] = 0.0 if v == "A" else 1.0
	pa["light_energy"] = float(g["licht"]) if v == "C" else 0.0
	var bm := blitz.get("mat") as ShaderMaterial
	# der Strahl steht am Himmel vor allem: nach dem Nebel gezeichnet (nebel.gd 127), sonst bleibt von ihm nur ein Stumpf
	bm.shader = _blitz_fern
	bm.render_priority = 127
	if v == "A":
		blitz.call("strike", _wie_nah(g))
		return
	if v == "B":
		var ob: Array = g["fern_oben"]; var qu: Array = g["fern_quer"]
		var vp := get_viewport().get_visible_rect().size
		var rel := Vector2(rng.randf_range(float(qu[0]), float(qu[1])), rng.randf_range(float(ob[0]), float(ob[1])))
		var o := kamera.project_ray_origin(vp * rel)
		var n := kamera.project_ray_normal(vp * rel)
		blitz.call("strike", _wie_nah(g), o + n * ((ground_height - o.y) / n.y) if absf(n.y) > 0.01 else held.global_position)
		return
	# Chef 10.12., 21:15 („Blitz und Donner fehlt mir gänzlich“): oben am Bildrand lag fast immer unerkundeter Nebel, der Blitz
	# fand nie einen Platz. Jetzt im Ring hinter dem Helden (von der Kamera weg, im Bild), nur wo schon gesehen (Signatur)
	var at = blitz_suchen(g)
	if at == null: blitz_in = 1.0   # gleich noch einmal versuchen
	else: blitz.call("strike", _wie_nah(g), at)

## wo ein Blitz einschlagen darf: freier Boden (nicht Dach, Baum, Wand: dahinter bliebe er verdeckt, sein Licht ohne Quelle),
## weit genug vom Helden und von den Leuten (ein Einschlag neben ihnen bliebe ohne Folge), und zu sehen (Nebel)
func _zu_sehen(p: Vector3) -> bool:
	var t := karte.pos_kachel(p)
	if t.x < 0 or t.y < 0 or t.x >= karte.breite or t.y >= karte.hoehe: return false
	var g: Dictionary = daten()["gewitter"]
	if not _boden(t) in g["boden"]: return false
	# frei zur Kamera: steht ein Haus davor, bliebe der Blitz verdeckt
	var raum := get_world_3d().direct_space_state
	for h in [0.3, 3.0]:
		var von := p + Vector3(0, h, 0)
		if not raum.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + kamera.global_basis.z * 80.0, Gebiet.DURCH_SCHICHT)).is_empty(): return false
	if Vector2(p.x - held.global_position.x, p.z - held.global_position.z).length() < float(g["held_weit"]) * Karte.TS: return false
	if leute and is_instance_valid(leute):
		for l in leute.get_children():
			if l is Node3D and (l as Node3D).visible and Vector2(p.x - l.global_position.x, p.z - l.global_position.z).length() < float(g["leute_weit"]) * Karte.TS: return false
	# gesehen oder in Sicht (Nebel.nebel: 0 verborgen, 1 gesehen, 2 in Sicht); früher nur „in Sicht“, die reicht nicht bis held_weit
	if nebel == null or not is_instance_valid(nebel) or not nebel.get("an") or Testmodus.alles_sichtbar: return true
	return int(nebel.call("nebel", t.x, t.y)) >= 1

## ein freier, gesehener Ort für den nächsten Blitz oder null (auch tests/film_wetter.gd --blitzprobe)
func blitz_suchen(g: Dictionary):
	for versuch in int(g["versuche"]):
		var at := _blitz_ort(g)
		if _zu_sehen(at): return at
	return null

## ein Ort für den Blitz: hinter dem Helden (von der Kamera weg), held_weit bis held_weit + ring Kacheln entfernt, im Bild
func _blitz_ort(g: Dictionary) -> Vector3:
	var hinten := -kamera.global_basis.z
	hinten.y = 0.0
	hinten = hinten.normalized() if hinten.length() > 0.01 else Vector3.FORWARD
	var w := deg_to_rad(float(g["winkel"]))
	var weit := rng.randf_range(float(g["held_weit"]), float(g["held_weit"]) + float(g["ring"])) * Karte.TS
	var p := held.global_position + hinten.rotated(Vector3.UP, rng.randf_range(-w, w)) * weit
	p.y = ground_height
	var vp := get_viewport().get_visible_rect().size
	var s := kamera.unproject_position(p) / vp
	var rand := float(g["bildrand"])
	return p if s.x > rand and s.x < 1.0 - rand and s.y > rand and s.y < 1.0 - rand else Vector3(-1e6, 0, -1e6)

## das Licht des Blitzes nur, solange er leuchtet (eine Lampe weniger je Netz am Handy)
func _blitzlicht() -> void:
	var o = blitz.get("omni") if blitz else null
	if o: (o as OmniLight3D).visible = (o as OmniLight3D).light_energy > 0.01

## Chef 10.12., 22:14 („Donner 3, wenn wir … 2 Sekunden und Donner 2 bei 4 Sekunden … Variation und keine Monotonie“; 22:14 „klingt doch
## auch gut“ zu hellerem Leuchten beim nahen): erst der Abstand zum Donner, danach die Stärke des Blitzes; nah = heller und „thunder_near“
var _donner_s := 3.0
func _wie_nah(g: Dictionary) -> float:
	var ds: Array = g["donner_s"]
	_donner_s = rng.randf_range(float(ds[0]), float(ds[1]))
	var st: Array = g["staerke_nah"] if _donner_s <= float(g["donner_nah_bis"]) else g["staerke_fern"]
	return rng.randf_range(float(st[0]), float(st[1]))

func _on_blitz(staerke: float) -> void:
	var g: Dictionary = daten()["gewitter"]
	var dp: Array = g["donner_pegel"]
	donner.append([Time.get_ticks_msec() + int(_donner_s * 1000.0), lerpf(float(dp[0]), float(dp[1]), clampf(staerke, 0.0, 1.0)),
		"thunder_near" if _donner_s <= float(g["donner_nah_bis"]) else "thunder"])

func _donnern(now: int) -> void:
	for e in donner.duplicate():
		if now >= int(e[0]):
			donner.erase(e)
			var kl = get_node_or_null("/root/Klang")
			if kl: kl.effekt(String(e[2]), float(e[1]))

# ---------------------------------------------------------------- Bau (einmal, beim ersten Regen)
func _feld_shader(datei: String, tausch: Array) -> Shader:
	var code := (load(WFX + "shaders_3d/" + datei) as Shader).code
	for t in tausch:
		assert(code.contains(String(t[0])), "Wetter: R8 %s ohne „%s“" % [datei, t[0]])
		code = code.replace(String(t[0]), String(t[1]))
	var sh := Shader.new()
	sh.code = code
	return sh

func _feld(mesh: Mesh, sh: Shader) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.top_level = true
	mi.mesh = mesh
	mi.custom_aabb = AABB(Vector3(-100000, -100000, -100000), Vector3(200000, 200000, 200000))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var m := ShaderMaterial.new()
	m.shader = sh
	m.render_priority = 1   # nach der Tusche (kamera.gd), sonst liegen Linien auf dem Regen
	mi.material_override = m
	add_child(mi)
	return mi

func _baue(d: Dictionary) -> void:
	var Feld = load(WFX + "layers_3d/wfx_field_3d.gd")
	if regen_mi == null:
		var r: Dictionary = d["regen"]
		# R8 rain: Feld um die Bildmitte am Boden statt um die Kamera; der Wind verschiebt über einen Weg (wind_weg), damit eine Böe die
		# Tropfen nicht springen lässt (vel * TIME); schmal wie im Bild (rechtwinklige Kamera, keine Ferne); Licht ganz nach dem Ort
		var sh := _feld_shader("rain.gdshader", [
			["uniform float scene_light = 1.0;", "uniform float scene_light = 1.0;\nuniform vec3 mitte = vec3(0.0);\nuniform vec3 wind_weg = vec3(0.0);\nuniform vec4 ort_feld = vec4(-1e5, -1e5, 1e5, 1e5);\nuniform float rand_m = 0.0;"],
			["+ vel * TIME;", "+ vec3(0.0, -fall, 0.0) * TIME + wind_weg;"],
			["wfx_wrap(b, cam,", "wfx_wrap(b, mitte,"],
			["float w = max(w0, dist * 0.0024);", "float w = w0;"],
			["wfx_edge(p, cam, area)", "wfx_edge(p, mitte, area) * wetter_sicht(p, ground, -INV_VIEW_MATRIX[2].xyz)"],
			["void vertex() {", "uniform sampler2D nebel_karte : filter_linear, repeat_disable;\nuniform float nebel_an = 0.0;\n// der Boden, vor dem der Tropfen im Bild steht (Blick der Kamera bis zum Boden): nur über dem Ort, und so viel, wie dort zu\n// sehen ist (505 Nebel: 1 nie gesehen); sonst hellte der Regen das Schwarz ohne Quelle auf\nfloat wetter_sicht(vec3 p, float boden, vec3 d) {\n\tvec3 q = p + d * ((boden - p.y) / min(d.y, -0.01));\n\tfloat innen = step(ort_feld.x, q.x) * step(ort_feld.y, q.z) * step(q.x, ort_feld.z) * step(q.z, ort_feld.w);\n\tfloat n = nebel_an * texture(nebel_karte, (q.xz - ort_feld.xy + vec2(rand_m)) / (ort_feld.zw - ort_feld.xy + vec2(2.0 * rand_m))).r;\n\treturn innen * (1.0 - n);\n}\n\nvoid vertex() {"],
			["mix(1.0, scene_light, 0.45)", "scene_light"]])
		regen_mi = _feld(Feld.build_mesh(int(r["zahl"]), 1), sh)
		regen_mi.name = "Regen"
		var m := regen_mi.material_override as ShaderMaterial
		m.set_shader_parameter("density", float(r["dichte"]) * quality)
		m.set_shader_parameter("speed", float(r["tempo"]))
		m.set_shader_parameter("drop_length", float(r["laenge"]))
		m.set_shader_parameter("drop_width", float(r["breite"]))
		m.set_shader_parameter("color", farbe(r["farbe"]))
		m.set_shader_parameter("area", float(r["feld"]))
		m.set_shader_parameter("height", float(r["hoehe"]))
	if ringe_mi == null and gebiet:
		var g: Dictionary = d["ringe"]
		var maske := _wasser_maske(g["wasser"])
		if maske:
			# R8 ripples: Ringe nur auf dem Wasser (Maske aus den Kacheln wie der Nachtnebel), um die Bildmitte
			var sh := _feld_shader("ripples.gdshader", [
				["uniform float scene_light = 1.0;", "uniform float scene_light = 1.0;\nuniform vec3 mitte = vec3(0.0);\nuniform sampler2D ort_maske : filter_linear, repeat_disable;\nuniform vec2 ort_groesse = vec2(1.0);"],
				["varying float v_life;", "varying float v_life;\nvarying vec2 v_xz;"],
				["vec3 cam = INV_VIEW_MATRIX[3].xyz;", "vec3 cam = mitte;"],
				["VERTEX = p +", "v_xz = p.xz;\n\tVERTEX = p +"],
				["mix(1.0, scene_light, 0.5)", "scene_light"],
				["ALPHA = clamp((ring", "ALPHA = step(0.5, texture(ort_maske, v_xz / ort_groesse).r) * clamp((ring"]])
			ringe_mi = _feld(Feld.build_mesh(1400, 1), sh)
			ringe_mi.name = "Ringe"
			var m := ringe_mi.material_override as ShaderMaterial
			m.set_shader_parameter("density", float(g["dichte"]) * quality)
			m.set_shader_parameter("rate", float(g["takt"]))
			m.set_shader_parameter("ripple_size", float(g["groesse"]))
			m.set_shader_parameter("color", farbe(g["farbe"]))
			m.set_shader_parameter("area", float(g["feld"]))
			m.set_shader_parameter("ort_maske", ImageTexture.create_from_image(maske))
			m.set_shader_parameter("ort_groesse", Vector2(karte.breite, karte.hoehe) * Karte.TS)
	if spritzer == null:
		spritzer = (load(WFX + "layers_3d/splash.gd") as GDScript).new()
		spritzer.name = "Spritzer"
		add_child(spritzer)
		spritzer.call("setup", self)
		var q := spritzer.draw_pass_1 as QuadMesh
		if q and q.material: (q.material as BaseMaterial3D).render_priority = 1
	if blitz == null:
		var g: Dictionary = d["gewitter"]
		blitz = (load(WFX + "layers_3d/lightning.gd") as GDScript).new()
		blitz.name = "Blitz"
		add_child(blitz)
		blitz.call("setup", self)
		var o := blitz.get("omni") as OmniLight3D
		o.omni_range = float(g["licht_reichweite"])
		o.light_color = farbe(g["schein"]).lerp(Color.WHITE, 0.5)
		o.visible = false
		# Zeitgeber des Pakets aus (intensity 0): wann und wo es blitzt, bestimmt _regnen
		blitz.call("apply", {"intensity": 0.0, "color": farbe(g["farbe"]), "glow_color": farbe(g["schein"]), "branches": float(g["aeste"]),
			"bolt_width": float(g["breite"]), "light_energy": float(g["licht"]), "flash": float(g["aufblitz"]), "bolt_chance": 1.0})
		lightning_struck.connect(_on_blitz)
		_blitz_fern = Shader.new()
		_blitz_fern.code = (blitz.get("mat") as ShaderMaterial).shader.code.replace("depth_draw_never,", "depth_draw_never, depth_test_disabled,")
		himmel = DirectionalLight3D.new()
		himmel.name = "Wetterleuchten"
		himmel.light_color = farbe(g["himmel_farbe"])
		himmel.shadow_enabled = false
		himmel.light_energy = 0.0
		himmel.visible = false
		var hr: Array = g["himmel_richtung"]
		himmel.rotation_degrees = Vector3(float(hr[0]), float(hr[1]), 0.0)
		add_child(himmel)

## Wasser je Kachel (Rot 1) für die Ringe; null, wenn der Ort kein Wasser hat
func _wasser_maske(zeichen: Array) -> Image:
	var img := Image.create(karte.breite, karte.hoehe, false, Image.FORMAT_R8)
	var da_ := false
	for r in karte.hoehe:
		for c in karte.breite:
			if karte.zeichen(Vector2i(c, r)) in zeichen:
				img.set_pixel(c, r, Color(1, 0, 0)); da_ = true
	return img if da_ else null

# ---------------------------------------------------------------- Spuren
func _boden(t: Vector2i) -> String:
	var z := karte.zeichen(t)
	return String(karte.kacheln[z]["name"]) if karte.kacheln.has(z) else ""

## der Held: je Tritt eine Spur, wo der Fuß aufsetzt (Phase wie DorfEffekte.tritt)
func _tritt(now: int) -> void:
	if not (held is Held): return
	var h := held as Held
	if h.anim == null or h.tempo_jetzt < 0.15: _tritt_ph = -1.0; return
	var cur := h.anim.current_animation
	if not (cur.begins_with("Gehen") or cur.begins_with("Rennen")): _tritt_ph = -1.0; return
	var ph := Held.schritt_phase(h.anim.get_animation(cur), h.anim.current_animation_position)
	var vor := _tritt_ph
	_tritt_ph = ph
	if vor < 0.0: return
	if not ((vor > 0.8 and ph < 0.2) or (vor < 0.5 and ph >= 0.5)): return
	var links := ph >= 0.25
	var p := h.global_position + h.global_basis.x.normalized() * 0.1 * (-1.0 if links else 1.0)
	var richtung := h.global_position - _tritt_vor if _tritt_vor != Vector3.INF else -h.global_basis.z
	_tritt_vor = h.global_position
	var yaw := rad_to_deg(atan2(richtung.x, richtung.z))
	var anz: int = spuren.marks.size()
	var letzte = spuren.marks.back() if anz > 0 else null
	spuren.stepped(karte.id, p.x / Karte.TS, p.z / Karte.TS, yaw, links, _boden(karte.pos_kachel(p)), draussen, cur.begins_with("Rennen"), now)
	_hoehen_merken(letzte, h.global_position.y)

## Dorfleute hinterlassen auch Spuren (alt 61), nach der Schrittlänge; Tiere nicht
func _leute_spuren(now: int) -> void:
	if leute == null or not is_instance_valid(leute) or spuren.wet < Spuren.WET * 0.5: return
	var weit := float(daten()["spuren"]["leute_weit"])
	for l in leute.get_children():
		if not (l is Leute) or not l.visible or l.daten.has("tier"): continue
		var p: Vector3 = l.global_position
		if p.distance_to(held.global_position) > weit: continue
		var id := l.get_instance_id()
		var v: Vector3 = p - _leute_vor.get(id, p)
		_leute_vor[id] = p
		if v.length() < 0.001: continue
		var letzte = spuren.marks.back() if spuren.marks.size() > 0 else null
		spuren.walked(karte.id, p.x / Karte.TS, p.z / Karte.TS, rad_to_deg(atan2(v.x, v.z)), _boden(karte.pos_kachel(p)), draussen, false, now, str(id))
		_hoehen_merken(letzte, p.y)

## Blut, wo ein Gegner fiel (herde.gd nach dem Sieg)
func blut(at: Vector3, seed: int) -> void:
	if karte == null: return
	var letzte = spuren.marks.back() if spuren.marks.size() > 0 else null
	spuren.blood(karte.id, at.x / Karte.TS, at.z / Karte.TS, Time.get_ticks_msec(), seed)
	_hoehen_merken(letzte, at.y)
	_marken_uhr = 0.0

func _hoehen_merken(letzte, y: float) -> void:
	for i in range(spuren.marks.size() - 1, -1, -1):
		var m = spuren.marks[i]
		if m == letzte or _hoehe.has(m): break
		_hoehe[m] = y

func _marken_zeichnen(now: int) -> void:
	var liste: Array = spuren.on(karte.id, now).filter(func(m): return m.kind != Spuren.DUST)
	var neu := {}
	for m in spuren.marks:
		if _hoehe.has(m): neu[m] = _hoehe[m]
	_hoehe = neu
	var d: Dictionary = daten()["spuren"]
	_zeichne_art(liste.filter(func(m): return m.kind == Spuren.PRINT), false, d, now)
	_blut_waechst = false
	_zeichne_art(liste.filter(func(m): return m.kind == Spuren.BLOOD) if Bedienung.blut_stufe() > 0 else [], true, d, now)   # K1-148: „Blut: Aus“ gilt auch für die Lache

## Fußspuren dunkeln den Boden (multipliziert), Blut ist Farbe auf dem Boden, beleuchtet wie er (nachts dunkel)
func _schicht(blut_: bool, d: Dictionary) -> MultiMeshInstance3D:
	var mi := MultiMeshInstance3D.new()
	mi.name = "Blut" if blut_ else "Fußspuren"
	mi.top_level = true
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE
	mm.mesh = pm
	mi.multimesh = mm
	var mat := ShaderMaterial.new()
	var sh := load(SPUR_SHADER) as Shader
	if blut_:
		var neu := Shader.new()
		neu.code = sh.code.replace("render_mode blend_mul, unshaded,", "render_mode blend_mix, diffuse_lambert, specular_disabled,") \
			.replace("ALBEDO = mix(vec3(1.0), farbe, clamp(a * d.g, 0.0, 1.0));\n\tALPHA = 1.0;", "ALBEDO = farbe;\n\tROUGHNESS = 1.0;\n\tALPHA = clamp(a * d.g, 0.0, 1.0);")
		sh = neu
	mat.shader = sh
	mat.set_shader_parameter("fuss_farbe", farbe(d["fuss_farbe"]))
	mat.set_shader_parameter("blut_frisch", farbe(d["blut_frisch"]))
	mat.set_shader_parameter("blut_alt", farbe(d["blut_alt"]))
	mi.material_override = mat
	mi.custom_aabb = AABB(Vector3(-1000, -100, -1000), Vector3(2000, 200, 2000))
	add_child(mi)
	return mi

## so hoch liegt die Spur über dem Boden des Gefallenen; K1-148: der Höhlenboden (hoehle.py) ist bis 3 cm uneben und verschluckte die Lache
func _ueber_boden(blut_: bool, d: Dictionary) -> float:
	if not blut_: return float(d["ueber_boden"])
	return float(d["ueber_boden"]) + float(d["blut_ueber_spur"]) + (float(d["blut_hoehle_hoch"]) if licht and licht.hoehle else 0.0)

func _zeichne_art(liste: Array, blut_: bool, d: Dictionary, now: int) -> void:
	var mi: MultiMeshInstance3D = blutlachen if blut_ else marken
	if liste.is_empty():
		if mi: mi.visible = false
		return
	if mi == null:
		mi = _schicht(blut_, d)
		if blut_: blutlachen = mi
		else: marken = mi
	var mm := mi.multimesh
	mm.instance_count = liste.size()
	var fuss: Array = d["fuss"]; var bl: Array = d["blut"]
	for i in liste.size():
		var m = liste[i]
		var y: float = float(_hoehe.get(m, held.global_position.y))
		var z := RandomNumberGenerator.new()
		z.seed = int(m.seed) * 7919 + 13
		var gross := Vector3(float(fuss[0]) * (-1.0 if m.left else 1.0), 1.0, float(fuss[1]))
		var dreh: float = deg_to_rad(float(m.yaw)) + PI
		if blut_:
			# Chef 10.12., 19:55 (Fleck „aus dem Nirgendwo“): die Lache läuft vom Gefallenen aus, statt aufzuploppen
			var lauf := clampf(float(now - m.at) / (float(d["blut_laeuft_s"]) * 1000.0), 0.0, 1.0)
			if lauf < 1.0: _blut_waechst = true
			var g := z.randf_range(float(bl[0]), float(bl[1])) * lerpf(float(d["blut_anfang"]), 1.0, 1.0 - pow(1.0 - lauf, 2.0))
			gross = Vector3(g, 1.0, g * z.randf_range(0.7, 1.0))
			dreh = z.randf() * TAU
		var b := Basis(Vector3.UP, dreh) * Basis.from_scale(gross)
		mm.set_instance_transform(i, Transform3D(b, Vector3(float(m.x) * Karte.TS, y + _ueber_boden(blut_, d), float(m.y) * Karte.TS)))
		var deck: float = m.alpha(now) * float(d["blut_deckung"] if blut_ else d["fuss_deckung"])
		var trocken := clampf(m.age(now) / float(d["blut_trocknet"]), 0.0, 1.0)
		mm.set_instance_custom_data(i, Color(1.0 if blut_ else 0.0, deck, trocken, z.randf()))
	mi.visible = true
