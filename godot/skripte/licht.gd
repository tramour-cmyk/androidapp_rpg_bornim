class_name Licht
extends Node3D
# 348.6: Sonne mit Schatten, Umgebung, Tag und Nacht (wie Probe Build 11); nachts tragen Laternen, Fenster und Fackel.

signal nacht_geaendert(k: float)

var sonne: DirectionalLight3D
var env: Environment
var welt: WorldEnvironment
var belichtung := CameraAttributesPractical.new()   # 1303: nur in der Höhle an der Welt
var nacht := 0.0
var ziel := 0.0
var herd := true                       # 399.5 Grundriss mit Kamin (alt hasHearth)
var hoehle := false                    # 492 Hoehle: wie innen, aber fern der Quellen fast schwarz (alt MapLight ambient CAVE)
var hoehle_umgebung := HOEHLE_UMGEBUNG   # 492 Pruefer 08.11., 19:29 (Waende hell lila ohne Quelle): fuer die Bildreihe B umstellbar
var hoehle_farbe := Color(0.5, 0.56, 0.62)   # 492 B (Chef 08.11., 21:46 „492b“): kalt, kaum blau wie alt MapGrade CAVE
var innen := false                     # 399.1 Grundriss: Licht aus Kamin, Kerzen, Fenstern; die Sonne nur als schwacher Rest von oben

# 348.6 Runde 11 (Chef 25.10., 12:12: Sonnenstand und Schatten falsch, neu kurz nach rechts statt alt lang nach links unten):
# drei Staende wie MapSun.Stand (Schattenrichtung auf der Karte, x Osten, z Sueden; Laenge je Meter Hoehe), gewechselt nur an
# einem Schnitt (Kartenwechsel). ALT wie das alte Spiel (mittags Sonne im Norden), NATUR mittags von Sued-Suedwest (Chefsache 3486-sonne)
enum Stand { MORGEN, MITTAG, ABEND }
# 348.9 (3489 1 a): am Rechner gegen die alten Bilder geeicht (tools/vglmass.py, Messlatte Mittel ±5 %, Streuung bis +25 %)
const TAG_SONNE := 0.455
const TAG_UMGEBUNG := 0.275
const TAG_KONTRAST := 0.87
const TAG_SAETTIGUNG := 0.95
const MOND := 0.07          # Mond flach, sonst schwarze Schatten (alt nachts 28/15, p10 16)
const NACHT_UMGEBUNG := 0.75
const NACHT_KONTRAST := 0.96   # unter 1 hebt das Schwarz an
const TIEF_UMGEBUNG := 1.1     # Morgen, Abend: Fronten im Schatten, Himmel traegt mehr
const DAEMMERUNG_UMGEBUNG := 0.18
# 1303 (Chef 16.11., 13:08 „das sieht gut aus“): Höhle heller über die Belichtung der Kamera vor dem Bildpuffer statt Helligkeit
# ×2,1 nach dem Tonemapping (492, HOEHLE_HELL); die alte Hebung zog im Renderer mobile die groben Stufen des Puffers zu roten und
# gelbgrünen Flecken auf (Lauf 508). Lauf 519: ×5 so hell wie die alte Hebung (Mittel mit Fackel Halle 4,6→5,1, Lager 6,2→5,6,
# Gang 6,6→7,2), glatter Verlauf, Fackel ohne Überstrahlen
const HOEHLE_BELICHTUNG := 5.0
const HOEHLE_UMGEBUNG := 0.12   # 492 B (Chef 08.11., 21:46 „492b“: Fassung B fuer die ganze Hoehle; vorher 0,3 hell lila ohne Quelle); 492: alt CAVE 0,05 gegen Raum mit Herd nachts 0,13; Lauf 1 bei 0,12 (Pruefer: fern der Lichter gar nichts, keine Umrisse)
const INNEN_TAG := 0.34        # 399.5 Grundriss: Umgebung am Tag und nachts
const INNEN_NACHT_KONTRAST := 0.93   # Lauf 5 (Nacht in % des Tags, alt 44–64): Kontrast 0,87 → 78–84, 0,96 mit Umgebung 0,16 → 40–56
const INNEN_TAG_OHNE_HERD := 0.75   # wie alt MapLight ambient: ohne Feuer am Tag doppelt so hell (Tempel Lauf 2: Mittel 34, alt 51; Lauf 8 bei 0,55: 41,5)
const INNEN_NACHT_OHNE_HERD := 0.46   # Pruefer Lauf 7 (Tempel nachts: Baenke 19-26, alt 25-48; ohne Feuer kein Licht in der Raummitte); Lauf 8 bei 0,34: Mittel 27,3, alt 33
const INNEN_NACHT := 0.24      # Lauf 4 misst neu (Stimmung innen jetzt wie alt). Lauf 1: nachts 37–48 % des Tags (alt 44–64 %), Waende fast schwarz; Lauf 3 Stufen 0,34/0,45/0,6: 44/47/50 %
const ALT := [[Vector2(-1.0, -0.2), 1.2], [Vector2(0.15, 1.0), 0.35], [Vector2(1.0, -0.2), 1.2]]
const NATUR := [[Vector2(-1.0, -0.3), 1.2], [Vector2(0.35, -1.0), 0.6], [Vector2(1.0, -0.3), 1.2]]
static var bahn := NATUR   # Chef 25.10., 12:25 (3486-sonne): wie in der Natur
static var stand := Stand.MITTAG
static var zur_sonne := Vector3(0, 1, 0)
static var nach_licht: Array[ShaderMaterial] = []   # werten das Licht selbst aus (Tusche nach dem Licht, toon kontur)
# 1270.4 (Chef 16.11., 17:32: 👍 auf den Film, Archiv „1270.4, Glühen und Höhlenlicht“): Glühen ab Grafikstufe Hoch (698); nur was
# heller ist als die Schwelle (Flammen, Glut, Kristalle, Pilze, Augen; in der Höhle durch die Belichtung 1303 mehr) bekommt einen
# Schein, angestrahlter Stahl, Leder, Stoff nicht (Signatur 3). Gilt für Welt und Kampfort (WorldEnvironment in der Gruppe
# „grafik_gluehen“, Grafik.setze schaltet beim Wechsel der Stufe mit). Bildlauf --glow1270=0/1 zwingt aus/an (Vergleichsfilm;
# --gluehen gehört den Glühwürmchen 514).
const GLUEHEN_SCHWELLE := 0.9     # Abgleich am Rechner: 1,0 zeigt im Renderer mobile nichts; 0,5 ließ das angestrahlte Hemd des Helden an der Fackel glühen (Homer 16.11., Signatur 3), 0,3 hebt Rauch und Boden
const GLUEHEN_KRAFT := 1.3
static var gluehen_zwang := -2    # -2 Argumente noch nicht gelesen, -1 nach der Grafikstufe, 0/1 Bildlauf

