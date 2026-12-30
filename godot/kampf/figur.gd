# 348.7: eine Figur am Kampfort: Modell (Wolf aus tools/blender348/wolf.py, Held aus rig.py), Platz, Bewegungen zu den
# Meldungen: Stehen, Hocke beim angesagten Sprung, Sprung oder Biss zum Ziel und zurück, Treffer, Ausweichen, Sturz, Tod.
extends Node3D

const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
# Schlagzeiten (SkirmishScreen.kt): Biss eines Tiers mit Anlauf 1,0 s, Hieb 0,8 s, Stich 0,6 s
const BEAST_LUNGE_MS := 1000
const BLOW_MS := 800
const STAB_MS := 600
const GLIDE_S := 0.4
const HERO_R := 0.3          # 348.7: halbe Breite eines Menschen am Boden
const HERO_REACH := 0.75     # 348.7: Arm und Klinge vor dem eigenen Rand bis zum Rand des Ziels
## 348.7 (Helfer Lauf 126: drehte 110 ms nach dem Aufschlag um, Rückweg zischte durch): Halt bis 0,68 des Hiebs wie im alten
## MARS (SkirmishScreen.kt STEP_HOLD, STEP_BACK), dann rückwärts zurück, das Gesicht zum Gegner
const STEP_HOLD := 0.42
const STEP_BACK := 0.68
## Helfer Runde 2 (Rückweg 0,5 s wirkte schnell: bis 6,3 m, 12 m/s): rückwärts 7,5 m/s, 0,5 bis 0,9 s (Runde 3: 1,6 m/s
## brauchte 3,9 s, er „blieb stehen“); dauert er über SAY_MS hinaus, wartet die nächste Meldung (busy_ms)
const HERO_BACK_S := 0.5
const HERO_BACK_MAX_S := 0.9
const HERO_BACK_MPS := 7.5
## Gehen der Heldin (held.glb) bei Tempo 1 in m/s und wie schnell es rückwärts höchstens läuft (sonst trippelt sie)
const WALK_MPS := 1.4
const WALK_MAX := 2.5
## Wie lange der letzte Schlag samt Rückweg dauert (ms), kampfort.gd wartet darauf
var busy_ms := 0
var anlauf_ms := 0          # 399.2: so lange läuft es beim letzten Biss an, bevor es zubeißt (kampfort.gd: wer Platz macht, wartet)
const FALL_MS := 900
const FADE_MS := 600
const WOLF_COATS := ["grau", "dunkel", "rost", "asche"]
## 348.9 Entwurf: ERSATZ=boar zeigt das Wolfsrudel mit einem anderen Vierbeiner (Modell und Größe, Regeln bleiben die des Wolfs)
## 348.12f: ERSATZ=kaufwolf, der gekaufte Wolf (kaufwolf.py, Janpec) mit unseren vier Fellen, Probe neben unserem Wolf
const ERSATZ_FELLE := {"boar": ["dunkel", "grau", "rost"], "giant_rat": ["braun", "grau", "schwarz"], "giant_bat": ["braun", "schwarz", "grau"],
		"kaufwolf": ["grau", "dunkel", "rost", "asche"]}
## Bewegungen eines Vierbeiners, die beim Wolf anders heißen (wildschwein.py: Hauerstoß statt Biss, Rammen statt Sprung)
## Kopfhöhe (Ohrspitzen) und Bodenschatten (Breite, Länge, Mitte vor dem Ursprung) des Ersatzes in Modellmetern (Ratte Runde 2:
## Balken 200 px über der Ratte, Schatten größer als das Tier)
const ERSATZ_KOPF := {"giant_rat": 0.4, "giant_bat": 0.98, "kaufwolf": 1.06, "kauf_egel": 0.45, "kauf_schnecke": 0.85}     # Kaufwolf: Ohren 1,175 m (unser Wolf 1,24 m bei 1,12)
const ERSATZ_SCHATTEN := {"giant_rat": [0.3, 0.85, -0.08], "giant_bat": [0.9, 0.5, -0.04]}
## Ersatz ohne Umgebungsvariable (Prüf-APK: Probekampf „Ratten“ setzt giant_rat); ERSATZ geht vor
static var ersatz_art := ""
static func ersatz() -> String:
	return OS.get_environment("ERSATZ") if OS.has_environment("ERSATZ") else ersatz_art
## 494 (Wochenziel 03.11. Reihe 3): Vierbeiner mit eigenen Regeln (tabellen.json, MARS allgemein), im Bild wie der Wolf: Körper,
## Schatten, Kopfhöhe, Größe aus dem Kaufmodell (ersatz_art „kauf_<tier>“, aufruf.gd)
const VIERBEINER := ["wolf", "boar", "giant_centipede", "stirge", "ochre_jelly", "giant_rat", "giant_bat"]     # Hundertfüßer, Riesenegel, Säureschnecke (494): langer Körper am Boden wie ein Vierbeiner; Ratte, Fledermaus mit eigenen Regeln wie bisher als Ersatz des Wolfs
static func vier(fi) -> bool:
	return fi != null and fi.monster != null and Mars.koerper_of(fi.monster) in VIERBEINER     # 577: nach dem Körper
## 553 (Chef 04.11., 00:26, Build 249: „Was ist das für ein graues Tier??????“ im Flüsterwald): ersatz_art ist eine für alle
## Figuren; jeder Streuner der Karte und jeder Kampfbeginn setzt sie neu (aufruf.gd gegner). Die Figur las sie laufend, also nahm
## eine Kartenratte nach dem nächsten Wolf dessen Maße (Wenden, Absetzen, Kopf) und ein Wolf nach der nächsten Ratte deren
## doppelte Größe. Jetzt merkt sich jede Figur beim Aufbau, welches Tier sie ist, und ihren Maßstab.
var _art_fest := ""
var _art_da := false
func _mein_ersatz() -> String:
	if not _art_da:
		_art_fest = ersatz()
		_art_da = true
	return _art_fest
## 348.7 Grimmzahn: im Probekampf „Grimmzahn“ trägt der Wolf „grimm“ dessen Modell (Regeln noch die des Wolfs)
const GRIMM := "grimm"
## Größe im Modell gegen den Wolf (Knotenmaßstab der .glb, wolf.py ART=dire_wolf): Schatten, Kopf, Mitte wachsen mit, das Modell nicht noch einmal
const ART_GROESSE := {"dire_wolf": 1.75, "giant_rat": 0.6 / 0.3}
## 348.7: die drei Goblins aus goblin.py (Krummsäbel und Schild mit Wams und Fell, Handbeil mit Kappe, zwei Klingen mit Helm)
const GOBLIN_KITS := ["leder", "kappe", "helm"]
## 348.7 Goblin-Späher (goblin.py ART=goblin_archer): Wams und Kapuze, Kappe und Fell, Wams und Fell; Kurzbogen links
const SCOUT_KITS := ["kapuze", "kappe", "fell"]
## 348.7 Goblin-Schamane (goblin.py ART=goblin_shaman): rußschwarze Robe, Fellumhang, beides; Stab mit Schädel links (Runde 4, Chef 26.10.: Hände getauscht).
## MARS hat noch keinen Schamanen: die Probe „Schamanen“ zeigt Goblins mit seinem Aussehen (ersatz_art), Regeln des Goblins
const SHAMAN := "goblin_shaman"
const SHAMAN_KITS := ["robe", "fell", "beides"]
## 348.7 Kobold (goblin.py ART=kobold): Speer und Kappe, Speer und Schild, Dolch und Fell; MARS hat noch keinen Kobold:
## die Probe „Kobolde“ zeigt Goblins mit seinem Aussehen (ersatz_art), Regeln des Goblins
const KOBOLD := "kobold"
const KOBOLD_KITS := ["kappe", "schild", "fell"]
## 348.12 Grak (goblin.py ART=hobgoblin_captain, CC0-Gerüst): ein Kit, Großaxt in beiden Händen (waffen.py greataxe-grak, für
## ihn gebaut, Größe 1); in Stehen der Stiel steil vor dem Körper, der Kopf der Axt über der rechten Schulter (ual_lauer.py GRAK_HALT)
const GRAK_KITS := ["hauptmann"]
## 494 Krogg (krogg_gestalt.py, Superheld mit gekauftem Bärenkopf): ein Kit, Morgenstern in der rechten Faust im Modell (Knochen „waffe“)
const KROGG_KITS := ["krogg"]
## 506 Skelett (kaufskelett.py, gekaufter Skelettritter): drei Kits wie MonsterKit.kt skeleton, Waffen und Helm im Modell
const SKELETT := "skeleton"
const SKELETT_KITS := ["schwert", "schild", "speer"]
## 506 Wiedergänger (kaufuntoter.py, gekaufter Evil Undead; ersetzt den Zombie, Regeln des Zombies): drei Kits wie MonsterKit.kt
## zombie (Lumpen, Leichenhemd, rostiges Kettenhemd), Krallen statt Waffe. Der Grabhund (kaufgrabhund.py, ersetzt den Ghul) hat
## eigene Häute in ghoul-info.json wie die Riesenspinne (eigene_haut)
const WIEDERGAENGER := "zombie"
## 995 Grabhund: Selbstleuchten der Augen (Anteil der gemalten Farbe), hell genug für den Schatten, ohne Lichthof
const AUGE_GLUT := 0.7
const WIEDERGAENGER_KITS := ["lumpen", "hemd", "kette"]
## Zweibeiner (Gerüst mit Waffen und Kits in <art>-info.json): Goblin, Späher, Grak, Krogg, Skelett, Wiedergänger
const ZWEI := [Mars.CALLED, Mars.SCOUT, Mars.GRAK, Mars.KROGG, SKELETT, WIEDERGAENGER]
## Kurzbogen wie Dress.bow: 0,58 der Größe des Schützen (waffen.py baut ihn 101 cm, für den Menschen)
## Späher Runde 2 (Prüfer 1: „von der Schulter bis auf Fußhöhe, für einen Kurzbogen groß“): 0,48
const GOB_BOGEN := 0.48 / 1.01
## Runde 3: Waffen und Schild der Goblins gegen die Menschenwaffen (waffen.py) verkleinert
const GOB_WAFFE := 0.8
# 348.13a Probe (Tom: Goblins aufhellen, Prüfer r9: hinterer Goblin hebt sich vom Weg kaum ab): Mindesthelligkeit der Goblins im
# Schatten. Gemessen im selben Augenblick (FILL_REIHE): der Goblin ist dunkler als der Weg, 0,3 verringert den Abstand von 42 auf
# 38, 0,45 auf 36 (von 255) und hebt ihn damit weniger ab; Vorgabe darum 0, Probe GOB_FILL=<Wert>
static var GOB_FILL := float(OS.get_environment("GOB_FILL")) if OS.has_environment("GOB_FILL") else 0.0
static var _boss_fill_wert := -1.0

static func boss_fill() -> float:
	if OS.has_environment("BOSS_FILL"):
		return float(OS.get_environment("BOSS_FILL"))
	if _boss_fill_wert < 0.0:
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://daten/kampfort_licht.json"))
		_boss_fill_wert = float(((j as Dictionary).get("hoehle", {}) as Dictionary).get("boss_fill", 0.0)) if j is Dictionary else 0.0
	return _boss_fill_wert
const GOB_SCHILD := 0.65
const ALIAS := {"Biss": "Hauer", "Sprung": "Ansturm", "Lefzen": "Schnauben", "Heulen": "Drohen"}
# Chef 25.10., 08:57 (2): halb seitlich (−35°) sah er aus, als wolle er weglaufen; jetzt fast zum Gegner
const WOLF_TURN := -12.0

var fighter
var kampfort
var model: Node3D
var anim: AnimationPlayer
var home := Vector3.ZERO
var pouncing := false
var dead_at := -1
var down := false
var mats: Array = []
var tween: Tween
var gang := ""        # 399.2 umweg_399: in welchem Teil des Schlags (hin, zurück, heim)
var aim = null          # Figur, die das Tier laut Ansage angreift; Kopf und Rumpf zeigen dorthin
var neck: SkeletonModifier3D = null         # kopfdreh.gd am Skelett
var letzter_sprung := false     # 439: war der letzte Angriff ein Sprung (kampfort.gd: der Getroffene fällt beim Aufprall)
var sprung_bereit := false     # 439: angesagter Sprung, die Ansage ist mit „Anspringen!“ schon weg
var sturz_vorweg := false       # 439: schon beim Sprung gefallen, die Meldung „wirft sich auf“ zeigt nur den Text
var tritt: SkeletonModifier3D = null        # 438: trittfest.gd am Skelett (Tiere mit Wurzelweg): Pfoten im Gehen und Rennen fest am Boden
var halt: SkeletonModifier3D = null         # pfotenhalt.gd am Skelett (Tiere mit Wurzelweg): Pfoten bleiben beim Drehen auf der Stelle am Boden
var zustand_mod: SkeletonModifier3D = null  # wirkungs_vfx.gd ZustandModifier (STUN, BLIND, WEAK, DRUNK)
var fidget_at := 0      # Chef 08:57 (8): in Ruhe ab und zu Lefzen zeigen oder scharren (ms)
var paws: Array = []    # Runde 14: Kontaktschatten je Pfote [Knochen, Länge, Fleck]
var hurt_at := -1.0      # 249: seit wann (kampfort.clock_ms) der Getroffene zittert
var zittern_von := Vector3.INF     # 2071: von wo der Treffer kam (Welt), das Zittern geht nie dorthin
var model_rest := Vector3.ZERO
var gob_h := 0.0        # Goblin: Scheitel in Modellmetern (goblin-info.json), für Namen und Ansage (head())
## 348.12f (Chef 27.10., 18:01, Archiv: „Bewegungen mit Ortswechsel im Kampfort, nicht auf der Stelle“): Wurzelweg je Bewegung
## aus <art>-info.json „weg“ (kaufratte.py, aus den _RM-Dateien der Quelle), je Bild [x, z] in Modellmetern, +Z vorn. Wer ihn hat,
## geht oder rennt beim Platzwechsel, weicht mit dem Weg der Quelle aus, läuft zum Biss bis vors Ziel und springt es an.
var weg := {}
var weg_fps := 30.0
## ab dieser Strecke (m) rennt es statt zu gehen
const RUN_FROM := 1.2
## Je Bewegung (gemessen mit probe.gd SCHAU=ort SCHAU_MESS=1, Lauf 1): Abstand Ursprung–Rand des Ziels beim Biss (Modellmeter;
## Schnauze dann 0,05–0,1 m im Rand), Zeitpunkt des Zubeißens (s, Schnauze am tiefsten) und Drehung des Körpers, damit die
## Schnauze dann aufs Ziel zeigt (Grad, + links): in Ruhe zeigt sie 8° rechts vorbei (Kopf 0,11 m rechts der Achse), im Zubeißen
## schwenkt der Kopf der Quelle 15–21° nach links
## Prüfer Lauf 148: Nase 0,05–0,09 m (Sprungbiss 0,09–0,12 m) im Rand, Kopf am Schirm jenseits der Heldin: Abstand +0,06/+0,09 m
const BITE := {"Biss": [0.78, 0.5, -7.0], "Sprungbiss": [0.81, 0.6, -11.0]}
## dasselbe je Modell aus <art>-info.json „biss“ (kaufwolf.py misst es beim Bau), sonst BITE
var bite := BITE
## 348.12f (Chef 28.10., 08:09: „Schnauze näher“; Prüfer: Ratte und Kaufwolf beißen 14–16 cm vor der Heldin ins Leere): so viel
## näher (m, Welt) tritt das Tier zum Biss heran. Chef 10:36 „b“: mit +0,10 steckte die Nase 11–13 cm im Rand (Ortmess r8), der Kopf
## verschwand hinter dem Helden; jetzt endet sie am Rand (Ortmess „Nase-Rand“ etwa 0)
static var PFOTEN_MESS := OS.get_environment("PFOTEN_MESS") != ""
const ZUNGE := ["kauf_schnecke"]     # 595: trifft mit der Zunge über Schild und Klinge hinweg den Leib (vorne ohne Waffen)
const SCHNAUZE_NAEHER := {"giant_rat": -0.02, "kaufwolf": -0.08}
## 348.12f (Chef 10:36: Schatten der Ratte „wie schwarze Scheiben unter den Füßen“, bei den Wölfen passt er): Pfotenfleck im Verhältnis
## zum Tier wie beim Wolf. Er wuchs mit _scale(), bei der Ratte (×2,0) 0,52 × 0,64 m je Pfote, beim Wolf (×1,32) 0,34 × 0,42 m; Kopfhöhe
## Ratte 0,8 m, Wolf 1,64 m, also ein Drittel
const PFOTENFLECK := {"giant_rat": 0.33}
## 387 Runde 2: so viel schneller spielt das Modell eine Bewegung (<art>-info.json „tempo“; Hundertfüßer: Gehen kaum sichtbar), der
## Wurzelweg gilt für Tempo 1; Maße am Boden („breite_m“, „laenge_m“) für Bodenschatten und Umriss der Kauftiere
var tempo := {}
var mass := {}
## 348.12 nachbessern (Chef 28.10., 15:23, Archiv: „Der Axthieb trifft auch nicht“): Aufschlag des Hiebs eines Zweibeiners aus
## <art>-info.json „hieb“ (grak_gestalt.py): Abstand Ursprung–Schneide (Modellmeter), Zeit (s), Drehung (Grad, + links), Höhe (m)
var hieb := []
## 2024 (Chef 25.11., 09:54 „2024 A“): Kroggs Prankenhieb mit der freien linken Pranke (krogg_gestalt.py „Prankenhieb“), wie [hieb]:
## [Weite der Pranke vor dem Ursprung m, Aufschlag s, Winkel Grad, Höhe m]; leer: der Prankenhieb spielt „Hieb“
var pranke := []
## so weit (m) liegt die Schneide beim Aufschlag im Rand des Ziels
const AXT_IM_RAND := 0.12


func setup(f, k) -> void:
	fighter = f
	kampfort = k
	model = _load_model()
	add_child(model)
	model.scale = Vector3.ONE * _scale() / ART_GROESSE.get(art(), 1.0)
	if fighter.monster == null and kauf:
		_arm_kauf()
	elif fighter.monster == null:
		_arm()
	elif Mars.koerper_of(fighter.monster) in ZWEI:
		_arm_goblin()
	if fighter.monster != null and Mars.koerper_of(fighter.monster) in ZWEI:
		_paraden_laden()     # (10) 2b: Paraden der bewaffneten Gegner (regeln/parade_gegner.json)
	if fighter.monster != null:
		var sk: Skeleton3D = _find(model, "Skeleton3D")
		if sk:
			neck = preload("res://kampf/kopfdreh.gd").new()
			sk.add_child(neck)
	weg = _weg()
	var skw: Skeleton3D = _find(model, "Skeleton3D") if weg.has("Gehen") else null
	if skw and skw.find_bone("vpfoteL") >= 0 and skw.find_bone("hpfoteR") >= 0:     # Pfotenhalt nur mit vier Pfoten
		halt = preload("res://kampf/pfotenhalt.gd").new()
		halt.figur = self
		skw.add_child(halt)
		tritt = preload("res://kampf/trittfest.gd").new()     # 438: im Gehen und Rennen bleiben aufgesetzte Pfoten fest
		tritt.figur = self
		skw.add_child(tritt)
	_atem_an()
	var sk_fg: Skeleton3D = _find(model, "Skeleton3D") as Skeleton3D
	if sk_fg != null and sk_fg.has_node("Faustgriff"):     # 2024: nach Kopfdreh/Atem ans Ende schieben, sonst zerrt atem_tier.gd (set_bone_global_pose) Waffe aus der Faust
		sk_fg.move_child(sk_fg.get_node("Faustgriff"), -1)
	# 2179 (Arne 18:09, abstand_567 ohne Kaufmodelle nach dem Mischen 39–40 dp statt 40): aufgestellt wird wie bisher, die Partei zur
	# Achse des Kampforts (ihr Umriss bestimmt die Plätze der Gegner); zum Feind dreht sie danach mit der Drehbewegung (_partei_blick)
	_face(kampfort.facing(false) if fighter.monster == null and kampfort else Vector3.ZERO, true)
	_idle()
	_ground_shadow()
	_funke_kampf()
	if art() == "dire_wolf":     # 348.7 Runde 7: Grimmzahns Augen glühen (Prüfer Runde 6: „flache rote Scheibe“)
		for m in mats:
			m.set_shader_parameter("glut", 2.5)
	# Prüfschalter GLUEH=1: Gegner leuchten, damit der Prüflauf ihre Bildpunkte vom Hintergrund trennt (Helligkeit messen)
	if OS.has_environment("GLUEH") and fighter.monster != null:
		for m in mats:
			m.set_shader_parameter("glow", 1.0)


## Weicher Bodenschatten unter der Figur wie im alten Kampf (Prüfer Stand 9: Wölfe schweben); der Schlagschatten der hohen
## Sonne fällt fast ganz unter den Körper. Ohne Tiefe, darum ohne Tusche; folgt der Figur (Kind), bleibt beim Sprung am Boden.
static var shadow_shader: Shader
var _schatten_grund := Vector2.ZERO

func _ground_shadow() -> void:
	if shadow_shader == null:
		shadow_shader = Shader.new()
		# 1289 (Höhle im Renderer mobile, am Rechner nachgestellt): als feste dunkle Farbe (0,02; 0,03; 0,01) mit Deckung war der
		# Schatten auf dunklem Boden heller als der Boden (Höhle: hellgrüne Scheiben unter Grak und den Goblins); jetzt dunkelt er den
		# Boden um denselben Anteil ab (multipliziert), bei Tag wie vorher, im Dunkel nie heller als der Boden
		# 1568 (Chef 17.11., 16:05, Build 297: „Warum haben die Wölfe einen rechteckigen Schatten unter sich?“): Compatibility (Handy)
		# wendet Filmic und die Anpassung schon im Shader des Stoffs an; das Weiß 1,0 außerhalb des Flecks kam gedämpft heraus und
		# dunkelte die ganze Fläche ab, ihre Ecken standen als Rechteck. Jetzt Schwarz mit Deckung: Boden × (1 − Deckung) wie vorher, Schwarz
		# bleibt im Tonemapping schwarz (nie heller als der Boden, 1289), außerhalb des Flecks Deckung 0
		shadow_shader.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float dichte = 0.78;
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	ALBEDO = vec3(0.0);
	ALPHA = dichte * (1.0 - smoothstep(0.45, 1.0, r));     // Prüfer: im alten Bild deutlich dunkler
}"""
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	var wolf: bool = vier(fighter)
	# Wolf: Rumpf 1,1 m lang, 0,4 m breit (mal Größe); Mensch: 0,7 m rund
	# Runde 15 (Prüfer Runde 14: Pfotenschatten „unsichtbar im Rumpfschatten“): schmaler (0,7 statt 1,0), die Pfoten stehen am weichen Rand
	pm.size = Vector2(0.7, 1.5) * _scale() if wolf else Vector2(0.95, 0.95)
	var vor := 0.15
	if wolf and ERSATZ_SCHATTEN.has(_mein_ersatz()):
		var es: Array = ERSATZ_SCHATTEN[_mein_ersatz()]
		pm.size = Vector2(es[0], es[1]) * _scale(); vor = es[2]
	elif (wolf or eigene_haut(fighter)) and mass.has("laenge_m"):     # 494: auch die gekaufte Spinne (vorher 0,95 rund unter 1,69 m Beinen); 387 Runde 2 (Prüfer: Schatten in Wolfsgröße, bei Huhn und Kaninchen doppelt so breit): nach dem Kauftier
		pm.size = Vector2(mass.get("breite_m", 0.4) * 1.3, mass.laenge_m * 0.9) * _scale(); vor = 0.0
	# 506 (Helfer 08.11., 12:55, A4 „Schatten als Scheibe“): unter dem Skelett deckt kein Fleisch den runden Schatten, zwischen den
	# dünnen Knochen lag eine dunkle Scheibe; schmaler und heller, so breit wie das Becken (Kauf 0,52 m breit mit Armen)
	var dunkel := 0.78
	if fighter != null and fighter.monster != null and Mars.koerper_of(fighter.monster) == SKELETT:
		pm.size = Vector2(0.6, 0.6); dunkel = 0.5
	mi.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = shadow_shader
	m.set_shader_parameter("dichte", dunkel)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0, 0.02, vor * _scale() if wolf else 0.0)     # Rumpfmitte des Wolfs liegt 0,15 m vor dem Ursprung
	mi.name = "Bodenschatten"
	_schatten_grund = pm.size     # 709: Umriss vor der Verbreiterung um die Pfoten (_paws_in_blob)
	add_child(mi)
	if wolf and OS.get_environment("PFOTENSCHATTEN") != "0":     # Prüflauf: PFOTENSCHATTEN=0 ohne
		_paw_shadows()


## Runde 14 (Prüfer Runde 13: „kein Kontaktschatten unter den Pfoten“, der weiche Fleck liegt nur unter dem Rumpf): ein kleiner
## dunkler Fleck unter jeder Pfote, folgt dem Knochen und blasst aus, wenn die Pfote sich hebt (Scharren, Sprung).
const PAW_BONES := {"vpfoteL": 0.135, "vpfoteR": 0.135, "hpfoteL": 0.19, "hpfoteR": 0.19}

func _paw_shadows() -> void:
	var sk: Skeleton3D = _find(model, "Skeleton3D")
	if sk == null:
		return
	for b in PAW_BONES:
		var i := sk.find_bone(b)
		if i < 0:
			continue
		var mi := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(0.26, 0.32) * _scale() * float(PFOTENFLECK.get(art(), 1.0))     # Runde 15: der Fleck direkt unter der Pfote ist von oben von ihr verdeckt; als Rand um sie herum sichtbar (0,11 × 0,14 rot gemessen: etwa 115 Bildpunkte je Pfote)
		mi.mesh = pm
		var m := ShaderMaterial.new()
		m.shader = shadow_shader
		m.set_shader_parameter("dichte", 0.0)
		mi.material_override = m
		if OS.get_environment("PFOTENSCHATTEN") == "rot":     # Prüflauf: Pfotenschatten rot
			var rot := StandardMaterial3D.new(); rot.albedo_color = Color.RED; rot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mi.material_override = rot
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.top_level = true
		mi.name = "Pfotenschatten"
		mi.set_meta("pfotenschatten", true)     # 709: kein Teil des Umrisses (_footprint)
		add_child(mi)
		paws.append([sk, i, PAW_BONES[b], mi])


func _paw_shadow_update() -> void:
	var erstes: bool = not paws.is_empty() and paws[0].size() < 5
	for pw in paws:
		var sk: Skeleton3D = pw[0]
		var g: Transform3D = sk.global_transform * sk.get_bone_global_pose(pw[1])
		if halt and halt.wirkt and halt.ort.has(sk.get_bone_name(pw[1])):     # r4: gehaltene Pfote (Ort aus dem letzten Bild)
			g.origin = halt.ort[sk.get_bone_name(pw[1])]
		var tip: Vector3 = g.origin + g.basis.y.normalized() * pw[2] * _scale()
		# 348.12f r7 (Prüfer r6: Schattenscheiben lösen sich bei Sprüngen): bei der gekauften Ratte zeigt der Pfotenknochen nicht zur
		# Sohle (geschätzt vorn 0,18 m unter, hinten 0,11 m über dem Boden), der Fleck blieb dicht, wenn die Pfote 0,26 m hoch war.
		# Liegt die Schätzung im ersten Bild (Stehen) mehr als 8 cm daneben (Wolf 4 cm), zählt für diese Pfote der Knochenursprung über seiner
		# Höhe im Stehen
		if pw.size() < 5:
			var h0: float = tip.y - global_position.y
			pw.append(g.origin.y - global_position.y if absf(h0) > 0.08 else INF)
			# 348.12f r8 (Prüfer: schwarzer Fleck neben der Pfote des Kaufwolfs; 387 r5: zweite Ellipse neben dem Kaninchen): bei Janpec
			# sitzt der Pfotenknochen schon am Ballen und zeigt waagerecht nach vorn, der Fleck lag 0,18 m (vorn) und 0,25 m (hinten) vor
			# der Pfote (gemessen PFOTEN_MESS); zeigt der Knochen im Stehen fast waagerecht, liegt der Fleck unter seinem Ursprung
			if absf(g.basis.y.normalized().y) < 0.3:     # eigener Wolf 0,52 (vorn), 0,93 (hinten); Janpec 0,0–0,03
				pw[2] = 0.0
				tip = g.origin
		if pw[4] != INF:
			tip = Vector3(g.origin.x, global_position.y + g.origin.y - global_position.y - pw[4], g.origin.z)
		var h: float = tip.y - global_position.y
		if PFOTEN_MESS:     # 348.12f r8 (Prüfer: schwarzer Fleck neben einer Pfote nach der Drehung): Fleck fern vom Knochen der Pfote
			var echt: Vector3 = (sk.global_transform * sk.get_bone_global_pose(pw[1])).origin
			var fern := Vector2(tip.x - echt.x, tip.z - echt.z).length()
			if fern > 0.1 and h < 0.15:
				print("Pfotenfleck %s %s %.0f ms: %.2f m neben dem Knochen, gehalten %s, Ursprung statt Sohle %s, Fleck %s Knochen %s" % [fighter.id, sk.get_bone_name(pw[1]), kampfort.clock_ms, fern, halt != null and halt.wirkt, pw[4] != INF, tip, echt])
		var mi: MeshInstance3D = pw[3]
		mi.global_transform = Transform3D(Basis(Vector3.UP, rotation.y), Vector3(tip.x, global_position.y + 0.025, tip.z))
		mi.visible = not down and dead_at < 0
		if mi.material_override is ShaderMaterial:
			(mi.material_override as ShaderMaterial).set_shader_parameter("dichte", 0.95 * clampf(1.0 - (h - 0.03) / 0.12, 0.0, 1.0))
	if erstes:
		_paws_in_blob()


## 348.12f (Chef 10:36, Schatten der Ratte): beim Wolf stehen die Pfoten am weichen Rand des Bodenschattens (Runde 15), die Flecken
## liegen darin. Steht eine Pfote im ersten Bild weiter außen, wird der Bodenschatten so breit (lang), dass sie am Rand steht, sonst
## liegen die Flecken einzeln neben dem Körper (nur Arten in PFOTENFLECK). SCHAU_MESS=1: Maße und wohin der Schlagschatten der Sonne fällt
func _paws_in_blob() -> void:
	var sh := get_node_or_null("Bodenschatten") as MeshInstance3D
	if sh == null:
		return
	var pm := sh.mesh as PlaneMesh
	var bx := 0.0
	var bz := 0.0
	for pw in paws:
		var lp: Vector3 = to_local((pw[3] as MeshInstance3D).global_position) - sh.position
		bx = maxf(bx, absf(lp.x))
		bz = maxf(bz, absf(lp.z))
	var vorher := pm.size
	# Rand: Ellipse mit Halbachsen size/2, weicher Rand ab 45 % (Shader), die Pfote soll bei 0,8 stehen wie beim Wolf; Wölfe bleiben
	if PFOTENFLECK.has(art()):
		pm.size = Vector2(maxf(pm.size.x, bx * 2.0 / 0.8), maxf(pm.size.y, bz * 2.0 / 0.8))
	if OS.get_environment("SCHAU_MESS") != "":
		var sun: DirectionalLight3D = kampfort._sun
		var d: Vector3 = sun.global_transform.basis.z     # zur Sonne hin
		var hoch: float = ERSATZ_KOPF.get(_mein_ersatz(), 1.24) * _scale() if fighter.monster != null else 1.8
		var fall := Vector2(-d.x, -d.z).normalized() * hoch * Vector2(d.x, d.z).length() / maxf(d.y, 0.01)
		print("Schattenmess %s %s: Bodenschatten %.2f × %.2f m (vorher %.2f × %.2f), Pfote außen %.2f/%.2f m, Fleck %.2f × %.2f m, Sonne %.0f° hoch, Schlagschatten des Kopfes %.2f m nach (%.2f, %.2f)" % [
			fighter.id, art(), pm.size.x, pm.size.y, vorher.x, vorher.y, bx, bz,
			((paws[0][3] as MeshInstance3D).mesh as PlaneMesh).size.x, ((paws[0][3] as MeshInstance3D).mesh as PlaneMesh).size.y,
			rad_to_deg(asin(clampf(d.y, -1.0, 1.0))), fall.length(), fall.x, fall.y])


var _skala := -1.0
func _scale() -> float:
	if fighter.monster == null:
		return 1.0      # held.glb in Metern (Toms rig.py, 348.6, Modellregel 1)
	if _skala < 0.0:     # 553: kampfort.foe_scale liest ersatz_art; einmal beim Aufbau, solange sie noch diesem Tier gilt
		_skala = kampfort.foe_scale(fighter) * ART_GROESSE.get(art(), 1.0)
	return _skala


## Welches Tier diese Figur zeigt: Grimmzahn, sonst der Ersatz der Probe („“ = Wolf)
func art() -> String:
	if fighter.monster == null:     # 438: der Held ist kein Ersatztier (Probekampf „Ratten“: Held halb so groß, ART_GROESSE der Ratte)
		return ""
	if fighter.monster != null and fighter.id == GRIMM:
		return "dire_wolf"
	# 494 (Verdacht Jerry 17:4x, nachgestellt 18:2x): wer eigene gekaufte Häute hat und kein Vierbeiner ist (Riesenspinne), ist kein
	# Ersatz; im Probekampf „Spinne“ setzt aufruf.gd für den Wolf daneben „kaufwolf“, die Spinne las dann kaufwolf-info.json: ohne Weg
	if eigene_haut(fighter):
		return ""
	return _mein_ersatz()


func _model_path() -> String:
	if fighter.monster == null:
		return "res://kampf/daten/held.bin"
	if vier(fighter):
		if art() == "dire_wolf":     # GRIMMFELL=schimmer: die seltene Schimmervariante
			return "res://kampf/daten/dire_wolf-%s.bin" % (OS.get_environment("GRIMMFELL") if OS.has_environment("GRIMMFELL") else "schwarz")
		var n: int = _fell_nr() - 1
		var art := _mein_ersatz()
		if art.begins_with("kauf_"):     # 387: gekaufte Tiere (kauftier.py), Felle aus <art>-info.json
			var fl := _kauf_felle(art)
			if not fl.is_empty():
				return "res://kampf/daten/%s-%s.bin" % [art, fl[n % fl.size()]]
		if ERSATZ_FELLE.has(art):
			return "res://kampf/daten/%s-%s.bin" % [art, ERSATZ_FELLE[art][n % ERSATZ_FELLE[art].size()]]
		return "res://kampf/daten/wolf-%s.bin" % WOLF_COATS[n % WOLF_COATS.size()]
	if Mars.koerper_of(fighter.monster) in ZWEI:     # 348.7: Goblin, Späher je Nummer eines der drei Kits (goblin.py, MonsterKits)
		return "res://kampf/daten/%s-%s.bin" % [_gob_art(), _gob_kit()]
	# 494 Riesenspinne (kaufspinne.py): gekaufte Gegner, die keine Vierbeiner sind, haben wie die Kauftiere drei Häute in
	# <id>-info.json; je Nummer eine (drei Varianten, DESIGN-STIL „Abwechslung“)
	var felle := _kauf_felle(Mars.koerper_of(fighter.monster))
	if not felle.is_empty():
		return "res://kampf/daten/%s-%s.bin" % [Mars.koerper_of(fighter.monster), felle[(_fell_nr() - 1) % felle.size()]]
	return "res://kampf/daten/%s.bin" % Mars.koerper_of(fighter.monster)


## 494 (Prüfer 512b): welches Fell; ein Monster der Karte bringt seins mit („fell“, aufruf.gd lage „nr“), sonst nach der Nummer
func _fell_nr() -> int:
	return maxi(int(fighter.monster.get("fell", fighter.nr)) if fighter.monster != null else fighter.nr, 1)


## 348.12f eingebaut (Chef 28.10., 11:50, Archiv: Kaufwolf und Ratte abgenommen): gekaufte Modelle liegen im APK nur verschlüsselt
## (348.12i: verschluesseln.sh „BKV1“, IV, AES-256-CBC mit PKCS7; wie Toms gebiet.gd entschluessele); unverschlüsselte gehen durch
static func lade_bin(p: String) -> PackedByteArray:
	# 431 (Hinweis Pruefer 24.11., 16:06): ein Weg fuer alle Modelle, entschluesselt und packt aus (Gebiet.entschluessele, entpacke)
	return Gebiet.entschluessele(FileAccess.get_file_as_bytes(p), p)


## 387: Felle eines gekauften Tiers (Schlüssel in <art>-info.json, wie kauftier.py sie baut); einmal gelesen je Art
static var _felle_von := {}
static func _kauf_felle(a: String) -> Array:
	if _felle_von.has(a):
		return _felle_von[a]
	var ip := "res://kampf/daten/%s-info.json" % a
	var fl := []
	if FileAccess.file_exists(ip):
		var j = JSON.parse_string(FileAccess.get_file_as_string(ip))
		fl = j.keys() if j is Dictionary else []
	_felle_von[a] = fl
	return fl


## 494: gekaufter Gegner mit eigenen Häuten in <id>-info.json (kaufspinne.py), weder Vierbeiner noch Zweibeiner (die haben dort
## Felle oder Kits), in echter Größe wie die Kauftiere
static func eigene_haut(fi) -> bool:
	return fi != null and fi.monster != null and not vier(fi) and not Mars.koerper_of(fi.monster) in ZWEI \
			and not _kauf_felle(Mars.koerper_of(fi.monster)).is_empty()


## 403 (von Team Tom zu 376.1; Chef 31.10.: nur Modell und Bewegungen): der Held je Klasse auf dem Kaufkörper wie im Dorf
## (HeldFigur.baue: Tracht, Kopf, Haar, Haut), ohne die Ausrüstung unterwegs (die Waffe hält er hier in der Hand, _arm_kauf); dazu
## die Kampfbewegungen aus kampf-bewegungen.bin (held_kampf.py: unsere aus kampf.py, auf das Gerüst der UAL umgerechnet, und die
## Kandidaten „Pro_…“ aus der UAL Pro), übertragen wie HeldFigur.bewegungen. Fehlen die Dateien (Bau ohne Kaufmodelle) oder
## steht ALTHELD=1, bleibt der bisherige Held (held.bin).
const KAMPF_BEW := "res://daten/kampf-bewegungen.bin"
const KAMPF_SCHLEIFEN := ["Kampfstehen", "P1_IdleCombat", "Pro_Sword_Idle", "SS_IdleCombat", "SS_WalkForward", "SS_RunForward", "SS_WalkBackwards"]
## 406: was held_kampf.py zu den Bewegungen misst (Tempo von Gehen und Rennen, Griff von Schild und Schwert, Aufschlag)
const KAMPF_INFO := "res://daten/kampf-bewegungen.json"
## 438a: Sturz_<lage> und Auf_<lage> des Kaufhelden (sturz_kampf.py), Waffe und Schild schon beim Bau vom Körper freigerechnet
const STURZ_BEW := "res://daten/sturz-bewegungen.bin"
## (7) Teil B: Schussbewegungen des Kaufhelden mit Bogen (schuss_kampf.py aus Bow & Arrow), gespielt über schuss_held.gd
const SCHUSS_BEW := "res://daten/schuss-bewegungen.bin"
## (9) 170 (Chef 16.12., 16:37): Dolch_oben (UAL2 Sword_Heavy_D, dolch_kampf.py), Dolchhieb von oben gegen flache Ziele
const DOLCH_BEW := "res://daten/dolch-bewegungen.bin"
## Wurfmesser (Chef 28.12., 15:46; Bello 15:47/22:55): Wurf_ueberkopf aus der UAL2 (CC0, wurf_kampf.py), Zeiten in regeln/wurf_held.json
const WURF_BEW := "res://daten/wurf-bewegungen.bin"
const WURF_REGEL := "res://regeln/wurf_held.json"
static var _wurf_regel_cache: Dictionary = {}
## Paderborn 175 C (Chef 17.12., 08:15 „Also 175, beides genau als Abwechslung“): Stab_vor und Stab_sprung (stab_kampf.py, Satz
## „2 Handed Melee“), der Stab beidhändig nach vorn, die lange Seite schlägt auf; Griff, Aufschlag und Wechsel in regeln/stab.json
const STAB_BEW := "res://daten/stab-bewegungen.bin"
const ZAUBER_BEW := "res://daten/zauber-bewegungen.bin"
const ZAUBER_CAST_REGEL := "res://regeln/zauber_cast.json"
static var _zauber_cast_regel: Dictionary = {}
var _zauber_seq: int = 0
const STAB_REGEL := "res://regeln/stab.json"
static var stab_regel: Dictionary = {}
var stab_waffe: Node3D = null     # der Stab in der rechten Hand des Helden (Kaufkörper), wenn regeln/stab.json da ist
var stab_nr := 0                  # 175 C: Stab_vor und Stab_sprung im Wechsel
## 438a (Chef 02.11., 14:49: beide „sind in der Lage, mit ihren Waffen beim Aufstehen sich durch das rechte Bein zu stechen“; die
## Korrektur zur Laufzeit von damals sprang bis 13 cm in einem Bild): je Sturzbewegung und Bild eine kleine Drehung für Oberarm,
## Unterarm und Hand beider Seiten, vorab gerechnet und geglättet (tests/sturz_rechnen_438a.gd), hier beim Laden in die Bewegung
## geschrieben; zur Laufzeit rechnet nichts. Ob es stimmt, misst tests/sturz_frei_438a.gd an der Haut.
const STURZ_FREI := "res://regeln/sturz_frei.json"
static var sturz_frei: Dictionary = {}
static var sturz_frei_fps := 30.0
static var sturz_frei_fps_je: Dictionary = {}     # Bewegung → Bilder je Sekunde, wo sie feiner gerechnet ist
static var sturz_roh := false     # nur das Werkzeug: Bewegungen ohne die Drehungen laden
## 438a: wer fällt wohin und wie schnell (regeln/sturz.json): „waffen“ (nur für sie ist die Armkorrektur gemessen), „lagen“ je Seite
## des Angreifers (die erste passt am besten, die übrigen sind die Varianten), „tempo“ je Bewegung
const STURZ_REGEL := "res://regeln/sturz.json"
static var sturz_regel: Dictionary = {}
static var sturz_zuletzt := ""     # keine Lage zweimal nacheinander, wenn es eine andere gibt
var treffer_nr := 0                # 2.13: Treffer und Treffer2 im Wechsel
var liegt_lage := ""               # liegt nach dem Sturz in dieser Lage, bis er aufsteht (rise)
var platz_nach_liegen := Vector3.INF

## schreibt die Drehungen [d] = {Knochen: [[x, y, z, w] je Bild]} hinter die Schlüssel der Bewegung [an] (Schlüssel mal Drehung)
static func mit_delta(an: Animation, d: Dictionary, fps: float) -> void:
	for t in an.get_track_count():
		if an.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var bn := String(an.track_get_path(t)).get_slice(":", 1)
		if not d.has(bn):
			continue
		var reihe: Array = d[bn]
		if reihe.is_empty():
			continue
		for i in an.track_get_key_count(t):
			var x: float = an.track_get_key_time(t, i) * fps
			var i0 := clampi(int(floor(x)), 0, reihe.size() - 1)
			var i1 := mini(i0 + 1, reihe.size() - 1)
			var a: Array = reihe[i0]
			var b: Array = reihe[i1]
			var q := Quaternion(a[0], a[1], a[2], a[3]).slerp(Quaternion(b[0], b[1], b[2], b[3]), clampf(x - i0, 0.0, 1.0))
			an.track_set_key_value(t, i, (an.track_get_key_value(t, i) as Quaternion) * q)
var kauf := false
var ss_f := 1.0      # 406: Größe des Kaufkörpers gegen das Gerüst der Bewegungen (Tempo)
static var kampf_bew: Array = []     # [Animation, Name] je Bewegung, einmal geladen
static var kampf_info: Dictionary = {}

func _kaufheld() -> Node3D:
	if fighter.monster != null or OS.get_environment("ALTHELD") != "" or not FileAccess.file_exists(KAMPF_BEW):
		return null
	var k := _herkunft()     # 870.4: Tracht nach der Herkunft (BrsHeld), Probeblätter mit Klasse wie bisher
	if not HeldFigur.da(k):
		return null
	var w := {"herkunft": k, "volk": String(fighter.hero.get("race", "HUMAN")), "aussehen": fighter.hero.get("look", {}), "ausruestung": {},
		"kleid": fighter.hero.get("kleid")}   # 431h: Kleidung nach den Plaetzen des Helden (aufruf.gd); ohne Spielstand die ganze Tracht
	var m := HeldFigur.baue(w, mats)
	if m == null:
		return null
	anim = _find(m, "AnimationPlayer") as AnimationPlayer
	var sk := _find(m, "Skeleton3D") as Skeleton3D
	if anim == null or sk == null:
		return m
	if kampf_bew.is_empty():
		for datei: String in [KAMPF_BEW, STURZ_BEW, SCHUSS_BEW, DOLCH_BEW, WURF_BEW, STAB_BEW, ZAUBER_BEW]:     # 438a: Sturz und Aufstehen als eigene Datei (sturz_kampf.py); (7): Schuss; 22: Zauber
			if not FileAccess.file_exists(datei):
				continue
			var sc := Gebiet.lade_glb(datei)
			var ap0 := _find(sc, "AnimationPlayer") as AnimationPlayer
			if ap0:
				for n in ap0.get_animation_list():
					kampf_bew.append([ap0.get_animation(n).duplicate(true), String(n)])
			sc.free()
	var f := sk.get_bone_rest(sk.find_bone("pelvis")).origin.length() / HeldFigur.bew_becken
	ss_f = f
	if kampf_info.is_empty() and FileAccess.file_exists(KAMPF_INFO):
		var j = JSON.parse_string(FileAccess.get_file_as_string(KAMPF_INFO))
		if j is Dictionary:
			kampf_info = j
			# 175 C: Aufschlag der Stabschläge wie der übrigen (kontakt)
			var ko: Dictionary = kampf_info.get("kontakt", {})
			for sk_n: String in (_stab_regel().get("kontakt", {}) as Dictionary):
				ko[sk_n] = float(stab_regel["kontakt"][sk_n])
			kampf_info["kontakt"] = ko
	if sturz_frei.is_empty() and FileAccess.file_exists(STURZ_FREI):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(STURZ_FREI))
		if j is Dictionary:
			sturz_frei = j.get("bewegungen", {})
			sturz_frei_fps = float(j.get("fps", 30.0))
			sturz_frei_fps_je = j.get("fps_je", {})
	if sturz_regel.is_empty() and FileAccess.file_exists(STURZ_REGEL):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(STURZ_REGEL))
		if j is Dictionary:
			sturz_regel = j
	var pfad := str(HeldFigur._pfad(m, sk))
	var lib := anim.get_animation_library("")
	for e in kampf_bew:
		var an := (e[0] as Animation).duplicate(true) as Animation
		for t in range(an.get_track_count() - 1, -1, -1):
			var bn := String(an.track_get_path(t)).get_slice(":", 1)
			an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
			var ty := an.track_get_type(t)
			if ty == Animation.TYPE_SCALE_3D or (ty == Animation.TYPE_POSITION_3D and bn not in ["pelvis", "root"]) or sk.find_bone(bn) < 0:
				an.remove_track(t)
			elif ty == Animation.TYPE_POSITION_3D:
				for i in an.track_get_key_count(t): an.track_set_key_value(t, i, an.track_get_key_value(t, i) * f)
		an.loop_mode = Animation.LOOP_LINEAR if e[1] in KAMPF_SCHLEIFEN else Animation.LOOP_NONE
		if sturz_frei.has(e[1]) and not sturz_roh:
			mit_delta(an, sturz_frei[e[1]], float(sturz_frei_fps_je.get(e[1], sturz_frei_fps)))
		if lib.has_animation(e[1]):
			lib.remove_animation(e[1])
		lib.add_animation(e[1], an)
	_angriff_gang(lib)
	_einhand_stich_klonen(lib)
	kauf = true
	return m


## Testbuild 333.5: weitere Stich-Varianten (P1_AttackB_tief als tiefer Ausfallstich aus P1_AttackB, P1_Stich_kurz als kurzer Fechtstich aus Stich); ihre Zielhoehen setzt kampf/stoss_hoehe.gd (regeln/stich.json)
func _einhand_stich_klonen(lib: AnimationLibrary) -> void:
	if lib.has_animation("P1_AttackB") and not lib.has_animation("P1_AttackB_tief"):
		lib.add_animation("P1_AttackB_tief", lib.get_animation("P1_AttackB").duplicate(true))
	if lib.has_animation("Stich") and not lib.has_animation("P1_Stich_kurz"):
		lib.add_animation("P1_Stich_kurz", lib.get_animation("Stich").duplicate(true))


## 682 (Chef 08.11., 16:22 „wenn der Held jetzt mal flotter hinginge“, 20:50 „als ob ich in die Hose gemacht hätte“: der geduckte
## Kampfgang SS_WalkForward, doppelt schnell gespielt): „Angriff_Gehen“ = Beine und Rumpf aus dem Gehen mit Schild wie auf der Karte
## (417 Runde 5, 2,13 m/s), Arme fest in der Kampfhaltung SS_IdleCombat (Schild oben); das Gehen allein schwingt den Schild 8 cm in
## den Körper (schild_406)
const ARM_KNOCHEN := ["clavicle", "upperarm", "lowerarm", "hand", "thumb", "index", "middle", "ring", "pinky"]
func _angriff_gang(lib: AnimationLibrary) -> void:
	if not (lib.has_animation("Gehen_schild") and lib.has_animation("SS_IdleCombat")):
		return
	var an := lib.get_animation("Gehen_schild").duplicate(true) as Animation
	var idle := lib.get_animation("SS_IdleCombat")
	var arm := {}
	for i: int in idle.get_track_count():
		var bn := String(idle.track_get_path(i)).get_slice(":", 1)
		if idle.track_get_type(i) == Animation.TYPE_ROTATION_3D and ARM_KNOCHEN.any(func(w): return bn.begins_with(w)):
			arm[bn] = idle.rotation_track_interpolate(i, 0.0)
	for i in range(an.get_track_count() - 1, -1, -1):
		var bn := String(an.track_get_path(i)).get_slice(":", 1)
		if an.track_get_type(i) == Animation.TYPE_ROTATION_3D and arm.has(bn):
			while an.track_get_key_count(i) > 0:
				an.track_remove_key(i, 0)
			an.rotation_track_insert_key(i, 0.0, arm[bn])
			arm.erase(bn)
	var pfad := String(an.track_get_path(0)).get_slice(":", 0) if an.get_track_count() > 0 else ""
	for bn in arm:
		var i := an.add_track(Animation.TYPE_ROTATION_3D)
		an.track_set_path(i, NodePath("%s:%s" % [pfad, bn]))
		an.rotation_track_insert_key(i, 0.0, arm[bn])
	an.loop_mode = Animation.LOOP_LINEAR
	lib.add_animation("Angriff_Gehen", an)


func _load_model() -> Node3D:
	var kh := _kaufheld()
	if kh != null:
		return kh
	var p := _model_path()
	if FileAccess.file_exists(p):
		# Runde 15: unveränderliche Spuren behalten; sonst fehlten im Scharren die ruhenden Knochen (rechter Vorderlauf) und blieben
		# in der Haltung der vorigen Bewegung stehen (Prüfer: „Hasensprung“, zweite Vorderpfote in der Luft)
		var n := ModellSpeicher.kopie(p, false)     # 1270.2: einmal je Spielstart gebaut, danach Kopie
		if n != null:
			_paint(n)
			anim = _find(n, "AnimationPlayer") as AnimationPlayer
			if anim:
				for a in ["Stehen", "Gehen", "Hocke", "Rennen", "Zurück"]:
					if anim.has_animation(a):
						anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
				# 2024: eine Waffe am eigenen Knochen (Krogg „waffe“, Grak „axt“) bleibt in der Faust, außer im Tod (faustgriff.gd)
				var sk := _find(n, "Skeleton3D") as Skeleton3D
				if sk != null and (sk.find_bone("waffe") >= 0 or sk.find_bone("axt") >= 0):
					var fg = preload("res://kampf/faustgriff.gd").new()
					fg.name = "Faustgriff"
					if fg.einrichten(anim, sk):
						sk.add_child(fg)
						_klinge_entdrehen(sk, anim, fg)
					else:
						fg.free()
				elif sk != null and _ohne_stich() and sk.find_bone("hand_r") >= 0:
					_klinge_entdrehen(sk, anim, null)
			return n
	# noch ohne Modell (Goblin, Spinne …): ein Körper in der Größe, damit der Ablauf sichtbar bleibt
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.3
	cm.height = 1.5
	mi.mesh = cm
	mi.position.y = 0.75
	var m := _toon(Color(0.35, 0.3, 0.25))
	mi.material_override = m
	mats.append(m)
	var root := Node3D.new()
	root.add_child(mi)
	return root


# Waffe und Schild an den Händen (Modellregel 4): Startausrüstung je Klasse wie Hero.create; die Waffe aus dem Bogen
# (main.id), sonst die der Klasse. Griff in der Handfläche (held3.py hand(): Handmitte 3,6 cm hinter dem Handgelenk,
# Unterarmknochen fo-wr 12,1 cm, Finger um die Achse vorn-hinten gekrümmt), also liegt der Griff vorn-hinten in der Hand.
## 406: der Schild, den der Held trägt (aufruf.gd blatt „schild“), sonst der der Startausrüstung (Rules.kt: Kämpfer Rundschild,
## Kleriker Drachenschild als „Schild“; Kaufschilde 15 und 2, Chef 31.10., 23:22)
const OFF_HAND := {"FIGHTER": "round_shield", "CLERIC": "shield"}
## 406 b: Schild im Kampf gegen die Lage aus dem Prefab [tiefer m, vorn m, Oberkante vor Grad, Seite +x vor Grad], gedreht um die
## Fessel (wie tests/schild_406.gd _neigung). Lauf 167 (Messung an der Fläche): Rundschild vorn 3 cm, Schulter und Oberarm -0,7 statt
## 2,3 cm; Drachenschild mit der Schulter bei Abwehr bis 7,7 cm durch den oberen Innenrand, Verschieben allein half nicht.
## Lauf 168 (geneigt): Rundschild dazu Seite 20° vor: Körper -0,7, Schulter -4,1 cm (vorher kreuzte der Schwertarm 8,4 cm davor);
## Drachenschild Oberkante 15° und Seite 15° vor: Körper -2,1 (vorher 1,6), Schulter -3,6 cm (vorher 7,4)
const SCHILD_LAGE := {"shield": [0.0, 0.045, 15.0, 1.0], "round_shield": [0.0, 0.05, 0.0, 4.0]}   # 06.12.: Brett weiter vor und gedreht, bis der Unterarm längs des Bretts liegt; Faust (feste_faust.gd) und Unterarm an Griff und Schlaufe (kaufschild.py)
const GRIP_CM := 15.7
const PALM_CM := 2.4
const CM := 0.01
const STAFFS := ["quarterstaff", "staff"]

func _arm() -> void:
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return
	var main: String = _waffe_id()
	if main != "":
		var wm_skala := wurf_skala() if _ist_wurfwaffe_hand() else 1.0
		_hold(sk, _waffenhand(), main, GRIP_CM * CM, PALM_CM * CM, wm_skala)
	var off: String = _schild()
	if off != "":
		_hold(sk, "L", off)


## 999 (alt Skirmish.looks, 72.10a.11: „sehe ich nicht am Avatar“; 268: „Wechsel auf Armbrust, ist aber Zweihänder“): was der Held
## gerade führt, die erste Waffe oder nach „Waffe wechseln“ die zweite (wie Fighter.weapon); nur fürs Bild
var gezogen := false

func _in_hand():
	if fighter.hero == null:
		return null
	if gezogen and fighter.second != null:
		return fighter.second
	return fighter.main_weapon()


## 999: wie viele Würfe der aktive Held in diesem Bild bereits abgespielt hat (schnittstelle-gemini.md:26: Regeln laufen dem Bild voraus)
var _wurf_gespielt_je := {"haupt": 0, "zweite": 0}
var _wurf_versteckt := false
var _wurf_hand_meta := ""
var _wurf_gen := 0

static func wurf_regel() -> Dictionary:
	if _wurf_regel_cache.is_empty() and FileAccess.file_exists(WURF_REGEL):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(WURF_REGEL))
		if j is Dictionary:
			_wurf_regel_cache = j
	return _wurf_regel_cache

static func wurf_skala() -> float:
	var flug: Variant = wurf_regel().get("flug", {})
	if flug is Dictionary and flug.has("skala"):
		return float(flug["skala"])
	push_error("wurf_held.json flug.skala fehlt")
	return 1.0

func _wurf_slot() -> String:
	return "zweite" if gezogen and fighter != null and fighter.second != null else "haupt"

func _ist_wurfwaffe_hand() -> bool:
	var w: Variant = _in_hand()
	return w != null and w is Dictionary and w.has("wuerfe")

func _wuerfe_rest_bild() -> int:
	var w: Variant = _in_hand()
	if not (w != null and w is Dictionary and w.has("wuerfe")):
		return -1
	return maxi(0, int(w["wuerfe"]) - int(_wurf_gespielt_je.get(_wurf_slot(), 0)))

## Modellkennung der Wurfwaffe in der Hand (inkl. Einzelstück Elstern in MAIN_HAND, schnittstelle-gemini.md:12)
func wurfmesser_modell_id() -> String:
	var w: Variant = _in_hand()
	if not (w != null and w is Dictionary):
		return ""
	var grund := String(w.get("id", ""))
	if not w.has("wuerfe"):
		return grund
	var uniq := String(w["unique"]) if w.get("unique") is String else ""
	if uniq == "" and not gezogen and fighter != null and fighter.hero != null:
		var kleid: Variant = fighter.hero.get("kleid")
		if kleid is Dictionary:
			var mh: Variant = kleid.get("MAIN_HAND")
			if mh is Dictionary and mh.get("unique") is String:
				uniq = String(mh["unique"])
	if uniq != "" and FileAccess.file_exists("res://kampf/daten/%s.bin" % uniq):
		return uniq
	return grund

func _handwaffe_sichtbar(zeigen: bool) -> void:
	if _wurf_hand_meta == "" or model == null:
		return
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return
	for at: Node in sk.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")) == _wurf_hand_meta:
			at.visible = zeigen

## Kennung des Modells der Waffe in der Hand, "" ohne Waffe oder ohne Modell (die Armbrust hat noch keins)
func _waffe_id() -> String:
	var w = _in_hand()
	if w == null or String(w.id) == "":
		_wurf_hand_meta = ""
		return ""
	if w is Dictionary and w.has("wuerfe"):
		if _wuerfe_rest_bild() <= 0 or _wurf_versteckt:
			_wurf_hand_meta = ""
			return ""
		var wm := wurfmesser_modell_id()
		if FileAccess.file_exists("res://kampf/daten/%s.bin" % wm):
			_wurf_hand_meta = wm
			return wm
		if FileAccess.file_exists("res://kampf/daten/%s.bin" % w.id):
			_wurf_hand_meta = String(w.id)
			return String(w.id)
		_wurf_hand_meta = ""
		return ""
	_wurf_hand_meta = ""
	if not FileAccess.file_exists("res://kampf/daten/%s.bin" % w.id):
		return ""
	return String(w.id)


## 999: der Bogen steht in der linken Faust (alt Dress.bow: „A bow in the left hand, standing upright“), jede andere Waffe rechts
func _waffenhand() -> String:
	var w = _in_hand()
	return "L" if w != null and bool(w.ranged) and String(w.id).contains("bow") else "R"


## 999: nach „Waffe wechseln“ die andere Waffe in der Hand (die Meldung der Regeln bringt „drawn“, kampfort.gd); eine zweihändige
## nimmt die Schildhand mit, der Schild ist weg, bis die erste wieder in der Hand ist (alt looks: gear.remove(OFF_HAND))
func waffe_ziehen(an: bool) -> void:
	if fighter.hero == null or an == gezogen:
		return
	gezogen = an
	_wurf_versteckt = false
	_wurf_gen += 1
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null:
		return
	for at in sk.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")) != "waffe-im-modell":
			at.get_parent().remove_child(at)
			at.queue_free()
	hieb_bahn.clear()
	if kauf:
		_arm_kauf(true)
	else:
		sk.reset_bone_poses()     # wie beim Aufbau: _hold richtet nach der Ruhelage aus, die Bewegung setzt im nächsten Bild fort
		_arm()


## Goblin, Späher, Grak: Zweibeiner auf dem Gerüst aus goblin.py oder grak_gestalt.py
func _zweibeiner() -> bool:
	return fighter.monster != null and Mars.koerper_of(fighter.monster) in ZWEI


## 403: Waffe und Schild am Kaufkörper. Der Kaufkörper ruht in der T-Pose, darum wie beim Goblin nach der Haltung in Stehen
## ausgerichtet (erst im Baum); die Klinge liegt längs des Faustlochs (HeldFigur.faust: zwischen den Knöcheln von Zeige- und
## Kleinfinger), wie kampf.py die Bewegungen gebaut hat (faust_R), die Schneide in der Ebene aus Faustloch und Handknochen
func _arm_kauf(gleich := false) -> void:
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return
	if not is_inside_tree():
		await tree_entered
	var halt := "Ruhelage" if anim and anim.has_animation("Ruhelage") else "Stehen"
	if _ss():     # 406: der Stab (Kleriker: Stab und Schild) steht in der Kampfhaltung des Satzes senkrecht in der Faust
		halt = "SS_IdleCombat"
	if anim and anim.has_animation(halt):
		# in unserer Ruhelage (Arme hängend, held_kampf.py) wie der alte Held vor dem Einhängen: so hat kampf.py den Schild gebaut.
		# Prüfer Film 403: der Schild stand quer in Kopfhöhe; im ersten Bild im Baum galt noch die T-Pose, erst ein Bild später die Haltung
		anim.play(halt)
		anim.seek(0.0, true)
		if not gleich:     # 999: beim Wechsel im Kampf steht die Figur längst im Baum, die Haltung gilt sofort (kein Bild in Ruhelage)
			await get_tree().process_frame
			anim.seek(0.0, true)
		sk.force_update_all_bone_transforms()
	var main: String = _waffe_id()
	var wm_skala := wurf_skala() if _ist_wurfwaffe_hand() else 1.0
	if main != "" and _waffenhand() == "L":
		_hold(sk, "L", main, GRIP_CM * CM, PALM_CM * CM, wm_skala)
	elif main != "":
		var fr := HeldFigur.faust(sk, "r")
		_hold(sk, "R", main, GRIP_CM * CM, PALM_CM * CM, wm_skala, {}, fr)
	var off: String = _schild()
	if schild_faust != null:     # 999: ohne Schild (zweihändige Waffe) bleiben die Finger offen
		schild_faust.active = off != ""
	if off != "":
		_hold(sk, "L", off)
		if _ss() and schild_faust == null:     # 406a E3: die Finger der Schildhand zur Faust, nicht außen auf dem Schild
			schild_faust = SchildFaust.new()
			schild_faust.name = "SchildFaust"
			sk.add_child(schild_faust)
		if schild_faust != null:     # 406a E3: Knick im Handgelenk, wie _hold den Schild dagegen gesetzt hat
			schild_faust.knick = knick_quat
			schild_faust.achse = knick_achse
			schild_faust.hand = knick_knochen
			schild_faust.anim = anim
			if OS.get_environment("TIEF1014") != "":
				schild_faust.tief_grad = float(OS.get_environment("TIEF1014"))
	_fackel_kauf(sk)
	_feste_faust(sk, main)
	_waffe_zusatz_schichten(sk, main)
	_schild_fest(sk, off)
	if anim:
		_idle()


## 4.4.1 Weg 2: die Einhandwaffe (05.12.: auch der Stab) der rechten Hand in der festen Faust (kampf/feste_faust.gd); sonst wie bisher
func _feste_faust(sk: Skeleton3D, main: String) -> void:
	if sk.has_node("FesteFaust"):
		var alt := sk.get_node("FesteFaust")
		sk.remove_child(alt)
		alt.queue_free()
	var welche := "einhand" if Tragen.gang_von(main, false) == "einhand" else ("stab" if Tragen.art_von(main) == "stab" or _ist_speer() else "")
	var s_ := "r"
	if _waffenhand() == "L":     # 4.4.1 Bogen links: eigene feste Faust, die linke Hand gespiegelt
		welche = "bogen" if Tragen.art_von(main) == "bogen" else ""
		s_ = "l"
	if main == "" or welche == "" or Tragen.faust_daten(welche).is_empty():
		return
	for at in sk.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")) == main and at.get_child_count() > 0:
			var ff = preload("res://kampf/feste_faust.gd").new()
			ff.name = "FesteFaust"
			ff.waffe = at.get_child(0) as Node3D
			ff.knochen = sk.find_bone((at as BoneAttachment3D).bone_name)
			ff.welche = welche
			ff.seite = s_
			ff.modell = model
			ff.waffe_skala = wurf_skala() if _ist_wurfwaffe_hand() else 1.0
			ff.alt = ff.waffe.transform
			sk.add_child(ff)
			return


## Zusatz-Schicht für Speer: Vorwärtsneigung in Ruhehaltung und 3D-Stoßführung auf Brust/Rumpf des Ziels über FesteFaust.stab_richtung_lokal (kein move_child-Kampf, kein Flackern)
class _SpeerNeigung extends SkeletonModifier3D:
	var ff: SkeletonModifier3D = null
	var anim: AnimationPlayer = null
	var fig: Node3D = null
	var grad := 32.0
	var stoss_grad := 98.0
	var stoss_min := 78.0
	var stoss_max := 124.0
	var tier_stoss_min := 66.0
	var tier_stoss_max := 140.0
	var max_yaw_grad := 22.0
	var stoss_neig_blend_s := 0.14
	var ruhe_neig_blend_s := 0.16
	var aufricht_arm_blende_s := 0.24
	var neig_mitte_grad := 90.0
	var dir_min_m := 0.05
	var _cur_dir := Vector3.ZERO
	const ARM_LOCK_KNOCHEN := ["spine_02", "spine_03", "clavicle_r", "upperarm_r", "lowerarm_r", "hand_r"]

	func _ruhe_dir() -> Vector3:
		var rad := deg_to_rad(grad)
		return Vector3(0.0, cos(rad), sin(rad))

	func _ziel_stoss_richtung(sk: Skeleton3D) -> Vector3:
		var fallback := Vector3(0.0, cos(deg_to_rad(stoss_grad)), sin(deg_to_rad(stoss_grad)))
		if fig == null or not is_instance_valid(fig) or not (fig._stopp is Dictionary):
			return fallback
		var z: Variant = (fig._stopp as Dictionary).get("ziel", null)
		if z == null or not is_instance_valid(z) or not z.has_method("koerper"):
			return fallback
		var ziel_caps: Array = fig._speer_rumpf_kapseln_von(z, true)
		if ziel_caps.is_empty():
			return fallback
		var ih := sk.find_bone("hand_r")
		if ih < 0:
			return fallback
		var hand_w: Vector3 = sk.global_transform * sk.get_bone_global_pose(ih).origin
		var ziel_w: Vector3 = Vector3.ZERO
		if (fig._stopp as Dictionary).has("speer_aim_z_lok"):
			ziel_w = z.global_transform * ((fig._stopp as Dictionary)["speer_aim_z_lok"] as Vector3)
		else:
			var sum_p := Vector3.ZERO
			for c: Array in ziel_caps:
				sum_p += 0.5 * ((c[0] as Vector3) + (c[1] as Vector3))
			ziel_w = sum_p / float(ziel_caps.size())
		var dir_w: Vector3 = ziel_w - hand_w
		if dir_w.length() < dir_min_m:
			return fallback
		var modell_n: Node3D = ff.get("modell") as Node3D if ff != null else null
		if modell_n == null or not is_instance_valid(modell_n):
			return fallback
		var loc: Vector3 = (modell_n.global_transform.basis.orthonormalized().inverse() * dir_w).normalized()
		if loc.z <= dir_min_m:
			return fallback
		var max_yaw: float = deg_to_rad(max_yaw_grad)
		var yaw: float = clampf(atan2(loc.x, loc.z), -max_yaw, max_yaw)
		var horiz: float = maxf(Vector2(loc.x, loc.z).length(), 0.001)
		var abwaerts_deg: float = rad_to_deg(atan2(-loc.y, horiz))
		var p_min: float = tier_stoss_min if fig._ist_tier_ziel(z) else stoss_min
		var p_max: float = tier_stoss_max if fig._ist_tier_ziel(z) else stoss_max
		var pitch_deg: float = clampf(neig_mitte_grad + abwaerts_deg, p_min, p_max)
		var pitch_rad: float = deg_to_rad(pitch_deg)
		var h_len: float = sin(pitch_rad)
		return Vector3(sin(yaw) * h_len, cos(pitch_rad), cos(yaw) * h_len).normalized()

	func _ziel_stoss_grad(sk: Skeleton3D) -> float:
		var d: Vector3 = _ziel_stoss_richtung(sk)
		return rad_to_deg(acos(clampf(d.y, -1.0, 1.0)))

	func _process_modification() -> void:
		var dt_est: float = float(fig.get_process_delta_time()) if (fig != null and is_instance_valid(fig)) else 0.0
		_process_modification_with_delta(dt_est)

	static func _slerp_dir(a: Vector3, b: Vector3, w: float) -> Vector3:
		var a_n: Vector3 = a.normalized() if a.length_squared() > 1e-8 else Vector3.UP
		var b_n: Vector3 = b.normalized() if b.length_squared() > 1e-8 else a_n
		var ax: Vector3 = a_n.cross(b_n)
		if ax.length_squared() < 1e-8:
			var mid: Vector3 = a_n.lerp(b_n, w)
			return mid.normalized() if mid.length_squared() > 1e-8 else a_n
		var ang: float = acos(clampf(a_n.dot(b_n), -1.0, 1.0)) * w
		return (Basis(ax.normalized(), ang) * a_n).normalized()

	static func _set_lokal_global(sk: Skeleton3D, bi: int, loc_p: Transform3D) -> void:
		var pa: int = sk.get_bone_parent(bi)
		var p_g: Transform3D = sk.get_bone_global_pose(pa) if pa >= 0 else Transform3D.IDENTITY
		sk.set_bone_global_pose(bi, p_g * loc_p)

	func _process_modification_with_delta(delta: float) -> void:
		if ff == null or not is_instance_valid(ff):
			return
		var live_mode: bool = fig == null or not is_instance_valid(fig) or int(fig._in_schichten) == 0
		var stopp_d: Dictionary = fig._stopp if (fig != null and is_instance_valid(fig) and fig._stopp is Dictionary) else {}
		# In halt & auszug gilt _cur_dir IMMER — auch in _blut_bild/_stopp_frei/STOPP (live_mode == false), damit kein Hilfslauf fd überschreibt!
		var in_lock: bool = not stopp_d.is_empty() and (String(stopp_d.get("phase", "")) == "halt" or bool(stopp_d.get("speer_phase_lock", false))) and _cur_dir.length_squared() > 0.5
		if in_lock:
			var sk_l := get_skeleton()
			var halt_sync: bool = bool(stopp_d.get("speer_halt_sync", false))
			var cap_arm: bool = bool(stopp_d.get("speer_cap_arm", false))
			var use_anim_arm: bool = bool(stopp_d.get("speer_use_anim_arm", false))
			if sk_l != null and fig != null and is_instance_valid(fig) and (cap_arm or not use_anim_arm):
				var av: Dictionary = fig._speer_arm_von
				if cap_arm or (live_mode and av.is_empty()):
					av.clear()
					for bn: String in ARM_LOCK_KNOCHEN:
						var bi: int = sk_l.find_bone(bn)
						if bi >= 0:
							av[bi] = sk_l.get_bone_pose(bi)
				elif not av.is_empty():
					for bn: String in ARM_LOCK_KNOCHEN:
						var bi: int = sk_l.find_bone(bn)
						if bi >= 0 and av.has(bi):
							_set_lokal_global(sk_l, bi, av[bi] as Transform3D)
			ff.set("stab_richtung_lokal", _cur_dir)
			if stopp_d.has("speer_akt_hoch"):
				ff.set("stab_griff_hoch_m", float(stopp_d["speer_akt_hoch"]))
			return
		var nm := String(anim.current_animation) if anim else ""
		var in_ruhe := nm == "SS_IdleCombat" or nm == "P1_IdleCombat" or nm == "" \
			or nm == "SS_WalkBackwards" or nm == "SS_WalkForward" or nm == "Angriff_Gehen" \
			or nm.begins_with("Rueckwaerts_") or nm.begins_with("Drehen_")
		var in_stoss := nm in SPEER_STOESSE
		var ruhe_d := _ruhe_dir()
		var dt_eff: float = delta if delta > 0.0 else (float(fig.get_process_delta_time()) if (fig != null and is_instance_valid(fig)) else 0.0)
		# Weiches Aufrichten nach abgeschlossenem geradem Auszug (auch über _stopp_ende / SS_IdleCombat / Drehen_* hinweg; max 1x je Bild!)
		if fig != null and is_instance_valid(fig) and float(fig._speer_aufricht_dur) > 0.0 and not in_stoss:
			var cur_pf: int = Engine.get_process_frames()
			if live_mode and delta > 0.0001 and int(fig._speer_aufricht_frame) != cur_pf:
				fig._speer_aufricht_frame = cur_pf
				fig._speer_aufricht_t = float(fig._speer_aufricht_t) + delta
			var u_a: float = clampf(float(fig._speer_aufricht_t) / maxf(float(fig._speer_aufricht_dur), 0.01), 0.0, 1.0)
			var e_a: float = u_a * u_a * (3.0 - 2.0 * u_a)
			var sk_a := get_skeleton()
			var av_a: Dictionary = fig._speer_arm_von
			var al_a: Dictionary = fig._speer_arm_last
			if sk_a != null and not av_a.is_empty():
				if live_mode and al_a.is_empty():
					for bi_k: Variant in av_a.keys():
						al_a[bi_k] = av_a[bi_k]
				var w_damp: float = clampf(dt_eff / maxf(aufricht_arm_blende_s, 0.01), 0.0, 1.0)
				for bn: String in ARM_LOCK_KNOCHEN:
					var bi: int = sk_a.find_bone(bn)
					if bi >= 0 and av_a.has(bi):
						var cur_p: Transform3D = sk_a.get_bone_pose(bi)
						var target_p: Transform3D = (av_a[bi] as Transform3D).interpolate_with(cur_p, e_a)
						if live_mode and al_a.has(bi):
							var out_p: Transform3D = (al_a[bi] as Transform3D).interpolate_with(target_p, w_damp)
							al_a[bi] = out_p
							_set_lokal_global(sk_a, bi, out_p)
						elif al_a.has(bi):
							_set_lokal_global(sk_a, bi, al_a[bi] as Transform3D)
						else:
							_set_lokal_global(sk_a, bi, target_p)
			var out_a: Vector3 = _slerp_dir(fig._speer_aufricht_von as Vector3, ruhe_d, e_a)
			if live_mode:
				_cur_dir = out_a
			ff.set("stab_richtung_lokal", out_a)
			ff.set("stab_griff_hoch_m", lerpf(float(fig._speer_hoch_von), 0.0, e_a))
			if live_mode and u_a >= 1.0:
				fig._speer_aufricht_dur = 0.0
				fig._speer_arm_von.clear()
				fig._speer_arm_last.clear()
				ff.set("stab_griff_hoch_m", 0.0)
			return
		if in_ruhe:
			if live_mode and _cur_dir.length_squared() > 0.5 and dt_eff > 0.0 and ruhe_neig_blend_s > 0.001:
				var a := clampf(dt_eff / ruhe_neig_blend_s, 0.0, 1.0)
				_cur_dir = _slerp_dir(_cur_dir, ruhe_d, a)
				ff.set("stab_richtung_lokal", _cur_dir)
			elif not live_mode and _cur_dir.length_squared() > 0.5:
				ff.set("stab_richtung_lokal", _cur_dir)
			else:
				ff.set("stab_richtung_lokal", ruhe_d)
				if live_mode:
					_cur_dir = ruhe_d
			if live_mode:
				ff.set("stab_griff_hoch_m", 0.0)
		elif in_stoss:
			if live_mode and fig != null and is_instance_valid(fig) and float(fig._speer_aufricht_dur) > 0.0:
				fig._speer_aufricht_dur = 0.0
				fig._speer_arm_von.clear()
				fig._speer_arm_last.clear()
				ff.set("stab_griff_hoch_m", 0.0)
			var sk := get_skeleton()
			var dir_l: Vector3 = _ziel_stoss_richtung(sk) if sk != null else Vector3(0.0, cos(deg_to_rad(stoss_grad)), sin(deg_to_rad(stoss_grad)))
			var t_anim: float = float(anim.current_animation_position) if anim != null else stoss_neig_blend_s
			var u: float = clampf(t_anim / maxf(stoss_neig_blend_s, 0.01), 0.0, 1.0)
			var e: float = u * u * (3.0 - 2.0 * u)
			var out_d: Vector3 = _slerp_dir(ruhe_d, dir_l, e)
			ff.set("stab_richtung_lokal", out_d)
			if live_mode:
				_cur_dir = out_d
		else:
			if live_mode and _cur_dir.length_squared() > 0.5 and dt_eff > 0.0 and ruhe_neig_blend_s > 0.001:
				var a2 := clampf(dt_eff / ruhe_neig_blend_s, 0.0, 1.0)
				_cur_dir = _slerp_dir(_cur_dir, ruhe_d, a2)
				ff.set("stab_richtung_lokal", _cur_dir)
			else:
				ff.set("stab_richtung_lokal", Vector3.ZERO)
				if live_mode:
					_cur_dir = Vector3.ZERO
			if live_mode:
				ff.set("stab_griff_hoch_m", 0.0)


func _waffe_zusatz_schichten(sk: Skeleton3D, main: String) -> void:
	if sk.has_node("SpeerNeigung"):
		var old := sk.get_node("SpeerNeigung")
		sk.remove_child(old)
		old.queue_free()
	if main == "" or not _ist_speer():
		return
	var ff := sk.get_node_or_null("FesteFaust") as SkeletonModifier3D
	if ff == null:
		return
	var reg := _waffen_stopp_regel()
	var sp_cfg: Dictionary = reg.get("speer_stich", {})
	var sc_cfg: Dictionary = sp_cfg.get("speer_score", {})
	var sp := _SpeerNeigung.new()
	sp.name = "SpeerNeigung"
	sp.ff = ff
	sp.anim = anim
	sp.fig = self
	sp.grad = float(reg.get("speer_neigung_grad", 32.0))
	sp.stoss_grad = float(reg.get("speer_stoss_grad", 98.0))
	sp.stoss_min = float(reg.get("speer_stoss_grad_min", 78.0))
	sp.stoss_max = float(reg.get("speer_stoss_grad_max", 124.0))
	sp.tier_stoss_min = float(sp_cfg.get("tier_stoss_min_grad", 66.0))
	sp.tier_stoss_max = float(sp_cfg.get("tier_stoss_max_grad", 140.0))
	sp.max_yaw_grad = float(sp_cfg.get("max_yaw_grad", 22.0))
	sp.stoss_neig_blend_s = float(sp_cfg.get("stoss_neig_blend_s", 0.14))
	sp.ruhe_neig_blend_s = float(sp_cfg.get("ruhe_neig_blend_s", 0.16))
	sp.aufricht_arm_blende_s = float(sp_cfg.get("aufricht_arm_blende_s", 0.24))
	sp.neig_mitte_grad = float(sc_cfg.get("neig_mitte_grad", 90.0))
	sp.dir_min_m = float(sc_cfg.get("dir_min_m", 0.05))
	sk.add_child(sp)
	sk.move_child(sp, ff.get_index())


## 4.4.1 Schild links (Chef 05.12., 22:5x „Ja“): Schild mit Griffstange (Tragen.SCHILD_STANGE) in der festen Faust wie unterwegs; das
## Krümmen der Finger und der Knick im Handgelenk (SchildFaust) entfallen dann, das Abspreizen bei tiefer Parade bleibt
const SCHILD_ABSPREIZ := 0.0   # 06.12. 20° und 35° erprobt: Söldner bleibt im Bein, Held trifft Schulter (MESSEN)
func _schild_fest(sk: Skeleton3D, off: String) -> void:
	if sk.has_node("SchildFesteFaust"):
		var alt := sk.get_node("SchildFesteFaust")
		sk.remove_child(alt)
		alt.queue_free()
	# 06.12. (Chef „Ja, … neu und vernünftig“): im Kampf hält der Satz „Sword & Shield“ den Schild am Unterarm (_hold, ss_griff), Armschlaufe
	# und Griff liegen im Modell dort (kaufschild.py); keine feste Faust, keine eigene Armhaltung
	var fest := off in ["shield", "round_shield"] and _ss() and not Tragen.faust_daten("schild").is_empty() and _waffenhand() != "L"
	if schild_faust != null:
		schild_faust.fest = fest
	if not fest:
		return
	for at in sk.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")) == off and at.get_child_count() > 0:
			var ff = preload("res://kampf/feste_faust.gd").new()
			ff.name = "SchildFesteFaust"
			ff.waffe = at.get_child(0) as Node3D
			ff.knochen = sk.find_bone((at as BoneAttachment3D).bone_name)
			ff.welche = "schild" if OS.get_environment("SCHILD_ALT") == "" else "-"   # SCHILD_ALT: alte Lage, nur zum Messen
			ff.seite = "l"
			ff.nur_finger = true   # der Schild bleibt, wo der Satz ihn hält; nur die Finger aus der Faust um den Griff
			ff.alt = ff.waffe.transform
			sk.add_child(ff)
			return


## 999.1 (wie alt 268, HeroFigure.kt torch; Fackel aus fackel.gd, Tom 1140): mit einer Fackel in der Nebenhand hält der Held sie
## im Kampf in der linken Faust; bei zweihändiger Waffe und beim Bogen (linke Hand) ist sie weg, nach dem Wechsel wieder da. Licht
## nur im Dunkeln (Nacht, Höhle) wie in der Welt (held.gd fackel_kraft 2,2), am Abend halb, am Tag leuchtet nur die Flamme
var fackel: Fackel = null
const FACKEL_KRAFT := 2.2

func fackel_frei() -> bool:
	if fighter.hero == null or not bool(fighter.hero.get("fackel", false)):
		return false
	var w = _in_hand()
	if w != null and bool(w.get("two", false)):
		return false
	return _waffe_id() == "" or _waffenhand() != "L"


func _fackel_kauf(sk: Skeleton3D) -> void:
	if fackel != null and is_instance_valid(fackel):
		fackel.get_parent().queue_free()     # BoneAttachment3D samt Fackel (Fackel.an)
	fackel = null
	if not fackel_frei():
		return
	var fa := HeldFigur.faust(sk, "l")
	if not fa.has("knochen"):
		return
	fackel = Fackel.an(sk, String(fa["knochen"]), fa["griff"], fa["achse"], model if model != null else self)
	fackel.selbst = true
	fackel_toon(fackel)
	var dunkel: bool = kampfort != null and (kampfort.tageszeit == "nacht" or String(kampfort.ort).begins_with("hoehle"))
	var abend: bool = kampfort != null and kampfort.tageszeit == "abend"
	fackel.kraft = FACKEL_KRAFT if dunkel else (FACKEL_KRAFT * 0.5 if abend else 0.0)
	fackel.licht.visible = fackel.kraft > 0.0


## Lauf 479 (Signatur 457): der Stiel aus fackel.gd ist in der Welt beleuchtetes StandardMaterial3D; im Kampfort Toon wie die Waffen
func fackel_toon(f: Node) -> void:
	for n in f.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var sm := mi.material_override as BaseMaterial3D
		if sm != null and sm.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
			mi.material_override = _toon(sm.albedo_color)


## Chef 14.12., 10:28 („dass der Leuchtschrank auch im Kampf auf jeden Fall leuchtet. Das ist elementar.“): brennt der Leuchtfunke
## in der Welt (Blatt „funke“, aufruf.gd starte), schwebt er im Kampfort über dem Helden wie dort (skripte/funke.gd, daten/funke.json);
## Licht nach dem Grad der Dunkelheit wie in der Welt (lage „funke_dunkel“), ohne Welt nach funke.json kampf_dunkel; wie die Fackel
## nicht nach draußen (Höhle)
var funke: Funke = null
func _funke_kampf() -> void:
	if fighter.hero == null or not bool(fighter.hero.get("funke", false)) or funke != null:
		return
	funke = Funke.neu(self, self)
	funke.selbst = true
	var ort := String(kampfort.ort) if kampfort != null else ""
	var zeit := String(kampfort.tageszeit) if kampfort != null else "tag"
	# 1211 (Chef 17.11., 23:56: „an den Grad der Dunkelheit orientieren und nicht an der Uhrzeit“): so dunkel wie eben in der Welt;
	# ohne Welt (Probe) nach der Tageszeit des Kampforts
	funke.dunkel = float(fighter.hero["funke_dunkel"]) if fighter.hero.has("funke_dunkel") else Funke.kampf_dunkel(ort, zeit)
	if kampfort != null:
		funke.licht.light_cull_mask = 0xFFFFF & ~int(kampfort.LICHTEBENE_DRAUSSEN)
	if is_inside_tree(): funke.richte(0.0)     # sonst setzt ihn das erste Bild (_process); setup läuft vor dem Einhängen


func _schild() -> String:
	var w = _in_hand()
	if w != null and bool(w.get("two", false)):     # 999 (268): eine zweihändige Waffe braucht die Schildhand
		return ""
	if fighter.hero.has("schild"):
		return String(fighter.hero["schild"])
	return OFF_HAND.get(fighter.hero.get("cls", ""), "")


## Goblin, Späher oder (Probe „Schamanen“) Schamane: Kennung der Modelle und der info.json
func _gob_art() -> String:
	if Mars.koerper_of(fighter.monster) == Mars.CALLED and _mein_ersatz() in [SHAMAN, KOBOLD]:
		return _mein_ersatz()
	return Mars.koerper_of(fighter.monster)


func _gob_kit() -> String:
	if Mars.koerper_of(fighter.monster) == Mars.GRAK:
		return GRAK_KITS[0]
	if Mars.koerper_of(fighter.monster) == Mars.KROGG:
		return KROGG_KITS[0]
	if Mars.koerper_of(fighter.monster) == SKELETT:     # 506: je Nummer ein Kit (Kurzschwert und Helm, Kurzschwert und Schild, Speer und Helm)
		return SKELETT_KITS[(_fell_nr() - 1) % SKELETT_KITS.size()]     # das Monster der Karte bringt sein Kit mit
	if Mars.koerper_of(fighter.monster) == WIEDERGAENGER:     # 506: je Nummer ein Kit (Lumpen, Leichenhemd, Kettenhemd)
		return WIEDERGAENGER_KITS[(_fell_nr() - 1) % WIEDERGAENGER_KITS.size()]
	var kits: Array = SCOUT_KITS if Mars.koerper_of(fighter.monster) == Mars.SCOUT else (SHAMAN_KITS if _gob_art() == SHAMAN else (KOBOLD_KITS if _gob_art() == KOBOLD else GOBLIN_KITS))
	return kits[(maxi(fighter.nr, 1) - 1) % kits.size()]


## 348.7: die Waffen des Kits (<art>-info.json „waffen“: rechte Hand, dann linke; leer = Hand frei), Griff nach den Maßen des Goblins
func _arm_goblin() -> void:
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	var f := FileAccess.open("res://kampf/daten/%s-info.json" % _gob_art(), FileAccess.READ)
	if sk == null or f == null:
		return
	var info: Dictionary = JSON.parse_string(f.get_as_text()).get(_gob_kit(), {})
	gob_h = info.get("groesse_cm", 110.0) / 100.0
	if not is_inside_tree():     # der Kampfort hängt die Figur erst nach setup() ein; vorher spielt der AnimationPlayer nichts
		await tree_entered
	# Goblin Runde 2: die Arme stehen in der Lauer vor dem Körper; Waffe und Schild nach der Haltung in Stehen ausrichten, nicht
	# nach der Ruhelage (hängender Arm), sonst zeigte die Klinge mit dem gehobenen Unterarm waagerecht nach vorn
	if anim and anim.has_animation("Stehen"):
		anim.play("Stehen")
		anim.seek(0.0, true)
		sk.force_update_all_bone_transforms()
	var w: Array = info.get("waffen", [])
	for i in mini(w.size(), 2):
		if String(w[i]) == "":
			continue
		# Runde 3 (Prüfer Runde 2: Schwert fast so lang wie der Goblin, Schild vom Kinn bis zu den Füßen): Waffen der Goblins kleiner
		var sz: float = GOB_SCHILD if String(w[i]).contains("shield") else (GOB_BOGEN * gob_h if String(w[i]) == "shortbow"
			else (info.get("koerper_cm", 108.0) / 108.0 if String(w[i]) == "staff-schamane" else GOB_WAFFE))
		# Kobold Runde 1b (Prüfer 1a: Schild bis zum Boden, Dolch so lang wie ein Kurzschwert): Schild und Dolch mit dem Träger
		# kleiner (der Speer ist für ihn gebaut, waffen.py)
		if _gob_art() == KOBOLD and String(w[i]) != "spear-rost":
			sz *= info.get("koerper_cm", 80.0) / 108.0
		if String(w[i]) == "greataxe-grak":
			sz = 1.0
		# 348.12 Probe CC0-Gerüst (goblin.py GERUEST=cc0): der Handknochen beginnt am Handgelenk, der Griff liegt näher
		var grip: float = info.get("griff_hand_m", 0.0) if info.get("geruest", "") == "cc0" else info.get("griff_m", GRIP_CM * CM)
		_hold(sk, "R" if i == 0 else "L", w[i], grip, info.get("handflaeche_m", PALM_CM * CM), sz, info.get("axt", {}))
	if _gob_art() == SKELETT:     # 506 (LISTE-FIGUREN „Skelett“ 3): in jeder Augenhöhle ein schwacher Glutpunkt (kaufskelett.py augen)
		for m in mats:
			m.set_shader_parameter("glut", 1.2)
	# 506 t274.14 (skelett_506: drei Skelette alle bei derselben Stelle der Ruheschleife): oben stellt Stehen auf 0 zurück, nachdem
	# setup() die Schleife schon je Figur versetzt hatte; danach wieder versetzt
	if fighter.monster != null and anim and anim.has_animation("Stehen") and anim.current_animation == "Stehen":
		_schleifen = 0
		_idle()
	# 709 (treffen_709 Krogg: Lücke 0,53 m; der Morgenstern hängt im Modell am Knochen „waffe“, krogg_gestalt.py, und galt nicht als
	# Waffe: _hieb nahm die Weite aus der info, die Messung die Hand): was im Modell an einem Knochen hängt und „Waffe“ heißt, ist sie
	if w.is_empty():
		for at in model.find_children("*", "BoneAttachment3D", true, false):
			if not at.has_meta("was") and at.find_children("Waffe*", "MeshInstance3D", true, false).size() > 0:
				at.set_meta("was", "waffe-im-modell")
	# 2.13 Kobold (Chef 10.12., 22:19: Schild im Modell soll als Schild zählen), Versuch 11.12. zurückgenommen: mit der Marke
	# „shield-im-modell“ am Anhänger mit dem Netz „Schild“ (nicht beim Späher, sein Bogen heißt auch so) misst hieb_844, dass der
	# Kobold mit Schild im „Hieb“ 4,9 cm durch den eigenen Schild schlägt (kobold_gestalt.py); erst das, dann die Marke
	if Mars.koerper_of(fighter.monster) == Mars.SCOUT:     # 601: der Späher schießt sichtbar (schuss.gd)
		var sch = preload("res://kampf/schuss.gd").new()
		sch.name = "Schuss"
		if sch.einrichten(sk):
			sk.add_child(sch)
			schuss = sch
		else:
			sch.free()
			print("601 Schuss %s: Gerüst ohne Arme" % fighter.id)
	if _gob_art() == SHAMAN:     # Augen und der Schädel am Stab glimmen grün (Eckfarbe mit Alpha 0; goblin.py, waffen.py)
		for m in mats:
			m.set_shader_parameter("glut", 1.8)     # Runde 1b (Prüfer 1a: nicht zu sehen) 2,5; 1c (Prüfer 1b: gelb statt grün) 1,8


## Hangs [what] (a .glb in metres, grip at its origin) on the forearm of [side]; the model is in metres too (held.glb, goblin-*.glb).
## [grip] from the forearm joint to the middle of the hand, [palm] half the hand's thickness (metres).
## [axt] (348.12 Grak Runde 2, goblin.py/grak_arme.py): Lage der Axt im Skelett in Stehen, Bild 0 (Griff, Achse, Schneide, linke Faust)
func _hold(sk: Skeleton3D, side: String, what: String, grip := GRIP_CM * CM, palm := PALM_CM * CM, size := 1.0, axt := {}, faust := {}) -> void:
	var p := "res://kampf/daten/%s.bin" % what
	var bi := sk.find_bone("fo%s-wr%s" % [side, side])
	if bi < 0:     # 348.12 CC0-Gerüst: Handknochen vom Handgelenk in Richtung des Unterarms (geruest.py lage)
		bi = sk.find_bone("hand_%s" % side.to_lower())
	if bi < 0 or not FileAccess.file_exists(p):
		return
	var w := ModellSpeicher.kopie(p)     # 1270.2
	if w == null:
		return
	_paint(w)
	var at := BoneAttachment3D.new()
	at.bone_name = sk.get_bone_name(bi)
	at.set_meta("was", what)     # 438: Messung (traegt())
	sk.add_child(at)
	at.add_child(w)
	# directions of the figure (+Z forward, +Y up, inward to the body) in the bone's own space
	# in the pose it stands in (Stehen), not the rest pose: the hanging arm turns the forearm (Prüfer: Klinge 40° nach oben)
	var rest := sk.get_bone_global_pose(bi).basis.orthonormalized().inverse()
	var down := rest * Vector3.DOWN
	var fwd := rest * Vector3.BACK
	var inward := rest * (Vector3.RIGHT if side == "R" else Vector3.LEFT)
	var b: Basis
	var o: Vector3
	var ss_griff: Dictionary = kampf_info.get("griff", {}).get("schild", {}) if what.contains("shield") and _ss() else {}
	if not ss_griff.is_empty():
		# 406: wie der Satz „Sword & Shield“ den Schild hält (held_kampf.py „griff“, aus dem Prefab): im Handrahmen (Handgelenk zum
		# Mittelfingerknöchel, quer vom Klein- zum Zeigefinger) die Fessel unseres Schilds dort, wo die Rückseite des Bretts des Satzes in
		# der Mitte liegt, Vorderseite und oben wie dort (Prüferbefund 01.11., 12:0x: vorher nur die Innenseite im Bild)
		var hr := sk.get_bone_global_rest(bi).affine_inverse()
		var s_ := side.to_lower()
		var h0: Vector3 = hr * sk.get_bone_global_rest(bi).origin
		var mf: Vector3 = hr * sk.get_bone_global_rest(sk.find_bone("middle_01_" + s_)).origin
		var zf: Vector3 = hr * sk.get_bone_global_rest(sk.find_bone("index_01_" + s_)).origin
		var kf: Vector3 = hr * sk.get_bone_global_rest(sk.find_bone("pinky_01_" + s_)).origin
		var hx := (mf - h0).normalized()
		var hz := hx.cross(zf - kf).normalized()
		var rb := Basis(hx, hz.cross(hx), hz)
		var lang := (mf - h0).length()
		var v3 := func(k: String) -> Vector3: return Vector3(ss_griff[k][0], ss_griff[k][1], ss_griff[k][2])
		var front: Vector3 = (rb * v3.call("vorn")).normalized()
		var up: Vector3 = rb * v3.call("oben")
		up = (up - front * up.dot(front)).normalized()
		b = Basis(up.cross(front), up, front)
		o = h0 + rb * (v3.call("griff") * lang)
		# 406 b (Chef 01.11., 20:2x: „bei beiden Schultern … Draufsicht, links am Schild … eine leichte Irritation“): der Schild sitzt
		# je Art um [tiefer, weiter vorn] m anders an der Fessel (SCHILD_LAGE; gemessen tests/schild_406.gd FASSUNG)
		var lage: Array = SCHILD_LAGE.get(what, [0.0, 0.0, 0.0, 0.0])
		o += b * Vector3(0.0, -lage[0], lage[1])
		b = b * Basis(Vector3.UP, deg_to_rad(-lage[3])) * Basis(Vector3.RIGHT, deg_to_rad(lage[2]))
		# 406a E3 Lauf 190 (Faust −50°: Finger noch 2,1–2,7 cm, Kleriker 3,7–4,0 cm vor der Vorderseite; Schild weiter vor schiebt den
		# Schwertarm hinein, Lauf 179): die Hand im Handgelenk um KNICK_GRAD nach hinten knicken, Knöchel weg von der Vorderseite; der
		# Schild bleibt, wo er war (hier um dieselbe Drehung zurück), die Faust dreht SchildFaust nach jeder Pose
		knick_achse = b.z.normalized().cross(hx).normalized()
		knick_knochen = bi
		var knick := Basis(knick_achse, deg_to_rad(KNICK_GRAD.get(_tracht(), 0.0)))
		knick_quat = knick.get_rotation_quaternion()
		b = knick.inverse() * b
		o = knick.inverse() * o
	elif what.contains("shield"):
		# Schild am Unterarm außen: Vorderseite nach außen, oben nach oben, die Fessel um den Unterarm
		b = Basis(fwd, -down, -inward)
		if fighter.monster != null:     # Goblin Runde 4 (Prüfer Runde 3, Chef 21:33 „so schwarz“): nach außen lag die Vorderseite im
			# eigenen Schatten und las sich von vorn als dunkles Oval; jetzt halb zum Gegner gedreht wie im alten Bild
			var front := (fwd * 0.75 - inward * 0.65).normalized()
			b = Basis((-down).cross(front), -down, front)
			o = Vector3(0, grip * 0.35, 0) - inward * 4.0 * CM + front * 3.0 * CM     # gedreht stach die Faust durchs Brett
		else:
			o = Vector3(0, grip * 0.35, 0) - inward * 4.0 * CM
	elif what.contains("bow"):
		# 348.7 Späher: Bogen ungespannt in Ruhe wie Dress.bow: aufrecht in der Faust, der obere Wurfarm 15° zum Gegner geneigt,
		# die Sehne zum Körper
		var up := (-down * cos(deg_to_rad(15.0)) + fwd * sin(deg_to_rad(15.0))).normalized()
		if fighter.monster != null:     # Späher Runde 2b (Prüfer 2a: der Bogen hängt vor den Beinen): oben 12° nach außen
			# Runde 3 (Sokrates statt Chef, 362; Prüfer, Diogenes 2: der Bogen steckt im Oberschenkel): oben 8° nach innen, so
			# steht der untere Wurfarm außen neben dem Bein (der Arm dazu weiter zur Seite, goblin.py)
			up = (up + inward * 0.14).normalized()
			# Runde 3b (Prüfer 3a: der Bogen steht 20–25° schräg, oben zum Kopf, unten zwischen die Beine): fast senkrecht, oben
			# nur 5° zum Gegner und 4° nach innen
			up = (-down + fwd * 0.09 + inward * 0.07).normalized()
			# Runde 3c (Prüfer, Diogenes 3b: der obere Wurfarm liegt auf dem Oberarm): oben 8° nach außen, weg vom Arm; die Faust
			# hängt jetzt neben der Hüfte, der untere Wurfarm bleibt neben dem Bein
			up = (-down + fwd * 0.09 - inward * 0.14).normalized()
			# Runde 4 (Sokrates statt Chef, 362: oberer Wurfarm nicht auf Unterarm oder Ellbogen; der Arm jetzt gestreckt schräg
			# nach außen, goblin.py): oben 11° zum Gegner und 14° nach außen, so steht er außen neben dem Arm, der untere
			# Wurfarm neben dem Bein; im Probebild frei: oben 1,7–2,2 cm vom Arm, 32 cm vom Rumpf, unten 23 cm vom Bein
			up = (-down + fwd * 0.2 - inward * 0.25).normalized()
		# Runde 1b (Prüfer 1a: von vorn nur ein Strich): Bogenebene seitlich, der Rücken nach außen und etwas vor, so zeigt er die Krümmung
		var aside := -inward * 0.9 + fwd * 0.3
		if fighter.monster != null:     # Späher Runde 4 (Prüfer 4a: der Bogen gerade, ohne Krümmung): der Rücken nach außen und
			# etwas zurück, so steht die Krümmung quer zur Kamera (82–90° statt 50°, probe.gd „Bogen …“)
			aside = -inward * 0.9 - fwd * 0.4
		var back := (aside - up * aside.dot(up)).normalized()
		b = Basis(back, up, back.cross(up))
		o = Vector3(0, grip, 0) + inward * palm
	elif what == "staff-schamane":
		# Schamane: Stab aufgestellt, senkrecht in der Faust, der Schädel zum Gegner (waffen.py: +X); in der Faust so weit
		# geschoben, dass der Fuß (60 cm unter dem Ursprung, für 108 cm gebaut) am Boden steht
		var up := -down
		b = Basis(fwd, up, fwd.cross(up))
		var hand_y: float = (sk.get_bone_global_pose(bi) * Vector3(0, grip, 0)).y
		o = Vector3(0, grip, 0) + inward * palm + up * (0.60 * size - hand_y)
	elif what == "greataxe-grak" and axt.has("griff"):
		# Runde 2 (Prüfer r1: die Axt in keiner Hand, im Hieb bleibt sie stehen): die Arme sind beim Bau an die Axt gestellt
		# (grak_arme.py); hier nur ihre Lage aus Stehen, Bild 0, in den Raum der rechten Hand, so folgt sie der Faust in jeder Bewegung
		var hand := sk.get_bone_global_pose(bi).affine_inverse()
		var p3 := {}
		for k in ["griff", "achse", "schneide", "links"]:
			p3[k] = Vector3(axt[k][0], axt[k][1], axt[k][2])
		var ax: Vector3 = (hand.basis * (p3["achse"] as Vector3)).normalized()
		var edge: Vector3 = hand.basis * (p3["schneide"] as Vector3)
		edge = (edge - ax * edge.dot(ax)).normalized()
		b = Basis(edge, ax, edge.cross(ax))
		o = hand * (p3["griff"] as Vector3)
		w.set_meta("links", sk.get_bone_global_pose(sk.find_bone("hand_l")).affine_inverse() * (p3["links"] as Vector3))
	elif what == "greataxe-grak":
		# Grak: der Stiel steil vor dem Körper nach oben, etwas nach außen und vor, der Kopf über der rechten Schulter, die
		# Schneide nach vorn; die linke Faust hält ihn 38 cm tiefer am Stielende (ual_lauer.py GRAK_HALT, gleiche Richtung)
		var ax := (-inward * 0.30 + fwd * 0.12 - down * 0.95).normalized()
		var edge := (fwd - ax * fwd.dot(ax)).normalized()
		b = Basis(edge, ax, edge.cross(ax))
		o = Vector3(0, grip, 0) + inward * palm
	elif not faust.is_empty() and not what.contains("bow") and what not in STAFFS:
		# 403 Kaufkörper: Griff im Faustloch, Klinge (Stab) längs des Faustlochs zum Daumen hin, Schneide in der Ebene mit dem Handknochen
		var ax: Vector3 = (faust["achse"] as Vector3).normalized()
		var edge := Vector3.UP - ax * Vector3.UP.dot(ax)
		edge = edge.normalized() if edge.length() > 0.01 else ax.cross(Vector3.RIGHT).normalized()
		b = Basis(edge, ax, edge.cross(ax))
		o = faust["griff"]
	elif what in STAFFS:
		# Stab senkrecht neben dem Körper, in der Mitte gefasst; 403 Kaufkörper: im Faustloch (Prüfer Film 403: längs des Faustlochs
		# zeigte der Stab in Kampfstehen waagerecht auf den Nachbarn und lief durch die Beine)
		b = Basis(fwd, -down, fwd.cross(-down))
		o = faust["griff"] if not faust.is_empty() else Vector3(0, grip, 0) + inward * palm
	else:
		# Klinge wie die alte Bereitschaft (HeroFigure.READY weapon = 0,2 außen, 0,85 oben, 0,45 vorn), Schneide vorn und hinten;
		# nie waagerecht nach vorn auf Hüfthöhe (DESIGN-ABNAHME, Silhouetten)
		var ax := (-inward * 0.2 - down * 0.85 + fwd * 0.45).normalized()
		if fighter.monster != null:     # Goblin Runde 3 (Prüfer Runde 2: Klinge nach oben hinten „wie präsentieren“): Spitze zum Gegner
			ax = (-inward * 0.1 - down * 0.6 + fwd * 0.8).normalized()
		var edge := (fwd - ax * fwd.dot(ax)).normalized()
		b = Basis(edge, ax, edge.cross(ax))
		o = Vector3(0, grip, 0) + inward * palm
	w.transform = Transform3D(Basis(b.x * size, b.y * size, b.z * size), o)
	# 999: der Bogen des Helden links ist seine Waffe (cast_point: der Pfeil geht vom Bogen aus); beim Späher bleibt es, wie es war
	w.name = "Waffe" if side == "R" or (fighter.monster == null and what.contains("bow")) else "Schild"
	w.set_meta("stab", what in STAFFS or what in ["staff-schamane", "wand"])     # 348.7b: Zauber ab der Stabspitze (cast_point); 1587 Zauberstab
	# 175 C (Chef 17.12., 08:15; Griff am Ende, Sokrates 08:16 „Punkt 1, der Griff am Ende … passen so“): in Stab_vor und Stab_sprung hält
	# der Held den Stab wie der Satz sein Schwert (regeln/stab.json, Handrahmen wie der Schild oben), die Mitte mitte_m vor der Hand;
	# sonst wie bisher. Gewechselt wird mit der Bewegung (_stab_griff: in _process, beim Messen in _hieb_bahn und stab_kapseln)
	if what in STAFFS and side == "R" and fighter.monster == null and not _stab_regel().is_empty() and sk.find_bone("middle_01_r") >= 0:
		var hr2 := sk.get_bone_global_rest(bi).affine_inverse()
		var h2: Vector3 = hr2 * sk.get_bone_global_rest(bi).origin
		var mf2: Vector3 = hr2 * sk.get_bone_global_rest(sk.find_bone("middle_01_r")).origin
		var zf2: Vector3 = hr2 * sk.get_bone_global_rest(sk.find_bone("index_01_r")).origin
		var kf2: Vector3 = hr2 * sk.get_bone_global_rest(sk.find_bone("pinky_01_r")).origin
		var hx2 := (mf2 - h2).normalized()
		var hz2 := hx2.cross(zf2 - kf2).normalized()
		var rb2 := Basis(hx2, hz2.cross(hx2), hz2)
		var g3 := func(k: String) -> Vector3: return Vector3(stab_regel[k][0], stab_regel[k][1], stab_regel[k][2])
		var ax2: Vector3 = (rb2 * g3.call("klinge")).normalized()
		var qx: Vector3 = rb2 * Vector3(0, 0, 1)
		qx = (qx - ax2 * qx.dot(ax2)).normalized()
		var o2: Vector3 = h2 + rb2 * (g3.call("griff") * (mf2 - h2).length()) + ax2 * float(stab_regel["mitte_m"])
		w.set_meta("griff_zwei", Transform3D(Basis(qx * size, ax2 * size, qx.cross(ax2) * size), o2))
		stab_waffe = w
	if what in ["staff", "wand"]:     # 1587: Kristall und Kugel glimmen (waffen.py, Eckfarbe mit Alpha 0)
		for m: Material in mats.slice(mats.size() - _count_meshes(w)):
			(m as ShaderMaterial).set_shader_parameter("glut", 1.6)
	if fighter.monster != null and (what in ["shortbow", "staff-schamane"] or what.ends_with("-rost") or what.ends_with("-grob")):
		# Späher Runde 1c (Prüfer 1a, 1b: der Bogen ein schwarzer Strich, die Tusche ist breiter als der Wurfarm): ohne Tusche wie
		# Held und Söldner (Schablone 2), so liest sich das Holz mit der Krümmung
		# Goblin Runde 6 (Prüfer Runde 5: Säbel mit der Umrisslinie ganz schwarz, Beil und Dolch Klumpen): Goblinwaffen ebenso
		for m: Material in mats.slice(mats.size() - _count_meshes(w)):
			(m as ShaderMaterial).shader = toon_mark()


func _count_meshes(n: Node) -> int:
	var c := 0
	if n is MeshInstance3D:
		c += (n as MeshInstance3D).mesh.get_surface_count()
	for k in n.get_children():
		c += _count_meshes(k)
	return c


# Schablone wie Toms gebiet.gd toon_mark: 2 = Held, Söldner und ihre Waffen mit feinerer Tusche (Prüfer Stand 7: Tusche frass
# Stab, Klinge und Schild), im Schatten aufgehellt wie held.gd (fill 0,42 am Tag)
static var marked: Shader

static func toon_mark() -> Shader:
	if marked == null:
		var toon: Shader = load("res://kampf/toon.gdshader")
		marked = Shader.new()
		marked.code = toon.code.replace("render_mode cull_disabled, specular_disabled;", "render_mode cull_disabled, specular_disabled;\nstencil_mode write, compare_always, 2;")
	return marked


# 348.13a Runde 7 (Probe TUSCHE=licht, Tom): Gegner mit eigener Schablone 3; ohne sie zeichnete die Welttusche (1,3 x 1,7 statt
# 0,8 x 1,5 am Helden) die Goblins: am Rechner gemessen 2200 bis 4300 Tuschepunkte je Goblin schon ohne breiten Umriss
static var marked_gegner: Shader

static func toon_gegner() -> Shader:
	if marked_gegner == null:
		var toon: Shader = load("res://kampf/toon.gdshader")
		marked_gegner = Shader.new()
		marked_gegner.code = toon.code.replace("render_mode cull_disabled, specular_disabled;", "render_mode cull_disabled, specular_disabled;\nstencil_mode write, compare_always, 3;")
	return marked_gegner


func _toon(c: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if fighter != null and fighter.side == "PARTY":
		m.shader = toon_mark()
		m.set_shader_parameter("fill", 0.42)
	elif load("res://kampf/kampfort.gd").tusche() == "licht":     # 348.13a: Vorgabe Tusche nach Licht
		m.shader = toon_gegner()
		# 348.13a (Prüfer r9: der hintere Goblin hebt sich vom Weg kaum ab; Tom: Goblins aufhellen): Mindesthelligkeit im Schatten
		if GOB_FILL > 0.0 and fighter != null and fighter.monster != null and String(Mars.koerper_of(fighter.monster)).begins_with("goblin"):
			m.set_shader_parameter("fill", GOB_FILL)
		# Bosse (Krogg, Grak) in der dunklen Höhle leicht aufgehellt; Wert aus daten/kampfort_licht.json (hoehle.boss_fill)
		elif fighter != null and fighter.monster != null and String(Mars.koerper_of(fighter.monster)) in [Mars.KROGG, Mars.GRAK]:
			var bf := boss_fill()
			if bf > 0.0:
				m.set_shader_parameter("fill", bf)
	else:
		m.shader = load("res://kampf/toon.gdshader")
	var img := Image.create(4, 4, false, Image.FORMAT_RGB8)
	img.fill(c)
	m.set_shader_parameter("tex", ImageTexture.create_from_image(img))
	m.set_shader_parameter("glow_col", Color(0.9, 0.1, 0.05))
	return m


func _paint(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var tex: Texture2D = null
			if src is BaseMaterial3D:
				tex = (src as BaseMaterial3D).albedo_texture
			var m := _toon(Color.WHITE)
			if tex:
				m.set_shader_parameter("tex", tex)
				Relief.setze(m, tex)   # Ludwig 10.12.: Relief der Kaufmodelle (daten/relief.json)
			# 506 Grabhund (kaufgrabhund.py): Mähne und Schwanzhaar sind Haarkarten mit Durchsicht (glTF „MASK“); toon.gdshader schneidet aus
			if src is BaseMaterial3D and (src as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
				m.set_shader_parameter("schnitt", (src as BaseMaterial3D).alpha_scissor_threshold)
			# 995 (Chef 11.11., 20:58: „klar erkennbare Augen in einer klaren Farbe“): Stoff „Auge“ (kaufgrabhund.py) leuchtet leicht
			if src != null and src.resource_name == "Auge":
				m.set_shader_parameter("glow_tex", float(OS.get_environment("AUGE_GLUT")) if OS.has_environment("AUGE_GLUT") else AUGE_GLUT)
			mi.set_surface_override_material(i, m)
			mats.append(m)
	for c in n.get_children():
		_paint(c)


func _find(n: Node, cls: String) -> Node:
	if n.get_class() == cls:
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r:
			return r
	return null


## 2179: [sofort] dreht auch Held und Gefährten in diesem Bild zum Feind (Aufstellung, Rechnung in _face_sanft); sonst drehen sie
## mit der Drehbewegung in _process (_partei_blick)
func _face(dir := Vector3.ZERO, sofort := false) -> void:
	var d: Vector3 = dir if dir != Vector3.ZERO else kampfort.facing(fighter.side == "FOES")
	# 1072, Fund t293.1 (Chef 16.11., 17:41: „dazu muss der Wolf halt auch in die richtige Richtung gucken … Orientiert sein.“): wer
	# seinen Platz am Gegner hält, steht oft schräg oder in der Flanke; die Achse des Kampforts drehte den Rumpf dort höchstens 32° zum
	# Ziel, den Rest nur der Hals. Am eigenen Platz gilt darum die Richtung zum Ziel als Achse, der Rumpf steht zum Ziel
	# 1453 (dreh_1072 Flanke +120°, am Rechner mit Kaufwolf: nach hinten getauscht ohne Platz im Bild verlor er den eigenen Platz und
	# stand bis zu seinem Zug noch neben dem Helden, den Rumpf 112° neben dem Ziel): ebenso, wer angesagt hat und noch am Gegner steht
	# 2065 (Chef 29.11., 13:40: „wenn er bei seiner Position, zu der er wollte, … angekommen ist, sich wieder zum Gegner drehen“;
	# DESIGN-GEGNER.md 5 „am Ziel zurückdrehen“): ein Gegner außer auf der Flucht hat in Ruhe den Gegner als Achse (gegner_ruhe),
	# nicht die Achse des Kampforts; die galt für die Reihen, an den Plätzen der Arena um das Ziel stand er damit bis 131° daneben.
	# Jedes Wegende dreht über _face (_turn_home, Ende von _tier_heim, _back_home, …), in Ruhe hält es _process
	var gg = gegner_ruhe() if dir == Vector3.ZERO else null
	# Schritt 4 (Chef 14.12., 15:00 „Nein, das Bild, die Ebene berechnet das. Die Ebene hat doch auch eine Ausrichtung“): ein Gegner
	# steht in Ruhe zum Blick der Ebene (ebene.gd blicke_jetzt), nicht halb seitlich und nicht zu einem Ziel, das das Bild wählt
	var ebene_ruhe: bool = dir == Vector3.ZERO and _ebene_passt(gg)
	if ebene_ruhe:
		d = Vector3(sin(ebene_blick), 0.0, cos(ebene_blick))
		gg = null
	if gg != null:
		var zg := Vector3(gg.position.x - position.x, 0.0, gg.position.z - position.z)
		if zg.length() > 0.01:
			d = zg.normalized()
		# 2179 (Chef 02.12., 07:18: „nicht wieder Lego-Figuren auf der Stelle drehen“): die Partei dreht in Ruhe mit Schritten
		if fighter.monster == null and not sofort:
			return     # Dreh in _partei_blick: mit Drehen_L/R, ohne Kaufmodell nach und nach (Prüfer Dirk 11:35)
	elif not ebene_ruhe and dir == Vector3.ZERO and aim != null and is_instance_valid(aim) and kampfort and (kampfort.platz_eigen.has(fighter.id) \
			or angesagt != null and aim.clearance(position) <= kampfort.KONTAKT_M * _scale()):
		var zu := Vector3(aim.position.x - position.x, 0.0, aim.position.z - position.z)
		if zu.length() > 0.01:
			d = zu.normalized()
	# Wölfe in Ruhe halb seitlich wie im alten Bild: von vorn verkürzt las sich der Rumpf als Buckel ohne Hals (Prüfer Runde 10)
	var look := 0.0
	if dir == Vector3.ZERO and vier(fighter) and (is_nan(ebene_blick) or flieht):
		var turn: float = float(OS.get_environment("WOLFDREH")) if OS.has_environment("WOLFDREH") else WOLF_TURN
		# dreh_1072 (Lauf 47347345086: Wolf mit Ansage, aber ohne aim, stand 12° halb seitlich, mit Nachdrehen bis 31° neben dem
		# Helden): ohne aim gilt der Gegner in Ruhe (gegner_ruhe) als Ziel
		var ziel_r: Variant = aim if aim != null and is_instance_valid(aim) and not aim.down and aim.dead_at < 0 else gg
		if ziel_r != null:
			# Mit Ziel: Rumpf zum Ziel, aber nur im Bereich, in dem die Kamera ihn halb seitlich sieht (zur Kamera hin gedreht
			# las er sich frontal als Säule ohne Hals, Prüfer Runde 12); den Rest dreht der Hals, so blickt jeder auf sein Ziel
			var to: float = rad_to_deg(d.signed_angle_to(ziel_r.position - position, Vector3.UP))
			var body := clampf(to, turn - 20.0, turn + 20.0)
			look = to - body
			turn = body
		# Fledermaus Runde 4 (Prüfer 3b: die Schwarze hing 35° schräg „wie abstürzend“, Flügelkeil über dem Kopf): der zum Ziel gedrehte
		# Rumpf kippte die gespreizten Flügel am Schirm (gemessen 28° bei 29° Drehung). Sie hält den Rumpf zur Kamera, der Kopf blickt
		var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
		if _mein_ersatz() == "giant_bat" and cam != null:
			var zc := cam.global_position - global_position
			zc.y = 0.0
			var front: float = rad_to_deg(d.signed_angle_to(zc, Vector3.UP))
			look += turn - front
			turn = front
		d = d.rotated(Vector3.UP, deg_to_rad(turn))
	if neck:
		neck.want = look
	# 2179 (blick_2179 am Stand main: Held und Gefährten drehten beim Losgehen, Ausholen und Zurücktreten bis 155° in einem Bild):
	# die Partei dreht auch dorthin nach und nach (_partei_blick, PARTEI_DREH_DPS), nie in einem Bild
	if fighter.monster == null and dir != Vector3.ZERO and not sofort:
		blick_soll = atan2(d.x, d.z)
		if anim and String(anim.current_animation).begins_with("Drehen"):
			anim.speed_scale = 1.0     # Tempo der Drehbewegung (_drehe_vor) gilt nicht für die nächste
		return
	# 2199 (drehschritt_2199: die Ratte sprang nach dem Biss 7° in einem Bild zurück zur Körperachse): ein Tier mit Pfotenhalt dreht
	# am Wegende einen Rest unter DREH_RUHE nicht, der Hals blickt (wie _face_sanft in Ruhe); mit Blick der Ebene dreht _face_sanft (Konrad 14.12.)
	if fighter.monster != null and halt != null and dir == Vector3.ZERO and not sofort \
			and (ebene_ruhe or absf(angle_difference(rotation.y, atan2(d.x, d.z))) < deg_to_rad(DREH_RUHE)):
		return
	# 2199 (drehschritt_2199: nach dem Hieb sprang der Held ohne nächsten Feind 3–4° in einem Bild zur Achse des Kampforts): die Partei
	# dreht in Ruhe nur in _partei_blick
	if fighter.monster == null and dir == Vector3.ZERO and not sofort:
		return
	rotation.y = atan2(d.x, d.z)


## 2065: zu wem ein Gegner in Ruhe den Rumpf dreht: das Ziel seiner Ansage, sonst der nächste Feind (Rand bis zur eigenen Mitte, wie
## kampfort._platz_am_gegner); null auf der Flucht und ohne Feind
## 2179 (Chef 02.12., 07:15: „der Held selbst orientiert sich nicht zum Gegner, wenn er abwehren will oder darauf wartet, dass er
## angegriffen wird“): dieselbe Regel für Held und Gefährten, vorher null für sie (sie blickten zur Achse des Kampforts)
func gegner_ruhe():
	if flieht or kampfort == null:
		return null
	if aim != null and is_instance_valid(aim) and not aim.down and aim.dead_at < 0:
		return aim
	var best = null
	var rand := INF
	for o: Variant in kampfort.figures.values():
		if o.fighter.side != fighter.side and o.visible and not o.down and o.dead_at < 0:
			var r: float = o.clearance(position)
			if r < rand:
				rand = r
				best = o
	return best


## Runde 16 (Prüfer Runde 15: beim schwarzen kreuzte der gehobene Lauf das Standbein): scharren mit dem Vorderlauf, der der Kamera
## näher ist (Modell: links = +X); der ferne lag von hier aus vor dem nahen
func scharren_name() -> String:
	var cam := get_viewport().get_camera_3d()
	if cam == null or anim == null or not anim.has_animation("ScharrenR"):
		return "Scharren"
	var local := global_transform.basis.inverse() * (cam.global_position - global_position)
	return "Scharren" if local.x > 0.0 else "ScharrenR"


func _play(name: String, blend := 0.15) -> void:
	if anim and not anim.has_animation(name):
		name = ALIAS.get(name, name)
	if anim and name == "Sprung" and not anim.has_animation(name) and anim.has_animation("Sprungbiss"):
		name = "Sprungbiss"     # 348.12f: die Kaufratte springt mit dem Sprungbiss der Quelle an
	if anim and name in ["Biss", "Hauer"] and not anim.has_animation(name) and anim.has_animation("Hieb"):
		name = "Hieb"     # 348.12 Runde 3: Goblin auf dem CC0-Gerüst schlägt (sonst schnellt er nur vor)
	if liegt_lage != "" and not (name.begins_with("Auf_") or name.begins_with("Sturz_")):
		return     # 438a: wer liegt, bleibt liegen, bis er aufsteht (kein Zucken, keine Abwehr, keine Wende im Liegen)
	if not _stopp.is_empty() and String(_stopp.get("speer_z_phase", "")) == "auszug" and name != schlag_name and not name.begins_with("Sturz_"):
		return     # Bello 30.12., 07:22: gerades Herausziehen des Speers nicht durch Idle/Drehen unterbrechen!
	if anim and anim.has_animation(name):
		anim.clear_queue()     # 453: eine angehängte Grundhaltung (nach einer Ruhebewegung) gilt nicht mehr, sobald etwas anderes beginnt
		# 2199 (wolf_mess_438: nach der Wende vor der Abwehr lief SS_ParryLeft mit dem Tempo der Wende doppelt so schnell, endete vor
		# _idle_wenn_frei, der Held stand ohne Bewegung): das Tempo der Drehbewegung (_drehe_vor) gilt nur für sie
		if fighter.monster == null and not name.begins_with("Drehen"):
			anim.speed_scale = 1.0
			# 2199 (drehschritt_2199: im ersten Bild von Treffer oder Hieb drehte der Rumpf noch 1–4° ohne Schritte): eine Bewegung im
			# Stand beendet eine laufende Drehung sofort (wie _partei_blick)
			if (not is_nan(blick_soll) or wende != "" and name != wende) and not name in PARTEI_GRUND and not _ist_gang(name):
				blick_soll = NAN
				blick_dps = PARTEI_DREH_DPS
				wende = ""
				# der Schritt dieses Bilds gehörte zur Drehung, die jetzt endet: er fällt weg, sonst dreht der Rumpf im ersten Bild der
				# neuen Bewegung
				if _yaw_bild == Engine.get_process_frames():
					rotation.y = _yaw_vor
		# Chef 20.12. (Kampfstehen ohne Schild): Hieb, Treffer und Ausweichen beginnen in der Haltung mit Schild; aus der erhobenen Klinge
		# sprang sie mit der kurzen Blende (0,03–0,08 s). Die Paraden P1_ beginnen schon in der neuen Haltung
		if anim.current_animation == "P1_IdleCombat" and not name.begins_with("P1_"):
			blend = maxf(blend, float(_parade_gegner_regel().get("held_stand_blende_s", 0.0)))
		# rapier_schwenk_333: nach Drehen_L/R mit gehaltenen Armen (WAFFEN_ARME in SS_IdleCombat@0.0) darf die neue Bewegung nicht aus
		# der verdeckten abgesenkten Drehen-Armpose überblenden; Rumpf und Beine blenden weich über (DREH_AUS_BLENDE_S), während
		# schild_halt die Arme direkt aus SS_IdleCombat@0.0 in die reine Zielpose führt (kein ~20-cm-Sprung, kein falsches Blut auf Bild 0).
		var aus_dreh := (_schild_dreht or (schild_halt != null and schild_halt.ziel_an != null)) and not name.begins_with("Drehen") and not name.begins_with("SS_GetHit") and name != "Treffer"
		var spd: float = float(tempo.get(name, 1.0))
		if aus_dreh:
			_schild_dreht = false
			if schild_halt != null and schild_halt.active:
				blend = maxf(blend, DREH_AUS_BLENDE_S)
				_schild_ausblenden(name, blend * maxf(absf(spd), 0.01))
			else:
				_schild_halten(false)
		anim.play(name, blend, spd)


## 453.1 (Chef 01.11., 13:0x: „dass unsere Helden unsere zwei immer gleich atmen … nicht so heftig … nach einer Abwehr ein bisschen
## schneller und dann wieder ruhiger“): Held und Söldner atmen als eigene Schicht (atem.gd), je Figur eigener Takt und Versatz. Die
## Ruhebewegung der UAL (Idle_Loop, aus ihr Kampfstehen in kampf.py) atmet selbst zweimal in 2,5 s (Schulter 2,1 cm, Kopf 4°; gemessen
## 01.11.), beide Helden im Gleichtakt: in den Ruhebewegungen des Kampfs bleibt darum ihr erstes Bild stehen (_ohne_atem), das auch
## Anfang und Ende jeder Kampfbewegung ist, und nur die Schicht atmet.
const ATEM_RUHE := ["Kampfstehen", "P1_IdleCombat", "Stehen", "SS_IdleCombat"]
var atem = null

func _atem_an() -> void:
	if anim == null or OS.get_environment("ATEM_ALT") != "":     # Prüfschalter ATEM_ALT=1: wie vorher (Vergleichsfilm)
		return
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if fighter.monster != null:
		# 453 r2: der Kaufwolf atmet als Schicht unter jeder Bewegung, je Wolf eigener Takt (atem_tier.gd)
		var Tier = preload("res://kampf/atem_tier.gd")
		# 1166 (453a B, Chef 02.11.: „gilt für alle Vierbeiner“): jedes Tier mit erkennbarem Rücken, nicht nur Wolfsknochen
		if sk != null and Tier.passt(sk):
			atem = Tier.new()
			atem.name = "Atem"
			atem.knochen_setzen(sk)
			if atem.halten_name != Tier.HALTEN:     # nicht der Wolf: Heben nach der Länge des Rückens (atem_tier.gd, beim ersten Bild)
				atem.groesse = -1.0     # Lauf 43483231093: hoehe_m gab der Ratte 2,0 (doppelt so tief wie der Wolf), dem Grabhund 1,5–1,7
			atem.eigen(hash(String(fighter.id)))
			sk.add_child(atem)
			if OS.get_environment("SCHAU_1166") != "":
				print("1166 Atem %s: Rippen %s, halten %s, von %s, Größe %.2f" % [fighter.id, atem.rippen_def, atem.halten_name, atem.von_name, atem.groesse])
		elif OS.get_environment("SCHAU_1166") != "":
			print("1166 Atem %s: kein Rücken (%s)" % [fighter.id, "kein Skelett" if sk == null else "%d Knochen" % sk.get_bone_count()])
		return
	if not kauf:
		return
	if sk == null or sk.find_bone("spine_03") < 0:
		return
	for n in ATEM_RUHE:
		if anim.has_animation(n):
			_ohne_atem(anim.get_animation(n))
	atem = preload("res://kampf/atem.gd").new()
	atem.name = "Atem"
	atem.eigen_kampf(hash(String(fighter.id)))     # 453.1 Feld 2: im Kampf „einen Tick schneller“, Steigerung sichtbar
	atem.ausgleich = true     # 453.1 (Chef 19:5x): der fernere Held atmet im Bild so deutlich wie der nähere
	sk.add_child(atem)
	# 438a Teil 2: gesenkte Klinge gegen Gegner, die ihn überragen (kampf/klinge_tief.gd, regeln/klinge.json)
	if klinge_regel.is_empty() and FileAccess.file_exists(KLINGE_REGEL):
		var kj: Variant = JSON.parse_string(FileAccess.get_file_as_string(KLINGE_REGEL))
		if kj is Dictionary:
			klinge_regel = kj
	if not klinge_regel.is_empty() and OS.get_environment("OHNE_KLINGE_TIEF") == "":
		klinge_tief = preload("res://kampf/klinge_tief.gd").new()
		klinge_tief.name = "KlingeTief"
		klinge_tief.regel = klinge_regel
		sk.add_child(klinge_tief)
	if stich_regel.is_empty() and FileAccess.file_exists(STICH_REGEL):
		var sj: Variant = JSON.parse_string(FileAccess.get_file_as_string(STICH_REGEL))
		if sj is Dictionary:
			stich_regel = sj
	if not stich_regel.is_empty():
		stoss_hoehe = preload("res://kampf/stoss_hoehe.gd").new()
		stoss_hoehe.name = "StossHoehe"
		stoss_hoehe.regel = stich_regel
		stoss_hoehe.anim = anim
		sk.add_child(stoss_hoehe)


const STICH_REGEL := "res://regeln/stich.json"
static var stich_regel: Dictionary = {}
var stoss_hoehe: Variant = null


const KLINGE_REGEL := "res://regeln/klinge.json"
static var klinge_regel: Dictionary = {}
## Neuss 196: regeln/klinge.json auch ohne Kampfhaltung (Messungen, klingen_kapseln vor dem Aufbau)
static func _klinge_regel_laden() -> Dictionary:
	if klinge_regel.is_empty() and FileAccess.file_exists(KLINGE_REGEL):
		var kj: Variant = JSON.parse_string(FileAccess.get_file_as_string(KLINGE_REGEL))
		if kj is Dictionary:
			klinge_regel = kj
	return klinge_regel
var klinge_tief: Variant = null
var wehr_gegen: Variant = null     # der Angreifer, gegen den die laufende Abwehr gilt (kampfort.gd)


## 438a Teil 2: senkt er jetzt die Klinge? Nur in der Ruhe der Kampfhaltung (klinge.json bewegungen), mit der gemessenen Waffe und
## dem gemessenen Schild, und nur, wenn der nächste Gegner ihn überragt
func _klinge_ziel() -> float:
	if klinge_tief == null or anim == null or down or liegt_lage != "" or not _ss():
		return 0.0
	# steht die Bewegung (nach dem eigenen Hieb hält der Spieler an), gilt die zuletzt gesetzte
	var bew := String(anim.current_animation) if anim.is_playing() else String(anim.assigned_animation)
	if not bew in klinge_regel.get("bewegungen", []) or (tween and tween.is_running()):
		return 0.0
	var w = _in_hand()
	if w == null or not String(w.id) in klinge_regel.get("waffen", []) or not _schild() in klinge_regel.get("schilde", []):
		return 0.0
	# in der Abwehr zählt der Angreifer, gegen den sie gilt (kampfort.gd setzt wehr_gegen), wie in der Ebene (ebene.gd klinge_tief)
	var g: Variant = wehr_gegen if bew != "SS_IdleCombat" and wehr_gegen != null and is_instance_valid(wehr_gegen) else gegner_ruhe()
	if g == null or not is_instance_valid(g) or g.down or g.anim == null or not g.anim.has_animation("Biss"):     # nur gegen Beißer
		return 0.0
	var mein := hoehe_oben()
	var sein: float = g.hoehe_oben()
	if is_inf(mein) or is_inf(sein) or sein < mein * float(klinge_regel.get("ab_hoehe", INF)):
		return 0.0
	return 1.0


## jede Spur hält ihren ersten Schlüssel (die Bibliothek gehört nur dieser Figur, HeldFigur.baue und _kaufheld kopieren)
static func _ohne_atem(an: Animation) -> void:
	for t in an.get_track_count():
		var ty := an.track_get_type(t)
		if ty != Animation.TYPE_ROTATION_3D and ty != Animation.TYPE_POSITION_3D:
			continue
		while an.track_get_key_count(t) > 1:
			an.track_remove_key(t, an.track_get_key_count(t) - 1)


## 453.1: nach Angriff, Ausweichen, Treffer schneller und tiefer atmen, dann abklingend (atem.gd)
func _schnaufen(wie_sehr: float) -> void:
	if atem != null:
		atem.anstrengen(wie_sehr)


## 438: Ruhe nach Treffer oder Ausweichen nur, wenn es nicht unterwegs ist (sonst glitt es in Stehen weiter)
func _idle_wenn_frei() -> void:
	# (5a, Chef 14.12., 14:58 „an einer Schnur … auf Rollschuhen … die Beine bewegt er nicht“): das Ende des Zuckens nach einem
	# Freischlag stellte den rennenden Fliehenden in die Grundhaltung, der Lauf ging ohne Beine weiter
	if flieht and tween != null and tween.is_running():
		return
	if weg.is_empty() or not lunging():
		_idle()


## 406 (Chef 01.11., 13:0x, Archiv 406: neu mit Sword & Shield; 13:1x: „Sein Schild hängt drunter … reißt dann das Schild hoch“):
## der Kaufheld mit Schild (Klinge oder Stab) kämpft mit dem gekauften Satz „Sword & Shield“ (held_kampf.py, Vorsilbe SS_): steht in
## Kampfhaltung mit erhobenem Schild, wehrt mit dem Schild ab, geht und rennt mit Schild. OHNE_SS=1: wie vorher (Vergleich)
static func _stab_regel() -> Dictionary:
	if stab_regel.is_empty() and FileAccess.file_exists(STAB_REGEL):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(STAB_REGEL))
		if j is Dictionary:
			stab_regel = j
	return stab_regel


## 175 C: der Stab wechselt mit der Bewegung zwischen dem Griff am Ende (Stabschläge) und dem bisherigen. In den Stabschlägen ruht die
## feste Faust (feste_faust.gd, sie dreht sonst die Hand längs des stehenden Stabs), danach steht der Stab wieder, wo er vorher war
var _stab_zwei := false
var _stab_vorher := Transform3D()
func _stab_griff(nm: String) -> void:
	if stab_waffe == null or not is_instance_valid(stab_waffe):
		return
	var zwei := nm.begins_with("Stab_")
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	var ff := sk.get_node_or_null("FesteFaust") as SkeletonModifier3D if sk else null
	if zwei and not _stab_zwei:
		_stab_vorher = stab_waffe.transform
		if ff:
			ff.active = false
	elif not zwei and _stab_zwei:
		stab_waffe.transform = _stab_vorher
		if ff:
			ff.active = true
	if zwei:
		stab_waffe.transform = stab_waffe.get_meta("griff_zwei")
	_stab_zwei = zwei
	_pose_ver += 1


## 175 C: führt der Held einen Stab und sind die Stabschläge geladen?
func stab_schlaege() -> Array:
	if stab_waffe == null or anim == null:
		return []
	return (_stab_regel().get("wechsel", []) as Array).filter(func(x: Variant) -> bool: return anim.has_animation(String(x)))


func _ss() -> bool:
	return kauf and anim != null and anim.has_animation("SS_IdleCombat") and _schild() != "" and OS.get_environment("OHNE_SS") == ""


const EINHAND_HIEBE := ["P1_AttackA", "P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz", "P1_AttackC"]     # ANIMSET 1 HANDED MELEE WEAPON (held_kampf.py) + tiefer/kurzer Stich (333.5)
const EINHAND_STICHE := ["P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz"]     # Testbuild 333.5: Stich-Varianten fuer PIERCING / Rapier
const SPEER_STOESSE := Arena.SPEER_STOESSE     # Speer: nur Stoßbewegungen (gemeinsame Quelle mit arena.gd form_hand), nie Schwert-Hiebe
var stich_nr := 0


func _ist_speer() -> bool:
	var w: Variant = _in_hand()
	if w == null or fighter.monster != null:
		return false
	var id := "" if w.get("id") == null else String(w.get("id"))
	return id == "spear" or id.begins_with("spear_")


func _ist_stichwaffe() -> bool:
	var w: Variant = _in_hand()
	return w != null and String(w.get("type")) == "PIERCING" and String(w.get("id")) != "dagger"

## Kampfstehen ohne Schild (Chef 20.12.): eine Klinge, die andere Hand leer; in Kampfstehen hielte der linke Arm einen unsichtbaren Schild
## Prüft die geführte Waffe direkt (_in_hand statt _waffe_id), damit Einhand-/Stichwahl auch ohne Kaufmodell-.bin (z. B. Kerntest/Linux) greift
func _einhand_ohne_schild() -> bool:
	if not kauf or fighter.monster != null or anim == null or not anim.has_animation("P1_IdleCombat") or _schild() != "":
		return false
	var w: Variant = _in_hand()
	var main: String = "" if w == null or w.get("id") == null else String(w.get("id"))
	if main == "" or Tragen.art_von(main) == "bogen" or main in Tragen.GANG_BOGEN:
		return false
	if Tragen.art_von(main) == "stab" or Tragen.gang_von(main, false) == "axt":
		return false
	return anim.has_animation("P1_Blocked") or anim.has_animation("P1_IdleBlock")


## 406: Gehen, Rennen, rückwärts gehen mit Schild, wenn der Satz da ist
func _gang_ss(nm: String) -> String:
	var g: String = {"Gehen": "SS_WalkForward", "Rennen": "SS_RunForward", "Zurück": "SS_WalkBackwards"}.get(nm, nm)
	return g if _ss() and anim.has_animation(g) else nm


var _schleifen := 0     # 453 r3: wie oft die Grundschleife neu begann (Versatz je Wolf, für Prüfläufe fest)

func _idle(blende := -1.0) -> void:
	if down or liegt_lage != "":
		return
	if not _stopp.is_empty() and String(_stopp.get("speer_z_phase", "")) == "auszug":
		return
	# 2179-Ü45 (blick_2179: „steht auf“ und _idle_wenn_frei brachen die Wende des stehenden Helden bei 0,33–0,83 s ab, er drehte ohne
	# Schritte): die Wende endet selbst in der Grundhaltung (_partei_blick)
	if wende != "" and anim and anim.current_animation == wende:
		return
	# Konrad 14.12. (drehschritt_kurz_2199, Fund Ludwig: Held „Rumpf 4,5° im Stehen“ im Anlauf): der späte Wecker des Zuckens
	# (_idle_wenn_frei) brach die Drehung vor dem Hieb (_drehe_vor) nach 5 Bildern ab; der Rumpf drehte im Bild noch weiter, ohne
	# Schritte, und blieb bis 48° vor dem Blick der Ebene stehen. Auch diese Drehung endet selbst (_partei_blick)
	if not is_nan(blick_soll) and anim and String(anim.current_animation).begins_with("Drehen"):
		return
	if _ss():
		if _ist_speer():
			anim.speed_scale = 1.0
		_play("SS_IdleCombat", blende if blende >= 0.0 else 0.2)
		return
	if _ist_speer() and anim and anim.has_animation("P1_IdleCombat"):
		anim.speed_scale = 1.0
		_play("P1_IdleCombat", blende if blende >= 0.0 else 0.2)
		return
	if _einhand_ohne_schild():
		_play("P1_IdleCombat", blende if blende >= 0.0 else 0.2)
		return
	if kauf and anim and anim.has_animation("Kampfstehen") and not _stab():
		# 403: die Klinge liegt im Faustloch wie in kampf.py; in Stehen (UAL) zeigte sie waagerecht nach vorn auf Hüfthöhe
		# (DESIGN-ABNAHME Silhouetten); Kampfstehen ist das erste und letzte Bild jeder Kampfbewegung
		_play("Kampfstehen", blende if blende >= 0.0 else 0.15)
		return
	var grund := "Hocke" if pouncing else "Stehen"
	# 453 r2: Hocke ↔ Stehen und aus einer Ruhebewegung weich (RUHE_BLENDE), alles andere wie bisher
	var von: String = anim.current_animation if anim else ""
	_play(grund, blende if blende >= 0.0 else (RUHE_BLENDE if (von in RUHE or von in RUHE_GESTEN) else 0.15))
	# 453 r3 (Prüfer Film r2: Umblicken und Knurren im selben Bild; gemessen tests/atem_bild_453.gd: alle Wölfe in Hocke bei 1,13 s
	# ihrer Schleife): die Grundschleife selbst blickt um (Stehen = IdleA) oder wendet den Kopf (Hocke = IdleC); beginnt sie neu, dann
	# je Wolf an anderer Stelle, sonst wendet das Rudel im Gleichtakt
	# 506 t274.14 (Chef 10.11., 13:16: Skelette „im Gleichklang“; skelett_506: alle drei bei 0,76 s): lief die Grundschleife schon vor
	# dem ersten _idle (Aufstellung), sprang sie nie; beim ersten Mal darum immer versetzt
	if fighter.monster != null and (von != grund or _schleifen == 0) and anim and anim.has_animation(grund):     # 348.12 Lauf 172: Figuren ohne Modell (Kampfort ohne Bild) haben kein anim
		var lang: float = anim.get_animation(grund).length
		var z := RandomNumberGenerator.new()
		z.seed = hash("%s/%s/%d" % [fighter.id, grund, _schleifen])
		_schleifen += 1
		anim.seek(_versatz_frei(grund, lang, z.randf() * lang), true)


## 1006 (skelett_506 Lauf 361, 365: Stehen bei 0,38 und 0,42 s): der Zufall des Versatzes traf beim neuen Anfang der Schleife fast
## die Stelle eines anderen Skeletts (Schleife 1,03 s, Abstand 0,04 s, also im Gleichklang). Liegt [t0] näher als VERSATZ_MIN der
## Schleife an der Stelle eines anderen, der dieselbe Grundschleife gleich lang spielt, dann in Zwölfteln weiter zur ersten freien
## Stelle (keine frei: die mit dem größten Abstand)
const VERSATZ_MIN := 0.15
func _versatz_frei(grund: String, lang: float, t0: float) -> float:
	if kampfort == null or lang <= 0.0:
		return t0
	var stellen: Array[float] = []
	for o: Variant in kampfort.figures.values():
		if o == self or o.down or o.anim == null or o.anim.current_animation != grund:
			continue
		if not o.anim.has_animation(grund) or absf(o.anim.get_animation(grund).length - lang) > 0.01:
			continue
		stellen.append(o.anim.current_animation_position)
	if stellen.is_empty():
		return t0
	var best := t0
	var best_d := -1.0
	for k in 12:
		var t := fposmod(t0 + lang * k / 12.0, lang)
		var d := lang
		for s in stellen:
			var u := absf(t - s)
			d = minf(d, minf(u, lang - u))
		if d >= VERSATZ_MIN * lang:
			return t
		if d > best_d:
			best_d = d
			best = t
	return best


# Prüfer Runde 25: Blick und Rumpf wurden nur bei der Ansage gerichtet; rückte das Ziel danach auf seinen Platz, sah der Wolf
# daneben (Hals 52° bei Ziel 35°). In Ruhe darum jedes Bild neu.
func _process(_dt: float) -> void:
	if stab_waffe != null:     # 175 C: Griff der Stabschläge mit der Bewegung
		_stab_griff(anim.current_animation)
	_shake()
	_flughub()
	if not _fuehr.is_empty():
		_fuehr_bild(_dt)
	if not _stopp.is_empty():
		_stopp_bild(_dt)
	if _schwung_cb.is_valid():
		_schwung_bild()
	if not paws.is_empty():
		_paw_shadow_update()
	_schritt_sync(_dt)
	if fighter.monster == null:
		_partei_blick(_dt)
	# 2188.4 Sichtung (wege_15894 durch: der Grabhund drehte in Ruhe zum Helden, während der nah an ihm vorbei vorstieß): kein Drehen in
	# Ruhe, solange ein Nachbar im Hieb oder Anlauf ist
	var stoesst := _nachbar_stoesst()
	if stoesst and fighter.monster != null:
		dreh_gesperrt_bild = Engine.get_process_frames()     # Regel 438: die Drehung stieße an den, der vorbeistößt (dreh_1072)
	if (aim != null or gegner_ruhe() != null) and (neck != null or fighter.monster != null) and not down and not (tween and tween.is_running()) and not bedroht() and not stoesst and (halt == null or anim == null or _steht_ruhig(String(anim.current_animation))):
		# 2065: ohne Ansage zum nächsten Feind, nach und nach wie in Ruhe (_face_sanft), nie in einem Bild
		if halt != null or TURN_DPS_ART.has(art()) or aim == null or fighter.monster != null:     # 595: die Schnecke dreht langsam, nie in einem Bild
			_face_sanft()
		else:
			_face()
	# Drehung abgebrochen (Biss tötet den tween); 387 r4 (Hülle Keiler r4: nach einem abgebrochenen Umdrehen hielt der Pfotenhalt die
	# Pfoten 1,1 s lang im Rennen fest, der Körper lief weiter): auch, sobald das Tier etwas anderes spielt als Stehen
	# 2199 (drehschritt_2199: Grimmzahns Wölfe drehten in Hocke, Knurren, Scharren 8° je Bild ohne Tritte): die Grundhaltung Hocke und
	# die Ruhebewegungen (RUHE) zählen als Stehen, nur eine andere Bewegung bricht den Pfotenhalt ab
	if halt and halt.drehen and (not (tween and tween.is_running()) or anim and not _steht_ruhig(String(anim.current_animation))):
		halt.los(false)
	_ruhebewegung()
	if neck:
		var kr: Dictionary = sturz_regel.get("kampf_ruhe", {})
		neck.fest = anim != null and not down and _steht_ruhig(String(anim.current_animation)) and _kampf_ruhe()
		# nur in der Grundhaltung: mit dem Knurren zusammen hing die Nase am Boden (Film 37, Prüfer A: „Schnüffeln“, 858–906)
		neck.tief_grad = float(kr.get("kopf_tief_grad", 0.0)) if anim != null and String(anim.current_animation) in RUHE else 0.0
		neck.fest_je_s = float(kr.get("kopf_fest_je_s", 3.0))
	if klinge_tief != null:
		klinge_tief.ziel = _klinge_ziel()
		klinge_tief.im_sturz = anim != null and String(anim.current_animation).begins_with("Sturz_")
		klinge_tief.sturz_lage = String(anim.current_animation).substr(6) if klinge_tief.im_sturz else ""


## 453 (Chef 01.11., 11:05: „Was mir aber völlig fehlt, sind diese Ruheanimationen. Also ich weiß nicht, ob die Wölfe atmen, ob die
## mal ab und zu scharren oder sich umblicken oder knurren. Sozusagen, da muss mehr Leben rein.“; wolf_ruhe_453: die Wölfe ruhten zu
## 96 % in Hocke, dort gab es keine): wer daheim ruht, spielt alle RUHE_MS eine Ruhebewegung seiner Grundhaltung, nie zweimal
## dieselbe hintereinander; nach dem eigenen Angriff zuerst Hecheln. Knurren und Hecheln mit dem Ruhelaut des Wolfs (idle_wolf_2
## Knurren, idle_wolf_3 Schnauben; tools/klang/ruhe.py), höchstens einer zugleich im Rudel (RUHE_LAUT_ABSTAND_MS wie MonsterIdle.GAP_MS).
## 595 (Chef 05.11., 19:2x, Build 266: „Säureschnecke – … Ruheanimationen?, Atmen?“; LISTE-BESTAND: Schnecke IdleLookAround, Egel
## Idle_02, Idle_03, im Kampf nie gespielt, nur der Wolf und wer „Lefzen“ hat ruhte mit Gesten): „Umsehen“ der Quelle gehört zu den
## Ruhebewegungen im Stehen; dazu je Art, was nur sie hat (RUHE_DAZU). Spinne, Ratte, Wolf und Grabhund bleiben wie abgenommen, nur der
## Grabhund blickt jetzt auch um (seine Quelle idleLookAround)
## 744 (Kampfort, Chef 20:05 „weiter mit dem Kampfort“; ruhe_kampf_744: Wiedergänger 22 s ohne Ruhebewegung): auch „Lauern“ (idle5 der
## Quelle, kaufuntoter.py) gehört dazu
## 2199: Stehen, Hocke und ihre Ruhebewegungen (RUHE, RUHE_HECHELN, RUHE_DAZU)
func _steht_ruhig(a: String) -> bool:
	if a in RUHE or a in RUHE_HECHELN.values():
		return true
	for g in RUHE:
		if a in RUHE[g]:
			return true
	return a in RUHE_DAZU.get(art(), [])
const RUHE := {"Stehen": ["Lefzen", "Scharren", "Knurren", "Umsehen", "Lauern"], "Hocke": ["HockeKnurren", "HockeUmsehenL", "HockeUmsehenR"]}
const RUHE_DAZU := {"kauf_egel": ["Drohen"]}
const RUHE_HECHELN := {"Stehen": "Hecheln", "Hocke": "HockeHecheln"}
const RUHE_GESTEN := ["Lefzen", "Scharren", "ScharrenR", "Knurren", "Hecheln", "HockeKnurren", "HockeUmsehenL", "HockeUmsehenR", "HockeHecheln",
	"Umsehen", "Drohen", "Lauern"]
## 438a Teil 2: Wolf und Grimmzahn mit einem Feind vor sich (regeln/sturz.json kampf_ruhe)
func _kampf_ruhe() -> bool:
	return fighter.monster != null and Mars.koerper_of(fighter.monster) == Mars.WOLF and sturz_regel.has("kampf_ruhe") and gegner_ruhe() != null
const RUHE_MS := [3000, 7000]
const RUHE_LAUT := {"Knurren": [1, 0.4], "HockeKnurren": [1, 0.4], "Hecheln": [2, 0.3], "HockeHecheln": [2, 0.3]}
const RUHE_LAUT_ABSTAND_MS := 1800
static var ruhe_laut_ms := -100000
## 453 r2 (Chef 01.11., 13:0x: „dass die Wölfe nicht im Gleichtakt Dinge tun“): nie zwei Ruhebewegungen im Rudel zugleich beginnend;
## wer zu früh dran ist, wartet um RUHE_VERSATZ_MS weiter. Übergang Grundhaltung ↔ Geste und Hocke ↔ Stehen weich (Prüfer r1: 0,13 s ruckartig)
const RUHE_ABSTAND_MS := 900
const RUHE_VERSATZ_MS := [500, 1400]
const RUHE_BLENDE := 0.4
var ruhe_vor := ""
var nach_biss := false      # 453: nach dem eigenen Angriff zuerst Hecheln


## 900 (wolf_mess_438, Lauf 335 mit dem BRS-Kampf: der Held trat an einen kauernden Wolf, der sich währenddessen nach ihm drehte
## (44° in Hocke) oder eine Ruhebewegung begann (HockeUmsehenR, HockeKnurren): Schild 0,14 m, Klinge 0,12 m im Wolf, der Stand galt
## für die Haltung beim Planen): wer zum Ziel eines Hiebs wird, dreht sich bis zu dessen Ende nicht und beginnt keine Ruhebewegung;
## eine laufende endet weich in der Grundhaltung. Der Stand gilt für den Körper jetzt und die ganze Grundschleife (koerper_ruhe)
var bedroht_bis := -1
func bedroht() -> bool:
	return bedroht_bis >= 0 and _ruhe_uhr() < bedroht_bis


func halt_fuer_hieb(ms: int) -> void:
	bedroht_bis = _ruhe_uhr() + ms
	fidget_at = 0
	if anim and fighter.monster != null and String(anim.current_animation) in RUHE_GESTEN:
		var grund := "Hocke" if pouncing else "Stehen"
		if anim.has_animation(grund):
			_play(grund, RUHE_BLENDE)


## 900: der Körper als Ziel eines Hiebs wie koerper(), dazu die ganze Grundschleife (Hocke wendet den Kopf, Stehen blickt um) in
## RUHE_PROBEN Haltungen; danach läuft die Bewegung weiter, wo sie war
const RUHE_PROBEN := 6
func koerper_ruhe() -> Array:
	var ks: Array = koerper()
	if fighter.monster == null or anim == null or down:
		return ks
	var grund := "Hocke" if pouncing else "Stehen"
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null or not anim.has_animation(grund):
		return ks
	# 845 (Messlauf 469, treffen_709 Krogg): geht das Ziel noch heim, zählt die Haltung im Gehen nicht (das Bein vorn lag 0,3–0,4 m
	# vor dem Körper, der Söldner blieb 0,84–0,88 m zu kurz, und der Plan galt danach im Speicher auch für den stehenden Krogg);
	# gezählt wird nur die Grundschleife, in der es ankommt
	if unterwegs():
		ks = []
	var vor := String(anim.current_animation)
	var vor_t: float = anim.current_animation_position if vor != "" else 0.0
	var vor_v: float = anim.get_playing_speed() if vor != "" else 1.0
	var l: float = anim.get_animation(grund).length
	anim.play(grund, 0.0)
	for i in RUHE_PROBEN:
		anim.seek(l * i / float(RUHE_PROBEN), true)
		sk.force_update_all_bone_transforms()
		ks.append_array(koerper())
	if vor != "":
		anim.play(vor, 0.0, vor_v)
		anim.seek(vor_t, true)
	sk.force_update_all_bone_transforms()
	return ks


func _ruhe_uhr() -> int:
	return int(kampfort.clock_ms) if kampfort != null and "clock_ms" in kampfort else Time.get_ticks_msec()


## 2188.4 Sichtung (Chef 07.12., 17:23, Punkt 7 b): beim Umsehen schwenkt der Kopf weit zur Seite (Wolf bis 0,85 m, mass_2188 RUHEJE);
## die Form der Ebene zählt das nicht mit. Darum Umsehen nur zu der Seite, auf der Platz ist (je Seite getrennt: HockeUmsehenL zur
## linken = +x des Modells, HockeUmsehenR zur rechten, Umsehen zu beiden); sonst nicht
const UMSEHEN_SEITE := {"HockeUmsehenL": [1.0], "HockeUmsehenR": [-1.0], "Umsehen": [1.0, -1.0]}
const UMSEHEN_M := 0.85
func _umsehen_frei(n: String) -> bool:
	if not UMSEHEN_SEITE.has(n) or kampfort == null or not "figures" in kampfort:
		return true
	for seite: float in UMSEHEN_SEITE[n]:
		for z: float in [0.3, 0.8, 1.3]:
			var q: Vector3 = global_transform * Vector3(seite * UMSEHEN_M, 0.0, z)
			for o: Variant in kampfort.figures.values():
				if o != self and is_instance_valid(o) and o.visible and not o.down and o.clearance(q) < 0.05:
					return false
	return true


func _ruhebewegung() -> void:
	if anim == null or down or not (anim.has_animation("Lefzen") or anim.has_animation("Umsehen") or anim.has_animation("Lauern")) or bedroht() or ausgeholt():     # 1000: mit erhobener Axt keine Ruhegeste
		return
	var grund: String = anim.current_animation
	if not RUHE.has(grund) or grund != ("Hocke" if pouncing else "Stehen") or (tween and tween.is_running()):
		return
	var now := _ruhe_uhr()
	# 438a Teil 2 (Chef 13.12., 12:19: „steht auch nicht in Kampfbereitschaft“; Sokrates 13:07: im Kampf in Ruhe zum Ziel schauen,
	# „ohne Kopf zur Kamera und ohne Schnüffeln“): wer einen Feind vor sich hat, hechelt, scharrt und sieht sich nicht um
	var im_kampf := _kampf_ruhe()
	var hecheln := nach_biss and anim.has_animation(RUHE_HECHELN[grund]) and not im_kampf
	if hecheln and fidget_at == 0:
		fidget_at = now + 300
	elif fidget_at == 0:
		fidget_at = now + randi_range(RUHE_MS[0], RUHE_MS[1])
	if now < fidget_at:
		return
	var zuletzt: int = int(kampfort.get_meta("ruhe_beginn_ms", -100000)) if kampfort != null else -100000     # je Kampfort, nicht je Spiel
	if now - zuletzt < RUHE_ABSTAND_MS:
		fidget_at = now + randi_range(RUHE_VERSATZ_MS[0], RUHE_VERSATZ_MS[1])
		return
	fidget_at = 0
	nach_biss = false
	var wahl: String = RUHE_HECHELN[grund] if hecheln else ""
	if wahl == "":
		var da: Array = (RUHE[grund] + (RUHE_DAZU.get(art(), []) if grund == "Stehen" else [])).filter(
			func(n): return anim.has_animation(n if n != "Scharren" else scharren_name()) and _umsehen_frei(String(n)) \
					and not (im_kampf and String(n) in ((sturz_regel.get("kampf_ruhe", {}) as Dictionary).get("ohne", []) as Array)))
		var liste: Array = da.filter(func(n): return n != ruhe_vor)
		if liste.is_empty():     # 595: wer nur eine Geste hat (Schnecke: Umsehen), wiederholt sie, statt nach der ersten für immer zu ruhen
			liste = da
		if liste.is_empty():
			return
		wahl = String(liste[randi_range(0, liste.size() - 1)])
	ruhe_vor = wahl
	if kampfort != null:
		kampfort.set_meta("ruhe_beginn_ms", now)
	if wahl == "Scharren":
		wahl = scharren_name()
	_play(wahl, RUHE_BLENDE)
	anim.set_blend_time(wahl, grund, RUHE_BLENDE)
	anim.queue(grund)
	# 1007: auf der Karte nur nah zu hören (Streuner.Stub.ruhe_pegel wie alt MonsterIdle.volume); stumm zählt nicht als Laut
	var pegel: float = float(RUHE_LAUT.get(wahl, [0, 0.0])[1])
	if pegel > 0.0 and kampfort != null and kampfort.has_method("ruhe_pegel"):
		pegel *= float(kampfort.ruhe_pegel(global_position))
	if RUHE_LAUT.has(wahl) and pegel > 0.0 and now - ruhe_laut_ms >= RUHE_LAUT_ABSTAND_MS:
		var klang = get_node_or_null("/root/Klang")
		if klang != null:
			ruhe_laut_ms = now
			klang.effekt("idle_wolf", pegel, 1.0, int(RUHE_LAUT[wahl][0]))


var hub_off := Vector3.ZERO     # (7) Teil A: so weit ist das Modell eines Fliegers über einem niedrigen Hindernis angehoben


## (7) Teil A (Chef 15.12., 07:25): der Flieger steigt über dem niedrigen Hindernis, damit er nicht darin steckt (ebene.gd flughub)
func _flughub() -> void:
	if model == null or kampfort == null or not kampfort.has_method("flughub"):
		return
	var off: Vector3 = global_transform.basis.inverse() * Vector3(0.0, float(kampfort.flughub(self)), 0.0)
	if not off.is_equal_approx(hub_off):
		model.position += off - hub_off
		hub_off = off


## so hoch in m ist das Modell gerade über einem niedrigen Hindernis angehoben (für Zielpunkte im Bild)
func flughub_welt() -> float:
	return (global_transform.basis * hub_off).y


var _speer_halt_ziel_aktiv := 0     # solange ein Speertreffer im Halt (0,10 s) an dieser Figur steht, bleibt ihr _shake eingefroren

## 249 (wie im alten MARS): der Getroffene zittert seitlich am Schirm, 4 dp, in 450 ms abklingend.
func _shake() -> void:
	if _speer_halt_ziel_aktiv > 0:
		return
	var sway := _taumel()
	var inv := global_transform.basis.inverse()
	if hurt_at < 0.0:
		var off := inv * Vector3(sway, 0, 0)
		if not off.is_equal_approx(taumel_off):
			model.position += off - taumel_off
			taumel_off = off
		return
	var h: float = 1.0 - (kampfort.clock_ms - hurt_at) / 450.0
	taumel_off = inv * Vector3(sway, 0, 0)
	if h <= 0.0:
		hurt_at = -1.0
		model.position = model_rest + taumel_off + stoss_off + hub_off
		return
	# B302-Ü31 (aufschlag_2024: Kopf bewegt +0,13 s nach dem Aufschlag): das Zittern beginnt beim Treffer (Stelle ab hurt_at) und
	# schlägt zuerst vom Angreifer weg; vorher lief es nach der Uhr, und begann es zum Angreifer hin, nahm 2071 die erste Halbwelle weg
	var dx: float = sin((kampfort.clock_ms - hurt_at) / 30.0) * 4.0 * h * kampfort.m_per_dp(global_position)
	# 2071 (wolf_mess_438: der Kiefer des Wolfs 1 Bild −0,028 m im Becken, weil das Zittern den Helden 1–2 cm in den Biss schob): nie
	# zum Angreifer hin, nur quer und von ihm weg
	var v := Vector3(dx, 0, 0)
	if zittern_von != Vector3.INF:
		var d := Vector3(zittern_von.x - global_position.x, 0.0, zittern_von.z - global_position.z)
		if d.length() > 0.01:
			d = d.normalized()
			if d.x > 0.0:
				v = -v
			if v.dot(d) > 0.0:
				v -= d * v.dot(d)
	model.position = model_rest + inv * (v + Vector3(sway, 0, 0)) + stoss_off + hub_off


## 1036 (alt BattleScreen: „stunned: the body sways, dazed“, sin(t / 380 ms) · 3,5 dp): wer betäubt ist, schwankt seitlich, weich
## ein und aus; als Ziel eines Hiebs (900 bedroht) rasch still, damit der Stand des Körpers gilt
var taumel_off := Vector3.ZERO
var _taumel_w := 0.0
func _taumel() -> float:
	var sh = kampfort.get("shown") if kampfort != null else null     # auf der Karte (Streuner, Leute) ein Stub ohne Kampf
	var st = sh.get("status", {}) if sh is Dictionary else {}
	var stun: bool = fighter != null and st is Dictionary and st.has(fighter.id) and (st[fighter.id] as Dictionary).has("STUN")
	var an: bool = stun and not down and not bedroht() and visible
	if not an and _taumel_w <= 0.0:
		return 0.0
	_taumel_w = move_toward(_taumel_w, 1.0 if an else 0.0, get_process_delta_time() / (0.4 if an else (0.15 if bedroht() else 0.4)))
	if _taumel_w <= 0.0:
		return 0.0
	var phase := 1.0 if fighter.side == "PARTY" else 0.0
	return sin(kampfort.clock_ms / (410.0 if fighter.side == "PARTY" else 380.0) + phase) * 3.5 * _taumel_w * kampfort.m_per_dp(global_position)


func snap_to(p: Vector3) -> void:
	home = p
	position = p


## 399.2a: läuft vom Kampfort weg (fällt sein Leitwolf, fliehen die Jungwölfe) und verschwindet hinter dem Bildrand
var flieht := false     # 717: nur auf der Flucht zeigt ein Gegner dem Helden den Rücken
func flee_off(away: Vector3) -> void:
	announce(null)
	flieht = true
	# Raum und Flucht Schritt 3 (Chef 11.12., 08:26: die Ebene rechnet, das Bild zeigt nur): hat die Ebene den Fluchtweg gerechnet
	# (kampfort.gd flucht_pfad: um Hindernisse, durch den Ausgang), läuft er ihn und in der letzten Richtung weiter aus dem Bild
	var pfad: Array = kampfort.flucht_pfad.get(fighter.id, []) if kampfort != null else []
	if not pfad.is_empty() and kann_rennen() and not down:
		_flucht_laufen(pfad)
		return
	glide_to(home + away * 9.0)
	get_tree().create_timer(3.0).timeout.connect(func(): visible = false)


## (5a, Chef 14.12., 16:49 „schaut … so aus, als ob der Wolf ein bisschen Platz macht“): Werte des Stoßes im Bild, werte.json arena.durchbruch
static func _stoss_w(k: String) -> Variant:
	return (Arena.w().get("durchbruch", {}) as Dictionary).get(k)
const FLUCHT_AUS_M := 9.0     # so weit hinter dem Ausgang läuft er weiter, dann ist er fort (wie bisher 9 m)


## (5a, Chef 14.12., 14:23: „für einen Durchbruch können wir schon laufen … Und fliehen ist ja auch laufen“): Tiere mit Wurzelweg
## „Rennen“, der Held und die Gefährten mit ihrer Rennbewegung (mit Schild die aus Sword & Shield, _gang_ss)
func kann_rennen() -> bool:
	return String(_renn()[0]) != ""


## (5a) die Rennbewegung und ihr Tempo (m/s): Tiere ihr Wurzelweg „Rennen“; der Held wie in der Welt (held.gd: „Rennen_<gang>“ der
## Waffe mit dessen Tempo, sonst „Rennen“), nie SS_RunForward (Chef 03.11., 06:59 „ein Gehopse nach vorne“; 14.12., 14:57
## „hoppelt … wie auf einem Steckerlpferd“). ["", 0]: keine
func _renn() -> Array:
	if weg.has("Rennen"):
		return ["Rennen", _mps("Rennen")]
	if fighter.monster != null or anim == null or model == null:
		return ["", 0.0]
	var g := String(model.get_meta("gang", ""))
	if g != "" and anim.has_animation("Rennen_" + g) and float(model.get_meta("gang_rennen_m_je_s", 0.0)) > 0.1:
		return ["Rennen_" + g, float(model.get_meta("gang_rennen_m_je_s"))]
	if anim.has_animation("Rennen") and float(model.get_meta("rennen_m_je_s", 0.0)) > 0.1:
		return ["Rennen", float(model.get_meta("rennen_m_je_s"))]
	return ["", 0.0]


## (5a) wer ohne Rennen den Fluchtweg der Ebene gegangen ist (ebene_spielen, [ms] lang): danach in der letzten Richtung [aus] weiter
## aus dem Bild (wie flee_off), dann fort
func flucht_hinaus_nach(ms: int, aus: Vector3) -> void:
	announce(null)
	flieht = true
	var r := Vector3(aus.x, 0.0, aus.z).normalized() if Vector2(aus.x, aus.z).length() > FLUCHT_ECKE_M else Vector3(0.0, 0.0, -1.0)
	get_tree().create_timer(maxf(ms, 0) / 1000.0).timeout.connect(func() -> void:
		glide_to(position + r * FLUCHT_AUS_M)
		get_tree().create_timer(3.0).timeout.connect(func() -> void: visible = false))
const FLUCHT_ECKE_M := 0.05     # Rechengenauigkeit: kürzere Stücke zählen nicht
func _flucht_laufen(pfad: Array) -> void:
	var pts: Array[Vector3] = [position]
	for q: Vector3 in pfad:
		if Vector2(q.x - pts[-1].x, q.z - pts[-1].z).length() > FLUCHT_ECKE_M:
			pts.append(Vector3(q.x, position.y, q.z))
	if pts.size() < 2:
		pts.append(position + Vector3(0.0, 0.0, -1.0))
	var aus := pts[-1] - pts[-2]
	pts.append(pts[-1] + aus.normalized() * FLUCHT_AUS_M)
	var lang: Array[float] = [0.0]
	for i in range(1, pts.size()):
		lang.append(lang[-1] + pts[i].distance_to(pts[i - 1]))
	_dreh_ab()
	if tween:
		tween.kill()
	tween = create_tween()
	var d0 := pts[1] - pts[0]
	_turn(tween, atan2(d0.x, d0.z), false)
	var rr := _renn()     # (5a) der Held rennt mit seiner Bewegung wie in der Welt
	var rn := String(rr[0])
	tween.tween_callback(func() -> void: _play(rn, 0.15))
	var dauer := lang[-1] / maxf(float(rr[1]), 0.05)
	tween.tween_method(func(s: float) -> void:
		var i := 1
		while i < pts.size() - 1 and lang[i] < s:
			i += 1
		var d := pts[i] - pts[i - 1]
		position = pts[i - 1] + d * clampf((s - lang[i - 1]) / maxf(lang[i] - lang[i - 1], 0.001), 0.0, 1.0)
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 0.2), 0.0, lang[-1], dauer)
	tween.tween_callback(func() -> void:
		visible = false
		if anim != null:
			anim.stop()
		set_process(false))
	home = pts[-1]


## 438 (Chef 31.10., 23:31, Film 403: die Wölfe „wie als ob sie wieder gleiten würden“; Messung tests/wolf_mess_438.gd): der Rumpf
## fuhr mit vollem Tempo los und hielt schlagartig, während die Bewegung erst einblendete; alle vier Pfoten rutschten dann 16 cm je
## Bild. Jetzt fährt jeder Lauf an und bremst (RAMPE_S), und Gehen und Rennen spielen in dem Tempo, in dem sich der Rumpf gerade
## bewegt (_schritt_sync): die Pfoten bleiben am Boden.
const RAMPE_S := 0.35
## 438: so nah und hinter ihm geht ein Tier rückwärts heim, das Gesicht zum Gegner, statt zweimal 180° auf der Stelle zu drehen (m),
## im RUECK_TEMPO seines Gehens
const RUECK_M := 4.0
const RUECK_TEMPO := 0.8
var _sync_vor := Vector3.INF


## Hängt an [tw] einen Lauf von [von] nach [nach] im Tempo von [nm] (mal [k]) an: anfahren, gleichmäßig, bremsen; gibt die Dauer zurück
func _lauf(tw: Tween, von: Vector3, nach: Vector3, nm: String, k := 1.0) -> float:
	var s := Vector2(nach.x - von.x, nach.z - von.z).length()
	var v := maxf(_mps(nm) * k, 0.05)
	if s < 0.01:
		tw.tween_callback(func(): position = nach)
		return 0.0
	var r := minf(RAMPE_S, s / v)
	var t := s / v + r
	tw.tween_method(func(x: float): position = von.lerp(nach, _rampe(x, t, r)), 0.0, t, t)
	return t


## Anteil des Wegs nach [x] s, wenn über [r] s gleichmäßig angefahren und am Ende ebenso gebremst wird (Gesamtzeit [t])
static func _rampe(x: float, t: float, r: float) -> float:
	var v := 1.0 / maxf(t - r, 1e-4)
	if x <= r:
		return 0.5 * v / r * x * x
	if x >= t - r:
		var y := t - x
		return 1.0 - 0.5 * v / r * y * y
	return 0.5 * v * r + v * (x - r)


## 438: Gehen und Rennen im Tempo des Rumpfs (Tempo der Bewegung = Weg je Sekunde / Weg der Schleife), sonst Tempo 1
var _sync_v := 0.0     # 438: Tempo des Rumpfs im letzten Bild (m/s)
## 560 (Chef 08.11., 20:47, t270.7: Grimmzahn „dreht auf der Stelle wie ein Zinnsoldat“): auf der Karte (Ersatz-Kampfort Streuner.Stub)
## traegt ein anderer Knoten die Figur (streuner.gd, leute.gd Grimmzahn) und stellt das Tempo selbst (Tritte beim Wenden, Schrittzeit);
## die Figur steht in ihm still, hier gemessen 0 m/s, und bremste jedes Gehen auf 0,15 (tests/tritte_560.gd)
func _schritt_sync(dt: float) -> void:
	if anim == null or weg.is_empty() or down or dt <= 0.0 or kampfort is Streuner.Stub:
		return
	var cur := String(anim.current_animation)
	if cur in ["Gehen", "Rennen"] and weg.has(cur) and _sync_vor != Vector3.INF:
		var v := Vector2(position.x - _sync_vor.x, position.z - _sync_vor.z).length() / dt
		# 438 (wolf_mess_438: „Rennen zu schnell“ 0,67 m, je im ersten Bild des Anlaufens, Tempo 0,15 bei schon 5 cm Weg): die
		# Bahn läuft erst nach diesem Aufruf weiter, das Tempo hinkte ein Bild nach; beim Beschleunigen um die Änderung voraus
		var v_vor := _sync_v
		_sync_v = v
		if v > v_vor:
			v += v - v_vor
		var base := _mps(cur) / float(tempo.get(cur, 1.0))
		var custom := absf(anim.get_playing_speed() / anim.speed_scale) if anim.speed_scale != 0.0 else 1.0
		anim.speed_scale = clampf(v / maxf(base, 0.05) / maxf(custom, 0.05), 0.15, 1.6)
	elif anim.speed_scale != 1.0:
		anim.speed_scale = 1.0
		_sync_v = 0.0
	else:
		_sync_v = 0.0
	_sync_vor = position


## 2179 (Chef 02.12., 07:15 und 07:18; Auftrag 2179): Held und Gefährten drehen in Ruhe zum nächsten Feind (gegner_ruhe) mit der
## eigenen Drehbewegung wie die Leute im Dorf (leute.gd drehe_stehend, 1040.1, 1406): ab Leute.WENDE_AB ein Wendeschritt Drehen_L/R,
## ab Leute.WENDE_180 Drehen180_L/R, der Knoten folgt der Kurve der Bewegung; ist das Ziel erreicht, zurück in die Grundhaltung.
## Kleine Reste nach und nach (Leute.DREH_STEH), nie in einem Bild
var wende := ""
var wende_start := 0.0
var _wende_kurve = null     # Leute.kauf_wende(anim), einmal je Figur
const PARTEI_GRUND := ["SS_IdleCombat", "P1_IdleCombat", "Kampfstehen", "Stehen", "Pro_Sword_Idle"]
## 2179: Grad je Sekunde, mit denen Held und Gefährten zu einer neuen Richtung drehen (Losgehen, Ausholen): bei 30 Bildern/s 12° je Bild
const PARTEI_DREH_DPS := 360.0
## 2179: so schnell dreht die Partei vor dem Losgehen mit der Drehbewegung (Spitze der weichen Wende, drehen_15894: 135°/s)
const PARTEI_DREH_VOR_DPS := 135.0
## 2199 (drehschritt_2199: eine Wende von 20° vor dem Hieb dauerte 0,13 s, die Drehbewegung lief doppelt schnell und kaum sichtbar, ihr
## letzter Schritt fiel ins Bild des Hiebs): eine Wende vor Hieb, Zauber oder Schuss dauert mindestens so lange
const PARTEI_WENDE_MIN_S := 0.4
var blick_soll := NAN
var blick_dps := PARTEI_DREH_DPS


## 2179: vor dem Losgehen in [t] s zu [dir] drehen, mit Drehen_L/R (Tempo der Bewegung passend zur Drehung, wie leute.gd)
func _drehe_vor(dir: Vector3, t: float) -> void:
	if liegt_lage != "":
		return     # 438a: wer liegt, dreht nicht
	if not _stopp.is_empty() and String(_stopp.get("speer_z_phase", "")) == "auszug":
		return
	# blick_2179 mit Kerben (Lauf 48199098514, GRIMM: die Drehung vor dem Hieb kam mitten in die Wende der Ruhe; war sie am Ziel,
	# setzte die alte Wende den Rumpf auf ihre Kurve zurück, 21° in einem Bild): die Drehung vor dem Hieb löst die Wende ab
	wende = ""
	blick_soll = atan2(dir.x, dir.z)
	var rest := angle_difference(rotation.y, blick_soll)
	# 2199 (drehschritt_2199: der letzte Schritt der Drehung fiel ins erste Bild des Hiebs, 4,5° ohne Drehbewegung): fertig bei 90 %
	blick_dps = absf(rad_to_deg(rest)) / maxf(t * 0.9, 0.05)
	if anim == null or not _wende_da():
		return
	var n := _wende_von(rest)
	if n == "":
		return
	var k: PackedFloat32Array = _wende_kurve[n]
	_ruhe_merken()
	var takt := clampf(anim.get_animation(n).length * blick_dps / absf(rad_to_deg(k[k.size() - 1])), 0.7, 2.0)
	# Chef 20.12. (Kampfstehen ohne Schild): das Tempo der Drehung kürzt auch die Blende; aus der erhobenen Klinge bleibt sie gleich lang
	var bl_wende: float = Leute.WENDE_BLEND * (maxf(takt, 1.0) if anim.current_animation == "P1_IdleCombat" else 1.0)
	var im_aufricht: bool = _ist_speer() and float(_speer_aufricht_dur) > 0.0
	if im_aufricht:
		bl_wende = maxf(bl_wende, float(_speer_stich_cfg().get("aufricht_blende_s", 0.55)))
	anim.play(n, bl_wende)
	if not im_aufricht:
		anim.seek(0.0, true)
	anim.speed_scale = takt
	for g in PARTEI_GRUND:     # 2199: endet die Wende vor dem nächsten Tun, steht er in der Grundhaltung, nicht ohne Bewegung
		if anim.has_animation(g):
			anim.queue(g)
			break
func _wende_da() -> bool:
	if _wende_kurve == null:
		_wende_kurve = Leute.kauf_wende(anim) if anim != null else {}
	return not (_wende_kurve as Dictionary).is_empty()


var _yaw_vor := 0.0          # 2199: Blick vor der Drehung dieses Bilds (_play nimmt sie zurück, wenn eine andere Bewegung beginnt)
var _yaw_bild := -1
var _schild_dreht := false
func _partei_blick(dt: float) -> void:
	# schild_406 (Lauf 47347345086: in Drehen_L/R schwang der Schildarm den Schild 8 cm in den Körper) + rapier_schwenk_333 (26.12.:
	# in Drehen_L/R schwang auch der Waffenarm Rapier bis -0,160 m und Kriegshammer bis -0,011 m durch den Wolf): in der Wende bleiben
	# beide Arme in der Haltung aus SS_IdleCombat (wie WAFFEN_ARME im Zucken, 1363/438a); Beine und Rumpf drehen wie bisher
	if liegt_lage != "":
		return     # 438a: wer liegt, dreht nicht
	if not _stopp.is_empty() and String(_stopp.get("speer_z_phase", "")) == "auszug":
		return
	var dreht := _ss() and String(anim.current_animation).begins_with("Drehen")
	if dreht != _schild_dreht:
		_schild_dreht = dreht
		if dreht or not (String(anim.current_animation).begins_with("SS_GetHit") or anim.current_animation == "Treffer"):
			var halt_arme: Array = SCHILD_ARM if (dreht and _ist_speer() and float(_speer_aufricht_dur) > 0.0) else WAFFEN_ARME
			_schild_halten(dreht, true, halt_arme)
	elif not dreht and schild_halt != null and schild_halt.ziel_an != null:
		if String(anim.current_animation) != schild_halt.ziel_name or float(anim.current_animation_position) >= schild_halt.aus_dauer:
			_schild_halten(false)
	_yaw_vor = rotation.y
	_yaw_bild = Engine.get_process_frames()
	if anim and anim.speed_scale != 1.0 and String(anim.current_animation) in PARTEI_GRUND:
		anim.speed_scale = 1.0     # 2199: die nach der Wende angehängte Grundhaltung im eigenen Tempo
	if not is_nan(blick_soll):
		_kopf_blick(NAN)
		# 2199 (drehschritt_2199: Treffer, Hieb oder Abwehr lösten die Wende ab, der Rumpf drehte darin weiter, bis 4,4° je Bild ohne
		# Schritte): eine Bewegung im Stand, die nicht Wende, Grundhaltung oder Gang ist, beendet die Drehung; den Rest blickt der Kopf
		var an := String(anim.current_animation) if anim else ""
		# auch die Grundhaltung: dann ist die Drehbewegung vor der Drehung zu Ende (Tempo an der Grenze 2,0), der Rest bleibt dem Kopf
		if an != "" and not an.begins_with("Drehen") and not _ist_gang(an):
			blick_soll = NAN
			blick_dps = PARTEI_DREH_DPS
			return
		if down:
			blick_soll = NAN
		elif anim != null and not anim.is_playing() and String(anim.assigned_animation).begins_with("Drehen"):
			return
		else:
			var eff_dps := blick_dps * (float(_speer_stich_cfg().get("aufricht_dreh_faktor", 0.45)) if (_ist_speer() and float(_speer_aufricht_dur) > 0.0) else 1.0)
			rotation.y = Leute.drehe(rotation.y, blick_soll, deg_to_rad(eff_dps) * dt)
			if absf(angle_difference(rotation.y, blick_soll)) < 0.001:
				blick_soll = NAN
				blick_dps = PARTEI_DREH_DPS
			return
	if anim == null:
		return
	if wende != "":
		var k: PackedFloat32Array = _wende_kurve[wende]
		if not anim.is_playing() and String(anim.assigned_animation) == wende and not down:
			return
		if down or anim.current_animation != wende or (tween and tween.is_running()):
			wende = ""     # eine andere Bewegung (Angriff, Abwehr, Treffer) hat übernommen; sie dreht selbst
			return
		# 2179-Ü45 (Chef 02.12., 21:33: „Da ist jetzt aber die Drehung auf der Stelle. Dafür haben wir doch die kleinen Drehschritte“):
		# die Wende läuft ganz bis zum Ende ihres Drehteils, damit die Schritte zu sehen sind; der Rumpf folgt ihrer Kurve, verkürzt auf
		# den nötigen Winkel (wende_mass). Vorher brach sie ab, sobald das Ziel erreicht war (Held nach 0,4 s von 1 s, kaum ein Schritt)
		var t := minf(anim.current_animation_position + dt * anim.speed_scale, anim.current_animation_length)
		var vor_y := rotation.y
		var target_y := wende_start + Leute.kurve(k, minf(t, wende_ende)) * wende_mass
		if _ist_speer() and float(_speer_aufricht_dur) > 0.0:
			var max_w_rad := deg_to_rad(PARTEI_DREH_VOR_DPS * float(_speer_stich_cfg().get("aufricht_dreh_faktor", 0.45))) * dt
			rotation.y = Leute.drehe(rotation.y, target_y, max_w_rad)
		else:
			rotation.y = target_y
		if t < wende_ende and t < anim.current_animation_length - 0.02:
			return
		# 2199 (drehschritt_2199: das letzte Drehbild fiel mit dem Wechsel in die Grundhaltung zusammen, 3–4° in SS_IdleCombat): erst
		# im Bild ohne Drehung zurück in die Grundhaltung
		if absf(angle_difference(vor_y, rotation.y)) > 0.0001:
			return
		wende = ""
		_idle()
		return
	if down or dead_at >= 0 or not visible or (tween and tween.is_running()) or not (String(anim.current_animation) in PARTEI_GRUND):
		_kopf_blick(NAN)     # 2199-Ü10: in Angriff, Abwehr, Treffer wieder geradeaus (weich, KopfDreher.TEMPO)
		return
	# 2179 (abstand_567 ohne Kaufmodelle: drehte die Partei schon unter der Blende, verschob die Linse die Gegner um 1 dp): erst nach
	# der Blende, wenn der Kampf zu sehen ist
	if kampfort and kampfort.verhuellt:
		return
	var gg = gegner_ruhe()
	if gg == null:
		return
	var zg := Vector2(gg.position.x - position.x, gg.position.z - position.z)
	if zg.length() < 0.01:
		return
	var blick := atan2(zg.x, zg.y)
	_kopf_blick(blick)     # 2199-Ü10: der Kopf blickt zum Feind, auch voraus in der Wende
	# 2.3 (Chef 09.12., 17:56): wohin der Rumpf schaut, rechnet die Ebene (ebene.gd _zuwenden, schlag); das Bild spielt die Wende
	# dorthin, auch wenn Treffer oder Abwehr sie unterbrochen haben
	if _ebene_bild():
		if is_nan(ebene_blick):
			return
		blick = ebene_blick
	var rest := angle_difference(rotation.y, blick)
	# 2179-Ü50 (Chef 02.12., 21:37: „grundsätzlich muss es so sein. Drehen mit Schritten. Wir haben eine Animation dafür.“) und
	# 2199-Ü10 (Chef 03.12., 07:27: „man kann auch den Hals ein bisschen drehen“): unter PARTEI_WENDE_MIN bleibt der Rumpf stehen
	# und nur der Kopf blickt (Leute.KopfDreher), darüber die Wende mit Schritten
	if absf(rest) > deg_to_rad(PARTEI_WENDE_MIN) and _wende_da():
		var n := _wende_von(rest)
		if n != "":
			var k: PackedFloat32Array = _wende_kurve[n]
			wende = n
			wende_start = rotation.y
			wende_mass = clampf(absf(rest) / absf(k[k.size() - 1]), 0.0, 1.0)     # 2179-Ü45
			wende_ende = _drehteil_ende(n)
			_ruhe_merken()
			anim.play(n, Leute.WENDE_BLEND)
			anim.seek(0.0, true)
			anim.speed_scale = 1.0
			return
	if not _wende_da():
		rotation.y = Leute.drehe(rotation.y, blick, Leute.DREH_STEH * dt)     # ohne Drehbewegung (Figur ohne Kaufkörper) nach und nach


## 2199: Gangarten der Partei (im Gehen dreht der Rumpf zum Weg wie bisher)
func _ist_gang(a: String) -> bool:
	return a.contains("Gehen") or a.contains("Walk") or a.contains("Rennen") or a.contains("Zurück") or a.contains("Run")


## 2179-Ü50: kleinere Abweichung zum nächsten Feind bleibt stehen (wie DREH_RUHE der Tiere); blick_2179 BLICK_MAX 30°;
## 2199-Ü10: darunter nur der Kopf. Grenze gemessen (wolf_mess_438 mit Kaufmodellen): mit 25° wie Leute.WENDE_AB stand die Partei
## bis 25° schräg am Wolf, Durchdringung über 0,05 m in 50 Bildern (main 8); mit 8° in 0 Bildern. Im Kampf darum 8°, auf der Karte 25°
const PARTEI_WENDE_MIN := 8.0
var _kopf_dreher = null     # 2199-Ü10: Leute.KopfDreher am Skelett der Partei (Hals neck_01, Head), false ohne Kopfknochen
func _kopf_blick(b: float) -> void:
	if _kopf_dreher == null:
		var sk: Skeleton3D = _find(model, "Skeleton3D") if model else null
		_kopf_dreher = false
		if sk and sk.find_bone("Head") >= 0:
			_kopf_dreher = Leute.KopfDreher.new()
			_kopf_dreher.koerper = self
			sk.add_child(_kopf_dreher)
	if _kopf_dreher is Leute.KopfDreher:
		_kopf_dreher.ziel = Vector3.INF if is_nan(b) else global_position + Vector3(sin(b) * 10.0, 1.5, cos(b) * 10.0)
## 2179-Ü45: Zeit in der Wende [n], zu der ihre Kurve den Endwinkel erreicht (95 %); danach steht sie nur noch
var wende_mass := 1.0
var wende_ende := INF
func _drehteil_ende(n: String) -> float:
	var k: PackedFloat32Array = _wende_kurve[n]
	var i := 0
	while i < k.size() - 1 and absf(k[i]) < 0.95 * absf(k[k.size() - 1]):
		i += 1
	return i / 30.0     # Kurve je 1/30 s (Leute.kurve)


## 2179: Wende zur Seite von [rest] wie Leute.wende_von (ab Leute.WENDE_180 die halbe Drehung, darunter nie)
func _wende_von(rest: float) -> String:
	var halb := absf(rest) >= Leute.WENDE_180
	var aus := ""
	for n in _wende_kurve:
		var k: PackedFloat32Array = _wende_kurve[n]
		if signf(k[k.size() - 1]) != signf(rest) or not anim.has_animation(n):
			continue
		var ist_halb := String(n).begins_with("Drehen180")
		if ist_halb and not halb:
			continue
		if ist_halb or aus == "":
			aus = n
	return aus


## 2184 (wege_15894 nach 2179: RATS wolf1 „ruecken“, KOBOLDS gob3 „hinten“): die Gegner rechnen ihren Angriffsplatz am Helden
## (angriffsplatz_m, kampfort._rudel_plaetze) aus seinem Körper und seinen Waffen; in der Haltung der Wende (Drehen_L/R) lag der Rand
## bis 0,18 m näher als in der Grundhaltung (2,51 statt 2,69 m), die Plätze des Rudels sprangen. Darum gilt während der Wende die
## Grundhaltung von ihrem Beginn, mit der Figur gedreht (lokal gemerkt): [Kapseln, Waffen]
var _ruhe_lok := []
var _ruhe_messen := false
func _ruhe_merken() -> void:
	_ruhe_lok = []
	if anim == null or not (String(anim.current_animation) in PARTEI_GRUND):
		return
	var inv := global_transform.affine_inverse()
	var ks: Array = []
	for c in kapseln():
		var c2: Array = c.duplicate()
		c2[0] = inv * (c[0] as Vector3)
		c2[1] = inv * (c[1] as Vector3)
		ks.append(c2)
	var ws: Array = []
	for g in traegt():
		ws.append([inv * (g[0] as Transform3D), g[1], g[2]])
	_ruhe_lok = [ks, ws]


## 2184: misst ein Gegner den Angriffsplatz, steht die Figur in einer Wende, gilt ihre Grundhaltung (an: true); zurück, ob sie gilt
func ruhe_messen(an: bool) -> bool:
	_ruhe_messen = an and not _ruhe_lok.is_empty() and anim != null and String(anim.current_animation).begins_with("Drehen")
	return _ruhe_messen


## 438 (Messung: der Rumpf sprang in Ruhe bis 20° in einem Bild, wenn das Ziel wechselte): in Ruhe dreht ein Tier mit Pfotenhalt
## mit Tritten zur Blickrichtung von _face(), kleine Winkel nach und nach
## 2199-Ü10 (Chef 03.12., 07:27: „man kann auch den Hals ein bisschen drehen“): im Kampf dieselbe Grenze wie PARTEI_WENDE_MIN
## (8°); darunter blickt nur der Hals (neck.want)
const DREH_RUHE := 8.0
## 2199-Ü43: läuft die Drehung in Ruhe aus _face_sanft (für drehschritt_2199; nur mit gang „dreh“ und laufendem Tween gültig)
var ruhe_dreh := false
var dreh_gesperrt_bild := -1     # Chef 07.12., 21:47 (Regel 438, dreh_1072): Bild, in dem die Drehung in Ruhe an eine andere Figur stieß
func _face_sanft() -> void:
	var r0 := rotation.y
	_face(Vector3.ZERO, true)
	var dw := wrapf(rotation.y - r0, -PI, PI)
	rotation.y = r0
	var nach_ebene := _ebene_passt(gegner_ruhe())
	if nach_ebene and _ist_ebene_gesperrt():
		dreh_gesperrt_bild = Engine.get_process_frames()
	# 2199 (Chef 02.12., 21:37: „Drehen mit Schritten“; Weg aus 2179, Leute.WENDE_AB): unter DREH_RUHE bleibt der Rumpf stehen, nur
	# der Hals blickt (neck.want); vorher drehte er dort ohne Tritte mit 40°/s, unter 0,5° in einem Bild
	if absf(rad_to_deg(dw)) < DREH_RUHE and halt == null and not _hat_kopf():
		# 2199-Ü14 (Sokrates 03.12., 09:24: „Kopf zuerst, wo das Modell einen Kopfknochen hat, sonst bleibt es wie main“): ohne
		# Kopfknochen und ohne Tritte wie bisher nach und nach (40°/s), nur so weit die Kapsel frei bleibt (1589.4)
		var neu := r0 + clampf(dw, -deg_to_rad(40.0) * get_process_delta_time(), deg_to_rad(40.0) * get_process_delta_time())
		if absf(rad_to_deg(dw)) < 0.5 or _dreh_frei(r0, neu):
			rotation.y = neu
		else:
			dreh_gesperrt_bild = Engine.get_process_frames()
		return
	# Konrad 14.12. (wolf_mess_438 „Wolf in Wolf“, am Rechner gemessen: Lage wie die Ebene, Blick bis 8° daneben, das Heck des Wolfs
	# im Nachbarn): ein Gegner mit Blick der Ebene dreht in Ruhe ganz dorthin, mit Tritten, ohne eigene Prüfung des Bilds; die Ebene
	# hat die Drehung geprüft (blicke_jetzt). Chef 11.12., 08:26/08:28: „Die Ebene rechnet, das 3D-Bild zeigt nur“
	if absf(rad_to_deg(dw)) >= (1.0 if nach_ebene else DREH_RUHE):
		# 438 (wolf_mess_438: Wolf 3 drehte in Ruhe 82° zu seinem Ziel und schwenkte den Rumpf in den Anlauf von Wolf 1): nur, wenn
		# der Rumpf dabei frei bleibt, auch gegen die Bahnen der Laufenden; sonst blickt nur der Hals (neck.want)
		# 1453 (dreh_1072 Seed 9, am Rechner mit Kaufwolf: Wolf 1 stand am Gegner 8 cm im Nachbarn, die Drehung zum Ziel machte es 1 cm
		# enger und unterblieb, der Rumpf blieb 44° neben dem Ziel): wer schon im anderen steht, dreht, solange es höchstens DREH_ENGER
		# enger wird und nicht tiefer als DREH_TIEF (wolf_mess_438 zählt Wolf in Wolf ab 0,10 m)
		# 1588 (dreh_1072 am Rechner mit Kaufwolf, Seed 9 Bild 1937, Seed 7 Bild 2392: „verweigert: dw 122 … halb 0.022“, an vier
		# Punkten gemessen fuhr das Heck schon nach einem Viertel 0,015–0,024 m in den Nachbarn): der Schwenk wird an vier Punkten
		# geprüft, nicht nur an der Hälfte; die Grenzen bleiben (wolf_mess_438 am echten Körper: mit Luft 0 statt PLATZ_LUFT
		# drehte wolf3 0,09 m in wolf1)
		var jetzt_l := _rumpf_luft(position, r0) if _foot_ok and not nach_ebene else INF
		var grenze_d := minf(jetzt_l, PLATZ_LUFT)
		if jetzt_l < 0.0:
			grenze_d = maxf(jetzt_l - DREH_ENGER, -DREH_TIEF)
		var eng := ""
		if _foot_ok and not nach_ebene:
			for f in [0.25, 0.5, 0.75, 1.0]:
				var l := _rumpf_luft(position, r0 + dw * f)
				if l < grenze_d:
					eng = "Luft %.2f: %.3f" % [f, l]
					break
		if eng == "" and not nach_ebene:
			for f in [0.25, 0.5, 0.75, 1.0]:     # 1589.4: auch nach den Kapseln (_dreh_frei)
				if not _dreh_frei(r0, r0 + dw * f):
					eng = "Kapsel %.2f" % f
					break
		# 1588 (dreh_1072 am Rechner mit Kaufwolf, Seed 9 Bild 1937 und Seed 7 Bild 2392: der Schwenk von 122° fuhr nach einem
		# Viertel das Heck 0,015–0,024 m in den Nachbarn, die Drehung blieb ganz aus, der Wolf stand mit der Flanke zum Helden;
		# DESIGN-GEGNER.md 5 „am Ziel zurückdrehen“): dann ein kleiner Tritt beiseite während des Schwenks (DREH_TRITT), weg vom
		# Feind nie näher, so dass jede Lage frei bleibt; der Platz (home) geht mit
		# 1588 Ü3 (dreh_1072 Seed 9 SLUGS Bild 689: der Held ging dicht an der Flanke der Schnecke vorbei, die Kapsel seines Wegs und
		# er selbst sperrten den Schwenk 4 s lang; Sokrates 01.12., 09:33): der Tritt auch bei der Kapsel, bis DREH_TRITT 0,32 (0,24 reichte nicht)
		var beiseite := Vector3.INF
		if eng != "" and fighter.monster != null and not flieht and Engine.get_process_frames() >= _tritt_ab and not _ebene_bild():
			beiseite = _dreh_tritt(r0, dw, grenze_d)
			if beiseite == Vector3.INF:
				_tritt_ab = Engine.get_process_frames() + 10     # Suche nicht in jedem Bild (Handy)
			if OS.get_environment("SCHAU_DREH") != "":
				print("DREH %s Tritt beiseite: %s" % [fighter.id, "keiner" if beiseite == Vector3.INF else "%.2f m" % beiseite.length()])
		if eng != "" and beiseite == Vector3.INF:
			dreh_gesperrt_bild = Engine.get_process_frames()
			if OS.get_environment("SCHAU_DREH") != "":
				print("DREH %s verweigert: dw %.0f %s jetzt %.3f grenze %.3f" % [fighter.id, rad_to_deg(dw), eng, jetzt_l, grenze_d])
			return
		gang = "dreh"
		ruhe_dreh = true
		dreh_ziel = r0 + dw
		tween = create_tween()
		# 623.5 (effekt_mess_6235: „Nonexistent function 'an' in base 'Nil'“): auch der Held ohne Pfotenhalt kommt hierher (abwehr)
		tween.tween_callback(func(): if halt: halt.an())
		# 2199-Ü43 (Sokrates 16:30; Messlauf Film Wolf 16:25: 17° in 0,07 s, die Tritte in zwei Bildern unsichtbar, ein Ruck): in Ruhe
		# dauert die Drehung mit Tritten mindestens PARTEI_WENDE_MIN_S wie die Wende der Partei (Bewegung höchstens doppelt schnell, 1040.1)
		var t_dreh := maxf(absf(rad_to_deg(dw)) / float(TURN_DPS_ART.get(art(), TURN_DPS_TRITT)), PARTEI_WENDE_MIN_S)
		if beiseite != Vector3.INF:
			if Vector2(home.x - position.x, home.z - position.z).length() < 0.05:
				home = position + beiseite     # der Platz geht mit, sonst ginge er im nächsten Zug den Tritt zurück
			tween.set_parallel(true)
			tween.tween_property(self, "position", position + beiseite, t_dreh * 0.5).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "rotation:y", r0 + dw, t_dreh)
		tween.set_parallel(false)
		tween.tween_callback(func():
			if halt: halt.los(true)
			ruhe_dreh = false
			gang = "")


## 1588: der kleinste Tritt beiseite (bis DREH_TRITT, × Größe), mit dem der Schwenk von [r0] um [dw] in keiner Lage enger als
## [grenze] wird (Rumpf, Lage alle 15° mit dem Tritt zugleich, wie der Tween: Weg weich, Drehung gleichmäßig) und die Kapsel keinem
## näher kommt (_dreh_frei); nie näher an den Feind, im Bild; Vector3.INF, wenn keiner reicht. Andere Spiele lassen Einheiten sich
## leicht überlappen und am Ziel wieder auseinandergehen (Pottinger, „Coordinated Unit Movement“, Game Developer 22.01.1999) oder
## schieben sie weich auseinander (Separation, howtorts.github.io 03.01.2014); hier ohne Überlappen, als ein Tritt.
const DREH_TRITT := 0.32
var _tritt_ab := 0
## 1588: der Tritt beiseite liegt in der ersten Hälfte des Schwenks (weich, wie der Tween), dort fuhr das Heck in den Nachbarn
static func _tritt_anteil(f: float) -> float:
	var x := minf(1.0, 2.0 * f)
	return 0.5 - 0.5 * cos(PI * x)
## 2154: [erst] = der Tritt kommt ganz vor der Drehung (Heimweg-Ende, _turn_home); geprüft auch der Tritt selbst in der alten Lage
## 2154: [fein] = auch Tritte unter 0,04 m × Größe (Heimweg-Ende: der kleinste reichende, wolf_mess_438 F3 zählt Rücken ab 0,05 m)
func _dreh_tritt(r0: float, dw: float, grenze: float, erst := false, fein := false) -> Vector3:
	var p0 := position
	var feind0 := _zum_feind(p0).length()
	var n := maxi(4, int(ceilf(absf(rad_to_deg(dw)) / 15.0)))
	var blick := Vector3(sin(r0 + dw), 0.0, cos(r0 + dw))
	var aus := Vector3.INF
	# 2154 (dreh_2065 Seed 7 GRAK: der große Grak war schon am Platz mit Blick zum Ziel nicht ganz im Bild, so war kein Tritt
	# erlaubt und er blieb mit der Flanke zum Ziel): ist die Drehung schon ohne Tritt nicht im Bild, macht der Tritt es nicht schlechter
	var bild0 := _im_bild(p0, blick)
	for weit: float in ([0.02, 0.03] if fein else []) + [0.04, 0.08, 0.12, 0.16, 0.2, 0.24, 0.28, DREH_TRITT]:
		var best := -INF
		for j in 12:
			var v := Vector3(sin(j * PI / 6.0), 0.0, cos(j * PI / 6.0)) * weit * _scale()
			var p1 := p0 + v
			if feind0 > 0.0 and _zum_feind(p1).length() < feind0 or bild0 and not _im_bild(p1, blick):
				continue
			var g := INF
			if erst:
				for i in range(1, 5):
					g = minf(g, _rumpf_luft(p0 + v * i / 4.0, r0))
			for i in range(1, n + 1):
				var f := float(i) / n
				var p := p0 + v * (1.0 if erst else _tritt_anteil(f))
				g = minf(g, _rumpf_luft(p, r0 + dw * f))
			if g < grenze or g <= best:
				continue
			var frei := true
			for i in range(1, n + 1):
				var f := float(i) / n
				position = p0 + v * (1.0 if erst else _tritt_anteil(f))
				if not _dreh_frei(r0, r0 + dw * f):
					frei = false
					break
			position = p0
			if frei:
				best = g
				aus = v
		if aus != Vector3.INF:
			return aus
	return aus


## 1589.4: dreht die Figur am Platz von [r0] nach [r1], ohne dass ihre Kapsel in die eines anderen fährt (oder tiefer hinein)?
func _dreh_frei(r0: float, r1: float) -> bool:
	if fighter.monster == null or kapsel_laenge() <= 0.0:
		return true
	var p := Vector2(position.x, position.z)
	var k0 := kapsel_bei(p, r0)
	var k1 := kapsel_bei(p, r1)
	var ks := _kreise()
	# auch nicht in den Heimweg dessen, der gerade unterwegs ist (SLUGS 21,2 s: sie schwenkte dem Helden am Ziel nach, sein Weg
	# zurück ging dann durch ihr Ende)
	for o: Variant in kampfort.figures.values():
		if o != self and o.visible and not o.down and o.dead_at < 0 and o.tween and o.tween.is_running():
			ks.append(Arena.weg_kapsel(Vector2(o.position.x, o.position.z), Vector2(o.home.x, o.home.z), o.weg_laenge(), o.umriss_r()))
	for k in ks:
		var d1 := Arena.kapsel_abstand(k1, k)
		if d1 < 0.0 and d1 < Arena.kapsel_abstand(k0, k):
			return false
	return true


## Läuft gerade nur das Ausrichten in Ruhe? Dann darf jeder andere Auftrag es abbrechen
func _nur_dreh() -> bool:
	return gang == "dreh" and tween != null and tween.is_running()


func _dreh_ab() -> void:
	if _nur_dreh():
		tween.kill()
		if halt:
			halt.los(false)
		gang = ""


func glide_to(p: Vector3, eigener_zug := false) -> void:
	if liegt_lage != "":
		platz_nach_liegen = p     # 438a: wer liegt, rückt erst, wenn er steht
		return
	if p.is_equal_approx(home):
		return
	home = p
	# 717.1 A (F8): ein Gegner rückt erst in seinem eigenen Zug an den neuen Platz (zurueck_in_reihe), nicht mitten im Zug eines anderen
	if _bleib_717() and (not eigener_zug or _platz_besetzt()):
		platz_neu = true
		return
	_dreh_ab()
	if tween and tween.is_running():
		# 717 C (wolf_mess_438: Wolf 1 rückte zu seinem alten Platz, im selben Augenblick tauschte Wolf 3 mit ihm, er kam vorn an, sein
		# neuer Platz war hinten): wer gerade in die Reihe rückt, geht gleich zum neuen Platz
		if _bleib_717() and gang == "heim" and weg.has("Gehen") and not down:
			tween.kill()
			_walk_home()
		elif _bleib_717() and eigener_zug:
			platz_neu = true     # 1589.4 (1526): nach dem eigenen Angriff gleich an den neuen Platz (Biss: _bite_plan am Ende)
		return     # a lunge brings it back to its new home
	if weg.has("Gehen") and not down:
		_walk_home()
		return
	if _held_wechsel():
		return
	if OS.get_environment("SCHAU_MESS") != "":
		print("1589.4 %s gleitet %.2f m" % [fighter.id, position.distance_to(p)])
	# 2065 (wege_15894 ohne Kaufmodelle, SLUGS: seit der Gegner in Ruhe zum Gegner blickt, glitt die Schnecke 1,06 m quer an den
	# neuen Platz): Blick beim Gleiten wie auf dem Weg ohne Wurzelweg (_tier_heim), am Ziel zurück zum Gegner
	var bg := Vector2.ZERO
	if fighter.monster != null and not flieht:
		var w := Vector2(p.x - position.x, p.z - position.z)
		bg = Arena.blick_beim_gehen(w, Arena.rueckwaerts(w, _zum_feind(position)))
		if bg != Vector2.ZERO:
			_face(Vector3(bg.x, 0.0, bg.y))
	var t := create_tween()
	t.tween_property(self, "position", p, GLIDE_S).set_trans(Tween.TRANS_SINE)
	if bg != Vector2.ZERO:
		t.tween_callback(func(): _face())


## 950 (Chef 11.11., 13:44, t276: im Probekampf gleitet der Platztausch von Held und Söldner): ein Mensch geht an den neuen Platz,
## den Blick beim Gegner; nach vorn mit Schritten vorwärts, nach hinten rückwärts wie nach dem Angriff (_back_home), je im Tempo
## seiner Schritte (Füße stehen), um die anderen herum (_detour). Alt (SkirmishScreen 1108: Schrittbild während des Gleitens) gleich.
func _held_wechsel() -> bool:
	if fighter.monster != null or anim == null or down or model == null:
		return false
	var d := home - position
	d.y = 0.0
	if d.length() < 0.05:
		return false
	var rueck := d.dot(kampfort.facing(fighter.side == "FOES")) < 0.0
	if _wechsel_mps(not rueck) <= 0.0:
		return false
	_wechsel_gehen(rueck, 0)
	return true


## 1589.4 (DESIGN-GEGNER.md 5 „nacheinander, nie ineinander; der hintere wartet seitlich, bis der Weg frei ist“; F1): die gerade
## Strecke zum neuen Platz, sobald die Arena sie freigibt (Arena.strecke_frei). Wer nach vorn will und versperrt ist, tritt einmal
## zur Seite (Arena.seitlich, ein Seitschritt, F4) und wartet dort; wer zurück will, wartet. Nach WARTE_MAX × 2 geht er trotzdem
## (alt: beide zugleich auf Bögen, 1041; Umweg _detour)
func _wechsel_gehen(rueck: bool, n: int) -> void:
	if down or not is_inside_tree():
		return
	# 2071 (tausch_1041 nach 2046: der Held ging zurück, während der Söldner seinen Seitschritt noch ausrollte, 7 Bilder zugleich;
	# DESIGN-GEGNER.md 5 „nacheinander“): gegangen wird erst, wenn kein Eigener mehr im Seitschritt beiseite ist
	if (not _strecke_frei(position, home) or _eigener_tritt_beiseite()) and n < WARTE_MAX * 2:
		if n == 0 and not rueck:
			var sp := Arena.seitlich(Vector2(position.x, position.z), Vector2(home.x, home.z), weg_laenge(), umriss_r(), _kreise())
			if sp != Vector2(position.x, position.z):
				var nach := Vector3(sp.x, position.y, sp.y)
				if OS.get_environment("SCHAU_MESS") != "":
					print("1589.4 %s Seitschritt %.2f m" % [fighter.id, position.distance_to(nach)])
				var v := _wechsel_mps(true) * WECHSEL_LANGSAM
				var nm := _gang_ss("Gehen")
				tween = create_tween()
				tritt_beiseite = true
				tween.tween_callback(func(): anim.play(nm, 0.15, WECHSEL_LANGSAM))
				_lauf_gerade(tween, position, nach, position.distance_to(nach) / maxf(v, 0.1))
				tween.tween_callback(func(): tritt_beiseite = false)
				tween.tween_callback(_idle)
				tween.tween_interval(WARTE_S)
				tween.tween_callback(func(): _wechsel_gehen(rueck, n + 1))
				return
		tween = create_tween()
		tween.tween_interval(WARTE_S)
		tween.tween_callback(func(): _wechsel_gehen(rueck, n + 1))
		return
	var way := Vector2(home.x - position.x, home.z - position.z).length()
	if way < 0.05:
		return
	# 1589.4 (F2, kein Querlauf): Weg und Blick höchstens Arena.QUER_GRAD auseinander; rückwärts nur, wenn der Weg hinter ihm liegt,
	# sonst erst zum Weg drehen (alt: Söldner ging 0,7 m seitlich, wege_15894)
	var w2 := Vector2(home.x - position.x, home.z - position.z)
	var quer := absf(rad_to_deg(Vector2(sin(rotation.y), cos(rotation.y)).angle_to(w2)))
	if rueck and quer >= 180.0 - Arena.QUER_GRAD:
		_back_home(way / _wechsel_mps(false), null)
		return
	var nm := _gang_ss("Gehen")
	if not anim.has_animation(nm):
		position = home
		return
	var dauer := way / maxf(_held_mps(nm) if kauf else WALK_MPS, 0.1)
	tween = create_tween()
	if quer > Arena.QUER_GRAD:
		_turn(tween, atan2(w2.x, w2.y), false)
	tween.tween_callback(func(): anim.play(nm, 0.12, 1.0))
	tween.tween_property(self, "position", home, dauer)
	tween.tween_callback(func(): _face(); _idle())


## 2071: im Seitschritt beim Platzwechsel (_wechsel_gehen), bis er steht
var tritt_beiseite := false

func _eigener_tritt_beiseite() -> bool:
	return kampfort.figures.values().any(func(o): return o != self and o.fighter.side == fighter.side and o.visible and not o.down and o.tritt_beiseite)


## 1041: Tempo (m/s) der Schritte beim Platzwechsel, vorwärts oder rückwärts; 0, wenn die Figur keine Gehbewegung dafür hat
func _wechsel_mps(vor: bool) -> float:
	if fighter == null or fighter.monster != null or anim == null or down or model == null:
		return 0.0
	var nm := _gang_ss("Gehen") if vor else _gang_ss("Zurück")
	if nm == "Zurück":
		nm = "Gehen"
	if not anim.has_animation(nm):
		return 0.0
	return maxf(_held_mps(nm) if kauf else WALK_MPS, 0.1)



func _weg() -> Dictionary:
	var p := _model_path()
	if fighter.monster == null:
		return {}
	var ia := _gob_art() if _zweibeiner() else art()     # 348.12: Grak (grak_gestalt.py) hat seinen Weg in hobgoblin_captain-info.json
	if ia == "" and not _kauf_felle(Mars.koerper_of(fighter.monster)).is_empty():     # 494 Riesenspinne (kaufspinne.py): Weg in <id>-info.json
		ia = Mars.koerper_of(fighter.monster)
	var ip := "res://kampf/daten/%s-info.json" % ia
	if ia == "" or not FileAccess.file_exists(ip):
		return {}
	var j = JSON.parse_string(FileAccess.get_file_as_string(ip))
	var fell := p.get_file().get_basename().get_slice("-", 1)
	if j is Dictionary and j.get(fell) is Dictionary and j[fell].get("weg") is Dictionary and not j[fell].weg.is_empty():
		weg_fps = float(j[fell].get("fps", 30.0))
		if j[fell].get("biss") is Array:
			bite = {"Biss": j[fell].biss}
		# 595 (Chef 05.11., 19:2x, Build 266: „Animation Spinne sehr gut, gibt es mehr Angriffsbewegungen/Abwechslung?“): die Bisskette
		# der Spinne (kaufspinne.py „biss_je“, Kieferklauen gemessen) steht um den gemessenen Unterschied zum Biss anders, der Biss selbst
		# bleibt wie abgenommen
		var bj = j[fell].get("biss_je")
		if bj is Dictionary and bj.get("Biss") is Array and bj.get("Bisskette") is Array and bite.has("Biss"):
			var b0: Array = bite["Biss"]
			bite = bite.duplicate()
			bite["Bisskette"] = [float(b0[0]) + float(bj.Bisskette[0]) - float(bj.Biss[0]), float(bj.Bisskette[1]),
				float(b0[2]) + float(bj.Bisskette[2]) - float(bj.Biss[2])]
		if j[fell].get("hieb") is Array:
			hieb = j[fell].hieb
			var hk: Array = (_waffen_stopp_regel().get("hieb_korrektur", {}) as Dictionary).get(_gob_art(), [])
			if not hk.is_empty() and hieb.size() >= 3:
				hieb = [float(hk[0]), float(hk[1]), float(hk[2]), hieb[3]] if hieb.size() > 3 else [float(hk[0]), float(hk[1]), float(hk[2])]
		if j[fell].get("pranke") is Array:
			pranke = j[fell].pranke
		if j[fell].get("tempo") is Dictionary:
			tempo = j[fell].tempo
		for k in ["breite_m", "laenge_m", "koerper_hoch_m", "hoehe_m"]:
			if (art().begins_with("kauf_") or art() == "") and j[fell].get(k) != null:     # 494: auch die gekaufte Spinne
				mass[k] = float(j[fell][k])
		return j[fell].weg
	return {}


## Ort auf dem Wurzelweg [nm] nach [t] s, ab [o] mit der Drehung [b]; [k] dehnt den Weg (Sprungbiss auf die Strecke)
func _weg_at(o: Vector3, b: Basis, nm: String, t: float, k := 1.0) -> Vector3:
	var w: Array = weg[nm]
	var f := clampf(t * weg_fps, 0.0, w.size() - 1.0)
	var i := int(f)
	var j := mini(i + 1, w.size() - 1)
	var x: float = lerpf(w[i][0], w[j][0], f - i)
	var z: float = lerpf(w[i][1], w[j][1], f - i)
	return o + b * (Vector3(x, 0.0, z) * model.scale.x * k)


## Länge des Wurzelwegs (m in der Welt) und Tempo einer Schleife (m/s)
func _weg_len(nm: String) -> float:
	var e: Array = weg[nm][-1]
	return Vector2(e[0], e[1]).length() * model.scale.x


func _mps(nm: String) -> float:
	# 2046 (wege_15894 ohne Kaufmodelle: SCRIPT ERROR 'Gehen', der Held trat für den Söldner nicht beiseite, der ging durch ihn): wer
	# keinen Wurzelweg hat (Held, Söldner), geht im Tempo seiner Schritte wie beim Platzwechsel (_wechsel_mps)
	if not weg.has(nm) or weg[nm].size() < 2:
		return _held_mps(nm) if model != null else WALK_MPS
	return _weg_len(nm) / maxf((weg[nm].size() - 1) / weg_fps, 0.1) * float(tempo.get(nm, 1.0))


## 506.1: Tempo (m/s) auf einem langen Anmarsch (Gehen oder Rennen wie _gangart), 0 ohne Wurzelweg (Figur ohne Kaufmodell)
func anmarsch_mps() -> float:
	if fighter == null or fighter.monster == null or weg.is_empty() or model == null:
		return 0.0
	var nm := _gangart(RUN_FROM + 1.0)
	return _mps(nm) if weg.has(nm) and weg[nm].size() > 1 else 0.0


## 348.12 (Chef 29.10., 10:55: Grak „gut, aber Gang schreitend statt kurzer Sprint“): weiter als RUN_FROM rennt ein Tier
## (Rennen), ein Zweibeiner mit Wurzelweg (Grak) schreitet immer (Gehen); Ausweichen bleibt ein Satz im Lauf.
func _gangart(way: float) -> String:
	return "Rennen" if way > RUN_FROM and weg.has("Rennen") and not _zweibeiner() else "Gehen"


## 1589.4 (DESIGN-GEGNER.md 5, Antwort F1 Sokrates 24.11., 19:10): heim auf gerader Strecke, wie die Arena sie freigibt
## (Arena.strecke_frei, Kreise mit umriss_r). Ein Gegner geht rückwärts, das Gesicht zum Feind, wenn der Platz vom Feind weg liegt
## (Arena.rueckwaerts); sonst dreht er auf der Stelle zum Weg, geht (weiter als RUN_FROM: rennt) vorwärts und dreht daheim zurück
## (_turn_home). Versperrt ein Stehender den Weg, wartet er, solange ein anderer geht (WARTE_MAX mal), sonst bleibt er stehen.
## Kein Umweg, kein Bogen (alt: _detour, Dubins-Bogen 348.12f r3, Kurve 682, Ausweichen 717/438/1453). Gibt die Dauer (s) zurück.
func _walk_home(skip = null) -> float:
	# 1589.4 (DESIGN-GEGNER.md 5): Untote und Krogg gehen nicht vom Feind weg heim; sie bleiben, wo sie stehen
	if fighter.monster != null and not flieht and not Arena.setzt_ab(String(fighter.monster.get("id", ""))):
		# auch nicht zuletzt (wege_15894 25.11.: Wiedergänger quer heim, am Ende 0,1 m vom Helden weg): daheim am nächsten am Feind
		var zf := _zum_feind(home)
		if zf != Vector2.ZERO and Vector2(home.x - position.x, home.z - position.z).dot(zf) < 0.0:
			home = position
	var d := home - position
	d.y = 0.0
	if d.length() < 0.12:
		position = home
		return _turn_home()
	if not _strecke_frei(position, home, skip):
		if _warte_n < WARTE_MAX and _andere_gehen():
			_warte_n += 1
			_dreh_ab()
			tween = create_tween()
			tween.tween_callback(_idle_wenn_frei)
			tween.tween_interval(WARTE_S)
			tween.tween_callback(func(): _walk_home(skip))
			return WARTE_S
		_warte_n = 0
		if OS.get_environment("SCHAU_MESS") != "":
			print("1589.4 %s bleibt stehen, Weg heim versperrt (%.2f m)" % [fighter.id, d.length()])
		return _turn_home()
	_warte_n = 0
	_dreh_ab()
	bahn = [home]
	tween = create_tween()
	gang = "heim"
	return _gerade(tween, position, home, true)


## 1589.4: hängt an [tw] den geraden Weg [von] → [nach] an: rückwärts (Arena.rueckwaerts) mit Blick entgegen dem Weg, sonst auf der
## Stelle zum Weg drehen und vorwärts (Gehen, weiter als RUN_FROM Rennen); [heim]: daheim zum Gegner drehen. Gibt die Dauer zurück
func _gerade(tw: Tween, von: Vector3, nach: Vector3, heim: bool) -> float:
	var w := Vector2(nach.x - von.x, nach.z - von.z)
	var rueck := fighter.monster != null and Arena.rueckwaerts(w, _zum_feind(von))
	var b := Arena.blick_beim_gehen(w, rueck)
	var t := _turn(tw, atan2(b.x, b.y), false)
	if rueck:
		tw.tween_callback(func(): if anim and anim.has_animation("Gehen"): anim.play("Gehen", 0.15, -float(tempo.get("Gehen", 1.0))))
		t += _lauf(tw, von, nach, "Gehen", RUECK_TEMPO)
	else:
		var nm := _gangart(w.length())
		tw.tween_callback(func(): _play(nm, 0.15))
		t += _lauf(tw, von, nach, nm)
	if heim:
		tw.tween_callback(_turn_home)
	return t


## 1589.4 (wege_15894 25.11.: der Held ging zum Hieb an der langen Säureschnecke 0,06 m durch ihr Ende): der gerade Weg von hier
## nach [s] führt die eigene Mitte nicht durch den Umriss des Ziels [other]
func _am_ziel_vorbei(s: Vector3, other) -> bool:
	var zk: Array = other.umriss_kapsel()
	for i in range(1, 9):
		var q := position.lerp(s, i / 8.0)
		if Arena.punkt_kapsel(Vector2(q.x, q.z), zk) < float(zk[2]):
			return false
	return true


## 1589.4: Richtung (x, z) vom Punkt [p] zum nächsten stehenden Feind; Nullvektor ohne Feind
func _zum_feind(p: Vector3) -> Vector2:
	var best := Vector2.ZERO
	for o: Variant in kampfort.figures.values():
		if o.fighter.side != fighter.side and o.visible and not o.down and o.dead_at < 0:
			var z := Vector2(o.position.x - p.x, o.position.z - p.z)
			if best == Vector2.ZERO or z.length() < best.length():
				best = z
	return best


## 1589.4 (Chef 25.11., 09:55): ist der Bissplatz [s] (Blick [d] zum Ziel) nach der Arena frei? Weg von hier dorthin und die
## Kapsel in Bisshaltung gegen die Kapseln der anderen außer dem Ziel [other] (Arena.strecke_frei)
func _arena_biss(s: Vector3, d: Vector3, other) -> bool:
	var a := Vector2(position.x, position.z)
	var b := Vector2(s.x, s.z)
	return Arena.strecke_frei(a, b, weg_laenge(), umriss_r(), _kreise(other), [kapsel_bei(b, atan2(d.x, d.z)), kapsel_am_ziel(b)])


func _wer_sperrt(s: Vector3, d: Vector3, other) -> String:
	var out := ""
	var e := kapsel_bei(Vector2(s.x, s.z), atan2(d.x, d.z))
	var w := Arena.weg_kapsel(Vector2(position.x, position.z), Vector2(s.x, s.z), weg_laenge(), umriss_r())
	for o: Variant in kampfort.figures.values():
		if o != self and o != other and o.visible and not o.down and o.dead_at < 0:
			out += " %s(weg %.2f ende %.2f)" % [o.fighter.id, Arena.kapsel_abstand(w, o.umriss_kapsel()), Arena.kapsel_abstand(e, o.umriss_kapsel())]
	return out


## 1589.4: die Kapseln der anderen Stehenden für die Arena ([[p, q, r], …], umriss_kapsel), ohne [skip]
func _kreise(skip = null) -> Array:
	var aus := []
	for o: Variant in kampfort.figures.values():
		if o != self and o != skip and o.visible and not o.down and o.dead_at < 0:
			aus.append(o.umriss_kapsel())
	return aus


func _strecke_frei(a: Vector3, b: Vector3, skip = null) -> bool:
	return Arena.strecke_frei(Vector2(a.x, a.z), Vector2(b.x, b.z), weg_laenge(), umriss_r(), _kreise(skip), kapsel_am_ziel(Vector2(b.x, b.z)))


func _andere_gehen() -> bool:
	return kampfort.figures.values().any(func(o): return o != self and o.visible and not o.down and o.unterwegs())

## 1589.4 (DESIGN-GEGNER.md 5, F1 „der Vordere macht Platz“): steht ein Eigener auf der geraden Strecke [von] → [nach], geht er beiseite
## (Arena.beiseite: auf der geraden Strecke, gedreht zum Weg, daheim wieder zum Gegner); gibt zurück, wie lange der Gehende wartet
func _gasse(von: Vector3, nach: Vector3, skip, ziel_k := []) -> float:
	var t := 0.0
	var a := Vector2(von.x, von.z)
	var b := Vector2(nach.x, nach.z)
	for o: Variant in kampfort.figures.values():
		if o == self or o == skip or not o.visible or o.down or o.dead_at >= 0 or o.fighter.side != fighter.side or o.unterwegs() \
				or (o.tween and o.tween.is_running() and not o._nur_dreh()):
			if OS.get_environment("SCHAU_MESS") != "" and o != self and o.fighter.side == fighter.side and not o.down:
				print("1589.4 gasse %s übersprungen: unterwegs %s tween %s dreh %s gehen %s gang %s" % [o.fighter.id, o.unterwegs(), o.tween != null and o.tween.is_running(), o._nur_dreh(), o.weg.has("Gehen"), o.gang])
			continue
		var c := Vector2(o.position.x, o.position.z)
		var ok: Array = o.umriss_kapsel()
		var zk: Array = ziel_k if not ziel_k.is_empty() else kapsel_am_ziel(b)
		if Arena.strecke_frei(a, b, weg_laenge(), umriss_r(), [ok], zk):
			continue
		var p := Arena.beiseite(a, b, weg_laenge(), umriss_r(), ok, o.weg_laenge(), o._kreise(self), \
				String(o.fighter.monster.get("id", "")) if o.fighter.monster != null else "", \
				func(v: Vector2) -> Array: return o.kapsel_bei(c + v, o.rotation.y) if v.length() <= ZUR_SEITE_M * o._scale() else o.kapsel_am_ziel(c + v), zk) + c
		var flieger: bool = o.fighter.monster != null and not o.weg.has("Gehen")
		if p == c or flieger and p.distance_to(c) > ZUR_SEITE_M * o._scale():     # wer nicht geht (Flieger), nur den Seitschritt
			if OS.get_environment("SCHAU_MESS") != "":
				print("1589.4 %s kann nicht beiseite für %s (%s -> %s)" % [o.fighter.id, fighter.id, von, nach])
			continue
		var ziel := Vector3(p.x, o.position.y, p.y)
		o._dreh_ab()
		o.home = ziel if o.fighter.monster != null else o.home
		o.bahn = [ziel]
		o.gang = "heim"
		o.tween = o.create_tween()
		if OS.get_environment("SCHAU_MESS") != "":
			print("1589.4 %s geht beiseite für %s: %s -> %s" % [o.fighter.id, fighter.id, o.position, ziel])
		if p.distance_to(c) <= ZUR_SEITE_M * o._scale() and o.fighter.monster != null:
			# F4: ein einzelner Seitschritt, ohne zu drehen (gedreht schwenkte der lange Rumpf in den Weg, wolf_mess_438)
			var v: float = (o._mps("Gehen") if not flieger else WALK_MPS) * WECHSEL_LANGSAM
			var nm: String = o._gang_ss("Gehen")
			if not flieger:
				o.tween.tween_callback(func(): o.anim.play(nm, 0.15, WECHSEL_LANGSAM))
			var dauer := p.distance_to(c) / maxf(v, 0.1)
			o._lauf_gerade(o.tween, o.position, ziel, dauer)
			o.tween.tween_callback(o._idle)
			t = maxf(t, dauer + 0.1)
		else:
			t = maxf(t, o._gerade(o.tween, o.position, ziel, true) + 0.1)
	return t


## Grad je Sekunde, mit denen ein Tier mit Wurzelweg sich umdreht (180° in 0,4 s)
const TURN_DPS := 450.0
## r4: mit Pfotenhalt (pfotenhalt.gd) langsamer, 180° in 0,75 s: bei 450°/s läge zwischen zwei Tritten einer Pfote über 0,5 m Weg
const TURN_DPS_TRITT := 240.0
## unter diesem Winkel dreht es ohne Schritte
const TURN_STILL := 15.0
const TURN_KLEIN := 3.0
const TURN_MIN_S := 0.15     # drehschritt_2199: Drehung mit Tritten (_turn) mindestens so lange


## 595 (Chef 05.11., 19:2x: „Säureschnecke … springt schnell/ruckartig auf Platz nach Angriff um (2x ruckartige Drehung)“; nachgestellt
## 10.11.: 15–17° in einem Bild, 450°/s): wer ohne Beine kriecht, dreht so langsam, wie er kriecht
const TURN_DPS_ART := {"kauf_schnecke": 60.0}


func _turn_dps() -> float:
	if TURN_DPS_ART.has(art()):
		return float(TURN_DPS_ART[art()])
	return TURN_DPS_TRITT if halt else TURN_DPS


## Hängt an [tw] eine Drehung auf [yaw] mit Schritten an (kleine Winkel sofort); gibt die Dauer (s) zurück. r4: mit Pfotenhalt
## steht das Tier (Stehen) und die Pfoten treten nach; [stehen]: danach bleibt es stehen (die Pfoten treten nach), sonst läuft es los
func _turn(tw: Tween, yaw: float, stehen: bool, lang := false) -> float:
	var dw := wrapf(yaw - rotation.y, -PI, PI)
	if lang and absf(dw) > 0.01:     # 438: andersherum, weil die kurze Drehung durch einen anderen führte
		dw -= signf(dw) * TAU
	# 438: vorher bis TURN_STILL (15°) in einem Bild, gemessen 13° daheim; 2199 (Chef 02.12., 21:37: „Drehen mit Schritten“): ein Rest
	# unter TURN_KLEIN bleibt stehen (vorher in einem Bild ohne Tritte), der Hals blickt
	if absf(rad_to_deg(dw)) < TURN_KLEIN:
		return 0.0
	var t := absf(rad_to_deg(dw)) / _turn_dps()
	# drehschritt_2199 (Lauf 47347345086: Ratte drehte 4,4° vor dem Heimweg in 0,018 s, also in einem Bild, die Tritte waren nie zu
	# sehen): mit Pfotenhalt dauert eine Drehung mindestens TURN_MIN_S
	if halt:
		t = maxf(t, TURN_MIN_S)
	if halt:
		tw.tween_callback(func(): _play("Stehen", 0.1); halt.an())
	else:
		tw.tween_callback(func(): _play("Gehen", 0.1))
	tw.tween_property(self, "rotation:y", rotation.y + dw, t)
	# 438 (Prüfer Film 08:18: Wolf 2 dreht 0:29 und 0:34,9 je 45° in einem Bild): rotation.y + dw liegt oft 2π neben [yaw]; die
	# folgende Drehung am Umweg (yaw + d1) lief dann einmal ganz herum in ihrer kurzen Zeit. Gleicher Winkel, ohne Sprung im Bild
	tw.tween_callback(func(): rotation.y = yaw)
	if halt:
		tw.tween_callback(func(): halt.los(stehen))
	return t


## Daheim zur Blickrichtung von _face() drehen, dann Ruhe; gibt die Dauer (s) zurück
var _warte_n := 0           # 438: so oft schon auf einen Laufenden gewartet (je Heimweg)
const WARTE_MAX := 8
const WARTE_S := 0.25
var _abgesetzt := false     # 438: auf diesem Heimweg schon einmal rückwärts abgesetzt, um frei zu drehen


## 717 C (Chef 09.11., 08:58; F7): Gegner (außer auf der Flucht) bleiben nach dem Angriff abgesetzt stehen und rücken erst mit dem eigenen
## Zug in die Reihe; 717.1 A (F8): auch das Zurechtrücken beginnt in ihrem Zug (glide_to merkt den neuen Platz nur vor)
const DREH_ENGER := 0.03     # 1453: so viel enger darf das Drehen in Ruhe machen, wer schon im anderen steht
const DREH_TIEF := 0.09      # 1453: … aber nie tiefer als das
const BISS_LOESEN_S := 0.15     # 1453: so lange vor dem Ende der Bissbewegung löst er sich schon
const ABSETZ_TEMPO_717 := 1.3      # × Gehen rückwärts: ein bis zwei rasche Schritte, nicht im Schneckentempo
func _bleib_717() -> bool:
	return fighter.monster != null and not flieht


## 717 C (wolf_mess_438: beim Platztausch kam der neue Platz des einen einen Zug früher als der des anderen, beide standen auf
## demselben): solange ein anderer Gegner denselben Platz hat, rückt keiner dorthin; im nächsten Zug der Gegner tauschen beide
func _platz_besetzt() -> bool:
	for o: Variant in kampfort.figures.values():
		if o != self and o.fighter.side == fighter.side and not o.down and o.dead_at < 0 and o.visible \
				and Vector2(o.home.x - home.x, o.home.z - home.z).length() < 0.05:
			return true
	return false


## 1072 Schritt 2: ein Gegner, der nach dem Angriff stehen bleibt (717 C), hält seinen Platz am Gegner (kampfort._platz_am_gegner)
func bleibt_am_gegner() -> bool:
	return _bleib_717() and not down and dead_at < 0


## 1072 Schritt 2: wo er nach dem laufenden Zug steht (Absetzen nach dem Biss: letzter Punkt der Bahn)
func ort_nach_zug() -> Vector3:
	return bahn[bahn.size() - 1] if unterwegs() else position


## 1072 Schritt 2: ist [p] mit Blick [d] frei von den anderen (auch auf ihren Bahnen) und im Bild?
## 1453 (wolf_mess_438 Seed 7, FIGHTER 83,5 s, am Rechner mit Kaufwolf: Platz gemacht mit 20 dp Rand, dann knurrte er dort in der Hocke
## halb seitlich und streckte sich 33 px rechts aus dem Bild): wer dort steht, bleibt und bewegt sich in Ruhe, darum dort mehr Rand
## (kampfort._platz_am_gegner; für den Schritt zur Seite während eines Bisses, 642, bleibt IM_BILD_DP)
const PLATZ_BILD_DP := 20.0
func platz_frei(p: Vector3, d: Vector3, bild_dp := IM_BILD_DP) -> bool:
	return _platz_luft(p, d, null) >= PLATZ_LUFT and _im_bild(p, d, bild_dp)


## 717 C: steht der Held an [p] frei von allen außer sich und [ziel]?
func _stand_frei(p: Vector3, ziel) -> bool:
	for o: Variant in kampfort.figures.values():
		if o != self and o != ziel and o.visible and not o.down and o.dead_at < 0 and o.clearance(p) < HERO_R + HELD_LUFT:
			return false
	return true


## 717 C, 717.1 A: mit dem eigenen Zug an den neuen Platz (das Gesicht zum Helden), wenn die Reihe umgestellt wurde; nach dem Angriff
## bleibt er abgesetzt stehen und greift von dort wieder an (kein langes Rückwärtsgehen, Chef 08:58)
var platz_neu := false     # 717.1 A: glide_to hat einen neuen Platz vorgemerkt, der Gegner rückt in seinem Zug dorthin
func zurueck_in_reihe() -> float:     # 778: gibt die Dauer zurück (0: geht nicht)
	if not _bleib_717() or down or not platz_neu or (tween and tween.is_running()) or _platz_besetzt():
		return 0.0
	platz_neu = false
	# 1589.4 (DESIGN-GEGNER.md 5): Untote und Krogg setzen sich nicht ab; liegt der neue Platz weiter vom Feind weg, bleiben sie stehen
	if not Arena.setzt_ab(String(fighter.monster.get("id", ""))):
		# auch nicht zuletzt (wege_15894 25.11.: Wiedergänger quer heim, am Ende 0,1 m vom Helden weg): daheim am nächsten am Feind
		var zf := _zum_feind(home)
		if zf != Vector2.ZERO and Vector2(home.x - position.x, home.z - position.z).dot(zf) < 0.0:
			home = position
			return 0.0
	var weit := Vector2(home.x - position.x, home.z - position.z).length()
	# 983 (angriff_824 GEGNER=GOBLINS: „Invalid access to property or key 'Gehen'“ in _weg_len, der Goblin blieb abgesetzt stehen):
	# ohne Wurzelweg geht ein Gegner in die Reihe wie nach seinem Angriff (_tier_heim), um die anderen herum, das Gesicht zum Helden
	if weit > 0.12 and not weg.has("Gehen"):
		var t := maxf(HERO_BACK_S, weit / WALK_MPS)
		_tier_heim(t, null, false)
		return t
	if weit > 0.12:
		return _walk_home()
	return 0.0



## 682: die Drehung, die _turn_home daheim wählen würde (Blick zum Gegner, so weit der Rumpf frei bleibt), schon unterwegs gerechnet
func _blick_daheim() -> float:
	var p0 := position
	var r := rotation.y
	position = home
	_face()
	var goal := rotation.y
	rotation.y = r
	if fighter.monster != null and _foot_ok and kampfort:
		var dw := wrapf(goal - r, -PI, PI)
		var g0 := minf(_rumpf_luft(position, r), PLATZ_LUFT)
		var k := 1.0
		while k > 0.0 and _dreh_luft_bogen(r, dw * k) < g0:
			k -= 0.125
		goal = r + dw * maxf(k, 0.0)
	position = p0
	return goal


func _turn_home() -> float:
	bahn = []
	_abgesetzt = false
	var r := rotation.y
	_face()
	var goal := rotation.y
	rotation.y = r
	# 438 (wolf_mess_438: Wolf 3 drehte daheim 82° und schwenkte den Rumpf in den Anlauf von Wolf 1): daheim nur so weit drehen,
	# wie der Rumpf frei bleibt (auch gegen die Bahnen der Laufenden); den Rest blickt der Hals
	if fighter.monster != null and _foot_ok and kampfort:
		var dw := wrapf(goal - r, -PI, PI)
		var g0 := minf(_rumpf_luft(position, r), PLATZ_LUFT)
		var k := 1.0
		# 438 (wolf_mess_438, Kleriker 20 s: Wolf 3 drehte daheim 128° und schwenkte das Heck 0,18 m in Wolf 2; geprüft waren nur
		# Ende und Hälfte der Drehung): jede Lage der Drehung muss frei bleiben, in Schritten von 15°
		while k > 0.0 and _dreh_luft_bogen(r, dw * k) < g0:
			k -= 0.125
		# 2154 (dreh_2065 Seed 7 GRAK: am Ende des Heimwegs steckte der Rumpf 0,05 m im Helden, jede Lage der Drehung zu merc führte
		# tiefer hinein, k fiel auf 0, Grak stand mit der Flanke zu seinem Ziel; Sokrates 01.12., 20:33): statt die Drehung zu kürzen
		# ein Tritt beiseite während der Drehung (wie _face_sanft, 1588), weg vom Feind, dann ganz zum Ziel
		# Reicht der Tritt während der Drehung nicht (Grak: der breite Rumpf streift den Helden schon im ersten Viertel des Schwenks),
		# tritt er erst ganz beiseite und dreht dann
		# 2179 (wege_15894 SKELETONS nach Mischen mit main: skel3 trat daheim zweimal beiseite, 0,16 und 0,42 m vom Helden weg, „stur“):
		# Untote und Krogg setzen sich nicht ab (Arena.setzt_ab), auch nicht mit dem Tritt; sie drehen gekürzt wie vor 2154
		if k < 1.0 and not flieht and Arena.setzt_ab(String(fighter.monster.get("id", ""))) and not _ebene_bild():
			var erst := false
			var beiseite := _dreh_tritt(r, dw, g0, false, true)
			if beiseite == Vector3.INF:
				erst = true
				beiseite = _dreh_tritt(r, dw, g0, true, true)
			if OS.get_environment("SCHAU_DREH") != "":
				print("DREH %s Bild %d heim gekürzt k %.3f, Tritt beiseite: %s" % [fighter.id, Engine.get_process_frames(), maxf(k, 0.0), "keiner" if beiseite == Vector3.INF else "%.2f m%s" % [beiseite.length(), " erst" if erst else ""]])
			if beiseite != Vector3.INF:
				var t_dreh := absf(rad_to_deg(dw)) / _turn_dps()
				var t_tritt := maxf(0.3, beiseite.length() / WALK_MPS) if erst else 0.0
				home = position + beiseite     # der Platz geht mit, sonst ginge er im nächsten Zug den Tritt zurück
				dreh_ziel = r + dw
				gang = "dreh"
				tween = create_tween()
				# wie _turn: aus dem Lauf in den Stand (wolf_mess_438 FIGHTER 80,1 s: im gestreckten „Rennen“ ragte der Wolf beim Tritt
				# 0,07 m über seinen Umriss in den Nachbarn)
				tween.tween_callback(func():
					if halt:
						_play("Stehen", 0.1)
						halt.an()
					else:
						_play("Gehen", 0.1))
				if erst:
					tween.tween_property(self, "position", position + beiseite, t_tritt).set_trans(Tween.TRANS_SINE)
				else:
					tween.set_parallel(true)
					tween.tween_property(self, "position", position + beiseite, t_dreh * 0.5).set_trans(Tween.TRANS_SINE)
				tween.tween_property(self, "rotation:y", r + dw, t_dreh)
				tween.set_parallel(false)
				tween.tween_callback(func():
					if halt: halt.los(true)
					gang = "")
				tween.tween_callback(_idle)
				return t_tritt + t_dreh
		goal = r + dw * maxf(k, 0.0)
	dreh_ziel = goal
	tween = create_tween()
	var t := _turn(tween, goal, true)
	tween.tween_callback(_idle)
	return t


## 348.12f (Chef 27.10., 18:01, Archiv: „Biss zum Helden nachjustieren wie bei eigenen“): mit Wurzelweg läuft das Tier bis vor das
## Ziel, die Schnauze an dessen Rand, und beißt dort; angesagt (Sprung) springt es aus der Weite des Sprungbisses der Quelle an.
## Danach springt es zurück (Ausweichen zurück) und geht heim. Gibt wie strike() die Zeit bis zum Biss / 0,42 zurück (ms).
const ABWEHR_VOR := 0.1
const BISSKETTE_JE := 2     # 595: jeder zweite unangesagte Biss der Spinne als Bisskette (reihum wie das Ausweichen, 593)
var biss_nr := 0
func _bite(other, leap: bool, weiter := 0.0) -> int:
	# 717 C, 717.1 A (wolf_mess_438: um den Helden war kein Bissplatz frei, Wolf 1 stand dort abgesetzt, Wolf 3 biss durch ihn): wer
	# abgesetzt steht, rückt jetzt in seine Reihe (Zurechtrücken im Zug der Gegner, F8), das Gesicht zum Helden
	# 778 (Build 272, wolf_mess_438 Kleriker Bild 2829, nachgestellt am Rechner): Wolf 2 stand abgesetzt 4,9 m vom Ziel, ausserhalb der
	# alten Grenze 4,5 m, und sperrte mit Wolf 3 jeden Weg des hinteren Wolfs 1 zum Söldner; Wolf 1 lief den besten (0,14 m tief) und
	# ging 0,29 m durch Wolf 2. Jetzt rücken alle Abgesetzten; der Angreifer wartet, bis sie daheim sind, und plant seinen Weg so, als
	# stünden sie schon dort (stand Wolf 2 daheim, war der Weg 0,12 m frei)
	var rueckt: Array = []     # [Figur, Ort, Bahn] der Abgesetzten, die jetzt in ihre Reihe gehen
	var t_warte := 0.0
	if _bleib_717():
		for o in kampfort.figures.values():
			if o != self and o.visible and not o.down and o.fighter.monster != null and not o.unterwegs() \
					and Vector2(o.home.x - o.position.x, o.home.z - o.position.z).length() > 0.12:
				o.platz_neu = true
				var t: float = o.zurueck_in_reihe()
				if o.unterwegs() and o.gang == "heim":     # geht wirklich (wer wartet, zählt, wo er steht)
					rueckt.append([o, o.position, o.bahn])
					t_warte = maxf(t_warte, t)
	for r in rueckt:
		r[0].position = r[0].home
		r[0].bahn = []
	# 1284a A (Chef 16.11., 10:11: „Zur-Seite-Treten in 1072 für alle“): ist kein Bissplatz frei und sichtbar, tritt ein Nachbar des
	# Ziels für den Biss einen halben Schritt zur Seite, wenn das einen freien Platz gibt; geplant wird, als stünde er schon dort
	var seite: Array = _nachbar_zur_seite(other, leap, weiter, t_warte) if kampfort and fighter.monster != null and other.fighter.monster == null else []
	# 642 (wolf_mess_438 seit 1072 Schritt 2, Seed 7, zweiter Kampf, Bild 1142, nachgestellt: Wolf 3 hielt seinen Platz am Gegner, Wolf 1 fand
	# keinen freien Bissplatz und biss 0,31 m in ihm, danach standen beide 120 Bilder ineinander): ist kein Bissplatz frei, macht ein
	# Rudelgefährte, der am Ziel steht, Platz (ein ruhiger Schritt vom Ziel weg, wie beim Tausch nach hinten), wenn das einen freien gibt
	if seite.is_empty() and _bleib_717() and kampfort and fighter.monster != null:
		var pm: Array = _gefaehrte_macht_platz(other, leap, weiter, t_warte)
		if not pm.is_empty():
			var o: Variant = pm[0]
			var h0: Vector3 = o.home
			o.home = pm[1]
			var t2: float = o._walk_home()
			if o.unterwegs():
				rueckt.append([o, o.position, o.bahn])
				o.position = o.home
				o.bahn = []
				t_warte = maxf(t_warte, t2)
			else:     # geht doch nicht (wartet oder bleibt stehen): Platz wie vorher
				if o.tween and o.tween.is_running() and not o._nur_dreh():
					o.tween.kill()
				o.home = h0
	var n_ort := Vector3.INF
	if not seite.is_empty():
		n_ort = seite[0].position
		seite[0].position = seite[1]
	var ms := _bite_plan(other, leap, weiter, t_warte)
	if not seite.is_empty():
		seite[0].position = n_ort
		seite[0].zur_seite(seite[1], self)
	for r in rueckt:
		r[0].position = r[1]
		r[0].bahn = r[2]
	return ms


## 1284a A, 1072 Schritt 2: welcher Nachbar des Ziels [other] (aus dessen Gruppe, steht, kann gehen) wohin einen halben Schritt zur
## Seite treten müsste, damit der Biss einen freien Platz bekommt, an dem man ihn sieht ([Figur, Ort]); leer, wenn der Platz ohnehin
## frei ist oder kein Schritt hilft. Plant nur (_nur_planen), nichts bewegt sich
const ZUR_SEITE_M := 0.5        # ein halber Schritt
const NACHBAR_M := 2.6          # Mitte zu Mitte: so nah steht ein Nachbar des Ziels
var _nur_planen := false
var _plan_frei := false         # der letzte Plan fand einen freien Platz, an dem man den Biss sieht
var ohne_biss := false          # 1589.4: der letzte Plan fand keinen freien Platz, er wartet ohne Biss
func _nachbar_zur_seite(other: Variant, leap: bool, weiter: float, t_warte: float) -> Array:
	var nr := biss_nr
	_nur_planen = true
	_bite_plan(other, leap, weiter, t_warte)
	biss_nr = nr
	var aus: Array = []
	if not _plan_frei:
		for n: Variant in kampfort.figures.values():
			if n == other or n == self or n.fighter == null or n.fighter.monster != null or n.fighter.side != other.fighter.side \
					or not n.visible or n.down or n.dead_at >= 0 or (n.tween and n.tween.is_running()) or n._wechsel_mps(true) <= 0.0:
				continue
			var ab := Vector3(n.position.x - other.position.x, 0.0, n.position.z - other.position.z)
			if ab.length() > NACHBAR_M or ab.length() < 0.05:
				continue
			var blick := Vector3(sin(n.rotation.y), 0.0, cos(n.rotation.y))
			for w: float in [0.0, 35.0, -35.0]:
				var q: Vector3 = n.position + ab.normalized().rotated(Vector3.UP, deg_to_rad(w)) * ZUR_SEITE_M
				if not n._stand_frei(q, null) or not n._im_bild(q, blick):
					continue
				var alt: Vector3 = n.position
				n.position = q
				_bite_plan(other, leap, weiter, t_warte)
				biss_nr = nr
				n.position = alt
				if OS.get_environment("SCHAU_1284") != "":
					print("1284a %s an %s: %s zur Seite %.0f° gäbe Platz %s" % [fighter.id, other.fighter.id, n.fighter.id, w, _plan_frei])
				if _plan_frei:
					aus = [n, q]
					break
			if not aus.is_empty():
				break
	_nur_planen = false
	return aus


## 642: welcher Rudelgefährte (steht, hält seinen Platz, nah am Ziel) wohin einen ruhigen Schritt vom Ziel weg gehen müsste, damit
## der Biss einen freien Platz im Bild bekommt ([Figur, Ort]); leer, wenn der Platz ohnehin frei ist oder kein Schritt hilft
func _gefaehrte_macht_platz(other: Variant, leap: bool, weiter: float, t_warte: float) -> Array:
	var nr := biss_nr
	_nur_planen = true
	_bite_plan(other, leap, weiter, t_warte)
	biss_nr = nr
	var aus: Array = []
	if not _plan_frei:
		for n: Variant in kampfort.figures.values():
			if n == self or n == other or n.fighter == null or n.fighter.monster == null or n.fighter.side != fighter.side \
					or not n.visible or n.down or n.dead_at >= 0 or n.unterwegs() or (n.tween and n.tween.is_running() and not n._nur_dreh()) \
					or not n.weg.has("Gehen"):
				if OS.get_environment("SCHAU_642") != "" and n != self and n != other and n.fighter != null and n.fighter.monster != null:
					print("642 %s nicht: unterwegs %s tween %s dreh %s gang %s" % [n.fighter.id, n.unterwegs(), n.tween != null and n.tween.is_running(), n._nur_dreh(), n.gang])
				continue
			var ab := Vector3(n.position.x - other.position.x, 0.0, n.position.z - other.position.z)
			if OS.get_environment("SCHAU_642") != "":
				print("642 %s Abstand %.2f grenze %.2f" % [n.fighter.id, ab.length(), NACHBAR_M * n._scale()])
			if ab.length() > NACHBAR_M * n._scale() or ab.length() < 0.05:
				continue
			# 1589.4 (DESIGN-GEGNER.md 5): er setzt sich ab wie nach dem Angriff (Arena.absetzen, rückwärts oder schräg rückwärts vom Ziel)
			var n2 := Vector2(n.position.x, n.position.z)
			var kr: Array = n._kreise(null)
			var nr2: float = n.umriss_r()
			var nl2: float = n.weg_laenge()
			var q2 := Arena.absetzen(n2, Vector2(other.position.x, other.position.z), ABSETZEN * n._scale(), String(n.fighter.monster.get("id", "")),
					func(x: Vector2) -> bool: return Arena.strecke_frei(n2, x, nl2, nr2, kr, n.kapsel_am_ziel(x)))
			if q2 == n2:
				continue
			var q := Vector3(q2.x, n.position.y, q2.y)
			var alt: Vector3 = n.position
			var alt_h: Vector3 = n.home
			n.position = q
			n.home = q
			_bite_plan(other, leap, weiter, t_warte)
			biss_nr = nr
			n.position = alt
			n.home = alt_h
			if OS.get_environment("SCHAU_642") != "":
				print("642 %s an %s: %s macht Platz gäbe Platz %s" % [fighter.id, other.fighter.id, n.fighter.id, _plan_frei])
			if _plan_frei:
				aus = [n, q]
				break
	_nur_planen = false
	return aus


const WECHSEL_LANGSAM := 0.5     # langsamer als halbes Schritttempo laufen die Schritte nicht (die Füße rutschten)
## 1284a A: einen halben Schritt nach [nach] gehen (Blick bleibt beim Gegner), stehen, bis [angreifer] seinen Biss getan hat und
## sich löst, dann zurück an den alten Platz
var _seite_von := Vector3.INF
func zur_seite(nach: Vector3, angreifer: Variant) -> void:
	var v := _wechsel_mps(true)
	if v <= 0.0 or down or liegt_lage != "":
		return
	_seite_von = position
	var nm := _gang_ss("Gehen")
	var takt := WECHSEL_LANGSAM     # ruhiger Gehschritt
	var t := position.distance_to(nach) / (v * takt)
	if tween and tween.is_running():
		tween.kill()
	anim.play(nm, 0.15, takt)
	tween = create_tween()
	_lauf_gerade(tween, position, nach, t)
	tween.tween_callback(_idle)
	if OS.get_environment("SCHAU_1284") != "":
		print("1284a %s tritt zur Seite: %s -> %s in %.2f s" % [fighter.id, position, nach, t])
	# zurück, sobald der Angreifer gebissen hat und wieder unterwegs nach Hause ist oder steht (nie länger als 8 s)
	var bis := Time.get_ticks_msec() + 8000
	await get_tree().create_timer(t + 0.2).timeout
	while is_instance_valid(angreifer) and Time.get_ticks_msec() < bis and not down:
		if not angreifer.unterwegs() or angreifer.gang != "anlauf":
			break
		await get_tree().create_timer(0.1).timeout
	if down or _seite_von == Vector3.INF:
		return
	# ein anderer Zug hat ihn inzwischen bewegt (Treffer, Tausch), oder der Angreifer hält seinen Platz am Gegner auf dem alten
	# Platz (1072 Schritt 2): er bleibt, wo er steht
	if (tween and tween.is_running()) or not _stand_frei(_seite_von, null):
		if OS.get_environment("SCHAU_1284") != "":
			print("1284a %s bleibt zur Seite (alter Platz nicht frei)" % fighter.id)
		_seite_von = Vector3.INF
		return
	var zur := _seite_von
	_seite_von = Vector3.INF
	anim.play(nm, 0.15, -takt)
	tween = create_tween()
	_lauf_gerade(tween, position, zur, position.distance_to(zur) / (v * takt))
	tween.tween_callback(func(): _face(); _idle())


func _lauf_gerade(tw: Tween, von: Vector3, nach: Vector3, t: float) -> void:
	tw.tween_method(func(x: float): position = von.lerp(nach, _soft01(x)), 0.0, 1.0, maxf(t, 0.05))


static func _soft01(x: float) -> float:
	return 0.5 - 0.5 * cos(PI * clampf(x, 0.0, 1.0))


func _bite_plan(other, leap: bool, weiter: float, t_warte: float) -> int:
	var bleib717 := _bleib_717()
	var flat := Vector3(other.position.x - position.x, 0.0, other.position.z - position.z)
	if flat.length() < 0.01:
		flat = basis.z
	var dir := flat.normalized()
	var nm := "Sprungbiss" if leap and anim and anim.has_animation("Sprungbiss") and weg.has("Sprungbiss") else "Biss"
	# 595: unangesagt beißt die Spinne reihum einmal oder in einer Kette aus drei Bissen (jeder BISSKETTE_JE-te Biss), Schaden beim
	# tiefsten der drei (bite["Bisskette"][1])
	if nm == "Biss" and bite.has("Bisskette") and anim and anim.has_animation("Bisskette"):
		biss_nr += 1
		if (biss_nr + hash(String(fighter.id))) % BISSKETTE_JE == 0:
			nm = "Bisskette"
	# 438 (Prüfer Film r2: Schnauze 9,4 s und 20,3 s in Schild und Brust; wolf_mess_438: bis 10 cm in Schild und Klinge): der Rand
	# des Ziels zum Wolf hin mit dem, was es trägt, nicht nur der Kreis body_r()
	# 595 (Chef 05.11., 19:2x: „Säureschnecke – Angriff geht etwas daneben am Ziel“; nachgestellt 10.11.: Rand des Kämpfers mit Schild
	# und Klinge 0,90 m, Leib 0,30 m, die Zunge endete vor der Klingenspitze): die Zunge schnellt über Schild und Klinge an den Leib
	var stand: float = other.vorne(-dir, ZUNGE.has(art()), hoehe_oben()) + bite[nm][0] * model.scale.x + weiter     # Ursprung bis Mitte des Ziels beim Biss
	# 438 (wolf_mess_438, Kleriker 9,5 s: Schild 7 cm im Kopf des Wolfs): wer mit dem Schild abwehrt (406), stößt ihn beim Biss
	# vor; vorne() misst die Ruhehaltung, darum bleibt der Wolf um ABWEHR_VOR weiter weg
	if other.has_method("blockt") and other.blockt():
		stand += ABWEHR_VOR
	# wolf_mess_438 (Lauf 47347345086: Kiefer 3,0 cm im Stab des Klerikers): vorne() kennt den Stab nicht, der Wolf bleibt STAB_LUFT weiter weg
	if other.has_method("stab_kapseln") and not other.stab_kapseln().is_empty():
		stand += STAB_LUFT
	if OS.get_environment("SCHAU_MESS") != "":
		print("Biss %s an %s: Rand %.2f (unter dem Kopf %.2f, Kreis %.2f), Abstand %.2f" % [fighter.id, other.fighter.id, other.vorne(-dir), other.vorne(-dir, false, hoehe_oben()), other.body_r(), stand])
	stand -= float(SCHNAUZE_NAEHER.get(art(), 0.0))
	# 709 (Chef 08.11., 21:36: „dass die Angriffe so sind, dass sie den Gegner treffen“; treffen_709: beim Treffer blieb die Schnauze
	# 0,33–0,45 m vor dem Körper, vor dem Schild 0,1–0,3 m): beim Treffer der Stand nach dem Weg von Kopf und Kiefer durch den Biss
	# gegen den Körper des Ziels, BISS_TIEF darin; zuerst gerade, sonst seitlich versetzt bis 60°, wo die Schnauze den Körper erreicht,
	# ohne in den Schild zu fahren, und der eigene Körper frei bleibt. Der Aufschlag ist der Augenblick, in dem sie am nächsten ist
	var biss_t: float = bite[nm][1]
	var biss_von := Vector3.INF
	var haupt := false     # 1284a: der Platz wurde um das Ziel herum gesucht (Treffer, kleines Tier)
	var sauber := false    # 1284a: dabei fand sich ein freier Platz, an dem man den Biss sieht
	# 1284 (Chef 15.11., 12:07, Build 286: „Riesenratte Biss, aber die macht gar keinen Biss … klappt es nur, wenn sie trifft“;
	# biss_1284 mit Kaufratte: daneben biss sie 0,6–0,8 m weiter weg als beim Treffer, Mitte zu Mitte 2,1 gegen 1,3 m, weil dieser
	# Weg nur beim Treffer galt und daneben VERFEHLT_M auf den alten Abstand kam; für die kurze Ratte ein Biss in die Luft): daneben
	# derselbe Weg, die Zähne schnappen BISS_DANEBEN vor Körper oder Schild zu; nur für Tiere unter BISS_KLEIN_M (Ratte, Spinne,
	# Schnecke): Wolf und Grimmzahn bleiben daneben VERFEHLT_M weiter weg (wolf_mess_438 sonst: Wolf bis 0,14 m in Schild und Stab)
	if nm == "Biss" and other.fighter.monster == null and (weiter <= 0.0 or hoehe_oben() < BISS_KLEIN_M):
		var soll: float = -BISS_TIEF if weiter <= 0.0 else BISS_DANEBEN
		var bb: Array = _hieb_bahn(nm, deg_to_rad(bite[nm][2]))
		if not bb.is_empty():
			haupt = true
			var ziel: Array = other.koerper()
			# 2071 (wolf_mess_438 an 8ee50d7f2: Kiefer und Schädel bis 0,07 m in der Klinge des Söldners, dessen Hieb dann ohne
			# Treffer durch den Wolf fuhr): auch die Klinge in der Hand steht dem Biss im Weg, nicht nur der Schild
			var hind: Array = other.schild_kapseln() + other.klingen_kapseln() + other.stab_kapseln()
			other.footprint()     # misst schild_unten (ohne Schild INF)
			# 1589.4 Variante a (Alter Ego 25.11., 20:21 in Vertretung, Chef 17:52; F10): am Schild schräg bis BISS_SCHILD_GRAD heran,
			# der Biss an der Seite; geradewegs nur am Anfang des Wegs, der Schild fährt beim Treffer nicht vor (kein ABWEHR_VOR)
			var unter_schild: bool = other.schild_unten < INF and hoehe_oben() < other.schild_unten
			var am_schild: bool = other.schild_unten < INF and not unter_schild
			var teil := []     # bester freier Platz, an dem die Schnauze nicht ganz hinreicht: [Lücke, Platz, Richtung, Stand, t]
			# 1284 (Chef 15.11., 14:54, Film Rattenbiss: „man sieht nicht, ob sie trifft oder nicht, weil da steht ja genau der Held dann
			# davor … die steht ja neben ihm, als sie zubeißt“; biss_1284: 10 von 11 Bissen lagen die Zähne ganz hinter dem Ziel, die
			# Kamera blickt über die Helden auf die Gegner): wer klein ist, nimmt den ersten Platz, an dem seine Zähne im Bild nicht hinter
			# dem Ziel liegen, notfalls von der Seite (bis 90°); ist keiner frei, der erste wie bisher
			var klein := hoehe_oben() < BISS_KLEIN_M
			# 1589.4 (Chef 18.11., 14:33 Ratte quer): nur Plätze, zu denen der Weg geradewegs heran führt (Arena.bissplatz_winkel);
			# alt bis 60°, für Kleine bis 90° (1284, damit die Zähne im Bild nicht hinter dem Ziel liegen: Bildregel, fällt)
			# F10 (Chef 25.11., 17:02, kein Biss daneben): am Schild vorbei bis 60° um das Ziel (alt 709), solange der Weg geradewegs heran
			# führt (Arena.geradewegs prüft Anfang und Ende des Wegs, unten)
			var winkel := [0.0, 20.0, -20.0, 40.0, -40.0, 60.0, -60.0].filter(func(x: float) -> bool: return Arena.bissplatz_winkel(x, false, true))
			for w: float in winkel:
				var d2 := dir.rotated(Vector3.UP, deg_to_rad(w))
				var pl: Array = hieb_plan(bb, ziel, other.position, d2, soll, BISS_LUFT, hind)
				# 1284 (treffen_709 Ratten: der Biss an Osgar fasste 8 cm tief statt 1 cm, er drehte sich beim Biss zur Ratte, der Körper
				# ging ihr entgegen): wer klein ist, plant auch gegen das zu ihm gedrehte Ziel und steht dann so weit weg wie das verlangt
				if klein and other.schild_unten == INF:
					var pl2: Array = hieb_plan(bb, _koerper_zu(other, other.position - d2), other.position, d2, soll, BISS_LUFT, hind)
					if float(pl2[2]) > 0.0 and float(pl2[0]) > float(pl[0]):
						pl = pl2
				if OS.get_environment("SCHAU_709") != "":
					print("709 Biss %s an %s, %.0f°: Stand %.2f (Schnauze %.2f, Körper %.2f), vorher %.2f" % [fighter.id, other.fighter.id, w, pl[0], pl[2], pl[3], stand])
				if pl[2] <= 0.0:
					continue
				var voll: bool = pl[2] >= pl[3] - 0.02
				# 709 (wolf_mess_438 rot mit 9b5472b15: der versetzte Platz umging die Platzprüfung, Wolf in Wolf, Kopf im Helden):
				# nur ein Platz, der frei ist, frei erreichbar und im Bild; sonst der Biss wie bisher (438 sucht dann den Platz)
				# wer mit dem Schild abwehrt (406), stößt ihn vor (438: ABWEHR_VOR); der Weg misst die Ruhehaltung
				# reicht die Schnauze nicht ganz hin, steht der Schild davor; er fährt bei der Abwehr (Ring) vor, also gleich ABWEHR_VOR
				# Abstand (wolf_mess_438 Kleriker 71,9 s: Schild 9 cm im Wolf)
				# 709 (treffen_709 Ratten: 8 cm vor dem Helden): wer unter dem Schild bleibt, dem stößt er nicht entgegen
				var st2: float = float(pl[0]) + (ABWEHR_VOR if not unter_schild and not am_schild and (not voll or other.has_method("blockt") and other.blockt()) else 0.0)
				# biss_1284 (Lauf 47347345086: daneben fuhr der Kämpfer mit der Parade bis 11 cm in die Zähne der Ratte): daneben pariert, wer
				# einen Schild trägt, auch unter dem Schild; sein Körper geht dabei vor, also ABWEHR_VOR weiter weg
				if weiter > 0.0 and unter_schild and other.has_method("blockt") and other.blockt():
					st2 += ABWEHR_VOR
				var s2 := Vector3(other.position.x, position.y, other.position.z) - d2 * st2
				if not Arena.geradewegs(Vector2(position.x, position.z), Vector2(s2.x, s2.z), Vector2(other.position.x, other.position.z), 0.15, am_schild):
					continue     # 1589.4: nur ein Platz, zu dem der Weg geradewegs heran führt
				var l2 := _platz_luft(s2, d2, other)
				var w2 := _weg_luft(position, s2, other) if s2.distance_to(position) > 0.15 else INF
				# 709 (wolf_mess_438 Kämpfer: um 40° versetzt lag der Umriss des Wolfs bis 0,24 m im Helden, während die Schnauze
				# traf): auch der eigene Umriss in Bisshaltung (Schnauze zum Ziel gedreht) bleibt vor dem Ziel, wie der Test misst
				# und beim Drehen zum Heimweg (wolf_mess_438: der lange Rumpf schwenkte 0,17 m durch den Helden): Bisshaltung, halb und
				# ganz zum Heim gedreht; die Haltung im Biss reicht weiter als der Umriss in Ruhe (BISS_UMRISS als Luft)
				var y0 := atan2(d2.x, d2.z) + deg_to_rad(bite[nm][2])
				var hv := home - s2
				var y1 := y0 + wrapf(atan2(hv.x, hv.z) + PI - y0, -PI, PI) if _bleib_717() or weg.has("Zurück") else atan2(hv.x, hv.z)
				# 709 (treffen_709 Ratten: an jedem Bissplatz lag der Umriss 0,16–0,34 m im Helden, die Schnauze blieb 0,6–0,8 m vor ihm):
				# Kopf und Kiefer gehören beim Biss ans Ziel, hieb_plan prüft sie räumlich gegen Körper und Schild; gegen das Ziel zählt in
				# Bisshaltung nur der Rumpf hinter dem Kopf (bei der Ratte liegt der Kopf am Boden im Umriss, beim Wolf darüber)
				# (nur wer unter dem Schild bleibt: Ratte, Spinne, Schnecke; Wolf und Grimmzahn reichen höher, ihr Kopf zählt mit, 709a)
				# 1284 (biss_1284, Osgar mit Stab, ohne Schild: an jedem Platz lag der Kopf der Ratte im Umriss, kein Platz galt, sie biss
				# 1,35 m vom Ziel und blieb 0,39 m davor): wer klein ist, dessen Kopf liegt auch ohne Schild unter dem Körper des Ziels
				var rumpf := _rumpf_ohne_kopf() if unter_schild or (klein and other.schild_unten == INF) else footprint()
				# auch beim Drehen zum Heimweg: der Kopf löst sich dabei vom Ziel
				var r2 := minf(_rumpf_luft(s2, y0, other), _rumpf_luft(s2, y0, null, other, rumpf))
				# 1284a (biss_1284 Seed 7, Held mit Schild: von der Seite, -75°, lag der Rumpf erst halb zum Heim gedreht 0,04 m am Helden, der Heimweg
				# 0,12 m in ihm; vorn verdeckt der Held die Zähne, rechts steht der Schild davor oder der Platz liegt aus dem Bild): gedreht wird
				# erst nach dem Absetzen (Ausweichen zurück oder Schritte rückwärts, 863, 717 C); ist der Weg dorthin frei, zählen Drehung und
				# Heimweg von dort
				var dreh_bei := s2
				var ab2: Vector3 = s2 - d2 * ABSETZEN * _scale()
				if (bleib717 or weg.has("Ausweichen zurück") or weg.has("Gehen")) and _seg_gap(s2, ab2, other) >= 0.0 \
						and _rumpf_luft(ab2, y0, null, other) >= r2:
					dreh_bei = ab2
				for yw: float in [lerp_angle(y0, y1, 0.5), y1]:
					r2 = minf(r2, minf(_rumpf_luft(dreh_bei, yw, other), _rumpf_luft(dreh_bei, yw, null, other, rumpf if dreh_bei == s2 else AABB())))
				# der Heimweg geht am Ziel vorbei (_walk_home lässt das Ziel aus): auch er bleibt vor dessen Umriss
				var h2 := INF
				var fb := footprint()
				for i in range(1, 9):
					h2 = minf(h2, other.clearance(dreh_bei.lerp(home, i / 8.0)) - (fb.end.x - fb.position.x) * 0.5)
				if OS.get_environment("SCHAU_709") != "":
					print("709 Bissplatz %s, %.0f°: Luft %.2f Weg %.2f Umriss %.2f Heim %.2f im Bild %s" % [fighter.id, w, l2, w2, r2, h2, _im_bild(s2, d2)])
				# wer mit Schild kämpft, hält ihn bei der Abwehr vor sich (footprint), um ABWEHR_VOR weiter (wolf_mess_438 Kämpfer: 0,11 m)
				var r_soll: float = BISS_UMRISS + (ABWEHR_VOR if other.kauf and other._ss() and not unter_schild and not am_schild else 0.0)
				# und der Held dreht sich getroffen oder abwehrend zum Wolf (_face_sanft), den Schild mit (footprint): sein Umriss auch so
				if other.kauf and other._ss() and not am_schild:     # Variante a: von der Seite (treffen_709, wolf_mess_438 25.11.)
					var fb2 := rumpf
					var tr2 := Transform3D(Basis(Vector3.UP, y0), s2)
					var zum: Vector3 = s2 - other.position
					for i in 7:
						for j in 3:
							var q := tr2 * Vector3(lerpf(fb2.position.x, fb2.end.x, j / 2.0), 0.0, lerpf(fb2.position.z, fb2.end.z, i / 6.0))
							r2 = minf(r2, other.clearance(q, Vector3.INF, atan2(zum.x, zum.z), hoehe_oben()))
				if OS.get_environment("SCHAU_709") != "" and voll:
					print("709 Platz %s %.0f°: luft %.2f weg %.2f rumpf %.2f/%.2f heim %.2f arena %s" % [fighter.id, w, l2, w2, r2, r_soll, h2, _arena_biss(s2, d2, other)])
				if l2 < PLATZ_LUFT or w2 < WEG_LUFT or r2 < r_soll or h2 < -BISS_UMRISS or not _arena_biss(s2, d2, other):
					continue
				var bt := float(pl[1]) / maxf(float(tempo.get(nm, 1.0)), 0.1) + HIEB_VERZUG
				if not voll:     # die Schnauze bliebe pl[0] − pl[2] davor (Schild oder eigener Körper im Weg); näher als bisher
					if absf(w) <= 60.0 and st2 - float(pl[2]) < (teil[0] if not teil.is_empty() else stand - float(pl[2])):
						teil = [st2 - float(pl[2]), s2, d2, st2, bt]
					continue
				biss_von = s2
				dir = d2
				stand = st2
				biss_t = bt
				if OS.get_environment("SCHAU_1284") != "":
					print("1284 gewählt %s an %s: %.0f°, Platz %s" % [fighter.id, other.fighter.id, w, s2])
				sauber = true
				break
			if biss_von == Vector3.INF and not teil.is_empty():
				biss_von = teil[1]
				dir = teil[2]
				stand = teil[3]
				biss_t = teil[4]
	var jump := _weg_len(nm) if nm == "Sprungbiss" else 0.0
	var k := 1.0
	var gap := flat.length() - stand
	if jump > 0.0 and gap < jump:     # zu nah für den ganzen Satz: kürzer springen
		k = maxf(gap, 0.2 * jump) / jump
		jump *= k
	var start := position + dir * maxf(0.0, gap - jump)
	if biss_von != Vector3.INF:     # 709: seitlich versetzt um das Ziel herum, nicht vom eigenen Ort aus gedreht
		start = biss_von
		flat = Vector3(other.position.x - start.x, 0.0, other.position.z - start.z)
	# 438 (Prüfer Film 08:18: Wölfe laufen durcheinander; wolf_mess_438: Wolf 3 lief zum Biss an Bertram bis 0,15 m in Wolf 2, der
	# daneben kauerte): der Platz vor dem Ziel wird nur genommen, wenn dort kein anderer steht oder hinläuft; sonst derselbe Abstand
	# zum Ziel, um das Ziel herum gedreht (bis 60°), der freieste
	# 438 (Prüfer Film r2: Wolf 3 sprang 19,4 s durch Bertrams Kopf zu Ansgar): auch die Bahn des Sprungs muss frei sein, nicht nur
	# der Absprung; geht das in keiner Richtung, beißt er ohne Sprung
	var luft := minf(_platz_luft(start, dir, other), _seg_gap(start, start + dir * jump, other) if jump > 0.0 else INF)
	# 438 (wolf_mess_438, Kleriker 43 s: Wolf 1 lief zum freien Bissplatz vor Bertram, aber der einzige Weg dorthin führte 0,45 m
	# durch Wolf 3, der davor kauerte): der Platz zählt nur so frei wie der Weg dorthin
	var weg0 := _weg_luft(position, start, other) if start.distance_to(position) > 0.15 else INF
	if OS.get_environment("SCHAU_MESS") != "":
		print("Bissplatz %s an %s: start %s Luft %.2f Weg %.2f Arena %s %s" % [fighter.id, other.fighter.id, start, luft, weg0, _arena_biss(start, dir, other), _wer_sperrt(start, dir, other)])
	var ar0 := _arena_biss(start, dir, other)     # 1589.4: Weg und Bisshaltung frei nach den Kapseln der Arena
	var frei_ende := luft >= PLATZ_LUFT and weg0 >= WEG_LUFT and ar0     # 1284a
	if luft < PLATZ_LUFT or weg0 < WEG_LUFT or not ar0:
		var tg := Vector3(other.position.x, position.y, other.position.z)
		var r0 := Vector2(tg.x - start.x, tg.z - start.z).length()
		var best := [minf(luft, weg0) - (0.0 if ar0 else 1.0), dir, start, luft]
		var r_satz := r0 - stand     # was über den Bissabstand hinaus zum Satz gehört
		for w in [15.0, -15.0, 30.0, -30.0, 45.0, -45.0, 60.0, -60.0].filter(func(x: float) -> bool: return Arena.bissplatz_winkel(x)):
			var d2 := dir.rotated(Vector3.UP, deg_to_rad(w))
			# 438 (wolf_mess_438, Kleriker 43,8 s: um das Ziel herum gedreht stand der Wolf 0,31 m im Helden und 4 cm im Schild):
			# der Rand des Ziels gilt in der neuen Richtung (auf der Schildseite weiter vorn), nicht der alte Abstand
			var st2: float = stand + other.vorne(-d2, ZUNGE.has(art()), hoehe_oben()) - other.vorne(-dir, ZUNGE.has(art()), hoehe_oben())
			var s2 := tg - d2 * (st2 + r_satz)
			if not Arena.geradewegs(Vector2(position.x, position.z), Vector2(s2.x, s2.z), Vector2(tg.x, tg.z)):
				continue     # 1589.4: geradewegs heran
			var l2 := minf(_platz_luft(s2, d2, other), _seg_gap(s2, s2 + d2 * jump, other) if jump > 0.0 else INF)
			var w2 := _weg_luft(position, s2, other) if s2.distance_to(position) > 0.15 else INF
			# 438 (wolf_mess_438, Kleriker 66 s: Wolf 1 lief zu einem Bissplatz am rechten Rand, 20 px aus dem Bild): ein Platz
			# aus dem Bild nur, wenn keiner im Bild frei ist
			var drin := _arena_biss(s2, d2, other)     # 1589.4: Regeln in der Arena (Kapseln), nie im Bild
			var wert2 := minf(l2, w2) - (0.0 if drin else 1.0)
			if wert2 > best[0]:
				best = [wert2, d2, s2, l2]
			if l2 >= PLATZ_LUFT and w2 >= WEG_LUFT and drin:
				frei_ende = true
				break
		dir = best[1]
		start = best[2]
		if best[3] < PLATZ_LUFT and jump > 0.0:
			# kurzer Satz aus der Nähe: er läuft (mit Umweg) bis knapp vor das Ziel und springt erst dort
			var kurz := minf(jump, 0.2 * _weg_len(nm))
			k = kurz / _weg_len(nm)
			var rb := Vector2(tg.x - start.x, tg.z - start.z).length()     # 438: Abstand des gewählten Platzes
			start = tg - dir * (rb - jump + kurz)
			jump = kurz
		flat = dir * flat.length()
	# 1589.4 (F1; Sokrates 25.11., 16:57 zu Ü22, Chef 16:54 „dass der Wolf jetzt wieder in die Luft beißt“): kein freier Platz nach
	# den Kapseln der Arena: er wartet ohne Biss, wo er steht (kein Lauf durch einen anderen, kein Biss ohne Reichweite)
	ohne_biss = not frei_ende and not sauber and not _arena_biss(start, dir, other)
	if ohne_biss:
		start = position
		jump = 0.0
	_plan_frei = sauber if haupt else frei_ende
	if _nur_planen:     # 1284a: nur die Frage, ob ein freier Platz da ist (_nachbar_zur_seite)
		return 0
	angriff_von = start
	if OS.get_environment("SCHAU_1284") != "":
		print("1284 Start %s an %s: %s" % [fighter.id, other.fighter.id, start])
	var r_alt := rotation.y
	_face(flat)
	rotation.y += deg_to_rad(bite[nm][2])     # die Schnauze, nicht die Körperachse zum Ziel
	var schnauze := rotation.y
	rotation.y = r_alt     # 438: erst mit Tritten zum Ziel drehen (vorher in einem Bild, gemessen bis 81°)
	if OS.get_environment("SCHAU_MESS") != "":
		print("1589.4 Biss %s an %s: von %s nach %s Sprung %.2f frei %s Arena %s %s" % [fighter.id, other.fighter.id, position, start, jump, frei_ende, _arena_biss(start, dir, other), _wer_sperrt(start, dir, other)])
	t_warte = maxf(t_warte, _gasse(position, start, other, [kapsel_bei(Vector2(start.x, start.z), atan2(dir.x, dir.z)), kapsel_am_ziel(Vector2(start.x, start.z))]))     # 1589.4: ein Eigener im Weg geht beiseite
	if tween and tween.is_running():
		tween.kill()
	_vor_aktiv = false
	_vor_halt_lock = false
	_vor_zur_aktiv = false
	_speer_akt_off = Vector3.ZERO
	tween = create_tween()
	if t_warte > 0.0:     # 778: erst wenn die Abgesetzten in ihrer Reihe stehen
		tween.tween_interval(t_warte)
	var t_run := 0.0
	anlauf_ms = 0
	gang = "anlauf"
	var run := start.distance_to(position)
	bahn = [start, home]
	if run > 0.15:
		# 1589.4 (DESIGN-GEGNER.md 5, F1; Chef 18.11., 14:33 Ratte quer): geradewegs heran, kein Umweg, keine Kurve (alt: _detour 399.2,
		# Kurve 682): auf der Stelle zum Weg drehen, gerade laufen (weiter als RUN_FROM rennen), am Platz zum Biss drehen
		var gn := _gangart(run)
		var auf := start - position
		var y_weg := atan2(auf.x, auf.z)
		# 2199 (drehschritt_2199: die Ratte drehte vor dem Anlauf 4,7° in einem Bild): ein Rest unter DREH_RUHE dreht im ersten Stück
		# des Laufs mit, nicht im Stand
		var dw0 := angle_difference(rotation.y, y_weg)
		var mit_lauf := halt != null and absf(rad_to_deg(dw0)) < DREH_RUHE
		t_run = _turn(tween, y_weg, false) if not mit_lauf else 0.0
		tween.tween_callback(func(): _play(gn, 0.1))
		var t_l := _lauf(tween, position, start, gn)
		if mit_lauf:
			tween.parallel().tween_property(self, "rotation:y", rotation.y + dw0, minf(t_l * 0.4, 0.25)).set_delay(minf(t_l * 0.2, 0.1))
		t_run += t_l
		var dz := wrapf(schnauze - y_weg, -PI, PI)
		# 2199 (drehschritt_2199: Wolf, Ratte, Keiler drehten am Platz in „Rennen“ 8° je Bild ohne Tritte): am Platz steht es und tritt
		# mit dem Pfotenhalt herum wie _turn; ohne Pfotenhalt wie bisher
		var t_z := absf(rad_to_deg(dz)) / _turn_dps()
		if halt and absf(rad_to_deg(dz)) < DREH_RUHE:
			# 2199 (drehschritt_2199: die Ratte drehte am Platz 7° in einem Bild vor dem Biss): ein kleiner Rest dreht im letzten Stück
			# des Laufs mit, nicht im Stand
			tween.parallel().tween_property(self, "rotation:y", y_weg + dz, minf(t_l * 0.6, 0.3)).set_delay(t_l * 0.2)
		else:
			if halt and absf(rad_to_deg(dz)) >= TURN_KLEIN:
				tween.tween_callback(func(): _play("Stehen", 0.1); halt.an())
			tween.tween_property(self, "rotation:y", y_weg + dz, t_z)
			if halt and absf(rad_to_deg(dz)) >= TURN_KLEIN:
				tween.tween_callback(func(): halt.los(true))
			t_run += t_z
	else:
		t_run = _turn(tween, schnauze, true)
	t_run += t_warte
	var bl: float = anim.get_animation(nm).length if anim and anim.has_animation(nm) else 0.8
	var b := Basis(Vector3.UP, atan2(dir.x, dir.z))
	var nm_spiel: String = nm if not ohne_biss else ("Knurren" if anim.has_animation("Knurren") else "Stehen")
	tween.tween_callback(func(): _play(nm_spiel, 0.08))
	if nm == "Sprungbiss" and not ohne_biss:
		tween.tween_method(func(x: float): position = _weg_at(start, b, nm, x, k), 0.0, bl, bl)
	else:
		# 1453 (wolf_mess_438 Seed 7, CLERIC 18,5 s, am Rechner mit Kaufwolf: am Ort des Bisses stand der Kopf noch, als der Held aus
		# „Treffer“ in den Stand zurückkam, sein Unterarm 0,035 m im Kopf des Wolfs): das Lösen (rückwärts absetzen) beginnt in den
		# letzten BISS_LOESEN_S der Bissbewegung, nie vor dem Biss selbst
		tween.tween_interval(maxf(bl - BISS_LOESEN_S, minf(bl, biss_t + 0.1)))
	var t_back := 0.0
	var ende := start + dir * jump
	var id := String(fighter.monster.get("id", "")) if fighter.monster != null else ""
	# 1589.4 (DESIGN-GEGNER.md 5): nach dem Biss bis zwei Schritte (ABSETZEN, F2) rückwärts oder schräg rückwärts (Arena.absetzen) vom
	# Ziel weg, das Gesicht zum Ziel; Untote und Krogg setzen sich nicht ab. 863: der Rücksprung der Quelle (Ratte: dodgeBackwards)
	# nur, wenn sein Weg frei ist, sonst rückwärts im Gang
	if Arena.setzt_ab(id) and weg.has("Ausweichen zurück") and anim.has_animation("Ausweichen zurück") and _satz_frei(ende, b, "Ausweichen zurück", other):
		var hb: float = anim.get_animation("Ausweichen zurück").length
		tween.tween_callback(func(): _play("Ausweichen zurück", 0.1))
		tween.tween_method(func(x: float): position = _weg_at(ende, b, "Ausweichen zurück", x), 0.0, hb, hb)
		t_back = hb
		ende = _weg_at(ende, b, "Ausweichen zurück", hb)
	elif weg.has("Gehen") and Arena.setzt_ab(id):
		var von2 := Vector2(ende.x, ende.z)
		var kreise := _kreise(other)
		var r := umriss_r()
		var ab2 := Arena.absetzen(von2, Vector2(other.position.x, other.position.z), ABSETZEN * _scale(), id,
				func(q: Vector2) -> bool: return Arena.strecke_frei(von2, q, weg_laenge(), r, kreise, kapsel_am_ziel(q)))
		if ab2 != von2:
			var ab0 := ende
			ende = Vector3(ab2.x, ende.y, ab2.y)
			tween.tween_callback(func(): anim.play("Gehen", 0.1, -float(tempo.get("Gehen", 1.0)) * ABSETZ_TEMPO_717))
			t_back = _lauf(tween, ab0, ende, "Gehen", ABSETZ_TEMPO_717)
	# 717 C (Chef 09.11., 08:58; F7): dort stehen; zurück in die Reihe erst mit dem eigenen Zug (kampfort.gd _play_say, zurueck_in_reihe)
	if bleib717:
		bahn = bahn.slice(0, bahn.size() - 1) + [ende] if not bahn.is_empty() else [start, ende]     # statt heim: der Platz des Absetzens
		tween.tween_callback(func():
			gang = ""
			bahn = []
			if platz_neu and weg.has("Gehen") and not _platz_besetzt():
				platz_neu = false
				_walk_home(other)
			else:
				_turn_home())
		busy_ms = int((t_run + bl + t_back + 0.3) * 1000.0)
		anlauf_ms = int(t_run * 1000.0)
		return int((t_run + biss_t) * 1000.0 / 0.42)
	tween.tween_callback(func(): gang = "heim"; _walk_home(other))
	var heim := Vector2(home.x - ende.x, home.z - ende.z).length()
	var t_heim := 0.0 if heim < 0.12 else heim / _mps(_gangart(heim)) + RAMPE_S + 2.0 * 180.0 / _turn_dps()
	busy_ms = int((t_run + bl + t_back + t_heim) * 1000.0)
	anlauf_ms = int(t_run * 1000.0)
	return int((t_run + biss_t) * 1000.0 / 0.42)


## 438: so viel Luft (m) hätte der Rumpf, stünde das Tier an [p] mit Blick [d], zu allen außer [skip] (auch auf deren Bahn)
const PLATZ_LUFT := 0.1
## 438: Luft auf dem Weg von [von] nach [nach], mit dem Umweg, den _detour() wählt
const WEG_LUFT := 0.05
func _weg_luft(von: Vector3, nach: Vector3, skip) -> float:
	return _seg_gap(von, nach, skip)     # 1589.4: gerade Strecke, kein Umweg


func _platz_luft(p: Vector3, d: Vector3, skip) -> float:
	var box := footprint()
	return _seg_gap(p + d * box.position.z, p + d * box.end.z, skip, false)


## 438: Luft des Rumpfs an [p] mit Drehung [yaw] zu allen anderen
## (Raster über den eigenen Umriss gegen die Umrisse der anderen, wie tests/wolf_mess_438.gd misst)
func _rumpf_luft(p: Vector3, yaw: float, skip = null, nur = null, box := AABB()) -> float:
	if box.size == Vector3.ZERO:
		box = footprint()
	var hoch := hoehe_oben()
	var tr := Transform3D(Basis(Vector3.UP, yaw), p)
	var pts: Array = []
	for i in 7:
		for j in 3:
			pts.append(tr * Vector3(lerpf(box.position.x, box.end.x, j / 2.0), 0.0, lerpf(box.position.z, box.end.z, i / 6.0)))
	var g := INF
	for o: Variant in kampfort.figures.values():
		if o == self or o == skip or not o.visible or o.down or nur != null and o != nur:
			continue
		var orte: Array = [Vector3.INF]
		if o.unterwegs():
			orte.append_array(o.bahn_punkte())
		for at in orte:
			for q in pts:
				g = minf(g, o.clearance(q, at, NAN, hoch))
		if not is_nan(o.dreh_ziel) and o.tween and o.tween.is_running():
			for q in pts:
				g = minf(g, o.clearance(q, Vector3.INF, o.dreh_ziel, hoch))
	return g


## 562: Luft des Rumpfs, geht das Tier in seiner jetzigen Drehung (rückwärts) von [von] über [via] (== von: gerade) nach [nach];
## Raster wie _rumpf_luft alle 0,25 m; wer mit ihm den Platz tauscht (sein Ziel ist mein Start), zählt wie in _seg_gap nur, wo er steht
func _rueck_luft(von: Vector3, via: Vector3, nach: Vector3, skip = null) -> float:
	var box := footprint()
	var b := Basis(Vector3.UP, rotation.y) * Basis.from_scale(scale)     # wie wolf_mess_438: global_transform mit Maßstab
	var raster: Array = []
	for i in 7:
		for j in 3:
			raster.append(b * Vector3(lerpf(box.position.x, box.end.x, j / 2.0), 0.0, lerpf(box.position.z, box.end.z, i / 6.0)))
	var orte: Array = []
	var stuecke: Array = [[von, nach]] if via == von else [[von, via], [via, nach]]
	for s in stuecke:
		var n := maxi(1, int(ceilf(Vector2(s[1].x - s[0].x, s[1].z - s[0].z).length() / 0.25)))
		for i in range(1, n + 1):
			orte.append((s[0] as Vector3).lerp(s[1], float(i) / n))
	var g := INF
	for o: Variant in kampfort.figures.values():
		if o == self or o == skip or not o.visible or o.down:
			continue
		var bei: Array = [Vector3.INF]
		if o.unterwegs() and (Vector2(o.home.x - von.x, o.home.z - von.z).length() > 1.0 or o.gang != "heim"):     # 717 C wie _seg_gap
			bei.append_array(o.bahn_punkte())
		for p in orte:
			for q in raster:
				for at in bei:
					g = minf(g, o.clearance(p + q, at))
	return g





## 438: Luft des Rumpfs, wenn er von [von] um [dw] auf der Stelle dreht
func _dreh_luft_bogen(von: float, dw: float) -> float:
	var n := maxi(1, int(ceilf(absf(rad_to_deg(dw)) / 15.0)))
	var g := INF
	for i in range(1, n + 1):
		g = minf(g, _rumpf_luft(position, von + dw * i / n))
	return g


## Hängt an [tw] eine Drehung von [von] auf [nach] an, im Tempo TURN_DPS, mit [nm] (kleine Winkel sofort); gibt Dauer und Ziel zurück
func _dreh(tw: Tween, von: float, nach: float, nm: String) -> Array:
	var dw := wrapf(nach - von, -PI, PI)
	if absf(rad_to_deg(dw)) < TURN_STILL:
		tw.tween_callback(func(): rotation.y = von + dw)
		return [0.0, von + dw]
	var t := absf(rad_to_deg(dw)) / TURN_DPS
	tw.tween_callback(func():
		rotation.y = von
		if nm != "":
			_play(nm, 0.1))
	tw.tween_property(self, "rotation:y", von + dw, t)
	return [t, von + dw]


## 348.12 nachbessern (Chef 28.10., 15:23, Archiv: „warum läuft der dann nicht mit einer Animation, sondern wird wieder über den Platz
## geschoben? … Der Axthieb trifft auch nicht“): ein Zweibeiner mit Wurzelweg (Grak) geht mit den Schritten der Quelle (weiter als
## RUN_FROM: rennt) bis vor das Ziel, so weit und so gedreht, dass die Schneide beim Aufschlag (info „hieb“) AXT_IM_RAND im Rand
## des Ziels liegt, und schlägt dort; dann zurück, das Gesicht zum Ziel (Zurück, sonst Gehen rückwärts), daheim zur Blickrichtung.
## Gibt wie strike() die Zeit bis zum Aufschlag / 0,42 zurück (ms).
func _hieb(other, weiter := 0.0, nm := "Hieb") -> int:
	# 2024: der Prankenhieb schlägt mit der Pranke (eigene Bewegung, Maße aus „pranke“), der Morgenstern bleibt in der Faust
	var h: Array = pranke if nm == "Prankenhieb" else hieb
	var flat := Vector3(other.position.x - position.x, 0.0, other.position.z - position.z)
	if flat.length() < 0.01:
		flat = basis.z
	var dir := flat.normalized()
	var stand: float = other.body_r() - AXT_IM_RAND + float(h[0]) * model.scale.x     # Ursprung bis Mitte des Ziels beim Aufschlag
	# 709 (Chef 08.11., 21:36: „dass die Angriffe so sind, dass sie den Gegner treffen“): wie beim Helden der Stand nach dem Weg der
	# Waffe durch den Hieb gegen den Körper des Ziels (HIEB_TIEF darin, daneben [weiter] davor), Aufschlag im nächsten Punkt; der
	# eigene Körper bleibt HIEB_KOERPER_LUFT vor Körper und Schild. Ohne gemessenen Weg wie bisher (info „hieb“)
	var auf: float = float(h[1]) / maxf(float(tempo.get(nm, 1.0)), 0.1) + HIEB_VERZUG if nm == "Prankenhieb" else float(h[1])
	# B302-Ü31 (aufschlag_2024 an Mischstand mit main: Reaktion −0,03 s): das Bild zeigt die Pranke am Ziel erst im ersten Bild, dessen
	# Stelle in der Bewegung den Aufschlag erreicht; bei 30 Bildern/s lag Stelle 0,40 s vor dem Aufschlag 0,417 s (Pranke 0,58 m statt
	# 0,43 m am Ziel), der Held zuckte ein Bild zu früh. Darum die Zeit bis zum Aufschlag auf ganze Bilder aufgerundet
	if nm == "Prankenhieb":
		var dt := maxf(get_process_delta_time(), 1.0 / 120.0)
		auf = ceilf((auf - HIEB_VERZUG) / dt - 0.01) * dt + HIEB_VERZUG
	# nur mit Waffe in der Hand (_hold); Krogg trägt sie im Modell, dann wäre der Kopf die Waffe (_hieb_bahn beim Tier)
	var bb: Array = _hieb_bahn("Hieb", deg_to_rad(float(hieb[2]))) if nm == "Hieb" and traegt().any(func(g): return g[2] != "" and not String(g[2]).to_lower().contains("shield")) else []
	if not bb.is_empty():
		var pl: Array = hieb_plan(bb, other.koerper(), other.position, dir, weiter if weiter > 0.0 else -HIEB_TIEF, HIEB_KOERPER_LUFT, other.schild_kapseln())
		if OS.get_environment("SCHAU_709") != "":
			print("709 Hieb %s an %s: Stand %.2f (Waffe %.2f, Körper %.2f), vorher %.2f" % [fighter.id, other.fighter.id, pl[0], pl[2], pl[3], stand])
		if pl[2] > 0.0:
			stand = pl[0]
			auf = float(pl[1]) / maxf(float(tempo.get("Hieb", 1.0)), 0.1) + HIEB_VERZUG
	var start := position + dir * (flat.length() - stand)
	# 1589.4 (F1; Chef 25.11., 09:55): steht vor dem Ziel schon ein anderer (Kapseln der Arena), ein Platz um das Ziel herum, so weit
	# geradewegs heran (Arena.bissplatz_winkel, geradewegs); sonst der Platz vor dem Ziel (der Vordere macht Platz, _gasse)
	if not _arena_biss(start, dir, other):
		var tg := Vector3(other.position.x, position.y, other.position.z)
		for w in [15.0, -15.0, 30.0, -30.0, 45.0, -45.0]:
			var d2 := dir.rotated(Vector3.UP, deg_to_rad(w))
			var s2 := tg - d2 * stand
			if Arena.bissplatz_winkel(w) and Arena.geradewegs(Vector2(position.x, position.z), Vector2(s2.x, s2.z), Vector2(tg.x, tg.z)) \
					and _arena_biss(s2, d2, other):
				start = s2
				dir = d2
				break
	var schlag := atan2(dir.x, dir.z) + deg_to_rad(float(h[2]))
	angriff_von = start     # die Schneide, nicht die Körperachse zum Ziel
	var t_gasse := _gasse(position, start, other) if start.distance_to(position) > 0.12 else 0.0     # 1589.4: ein Eigener im Weg geht beiseite
	if tween and tween.is_running():
		tween.kill()
	_vor_aktiv = false
	_vor_halt_lock = false
	_vor_zur_aktiv = false
	_speer_akt_off = Vector3.ZERO
	tween = create_tween()
	if t_gasse > 0.0:
		tween.tween_interval(t_gasse)
	gang = "anlauf"
	var yaw := rotation.y
	var t_run := 0.0
	var run := start.distance_to(position)
	if run > 0.12 and flat.length() > stand:
		# 399.2: um die anderen herum wie die Heldin
		var via := position     # 1589.4: gerade Strecke, kein Umweg
		var pts := [start] if via == position else [via, start]
		var way := run if via == position else position.distance_to(via) + via.distance_to(start)
		var gn := _gangart(way)
		var von := position
		for q in pts:
			var a: Vector3 = q - von
			var d: Array = _dreh(tween, yaw, atan2(a.x, a.z), "Gehen")
			yaw = d[1]
			t_run += d[0]
			var t: float = von.distance_to(q) / _mps(gn)
			tween.tween_callback(func(): _play(gn, 0.12))
			tween.tween_property(self, "position", q, t)
			t_run += t
			von = q
	elif run > 0.12:     # zu nah: rückwärts bis auf Reichweite, das Gesicht zum Ziel
		var d: Array = _dreh(tween, yaw, atan2(dir.x, dir.z), "Gehen")
		yaw = d[1]
		var t: float = run / _mps("Gehen")
		tween.tween_callback(func(): anim.play("Gehen", 0.1, -1.0))
		tween.tween_property(self, "position", start, t)
		t_run = d[0] + t
	var d2: Array = _dreh(tween, yaw, schlag, "Stehen")
	t_run += d2[0]
	var bl: float = anim.get_animation(nm).length if anim and anim.has_animation(nm) else 0.9
	# 1000: aus der gehaltenen Lage beginnt der Hieb an der Stelle, die sie zeigt (die Axt ist schon oben), ohne zweites Ausholen
	var oben := ausgeholt() and nm == "Hieb"
	var t0: float = ausholer.stelle() if oben else 0.0
	if oben:
		ausholer.fest = true
		auf = maxf(0.0, auf - t0 / maxf(float(tempo.get("Hieb", 1.0)), 0.1))
		bl -= t0
	tween.tween_callback(func():
		gang = "hieb"
		if oben and ausholer != null and ausholer.an:
			_play("Hieb", 0.0)
			anim.seek(t0, true)
			ausholer.aus_sofort()
			schlag_kommt = false
		else:
			_play(nm, 0.08))
	tween.tween_interval(bl)
	# zurück, das Gesicht zum Ziel, um die anderen herum
	var back := [home]
	var weit := start.distance_to(home)
	# 717 C (F7): nur ein bis zwei Schritte zurück, dort stehen; in die Reihe mit dem eigenen Zug. 1589.4 (DESIGN-GEGNER.md 5): rückwärts
	# oder schräg rückwärts vom Ziel weg (Arena.absetzen, nicht zum Platz hin); Untote und Krogg bleiben stehen
	if _bleib_717():
		var s2 := Vector2(start.x, start.z)
		var kreise := _kreise(other)
		var r := umriss_r()
		var ab2 := Arena.absetzen(s2, Vector2(other.position.x, other.position.z), ABSETZEN * _scale(), String(fighter.monster.get("id", "")),
				func(q: Vector2) -> bool: return Arena.strecke_frei(s2, q, weg_laenge(), r, kreise, kapsel_am_ziel(q)))
		var ab := Vector3(ab2.x, start.y, ab2.y)
		back = [ab]
		weit = start.distance_to(ab)
	var t_back := 0.0
	if weit > 0.12:
		var rn := "Zurück" if weg.has("Zurück") and anim.has_animation("Zurück") and weit > 0.3 and not _zweibeiner() else "Gehen"     # 348.12: Grak schreitet rückwärts
		var v := _mps(rn) if rn == "Zurück" else _mps("Gehen")
		var von := start
		var y := float(d2[1])
		tween.tween_callback(func(): gang = "zurück"; anim.play(rn, 0.15, 1.0 if rn == "Zurück" else -float(tempo.get("Gehen", 1.0))))     # 348.12: im Tempo von _mps
		for q in back:
			var a: Vector3 = von - q     # rückwärts: das Gesicht weg vom Ziel des Schritts
			var d: Array = _dreh(tween, y, atan2(a.x, a.z), "")
			y = d[1]
			var t: float = von.distance_to(q) / v
			tween.tween_property(self, "position", q, t)
			t_back += d[0] + t
			von = q
	tween.tween_callback(func(): gang = "heim"; _turn_home())
	busy_ms = int((t_gasse + t_run + bl + t_back + 180.0 / TURN_DPS) * 1000.0)
	anlauf_ms = int((t_gasse + t_run) * 1000.0)
	if OS.get_environment("SCHAU_2024") != "":
		print("2024 %s %s: Anlauf %.2f s, Aufschlag %.2f s, Länge %.2f s, Uhr %d" % [fighter.id, nm, t_gasse + t_run, auf, bl, Engine.get_process_frames()])
	return int((t_gasse + t_run + auf) * 1000.0 / 0.42)


## Ground under the figure where no grass grows (halm.gdshader spots): x, z, radius.
func grass_spot() -> Vector3:
	var wolf: bool = vier(fighter)
	var c := to_global(Vector3(0, 0, 0.15 * _scale() if wolf else 0.0))
	return Vector3(c.x, c.z, 0.5 * _scale() if wolf else 0.3)


## Im Schlag unterwegs (Hin- und Rückweg): zählt beim Ausweichen der Ansagen nicht (Helfer Lauf 126: Ansagen sprangen um
## 300–400 px, während die Heldin zum Wolf und zurück lief)
func lunging() -> bool:
	return tween != null and tween.is_running() and gang != "dreh"


func falling() -> bool:
	# Spielzeit wie die Zeitgeber in die(): mit --write-movie lief die Wanduhr davon, die Ansage galt zu früh als ausgeblendet
	return dead_at >= 0 and kampfort.clock_ms - dead_at < sterbe_ms() + LIEGT_MS + FADE_MS


## 440 (Chef 31.10., 23:34: „Der Wolf war einfach weg. Da fehlt die Sterbeanimation … Zu schnell weg.“): die Ausblendung begann
## nach FALL_MS (0,9 s) mitten im Tod des Kaufwolfs (1,67 s), nach 1,5 s war er fort. Jetzt fällt er ganz (Länge seiner Bewegung
## „Tod“), liegt LIEGT_MS und vergeht erst dann; so lange warten auch die anderen mit dem Aufrücken (kampfort.gd, 439).
const LIEGT_MS := 1200
func sterbe_ms() -> int:
	if anim and anim.has_animation(tod_name):
		return maxi(FALL_MS, int(anim.get_animation(tod_name).length * 1000.0))     # die() spielt sie mit Tempo 1
	return FALL_MS


## The announced intent (or none): a wolf about to pounce crouches.
func announce(intent, at = null) -> void:
	if intent != null:     # 494: bleibt bis zum Zug (davor nimmt eine Meldung ohne Ansage sie weg, wie „Anspringen!“ beim Wolf)
		angesagt = intent
	var p: bool = intent != null and intent.effect == "POUNCE"
	var turned: bool = at != aim
	aim = at
	if turned and not (tween and tween.is_running()) and halt == null and not bedroht():
		if TURN_DPS_ART.has(art()):     # 595 (nachgestellt 10.11.: 17° in einem Bild bei neuer Ansage): langsam hindrehen
			_face_sanft()
		else:
			_face()
	# 439: „Anspringen!“ (FOE_STRIKES) nimmt die Ansage weg, der Biss folgt in der nächsten Meldung; so lange gilt der Sprung
	if pouncing and not p:
		sprung_bereit = intent == null
	elif p:
		sprung_bereit = false
	if p != pouncing:
		pouncing = p
		_idle_wenn_frei()     # 438 (wolf_mess_438: kauerte unterwegs heim und glitt 4,8 m in Hocke): unterwegs erst daheim


## 1000 (Tuffy 620.2c, wie 310): nach der Ansage „Schwerer Hieb“ hält Grak die Axt oben bis zu seinem Hieb (ausholen.gd); kommt
## er aus dem Tritt, senkt er sie. [schlag_kommt]: „Schwerer Hieb!“ (FOE_STRIKES) ist gefallen, die Ansage ist weg, der Hieb folgt
var ausholer = null
var schlag_kommt := false
## 322.5 (Chef 14.12., 20:14): er lauert (Regel 17) und hält die Waffe oben, bis er schlägt oder wieder am Zug ist (kampfort.gd)
var lauernd := false
var lauer_schlag := false     # 322.5: KERBE_LAUERN kam, sein Schlag folgt mit der nächsten Meldung

func kann_ausholen() -> bool:
	return anim != null and anim.has_animation("Hieb") and _zweibeiner() and weg.has("Gehen") and hieb.size() >= 3

func ausgeholt() -> bool:
	return ausholer != null and ausholer.an

func ausholen(an: bool) -> void:
	if not an:
		schlag_kommt = false
		if ausholer != null:
			ausholer.an = false
			ausholer.fest = false
		return
	if down or not kann_ausholen():
		return
	if ausholer == null:
		var sk := _find(model, "Skeleton3D") as Skeleton3D
		if sk == null:
			return
		var a = preload("res://kampf/ausholen.gd").new()
		a.name = "Ausholen"
		if not a.einrichten(anim.get_animation("Hieb"), anim, sk, Arena.ausholen_von(Arena.kit_key(fighter))):
			a.free()
			return
		sk.add_child(a)
		ausholer = a
		if sk.has_node("Faustgriff"):     # 2024: die Faust hält die Waffe auch über der Haltung (faustgriff.gd läuft als letzte)
			sk.move_child(sk.get_node("Faustgriff"), -1)
	if not ausholer.an:
		ausholer.phase = 0.0
	ausholer.an = true


## 494 Riesenspinne: zuletzt angesagte Absicht (announce); „Netz werfen“ spielt den Netzwurf, wann das Netz losfliegt (ms)
var angesagt = null
var netz_los_ms := -1
const NETZ_LOS := 0.45      # Anteil des Netzwurfs, bei dem das Netz den Hinterleib verlässt (Stichprobe im Kauf, ungeprüft: 511)
## 935 (Chef 11.11., 20:34: „kein Wurf … ein nach vorne gerichteter Schubser“): wer eine Flasche wirft, holt mit dem Hieb über die
## Schulter aus und lässt sie los, wenn der Arm über dem Kopf nach vorn geht (Hieb: oben bei 0,35, Mitte bei 0,41 der Bewegung)
var wurf_los_ms := -1
## 2199-Ü10 (Chef 03.12., 07:27: „man kann auch den Hals ein bisschen drehen“): die Partei dreht zu [dir] nur, wenn es mehr als
## PARTEI_WENDE_MIN ist (sonst hat strike schon mit Schritten gewendet oder der Rumpf bleibt); ohne Drehbewegung wie _face
func _face_klein(dir: Vector3) -> void:
	if fighter.monster == null and _wende_da() and absf(angle_difference(rotation.y if is_nan(blick_soll) else blick_soll, atan2(dir.x, dir.z))) <= deg_to_rad(PARTEI_WENDE_MIN):
		return
	_face(dir)
## 2199-Ü14: hat das Modell einen Knochen, den der Hals (kopfdreh.gd) drehen kann
var _kopf_da = null
func _hat_kopf() -> bool:
	if _kopf_da == null:
		var sk: Skeleton3D = _find(model, "Skeleton3D") if model else null
		_kopf_da = neck != null and sk != null and neck.BONES.keys().any(func(n): return sk.find_bone(n) >= 0)
	return _kopf_da
var vordreh_ms := 0          # 2199-Ü10 (1): so lange wendet die Partei vor Zauber oder Schuss (kampfort verschiebt den Abflug)
var _im_vordreh := false
const WURF_LOS := 0.38
const WURFMITTEL := ["BOMB_FIRE", "BOMB_HOLY", "BOMB_SMOKE"]     # wie Zauber.BOMBS

## A blow, bite, shot or spell at [other]; returns how long it takes (ms).
## 662 (Chef t270.9: „keine Seite erkennbar“): wo der Angriff ankommt (Platz vor dem Biss oder Hieb, im Raum des Kampforts);
## danach richtet der Angegriffene die Parade aus. INF: gerade aus dem Stand (dann zählt, wo der Angreifer steht)
var angriff_von := Vector3.INF
var angriff_ziel = null
## 601: Schussbewegung des Spähers (schuss.gd), sonst null
var schuss = null

## 601: Lage eines Knochens in der Welt (der Pfeil auf der Sehne an der Zughand), null ohne Gerüst
func hand_welt(knochen: String):
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model != null else null
	if sk != null and schuss != null and knochen in ["hand_l", "hand_r"]:     # Kampfgerüst: die Hand ohne eigenen Knochen
		return schuss.hand_welt(sk, "arm_l" if knochen == "hand_l" else "arm_r")
	if sk == null or sk.find_bone(knochen) < 0:
		return null
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(knochen)).origin


func _wurf_zeiten() -> Dictionary:
	var r := wurf_regel()
	var blende := float(r.get("blende_s", 0.08))
	for e: Dictionary in r.get("bewegungen", []):
		var nm := String(e.get("name", ""))
		if anim != null and anim.has_animation(nm):
			var tp := maxf(0.1, float(e.get("tempo", 0.8)))
			var len_s := anim.get_animation(nm).length
			return {
				"name": nm,
				"tempo": tp,
				"blende_s": blende,
				"los_s": float(e.get("los_s", len_s * 0.25)) / tp,
				"zeige_wieder_s": float(e.get("zeige_wieder_s", len_s * 0.72)) / tp,
				"ende_s": float(e.get("ende_s", len_s)) / tp,
			}
	if anim != null and anim.has_animation("Hieb"):
		var lw := anim.get_animation("Hieb").length / float(tempo.get("Hieb", 1.0))
		return {"name": "Hieb", "tempo": 1.0, "blende_s": 0.08, "los_s": lw * WURF_LOS, "zeige_wieder_s": lw * 0.82, "ende_s": lw}
	return {"name": "Ausholen", "tempo": 1.0, "blende_s": 0.08, "los_s": 0.35, "zeige_wieder_s": 0.58, "ende_s": 0.70}

func _wurf_strike(other: Variant) -> int:
	_schnaufen(0.75)
	_face_klein(other.position - position)
	var wz := _wurf_zeiten()
	var nm := String(wz["name"])
	var tp := float(wz["tempo"])
	var bl := float(wz["blende_s"])
	var los_s := float(wz["los_s"])
	var zeige_s := float(wz["zeige_wieder_s"])
	var ende_s := float(wz["ende_s"])
	if anim != null and anim.has_animation(nm):
		_play(nm, bl)
		anim.speed_scale = tp
	elif anim != null and anim.has_animation("Ausholen"):
		_play("Ausholen")
	wurf_los_ms = int(los_s * 1000.0)
	_wurf_gen += 1
	var gen := _wurf_gen
	var slot_k := _wurf_slot()
	get_tree().create_timer(los_s).timeout.connect(func() -> void:
		if gen != _wurf_gen or down or dead_at >= 0:
			return
		_wurf_gespielt_je[slot_k] = int(_wurf_gespielt_je.get(slot_k, 0)) + 1
		_wurf_versteckt = true
		_handwaffe_sichtbar(false)
	)
	get_tree().create_timer(zeige_s).timeout.connect(func() -> void:
		if gen != _wurf_gen or down or dead_at >= 0:
			return
		if _wurf_slot() == slot_k and _wuerfe_rest_bild() > 0:
			_wurf_versteckt = false
			_handwaffe_sichtbar(true)
	)
	get_tree().create_timer(ende_s).timeout.connect(func() -> void:
		if gen != _wurf_gen:
			return
		if anim != null and anim.speed_scale != 1.0:
			anim.speed_scale = 1.0
		if down or dead_at >= 0:
			return
		_face()
		_idle_wenn_frei()
	)
	busy_ms = int(ende_s * 1000.0)
	return wurf_los_ms

func _schuss_fertig() -> void:
	if schuss != null and schuss == schuss_held:     # (7) Teil B: gilt nur für diesen Schuss (der Held kann die Waffe wechseln)
		schuss = null
	_face()
	_idle_wenn_frei()


## (7) Teil B (Chef 06.12., 19:28: Schuss für Held und Söldner): Held und Gefährten auf dem Kaufkörper mit einem Bogen in der Hand
## schießen mit der gekauften Bewegung (schuss_held.gd, daten/schuss-bewegungen.bin). Setzt dafür [schuss] für diesen einen Angriff,
## strike() und der Pfeil (kampf_ui.gd) gehen dann denselben Weg wie beim Späher. Armbrust nicht (Auftrag, Klärung 7). Nur Bild.
var schuss_held: Node = null
func _schuss_waehlen(spell: bool, ranged: bool) -> void:
	if fighter.monster != null:
		return
	if schuss != null and schuss == schuss_held:
		schuss = null
	if spell or not ranged or not kauf or anim == null:
		return
	var w: Variant = _in_hand()
	if w == null or not String(w.id).contains("bow") or String(w.id).contains("crossbow"):
		return
	if schuss_held == null:
		var sh: Node = preload("res://kampf/schuss_held.gd").new()
		sh.name = "SchussHeld"
		if not sh.einrichten(self, anim):
			sh.free()
			return
		add_child(sh)
		schuss_held = sh
	schuss = schuss_held

func spell_oder_fern(e: Dictionary) -> bool:
	return e.spell != null or fighter.ranged()

func strike(other, e: Dictionary) -> int:
	schlag_name = ""
	ebene_wehr = []     # 438a: gilt nur für den Angriff, zu dem die Ebene sie nennt
	fehl_art = String(e.get("fehl", "")) if e.get("fehl") != null else ""
	vorstoss_ab_ms = -1
	# 1340 (tod_ragdoll_1215: ein Angriff, der schon in der Reihe stand, lief nach dem Tod und spielte „Gehen“ und „Hieb“ auf dem
	# liegenden Körper, die Wurzel sprang zurück): ein Toter schlägt nicht mehr
	if down:
		return 0
	_dreh_ab()
	if ausgeholt() and (spell_oder_fern(e) or kauf or not kann_ausholen()):
		ausholen(false)     # 1000: nur der Axthieb (_hieb) schlägt aus der gehaltenen Lage
	angriff_von = Vector3.INF
	biss_vorstoss_gegen = null
	angriff_ziel = other     # 1589.4: wen er angreift (wege_15894: geradewegs heran)
	var spell: bool = e.spell != null
	var ranged: bool = fighter.ranged()
	_schuss_waehlen(spell, ranged)
	netz_los_ms = -1
	wurf_los_ms = -1
	zauber_los_ms = -1
	# 494 (Zu 494, kein Chefentscheid): die Spinne zählt in MARS als Fernkämpfer (Netz aus der hinteren Reihe), sie beißt aber wie im
	# alten Spiel (SkirmishScreen: Pfeil nur bei attackFx ARROW, die Spinne hat BITE); nur „Netz werfen“ wirft, mit Netz statt Pfeil.
	# Vorher spielte sie bei jedem Angriff „Ausholen“ (hat sie nicht: stand still) und ein Pfeil flog
	if fighter.monster != null and fighter.monster.id == Mars.SPIDER and not spell:
		ranged = false
		var netz: bool = angesagt != null and angesagt.get("effect", "") == "WEB"
		angesagt = null
		if netz and anim and anim.has_animation("Netzwurf"):
			_schnaufen(0.6)
			_face(other.position - position)
			_play("Netzwurf", 0.1)
			var l: float = anim.get_animation("Netzwurf").length / float(tempo.get("Netzwurf", 1.0))
			netz_los_ms = int(l * NETZ_LOS * 1000.0)
			get_tree().create_timer(l).timeout.connect(_idle_wenn_frei)
			busy_ms = int(l * 1000.0)
			return netz_los_ms
	# 2199-Ü10 (1) (Chef 03.12., 07:28: Gruppe bei Zauber und Schuss mit Schritten drehen, der Zug darf länger dauern): steht das Ziel
	# mehr als PARTEI_WENDE_MIN neben dem Blick, erst die Wende (_drehe_vor), danach derselbe Angriff; die Zeiten bis zum Abflug
	# (Rückgabe, wurf_los_ms, vordreh_ms für kampfort) wachsen um die Wende
	vordreh_ms = 0
	if fighter.monster == null and (spell or ranged) and not _im_vordreh and _wende_da():
		var zu: Vector3 = other.position - position
		zu.y = 0.0
		var dz := absf(angle_difference(rotation.y if is_nan(blick_soll) else blick_soll, atan2(zu.x, zu.z)))
		if zu.length() > 0.01 and dz > deg_to_rad(PARTEI_WENDE_MIN):
			var t_v := maxf(rad_to_deg(dz) / PARTEI_DREH_VOR_DPS, PARTEI_WENDE_MIN_S)
			_drehe_vor(zu, t_v)
			var v_ms := int(t_v * 1000.0)
			get_tree().create_timer(t_v).timeout.connect(func():
				if down or dead_at >= 0 or not is_instance_valid(other): return
				_im_vordreh = true
				strike(other, e)
				_im_vordreh = false)
			var los := 700
			busy_ms = v_ms + 700
			if spell and String(e.spell) in WURFMITTEL and anim and anim.has_animation("Hieb"):
				var lw: float = anim.get_animation("Hieb").length / float(tempo.get("Hieb", 1.0))
				los = int(lw * WURF_LOS * 1000.0)
				wurf_los_ms = v_ms + los
				busy_ms = v_ms + int(lw * 1000.0)
			elif ranged and not spell and _ist_wurfwaffe_hand():
				var wz := _wurf_zeiten()
				los = int(float(wz["los_s"]) * 1000.0)
				wurf_los_ms = v_ms + los
				busy_ms = v_ms + int(float(wz["ende_s"]) * 1000.0)
			elif ranged and not spell and schuss != null:
				los = int(schuss.LOS * 1000.0)
				busy_ms = v_ms + int(schuss.DAUER * 1000.0)
			elif spell and kann_zauber_cast(String(e.spell)):
				var zd: Dictionary = zauber_cast_daten(String(e.spell))
				var t_s: float = float(zd["t_start_s"])
				var t_h: float = float(zd["t_hold_s"])
				var t_e: float = float(zd["t_end_s"])
				var d_s: float = float(zd["dauer_s"])
				los = roundi(maxf(t_h - t_s, 0.0) * 1000.0)
				zauber_los_ms = v_ms + los
				busy_ms = v_ms + roundi((maxf(t_h - t_s, 0.0) + d_s + maxf(t_e - t_h, 0.0)) * 1000.0)
			vordreh_ms = v_ms
			return v_ms + los
	if spell and String(e.spell) in WURFMITTEL and anim and anim.has_animation("Hieb"):
		_schnaufen(0.6)
		_face_klein(other.position - position)
		_play("Hieb", 0.08)     # im Stand: Wurfbewegung über die Schulter, die Flasche fliegt aus der Hand (kampf_ui.gd cast_point)
		var lw: float = anim.get_animation("Hieb").length / float(tempo.get("Hieb", 1.0))
		wurf_los_ms = int(lw * WURF_LOS * 1000.0)
		get_tree().create_timer(lw).timeout.connect(func(): _face(); _idle())
		busy_ms = int(lw * 1000.0)
		return wurf_los_ms
	if ranged and not spell and _ist_wurfwaffe_hand():
		return _wurf_strike(other)
	if ranged and not spell and schuss != null:
		# 601 (Chef 05.11., t266.5: „Schussanimation nicht vorhanden“): heben, Sehne ziehen, zielen, lösen (schuss.gd); der Pfeil
		# fliegt beim Lösen (kampf_ui.gd _pfeil_flug)
		_schnaufen(0.6)
		_face_klein(other.position - position)
		_play("Stehen", 0.1)
		schuss.schiessen(other.position + Vector3.UP * (other.head().y - other.position.y) * 0.7)
		if not schuss.fertig.is_connected(_schuss_fertig):
			schuss.fertig.connect(_schuss_fertig)
		busy_ms = int(schuss.DAUER * 1000.0)
		return int(schuss.LOS * 1000.0)
	if spell or ranged:
		if spell and kann_zauber_cast(String(e.spell)):
			return _zauber_cast(other, String(e.spell))
		_schnaufen(0.6)
		_face_klein(other.position - position)
		_play("Ausholen")
		get_tree().create_timer(0.6).timeout.connect(func(): _face(); _idle())
		busy_ms = 700
		return 700
	var leap: bool = fighter.monster != null and pouncing and Mars.koerper_of(fighter.monster) == Mars.WOLF
	letzter_sprung = leap or (sprung_bereit and fighter.monster != null)
	sprung_bereit = false
	# 2188.4 Teil 2 (Chef 05.12.: „Ebene rechnet, 3D spielt nur ab“): mit Schritten der Ebene spielt er nur diese, ohne eigenen Platz
	var schritte: Array = (e.get("wege", {}) as Dictionary).get(fighter.id, [])
	if schritte.any(func(x: Dictionary) -> bool: return String(x.h) == "angriff"):
		if fighter.monster != null:
			nach_biss = true
			_schnaufen(1.0)
			if leap:
				pouncing = false
		else:
			_schnaufen(1.0)
		return ebene_spielen(schritte, other, leap, e.get("roll") != null and Mars.ist_angriff(e.roll) and not e.roll[4])
	if _ebene_bild() and kampfort.has_method("_arena"):
		# 2188.4 Teil 2: die Ebene gab keinen Angriff (etwa die Spinne: in den Regeln Fernkampf, im Bild ein Biss); er greift an, wo er
		# steht, ohne eigenen Weg
		# Vorstoß B (Chef 10.12., 06:09): Punkt, Blick und Vorstoß stehen als „schlag“ in der Meldung (ebene.gd schlag); vorher las das
		# Bild beides an sich selbst ab
		var sg: Dictionary = e.get("schlag", {})
		var hier: Vector2 = kampfort._arena(position)
		var b: float = (kampfort._arena(other.position) - hier).angle()
		# wie beim Schritt „drehen“ (ebene_spielen: „gehört an einen anderen Ort (neu gestellt): nicht spielen“): steht die Figur im Bild
		# weiter als EBENE_FREMD_M neben dem Punkt der Meldung, wurde sie nach der Meldung von Hand neu gestellt (Test, snap_to; dreh_2065:
		# die Schnecke schlug 2,5–4,3 m neben dem Punkt der Meldung in deren Richtung, vom Helden weg); dann gilt, wo sie steht
		if sg.has("p") and sg.has("b") and (sg["p"] as Vector2).distance_to(hier) <= EBENE_FREMD_M:
			hier = sg["p"]
			b = float(sg["b"])
		var st: Array = [{"h": "angriff", "p": hier, "b": b, "vor": sg.get("vor", {})}]
		if fighter.monster != null:
			nach_biss = true
		_schnaufen(1.0)
		return ebene_spielen(st, other, leap, e.get("roll") != null and Mars.ist_angriff(e.roll) and not e.roll[4])
	if kauf:
		_schnaufen(1.0)
		# 438 (Prüfer Film r2: Klinge 31,2 s durch Wolf 2 ohne Treffer): daneben bleibt der Held VERFEHLT_M weiter weg
		return _held_schlag(other, VERFEHLT_M if e.get("roll") != null and Mars.ist_angriff(e.roll) and not e.roll[4] else 0.0)
	if _zweibeiner() and weg.has("Gehen") and hieb.size() >= 3:
		# 2024: Kroggs angesagter Prankenhieb (Absicht „paw“) mit der eigenen Bewegung, sonst der Hieb mit der Waffe
		var pr: bool = angesagt != null and String(angesagt.get("id", "")) == "paw" and pranke.size() >= 3 and anim.has_animation("Prankenhieb")
		return _hieb(other, VERFEHLT_M if e.get("roll") != null and Mars.ist_angriff(e.roll) and not e.roll[4] else 0.0, "Prankenhieb" if pr else "Hieb")
	if fighter.monster != null and weg.has("Gehen"):
		nach_biss = true     # 453: daheim zuerst Hecheln
		_schnaufen(1.0)     # 453 r2: nach dem Biss schneller und tiefer atmen
		if leap:
			pouncing = false
		# 438 (wolf_mess_438: beim Verfehlen wich der Held aus, sein Schild fuhr bis 6 cm um die Schnauze): daneben bleibt der Wolf weiter weg
		return _bite(other, leap, VERFEHLT_M if e.get("roll") != null and Mars.ist_angriff(e.roll) and not e.roll[4] else 0.0)
	var ms := BEAST_LUNGE_MS if fighter.monster != null else BLOW_MS
	var to: Vector3 = other.position
	var reach := (to - position) * (0.8 if leap else 0.6)
	var hold := ms * 0.16 / 1000.0
	var back := ms * 0.42 / 1000.0
	var hero: bool = fighter.monster == null
	if not hero and not leap:
		# 709 (treffen_709, Fledermaus ohne Gehen: der Ausfall ging 60 % des Wegs, der Biss blieb 1–2,6 m vor dem Ziel): bis die
		# Schnauze (Vorderkante des Umrisses) den Rand des Ziels erreicht
		var fl := Vector3(to.x - position.x, 0.0, to.z - position.z)
		if fl.length() > 0.01:
			var dn := fl.normalized()
			var st: float = other.vorne(-dn) + _schnauze_vorn() - BISS_TIEF
			reach = dn * maxf(0.0, fl.length() - st)
			# im Raum: Kopf und Kiefer jetzt, so weit verschoben, bis sie den Körper des Ziels erreichen (die Fledermaus fliegt höher
			# oder tiefer als der Rand am Boden sagt; treffen_709: so blieb sie 0,3–0,5 m davor)
			var m := _schnauze_bis(other.koerper(), dn, fl.length())
			if m >= 0.0:
				reach = dn * m
	if hero:
		# 348.7 (Prüfer 26.10.: die Heldin schlug aus etwa zwei Wolfslängen): nur bis in Waffenreichweite vor den Rand des Ziels
		var flat := Vector3(to.x - position.x, 0.0, to.z - position.z)
		var stand: float = HERO_R + other.body_r() + HERO_REACH
		reach = flat.normalized() * maxf(0.0, flat.length() - stand) if flat.length() > 0.01 else Vector3.ZERO
		hold = ms * (STEP_BACK - STEP_HOLD) / 1000.0
		back = clampf(reach.length() / HERO_BACK_MPS, HERO_BACK_S, HERO_BACK_MAX_S)
	var there := position + reach
	# 2046 (wege_15894 ohne Kaufmodelle, SKELETONS: der Söldner ging zum Hieb 0,21 m durch den Helden): ohne Kaufmodell dieselbe Arena
	# wie _held_schlag (Sokrates 25.11., 23:22 zu Ü28 (1), F10): Platz am Ziel frei, sonst ein Platz um das Ziel, sonst wartet er
	# ohne Hieb, wo er steht
	var ohne_hieb := false
	if hero and reach.length() > 0.01 and not (_stand_frei(there, other) and _arena_biss(there, reach.normalized(), other) \
			and _am_ziel_vorbei(there, other)):
		ohne_hieb = true
		var off := there - to
		for w in [25.0, -25.0, 50.0, -50.0, 75.0, -75.0]:
			var p2 := to + off.rotated(Vector3.UP, deg_to_rad(w))
			var y2 := atan2((to - p2).x, (to - p2).z)
			if _stand_frei(p2, other) and _arena_biss(p2, (to - p2).normalized(), other) \
					and Arena.kapsel_abstand(kapsel_bei(Vector2(p2.x, p2.z), y2), other.umriss_kapsel()) >= 0.0 and _am_ziel_vorbei(p2, other):
				there = p2
				ohne_hieb = false
				break
		if ohne_hieb:
			there = position
	# 1589.4 (F1; Chef 25.11., 09:55, Fledermaus nach der Kapsel): ist der Platz am Ziel nach den Kapseln der Arena besetzt, ein Platz
	# um das Ziel herum, so weit geradewegs heran (wie _hieb); sonst der Platz vor dem Ziel (der Vordere macht Platz, _gasse)
	if not hero and reach.length() > 0.12 and not _arena_biss(there, reach.normalized(), other):
		var tg := Vector3(to.x, position.y, to.z)
		var vor := tg - there     # vom Platz zum Ziel, gleicher Abstand
		for w in [15.0, -15.0, 30.0, -30.0, 45.0, -45.0, 60.0, -60.0, 75.0, -75.0, 90.0, -90.0]:
			var s2 := tg - vor.rotated(Vector3.UP, deg_to_rad(w))
			if Arena.bissplatz_winkel(w, not weg.has("Gehen")) and Arena.geradewegs(Vector2(position.x, position.z), Vector2(s2.x, s2.z), Vector2(tg.x, tg.z)) \
					and _arena_biss(s2, (tg - s2).normalized(), other):
				there = s2
				break
		# Flieger ohne freien Platz (Sokrates 15:26 zu Ü21: er wartet mit dem Biss, bis einer frei wird): wer vor dem Ziel steht, geht
		# erst in seinem eigenen Zug (717.1); so weit heran, wie es frei ist, und dort warten (kein Flug durch einen anderen)
		if not weg.has("Gehen") and not _arena_biss(there, (tg - there).normalized(), other):
			var lo := 0.0
			var hi := 1.0
			for i in 10:
				var m := 0.5 * (lo + hi)
				var q := position.lerp(there, m)
				if _arena_biss(q, (tg - q).normalized(), other):
					lo = m
				else:
					hi = m
			there = position.lerp(there, lo)
	# 1589.4 (wege_15894 25.11.: die Fledermaus biss mit ihrer Mitte bis an den Rand des Helden): die eigene Mitte bleibt vor dem Umriss
	# des Ziels; sonst so weit zurück, wie nötig
	if not hero and there.distance_to(position) > 0.01:
		var zk: Array = other.umriss_kapsel()
		var yb := atan2((to - there).x, (to - there).z)
		var kb: Array = kapsel_bei(Vector2(there.x, there.z), yb)
		var mb: Vector2 = ((kb[0] as Vector2) + (kb[1] as Vector2)) * 0.5
		var tief := float(zk[2]) - Arena.punkt_kapsel(mb, zk)
		if tief >= 0.0:
			there -= (there - position).normalized() * minf(tief + Arena.GLEICH, there.distance_to(position))
	if OS.get_environment("SCHAU_MESS") != "":
		print("1589.4 Ausfall %s an %s: von %s nach %s frei %s%s" % [fighter.id, other.fighter.id, position, there, _arena_biss(there, (Vector3(to.x, position.y, to.z) - there).normalized(), other), _wer_sperrt(there, (Vector3(to.x, position.y, to.z) - there).normalized(), other)])
	gang = "hin"
	# 2046: der Held ohne Kaufmodell geht mit Blick zum Weg wie _held_schlag (wege_15894 quer 59° zum Platz neben dem Ziel), am Ziel
	# dreht er zum Ziel
	var seitlich: bool = hero and there.distance_to(position) > 0.12
	_face(there - position if seitlich else to - position)
	_play("Stehen" if ohne_hieb else ("Sprung" if leap else ("Biss" if fighter.monster != null else "Hieb")), 0.05)
	if tween and tween.is_running():
		tween.kill()
	_vor_aktiv = false
	_vor_halt_lock = false
	_vor_zur_aktiv = false
	_speer_akt_off = Vector3.ZERO
	tween = create_tween()
	var out := ms * STEP_HOLD / 1000.0
	# 1589.4 (F1): gerade hin (alt: Umweg 399.2); ein Eigener im Weg geht beiseite, solange wartet er
	var t_g := _gasse(position, there, other) if not ohne_hieb else 0.0
	if t_g > 0.0:
		tween.tween_interval(t_g)
	anlauf_ms = 0 if hero else int((t_g + out) * 1000.0)     # 399.2: wer mit dem Tier den Platz tauscht, geht erst, wenn es am Ziel ist
	tween.tween_property(self, "position", there, out).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if seitlich:
		tween.tween_callback(func(): _face(to - there))
	tween.tween_interval(hold)
	# Rückweg um die anderen herum (lief durch den Nachbarwolf zurück): ein Umweg, wenn die Gerade jemanden streift; die Heldin
	# rechnet ihn erst, wenn sie losgeht (Prüfer Runde 3b: der Wolf dreht sich unterdessen nach ihr, sein Kopf stand im Weg)
	if hero:
		tween.tween_callback(func(): _back_home(back, other))
		busy_ms = int(ms * STEP_BACK + (back + t_g) * 1000.0)
		return ms + int(t_g * 1000.0)
	tween.tween_callback(func(): _tier_heim(back, other))
	if leap:
		pouncing = false
	busy_ms = ms + int(t_g * 1000.0)
	return ms + int(t_g * 1000.0)


## 2188.4 Teil 2 (Chef 05.12.: „Ebene rechnet, 3D spielt nur ab“; Vorgang 2188.4 „Nächster Schritt“): spielt die Schritte der Ebene
## [schritte] ([{h, p, b}], mars.gd e.wege) der Reihe nach, ohne eigene Platzwahl: Punkt in der Welt über kampfort.ebene_welt
## (_ground); vor einem Weg die Wende mit Schritten (Partei Drehen_L/R über _drehe_vor, Tiere _turn mit Pfotenhalt, beides aus 2199);
## heranruecken und ausweichen gehen (lang: rennen) mit Blick in Gehrichtung; „angriff“ spielt die Angriffsbewegung am Punkt mit dem
## Blick der Ebene; „absetzen“ geht rückwärts mit dem Blick der Ebene (nie den Rücken). Danach ist der letzte Punkt daheim. Gibt wie
## _hieb die Zeit bis zum Aufschlag / 0,42 zurück (0 ohne Angriff); busy_ms die ganze Dauer
const EBENE_GEHEN := ["heranruecken", "ausweichen", "seitschritt", "gehen", "rennen"]     # (5a) gestossen: beiseitegestoßener Sperrer
## so weit neben dem Punkt der Meldung steht nur, wer von Hand neu gestellt wurde (werte.json arena.meldung_fremd_m)
static var EBENE_FREMD_M: float = float(Arena.w()["meldung_fremd_m"])
static var EBENE_BLICK_IM_GEHEN := false     # Blick der Ebene je Schritt im Gehen: gab Querlauf (wege_15894 quer 9); die Ebene prüft dafür die Gehrichtung mit (ebene.gd schritt)
const EBENE_SPIELT := ["heranruecken", "ausweichen", "seitschritt", "gehen", "gestossen", "rennen", "absetzen", "zurueck", "drehen", "schuss", "kein_schuss"]     # Schritte ohne Angriff, die das Bild spielt
## rückwärts mit dem Blick der Ebene: Absetzen (Gegner) und Zurückweichen (Raum und Flucht R1, Chef 08.12., 10:20)
const EBENE_RUECK := ["absetzen", "zurueck"]
## 2188.4 Sichtung: geht ein anderer gerade im Hieb oder Anlauf so nah an dieser Figur vorbei, dass ihre Drehung ihn streifen könnte
## (Kreis der Drehung: halbe Länge plus Halbmesser, dazu sein Halbmesser und STOSS_RAND_M)? dreh_1072 (Lauf 47896340147: die Ratte
## blieb 55° neben dem Helden, der 1,35 m an ihr vorbei stieß; mit 2,5 m fest)
const STOSS_RAND_M := 0.1
func _nachbar_stoesst() -> bool:
	if not _ebene_bild() or not "figures" in kampfort:
		return false
	var kreis := 0.5 * kapsel_laenge() + umriss_r() + STOSS_RAND_M
	for o: Variant in kampfort.figures.values():
		if o != self and is_instance_valid(o) and not o.down and o.gang in ["hieb", "anlauf"] and Vector2(o.position.x - position.x, o.position.z - position.z).length() < kreis + o.umriss_r():
			return true
	return false


## 2188.4 Sichtung (wege_15894 durch): eine Drehung der Ebene, die mit der Handlung von [wer] kam, erst wenn [wer] wieder steht (sein
## Hieb stößt vor, die Drehung prüft die Ebene an seinem Punkt); höchstens 5 s
var dreh_gen := 0     # neu gestellt (Test, snap_to): ausstehende Drehungen gelten nicht mehr
func drehen_nach(w: Array, wer: Variant) -> void:
	var gen := dreh_gen
	var n := 0
	while n < 50 and wer != null and is_instance_valid(wer) and wer != self and wer.tween != null and wer.tween.is_running():
		await get_tree().create_timer(0.1).timeout
		n += 1
	if is_instance_valid(self) and not down and gen == dreh_gen:
		ebene_spielen(w, null)


var _ebene_nachher: Array = []     # 2188.4 Sichtung: Drehungen, die kamen, während die Figur noch ging (spielen danach)
var ebene_blick := NAN     # 2.3: Blick der Ebene als Drehung um Y; dorthin steht der Rumpf der Gruppe in Ruhe
var ebene_gesperrt := false     # 1072: Ebene hat die Drehung in Ruhe nach Regel 438 begrenzt
var ebene_gesperrt_ort := Vector3.INF
var ebene_gesperrt_gen := -1


func _ist_ebene_gesperrt() -> bool:
	return ebene_gesperrt and ebene_gesperrt_gen == dreh_gen and ebene_gesperrt_ort.distance_to(position) < 0.05


func _ebene_passt(gg: Variant) -> bool:
	if fighter.monster == null or is_nan(ebene_blick) or flieht:
		return false
	if not _ist_ebene_gesperrt() and gg != null and is_instance_valid(gg):
		var zg := Vector3(gg.position.x - position.x, 0.0, gg.position.z - position.z)
		if zg.length() > 0.01 and absf(angle_difference(ebene_blick, atan2(zg.x, zg.z))) >= deg_to_rad(2.0):
			return false     # 1072: Ziel in 3D läuft noch oder steht anders als im späteren Ebenen-Schnappschuss
	return true


func ebene_spielen(schritte: Array, other: Variant, leap := false, daneben := false) -> int:
	if down or schritte.is_empty():
		return 0
	# 2.3: kommt für die Gruppe nur Drehen, spielt _partei_blick die Wende zum Blick der Meldung (ebene_blick)
	if fighter.monster == null:
		if schritte.all(func(x: Dictionary) -> bool: return String(x.h) in ["drehen", "schuss", "kein_schuss"]):
			return 0
	# 2188.4 Sichtung (wolf_mess_438: eine Drehung der Ebene aus der Meldung eines anderen hielt den rennenden Wolf mitten im Weg an, er
	# blieb im Nachbarn stehen): kommt nur Drehen, während er noch geht, dreht er nach dem Weg
	if tween and tween.is_running() and gang != "dreh" and schritte.all(func(x: Dictionary) -> bool: return String(x.h) in ["drehen", "schuss", "kein_schuss"]):
		_ebene_nachher.append_array(schritte)
		return 0
	_ebene_nachher.clear()
	_dreh_ab()
	if tween and tween.is_running():
		tween.kill()
	_vor_aktiv = false
	_vor_halt_lock = false
	_vor_zur_aktiv = false
	_speer_akt_off = Vector3.ZERO
	tween = create_tween()
	angriff_ziel = other
	angriff_von = Vector3.INF
	biss_vorstoss_gegen = null
	var t := 0.0
	var auf := -1.0
	var t_anlauf := -1.0
	var von := position
	var yaw := rotation.y
	var i := 0
	var fremd := false
	gang = "anlauf"
	bahn = [kampfort.ebene_welt(schritte[schritte.size() - 1]["p"])]
	while i < schritte.size():
		var h := String(schritte[i]["h"])
		if h in EBENE_GEHEN or h in EBENE_RUECK:
			var pts: Array = []
			var yws: Array = []
			var yb := yaw
			# 2188.4 Funde 305 (1): ein Schritt der Ebene, der hinter ihren Blick führt (Platz weiter vom Ziel, Blick zum Ziel), ist ein
			# Rückschritt; vorwärts gespielt drehte das Tier erst zur Gehrichtung um und danach zurück (360°, Rücken zum Feind, F7)
			var rueck: bool = h in EBENE_RUECK or _ebene_zurueck(schritte[i], von)
			var a := von
			while i < schritte.size() and (String(schritte[i]["h"]) in EBENE_GEHEN) == (h in EBENE_GEHEN) \
					and (String(schritte[i]["h"]) in EBENE_RUECK) == (h in EBENE_RUECK) \
					and (h in EBENE_RUECK or _ebene_zurueck(schritte[i], a) == rueck):
				var q: Vector3 = kampfort.ebene_welt(schritte[i]["p"])
				q.y = position.y
				pts.append(q)
				a = q
				yb = kampfort.ebene_yaw(float(schritte[i]["b"]))
				yws.append(yb)
				i += 1
			# 2188.4 Sichtung: im Gehen schaut das Bild in Gehrichtung (F2 kein Querlauf); die Ebene prüft jeden Schritt auch mit dieser
			# Richtung (ebene.gd schritt), darum steht der Körper an keinem Zwischenpunkt in einem anderen (wolf_mess_438)
			var r: Array = _ebene_weg(von, yaw, pts, rueck, yb, yws if EBENE_BLICK_IM_GEHEN else [], h == "zurueck", h == "rennen")
			t += float(r[0])
			yaw = float(r[1])
			von = pts[pts.size() - 1]
		elif h == "gestossen":     # (5a, Chef 14.12., 14:57): erst wenn der Durchbrechende ankommt, wird er gestoßen, taumelt beiseite
			var qs: Vector3 = kampfort.ebene_welt(schritte[i]["p"])
			qs.y = position.y
			var wt: Array = schritte[i].get("warte", [])
			var yq: float = kampfort.ebene_yaw(float(schritte[i]["b"]))
			# (5a, Chef 14.12., 16:49 „als ob der Wolf ein bisschen Platz macht“): er wartet, bis der Durchbrechende ihn im Bild wirklich
			# erreicht (vorher eine Schätzung aus Schritten und Renntempo ohne Freischläge und Wende: er wich zu früh aus); dann rammt der
			# Held, und der Wolf knickt weg, kippt von der Stoßrichtung fort, ohne sich im Stand zu drehen, fängt sich und dreht erst dann
			var rf: Variant = kampfort.figures.get(wt[0]) if wt.size() == 2 else null
			if rf != null:
				var tw := tween
				tween.tween_callback(func() -> void:
					tw.pause()
					_stoss_warten(rf, tw))
			var ruck_s := float(_stoss_w("stoss_ruck_s"))
			var fang_s := float(_stoss_w("stoss_fangen_s"))
			var dreh_s := float(_stoss_w("stoss_dreh_s"))
			var weg := qs - von
			var qr := von + weg * float(_stoss_w("stoss_ruck_anteil"))
			# Kippen weg von der Stoßrichtung: Seite der Stoßrichtung im eigenen Raum (rechts +, links -)
			var quer := Vector3(cos(yaw), 0.0, -sin(yaw)).dot(weg.normalized()) if weg.length() > 0.01 else 0.0
			var kipp := deg_to_rad(float(_stoss_w("stoss_kipp_grad"))) * signf(quer)
			tween.tween_callback(func() -> void:
				gang = "gestossen"
				_play("Treffer", 0.03))
			tween.tween_property(self, "position", qr, ruck_s).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tween.parallel().tween_property(self, "rotation:z", kipp, ruck_s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tween.tween_property(self, "position", qs, fang_s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tween.parallel().tween_property(self, "rotation:z", 0.0, fang_s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(self, "rotation:y", yaw + angle_difference(yaw, yq), dreh_s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			t += ruck_s + fang_s + dreh_s
			von = qs
			yaw = yq
			i += 1
		elif h in ["drehen", "schuss", "kein_schuss"]:     # 2188.4 Sichtung (Chef 07.12., 4/6 a): stehend zum nächsten Feind oder Ziel, mit Schritten
			var qd: Vector3 = kampfort.ebene_welt(schritte[i]["p"])
			if Vector2(qd.x - von.x, qd.z - von.z).length() > EBENE_FREMD_M:     # die Drehung gehört an einen anderen Ort (neu gestellt): nicht spielen
				i += 1
				fremd = i == schritte.size()     # 2.3 (dreh_2065): dann auch am Ende nicht zu ihrem Blick drehen
				continue
			var yd: float = kampfort.ebene_yaw(float(schritte[i]["b"]))
			t += _ebene_wende(yaw, yd)
			yaw = yd
			i += 1
		elif h == "angriff":
			var yb: float = kampfort.ebene_yaw(float(schritte[i]["b"]))
			# Offenbach 17.12. (198, Darstellung, Sokrates 23:38): der Zweibeiner schlägt seinen Hieb um den gemessenen Winkel gedreht
			# (<art>-info.json hieb/pranke [2], wie _hieb); die Form der Ebene legt die Spitze so geradeaus vor ihn (mass_2188)
			_gegner_hieb_waehlen(schritte[i].get("vor", {}) if fighter.monster != null else {})
			var yh := yb + _hieb_dreh()
			t += _ebene_wende(yaw, yh, true)
			yaw = yh
			t_anlauf = t
			var r: Array = _ebene_angriff(other, leap, von, daneben, schritte[i].get("vor", {}), yb)
			# 438a: ab dann rückt der Angreifer in seinen Vorstoß; bis er ihn zum Anteil wehr_steht_anteil (sturz.json) gegangen ist,
			# steht die Abwehr des Ziels
			vorstoss_ab_ms = int((t + _vor_hin_s * float(sturz_regel.get("wehr_steht_anteil", 0.0))) * 1000.0)
			if auf < 0.0:
				auf = t + float(r[1])
				if fern_zauber() != "":
					zauber_los_ms = int(auf * 1000.0)     # Offenbach (10) C: kampfort.gd lässt den Zauber dann fliegen
			t += float(r[0])
			angriff_von = von
			i += 1
		else:
			i += 1
	# 2188.4 Sichtung (dreh_1072): am Ende des Wegs zum Blick der Ebene (der Weg endet in Gehrichtung; die Ratte stand nach dem
	# Ausweichen 74° neben ihrem Ziel, bis eine spätere Meldung sie drehte)
	var letzt: Dictionary = schritte[schritte.size() - 1]
	if String(letzt["h"]) != "angriff" and letzt.has("b") and not fremd:
		var ye: float = kampfort.ebene_yaw(float(letzt["b"]))
		t += _ebene_wende(yaw, ye)
		yaw = ye
	home = von
	tween.tween_callback(func() -> void:
		gang = ""
		bahn = []
		_idle()
		if not _ebene_nachher.is_empty():
			var w := _ebene_nachher.duplicate()
			_ebene_nachher.clear()
			ebene_spielen.call_deferred(w, null))
	busy_ms = int(t * 1000.0)
	anlauf_ms = int(maxf(t_anlauf, 0.0) * 1000.0)
	if other != null and other.has_method("halt_fuer_hieb") and auf >= 0.0:
		other.halt_fuer_hieb(int((t + 0.2) * 1000.0))
	return 0 if auf < 0.0 else int(auf * 1000.0 / 0.42)


## 2188.4 Funde 305 (1): führt der Schritt [s] der Ebene ab [von] mehr als ZURUECK_GRAD hinter ihren Blick (rückwärts gehen)?
## 180° - Arena.QUER_GRAD (45° in regeln/arena.gd:515; gespiegelt in tests/wege_15894.gd:46): 120°..135° lag als Rückschritt im verbotenen Querlauf-Band
const ZURUECK_GRAD: float = 180.0 - Arena.QUER_GRAD
func _ebene_zurueck(s: Dictionary, von: Vector3) -> bool:
	var w: Vector3 = kampfort.ebene_welt(s["p"]) - von
	var yb: float = kampfort.ebene_yaw(float(s["b"]))
	return Vector2(w.x, w.z).length() > 0.02 and Vector2(w.x, w.z).normalized().dot(Vector2(sin(yb), cos(yb))) < cos(deg_to_rad(ZURUECK_GRAD))


## 2188.4 Teil 2: rechnet die Ebene die Plätze? Dann tritt keiner im Bild eigens beiseite (Drehtritt 1588), er steht auf ihrem Punkt
func _ebene_bild() -> bool:
	return kampfort != null and "mars" in kampfort and kampfort.mars != null and kampfort.mars._ebene_an()


## 2188.4 Teil 2: zurück an den Punkt der Ebene (home) nach einer Bewegung, die die Ebene nicht kennt (Ausweichen)
func _zum_punkt() -> void:
	_dreh_ab()
	if tween and tween.is_running():
		tween.kill()
	_vor_aktiv = false
	_vor_halt_lock = false
	_vor_zur_aktiv = false
	_speer_akt_off = Vector3.ZERO
	tween = create_tween()
	var w := home - position
	var rueck: bool = fighter.monster != null and Arena.rueckwaerts(Vector2(w.x, w.z), _zum_feind(position))
	gang = "heim"
	bahn = [home]
	_ebene_weg(position, rotation.y, [home], rueck, rotation.y)
	tween.tween_callback(func() -> void:
		gang = ""
		bahn = []
		_turn_home())


## 2188.4 Teil 2: Wende von [von] nach [nach] (rotation.y) mit Schritten aus 2199, an tween angehängt; gibt die Dauer zurück
func _ebene_wende(von: float, nach: float, zum_hieb := false) -> float:
	var dw := angle_difference(von, nach)
	# 2199-Ü10 (Chef 03.12., 07:27: „man kann auch den Hals ein bisschen drehen“): unter PARTEI_WENDE_MIN bleibt der Rumpf stehen
	# (drehschritt_2199: sonst glitt oder sprang der Rumpf vor dem Angriff ohne Schritte)
	# Konrad 14.12. (wege_15894 „durch“: Held hieb 7° neben dem Blick der Ebene, seine Körpermitte kam in den Umriss der Ratte): vor
	# dem Hieb dreht der Rumpf mit Schritten ab TURN_KLEIN zum Blick der Ebene, mit dem sie den Vorstoß rechnet
	var grenze := float(TURN_KLEIN) if zum_hieb else PARTEI_WENDE_MIN
	if fighter.monster == null and _wende_da() and absf(rad_to_deg(dw)) <= grenze:
		return 0.0
	# drehschritt_2199 (Lauf 47896340147: Wölfe in Hocke 1,2–2,4° in einem Bild ohne Tritte): ein Rest unter TURN_KLEIN bleibt
	# stehen wie in _turn, der Hals blickt
	if absf(rad_to_deg(dw)) < TURN_KLEIN:
		return 0.0
	# 2188.4 Funde 305 (1): die Drehung ist ab [von] gebaut; der Weg davor (lerp_angle) endet oft 2π daneben (-3,19 statt 3,09), die
	# Drehung lief dann einmal ganz herum (Ratte 372° in 6 Bildern). Gleicher Winkel, nahe [von]
	tween.tween_callback(func() -> void: rotation.y = von + wrapf(rotation.y - von, -PI, PI))
	if fighter.monster == null:
		if _wende_da() and absf(rad_to_deg(dw)) > grenze:
			var td := maxf(rad_to_deg(absf(dw)) / PARTEI_DREH_VOR_DPS, PARTEI_WENDE_MIN_S)
			var dir := Vector3(sin(nach), 0.0, cos(nach))
			tween.tween_callback(func() -> void: _drehe_vor(dir, td))
			# blick_2179 (Lauf 47896340147: Söldner am Ende des Wegs 8,5°, Drehen_R nach 0,26 von 0,97 s abgebrochen, der Weg endete
			# mit Stehen): der Weg wartet bis zum Ende des Drehteils
			var dauer := td
			var n := _wende_von(dw)
			if n != "" and anim != null:
				var k: PackedFloat32Array = _wende_kurve[n]
				var dps := rad_to_deg(absf(dw)) / maxf(td * 0.9, 0.05)
				var sp := clampf(anim.get_animation(n).length * dps / absf(rad_to_deg(k[k.size() - 1])), 0.7, 2.0)
				dauer = maxf(td, _drehteil_ende(n) / sp + 1.0 / 30.0)
			td = dauer
			tween.tween_interval(td)
			# 2.3 (blick_2179 „Sprung“, drehschritt_2199: brach eine andere Bewegung die Wende ab, sprang der Rumpf hier bis 25° in einem
			# Bild): nur der Rest der fertigen Wende; sonst bleibt der Rumpf, die nächste Drehung der Ebene beginnt dort
			tween.tween_callback(func() -> void:
				if absf(angle_difference(rotation.y, nach)) < deg_to_rad(PARTEI_WENDE_MIN):
					rotation.y = nach
				blick_soll = NAN)
			# drehschritt_2199 (10.12.: der Rest der Wende, 1,34°, fiel ins erste Bild des Hiebs): die nächste Bewegung beginnt ein Bild später
			tween.tween_interval(1.0 / 30.0)
			return td + 1.0 / 30.0
		var tk := absf(rad_to_deg(dw)) / PARTEI_DREH_VOR_DPS
		tween.tween_property(self, "rotation:y", von + dw, tk)
		return tk
	var r0 := rotation.y
	rotation.y = von     # _turn rechnet ab der jetzigen Drehung; hier ab dem Blick am Ende des vorigen Schritts (nur beim Bauen)
	var td2 := _turn(tween, nach, true)
	rotation.y = r0
	return td2


## 2188.4 Teil 2: Weg über [pts] ab [von]: vorwärts mit Blick in Gehrichtung (vorher die Wende), oder [rueck] rückwärts mit dem Blick
## [yb] der Ebene; gibt [Dauer, Blick am Ende] zurück
## [ual2]: Zurückweichen des Helden (Raum und Flucht, Schritt 2): rückwärts gerade oder schräg aus UAL2 (HeldFigur.gang_wahl, 1589.3),
## wenn die Figur die Bewegung hat; sonst wie bisher
## [renn]: Durchbruch und Befreien (Chef 14.12., 14:39 „nicht gemütlich rausgehen, sondern versuchen zu rennen“): vorwärts gerannt
func _ebene_weg(von: Vector3, yaw: float, pts: Array, rueck: bool, yb: float, yaws := [], ual2 := false, renn := false) -> Array:
	var lang := 0.0
	var a := von
	for q: Vector3 in pts:
		lang += Vector2(q.x - a.x, q.z - a.z).length()
		a = q
	if lang < 0.02:
		return [0.0, yaw]
	var t := 0.0
	var nm := "Gehen"
	var v := WALK_MPS
	var k := 1.0
	if rueck:
		t += _ebene_wende(yaw, yb)
		yaw = yb
		var gw := {}
		if ual2 and fighter.monster == null and anim:
			var dw: Vector3 = pts[pts.size() - 1] - von
			gw = HeldFigur.gang_wahl(anim, wrapf(atan2(dw.x, dw.z) - yb, -PI, PI))
		if not gw.is_empty() and String(gw.name) != "Gehen":
			nm = String(gw.name)
			v = float(gw.m_je_s)
		elif fighter.monster == null:
			nm = "SS_WalkBackwards" if anim and anim.has_animation("SS_WalkBackwards") else "Gehen"
			v = _held_mps(nm) * (ANGRIFF_GANG if nm == "SS_WalkBackwards" else HELD_ZURUECK) if model != null else WALK_MPS
		else:
			nm = "Zurück" if weg.has("Zurück") and anim and anim.has_animation("Zurück") and not _zweibeiner() else "Gehen"
			v = _mps(nm) * (1.0 if nm == "Zurück" else ABSETZ_TEMPO_717)
		var nm_r := nm
		var vorw := nm_r == "Zurück" or nm_r == "SS_WalkBackwards" or nm_r in HeldFigur.RICHTUNG_NEU
		var tf := float(tempo.get("Gehen", 1.0)) * (ABSETZ_TEMPO_717 if fighter.monster != null else 1.0)
		tween.tween_callback(func() -> void:
			if not _stopp.is_empty() and String(_stopp.get("speer_z_phase", "")) == "auszug":
				return
			gang = "zurück"
			if anim:
				var bl_w := 0.15
				if fighter.monster == null and _ist_speer() and float(_speer_aufricht_dur) > 0.0:
					bl_w = maxf(bl_w, float(_speer_stich_cfg().get("aufricht_blende_s", 0.55)))
				anim.play(nm_r, bl_w, 1.0 if vorw else -tf))
	else:
		var d0: Vector3 = pts[0] - von
		var y0 := atan2(d0.x, d0.z) if Vector2(d0.x, d0.z).length() > 0.01 else yaw
		if yaws.size() == pts.size():     # 2188.4 Teil 2: der Blick der Ebene (zum Ziel), nicht die Wegrichtung (wege_15894 durch)
			y0 = float(yaws[0])
		t += _ebene_wende(yaw, y0)
		yaw = y0
		if fighter.monster == null:
			nm = "Gehen"
			if _ss() and anim and anim.has_animation("Angriff_Gehen"):
				nm = "Angriff_Gehen"
			elif _ss() and anim and anim.has_animation("SS_WalkForward"):
				nm = "SS_WalkForward"
				k = ANGRIFF_GANG
			v = (_held_mps(nm) if model != null else WALK_MPS) * k
		else:
			nm = _gangart(lang)
			v = _mps(nm)
		if renn and kann_rennen():
			var rr := _renn()
			nm = String(rr[0])
			v = float(rr[1])
			k = 1.0
		var nm_v := nm
		var kv := k
		tween.tween_callback(func() -> void:
			gang = "anlauf"
			_play(nm_v, 0.12)
			if kv != 1.0 and anim:
				anim.play(nm_v, 0.12, float(tempo.get(nm_v, 1.0)) * kv))
	v = maxf(v, 0.05)
	var r := minf(RAMPE_S, lang / v)
	var tl := lang / v + r
	var ziele := pts.duplicate()
	var start := von
	var dreh := not rueck
	var ya: Array = [yaw] + yaws if yaws.size() == pts.size() and not rueck else []
	tween.tween_method(func(x: float) -> void:
		var s := _rampe(x, tl, r) * lang
		var p := start
		var vor := start
		var j := 0
		for q: Vector3 in ziele:
			j += 1
			var l := Vector2(q.x - p.x, q.z - p.z).length()
			if s <= l or q == ziele[ziele.size() - 1]:
				vor = p
				var fr := clampf(s / maxf(l, 0.0001), 0.0, 1.0)
				p = p.lerp(q, fr)
				if not ya.is_empty():
					rotation.y = lerp_angle(float(ya[j - 1]), float(ya[j]), fr)
				elif dreh and l > 0.01 and x < tl:
					# 2.3 (drehschritt_kurz_2199: der Gefährte drehte im letzten Bild des Wegs noch 0,19°, schon im Stehen): den Rest
					# unter 1° im Gehen auf einmal, im letzten Bild nichts mehr
					var zy := atan2(q.x - vor.x, q.z - vor.z)
					var dw_g := angle_difference(rotation.y, zy)
					rotation.y = zy if absf(dw_g) < deg_to_rad(1.0) else rotation.y + (clampf(dw_g * 0.25, -deg_to_rad(18.0), deg_to_rad(18.0)) if fighter.monster == null else dw_g * 0.25)
				break
			s -= l
			p = q
		position = p, 0.0, tl, tl)
	t += tl
	if not ya.is_empty():
		yaw = float(ya[ya.size() - 1])
	elif not rueck:
		var e: Vector3 = pts[pts.size() - 1] - (pts[pts.size() - 2] if pts.size() > 1 else von)
		if Vector2(e.x, e.z).length() > 0.01:
			yaw = atan2(e.x, e.z)
	return [t, yaw]


## 2188.4 Teil 2: die Angriffsbewegung am Punkt (ohne eigenen Weg); gibt [Dauer, Zeit bis zum Aufschlag] zurück
var _vor_hin_s := 0.0     # 438a: so lange geht ein Tier seinen Vorstoß hin (Schritte vor dem Biss)
var _vor_aktiv := false
var _vor_basis := Vector3.ZERO
var _vor_ziel := Vector3.ZERO
var _vor_u := 0.0
var _vor_halt_lock := false
var _vor_halt_pos := Vector3.ZERO
var _vor_zur_aktiv := false
var _vor_zur_start_pos := Vector3.ZERO
var _vor_zur_start_u := 1.0
var _speer_akt_off := Vector3.ZERO
var _speer_aufricht_t := 0.0
var _speer_aufricht_dur := 0.0
var _speer_aufricht_von := Vector3.ZERO
var _speer_hoch_von := 0.0
var _speer_aufricht_frame := -1
var _speer_arm_von := {}
var _speer_arm_last := {}


func _vor_setzen_hin(u: float) -> void:
	_vor_u = u
	if _vor_halt_lock:
		position = _vor_halt_pos
		return
	if _vor_zur_aktiv:
		position = _vor_zur_start_pos
		return
	position = _vor_basis.lerp(_vor_ziel, u) + _speer_akt_off


func _vor_setzen_zur(u: float) -> void:
	_vor_u = u
	if _vor_halt_lock:
		position = _vor_halt_pos
		return
	if _vor_zur_aktiv:
		var frac := clampf(u / maxf(_vor_zur_start_u, 0.01), 0.0, 1.0)
		position = _vor_basis.lerp(_vor_zur_start_pos, frac)
	else:
		position = _vor_basis.lerp(_vor_ziel, u) + _speer_akt_off
var _arme_aus_wehr := false     # 438a: knocked_down hält beide Arme schon in der Abwehr der Ebene
var _wehr_name := ""     # 438a: die zuletzt von der Ebene genannte Abwehr dieser Figur
var vorstoss_ab_ms := -1     # 438a: so lange nach dem Aufruf von strike beginnt der Vorstoß des letzten Angriffs (-1 ohne Angabe)
var fehl_art := ""     # 438a: Ausgang des letzten Fehlschlags nach der Regel (Meldung „fehl“: Schild, Waffe, Ausweichen, Deckung)
var biss_vorstoss_gegen: Variant = null     # das Ziel, solange diese Figur im Vorstoß ihres Bisses ist; sonst null
var schlag_name := ""     # (10): Bewegung des letzten Nahangriffs, leer bei Fernangriff und Zauber (schlag_hoehe)
var ebene_wehr: Array = []     # 438a: Abwehr des Ziels zum letzten Angriff, wie die Ebene sie nennt ([Treffer, daneben]); leer ohne Angabe
## Offenbach 17.12. (198): um so viel (rad, + links) dreht der Zweibeiner sich zu seinem Hieb oder Prankenhieb ([2] in hieb/pranke,
## gemessen); sonst 0. Dieselbe Wahl wie _ebene_angriff
func _hieb_dreh() -> float:
	if fighter.monster == null or fern_zauber() != "" or not _zweibeiner() or hieb.size() < 3:
		return 0.0
	var pr: bool = angesagt != null and String(angesagt.get("id", "")) == "paw" and pranke.size() >= 3 and anim.has_animation("Prankenhieb")
	if not pr and gegner_hieb != "Hieb":
		return deg_to_rad(float(Arena.form_figur(fighter)["angriffe"][gegner_hieb]["winkel"]))
	return deg_to_rad(float((pranke if pr else hieb)[2]))


## (10) Chef 20.12., 17:11: der Hieb dieses Angriffs. Die Ebene nennt die, deren ganzer Schwung an allen anderen vorbeigeht (ebene.gd
## vorstoss „schwung“), das Bild wählt darunter; hält er die Waffe schon zum Hieb oben (ausholen), bleibt es dabei, wenn der frei ist
var gegner_hieb := "Hieb"
func _ohne_stich() -> bool:
	if fighter.monster == null:
		return false
	var key := "%s:%s" % [_gob_art(), _gob_kit()]
	var art := _gob_art()
	for s: Variant in (_waffen_stopp_regel().get("ohne_stich", []) as Array):
		var ls := String(s).to_lower()
		if ls == key or ls == art:
			return true
	return false


func _gegner_hieb_waehlen(vor_ebene: Dictionary) -> void:
	var no_stich := _ohne_stich()
	var da: Array = (vor_ebene.get("schwung", []) as Array).filter(func(x: Variant) -> bool: return anim != null and anim.has_animation(String(x)) and (not no_stich or String(x) != "Stich"))
	gegner_hieb = "Hieb" if da.is_empty() or (ausgeholt() and "Hieb" in da) else String(da[randi() % da.size()])


func _ebene_angriff(other: Variant, leap: bool, von := Vector3.INF, daneben := false, vor_ebene := {}, gier := NAN) -> Array:
	var nm := "Hieb"
	var auf := -1.0
	var winkel := 0.0     # Einhand-Hiebe: so weit dreht er sich in den Schlag, damit die Klinge geradeaus landet (form_je_art „winkel“)
	var tief_wahl: Array = []     # Rudolf: [Weite, Aufschlag, Versatz] der tiefen Klinge (ebene.gd vorstoss „tief“)
	if fighter.monster == null:
		var ist_speer := _ist_speer()
		if ist_speer:
			var sp_h: Array = SPEER_STOESSE.filter(func(x: Variant) -> bool: return anim.has_animation(x))
			if not sp_h.is_empty():
				nm = String(sp_h[stich_nr % sp_h.size()])
				stich_nr += 1
		elif _ss():
			var hiebe: Array = ["SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3"].filter(func(x: Variant) -> bool: return anim.has_animation(x))
			if not hiebe.is_empty():
				nm = hiebe[randi() % hiebe.size()]
		elif _einhand_ohne_schild():     # Chef 20.12. („Ja, fang an“): die gekauften Einhand-Hiebe; Testbuild 333.5: Stichwaffen (PIERCING / Rapier) stechen im Wechsel
			var ist_st := _ist_stichwaffe()
			var quelle: Array = EINHAND_STICHE if ist_st else EINHAND_HIEBE
			var h1: Array = quelle.filter(func(x: Variant) -> bool: return anim.has_animation(x))
			if h1.is_empty():
				h1 = EINHAND_HIEBE.filter(func(x: Variant) -> bool: return anim.has_animation(x))
				ist_st = false
			if not h1.is_empty():
				if ist_st:
					nm = String(h1[stich_nr % h1.size()])
					stich_nr += 1
				else:
					nm = String(h1[randi() % h1.size()])
		auf = float(kampf_info.get("kontakt", {}).get(nm, HELD_AUFSCHLAG))
		# Theo (Chef 14.12., 20:04: gegen bodennahe Gegner „von oben nach unten drauf schlagen“, Held und Gefährten; 595): gegen ein
		# niedriges Ziel nennt die Ebene die Hiebe, deren Klinge an seinen Körper kommt, und ihren Aufschlag (ebene.gd „niedrig“).
		# Das Bild würfelt nur unter diesen; reicht der eigene Hieb nicht (ohne Schild), ein Schwerthieb des Satzes, der reicht
		var nd: Dictionary = vor_ebene.get("niedrig", {})
		var reicht: Array = (nd.get("reicht", []) as Array).filter(func(x: Variant) -> bool: return anim != null and anim.has_animation(String(x)))
		# Rudolf (Chef 15.12., 06:32: „die Berechnung, ob es Treffer gibt oder nicht, erfolgt in der Ebene. Und die Visualisierung ist
		# ja nur die Umsetzung“): gegen jedes Ziel nennt die Ebene die Hiebe, die beim Treffer an seinen Körper kommen („reicht“), und
		# die, die es mit ihrer tiefsten Klinge schaffen („tief“: Weite, Aufschlag, Versatz). Das Bild wählt beim Treffer nur darunter,
		# wie Theo gegen niedrige Ziele; nennt die Ebene keinen, bleibt die Wahl wie bisher
		if reicht.is_empty():
			var td: Dictionary = {} if daneben else vor_ebene.get("tief", {})
			reicht = ((vor_ebene.get("reicht", []) as Array) + td.keys()).filter(func(x: Variant) -> bool: return anim != null and anim.has_animation(String(x)))
		# (10) Chef 20.12., 17:11: von denen nur die, deren Schwung an allen anderen vorbeigeht (ebene.gd „schwung“)
		# 332.5: „schwung“ mit „reicht“ schneiden statt es zu ersetzen (sonst wird ein nicht-reichender Querhieb wie P1_AttackA gewählt)
		var frei: Array = (vor_ebene.get("schwung", []) as Array).filter(func(x: Variant) -> bool: return anim != null and anim.has_animation(String(x)))
		var geschnitten: Array = reicht.filter(func(x: Variant) -> bool: return x in frei)
		if not geschnitten.is_empty():
			reicht = geschnitten
		elif reicht.is_empty() and not frei.is_empty():
			reicht = frei
		if not ist_speer and not reicht.is_empty() and not nm in reicht:
			var eigene: Array = reicht.filter(func(x: Variant) -> bool: return String(x).begins_with("SS_") == _ss())
			var ist_st_r := _einhand_ohne_schild() and _ist_stichwaffe()
			if ist_st_r:
				var st_eig: Array = eigene.filter(func(x: Variant) -> bool: return String(x) in EINHAND_STICHE)
				if not st_eig.is_empty():
					eigene = st_eig
			var aus: Array = eigene if not eigene.is_empty() else reicht
			if ist_st_r:
				nm = String(aus[(stich_nr - 1 if stich_nr > 0 else 0) % aus.size()])
			else:
				nm = String(aus[randi() % aus.size()])
			auf = float(kampf_info.get("kontakt", {}).get(nm, HELD_AUFSCHLAG))     # der Aufschlag des getauschten Hiebs, nicht des gewürfelten
		if nm in EINHAND_HIEBE:     # Aufschlag im Bild, mit dem die Ebene rechnet (werte.json form_je_art „t“)
			var fa: Dictionary = (Arena.form_figur(fighter).get("angriffe", {}) as Dictionary).get(nm, {})
			auf = float(fa.get("t", auf))
			winkel = deg_to_rad(float(fa.get("winkel", 0.0)))
		# 175 C (Chef 17.12., 08:15 „beides genau als Abwechslung“): mit dem Stab nur die Stabschläge, der Reihe nach; nennt die Ebene
		# welche als reichend, nur unter diesen
		var st: Array = stab_schlaege()
		if not st.is_empty():
			var st_r: Array = st.filter(func(x: Variant) -> bool: return x in reicht)
			var pool: Array = st_r if not st_r.is_empty() else st
			nm = String(pool[stab_nr % pool.size()])
			stab_nr += 1
			auf = float(kampf_info.get("kontakt", {}).get(nm, HELD_AUFSCHLAG))
		if (nd.get("t", {}) as Dictionary).has(nm):
			auf = float(nd["t"][nm])
		elif not daneben and (vor_ebene.get("tief", {}) as Dictionary).has(nm) and not nm in (vor_ebene.get("reicht", []) as Array):
			tief_wahl = vor_ebene["tief"][nm]
			auf = float(tief_wahl[1])
	elif fern_zauber() != "":
		# Offenbach (10) C: der Fernzauberer zaubert (regeln/zauber_gegner.json), der Reihe nach, ohne Vorstoß
		var zg := zauber_gegner()
		var zb: Array = (zg.get("bewegungen", []) as Array).filter(func(x: Variant) -> bool: return anim.has_animation(String(x)))
		nm = String(zb[zauber_nr % zb.size()])
		zauber_nr += 1
		auf = float((zg.get("los_s", {}) as Dictionary).get(nm, -1.0)) / maxf(float(tempo.get(nm, 1.0)), 0.1)
	elif _zweibeiner() and hieb.size() >= 3:
		var pr: bool = angesagt != null and String(angesagt.get("id", "")) == "paw" and pranke.size() >= 3 and anim.has_animation("Prankenhieb")
		nm = "Prankenhieb" if pr else gegner_hieb
		var h: Array = pranke if pr else hieb
		if nm != "Prankenhieb" and nm != "Hieb":
			h = [0.0, float(Arena.form_figur(fighter)["angriffe"][nm]["t"])]
		auf = float(h[1]) / maxf(float(tempo.get(nm, 1.0)), 0.1) + HIEB_VERZUG
	else:
		nm = "Sprungbiss" if leap and anim and anim.has_animation("Sprungbiss") else "Biss"
		if nm == "Biss" and bite.has("Bisskette") and anim and anim.has_animation("Bisskette"):
			biss_nr += 1
			if (biss_nr + hash(String(fighter.id))) % BISSKETTE_JE == 0:
				nm = "Bisskette"
		if bite.has(nm):
			auf = float(bite[nm][1])
		elif not (anim and anim.has_animation(nm)) and anim and anim.has_animation("Hieb"):
			nm = "Hieb"
	var bl: float = anim.get_animation(nm).length if anim and anim.has_animation(nm) else BLOW_MS / 1000.0
	if auf < 0.0:
		auf = bl * 0.42
	# 1000: aus der gehaltenen Lage beginnt der Hieb an der Stelle, die sie zeigt (die Axt ist schon oben)
	var oben := ausgeholt() and nm == "Hieb" and ausholer != null
	var t0: float = ausholer.stelle() if oben else 0.0
	if oben:
		ausholer.fest = true
		auf = maxf(0.0, auf - t0 / maxf(float(tempo.get("Hieb", 1.0)), 0.1))
		bl -= t0
	# 2188.4 Teil 2 (Chef 05.12., 19:46: „Ja, dann mach das so“, Vorstoß im Angriff): der Umriss der Ebene ist breiter als der Körper
	# (Arme, Schild), die Zähne sitzen hinter der Schnauzenspitze; darum stößt die Angriffsbewegung bis zum Aufschlag vor, bis Zähne oder
	# Klinge am Körper des Ziels sind (daneben knapp davor), und kehrt bis zu ihrem Ende auf den Punkt der Ebene zurück.
	# Vorstoß B (Chef 10.12., 06:09): wie weit, rechnet die Ebene aus der Körperform (ebene.gd vorstoss) und schreibt es je Bewegung in
	# den Schritt ([Treffer, daneben] in m in Blickrichtung); das Bild liest es nur
	var vor := Vector3.ZERO
	var weiten: Array = [] if nm.begins_with("Zauber") else vor_ebene.get(nm, vor_ebene.get("*", []))
	if not tief_wahl.is_empty() and weiten.size() >= 2:
		weiten = [float(tief_wahl[0]), weiten[1]]
	# 438a (Chef 11.12., 08:28: „Das ist aus Arena, Ebenenberechnung, Rechnung nicht aus Bildern“): nennt die Ebene zu diesem Angriff
	# die Abwehr des Ziels ([beim Treffer, daneben], ebene.gd vorstoss „wehr“), merkt sie sich der Angreifer; kampfort.gd lässt das
	# Ziel genau sie spielen. Ohne Angabe leer, dann wählt das Ziel wie bisher
	var ww: Dictionary = vor_ebene.get("wehr", {})
	ebene_wehr = ww.get(nm, ww.get("*", []))
	schlag_name = nm
	# beim Fehlschlag gilt der Ausgang der Regel (Meldung „fehl“); „daneben“ gibt es nicht (Chef 13.12., 12:20, DESIGN-KAMPF F10)
	if daneben and fehl_art != "":
		ebene_wehr = [String(ebene_wehr[0]) if ebene_wehr.size() >= 1 else "", String(ebene_wehr[1]) if ebene_wehr.size() >= 2 else "", fehl_art]
	if weiten.size() >= 2 and von != Vector3.INF:
		var g := rotation.y if is_nan(gier) else gier
		vor = Vector3(sin(g), 0.0, cos(g)) * float(weiten[1 if daneben else 0])
		# 438a: seitlicher Versatz des Vorstoßes beim Treffer, wie die Ebene ihn rechnet (ebene.gd vorstoss „seit“)
		var sv: Dictionary = vor_ebene.get("seit", {})
		if not tief_wahl.is_empty():
			sv = {nm: tief_wahl[2]}
		# Chef 21.12., 17:58: der enge Stich neben dem Kumpel geht den Versatz auch beim Fehlschlag („seit_immer“)
		if (not daneben or nm in (vor_ebene.get("seit_immer", []) as Array)) and sv.has(nm) and kampfort != null and kampfort.has_method("ebene_welt"):
			var s3: Vector3 = kampfort.ebene_welt(sv[nm]) - kampfort.ebene_welt(Vector2.ZERO)
			vor += Vector3(s3.x, 0.0, s3.z)
	_stoss_ziel = von + vor if von != Vector3.INF and vor.length() > 0.02 else Vector3.INF
	var nm_a := nm
	# Tiere gehen den Vorstoß mit Schritten hin und zurück (wolf_mess_438: der Rumpf gleitet nicht im Biss)
	var schritte := fighter.monster != null and not _zweibeiner() and vor.length() > 0.02 and von != Vector3.INF
	var t_hin_s := 0.0
	# Chef 12.12., 22:50 (im Biss darf die Körpermitte in den Umriss des Ziels): solange der Beißer in seinem Vorstoß ist, nennt er
	# sein Ziel (tests/wege_15894.gd nimmt genau das von „durch“ aus)
	var im_biss: bool = bite.has(nm) and vor.length() > 0.02
	tween.tween_callback(func() -> void: biss_vorstoss_gegen = other if im_biss else null)
	# 438a Teil 2 (Film 24, Tafel 06; Messung sturz_kampf_438a --nah: der Wolf stand im Biss 17° neben dem Blick der Ebene, weil er
	# mit seitlichem Versatz in Gehrichtung schaute; die Schnauze blieb 15 cm vor dem Körper im Schild): er geht den Vorstoß mit dem
	# Blick der Ebene, hin und zurück
	var gy := rotation.y if is_nan(gier) else gier
	if schritte:
		t_hin_s = float(_ebene_weg(von, gy, [von + vor], false, gy, [gy])[0])
		auf += t_hin_s
	# Oldenburg (Chef 16.12., 12:54 „148 ja“): steht der Held am Rand der Reichweite, nennt die Ebene, wie weit er im Schlag an seinen
	# Platz herantritt („heran“, ebene.gd _vorstoss_in); dieses Stück geht er mit Schritten hin, den Rest stößt er im Schlag vor, danach
	# geht er dasselbe Stück zurück auf den Punkt der Ebene
	var basis := von
	var heran_m := float(vor_ebene.get("heran", 0.0))
	if not schritte and fighter.monster == null and heran_m > Arena.GLEICH and vor.length() > 0.02 and von != Vector3.INF \
			and Vector3(sin(gy), 0.0, cos(gy)).dot(vor) > Arena.GLEICH:
		basis = von + Vector3(sin(gy), 0.0, cos(gy)) * minf(heran_m, Vector3(sin(gy), 0.0, cos(gy)).dot(vor))
		t_hin_s = float(_ebene_weg(von, gy, [basis], false, gy, [gy])[0])
		auf += t_hin_s
	_vor_hin_s = t_hin_s
	tween.tween_callback(func() -> void:
		gang = "hieb"
		if oben and ausholer != null and ausholer.an:
			_play("Hieb", 0.0)
			anim.seek(t0, true)
			ausholer.aus_sofort()
			schlag_kommt = false
		else:
			if ausgeholt() and nm_a in ["Hieb2", "Hieb3", "Stich"]:     # (10) er hielt die Waffe zum Hieb oben, schlägt aber enger zu
				ausholer.weicht()
				schlag_kommt = false
			var bl_s: Dictionary = _waffen_stopp_regel().get("schlag_blende_s", {})
			_play(nm_a, float(bl_s.get(nm_a, bl_s.get("*", 0.0)))))
	if schritte:
		tween.tween_interval(bl)
		bl += t_hin_s + float(_ebene_weg(von + vor, gy, [von], true, gy)[0])
	elif vor.length() > 0.02 and von != Vector3.INF:
		var t_hin := clampf(auf - t_hin_s, 0.1, bl)
		var t_zur := maxf(bl - t_hin, VORSTOSS_ZURUECK_S)
		if fighter.monster == null and _ist_speer():
			var v_basis := basis
			var v_ziel := von + vor
			_vor_basis = v_basis
			_vor_ziel = v_ziel
			_vor_u = 0.0
			_vor_halt_lock = false
			_vor_zur_aktiv = false
			_speer_akt_off = Vector3.ZERO
			tween.tween_callback(func() -> void:
				_vor_aktiv = true
				_vor_basis = v_basis
				_vor_ziel = v_ziel
				_vor_u = 0.0
				_vor_halt_lock = false
				_vor_zur_aktiv = false
				_speer_akt_off = Vector3.ZERO)
			tween.tween_method(_vor_setzen_hin, 0.0, 1.0, t_hin).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			if winkel != 0.0:
				tween.parallel().tween_property(self, "rotation:y", winkel, t_hin).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tween.tween_method(_vor_setzen_zur, 1.0, 0.0, t_zur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			if winkel != 0.0:
				tween.parallel().tween_property(self, "rotation:y", -winkel, t_zur).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tween.tween_callback(func() -> void:
				if not _stopp.is_empty() and String(_stopp.get("speer_z_phase", "")) == "auszug":
					return
				_vor_aktiv = false
				_vor_halt_lock = false
				_vor_zur_aktiv = false
				_speer_akt_off = Vector3.ZERO
				position = v_basis)
		else:
			tween.tween_property(self, "position", von + vor, t_hin).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			if winkel != 0.0:
				tween.parallel().tween_property(self, "rotation:y", winkel, t_hin).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tween.tween_property(self, "position", basis, t_zur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			if winkel != 0.0:
				tween.parallel().tween_property(self, "rotation:y", -winkel, t_zur).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		bl = t_hin + t_zur
		if basis != von:
			bl += t_hin_s + float(_ebene_weg(basis, gy, [von], true, gy)[0])
	elif winkel != 0.0:
		var t_auf := clampf(auf, 0.1, maxf(bl - 0.1, 0.1))
		tween.tween_property(self, "rotation:y", winkel, t_auf).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "rotation:y", -winkel, maxf(bl - t_auf, 0.1)).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		tween.tween_interval(bl)
	tween.tween_callback(func() -> void: biss_vorstoss_gegen = null)
	return [bl, auf]


var _biss_halt := false     # 438a Teil 2: nach einem Biss hält er die genannte Abwehr, bis der Beißer zurück ist
var _biss_ruck := false     # 438a Teil 2: dieser Treffer ist ein Biss mit Ruck (hurt zuckt dann nicht aus der Abwehr)
var _neig_tw: Tween

## 438a Teil 2 (sturz_kampf_438a --nah: in der Trefferbewegung kippte der Held 15 cm in die Schnauze des Wolfs): wird ein Held
## gebissen und fällt nicht, ruckt sein Modell beim Aufschlag ein Stück vom Beißer ([von], Welt) weg und kehrt zurück; sein Punkt bleibt
## Ärger 13.12. (Sokrates 13.12., 19:40, Weg A; Chef 11.12., 08:26 „die Ebene rechnet, das Bild zeigt nur“): der Ruck begann beim
## Aufschlag, bei kurzem Vorstoß bevor die Schnauze am Körper war (Saat 3, Grimmzahn von der Seite: die Schnauze erreichte den Körper
## der Ebene, der Held war im Bild 0,14 bis 0,28 m weg). Er wartet darum nach dem Aufschlag auf die Berührung ([beisser]
## schnauze_luecke höchstens biss_ruck.kontakt_m) oder bis die Schnauze wieder zurückgeht, längstens biss_ruck.warte_s
func ruckt_vom_biss(lands_ms: int, von: Vector3, beisser: Variant = null) -> void:
	var d: Dictionary = sturz_regel.get("biss_ruck", {})
	var m := float(d.get("weg_m", 0.0))
	if m <= 0.0 or model == null or von == Vector3.INF:
		return
	_biss_ruck = true
	await get_tree().create_timer(lands_ms / 1000.0).timeout
	if beisser != null and is_instance_valid(beisser) and beisser.has_method("schnauze_luecke"):
		var grenze := float(d.get("kontakt_m", 0.0))
		var bis := float(d.get("warte_s", 0.0))
		var alt := INF
		while bis > 0.0 and is_instance_valid(beisser):
			var l: float = beisser.schnauze_luecke(self)
			if l <= grenze or l > alt + Arena.GLEICH:
				break
			alt = l
			await get_tree().process_frame
			bis -= get_process_delta_time()
		if is_instance_valid(beisser):
			von = beisser.global_position
	if liegt_lage != "" or down or not is_instance_valid(model) or stoss_off != Vector3.ZERO:
		return
	var weg: Vector3 = (global_position - von) * Vector3(1, 0, 1)
	if weg.length() < 0.01:
		return
	var lokal: Vector3 = global_transform.basis.orthonormalized().inverse() * weg.normalized() * m
	_stoss_tw(lokal, float(d.get("hin_s", 0.1)))
	# Film 32 (zwei Prüfer, Sokrates 13.12., 10:13: der Streifer las sich als abgewehrt, „ein kurzes Zucken des Helden“): der
	# Oberkörper zuckt dazu vom Beißer weg (zuck_grad) und richtet sich gleich wieder auf
	var zg := float(d.get("zuck_grad", 0.0))
	if zg > 0.0:
		var achse := Vector3.UP.cross(lokal.normalized()).normalized()
		if _neig_tw and _neig_tw.is_running():
			_neig_tw.custom_step(100.0)
		var b0: Basis = model.basis
		var neig := func(a: float) -> void:
			if is_instance_valid(model):
				model.basis = Basis(achse, a) * b0
		_neig_tw = create_tween()
		_neig_tw.tween_method(neig, 0.0, deg_to_rad(zg), float(d.get("hin_s", 0.1))).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_neig_tw.tween_method(neig, deg_to_rad(zg), 0.0, float(d.get("zuck_zurueck_s", 0.3))).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(float(d.get("hin_s", 0.1)) + float(d.get("halt_s", 0.3))).timeout
	if liegt_lage == "" and not down and is_instance_valid(model) and stoss_off.is_equal_approx(lokal):
		_stoss_tw(Vector3.ZERO, float(d.get("zurueck_s", 0.3)))


const VORSTOSS_ZURUECK_S := 0.25


## 403 (M Perikles: „Held gleitet im Kampf, Fehler“): der Kaufheld geht (weiter als RUN_FROM: rennt) im Tempo seiner Schritte bis
## in Waffenreichweite vor den Rand des Ziels (HeldFigur: gehen_m_je_s, rennen_m_je_s), schlägt dort im Stand (Hieb, Aufschlag bei
## HELD_AUFSCHLAG) und geht rückwärts heim (_back_home); vorher glitt er während des Hiebs bis zu zwei Meter ohne Schritt heran.
const HELD_LUFT := 0.3
const HELD_AUFSCHLAG := 0.37     # kampf.py Hieb: Aufschlag 0,37 s
## 824 (angriff_562, Lauf 42707518605: der Held ohne Schild ging nach dem Hieb 1,9 m in 0,5 s rückwärts heim, 3,8 m/s mit
## Sinuskurve, die Bewegung lief höchstens 1,6-fach mit (_schritt_sync), der stehende Fuß rutschte 2 m/s): rückwärts im Schritttempo
## des Gehens, gleichmäßig, wie mit Schild seit 562
const HELD_ZURUECK := 1.0

## Führt der Held einen Stab? Dann ruht er in Stehen, den Stab senkrecht (kampf.py hat Kampfstehen für die Klinge gebaut)
func _stab() -> bool:
	var w = _in_hand() if fighter.monster == null else null     # 999: der Stab, den er gerade führt
	return w != null and not bool(w.ranged) and String(w.id) in STAFFS


func _held_mps(nm: String) -> float:
	if nm.begins_with("SS_") and float(kampf_info.get("tempo", {}).get(nm, 0.0)) > 0.1:     # 406: aus held_kampf.py, am Fuß gemessen
		return float(kampf_info["tempo"][nm]) * ss_f
	var v: float = float(model.get_meta("rennen_m_je_s" if nm == "Rennen" else "gehen_m_je_s", 0.0))
	return v if v > 0.1 else (WALK_MPS * 2.0 if nm == "Rennen" else WALK_MPS)


## 406.2: Gehen zum Angriff so viel schneller als das Gehen des Satzes (Bewegung und Weg). 562 (Chef 04.11., 17:02: „völlig im
## Schlaf-Tabletten-Modus … gleiten sie nach dem Angriff doch relativ flott zurück“; Lauf 266 SS TEMPO: vor 0,67, rückwärts 0,75 m/s):
## mit 1,3 ging er 0,87 m/s hin, zurück im Mittel 1,75 m/s mit Sinuskurve (Spitze 2,7 m/s bei gleichem Schritttempo: Gleiten).
## Jetzt hin 1,34 und zurück 1,5 m/s, je Schritte im Tempo des Wegs (Füße stehen), zurück ohne Kurve
const ANGRIFF_GANG := 2.0
const VERFEHLT_M := 0.3
const NIEDRIG_M := 0.8          # 595: Ziel mit dem Rücken so tief (Egel 0,27, Ratte 0,56, Schnecke 0,69 m): Hieb nach Zielhöhe
const HIEB_VOR := 0.12
const HIEB_ZURUECK_M := 0.3
const HIEB_TIEF := 0.02           # 709: so tief dringt die Klinge beim Treffer in den Körper (Kapseln)
const HIEB_KOERPER_LUFT := 0.02   # 709: Körper und Schild bleiben im ganzen Hieb so weit vor dem Körper des Ziels (E3)
const BISS_UMRISS := 0.03         # 709: so viel Luft hält der Umriss des Tiers am Bissplatz zu allen (wolf_mess_438: 5 cm tief erlaubt)
const BISS_LUFT := 0.05           # 709: Körper und Schnauze bleiben so weit vor Körper und Schild des Ziels (wolf_mess_438: 4 cm im Schild)
const BISS_TIEF := 0.01           # 709: so tief fasst die Schnauze beim Treffer in den Körper (Kapseln; wolf_mess_438 erlaubt 3 cm)
const BISS_DANEBEN := 0.12        # 1284: daneben schnappen die Zähne so weit vor Körper oder Schild zu (sichtbar knapp, kein Luftbiss)
const BISS_KLEIN_M := 0.7         # 1284: kleiner als das (Oberkante; Kaufratte 0,52 m, Wolf Schulter 0,8 m) beißt daneben knapp vorbei
const NACH_T := 0.2               # 709: so lange nach dem Aufschlag beginnt der „zweite Schwung“ (hieb_plan [4])
const NACH_LUFT := 0.12           # 709: so weit bleibt die Waffe danach vom Ziel (der Getroffene zuckt bis 0,1 m vor)
const HIEB_VERZUG := 0.05         # 709: der Hieb beginnt mit Überblendung (0,08 s) ein Bild nach dem Aufruf; so viel später der Aufschlag
func _held_schlag(other, weiter := 0.0) -> int:
	var to: Vector3 = other.position
	# 717.1 A (Chef 09.11., 09:03; F8): rückt das Ziel noch zurecht, geht der Held zu dem Platz, an dem es ankommt (er wartet nur auf
	# sein eigenes Ziel, nicht auf die anderen)
	var ziel_bei := Vector3.INF
	if other.unterwegs() and not other.bahn.is_empty():
		ziel_bei = other.bahn[other.bahn.size() - 1]
		to = Vector3(ziel_bei.x, to.y, ziel_bei.z)
	var flat := Vector3(to.x - position.x, 0.0, to.z - position.z)
	var stand: float = HERO_R + other.body_r() + HERO_REACH + (HIEB_VOR if _ss() else 0.0)
	var stand_voll := stand
	# 438 (wolf_mess_438: beim Hieb stand der Held 2 cm vor dem Wolfskopf, der Kreis body_r() kennt den langen Kopf nicht): nie
	# näher als HELD_LUFT vor dem Umriss des Ziels in Laufrichtung
	if flat.length() > 0.01:
		var d := flat.normalized()
		var t := stand
		# 438 (wolf_mess_438, Kämpfer: Schild 14 cm im Kopf des kauernden Wolfs): der eigene Rand mit Schild und Klinge, nicht der Kreis
		var eigen := maxf(HERO_R, vorne(d))
		# 438 (wolf_mess_438, Kämpfer 58,9 s: Langschwert beim Hieb 6–11 cm im Kopf des Wolfs): der Hieb aus Sword & Shield holt
		# weiter aus als die Ruhehaltung, die vorne() misst
		if _ss():
			eigen += HIEB_VOR
		while t < flat.length() and other.clearance(to - d * t, ziel_bei) < eigen + HELD_LUFT + weiter:
			t += 0.05
		stand_voll = t
		stand = minf(t, flat.length())
	# 406: mit Schild einer der drei Schwerthiebe des Satzes, Aufschlag wie gemessen (held_kampf.py „kontakt“)
	var hn := "Hieb"
	var auf := HELD_AUFSCHLAG
	var hiebe: Array = ["Hieb"]
	if _ss():
		hiebe = ["SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3"].filter(func(x): return anim.has_animation(x))
		if not hiebe.is_empty():
			hn = hiebe[randi() % hiebe.size()]
			auf = float(kampf_info.get("kontakt", {}).get(hn, HELD_AUFSCHLAG))
	# 595 (Chef 11.11., 20:09, wiederholt: „der eine … kein Schild … steckt ja immer oben drüber … der mit Schwert und Schild schlägt
	# manchmal von oben nach unten … aber manchmal schlägt er auch einfach drüber“; treffhoehe_595, Egel 0,27 m hoch: tiefster Punkt der
	# Klinge im Hieb ohne Schild 0,80 m, mit Schild SS_SwordAttack1 0,61, 3 0,33, nur 2 0,13 m, und der 0,32 m rechts neben der Mitte):
	# gegen ein niedriges Ziel nur, was hinunterreicht, für jeden, nach der Höhe des Ziels; der Held tritt so weit seitlich, dass der
	# tiefste Punkt der Klinge auf die Mitte des Ziels fällt. Ohne Schild zählen die Schwerthiebe des Satzes mit, wenn er sie hat
	var seit := 0.0
	var ruecken := INF
	if other.has_method("niedrig") and other.niedrig() and not _hieb_bahn(hn).is_empty():
		ruecken = -INF
		for c in (other.koerper_ruhe() if other.has_method("koerper_ruhe") else other.koerper()):
			ruecken = maxf(ruecken, maxf((c[0] as Vector3).y, (c[1] as Vector3).y) + float(c[2]))
		ruecken -= other.position.y
	if ruecken <= NIEDRIG_M:
		var reicht := func(h): return _landepunkt(h).y <= ruecken - HIEB_TIEF
		var tief_genug: Array = hiebe.filter(reicht)
		if tief_genug.is_empty() and not _ss():
			tief_genug = ["SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3"].filter(func(x): return anim.has_animation(x) and reicht.call(x))
		if tief_genug.is_empty():
			var alle: Array = hiebe + ["SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3"].filter(func(x): return anim.has_animation(x) and not x in hiebe)
			alle.sort_custom(func(a1, b1): return _landepunkt(a1).y < _landepunkt(b1).y)
			tief_genug = alle.slice(0, 1)
		hiebe = tief_genug
		hn = hiebe[randi() % hiebe.size()]
		auf = float(kampf_info.get("kontakt", {}).get(hn, HELD_AUFSCHLAG))
		seit = _landepunkt(hn).x
	# 709 (Chef 08.11., 21:36: „dass die Angriffe so sind, dass sie den Gegner treffen“; treffen_709: die Klinge blieb beim Treffer
	# 0,1–1 m vor dem Körper, der Aufschlag lag bis 3 Bilder neben ihrem nächsten Punkt): der Stand nach dem Weg der Klinge durch
	# den Hieb gegen den Körper des Ziels; beim Treffer dringt sie HIEB_TIEF ein, daneben bleibt sie [weiter] davor. Der Aufschlag
	# ist der Augenblick, in dem sie ihm am nächsten ist. Körper und Schild in Ruhe bleiben HIEB_KOERPER_LUFT vor dem Umriss; ein
	# Hieb, der das Ziel von dort nicht erreicht (flach über die Schnecke), wird nicht gewählt, solange ein anderer es erreicht
	if flat.length() > 0.01 and not _hieb_bahn(hn).is_empty():
		var us := Time.get_ticks_usec()
		var d := flat.normalized()
		var ziel: Array = other.koerper_ruhe() if other.has_method("koerper_ruhe") else other.koerper()
		if ziel_bei != Vector3.INF:
			var v := Vector3(ziel_bei.x - other.position.x, 0.0, ziel_bei.z - other.position.z)
			ziel = ziel.map(func(c): return [c[0] + v, c[1] + v, c[2]])
		var soll: float = weiter if weiter > 0.0 else -HIEB_TIEF
		# erst der gewürfelte Hieb; erreicht er das Ziel nicht, ohne dass Körper oder Schild hineingehen, ein anderer, sonst der weiteste
		var nied: bool = seit != 0.0
		var plan: Array = _hieb_plan_merk(hn, other, ziel, to, d, soll, seit)
		var plaene := {hn: plan}
		# 709 (wolf_mess_438 Kämpfer 84,3 s: SS_SwordAttack2 schwingt zweimal, der getroffene Wolf zuckt in „Treffer“ nach vorn, der
		# zweite Schwung fuhr 0,12 m in ihn): ein Hieb, dessen zweiter Schwung dem Ziel nach dem Aufschlag noch NACH_LUFT nahe kommt,
		# nur, wenn keiner der anderen sauber trifft
		var wert := func(pl: Array) -> float:
			return minf(pl[2] - pl[3] + 0.02, 0.0) + (0.0 if pl.size() < 5 or pl[4] >= NACH_LUFT else -0.5)
		if wert.call(plan) < 0.0:
			var rest: Array = hiebe.filter(func(h): return h != hn)
			rest.shuffle()
			var best: String = hn
			for h in rest:
				plaene[h] = _hieb_plan_merk(h, other, ziel, to, d, soll, _landepunkt(h).x if nied else 0.0)
				if wert.call(plaene[h]) > wert.call(plaene[best]):
					best = h
				if wert.call(plaene[h]) >= 0.0:
					break
			hn = best
			plan = plaene[hn]
			if nied:
				seit = _landepunkt(hn).x
		stand_voll = plan[0]
		stand = minf(stand_voll, flat.length())
		auf = float(plan[1]) / maxf(float(tempo.get(hn, 1.0)), 0.1) + HIEB_VERZUG
		if OS.get_environment("SCHAU_709") != "":
			print("709 Ziel %s: pos %s glob %s heim %s; gang %s, tween %s, bahn %d, heim %.2f m weg" % [other.fighter.id, other.position, other.global_position, other.home, other.gang, other.tween != null and other.tween.is_running(), other.bahn.size(), Vector2(other.home.x - other.position.x, other.home.z - other.position.z).length()])
			print("709 Hieb %s %s an %s: Stand %.2f (Klinge %.2f, Körper %.2f), Abstand jetzt %.2f, Aufschlag %.2f s, %d µs, Pläne %d" % [fighter.id, hn, other.fighter.id, plan[0], plan[2], plan[3], flat.length(), auf, Time.get_ticks_usec() - us, plaene.size()])
	var start := position + flat.normalized() * maxf(0.0, flat.length() - stand) if flat.length() > 0.01 else position
	# 595: seitlich so weit, dass der tiefste Punkt der Klinge auf die Mitte des niedrigen Ziels fällt; der Blick bleibt zum Ziel parallel
	var blick: Vector3 = to - start
	if seit != 0.0 and flat.length() > 0.01:
		blick = flat.normalized()
		start -= Basis(Vector3.UP, atan2(blick.x, blick.z)) * Vector3(seit, 0.0, 0.0)
	# 717 C (wolf_mess_438: der abgesetzte Wolf stand dort, wo der Held zum Hieb auf einen anderen hintrat, 22 cm ineinander): steht am
	# Platz des Hiebs ein anderer, tritt der Held seitlich versetzt an das Ziel heran
	# 1589.4 (Chef 25.11., 09:55): der Held steht nicht im Umriss seines Ziels (Kapsel; seitlich versetzt am niedrigen, langen Ziel
	# stand er sonst bis 0,39 m in der Säureschnecke): so weit zurück, bis die Kapseln frei sind
	if flat.length() > 0.01:
		var zk: Array = other.umriss_kapsel()
		var zur := flat.normalized()
		for i in 40:
			if Arena.kapsel_abstand(kapsel_bei(Vector2(start.x, start.z), rotation.y), zk) >= 0.0:
				break
			start -= zur * 0.05
	# 1589.4 (F1, Versperren): auch der Weg dorthin frei nach den Kapseln der Arena (nicht durch einen anderen hindurch)
	# 1589.4 (Sokrates 25.11., 23:22 zu Ü28 (1), F10): findet er auch dort keinen freien Platz, wartet er ohne Hieb, wo er steht, wie der
	# Wolf (ohne_biss); nie durch einen Körper, nie zu kurz
	var ohne_hieb := false
	if flat.length() > 0.01 and not (_stand_frei(start, other) and _arena_biss(start, flat.normalized(), other) and _am_ziel_vorbei(start, other)):
		ohne_hieb = true
		var off := start - to
		for w in [25.0, -25.0, 50.0, -50.0, 75.0, -75.0]:
			var p2 := to + off.rotated(Vector3.UP, deg_to_rad(w))
			# auch dort nicht im Umriss des Ziels (wege_15894 25.11.: um die Mitte der langen Säureschnecke gedreht stand er 0,39 m darin)
			var y2 := atan2((to - p2).x, (to - p2).z)
			if _stand_frei(p2, other) and _arena_biss(p2, (to - p2).normalized(), other) \
					and Arena.kapsel_abstand(kapsel_bei(Vector2(p2.x, p2.z), y2), other.umriss_kapsel()) >= 0.0 and _am_ziel_vorbei(p2, other):
				start = p2
				ohne_hieb = false
				break
		if ohne_hieb:
			start = position
	if OS.get_environment("SCHAU_HIEB") != "":
		print("1589.4 Hieb %s an %s: von %s nach %s, vorbei %s, ohne Hieb %s, Ziel-Kapsel %s, andere %s" % [fighter.id, other.fighter.id, position, start, _am_ziel_vorbei(start, other), ohne_hieb, other.umriss_kapsel(), _kreise(other)])
	var y_bis: float = rotation.y if is_nan(blick_soll) else blick_soll     # 2199-Ü10: Blick vor dem Hieb (nach Weg)
	if tween and tween.is_running():
		tween.kill()
	_vor_aktiv = false
	_vor_halt_lock = false
	_vor_zur_aktiv = false
	_speer_akt_off = Vector3.ZERO
	tween = create_tween()
	gang = "hin"
	var t_run := 0.0
	var run := position.distance_to(start)
	if run > 0.12:
		var via := position     # 1589.4: gerade Strecke, kein Umweg
		var pts := [start] if via == position else [via, start]
		var way := run if via == position else position.distance_to(via) + via.distance_to(start)
		# 406 c (Chef 01.11., 20:2x, Film 406: der Stabkämpfer ist „zum Wolfangriff … eher hingehoppelt … Er sollte einfach hingehen“):
		# mit Stab geht der Held zum Ziel, auch weiter als RUN_FROM (das Rennen mit Schild aus Sword & Shield ist für die Klinge gemacht)
		var gn := _gang_ss("Rennen" if way > RUN_FROM and anim.has_animation("Rennen") and not _stab() else "Gehen")
		# 406.2 (Chef 03.11., 06:59, Schildfilm: „das Rennen … ist ein Gehopse nach vorne. Also bitte dann beim Angriff nicht rennen,
		# sondern gehen … ein bisschen schneller gehen“): mit Schild geht der Held zum Angriff, Bewegung und Weg um ANGRIFF_GANG schneller
		# (beide gleich, sonst rutschen die Füße)
		var gf := 1.0
		# 682 (Chef 08.11., 16:22: „wenn der Held jetzt mal flotter hinginge“; t270, 20:50: „Ich gehe wieder auf die Wölfe zu, als
		# ob ich in die Hose gemacht hätte“): der geduckte Kampfgang aus Sword & Shield, doppelt so schnell gespielt, trippelte mit
		# 1,4 m/s. Jetzt aufrecht im Schritt wie auf der Karte, den Schild oben (_angriff_gang, 2,13 m/s)
		if _ss() and anim.has_animation("Angriff_Gehen"):
			gn = "Angriff_Gehen"
		elif _ss() and anim.has_animation("SS_WalkForward"):
			gn = "SS_WalkForward"
			gf = ANGRIFF_GANG
		var von := position
		var blick_vor: float = y_bis
		for q in pts:
			var a: Vector3 = q - von
			# 2179 (wege_15894 quer: aus der Ruhe zum Feind stand das neue Ziel bis 150° neben dem Blick, im Gehen drehte er zu spät):
			# erst mit der Drehbewegung zum Weg, im Tempo der weichen Drehung (PARTEI_DREH_VOR_DPS), dann los; die Zeit zählt zum Anlauf
			var ya := atan2(a.x, a.z)
			var dz := absf(angle_difference(blick_vor, ya))
			if dz > deg_to_rad(Arena.QUER_GRAD) * 0.8:
				var t_d := rad_to_deg(dz) / PARTEI_DREH_VOR_DPS
				tween.tween_callback(func(): _drehe_vor(a, t_d))
				tween.tween_interval(t_d)
				t_run += t_d
			blick_vor = ya
			y_bis = ya
			tween.tween_callback(func():
				_face(a)
				_play(gn, 0.12)
				if gf != 1.0:
					anim.play(gn, 0.12, float(tempo.get(gn, 1.0)) * gf))
			var t: float = von.distance_to(q) / (_held_mps(gn) * gf)
			tween.tween_property(self, "position", q, t)
			t_run += t
			von = q
	# 438 (wolf_mess_438, Kämpfer 59,4 s: Gegenschlag aus dem Stand, der Wolf stand zum Biss so nah, dass das Langschwert 11 cm
	# in seinen Kopf fuhr): steht das Ziel näher als die Reichweite des Hiebs, erst ein kurzer Schritt zurück mit erhobenem Schild
	elif not ohne_hieb and flat.length() > 0.01 and flat.length() < stand_voll - 0.03 and _ss() and anim.has_animation("SS_WalkBackwards"):
		var d0 := flat.normalized()
		var zur := position - d0 * minf(stand_voll - flat.length(), HIEB_ZURUECK_M)
		if _seg_gap(position, zur, other) >= 0.0:
			var tz: float = position.distance_to(zur) / maxf(_held_mps("SS_WalkBackwards"), 0.3)
			y_bis = atan2(d0.x, d0.z)
			tween.tween_callback(func(): _face(d0); _play("SS_WalkBackwards", 0.08))
			tween.tween_property(self, "position", zur, tz)
			t_run += tz
			start = zur
	var hn_spiel: String = hn if not ohne_hieb else ("SS_IdleCombat" if anim.has_animation("SS_IdleCombat") else "Stehen")
	var bl: float = anim.get_animation(hn).length if anim.has_animation(hn) else BLOW_MS / 1000.0
	# 682 (schild_406: aus dem Gehen mitten im Schritt in den Hieb schob die Überblendung den Schild 7 cm ins Bein): am Ziel erst kurz
	# in die Kampfhaltung, dann der Hieb
	if t_run > 0.0 and anim.has_animation("Angriff_Gehen") and anim.has_animation("SS_IdleCombat"):
		tween.tween_callback(func(): _play("SS_IdleCombat", 0.1))
		tween.tween_interval(0.12)
		t_run += 0.12
	# 2199-Ü10 (1) (Chef 03.12., 07:28 zu „Gruppe bei Hieb, Zauber, Parade: Drehen mit Schritten, Zug darf länger dauern“): steht der
	# Hieb mehr als PARTEI_WENDE_MIN neben dem Blick, erst die Wende mit Schritten (_drehe_vor, wie vor dem Losgehen), dann der Hieb;
	# vorher drehte _face den Rumpf mit PARTEI_DREH_DPS (12° je Bild) in den Hieb hinein
	var dz_h := absf(angle_difference(y_bis, atan2(blick.x, blick.z)))
	if dz_h > deg_to_rad(PARTEI_WENDE_MIN) and _wende_da():
		var t_h := maxf(rad_to_deg(dz_h) / PARTEI_DREH_VOR_DPS, PARTEI_WENDE_MIN_S)
		var bl_h := blick
		tween.tween_callback(func(): _drehe_vor(bl_h, t_h))
		tween.tween_interval(t_h)
		t_run += t_h
	var ziel_ort: Vector3 = other.position
	var klein_h := dz_h <= deg_to_rad(PARTEI_WENDE_MIN) and _wende_da()     # 2199-Ü10: kleiner Rest, der Rumpf bleibt
	tween.tween_callback(func():
		gang = "hieb" if not ohne_hieb else ""
		if not klein_h:
			_face(blick)
		_play(hn_spiel, 0.08)
		if OS.get_environment("SCHAU_709") != "":
			print("709 Hieb los %s: ich %s, Ziel %s (bei Plan %s, start %s), Stand %.2f (geplant %.2f), Ziel ging %.2f m, steht jetzt %s" % [fighter.id, position, other.position, ziel_ort, start, Vector2(position.x - other.position.x, position.z - other.position.z).length(), stand_voll, Vector2(other.position.x - ziel_ort.x, other.position.z - ziel_ort.z).length(), String(other.anim.current_animation) if other.anim else ""]))
	tween.tween_interval(bl)
	var heim := start.distance_to(home)
	var back_mps := _held_mps("Gehen") * HELD_ZURUECK
	if _gang_ss("Zurück") == "SS_WalkBackwards":
		back_mps = _held_mps("SS_WalkBackwards") * ANGRIFF_GANG     # 562: zurück im Schritt wie hin
	var back := maxf(HERO_BACK_S, heim / back_mps)
	tween.tween_callback(func(): _back_home(back, other))
	if other.has_method("halt_fuer_hieb"):
		other.halt_fuer_hieb(int((t_run + bl + 0.2) * 1000.0))     # 900: bis zum Ende des Hiebs (im selben Bild wie der Plan)
	busy_ms = int((t_run + bl + back) * 1000.0)
	if OS.get_environment("SCHAU_932") != "":     # 932 (784 A, F9: Held höchstens 2,4 s): woraus sein Zug besteht, gemessen im Bau (sollbild_784)
		print("932 Held %s: hin %.2f m in %.2f s, Hieb %s %.2f s, heim %.2f m in %.2f s, zusammen %.2f s" % [fighter.id, position.distance_to(start), t_run, hn, bl, heim, back, t_run + bl + back])
	anlauf_ms = 0
	return int((t_run + auf) * 1000.0 / 0.42)


## Rückweg der Heldin: rückwärts, ohne Umdrehen (beim Umdrehen sah man Brust und Schildinnenseite: „andere Ausrüstung“, Helfer
## Lauf 126), mit Gehen rückwärts statt Gleiten (Prüfer Runde 3b), um die anderen herum
func _back_home(back: float, skip) -> void:
	var from := position
	var way := from.distance_to(home)     # 1589.4: gerade Strecke, kein Umweg
	# 562: mit Schild gleichmäßig (die Schritte laufen in einem Tempo; eine Kurve im Weg ließ die Füße in der Mitte gleiten)
	var gleich := false
	if anim and _gang_ss("Zurück") == "SS_WalkBackwards" and way > 0.2:
		# 406: mit Schild rückwärts wie der Satz (Schild bleibt oben), im Tempo seiner Schritte
		var bl_bw := 0.12
		if fighter.monster == null and _ist_speer() and float(_speer_aufricht_dur) > 0.0:
			bl_bw = maxf(bl_bw, float(_speer_stich_cfg().get("aufricht_blende_s", 0.55)))
		anim.play("SS_WalkBackwards", bl_bw, clampf(way / back / _held_mps("SS_WalkBackwards"), 1.0, WALK_MAX))
		gleich = true
	elif anim and anim.has_animation("Gehen") and way > 0.2:
		_guard(true)
		anim.play("Gehen", 0.12, -clampf(way / back / (_held_mps("Gehen") if kauf else WALK_MPS), 1.0, WALK_MAX))
		gleich = kauf     # 824: der Kaufheld ohne Schild ebenso gleichmäßig (Schritte im Tempo des Wegs)
	tween = create_tween()
	var kurve := Tween.TRANS_LINEAR if gleich else Tween.TRANS_SINE
	tween.tween_property(self, "position", home, back).set_trans(kurve).set_ease(Tween.EASE_IN_OUT)
	# 1589.4 (F2; wege_15894 25.11.: vom seitlichen Platz am Wolf ging der Held 134° neben dem Blick heim): rückwärts mit dem Rücken
	# zum Weg (Arena.blick_beim_gehen), beim Losgehen gedreht
	var wh := Vector2(home.x - from.x, home.z - from.z)
	if way > 0.2:
		var bh := Arena.blick_beim_gehen(wh, true)
		var dz := wrapf(atan2(bh.x, bh.y) - rotation.y, -PI, PI)
		if absf(rad_to_deg(dz)) > Arena.QUER_GRAD:
			# 2179 (blick_2179 ohne Kaufheld: bei kurzem Heimweg drehte die Söldnerin bis 63° in einem Bild): die Partei nie schneller als
			# PARTEI_DREH_DPS, auch wenn die Drehung dann länger dauert als der Weg
			var t_dz := absf(rad_to_deg(dz)) / PARTEI_DREH_DPS if fighter.monster == null else minf(back, absf(rad_to_deg(dz)) / _turn_dps())
			tween.parallel().tween_property(self, "rotation:y", rotation.y + dz, t_dz)
	tween.tween_callback(func(): _guard(false); _face(); _idle())


## 399.2 (umweg_399: ohne Wurzelweg lief das Tier nach dem Biss gerade heim, durch den stehenden Nachbarn, bis −0,92 m): heim um
## die anderen herum wie die Heldin, den Umweg erst beim Losgehen gerechnet
func _tier_heim(back: float, skip, absetzen := true) -> void:
	gang = "zurück"
	var from := position
	# 717 C: ein Stück zurück (ABSETZEN), dann stehen; in die Reihe mit dem eigenen Zug
	if absetzen and _bleib_717():
		# 1589.4 (DESIGN-GEGNER.md 5): vom Ziel weg (Arena.absetzen; ohne Ziel vom nächsten Feind), nicht zum Platz hin
		var f2 := Vector2(from.x, from.z)
		var zum := Vector2(skip.position.x, skip.position.z) if skip != null and is_instance_valid(skip) else f2 + _zum_feind(from)
		var kreise := _kreise(skip)
		var r := umriss_r()
		var z2 := Arena.absetzen(f2, zum, ABSETZEN * _scale(), String(fighter.monster.get("id", "")),
				func(q: Vector2) -> bool: return Arena.strecke_frei(f2, q, weg_laenge(), r, kreise, kapsel_am_ziel(q)))
		var ziel := Vector3(z2.x, from.y, z2.y)
		# 2046 (wege_15894 ohne Kaufmodelle: Wolf 120° neben dem Blick, Goblin 103° vom Helden weg): wie mit Wurzelweg (_bite) das
		# Gesicht zu dem, von dem er sich absetzt
		_face(Vector3(zum.x - f2.x, 0.0, zum.y - f2.y))
		tween = create_tween()
		tween.tween_property(self, "position", ziel, minf(back, 0.4)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_callback(func(): _face(); _idle())
		return
	tween = create_tween()
	# 717 (F7): auch ein Tier ohne Wurzelweg geht heim mit dem Gesicht zum Gegner, außer auf der Flucht
	if fighter.monster == null or flieht:
		_face(home - from)
	else:
		# 2046 (wege_15894 ohne Kaufmodelle, RATS: Wolf ging 1,16 m 120° neben dem Blick in die Reihe): Blick wie mit Wurzelweg
		# (_gerade): vom Feind weg rückwärts, sonst zum Weg
		var w := Vector2(home.x - from.x, home.z - from.z)
		var bg := Arena.blick_beim_gehen(w, Arena.rueckwaerts(w, _zum_feind(from)))
		if bg != Vector2.ZERO:
			_face(Vector3(bg.x, 0.0, bg.y))
	tween.tween_property(self, "position", home, back).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func(): _face(); _idle())


## 348.7b (Chef 27.10., 19:36 „D“): wo ein Zauber oder Pfeil die Figur verlässt (Welt): die Spitze eines Stabs, sonst die Faust
## der Waffenhand (Bogen, Klinge) oder die rechte Hand; ohne Gerüst null
## 415 r4 (Tor 461a, Lauf 181, G1: hinteres Stabende des Magiers über dem Bildrand): Ecken der Waffe und des Schilds (Umrisskasten
## je Netz), damit die Kamera sie mit im Bild hält
func waffen_punkte() -> Array:
	var out := []
	if model == null:
		return out
	for nm in ["Waffe", "Schild"]:
		var w := model.find_child(nm, true, false) as Node3D
		if w == null or not w.visible:
			continue
		for m in w.find_children("*", "MeshInstance3D", true, false):
			var bb: AABB = (m as MeshInstance3D).get_aabb()
			for i in 8:
				out.append((m as MeshInstance3D).global_transform * bb.get_endpoint(i))
	return out


static var _zauber_cast_fehler_gezeigt: Dictionary = {}


static func zauber_cast_regel() -> Dictionary:
	if _zauber_cast_regel.is_empty():
		if not FileAccess.file_exists(ZAUBER_CAST_REGEL):
			_zauber_fehler("datei", "zauber_cast.json fehlt: %s" % ZAUBER_CAST_REGEL)
			return {}
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(ZAUBER_CAST_REGEL))
		if not (j is Dictionary):
			_zauber_fehler("parse", "zauber_cast.json ungueltig")
			return {}
		var d: Dictionary = j as Dictionary
		for k: String in ["blende_s", "rueck_blende_s", "zauber"]:
			if not d.has(k):
				_zauber_fehler(k, "zauber_cast.json: Pflichtschluessel '%s' fehlt" % k)
				return {}
		_zauber_cast_regel = d
	return _zauber_cast_regel


static func _zauber_fehler(schluessel: String, text: String) -> void:
	if not _zauber_cast_fehler_gezeigt.has(schluessel):
		_zauber_cast_fehler_gezeigt[schluessel] = true
		push_error(text)
		print("FEHLER ", text)


static func zauber_cast_pruefe_eintrag(kind: String, zd: Dictionary, melde: bool = true) -> bool:
	for k: String in ["clip", "knochen", "t_start_s", "t_hold_s", "t_end_s", "dauer_s", "arrive_share"]:
		if not zd.has(k):
			if melde:
				_zauber_fehler("%s:%s" % [kind, k], "zauber_cast.json: Pflichtschluessel '%s' fehlt bei '%s'" % [k, kind])
			return false
	if kind == "BURNING_HANDS" and not zd.has("flame_end"):
		if melde:
			_zauber_fehler("%s:flame_end" % kind, "zauber_cast.json: Pflichtschluessel 'flame_end' fehlt bei '%s'" % kind)
		return false
	if zd.has("stab_ausweich"):
		var sa: Variant = zd["stab_ausweich"]
		if not (sa is Dictionary) or not (sa as Dictionary).has("richtung_lokal") or not (sa as Dictionary).has("max_mass") or not (sa as Dictionary).has("griff_hoch_m"):
			if melde:
				_zauber_fehler("%s:stab_ausweich" % kind, "zauber_cast.json: 'stab_ausweich' unvollstaendig bei '%s'" % kind)
			return false
	return true


static func zauber_cast_daten(kind: String) -> Dictionary:
	if kind == "":
		return {}
	var r: Dictionary = zauber_cast_regel()
	if r.is_empty():
		return {}
	var z_map: Dictionary = r["zauber"] as Dictionary
	if not z_map.has(kind):
		return {}
	var z: Variant = z_map[kind]
	if not (z is Dictionary):
		_zauber_fehler("%s:typ" % kind, "zauber_cast.json: Eintrag '%s' ist kein Dictionary" % kind)
		return {}
	var zd: Dictionary = z as Dictionary
	if not zauber_cast_pruefe_eintrag(kind, zd):
		return {}
	return zd


func kann_zauber_cast(kind: String) -> bool:
	if not kauf or anim == null:
		return false
	var zd: Dictionary = zauber_cast_daten(kind)
	if zd.is_empty():
		return false
	return anim.has_animation(String(zd["clip"]))


func _setze_zauber_stab_ausweich(zd: Dictionary, aktiv: bool) -> void:
	if model == null:
		return
	var sk: Skeleton3D = _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return
	var ff: SkeletonModifier3D = sk.get_node_or_null("FesteFaust") as SkeletonModifier3D
	if ff == null or String(ff.get("welche")) != "stab":
		return
	if aktiv and zd.has("stab_ausweich") and String(zd["knochen"]) == "hand_l":
		var sa: Dictionary = zd["stab_ausweich"] as Dictionary
		var rl: Array = sa["richtung_lokal"] as Array
		ff.set("stab_richtung_lokal", Vector3(float(rl[0]), float(rl[1]), float(rl[2])))
		ff.set("stab_max_mass", float(sa["max_mass"]))
		ff.set("stab_griff_hoch_m", float(sa["griff_hoch_m"]))
	else:
		ff.set("stab_richtung_lokal", Vector3.ZERO)
		ff.set("stab_max_mass", 0.0)
		ff.set("stab_griff_hoch_m", 0.0)


func _zauber_cast(other: Node3D, kind: String, delay_s: float = 0.0) -> int:
	var reg: Dictionary = zauber_cast_regel()
	var zd: Dictionary = zauber_cast_daten(kind)
	if reg.is_empty() or zd.is_empty():
		return 0
	var clip: String = String(zd["clip"])
	var t_start: float = float(zd["t_start_s"])
	var t_hold: float = float(zd["t_hold_s"])
	var t_end: float = float(zd["t_end_s"])
	var hold_s: float = float(zd["dauer_s"])
	var pre_s: float = maxf(t_hold - t_start, 0.0)
	var post_s: float = maxf(t_end - t_hold, 0.0)
	var blende_s: float = float(reg["blende_s"])

	_schnaufen(0.6)
	if other != null and is_instance_valid(other):
		_face_klein(other.position - position)
	_zauber_seq += 1
	var seq: int = _zauber_seq
	zauber_los_ms = roundi(pre_s * 1000.0)
	var pre_timer_s: float = float(zauber_los_ms) / 1000.0
	busy_ms = maxi(busy_ms if delay_s > 0.0 else 0, roundi((delay_s + pre_timer_s + hold_s + post_s) * 1000.0))

	var ablauf := func() -> void:
		if delay_s > 0.0:
			await get_tree().create_timer(delay_s).timeout
			if not is_instance_valid(self) or down or seq != _zauber_seq or anim == null:
				return
		_setze_zauber_stab_ausweich(zd, true)
		_play(clip, blende_s)
		anim.seek(t_start, true)
		if pre_timer_s > 0.0:
			await get_tree().create_timer(pre_timer_s).timeout
		if not is_instance_valid(self) or down or seq != _zauber_seq or anim == null or String(anim.assigned_animation) != clip:
			if is_instance_valid(self) and seq == _zauber_seq:
				_setze_zauber_stab_ausweich(zd, false)
			return
		anim.seek(t_hold, true)
		anim.pause()
		var sk: Skeleton3D = _find(model, "Skeleton3D") as Skeleton3D
		if sk != null:
			sk.force_update_all_bone_transforms()
		if hold_s > 0.0:
			await get_tree().create_timer(hold_s).timeout
		if not is_instance_valid(self) or down or seq != _zauber_seq or anim == null or String(anim.assigned_animation) != clip:
			if is_instance_valid(self) and seq == _zauber_seq:
				_setze_zauber_stab_ausweich(zd, false)
			return
		anim.play()
		if post_s > 0.0:
			await get_tree().create_timer(post_s).timeout
		if not is_instance_valid(self) or down or seq != _zauber_seq:
			if is_instance_valid(self) and seq == _zauber_seq:
				_setze_zauber_stab_ausweich(zd, false)
			return
		_setze_zauber_stab_ausweich(zd, false)
		_face()
		_idle_wenn_frei()
	ablauf.call()
	return zauber_los_ms


func zauber_verzoegern(kind: String, delay_s: float) -> void:
	if delay_s <= 0.0 or not kann_zauber_cast(kind):
		return
	_zauber_cast(angriff_ziel as Node3D, kind, delay_s)


func cast_point():
	if model == null:
		return null
	var w := model.find_child("Waffe", true, false) as Node3D
	var off := model.find_child("Schild", true, false) as Node3D
	if off != null and off.get_meta("stab", false):     # Schamane: Stab links (Runde 4)
		w = off
	if w != null and w.get_meta("stab", false):
		var top := -INF
		var pts := []
		for m in w.find_children("*", "MeshInstance3D", true, false):
			var bb: AABB = (m as MeshInstance3D).get_aabb()
			for i in 8:
				var q: Vector3 = (m as MeshInstance3D).global_transform * bb.get_endpoint(i)
				pts.append(q)
				top = maxf(top, q.y)
		var tip := Vector3.ZERO
		var n := 0
		for q in pts:
			if q.y > top - 0.03:
				tip += q
				n += 1
		if n > 0:
			return tip / n
	if w != null:
		return w.global_position
	if schuss != null and off != null:     # 601: der Pfeil geht vom Bogen des Spähers aus, nicht aus der Zughand
		return off.global_position
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return null
	var bi := sk.find_bone("foR-wrR")
	if bi < 0:
		bi = sk.find_bone("hand_r")
	if bi < 0:
		return null
	return sk.global_transform * sk.get_bone_global_pose(bi).origin


## 348.7b (Chef 27.10., 19:49): ein kleiner Schritt um off (Welt, waagerecht) für freie Linie, dort hold_s stehen (zaubern oder
## schießen), dann zurück an den eigenen Platz; je Weg step_s; nur Darstellung (keine Bewegung im Kampf, wie der Hieb im alten MARS)
func side_step(off: Vector3, hold_s: float, step_s: float) -> void:
	if tween and tween.is_running():
		tween.kill()
	_vor_aktiv = false
	_vor_halt_lock = false
	_vor_zur_aktiv = false
	_speer_akt_off = Vector3.ZERO
	tween = create_tween()
	# 1589.4 (Leben: nichts gleitet): mit dem Seitschritt aus UAL2 (HeldFigur.gang_wahl), wenn die Figur ihn hat
	var hin := _seitschritt_name(off)
	var her := _seitschritt_name(-off)
	if hin != "":
		tween.tween_callback(func(): anim.play(hin, 0.1))
	tween.tween_property(self, "position", home + off, step_s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if hin != "":
		tween.tween_callback(_idle)
	tween.tween_interval(hold_s)
	tween.tween_callback(func():     # zurück an den Platz, der dann gilt (glide_to wartet, solange der Schritt läuft)
		tween = create_tween()
		if her != "":
			tween.tween_callback(func(): anim.play(her, 0.1))
		tween.tween_property(self, "position", home, step_s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if her != "":
			tween.tween_callback(_idle))
	busy_ms = maxi(busy_ms, int((2.0 * step_s + hold_s) * 1000.0))


## Name des Seitschritts für den Weg [off] (HeldFigur.gang_wahl gegen den Blick), "" ohne passende Bewegung
func _seitschritt_name(off: Vector3) -> String:
	if anim == null or off.length() < 0.01:
		return ""
	var g := HeldFigur.gang_wahl(anim, wrapf(atan2(off.x, off.z) - rotation.y, -PI, PI))
	var n := String(g.get("name", "Gehen"))
	return n if n != "Gehen" and anim.has_animation(n) else ""


## Prüfer Runde 4: beim Gehen rückwärts schwang der Waffenarm mit offener Hand an der Hüfte, die Waffe stand daneben. Die Arme
## bleiben darum in der Haltung, in der sie losgeht (Deckung), nur die Beine gehen.
class ArmHold extends SkeletonModifier3D:
	var poses := {}
	var anim: AnimationPlayer = null
	var ziel_name := ""
	var ziel_an: Animation = null
	var ziel_spuren := {}     # bi -> [rot_track_idx, pos_track_idx]
	var aus_dauer := 0.0
	func aus_loeschen() -> void:
		anim = null
		ziel_name = ""
		ziel_an = null
		ziel_spuren.clear()
		aus_dauer = 0.0
	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if ziel_an == null or aus_dauer <= 0.0 or anim == null or String(anim.current_animation) != ziel_name:
			for bi in poses:
				sk.set_bone_pose(bi, poses[bi])
			return
		var t: float = float(anim.current_animation_position)
		var u: float = clampf(t / aus_dauer, 0.0, 1.0)
		if u >= 1.0:
			return
		for bi: int in poses:
			var p0: Transform3D = poses[bi]
			var sp: Array = ziel_spuren.get(bi, [-1, -1])
			var rt: int = int(sp[0])
			var pt: int = int(sp[1])
			var p1: Transform3D = p0
			if rt >= 0:
				p1.basis = Basis(ziel_an.rotation_track_interpolate(rt, t)).scaled(p0.basis.get_scale())
			if pt >= 0:
				p1.origin = ziel_an.position_track_interpolate(pt, t)
			var q0: Quaternion = p0.basis.get_rotation_quaternion()
			var q1: Quaternion = p1.basis.get_rotation_quaternion()
			sk.set_bone_pose(bi, Transform3D(Basis(q0.slerp(q1, u)).scaled(p0.basis.get_scale()), p0.origin.lerp(p1.origin, u)))

var arm_hold: ArmHold


## 406a E3 (Tor 461a; Lauf 170: Finger der Schildhand liegen außen auf dem Schild, 3 bis 8,6 cm vor der Vorderseite; Lauf 182 und 184:
## schild_406 beugt Zeige- bis kleinen Finger je Glied um die Achse quer über die Knöchel, −50° am besten: Kämpfer 1,7–2,3 cm,
## Kleriker 3,5–3,8 cm, −75° und −90° nicht besser): nach jeder Pose aus dem Satz die Finger der linken Hand um FAUST_GRAD weiter
## zur Faust, so wie schild_406 _beugen_finger gemessen hat
const FAUST_GRAD := -50.0
## 406a E3 Lauf 190 (Faust −50°, gemessen in skeleton_updated): Kämpfer 2,1–2,7 cm, Kleriker 3,7–4,0 cm vor der Vorderseite, vor allem
## Ring- und kleiner Finger; Knick im Handgelenk nach hinten je Klasse (Knöchel etwa 9 cm vom Gelenk: 3 cm ≈ 20°, 4,5 cm ≈ 30°),
## gemessen mit schild_406 KNICK (je ±10° dazu)
const KNICK_GRAD := {"WACHE": 20.0, "KLOSTER": 30.0}     # 870.4: je Tracht (vorher je Klasse)
const KLASSE_HERKUNFT := {"FIGHTER": "Wachsoldat", "CLERIC": "Klosterschüler", "ROGUE": "Herumtreiber", "WIZARD": "Zauberlehrling"}


## 870.4: Herkunft des Helden für die Tracht; Probeblätter (probe.gd, Tabellen.probe()) nennen noch die Klasse
func _herkunft() -> String:
	var h := String(fighter.hero.get("herkunft", ""))
	return h if h != "" else String(KLASSE_HERKUNFT.get(String(fighter.hero.get("cls", "")), "Wachsoldat"))


func _tracht() -> String:
	return String(HeldFigur.lade_info().get("herkuenfte", {}).get(HeldFigur.kennung(_herkunft()), {}).get("tracht", ""))
var knick_achse := Vector3.ZERO
var knick_quat := Quaternion.IDENTITY
var knick_knochen := -1
class SchildFaust extends SkeletonModifier3D:
	var glieder := PackedInt32Array()
	var zf := -1
	var kf := -1
	var hand := -1
	var knick := Quaternion.IDENTITY     # im Raum der Hand, um das Handgelenk (figur.gd _hold)
	var achse := Vector3.ZERO     # Achse des Knicks im Raum der Hand (schild_406 misst damit weitere Winkel)
	var anim: AnimationPlayer     # 1014: wo die tiefe Parade gerade steht
	var oberarm := -2
	var tief_grad := TIEF_GRAD
	var fest := false     # 4.4.1: Schild in der festen Faust (figur.gd _schild_fest), dann weder Knick noch Finger
	var fuehr_achse := Vector3.ZERO     # (10) Schild zur Waffe (figur.gd _fuehr_bild): Achse im Raum des Skeletts
	var fuehr_rad := 0.0     # und Winkel, um den der linke Oberarm den Schild zur Waffe dreht
	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		# 1014 (schild_406 Wachsoldat, Lauf 365 und 370, am Rechner mit Kaufmodellen Seed 1, 3 und 5): in SS_ParryLow schneidet der
		# untere Rand des Kaufschilds bei 0,57–0,60 s bis 8 cm ins linke Knie, in SS_SwordAttack1 bei 0,60 s bis 7 cm; dort den linken
		# Oberarm um TIEF_GRAD abspreizen, weich ein und aus
		if oberarm == -2:
			oberarm = sk.find_bone("upperarm_l")
		if oberarm >= 0 and anim != null and TIEF_KNIE.has(anim.current_animation):
			var mb: Array = TIEF_KNIE[anim.current_animation]
			var w := clampf(1.0 - absf(anim.current_animation_position - mb[0]) / mb[1], 0.0, 1.0)
			if w > 0.0:
				var pg := sk.get_bone_global_pose(sk.get_bone_parent(oberarm))
				var ax := (pg.basis.inverse() * Vector3.BACK).normalized()
				sk.set_bone_pose_rotation(oberarm, Quaternion(ax, deg_to_rad(tief_grad * w * w * (3.0 - 2.0 * w))) * sk.get_bone_pose_rotation(oberarm))
		if oberarm >= 0 and fuehr_rad != 0.0:
			var pf := sk.get_bone_global_pose(sk.get_bone_parent(oberarm))
			sk.set_bone_pose_rotation(oberarm, Quaternion((pf.basis.inverse() * fuehr_achse).normalized(), fuehr_rad) * sk.get_bone_pose_rotation(oberarm))
		if hand >= 0 and knick != Quaternion.IDENTITY:
			sk.set_bone_pose_rotation(hand, sk.get_bone_pose_rotation(hand) * knick)
		if glieder.is_empty():
			for f in ["index", "middle", "ring", "pinky"]:
				for n in ["01", "02", "03"]:
					var b := sk.find_bone("%s_%s_l" % [f, n])
					if b >= 0:
						glieder.append(b)
			zf = sk.find_bone("index_01_l")
			kf = sk.find_bone("pinky_01_l")
		if zf < 0 or kf < 0 or fest:     # 4.4.1: die Finger stellt die feste Faust (SchildFesteFaust)
			return
		var quer := (sk.get_bone_global_pose(zf).origin - sk.get_bone_global_pose(kf).origin).normalized()
		for b in glieder:
			var pg := sk.get_bone_global_pose(sk.get_bone_parent(b))
			var achse := (pg.basis.inverse() * quer).normalized()
			sk.set_bone_pose_rotation(b, Quaternion(achse, deg_to_rad(FAUST_GRAD)) * sk.get_bone_pose_rotation(b))

var schild_faust: SchildFaust
const TIEF_GRAD := 12.0     # 1014: Abspreizen des linken Oberarms in der tiefen Parade (Grad, schild_406 je Wert gemessen)
## 1014: [Zeit in der Bewegung, an der der Schildrand am tiefsten im Knie stand; Zeit je Seite bis ohne Abspreizen] (s)
const TIEF_KNIE := {"SS_ParryLow": [0.59, 0.15], "SS_SwordAttack1": [0.61, 0.12]}

func _guard(on: bool) -> void:
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return
	if arm_hold == null:
		arm_hold = ArmHold.new()
		sk.add_child(arm_hold)
	if on:
		arm_hold.poses.clear()
		for bi in sk.get_bone_count():
			var nm := sk.get_bone_name(bi)
			if nm.begins_with("chestTop-sh") or nm.begins_with("sh") or nm.begins_with("up") or nm.begins_with("el") or nm.begins_with("fo"):
				arm_hold.poses[bi] = sk.get_bone_pose(bi)
	arm_hold.active = on
	_pose_ver += 1


## 1363 (Lauf 512, wolf_mess_438 Bild 1281 am Söldner, nachgestellt am Rechner mit Kaufwolf): im Zucken beim Treffer
## (SS_GetHitLightFront) schwang der Schildarm den Schild 0,16 m zur Seite und 0,18 m hoch in den Kopf des Wolfs, der neben dem Schild
## gebissen hatte; der Schildarm (links) bleibt im Zucken in seiner Haltung, Rumpf und Schwertarm zucken wie bisher
const SCHILD_ARM := ["clavicle_l", "upperarm_l", "lowerarm_l", "hand_l"]
var schild_halt: ArmHold
const WAFFEN_ARME := ["clavicle_l", "upperarm_l", "lowerarm_l", "hand_l", "clavicle_r", "upperarm_r", "lowerarm_r", "hand_r"]
const DREH_AUS_BLENDE_S := 0.2
## [ruhe]: die Haltung aus SS_IdleCombat (Anfang) statt der laufenden (Wende, schild_406)
func _schild_halten(an: bool, ruhe := false, arme: Array = SCHILD_ARM) -> void:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null or not kauf:
		return
	if schild_halt == null:
		schild_halt = ArmHold.new()
		sk.add_child(schild_halt)
	schild_halt.aus_loeschen()
	if an:
		schild_halt.poses.clear()
		var idle: Animation = anim.get_animation("SS_IdleCombat") if ruhe and anim and anim.has_animation("SS_IdleCombat") else null
		for nm: String in arme:
			var bi := sk.find_bone(nm)
			if bi < 0:
				continue
			var p := sk.get_bone_pose(bi)
			if idle != null:
				for i: int in idle.get_track_count():
					if String(idle.track_get_path(i)).get_slice(":", 1) != nm:
						continue
					if idle.track_get_type(i) == Animation.TYPE_ROTATION_3D:
						p.basis = Basis(idle.rotation_track_interpolate(i, 0.0)).scaled(p.basis.get_scale())
					elif idle.track_get_type(i) == Animation.TYPE_POSITION_3D:
						p.origin = idle.position_track_interpolate(i, 0.0)
			schild_halt.poses[bi] = p
	schild_halt.active = an and not schild_halt.poses.is_empty()
	_pose_ver += 1


## rapier_schwenk_333: führt gehaltene Arme über [dauer] s direkt in die reine Zielbewegung [ziel] statt über die verdeckte Drehen-Armpose
func _schild_ausblenden(ziel: String, dauer: float) -> void:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null or schild_halt == null or not schild_halt.active or anim == null or not anim.has_animation(ziel) or dauer <= 0.0:
		_schild_halten(false)
		return
	var an: Animation = anim.get_animation(ziel)
	var spuren := {}
	for bi: int in schild_halt.poses:
		var bn: String = sk.get_bone_name(bi)
		var rt := -1
		var pt := -1
		for i: int in an.get_track_count():
			if String(an.track_get_path(i)).get_slice(":", 1) != bn:
				continue
			if an.track_get_type(i) == Animation.TYPE_ROTATION_3D:
				rt = i
			elif an.track_get_type(i) == Animation.TYPE_POSITION_3D:
				pt = i
		spuren[bi] = [rt, pt]
	schild_halt.anim = anim
	schild_halt.ziel_name = ziel
	schild_halt.ziel_an = an
	schild_halt.ziel_spuren = spuren
	schild_halt.aus_dauer = dauer
	_pose_ver += 1


## Halbe Breite am Boden, wie der Bodenschatten (Wolf 1,1 m lang, halb seitlich gesehen; Mensch 0,3 m)
func body_r() -> float:
	if vier(fighter):
		if mass.has("laenge_m"):     # 387: Kauftier, wie der Wolf (1,1 m lang, 0,45 m) nach seiner Länge
			return 0.45 / 1.1 * mass.laenge_m * _scale()
		return 0.45 * _scale()
	return HERO_R * (_scale() if fighter.monster != null else 1.0)


## Umriss am Boden im eigenen Raum (Kasten der Netze in Ruhe); ein Wolf ist lang, der Kreis aus body_r() verfehlte den
## Kopf (Prüfer Runde 3b: die Heldin lief durch Wolf 2 zurück; PFAD=1 maß 0,18 m im Umriss bei 0,38 m Kreisabstand)
const KAUF_KNOCHEN := ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "Head", "clavicle_l", "clavicle_r", "thigh_l",
	"thigh_r", "calf_l", "calf_r", "foot_l", "foot_r", "ball_l", "ball_r"]
const KAUF_RAND := 0.15
var _foot := AABB()
var _foot_ok := false
## 709: Unterkante des Schilds über dem Boden (m, lokal) beim letzten footprint(); wer niedriger ist, läuft unter ihm durch
var schild_unten := INF
func footprint(hoehe := INF) -> AABB:
	var f0 := _footprint()
	var koerper := f0
	schild_unten = INF
	# 406 (wolf_mess_438 mit Sword & Shield: Wolf 9 cm im Schild beim Rückweg): mit dem Satz hält der Held den Schild vor sich, nicht
	# mehr seitlich am Körper; sein Umriss (jetzige Lage, am Boden) gehört dazu
	if kauf and _ss() and model:
		var sch := model.find_child("Schild", true, false) as Node3D
		if sch:
			var inv := global_transform.affine_inverse()
			for m in sch.find_children("*", "MeshInstance3D", true, false):
				var bb: AABB = (inv * (m as MeshInstance3D).global_transform) * (m as MeshInstance3D).get_aabb()
				schild_unten = minf(schild_unten, bb.position.y)
				bb.position.y = 0.0
				bb.size.y = f0.size.y
				f0 = f0.merge(bb)
			# 709 (treffen_709 Ratten: Schild unten 0,73 m, Ratte oben 0,55 m; der Schild vor dem Helden sperrte jeden Bissplatz, die
			# Schnauze blieb 0,6–0,8 m vor ihm): wer ganz unter dem Schild bleibt, misst gegen den Körper; Schild und Schnauze prüft
			# hieb_plan räumlich
			if hoehe < schild_unten:
				return koerper
	return f0


func _footprint() -> AABB:
	if not _foot_ok:
		_foot_ok = true
		var inv := global_transform.affine_inverse()
		var first := true
		# 438 (wolf_mess_438): der Kaufkörper ruht in T-Haltung, sein Netzkasten ist mit den Armen 1,8 m breit; jeder Wolf nahe der
		# Gruppe stand so schon daheim „im“ Helden und fand keinen freien Weg. Beim Kaufkörper der Kasten der Rumpf- und Beinknochen
		# in Ruhe, um KAUF_RAND erweitert (Schulter, Hüfte, Fuß)
		var sk := _find(model, "Skeleton3D") as Skeleton3D if kauf and model else null
		if sk:
			for bn in KAUF_KNOCHEN:
				var bi := sk.find_bone(bn)
				if bi < 0:
					continue
				var q: Vector3 = inv * (sk.global_transform * sk.get_bone_global_rest(bi).origin)
				var bb := AABB(q - Vector3(KAUF_RAND, 0.0, KAUF_RAND), Vector3(2 * KAUF_RAND, 0.0, 2 * KAUF_RAND))
				_foot = bb if first else _foot.merge(bb)
				first = false
			if not first:
				_foot.position.y = 0.0
				_foot.size.y = 1.8
				return _foot
		for m in find_children("*", "MeshInstance3D", true, false):
			# 709 (treffen_709 Ratten: Umriss 0,9 m breit, an jedem Bissplatz 0,2–0,34 m im Helden, die Schnauze blieb 0,6–0,8 m vor
			# ihm): die Pfotenflecken liegen frei in der Welt, und der Bodenschatten ist um die Pfoten verbreitert, beides nur fürs Bild;
			# der Umriss ist der Schatten in seiner Grundgröße
			if m.has_meta("pfotenschatten"):
				continue
			var b: AABB = (inv * m.global_transform) * m.get_aabb()
			if m.name == "Bodenschatten" and _schatten_grund != Vector2.ZERO:
				b = AABB(m.position - Vector3(_schatten_grund.x, 0.0, _schatten_grund.y) * 0.5, Vector3(_schatten_grund.x, 0.0, _schatten_grund.y))
			_foot = b if first else _foot.merge(b)
			first = false
		if first:
			_foot = AABB(Vector3(-body_r(), 0, -body_r()), Vector3(2 * body_r(), 1, 2 * body_r()))
	return _foot


## 438 (Prüfer Film r2: Schnauze in Schild und Brust, Wolf im Kopf des Nachbarn, Dreiecke verschwinden): der Körper in der
## jetzigen Haltung als Kapseln [a, b, r] (Welt) um die Knochen, für Verdeckung und Messung; leer, wenn das Gerüst unbekannt ist.
## Mensch (Kaufkörper, UAL-Gerüst): Rumpf, Hals, Kopf, Beine, Arme; Tier: jeder Knochen zu seinem Elternknochen, Dicke nach Teil
const MENSCH_KAPSELN := [["pelvis", "spine_03", 0.17], ["spine_03", "neck_01", 0.14], ["neck_01", "Head", 0.08], ["Head", "Head", 0.11],
	["thigh_l", "calf_l", 0.08], ["thigh_r", "calf_r", 0.08], ["calf_l", "foot_l", 0.06], ["calf_r", "foot_r", 0.06],
	["upperarm_l", "lowerarm_l", 0.06], ["upperarm_r", "lowerarm_r", 0.06], ["lowerarm_l", "hand_l", 0.05], ["lowerarm_r", "hand_r", 0.05]]
const TIER_DICKE := [["tongue", 0.015], ["jaw", 0.04], ["ear", 0.02], ["tail", 0.04], ["pfote", 0.04], ["knee", 0.04], ["ankle", 0.035], ["leg", 0.05],
	["spine", 0.16], ["root", 0.16], ["neck", 0.11], ["kopf", 0.1], ["hals", 0.11], ["head", 0.08],
	["thumb", 0.012], ["index", 0.012], ["middle", 0.012], ["ring", 0.012], ["pinky", 0.012], ["finger", 0.012], ["ball", 0.035], ["leaf", 0.012]]
var _in_schichten := 0
var _pose_ver: int = 0
var _pose_rein_aktiv: int = 0
var _pose_rein_tag: Array = []
var _schichten_pose_key: Array = []
var _schichten_pose_roh: Array = []
var _schichten_pose_val: Array = []
var _schichten_res_key: Array = []
var _schichten_res_roh: Array = []
var _schichten_res: Dictionary = {}
var _rein_pose_key: Array = []
var _rein_pose_roh: Array = []
var _rein_pose_val: Array = []
var _rein_res_key: Array = []
var _rein_res_roh: Array = []
var _rein_res: Dictionary = {}
var _schichten_rufe_neu: int = 0
var _schichten_rufe_cache: int = 0
static var cache_pruefen: bool = false
static var cache_pruef_treffer: int = 0
static var cache_pruef_neu: int = 0
static var cache_pruef_ueber_1mm: int = 0
static var cache_pruef_ueber_2cm: int = 0
static var cache_pruef_max_m: float = 0.0

func _schichten_sichern(sk: Skeleton3D) -> Array:
	var b_alt := []
	for b in sk.get_bone_count():
		b_alt.append([sk.get_bone_pose_position(b), sk.get_bone_pose_rotation(b), sk.get_bone_pose_scale(b)])
	var w_alt := []
	for at in sk.find_children("*", "BoneAttachment3D", true, false):
		if at.get_child_count() > 0 and at.get_child(0) is Node3D:
			var w := at.get_child(0) as Node3D
			w_alt.append([w, w.transform])
	return [b_alt, w_alt]

func _schichten_anwenden(sk: Skeleton3D) -> void:
	sk.clear_bones_global_pose_override()
	# Local bone_pose -> global_pose synchronisieren (BFS nach Eltern-Kind-Reihenfolge),
	# damit direkt nach seek()/play()/Spawn niemals veraltete global_pose-Reste gelesen werden.
	var n_b: int = sk.get_bone_count()
	var g_buf: Array[Transform3D] = []
	g_buf.resize(n_b)
	var queue: Array = Array(sk.get_parentless_bones())
	var qi: int = 0
	while qi < queue.size():
		var b_i: int = int(queue[qi])
		qi += 1
		var xf := Transform3D(Basis(sk.get_bone_pose_rotation(b_i)).scaled(sk.get_bone_pose_scale(b_i)), sk.get_bone_pose_position(b_i))
		var pa: int = sk.get_bone_parent(b_i)
		if pa >= 0:
			xf = g_buf[pa] * xf
		g_buf[b_i] = xf
		if not sk.get_bone_global_pose(b_i).is_equal_approx(xf):
			sk.set_bone_global_pose(b_i, xf)
		for ch: int in sk.get_bone_children(b_i):
			queue.append(ch)
	for c in sk.get_children():
		if c is SkeletonModifier3D and c.active and c.influence > 0.0:
			if c.has_method("_process_modification_with_delta"):
				c._process_modification_with_delta(0.0)
			elif c.has_method("_process_modification"):
				if c is Leute.KopfDreher:
					var kd: Leute.KopfDreher = c as Leute.KopfDreher
					var w_alt: float = kd.winkel
					var v_alt: Vector3 = kd.vor
					kd._process_modification()
					kd.winkel = w_alt
					kd.vor = v_alt
				else:
					c._process_modification()

func _schichten_zurueck(sk: Skeleton3D, alt: Array) -> void:
	sk.clear_bones_global_pose_override()
	var b_alt: Array = alt[0]
	for b in b_alt.size():
		var e: Array = b_alt[b]
		if sk.get_bone_pose_position(b) != (e[0] as Vector3):
			sk.set_bone_pose_position(b, e[0])
		if sk.get_bone_pose_rotation(b) != (e[1] as Quaternion):
			sk.set_bone_pose_rotation(b, e[1])
		if sk.get_bone_pose_scale(b) != (e[2] as Vector3):
			sk.set_bone_pose_scale(b, e[2])
	for p: Array in alt[1]:
		if is_instance_valid(p[0]) and (p[0] as Node3D).transform != (p[1] as Transform3D):
			(p[0] as Node3D).transform = p[1]

static func _roh_gleich(sk: Skeleton3D, roh: Array) -> bool:
	if roh.is_empty():
		return false
	var b_alt: Array = roh[0]
	var n: int = sk.get_bone_count()
	if b_alt.size() != n:
		return false
	for b in n:
		var e: Array = b_alt[b]
		if sk.get_bone_pose_position(b) != (e[0] as Vector3) or sk.get_bone_pose_rotation(b) != (e[1] as Quaternion) or sk.get_bone_pose_scale(b) != (e[2] as Vector3):
			return false
	for p: Array in roh[1]:
		if not is_instance_valid(p[0]) or (p[0] as Node3D).transform != (p[1] as Transform3D):
			return false
	return true

func _schichten_frisch(sk: Skeleton3D, fn: Callable) -> Variant:
	_in_schichten += 1
	var alt: Array = _schichten_sichern(sk)
	_schichten_anwenden(sk)
	var r: Variant = fn.call()
	_schichten_zurueck(sk, alt)
	_in_schichten -= 1
	return r

static func _kapsel_abstand(a: Variant, b: Variant) -> float:
	if not (a is Array) or not (b is Array):
		return 0.0
	if (a as Array).size() != (b as Array).size():
		return 99.0
	var m: float = 0.0
	for i in (a as Array).size():
		var x: Variant = a[i]
		var y: Variant = b[i]
		if x is Array and y is Array:
			m = maxf(m, _kapsel_abstand(x, y))
		elif x is Vector3 and y is Vector3:
			m = maxf(m, (x as Vector3).distance_to(y as Vector3))
		elif (x is float or x is int) and (y is float or y is int):
			m = maxf(m, absf(float(x) - float(y)))
	return m

func _cache_pruefen_merke(art: String, tag: String, d: float) -> void:
	cache_pruef_treffer += 1
	cache_pruef_max_m = maxf(cache_pruef_max_m, d)
	var cfg: Dictionary = _waffen_stopp_regel().get("cache_pruefen", {})
	if cfg.is_empty():
		push_error("waffen_stopp.json: cache_pruefen fehlt")
		return
	if d > float(cfg["warn_m"]):
		cache_pruef_ueber_1mm += 1
		print("CACHE_DIFF|%s|%s|%s|%.5f|Bild %d" % [art, tag, fighter.id if fighter else name, d, Engine.get_process_frames()])
	if d > float(cfg["fehler_m"]):
		cache_pruef_ueber_2cm += 1

static func _kapsel_kopie(a: Array) -> Array:
	var out: Array = []
	for c: Variant in a:
		out.append((c as Array).duplicate() if c is Array else c)
	return out

## WICHTIG (Schichten-Cache): Jeder neue SkeletonModifier3D und jeder neue Zustand, der die Ausgabepose einer
## Schicht verändert, MUSS hier in _schichten_schluessel() aufgenommen werden; die rohe Knochenpose selbst wird
## über _roh_gleich() exakt gegengeprüft (kein Bildzähler nötig, da gültige Posen über Bildgrenzen bleiben).
func _schichten_schluessel(sk: Skeleton3D) -> Array:
	var anim_nm: String = String(anim.assigned_animation) if anim != null else ""
	var cur_nm: String = String(anim.current_animation) if anim != null else ""
	var f_rad: float = float(schild_faust.fuehr_rad) if schild_faust != null else 0.0
	var f_ax: Vector3 = schild_faust.fuehr_achse if schild_faust != null else Vector3.ZERO
	var f_act: bool = schild_faust.active if schild_faust != null else false
	var kt: Variant = klinge_tief
	var k_st: Array = [bool(kt.active), float(kt.ziel), float(kt.gewicht), bool(kt.im_sturz), String(kt.sturz_lage)] if kt != null else []
	var sh: Variant = stoss_hoehe
	var sh_st: Array = [bool(sh.active), cur_nm, float(anim.current_animation_position) if anim != null and (sh.regel.get("profile", {}) as Dictionary).has(cur_nm) else 0.0, String(sh._last_nm), float(sh._last_g)] if sh != null else []
	var sp_m: SkeletonModifier3D = sk.get_node_or_null("SpeerNeigung") as SkeletonModifier3D
	var ff_m: SkeletonModifier3D = sk.get_node_or_null("FesteFaust") as SkeletonModifier3D
	var sp_st: Array = [
		bool(sp_m.active) if sp_m != null else false,
		sp_m.get("_cur_dir") if sp_m != null else Vector3.ZERO,
		String(_stopp.get("phase", "")) if _stopp is Dictionary else "",
		bool(_stopp.get("speer_phase_lock", false)) if _stopp is Dictionary else false,
		float(_stopp.get("speer_akt_hoch", 0.0)) if _stopp is Dictionary else 0.0,
		float(_speer_aufricht_t), float(_speer_aufricht_dur), int(not _speer_arm_von.is_empty()),
		float(ff_m.get("stab_griff_hoch_m")) if ff_m != null else 0.0,
		ff_m.get("stab_richtung_lokal") if ff_m != null else Vector3.ZERO,
	] if (sp_m != null or ff_m != null) else []
	var ao: Variant = ausholer
	var a_st: Array = [bool(ao.active), bool(ao.an), float(ao.gewicht), float(ao.phase), bool(ao.fest)] if ao != null else []
	var nk: Variant = neck
	var n_st: Array = [bool(nk.active), bool(nk.fest), float(nk.want) if not is_nan(float(nk.want)) else 0.0, float(nk.now), float(nk.fest_g), float(nk.tief_grad), float(nk.tief_jetzt)] if nk != null else []
	var kd: Variant = _kopf_dreher
	var kd_st: Array = [bool(kd.active), kd.ziel, float(kd.winkel), kd.vor] if kd is Leute.KopfDreher else []
	var at_m: Variant = atem
	var at_st: Array = [bool(at_m.active), float(at_m.phase), float(at_m.tief_glatt), float(at_m.sicht), float(at_m.anstrengung), float(at_m.halten)] if at_m != null else []
	var h_m: Variant = halt
	var h_st: Array = [bool(h_m.active), bool(h_m.wirkt), bool(h_m.drehen), h_m._t.duplicate(), float(h_m._aus)] if h_m != null else []
	var tr_m: Variant = tritt
	var tr_st: Array = [bool(tr_m.active), tr_m._an.duplicate(), tr_m._los.duplicate()] if tr_m != null else []
	var sch_m: Variant = schuss
	var sch_st: Array = [bool(sch_m.active), float(sch_m.t), bool(sch_m._wartet), sch_m.ziel] if sch_m != null else []
	var sd_m: ArmHold = schild_halt
	var sd_t: float = float(sd_m.anim.current_animation_position) if sd_m != null and sd_m.ziel_an != null and sd_m.anim != null else 0.0
	var sd_st: Array = [bool(sd_m.active), sd_m.ziel_name, float(sd_m.aus_dauer), sd_t] if sd_m != null else []
	var zm_st: Array = zustand_mod.call("cache_schluessel") if zustand_mod != null and is_instance_valid(zustand_mod) else []
	var m_xf: Transform3D = model.global_transform if model != null else Transform3D.IDENTITY
	return [sk.get_instance_id(), _pose_ver, _stab_zwei, anim_nm, cur_nm, f_rad, f_ax, f_act,
		k_st, sh_st, sp_st, a_st, n_st, kd_st, at_st, h_st, tr_st, sch_st, sd_st, zm_st, sk.global_transform, m_xf]

func _mit_schichten(fn: Callable, tag: String = "") -> Variant:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null or _in_schichten > 0:
		return fn.call()
	var key: Array = _schichten_schluessel(sk)
	if _pose_rein_aktiv > 0:
		var rkey: Array = [_pose_rein_tag, key]
		if tag != "" and _rein_res_key == rkey and _rein_res.has(tag) and _roh_gleich(sk, _rein_res_roh):
			_schichten_rufe_cache += 1
			if cache_pruefen:
				_cache_pruefen_merke("rein_erg", tag, _kapsel_abstand(_rein_res[tag], _schichten_frisch(sk, fn)))
			return _kapsel_kopie(_rein_res[tag] as Array)
		_in_schichten += 1
		var alt_r: Array = _schichten_sichern(sk)
		var hit_rp: bool = false
		if _rein_pose_key == rkey and not _rein_pose_val.is_empty() and _roh_gleich(sk, _rein_pose_roh):
			_schichten_rufe_cache += 1
			_schichten_zurueck(sk, _rein_pose_val)
			hit_rp = true
		else:
			if cache_pruefen:
				cache_pruef_neu += 1
			_schichten_rufe_neu += 1
			_schichten_anwenden(sk)
			_rein_pose_key = rkey
			_rein_pose_roh = alt_r
			_rein_pose_val = _schichten_sichern(sk)
			_rein_res_key = rkey
			_rein_res_roh = alt_r
			_rein_res.clear()
		var res_r: Variant = fn.call()
		if tag != "" and res_r is Array:
			_rein_res_key = rkey
			_rein_res_roh = alt_r
			_rein_res[tag] = _kapsel_kopie(res_r as Array)
		_schichten_zurueck(sk, alt_r)
		_in_schichten -= 1
		if hit_rp and cache_pruefen:
			_cache_pruefen_merke("rein_pose", tag, _kapsel_abstand(res_r, _schichten_frisch(sk, fn)))
		return res_r
	if tag != "" and _schichten_res_key == key and _schichten_res.has(tag) and _roh_gleich(sk, _schichten_res_roh):
		_schichten_rufe_cache += 1
		if cache_pruefen:
			_cache_pruefen_merke("erg", tag, _kapsel_abstand(_schichten_res[tag], _schichten_frisch(sk, fn)))
		return _kapsel_kopie(_schichten_res[tag] as Array)
	_in_schichten += 1
	var alt := _schichten_sichern(sk)
	var hit_p: bool = false
	if _schichten_pose_key == key and not _schichten_pose_val.is_empty() and _roh_gleich(sk, _schichten_pose_roh):
		_schichten_rufe_cache += 1
		_schichten_zurueck(sk, _schichten_pose_val)
		hit_p = true
	else:
		if cache_pruefen:
			cache_pruef_neu += 1
		_schichten_rufe_neu += 1
		_schichten_anwenden(sk)
		_schichten_pose_key = key
		_schichten_pose_roh = alt
		_schichten_pose_val = _schichten_sichern(sk)
		_schichten_res_key = key
		_schichten_res_roh = alt
		_schichten_res.clear()
	var res: Variant = fn.call()
	if tag != "" and res is Array:
		_schichten_res_key = key
		_schichten_res_roh = alt
		_schichten_res[tag] = _kapsel_kopie(res as Array)
	_schichten_zurueck(sk, alt)
	_in_schichten -= 1
	if hit_p and cache_pruefen:
		_cache_pruefen_merke("pose", tag, _kapsel_abstand(res, _schichten_frisch(sk, fn)))
	return res

func kapseln() -> Array:
	if _ruhe_messen:     # 2184: Grundhaltung vom Beginn der Wende
		var out_r: Array = []
		for c in _ruhe_lok[0]:
			var c2: Array = c.duplicate()
			c2[0] = global_transform * (c[0] as Vector3)
			c2[1] = global_transform * (c[1] as Vector3)
			out_r.append(c2)
		return out_r
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null:
		return []
	return _mit_schichten(func() -> Array:
		var out: Array = []
		var g := sk.global_transform
		if fighter.monster == null:
			for c in MENSCH_KAPSELN:
				var i0 := sk.find_bone(c[0])
				var i1 := sk.find_bone(c[1])
				if i0 < 0 or i1 < 0:
					continue
				var a: Vector3 = g * sk.get_bone_global_pose(i0).origin
				var b: Vector3 = g * sk.get_bone_global_pose(i1).origin
				if c[0] == "Head":
					a += g.basis.y.normalized() * 0.1
					b = a
				out.append([a, b, float(c[2])])
			return out
		var s := absf(model.global_transform.basis.get_scale().x)     # das Gerüst selbst kann in cm stehen (Skelett 0,01)
		for i in sk.get_bone_count():
			var p := sk.get_bone_parent(i)
			if p < 0:
				continue
			var nm := sk.get_bone_name(i)
			var nl := nm.to_lower()
			if nl in KOERPER_AUS:     # 2024: Hilfsknochen „waffe“/„axt“ unter hand_r (0 m Drift) liegen weit abseits der Faust
				continue
			var r := 0.05
			for d in TIER_DICKE:
				if nl.contains(d[0]):
					r = d[1]
					break
			out.append([g * sk.get_bone_global_pose(p).origin, g * sk.get_bone_global_pose(i).origin, r * s, nm])
		return out
	, "kapseln")


## 709 (Chef 08.11., 21:36: „dass die Angriffe so sind, dass sie den Gegner treffen“): der Körper als Ziel eines Hiebs. Wie kapseln(),
## aber bei Gegnern mit fremdem Gerüst (Goblin, Kobold, Krogg, Grak: kapseln() gibt unbekannten Knochen 5 cm) Rumpf, Hals, Kopf und
## Oberschenkel dicker nach dem Namen des Knochens; Zunge, Ohren (unter 3 cm) zählen nicht, Finger behalten echte Fingerdicke
const ZIEL_DICKE := [["spine", 0.15], ["chest", 0.14], ["belly", 0.14], ["waist", 0.13], ["pelvis", 0.15], ["body", 0.15], ["torso", 0.15],
	["abdomen", 0.15], ["thorax", 0.12], ["neck", 0.08], ["head", 0.1], ["thigh", 0.08], ["upperarm", 0.06], ["upl", 0.05], ["upr", 0.05]]
const KOERPER_AUS := ["axt", "waffe"]
const FINGER_TEILE := ["thumb", "index", "middle", "ring", "pinky", "finger"]
func koerper() -> Array:
	var ks: Array = kapseln()
	if fighter.monster == null:
		return ks
	var s := absf(model.global_transform.basis.get_scale().x) if model else 1.0
	var out: Array = []
	for c in ks:
		var r: float = c[2]
		var finger := false
		if c.size() > 3:
			var nm := String(c[3]).to_lower()
			var aus := false
			for w: String in KOERPER_AUS:
				if nm.contains(w):
					aus = true
					break
			if aus:
				continue
			for w: String in FINGER_TEILE:
				if nm.contains(w):
					finger = true
					break
			if r <= 0.05 * s + 0.001 and not finger:
				for d in ZIEL_DICKE:
					if nm.contains(String(d[0])):
						r = float(d[1]) * s
						break
		if r >= 0.03 * s or finger:
			out.append([c[0], c[1], r, c[3]] if c.size() > 3 else [c[0], c[1], r])     # 709: der Name für _hieb_bahn
	return out


## 601.1 (Chef 15.11., 11:02: der Pfeil „trifft dann unten eher in der Fußspitze, aber er zuckt oben zurück“): wo ein Geschoss
## (Pfeil, Wurf, Zauber), das trifft, in den Körper geht: die Oberfläche des Rumpfs (Mensch: Becken bis Hals, Brust oberhalb der
## Mitte; Tier: Rücken, Brust, Hals), die dem Schützen bei [von] am nächsten liegt; dort zuckt der Getroffene zurück
## (SS_GetHitLightFront, „Treffer“). Vector3.INF ohne Gerüst (dann wie bisher geschätzt)
const RUMPF_TEILE := ["spine", "chest", "belly", "waist", "body", "torso", "abdomen", "thorax", "neck", "hals", "root", "pelvis", "brust", "ruecken", "bone00"]
const BRUST_AB := 0.45     # Mensch: von Becken zum Hals erst ab diesem Anteil (Brust, nicht Bauch)
func treffpunkt_fern(von: Vector3) -> Vector3:
	var rumpf: Array = []
	if fighter.monster == null:
		for c: Array in kapseln():
			if float(c[2]) >= 0.13:     # MENSCH_KAPSELN: nur Becken–Brust (0,17) und Brust–Hals (0,14)
				rumpf.append(c)
		if rumpf.size() == 2:     # eine Strecke ab BRUST_AB von Becken zum Hals
			var a: Vector3 = rumpf[0][0]
			var b: Vector3 = rumpf[1][1]
			rumpf = [[a.lerp(b, BRUST_AB), b.lerp(a, 0.1), float(rumpf[1][2])]]
	else:
		for c: Array in koerper():
			var nm := String(c[3]).to_lower() if c.size() > 3 else ""
			for w: String in RUMPF_TEILE:
				if nm.contains(w):
					rumpf.append(c)
					break
	var best := Vector3.INF
	var naechst := INF
	for c: Array in rumpf:
		var q: Vector3 = Geometry3D.get_closest_point_to_segment(von, c[0], c[1])
		var d: Vector3 = von - q
		var p: Vector3 = q + (d.normalized() * float(c[2]) if d.length() > 0.001 else Vector3.ZERO)
		if von.distance_to(p) < naechst:
			naechst = von.distance_to(p)
			best = p
	return best


## 709: der Weg eines Angriffs [hn] im eigenen Raum (+Z zum Ziel, wie _face; [versatz]: so weit dreht die Figur beim Angriff aus der
## Richtung zum Ziel, z. B. die Schnauze im Biss), je 1/30 s: [t (s der Bewegung), Waffe, Körper], beide als Kapseln [[a, b, r] …].
## Waffe: was der Held in der Waffenhand trägt (Strecke längs des Kastens), beim Tier Kopf, Kiefer, Zunge; Körper: beim Held Rumpf,
## Kopf, Beine und der Schild (Kreuz durch seine Fläche, halbe Dicke), beim Tier die übrigen Knochen ab 4 cm. Einmal je Angriff
## gemessen (Haltung je Bild gesetzt, danach die laufende Bewegung wieder hergestellt); leer ohne Gerüst oder Waffe
## 595: der tiefste Punkt der Waffe im Angriff [hn] im eigenen Raum (+Z zum Ziel; x seitlich, y über dem Boden); ohne Weg 0
var landepunkte := {}
func _landepunkt(hn: String) -> Vector3:
	if landepunkte.has(hn):
		return landepunkte[hn]
	var best := Vector3(0.0, INF, 0.0)
	for st in _hieb_bahn(hn):
		for w in st[1]:
			for q in [w[0], w[1]]:
				if (q as Vector3).y < best.y:
					best = q
	if best.y == INF:
		best = Vector3.ZERO
	landepunkte[hn] = best
	return best


const BISS_TEILE := ["head", "jaw", "tongue", "kopf", "fang", "mouth", "maul", "schnauze", "beak"]
var hieb_bahn := {}
func _hieb_bahn(hn: String, versatz := 0.0) -> Array:
	if hieb_bahn.has(hn):
		return hieb_bahn[hn]
	var out: Array = []
	hieb_bahn[hn] = out
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null or anim == null or not anim.has_animation(hn):
		return out
	var klinge: Array = []     # [Knochen, Kasten zum Knochen, AABB]
	var schild: Array = []
	_stab_griff(hn)     # 175 C: der Stab im Griff dieser Bewegung (am Ende für die Stabschläge)
	for at: Variant in find_children("*", "BoneAttachment3D", true, false):
		var was := String(at.get_meta("was", ""))
		if was == "":
			continue
		# 872 (Chef 10.11., 12:33: „Griff- und Spitzenpunkte je Gegenstand so ablegen, dass Jerry sie übernimmt statt je Gegner zu
		# messen“): die Klinge vom Griff bis zur Spitze nach Halt.gegenstand (regeln/halt.json, sonst aus dem Modell), im Raum des
		# angehängten Modells; ohne Maße wie bisher längs des Netzkastens (Knauf und Parierstange zählten dort mit)
		var hm := klinge_halt(at)
		if not hm.is_empty():
			klinge.append([at.bone_idx, at.global_transform.affine_inverse() * (at.get_child(0) as Node3D).global_transform, hm])
			continue
		for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
			var rel: Transform3D = at.global_transform.affine_inverse() * mm.global_transform
			if was.contains("shield"):
				schild.append([at.bone_idx, rel, mm.get_aabb()])
			else:
				klinge.append([at.bone_idx, rel, _mesh_strecken(mm, _klinge_ab(_waffen_schluessel(was)))])
	var tier: bool = fighter.monster != null and klinge.is_empty()
	if klinge.is_empty() and not tier:
		return out
	var vor := String(anim.current_animation)
	var vor_t: float = anim.current_animation_position if vor != "" else 0.0
	var vor_v: float = anim.get_playing_speed() if vor != "" else 1.0
	var inv := Transform3D(Basis(Vector3.UP, rotation.y - versatz), global_position).affine_inverse()
	var l: float = anim.get_animation(hn).length
	anim.play(hn, 0.0)
	_in_schichten += 1
	var t := 0.0
	while t <= l + 0.001:
		anim.seek(t, true)
		sk.force_update_all_bone_transforms()
		if stoss_hoehe != null and bool(stoss_hoehe.active):
			var sh_g: float = stoss_hoehe.gewicht_bei(hn, t)
			if sh_g >= 0.001:
				stoss_hoehe.anwenden(sk, hn, sh_g)
		var kl: Array = []
		var kp: Array = []
		var ks: Array = kapseln()
		if tier:
			for c in ks:
				var nm := String(c[3]).to_lower() if c.size() > 3 else ""
				var waffe := false
				for w in BISS_TEILE:
					if nm.contains(w):
						waffe = true
						break
				if waffe:
					kl.append([inv * (c[0] as Vector3), inv * (c[1] as Vector3), c[2]])
				elif float(c[2]) >= 0.04 and not (nm.contains("neck") or nm.contains("hals")):     # 709: der Hals folgt dem Kopf
					kp.append([inv * (c[0] as Vector3), inv * (c[1] as Vector3), c[2]])
		else:
			for g in klinge:
				if g[2] is Array:
					var m_tr: Transform3D = sk.global_transform * sk.get_bone_global_pose(g[0]) * g[1]
					var tr: Transform3D = inv * m_tr
					var sc := absf(m_tr.basis.get_scale().x)
					for s_k: Array in g[2]:
						kl.append([tr * (s_k[0] as Vector3), tr * (s_k[1] as Vector3), float(s_k[2]) * sc])
				else:
					kl.append(_strecke(sk, g, inv))
			if fighter.monster == null:
				for i in [0, 1, 3, 4, 5]:
					if i < ks.size():
						kp.append([inv * (ks[i][0] as Vector3), inv * (ks[i][1] as Vector3), ks[i][2]])
			else:     # 709: Gegner mit Waffe (Grak, Krogg …): fremdes Gerüst, der Körper wie koerper() ohne die Arme
				for c in koerper():
					var nm := String(c[3]).to_lower() if c.size() > 3 else ""
					if not _arm_oder_finger(nm):
						kp.append([inv * (c[0] as Vector3), inv * (c[1] as Vector3), c[2]])
			for g in schild:
				kp.append_array(_strecke(sk, g, inv, true))
		out.append([t, kl, kp])
		t += 1.0 / 30.0
	_in_schichten -= 1
	if vor != "":
		anim.play(vor, 0.0, vor_v)
		anim.seek(vor_t, true)
	_stab_griff(vor)
	return out


## 709: wie weit Kopf, Kiefer, Zunge (BISS_TEILE) jetzt vor dem Ursprung liegen (m, in Blickrichtung), sonst die Vorderkante des Umrisses
func _schnauze_vorn() -> float:
	var vorn := -INF
	var inv := global_transform.affine_inverse()
	for c in kapseln():
		var nm := String(c[3]).to_lower() if c.size() > 3 else ""
		for w in BISS_TEILE:
			if nm.contains(w):
				vorn = maxf(vorn, maxf((inv * (c[0] as Vector3)).z, (inv * (c[1] as Vector3)).z) * absf(scale.z) + float(c[2]))
				break
	return vorn if vorn > -INF else footprint().end.z * absf(scale.z)


## 709: höchster Punkt der Kapseln über dem eigenen Ursprung (m), einmal gemessen in Ruhe; ohne Kapseln INF (zählt nie als niedrig)
var _hoehe_oben := NAN
func hoehe_oben() -> float:
	if is_nan(_hoehe_oben):
		var h := -INF
		for c in kapseln():
			h = maxf(h, maxf((c[0] as Vector3).y, (c[1] as Vector3).y) + float(c[2]) - global_position.y)
		_hoehe_oben = h if h > -INF else INF
	return _hoehe_oben


## 709: Umriss (footprint, lokal) vorn bis zum hintersten Punkt von Kopf, Kiefer, Zunge (Kapseln BISS_TEILE); ohne sie der Umriss
func _rumpf_ohne_kopf() -> AABB:
	var box := footprint()
	var hinten := INF
	var inv := global_transform.affine_inverse()
	for c in kapseln():
		var nm := String(c[3]).to_lower() if c.size() > 3 else ""
		for w in BISS_TEILE:
			if nm.contains(w):
				hinten = minf(hinten, minf((inv * (c[0] as Vector3)).z, (inv * (c[1] as Vector3)).z) - float(c[2]) / maxf(absf(scale.z), 0.01))
				break
	if hinten < box.end.z and hinten > box.position.z:
		box.size.z = hinten - box.position.z
	return box


## 709: wie weit (m) die Figur längs [dn] rücken muss, bis Kopf, Kiefer, Zunge in der jetzigen Haltung SCHNAUZE_VOR vor dem Körper
## [ziel] (Kapseln, Welt) stehen (den Rest holt der Biss selbst; treffen_709: mit −1 cm bis 12 cm darin); -1, wenn nicht bis [bis]
const SCHNAUZE_VOR := 0.05
func _schnauze_bis(ziel: Array, dn: Vector3, bis: float) -> float:
	var kopf: Array = []
	for c in kapseln():
		var nm := String(c[3]).to_lower() if c.size() > 3 else ""
		for w in BISS_TEILE:
			if nm.contains(w):
				kopf.append(c)
				break
	if kopf.is_empty() or ziel.is_empty():
		return -1.0
	var m := 0.0
	while m <= bis:
		var v := dn * m
		for k in kopf:
			for c in ziel:
				var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(k[0] + v, k[1] + v, c[0], c[1])
				if pq[0].distance_to(pq[1]) - float(k[2]) - float(c[2]) <= SCHNAUZE_VOR:
					return m
		m += 0.02
	return -1.0


## 709: der Schild in der Hand als Kreuz aus zwei Kapseln [[a, b, r] …] (Welt), leer ohne Schild
func schild_kapseln() -> Array:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null:
		return []
	return _mit_schichten(func() -> Array:
		var out: Array = []
		for at: Variant in find_children("*", "BoneAttachment3D", true, false):
			if not String(at.get_meta("was", "")).contains("shield"):
				continue
			for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
				out.append_array(_strecke(sk, [at.bone_idx, at.global_transform.affine_inverse() * mm.global_transform, mm.get_aabb()], Transform3D.IDENTITY, true))
		return out
	, "schild")


## (10) Schild zur Waffe, Stufe 2 (Chef 21.12., 15:10): wer mit dem Schild abwehrt, führt ihn der Waffe von [von] entgegen, die in
## [lands_ms] ankommt. Nur der linke Oberarm dreht, um die Schulter, höchstens max_grad; Zahlen in regeln/waffen_stopp.json
## „schild_fuehren“. Nur Bild
var _fuehr := {}
## die laufende Abwehr und die Stelle (s), an der sie anhält und steht; leer, wenn sie durchläuft (_schild_voraus)
var _abwehr_halt := []
## Ende des Vorstoßes im laufenden Schlag (Welt); Vector3.INF ohne Vorstoß. Der Schild des Ziels misst damit voraus (_fuehr_bild)
var _stoss_ziel := Vector3.INF
func schild_fuehren(von: Variant, lands_ms: int) -> void:
	var r: Dictionary = _waffen_stopp_regel().get("schild_fuehren", {})
	if r.is_empty() or schild_faust == null or not schild_faust.active:
		return
	_fuehr = {"regel": r, "von": von, "uhr": -lands_ms / 1000.0, "rad": 0.0}


## die Waffe, wie sie in [s] Sekunden steht, wenn der Schlag weiterläuft; hält sie schon, wie sie steht; vor dem Schlag nichts
func _waffe_voraus(s: float) -> Array:
	if anim == null or String(anim.assigned_animation) != schlag_name:
		return []
	if String(_stopp.get("phase", "suche")) != "suche":
		return _waffe_kapseln(true)
	var alt := _pose_rein(schlag_name, anim.current_animation_position + maxf(s, 0.0) * float(tempo.get(schlag_name, 1.0)))
	var out := _waffe_kapseln(true)
	_pose_zurueck(alt)
	return out


## Chef 21.12., 18:50 („Ja, beheben“; gemessen: bei schnellen Hieben blenden Schlag und Abwehr beim Vorausmessen noch aus der vorigen
## Haltung über, anim.seek liefert die gemischte Haltung: Schild voraus z -6,74, im Bild -7,22 bei gleicher Stelle der Bewegung): stellt
## das Skelett in die reine Haltung der Bewegung [name] bei [t] und gibt die Haltung von vorher zurück (für _pose_zurueck). Nur zum
## Messen im selben Bild; die laufende Überblendung bleibt unberührt
func _pose_rein(name: String, t: float) -> Array:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	var a: Animation = anim.get_animation(name) if anim != null and anim.has_animation(name) else null
	if sk == null or a == null:
		return []
	var alt := [sk]
	for b in sk.get_bone_count():
		alt.append([sk.get_bone_pose_position(b), sk.get_bone_pose_rotation(b), sk.get_bone_pose_scale(b)])
	t = clampf(t, 0.0, a.length)
	for tr in a.get_track_count():
		var b := sk.find_bone(a.track_get_path(tr).get_concatenated_subnames())
		if b < 0:
			continue
		match a.track_get_type(tr):
			Animation.TYPE_POSITION_3D:
				sk.set_bone_pose_position(b, a.position_track_interpolate(tr, t))
			Animation.TYPE_ROTATION_3D:
				sk.set_bone_pose_rotation(b, a.rotation_track_interpolate(tr, t))
			Animation.TYPE_SCALE_3D:
				sk.set_bone_pose_scale(b, a.scale_track_interpolate(tr, t))
	_pose_rein_aktiv += 1
	_pose_rein_tag = [name, t]
	return alt


func _pose_zurueck(alt: Array) -> void:
	if alt.is_empty():
		return
	var sk: Skeleton3D = alt[0]
	for b in sk.get_bone_count():
		sk.set_bone_pose_position(b, alt[b + 1][0])
		sk.set_bone_pose_rotation(b, alt[b + 1][1])
		sk.set_bone_pose_scale(b, alt[b + 1][2])
	_pose_rein_aktiv = maxi(_pose_rein_aktiv - 1, 0)


## der eigene Schild ohne Führen in [s] Sekunden, wenn die laufende Bewegung weitergeht
func _schild_voraus(s: float) -> Array:
	var rad := float(schild_faust.fuehr_rad)
	schild_faust.fuehr_rad = 0.0
	var alt := []
	if anim != null and anim.is_playing() and s > 0.0:
		var nm := String(anim.assigned_animation)
		var t: float = anim.current_animation_position + s * anim.get_playing_speed()
		if _abwehr_halt.size() == 2 and String(_abwehr_halt[0]) == nm:     # die Abwehr hält am Kontakt an und steht
			t = minf(t, float(_abwehr_halt[1]))
		alt = _pose_rein(nm, t)
	var out := schild_kapseln()
	_pose_zurueck(alt)
	schild_faust.fuehr_rad = rad
	return out


func _fuehr_bild(dt: float) -> void:
	var r: Dictionary = _fuehr["regel"]
	_fuehr["uhr"] += dt
	var uhr: float = _fuehr["uhr"]
	var von: Variant = _fuehr["von"]
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if down or sk == null or not is_instance_valid(von) or uhr > float(r["halt_s"]) + float(r["aus_s"]):
		schild_faust.fuehr_rad = 0.0
		_fuehr = {}
		return
	var ob := sk.find_bone("upperarm_l")
	var rad := float(schild_faust.fuehr_rad)
	schild_faust.fuehr_rad = 0.0     # Lage des Schilds ohne Führen
	var schild := schild_kapseln()
	schild_faust.fuehr_rad = rad
	if ob < 0 or schild.is_empty():
		return
	# Der Schild geht vor dem Schlag an die Stelle, an der die Waffe ihm am nächsten kommt, und steht dort, wenn sie kommt. Dazu
	# wird der Schlag einmal bis zum Aufschlag voraus gemessen, mit dem Vorstoß wie zuletzt. Der Waffe Bild für Bild zu folgen,
	# hielt sie zu früh an (waffe_stoppt rechnet das Ziel ein Bild voraus: Graks Axt 8 cm vor dem Schild, 46 auf 26 von 48)
	if not _fuehr.has("ziel"):
		var gang: Vector3 = (von.position - (_fuehr.get("ort", von.position) as Vector3)) / maxf(dt, 0.001)
		_fuehr["ort"] = von.position
		if uhr < -float(r["vor_s"]) - float(r["ein_s"]):
			return
		var n := int(r["schritte"])
		var leib := _koerper_ohne_arme()
		var vorher := INF     # kleinste Lücke zu Schild und Körper im Schritt davor
		# Waffe, Schild und Lücke dort, wo die Waffe im Bild anhält (waffe_stoppt: berührt Schild oder Körper, oder knapp vorbei). Was
		# die Bewegung danach zeigt, kommt nie (gemessen 21.12.: die Vorhersage zielte auf die Stelle hinter dem Helden, der Schild
		# ging von der Waffe weg). voraus_knapp_m: so nah gilt im Raster der Schritte als angehalten
		var halt_w := []
		var halt_s := []
		var nah := INF
		for i in n + 1:
			var s := -uhr * i / n
			# kennt der Angreifer das Ende seines Vorstoßes, gilt der Weg dorthin (Gemini 21.12., 18:48: die Geschwindigkeit von jetzt
			# hochgerechnet schießt bis 1 m über das Ziel, der Vorstoß bremst als Sinus ab)
			var weg: Vector3 = gang * s
			if von._stoss_ziel != Vector3.INF:
				weg = (von._stoss_ziel - von.position) * sin(0.5 * PI * i / n)
			var voraus: Array = _stopp_zwischen([], von._waffe_voraus(s), 1.0, weg)
			if voraus.is_empty():
				return     # er schlägt noch nicht
			var dann := _schild_voraus(s)     # auch der eigene Schild, wo er dann steht
			if dann.is_empty():
				dann = schild
			var l := _stopp_luecke(voraus, dann, dann.size())
			var beide := minf(l, _stopp_luecke(voraus, leib, 0))
			if i > 0 and beide > vorher and vorher <= float(r["voraus_knapp_m"]):
				break
			vorher = beide
			halt_w = voraus
			halt_s = dann
			nah = l
			if beide <= 0.0:
				break
		# Der Arm dreht höchstens max_grad. Die Schildmitte auf den nächsten Punkt der Waffe zu richten, bringt den Schild nicht immer
		# am nächsten (gemessen 21.12.: Stich neben den Schild 30 statt 6 cm). Darum unter Punkten längs der Waffe (punkte) und
		# Drehungen rund um den Arm (richtungen, ganz und halb so weit) die, mit der der gedrehte Schild ihr am nächsten kommt
		var s0: Vector3 = sk.global_transform * sk.get_bone_global_pose(ob).origin
		var m0: Vector3 = 0.5 * (halt_s[0][0] + halt_s[0][1])
		var arm := (m0 - s0).normalized()
		var quer := arm.cross(Vector3.UP if absf(arm.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT).normalized()
		var ziele := []
		for c: Array in halt_w:
			for k in int(r["punkte"]) + 1:
				ziele.append((c[0] as Vector3).lerp(c[1], float(k) / int(r["punkte"])))
		for k in int(r["richtungen"]):
			for teil: float in [1.0, 0.5]:
				ziele.append(s0 + (m0 - s0).rotated(quer.rotated(arm, TAU * k / int(r["richtungen"])), teil * deg_to_rad(float(r["max_grad"]))))
		var best := INF
		_fuehr["ziel"] = m0
		for q: Vector3 in ziele:
			var ax := (m0 - s0).cross(q - s0)
			if ax.length() < 0.000001:
				continue
			ax = ax.normalized()
			var wi := minf((m0 - s0).angle_to(q - s0), deg_to_rad(float(r["max_grad"])))
			var gedreht := halt_s.map(func(x: Array) -> Array: return [s0 + ((x[0] as Vector3) - s0).rotated(ax, wi), s0 + ((x[1] as Vector3) - s0).rotated(ax, wi), x[2]])
			var g := _stopp_luecke(halt_w, gedreht, gedreht.size())
			if g < best:
				best = g
				_fuehr["ziel"] = q
		_fuehr["ab"] = uhr
		_fuehr["noetig"] = nah > float(r["nah_genug_m"])     # trifft die Waffe den Schild ohnehin, bleibt der Arm, wie er ist
		if OS.get_environment("MESS") != "":
			print("FUEHR %s gegen %s: voraus %.3f m bei %.3f s vor dem Aufschlag" % [fighter.id, von.fighter.id, nah, -uhr])
	if not _fuehr["noetig"]:
		return
	var w := smoothstep(float(_fuehr["ab"]), float(_fuehr["ab"]) + float(r["ein_s"]), uhr)
	if uhr > float(r["halt_s"]):     # der Arm geht weich in die Bewegung zurück
		w = 1.0 - smoothstep(float(r["halt_s"]), float(r["halt_s"]) + float(r["aus_s"]), uhr)
	else:
		var mitte: Vector3 = 0.5 * (schild[0][0] + schild[0][1])
		var p: Vector3 = _fuehr["ziel"]
		var s: Vector3 = sk.global_transform * sk.get_bone_global_pose(ob).origin
		var achse := (mitte - s).cross(p - s)
		if achse.length() < 0.000001:
			return
		schild_faust.fuehr_achse = (sk.global_transform.basis.inverse() * achse).normalized()
		_fuehr["rad"] = minf((mitte - s).angle_to(p - s), deg_to_rad(float(r["max_grad"])))
	schild_faust.fuehr_rad = float(_fuehr["rad"]) * w


## wolf_mess_438: der Stab in der Hand als Strecke [a, b, r] längs seines Netzkastens (klingen_kapseln lässt ihn aus), damit der Biss
## auch an ihm vorbei plant
const STAB_LUFT := 0.05
func stab_kapseln() -> Array:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null:
		return []
	if stab_waffe != null and anim != null:     # 175 C: der Griff der Bewegung, die gerade steht (Messung ohne Bild dazwischen)
		_stab_griff(anim.current_animation)
	return _mit_schichten(func() -> Array:
		var out: Array = []
		for at: Variant in find_children("*", "BoneAttachment3D", true, false):
			var was := String(at.get_meta("was", ""))
			if not (was in STAFFS or was.begins_with("staff")):
				continue
			for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
				out.append(_strecke(sk, [at.bone_idx, at.global_transform.affine_inverse() * mm.global_transform, mm.get_aabb()], Transform3D.IDENTITY))
		return out
	, "stab")


## 2071: Klingen in der Hand (Anhänger außer Schild, Bogen, Stab) als Strecken [a, b, r] im Raum, wie schild_kapseln
func klingen_kapseln() -> Array:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null:
		return []
	return _mit_schichten(func() -> Array:
		var out: Array = []
		for at: Variant in find_children("*", "BoneAttachment3D", true, false):
			var kh := klinge_halt(at)
			if kh.is_empty():
				continue
			# Griff bis Spitze, Halbmesser die halbe Breite des Kastens (mit Parierstange), so wie wolf_mess_438 die Klinge misst
			# Neuss 196 (Chef 17.12., 20:44 „196 ja“): gerade Klingen mit dem am Netz gemessenen Halbmesser (regeln/klinge.json halbmesser_m);
			# mit der Parierstange war das Langschwert 0,20 m dick, das Bild zählte Treffer, die man nicht sieht
			var k: Array = _strecke(sk, [at.bone_idx, at.global_transform.affine_inverse() * (at.get_child(0) as Node3D).global_transform, kh], Transform3D.IDENTITY)
			var ka = kh.get("kasten")
			var hm: Dictionary = _klinge_regel_laden().get("halbmesser_m", {})
			var was := String(at.get_meta("was", ""))
			if hm.has(was):
				k[2] = float(hm[was]) * absf((at.get_child(0) as Node3D).global_transform.basis.get_scale().x)
			elif ka is AABB:
				var mass := [ka.size.x, ka.size.y, ka.size.z]
				mass.sort()
				k[2] = mass[1] * 0.5 * absf((at.get_child(0) as Node3D).global_transform.basis.get_scale().x)
			out.append(k)
		return out
	, "klingen")


## 709: Kasten [g] = [Knochen, Kasten zum Knochen, AABB] als Strecke [a, b, r] längs seiner längsten Achse im Raum [inv]; [flach]:
## der Schild als Kreuz aus zwei Strecken durch die Mitte seiner Fläche, Radius die halbe Dicke
## 872: Maße der Klinge am Anhänger [at] nach Halt.gegenstand (Griff, Spitze im Raum des angehängten Modells), leer für Schild, Bogen,
## Stab (beide Enden schlagen), Waffen im Modell und ohne Maße; dann gilt der Netzkasten wie bisher
func klinge_halt(at: Node) -> Dictionary:
	var was := String(at.get_meta("was", ""))
	if was == "" or was == "waffe-im-modell" or was.contains("shield") or was.contains("bow") or was in STAFFS or was.begins_with("staff"):
		return {}
	if at.get_child_count() == 0 or not (at.get_child(0) is Node3D):
		return {}
	var hm := Halt.gegenstand(was)
	if hm.is_empty() or float(hm.get("laenge", 0.0)) < 0.05:
		return {}
	return hm


static func _strecke(sk: Skeleton3D, g: Array, inv: Transform3D, flach := false) -> Array:
	var tr: Transform3D = sk.global_transform * sk.get_bone_global_pose(g[0]) * g[1]
	if g[2] is Dictionary:     # 872: Maße nach Halt (klinge_halt), Griff bis Spitze
		return [inv * (tr * (g[2]["griff"] as Vector3)), inv * (tr * (g[2]["spitze"] as Vector3)), 0.0]
	var box: AABB = g[2]
	var achsen := [box.get_longest_axis_index()]
	var r := 0.0
	if flach:
		var kurz := box.get_shortest_axis_index()
		achsen.append(3 - achsen[0] - kurz)
		r = box.size[kurz] * 0.5 * absf(tr.basis.get_scale()[kurz])
	var out: Array = []
	for ax in achsen:
		var p0: Vector3 = box.get_center()
		var p1: Vector3 = p0
		p0[ax] = box.position[ax]
		p1[ax] = box.end[ax]
		out.append([inv * (tr * p0), inv * (tr * p1), r])
	if flach:     # 709 (wolf_mess_438 Kleriker 71,9 s: Schild 9 cm im Wolf, am Rand zwischen den Armen des Kreuzes): dazu die Diagonalen
		var a0: int = achsen[0]
		var a1: int = achsen[1]
		for sg in [1.0, -1.0]:
			var p0: Vector3 = box.get_center()
			var p1: Vector3 = p0
			p0[a0] = box.position[a0]
			p1[a0] = box.end[a0]
			p0[a1] = box.get_center()[a1] - sg * box.size[a1] * 0.5
			p1[a1] = box.get_center()[a1] + sg * box.size[a1] * 0.5
			out.append([inv * (tr * p0), inv * (tr * p1), r])
	return out if flach else out[0]


## 709: hieb_plan, gemerkt je Hieb, Art des Ziels, Treffer oder daneben und Blickwinkel des Ziels zur Figur (15°-Stufen): das
## Ziel steht dabei in seiner Ruhe, der Plan gilt wieder (gegen die flache Schnecke kostet er sonst bis 0,1 s)
static var hieb_plaene := {}
func _hieb_plan_merk(hn: String, other, ziel: Array, to: Vector3, d: Vector3, soll: float, seit := 0.0) -> Array:
	var rel := wrapf(other.rotation.y - atan2(-d.x, -d.z), -PI, PI)
	# 900: auch nach Grundhaltung und laufender Ruhebewegung (der Stand galt sonst für die Haltung, in der er zuerst geplant wurde)
	var haltung := ""
	if other.fighter.monster != null and other.anim:
		haltung = ("Hocke" if other.pouncing else "Stehen") + "/" + (String(other.anim.current_animation) if String(other.anim.current_animation) in RUHE_GESTEN else "")
	var key := "%d|%s|%s|%.2f|%d|%.2f|%s" % [get_instance_id(), hn, other._mein_ersatz() if other.fighter.monster != null else "Held", soll, roundi(rad_to_deg(rel) / 15.0), other.model.global_transform.basis.get_scale().x if other.model else 1.0, haltung]
	key += "|%.2f" % seit
	if not hieb_plaene.has(key):
		# 595: steht der Held [seit] seitlich (Klinge auf die Mitte), liegt das Ziel in seinem Raum um so viel in x verschoben
		var to_s: Vector3 = to - Basis(Vector3.UP, atan2(d.x, d.z)) * Vector3(seit, 0.0, 0.0)
		hieb_plaene[key] = hieb_plan(_hieb_bahn(hn), ziel, to_s, d, soll, HIEB_KOERPER_LUFT)
	return hieb_plaene[key]


## 709: Plan des Angriffs [bahn] (_hieb_bahn) gegen den Körper [ziel] (Kapseln, Welt) des Ziels bei [to], die Figur blickt nach
## [d]: [Abstand der Ursprünge, t des nächsten Punkts der Waffe, Abstand für die Waffe, Abstand für den Körper]. Die Waffe kommt dem
## Körper bis [soll] nahe (< 0: so tief darin), Körper und Schild der Figur bleiben während des ganzen Angriffs [luft] vor Körper
## und [hindernis] des Ziels (sein Schild), die Waffe ebenso vor [hindernis]. Die Waffe sucht von weit nach nah (aus der Nähe
## schwingt sie über ein flaches Ziel hinweg); Waffe 0: sie erreicht es von nirgends
static func hieb_plan(bahn: Array, ziel: Array, to: Vector3, d: Vector3, soll: float, luft: float, hindernis: Array = []) -> Array:
	if bahn.is_empty() or ziel.is_empty():
		return [0.0, 0.0, 0.0, 0.0]
	var inv := Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), to).affine_inverse()
	var zl: Array = _im_raum(ziel, inv)     # Ziel im Raum der Figur, als stünde sie in seinem Ursprung; x zurück = Ziel um +x in Z
	var hl: Array = _im_raum(hindernis, inv)
	var vorn := INF
	for c in zl:
		vorn = minf(vorn, minf(c[0].z, c[1].z) - float(c[2]))
	var weit := -INF
	for s in bahn:
		for w in s[1]:
			weit = maxf(weit, maxf((w[0] as Vector3).z, (w[1] as Vector3).z) + float(w[2]))
	var x0: float = weit - vorn + 0.1
	var xk := 0.0
	var x := x0
	var hi := x0
	while x > maxf(0.15, x0 - 1.6):
		if float(_klinge_luecke(bahn, zl, x)[0]) < soll:
			var lo := x
			for i in 5:
				var mid := (lo + hi) * 0.5
				if float(_klinge_luecke(bahn, zl, mid)[0]) < soll:
					lo = mid
				else:
					hi = mid
			xk = lo
			break
		hi = x
		x -= 0.1
	var xb := maxf(xk, 0.2)
	while xb < 4.0 and minf(_koerper_luecke(bahn, zl + hl, xb, 2), _koerper_luecke(bahn, hl, xb, 1, 1)) < luft:
		xb += 0.05
	var xs := maxf(xk, xb)
	var tk := float(_klinge_luecke(bahn, zl, xs)[1])
	# 709: [4] die kleinste Lücke danach (ab NACH_T nach dem Aufschlag): ein Hieb mit zweitem Schwung fährt dort noch einmal durch
	return [xs, tk, xk, xb, float(_klinge_luecke(bahn, zl, xs, tk + NACH_T)[0])]


static func _im_raum(kaps: Array, inv: Transform3D) -> Array:
	var out: Array = []
	for c in kaps:
		var a: Vector3 = inv * (c[0] as Vector3)
		var b: Vector3 = inv * (c[1] as Vector3)
		out.append([a, b, float(c[2]), (a + b) * 0.5, a.distance_to(b) * 0.5 + float(c[2])])
	return out


## kleinste Lücke der Waffe (Kapseln s[1]) zu [zl] über den ganzen Weg, wenn die Figur [x] zurück steht: [Lücke, t]
static func _klinge_luecke(bahn: Array, zl: Array, x: float, t_ab := -INF) -> Array:
	var best := INF
	var bt := 0.0
	var v := Vector3(0.0, 0.0, x)
	for s in bahn:
		if float(s[0]) < t_ab:
			continue
		for w in s[1]:
			var a: Vector3 = w[0]
			var b: Vector3 = w[1]
			var m: Vector3 = (a + b) * 0.5
			var hm: float = a.distance_to(b) * 0.5 + float(w[2])
			for c in zl:
				# grob vorweg: Kugel um beide Strecken (Mitte, halbe Länge + Radius)
				if m.distance_to(c[3] + v) - hm - float(c[4]) >= best:
					continue
				var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(a, b, c[0] + v, c[1] + v)
				var g: float = pq[0].distance_to(pq[1]) - float(w[2]) - float(c[2])
				if g < best:
					best = g
					bt = s[0]
	return [best, bt]


## kleinste Lücke der Teile [teil] (2: Körper, 1: Waffe) zu [zl], jedes [schritt]-te Bild, die Figur [x] zurück
static func _koerper_luecke(bahn: Array, zl: Array, x: float, schritt := 2, teil := 2) -> float:
	var best := INF
	if zl.is_empty():
		return best
	var v := Vector3(0.0, 0.0, x)
	for k in range(0, bahn.size(), schritt):
		for e in bahn[k][teil]:
			var m: Vector3 = ((e[0] as Vector3) + (e[1] as Vector3)) * 0.5
			var hm: float = (e[0] as Vector3).distance_to(e[1]) * 0.5 + float(e[2])
			for c in zl:
				if m.distance_to(c[3] + v) - hm - float(c[4]) >= best:
					continue
				var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(e[0], e[1], c[0] + v, c[1] + v)
				best = minf(best, pq[0].distance_to(pq[1]) - float(e[2]) - float(c[2]))
	return best


## 438: wie weit die Figur in der jetzigen Haltung von ihrem Ursprung in Richtung [zu] (waagerecht) reicht, mit Schild und Waffe;
## nie weniger als body_r(). Der Kasten um Schild und Waffe mit VORNE_LUFT: im Biss schnellt die Schnauze weiter vor als im
## Augenblick, für den bite[] gilt, und der Getroffene hebt den Schild (wolf_mess_438: mit den Ecken des Kastens auf 0,71 noch 9 cm darin)
const VORNE_LUFT := 0.05
## 1453 [bis]: nur was der Träger unter dieser Höhe (m über dem Boden) hält, zählt (biss_1284 Seed 9, CLERIC, am Rechner mit Kaufmodellen:
## die Klinge des Söldners in Hüfthöhe zeigte zur Ratte, Rand 0,93 statt 0,54 m; die Ratte biss 0,48 m vor dem Schild in die Luft, ihr
## Kopf reicht nur bis 0,4 m, unter der Klinge hindurch)
func vorne(zu: Vector3, ohne_waffen := false, bis := INF) -> float:
	var d := Vector3(zu.x, 0.0, zu.z).normalized()
	var m := body_r()
	if fighter.monster != null or d == Vector3.ZERO:
		return m
	for c in kapseln():
		for q in [c[0], c[1]]:
			m = maxf(m, d.dot(q - position) + float(c[2]))
	for g in traegt():
		if String(g[2]) == "" or ohne_waffen:
			continue
		var box: AABB = g[1]
		if bis < INF:
			var unten := INF
			for i in 8:
				unten = minf(unten, ((g[0] as Transform3D) * box.get_endpoint(i)).y - global_position.y)
			if unten > bis:
				continue
		for i in 8:
			m = maxf(m, d.dot((g[0] as Transform3D) * box.get_endpoint(i) - position) + VORNE_LUFT)
	return m


## 438: was die Figur in der Hand trägt (Schild, Klinge) als Kästen [Transform3D, AABB] (Welt), mit Namen
func traegt() -> Array:
	var out: Array = []
	if _ruhe_messen:     # 2184: Grundhaltung vom Beginn der Wende
		for g in _ruhe_lok[1]:
			out.append([global_transform * (g[0] as Transform3D), g[1], g[2]])
		return out
	for at: Variant in find_children("*", "BoneAttachment3D", true, false):
		for m in at.find_children("*", "MeshInstance3D", true, false):
			out.append([m.global_transform, m.get_aabb(), String(at.get_meta("was", ""))])
	return out


## Wie weit p (Welt) am Boden außerhalb des Umrisses liegt (< 0: darin); [bei]: so, als stünde die Figur dort (438)
## (5a) der gestoßene Sperrer wartet mit angehaltenem Tween [tw], bis der Durchbrechende [rf] ihn im Bild erreicht (Körper an Körper,
## werte.json arena.durchbruch stoss_kontakt_m, höchstens stoss_warte_max_s); dann rammt der und der Stoß läuft weiter
func _stoss_warten(rf: Variant, tw: Tween) -> void:
	var w := 0.0
	var bis := float(_stoss_w("stoss_warte_max_s"))
	var nah := float(_stoss_w("stoss_kontakt_m"))
	while w < bis and is_instance_valid(rf) and clearance(rf.global_position) > rf.umriss_r() + nah:
		await get_tree().process_frame
		w += get_process_delta_time()
	if is_instance_valid(rf):
		rf.rammen()
	if tw.is_valid():
		tw.play()


## (5a) der Durchbrechende rammt mit Schulter und Schild (werte.json arena.durchbruch ram_bewegung, ram_s), dann rennt er weiter
func rammen() -> void:
	var n := String(_stoss_w("ram_bewegung"))
	if anim == null or not anim.has_animation(n):
		return
	var vor := String(anim.current_animation)
	_play(n, 0.05)
	get_tree().create_timer(float(_stoss_w("ram_s"))).timeout.connect(func() -> void:
		if String(anim.current_animation) == n and vor != "" and vor != n:
			_play(vor, 0.1))


func clearance(p: Vector3, bei := Vector3.INF, gier := NAN, hoehe := INF) -> float:
	var box := footprint(hoehe)
	var tr := global_transform
	if bei != Vector3.INF:
		tr.origin = Vector3(bei.x, tr.origin.y, bei.z)
	if not is_nan(gier):
		tr.basis = Basis(Vector3.UP, gier) * Basis.from_scale(scale)
	var loc := tr.affine_inverse() * p
	var dx := maxf(box.position.x - loc.x, loc.x - box.end.x)
	var dz := maxf(box.position.z - loc.z, loc.z - box.end.z)
	if dx <= 0.0 and dz <= 0.0:
		return maxf(dx, dz)
	return Vector2(maxf(dx, 0.0), maxf(dz, 0.0)).length()


## Kleinster Abstand der Strecke a → b zu einer stehenden anderen Figur (Rand der Heldin an Umriss), in 16 Schritten.
## 438 (Prüfer Film 08:18: Wölfe laufen durcheinander, 0:18,6, 0:19,2, 0:42,2, 0:44,6; _detour sah die anderen nur dort, wo sie
## gerade stehen): wer unterwegs ist, zählt auch an den Punkten seiner Bahn bis zu seinem Platz
func _seg_gap(a: Vector3, b: Vector3, skip = null, rumpf := true) -> float:
	var g := INF
	var r := own_r()
	# 438 (wolf_mess_438: Wolf 3 lief mit dem Kopf 0,15 m in Wolf 2, sein Ursprung blieb 0,3 m davon): ein Tier läuft mit dem
	# Rumpf voran (oder rückwärts mit dem Heck), nicht als Kreis um den Ursprung; die Strecke reicht um eine halbe Länge weiter
	if rumpf and fighter.monster != null:
		var box := footprint()
		var d := Vector3(b.x - a.x, 0.0, b.z - a.z)
		d = d.normalized() if d.length() > 0.01 else Vector3(basis.z.x, 0.0, basis.z.z).normalized()
		var l := maxf(maxf(-box.position.z, box.end.z) - r, 0.0)     # vorwärts oder rückwärts (heim): beide Enden
		a = a - d * l
		b = b + d * l
	for o: Variant in kampfort.figures.values():
		if o == self or o == skip or not o.visible or o.down:
			continue
		var orte: Array = [Vector3.INF]
		# wer mit mir den Platz tauscht (sein Ziel ist mein Start), zählt nur, wo er steht: seine Bahn führt durch meinen Platz
		# 717 C: ein beißender Tauschpartner (Biss, dann abgesetzt) zählt mit seiner Bahn, er kommt nicht hierher (wolf_mess_438)
		if o.unterwegs() and (Vector2(o.home.x - a.x, o.home.z - a.z).length() > 1.0 or o.gang != "heim"):
			orte.append_array(o.bahn_punkte())
		for at in orte:
			g = minf(g, o.strecke_luft(a, b, at) - r)
		if not is_nan(o.dreh_ziel) and o.tween and o.tween.is_running():     # 438: dreht gerade, auch schon in der Zielrichtung
			g = minf(g, o.strecke_luft(a, b, Vector3.INF, o.dreh_ziel) - r)
	return g


## Kleinste clearance() der Strecke a → b in 16 Schritten, die Figur an [bei] (INF: wo sie steht); eine Umkehrung je Strecke
func strecke_luft(a: Vector3, b: Vector3, bei := Vector3.INF, gier := NAN) -> float:
	var box := footprint()
	var tr := global_transform
	if bei != Vector3.INF:
		tr.origin = Vector3(bei.x, tr.origin.y, bei.z)
	if not is_nan(gier):
		tr.basis = Basis(Vector3.UP, gier) * Basis.from_scale(scale)
	var inv := tr.affine_inverse()
	var la := inv * a
	var lb := inv * b
	var g := INF
	for k in 17:
		var loc := la.lerp(lb, k / 16.0)
		var dx := maxf(box.position.x - loc.x, loc.x - box.end.x)
		var dz := maxf(box.position.z - loc.z, loc.z - box.end.z)
		g = minf(g, maxf(dx, dz) if dx <= 0.0 and dz <= 0.0 else Vector2(maxf(dx, 0.0), maxf(dz, 0.0)).length())
	return g


## 438: Wegpunkte (Welt) dieser Figur von hier bis zu ihrem Platz, solange sie läuft; je Abschnitt alle 0,5 m einer
var bahn: Array = []
var dreh_ziel := NAN     # 438: Ziel der Drehung daheim (_turn_home), solange sie läuft
func unterwegs() -> bool:
	return tween != null and tween.is_running() and gang != "dreh" and not bahn.is_empty()


func bahn_punkte() -> Array:
	var out: Array = []
	var von := position
	for q in bahn:
		var n := maxi(1, int(ceilf(Vector2(q.x - von.x, q.z - von.z).length() / 0.5)))
		for i in range(1, n + 1):
			out.append(von.lerp(q, float(i) / n))
		von = q
	return out


## 1589.4 (Chef 25.11., 09:55: „der Umriss jeder Figur folgt ihrer Form“, ersetzt den Kreis um die halbe Diagonale): Umriss als
## Kapsel aus dem Kasten der Netze in Ruhe am Boden (footprint): Halbmesser = halbe kurze Seite, Länge = lange minus kurze Seite,
## Achse längs der langen Seite im eigenen Raum, Mitte im Punkt der Figur. Held und Söldner: Kreis HERO_R (348.7, Länge 0)
## 2188.4 Teil 2: die Form der Figur in der Ebene (kapsel_je_art), {} ohne Ebene
func _ebene_form() -> Dictionary:
	if not _ebene_bild():
		return {}
	var ef: Variant = kampfort.mars._ebene().finde(String(fighter.id))
	return ef.k if ef != null else {}


func umriss_r() -> float:
	var ek := _ebene_form()
	if not ek.is_empty():
		return float(ek["r"])
	if fighter.monster == null:
		return HERO_R
	var box := kapsel_kasten()
	return maxf(0.5 * minf(box.size.x, box.size.z), 0.1)     # der Kasten ist im eigenen Raum, die Figur steht skaliert


func kapsel_laenge() -> float:
	var ek := _ebene_form()
	if not ek.is_empty():
		return float(ek["laenge"])
	if fighter.monster == null:
		return 0.0
	var box := kapsel_kasten()
	return absf(box.size.x - box.size.z)


## Achse der Kapsel am Boden (Welt, x und z), längs der langen Seite des Kastens, gedreht mit der Figur
func kapsel_achse() -> Vector2:
	var ek := _ebene_form()
	if not ek.is_empty():
		var u := Vector2(sin(rotation.y), cos(rotation.y))
		return u.orthogonal() if String(ek["achse"]) == "quer" else u
	var box := kapsel_kasten() if fighter.monster != null else AABB()
	var lok := Vector3.RIGHT if box.size.x >= box.size.z else Vector3.BACK
	var w := Basis(Vector3.UP, rotation.y) * lok
	return Vector2(w.x, w.z)


## 1589.4 (Sokrates 25.11., 14:24 zu Ü20): der Kasten, aus dem die Kapsel kommt. Tiere: der Kasten der Netze in Ruhe (footprint);
## Zweibeiner (Goblin, Kobold, Späher, Schamane, Skelett, Wiedergänger, Krogg, Grak): ihr Netz trägt Waffe, Bodenschatten oder ruht in
## T-Haltung, darum wie beim Kaufhelden (438) der Kasten der Rumpf- und Beinknochen in Ruhe, um KAUF_RAND erweitert (ohne Arme ab
## Schlüsselbein oder Schulter, ohne IK- und Waffenknochen)
var _kk := AABB()
var _kk_ok := false
func kapsel_kasten() -> AABB:
	if not _zweibeiner():
		return footprint()
	if not _kk_ok:
		_kk_ok = true
		_kk = footprint()
		var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
		if sk:
			var inv := global_transform.affine_inverse()
			var first := true
			for bi in sk.get_bone_count():
				if _arm_oder_waffe(sk, bi):
					continue
				var q: Vector3 = inv * (sk.global_transform * sk.get_bone_global_rest(bi).origin)
				var bb := AABB(q - Vector3(KAUF_RAND, 0.0, KAUF_RAND), Vector3(2 * KAUF_RAND, 0.0, 2 * KAUF_RAND))
				_kk = bb if first else _kk.merge(bb)
				first = false
			_kk.position.y = 0.0
			_kk.size.y = 1.8
	return _kk


func _arm_oder_waffe(sk: Skeleton3D, bi: int) -> bool:
	var n := sk.get_bone_name(bi).to_lower()
	if n.begins_with("ik_") or n == "axt" or n.contains("weapon"):
		return true
	var b := bi
	while b >= 0:
		var m := sk.get_bone_name(b).to_lower()
		if m.contains("clavicle") or m.begins_with("chesttop-sh"):
			return true
		b = sk.get_bone_parent(b)
	return false


## die eigene Kapsel jetzt in der Welt [p, q, r] (Arena.kapsel), um die Mitte des Körpers (Kasten), gedreht mit der Figur
func umriss_kapsel() -> Array:
	return kapsel_bei(Vector2(position.x, position.z), rotation.y)


## 1589.4 Rudel (DESIGN-GEGNER.md 4, Chef 26.11., 10:29): Mitte zu Mitte zum Ziel [other] an seinem Angriffsplatz, wo er nach dem
## Angriff steht: der Stand beim Aufschlag ohne Platzsuche (wie _bite_plan und _hieb am Anfang, Rand des Ziels aus der weitesten
## von acht Richtungen) plus das Absetzen (ABSETZEN, F2;
## Untote und Krogg: 0; [mit_absetzen] falsch: nur der Stand beim Aufschlag); ohne Biss und Hieb INF
func angriffsplatz_m(other, mit_absetzen := true) -> float:
	if fighter.monster == null or other == null:
		return INF
	if _ebene_bild():     # 2188.4 Teil 2 (Chef 05.12.): der Platz aus der Ebene
		var eb: Variant = kampfort.mars._ebene()
		var ef: Variant = eb.finde(String(fighter.id))
		var et: Variant = eb.finde(String(other.fighter.id))
		if ef != null and et != null:
			return eb.angriffsplatz(ef, et, mit_absetzen)
	# 2184: steht das Ziel in einer Wende (Drehen_L/R, 2179), zählt seine Grundhaltung
	var ruhe: bool = other.has_method("ruhe_messen") and other.ruhe_messen(true)
	var m := _angriffsplatz_m(other, mit_absetzen)
	if ruhe:
		other.ruhe_messen(false)
	return m


func _angriffsplatz_m(other, mit_absetzen: bool) -> float:
	var zu := Vector3(position.x - other.position.x, 0.0, position.z - other.position.z)
	var stand := INF
	# 2174 (2024 mit 1589.4): hat er den Prankenhieb angesagt, steht er wie in _hieb nach den Maßen der Pranke, ohne Weg der Waffe
	var pr: bool = angesagt is Dictionary and String(angesagt.get("id", "")) == "paw" and pranke.size() >= 3 and anim != null and anim.has_animation("Prankenhieb")
	var h: Array = pranke if pr else hieb
	if _zweibeiner() and weg.has("Gehen") and h.size() >= 3:
		stand = other.body_r() - AXT_IM_RAND + float(h[0]) * model.scale.x
		# wie _hieb: der Stand nach dem Weg der Waffe gegen den Körper des Ziels
		var bb: Array = _hieb_bahn("Hieb", deg_to_rad(float(hieb[2]))) if not pr and traegt().any(func(g): return g[2] != "" and not String(g[2]).to_lower().contains("shield")) else []
		if not bb.is_empty() and zu.length() > 0.01:
			var pl: Array = hieb_plan(bb, other.koerper(), other.position, -zu.normalized(), -HIEB_TIEF, HIEB_KOERPER_LUFT, other.schild_kapseln())
			if float(pl[2]) > 0.0:
				stand = float(pl[0])
	elif bite.has("Biss"):
		# der Rand des Ziels aus jeder Richtung (vorne hängt an Blick und Schild des Ziels, das sich dreht): der weiteste, so bleibt der
		# Platz derselbe, wie es sich auch dreht
		var rand := 0.0
		for i in 8:
			rand = maxf(rand, other.vorne(zu.rotated(Vector3.UP, TAU * i / 8.0) if zu.length() > 0.01 else Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0), ZUNGE.has(art()), hoehe_oben()))
		stand = rand + float(bite["Biss"][0]) * model.scale.x - float(SCHNAUZE_NAEHER.get(art(), 0.0))
		if other.has_method("blockt") and other.blockt():     # wie _bite_plan: wer mit dem Schild abwehrt, stößt ihn vor
			stand += ABWEHR_VOR
	return stand + (ABSETZEN * _scale() if mit_absetzen and Arena.setzt_ab(String(fighter.monster.get("id", ""))) else 0.0)


## die eigene Kapsel, stünde der Punkt der Figur bei [p] mit Gier [yaw]
func kapsel_bei(p: Vector2, yaw: float) -> Array:
	var ek := _ebene_form()
	if not ek.is_empty():     # 2188.4 Teil 2 (Chef 05.12.: Bild nimmt Ebene-Maße): Kapsel aus kapsel_je_art wie Ebene.kapsel_bei
		var u := Vector2(sin(yaw), cos(yaw))
		var r := float(ek["r"])
		var c := p + u * (float(ek["vorn"]) - r)
		var l := float(ek["laenge"])
		match String(ek["achse"]):
			"laengs":
				return [c, c - u * l, r]
			"quer":
				var v := u.orthogonal()
				return [c + v * l / 2.0, c - v * l / 2.0, r]
		return [c, c, r]
	if fighter.monster == null:
		return Arena.kapsel(p, Vector2.RIGHT, 0.0, HERO_R)
	var box := kapsel_kasten()
	var c := Basis(Vector3.UP, yaw) * box.get_center()
	var lok := Vector3.RIGHT if box.size.x >= box.size.z else Vector3.BACK
	var w := Basis(Vector3.UP, yaw) * lok
	return Arena.kapsel(p + Vector2(c.x, c.z), Vector2(w.x, w.z), kapsel_laenge(), umriss_r())


## die eigene Kapsel am Ziel [b] (Punkt der Figur), so gedreht, wie sie dort steht (_face: zum Ziel, Wolf halb seitlich)
func kapsel_am_ziel(b: Vector2) -> Array:
	if not kampfort or fighter.monster == null:
		return kapsel_bei(b, rotation.y)
	var p0 := position
	var r0 := rotation.y
	var n0: float = neck.want if neck else 0.0
	position = Vector3(b.x, position.y, b.y)
	_face()
	var yaw := rotation.y
	position = p0
	rotation.y = r0
	if neck:
		neck.want = n0
	return kapsel_bei(b, yaw)


## Länge der Kapsel für einen Weg: der Punkt der Figur liegt nicht in der Mitte des Körpers (Wolf: Kopf vorn); vorwärts wie
## rückwärts reicht sie an beiden Enden um den Versatz längs der Achse weiter
func weg_laenge() -> float:
	if fighter.monster == null:
		return 0.0
	var box := kapsel_kasten()
	var c := box.get_center()
	return kapsel_laenge() + 2.0 * absf(c.x if box.size.x >= box.size.z else c.z)


func own_r() -> float:
	if fighter.monster == null:
		return HERO_R
	var box := footprint()
	return maxf(0.5 * minf(box.size.x, box.size.z), 0.1)



## 438 (wolf_mess_438: Wolf 1 drehte am Umweg um 120° auf der Stelle und schwang mit dem Kopf 45 px aus dem Bild): an der Ecke
## [p] eines Umwegs dreht die Figur von [von] nach [nach]; im Bild nur, wenn jede Lage dazwischen im Bild bleibt
func _im_bild_dreh(p: Vector3, von: Vector3, nach: Vector3) -> bool:
	var w0 := atan2(von.x, von.z)
	var dw := wrapf(atan2(nach.x, nach.z) - w0, -PI, PI)
	var n := maxi(1, int(ceilf(absf(dw) / deg_to_rad(30.0))))
	for i in n + 1:
		var w := w0 + dw * i / n
		if not _im_bild(p, Vector3(sin(w), 0.0, cos(w))):
			return false
	return true



## 1284: Körperkapseln von [other], zu [zu] gedreht (um seinen Ursprung; so steht es, wenn es sich zum Angreifer dreht, _face_sanft)
static func _koerper_zu(other: Variant, zu: Vector3) -> Array:
	var v: Vector3 = zu - other.position
	var gedreht := Basis(Vector3.UP, wrapf(atan2(v.x, v.z) - other.rotation.y, -PI, PI))
	var o: Vector3 = other.position
	var out: Array = []
	for c: Array in other.koerper():
		var c2: Array = c.duplicate()
		c2[0] = o + gedreht * ((c[0] as Vector3) - o)
		c2[1] = o + gedreht * ((c[1] as Vector3) - o)
		out.append(c2)
	return out


## 438: steht die Figur an [p] mit Blick [blick] (waagerecht) ganz in der Szene, über dem Bedienfeld, 8 dp Rand?
## 438 (wolf_mess_438: Wolf 1 am Umweg 32 px draußen, obwohl sein Kasten in Ruhe mit 8 dp Rand im Bild war): im Lauf streckt er
## Läufe und Kopf über den Kasten der Ruhe hinaus; darum mehr Rand
const IM_BILD_DP := 20.0
func _im_bild(p: Vector3, blick: Vector3, dp := IM_BILD_DP) -> bool:
	var sr: Rect2 = kampfort.scene_rect()
	var rand: float = dp * sr.size.x / 412.0
	var box := footprint()
	var b := Basis(Vector3.UP, atan2(blick.x, blick.z)) if Vector2(blick.x, blick.z).length() > 0.01 else basis
	var hoch: float = kampfort.screen_of(position).y - kampfort.screen_of(head()).y
	# 642 (wolf_mess_438 Seed 7, erster Kampf, 35,4 s: am Boden war der Kasten im Bild, der Kopf in 1,34 m Höhe lag 81 px rechts draußen;
	# die Kamera blickt schräg): seitlich auch in Kopfhöhe
	var oben: float = head().y - position.y
	for i in 8:
		var q := box.get_endpoint(i)
		var w: Vector3 = p + b * Vector3(q.x, 0.0, q.z) * scale.x
		var sp: Vector2 = kampfort.screen_of(w)
		if sp.x < rand or sp.x > sr.size.x - rand or sp.y - hoch < rand:
			return false
		var sp2: Vector2 = kampfort.screen_of(w + Vector3.UP * oben)
		if sp2.x < rand or sp2.x > sr.size.x - rand:
			return false
	return true


## 406 (Chef 01.11., 13:1x: „Sein Schild hängt drunter. Dann wird er vom Wolf angeknabbert und reißt dann das Schild hoch“): wer
## mit Schild kämpft, wehrt einen Angriff ab, bevor er ankommt; der Schild trifft den Angriff im Aufschlag (Kontakt aus held_kampf.py).
## Gelungen: die Abwehr läuft aus. art: „sprung“ (Sprungbiss: schwere Abwehr), „fern“ (Pfeil, Zauber), sonst nah (Biss, Hieb).
const ABWEHR := {"sprung": ["SS_BlockHeavy1", "SS_BlockHeavy2", "SS_BlockMedium1"], "fern": ["SS_BlockMedium1", "SS_ParryHigh1", "SS_BlockMedium2"],
	"nah": ["SS_BlockLight", "SS_BlockMedium1", "SS_BlockMedium2", "SS_ParryLow"]}
var abwehr_nr := 0

var _abwehr_letzt := ""

## 406.2 (Chef 03.11., 06:59: „Wenn dem Parieren gelingt … eine Abwehrbewegung … beim Angriff mit Schild … muss man ja auch nicht
## ausweichen … beim Wolf wäre das so eine Abwehr tief … oder Abwehr Mitte oder mal links, rechts … variieren … wenn der Wolf von links
## angreift“): die gelungene Abwehr nach der Seite, von der der Angriff kommt (im Blick des Helden; Modell: links = +X), gegen tiefe
## Gegner (Wolf, Ratte) tief oder Mitte; je Seite zwei von drei zur Seite, eine zur Mitte, damit es wechselt
const PARADE_SEITE := 7.5      # Grad aus der Blickrichtung, ab denen die Parade zur Seite geht
## 662 (Chef t270.9, 08.11., 20:50: „Ich erkenne keinen Unterschied, von welcher Seite der Angriff kommt“): mit 30° ging jede Parade
## zur Mitte; die Wölfe des Rudels kommen aus der Aufstellung (kampfort._stand) nur 10–29° von der Seite, der einzelne 5°
## (parade_seite_662). Gemessen wird gegen die Blickrichtung, in die _face_sanft den Helden vor der Parade dreht (zum Gegnerfeld),
## nicht gegen die gerade eingenommene: links = +X des Modells
static func parade_winkel(blick: Vector3, von: Vector3) -> float:
	return rad_to_deg(Vector2(blick.x, blick.z).angle_to(Vector2(von.x, von.z))) * -1.0

func _parade_liste(von: Vector3, art: String, tief: bool) -> Array:
	var blick := global_transform.basis.z
	if kampfort != null and is_instance_valid(kampfort) and not vier(fighter):
		blick = kampfort.global_transform.basis * kampfort.facing(fighter.side == "FOES")
	var ang := parade_winkel(blick, von - global_position)
	var mitte := "SS_ParryLow" if tief else "SS_BlockMedium1"
	if ang > PARADE_SEITE:
		return ["SS_ParryLeft", mitte, "SS_ParryLeft"]
	if ang < -PARADE_SEITE:
		return ["SS_ParryRight", mitte, "SS_ParryRight"]
	if art == "sprung":
		return ["SS_ParryHigh1", "SS_BlockHeavy1", "SS_ParryHigh2"]
	if tief:
		return ["SS_ParryLow", "SS_BlockMedium1", "SS_ParryLow", "SS_BlockMedium2"]
	return ["SS_ParryHigh1", "SS_BlockMedium1", "SS_ParryHigh2", "SS_BlockMedium2"]


## 406.2: tiefer Gegner (vierbeinig, nicht fliegend): die Parade geht tief oder zur Mitte
func niedrig() -> bool:
	return fighter.monster != null and not _zweibeiner() and _mein_ersatz() != "giant_bat"


func blockt() -> bool:
	return _ss() and not down


## [name] (438a): die Abwehrbewegung, die die Ebene nennt, statt der eigenen Wahl
## [steht_ms]: bis dahin steht der Schild schon im Bild des Kontakts und bleibt dort bis zum Aufschlag (der Angreifer rückt ab dann vor)
func abwehr(lands_ms: int, art: String, von := Vector3.INF, gelungen := false, tief := false, name := "", steht_ms := -1) -> void:
	if not _ss():
		return
	var liste: Array = (ABWEHR.get(art, ABWEHR["nah"]) as Array).filter(func(x): return anim.has_animation(x))
	if gelungen and von != Vector3.INF and art != "fern":
		var pl := _parade_liste(von, art, tief).filter(func(x): return anim.has_animation(x))
		if not pl.is_empty():
			liste = pl
	if liste.is_empty():
		return
	# reihum statt Zufall: nie zweimal dieselbe hintereinander (mindestens drei Varianten, DESIGN-LEITBILD 2)
	var nm: String = liste[(abwehr_nr + hash(String(fighter.id))) % liste.size()]
	if nm == _abwehr_letzt and liste.size() > 1:
		abwehr_nr += 1
		nm = liste[(abwehr_nr + hash(String(fighter.id))) % liste.size()]
	if name != "" and anim.has_animation(name):
		nm = name
		_wehr_name = name
	_abwehr_letzt = nm
	abwehr_nr += 1
	var k: float = float(kampf_info.get("kontakt", {}).get(nm, 0.25))
	var vor_ms := lands_ms - int(k * 1000.0)
	# 438a (Probefilm 11.12.: der Wolf rückte in seinen Vorstoß, bevor der Schild oben war, sein Kopf stand im Schild): die Abwehr, die
	# die Ebene nennt, steht, wenn der Angreifer vorrückt, und hält im Bild des Kontakts bis zum Aufschlag
	var halte_ms := 0
	if name != "" and nm == name and steht_ms >= 0 and steht_ms - int(k * 1000.0) < vor_ms:
		var frueh := maxi(0, steht_ms - int(k * 1000.0))
		halte_ms = vor_ms - frueh
		vor_ms = frueh
	if OS.get_environment("MESS") != "":     # film_406 MESS: Schild steht beim Aufschlag (Kontakt gegen Aufschlag)
		var seite := ""
		if von != Vector3.INF:
			var lv := global_transform.basis.inverse() * (von - global_position)
			seite = ", Angreifer %.0f° (links +)%s" % [rad_to_deg(atan2(lv.x, lv.z)), ", tief" if tief else ""]
		print("ABWEHR %s %s%s%s: Aufschlag in %d ms, Kontakt nach %d ms, Beginn in %d ms" % [fighter.id, nm, " gelungen" if gelungen else "", seite, lands_ms, int(k * 1000.0), vor_ms])
	# 2199-Ü10 (1) (Chef 03.12., 07:28: Gruppe bei der Parade mit Schritten drehen): steht der Angreifer mehr als PARTEI_WENDE_MIN
	# neben dem Blick, wendet sie bis zum Beginn der Abwehr mit Schritten (_drehe_vor); vorher drehte _face_sanft den Rumpf ohne
	# Schritte im Bild der Abwehr. Der Aufschlag bleibt, wann er ist (Zeit des Angreifers)
	var partei_wende := fighter.monster == null and _wende_da()
	if partei_wende and von != Vector3.INF and vor_ms > 100:
		var zu := von - global_position
		zu.y = 0.0
		var dz := absf(angle_difference(rotation.y if is_nan(blick_soll) else blick_soll, atan2(zu.x, zu.z)))
		if zu.length() > 0.01 and dz > deg_to_rad(PARTEI_WENDE_MIN):
			_drehe_vor(zu, minf(rad_to_deg(dz) / PARTEI_DREH_VOR_DPS, vor_ms / 1000.0))
	if vor_ms > 0:
		await get_tree().create_timer(vor_ms / 1000.0).timeout
	if down or not _ss() or (not weg.is_empty() and lunging()):
		return
	if not partei_wende:
		_face_sanft()
	_play(nm, 0.12)
	_abwehr_halt = [nm, k] if halte_ms > 0 else []
	if vor_ms < 0:     # zu spät angesagt: so weit vorgespult, dass der Schild beim Aufschlag steht
		anim.seek(minf(-vor_ms / 1000.0, k), true)
	_schnaufen(0.6)
	if halte_ms > 0:
		await get_tree().create_timer(k).timeout
		if String(anim.current_animation) != nm or down:
			return
		anim.pause()
		await get_tree().create_timer(halte_ms / 1000.0).timeout
		if String(anim.assigned_animation) != nm or anim.is_playing() or down or _biss_halt:
			return     # der Treffer (hurt) oder der Sturz hat schon übernommen; nach einem Biss hält er die Abwehr, bis der Beißer weg ist
		anim.play()
	var rest: float = anim.get_animation(nm).length - maxf(0.0, -vor_ms / 1000.0) - (k if halte_ms > 0 else 0.0)
	# 601.1 (Chef 16.11., 12:24, t291.8: „zucken tut der Held definitiv nicht“; zucken_6011: der Pfeil traf 0,27 s nach Beginn der
	# Abwehr, SS_GetHitLightFront (1,03 s) brach nach 0,33 s ab, weil das Ende der Abwehr in Ruhe schaltete): nur in Ruhe, wenn
	# noch die Abwehr läuft
	get_tree().create_timer(maxf(0.1, rest - 0.1)).timeout.connect(func() -> void: if String(anim.current_animation) == nm: _idle_wenn_frei())


## (10) Parade ohne Schild (Chef 11.12., 10:56 „abwehren kann er mit Schild oder Waffen“; 14.12., 07:23 „Abwehrbegriffe ja“: Abwehr mit
## der Waffe = Parade): die Bewegungen dazu, je nach Griff der Waffe aus den gekauften Sätzen (held_kampf.py P1_, P2_); leer, wenn
## er keine hat (Schildträger: abwehr(); Bogen ist keine Parierwaffe, Chef 15.12., 13:49)
func parade_liste(von: Vector3) -> Array:
	if _ss() or anim == null:
		return []
	if fighter.monster != null:     # (10) 2b
		return _parade_gegner_namen().filter(func(x: Variant) -> bool: return anim.has_animation(String(x)))
	var main: String = _waffe_id()
	if main == "" or Tragen.art_von(main) == "bogen" or main in Tragen.GANG_BOGEN:
		return []
	var zwei := Tragen.art_von(main) == "stab" or Tragen.gang_von(main, false) == "axt"
	var liste: Array
	if zwei:
		liste = ["P2_ParryFront", "P2_Blocked"]
		if von != Vector3.INF:
			var ang := parade_winkel(global_transform.basis.z, von - global_position)
			if ang > PARADE_SEITE:
				liste = ["P2_ParryLeft", "P2_Blocked"]
			elif ang < -PARADE_SEITE:
				liste = ["P2_ParryRight", "P2_Blocked"]
	else:
		liste = ["P1_Blocked"] if anim.has_animation("P1_Blocked") else ["P1_IdleBlock"]     # Chef 19.12.: die starre Haltung nur als Ersatz
	return liste.filter(func(x): return anim.has_animation(x))


## (10) 2b (Chef 15.12., 13:48; 17.12., 10:21 „für die Parade brauche ich natürlich die Waffen“; 10:29 Schamane mit Stab): die
## Paraden der bewaffneten Gegner je Art und Kit aus regeln/parade_gegner.json; P1_/P2_ kommen aus kampf-bewegungen.bin (Paraden
## des Helden, held_kampf.py) und werden auf das UAL-Gerüst des Gegners übertragen wie beim Kaufhelden (_kaufheld)
const PARADE_GEGNER := "res://regeln/parade_gegner.json"
static var parade_gegner_regel: Dictionary = {}
static var parade_bew: Dictionary = {}     # Name -> Animation (P1_/P2_ aus kampf-bewegungen.bin), einmal geladen

static func _parade_gegner_regel() -> Dictionary:
	if parade_gegner_regel.is_empty() and FileAccess.file_exists(PARADE_GEGNER):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(PARADE_GEGNER))
		if j is Dictionary:
			parade_gegner_regel = j
	return parade_gegner_regel


## Offenbach 17.12. ((10) C, Sokrates 17.12., 21:06): wer in den Regeln aus der Ferne zaubert (Schamane), zaubert im Bild
## (regeln/zauber_gegner.json): Zauberbewegung statt Hieb, ohne Vorstoß; der Zauber fliegt beim los_s der Bewegung
const ZAUBER_GEGNER := "res://regeln/zauber_gegner.json"
static var zauber_gegner_regel: Dictionary = {}
var zauber_nr := 0
var zauber_los_ms := -1     # wann der Zauber dieses Angriffs von der Stabspitze geht (ab strike), sonst -1

func zauber_gegner() -> Dictionary:
	if fighter == null or fighter.monster == null:
		return {}
	if zauber_gegner_regel.is_empty() and FileAccess.file_exists(ZAUBER_GEGNER):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(ZAUBER_GEGNER))
		if j is Dictionary:
			zauber_gegner_regel = j
	var z: Variant = zauber_gegner_regel.get(_gob_art(), {})
	return z if z is Dictionary else {}


## das Bild des Fernzaubers dieses Gegners (kampfort.gd _fx_of), "" ohne
func fern_zauber() -> String:
	var z := zauber_gegner()
	if z.is_empty() or anim == null:
		return ""
	if (z.get("bewegungen", []) as Array).filter(func(x: Variant) -> bool: return anim.has_animation(String(x))).is_empty():
		return ""
	return String(z.get("zauber", ""))


func _parade_gegner_namen() -> Array:
	var je: Dictionary = (_parade_gegner_regel().get("bewegungen", {}) as Dictionary).get(_gob_art(), {})
	return je.get(_gob_kit(), je.get("*", []))


func _paraden_laden() -> void:
	if anim == null:
		return
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	var namen := _parade_gegner_namen().filter(func(x: Variant) -> bool: return (String(x).begins_with("P") or String(x).begins_with("SS_")) and not anim.has_animation(String(x)))
	var schild_kits: Dictionary = _parade_gegner_regel().get("schild", {})
	fighter.gegner_schild = _gob_kit() in (schild_kits.get(_gob_art(), []) as Array)     # Chef 17.12., 11:38: mit Schild blockt er mit dem Schild
	if sk == null or namen.is_empty() or sk.find_bone("pelvis") < 0 or not FileAccess.file_exists(KAMPF_BEW):
		return
	if parade_bew.is_empty():
		var sc := Gebiet.lade_glb(KAMPF_BEW)
		var ap0 := _find(sc, "AnimationPlayer") as AnimationPlayer
		if ap0:
			for n in ap0.get_animation_list():
				if String(n).begins_with("P1_") or String(n).begins_with("P2_") or String(n).begins_with("SS_Block"):
					parade_bew[String(n)] = ap0.get_animation(n).duplicate(true)
		sc.free()
	var pfad := str(HeldFigur._pfad(model, sk))
	var lib := anim.get_animation_library("")
	for nm: String in namen:
		if not parade_bew.has(nm):
			continue
		var an := (parade_bew[nm] as Animation).duplicate(true) as Animation
		for t in range(an.get_track_count() - 1, -1, -1):
			var bn := String(an.track_get_path(t)).get_slice(":", 1)
			an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
			var ty := an.track_get_type(t)
			# nur Drehungen, ohne Wurzel und Becken: die liegen beim Gegner anders als beim Helden (Film 17.12.: mit ihnen kippte der
			# Goblin bei SS_BlockMedium1 vornüber zu Boden, ohne sie steht er und hält den Schild vor)
			if ty != Animation.TYPE_ROTATION_3D or sk.find_bone(bn) < 0 or bn in ["root", "pelvis"]:
				an.remove_track(t)
		an.loop_mode = Animation.LOOP_NONE
		lib.add_animation(nm, an)


## (10) höchster Punkt der Waffe beim Aufschlag des letzten Nahangriffs über dem Boden (m), aus der gemessenen Schlagform
## (werte.json form_je_art); INF ohne Messung, beim Helden und bei Fernangriffen
func schlag_hoehe() -> float:
	if fighter.monster == null or schlag_name == "":
		return INF
	var h := -INF
	for c: Array in ((Arena.form_figur(fighter).get("angriffe", {}) as Dictionary).get(schlag_name, {}) as Dictionary).get("spitze", []):
		h = maxf(h, maxf(float(c[2]), float(c[5])))
	return h if h > -INF else INF


## (10) die Parade spielen: die Waffe steht im Kontakt der Bewegung beim Aufschlag [lands_ms] (wie abwehr() mit dem Schild)
## [hoehe]: so hoch kommt der Schlag an (schlag_hoehe); gegen einen tiefen geht der Held mit der Klinge hinunter (Chef 20.12.)
func pariert(lands_ms: int, von := Vector3.INF, hoehe := INF) -> bool:
	var liste := parade_liste(von)
	if liste == ["P1_Blocked"] and anim.has_animation("P1_BlockedTief") and hoehe < float((_parade_gegner_regel().get("held_tief", {}) as Dictionary).get("unter_m", 0.0)):
		liste = ["P1_BlockedTief"]
	if liste.is_empty():
		return false
	var nm: String = liste[(abwehr_nr + hash(String(fighter.id))) % liste.size()]
	if nm == _abwehr_letzt and liste.size() > 1:
		abwehr_nr += 1
		nm = liste[(abwehr_nr + hash(String(fighter.id))) % liste.size()]
	_abwehr_letzt = nm
	abwehr_nr += 1
	var k: float = float((_parade_gegner_regel().get("kontakt", {}) as Dictionary).get(nm, kampf_info.get("kontakt", {}).get(nm, 0.25)))
	var vor_ms := lands_ms - int(k * 1000.0)
	if OS.get_environment("MESS") != "" or OS.get_environment("SCHAU_FEHL") != "":
		print("PARADE %s %s: Aufschlag in %d ms, Kontakt nach %d ms, Beginn in %d ms" % [fighter.id, nm, lands_ms, int(k * 1000.0), vor_ms])
	_parade_spielen(nm, vor_ms, k)
	return true


func _parade_spielen(nm: String, vor_ms: int, k: float) -> void:
	if vor_ms > 0:
		await get_tree().create_timer(vor_ms / 1000.0).timeout
	if down or liegt_lage != "" or (not weg.is_empty() and lunging()):
		return
	_face_sanft()
	_play(nm, 0.1)
	if vor_ms < 0:
		anim.seek(minf(-vor_ms / 1000.0, k), true)
	_schnaufen(0.6)
	var rest: float = anim.get_animation(nm).length - maxf(0.0, -vor_ms / 1000.0)
	get_tree().create_timer(maxf(0.1, rest - 0.1)).timeout.connect(func() -> void: if String(anim.current_animation) == nm: _idle_wenn_frei())


## (10) Waffen-Stopp: die Ebene entscheidet den Ausgang (Treffer, Schild, Parade), das Bild hält die Waffe dort an, wo sie das Objekt
## sichtbar berührt, steht kurz und läuft zurück. Ein Weg für alle Waffen und Ziele, Zahlen in regeln/waffen_stopp.json „kontakt“.
## Nur Bild: Vorstoß, Dauer und Aufschlag des Angriffs (tween, busy_ms) laufen weiter
const WAFFEN_STOPP := "res://regeln/waffen_stopp.json"
static var waffen_stopp_regel: Dictionary = {}
var _stopp := {}
var _kontakt_cb: Array[Callable] = []
var _blut_cb: Array[Callable] = []     # Auftrag 34: Blut an der Stelle und im Bild der Berührung (blut_rufen)
var _schwung_cb := Callable()          # Klang des Schwungs nach der Bewegung des Schlags (schwung_rufen)

static func _waffen_stopp_regel() -> Dictionary:
	if waffen_stopp_regel.is_empty() and FileAccess.file_exists(WAFFEN_STOPP):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(WAFFEN_STOPP))
		if j is Dictionary:
			waffen_stopp_regel = j
	return waffen_stopp_regel


## Zucken, Zahl und Ruck eines Nahtreffers kommen mit der Berührung statt zur Soll-Zeit (kontakt_rufen): für jeden Hieb mit einer
## Waffe im Bild, deren Halt gesucht wird (Chef 24.12. zu 332.5: „Timing Treffer mit Blut“; gemessen: Langschwert von oben gegen die
## Ratte, Zucken und Zahl 17 Bilder nach der Berührung). Ohne Waffe im Bild (Biss, Klaue, Faust) und im Sprung bleibt die Soll-Zeit
func wirkung_bei_kontakt() -> bool:
	return not letzter_sprung and not _ohne_waffe() and anim != null and not (_waffen_stopp_regel().get("kontakt", {}) as Dictionary).is_empty() \
			and not (_waffe_kapseln(true).is_empty() and _neben_kapseln().is_empty())


## Hiebe, die nicht mit der Waffe in der Hand treffen (waffen_stopp.json „ohne_waffe“: Kroggs Prankenhieb mit der freien Pranke, der
## Morgenstern bleibt in der Faust): für sie gibt es keine Berührung einer Waffe, Blut, Zucken und Zahl bleiben beim Soll-Aufschlag
func _ohne_waffe() -> bool:
	return schlag_name in (_waffen_stopp_regel().get("ohne_waffe", []) as Array)


## Hiebe, deren Klinge erst im späten Schwung trifft (waffen_stopp.json „spaeter_schwung“): sie warten mit dem Blut ohne Berührung
## Treffer-Zeit (Bello 24.12.): der Klang des Schwungs für Hiebe, bei denen die Waffe lange vor dem Soll-Aufschlag trifft
## (waffen_stopp.json „schwung_klang_s“: Zeit in der Bewegung des Schlags). [fn] wird gerufen, wenn der Schlag diese Zeit erreicht,
## mit true für Hiebe mit zwei Schwüngen („schwung_klang_dazu“: der Schwung vor der Soll-Zeit klingt danach trotzdem);
## steht der Schlag nicht in den Daten, bleibt es beim Klang vor der Soll-Zeit (klang.gd kampf)
func schwung_rufen(fn: Callable) -> void:
	if (_waffen_stopp_regel().get("schwung_klang_s", {}) as Dictionary).has(schlag_name):
		_schwung_cb = fn


func _schwung_bild() -> void:
	if anim == null or not lunging():
		_schwung_cb = Callable()
	elif String(anim.current_animation) == schlag_name \
			and anim.current_animation_position >= float(_waffen_stopp_regel()["schwung_klang_s"].get(schlag_name, 0.0)):
		var fn := _schwung_cb
		_schwung_cb = Callable()
		fn.call(schlag_name in (_waffen_stopp_regel().get("schwung_klang_dazu", []) as Array))


func _spaeter_schwung() -> bool:
	return schlag_name in (_waffen_stopp_regel().get("spaeter_schwung", []) as Array)


## [fn] wird in dem Bild gerufen, in dem das Blut dieses Treffers spritzt (_blut_feuern): bei der ersten Berührung einer Waffe mit
## dem Körper, auch vor dem Soll-Aufschlag; steht die Waffe am Halt, ohne dass das Bild eine Berührung zeigt, zum Soll-Aufschlag;
## sonst mit dem Blut ohne Berührung (_blut_vorbei), spätestens am Ende des Schlags. Ohne Waffenhalt oder nach der Berührung sofort
func kontakt_rufen(fn: Callable) -> void:
	if _stopp.is_empty() or not (_stopp["blut"] as Dictionary).is_empty():
		fn.call()
	else:
		_kontakt_cb.append(fn)


## dieser Treffer hat Rufer, die auf die Berührung warten: das Blut (blut_rufen) oder Zucken, Zahl und Ruck (kontakt_rufen)
func _beruehrung_gefragt() -> bool:
	return not _blut_cb.is_empty() or not _kontakt_cb.is_empty()


## Auftrag 34 (Chef 24.12. zu Testbuild 332.1: „Der hat mich dann irgendwie getroffen, aber das Blut kam erst später. … grundsätzlich,
## glaube ich, sollte das Blut halt da kommen, wo man getroffen wird.“): [fn] (Stelle in der Welt) wird gerufen, sobald eine Waffe
## dieses Treffers den Körper des Ziels berührt, auch vor dem Soll-Aufschlag: dort, wo der Waffenhalt die Hauptwaffe anhält, und
## schon vorher, wo Hauptwaffe oder Nebenhand ihn im Schwung erreichen (erster Schwung eines Doppelhiebs; der Schlag läuft weiter);
## je Waffe einmal im Schwung und einmal am Waffenhalt. Findet sich keine Berührung, einmal an der Stelle des Körpers, der die Klinge um den Aufschlag am nächsten
## kam, sobald sie sich wieder entfernt oder die Frist abläuft; ist sie zu weit weg, Vector3.INF (der Aufrufer nimmt die Brust). Zahlen: regeln/waffen_stopp.json „blut“. false: kein Treffer mit Waffe im Bild, der Aufrufer zeigt das Blut wie bisher
func blut_rufen(fn: Callable, ziel: Variant) -> bool:
	if _stopp.is_empty() or String(_stopp["anlass"]) != "treffer" or not is_same(_stopp["ziel"], ziel) or _ohne_waffe() \
			or (_waffen_stopp_regel().get("blut", {}) as Dictionary).is_empty() or (_waffe_kapseln(true).is_empty() and _neben_kapseln().is_empty()):
		return false
	_blut_cb.append(fn)
	return true


func _blut_feuern(gruppe: String, stelle: Vector3) -> void:
	if not _beruehrung_gefragt() or _stopp.is_empty() or (_stopp["blut"] as Dictionary).has(gruppe):
		return
	_stopp["blut"][gruppe] = true
	if OS.get_environment("MESS") != "":
		print("BLUT %s %s %s, %.3f s zum Aufschlag, Stelle %s" % [fighter.id, schlag_name, gruppe, float(_stopp["uhr"]), stelle])
	for cb: Callable in _blut_cb.duplicate():
		if cb.is_valid():
			cb.call(stelle)
	_kontakt_feuern()     # Zucken, Zahl und Ruck im selben Bild wie das Blut


## ohne Berührung: einmal an der Stelle des Körpers, der die Klinge um den Aufschlag am nächsten kam (_blut_bild), sonst INF
func _blut_ohne_kontakt() -> void:
	if not _beruehrung_gefragt() or _stopp.is_empty() or not (_stopp["blut"] as Dictionary).is_empty():
		return
	var weit: float = float((_waffen_stopp_regel().get("blut", {}) as Dictionary).get("an_klinge_bis_m", 0.0))
	_blut_feuern("ohne", _stopp["blut_eng_stelle"] if float(_stopp["blut_eng"]) <= weit else Vector3.INF)


## je Bild eines Treffers mit Blut, solange die Bewegung des Schlags läuft: berührt eine Klinge den Körper im Schwung, bevor der
## Waffenhalt sie anhält (erster Schwung eines Doppelhiebs, Nebenhand), spritzt es dort; der Schlag läuft weiter. Dazu das Blut
## ohne Berührung (_blut_ohne_kontakt), wenn die Klinge knapp vorbeigeht oder fern bleibt
func _blut_bild(dt: float) -> void:
	if not _beruehrung_gefragt():
		return
	var b: Dictionary = _waffen_stopp_regel().get("blut", {})
	var r: Dictionary = _stopp["regel"]
	var im_schlag: bool = String(anim.current_animation) == schlag_name and dt > 0.0
	var jetzt := {"haupt": _waffe_kapseln(true) if im_schlag else [], "neben": _neben_kapseln() if im_schlag else []}
	var alt: Dictionary = _stopp["blut_alt"]
	var gang: Vector3 = global_position - (_stopp["blut_ort"] as Vector3)
	_stopp["blut_alt"] = jetzt
	_stopp["blut_ort"] = global_position
	var leib: Array = []
	for gruppe: String in jetzt:
		var w: Array = jetzt[gruppe]
		var w_alt: Array = alt.get(gruppe, [])
		if w.is_empty() or w_alt.size() != w.size():
			continue
		# nur im Schwung: ruht die Klinge nah am Gegner oder trägt ihn nur der Vorstoß heran, ist das kein Treffer
		var weg := 0.0
		for i in w.size():
			weg = maxf(weg, maxf(((w[i][0] as Vector3) - (w_alt[i][0] as Vector3) - gang).length(), ((w[i][1] as Vector3) - (w_alt[i][1] as Vector3) - gang).length()))
		if leib.is_empty():
			leib = _stopp["ziel"].koerper()
		# gemessen wird die Stellung im Bild, nicht der Weg dazwischen: eine Klinge dreht sich im Schwung bis 2 m je Bild, die gerade
		# Verbindung zweier Stellungen ginge durch Körper, die sie nie berührt (gemessen 24.12.: Goblin mit Helm, Hieb)
		# das Tempo dieses oder des Bilds davor: viele Schwünge bewegen die Klinge nur jedes zweite Bild
		var tempo_w: float = maxf(weg, float(_stopp["blut_weg"].get(gruppe, 0.0))) / dt
		_stopp["blut_weg"][gruppe] = weg
		var m: Array = _stopp_stelle(w, leib)
		if float(m[0]) > float(b["beruehrt_m"]):
			_stopp["blut_frei"][gruppe] = true
		# je Waffe einmal im Schwung; die Hauptwaffe noch einmal, wo der Waffenhalt sie anhält (steht sie seitdem am Körper, ist es
		# dieselbe Berührung)
		elif tempo_w >= float(b["tempo_m_s"]) and bool(_stopp["blut_frei"].get(gruppe, true)):
			_stopp["blut_frei"][gruppe] = false
			_blut_feuern(gruppe + "_schwung", m[1])
	# ohne Berührung: die engste Stelle der Hauptwaffe um den Aufschlag merken (ab kontakt.ab_s, das Ausholen zählt nicht)
	if float(_stopp["uhr"]) < float(r["ab_s"]) or (jetzt["haupt"] as Array).is_empty():
		_stopp["blut_naeher"] = false
		return
	if leib.is_empty():
		leib = _stopp["ziel"].koerper()
	var e: Array = _stopp_stelle(jetzt["haupt"], leib)
	_stopp["blut_naeher"] = float(e[0]) < float(_stopp["blut_fern"])     # die Klinge kommt noch näher: der Aufschlag steht noch aus (Krogg: bis 0,24 s nach dem Soll-Aufschlag)
	_stopp["blut_fern"] = e[0]
	if float(e[0]) < float(_stopp["blut_eng"]):
		_stopp["blut_eng"] = e[0]
		_stopp["blut_eng_stelle"] = e[1]


## nach der Suche eines Bilds, wenn der Waffenhalt die Klinge nicht angehalten hat: entfernt sie sich nach dem Soll-Aufschlag wieder,
## ohne zu berühren, oder läuft die Frist ab, spritzt es an der engsten Stelle (_blut_ohne_kontakt)
func _blut_vorbei() -> void:
	if not _beruehrung_gefragt() or _stopp.is_empty() or _stopp["phase"] != "suche" or float(_stopp["uhr"]) < 0.0:
		return
	var b: Dictionary = _waffen_stopp_regel().get("blut", {})
	var fern: float = _stopp["blut_fern"]
	var knapp_vorbei: bool = fern != INF and float(_stopp["blut_eng"]) <= float(b["an_klinge_bis_m"]) and fern > float(_stopp["blut_eng"]) + float(b["vorbei_m"])
	# ein später Schwung wartet auch, wenn die Klinge erst knapp vorbeigeht (gemessen 24.12., Dolch SS_SwordAttack1 gegen den Goblin:
	# erster Schwung 0,06 s nach dem Soll-Aufschlag knapp vorbei, Berührung 0,5 s später)
	if _spaeter_schwung() or not (knapp_vorbei or not bool(_stopp["blut_naeher"])):
		return
	# kommt die Berührung nach der Bewegung des Schlags erst noch, wartet es darauf (gemessen 24.12., Krogg schlägt nach einer
	# Parade: Soll-Aufschlag 7 Bilder vor der Berührung, die Keule hob sich da noch); bleibt sie dann aus, spritzt es ohne sie.
	# Die Vorausmessung läuft ab dem Soll-Aufschlag über mehrere Bilder (_voraus_messen), bis dahin fällt keine Entscheidung
	var fertig := _voraus_messen(b)
	if not (knapp_vorbei or float(_stopp["uhr"]) >= float(b["wartet_s"])):
		return
	if float(_stopp["kommt_t"]) >= 0.0:
		if anim.current_animation_position <= float(_stopp["kommt_t"]) + float(b["voraus_schritt_s"]):
			return
	elif not fertig:
		return
	_blut_ohne_kontakt()


## Misst voraus, ob die Hauptwaffe den Körper des Ziels noch berührt (näher als blut.beruehrt_m), wenn der Schlag weiterläuft und
## Ziel und Vorstoß bleiben, wo sie sind: der Schlag wird in Schritten von blut.voraus_schritt_s voraus gestellt und gemessen (wie
## _stopp_suche), danach steht alles wie vorher. Je Bild höchstens blut.voraus_schritte_je_bild Schritte (Rechenzeit, gemessen
## 24.12.: 0,1 bis 0,35 ms je Schritt am Rechner), bis blut.voraus_s nach dem ersten Aufruf. _stopp["kommt_t"]: Zeit in der Bewegung,
## zu der sie berührt, sonst -1. Gibt true, wenn die Messung fertig ist
func _voraus_messen(b: Dictionary) -> bool:
	if not _stopp.has("kommt_t"):
		_stopp["kommt_t"] = -1.0
		_stopp["voraus_t"] = anim.current_animation_position
		_stopp["voraus_bis"] = anim.current_animation_position + float(b["voraus_s"])
	if float(_stopp["kommt_t"]) >= 0.0:
		return true
	var schritt_s: float = b["voraus_schritt_s"]
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null or schritt_s <= 0.0 or String(anim.current_animation) != schlag_name:
		return true
	var bis: float = minf(float(_stopp["voraus_bis"]), anim.get_animation(schlag_name).length)
	var t0: float = anim.current_animation_position
	var t: float = maxf(float(_stopp["voraus_t"]), t0) + schritt_s
	if t > bis:
		return true
	var leib: Array = _stopp["ziel"].koerper()
	var s_alt := _schichten_sichern(sk)
	_in_schichten += 1
	for i in int(b["voraus_schritte_je_bild"]):
		if t > bis:
			break
		anim.seek(t, true, true)
		_schichten_rufe_neu += 1
		_schichten_anwenden(sk)
		if float(_stopp_stelle(_waffe_kapseln(true), leib)[0]) <= float(b["beruehrt_m"]):
			_stopp["kommt_t"] = t
			break
		t += schritt_s
	_stopp["voraus_t"] = t - schritt_s
	anim.seek(t0, true, true)
	_schichten_zurueck(sk, s_alt)
	_in_schichten -= 1
	return float(_stopp["kommt_t"]) >= 0.0 or t > bis


## Waffe der Nebenhand eines Gegners (Netz „Nebenhand“, Goblin mit Helm) als Strecken [a, b, r] ab der wirksamen Klinge; sie hält den
## Schlag nicht an (_waffe_kapseln kennt sie darum nicht), zählt aber für das Blut
func _neben_kapseln() -> Array:
	if fighter.monster == null or model == null:
		return []
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return []
	return _mit_schichten(func() -> Array:
		var out: Array = []
		for at: Variant in find_children("*", "BoneAttachment3D", true, false):
			for mm: Variant in at.find_children("Nebenhand*", "MeshInstance3D", true, false):
				if mm.visible:
					var rel: Transform3D = at.global_transform.affine_inverse() * mm.global_transform
					var tr: Transform3D = sk.global_transform * sk.get_bone_global_pose(at.bone_idx) * rel
					var sc := absf(tr.basis.get_scale().x)
					for s_k: Array in _mesh_strecken(mm, _klinge_ab("nebenhand")):
						out.append([tr * (s_k[0] as Vector3), tr * (s_k[1] as Vector3), float(s_k[2]) * sc])
		return out
	, "waffe_neben")


## [kleinster Abstand (m) der Waffe zum Körper [leib], Stelle an der Oberfläche des Körpers, der sie am nächsten ist; steckt die
## Klinge schon im Körper, die Stelle an der Klinge]
static func _stopp_stelle(waffe: Array, leib: Array) -> Array:
	var nah := INF
	var stelle := Vector3.INF
	for w: Array in waffe:
		for k: Array in leib:
			var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(w[0], w[1], k[0], k[1])
			var d := pq[0].distance_to(pq[1]) - float(w[2]) - float(k[2])
			if d < nah:
				nah = d
				var weg: Vector3 = pq[0] - pq[1]
				stelle = pq[0] if d < 0.0 else pq[1] + (weg.normalized() * float(k[2]) if weg.length() > 0.0 else Vector3.ZERO)
	return [nah, stelle]


func _kontakt_feuern() -> void:
	if _kontakt_cb.is_empty():
		return
	var cbs: Array[Callable] = _kontakt_cb.duplicate()
	_kontakt_cb.clear()
	for cb: Callable in cbs:
		if cb.is_valid():
			cb.call()


## dieser Angriff kommt in [lands_ms] bei [ziel] an und endet als [anlass] („treffer“, „ruestung“, „schild“, „parade“, „ausweichen“);
## beim Ausweichen hält die Waffe nur, wenn sie ihn wirklich berührt, nicht wenn sie knapp vorbeigeht
func waffe_stoppt(anlass: String, ziel: Variant, lands_ms: int) -> void:
	_stopp_ende()
	var r: Dictionary = _waffen_stopp_regel().get("kontakt", {})
	if r.is_empty() or anim == null or _ohne_waffe():
		return
	_stopp = {"regel": r, "ziel": ziel, "anlass": anlass, "phase": "suche", "uhr": -lands_ms / 1000.0, "rest": 0.0, "alt": [], "ort": position,
			"nah": INF, "nah_t": 0.0, "ziel_halt": "", "blut": {}, "blut_alt": {}, "blut_frei": {}, "blut_weg": {}, "blut_ort": global_position, "blut_eng": INF, "blut_eng_stelle": Vector3.INF, "blut_fern": INF, "blut_naeher": false}
	if anlass == "schild":
		ziel.schild_fuehren(self, lands_ms)


## speer_stich-Regelblock aus waffen_stopp.json (leer falls nicht definiert)
static func _speer_stich_cfg() -> Dictionary:
	return _waffen_stopp_regel().get("speer_stich", {}) as Dictionary


func _ist_speer_treffer() -> bool:
	return _ist_speer() and not _stopp.is_empty() and String(_stopp.get("anlass", "")) in ["treffer", "ruestung"] and not _speer_stich_cfg().is_empty()


static func _ist_tier_ziel(z: Variant) -> bool:
	if z == null or not is_instance_valid(z) or not ("fighter" in z):
		return false
	var fi: Variant = z.fighter
	if fi == null or fi.monster == null:
		return false
	return not (Mars.koerper_of(fi.monster) in ZWEI)


## Rumpf-/Brustkapseln des Ziels für Speer-Zielpunkt und Eindringtiefe.
## Nutzt die am echten sichtbaren Netz gemessenen engen Knochenkugeln (keine aufgeblähten tier_r_faktor-Kapseln mehr!);
## fällt ohne Mesh-Daten auf koerper() zurück.
static func _speer_rumpf_kapseln_von(z: Variant, nur_brust: bool = false) -> Array:
	if z == null or not is_instance_valid(z) or not z.has_method("koerper"):
		return []
	var cfg: Dictionary = _speer_stich_cfg()
	var mesh_caps: Array = _speer_mesh_kapseln(z, cfg, nur_brust)
	if not mesh_caps.is_empty():
		return mesh_caps
	var leib: Array = z.koerper()
	if leib.is_empty():
		return []
	if _ist_tier_ziel(z):
		var aus: Array = cfg.get("tier_aus_teile", []) as Array
		var gef: Array = []
		for c: Array in leib:
			var nm: String = String(c[3]).to_lower() if c.size() > 3 else ""
			var weg: bool = false
			for a_v: Variant in aus:
				if nm.contains(String(a_v)):
					weg = true
					break
			if not weg:
				gef.append(c)
		if gef.is_empty():
			gef = leib
		if not nur_brust:
			return gef
		var tkeys: Array = cfg.get("tier_ziel_teile", []) as Array
		var z_out: Array = []
		for c: Array in gef:
			var nm2: String = String(c[3]).to_lower() if c.size() > 3 else ""
			for w2: Variant in tkeys:
				if nm2.contains(String(w2)):
					z_out.append(c)
					break
		return z_out if not z_out.is_empty() else gef
	var listen: Array = [cfg.get("brust_ziel_teile", []), cfg.get("rumpf_teile", [])] if nur_brust else [cfg.get("rumpf_teile", [])]
	for keys_v: Variant in listen:
		var keys: Array = keys_v as Array
		if keys.is_empty():
			continue
		var out: Array = []
		for c: Array in leib:
			var nm: String = String(c[3]).to_lower() if c.size() > 3 else ""
			for w: Variant in keys:
				if nm.contains(String(w)):
					out.append(c)
					break
		if not out.is_empty():
			return out
	return leib


## Erster Eintritt der Stahlklinge (bp -> tp) in die Körperkapseln:
## [pen_len_m (-1 ohne Kontakt), hit_r, hit_name, tip_luecke_m].
static func _speer_klinge_eintritt(bp: Vector3, tp: Vector3, caps: Array, schritte: int) -> Array:
	var tip_l: float = _speer_punkt_luecke(tp, caps)
	var blen: float = bp.distance_to(tp)
	if blen < 0.001 or caps.is_empty():
		return [-1.0, 0.0, "", tip_l]
	var n: int = maxi(4, schritte)
	var u_hit: float = -1.0
	var hit_r: float = 0.0
	var hit_nm: String = ""
	for i: int in n + 1:
		var u: float = float(i) / float(n)
		var p: Vector3 = bp.lerp(tp, u)
		for c: Array in caps:
			var q: Vector3 = Geometry3D.get_closest_point_to_segment(p, c[0], c[1])
			var r_c: float = float(c[2])
			if p.distance_to(q) <= r_c:
				u_hit = u
				hit_r = r_c
				hit_nm = String(c[3]) if c.size() > 3 else ""
				break
		if u_hit >= 0.0:
			break
	if u_hit < 0.0:
		return [-1.0, 0.0, "", tip_l]
	var lo: float = maxf(0.0, u_hit - 1.0 / float(n))
	var hi: float = u_hit
	for _b: int in 4:
		var mid: float = 0.5 * (lo + hi)
		var pm: Vector3 = bp.lerp(tp, mid)
		var drinnen: bool = false
		for c: Array in caps:
			var qm: Vector3 = Geometry3D.get_closest_point_to_segment(pm, c[0], c[1])
			if pm.distance_to(qm) <= float(c[2]):
				drinnen = true
				break
		if drinnen:
			hi = mid
		else:
			lo = mid
	return [(1.0 - hi) * blen, hit_r, hit_nm, tip_l]


static func _speer_tier_soll_tiefe(soll_m: float, hit_r: float, min_m: float) -> float:
	if hit_r <= 0.0:
		return soll_m
	return minf(soll_m, maxf(min_m, hit_r * 1.5))


static func _speer_punkt_luecke(p: Vector3, caps: Array) -> float:
	var best: float = INF
	for c: Array in caps:
		var q: Vector3 = Geometry3D.get_closest_point_to_segment(p, c[0], c[1])
		best = minf(best, p.distance_to(q) - float(c[2]))
	return best


## Aktueller Speer in Weltkoordinaten als [griff, klingenansatz, spitze] (nutzt echtes klinge_ab aus waffen_stopp.json)
func _speer_punkte_live() -> Array:
	var ks: Array = klingen_kapseln()
	if ks.is_empty():
		return []
	var g: Vector3 = ks[0][0] as Vector3
	var s: Vector3 = ks[0][1] as Vector3
	var ab: float = _klinge_ab(_waffe_id())
	return [g, g.lerp(s, ab), s]


func _speer_ausgleich_setzen(off_neu: Vector3) -> void:
	if _vor_aktiv:
		if _vor_halt_lock:
			return
		_speer_akt_off = off_neu
		var neu_pos: Vector3 = _vor_basis.lerp(_vor_ziel, _vor_u) + _speer_akt_off
		var d_pos: Vector3 = neu_pos - position
		if d_pos.length_squared() > 1e-10:
			position = neu_pos
			force_update_transform()
			if _stopp.has("ort"):
				_stopp["ort"] = (_stopp["ort"] as Vector3) + d_pos
		_stopp["speer_off"] = off_neu
		return
	var off_alt: Vector3 = _stopp.get("speer_off", Vector3.ZERO) as Vector3
	var delta: Vector3 = off_neu - off_alt
	if delta.length_squared() > 1e-10:
		position += delta
		force_update_transform()
		if _stopp.has("ort"):
			_stopp["ort"] = (_stopp["ort"] as Vector3) + delta
		_stopp["speer_off"] = off_neu


## Static Cache für unveränderliche Mesh-Aufschlüsselungen je (mesh_rid, skin_rid) — 0 ms ab dem zweiten Gegner derselben Art!
static var _speer_mesh_static_cache := {}


static func _speer_mesh_aus(nm: String, aus_keys: Array) -> bool:
	var nl: String = nm.to_lower()
	if nl.begins_with("@meshinstance3d@"):
		return true
	for k: Variant in aus_keys:
		if nl.contains(String(k)):
			return true
	return false


## Baut oder lädt die knochenweisen sichtbaren Dreieckscluster eines MeshInstance3D (exaktes Godot-Skinning).
static func _speer_mesh_eintrag(mi: MeshInstance3D, sk: Skeleton3D) -> Dictionary:
	var m: Mesh = mi.mesh
	if m == null:
		return {}
	var skin: Skin = mi.skin
	var key := "%s|%s" % [str(m.get_rid()), str(skin.get_rid()) if skin != null else "noskin"]
	if _speer_mesh_static_cache.has(key):
		return _speer_mesh_static_cache[key] as Dictionary
	var use_skin: bool = skin != null and skin.get_bind_count() > 0
	var bc: int = skin.get_bind_count() if use_skin else 0
	var bind_bone_names: PackedStringArray = PackedStringArray()
	var inv_binds: Array[Transform3D] = []
	if use_skin:
		bind_bone_names.resize(bc)
		inv_binds.resize(bc)
		for i: int in bc:
			var bi_s: int = skin.get_bind_bone(i)
			bind_bone_names[i] = sk.get_bone_name(bi_s) if (bi_s >= 0 and bi_s < sk.get_bone_count()) else String(skin.get_bind_name(i))
			inv_binds[i] = skin.get_bind_pose(i)
	var surf_data: Array = []
	var tot_tris: int = 0
	for si: int in m.get_surface_count():
		var arr: Array = m.surface_get_arrays(si)
		if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
			continue
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		if vs.is_empty():
			continue
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if idx.is_empty():
			idx.resize(vs.size())
			for i: int in vs.size():
				idx[i] = i
		var bs: PackedInt32Array = arr[Mesh.ARRAY_BONES] if arr[Mesh.ARRAY_BONES] != null else PackedInt32Array()
		var ws: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS] if arr[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
		var bpb: int = (bs.size() / vs.size()) if (not bs.is_empty() and vs.size() > 0) else 0
		var tri_n: int = idx.size() / 3
		tot_tris += tri_n
		# Vorab bind->skeleton-Index auflösen (kein find_bone() in der Vertex-Schleife!)
		var v_dom := PackedInt32Array()
		v_dom.resize(vs.size())
		var bind_sk_idx := PackedInt32Array()
		var rest_mats: Array[Transform3D] = []
		if bpb > 0 and use_skin:
			bind_sk_idx.resize(bc)
			rest_mats.resize(bc)
			for i: int in bc:
				var bi_r: int = sk.find_bone(bind_bone_names[i])
				bind_sk_idx[i] = bi_r
				rest_mats[i] = (sk.get_bone_global_rest(bi_r) * inv_binds[i]) if bi_r >= 0 else Transform3D.IDENTITY
		var nb_sk: int = sk.get_bone_count()
		var bone_inv_rest: Array[Transform3D] = []
		bone_inv_rest.resize(nb_sk)
		var bone_names_sk: PackedStringArray = PackedStringArray()
		bone_names_sk.resize(nb_sk)
		for bi_ir: int in nb_sk:
			bone_inv_rest[bi_ir] = sk.get_bone_global_rest(bi_ir).affine_inverse()
			bone_names_sk[bi_ir] = sk.get_bone_name(bi_ir)
		var bone_tris_raw := {}
		var bone_vs_raw := {}
		var bone_name_map := {}
		for vi: int in vs.size():
			var dom := -1
			var best_w := -1.0
			if bpb > 0:
				var base := vi * bpb
				for k: int in bpb:
					var w: float = ws[base + k]
					if w > best_w:
						best_w = w
						var bi_raw: int = bs[base + k]
						dom = bind_sk_idx[bi_raw] if (use_skin and bi_raw >= 0 and bi_raw < bc) else bi_raw
			v_dom[vi] = dom
			if dom >= 0 and dom < nb_sk:
				if not bone_name_map.has(dom):
					bone_name_map[dom] = bone_names_sk[dom]
					bone_vs_raw[dom] = []
				var rest_p: Vector3 = vs[vi]
				if bpb > 0 and use_skin:
					var p_acc := Vector3.ZERO
					var wsum := 0.0
					var base2 := vi * bpb
					for k2: int in bpb:
						var w2: float = ws[base2 + k2]
						if w2 <= 0.0001:
							continue
						var b2: int = bs[base2 + k2]
						if b2 >= 0 and b2 < bc:
							p_acc += (rest_mats[b2] * vs[vi]) * w2
							wsum += w2
					if wsum > 0.001:
						rest_p = p_acc / wsum
				(bone_vs_raw[dom] as Array).append(bone_inv_rest[dom] * rest_p)
		for ti: int in tri_n:
			var i0: int = idx[ti * 3]
			var i1: int = idx[ti * 3 + 1]
			var i2: int = idx[ti * 3 + 2]
			var d0: int = v_dom[i0]
			var d1: int = v_dom[i1]
			var d2: int = v_dom[i2]
			var tb: int = d0 if d0 >= 0 else (d1 if d1 >= 0 else d2)
			if tb < 0:
				continue
			var arr_t: Array
			if not bone_tris_raw.has(tb):
				arr_t = []
				bone_tris_raw[tb] = arr_t
			else:
				arr_t = bone_tris_raw[tb] as Array
			arr_t.append(i0); arr_t.append(i1); arr_t.append(i2)
			if d1 >= 0 and d1 != tb:
				var arr1: Array
				if not bone_tris_raw.has(d1):
					arr1 = []
					bone_tris_raw[d1] = arr1
				else:
					arr1 = bone_tris_raw[d1] as Array
				arr1.append(i0); arr1.append(i1); arr1.append(i2)
			if d2 >= 0 and d2 != tb and d2 != d1:
				var arr2: Array
				if not bone_tris_raw.has(d2):
					arr2 = []
					bone_tris_raw[d2] = arr2
				else:
					arr2 = bone_tris_raw[d2] as Array
				arr2.append(i0); arr2.append(i1); arr2.append(i2)
		var bone_data := {}
		for bi_k: Variant in bone_tris_raw.keys():
			var bi_i: int = int(bi_k)
			var pts_b: Array = bone_vs_raw.get(bi_i, []) as Array
			var tris_arr: Array = bone_tris_raw[bi_i] as Array
			if pts_b.is_empty() or tris_arr.is_empty():
				continue
			var tris_b := PackedInt32Array(tris_arr)
			var ctr := Vector3.ZERO
			for pv: Variant in pts_b:
				ctr += pv as Vector3
			ctr /= float(pts_b.size())
			var dists: Array[float] = []
			var max_r := 0.0
			for pv2: Variant in pts_b:
				var dd: float = ctr.distance_to(pv2 as Vector3)
				dists.append(dd)
				if dd > max_r:
					max_r = dd
			dists.sort()
			var p50_r: float = dists[dists.size() / 2]
			var v_seen := {}
			var v_ids := PackedInt32Array()
			for idx_v: int in tris_b:
				if not v_seen.has(idx_v):
					v_seen[idx_v] = true
					v_ids.append(idx_v)
			bone_data[bi_i] = {
				"nm": String(bone_name_map.get(bi_i, "")),
				"tris": tris_b,
				"v_ids": v_ids,
				"rest_c": ctr,
				"rest_r": max_r,
				"p50_r": p50_r,
			}
		surf_data.append({
			"vs": vs, "bs": bs, "ws": ws, "bpb": bpb,
			"use_skin": use_skin, "bind_bone_names": bind_bone_names, "inv_binds": inv_binds,
			"bone_data": bone_data,
		})
	var entry := {"tot_tris": tot_tris, "surfs": surf_data}
	_speer_mesh_static_cache[key] = entry
	return entry


## Listet die soliden sichtbaren Körper-Meshes einer Figur (ohne Schatten-Quads, Fellkarten, Augen, Zähne, angehängte Waffen).
static func _speer_mesh_listen(z: Variant, cfg: Dictionary) -> Array:
	if z == null or not is_instance_valid(z) or not ("model" in z) or z.model == null:
		return []
	var sk := (z as Node).find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null:
		return []
	var aus_keys: Array = cfg.get("mesh_aus_teile", []) as Array
	var out: Array = []
	for n in (z as Node).find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.visible:
			continue
		if mi.get_parent() is BoneAttachment3D:
			continue
		if _speer_mesh_aus(mi.name, aus_keys):
			continue
		var ent: Dictionary = _speer_mesh_eintrag(mi, sk)
		if ent.is_empty() or int(ent.get("tot_tris", 0)) <= 4:
			continue
		out.append({"mi": mi, "sk": sk, "ent": ent})
	return out


## Lädt die sichtbaren Körper-Dreieckscluster eines Gegners einmalig in den statischen Cache (z. B. beim Kampfaufbau unter Kampfblende, nur wenn Held Speer trägt).
static func speer_mesh_vorladen(z: Variant) -> void:
	var cfg: Dictionary = _speer_stich_cfg()
	if cfg.is_empty():
		return
	_speer_mesh_listen(z, cfg)


## Enge, direkt aus dem echten sichtbaren Netz gewonnene Knochenkugeln [c, c, rest_r, name, p50_r] (rest_r umschließt 100 % der sichtbaren Vertices -> kein Falsch-Verwerfen im Vorfilter!).
static func _speer_mesh_kapseln(z: Variant, cfg: Dictionary, nur_brust: bool = false, mesh_ctx_in: Dictionary = {}) -> Array:
	var ctx: Dictionary = mesh_ctx_in if not mesh_ctx_in.is_empty() else _speer_mesh_ctx_erstellen(z, cfg)
	if ctx.is_empty():
		return []
	var is_tier: bool = _ist_tier_ziel(z)
	var aus_b: Array = cfg.get("tier_aus_teile", []) as Array if is_tier else []
	var agg := {}
	for cl: Dictionary in (ctx["clusters"] as Array):
		var bi: int = int(cl["bi"])
		var bnm: String = String(cl["nm"])
		var bnl: String = bnm.to_lower()
		var skip_b := false
		for av: Variant in aus_b:
			if bnl.contains(String(av)):
				skip_b = true
				break
		if skip_b:
			continue
		var mr: float = float(cl["wr"])
		var wc: Vector3 = cl["wc"] as Vector3
		var pr: float = float((cl["info"] as Dictionary)["p50_r"])
		if not agg.has(bi) or mr > float((agg[bi] as Array)[2]):
			agg[bi] = [wc, wc, mr, bnm, pr]
	var all_c: Array = agg.values()
	if all_c.is_empty():
		return []
	if not nur_brust:
		return all_c
	var listen: Array = [cfg.get("tier_ziel_teile", [])] if is_tier else [cfg.get("brust_ziel_teile", []), cfg.get("rumpf_teile", [])]
	for keys_v: Variant in listen:
		var keys: Array = keys_v as Array
		if keys.is_empty():
			continue
		var out: Array = []
		for c: Array in all_c:
			var nm: String = String(c[3]).to_lower()
			for w: Variant in keys:
				if nm.contains(String(w)):
					out.append(c)
					break
		if not out.is_empty():
			return out
	return all_c


## Aktualisiert Live-Knochenposen & Bounding-Spheres eines gecachten mesh_ctx (0 find_children, < 0.05 ms!).
static func _speer_mesh_ctx_refresh(ctx: Dictionary) -> Dictionary:
	if ctx.is_empty():
		return ctx
	var sk: Skeleton3D = ctx["sk"] as Skeleton3D
	if sk == null or not is_instance_valid(sk):
		return {}
	var sk_xf: Transform3D = sk.global_transform
	var sk_sc: float = absf(sk_xf.basis.get_scale().x)
	var nb: int = sk.get_bone_count()
	var bone_poses: Array = ctx["bone_poses"] as Array
	if bone_poses.size() != nb:
		bone_poses.resize(nb)
	for bi: int in nb:
		bone_poses[bi] = sk.get_bone_global_pose(bi)
	var cluster_pad: float = float(ctx.get("cluster_pad_m", 0.02))
	for cl: Dictionary in (ctx["clusters"] as Array):
		var bi_c: int = int(cl["bi"])
		if bi_c >= 0 and bi_c < nb:
			var info: Dictionary = cl["info"] as Dictionary
			cl["wc"] = sk_xf * ((bone_poses[bi_c] as Transform3D) * (info["rest_c"] as Vector3))
			cl["wr"] = float(info["rest_r"]) * sk_sc + cluster_pad
		cl["tris_w"] = null
	ctx["sk_xf"] = sk_xf
	(ctx["sm_cache"] as Dictionary).clear()
	return ctx


## Bereitet den schnellen Knochen-Triangle-Cache für die aktuelle Pose von [z] vor (skinnt jedes Knochencluster nur bei Bedarf!).
static func _speer_mesh_ctx_erstellen(z: Variant, cfg: Dictionary) -> Dictionary:
	var mlist: Array = _speer_mesh_listen(z, cfg)
	if mlist.is_empty():
		return {}
	var sk: Skeleton3D = mlist[0]["sk"] as Skeleton3D
	var sk_xf: Transform3D = sk.global_transform
	var sk_sc: float = absf(sk_xf.basis.get_scale().x)
	var nb: int = sk.get_bone_count()
	var bone_poses: Array[Transform3D] = []
	bone_poses.resize(nb)
	for bi: int in nb:
		bone_poses[bi] = sk.get_bone_global_pose(bi)
	var clusters: Array = []
	var skin_mat_cache := {}
	var cluster_pad: float = float(cfg.get("mesh_cluster_pad_m", 0.02))
	for me_i: int in mlist.size():
		var me: Dictionary = mlist[me_i] as Dictionary
		var ent: Dictionary = me["ent"] as Dictionary
		var mi: MeshInstance3D = me["mi"] as MeshInstance3D
		var surfs: Array = ent["surfs"] as Array
		for s_i: int in surfs.size():
			var sd: Dictionary = surfs[s_i] as Dictionary
			var bd: Dictionary = sd["bone_data"] as Dictionary
			for bi_k: Variant in bd.keys():
				var bi: int = int(bi_k)
				if bi < 0 or bi >= nb:
					continue
				var info: Dictionary = bd[bi_k] as Dictionary
				var wc: Vector3 = sk_xf * (bone_poses[bi] * (info["rest_c"] as Vector3))
				var wr: float = float(info["rest_r"]) * sk_sc + cluster_pad
				clusters.append({
					"bi": bi, "nm": String(info["nm"]),
					"wc": wc, "wr": wr,
					"sd": sd, "mi": mi, "info": info,
					"ck": "%d_%d_%d" % [me_i, s_i, bi],
					"tris_w": null,
				})
	return {"sk": sk, "sk_xf": sk_xf, "bone_poses": bone_poses, "clusters": clusters, "sm_cache": skin_mat_cache, "cluster_pad_m": cluster_pad}


## Liefert gecachte geskinnte Welt-Dreiecke eines einzelnen Knochenclusters (lazy Skinning: nur ~50..400 Vertices pro Treffer-Knochen!).
static func _speer_cluster_tris(ctx: Dictionary, cl: Dictionary) -> PackedVector3Array:
	if cl["tris_w"] != null:
		return cl["tris_w"] as PackedVector3Array
	var sk: Skeleton3D = ctx["sk"] as Skeleton3D
	var sk_xf: Transform3D = ctx["sk_xf"] as Transform3D
	var bone_poses: Array = ctx["bone_poses"] as Array
	var sd: Dictionary = cl["sd"] as Dictionary
	var info: Dictionary = cl["info"] as Dictionary
	var mi: MeshInstance3D = cl["mi"] as MeshInstance3D
	var vs: PackedVector3Array = sd["vs"]
	var bs: PackedInt32Array = sd["bs"]
	var ws: PackedFloat32Array = sd["ws"]
	var bpb: int = int(sd["bpb"])
	var use_skin: bool = bool(sd["use_skin"])
	var tris_idx: PackedInt32Array = info["tris"]
	var v_ids: PackedInt32Array = info["v_ids"]
	var sm_cache: Dictionary = ctx["sm_cache"] as Dictionary
	var sm_key: String = "%d_%d" % [mi.get_instance_id(), bpb]
	var mats: Array[Transform3D]
	if sm_cache.has(sm_key):
		mats = sm_cache[sm_key] as Array[Transform3D]
	else:
		if bpb > 0 and use_skin:
			var bnames: PackedStringArray = sd["bind_bone_names"]
			var inv_b: Array = sd["inv_binds"] as Array
			var bc: int = bnames.size()
			mats = []
			mats.resize(bc)
			for i: int in bc:
				var bi_r: int = sk.find_bone(bnames[i])
				mats[i] = (sk_xf * (bone_poses[bi_r] as Transform3D) * (inv_b[i] as Transform3D)) if bi_r >= 0 else mi.global_transform
		else:
			var nb: int = bone_poses.size()
			mats = []
			mats.resize(nb)
			for bi_r2: int in nb:
				mats[bi_r2] = sk_xf * (bone_poses[bi_r2] as Transform3D) * sk.get_bone_global_rest(bi_r2).affine_inverse()
		sm_cache[sm_key] = mats
	var v_n: int = vs.size()
	var v_world := PackedVector3Array()
	v_world.resize(v_n)
	var mi_xf: Transform3D = mi.global_transform
	var mats_n: int = mats.size()
	if bpb > 0:
		for vi: int in v_ids:
			var p := Vector3.ZERO
			var wsum := 0.0
			var base := vi * bpb
			for k: int in bpb:
				var w: float = ws[base + k]
				if w <= 0.0001:
					continue
				var bi_s: int = bs[base + k]
				if bi_s >= 0 and bi_s < mats_n:
					p += (mats[bi_s] * vs[vi]) * w
					wsum += w
			v_world[vi] = (p / wsum) if wsum > 0.001 else (mi_xf * vs[vi])
	else:
		for vi: int in v_ids:
			v_world[vi] = mi_xf * vs[vi]
	var out := PackedVector3Array()
	out.resize(tris_idx.size())
	for ti: int in tris_idx.size():
		out[ti] = v_world[tris_idx[ti]]
	cl["tris_w"] = out
	return out


## Abstand Punkt-Segment quadriert (hilft für Bounding-Sphere-Test gegen Speerstrahl)
static func _speer_seg_pt_dist_sq(p: Vector3, a: Vector3, b: Vector3) -> float:
	var q: Vector3 = Geometry3D.get_closest_point_to_segment(p, a, b)
	return p.distance_squared_to(q)


## Exakter Speerstrahl-Test am sichtbaren geskinnten Netz von [ctx].
## Misst Eintritt, Austritt/Dicke (chord_m), echte Innenlage der Spitze (tip_in), Durchstich (through),
## Eintrittswinkel (grazing) und Schaftfreiheit (shaft_min_m) gegen alle soliden Körperteile.
static func _speer_mesh_strahl_ctx(ctx: Dictionary, gp: Vector3, bp: Vector3, tp: Vector3, cfg: Dictionary, check_shaft: bool = true) -> Dictionary:
	var res := {"hit": false, "tip_in": false, "through": false, "pen_m": -1.0, "chord_m": 0.0, "shaft_min_m": INF, "hit_bone": "", "grazing": 0.0, "entry_pos": Vector3.ZERO, "hits_n": 0}
	if ctx.is_empty():
		return res
	ctx["cold_aborted"] = false
	var cold_budget: int = int(ctx.get("cold_budget", -1))
	var b_vec: Vector3 = tp - bp
	var bl_len: float = b_vec.length()
	if bl_len < 0.001:
		return res
	var b_dir: Vector3 = b_vec / bl_len
	var ray_far: float = float(cfg.get("mesh_ray_far_m", 2.5))
	var dedup_m: float = float(cfg.get("mesh_hit_dedup_m", 0.0025))
	var far_p: Vector3 = tp + b_dir * ray_far
	var clusters: Array = ctx["clusters"] as Array
	var aus_b: Array = cfg.get("tier_aus_teile", []) as Array
	var hits_raw: Array = []
	var seen_cl := {}
	for cl: Dictionary in clusters:
		var wc: Vector3 = cl["wc"] as Vector3
		var wr: float = float(cl["wr"])
		if _speer_seg_pt_dist_sq(wc, bp, far_p) > wr * wr:
			continue
		var c_nm: String = String(cl["nm"])
		var c_nl: String = c_nm.to_lower()
		var skip_hit := false
		for av: Variant in aus_b:
			if c_nl.contains(String(av)):
				skip_hit = true
				break
		if skip_hit:
			continue
		var ck: String = String(cl["ck"])
		if seen_cl.has(ck):
			continue
		seen_cl[ck] = true
		if cl["tris_w"] == null and cold_budget >= 0:
			var cu_r: int = int(ctx.get("cold_used", 0))
			if cu_r >= cold_budget and cu_r > 0:
				ctx["cold_aborted"] = true
				return res
			var nv_r: int = ((cl["info"] as Dictionary)["v_ids"] as PackedInt32Array).size()
			ctx["cold_used"] = cu_r + maxi(1, nv_r)
		var tris: PackedVector3Array = _speer_cluster_tris(ctx, cl)
		var tn: int = tris.size()
		var r_min := Vector3(minf(bp.x, far_p.x), minf(bp.y, far_p.y), minf(bp.z, far_p.z))
		var r_max := Vector3(maxf(bp.x, far_p.x), maxf(bp.y, far_p.y), maxf(bp.z, far_p.z))
		var i := 0
		while i + 2 < tn:
			var a: Vector3 = tris[i]
			var b: Vector3 = tris[i + 1]
			var c: Vector3 = tris[i + 2]
			i += 3
			if maxf(a.x, maxf(b.x, c.x)) < r_min.x or minf(a.x, minf(b.x, c.x)) > r_max.x:
				continue
			if maxf(a.y, maxf(b.y, c.y)) < r_min.y or minf(a.y, minf(b.y, c.y)) > r_max.y:
				continue
			if maxf(a.z, maxf(b.z, c.z)) < r_min.z or minf(a.z, minf(b.z, c.z)) > r_max.z:
				continue
			var hp_v: Variant = Geometry3D.segment_intersects_triangle(bp, far_p, a, b, c)
			if hp_v != null:
				var hp: Vector3 = hp_v as Vector3
				var d: float = (hp - bp).dot(b_dir)
				if d >= 0.0:
					var nrm: Vector3 = (b - a).cross(c - a)
					var g_val: float = absf(b_dir.dot(nrm.normalized())) if nrm.length_squared() > 1e-10 else 0.0
					hits_raw.append([d, c_nm, g_val, hp])
	if hits_raw.is_empty():
		return res
	hits_raw.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var hits: Array = []
	for h: Array in hits_raw:
		if hits.is_empty() or float(h[0]) - float((hits[hits.size() - 1] as Array)[0]) > dedup_m:
			hits.append(h)
	var first_h: Array = hits[0] as Array
	var d_in: float = float(first_h[0])
	if d_in > bl_len:
		return res
	var before_cnt: int = 1
	var d_exit: float = -1.0
	var d_tip_exit: float = -1.0
	for k: int in range(1, hits.size()):
		var dk: float = float((hits[k] as Array)[0])
		if d_exit < 0.0:
			d_exit = dk
		if dk <= bl_len + dedup_m:
			before_cnt += 1
		elif d_tip_exit < 0.0:
			d_tip_exit = dk
	# Echte Innenlage an den Eintritten/Austritten VOR der Spitze (unempfindlich gegen weitere Knochen dahinter, z. B. Kobold Head->spine_03)
	var tip_in: bool = (before_cnt % 2 == 1)
	var through_min_m: float = float(cfg.get("mesh_through_min_m", 0.005))
	var through: bool = (not tip_in) and (d_exit > d_in + through_min_m) and (d_exit <= bl_len)
	var chord_m: float = ((d_tip_exit - d_in) if (tip_in and d_tip_exit > d_in) else ((d_exit - d_in) if d_exit > d_in else maxf(bl_len - d_in, 0.0)))
	res["hit"] = true
	res["tip_in"] = tip_in
	res["through"] = through
	res["pen_m"] = bl_len - d_in
	res["chord_m"] = chord_m
	res["hit_bone"] = String(first_h[1])
	res["grazing"] = float(first_h[2])
	res["entry_pos"] = first_h[3] as Vector3
	res["hits_n"] = hits.size()
	if check_shaft:
		res["shaft_min_m"] = _speer_mesh_shaft_min_ctx(ctx, gp, bp, cfg)
	return res


## Prüft separat den Schaft-Mindestabstand (gp -> bp) gegen alle soliden Körper-Cluster (nur aufrufen, wenn Klinge bereits sauber trifft!).
static func _speer_mesh_shaft_min_ctx(ctx: Dictionary, gp: Vector3, bp: Vector3, cfg: Dictionary) -> float:
	var clusters: Array = ctx["clusters"] as Array
	var sp_frei_loc: float = maxf(float(cfg.get("mesh_tier_shaft_frei_m", 0.045)), float(cfg.get("mesh_shaft_frei_m", 0.04)))
	var sh_pad: float = float(cfg.get("shaft_r_m", 0.015)) + sp_frei_loc
	var sh_min_sq: float = INF
	var sp_frei_sq: float = sp_frei_loc * sp_frei_loc
	var sh_min_pos := Vector3(minf(gp.x, bp.x), minf(gp.y, bp.y), minf(gp.z, bp.z)) - Vector3.ONE * sh_pad
	var sh_max_pos := Vector3(maxf(gp.x, bp.x), maxf(gp.y, bp.y), maxf(gp.z, bp.z)) + Vector3.ONE * sh_pad
	for cl_s: Dictionary in clusters:
		var wc_s: Vector3 = cl_s["wc"] as Vector3
		var wr_s: float = float(cl_s["wr"]) + sh_pad
		if _speer_seg_pt_dist_sq(wc_s, gp, bp) > wr_s * wr_s:
			continue
		if cl_s["tris_w"] == null:
			var cb_s: int = int(ctx.get("cold_budget", -1))
			if cb_s >= 0:
				var cu_s: int = int(ctx.get("cold_used", 0))
				if cu_s >= cb_s and cu_s > 0:
					ctx["cold_aborted"] = true
					return INF
				var nv_s: int = ((cl_s["info"] as Dictionary)["v_ids"] as PackedInt32Array).size()
				ctx["cold_used"] = cu_s + maxi(1, nv_s)
		var tris_s: PackedVector3Array = _speer_cluster_tris(ctx, cl_s)
		var tn_s: int = tris_s.size()
		var j := 0
		while j + 2 < tn_s:
			var a2: Vector3 = tris_s[j]
			var b2: Vector3 = tris_s[j + 1]
			var c2: Vector3 = tris_s[j + 2]
			j += 3
			if maxf(a2.x, maxf(b2.x, c2.x)) < sh_min_pos.x or minf(a2.x, minf(b2.x, c2.x)) > sh_max_pos.x:
				continue
			if maxf(a2.y, maxf(b2.y, c2.y)) < sh_min_pos.y or minf(a2.y, minf(b2.y, c2.y)) > sh_max_pos.y:
				continue
			if maxf(a2.z, maxf(b2.z, c2.z)) < sh_min_pos.z or minf(a2.z, minf(b2.z, c2.z)) > sh_max_pos.z:
				continue
			if Geometry3D.segment_intersects_triangle(gp, bp, a2, b2, c2) != null:
				return -1.0
			var dsq_m := minf(_speer_seg_pt_dist_sq(a2, gp, bp), minf(_speer_seg_pt_dist_sq(b2, gp, bp), _speer_seg_pt_dist_sq(c2, gp, bp)))
			if dsq_m < sh_min_sq:
				sh_min_sq = dsq_m
				if sh_min_sq < sp_frei_sq:
					return sqrt(sh_min_sq)
	return sqrt(sh_min_sq) if sh_min_sq < INF else INF


## Berechnet zielangepasste [eff_min, eff_soll, eff_max] aus sichtbarer Netzdicke (verhindert Durchstich an dünnen Knochen wie Skelett/Hundertfüßer!)
static func _speer_tiefe_grenzen(is_tier: bool, chord_m: float, cfg: Dictionary) -> Array:
	var b_min: float = float(cfg.get("mesh_tier_min_m", 0.04)) if is_tier else float(cfg.get("mesh_eindring_min_m", 0.05))
	var b_soll: float = float(cfg.get("mesh_tier_soll_m", 0.10)) if is_tier else float(cfg.get("mesh_eindring_soll_m", 0.12))
	var b_max: float = float(cfg.get("mesh_tier_max_m", 0.13)) if is_tier else float(cfg.get("mesh_eindring_max_m", 0.22))
	var c_ant: float = float(cfg.get("mesh_chord_anteil", 0.68))
	var c_min: float = float(cfg.get("mesh_chord_min_m", 0.005))
	var max_by_chord: float = chord_m * c_ant if chord_m > c_min else b_max
	if max_by_chord < b_min:
		var d_max_fl: float = float(cfg.get("tiefe_duenn_max_floor_m", 0.012))
		var d_min_fl: float = float(cfg.get("tiefe_duenn_min_floor_m", 0.008))
		var d_min_a: float = float(cfg.get("tiefe_duenn_min_anteil", 0.45))
		var d_soll_a: float = float(cfg.get("tiefe_duenn_soll_anteil", 0.85))
		var e_max: float = maxf(d_max_fl, max_by_chord)
		return [maxf(d_min_fl, e_max * d_min_a), e_max * d_soll_a, e_max]
	var eff_max: float = minf(b_max, max_by_chord)
	var eff_soll: float = minf(b_soll, eff_max)
	var min_von_soll: float = float(cfg.get("tiefe_min_von_soll_anteil", 0.75))
	var eff_min: float = minf(b_min, eff_soll * min_von_soll)
	return [eff_min, eff_soll, eff_max]


## Einheitlicher budgetierter Speer-Planer (für ALLE Gegner: Zweibeiner UND Tiere, niemals ungebudgetierter Rest-Spike!).
func _speer_ausgleich_planen(budget_us: int = 0) -> void:
	var t_plan_us0: int = Time.get_ticks_usec()
	if _stopp.has("speer_plan_st"):
		_speer_plan_schritt(_stopp["speer_plan_st"] as Dictionary, budget_us, t_plan_us0)
		return
	var cfg: Dictionary = _speer_stich_cfg()
	var sc_cfg: Dictionary = cfg.get("speer_score", {}) as Dictionary
	var peak_off: float = float(cfg.get("plan_peak_off_s", 0.35))
	var fenster_s: float = float(cfg.get("plan_fenster_s", 0.75))
	var ende_rand: float = float(cfg.get("plan_ende_rand_s", 0.02))
	var dir_min: float = float(sc_cfg.get("dir_min_m", 0.05))
	_stopp["speer_need_m"] = 0.0
	_stopp["speer_dir"] = Vector3.ZERO
	_stopp["speer_peak_t"] = peak_off
	_stopp["speer_t0"] = 0.0
	var z: Variant = _stopp.get("ziel", null)
	if cfg.is_empty() or z == null or not is_instance_valid(z) or anim == null or not anim.has_animation(schlag_name):
		_stopp["speer_planned"] = true
		_stopp["speer_plan_ms"] = float(Time.get_ticks_usec() - t_plan_us0) / 1000.0
		_stopp["speer_plan_seeks_max"] = 0
		return
	var tier_z: bool = _ist_tier_ziel(z)
	# F3: Mesh-Kontext inkrementell aufbauen (max 1 MeshInstance je Frame bei > budget_us), damit Slice 1 bei Goblin/Krogg NIE > 4 ms springt!
	var mesh_ctx: Dictionary = {}
	if _stopp.has("speer_mesh_ctx"):
		mesh_ctx = _stopp["speer_mesh_ctx"] as Dictionary
	else:
		var prep: Dictionary = _stopp.get("speer_mesh_prep", {}) as Dictionary
		if prep.is_empty():
			var sk_z := (z as Node).find_child("Skeleton3D", true, false) as Skeleton3D
			var aus_keys_p: Array = cfg.get("mesh_aus_teile", []) as Array
			var mis_p: Array = []
			if sk_z != null:
				for n_p in (z as Node).find_children("*", "MeshInstance3D", true, false):
					var mi_p := n_p as MeshInstance3D
					if mi_p.mesh == null or not mi_p.visible or mi_p.get_parent() is BoneAttachment3D:
						continue
					if _speer_mesh_aus(mi_p.name, aus_keys_p):
						continue
					mis_p.append(mi_p)
			prep = {"sk": sk_z, "mis": mis_p, "idx": 0, "mlist": []}
			_stopp["speer_mesh_prep"] = prep
		var mis_arr: Array = prep["mis"] as Array
		var p_idx: int = int(prep["idx"])
		var sk_p: Skeleton3D = prep["sk"] as Skeleton3D
		while p_idx < mis_arr.size():
			var mi_cur := mis_arr[p_idx] as MeshInstance3D
			p_idx += 1
			if is_instance_valid(mi_cur) and sk_p != null:
				var ent_cur: Dictionary = _speer_mesh_eintrag(mi_cur, sk_p)
				if not ent_cur.is_empty() and int(ent_cur.get("tot_tris", 0)) > 4:
					(prep["mlist"] as Array).append({"mi": mi_cur, "sk": sk_p, "ent": ent_cur})
			if budget_us > 0 and (Time.get_ticks_usec() - t_plan_us0) >= budget_us:
				break
		prep["idx"] = p_idx
		if p_idx < mis_arr.size():
			_stopp["speer_plan_ms"] = float(Time.get_ticks_usec() - t_plan_us0) / 1000.0
			return
		var mlist_done: Array = prep["mlist"] as Array
		_stopp.erase("speer_mesh_prep")
		if not mlist_done.is_empty():
			var sk_d: Skeleton3D = mlist_done[0]["sk"] as Skeleton3D
			var sk_xf_d: Transform3D = sk_d.global_transform
			var sk_sc_d: float = absf(sk_xf_d.basis.get_scale().x)
			var nb_d: int = sk_d.get_bone_count()
			var bp_d: Array[Transform3D] = []
			bp_d.resize(nb_d)
			for bi_d: int in nb_d:
				bp_d[bi_d] = sk_d.get_bone_global_pose(bi_d)
			var cls_d: Array = []
			var cluster_pad_p: float = float(cfg.get("mesh_cluster_pad_m", 0.02))
			for me_i: int in mlist_done.size():
				var me_d: Dictionary = mlist_done[me_i] as Dictionary
				var surfs_d: Array = (me_d["ent"] as Dictionary)["surfs"] as Array
				var mi_d: MeshInstance3D = me_d["mi"] as MeshInstance3D
				for s_i: int in surfs_d.size():
					var sd_d: Dictionary = surfs_d[s_i] as Dictionary
					var bd_d: Dictionary = sd_d["bone_data"] as Dictionary
					for bi_k: Variant in bd_d.keys():
						var bi_c: int = int(bi_k)
						if bi_c < 0 or bi_c >= nb_d:
							continue
						var info_c: Dictionary = bd_d[bi_k] as Dictionary
						cls_d.append({
							"bi": bi_c, "nm": String(info_c["nm"]),
							"wc": sk_xf_d * (bp_d[bi_c] * (info_c["rest_c"] as Vector3)),
							"wr": float(info_c["rest_r"]) * sk_sc_d + cluster_pad_p,
							"sd": sd_d, "mi": mi_d, "info": info_c,
							"ck": "%d_%d_%d" % [me_i, s_i, bi_c],
							"tris_w": null,
						})
			mesh_ctx = {"sk": sk_d, "sk_xf": sk_xf_d, "bone_poses": bp_d, "clusters": cls_d, "sm_cache": {}, "cluster_pad_m": cluster_pad_p}
		_stopp["speer_mesh_ctx"] = mesh_ctx
		var prep_b_ant: float = float(cfg.get("plan_prep_budget_anteil", 0.65))
		if budget_us > 0 and (Time.get_ticks_usec() - t_plan_us0) >= int(budget_us * prep_b_ant):
			_stopp["speer_plan_ms"] = float(Time.get_ticks_usec() - t_plan_us0) / 1000.0
			return
	# Früher anfangen (Bello 30.12., 07:37): solange die Stoß-Animation noch nicht läuft (Drehen/Gehen), bereits Mesh-Cluster der Zielteile vorwärmen!
	if String(anim.current_animation) != schlag_name:
		if not mesh_ctx.is_empty():
			var cold_b_pre: int = int(cfg.get("plan_cold_verts_je_bild", 900))
			var z_keys_pre: Array = (cfg.get("tier_ziel_teile", []) if tier_z else cfg.get("brust_ziel_teile", [])) as Array
			var used_pre := 0
			for cl_pre: Dictionary in (mesh_ctx["clusters"] as Array):
				if cl_pre["tris_w"] != null:
					continue
				var nm_pre: String = String(cl_pre["nm"]).to_lower()
				var hit_pre := false
				for zk_p: Variant in z_keys_pre:
					if nm_pre.contains(String(zk_p)):
						hit_pre = true
						break
				if not hit_pre:
					continue
				var nv_pre: int = ((cl_pre["info"] as Dictionary)["v_ids"] as PackedInt32Array).size()
				if used_pre > 0 and used_pre + nv_pre > cold_b_pre:
					break
				_speer_cluster_tris(mesh_ctx, cl_pre)
				used_pre += maxi(1, nv_pre)
				if budget_us > 0 and (Time.get_ticks_usec() - t_plan_us0) >= budget_us:
					break
		_stopp["speer_plan_ms"] = float(Time.get_ticks_usec() - t_plan_us0) / 1000.0
		return
	var rumpf: Array = _speer_mesh_kapseln(z, cfg, false, mesh_ctx) if not mesh_ctx.is_empty() else _speer_rumpf_kapseln_von(z, false)
	var brust: Array = _speer_brust_aus_rumpf(z, rumpf, cfg, tier_z)
	if rumpf.is_empty() or brust.is_empty():
		_stopp["speer_planned"] = true
		_stopp["speer_plan_ms"] = float(Time.get_ticks_usec() - t_plan_us0) / 1000.0
		_stopp["speer_plan_seeks_max"] = 0
		return
	# F1: Bei aktivem Vorstoß-Tween IMMER vom Endpunkt des Vorstoßes (_vor_ziel) planen!
	var base_pos: Vector3 = _vor_ziel if _vor_aktiv else position
	var plan_pos_delta: Vector3 = base_pos - position
	var sum_b := Vector3.ZERO
	for c: Array in brust:
		sum_b += 0.5 * ((c[0] as Vector3) + (c[1] as Vector3))
	var brust_ctr: Vector3 = sum_b / float(brust.size())
	var hero_w_base: Vector3 = global_position + plan_pos_delta
	var dir_xz := Vector3(brust_ctr.x - hero_w_base.x, 0.0, brust_ctr.z - hero_w_base.z)
	if dir_xz.length() < dir_min:
		_stopp["speer_planned"] = true
		_stopp["speer_plan_ms"] = float(Time.get_ticks_usec() - t_plan_us0) / 1000.0
		_stopp["speer_plan_seeks_max"] = 0
		return
	dir_xz = dir_xz.normalized()
	var schaft_frei: float = float(cfg.get("mesh_tier_shaft_frei_m", 0.045)) if tier_z else float(cfg.get("mesh_shaft_frei_m", 0.04))
	var schaft_r: float = float(cfg.get("schaft_r_m", 0.015))
	var max_aus: float = float(cfg.get("max_ausgleich_m", 1.0))
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	var t0: float = anim.current_animation_position
	var ende: float = anim.get_animation(schlag_name).length
	var base_spd: float = float(tempo.get(schlag_name, 1.0))
	var t_bis: float = maxf(t0, minf(ende - ende_rand, t0 + fenster_s))
	var best_t: float = clampf(t0 + peak_off, t0, t_bis)
	var st: Dictionary = _speer_plan_init(z, tier_z, mesh_ctx, rumpf, brust, dir_xz, base_pos, plan_pos_delta, sk, t0, t_bis, best_t, cfg, schaft_frei, schaft_r, max_aus, base_spd)
	_stopp["speer_plan_st"] = st
	_stopp["speer_dir"] = dir_xz
	_stopp["speer_t0"] = t0
	_stopp["speer_peak_t"] = best_t
	_stopp["speer_z_plan_pos"] = (z as Node3D).global_position
	_speer_plan_schritt(st, budget_us, t_plan_us0)


## Filtert Brust-/Zielkapseln direkt aus bereits gelesenen Rumpfkapseln.
static func _speer_brust_aus_rumpf(z: Variant, rumpf: Array, cfg: Dictionary, is_tier: bool) -> Array:
	if rumpf.is_empty():
		return []
	var listen: Array = [cfg.get("tier_ziel_teile", [])] if is_tier else [cfg.get("brust_ziel_teile", []), cfg.get("rumpf_teile", [])]
	for keys_v: Variant in listen:
		var tkeys: Array = keys_v as Array
		if tkeys.is_empty():
			continue
		var z_out: Array = []
		for c: Array in rumpf:
			var nm2: String = String(c[3]).to_lower() if c.size() > 3 else ""
			for w2: Variant in tkeys:
				if nm2.contains(String(w2)):
					z_out.append(c)
					break
		if not z_out.is_empty():
			return z_out
	return rumpf


## Packt Kapseln für schnelle, typisierte AABB- und analytische Segmenttests
static func _speer_kapseln_packen(caps: Array) -> Dictionary:
	var n: int = caps.size()
	var c0s := PackedVector3Array(); c0s.resize(n)
	var a_s := PackedVector3Array(); a_s.resize(n)
	var mns := PackedVector3Array(); mns.resize(n)
	var mxs := PackedVector3Array(); mxs.resize(n)
	var rs := PackedFloat32Array(); rs.resize(n)
	var r2s := PackedFloat32Array(); r2s.resize(n)
	var aas := PackedFloat32Array(); aas.resize(n)
	var nms := PackedStringArray(); nms.resize(n)
	var g_min := Vector3(INF, INF, INF)
	var g_max := Vector3(-INF, -INF, -INF)
	for i: int in n:
		var c: Array = caps[i] as Array
		var c0: Vector3 = c[0] as Vector3
		var c1: Vector3 = c[1] as Vector3
		var r: float = float(c[2])
		var a: Vector3 = c1 - c0
		var mn := Vector3(minf(c0.x, c1.x) - r, minf(c0.y, c1.y) - r, minf(c0.z, c1.z) - r)
		var mx := Vector3(maxf(c0.x, c1.x) + r, maxf(c0.y, c1.y) + r, maxf(c0.z, c1.z) + r)
		c0s[i] = c0
		a_s[i] = a
		mns[i] = mn
		mxs[i] = mx
		rs[i] = r
		r2s[i] = r * r
		aas[i] = a.dot(a)
		nms[i] = String(c[3]) if c.size() > 3 else ""
		g_min = Vector3(minf(g_min.x, mn.x), minf(g_min.y, mn.y), minf(g_min.z, mn.z))
		g_max = Vector3(maxf(g_max.x, mx.x), maxf(g_max.y, mx.y), maxf(g_max.z, mx.z))
	return {"n": n, "c0": c0s, "a": a_s, "mn": mns, "mx": mxs, "r": rs, "r2": r2s, "aa": aas, "nm": nms, "min": g_min, "max": g_max}


## Analytischer erster Eintritt der Klinge (bp -> tp) in gepackte Körperkapseln: [pen_len_m (-1 ohne Kontakt), hit_r, hit_name]
static func _speer_klinge_eintritt_fast(bp: Vector3, tp: Vector3, pk: Dictionary) -> Array:
	var s_min := Vector3(minf(bp.x, tp.x), minf(bp.y, tp.y), minf(bp.z, tp.z))
	var s_max := Vector3(maxf(bp.x, tp.x), maxf(bp.y, tp.y), maxf(bp.z, tp.z))
	var gm: Vector3 = pk["min"] as Vector3
	var gx: Vector3 = pk["max"] as Vector3
	if s_max.x < gm.x or s_min.x > gx.x or s_max.y < gm.y or s_min.y > gx.y or s_max.z < gm.z or s_min.z > gx.z:
		return [-1.0, 0.0, ""]
	var d: Vector3 = tp - bp
	var dd: float = d.dot(d)
	if dd < 1e-6:
		return [-1.0, 0.0, ""]
	var best_t: float = 2.0
	var hit_i: int = -1
	var n: int = int(pk["n"])
	var c0s: PackedVector3Array = pk["c0"]
	var a_s: PackedVector3Array = pk["a"]
	var mns: PackedVector3Array = pk["mn"]
	var mxs: PackedVector3Array = pk["mx"]
	var r2s: PackedFloat32Array = pk["r2"]
	var aas: PackedFloat32Array = pk["aa"]
	for i: int in n:
		var mn: Vector3 = mns[i]
		var mx: Vector3 = mxs[i]
		if s_max.x < mn.x or s_min.x > mx.x or s_max.y < mn.y or s_min.y > mx.y or s_max.z < mn.z or s_min.z > mx.z:
			continue
		var c0: Vector3 = c0s[i]
		var a: Vector3 = a_s[i]
		var r2: float = r2s[i]
		var m0: Vector3 = bp - c0
		var m0_sq: float = m0.dot(m0)
		var cq0: float = m0_sq - r2
		if cq0 <= 0.0:
			var rs0: PackedFloat32Array = pk["r"]
			var nms0: PackedStringArray = pk["nm"]
			return [sqrt(dd), rs0[i], nms0[i]]
		var m1: Vector3 = m0 - a
		var cq1: float = m1.dot(m1) - r2
		if cq1 <= 0.0:
			var rs1: PackedFloat32Array = pk["r"]
			var nms1: PackedStringArray = pk["nm"]
			return [sqrt(dd), rs1[i], nms1[i]]
		var md: float = m0.dot(d)
		var aa: float = aas[i]
		if aa > 1e-10:
			var ma: float = m0.dot(a)
			var qc: float = aa * m0_sq - ma * ma - r2 * aa
			if ma >= 0.0 and ma <= aa and qc <= 0.0:
				var rs2: PackedFloat32Array = pk["r"]
				var nms2: PackedStringArray = pk["nm"]
				return [sqrt(dd), rs2[i], nms2[i]]
			var da: float = d.dot(a)
			var qa: float = aa * dd - da * da
			if qa > 1e-10:
				var qb: float = aa * md - da * ma
				var disc: float = qb * qb - qa * qc
				if disc >= 0.0:
					var tc: float = (-qb - sqrt(disc)) / qa
					if tc >= 0.0 and tc < best_t and tc <= 1.0:
						var s_p: float = ma + tc * da
						if s_p >= 0.0 and s_p <= aa:
							best_t = tc
							hit_i = i
		var disc0: float = md * md - dd * cq0
		if disc0 >= 0.0:
			var t0_s: float = (-md - sqrt(disc0)) / dd
			if t0_s >= 0.0 and t0_s < best_t and t0_s <= 1.0:
				best_t = t0_s
				hit_i = i
		var b1: float = m1.dot(d)
		var disc1: float = b1 * b1 - dd * cq1
		if disc1 >= 0.0:
			var t1_s: float = (-b1 - sqrt(disc1)) / dd
			if t1_s >= 0.0 and t1_s < best_t and t1_s <= 1.0:
				best_t = t1_s
				hit_i = i
	if best_t > 1.0 or hit_i < 0:
		return [-1.0, 0.0, ""]
	var rs: PackedFloat32Array = pk["r"]
	var nms: PackedStringArray = pk["nm"]
	return [(1.0 - best_t) * sqrt(dd), rs[hit_i], nms[hit_i]]


## Allokationsfreier Segment-Segment-Mindestabstand (quadriert), nach Ericson 5.1.9
static func _speer_seg_seg_dist_sq(p1: Vector3, d1: Vector3, a: float, p2: Vector3, d2: Vector3, e: float) -> float:
	var r: Vector3 = p1 - p2
	var c: float = d1.dot(r)
	var f: float = d2.dot(r)
	var s: float = 0.0
	var t: float = 0.0
	if a <= 1e-10 and e <= 1e-10:
		return r.dot(r)
	if a <= 1e-10:
		s = 0.0
		t = clampf(f / e, 0.0, 1.0)
	elif e <= 1e-10:
		t = 0.0
		s = clampf(-c / a, 0.0, 1.0)
	else:
		var b: float = d1.dot(d2)
		var denom: float = a * e - b * b
		if denom > 1e-10:
			s = clampf((b * f - c * e) / denom, 0.0, 1.0)
		else:
			s = 0.0
		t = (b * s + f) / e
		if t < 0.0:
			t = 0.0
			s = clampf(-c / a, 0.0, 1.0)
		elif t > 1.0:
			t = 1.0
			s = clampf((b - c) / a, 0.0, 1.0)
	var diff: Vector3 = r + d1 * s - d2 * t
	return diff.dot(diff)


## Schnelle Lücke von Segment (p0 -> p1, Radius sr) gegen gepackte Kapseln mit AABB-Filter & optionalem Frühabbruch (< abort_lt).
static func _speer_luecke_fast(p0: Vector3, p1: Vector3, sr: float, pk: Dictionary, abort_lt: float = -INF, track_max_d: float = 10.0) -> float:
	var best: float = INF
	var has_abort: bool = abort_lt > -INF
	var lim: float = maxf(abort_lt, -0.5) if has_abort else INF
	var thresh: float = maxf(abort_lt, track_max_d) if has_abort else track_max_d
	var pad: float = sr + thresh
	var s_min := Vector3(minf(p0.x, p1.x), minf(p0.y, p1.y), minf(p0.z, p1.z))
	var s_max := Vector3(maxf(p0.x, p1.x), maxf(p0.y, p1.y), maxf(p0.z, p1.z))
	if has_abort:
		var gm: Vector3 = pk["min"] as Vector3
		var gx: Vector3 = pk["max"] as Vector3
		if s_max.x + pad < gm.x or s_min.x - pad > gx.x or s_max.y + pad < gm.y or s_min.y - pad > gx.y or s_max.z + pad < gm.z or s_min.z - pad > gx.z:
			return INF
	var d1: Vector3 = p1 - p0
	var a1: float = d1.dot(d1)
	var n: int = int(pk["n"])
	var c0s: PackedVector3Array = pk["c0"]
	var a_s: PackedVector3Array = pk["a"]
	var mns: PackedVector3Array = pk["mn"]
	var mxs: PackedVector3Array = pk["mx"]
	var rs: PackedFloat32Array = pk["r"]
	var aas: PackedFloat32Array = pk["aa"]
	for i: int in n:
		var cap_pad: float = sr + minf(best, thresh)
		if cap_pad < 5.0:
			var mn: Vector3 = mns[i]
			var mx: Vector3 = mxs[i]
			if s_max.x + cap_pad < mn.x or s_min.x - cap_pad > mx.x or s_max.y + cap_pad < mn.y or s_min.y - cap_pad > mx.y or s_max.z + cap_pad < mn.z or s_min.z - cap_pad > mx.z:
				continue
		var d2: float = _speer_seg_seg_dist_sq(p0, d1, a1, c0s[i], a_s[i], aas[i])
		var gap: float = sqrt(d2) - sr - rs[i]
		if gap < best:
			best = gap
			if has_abort and best < lim:
				return best
	return best


## Synchronisiert Knochenposen in vorberechneter topologischer Reihenfolge und wendet nur Schichten vor SpeerNeigung/FesteFaust an
func _speer_schichten_vor_faust(sk: Skeleton3D, topo: PackedInt32Array, parents: PackedInt32Array) -> void:
	sk.clear_bones_global_pose_override()
	var n_b: int = sk.get_bone_count()
	var g_buf: Array[Transform3D] = []
	g_buf.resize(n_b)
	var tn: int = topo.size()
	for ti: int in tn:
		var b_i: int = topo[ti]
		var xf := Transform3D(Basis(sk.get_bone_pose_rotation(b_i)).scaled(sk.get_bone_pose_scale(b_i)), sk.get_bone_pose_position(b_i))
		var pa: int = parents[b_i]
		if pa >= 0:
			xf = g_buf[pa] * xf
		g_buf[b_i] = xf
		if not sk.get_bone_global_pose(b_i).is_equal_approx(xf):
			sk.set_bone_global_pose(b_i, xf)
	for c in sk.get_children():
		if not (c is SkeletonModifier3D) or not c.active or c.influence <= 0.0:
			continue
		var cnm := String(c.name)
		if cnm == "SpeerNeigung" or cnm == "FesteFaust" or cnm == "CapeDrape" or cnm == "CapeSpring" or cnm == "SchildFaust" or cnm == "SchildFesteFaust":
			continue
		if c.has_method("_process_modification_with_delta"):
			c._process_modification_with_delta(0.0)
		elif c.has_method("_process_modification"):
			if c is Leute.KopfDreher:
				var kd: Leute.KopfDreher = c as Leute.KopfDreher
				var w_alt: float = kd.winkel
				var v_alt: Vector3 = kd.vor
				kd._process_modification()
				kd.winkel = w_alt
				kd.vor = v_alt
			else:
				c._process_modification()


## Exakte Nachbildung von _SpeerNeigung._ziel_stoss_richtung() (inkl. glattem stoss_neig_blend_s) + FesteFaust (welche == "stab")
static func _speer_punkte_aus_pose(pose: Array, ziel_w: Vector3, w_shift: Vector3, sk_origin_base: Vector3, sk_basis: Basis, mi_basis: Basis, mod_basis_inv: Basis, stoss_fallback: Vector3, ruhe_dir: Vector3, neig_blend_e: float, max_yaw: float, p_min_deg: float, p_max_deg: float, neig_mitte_grad: float, dir_min_m: float, klinge_ab: float, stab_hoch: float, kh_griff: Vector3, kh_spitze: Vector3) -> Array:
	var hb0_origin: Vector3 = pose[0] as Vector3
	var hand_w: Vector3 = (pose[1] as Vector3) + w_shift
	var dir_w: Vector3 = ziel_w - hand_w
	var soll_loc: Vector3 = stoss_fallback
	if dir_w.length() >= dir_min_m:
		var loc: Vector3 = (mod_basis_inv * dir_w).normalized()
		if loc.z > dir_min_m:
			var yaw: float = clampf(atan2(loc.x, loc.z), -max_yaw, max_yaw)
			var horiz: float = maxf(Vector2(loc.x, loc.z).length(), 0.001)
			var abwaerts_deg: float = rad_to_deg(atan2(-loc.y, horiz))
			var pitch_rad: float = deg_to_rad(clampf(neig_mitte_grad + abwaerts_deg, p_min_deg, p_max_deg))
			var h_len: float = sin(pitch_rad)
			soll_loc = Vector3(sin(yaw) * h_len, cos(pitch_rad), cos(yaw) * h_len).normalized()
	if neig_blend_e < 0.9999:
		soll_loc = ruhe_dir.slerp(soll_loc, neig_blend_e).normalized()
	var soll_sk: Vector3 = (mi_basis * soll_loc).normalized()
	var a0: Vector3 = pose[4] as Vector3
	var ax: Vector3 = a0.cross(soll_sk)
	var ax_len_sq: float = ax.length_squared()
	var r_sk: Basis = Basis.IDENTITY if ax_len_sq < 1e-12 else Basis(ax / sqrt(ax_len_sq), atan2(sqrt(ax_len_sq), a0.dot(soll_sk)))
	var t_orig_sk: Vector3 = hb0_origin + r_sk * (pose[3] as Vector3)
	var a_new: Vector3 = (r_sk * a0).normalized()
	var griff_alt_sk: Vector3 = (pose[2] as Vector3) + soll_sk * stab_hoch
	t_orig_sk += a_new * a_new.dot(griff_alt_sk - t_orig_sk)
	var v_g: Vector3 = r_sk * (pose[6] as Vector3)
	var v_s: Vector3 = r_sk * (pose[7] as Vector3)
	if a_new.dot(soll_sk) < 0.0:
		var flip: Basis = r_sk * ((pose[5] as Basis) * Basis(Vector3.RIGHT, PI))
		v_g = flip * kh_griff
		v_s = flip * kh_spitze
	var sk_orig_w: Vector3 = sk_origin_base + w_shift
	var gp: Vector3 = sk_orig_w + sk_basis * (t_orig_sk + v_g)
	var tp: Vector3 = sk_orig_w + sk_basis * (t_orig_sk + v_s)
	return [gp, gp.lerp(tp, klinge_ab), tp]


## Initialisiert die einheitliche budgetierte Speer-Planung (Tiere UND Zweibeiner, mit sichtbarem Netz + Pose-Cache).
func _speer_plan_init(z: Variant, tier_z: bool, mesh_ctx: Dictionary, rumpf: Array, brust: Array, dir_xz: Vector3, base_pos: Vector3, plan_pos_delta: Vector3, sk: Skeleton3D, t0: float, t_bis: float, sweep_t: float, cfg: Dictionary, schaft_frei: float, schaft_r: float, max_aus: float, base_spd: float) -> Dictionary:
	var sc_cfg: Dictionary = cfg.get("speer_score", {}) as Dictionary
	var soll_m: float = float(cfg.get("mesh_tier_soll_m", 0.10)) if tier_z else float(cfg.get("mesh_eindring_soll_m", 0.12))
	var min_m: float = float(cfg.get("mesh_tier_min_m", 0.04)) if tier_z else float(cfg.get("mesh_eindring_min_m", 0.05))
	var max_m: float = float(cfg.get("mesh_tier_max_m", 0.13)) if tier_z else float(cfg.get("mesh_eindring_max_m", 0.22))
	var min_grazing: float = float(cfg.get("mesh_min_grazing", 0.28))
	var tier_schr: int = int(cfg.get("tier_klinge_schritte", 20))
	var w_step: float = maxf(float(cfg.get("tier_aim_w_schritt_m", 0.08)) if tier_z else float(cfg.get("zwei_w_schritt_m", 0.08)), 0.02)
	var min_y: float = float(cfg.get("tier_aim_min_y_m", 0.10))
	var max_teile: int = maxi(1, int(cfg.get("tier_aim_max_teile", 3)))
	var sh_puf: float = float(cfg.get("tier_aim_shaft_puffer_m", 0.03))
	var meiden_frei: float = float(cfg.get("tier_aim_meiden_frei_m", 0.10))
	var kern_min: float = float(cfg.get("tier_aim_kern_min_m", 0.06)) if tier_z else min_m
	var kern_max: float = float(cfg.get("tier_aim_kern_max_m", 0.125)) if tier_z else max_m
	var dys: Array = (cfg.get("tier_aim_dy_m", [0.0]) if tier_z else cfg.get("zwei_aim_dy_m", [0.0])) as Array
	var dzs: Array = (cfg.get("tier_aim_dz_m", [0.0]) if tier_z else cfg.get("zwei_aim_dz_m", [0.0])) as Array
	var t_offs: Array = (cfg.get("tier_aim_t_offsets_s", [0.43, 0.35]) if tier_z else cfg.get("zwei_aim_t_offsets_s", [0.43, 0.35])) as Array
	var probe_dt: float = maxf(float(cfg.get("tier_aim_probe_dt_s", 0.025)), 0.015)
	var r_k: Dictionary = _stopp.get("regel", {}) as Dictionary
	var t_ab_off: float = maxf(0.0, float(r_k.get("ab_s", -0.18)) - float(_stopp.get("uhr", 0.0)))
	var t_ab: float = t0 + t_ab_off * base_spd
	var ziel_keys: Array = (cfg.get("tier_ziel_teile", []) if tier_z else cfg.get("brust_ziel_teile", [])) as Array
	var meiden_keys: Array = (cfg.get("tier_meiden_teile", []) if tier_z else []) as Array
	var kopf_keys: Array = cfg.get("kopf_meiden_teile", []) as Array
	var meiden_caps: Array = []
	for cm: Array in rumpf:
		var cmn: String = String(cm[3]).to_lower() if cm.size() > 3 else ""
		for mk0: Variant in meiden_keys:
			if cmn.contains(String(mk0)):
				meiden_caps.append(cm)
				break
	var pk_rumpf: Dictionary = _speer_kapseln_packen(rumpf)
	var pk_meiden: Dictionary = _speer_kapseln_packen(meiden_caps) if not meiden_caps.is_empty() else {}
	var z_xf: Transform3D = (z as Node3D).global_transform
	var z_inv: Transform3D = z_xf.affine_inverse()
	var side_xz: Vector3 = dir_xz.cross(Vector3.UP).normalized()
	var sorted_b: Array = brust.duplicate()
	sorted_b.sort_custom(func(a: Array, b: Array) -> bool:
		var ma: Vector3 = 0.5 * ((a[0] as Vector3) + (a[1] as Vector3))
		var mb: Vector3 = 0.5 * ((b[0] as Vector3) + (b[1] as Vector3))
		return ma.distance_squared_to(base_pos) < mb.distance_squared_to(base_pos)
	)
	var aim_bases: Array = []
	if not sorted_b.is_empty():
		var c0_b: Array = sorted_b[0] as Array
		aim_bases.append(0.5 * ((c0_b[0] as Vector3) + (c0_b[1] as Vector3)))
	if brust.size() > 1 and aim_bases.size() < max_teile:
		var sum_bm := Vector3.ZERO
		for c_bm: Array in brust:
			sum_bm += 0.5 * ((c_bm[0] as Vector3) + (c_bm[1] as Vector3))
		var mean_b: Vector3 = sum_bm / float(brust.size())
		var dup_bm := false
		for ex_bm: Variant in aim_bases:
			if (ex_bm as Vector3).distance_squared_to(mean_b) < 0.0001:
				dup_bm = true
				break
		if not dup_bm:
			aim_bases.append(mean_b)
	for i: int in range(1, sorted_b.size()):
		if aim_bases.size() >= max_teile:
			break
		var c: Array = sorted_b[i] as Array
		var mp_a: Vector3 = 0.5 * ((c[0] as Vector3) + (c[1] as Vector3))
		var dup_a := false
		for ex_a: Variant in aim_bases:
			if (ex_a as Vector3).distance_squared_to(mp_a) < 0.0001:
				dup_a = true
				break
		if not dup_a:
			aim_bases.append(mp_a)
	var t_dup_s: float = float(sc_cfg.get("t_dup_s", 0.03))
	var ts_list: Array = []
	for off_v: Variant in t_offs:
		var tc: float = clampf(t0 + float(off_v), t0, t_bis)
		var dup := false
		for ex: Variant in ts_list:
			if absf(float(ex) - tc) < t_dup_s:
				dup = true
				break
		if not dup:
			ts_list.append(tc)
	if ts_list.is_empty():
		ts_list.append(clampf(sweep_t, t0, t_bis))
	var aims: Array = []
	var tier_offs: Array = cfg.get("tier_aim_offsets_yz_m", []) as Array if tier_z else []
	if not tier_offs.is_empty():
		for pair_v: Variant in tier_offs:
			var pair: Array = pair_v as Array
			var dy: float = float(pair[0])
			var dz: float = float(pair[1])
			for base_mp: Variant in aim_bases:
				var mp: Vector3 = base_mp as Vector3
				var cw := Vector3(mp.x, maxf(min_y, mp.y + dy), mp.z) + side_xz * dz
				aims.append([cw, z_inv * cw, dy, dz])
	else:
		for dz_v: Variant in dzs:
			var dz: float = float(dz_v)
			for dy_v: Variant in dys:
				var dy: float = float(dy_v)
				for base_mp: Variant in aim_bases:
					var mp: Vector3 = base_mp as Vector3
					var cw := Vector3(mp.x, maxf(min_y, mp.y + dy), mp.z) + side_xz * dz
					aims.append([cw, z_inv * cw, dy, dz])
	var tp_start: float = maxf(t_ab, t0 + probe_dt)
	var max_ts: float = t0
	for ts_v: Variant in ts_list:
		max_ts = maxf(max_ts, float(ts_v))
	var tp_ende_tol: float = float(cfg.get("tp_ende_tol_s", 0.005))
	var tp_list := PackedFloat32Array()
	var tp_c: float = tp_start
	while tp_c < max_ts - tp_ende_tol:
		tp_list.append(tp_c)
		tp_c += probe_dt
	var ts_poses: Array = []; ts_poses.resize(ts_list.size())
	var tp_poses: Array = []; tp_poses.resize(tp_list.size())
	var fast_pose_ok := false
	var sk_origin_base := Vector3.ZERO
	var sk_basis := Basis.IDENTITY
	var mi_basis := Basis.IDENTITY
	var mod_basis_inv := Basis.IDENTITY
	var stoss_fallback := Vector3.ZERO
	var ruhe_dir := Vector3.UP
	var stoss_neig_blend_s: float = float(cfg.get("stoss_neig_blend_s", 0.14))
	var neig_mitte_grad: float = float(sc_cfg.get("neig_mitte_grad", 90.0))
	var dir_min_m: float = float(sc_cfg.get("dir_min_m", 0.05))
	var max_yaw := 0.0
	var p_min_deg := 66.0
	var p_max_deg := 140.0
	var klinge_ab := _klinge_ab(_waffe_id())
	var stab_hoch := 0.0
	var ff_alt := Transform3D.IDENTITY
	var ff_seite := "r"
	var ff_welche := "stab"
	var ff_max_mass := 0.0
	var ff_w_skala := 1.0
	var ih := -1
	var kh_griff := Vector3.ZERO
	var kh_spitze := Vector3.ZERO
	var ff: SkeletonModifier3D = sk.get_node_or_null("FesteFaust") as SkeletonModifier3D if sk != null else null
	var sp_mod: SkeletonModifier3D = sk.get_node_or_null("SpeerNeigung") as SkeletonModifier3D if sk != null else null
	if sk != null and ff != null and sp_mod != null and String(ff.get("welche")) == "stab" and model != null:
		ih = sk.find_bone("hand_" + String(ff.get("seite")))
		var wn_ff: Node3D = ff.get("waffe") as Node3D
		var at_ff: BoneAttachment3D = wn_ff.get_parent() as BoneAttachment3D if wn_ff != null and wn_ff.get_parent() is BoneAttachment3D else null
		if ih >= 0 and int(ff.get("knochen")) == ih and at_ff != null and at_ff.bone_idx == ih:
			var kh: Dictionary = klinge_halt(at_ff)
			if not kh.is_empty():
				fast_pose_ok = true
				ff_seite = String(ff.get("seite"))
				ff_welche = String(ff.get("welche"))
				ff_alt = ff.get("alt") as Transform3D
				stab_hoch = 0.0
				ff_max_mass = float(ff.get("stab_max_mass"))
				ff_w_skala = float(ff.get("waffe_skala"))
				kh_griff = kh["griff"] as Vector3
				kh_spitze = kh["spitze"] as Vector3
				var sk_xf: Transform3D = sk.global_transform
				var mod_xf: Transform3D = model.global_transform
				sk_origin_base = sk_xf.origin + plan_pos_delta
				sk_basis = sk_xf.basis
				mi_basis = (sk_xf.affine_inverse() * mod_xf).basis
				mod_basis_inv = mod_xf.basis.orthonormalized().inverse()
				var sg_rad: float = deg_to_rad(float(sp_mod.get("stoss_grad")))
				stoss_fallback = Vector3(0.0, cos(sg_rad), sin(sg_rad))
				var rg_rad: float = deg_to_rad(float(sp_mod.get("grad")))
				ruhe_dir = Vector3(0.0, cos(rg_rad), sin(rg_rad))
				max_yaw = deg_to_rad(float(sp_mod.get("max_yaw_grad")))
				p_min_deg = float(sp_mod.get("tier_stoss_min")) if tier_z else float(sp_mod.get("stoss_min"))
				p_max_deg = float(sp_mod.get("tier_stoss_max")) if tier_z else float(sp_mod.get("stoss_max"))
	var topo := PackedInt32Array()
	var parents := PackedInt32Array()
	if sk != null:
		var nb: int = sk.get_bone_count()
		parents.resize(nb)
		var q_b: Array = Array(sk.get_parentless_bones())
		var qi: int = 0
		while qi < q_b.size():
			var bi: int = int(q_b[qi])
			qi += 1
			topo.append(bi)
			parents[bi] = sk.get_bone_parent(bi)
			for ch: int in sk.get_bone_children(bi):
				q_b.append(ch)
	return {
		"tier_z": tier_z, "mesh_ctx": mesh_ctx, "cfg": cfg, "sc_cfg": sc_cfg,
		"sk": sk, "topo": topo, "parents": parents, "rumpf": rumpf, "brust": brust, "pk_rumpf": pk_rumpf, "pk_meiden": pk_meiden, "has_meiden": not meiden_caps.is_empty(),
		"dir_xz": dir_xz, "base_pos": base_pos, "base_spd": base_spd, "t0": t0, "sweep_t": sweep_t,
		"soll_m": soll_m, "min_m": min_m, "max_m": max_m, "min_grazing": min_grazing, "tier_schr": tier_schr,
		"schaft_frei": schaft_frei, "schaft_r": schaft_r, "max_aus": max_aus, "w_step": w_step,
		"sh_puf": sh_puf, "meiden_frei": meiden_frei, "kern_min": kern_min, "kern_max": kern_max,
		"ziel_keys": ziel_keys, "meiden_keys": meiden_keys, "kopf_keys": kopf_keys,
		"aims": aims, "ts_list": ts_list, "tp_list": tp_list,
		"ts_poses": ts_poses, "tp_poses": tp_poses, "seeks": 0, "max_seeks_slice": 0, "max_mesh_slice": 0,
		"fast_pose_ok": fast_pose_ok, "sk_origin_base": sk_origin_base, "sk_basis": sk_basis,
		"mi_basis": mi_basis, "mod_basis_inv": mod_basis_inv, "stoss_fallback": stoss_fallback,
		"ruhe_dir": ruhe_dir, "stoss_neig_blend_s": stoss_neig_blend_s, "neig_mitte_grad": neig_mitte_grad, "dir_min_m": dir_min_m,
		"max_yaw": max_yaw, "p_min_deg": p_min_deg, "p_max_deg": p_max_deg,
		"klinge_ab": klinge_ab, "stab_hoch": stab_hoch, "ff_alt": ff_alt, "ff_seite": ff_seite,
		"ff_welche": ff_welche, "ff_max_mass": ff_max_mass, "ff_w_skala": ff_w_skala,
		"ih": ih, "kh_griff": kh_griff, "kh_spitze": kh_spitze,
		"w_try": 0.0, "aim_i": 0, "ts_i": 0, "w_jumped": false, "fast_w": not mesh_ctx.is_empty(), "fast_aim_lim": maxi(1, aim_bases.size()), "w_first_cap": INF, "best_sc": -INF, "best_w": INF, "best_ziel": false,
		"best_res": {"ok": false}, "best_cap_sc": -INF, "best_cap_res": {"ok": false}, "slices": 0, "total_us": 0,
	}


## Tastet einen einzelnen Animationszeitpunkt einmalig ab (ohne SpeerNeigung/FesteFaust) und speichert ihn im Array-Cache.
func _speer_pose_cache_fuellen(sk: Skeleton3D, t_val: float, st: Dictionary) -> Array:
	anim.seek(t_val, true, false)
	_speer_schichten_vor_faust(sk, st["topo"] as PackedInt32Array, st["parents"] as PackedInt32Array)
	var ih: int = int(st["ih"])
	var hb_xf: Transform3D = sk.get_bone_global_pose(ih)
	var t0_wf: Transform3D = Tragen.faust_waffe(sk, String(st["ff_seite"]), String(st["ff_welche"]))
	var ff_max_mass: float = float(st["ff_max_mass"])
	if ff_max_mass > 0.0:
		var cur_s: float = t0_wf.basis.x.length()
		if cur_s > ff_max_mass:
			t0_wf.basis = t0_wf.basis.orthonormalized() * ff_max_mass
	var ff_w_skala: float = float(st["ff_w_skala"])
	if ff_w_skala != 1.0:
		t0_wf.basis = t0_wf.basis.scaled(Vector3.ONE * ff_w_skala)
	var a0: Vector3 = t0_wf.basis.y.normalized()
	var ff_alt: Transform3D = st["ff_alt"] as Transform3D
	var sk_ob: Vector3 = st["sk_origin_base"] as Vector3
	var sk_b: Basis = st["sk_basis"] as Basis
	st["seeks"] = int(st["seeks"]) + 1
	return [hb_xf.origin, sk_ob + sk_b * hb_xf.origin, hb_xf * ff_alt.origin, t0_wf.origin - hb_xf.origin, a0, t0_wf.basis, t0_wf.basis * (st["kh_griff"] as Vector3), t0_wf.basis * (st["kh_spitze"] as Vector3)]


## Führt einen budgetierten Abschnitt der einheitlichen Speer-Planung aus (sowohl Zeit- als auch Seek-/Mesh-Schrittgrenze!).
func _speer_plan_schritt(st: Dictionary, budget_us: int, t_slice_us0: int) -> void:
	st["slices"] = int(st["slices"]) + 1
	var tier_z: bool = bool(st["tier_z"])
	var mesh_ctx: Dictionary = st["mesh_ctx"] as Dictionary
	var has_mesh: bool = not mesh_ctx.is_empty()
	var cfg: Dictionary = st["cfg"] as Dictionary
	var sc_cfg: Dictionary = st["sc_cfg"] as Dictionary
	var sk: Skeleton3D = st["sk"] as Skeleton3D
	var rumpf: Array = st["rumpf"] as Array
	var brust_st: Array = st.get("brust", rumpf) as Array
	var pk_rumpf: Dictionary = st["pk_rumpf"] as Dictionary
	var pk_meiden: Dictionary = st["pk_meiden"] as Dictionary
	var has_meiden: bool = bool(st["has_meiden"])
	var dir_xz: Vector3 = st["dir_xz"] as Vector3
	var base_pos: Vector3 = st["base_pos"] as Vector3
	var base_spd: float = float(st["base_spd"])
	var t0: float = float(st["t0"])
	var soll_m: float = float(st["soll_m"])
	var min_m: float = float(st["min_m"])
	var max_m: float = float(st["max_m"])
	var min_grazing: float = float(st["min_grazing"])
	var tier_schr: int = int(st["tier_schr"])
	var schaft_frei: float = float(st["schaft_frei"])
	var schaft_r: float = float(st["schaft_r"])
	var max_aus: float = float(st["max_aus"])
	var w_step: float = float(st["w_step"])
	var sh_puf: float = float(st["sh_puf"])
	var meiden_frei: float = float(st["meiden_frei"])
	var kern_min: float = float(st["kern_min"])
	var kern_max: float = float(st["kern_max"])
	var ziel_keys: Array = st["ziel_keys"] as Array
	var meiden_keys: Array = st["meiden_keys"] as Array
	var kopf_keys: Array = st["kopf_keys"] as Array
	var aims: Array = st["aims"] as Array
	var ts_list: Array = st["ts_list"] as Array
	var tp_list: PackedFloat32Array = st["tp_list"]
	var ts_poses: Array = st["ts_poses"] as Array
	var tp_poses: Array = st["tp_poses"] as Array
	var fast_pose_ok: bool = bool(st["fast_pose_ok"])
	var sk_origin_base: Vector3 = st["sk_origin_base"] as Vector3
	var sk_basis: Basis = st["sk_basis"] as Basis
	var mi_basis: Basis = st["mi_basis"] as Basis
	var mod_basis_inv: Basis = st["mod_basis_inv"] as Basis
	var stoss_fallback: Vector3 = st["stoss_fallback"] as Vector3
	var ruhe_dir: Vector3 = st["ruhe_dir"] as Vector3
	var stoss_neig_blend_s: float = float(st["stoss_neig_blend_s"])
	var neig_mitte_grad: float = float(st["neig_mitte_grad"])
	var dir_min_m: float = float(st["dir_min_m"])
	var max_yaw: float = float(st["max_yaw"])
	var p_min_deg: float = float(st["p_min_deg"])
	var p_max_deg: float = float(st["p_max_deg"])
	var klinge_ab: float = float(st["klinge_ab"])
	var stab_hoch: float = float(st["stab_hoch"])
	var kh_griff: Vector3 = st["kh_griff"] as Vector3
	var kh_spitze: Vector3 = st["kh_spitze"] as Vector3
	# Alle Score-Gewichte aus waffen_stopp.json (0 Magic Numbers im Code!)
	var w_kern_b: float = float(sc_cfg.get("kern_bonus", 0.45))
	var w_ziel_b: float = float(sc_cfg.get("ziel_bonus", 0.40))
	var w_meiden_m: float = float(sc_cfg.get("meiden_malus", 1.50))
	var w_kopf_m: float = float(sc_cfg.get("kopf_malus", 0.85))
	var w_graz_b: float = float(sc_cfg.get("grazing_bonus", 0.25))
	var w_graz_t: float = float(sc_cfg.get("grazing_target", 0.65))
	var w_shpuf_m: float = float(sc_cfg.get("shaft_puf_malus", 0.35))
	var w_w_m: float = float(sc_cfg.get("w_malus", 0.35))
	var w_dy_m: float = float(sc_cfg.get("dy_malus", 0.20))
	var w_dz_m: float = float(sc_cfg.get("dz_malus", 0.15))
	var w_pen_m: float = float(sc_cfg.get("pen_malus", 1.00))
	var w_sh_g: float = float(sc_cfg.get("shaft_gewicht", 0.50))
	var w_sh_cap: float = float(sc_cfg.get("shaft_cap_m", 0.12))
	var w_sh_extra: float = float(sc_cfg.get("shaft_track_extra_m", 0.005))
	var w_mok_b: float = float(sc_cfg.get("meiden_ok_bonus", 0.25))
	var w_mnah_m: float = float(sc_cfg.get("meiden_nah_malus", 0.15))
	var w_mdist_g: float = float(sc_cfg.get("meiden_dist_gewicht", 0.30))
	var w_mdist_cap: float = float(sc_cfg.get("meiden_dist_cap_m", 0.20))
	var plan_eps: float = float(sc_cfg.get("plan_eps", 0.00001))
	var w_eps: float = float(sc_cfg.get("w_eps", 0.0001))
	var w_best_tol: float = float(sc_cfg.get("w_best_tol_m", 0.001))
	var min_span_s: float = float(sc_cfg.get("min_span_s", 0.05))
	var ease_floor: float = float(sc_cfg.get("ease_floor", 0.01))
	var max_seeks_slice: int = maxi(1, int(cfg.get("plan_max_seeks_je_bild", 2)))
	var max_mesh_slice: int = maxi(1, int(cfg.get("plan_max_mesh_evals_je_bild", 1)))
	var max_sh_bonus: float = w_sh_g * w_sh_cap
	var max_meiden_b: float = (w_mok_b + w_mdist_g * w_mdist_cap) if has_meiden else 0.0
	var w_try: float = float(st["w_try"])
	var aim_i: int = int(st["aim_i"])
	var ts_i_cur: int = int(st.get("ts_i", 0))
	var w_jumped: bool = bool(st.get("w_jumped", false))
	var fast_w: bool = bool(st.get("fast_w", false))
	var fast_aim_lim: int = int(st.get("fast_aim_lim", aims.size()))
	var w_first_cap: float = float(st.get("w_first_cap", INF))
	var best_sc: float = float(st["best_sc"])
	var best_w: float = float(st["best_w"])
	var best_ziel: bool = bool(st["best_ziel"])
	var best_res: Dictionary = st["best_res"] as Dictionary
	var best_cap_sc: float = float(st.get("best_cap_sc", -INF))
	var best_cap_res: Dictionary = st.get("best_cap_res", {"ok": false}) as Dictionary
	var tp_ende_tol: float = float(cfg.get("tp_ende_tol_s", 0.005))
	var mesh_b_ant: float = float(cfg.get("plan_mesh_budget_anteil", 0.45))
	var t_restore: float = anim.current_animation_position if anim != null else t0
	var s_alt: Array = []
	var seek_started := false
	var gut_gefunden := false
	var fertig := false
	var slice_paused := false
	var seeks_this_slice := 0
	var mesh_evals_this_slice := 0
	var aims_n: int = aims.size()
	var ts_n: int = ts_list.size()
	var tp_n: int = tp_list.size()
	var track_sh: float = schaft_frei + maxf(sh_puf, w_sh_cap) + w_sh_extra
	var had_live_aim: bool = _stopp.has("speer_aim_z_lok")
	var old_live_aim: Variant = _stopp.get("speer_aim_z_lok", Vector3.ZERO)
	while w_try <= max_aus + w_eps:
		if best_ziel and w_try > best_w + w_step + w_best_tol:
			fertig = true
			break
		var w_shift: Vector3 = dir_xz * w_try
		var w_ub_base: float = w_ziel_b + w_graz_b + max_meiden_b - w_w_m * w_try
		if w_ub_base + w_kern_b + max_sh_bonus <= best_sc - plan_eps:
			fertig = true
			break
		while aim_i < (mini(maxi(2, fast_aim_lim), aims_n) if fast_w else aims_n):
			var aim_e: Array = aims[aim_i] as Array
			var cw: Vector3 = aim_e[0] as Vector3
			var z_lok: Vector3 = aim_e[1] as Vector3
			var dy: float = float(aim_e[2])
			var dz: float = float(aim_e[3])
			var base_ub: float = w_ub_base - w_dy_m * absf(dy) - w_dz_m * absf(dz)
			if base_ub + w_kern_b + max_sh_bonus > best_sc - plan_eps:
				if not fast_pose_ok:
					_stopp["speer_aim_z_lok"] = z_lok
				while ts_i_cur < (mini(2, ts_n) if fast_w else ts_n):
					var ts_i: int = ts_i_cur
					var ts: float = float(ts_list[ts_i])
					var blend_u_ts: float = clampf(ts / maxf(stoss_neig_blend_s, ease_floor), 0.0, 1.0)
					var blend_e_ts: float = blend_u_ts * blend_u_ts * (3.0 - 2.0 * blend_u_ts)
					var pts: Array
					if fast_pose_ok:
						var ps_ts: Variant = ts_poses[ts_i]
						if ps_ts == null:
							if budget_us > 0 and seeks_this_slice >= max_seeks_slice:
								slice_paused = true
								break
							if not seek_started:
								seek_started = true
								s_alt = _schichten_sichern(sk) if sk else []
								_in_schichten += 1
								anim.play(schlag_name, 0.0, 0.0)
							ps_ts = _speer_pose_cache_fuellen(sk, ts, st)
							ts_poses[ts_i] = ps_ts
							seeks_this_slice += 1
							if not w_jumped and w_try < w_eps and ts_i == 0 and not bool(best_res.get("ok", false)):
								var pts_j: Array = _speer_punkte_aus_pose(ps_ts as Array, cw, Vector3.ZERO, sk_origin_base, sk_basis, mi_basis, mod_basis_inv, stoss_fallback, ruhe_dir, blend_e_ts, max_yaw, p_min_deg, p_max_deg, neig_mitte_grad, dir_min_m, klinge_ab, stab_hoch, kh_griff, kh_spitze)
								if pts_j.size() == 3:
									var tp_j: Vector3 = pts_j[2] as Vector3
									var best_gap_j: float = INF
									for c_j: Array in brust_st:
										var ctr_j: Vector3 = 0.5 * ((c_j[0] as Vector3) + (c_j[1] as Vector3))
										var r_j: float = float(c_j[4]) if c_j.size() > 4 else float(c_j[2])
										var dj: float = Vector2(ctr_j.x - tp_j.x, ctr_j.z - tp_j.z).length() - r_j
										if dj < best_gap_j:
											best_gap_j = dj
									if best_gap_j < INF and best_gap_j > w_step * 2.0:
										w_try = maxf(0.0, floorf((best_gap_j - w_step) / w_step) * w_step)
										w_shift = dir_xz * w_try
										w_ub_base = w_ziel_b + w_graz_b + max_meiden_b - w_w_m * w_try
										base_ub = w_ub_base - w_dy_m * absf(dy) - w_dz_m * absf(dz)
										w_jumped = true
							if budget_us > 0 and (Time.get_ticks_usec() - t_slice_us0) >= budget_us:
								slice_paused = true
								break
						pts = _speer_punkte_aus_pose(ps_ts as Array, cw, w_shift, sk_origin_base, sk_basis, mi_basis, mod_basis_inv, stoss_fallback, ruhe_dir, blend_e_ts, max_yaw, p_min_deg, p_max_deg, neig_mitte_grad, dir_min_m, klinge_ab, stab_hoch, kh_griff, kh_spitze)
					else:
						if not seek_started:
							seek_started = true
							s_alt = _schichten_sichern(sk) if sk else []
							_in_schichten += 1
							anim.play(schlag_name, 0.0, 0.0)
						position = base_pos + w_shift
						anim.seek(ts, true, false)
						if sk:
							_schichten_anwenden(sk)
						pts = _speer_punkte_live()
					if pts.size() != 3:
						ts_i_cur += 1
						continue
					var ein_cap: Array = _speer_klinge_eintritt_fast(pts[1] as Vector3, pts[2] as Vector3, pk_rumpf) if fast_pose_ok else _speer_klinge_eintritt(pts[1] as Vector3, pts[2] as Vector3, rumpf, tier_schr)
					if float(ein_cap[0]) < 0.0:
						ts_i_cur += 1
						continue
					if w_try < w_first_cap:
						w_first_cap = w_try
					var d_sh_cap: float = _speer_luecke_fast(pts[0] as Vector3, pts[1] as Vector3, schaft_r, pk_rumpf, schaft_frei, track_sh) if not has_mesh else (schaft_frei + sh_puf)
					if not has_mesh and d_sh_cap < schaft_frei:
						ts_i_cur += 1
						continue
					var pen: float = float(ein_cap[0])
					var hit_nm: String = String(ein_cap[2])
					if has_mesh:
						var h_cap_l: String = hit_nm.to_lower()
						var cap_ziel := false
						for zk_c: Variant in ziel_keys:
							if h_cap_l.contains(String(zk_c)):
								cap_ziel = true
								break
						var cap_sc: float = (w_ziel_b if cap_ziel else 0.0) - w_w_m * w_try - w_dy_m * absf(dy) - w_dz_m * absf(dz) - w_pen_m * absf(pen - soll_m)
						if cap_sc > best_cap_sc:
							best_cap_sc = cap_sc
							best_cap_res = {"ok": true, "t": ts, "w": w_try, "pen": pen, "d_sh": d_sh_cap, "hit": hit_nm, "aim_z_lok": z_lok}
					var eff_pen := pen
					var eff_sh := d_sh_cap
					var eff_pts: Array = pts
					var min_sh_pfad := d_sh_cap
					var eff_graz := 0.5
					var eff_min_loc := min_m
					var eff_soll_loc := soll_m
					var eff_max_loc := max_m
					var eff_mesh_ok := not has_mesh
					var ansatz_frei := true
					var span: float = maxf(ts - t0, min_span_s)
					# Bei echtem Netz-Test sind die tp-Seeks toter Aufwand (Schaft & Tiefe werden exakt am Netz geprüft).
					var frueh_halt := false
					if not has_mesh:
						for tp_i: int in tp_n:
							var tp: float = tp_list[tp_i]
							if tp >= ts - tp_ende_tol:
								break
							var u: float = clampf((tp - t0) / span, 0.0, 1.0)
							var ease_u: float = u * u * (3.0 - 2.0 * u)
							var wp_shift: Vector3 = dir_xz * (w_try * ease_u)
							var blend_u_tp: float = clampf(tp / maxf(stoss_neig_blend_s, ease_floor), 0.0, 1.0)
							var blend_e_tp: float = blend_u_tp * blend_u_tp * (3.0 - 2.0 * blend_u_tp)
							var p_u: Array
							if fast_pose_ok:
								var ps_tp: Variant = tp_poses[tp_i]
								if ps_tp == null:
									if budget_us > 0 and seeks_this_slice >= max_seeks_slice:
										slice_paused = true
										break
									if not seek_started:
										seek_started = true
										s_alt = _schichten_sichern(sk) if sk else []
										_in_schichten += 1
										anim.play(schlag_name, 0.0, 0.0)
									ps_tp = _speer_pose_cache_fuellen(sk, tp, st)
									tp_poses[tp_i] = ps_tp
									seeks_this_slice += 1
								p_u = _speer_punkte_aus_pose(ps_tp as Array, cw, wp_shift, sk_origin_base, sk_basis, mi_basis, mod_basis_inv, stoss_fallback, ruhe_dir, blend_e_tp, max_yaw, p_min_deg, p_max_deg, neig_mitte_grad, dir_min_m, klinge_ab, stab_hoch, kh_griff, kh_spitze)
							else:
								if not seek_started:
									seek_started = true
									s_alt = _schichten_sichern(sk) if sk else []
									_in_schichten += 1
									anim.play(schlag_name, 0.0, 0.0)
								position = base_pos + wp_shift
								anim.seek(tp, true, false)
								if sk:
									_schichten_anwenden(sk)
								p_u = _speer_punkte_live()
							if p_u.size() == 3:
								var d_su: float = _speer_luecke_fast(p_u[0] as Vector3, p_u[1] as Vector3, schaft_r, pk_rumpf, schaft_frei, track_sh)
								min_sh_pfad = d_su if tp_i == 0 else minf(min_sh_pfad, d_su)
								if d_su < schaft_frei:
									ansatz_frei = false
									break
								var e_u: Array = _speer_klinge_eintritt_fast(p_u[1] as Vector3, p_u[2] as Vector3, pk_rumpf) if fast_pose_ok else _speer_klinge_eintritt(p_u[1] as Vector3, p_u[2] as Vector3, rumpf, tier_schr)
								if float(e_u[0]) >= soll_m:
									eff_pen = float(e_u[0])
									eff_pts = p_u
									hit_nm = String(e_u[2])
									frueh_halt = true
									break
					if slice_paused:
						break
					if not ansatz_frei:
						ts_i_cur += 1
						continue
					if has_mesh:
						var el_us: int = Time.get_ticks_usec() - t_slice_us0
						if budget_us > 0 and (mesh_evals_this_slice >= max_mesh_slice or el_us >= budget_us or (mesh_evals_this_slice >= 1 and el_us >= int(budget_us * mesh_b_ant))):
							slice_paused = true
							break
						mesh_evals_this_slice += 1
						mesh_ctx["cold_budget"] = int(cfg.get("plan_cold_verts_je_bild", 350)) if budget_us > 0 else -1
						mesh_ctx["cold_used"] = 0
						# Nur Endpose ts prüfen (ohne teuren Schaft-Scan bis Klinge, Winkel & Tiefe am Netz passen!)
						eff_pts = pts
						var mr: Dictionary = _speer_mesh_strahl_ctx(mesh_ctx, pts[0] as Vector3, pts[1] as Vector3, pts[2] as Vector3, cfg, false)
						if bool(mesh_ctx.get("cold_aborted", false)):
							mesh_ctx["cold_budget"] = -1
							slice_paused = true
							break
						if not bool(mr["hit"]):
							mesh_ctx["cold_budget"] = -1
							ts_i_cur += 1
							continue
						var graz_m: float = float(mr["grazing"])
						if graz_m < min_grazing:
							mesh_ctx["cold_budget"] = -1
							ts_i_cur += 1
							continue
						var tg: Array = _speer_tiefe_grenzen(tier_z, float(mr["chord_m"]), cfg)
						eff_min_loc = float(tg[0])
						eff_soll_loc = float(tg[1])
						eff_max_loc = float(tg[2])
						var pen_m: float = float(mr["pen_m"])
						var sh_gp: Vector3 = pts[0] as Vector3
						var sh_bp: Vector3 = pts[1] as Vector3
						if (not bool(mr["tip_in"]) or bool(mr["through"]) or pen_m > eff_max_loc) and pen_m > eff_max_loc and float(mr["chord_m"]) >= eff_min_loc:
							# Klinge trifft das Netz sauber und drang bis ts bereits über eff_max_loc ein -> _stopp_suche stoppt vorher bei eff_soll_loc!
							var bl_dir: Vector3 = ((pts[2] as Vector3) - sh_bp).normalized()
							var pull_d: float = maxf(0.0, pen_m - eff_soll_loc)
							sh_gp -= bl_dir * pull_d
							sh_bp -= bl_dir * pull_d
							pen_m = eff_soll_loc
						elif not bool(mr["tip_in"]) or bool(mr["through"]) or pen_m < eff_min_loc or pen_m > eff_max_loc:
							mesh_ctx["cold_budget"] = -1
							ts_i_cur += 1
							continue
						var sh_m: float = _speer_mesh_shaft_min_ctx(mesh_ctx, sh_gp, sh_bp, cfg)
						var sh_aborted: bool = bool(mesh_ctx.get("cold_aborted", false))
						mesh_ctx["cold_budget"] = -1
						if sh_aborted:
							slice_paused = true
							break
						if sh_m < schaft_frei:
							ts_i_cur += 1
							continue
						eff_pen = pen_m
						eff_sh = sh_m
						min_sh_pfad = sh_m
						hit_nm = String(mr["hit_bone"])
						eff_graz = graz_m
						eff_mesh_ok = true
					else:
						if eff_pen < min_m or eff_pen > max_m:
							ts_i_cur += 1
							continue
					if not eff_mesh_ok:
						ts_i_cur += 1
						continue
					var hnm: String = hit_nm.to_lower()
					var ist_ziel := false
					for zk: Variant in ziel_keys:
						if hnm.contains(String(zk)):
							ist_ziel = true
							break
					var ist_meiden := false
					for mk: Variant in meiden_keys:
						if hnm.contains(String(mk)):
							ist_meiden = true
							break
					var ist_kopf := false
					for kk: Variant in kopf_keys:
						if hnm.contains(String(kk)):
							ist_kopf = true
							break
					var im_kern: bool = eff_pen >= maxf(eff_min_loc, kern_min if eff_max_loc >= kern_min else eff_min_loc) and eff_pen <= minf(eff_max_loc, kern_max if eff_max_loc >= kern_min else eff_max_loc) and min_sh_pfad >= schaft_frei + sh_puf
					var graz_term: float = w_graz_b * clampf(eff_graz / maxf(w_graz_t, ease_floor), 0.0, 1.0)
					var pre_sc: float = (w_kern_b if im_kern else 0.0) \
						+ (w_ziel_b if ist_ziel else 0.0) - (w_meiden_m if ist_meiden else 0.0) - (w_kopf_m if ist_kopf else 0.0) \
						+ graz_term - (w_shpuf_m if min_sh_pfad < schaft_frei + sh_puf else 0.0) \
						- w_w_m * w_try - w_dy_m * absf(dy) - w_dz_m * absf(dz) \
						- w_pen_m * absf(eff_pen - eff_soll_loc) + w_sh_g * minf(min_sh_pfad - schaft_frei, w_sh_cap)
					if pre_sc + max_meiden_b <= best_sc - plan_eps:
						ts_i_cur += 1
						continue
					var d_meiden: float = _speer_luecke_fast(eff_pts[0] as Vector3, eff_pts[2] as Vector3, schaft_r, pk_meiden) if has_meiden else 1.0
					var meiden_ok: bool = not has_meiden or d_meiden >= meiden_frei
					var meiden_bonus: float = ((w_mok_b if meiden_ok else -w_mnah_m) + w_mdist_g * minf(d_meiden, w_mdist_cap)) if has_meiden else 0.0
					var sc: float = pre_sc + meiden_bonus
					if sc > best_sc:
						best_sc = sc
						if (ist_ziel and not ist_meiden and not ist_kopf) or (not ist_meiden and not ist_kopf and eff_pen >= min_m and min_sh_pfad >= schaft_frei + sh_puf):
							best_ziel = true
							best_w = minf(best_w, w_try)
						best_res = {"ok": true, "t": ts, "w": w_try, "pen": eff_pen, "d_sh": eff_sh, "hit": hit_nm, "aim_z_lok": z_lok, "grazing": eff_graz}
						if fast_w:
							fast_w = false
						if im_kern and ist_ziel and not ist_meiden and not ist_kopf and eff_graz >= min_grazing:
							gut_gefunden = true
							ts_i_cur += 1
							break
					ts_i_cur += 1
				if slice_paused:
					break
			if gut_gefunden:
				fertig = true
				break
			ts_i_cur = 0
			aim_i += 1
			if budget_us > 0 and (Time.get_ticks_usec() - t_slice_us0) >= budget_us:
				break
		if fertig or slice_paused:
			break
		var eff_aim_lim: int = mini(maxi(2, fast_aim_lim), aims_n) if fast_w else aims_n
		if aim_i < eff_aim_lim:
			break
		aim_i = 0
		ts_i_cur = 0
		w_try += w_step
		if fast_w and not bool(best_res.get("ok", false)) and w_try > max_aus + w_eps and w_first_cap <= max_aus + w_eps:
			fast_w = false
			w_try = w_first_cap
		if budget_us > 0 and (Time.get_ticks_usec() - t_slice_us0) >= budget_us:
			break
	if w_try > max_aus + w_eps:
		fertig = true
	if seek_started:
		if not fast_pose_ok:
			position = base_pos
		anim.play(schlag_name, 0.0, base_spd)
		anim.seek(t_restore, true, false)
		if sk:
			_schichten_zurueck(sk, s_alt)
		_in_schichten -= 1
	if had_live_aim:
		_stopp["speer_aim_z_lok"] = old_live_aim
	else:
		_stopp.erase("speer_aim_z_lok")
	st["w_try"] = w_try
	st["aim_i"] = aim_i
	st["ts_i"] = ts_i_cur
	st["w_jumped"] = w_jumped
	st["fast_w"] = fast_w
	st["w_first_cap"] = w_first_cap
	st["best_sc"] = best_sc
	st["best_w"] = best_w
	st["best_ziel"] = best_ziel
	st["best_res"] = best_res
	st["best_cap_sc"] = best_cap_sc
	st["best_cap_res"] = best_cap_res
	st["max_seeks_slice"] = maxi(int(st["max_seeks_slice"]), seeks_this_slice)
	st["max_mesh_slice"] = maxi(int(st["max_mesh_slice"]), mesh_evals_this_slice)
	var slice_us: int = Time.get_ticks_usec() - t_slice_us0
	st["total_us"] = int(st["total_us"]) + slice_us
	_stopp["speer_plan_ms"] = float(slice_us) / 1000.0
	_stopp["speer_plan_seeks_max"] = int(st["max_seeks_slice"])
	_stopp["speer_plan_mesh_max"] = int(st["max_mesh_slice"])
	_stopp["speer_plan_slices"] = int(st["slices"])
	var aim_freeze: bool = had_live_aim and float(_stopp.get("uhr", -99.0)) >= -float(cfg.get("plan_ab_vor_s", 0.24))
	if not fertig:
		if bool(best_res.get("ok", false)) and not aim_freeze:
			# Zwischenergebnis sofort bereitstellen, aber mitten im Stoß (nach ab_s) nie mehr die Zielhöhe wegreißen!
			_stopp["speer_dir"] = dir_xz
			_stopp["speer_need_m"] = clampf(float(best_res["w"]), 0.0, max_aus)
			_stopp["speer_peak_t"] = float(best_res["t"])
			_stopp["speer_t0"] = t0
			_stopp["speer_aim_z_lok"] = best_res["aim_z_lok"]
			_stopp["speer_fallback_aktiv"] = false
		return
	_stopp.erase("speer_plan_st")
	_stopp["speer_planned"] = true
	var best_t: float = float(st["sweep_t"])
	var need: float = 0.0
	if bool(best_res.get("ok", false)):
		best_t = float(best_res["t"])
		need = clampf(float(best_res["w"]), 0.0, max_aus)
		_stopp["speer_aim_z_lok"] = best_res["aim_z_lok"]
		_stopp["speer_fallback_aktiv"] = false
	elif bool(best_cap_res.get("ok", false)):
		best_t = float(best_cap_res["t"])
		need = clampf(float(best_cap_res["w"]), 0.0, max_aus)
		_stopp["speer_aim_z_lok"] = best_cap_res["aim_z_lok"]
		_stopp["speer_fallback_aktiv"] = true
	_stopp["speer_dir"] = dir_xz
	_stopp["speer_need_m"] = need
	_stopp["speer_peak_t"] = best_t
	_stopp["speer_t0"] = t0
	if OS.get_environment("MESS") != "":
		var tot_ms: float = float(st["total_us"]) / 1000.0
		if bool(best_res.get("ok", false)):
			print("SPEER_PLAN_OK %s t=%.3f w=%.2f pen=%.1fcm('%s' g=%.2f) sh=%.1fcm (%.2f ms total, %.2f ms last, seeks=%d/%d, mesh=%d, slices=%d)" % [schlag_name, float(best_res["t"]), float(best_res["w"]), float(best_res["pen"]) * 100.0, String(best_res["hit"]), float(best_res.get("grazing", 0.0)), float(best_res["d_sh"]) * 100.0, tot_ms, float(_stopp["speer_plan_ms"]), int(st["seeks"]), int(st["max_seeks_slice"]), int(st["max_mesh_slice"]), int(st["slices"])])
		else:
			print("SPEER_PLAN_FAIL %s (%.2f ms total, %.2f ms last, seeks=%d/%d, mesh=%d, slices=%d)" % [schlag_name, tot_ms, float(_stopp["speer_plan_ms"]), int(st["seeks"]), int(st["max_seeks_slice"]), int(st["max_mesh_slice"]), int(st["slices"])])


## woran die Waffe hält, als [Kapseln, Zahl der Schildkapseln vorn]: der Körper, davor beim Schild der Schild, bei der Parade die Waffe.
## Beim Schild ohne die Arme: der Schildarm liegt an ihm, die Waffe hielte sonst am Arm statt am Schild
func _stopp_objekte() -> Array:
	var z: Variant = _stopp["ziel"]
	if _ist_speer_treffer():
		return [_speer_rumpf_kapseln_von(z, false), 0]
	var vorn: Array = z.schild_kapseln() if _stopp["anlass"] == "schild" else []
	var n := vorn.size()
	if _stopp["anlass"] == "parade":
		vorn = z._waffe_kapseln(true)
	return [vorn + (z._koerper_ohne_arme() if n > 0 else z.koerper()), n]


static func _arm_oder_finger(nm: String) -> bool:
	var nl := nm.to_lower()
	if nl.contains("arm") or nl.contains("hand") or (nl.contains("fo") and nl.contains("-wr")):
		return true
	for w: String in FINGER_TEILE:
		if nl.contains(w):
			return true
	return false


## koerper() ohne Arme und Hände
func _koerper_ohne_arme() -> Array:
	var ks: Array = koerper()
	var out := []
	for i in ks.size():
		var nm := String(ks[i][3]) if ks[i].size() > 3 else (String(MENSCH_KAPSELN[i][0]) if ks.size() == MENSCH_KAPSELN.size() else "")
		if not _arm_oder_finger(nm):
			out.append(ks[i])
	return out


## kleinster Abstand (m) der Waffe zu [wogegen]; geht sie durch die Scheibe des Schilds (die ersten zwei Kapseln sind ihr Kreuz), -INF
static func _stopp_luecke(waffe: Array, wogegen: Array, schild_n: int) -> float:
	var nah := INF
	for w: Array in waffe:
		if schild_n >= 2:
			var mitte: Vector3 = 0.5 * (wogegen[0][0] + wogegen[0][1])
			var quer: Vector3 = (wogegen[0][1] - wogegen[0][0]).cross(wogegen[1][1] - wogegen[1][0])
			var q: Variant = Plane(quer.normalized(), mitte).intersects_segment(w[0], w[1]) if quer.length() > 0.0001 else null
			if q != null and (q as Vector3).distance_to(mitte) <= 0.5 * (wogegen[0][0] as Vector3).distance_to(wogegen[0][1]):
				return -INF
		for k: Array in wogegen:
			var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(w[0], w[1], k[0], k[1])
			nah = minf(nah, pq[0].distance_to(pq[1]) - float(w[2]) - float(k[2]))
	return nah


## Kapseln [a] auf dem Weg nach [b] beim Anteil [g], um [v] verschoben
static func _stopp_zwischen(a: Array, b: Array, g: float, v := Vector3.ZERO) -> Array:
	if a.size() != b.size():     # eine Waffe kam dazu oder fiel weg: ohne Zwischenstellung
		a = b
	var out := []
	for i in b.size():
		out.append([(a[i][0] as Vector3).lerp(b[i][0], g) + v, (a[i][1] as Vector3).lerp(b[i][1], g) + v, b[i][2]])
	return out


## das Ziel steht mit, solange die Waffe an ihm hält (sonst bewegt es sich in sie hinein: Grak 21.12., 4 auf 9 cm)
func _ziel_halt() -> void:
	var z: Variant = _stopp["ziel"]
	if not z.down and z.anim != null and z.anim.is_playing():
		_stopp["ziel_halt"] = String(z.anim.current_animation)
		z.anim.pause()
	if not z.down and z.tween != null and z.tween.is_running() and _stopp.get("ziel_tween", null) == null:
		if _ist_speer_treffer() or String(_stopp.get("ziel_halt", "")).begins_with("Drehen"):
			_stopp["ziel_tween"] = z.tween
			z.tween.pause()
	if _ist_speer_treffer() and not z.down and not bool(_stopp.get("ziel_shake_halt", false)) and "_speer_halt_ziel_aktiv" in z:
		z._speer_halt_ziel_aktiv += 1
		_stopp["ziel_shake_halt"] = true


## ein mit angehaltenes Ziel läuft weiter, wo es angehalten hat, nur wenn es noch steht und noch dieselbe Bewegung hat
func _ziel_weiter() -> void:
	var nm := String(_stopp.get("ziel_halt", ""))
	var z: Variant = _stopp.get("ziel", null)
	if bool(_stopp.get("ziel_shake_halt", false)):
		_stopp.erase("ziel_shake_halt")
		if z != null and is_instance_valid(z) and "_speer_halt_ziel_aktiv" in z:
			z._speer_halt_ziel_aktiv = maxi(0, int(z._speer_halt_ziel_aktiv) - 1)
	var zt: Variant = _stopp.get("ziel_tween", null)
	_stopp.erase("ziel_tween")
	if zt is Tween and (zt as Tween).is_valid() and not (zt as Tween).is_running() and z != null and is_instance_valid(z) and not z.down:
		(zt as Tween).play()
	if nm == "":
		return
	_stopp["ziel_halt"] = ""
	if z != null and is_instance_valid(z) and not z.down and z.anim != null and not z.anim.is_playing() and String(z.anim.assigned_animation) == nm:
		z.anim.play()


## Speer-Halt & gerades Herausziehen: eigenen Tween (Vorstoß, rotation:y, Rückweg) pausieren, damit nichts die Klinge seitlich zieht oder unterbricht.
func _speer_self_pause() -> void:
	if tween != null and tween.is_valid() and tween.is_running() and not bool(_stopp.get("speer_self_tween_paused", false)):
		tween.pause()
		_stopp["speer_self_tween_paused"] = true


func _speer_self_resume() -> void:
	if bool(_stopp.get("speer_self_tween_paused", false)):
		_stopp.erase("speer_self_tween_paused")
		if not down and tween != null and tween.is_valid() and not tween.is_running():
			tween.play()


## Ende des Stopps
func _stopp_ende() -> void:
	_speer_self_resume()
	if _vor_aktiv:
		_vor_halt_lock = false
		_speer_akt_off = Vector3.ZERO
	elif _stopp.has("speer_off"):
		_speer_ausgleich_setzen(Vector3.ZERO)
	if down or liegt_lage != "" or not _ist_speer() or _speer_aufricht_dur <= 0.0:
		_speer_arm_von.clear()
		_speer_arm_last.clear()
		var sk_e := _find(model, "Skeleton3D") as Skeleton3D if model else null
		var ff_e := sk_e.get_node_or_null("FesteFaust") as SkeletonModifier3D if sk_e != null else null
		if ff_e != null:
			ff_e.set("stab_griff_hoch_m", 0.0)
	_blut_ohne_kontakt()
	_blut_cb.clear()
	_kontakt_feuern()
	_ziel_weiter()
	_stopp = {}


## Grober Ersatzausgleich, wenn ab_s erreicht ist bevor der Mesh-Planer fertig wurde (nie need=0.0 bei klarer Lücke!).
func _speer_plan_fallback(sp_cfg: Dictionary) -> void:
	if bool(_stopp.get("speer_fallback_aktiv", false)):
		return
	var st_v: Variant = _stopp.get("speer_plan_st", null)
	if st_v is Dictionary:
		var st_f: Dictionary = st_v as Dictionary
		var b_res: Dictionary = st_f.get("best_res", {}) as Dictionary
		if bool(b_res.get("ok", false)):
			_stopp["speer_dir"] = st_f["dir_xz"]
			_stopp["speer_need_m"] = clampf(float(b_res["w"]), 0.0, float(st_f.get("max_aus", 1.0)))
			_stopp["speer_peak_t"] = float(b_res["t"])
			_stopp["speer_t0"] = float(st_f["t0"])
			_stopp["speer_aim_z_lok"] = b_res["aim_z_lok"]
			_stopp["speer_fallback_aktiv"] = false
			return
		var b_cap: Dictionary = st_f.get("best_cap_res", {}) as Dictionary
		var max_aus_fb: float = minf(float(st_f.get("max_aus", 1.0)), float(sp_cfg.get("tier_plan_fallback_max_aus_m", 0.60)))
		if bool(b_cap.get("ok", false)):
			_stopp["speer_dir"] = st_f["dir_xz"]
			_stopp["speer_need_m"] = clampf(float(b_cap["w"]), 0.0, max_aus_fb)
			_stopp["speer_peak_t"] = float(b_cap["t"])
			_stopp["speer_t0"] = float(st_f["t0"])
			_stopp["speer_aim_z_lok"] = b_cap["aim_z_lok"]
			_stopp["speer_fallback_aktiv"] = true
			return
		var brust_f: Array = st_f.get("brust", []) as Array
		if not brust_f.is_empty():
			var pts_f: Array = _speer_punkte_live()
			var z_f: Variant = _stopp.get("ziel", null)
			if pts_f.size() == 3 and z_f != null and is_instance_valid(z_f):
				var sum_b := Vector3.ZERO
				var max_r := 0.0
				for cf: Array in brust_f:
					sum_b += 0.5 * ((cf[0] as Vector3) + (cf[1] as Vector3))
					max_r = maxf(max_r, float(cf[4]) if cf.size() > 4 else float(cf[2]))
				var b_ctr: Vector3 = sum_b / float(brust_f.size())
				var dir_f: Vector3 = st_f["dir_xz"] as Vector3
				var tip_f: Vector3 = pts_f[2] as Vector3
				var gap_f: float = (b_ctr - tip_f).dot(dir_f) - max_r + float(sp_cfg.get("fallback_eindring_puffer_m", 0.04))
				if gap_f > 0.0:
					_stopp["speer_dir"] = dir_f
					_stopp["speer_need_m"] = clampf(gap_f, 0.0, max_aus_fb)
					_stopp["speer_peak_t"] = float(st_f["sweep_t"])
					_stopp["speer_t0"] = float(st_f["t0"])
					_stopp["speer_aim_z_lok"] = (z_f as Node3D).global_transform.affine_inverse() * b_ctr
					_stopp["speer_fallback_aktiv"] = true


func _stopp_bild(dt: float) -> void:
	var r: Dictionary = _stopp["regel"]
	_stopp["uhr"] += dt
	var in_auszug: bool = String(_stopp.get("speer_z_phase", "")) == "auszug"
	var self_paused: bool = bool(_stopp.get("speer_self_tween_paused", false))
	if down or not is_instance_valid(_stopp["ziel"]) or (not lunging() and not in_auszug and not self_paused):
		_stopp_ende()
		return
	_blut_bild(dt)
	# steht die Waffe am Halt, ohne dass das Bild eine Berührung zeigt: Blut, Zucken und Zahl zum Soll-Aufschlag, frühestens im Bild
	# nach dem Halt und nach _blut_bild (gemessen 24.12., Goblin Hieb3: die Berührung im Schwung kommt ein Bild nach dem Halt)
	if _stopp["phase"] != "suche" and float(_stopp["uhr"]) >= 0.0:
		_blut_ohne_kontakt()
	if _stopp["phase"] == "suche":
		var sp_ab_s: float = float(r["ab_s"])
		if _ist_speer_treffer():
			var sp_cfg_b: Dictionary = _speer_stich_cfg()
			sp_ab_s = minf(sp_ab_s, -float(sp_cfg_b.get("plan_ab_vor_s", 0.28)))
			var z_rep: Variant = _stopp.get("ziel", null)
			# F2: Wenn sich das Ziel seit Planungsbeginn merklich bewegt hat (vor ab_s), einmal frisch umplanen (weiter streng budgetiert!)
			if bool(_stopp.get("speer_planned", false)) and z_rep != null and is_instance_valid(z_rep) and float(_stopp["uhr"]) < sp_ab_s and not bool(_stopp.get("speer_replanned", false)):
				var z_move: float = ((z_rep as Node3D).global_position - (_stopp.get("speer_z_plan_pos", (z_rep as Node3D).global_position) as Vector3)).length()
				if z_move > float(sp_cfg_b.get("z_move_replan_m", 0.05)):
					_stopp["speer_planned"] = false
					_stopp["speer_replanned"] = true
					_stopp.erase("speer_plan_st")
			if not bool(_stopp.get("speer_planned", false)):
				var budget_ms: float = float(sp_cfg_b.get("plan_budget_ms", sp_cfg_b.get("tier_plan_budget_ms", 2.0)))
				var budget_us: int = maxi(1, roundi(budget_ms * 1000.0))
				# Früher anfangen + strikte Zeit-/Schrittgrenze in JEDEM Bild (auch schon vor Start von schlag_name -> Prep/Vorwärmen!)
				_speer_ausgleich_planen(budget_us)
			var st_chk_b: Dictionary = _stopp.get("speer_plan_st", {}) as Dictionary
			var has_mesh_br: bool = bool((st_chk_b.get("best_res", {}) as Dictionary).get("ok", false))
			if not bool(_stopp.get("speer_planned", false)) and not has_mesh_br and float(_stopp["uhr"]) >= sp_ab_s and float(_stopp.get("speer_need_m", 0.0)) <= 0.001:
				_speer_plan_fallback(sp_cfg_b)
			if String(anim.current_animation) == schlag_name:
				var sp_need: float = float(_stopp.get("speer_need_m", 0.0))
				if sp_need > 0.001:
					var sp_t0: float = float(_stopp.get("speer_t0", 0.0))
					var sp_peak_def: float = float(sp_cfg_b.get("plan_peak_off_s", 0.35))
					var sp_peak: float = float(_stopp.get("speer_peak_t", sp_t0 + sp_peak_def))
					var sp_span: float = maxf(sp_peak - sp_t0, float((sp_cfg_b.get("speer_score", {}) as Dictionary).get("min_span_s", 0.05)))
					var sp_u: float = clampf((float(anim.current_animation_position) - sp_t0) / sp_span, 0.0, 1.0)
					var sp_ease: float = sp_u * sp_u * (3.0 - 2.0 * sp_u)
					_speer_ausgleich_setzen((_stopp.get("speer_dir", Vector3.ZERO) as Vector3) * (sp_need * sp_ease))
		if _stopp["uhr"] > float(r["bis_s"]):
			_stopp_ende()
		elif _stopp["uhr"] >= sp_ab_s and String(anim.current_animation) == schlag_name:
			_stopp_suche(dt, r)
			_blut_vorbei()
		else:
			_stopp["ort"] = position
			_stopp["alt"] = []
		return
	if _stopp["phase"] == "zurueck" and String(_stopp.get("speer_z_phase", "")) == "auszug":
		_stopp["rest"] -= dt
		var a_ges: float = maxf(float(_stopp.get("speer_auszug_ges", 0.24)), 0.01)
		var a_u: float = clampf(1.0 - float(_stopp["rest"]) / a_ges, 0.0, 1.0)
		var a_e: float = a_u * a_u * (3.0 - 2.0 * a_u)
		var h0: float = float(_stopp.get("speer_auszug_start_h", 0.0))
		var a_len: float = float(_stopp.get("speer_auszug_len", 0.16))
		var h_now: float = h0 - a_len * a_e
		_stopp["speer_akt_hoch"] = h_now
		var sk_a := _find(model, "Skeleton3D") as Skeleton3D if model else null
		var ff_a := sk_a.get_node_or_null("FesteFaust") as SkeletonModifier3D if sk_a != null else null
		if ff_a != null:
			ff_a.set("stab_griff_hoch_m", h_now)
		if float(_stopp["rest"]) <= 0.0:
			var sp_cfg_ar: Dictionary = _speer_stich_cfg()
			var auf_s: float = float(sp_cfg_ar.get("aufricht_s", 0.42))
			var bl_ar: float = float(sp_cfg_ar.get("aufricht_blende_s", 0.35))
			var sp_m_ar := sk_a.get_node_or_null("SpeerNeigung") as SkeletonModifier3D if sk_a != null else null
			var von_d: Vector3 = sp_m_ar.get("_cur_dir") as Vector3 if sp_m_ar != null else Vector3.ZERO
			if von_d.length_squared() > 0.5:
				_speer_aufricht_von = von_d.normalized()
				_speer_hoch_von = h_now
				_speer_aufricht_t = 0.0
				_speer_aufricht_frame = Engine.get_process_frames()
				_speer_aufricht_dur = auf_s
				_speer_arm_last.clear()
			else:
				_speer_arm_von.clear()
				_speer_arm_last.clear()
			_stopp["speer_phase_lock"] = false
			_stopp.erase("speer_z_phase")
			var base_v := _vor_basis
			var had_self_pause: bool = bool(_stopp.get("speer_self_tween_paused", false))
			var need_ret_tw := (not had_self_pause) and _vor_aktiv and (tween == null or not tween.is_running())
			if _vor_aktiv and _vor_halt_lock:
				_vor_halt_lock = false
				_vor_zur_aktiv = true
				_vor_zur_start_pos = _vor_halt_pos
				_vor_zur_start_u = maxf(_vor_u, 0.01)
			var sp_off_ar: Vector3 = _stopp.get("speer_off", Vector3.ZERO) as Vector3
			var need_off_tw := (not _vor_aktiv) and sp_off_ar.length_squared() > 0.0001
			var base_off_pos: Vector3 = position - sp_off_ar
			if need_off_tw:
				_stopp.erase("speer_off")
			anim.speed_scale = 1.0
			_stopp_ende()
			if need_ret_tw or need_off_tw:
				var tw_r := create_tween()
				var ziel_r: Vector3 = base_v if need_ret_tw else base_off_pos
				tw_r.tween_property(self, "position", ziel_r, bl_ar).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				tw_r.tween_callback(func() -> void:
					_vor_aktiv = false
					_vor_zur_aktiv = false
					_speer_akt_off = Vector3.ZERO
					if need_ret_tw or not lunging():
						position = ziel_r)
			_idle(bl_ar)
		return
	if _stopp["phase"] == "zurueck" and not _vor_aktiv and _stopp.has("speer_hold_off"):
		var sp_hold: Vector3 = _stopp["speer_hold_off"] as Vector3
		var sp_zges: float = maxf(float(_stopp.get("speer_zurueck_ges", float(r["zurueck_s"]))), 0.01)
		var sp_zu: float = clampf(float(_stopp["rest"]) / sp_zges, 0.0, 1.0)
		_speer_ausgleich_setzen(sp_hold * (sp_zu * sp_zu * (3.0 - 2.0 * sp_zu)))
	if String(anim.assigned_animation) != schlag_name:
		_stopp_ende()     # der Angriff ist zu Ende oder etwas anderes löst ihn ab
		return
	_stopp["rest"] -= dt
	# gehalten wird mindestens bis zum Aufschlag, solange das Ziel noch nicht gezuckt hat (kontakt_rufen: es zuckt mit der Berührung)
	if _stopp["phase"] == "halt" and (_stopp["rest"] > 0.0 or (_stopp["uhr"] < 0.0 and (_stopp["blut"] as Dictionary).is_empty())):
		_ziel_halt()
		_stopp_frei(r)
		return
	if _stopp["rest"] > 0.0:
		if _stopp["phase"] == "zurueck" and _stopp.get("modus", "") == "abprall":
			var mc: Dictionary = _stopp["modus_cfg"]
			var bt: float = float(tempo.get(schlag_name, 1.0))
			_stopp["el_s"] = float(_stopp.get("el_s", 0.0)) + dt
			var apos_now: float = anim.current_animation_position if anim != null else 0.0
			var anim_len: float = anim.get_animation(schlag_name).length if (anim != null and anim.has_animation(schlag_name)) else 0.0
			var ges: float = maxf(float(_stopp.get("ges_s", 0.01)), 0.001)
			var u: float = clampf(float(_stopp["el_s"]) / ges, 0.0, 1.0)
			var soll_ap: float = -float(mc["abprall_tempo"]) * maxf(1.0 - u, float(mc["abprall_end_anteil"]))
			if apos_now <= float(mc["bis_min_apos"]):
				_stopp["rest"] = 0.0
			else:
				var eff_ap: float = _stopp_tempo_cap(mc, soll_ap, bt, dt)
				var t_next_ap: float = clampf(apos_now + dt * bt * eff_ap, float(mc["bis_min_apos"]), anim_len)
				anim.seek(t_next_ap, true, true)
		if _stopp["rest"] > 0.0:
			return
	if _stopp["phase"] == "halt":
		_ziel_weiter()
		if _ist_speer_treffer():
			# Bello 30.12., 07:22: Klinge auf dem Stichweg GERADE herausziehen (Position/Pose/Richtung gesperrt),
			# erst wenn sie vollständig frei ist aufrichten!
			var sp_cfg_ex: Dictionary = _speer_stich_cfg()
			var aus_s: float = float(sp_cfg_ex.get("auszug_s", 0.24))
			var aus_extra: float = float(sp_cfg_ex.get("auszug_extra_m", 0.08))
			var aus_min: float = float(sp_cfg_ex.get("auszug_min_m", 0.10))
			var aus_max: float = float(sp_cfg_ex.get("auszug_max_m", 0.42))
			var start_h: float = float(_stopp.get("speer_akt_hoch", 0.0))
			var pen_ex: float = aus_min
			var z_ex: Variant = _stopp.get("ziel", null)
			var pts_ex: Array = _speer_punkte_live()
			if z_ex != null and is_instance_valid(z_ex) and pts_ex.size() == 3:
				var mc_ex: Dictionary = _speer_mesh_ctx_refresh(_stopp["speer_mesh_ctx"] as Dictionary) if _stopp.has("speer_mesh_ctx") else _speer_mesh_ctx_erstellen(z_ex, sp_cfg_ex)
				if not mc_ex.is_empty():
					var mr_ex: Dictionary = _speer_mesh_strahl_ctx(mc_ex, pts_ex[0] as Vector3, pts_ex[1] as Vector3, pts_ex[2] as Vector3, sp_cfg_ex, false)
					if bool(mr_ex.get("hit", false)):
						pen_ex = maxf(0.0, float(mr_ex.get("pen_m", 0.0)))
			var raw_len: float = maxf(pen_ex + aus_extra, aus_min)
			var max_more: float = maxf(0.0, aus_max + start_h)
			var aus_len: float = clampf(raw_len, 0.0, max_more)
			if aus_len < 0.01:
				aus_len = 0.0
			_stopp["phase"] = "zurueck"
			_stopp["speer_z_phase"] = "auszug"
			_stopp["speer_phase_lock"] = true
			_stopp["speer_auszug_ges"] = aus_s
			_stopp["speer_auszug_start_h"] = start_h
			_stopp["speer_auszug_len"] = aus_len
			_stopp["speer_akt_hoch"] = start_h
			_stopp["rest"] = aus_s
			anim.play(schlag_name, 0.0, 0.0)
			_speer_self_pause()
			if _vor_aktiv:
				_vor_halt_lock = true
				_vor_halt_pos = position
			return
		var base_t: float = float(tempo.get(schlag_name, 1.0))
		var cfg_abp: Dictionary = _stopp_schlag_dict("zurueck_abprall", schlag_name)
		if not cfg_abp.is_empty():
			_stopp["modus"] = "abprall"
			_stopp["modus_cfg"] = cfg_abp
			_stopp["phase"] = "zurueck"
			_stopp["rest"] = float(cfg_abp["abprall_s"])
			_stopp["ges_s"] = float(cfg_abp["abprall_s"])
			_stopp["el_s"] = 0.0
			anim.play(schlag_name, -1.0, 0.0)
		else:
			var z_tempo: float = -float(r["tempo"])
			var z_s: float = float(r["zurueck_s"])
			var z_vor: float = _stopp_schlag_wert("zurueck_vorwaerts", schlag_name, -1.0)
			if z_vor >= 0.0 and anim.has_animation(schlag_name):
				z_tempo = z_vor
				var rest_s: float = anim.get_animation(schlag_name).length - anim.current_animation_position
				z_s = maxf(rest_s / maxf(base_t * z_tempo, 0.01), 0.0)
			anim.play(schlag_name, -1.0, base_t * z_tempo)
			_stopp["phase"] = "zurueck"
			_stopp["rest"] = z_s
			if _vor_aktiv and _vor_halt_lock:
				_vor_halt_lock = false
				_vor_zur_aktiv = true
				_vor_zur_start_pos = _vor_halt_pos
				_vor_zur_start_u = maxf(_vor_u, 0.01)
			elif _stopp.has("speer_off"):
				_stopp["speer_hold_off"] = _stopp["speer_off"]
				_stopp["speer_zurueck_ges"] = z_s
	else:
		var blende_z: float = _stopp_schlag_wert("zurueck_blende_s", schlag_name, -1.0)
		var m_cfg: Dictionary = _stopp.get("modus_cfg", {})
		if not m_cfg.is_empty():
			blende_z = float(m_cfg.get("blende_s", blende_z))
		_stopp_ende()
		_idle(blende_z)


func _stopp_schlag_dict(feld: String, schlag: String) -> Dictionary:
	if fighter.monster == null:
		return {}
	var d: Dictionary = _waffen_stopp_regel().get(feld, {})
	if d.is_empty():
		return {}
	var art_z: String = _gob_art()
	var key_z: String = "%s:%s" % [art_z, schlag]
	var key_kit_z: String = "%s:%s:%s" % [art_z, _gob_kit(), schlag]
	if d.has(key_kit_z) and d[key_kit_z] is Dictionary:
		return d[key_kit_z]
	if d.has(key_z) and d[key_z] is Dictionary:
		return d[key_z]
	return {}


func _stopp_tempo_cap(cfg: Dictionary, soll_faktor: float, base_t: float, frame_dt := -1.0) -> float:
	var max_v: float = float(cfg.get("max_m_s", 0.0))
	if max_v <= 0.0 or anim == null or not anim.has_animation(schlag_name):
		return soll_faktor
	var dt_eff: float = frame_dt if frame_dt > 0.0 else float(cfg.get("probe_dt_s", 0.01))
	var min_t: float = float(cfg.get("min_tempo", 0.01))
	var t0: float = anim.current_animation_position
	var laenge: float = anim.get_animation(schlag_name).length
	var dir: float = 1.0 if soll_faktor >= 0.0 else -1.0
	var step_s: float = dt_eff * absf(base_t * soll_faktor)
	var t1: float = clampf(t0 + dir * step_s, 0.0, laenge)
	var real_step: float = absf(t1 - t0)
	if real_step <= 0.0001:
		return soll_faktor
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	var s_alt := _schichten_sichern(sk) if sk else []
	_in_schichten += 1
	var p0: Vector3 = _spitze_roh()
	# Bis zu 8 Halbierungsschritte: garantiert dist(p0, p(t_next)) / dt_eff <= max_v
	var cur_faktor: float = absf(soll_faktor)
	for _it: int in 8:
		var tt: float = clampf(t0 + dir * dt_eff * base_t * cur_faktor, 0.0, laenge)
		anim.seek(tt, true, true)
		if sk:
			_schichten_anwenden(sk)
		var p1: Vector3 = _spitze_roh()
		var v_now: float = p0.distance_to(p1) / dt_eff
		if v_now <= max_v or cur_faktor <= min_t + 0.0001:
			break
		var skal: float = clampf((max_v * 0.92) / maxf(v_now, 0.001), 0.1, 0.95)
		cur_faktor = maxf(cur_faktor * skal, min_t)
	anim.seek(t0, true, true)
	if sk:
		_schichten_zurueck(sk, s_alt)
	_in_schichten -= 1
	return cur_faktor * dir


func _spitze_roh() -> Vector3:
	var ks: Array = _waffe_kapseln(true)
	if ks.is_empty():
		return global_position
	var best_p: Vector3 = ks[0][1]
	var max_d := -1.0
	for k: Array in ks:
		var p: Vector3 = k[1]
		var d: float = p.distance_to(global_position)
		if d > max_d:
			max_d = d
			best_p = p
	return best_p


func _stopp_schlag_wert(feld: String, schlag: String, vorgabe: float) -> float:
	if fighter.monster == null:
		return vorgabe
	var d: Dictionary = _waffen_stopp_regel().get(feld, {})
	if d.is_empty():
		return vorgabe
	var art_z: String = _gob_art()
	var key_z: String = "%s:%s" % [art_z, schlag]
	var key_kit_z: String = "%s:%s:%s" % [art_z, _gob_kit(), schlag]
	if d.has(key_kit_z):
		return float(d[key_kit_z])
	if d.has(key_z):
		return float(d[key_z])
	return vorgabe


## berührt die Waffe das Objekt bis zum nächsten Bild oder kommt sie ihm knapp nahe und entfernt sich wieder, bleibt sie genau davor
## stehen. Beim Speer wird direkt am sichtbaren geskinnten Netz gestoppt (Spitze innen, kein Durchstich, Schaft frei!).
func _stopp_suche(dt: float, r: Dictionary) -> void:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	var ob := _stopp_objekte()
	var wogegen: Array = ob[0]
	var alt: Array = _stopp["alt"] if (_stopp["alt"] as Array).size() == wogegen.size() else wogegen
	var gang_v: Vector3 = position - (_stopp["ort"] as Vector3)
	_stopp["alt"] = wogegen
	_stopp["ort"] = position
	var t0: float = anim.current_animation_position
	var ende: float = anim.get_animation(schlag_name).length
	var lang: float = dt * float(tempo.get(schlag_name, 1.0))
	var n := int(r["schritte"])
	var sp_tr: bool = _ist_speer_treffer()
	var sp_tier: bool = sp_tr and _ist_tier_ziel(_stopp.get("ziel", null))
	var sp_cfg: Dictionary = _speer_stich_cfg() if sp_tr else {}
	var sp_sc: Dictionary = sp_cfg.get("speer_score", {}) as Dictionary
	var sp_tol_s: float = float(sp_sc.get("stopp_ende_tol_s", 0.002))
	var vorbei_tol: float = float(sp_sc.get("vorbei_tol_m", 0.015))
	var sp_frei: float = (float(sp_cfg.get("mesh_tier_shaft_frei_m", 0.045)) if sp_tier else float(sp_cfg.get("mesh_shaft_frei_m", 0.04))) if sp_tr else 0.0
	var sp_sr: float = float(sp_cfg.get("schaft_r_m", 0.015))
	var sp_mesh_ctx: Dictionary = _speer_mesh_ctx_refresh(_stopp["speer_mesh_ctx"] as Dictionary) if (sp_tr and _stopp.has("speer_mesh_ctx")) else (_speer_mesh_ctx_erstellen(_stopp.get("ziel", null), sp_cfg) if sp_tr else {})
	var has_sp_mesh: bool = sp_tr and not sp_mesh_ctx.is_empty()
	var sp_soll_fb: float = -float(sp_cfg.get("eindring_soll_m", 0.14))
	var sp_t_soll_fb: float = float(sp_cfg.get("mesh_tier_soll_m", 0.10))
	var sp_t_min_fb: float = float(sp_cfg.get("mesh_tier_min_m", 0.04))
	var sp_t_schr: int = int(sp_cfg.get("tier_klinge_schritte", 20))
	var s_alt := _schichten_sichern(sk) if sk else []
	_in_schichten += 1
	if sp_tr and sk:
		_schichten_anwenden(sk)
	var vorher_sp: Array = _speer_punkte_live() if sp_tr else []
	var vorher: Array = _waffe_kapseln(true) if not sp_tr else []
	if sp_tr and sk:
		_schichten_zurueck(sk, s_alt)
	var frei_t := t0
	for i in range(1, n + 1):
		var t_s: float = minf(t0 + lang * i / n, maxf(ende - sp_tol_s, 0.0) if sp_tr else ende)
		anim.seek(t_s, true, not sp_tr)
		var s_step: Array = _schichten_sichern(sk) if sk else []
		if sk:
			_schichten_rufe_neu += 1
			_schichten_anwenden(sk)
		var waffe_sp: Array = _speer_punkte_live() if sp_tr else []
		var waffe: Array = _waffe_kapseln(true) if not sp_tr else []
		if sk:
			_schichten_zurueck(sk, s_step)
		for j in (n if i > 0 else 0):     # zwischen zwei gemessenen Stellungen geradlinig
			var g := float(j + 1) / n
			var f := (i - 1 + g) / n
			var t := minf(t0 + lang * f, ende)
			var ziel_f: Array = _stopp_zwischen(wogegen, _stopp_weiter(alt, wogegen), f)
			var nah: float = 0.0
			var vorbei := false
			var halt_hit := false
			if sp_tr and vorher_sp.size() == 3 and waffe_sp.size() == 3:
				# vorher_sp und waffe_sp werden beide an der aktuellen position gemessen; gang_v*(1-f) interpoliert exakt von der vorherigen Position zur aktuellen
				var gp: Vector3 = (vorher_sp[0] as Vector3).lerp(waffe_sp[0] as Vector3, g) - gang_v * (1.0 - f)
				var bp: Vector3 = (vorher_sp[1] as Vector3).lerp(waffe_sp[1] as Vector3, g) - gang_v * (1.0 - f)
				var tp: Vector3 = (vorher_sp[2] as Vector3).lerp(waffe_sp[2] as Vector3, g) - gang_v * (1.0 - f)
				if has_sp_mesh:
					# Schneller Kapsel-Vorfilter vor echtem Mesh-Strahltest
					var vorf_tip_m: float = float(sp_cfg.get("vorfilter_tip_m", 0.16))
					var sofort_ch_m: float = float(sp_cfg.get("sofort_min_chord_m", 0.015))
					var d_tip_c: float = _speer_punkt_luecke(tp, ziel_f)
					if d_tip_c <= vorf_tip_m:
						var mr: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, gp, bp, tp, sp_cfg, true)
						var pen_m: float = float(mr["pen_m"])
						var sh_m: float = float(mr["shaft_min_m"])
						var tip_in_m: bool = bool(mr["tip_in"])
						var thru_m: bool = bool(mr["through"])
						var tg_m: Array = _speer_tiefe_grenzen(sp_tier, float(mr["chord_m"]), sp_cfg)
						var eff_min_m: float = float(tg_m[0])
						var eff_soll_m: float = float(tg_m[1])
						nah = -pen_m if (bool(mr["hit"]) and tip_in_m) else d_tip_c
						if bool(mr["hit"]) and sh_m < sp_frei:
							halt_hit = true
							if float(_stopp["nah"]) == INF:
								_stopp["nah"] = 0.0
								_stopp["nah_t"] = t
						elif bool(mr["hit"]) and tip_in_m and not thru_m and pen_m >= eff_soll_m and float(mr["chord_m"]) >= sofort_ch_m:
							halt_hit = true
							frei_t = t
						elif bool(mr["hit"]) and thru_m and float(_stopp.get("mesh_max_pen", -1.0)) >= eff_min_m:
							vorbei = true
							halt_hit = true
						elif float(_stopp.get("mesh_max_pen", -1.0)) >= eff_min_m and ((not tip_in_m) or pen_m < float(_stopp.get("mesh_max_pen", -1.0)) - vorbei_tol):
							vorbei = true
							halt_hit = true
						if not halt_hit:
							if bool(mr["hit"]) and tip_in_m and not thru_m and pen_m > float(_stopp.get("mesh_max_pen", -1.0)):
								_stopp["mesh_max_pen"] = pen_m
								_stopp["nah"] = nah
								_stopp["nah_t"] = t
							elif nah < float(_stopp["nah"]) and float(_stopp.get("mesh_max_pen", -1.0)) < 0.0:
								_stopp["nah"] = nah
								_stopp["nah_t"] = t
							frei_t = t
							continue
					else:
						if d_tip_c < float(_stopp["nah"]):
							_stopp["nah"] = d_tip_c
							_stopp["nah_t"] = t
						frei_t = t
						continue
				else:
					var d_sh: float = _stopp_luecke([[gp, bp, sp_sr]], ziel_f, 0)
					if sp_tier:
						var ein: Array = _speer_klinge_eintritt(bp, tp, wogegen, sp_t_schr)
						var pen_l: float = float(ein[0])
						nah = float(ein[3])
						var ziel_p: float = _speer_tier_soll_tiefe(sp_t_soll_fb, float(ein[1]), sp_t_min_fb)
						if d_sh < sp_frei:
							halt_hit = true
						elif pen_l >= ziel_p:
							halt_hit = true
							frei_t = t
						elif float(_stopp.get("tier_max_pen", -1.0)) >= sp_t_min_fb and pen_l < float(_stopp.get("tier_max_pen", -1.0)) - vorbei_tol:
							vorbei = true
							halt_hit = true
						if not halt_hit:
							if pen_l > float(_stopp.get("tier_max_pen", -1.0)):
								_stopp["tier_max_pen"] = pen_l
								_stopp["nah"] = nah
								_stopp["nah_t"] = t
							elif nah < float(_stopp["nah"]) and float(_stopp.get("tier_max_pen", -1.0)) < 0.0:
								_stopp["nah"] = nah
								_stopp["nah_t"] = t
							frei_t = t
							continue
					else:
						nah = _speer_punkt_luecke(tp, ziel_f)
						if d_sh < sp_frei:
							halt_hit = true
						elif nah <= sp_soll_fb:
							halt_hit = true
							frei_t = t
						elif nah > float(_stopp["nah"]) + vorbei_tol and float(_stopp["nah"]) <= -float(sp_cfg.get("fallback_vorbei_min_pen_m", 0.02)):
							vorbei = true
							halt_hit = true
						if not halt_hit:
							if nah < float(_stopp["nah"]):
								_stopp["nah"] = nah
								_stopp["nah_t"] = t
							frei_t = t
							continue
			else:
				nah = _stopp_luecke(_stopp_zwischen(vorher, waffe, g, gang_v * f), ziel_f, ob[1])
				vorbei = _stopp["anlass"] != "ausweichen" and nah > float(_stopp["nah"]) and float(_stopp["nah"]) <= float(r["knapp_m"])
				if nah > float(r["beruehrt_m"]) and not vorbei:
					_stopp["nah"] = nah
					_stopp["nah_t"] = t
					frei_t = t
					continue
			var halt_t_use: float = float(_stopp["nah_t"]) if vorbei else frei_t
			anim.seek(halt_t_use, true, true)
			var s_halt_use: Array = _schichten_sichern(sk) if sk else []
			if sp_tr and sk:
				_schichten_anwenden(sk)
				if has_sp_mesh:
					var sofort_ch_chk: float = float(sp_cfg.get("sofort_min_chord_m", 0.015))
					var min_gr_chk: float = float(sp_cfg.get("mesh_min_grazing", 0.28))
					var chk_pts: Array = _speer_punkte_live()
					var chk_ok := false
					var chk_sh_hit := false
					if chk_pts.size() == 3:
						var mr_chk: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, chk_pts[0] as Vector3, chk_pts[1] as Vector3, chk_pts[2] as Vector3, sp_cfg, true)
						var tg_chk: Array = _speer_tiefe_grenzen(sp_tier, float(mr_chk["chord_m"]), sp_cfg)
						var seam_graze_c: bool = int(mr_chk.get("hits_n", 0)) == 1 and float(mr_chk.get("grazing", 1.0)) < min_gr_chk
						chk_sh_hit = bool(mr_chk["hit"]) and not seam_graze_c and float(mr_chk["shaft_min_m"]) < sp_frei
						chk_ok = bool(mr_chk["hit"]) and not seam_graze_c and bool(mr_chk["tip_in"]) and not bool(mr_chk["through"]) and float(mr_chk["pen_m"]) >= float(tg_chk[0]) and float(mr_chk["chord_m"]) >= sofort_ch_chk
					if vorbei:
						var vorbei_ok := false
						if chk_pts.size() == 3:
							var mr_v: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, chk_pts[0] as Vector3, chk_pts[1] as Vector3, chk_pts[2] as Vector3, sp_cfg, true)
							var tg_v: Array = _speer_tiefe_grenzen(sp_tier, float(mr_v["chord_m"]), sp_cfg)
							var seam_graze_v: bool = int(mr_v.get("hits_n", 0)) == 1 and float(mr_v.get("grazing", 1.0)) < min_gr_chk
							var v_min_p: float = minf(float(sp_cfg.get("fallback_vorbei_min_pen_m", 0.02)), float(tg_v[0]))
							vorbei_ok = bool(mr_v["hit"]) and not seam_graze_v and bool(mr_v["tip_in"]) and not bool(mr_v["through"]) and float(mr_v["pen_m"]) >= v_min_p and float(mr_v["chord_m"]) >= sofort_ch_chk
							if (chk_ok or vorbei_ok) and float(mr_v["pen_m"]) < float(tg_v[0]):
								var best_vt: float = halt_t_use
								var best_vp: float = float(mr_v["pen_m"])
								var best_vs: Array = s_halt_use
								var v_step_s: float = maxf(float(sp_cfg.get("vorbei_such_schritt_s", 0.015)), 0.005)
								for k_v: int in [1, 2]:
									var vt: float = maxf(0.0, halt_t_use - v_step_s * float(k_v))
									_schichten_zurueck(sk, best_vs)
									anim.seek(vt, true, true)
									var sv_k: Array = _schichten_sichern(sk)
									_schichten_anwenden(sk)
									var vp_k: Array = _speer_punkte_live()
									if vp_k.size() == 3:
										var mr_vk: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, vp_k[0] as Vector3, vp_k[1] as Vector3, vp_k[2] as Vector3, sp_cfg, true)
										var tg_vk: Array = _speer_tiefe_grenzen(sp_tier, float(mr_vk["chord_m"]), sp_cfg)
										var sg_vk: bool = int(mr_vk.get("hits_n", 0)) == 1 and float(mr_vk.get("grazing", 1.0)) < min_gr_chk
										if bool(mr_vk["hit"]) and not sg_vk and bool(mr_vk["tip_in"]) and not bool(mr_vk["through"]) and float(mr_vk["pen_m"]) > best_vp and float(mr_vk["pen_m"]) <= float(tg_vk[2]):
											best_vp = float(mr_vk["pen_m"])
											best_vt = vt
											best_vs = sv_k
											continue
									_schichten_zurueck(sk, sv_k)
								anim.seek(best_vt, true, true)
								if best_vt < halt_t_use - 0.0005:
									s_halt_use = best_vs
								_schichten_anwenden(sk)
						if not chk_ok and not vorbei_ok:
							_stopp["mesh_max_pen"] = -1.0
							_schichten_zurueck(sk, s_halt_use)
							anim.seek(t_s, true, not sp_tr)
							continue
					elif not chk_ok and not chk_sh_hit:
						var t_ok := false
						var s_t_use: Array = []
						if t > halt_t_use + 0.0005:
							_schichten_zurueck(sk, s_halt_use)
							anim.seek(t, true, true)
							s_t_use = _schichten_sichern(sk)
							_schichten_anwenden(sk)
							var t_pts: Array = _speer_punkte_live()
							if t_pts.size() == 3:
								var mr_t2: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, t_pts[0] as Vector3, t_pts[1] as Vector3, t_pts[2] as Vector3, sp_cfg, true)
								var tg_t2: Array = _speer_tiefe_grenzen(sp_tier, float(mr_t2["chord_m"]), sp_cfg)
								var seam_graze_t2: bool = int(mr_t2.get("hits_n", 0)) == 1 and float(mr_t2.get("grazing", 1.0)) < min_gr_chk
								t_ok = bool(mr_t2["hit"]) and not seam_graze_t2 and bool(mr_t2["tip_in"]) and not bool(mr_t2["through"]) and float(mr_t2["pen_m"]) >= float(tg_t2[0]) and float(mr_t2["chord_m"]) >= sofort_ch_chk
								if not t_ok and bool(mr_t2["hit"]) and not seam_graze_t2 and float(mr_t2["shaft_min_m"]) < sp_frei:
									t_ok = true
						if t_ok:
							s_halt_use = s_t_use
						elif t < ende - sp_tol_s - 0.01:
							if not s_t_use.is_empty():
								_schichten_zurueck(sk, s_t_use)
							else:
								_schichten_zurueck(sk, s_halt_use)
							anim.seek(t_s, true, not sp_tr)
							continue
						else:
							if not s_t_use.is_empty():
								_schichten_zurueck(sk, s_t_use)
								anim.seek(halt_t_use, true, true)
								_schichten_anwenden(sk)
				_speer_halt_dir_sync(sk)
			anim.play(schlag_name, -1.0, 0.0)
			if sk:
				_schichten_zurueck(sk, s_halt_use)
			_in_schichten -= 1
			_speer_arm_von.clear()
			_speer_arm_last.clear()
			_stopp["phase"] = "halt"
			var cfg_halt: Dictionary = _stopp_schlag_dict("zurueck_abprall", schlag_name)
			_stopp["rest"] = float(cfg_halt["halt_s"]) if cfg_halt.has("halt_s") else float(r["halt_s"])
			# F2: Beim Halt auch eigenen Vorstoß-Tween einfrieren (inkl. rotation:y), damit nichts die Spitze verschiebt oder verdreht!
			if sp_tr:
				_speer_self_pause()
			if sp_tr and _vor_aktiv:
				_vor_halt_lock = true
				_vor_halt_pos = position
			_ziel_halt()
			if sp_tr:
				_stopp_frei(r)
				if sk:
					_speer_arm_von.clear()
					_speer_arm_last.clear()
					_stopp["speer_cap_arm"] = true
					_stopp["speer_halt_sync"] = true
					_schichten_frisch(sk, func() -> int: return 0)
					_stopp.erase("speer_cap_arm")
					_stopp.erase("speer_halt_sync")
			if _beruehrung_gefragt() and bool(_stopp["blut_frei"].get("haupt", true)):
				var im_bild: Array = _stopp_stelle(_waffe_kapseln(true), _stopp["ziel"].koerper())
				if float(im_bild[0]) <= float((_waffen_stopp_regel().get("blut", {}) as Dictionary).get("beruehrt_m", 0.0)):
					_stopp["blut_frei"]["haupt"] = false
					_blut_feuern("haupt", im_bild[1])
			if OS.get_environment("MESS") != "":
				var mr_dbg: Dictionary = {}
				var sp_dbg_pts: Array = []
				if has_sp_mesh:
					var sd_alt := _schichten_sichern(sk) if sk else []
					if sk:
						_in_schichten += 1
						_stopp["speer_halt_sync"] = true
						_schichten_anwenden(sk)
						_stopp.erase("speer_halt_sync")
					sp_dbg_pts = _speer_punkte_live()
					if sk:
						_schichten_zurueck(sk, sd_alt)
						_in_schichten -= 1
					if sp_dbg_pts.size() == 3:
						_speer_mesh_ctx_refresh(sp_mesh_ctx)
						mr_dbg = _speer_mesh_strahl_ctx(sp_mesh_ctx, sp_dbg_pts[0] as Vector3, sp_dbg_pts[1] as Vector3, sp_dbg_pts[2] as Vector3, sp_cfg, true)
				print("STOPP %s %s %s bei %.3f s, %.3f s zum Aufschlag, Abstand %.3f mesh=%s" % [fighter.id, schlag_name, _stopp["anlass"], anim.current_animation_position, _stopp["uhr"], float(_stopp["nah"]), str(mr_dbg)])
			return
		vorher = waffe
		vorher_sp = waffe_sp
	anim.seek(t0, true, true)
	if sk:
		_schichten_zurueck(sk, s_alt)
	_in_schichten -= 1


## wo [jetzt] im nächsten Bild steht, wenn es weitergeht wie seit [alt]
static func _stopp_weiter(alt: Array, jetzt: Array) -> Array:
	var out := []
	for i in jetzt.size():
		out.append([2.0 * jetzt[i][0] - alt[i][0], 2.0 * jetzt[i][1] - alt[i][1], jetzt[i][2]])
	return out


## im Halt: schiebt der Vorstoß oder das Ziel die Waffe hinein, geht der Schlag so weit zurück, bis Tiefe & Schaftfreiheit am sichtbaren Netz stimmen
func _stopp_frei(r: Dictionary) -> void:
	var ob := _stopp_objekte()
	var t0: float = anim.current_animation_position
	var t := t0
	var sp_tr: bool = _ist_speer_treffer()
	var sp_tier: bool = sp_tr and _ist_tier_ziel(_stopp.get("ziel", null))
	var sp_cfg: Dictionary = _speer_stich_cfg() if sp_tr else {}
	var sp_max: float = -float(sp_cfg.get("mesh_eindring_max_m", sp_cfg.get("eindring_max_m", 0.22)))
	var sp_t_max: float = float(sp_cfg.get("mesh_tier_max_m", sp_cfg.get("tier_eindring_max_m", 0.13)))
	var sp_t_schr: int = int(sp_cfg.get("tier_klinge_schritte", 20))
	var frei_dt: float = float(sp_cfg.get("tier_frei_schritt_s", r["frei_schritt_s"])) if sp_tr else float(r["frei_schritt_s"])
	var sp_frei: float = (float(sp_cfg.get("mesh_tier_shaft_frei_m", 0.045)) if sp_tier else float(sp_cfg.get("mesh_shaft_frei_m", 0.04))) if sp_tr else 0.0
	var sp_sr: float = float(sp_cfg.get("schaft_r_m", 0.015))
	var sp_mesh_ctx: Dictionary = _speer_mesh_ctx_refresh(_stopp["speer_mesh_ctx"] as Dictionary) if (sp_tr and _stopp.has("speer_mesh_ctx")) else (_speer_mesh_ctx_erstellen(_stopp.get("ziel", null), sp_cfg) if sp_tr else {})
	var has_sp_mesh: bool = sp_tr and not sp_mesh_ctx.is_empty()
	if sp_tr:
		var sk0 := _find(model, "Skeleton3D") as Skeleton3D if model else null
		var s0_alt := _schichten_sichern(sk0) if sk0 else []
		if sk0:
			_in_schichten += 1
			_stopp["speer_halt_sync"] = true
			_schichten_anwenden(sk0)
			_stopp.erase("speer_halt_sync")
			_speer_halt_dir_sync(sk0)
		var pts0: Array = _speer_punkte_live()
		if sk0:
			_schichten_zurueck(sk0, s0_alt)
			_in_schichten -= 1
		if pts0.is_empty():
			return
		if has_sp_mesh:
			var mr0: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, pts0[0] as Vector3, pts0[1] as Vector3, pts0[2] as Vector3, sp_cfg, true)
			if not bool(mr0["hit"]):
				return
			var tg0: Array = _speer_tiefe_grenzen(sp_tier, float(mr0["chord_m"]), sp_cfg)
			if float(mr0["shaft_min_m"]) >= sp_frei and bool(mr0["tip_in"]) and not bool(mr0["through"]) and float(mr0["pen_m"]) <= float(tg0[2]):
				return
		else:
			var sh_ok0: bool = _stopp_luecke([[pts0[0], pts0[1], sp_sr]], ob[0], 0) >= sp_frei
			if sp_tier:
				var pen0: float = float(_speer_klinge_eintritt(pts0[1] as Vector3, pts0[2] as Vector3, ob[0], sp_t_schr)[0])
				if sh_ok0 and pen0 <= sp_t_max:
					return
			elif _speer_punkt_luecke(pts0[2] as Vector3, ob[0]) >= sp_max and sh_ok0:
				return
	elif _stopp_luecke(_waffe_kapseln(true), ob[0], ob[1]) >= float(r["beruehrt_m"]):
		return
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	var s_alt := _schichten_sichern(sk) if sk else []
	_in_schichten += 1
	var angepasst := false
	var best_t_f: float = t0
	var best_tier_f: int = -1
	var best_sc_f: float = INF
	var s_cur: Array = s_alt
	var sofort_ch_f: float = float(sp_cfg.get("sofort_min_chord_m", 0.015))
	var frei_tol_f: float = float(sp_cfg.get("frei_pen_tol_m", 0.005))
	if sp_tr and has_sp_mesh:
		# Ausgangswert t0 nach Güteklasse merken, damit nie von einem soliden Treffer (z. B. 6.7cm CATHub9) auf 0.07cm/Bein zurückgespult wird!
		if sk:
			_stopp["speer_halt_sync"] = true
			_schichten_anwenden(sk)
			_stopp.erase("speer_halt_sync")
		var p0_b: Array = _speer_punkte_live()
		if sk:
			_schichten_zurueck(sk, s_alt)
		if p0_b.size() == 3:
			var m0_b: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, p0_b[0] as Vector3, p0_b[1] as Vector3, p0_b[2] as Vector3, sp_cfg, true)
			if bool(m0_b["hit"]):
				var tg0_b: Array = _speer_tiefe_grenzen(sp_tier, float(m0_b["chord_m"]), sp_cfg)
				var pen0_b: float = float(m0_b["pen_m"])
				var tip0_b: bool = bool(m0_b["tip_in"])
				var th0_b: bool = bool(m0_b["through"])
				var sh0_b: float = float(m0_b["shaft_min_m"])
				var ch0_b: float = float(m0_b["chord_m"])
				if tip0_b and not th0_b and pen0_b >= float(tg0_b[0]) and pen0_b <= float(tg0_b[2]) and sh0_b >= sp_frei and ch0_b >= sofort_ch_f:
					best_tier_f = 3
					best_sc_f = absf(pen0_b - float(tg0_b[1]))
				elif tip0_b and not th0_b and pen0_b >= float(tg0_b[0]) and pen0_b <= float(tg0_b[2]) and ch0_b >= sofort_ch_f:
					best_tier_f = 2
					best_sc_f = maxf(0.0, sp_frei - sh0_b) + absf(pen0_b - float(tg0_b[1]))
				elif tip0_b and not th0_b and pen0_b >= float(tg0_b[0]) and ch0_b >= sofort_ch_f:
					best_tier_f = 1
					best_sc_f = maxf(0.0, pen0_b - float(tg0_b[2])) + maxf(0.0, sp_frei - sh0_b)
				else:
					best_tier_f = 0
					best_sc_f = maxf(0.0, float(tg0_b[0]) - pen0_b) + maxf(0.0, pen0_b - float(tg0_b[2])) + (1.0 if th0_b else 0.0)
	while true:
		t -= frei_dt
		if t < 0.0 or t0 - t > float(r["frei_s"]):
			if sp_tr and has_sp_mesh and best_t_f < t0:
				anim.seek(best_t_f, true, true)
				s_cur = _schichten_sichern(sk) if sk else []
				if sk:
					_stopp["speer_halt_sync"] = true
					_stopp["speer_use_anim_arm"] = true
					_schichten_anwenden(sk)
					_stopp.erase("speer_use_anim_arm")
					_stopp.erase("speer_halt_sync")
					_speer_halt_dir_sync(sk)
					_schichten_zurueck(sk, s_cur)
				angepasst = true
			else:
				anim.seek(t0, true, true)
				s_cur = s_alt
			break
		anim.seek(t, true, true)
		var s_t_f: Array = _schichten_sichern(sk) if sk else []
		if sk:
			_schichten_rufe_neu += 1
			_stopp["speer_halt_sync"] = true
			_stopp["speer_use_anim_arm"] = true
			_schichten_anwenden(sk)
			_stopp.erase("speer_use_anim_arm")
			_stopp.erase("speer_halt_sync")
		var ok_frei: bool = false
		if sp_tr:
			var pts_t: Array = _speer_punkte_live()
			if pts_t.is_empty():
				ok_frei = true
			elif has_sp_mesh:
				var mr_t: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, pts_t[0] as Vector3, pts_t[1] as Vector3, pts_t[2] as Vector3, sp_cfg, true)
				if not bool(mr_t["hit"]):
					if sk:
						_schichten_zurueck(sk, s_t_f)
					# Nie blind in die Luft (hit=false) zurückspulen — letzten Treffer behalten, Rest erledigt der axiale Ausgleich unten!
					if best_t_f < t0:
						anim.seek(best_t_f, true, true)
						s_cur = _schichten_sichern(sk) if sk else []
						if sk:
							_stopp["speer_halt_sync"] = true
							_stopp["speer_use_anim_arm"] = true
							_schichten_anwenden(sk)
							_stopp.erase("speer_use_anim_arm")
							_stopp.erase("speer_halt_sync")
							_speer_halt_dir_sync(sk)
							_schichten_zurueck(sk, s_cur)
						angepasst = true
					else:
						anim.seek(t0, true, true)
						s_cur = s_alt
					break
				else:
					var tg_t: Array = _speer_tiefe_grenzen(sp_tier, float(mr_t["chord_m"]), sp_cfg)
					var pen_t_m: float = float(mr_t["pen_m"])
					var tip_t_m: bool = bool(mr_t["tip_in"])
					var th_t: bool = bool(mr_t["through"])
					var sh_t: float = float(mr_t["shaft_min_m"])
					var ch_t: float = float(mr_t["chord_m"])
					var tr_f := 0
					var sc_f := INF
					if tip_t_m and not th_t and pen_t_m >= float(tg_t[0]) and pen_t_m <= float(tg_t[2]) and sh_t >= sp_frei and ch_t >= sofort_ch_f:
						tr_f = 3
						sc_f = absf(pen_t_m - float(tg_t[1]))
					elif tip_t_m and not th_t and pen_t_m >= float(tg_t[0]) and pen_t_m <= float(tg_t[2]) and ch_t >= sofort_ch_f:
						tr_f = 2
						sc_f = maxf(0.0, sp_frei - sh_t) + absf(pen_t_m - float(tg_t[1]))
					elif tip_t_m and not th_t and pen_t_m >= float(tg_t[0]) and ch_t >= sofort_ch_f:
						tr_f = 1
						sc_f = maxf(0.0, pen_t_m - float(tg_t[2])) + maxf(0.0, sp_frei - sh_t)
					else:
						tr_f = 0
						sc_f = maxf(0.0, float(tg_t[0]) - pen_t_m) + maxf(0.0, pen_t_m - float(tg_t[2])) + (1.0 if th_t else 0.0)
					if tr_f > best_tier_f or (tr_f == best_tier_f and sc_f < best_sc_f - frei_tol_f):
						best_t_f = t
						best_tier_f = tr_f
						best_sc_f = sc_f
					ok_frei = (tr_f == 3)
			else:
				var sh_ok_t: bool = _stopp_luecke([[pts_t[0], pts_t[1], sp_sr]], ob[0], 0) >= sp_frei
				if sp_tier:
					var pen_t: float = float(_speer_klinge_eintritt(pts_t[1] as Vector3, pts_t[2] as Vector3, ob[0], sp_t_schr)[0])
					ok_frei = sh_ok_t and pen_t <= sp_t_max
				else:
					ok_frei = _speer_punkt_luecke(pts_t[2] as Vector3, ob[0]) >= sp_max and sh_ok_t
		else:
			ok_frei = _stopp_luecke(_waffe_kapseln(true), ob[0], ob[1]) >= float(r["beruehrt_m"])
		if ok_frei:
			if sp_tr and sk:
				_speer_halt_dir_sync(sk)
			if sk:
				_schichten_zurueck(sk, s_t_f)
			s_cur = s_t_f
			angepasst = true
			break
		if sk:
			_schichten_zurueck(sk, s_t_f)
	# Bello 30.12., 07:37 (#3 Krogg-Beine & Skelette): Falls nach anim.seek weiter zu tief / Durchstich / Schaft nah,
	# Klinge rein axial über stab_griff_hoch_m testen (Leiter über Lücken/Innenflächen hinweg) und auf bestes gültiges Maß setzen!
	if sp_tr and has_sp_mesh and sk:
		var ff_cl := sk.get_node_or_null("FesteFaust") as SkeletonModifier3D
		if ff_cl != null:
			var aus_max_cl: float = float(sp_cfg.get("auszug_max_m", 0.42))
			var step_cl: float = maxf(float(sp_cfg.get("frei_axial_schritt_m", 0.025)), 0.01)
			var cur_h: float = float(_stopp.get("speer_akt_hoch", 0.0))
			_stopp["speer_halt_sync"] = true
			_stopp["speer_akt_hoch"] = cur_h
			_schichten_anwenden(sk)
			_stopp.erase("speer_halt_sync")
			var pts_c0: Array = _speer_punkte_live()
			_schichten_zurueck(sk, s_cur)
			var need_ladder := false
			if pts_c0.size() == 3:
				var mr_c0: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, pts_c0[0] as Vector3, pts_c0[1] as Vector3, pts_c0[2] as Vector3, sp_cfg, true)
				if bool(mr_c0["hit"]):
					var tg_c0: Array = _speer_tiefe_grenzen(sp_tier, float(mr_c0["chord_m"]), sp_cfg)
					need_ladder = bool(mr_c0["through"]) or (not bool(mr_c0["tip_in"])) or float(mr_c0["pen_m"]) > float(tg_c0[2]) or float(mr_c0["shaft_min_m"]) < sp_frei
			if need_ladder:
				var best_h_l: float = cur_h
				var best_tier_l := -2 # 3=voll gültig, 2=in Grenzen (sh evtl. nah), 1=tiefe>=min, 0=hit&tip_in&!thru, -1=hit
				var best_sc_l := INF
				var h_cand: float = cur_h
				while h_cand >= -aus_max_cl - 0.0005:
					var hc: float = maxf(h_cand, -aus_max_cl)
					_stopp["speer_halt_sync"] = true
					_stopp["speer_akt_hoch"] = hc
					_schichten_anwenden(sk)
					_stopp.erase("speer_halt_sync")
					var pts_l: Array = _speer_punkte_live()
					_schichten_zurueck(sk, s_cur)
					if pts_l.size() == 3:
						var mr_l: Dictionary = _speer_mesh_strahl_ctx(sp_mesh_ctx, pts_l[0] as Vector3, pts_l[1] as Vector3, pts_l[2] as Vector3, sp_cfg, true)
						if bool(mr_l["hit"]):
							var tg_l: Array = _speer_tiefe_grenzen(sp_tier, float(mr_l["chord_m"]), sp_cfg)
							var pen_l: float = float(mr_l["pen_m"])
							var tip_l: bool = bool(mr_l["tip_in"])
							var th_l: bool = bool(mr_l["through"])
							var sh_l: float = float(mr_l["shaft_min_m"])
							var tr_l := 0
							var sc_l := INF
							if tip_l and not th_l and pen_l >= float(tg_l[0]) and pen_l <= float(tg_l[2]) and sh_l >= sp_frei and float(mr_l["chord_m"]) >= sofort_ch_f:
								tr_l = 3
								sc_l = absf(pen_l - float(tg_l[1])) + 0.1 * absf(hc - cur_h)
							elif tip_l and not th_l and pen_l >= float(tg_l[0]) and pen_l <= float(tg_l[2]) and float(mr_l["chord_m"]) >= sofort_ch_f:
								tr_l = 2
								sc_l = maxf(0.0, sp_frei - sh_l) + absf(pen_l - float(tg_l[1])) + 0.1 * absf(hc - cur_h)
							elif tip_l and not th_l and pen_l >= float(tg_l[0]) and float(mr_l["chord_m"]) >= sofort_ch_f:
								tr_l = 1
								sc_l = maxf(0.0, pen_l - float(tg_l[2])) + maxf(0.0, sp_frei - sh_l)
							elif tip_l and not th_l:
								tr_l = 0
								sc_l = maxf(0.0, float(tg_l[0]) - pen_l) + maxf(0.0, pen_l - float(tg_l[2]))
							else:
								tr_l = -1
								sc_l = pen_l + (1.0 if th_l else 0.5)
							if tr_l > best_tier_l or (tr_l == best_tier_l and sc_l < best_sc_l):
								best_tier_l = tr_l
								best_sc_l = sc_l
								best_h_l = hc
					if hc <= -aus_max_cl + 0.0005:
						break
					h_cand -= step_cl
				_stopp["speer_akt_hoch"] = best_h_l
				ff_cl.set("stab_griff_hoch_m", best_h_l)
				if absf(best_h_l - cur_h) > 0.0005:
					angepasst = true
	if sk:
		_schichten_zurueck(sk, s_cur if angepasst else s_alt)
	if angepasst:
		_speer_arm_von.clear()
	_in_schichten -= 1


## Synchronisiert SpeerNeigung._cur_dir mit der im Halt-Moment berechneten Richtung, damit Live-Frames exakt übereinstimmen.
func _speer_halt_dir_sync(sk: Skeleton3D) -> void:
	if sk == null:
		return
	var sp_mod := sk.get_node_or_null("SpeerNeigung") as SkeletonModifier3D
	var ff := sk.get_node_or_null("FesteFaust") as SkeletonModifier3D
	if sp_mod != null and ff != null:
		var d: Vector3 = ff.get("stab_richtung_lokal") as Vector3
		if d.length_squared() > 0.5:
			sp_mod.set("_cur_dir", d.normalized())


## Anteil ab Griffmitte bis Spitze, ab dem die wirksame Klinge/Schneide für den Halt zählt (regeln/waffen_stopp.json „klinge_ab“)
static func _klinge_ab(was: String) -> float:
	var ka: Dictionary = _waffen_stopp_regel().get("klinge_ab", {})
	return float(ka.get(was, ka.get("*", 0.0)))


func _waffen_schluessel(was: String) -> String:
	if was == "waffe-im-modell" and fighter.monster != null:
		return "%s:%s" % [_gob_art(), _gob_kit()]
	return was


## Waffe in der Hand als Strecken [a, b, r]: beim Helden klingen_kapseln und stab_kapseln; die kennen die Waffen der Gegner nicht.
## [nur_klinge]: für den Waffenhalt nur die wirksame Klinge/Schneide ab „klinge_ab“, ohne Griff und Parierstange
static var _mesh_kapsel_cache := {}
static func _mesh_strecken(mm: MeshInstance3D, ab: float) -> Array:
	var m := mm.mesh
	if m == null:
		return []
	var key := "%s|%.3f" % [str(m.get_rid()), ab]
	if _mesh_kapsel_cache.has(key):
		return _mesh_kapsel_cache[key]
	var cfg: Dictionary = _waffen_stopp_regel().get("kapsel_bau", {})
	var box := mm.get_aabb()
	var ax := box.get_longest_axis_index()
	var kurz := box.get_shortest_axis_index()
	var breit := 3 - ax - kurz
	var y_min := box.position[ax]
	var y_max := box.end[ax]
	if ab > 0.0:
		if absf(y_max) >= absf(y_min):
			y_min = maxf(y_min, y_max * ab)
		else:
			y_max = minf(y_max, y_min * ab)
	var span := maxf(y_max - y_min, 0.001)
	var pts: Array[Vector3] = []
	for si in m.get_surface_count():
		var arr := m.surface_get_arrays(si)
		if arr.is_empty():
			continue
		for v: Vector3 in (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			if v[ax] >= y_min - 0.001 and v[ax] <= y_max + 0.001:
				pts.append(v)
	if pts.is_empty():
		var p0 := box.get_center(); var p1 := p0
		p0[ax] = y_min; p1[ax] = y_max
		_mesh_kapsel_cache[key] = [[p0, p1, 0.0]]
		return _mesh_kapsel_cache[key]
	var x0 := INF; var x1 := -INF; var z0 := INF; var z1 := -INF
	for v in pts:
		x0 = minf(x0, v[breit]); x1 = maxf(x1, v[breit])
		z0 = minf(z0, v[kurz]); z1 = maxf(z1, v[kurz])
	var nb := maxi(int(cfg.get("teile", 10)), 1)
	var bins := []
	for i in nb:
		bins.append([INF, -INF, INF, -INF, 0])
	for v in pts:
		var idx := clampi(int((v[ax] - y_min) / span * nb), 0, nb - 1)
		var b: Array = bins[idx]
		b[0] = minf(b[0], v[breit]); b[1] = maxf(b[1], v[breit])
		b[2] = minf(b[2], v[kurz]); b[3] = maxf(b[3], v[kurz])
		b[4] += 1
	var mk := func(bx0: float, by0: float, bz0: float, bx1: float, by1: float, bz1: float, br: float) -> Array:
		var a := Vector3.ZERO; var b := Vector3.ZERO
		a[breit] = bx0; a[ax] = by0; a[kurz] = bz0
		b[breit] = bx1; b[ax] = by1; b[kurz] = bz1
		return [a, b, br]
	var out: Array = []
	var max_w := x1 - x0
	var blatt_ab := float(cfg.get("blatt_ab_m", 0.06))
	if max_w <= float(cfg.get("breit_ab_m", 0.12)):
		# Schmale Klinge (Säbel, Speer, Dolch): Strecken entlang der Mitte
		var segs := maxi(int(cfg.get("schmal_teile", 3)), 1)
		var r_lo := float(cfg.get("schmal_min_r_m", 0.008))
		var r_hi := float(cfg.get("schmal_max_r_m", 0.035))
		var prev := Vector3.ZERO
		var has_prev := false
		for s_i in segs + 1:
			var yf := y_min + span * float(s_i) / segs
			var bi := clampi(int((yf - y_min) / span * nb), 0, nb - 1)
			var b: Array = bins[bi]
			if b[4] == 0:
				continue
			var cur := Vector3.ZERO
			cur[breit] = 0.5 * (b[0] + b[1])
			cur[ax] = yf
			cur[kurz] = 0.5 * (b[2] + b[3])
			var r := clampf(0.5 * (b[1] - b[0]), r_lo, r_hi)
			if has_prev:
				out.append([prev, cur, r])
			prev = cur
			has_prev = true
	else:
		# Breite Waffe / Axt: Schaft + Schneidenkontur + Querblatt + ggf. Dorn
		var zm := 0.5 * (z0 + z1)
		var schaft_r := float(cfg.get("schaft_r_m", 0.02))
		out.append(mk.call(0.0, y_min, zm, 0.0, y_max, zm, schaft_r))
		var kopf_pts := []
		var peak_x := -INF; var peak_y := y_min
		var dorn_x := INF; var dorn_y := y_min
		var sr_lo := float(cfg.get("schneide_min_r_m", 0.005))
		var sr_hi := float(cfg.get("schneide_max_r_m", 0.015))
		for i in nb:
			var b: Array = bins[i]
			if b[4] == 0:
				continue
			var yc := y_min + span * (float(i) + 0.5) / nb
			if b[1] > blatt_ab:
				kopf_pts.append([b[1], yc, clampf(0.25 * (b[3] - b[2]), sr_lo, sr_hi)])
				if b[1] > peak_x:
					peak_x = b[1]; peak_y = yc
			if b[0] < -blatt_ab and b[0] < dorn_x:
				dorn_x = b[0]; dorn_y = yc
		for i in range(kopf_pts.size() - 1):
			var p0: Array = kopf_pts[i]; var p1: Array = kopf_pts[i + 1]
			out.append(mk.call(p0[0], p0[1], zm, p1[0], p1[1], zm, maxf(p0[2], p1[2])))
		if peak_x > blatt_ab:
			out.append(mk.call(schaft_r, peak_y, zm, peak_x, peak_y, zm, float(cfg.get("quer_r_m", 0.01))))
		if dorn_x < -blatt_ab:
			out.append(mk.call(-schaft_r, dorn_y, zm, dorn_x, dorn_y, zm, float(cfg.get("dorn_r_m", 0.008))))
	if out.is_empty():
		out.append(mk.call(0.0, y_min, 0.0, 0.0, y_max, 0.0, float(cfg.get("stiel_r_m", 0.015))))
	_mesh_kapsel_cache[key] = out
	return out


func _waffe_kapseln(nur_klinge := false) -> Array:
	if fighter.monster == null:
		return _mit_schichten(func() -> Array:
			var ks := klingen_kapseln()
			if nur_klinge:
				var ab := _klinge_ab(_waffe_id())
				if ab > 0.0:
					for k: Array in ks:
						k[0] = (k[0] as Vector3).lerp(k[1] as Vector3, ab)
			return ks + stab_kapseln()
		, "waffe_h_%d" % int(nur_klinge))
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null:
		return []
	return _mit_schichten(func() -> Array:
		var out: Array = []
		for at: Variant in find_children("*", "BoneAttachment3D", true, false):
			var was := String(at.get_meta("was", ""))
			if was == "" or was.contains("shield") or was.contains("bow"):
				continue
			for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
				if mm.visible:
					var rel: Transform3D = at.global_transform.affine_inverse() * mm.global_transform
					var tr: Transform3D = sk.global_transform * sk.get_bone_global_pose(at.bone_idx) * rel
					var sc := absf(tr.basis.get_scale().x)
					var ab := _klinge_ab(_waffen_schluessel(was)) if nur_klinge else 0.0
					for s_k: Array in _mesh_strecken(mm, ab):
						out.append([tr * (s_k[0] as Vector3), tr * (s_k[1] as Vector3), float(s_k[2]) * sc])
		return out
	, "waffe_m_%d" % int(nur_klinge))


## Entdreht beim Laden zweihändige Angriffsbewegungen mit Waffenknochen (Faustgriff), deren Unterarm-Roll-Singularität die Schneide
static func _sk_kette(sk: Skeleton3D, b: int) -> Array:
	var out := []
	var k := b
	while k >= 0:
		out.push_front(k)
		k = sk.get_bone_parent(k)
	return out


static func _sk_lage(sk: Skeleton3D, a: Animation, spuren: Dictionary, kette: Array, t: float) -> Transform3D:
	var g := Transform3D()
	for b: int in kette:
		var nm := sk.get_bone_name(b)
		var r: Transform3D = sk.get_bone_rest(b)
		var td: int = spuren.get("%s|%d" % [nm, Animation.TYPE_ROTATION_3D], -1)
		var to: int = spuren.get("%s|%d" % [nm, Animation.TYPE_POSITION_3D], -1)
		var ts: int = spuren.get("%s|%d" % [nm, Animation.TYPE_SCALE_3D], -1)
		var q: Quaternion = a.rotation_track_interpolate(td, t) if td >= 0 else r.basis.get_rotation_quaternion()
		var o: Vector3 = a.position_track_interpolate(to, t) if to >= 0 else r.origin
		var m: Vector3 = a.scale_track_interpolate(ts, t) if ts >= 0 else r.basis.get_scale()
		g = g * Transform3D(Basis(q).scaled(m), o)
	return g


## um > entdreh_ab_grad (regeln/waffen_stopp.json) gegen den Paralleltransport flach oder überkopf dreht. Schaftachse und Griff bleiben
static func _klinge_entdrehen(sk: Skeleton3D, ap: AnimationPlayer, fg: Variant) -> void:
	var grenze_grad := float(_waffen_stopp_regel().get("entdreh_ab_grad", 0.0))
	if grenze_grad <= 0.0 or sk == null or ap == null:
		return
	var b_la := sk.find_bone("lowerarm_r")
	var b_ha := sk.find_bone("hand_r")
	var b_ua := sk.get_bone_parent(b_la) if b_la >= 0 else -1
	var b_w: int = int(fg._waffe) if fg != null else -1
	if b_la < 0 or b_ha < 0 or b_ua < 0:
		return
	var w_nm := sk.get_bone_name(b_w) if b_w >= 0 else "hand_r"
	var loc_tr := Transform3D.IDENTITY
	var box := AABB()
	var gefunden := false
	for at: Variant in sk.find_children("*", "BoneAttachment3D", true, false):
		if at.bone_name != w_nm:
			continue
		for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
			if not mm.visible:
				continue
			var tr := Transform3D.IDENTITY
			var cur: Node = mm
			while cur != null and cur != at:
				if cur is Node3D:
					tr = (cur as Node3D).transform * tr
				cur = cur.get_parent()
			loc_tr = tr
			box = mm.get_aabb()
			gefunden = true
			break
		if gefunden:
			break
	if not gefunden:
		return
	var halt: Transform3D = fg._halt if fg != null else Transform3D.IDENTITY
	var shaft_ax := box.get_longest_axis_index()
	var thin_ax := box.get_shortest_axis_index()
	var edge_ax := 3 - shaft_ax - thin_ax
	var pa_w := sk.get_bone_parent(b_w) if b_w >= 0 else -1
	var k_ua: Array = _sk_kette(sk, b_ua)
	var k_la: Array = _sk_kette(sk, b_la)
	var k_ha: Array = _sk_kette(sk, b_ha)
	var k_pa_w: Array = _sk_kette(sk, pa_w) if pa_w >= 0 else []
	for nm_raw in ap.get_animation_list():
		var nm := String(nm_raw)
		if nm == "RESET" or nm.begins_with("Tod") or nm in ["Stehen", "Gehen", "Hocke", "Rennen", "Zurück"]:
			continue
		var an := ap.get_animation(nm)
		if an == null or an.has_meta("_entdreht"):
			continue
		var tr_la := -1
		var tr_ha := -1
		var tr_wr := -1
		var tr_wp := -1
		var sp_map := {}
		for tr in an.get_track_count():
			var p := an.track_get_path(tr)
			if p.get_subname_count() < 1:
				continue
			var bn := String(p.get_subname(0))
			var ty := an.track_get_type(tr)
			sp_map["%s|%d" % [bn, ty]] = tr
			var b := sk.find_bone(bn)
			if b == b_la and ty == Animation.TYPE_ROTATION_3D:
				tr_la = tr
			elif b == b_ha and ty == Animation.TYPE_ROTATION_3D:
				tr_ha = tr
			elif b == b_w and ty == Animation.TYPE_ROTATION_3D:
				tr_wr = tr
			elif b == b_w and ty == Animation.TYPE_POSITION_3D:
				tr_wp = tr
		if tr_la < 0 or tr_ha < 0:
			continue
		var nkeys := an.track_get_key_count(tr_la)
		if nkeys < 3:
			continue
		var shafts: Array[Vector3] = []
		var edges: Array[Vector3] = []
		var pt_edges: Array[Vector3] = []
		var cum_arc: Array[float] = []
		var raw_deltas: Array[float] = []
		var times: Array[float] = []
		for k in nkeys:
			var t := an.track_get_key_time(tr_la, k)
			times.append(t)
			var g_ha: Transform3D = _sk_lage(sk, an, sp_map, k_ha, t)
			var gm: Transform3D = g_ha * halt * loc_tr
			var s := gm.basis[shaft_ax].normalized()
			var e := gm.basis[edge_ax].normalized()
			shafts.append(s)
			edges.append(e)
			if k == 0:
				pt_edges.append(e)
				cum_arc.append(0.0)
			else:
				var ps := shafts[k - 1]
				cum_arc.append(cum_arc[k - 1] + acos(clampf(ps.dot(s), -1.0, 1.0)))
				var pe := (Quaternion(ps, s) * pt_edges[k - 1]).normalized()
				pe = (pe - s * pe.dot(s)).normalized()
				pt_edges.append(pe)
			raw_deltas.append(atan2(e.cross(pt_edges[k]).dot(s), e.dot(pt_edges[k])))
		var end_err := raw_deltas[nkeys - 1]
		var total_arc := maxf(cum_arc[nkeys - 1], 1e-5)
		var deltas: Array[float] = []
		var max_abs := 0.0
		for k in nkeys:
			var te := (Basis(shafts[k], -end_err * (cum_arc[k] / total_arc)) * pt_edges[k]).normalized()
			var d := atan2(edges[k].cross(te).dot(shafts[k]), edges[k].dot(te))
			deltas.append(d)
			max_abs = maxf(max_abs, absf(d))
		if rad_to_deg(max_abs) < grenze_grad:
			an.set_meta("_entdreht", true)
			continue
		var prev_la := Quaternion.IDENTITY
		var prev_ha := Quaternion.IDENTITY
		var prev_wr := Quaternion.IDENTITY
		var neue_la: Array[Quaternion] = []
		var neue_ha: Array[Quaternion] = []
		var neue_wp: Array[Vector3] = []
		var neue_wr: Array[Quaternion] = []
		for k in nkeys:
			var t := times[k]
			var rot_s := Basis(shafts[k], deltas[k])
			var g_ua: Transform3D = _sk_lage(sk, an, sp_map, k_ua, t)
			var g_la: Transform3D = _sk_lage(sk, an, sp_map, k_la, t)
			var g_ha: Transform3D = _sk_lage(sk, an, sp_map, k_ha, t)
			var q_la_old := an.rotation_track_interpolate(tr_la, t)
			var d_in_la := (g_la.basis.orthonormalized().inverse() * rot_s * g_la.basis.orthonormalized()).get_rotation_quaternion()
			var tw_la := Quaternion(0.0, d_in_la.y, 0.0, d_in_la.w)
			tw_la = tw_la.normalized() if tw_la.length_squared() > 1e-8 else Quaternion.IDENTITY
			var q_la_new := (q_la_old * tw_la).normalized()
			var g_la_new_basis := g_ua.basis.orthonormalized() * Basis(q_la_new)
			var g_ha_new := Transform3D(rot_s * g_ha.basis, g_ha.origin)
			var q_ha_new := (g_la_new_basis.inverse() * g_ha_new.basis.orthonormalized()).get_rotation_quaternion().normalized()
			if k > 0:
				if prev_la.dot(q_la_new) < 0.0:
					q_la_new = -q_la_new
				if prev_ha.dot(q_ha_new) < 0.0:
					q_ha_new = -q_ha_new
			prev_la = q_la_new
			prev_ha = q_ha_new
			neue_la.append(q_la_new)
			neue_ha.append(q_ha_new)
			if tr_wr >= 0 or tr_wp >= 0:
				var soll: Transform3D = g_ha_new * halt
				var g_pa: Transform3D = _sk_lage(sk, an, sp_map, k_pa_w, t) if pa_w >= 0 else Transform3D.IDENTITY
				var lokal: Transform3D = g_pa.affine_inverse() * soll
				neue_wp.append(lokal.origin)
				var q_wr := lokal.basis.orthonormalized().get_rotation_quaternion().normalized()
				if k > 0 and prev_wr.dot(q_wr) < 0.0:
					q_wr = -q_wr
				prev_wr = q_wr
				neue_wr.append(q_wr)
		for k in nkeys:
			an.track_set_key_value(tr_la, k, neue_la[k])
			if k < an.track_get_key_count(tr_ha):
				an.track_set_key_value(tr_ha, k, neue_ha[k])
			if tr_wp >= 0 and k < an.track_get_key_count(tr_wp):
				an.track_set_key_value(tr_wp, k, neue_wp[k])
			if tr_wr >= 0 and k < an.track_get_key_count(tr_wr):
				an.track_set_key_value(tr_wr, k, neue_wr[k])
		an.set_meta("_entdreht", true)


func hurt(after_ms: int, dies: bool, schwer := false, art := "", von := Vector3.INF) -> void:
	# 406: mit Schild erst die Abwehr (vor dem Aufschlag), die nicht hält: beim Aufschlag Treffer mit dem Schild oben. 709 (Chef
	# 08.11., 21:36: die Angriffe sollen den Gegner treffen; t269.21, Chef 16:06: „Schild immer gehoben“): im Nahkampf nur noch gegen
	# Geschosse; Biss und Hieb, die treffen, kommen am Schild vorbei an den Körper (Figur._bite_plan, _held_schlag)
	if art == "fern" and blockt() and not dies and not sturz_vorweg:
		abwehr(after_ms, art)
	if after_ms > 0:
		await get_tree().create_timer(after_ms / 1000.0).timeout
	if hurt_at < 0.0:
		model_rest = model.position - taumel_off - hub_off     # 1036: ohne das Schwanken des Betäubten
	# 249: wie im alten MARS nur Zittern und Blut; das orange Aufleuchten wirkte als greller Scherenschnitt (Prüfer 26.10.)
	hurt_at = kampfort.clock_ms
	zittern_von = von
	_schnaufen(0.8)
	if dies:
		die()
	elif liegt_lage != "":
		pass     # 438a: im Liegen nur Zittern und Blut
	elif not weg.is_empty() and lunging():
		pass     # 438: unterwegs nur das Zittern; vorher spielte es Treffer, dann Stehen und glitt so 1 m weiter
	elif flieht and tween != null and tween.is_running():
		pass     # (5a, Prüfer 14.12.): wer rennend flieht, zittert nur; das Zucken löste das Rennen ab, er glitt ohne Beine weiter
	elif _ss() and not down:
		var tn := "SS_GetHitHeavyFront" if schwer else "SS_GetHitLightFront"
		# 438a Teil 2 (zwei Prüfer zu Film 27, Bild 1171; Sokrates 13.12., 01:37): im Zucken aus der genannten Abwehr drehte der Rumpf
		# den gehaltenen Schild fast waagerecht über den Wolf und 17 cm in dessen Schnauze. Wird er aus dieser Abwehr gebissen, bleibt
		# er in ihr und ruckt nur vom Beißer weg (ruckt_vom_biss), dann zurück in die Grundhaltung
		if _biss_ruck and not schwer and _wehr_name != "" and String(anim.assigned_animation) == _wehr_name:
			_biss_ruck = false
			_biss_halt = true
			if anim.is_playing():
				anim.pause()
			var d: Dictionary = sturz_regel.get("biss_ruck", {})
			get_tree().create_timer(float(d.get("hin_s", 0.1)) + float(d.get("halt_s", 0.3))).timeout.connect(func() -> void:
				_biss_halt = false
				if liegt_lage == "" and not down:
					_idle_wenn_frei())
		elif anim.has_animation(tn):
			_biss_ruck = false
			# 438a (biss_2071, GRIMM: Grimmzahn hat den Kopf nach der Regel am Körper, im Zucken schwang das Schwert 1 Bild lang
			# 6 bis 16 cm durch ihn): aus der Abwehr, die die Ebene zu diesem Treffer nannte, bleiben beide Arme in ihr (dort
			# sind Schild und Klinge frei von der Spitze, ebene.gd vorstoss), wie unten bei Stab und Dolch; Rumpf und Kopf zucken
			if not (_arme_aus_wehr and schild_halt != null and schild_halt.active):     # knocked_down hält sie schon
				_schild_halten(true, false, WAFFEN_ARME if _wehr_name != "" and String(anim.assigned_animation) == _wehr_name else SCHILD_ARM)
			_arme_aus_wehr = false
			_play(tn, 0.06)
			# blick_2179 mit Kerben (Lauf 48199098514, RUDEL: der Held schlägt gleich nach dem Treffer zurück, das Ende des Zuckens
			# löste die Wende vor dem Hieb durch die Grundhaltung ab, der Hieb setzte den Rumpf dann 46° in einem Bild): läuft schon
			# die Wende, bleibt sie; sie hält den Schildarm selbst und endet in der Grundhaltung
			get_tree().create_timer(anim.get_animation(tn).length - 0.1).timeout.connect(func() -> void:
				if String(anim.current_animation).begins_with("Drehen"):
					return
				_schild_halten(false)
				# schlägt er schon wieder zu, bleibt der Hieb: ohne Weg der Ebene (weg leer) stellte das Ende des Zuckens ihn ein Bild
				# nach Beginn des Hiebs in die Grundhaltung, der Treffer zählte, das Schwert blieb 0,9 m vor dem Ziel (gemessen 22.12., 00:47)
				if lunging() and String(anim.current_animation) == schlag_name:
					return
				_idle_wenn_frei())
	else:
		# wolf_mess_438 (Lauf 47347345086: im Zucken schwang der Kleriker den Stab 6 cm in den Wolf, der ihn gebissen hatte): wer eine
		# Waffe trägt, hält im Zucken beide Arme in ihrer Haltung wie der Schildarm (1363); Rumpf und Kopf zucken wie bisher
		var arme := not down and not traegt().is_empty()
		if arme:
			_schild_halten(true, false, WAFFEN_ARME)
		# 2.13 Kobold (Chef 10.12., 22:19 „Ja zu 1 und 2“; 14:44 „Mehrere Variationen, was Angriff, Verteidigung, Sterben betrifft“): wer
		# eine zweite Trefferbewegung hat (Kobold, Goblin: Treffer2), zuckt abwechselnd, nie zweimal gleich
		var tn := "Treffer"
		if fighter.monster != null and anim and anim.has_animation("Treffer2"):
			treffer_nr += 1
			tn = "Treffer2" if treffer_nr % 2 == 0 else "Treffer"
		if halt != null: _dreh_ab()
		_play(tn, 0.05)
		var ts: float = maxf(0.45, anim.get_animation(tn).length / float(tempo.get(tn, 1.0)) - 0.1) if tn != "Treffer" else 0.45
		get_tree().create_timer(ts).timeout.connect(func() -> void:
			if arme:
				_schild_halten(false)
			_idle_wenn_frei())


func dodge(after_ms: int, nm := "", von := Vector3.INF) -> void:
	var drehte := false
	if _ebene_bild() and not down and liegt_lage == "" and fighter.monster == null and von != Vector3.INF and after_ms > 100 and _wende_da() and not (tween and tween.is_running()):
		var zu := von - global_position
		zu.y = 0.0
		var dz := absf(angle_difference(rotation.y if is_nan(blick_soll) else blick_soll, atan2(zu.x, zu.z)))
		if zu.length() > 0.01 and dz > deg_to_rad(PARTEI_WENDE_MIN):
			_drehe_vor(zu, minf(rad_to_deg(dz) / PARTEI_DREH_VOR_DPS, after_ms / 1000.0))
			drehte = true
	await get_tree().create_timer(after_ms / 1000.0).timeout
	if liegt_lage != "":
		return     # 438a: wer liegt, weicht nicht aus
	if not drehte:
		_dreh_ab()
	_schnaufen(0.8)
	# 348.12f: mit Wurzelweg zur Seite oder zurück, wie die Quelle (Ausweichen links nicht: Kopf unter den Vorderbeinen, Prüfer r7),
	# dann heim; [nm] wählt (Probe SCHAU=ort), sonst der Zufall
	# 593 (Chef 05.11., 19:2x, Build 266: „Ausweichbewegungen müssen nicht links – rechts sein, sondern können auch rückwärts gehen
	# (so als Alternative)“): jedes dritte Ausweichen rückwärts, reihum statt Zufall (wie die Abwehr), nur wenn dort Platz ist; mit
	# eigener Bewegung der Quelle (Ratte: dodgeBackwards), sonst rasch rückwärts im Gang (Spinne; Grak mit Jog_Bwd „Zurück“)
	ausweich_nr += 1
	# 2188.4 Teil 2: die Ebene kennt das Ausweichen nicht; mit ihr weicht jeder am Ort aus (die Bewegung ohne Wurzelweg), er bleibt
	# auf ihrem Punkt
	if _ebene_bild() and not down:
		var na := nm if nm != "" else ("Ausweichen" if anim and anim.has_animation("Ausweichen") else "")
		# 2.13 Kobold (Chef 10.12., 22:19): wer eine Abwehr hat (Kobold, Goblin), wehrt jeden zweiten Angriff ab, statt auszuweichen
		if nm == "" and fighter.monster != null and anim and anim.has_animation("Abwehr") and _parade_gegner_namen().is_empty():     # (10) 2b: wer pariert, dem sagt die Regel, wann
			if ausweich_nr % 2 == 0:
				na = "Abwehr"
		if na != "" and anim and anim.has_animation(na):
			if fighter.monster == null:
				_reichweite_merken(na)
			if tween and tween.is_running():
				return     # mitten in seinem eigenen Weg der Ebene: kein Ausweichen
			_play(na, 0.05)
			bahn = []
			tween = create_tween()
			tween.tween_interval(anim.get_animation(na).length)
			tween.tween_callback(_nach_ausweichen)
		return     # ohne eigene Ausweichbewegung (Schnecke): kein Weg, den die Ebene nicht kennt
	if nm == "" and not down and not lunging() and (ausweich_nr + hash(String(fighter.id))) % 3 == 0:
		if weg.has("Ausweichen zurück") and weg.has("Ausweichen links") and anim.has_animation("Ausweichen zurück") and _weg_frei("Ausweichen zurück"):
			nm = "Ausweichen zurück"
		elif not weg.has("Ausweichen zurück") and weg.has("Ausweichen") and _absetzen_rasch():
			return
	# 1589.4 (wolf_mess_438 FIGHTER Bild 2537: Wolf 3 wich mit „Ausweichen links“ 0,17 m in den Helden, der zum Hieb vor ihm stand):
	# auch die Seite, die _ausweich_seite wählt, nur mit freiem Weg (_satz_frei unten); vorher galt die Prüfung nur ohne diese Wahl
	var selbst := nm == ""
	if nm == "" and weg.has("Ausweichen links"):
		nm = _ausweich_seite()
	if nm == "":
		nm = "Ausweichen zurück" if weg.has("Ausweichen zurück") and randf() < 0.5 else "Ausweichen"
	# 863 (Chef 11.11., 20:45, t277.14: „ging dann … links ein bisschen zurück und steht jetzt neben der anderen … oder halb auf ihr
	# rauf“; nachgestellt ruhe_863 HERO=CLERIC MERC=FIGHTER, Seed 1, Build 277 mit Kaufratte: Ratte 1 wich mit „Ausweichen links“
	# 14 cm neben Ratte 3 und blieb nach 703 A dort stehen): nur ein Satz, dessen Weg frei ist; sonst ein anderer, sonst rasch
	# rückwärts im Gang, sonst am Ort
	var am_ort := false
	if selbst and weg.has(nm) and anim and anim.has_animation(nm) and not down and not lunging() and not _satz_frei(position, basis, nm):
		var frei := ""
		for n2 in ["Ausweichen", "Ausweichen links", "Ausweichen zurück"]:
			if n2 != nm and weg.has(n2) and anim.has_animation(n2) and _satz_frei(position, basis, n2):
				frei = n2
				break
		if frei != "":
			nm = frei
		elif weg.has("Rennen") and weg.has("Gehen") and not flieht and _ausweichen_rueckwaerts():
			return
		else:
			am_ort = true
	if am_ort:
		_play(nm, 0.05)
		bahn = []
		tween = create_tween()
		tween.tween_interval(anim.get_animation(nm).length)
		tween.tween_callback(_nach_ausweichen)
		return
	if weg.has(nm) and anim and anim.has_animation(nm) and not down and not lunging():
		# 348.12: Graks Ausweichen (Seitenlauf der UAL Pro) beginnt mitten im Schritt; aus dem Stehen weicher hinein
		_play(nm, 0.2 if _zweibeiner() else 0.05)
		var o := position
		var b := basis
		var bl: float = anim.get_animation(nm).length
		tween = create_tween()
		bahn = [_weg_at(o, b, nm, bl)]     # 703 A: Ziel des Satzes ist der neue Stand, nicht der Platz
		tween.tween_method(func(x: float): position = _weg_at(o, b, nm, x), 0.0, bl, bl)
		tween.tween_callback(_nach_ausweichen)
		return
	# 717 (Chef 09.11., 08:51: „ansonsten weicht es zurück und das macht es rückwärts … rückwärts springen, ist mir völlig wurscht“;
	# F7): der Satz im Lauf zur Seite drehte dem Helden den Rücken zu (kurven_682: 0,2–0,9 s je Kampf). Ohne eigene Ausweichbewegung
	# weicht er jetzt rasch rückwärts aus, gerade oder schräg zurück, wo Platz ist; 1589.4 (DESIGN-GEGNER 5: kein Bogen, nie der Rücken):
	# der Satz im Lauf (Dubins-Bogen, Kaufwolf 27.10.) fällt; ist hinten kein Platz, weicht er am Ort aus
	if weg.has("Rennen") and weg.has("Gehen") and not down and not lunging() and not flieht and _ausweichen_rueckwaerts():
		return
	# 1321 (wolf_mess_438 Klosterschüler mit Stab: die Bewegung „Ausweichen“ am Ort schwingt den Stab bis 1,2 m nach vorn, 0,11 m in den Wolf, der
	# knapp daneben biss): reicht ein Ding in der Hand beim Ausweichen bis an einen nahen Gegner, weicht der Held einen Schritt zurück
	if fighter.monster == null and _ausweichen_zurueck_held():
		return
	_reichweite_merken("Ausweichen")
	_play("Ausweichen", 0.05)
	get_tree().create_timer(0.45).timeout.connect(_idle_wenn_frei)


## 1321: Ding in der Hand (Stab, Klinge) während der Bewegung „Ausweichen“ gegen die Kapseln naher Gegner, wie wolf_mess_438 „Klinge
## durch einen Wolf“; die Strecken einmal je Figur abgetastet (_hieb_bahn, über die Knochen, nicht über BoneAttachment3D, das beim
## Abtasten nicht nachzieht). Der Wolf steht beim Aufruf AUSWEICH_VOR_MS vor dem Aufschlag, sein Kopf kommt noch näher: AUSWEICH_LUFT_M
const AUSWEICH_SCHRITT_M := 0.55
const AUSWEICH_SCHRITT_S := 0.35
const AUSWEICH_LUFT_M := 0.15
func _ausweich_tiefe(o: Variant, an := Vector3.INF) -> float:
	var bahn_a: Array = _hieb_bahn("Ausweichen")
	if bahn_a.is_empty():
		return -INF
	var tr := Transform3D(Basis(Vector3.UP, rotation.y), global_position if an == Vector3.INF else an)
	var ks: Array = o.kapseln()
	var tief := -INF
	# 1589.4 (biss_1284 Kleriker mit Stab, Seed 7: das Ausweichen am Ort schob den Körper 0,24 m vor, die Zähne der Ratte, 0,12 m vor ihm
	# geplant, lagen 0,12 m in ihm): neben dem Ding in der Hand (st[1]) auch der Körper in der Bewegung (st[2])
	for st: Array in bahn_a:
		for w: Array in st[1] + st[2]:
			var a0: Vector3 = tr * (w[0] as Vector3)
			var a1: Vector3 = tr * (w[1] as Vector3)
			for c: Array in ks:
				var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(a0, a1, c[0], c[1])
				tief = maxf(tief, float(c[2]) + float(w[2]) - pq[0].distance_to(pq[1]))
	return tief


func _ausweichen_zurueck_held() -> bool:
	if down or anim == null or kampfort == null or not anim.has_animation("Ausweichen"):
		return false
	var nah: Variant = null
	var tief := -INF
	for o: Variant in kampfort.figures.values():
		if o == self or not o.visible or o.down or o.fighter.side == fighter.side:
			continue
		if Vector2(o.position.x - position.x, o.position.z - position.z).length() > 3.0 * _scale():
			continue
		var t := _ausweich_tiefe(o)
		if t > tief:
			tief = t
			nah = o
	if OS.get_environment("SCHAU_1321") != "":
		print("438 DIAG 1321 %s prüft: nah %s, Ding beim Ausweichen %.2f m im Gegner (Grenze −%.2f)" % [fighter.id, nah.fighter.id if nah != null else "-", tief, AUSWEICH_LUFT_M])
	if nah == null or tief < -AUSWEICH_LUFT_M:
		return false
	var weg_von := Vector3(position.x - nah.position.x, 0.0, position.z - nah.position.z)
	if weg_von.length() < 0.01:
		return false
	# 1321 (Lauf 503, am Rechner nachgestellt: Held mit Stab am linken Rand, der Schritt gerade zurück führte aus dem Bild, er wich am Ort
	# aus und der Stab fuhr 0,05 m durch Wolf 3): gerade zurück, sonst schräg bis zur Seite, auch kürzer; der Platz frei, im Bild
	# und das Ding in der Hand dort weit genug vom Gegner
	var blick := Vector3(sin(rotation.y), 0.0, cos(rotation.y))
	var ziel := Vector3.INF
	for w: float in [0.0, 30.0, -30.0, 60.0, -60.0, 90.0, -90.0]:
		for k: float in [1.0, 0.7]:
			var q: Vector3 = position + weg_von.normalized().rotated(Vector3.UP, deg_to_rad(w)) * AUSWEICH_SCHRITT_M * k * _scale()
			var ok: bool = _stand_frei(q, null) and _im_bild(q, blick) and _ausweich_tiefe(nah, Vector3(q.x, global_position.y, q.z)) < -AUSWEICH_LUFT_M
			if OS.get_environment("SCHAU_1321") != "":
				print("438 DIAG 1321 %s Schritt %.0f° ×%.1f nach %s: %s" % [fighter.id, w, k, q, "ja" if ok else "nein"])
			if ok:
				ziel = q
				break
		if ziel != Vector3.INF:
			break
	if ziel == Vector3.INF:
		return false
	if OS.get_environment("SCHAU_1321") != "":
		print("438 DIAG 1321 %s weicht zurück vor %s" % [fighter.id, nah.fighter.id])
	_dreh_ab()
	var nm := _gang_ss("Zurück")
	if nm == "Zurück":
		nm = "Gehen"
	var v := maxf(_held_mps(nm) if kauf else WALK_MPS, 0.1)
	if anim.has_animation(nm):
		_guard(true)
		anim.play(nm, 0.08, clampf(ziel.distance_to(position) / AUSWEICH_SCHRITT_S / v, 1.0, WALK_MAX) * (1.0 if nm.begins_with("SS_") else -1.0))
	bahn = [ziel]
	tween = create_tween()
	tween.tween_property(self, "position", ziel, AUSWEICH_SCHRITT_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void: _guard(false); _idle())
	tween.tween_interval(0.25)
	tween.tween_callback(func() -> void: _held_heim_vor())
	return true


## 1321: nach dem Schritt zurück wieder vor auf den Platz, das Gesicht zum Gegner
func _held_heim_vor() -> void:
	var d := home - position
	d.y = 0.0
	if d.length() < 0.05:
		return
	var nm := _gang_ss("Gehen")
	var v := maxf(_held_mps(nm) if kauf else WALK_MPS, 0.1)
	if anim and anim.has_animation(nm):
		anim.play(nm, 0.12, 1.0)
	tween = create_tween()
	tween.tween_property(self, "position", home, d.length() / v)
	tween.tween_callback(func() -> void: _face(); _idle())


## 988 (wolf_mess_438 Lauf 369, CLERIC ohne Schild nach BRS, Bild 1330: Ausweichen auf der Stelle, die Brust neigt sich 11 px über
## den linken Rand, die Linse ging erst im selben Bild zurück, rand_z 0,98 → 0,97): die Haltungen einer Bewegung auf der Stelle einmal
## abgetastet, als Punkte der Kapseln im eigenen Maß ([Ort, Halbmesser]); _rand_kamera nimmt sie, solange die Bewegung läuft, und geht
## so schon zu Beginn so weit zurück, wie die Figur sich neigen wird
const REICHWEITE_PROBEN := 8
var reichweite := {}     # Bewegung -> [[Vector3 im Maß der Figur, Halbmesser]]
func _reichweite_merken(nm: String) -> void:
	if anim and not anim.has_animation(nm):
		nm = ALIAS.get(nm, nm)     # wie _play: unter dem Namen, den current_animation dann zeigt
	if reichweite.has(nm) or anim == null or not anim.has_animation(nm) or model == null:
		return
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return
	var vor := String(anim.current_animation)
	var vor_t: float = anim.current_animation_position if vor != "" else 0.0
	var vor_v: float = anim.get_playing_speed() if vor != "" else 1.0
	var l: float = anim.get_animation(nm).length
	var inv := global_transform.affine_inverse()
	var pts: Array = []
	anim.play(nm, 0.0)
	for i in REICHWEITE_PROBEN + 1:
		anim.seek(l * i / float(REICHWEITE_PROBEN), true)
		sk.force_update_all_bone_transforms()
		for c in kapseln():
			pts.append([inv * (c[0] as Vector3), float(c[2])])
			pts.append([inv * (c[1] as Vector3), float(c[2])])
	if vor != "":
		anim.play(vor, 0.0, vor_v)
		anim.seek(vor_t, true)
	else:
		anim.stop()
	sk.force_update_all_bone_transforms()
	reichweite[nm] = pts


## 703 A (Chef 08.11., 21:36: „wenn sie ausgewichen sind, einfach stehen bleiben … Braucht man doch gar nicht.“; ändert F5):
## nach dem Ausweichen bleibt die Figur, wo sie hinsprang, und dreht sich nur wieder zum Gegner; zurück auf den Platz kommt sie mit
## ihrem eigenen Zug (der Heimweg nach Angriff, Biss oder Platzwechsel). Nur wer zu weit vom Platz abkäme (mehrmals hintereinander
## ausgewichen) oder aus dem Bild, geht gleich heim, sonst liefe er Satz um Satz davon.
const AUSWEICH_BLEIB_MAX := 2.5     # m (Modellmeter × Skala) vom Platz
func _nach_ausweichen() -> void:
	var d := Vector2(home.x - position.x, home.z - position.z).length()
	# 2188.4 Teil 2: die Ebene kennt das Ausweichen nicht; danach zurück an ihren Punkt, rückwärts, wenn er vom Feind weg liegt
	if _ebene_bild():
		if d > 0.05:
			_zum_punkt()
		else:
			_turn_home()
		return
	if d > AUSWEICH_BLEIB_MAX * _scale() or not _im_bild(position, Vector3(sin(rotation.y), 0.0, cos(rotation.y))):
		_walk_home()
		return
	if OS.get_environment("SCHAU_MESS") != "":
		print("Ausweichen %s bleibt %.2f m vom Platz" % [fighter.id, d])
	_turn_home()


## 348.12 (Chef 15:23: „Animation … beim Ausweichen“): Grak setzt zur Seite (Seitenlauf der UAL Pro, 1,7 m); zu der, deren Weg von den
## anderen am freiesten ist, bei gleich viel Luft zur Mitte des Kampforts hin
func _ausweich_seite() -> String:
	var best := "Ausweichen"
	var wert := -INF
	for nm in ["Ausweichen", "Ausweichen links"]:
		if not weg.has(nm):
			continue
		var ende := _weg_at(position, basis, nm, (weg[nm].size() - 1) / weg_fps)
		var w := minf(_seg_gap(position, ende, null), 0.3) - ende.length() * 0.01
		if w > wert:
			wert = w
			best = nm
	return best


## nach dem Biss ohne „Ausweichen zurück“ der Quelle so weit (Modellmeter) rückwärts, bevor es sich umdreht (Kopf bleibt vor der Heldin)
const ABSETZEN := 0.6

var ausweich_nr := 0     # 593: zählt das Ausweichen, jedes dritte rückwärts
const AUSWEICH_RUECK_TEMPO := 1.8     # 593: rückwärts im Gang so rasch wie der Satz (546: Gehen × 1,8), nie als Schlaftablette


## 863: geht der Wurzelweg [nm] von [o] mit [b] frei? Rumpf an fünf Punkten des Wegs nicht enger als jetzt (höchstens PLATZ_LUFT
## verlangt, wie _ausweichen_rueckwaerts) und im Bild; [skip] zählt nicht (das Ziel des Bisses)
func _satz_frei(o: Vector3, b: Basis, nm: String, skip = null) -> bool:
	var yaw := atan2(b.z.x, b.z.z)
	var blick := Vector3(sin(yaw), 0.0, cos(yaw))
	var g0 := minf(_rumpf_luft(o, yaw, skip), PLATZ_LUFT)
	var bl: float = (weg[nm].size() - 1) / weg_fps
	for i in range(1, 6):
		var p := _weg_at(o, b, nm, bl * i / 5.0)
		if _rumpf_luft(p, yaw, skip) < g0 or not _im_bild(p, blick):
			return false
	return true


## 593: geht der Wurzelweg der Bewegung [nm] frei (Abstand zu den anderen wie _ausweich_seite) und bleibt im Bild?
func _weg_frei(nm: String) -> bool:
	var ende := _weg_at(position, basis, nm, (weg[nm].size() - 1) / weg_fps)
	return _seg_gap(position, ende, null) >= 0.25 and _im_bild(ende, Vector3(sin(rotation.y), 0.0, cos(rotation.y)))


## 2098 (wege_15894 GRABHUNDE hound1 19,7 s: seit AUFZUG 1,65 liegt der Punkt hinten im Bild, der Grabhund wich 0,6 m rückwärts im
## Gang vom Helden weg; DESIGN-GEGNER.md 2/5: Stur weicht nie, Untote und Krogg setzen sich nicht ab): Sture weichen nicht rückwärts im
## Gang (_absetzen_rasch, _ausweichen_rueckwaerts), sondern mit ihrem Satz oder am Ort und drehen sich danach zum Gegner (_nach_ausweichen)
func _stur_2098() -> bool:
	return fighter.monster != null and not Arena.setzt_ab(String(fighter.monster.get("id", "")))


## 593: rasch rückwärts absetzen (ABSETZEN), Gesicht zum Gegner, dann heim; false, wenn hinten kein Platz ist oder es aus dem Bild ginge
func _absetzen_rasch() -> bool:
	if _stur_2098():
		return false
	var rn := "Zurück" if weg.has("Zurück") and anim.has_animation("Zurück") else "Gehen"
	if not weg.has(rn) or not anim.has_animation(rn):
		return false
	var g0 := minf(_rumpf_luft(position, rotation.y), PLATZ_LUFT)
	var zurueck := position - Vector3(basis.z.x, 0.0, basis.z.z).normalized() * ABSETZEN * _scale()
	if _rumpf_luft(zurueck, rotation.y) < g0 or not _im_bild(zurueck, Vector3(sin(rotation.y), 0.0, cos(rotation.y))):
		return false
	var k := 1.0 if rn == "Zurück" else AUSWEICH_RUECK_TEMPO
	bahn = [zurueck]
	tween = create_tween()
	tween.tween_callback(func(): gang = "zurück"; anim.play(rn, 0.1, k if rn == "Zurück" else -float(tempo.get("Gehen", 1.0)) * k))
	_lauf(tween, position, zurueck, rn, k)
	tween.tween_callback(_nach_ausweichen)
	return true


## 717: rasch rückwärts ausweichen (AUSWEICH_RUECK_M), das Gesicht zum Helden, gerade, schräg oder seitlich zurück, je nachdem wo der
## Rumpf frei bleibt und die Figur im Bild; danach bleibt er dort (703 A, _nach_ausweichen); false, wenn nirgends Platz ist
const AUSWEICH_RUECK_M := 1.0      # Modellmeter (× Größe): so weit zurück wie der alte Satz zur Seite in der Breite
const AUSWEICH_SATZ_TEMPO := 2.4   # × Gehen rückwärts: Schrittfolge im Satz
const AUSWEICH_SATZ_MPS := 3.4     # m/s im Mittel, über SATZ_MPS 3,0 (546: „Schlaftabletten“)
func _ausweichen_rueckwaerts() -> bool:
	if _stur_2098():
		return false
	var g0 := minf(_rumpf_luft(position, rotation.y), PLATZ_LUFT)
	var fz := Vector3(basis.z.x, 0.0, basis.z.z).normalized()
	var blick := Vector3(sin(rotation.y), 0.0, cos(rotation.y))
	var weit := AUSWEICH_RUECK_M * _scale()
	var seiten: Array = [0.0, 35.0, -35.0, 60.0, -60.0] if (ausweich_nr + hash(String(fighter.id))) % 2 == 0 else [0.0, -35.0, 35.0, -60.0, 60.0]
	# 1589.4 (wolf_mess_438 FIGHTER Bild 2537: Wolf 3 stand nach dem Heimlauf quer, Blick -97° statt 24°, wich „rückwärts“ also
	# seitlich vor den Helden, 1,85 → 1,61 m, und der Hieb des Helden reichte 0,17 m in ihn): Ausweichen führt nie näher an den Feind
	var feind0 := _zum_feind(position).length()
	for w in seiten:
		var ziel := position - fz.rotated(Vector3.UP, deg_to_rad(w)) * weit
		if feind0 > 0.0 and _zum_feind(ziel).length() < feind0:
			continue
		var frei := true
		for i in range(1, 6):
			var p := position.lerp(ziel, i / 5.0)
			if _rumpf_luft(p, rotation.y) < g0 or not _im_bild(p, blick):
				frei = false
				break
		if not frei:
			continue
		bahn = [ziel]
		tween = create_tween()
		# 778 (wolf_mess_438 Build 272: „Gehen zu schnell“ 0,73 m, je im ersten Bild des Satzes, Tempo 1,0, Rumpf 0,18 m): der Satz
		# beginnt mit seinem grössten Tempo (Sinus, auslaufend), _schritt_sync holt das erst ein Bild später ein; gleich im Höchsttempo los
		tween.tween_callback(func(): anim.play("Gehen", 0.08, -float(tempo.get("Gehen", 1.0)) * AUSWEICH_SATZ_TEMPO); anim.speed_scale = 1.6)
		# ein Satz: rasch los, sanft auslaufen (_lauf fuhr gleichmäßig an und brauchte 0,73 s für 1,3 m)
		tween.tween_property(self, "position", ziel, weit / AUSWEICH_SATZ_MPS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_callback(_nach_ausweichen)
		if OS.get_environment("SCHAU_MESS") != "":
			print("Ausweichen %s rückwärts %.0f°, %.2f m" % [fighter.id, w, weit])
		return true
	return false


## Satz beim Ausweichen ohne Wurzelweg der Quelle (Modellmeter, Grad): zur Seite (seitlich, zurück), schräg zurück (seitlich, zurück),
## Drehung am Ende zur Seite bzw. schräg zurück
const AUSWEICHEN := [1.0, 0.0, 0.5, 0.9, 90.0, 120.0]     # r3c: mit Blick geradeaus zur Seite brauchte der Pfad Schleifen (3,5 m), mit 90° 1,6 m


func die() -> void:
	_dreh_ab()
	down = true
	ausholen(false)     # 1000: die Axt sinkt mit dem Fall (die Schicht gibt dem Tod nach)
	if atem != null:
		atem.active = false     # 453.1: der Tote atmet nicht
	if not weg.is_empty() and tween and tween.is_running():
		tween.kill()     # 348.12f: im Lauf getroffen, liegt es, wo es fällt
	dead_at = int(kampfort.clock_ms)
	if _schatten_tw:
		_schatten_tw.kill()
	if liegt_lage != "":
		# 438a: wer am Boden stirbt, bleibt liegen (die Sterbebewegung beginnt im Stand); wer sich schon aufrappelt oder kniet, sinkt
		# auf demselben Weg zurück (die Aufstehbewegung rückwärts)
		_halt_ende()
		sturz_nr += 1
		if sturz_stufe in ["auf", "halt"]:
			var pos: float = anim.current_animation_position
			var nm_a := "Auf_" + liegt_lage
			anim.play(nm_a, 0.0, -float(tempo.get(nm_a, 1.0)))
			anim.seek(pos, true)
	elif anim and anim.has_animation("Tod"):
		# 596 (Chef 05.11., t266: „Sterbeanimation … von Wolf immer gleich und auf die gleiche Seite. Kann man es zumindest an der Achse
		# spiegeln“; Keiler „tot sehr schnell und wenig smooth“): jeder Gegner fällt zufällig zur einen oder anderen Seite (Spiegelung
		# quer zur Blickrichtung), aus der Bewegung weich in den Sturz statt in 0,05 s; hat er mehrere Sterbebewegungen (Tod, Tod2 …),
		# eine davon. Gilt für jedes Modell mit „Tod“ (Bibliothek: sterbe_spiegeln)
		var nm := "Tod"
		if fighter.side == "FOES":
			var alle := ["Tod"]
			for i in range(2, 5):
				if anim.has_animation("Tod%d" % i): alle.append("Tod%d" % i)
			nm = alle[randi() % alle.size()]
			tod_name = nm
			# 1141 r3 (Chef 13.11., 17:16: „Speer links, dann beginnt das Sterben und dann ist der Speer aber rechts“): die Spiegelung
			# tauscht links und rechts, also auch die Hand mit Waffe oder Schild; wer etwas hält, wird nicht gespiegelt (die Goblins
			# fallen dafür mit Tod3 und Tod4 zu beiden Seiten)
			var rd = _ragdoll_bereit()     # 1215: mit Physik fällt er in die Richtung des Treffers, ungespiegelt; die Waffe fällt als Körper
			if rd != null:
				nm = _tod_zur_richtung(alle, rd.treffer.richtung)
				tod_name = nm
			else:
				if ragdoll_nie and tod_treffer.has("von"):     # Film 1215: gebacken in dieselbe Richtung wie der mit Physik daneben
					nm = _tod_zur_richtung(alle, ((global_position - tod_treffer.von) * Vector3(1, 0, 1)).normalized())
					tod_name = nm
				elif randf() < 0.5 and not _haelt_etwas(): sterbe_spiegeln()
				_waffe_faellt()
			var ausweich_dy: float = _tod_ausweich_winkel(nm)
			if absf(ausweich_dy) > 0.01:
				var tw_d := create_tween()
				tw_d.tween_property(self, "rotation:y", rotation.y + ausweich_dy, 0.55).set_delay(0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		anim.play(nm, TOD_BLEND)
		if ragdoll != null:
			ragdoll.sterben(maxf(sterbe_ms() * ragdoll.VORLAUF / 1000.0, ragdoll.VORLAUF_MIN_S), global_position.y, _ragdoll_hindernisse())
			print("1215 Ragdoll %s: %s, %s" % [fighter.id, tod_name, ragdoll.treffer])
	else:
		# 1141 (Chef 13.11., 14:36: „wie Playmobil-Figuren umfallen. Und zwar alle auf die gleiche Seite“): ohne „Tod“ (Ersatz, seit
		# 1141 hat jeder Gegnerkörper einen, tod_1141) wenigstens zufällig zur einen oder anderen Seite, beschleunigt wie ein Fall
		# und am Boden kurz nachgebend statt mit gleichem Tempo steif um 80°
		var seite := 1.0 if randf() < 0.5 else -1.0
		var t := create_tween()
		t.tween_property(model, "rotation:z", deg_to_rad(84) * seite, FALL_MS * 0.8 / 1000.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(model, "rotation:z", deg_to_rad(80) * seite, FALL_MS * 0.2 / 1000.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# 348.12 (Chef 28.10., 15:23: „Krag ist ein Hauptheld, der muss fulminant sterben am Schluss. Nicht einfach ausgeblendet werden,
	# wir brauchen einen Zusammenbruch“): Grak bricht zusammen (Tod aus Death02: in die Knie, dann vornüber) und bleibt liegen
	if fighter.side == "FOES" and Mars.koerper_of(fighter.monster) not in [Mars.GRAK, Mars.KROGG]:     # 494: Krogg bricht zusammen wie Grak
		# MARS: eigene Sterbebilder, dann ausgeblendet (docs/alt/LISTE-MARS.md); Körper und Bodenschatten zusammen (Helfer Lauf 126: der
		# Schatten lag noch allein auf dem Weg)
		await get_tree().create_timer((sterbe_ms() + LIEGT_MS) / 1000.0).timeout
		var t := create_tween()
		t.tween_method(_fade_out, IM_SCHATTEN if schatten_an else 0.0, 1.0, FADE_MS / 1000.0)     # 566: blass im Schatten bleibt blass
		await t.finished
		visible = false
		if ragdoll != null and is_instance_valid(ragdoll):
			ragdoll.raeumen()     # 1215: Körper und gefallene Waffe vergehen mit dem Toten


## 1141 r3: trägt die Figur etwas an einem Knochen (Waffe, Schild, im Modell gebackene Waffe von Grak und Krogg)
func _haelt_etwas() -> bool:
	if model == null:
		return false
	if fighter != null and fighter.monster != null and Mars.koerper_of(fighter.monster) in [Mars.GRAK, Mars.KROGG]:
		return true
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk != null and (sk.find_bone("axt") >= 0 or sk.find_bone("waffe") >= 0 or sk.find_bone("Waffe") >= 0):
		return true
	for at in model.find_children("*", "BoneAttachment3D", true, false):
		if String(at.get_meta("was", "")) != "":
			return true
	return false


## 1141 r2 (Chef 13.11., 16:17: „Waffen sonst wo“): im Fall lässt der Tote los; die Waffe (nicht der Schild am Arm, nicht die im
## Modell gebackene von Grak und Krogg) fällt beschleunigt zu Boden und liegt flach, wo sie aufkommt; sie vergeht mit dem Toten
const WAFFE_LOS := 0.4      # Anteil der Sterbebewegung, ab dem die Hand loslässt
const WAFFE_FALL := 0.32    # s bis zum Boden
func _waffe_faellt() -> void:
	var sk := _find(model, "Skeleton3D") as Skeleton3D if model else null
	if sk == null:
		return
	var los: float = sterbe_ms() * WAFFE_LOS / 1000.0
	for at in sk.get_children():
		if not at is BoneAttachment3D:
			continue
		var was := String(at.get_meta("was", ""))
		if was == "" or was == "waffe-im-modell" or was.contains("shield"):
			continue
		for w in at.get_children():
			if w is Node3D:
				get_tree().create_timer(los).timeout.connect(_waffe_zu_boden.bind(w))


func _waffe_zu_boden(w: Node3D) -> void:
	if not is_instance_valid(w) or not visible:
		return
	var g := w.global_transform
	w.get_parent().remove_child(w)
	add_child(w)
	w.global_transform = g
	# längste Achse des Netzes waagerecht, in ihrer Richtung über dem Boden; dann so tief, dass die tiefste Ecke aufliegt
	var box := AABB()
	var erst := true
	for mi in w.find_children("*", "MeshInstance3D", true, false) + ([w] if w is MeshInstance3D else []):
		var bb: AABB = (w.global_transform.affine_inverse() * (mi as MeshInstance3D).global_transform) * (mi as MeshInstance3D).get_aabb()
		box = bb if erst else box.merge(bb)
		erst = false
	if erst:
		return
	var achse := Vector3.RIGHT if box.size.x >= maxf(box.size.y, box.size.z) else (Vector3.UP if box.size.y >= box.size.z else Vector3.BACK)
	var d: Vector3 = (g.basis * achse).normalized()
	var flach := Vector3(d.x, 0.0, d.z)
	if flach.length() < 0.2:
		flach = global_transform.basis.z
	var q := Quaternion(d, flach.normalized())
	var zb := Basis(q) * g.basis
	var tief := INF
	for i in 8:
		var ecke := box.position + box.size * Vector3(i & 1, (i >> 1) & 1, (i >> 2) & 1)
		tief = minf(tief, (zb * ecke).y)
	var boden: float = global_position.y + 0.01
	var unten := Vector3(g.origin.x, boden - tief, g.origin.z)
	# Drehung und Weg getrennt (gespiegelte Tote, 596: ihre Basis ist gespiegelt, interpolate_with verlöre das Vorzeichen)
	var t := create_tween()
	t.tween_method(func(x: float): w.global_transform = Transform3D(Basis(Quaternion.IDENTITY.slerp(q, x * x)) * g.basis, g.origin.lerp(unten, x * x)), 0.0, 1.0, WAFFE_FALL)


## 1215 (Chef 13.11., 16:25; 15.11., 11:21, 1215a A): physikalisches Sterben (ragdoll.gd) für Gegner auf einem Zweibeiner-Gerüst,
## das ragdoll.gd kennt; Filme gebilligt (Chef 15.11., 13:32), seitdem fest an (Folgeauftrag); RAGDOLL=0 schaltet es zum Vergleich
## ab (gebackene Bewegung wie vorher)
static var ragdoll_probe := OS.get_environment("RAGDOLL") != "0"
## der tödliche Treffer (kampfort.gd, vor hurt): von (Welt, wo der Angreifer beim Treffer steht), art (nah, schwer, pfeil, zauber,
## schild, sprung, still = Gift, Blutung), anteil (Schaden durch höchste Lebenspunkte), kritisch
var tod_treffer := {}
var ragdoll = null
static var ragdoll_alle := false
var ragdoll_nie := false     # Film: dieser stirbt gebacken, der daneben mit Physik

func _ragdoll_bereit():
	if not ragdoll_probe or ragdoll_nie or fighter.side != "FOES" or gespiegelt or model == null:
		return null
	# Grak und Krogg behalten ihren Zusammenbruch (348.12, Chef 28.10., 15:23: „muss fulminant sterben … wir brauchen einen
	# Zusammenbruch“: in die Knie, dann vornüber; abgenommen), außer im Test der Gliedertafel (ragdoll_alle)
	if not ragdoll_alle and Mars.koerper_of(fighter.monster) in [Mars.GRAK, Mars.KROGG]:
		return null
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	var Rd = preload("res://kampf/ragdoll.gd")
	if sk == null or not Rd.frei():
		return null
	var r = Rd.new()
	add_child(r)
	if not r.einrichten(sk, anim, maxf(head().y - position.y, 0.3), "%s/%s" % [Mars.koerper_of(fighter.monster), kit_name()]):
		r.queue_free()
		return null
	var t := tod_treffer.duplicate()
	var von: Vector3 = t.get("von", Vector3.INF)
	if von == Vector3.INF and String(t.get("art", "")) != "still":
		# wer traf, ist nicht bekannt (Probekampf, Knopf): vom nächsten lebenden Gegner weg
		var naechster := INF
		for id in kampfort.figures:
			var o = kampfort.figures[id]
			if o.fighter.side != fighter.side and not o.down and o.global_position.distance_to(global_position) < naechster:
				naechster = o.global_position.distance_to(global_position)
				von = o.global_position
	var richtung := Vector3.ZERO
	if von != Vector3.INF:
		richtung = ((global_position - von) * Vector3(1, 0, 1)).normalized()
	var blick: Vector3 = (global_transform.basis.z * Vector3(1, 0, 1)).normalized()
	r.treffer = {
		"art": String(t.get("art", "nah")), "richtung": richtung, "kritisch": bool(t.get("kritisch", false)),
		"staerke": clampf(0.7 + 0.6 * float(t.get("anteil", 0.5)), 0.7, 1.3),
		# von welcher Seite: der Treffer von rechts vorn dreht die rechte Schulter weg (Hochachse); dazu etwas Zufall
		"seite": clampf(blick.cross(richtung).y * 1.5 + randf_range(-0.35, 0.35), -1.0, 1.0),
		"glied": t.get("glied", "kopf" if t.get("kritisch", false) and randf() < 0.5 else "brust"),
	}
	if String(t.get("art", "")) == "pfeil" and not t.has("glied"):
		r.treffer.glied = ["brust", "oberarm_l", "oberarm_r", "becken", "brust"][randi() % 5]
	r.schatten = get_node_or_null("Bodenschatten")
	ragdoll = r
	return r


## Misst die waagerechte Endlage (Kopf/Rumpf relativ zum Ursprung) einer Sterbebewegung rein mathematisch ohne Live-Skelett zu veraendern.
func _tod_liege_vektor(sk: Skeleton3D, a: Animation) -> Vector3:
	var n_bones: int = sk.get_bone_count()
	if n_bones <= 0:
		return Vector3.ZERO
	var pos_tr: Dictionary = {}
	var rot_tr: Dictionary = {}
	for i: int in a.get_track_count():
		var tp: Animation.TrackType = a.track_get_type(i)
		if tp != Animation.TYPE_POSITION_3D and tp != Animation.TYPE_ROTATION_3D:
			continue
		var bn: String = String(a.track_get_path(i).get_concatenated_subnames())
		var bi: int = sk.find_bone(bn)
		if bi < 0:
			continue
		if tp == Animation.TYPE_POSITION_3D:
			pos_tr[bi] = i
		else:
			rot_tr[bi] = i
	var ziel_idx: int = -1
	for nm_k: String in ["Head", "head", "kopf", "Kopf", "spine_03", "pelvis"]:
		var bk: int = sk.find_bone(nm_k)
		if bk >= 0:
			ziel_idx = bk
			break
	if ziel_idx < 0:
		return Vector3.ZERO
	var kette: Array[int] = []
	var cur: int = ziel_idx
	while cur >= 0:
		kette.push_front(cur)
		cur = sk.get_bone_parent(cur)
	var t_end: float = a.length
	var g_xf: Transform3D = Transform3D.IDENTITY
	for bi: int in kette:
		var rest: Transform3D = sk.get_bone_rest(bi)
		var loc: Vector3 = a.position_track_interpolate(int(pos_tr[bi]), t_end) if pos_tr.has(bi) else rest.origin
		var bas: Basis = Basis(a.rotation_track_interpolate(int(rot_tr[bi]), t_end).normalized()) if rot_tr.has(bi) else rest.basis
		g_xf = g_xf * Transform3D(bas, loc)
	var m_pos: Vector3 = model.transform * (sk.transform * g_xf.origin)
	return Vector3(m_pos.x, 0.0, m_pos.z)


## Dreht einen fallenden Gegner seitlich/weg, wenn seine Sterbebewegung sonst unter den Stiefeln eines stehenden Helden landet.
func _tod_ausweich_winkel(nm: String) -> float:
	if kampfort == null or anim == null or model == null or not anim.has_animation(nm):
		return 0.0
	var sk: Skeleton3D = _find(model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return 0.0
	var pv: Vector3 = _tod_liege_vektor(sk, anim.get_animation(nm))
	if pv.length() < 0.55:
		return 0.0
	var fall_lok: Vector2 = Vector2(pv.x, pv.z)
	var origin: Vector2 = Vector2(global_position.x, global_position.z)
	var feinde: Array[Vector2] = []
	for fid: Variant in kampfort.figures:
		var o: Variant = kampfort.figures[fid]
		if o != self and o != null and is_instance_valid(o) and not bool(o.down) and bool(o.visible) and o.fighter != null and String(o.fighter.side) == "PARTY":
			feinde.append(Vector2(float(o.global_position.x), float(o.global_position.z)))
	if feinde.is_empty():
		return 0.0
	var cur_yaw: float = rotation.y
	var test_min: Callable = func(dy: float) -> float:
		var ang: float = cur_yaw + dy
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		var fv: Vector2 = Vector2(fall_lok.x * ca + fall_lok.y * sa, -fall_lok.x * sa + fall_lok.y * ca)
		var b_end: Vector2 = origin + fv
		var ab: Vector2 = b_end - origin
		var len_sq: float = maxf(ab.length_squared(), 0.0001)
		var best_d: float = INF
		for p: Vector2 in feinde:
			var t: float = clampf((p - origin).dot(ab) / len_sq, 0.0, 1.0)
			best_d = minf(best_d, p.distance_to(origin + ab * t))
		return best_d
	var min_frei: float = 1.05
	var d0: float = float(test_min.call(0.0))
	if d0 >= min_frei:
		return 0.0
	var best_dy: float = 0.0
	var best_score: float = d0
	for deg: float in [90.0, -90.0, 115.0, -115.0, 140.0, -140.0, 180.0]:
		var dy: float = deg_to_rad(deg)
		var d: float = float(test_min.call(dy))
		if d >= min_frei:
			return dy
		if d > best_score:
			best_score = d
			best_dy = dy
	return best_dy


## die Sterbebewegung, die in die Richtung des Stoßes fällt (Goblins: vornüber, rücklings, zu beiden Seiten; die Wurzel kippt)
func _tod_zur_richtung(alle: Array, richtung: Vector3) -> String:
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	var beste := ""
	var wert := -INF
	for nm in alle:
		var a := anim.get_animation(nm)
		var fall := Vector3.ZERO
		for i in a.get_track_count():
			if a.track_get_type(i) == Animation.TYPE_ROTATION_3D and String(a.track_get_path(i).get_concatenated_subnames()) == "root":
				fall = sk.global_transform.basis * (a.rotation_track_interpolate(i, a.length).normalized() * (sk.get_bone_rest(sk.find_bone("root")).basis.inverse() * Vector3.UP))
		fall.y = 0.0
		var w := fall.normalized().dot(richtung) if fall.length() > 0.2 and richtung.length() > 0.2 else randf() * 0.1
		if w > wert:
			wert = w
			beste = nm
	return beste


## was um den Sterbenden steht (lebende Figuren): [Ort, Halbmesser, Höhe]; an ihnen gleitet der Fallende ab
func _ragdoll_hindernisse() -> Array:
	var h := []
	for id in kampfort.figures:
		var o = kampfort.figures[id]
		if o != self and not o.down and o.visible and o.global_position.distance_to(global_position) < 3.0:
			h.append([o.global_position, 0.2, 1.1])
	return h


func kit_name() -> String:
	return String(model.get_meta("kit", model.name)) if model != null else ""


## 596: aus der Bewegung in den Sturz (vorher 0,05 s: der Keiler kippte hart)
const TOD_BLEND := 0.25
var gespiegelt := false
var tod_name := "Tod"     # 596: die gewählte Sterbebewegung (sterbe_ms)

## 596: spiegelt die Figur quer zur Blickrichtung (Modell um 180° gedreht und längs gespiegelt, so bleibt scale.x die Größe, die
## figur.gd an mehreren Stellen liest); Godot kehrt die Flächen gespiegelter Netze selbst um
func sterbe_spiegeln() -> void:
	if model == null or gespiegelt:
		return
	gespiegelt = true
	model.rotation.y += PI
	model.scale.z = -model.scale.z


## 566 (Chef 04.11., 17:15, Build 257: „steht in den Schatten, aber er schaut nicht aus, als würde er im Schatten stehen“): wer „In den
## Schatten“ gegangen ist (Mars hidden, bis zu seinem nächsten Zug Nachteil auf Angriffe gegen ihn), ist nur schwach zu sehen, wie alt
## (SkirmishScreen.kt 1086: Figur und Bodenschatten Alpha 0,4): Raster des Ausblendens zu IM_SCHATTEN, Bodenschatten ebenso blass
const IM_SCHATTEN := 0.6
var schatten_an := false
var _schatten_tw: Tween


func im_schatten(an: bool) -> void:
	if an == schatten_an or dead_at >= 0:
		return
	schatten_an = an
	if _schatten_tw:
		_schatten_tw.kill()
	var von := 0.0 if an else IM_SCHATTEN
	_schatten_tw = create_tween()
	_schatten_tw.tween_method(func(x: float): _fade_out(x), von, IM_SCHATTEN - von, 0.45)


## 785.11 (alt SkirmishScreen.kt 1087: beim Wählen eines Ziels Alpha 0,55 für die, die nicht wählbar sind): gedämpft, solange der
## Spieler ein Ziel wählt; im Schatten bleibt blasser (IM_SCHATTEN)
const GEDAEMPFT := 0.45
var gedaempft_an := false


func gedaempft(an: bool) -> void:
	if an == gedaempft_an or dead_at >= 0:
		return
	gedaempft_an = an
	if _schatten_tw:
		_schatten_tw.kill()
	_fade_out(IM_SCHATTEN if schatten_an else (GEDAEMPFT if an else 0.0))


func _fade_out(x: float) -> void:
	for m in mats:
		m.set_shader_parameter("weg", x)
	var sh := get_node_or_null("Bodenschatten") as MeshInstance3D
	if sh and sh.material_override is ShaderMaterial:
		(sh.material_override as ShaderMaterial).set_shader_parameter("dichte", 0.78 * (1.0 - x))


## 438a: die Lage, in die [von] ihn stößt (weg vom Angreifer), „“ wenn er nicht fallen kann (ohne Schild, andere Waffe, Daten fehlen)
func _sturz_lage(von: Vector3) -> String:
	var w = _in_hand()
	if not _ss() or down or w == null or not String(w.id) in sturz_regel.get("waffen", []) \
			or not _schild() in sturz_regel.get("schilde", []):
		return ""
	var seite := "vorn"
	if von != Vector3.INF:
		var d := global_transform.basis.inverse() * (von - global_position)
		if absf(d.x) > absf(d.z):
			seite = "links" if d.x > 0.0 else "rechts"
		elif d.z < 0.0:
			seite = "hinten"
	var wahl: Array = (sturz_regel.get("lagen", {}).get(seite, []) as Array).filter(func(x): return anim.has_animation("Sturz_" + x) \
			and anim.has_animation("Auf_" + x))
	if wahl.is_empty():
		return ""
	var andere := wahl.filter(func(x): return x != sturz_zuletzt)
	return String(andere[0] if not andere.is_empty() else wahl[0])


## [zu_boden] false: der Sprung traf, die Regeln lassen ihn aber stehen (er taumelt nur)
func knocked_down(von := Vector3.INF, zu_boden := true) -> void:
	_schnaufen(1.0)     # 910: angesprungen und gestürzt strengt an wie ein Treffer (sonst zählten die Bilder danach als Ruhe)
	if liegt_lage != "":
		return
	# 438a (Chef 01.11.; 10.12., 20:12 Auswahl aus Marthas Sichtung, 22:18): der Held mit Schild fällt wirklich und bleibt liegen;
	# die Arme führen Waffe und Schild dabei um Körper und Boden (sturz_frei.json, vorab gerechnet)
	var lage := _sturz_lage(von) if zu_boden else ""
	if lage != "":
		_dreh_ab()
		_schild_halten(false)
		ausholen(false)
		sturz_zuletzt = lage
		tempo["Sturz_" + lage] = float(sturz_regel.get("tempo", {}).get("sturz", 1.0))
		tempo["Auf_" + lage] = float(sturz_regel.get("tempo", {}).get("auf", 1.0))
		liegt_lage = lage
		# die Atemschicht rechnet ihre Achsen für den aufrechten Rumpf (atem.gd: oben aus der Welt); im Liegen hob sie die
		# Schlüsselbeine quer und schob den Schild in den Schwertarm (sturz_kampf_438a). Bis er steht, ruht sie
		if atem != null:
			atem.active = false
		# 438a: aus der Abwehr, die die Ebene nannte (Schild hoch im Bild des Kontakts), schnitt der Schild im Übergang durch
		# Umhang und Oberarm (sturz_kampf_438a, 2 Bilder); von dort eigene Blende
		var aus_wehr := _wehr_name != "" and String(anim.assigned_animation) == _wehr_name
		_play("Sturz_" + lage, float(sturz_regel.get("blende_aus_abwehr_s" if aus_wehr else "blende_s", 0.1)))
		if aus_wehr:
			anim.advance(0.0)     # das erste Bild des Sturzes gilt sofort, nicht erst im nächsten Bild
		_aufrappeln(lage)
		return
	if _ss() and not anim.has_animation("Sturz"):     # 406: mit Schild der schwere Treffer des Satzes, Schild oben
		if _wehr_name != "" and String(anim.assigned_animation) == _wehr_name:     # 438a: wie in hurt, beide Arme bleiben in der Abwehr
			_schild_halten(true, false, WAFFEN_ARME)
			_arme_aus_wehr = true
		_play("SS_GetHitHeavyFront", 0.1)
		get_tree().create_timer(anim.get_animation("SS_GetHitHeavyFront").length - 0.1).timeout.connect(_idle_wenn_frei)
		return
	_play("Sturz" if anim and anim.has_animation("Sturz") else "Treffer", 0.1)


## 438a (Chef 11.12., 06:21: „ich versuche zumindest wieder auf die Knie zu kommen … Entweder, dass ich dann so angeschlagen rumstehe
## … oder dass ich halt noch auf den Knien bin … dann ist es vielleicht auch wieder für den Wolf leichter, irgendein Ziel
## anzugreifen, das nicht flach auf dem Boden liegt“): nach dem Sturz rappelt er sich sofort auf, bis in die Haltung [halt_s] der
## Aufstehbewegung (regeln/sturz.json: je Lage Knie oder angeschlagen, im Wechsel), und bleibt dort, leicht bewegt, bis zu seinem Zug
## (rise). Jedes Bild ist eines der gemessenen Aufstehbewegung (sturz_frei_438a)
var sturz_stufe := ""          # "faellt", "auf" (rappelt sich auf), "halt" (Knie oder angeschlagen), "" steht
var steht_auf := false         # sein Zug kam schon (RISES): er hält nicht mehr an
var halt_tw: Tween = null
var halt_bei := 0.0
var versatz_tw: Tween = null
var modell_grund := Vector3.INF
var sturz_nr := 0              # zählt die Stürze dieser Figur (Wechsel der Haltung, gilt nur noch der jüngste Zeitgeber)
static var halt_zuletzt := -1

## so lange dauern Sturz und Aufstehen (ms), wenn [von] ihn jetzt umstößt; 0, wenn er nicht zu Boden geht. Der Kampfort wartet so
## lange mit dem nächsten Schritt: wer fällt, wird erst wieder angegriffen, wenn er steht (die Ebene kennt nur den Stehenden)
func sturz_dauer_ms(von: Vector3) -> int:
	var lage := _sturz_lage(von)
	if lage == "" or liegt_lage != "":
		return 0
	var T: Dictionary = sturz_regel.get("tempo", {})
	var lang: float = anim.get_animation("Sturz_" + lage).length
	var unten := float(sturz_regel.get("unten_s", {}).get(lage, lang))
	var s := unten / float(T.get("sturz", 1.0)) + maxf(0.0, lang - unten) / float(T.get("nachfedern", T.get("sturz", 1.0))) \
			+ anim.get_animation("Auf_" + lage).length / float(T.get("auf", 1.0)) + float(sturz_regel.get("blende_stand_s", 0.2))
	return int(s * 1000.0)


## kleinster Abstand von Kopf und Kiefer dieses Tiers zum Körper von [other] (m; INF ohne Kopfknochen)
const KOPF_TEILE := ["Head", "Jaw", "Tongue", "kopf", "Fang", "fang", "Mouth", "mouth"]
func schnauze_luecke(other: Variant) -> float:
	return float(schnauze_kontakt(other)[0])


## 438a (Prüfer zu Film 14: Funken und Blut saßen höher oder tiefer als der Biss): [Lücke Schnauze–Körper, Punkt am Körper von
## [other], dem die Schnauze am nächsten ist (Welt)]; ohne Kopfkapsel [INF, Vector3.INF]
func schnauze_kontakt(other: Variant) -> Array:
	var best := INF
	var punkt := Vector3.INF
	var ziel: Array = other.koerper()
	for w: Array in kapseln():
		if w.size() < 4 or not KOPF_TEILE.any(func(x: String) -> bool: return String(w[3]).contains(x)):
			continue
		for c: Array in ziel:
			var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(w[0], w[1], c[0], c[1])
			var l := pq[0].distance_to(pq[1]) - float(w[2]) - float(c[2])
			if l < best:
				best = l
				var r := pq[0] - pq[1]
				punkt = pq[1] + (r.normalized() * float(c[2]) if r.length() > 0.001 else Vector3.ZERO)
	return [best, punkt]


## 438a Teil 2 (zwei Prüfer zu Film 29 bis 31: das Blut des Wolfsbisses trat am Bauch aus, die Schnauze lag am Schildarm; gemessen:
## der Punkt am Körper lag 1,02 m hoch an der Kapsel des Rumpfs, weil die Kapseln des Helden seiner gebeugten Abwehr nicht folgen):
## die Spitze der Schnauze, das Ende der Kopfkapseln, das am weitesten in Richtung [richt] liegt (Welt). Nur für das Bild des Bluts;
## ob der Biss berührt, misst weiter schnauze_kontakt. Ohne Kopf Vector3.INF
func schnauze_spitze(richt: Vector3) -> Vector3:
	var spitze := Vector3.INF
	var weit := -INF
	for w: Array in kapseln():
		if w.size() < 4 or not KOPF_TEILE.any(func(x: String) -> bool: return String(w[3]).contains(x)):
			continue
		for e: Vector3 in [w[0], w[1]]:
			var d := (e - global_position).dot(richt) + float(w[2])
			if d > weit:
				weit = d
				spitze = e + richt.normalized() * float(w[2])
	return spitze


func sturz_rest_s() -> float:
	var st := "Sturz_" + liegt_lage
	if sturz_stufe != "faellt" or anim.current_animation != st:
		return 0.0
	var lang: float = anim.current_animation_length
	var pos: float = anim.current_animation_position
	var tp := float(tempo.get(st, 1.0))
	var tp2 := float(sturz_regel.get("tempo", {}).get("nachfedern", tp))
	var unten := float(sturz_regel.get("unten_s", {}).get(liegt_lage, lang))
	return (maxf(0.0, unten - pos) / tp + (lang - maxf(pos, unten)) / tp2) if pos < lang else 0.0


## 438a: Versatz des Modells durch den Stoß beim Umreißen; eigener Wert neben dem Zittern (_shake setzt die Lage des Modells in
## den ersten 450 ms jedes Bild neu)
var stoss_off := Vector3.ZERO
var stoss_tw: Tween = null


func _stoss_tw(ziel: Vector3, s: float) -> void:
	if stoss_tw != null:
		stoss_tw.kill()
	stoss_tw = create_tween()
	stoss_tw.tween_method(func(v: Vector3) -> void:
		if model != null:
			model.position += v - stoss_off
		stoss_off = v, stoss_off, ziel, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _aufrappeln(lage: String) -> void:
	sturz_nr += 1
	var nr := sturz_nr
	sturz_stufe = "faellt"
	steht_auf = false
	var st := "Sturz_" + lage
	var tp := float(tempo.get(st, 1.0))
	var lang: float = anim.get_animation(st).length
	# am Boden angekommen, läuft der Rest der Sturzbewegung (Nachfedern) schneller: er bleibt nicht liegen
	var unten := float(sturz_regel.get("unten_s", {}).get(lage, lang))
	var tp2 := float(sturz_regel.get("tempo", {}).get("nachfedern", tp))
	get_tree().create_timer(unten / tp).timeout.connect(func() -> void:
		if nr == sturz_nr and not down and sturz_stufe == "faellt" and anim.current_animation == st:
			anim.play(st, -1, tp2))
	# die Haltung, in der er bleibt, wählt er schon jetzt: im Fallen rückt das Modell so, dass er darin über seinem Punkt der Ebene
	# kniet (Chef 11.12., 06:16: der Wolf „beißt dann dahin, wo der Held stand“; die gekaufte Bewegung trägt ihn sonst bis 0,86 m weg)
	var halte: Array = sturz_regel.get("halt_s", {}).get(lage, [])
	var vers: Array = sturz_regel.get("halt_versatz", {}).get(lage, [])
	if not halte.is_empty():
		halt_zuletzt = (halt_zuletzt + 1) % halte.size()
		halt_bei = float(halte[halt_zuletzt])
		if halt_zuletzt < vers.size() and model != null:
			modell_grund = model.position
			var ziel: Vector3 = modell_grund - Vector3(float(vers[halt_zuletzt][0]), 0.0, float(vers[halt_zuletzt][1]))
			var ab := float(sturz_regel.get("ruecken_ab_s", 0.0))
			versatz_tw = create_tween()
			versatz_tw.tween_interval(ab / tp)
			versatz_tw.tween_property(model, "position", ziel, maxf(0.05, (unten - ab) / tp)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# 438a (Film 17: beim Sturz steckten Schild und Schwert 14 Bilder lang bis 13 cm in Grimmzahns Kopf, der noch im Biss steht): der
	# Stoß wirft ihn ein Stück vom Angreifer weg (sturz.json „stoss_weg“); beim Aufrichten rückt das Modell zurück (_steht_nach)
	var weg: Array = sturz_regel.get("stoss_weg", {}).get(lage, [])
	if halte.is_empty() and weg.size() >= 2 and model != null:
		var ziel0 := -Vector3(float(weg[0]), 0.0, float(weg[1]))
		var ws := maxf(0.05, float(sturz_regel.get("stoss_weg_s", 0.2)) / tp)
		_stoss_tw(ziel0, ws)
		# seitlich erst danach, im Taumeln (mit dem Stoß zusammen war er vor dem Kontakt weg: Biss ohne Blut, sturz_kampf_438a)
		var seit := _sturz_weiche(lage)
		if absf(seit) > 0.001:
			get_tree().create_timer(ws).timeout.connect(func() -> void:
				if nr == sturz_nr and not down and liegt_lage == lage and sturz_stufe == "faellt":
					_stoss_tw(ziel0 - Vector3(seit, 0.0, 0.0), maxf(0.05, float((sturz_regel.get("raum", {}) as Dictionary).get(lage, {}).get("weiche_s", 0.5)) / tp)))
	get_tree().create_timer(unten / tp + maxf(0.0, lang - unten) / tp2 - 0.03).timeout.connect(func() -> void:
		if nr != sturz_nr or down or liegt_lage != lage:
			return
		sturz_stufe = "auf"
		var nm := "Auf_" + lage
		var tpa := float(tempo.get(nm, 1.0))
		_play(nm, 0.0)
		if steht_auf or halte.is_empty():
			_steht_nach(anim.get_animation(nm).length / tpa)
			return
		get_tree().create_timer(halt_bei / tpa).timeout.connect(func() -> void:
			if nr == sturz_nr and not down and liegt_lage == lage and not steht_auf:
				_halt_an(nm)))


## 438a Teil 2 (Film 37, Prüfer B: der Held fiel nach hinten in den Gefährten neben sich, dessen Fuß stand im Bein des Liegenden;
## gemessen: Gefährte 0,91 m links, der Liegende reicht mit Fuß und Schild bis 0,65 m): so weit (m, nach rechts positiv) weicht der
## Stoß seitlich aus, damit der Liegende (sturz.json raum: breit_m je Seite, lang_m nach hinten, vor_m nach vorn) neben den Stehenden
## liegt; höchstens weiche_max_m, 0 wenn auf beiden Seiten einer steht. Nur im Bild, wie stoss_weg
func _sturz_weiche(lage: String) -> float:
	var R: Dictionary = (sturz_regel.get("raum", {}) as Dictionary).get(lage, {})
	if R.is_empty() or kampfort == null or not "figures" in kampfort:
		return 0.0
	var links := 0.0
	var rechts := 0.0
	for o: Variant in kampfort.figures.values():
		if o == self or not is_instance_valid(o) or o.down:
			continue
		var r: Vector3 = global_transform.basis.inverse() * (o.global_position - global_position)
		if r.z < -float(R.get("lang_m", 0.0)) or r.z > float(R.get("vor_m", 0.0)):
			continue
		var fehlt := float(R.get("breit_m", 0.0)) - (absf(r.x) - float(o.umriss_r()))
		if fehlt > 0.0 and r.x > 0.0:
			links = maxf(links, fehlt)
		elif fehlt > 0.0:
			rechts = maxf(rechts, fehlt)
	if links > 0.0 and rechts > 0.0:
		return 0.0
	return minf(links, float(R.get("weiche_max_m", 0.0))) if links > 0.0 else -minf(rechts, float(R.get("weiche_max_m", 0.0)))


## hält die Aufstehbewegung bei halt_bei an und wiegt sie leicht vor und zurück (lebendig, ohne ein ungemessenes Bild)
func _halt_an(nm: String) -> void:
	sturz_stufe = "halt"
	anim.play(nm, 0.0, 0.0)
	anim.seek(halt_bei, true)
	var a := float(sturz_regel.get("halt_wiegen_s", 0.0))
	var dauer := float(sturz_regel.get("halt_takt_s", 2.0))
	if a <= 0.0:
		return
	halt_tw = create_tween().set_loops()
	var setze := func(v: float) -> void:
		if anim.current_animation == nm:
			anim.seek(halt_bei + v, true)
	halt_tw.tween_method(setze, 0.0, -a, dauer * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	halt_tw.tween_method(setze, -a, 0.0, dauer * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _halt_ende() -> void:
	if halt_tw != null:
		halt_tw.kill()
		halt_tw = null


## nach [s] Sekunden steht er: Grundhaltung, Atem, Platz
func _steht_nach(s: float) -> void:
	var nr := sturz_nr
	# die gekaufte Bewegung führt ihn beim Aufrichten an ihren Ursprung zurück; das Modell rückt dabei um denselben Weg zurück: er
	# richtet sich über seinem Punkt auf, statt 0,5 m vor ihn zu treten (dort stand er im Wolf)
	if model != null and stoss_off != Vector3.ZERO:
		_stoss_tw(Vector3.ZERO, maxf(0.05, s - 0.03))
	if model != null and modell_grund != Vector3.INF:
		if versatz_tw != null:
			versatz_tw.kill()
		versatz_tw = create_tween()
		versatz_tw.tween_property(model, "position", modell_grund, maxf(0.05, s - 0.03)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# erst am Ende der Bewegung in die Grundhaltung (vorher brach sie 0,2 s früher ab: die Hand drehte im Übergang 62° in einem Bild)
	get_tree().create_timer(maxf(0.05, s - 0.03)).timeout.connect(func() -> void:
		if nr != sturz_nr:
			return
		liegt_lage = ""
		sturz_stufe = ""
		steht_auf = false
		if versatz_tw != null:
			versatz_tw.kill()
			versatz_tw = null
		if model != null and modell_grund != Vector3.INF:
			model.position = modell_grund
			modell_grund = Vector3.INF
		if not down:
			if atem != null:
				atem.tief_glatt = 0.0     # der Atem setzt weich wieder ein (atem.gd TIEF_S)
				atem.active = true
				atem.anstrengen(1.0)
			_play("SS_IdleCombat", float(sturz_regel.get("blende_stand_s", 0.2)))
			if platz_nach_liegen != Vector3.INF:
				glide_to(platz_nach_liegen)
		platz_nach_liegen = Vector3.INF)


## gibt die Dauer in ms zurück (0: steht sofort), so lange wartet der Kampfort mit dem nächsten Schritt
func rise() -> int:
	if liegt_lage != "":     # 438a
		var nm := "Auf_" + liegt_lage
		var tp := float(tempo.get(nm, 1.0))
		var rest: float = anim.get_animation(nm).length / tp     # noch zu spielende Zeit bis er steht
		steht_auf = true
		if sturz_stufe == "halt":
			_halt_ende()
			var pos: float = anim.current_animation_position
			anim.play(nm, 0.0, tp)
			anim.seek(pos, true)
			rest = (anim.get_animation(nm).length - pos) / tp
			_steht_nach(rest)
		elif sturz_stufe == "auf":     # rappelt sich gerade auf: er hält nicht mehr an (_halt_an sieht steht_auf)
			rest = (anim.get_animation(nm).length - anim.current_animation_position) / tp
			_steht_nach(rest)
		else:     # fällt noch: Rest des Sturzes, dann das ganze Aufstehen (_aufrappeln ruft _steht_nach)
			rest += sturz_rest_s()
		return int((rest + float(sturz_regel.get("blende_stand_s", 0.2))) * 1000.0)
	if kauf and not (anim and anim.has_animation("Aufstehen")):
		_idle()     # 406 (Messung film_406: nach „steht auf“ blieb der Kaufheld in Stehen, ohne Schild oben, bis zum nächsten Zug)
		return 0
	_play("Aufstehen" if anim and anim.has_animation("Aufstehen") else "Stehen", 0.2)
	return 0


## Samuel 14.12. (Chef 19:30: „Unter Kotlin hatten wir eine Trinkbewegung von allen Tränken“; 22:09: Flasche an den Mund, mit dem
## Arm mit): wer im Kampf einen Trank trinkt, trinkt sichtbar mit der gekauften Bewegung Drink (Ruhe_Trinken, rechte Hand), die
## Flasche fest in der Hand (feuerhaende.gd trinken_hand); die Waffe der rechten Hand hängt derweil an der linken Hüfte (feste Faust
## aus), danach zurück. Gibt zurück, wie lange es dauert (ms), damit der nächste Schritt wartet; 0 ohne die Bewegung.
var trinkhaende: Feuerhaende = null

func trinke(item: String) -> int:
	if down or liegt_lage != "" or model == null or anim == null or not anim.has_animation("Ruhe_Trinken"): return 0
	var sk := _find(model, "Skeleton3D") as Skeleton3D
	if sk == null or sk.find_bone("hand_r") < 0 or sk.find_bone("pelvis") < 0: return 0
	if trinkhaende == null or not is_instance_valid(trinkhaende):
		trinkhaende = Feuerhaende.new()
		trinkhaende.name = "Trinkhaende"
		trinkhaende.koerper = self
		trinkhaende.gefaess = "flasche"
		sk.add_child(trinkhaende)
	trinkhaende.trank_farbe = Color(String(Feuerhaende.trinken_daten().get("farben", {}).get(item, Feuerhaende.trinken_daten().get("glas_farbe", "8a1418"))))
	if trinkhaende.becher: trinkhaende.becher.queue_free(); trinkhaende.becher = null   # neue Farbe
	trinkhaende.zug_t = 0.0
	trinkhaende.guertel = null
	trinkhaende._guertel_von = Transform3D()
	var ff := sk.get_node_or_null("FesteFaust") as SkeletonModifier3D
	var waffe: Node3D = null
	var lok := Transform3D()
	var main := _waffe_id()
	if main != "" and _waffenhand() != "L":
		for at in sk.find_children("*", "BoneAttachment3D", true, false):
			if at.has_meta("was") and String(at.get_meta("was")) == main and at.get_child_count() > 0:
				waffe = at.get_child(0) as Node3D
	if waffe:
		if ff: ff.active = false
		lok = waffe.transform
		var g := waffe.global_transform
		waffe.top_level = true
		waffe.global_transform = g
		trinkhaende.guertel = waffe
		_pose_ver += 1
	trinkhaende.pose = "trinken_hand"
	var tp := Feuerhaende.tz("tempo", 1.0)
	_play("Ruhe_Trinken", 0.2)
	if anim.current_animation == "Ruhe_Trinken": anim.speed_scale = tp
	var dauer := Feuerhaende.tz("dauer_s", 3.0) / tp
	var h := trinkhaende
	get_tree().create_timer(dauer).timeout.connect(func() -> void:
		if is_instance_valid(h): h.pose = ""; h.guertel = null
		if is_instance_valid(waffe):
			waffe.top_level = false
			waffe.transform = lok
		if is_instance_valid(ff): ff.active = true
		_pose_ver += 1
		_idle())
	return int(dauer * 1000.0)


func howl() -> void:
	_play("Heulen", 0.1)
	get_tree().create_timer(1.4).timeout.connect(_idle)


## Where to put the name and bar above the figure (world).
func head() -> Vector3:
	var h := 1.12 if vier(fighter) else 1.9     # Ohrspitzen des Wolfs (0,9 lag seit den größeren Ohren, Runde 1 nach Chef, unter dem Balken; davor 60 px darüber)
	if vier(fighter) and not ERSATZ_KOPF.has(_mein_ersatz()) and _mein_ersatz().begins_with("kauf_") and mass.has("hoehe_m"):
		h = float(mass.hoehe_m) + 0.15     # 494: Keiler (0,97 m), Hundertfüßer (0,26 m: der Balken stand 0,9 m über ihm) nach dem Kauf
	elif vier(fighter):
		h = ERSATZ_KOPF.get(_mein_ersatz(), h)
	elif mass.has("koerper_hoch_m"):     # 494 Riesenspinne: Name und Balken über dem Körper (0,40 m), nicht in Menschenhöhe 1,9 m
		h = float(mass.koerper_hoch_m) + 0.25
	if gob_h > 0.0:     # Goblin Runde 2 (Prüfer Runde 1: Ansage fern der Goblins): Scheitel aus goblin.py, gebückt etwas tiefer
		h = gob_h * 0.85
		if Mars.koerper_of(fighter.monster) in [SKELETT, WIEDERGAENGER]:     # 506 (Helfer 08.11., 12:55: Lebensbalken auf den Köpfen): das Skelett steht
			h = gob_h + 0.15     # aufrecht, Scheitel 1,72–1,79 m mit Helm (kaufskelett.py groesse_cm); 0,85 davon lag 26 cm unter dem Scheitel; der Wiedergänger gebückt, groesse_cm im Stehen
	return position + Vector3(0, h * (_scale() if fighter.monster != null else 1.0), 0)