## 2127: beleuchtetes Standardmaterial matt nach Lambert; Burley (Vorgabe) bekommt im Renderer mobile (lavapipe) von Sonne und Mond
## kein Licht (Godot 4.7.2 scene_forward_lights_inc.glsl Z. 232–238), nach der Formel ist es hier gleich Lambert
static func matt(m: StandardMaterial3D) -> StandardMaterial3D:
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	return m

static func gluehen_an() -> bool:
	if gluehen_zwang == -2:
		gluehen_zwang = -1
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--glow1270="): gluehen_zwang = 1 if a.substr(11) == "1" else 0
	return gluehen_zwang == 1 if gluehen_zwang >= 0 else Grafik.gluehen()

static func setze_gluehen(e: Environment) -> void:
	var an := gluehen_an()
	e.glow_enabled = an
	if not an: return
	e.glow_normalized = false
	for i in 7: e.set_glow_level(i, 1.0 if i in [1, 2, 3, 4] else 0.0)
	e.glow_intensity = GLUEHEN_KRAFT
	e.glow_strength = 1.0
	e.glow_bloom = 0.0                       # kein Schleier über allem, nur über dem Hellen
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	e.glow_hdr_threshold = GLUEHEN_SCHWELLE
	e.glow_hdr_scale = 2.0
# 348.9 (Chefrunde 25.10., 13:26, 3489 1 a): Stimmung wie MapGrade im alten Spiel, ueber dem Bild, unter der Leiste:
# Toenung multipliziert (Tag fast weiss, Daemmerung violett, Nacht blau), Raender dunkler (MapGrade.apply)
const STIMMUNG := """shader_type canvas_item;
render_mode blend_mul, unshaded;
uniform vec3 toenung = vec3(1.0);
uniform float anteil = 0.0;
uniform float rand = 0.0;
void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r2 = clamp(dot(d, d) / 2.0, 0.0, 1.0);
	float v = 1.0 - rand * smoothstep(0.0, 1.0, (r2 - 0.25) / 0.75);
	COLOR = vec4((vec3(1.0 - anteil) + anteil * toenung) * v, 1.0);
}
"""
var stimmung: ShaderMaterial

# zur Sonne (Welt), fuer Materialien, die das Licht selbst auswerten (Busch-Tusche)
static func richtung() -> Vector3: return zur_sonne
## 1630 (Chef 18.11., 09:00, Erweiterung von 1211): Lichtquellen richten sich nach der Dunkelheit am Ort, nicht nach der Uhr; in der
## Höhle ist es immer dunkel (alt MapLight dark = 1.0 in CAVE), sonst nach der Nacht
static func dunkel_am_ort(art: String, nacht_k: float) -> float: return 1.0 if art == "CAVE" else nacht_k

static func stand_um(minute: int) -> Stand:
	var h := posmod(minute, 24 * 60) / 60
	return Stand.MORGEN if h < 10 else (Stand.MITTAG if h < 15 else Stand.ABEND)

func setze_stand(s: Stand) -> void:
	stand = s
	var b: Array = bahn[s]
	var h: Vector2 = (b[0] as Vector2).normalized()
	var e := atan(1.0 / float(b[1]))                     # Hoehe der Sonne aus der Schattenlaenge
	var fall := Vector3(h.x * cos(e), -sin(e), h.y * cos(e))   # Licht faellt in Schattenrichtung und nach unten
	zur_sonne = -fall
	sonne.look_at_from_position(Vector3.ZERO, fall, Vector3.UP if absf(fall.y) < 0.99 else Vector3.FORWARD)
	for m in nach_licht: m.set_shader_parameter("licht_dir", zur_sonne)
	if env: stelle(nacht)

func _ready() -> void:
	name = "Licht"
	sonne = DirectionalLight3D.new()
	sonne.shadow_enabled = true
	sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sonne.directional_shadow_max_distance = 20.0
	sonne.shadow_blur = 1.5
	sonne.shadow_normal_bias = 1.2
	add_child(sonne)
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.8
	env.adjustment_contrast = 1.06
	setze_gluehen(env)     # 1270.4 ab Grafikstufe Hoch
	welt = WorldEnvironment.new()
	welt.add_to_group("grafik_gluehen")
	welt.environment = env
	add_child(welt)
	var ebene := CanvasLayer.new()
	ebene.layer = 0   # ueber der Welt, unter der Steuerung (Ebene 1)
	var flaeche := ColorRect.new()
	flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	flaeche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = STIMMUNG
	stimmung = ShaderMaterial.new()
	stimmung.shader = sh
	flaeche.material = stimmung
	ebene.add_child(flaeche)
	add_child(ebene)
	for a in OS.get_cmdline_user_args():
		if a == "--sonne=alt": bahn = ALT
	setze_stand(stand)
	stelle(0.0)

# 539 (Game.daylight): Tageslicht nach der Uhr, 7–19 Uhr ganz, 19–21 Uhr Abenddaemmerung, 5–7 Uhr Morgendaemmerung, sonst Nacht;
# nacht = 1 − Tageslicht (Game.isNight bei Tageslicht unter 0,35)
static func nacht_um(minuten: int) -> float:
	var m := posmod(minuten, 24 * 60)
	var tag := 0.0
	if m >= 7 * 60 and m < 19 * 60: tag = 1.0
	elif m >= 19 * 60 and m < 21 * 60: tag = 1.0 - (m - 19 * 60) / 120.0
	elif m >= 5 * 60 and m < 7 * 60: tag = (m - 5 * 60) / 120.0
	return 1.0 - tag

const NACHT_AB := 0.65                       # 539 Game.isNight: Tageslicht unter 0,35
func ist_nacht() -> bool: return nacht > NACHT_AB

func umschalten() -> void:
	ziel = 0.0 if ziel > 0.5 else 1.0

func stelle(k: float) -> void:
	nacht = k
	var t := clampf((0.5 - k) / 0.28, -1.0, 1.0)
	var daemmerung := (1.0 - t * t) * (1.0 - t * t)   # wie MapGrade: am staerksten bei halbem Tageslicht
	var tief: float = 1.0 if stand == Stand.MITTAG else TIEF_UMGEBUNG   # Morgen, Abend: Fronten im Schatten, Himmel traegt mehr (alt Kirche 56/58)
	# Runde 11 (Chef 25.10., 12:12: neu viel zu hell, zu freundlich): Tag aufs alte Bildmittel geeicht (Markt alt 67, Streuung 21; neu war 87/44)
	sonne.light_energy = lerpf(TAG_SONNE, MOND, k)
	sonne.light_color = Color(1.0, 0.94, 0.82).lerp(Color(0.7, 0.76, 0.95), k).lerp(Color(1.0, 0.7, 0.45), 0.6 * daemmerung)   # Daemmerung warm braun wie alt (R−B +26), nicht rosa (Helfer r13)
	env.ambient_light_color = Color(0.62, 0.66, 0.75).lerp(Color(0.26, 0.34, 0.55), k).lerp(Color(0.58, 0.5, 0.42), 0.6 * daemmerung)
	env.ambient_light_energy = lerpf(TAG_UMGEBUNG * tief, NACHT_UMGEBUNG, k) + DAEMMERUNG_UMGEBUNG * daemmerung
	env.adjustment_contrast = lerpf(TAG_KONTRAST, NACHT_KONTRAST, k)
	env.adjustment_saturation = lerpf(TAG_SAETTIGUNG, 0.45, k) + 0.1 * daemmerung   # nachts blasser und blau wie alt
	env.background_color = Color(0.36, 0.42, 0.34).lerp(Color(0.03, 0.04, 0.08), k)
	env.adjustment_brightness = 1.0
	welt.camera_attributes = null   # 1303: nur die Höhle belichtet länger (unten)
	if innen:
		# 399.5 wie alt (MapLight ambient INTERIOR, mit Herd 0,13 nachts bis 0,31 am Tag): kein Himmel ueber dem Raum, nur ein
		# warmer Rest; hell wird es durch Kamin, Kerzen und das Tageslicht der Fenster (raumlicht.gd)
		sonne.light_energy = 0.0
		env.ambient_light_color = Color(0.62, 0.56, 0.5).lerp(Color(0.4, 0.42, 0.55), k)
		env.ambient_light_energy = lerpf(INNEN_TAG if herd else INNEN_TAG_OHNE_HERD, INNEN_NACHT if herd else INNEN_NACHT_OHNE_HERD, k)
		env.background_color = Color(0.0, 0.0, 0.0)
		# alt MapGrade.of INTERIOR: die Stimmung im Raum haengt nicht an der Uhr (mit Herd warm FFE8C8 0,45, ohne F0EAE0 0,35, Rand
		# 0,2); Saettigung bleibt wie am Tag, der Kontrast steigt nachts nur bis INNEN_NACHT_KONTRAST. Lauf 3: die Nacht von draussen (blau, Rand 0,32, Saettigung 0,45)
		# drueckte den Raum auf 50 % des Tags, mehr Grundlicht half kaum
		env.adjustment_contrast = lerpf(TAG_KONTRAST, INNEN_NACHT_KONTRAST, k)
		env.adjustment_saturation = TAG_SAETTIGUNG
		var f := Color8(0xFF, 0xE8, 0xC8) if herd else Color8(0xF0, 0xEA, 0xE0)
		stimmung.set_shader_parameter("toenung", Vector3(f.r, f.g, f.b))
		stimmung.set_shader_parameter("anteil", 0.45 if herd else 0.35)
		stimmung.set_shader_parameter("rand", 0.2)
		if hoehle:
			# 492 alt MapLight.ambient CAVE (0,05; 0,05; 0,075): „away from visible sources nearly black, only outlines“ (13e.6), Tag und
			# Nacht gleich; MapGrade CAVE: kalt, etwas gruen (D0ECDC, Anteil 0,5, Rand 0,26)
			env.ambient_light_color = hoehle_farbe
			env.ambient_light_energy = hoehle_umgebung
			# Abgleich 492 (Lauf 1 gemessen: ein Drittel des Bildes genau 15/16/15, alt 0; Kontrast 0,87 hob Schwarz auf 16,6 und
			# druckte das Licht): Schwarz bleibt schwarz wie alt (alt p50 3–5, neu 16); dafuer heller wie alt (alt p90 30–43, neu
			# ohne Hebung 13–15): heller über die Belichtung der Kamera (1303, HOEHLE_BELICHTUNG)
			env.adjustment_contrast = 1.0
			belichtung.exposure_multiplier = HOEHLE_BELICHTUNG
			welt.camera_attributes = belichtung
			var g := Color8(0xD0, 0xEC, 0xDC)
			stimmung.set_shader_parameter("toenung", Vector3(g.r, g.g, g.b))
			stimmung.set_shader_parameter("anteil", 0.5)
			stimmung.set_shader_parameter("rand", 0.26)
	else: toene(1.0 - k)
	_tuch_basis = [sonne.light_energy, env.ambient_light_energy, env.adjustment_saturation]
	tuch()
	schwarz_fuss()
	nacht_geaendert.emit(k)

## W3 (Quelle 10.12.; alt drawRain „a grey veil: the colours drain under the rain“): im Regen draußen weniger Sonne, Umgebung und
## Farbe (Wetter.truebe, daten/wetter.json „truebe“); skripte/wetter.gd ruft es, während der Regen kommt und geht
var _tuch_basis := []
func tuch() -> void:
	if _tuch_basis.is_empty(): return
	sonne.light_energy = float(_tuch_basis[0]) * (1.0 - Wetter.truebe("sonne"))
	env.ambient_light_energy = float(_tuch_basis[1]) * (1.0 - Wetter.truebe("umgebung"))
	env.adjustment_saturation = float(_tuch_basis[2]) * (1.0 - Wetter.truebe("saettigung"))

## 505 Lauf 2 (Chef 16:12, Zu 505, zweiter Durchgang (1): „nie gesehen“ wirklich schwarz, Wert 0): Kontrast unter 1 hebt Schwarz
## nach dem Tonemapping auf 0,5 (1 − Kontrast) (Tag 0,87: 16,6 von 255), auch den Nebel, die Tusche und das Randdunkel.
## Pruefer 17:21 an der Probe am Rechner: an allen Nebelkanten Saeume in einem Kanal (0, 18, 0): die erste Fassung zog den Fuss je
## Kanal auf 0 und lief mit Steigung 2,9 zurueck, ein dunkles Gruen (0; 0,03; 0) wurde so (0, 19, 0). Jetzt bleibt der Kontrast der
## Umgebung 1 und die Farbkorrektur (je Kanal) macht ihn nach: oberhalb KNIE genau wie Kontrast k (0,5 + (v − 0,5) k), darunter
## gerade auf 0 (Steigung 1,4 bei k 0,87); nichts wird abgeschnitten, Schwarz bleibt 0
const KNIE := 0.12
var kontrast := 1.0   # gewollter Kontrast (stelle); die Umgebung selbst steht auf 1, wenn er unter 1 liegt
var fuss_bei := -1.0
func schwarz_fuss() -> void:
	var k := env.adjustment_contrast
	if k < 1.0: env.adjustment_contrast = 1.0
	kontrast = k
	if absf(k - fuss_bei) < 0.002: return
	fuss_bei = k
	if k >= 1.0:
		env.adjustment_color_correction = null
		return
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_LINEAR
	var knie := 0.5 + (KNIE - 0.5) * k
	var hell := 0.5 + 0.5 * k
	g.set_offset(0, 0.0); g.set_color(0, Color(0, 0, 0))
	g.set_offset(1, 1.0); g.set_color(1, Color(hell, hell, hell))
	g.add_point(KNIE, Color(knie, knie, knie))
	var t := GradientTexture1D.new()
	t.gradient = g
	t.width = 1024
	env.adjustment_color_correction = t

# MapGrade.of fuer das Dorf (daylight 1 Tag, 0,5 Daemmerung, 0 Nacht); Wald und Hoehle beim Bau je Ort
func toene(tag: float) -> void:
	var t := clampf((tag - 0.5) / 0.28, -1.0, 1.0)
	var daemmerung := (1.0 - t * t) * (1.0 - t * t)
	var dunkel := clampf((0.35 - tag) / 0.35, 0.0, 1.0)
	var farbe := Color8(0xFF, 0xFC, 0xF4).lerp(Color8(0xE4, 0xCC, 0xF0), daemmerung).lerp(Color8(0xD8, 0xDC, 0xF4), dunkel)
	stimmung.set_shader_parameter("toenung", Vector3(farbe.r, farbe.g, farbe.b))
	stimmung.set_shader_parameter("anteil", minf(0.25 + 0.35 * daemmerung + 0.2 * dunkel, 1.0))
	stimmung.set_shader_parameter("rand", minf(0.18 + 0.1 * daemmerung + 0.14 * dunkel, 1.0))

func _process(dt: float) -> void:
	if nacht != ziel: stelle(move_toward(nacht, ziel, dt / 1.5))
