class_name Gebiet
extends Node3D
# 348.6: eine Gebietskarte aus Blender (daten/<karte>.bin = glTF in Metern, tools/blender348/v3/dorf.py) mit dem Look
# der Probe Build 11: toon.gdshader auf allem, Boden mit Maske (boden.gdshader), Wasser, Glas leuchtet nachts;
# Halme, Korn, Schmetterlinge, Rauch aus <karte>-info.json („lichter“); Gluehwuermchen aus der Karte wie alt (514, gluehwuermchen.gd).

static var texcache := {}
static var toon: Shader

var karte: Karte
var info: Dictionary
var laub: Array[ShaderMaterial] = []   # Durchsicht um den Helden (toon.gdshader), beide Durchgaenge
var glas: Array[ShaderMaterial] = []
var wasser: ShaderMaterial
var boden: ShaderMaterial
var halme: ShaderMaterial
var korn_mat: ShaderMaterial
var halm_mmi: MultiMeshInstance3D       # 804: unser Gras, aus, solange das Gras des Kits steht (GrasBausatz)
var kit_gras: Array[MultiMeshInstance3D] = []
var schein_mat: Array[ShaderMaterial] = []   # Gras des Kits und Bretter mit Bodenschein (kit_schein, steg_schein)
var kit_stellen: Array[Vector3] = []
var kit_art := PackedByteArray()
var kit_nur_blumen := false           # 1205b: nur die Blumen des Kits (Grafik Niedrig), unser Gras bleibt
var blueten: Array = []               # 1205: [MeshInstance3D, Fläche, Stoff] der gezeichneten Blüten (dorf.py flowers, Stoff „bluete“)
static var _ohne: ShaderMaterial
var effekte: DorfEffekte             # 814 Effekte Szene 1 (Kaminrauch, Fackeln, Staub, Fahne, Wind, Federn), nach DorfEffekte.an
var bereit := false                   # 814: aufgebaut (gras_neu darf die Effekte schalten)
var insel_ohne := PackedVector4Array()   # 814: Lichtinseln ohne die der Effekte (Fackel der Schenke)

# 804: Gras und Blumen des Kits an den Stellen unseres Grases, unser Gras dann aus; nach GrasBausatz.an (Grafikstufe 698, Testmenue)
func gras_neu() -> void:
	if (GrasBausatz.aktiv() or GrasBausatz.nur_blumen()) and kit_gras.is_empty() and not kit_stellen.is_empty():
		kit_nur_blumen = not GrasBausatz.aktiv()   # 1205b A: Grafik Niedrig, Blumen des Kits zu unserem Gras
		kit_gras = GrasBausatz.baue(self, kit_stellen, kit_art, karte.id == "village", kit_nur_blumen)   # 1205: Blumen im Dorf kleiner
		kit_schein()
	for m in kit_gras: m.visible = GrasBausatz.an
	if halm_mmi: halm_mmi.visible = kit_gras.is_empty() or not GrasBausatz.an or kit_nur_blumen
	# 1205 (Chef 13.11., 18:48: „Blütenfelder, weil die dann nicht so komisch ausschauen wie unsere … geklecksten Blümchen“): steht das
	# Gras des Kits, blühen nur seine Blumen; die Kleckse aus dorf.py (Kugel auf Stiel) zeichnen dann nichts, ohne Kit wie bisher
	var kit_an := GrasBausatz.an and not kit_gras.is_empty() and not GrasBausatz.vorher
	if kit_an and _ohne == null:
		_ohne = ShaderMaterial.new()
		_ohne.shader = Shader.new()
		_ohne.shader.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nvoid vertex() { POSITION = vec4(2.0, 2.0, 2.0, 1.0); }\nvoid fragment() { ALBEDO = vec3(0.0); }\n"
	for b in blueten: (b[0] as MeshInstance3D).set_surface_override_material(b[1], _ohne if kit_an else b[2])
	if held and GrasBausatz.an and not kit_gras.is_empty() and not kit_nur_blumen: GrasBausatz.schieber(held)
	# 814: bis zum Ende des Umzugs schaltet „Gras“ im Testmenue auch die Effekte der Szene 1 (Bilder/s mit und ohne Pakete);
	# spiel.gd und testmodus.gd aendert bis dahin nur der Umzug (LISTE-UMZUG-BRS 2.5), danach ein eigener Schalter
	DorfEffekte.an = GrasBausatz.an
	if bereit: effekte_neu()
var insel_liste := PackedVector4Array()
var lampen: Array[OmniLight3D] = []
var fenster_lichter: Array[SpotLight3D] = []   # Nachtlicht 15.12.
var raumlicht: Raumlicht   # 399.5 Grundriss
var falter: Array = []
var teich: Teichleben                 # 509 Frösche und Libellen am Waldteich (teichleben.gd)
var gasthaus: Gasthausleben           # Gasthaus-Katze (gasthausleben.gd)
var rauch: Array[CPUParticles3D] = []
var gluehwuermchen: Gluehwuermchen   # 514 wie alt (Fireflies) auf Wiesen, am Wasser, am Waldrand, ueber Feldern
var zeit := 0.0
var gruppen := {}                     # Durchsicht als Ganzes: Name -> {mats, a, ziel} (dorf.py „Gruppe_…“)
var held: Node3D                      # spiel.gd: wessen Oberkoerper frei bleibt, und von wo man blickt
var kamera: Camera3D
var kraut_netz: MeshInstance3D        # 490 Vorlage des Heilkrauts (dorf.py „Kraut_Vorlage“), je Kraut eine Kopie
var kraeuter := {}                    # Vector2i -> MeshInstance3D
var spaeh_marken: Array = []          # K1-050: aktive kurzlebige Namensmarken (Label3D, ohne Bodenring/Licht)
var feuer: Array = []                 # 490 Lagerfeuer: {licht, flammen, rauch, basis}
var glut: Array[ShaderMaterial] = []  # 490 Glut im Feuer
var strahl_basis := 0.035   # 492: der Lichtstrahl atmet (alt WorldScreen 2315: Fleck am Boden atmet)
var himmel: Array[StandardMaterial3D] = []   # 492 Ausblick, Spalt und Lichtstrahl der Hoehle
# 1484a (Vorentscheid A 18.11.): Welt in Zellen (dorf.py ZELLE, Netze „<Name>_Z<x>_<y>“ unter dem Knoten mit dem alten Namen). Die
# Zellen teilen sich die Stoffe (zell_mat), und die Durchsicht (TIEFE, DURCH) rechnet nur in Zellen nahe der Linie Held–Kamera; die
# anderen zeichnen den deckenden Zwilling ohne die beiden Durchgaenge (aussen um das Loch malen diese nichts, Aussehen gleich)
var zell_mat := {}                    # Netzname ohne Zelle | Stoff -> ShaderMaterial
var zwilling := {}                    # Stoff mit Durchsicht -> derselbe ohne (cut_on 0, ohne next_pass)
var zellen: Array = []                # {mi, box, durch: Array, deck: Array, nah}
static var zell_muster: RegEx

func _init(k: Karte) -> void:
	karte = k
	Licht.nach_licht.clear()
	mip_aufraeumen()
	name = "Gebiet_" + k.id

# 680 (Chef 08.11., 16:16: Wald -> Dorf -> Schenke immer zaeher, dann Absturz): die Vorlage des Heilkrauts haengt nicht im Baum und
# ging beim Ortswechsel nicht mit; sie hielt ihr Netz samt Bildern der ganzen Karte fest (sprung_680: je Runde Wald, Dorf, Schenke
# rund 100 MB mehr Speicher). Jetzt mit dem Gebiet frei
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and kraut_netz and is_instance_valid(kraut_netz) and kraut_netz.get_parent() == null:
		kraut_netz.free()

func _ready() -> void:
	var stamm := "res://daten/" + datei(karte.id)
	if not FileAccess.file_exists(stamm + "-info.json"):   # nur ohne gebaute Modelle (Kerntest): hier endet der Aufbau
		push_error("Gebiet ohne gebaute Modelle: %s-info.json fehlt" % stamm)
		return
	info = JSON.parse_string(FileAccess.get_file_as_string(stamm + "-info.json"))
	var netz := lade_glb(stamm + ".bin")
	Messung.schritt("Netz (glTF)")   # 1484 (b)
	var vorlage := netz.find_child("Kraut_Vorlage", true, false)   # 490: nicht auf der Karte, nur als Vorlage
	if vorlage:
		vorlage.get_parent().remove_child(vorlage)
		kraut_netz = vorlage as MeshInstance3D
	add_child(netz)
	male(netz, self)
	if kraut_netz: male(kraut_netz, null, 1)   # Schablone 1 wie Blueten: ohne Bildschirmlinie
	Messung.schritt("Stoffe")
	baue_gruppen(netz)
	baue_zellen(netz)
	schlagbaum(karte.flaggen.has("barrier_open"))
	altarsonne(karte.flaggen.has(Geschichte.CHAPTER1_DONE))
	truhen(karte.flaggen)
	Messung.schritt("Gruppen, Zellen")
	var wiese := MeshInstance3D.new()          # Waldboden ausserhalb der Karte: Bodenmaske am Rand fortgesetzt
	var pm := PlaneMesh.new()
	pm.size = Vector2(160, 160)
	wiese.mesh = pm
	wiese.material_override = boden
	if info.get("innen", false):               # 399.1 Grundriss (raum.py): ringsum schwarz
		var schwarz := StandardMaterial3D.new()
		schwarz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		schwarz.albedo_color = Color.BLACK
		wiese.material_override = schwarz
	wiese.layers = BODEN_SCHICHT
	wiese.position = Vector3(karte.breite * Karte.TS / 2, -0.4, karte.hoehe * Karte.TS / 2)   # unter dem Flussbett (-0,34): auf -0,03 deckte sie das Wasser (-0,1) zu
	add_child(wiese)
	if info.get("innen", false):               # 399.5 Grundriss: Kamin, Kerzen, Tageslicht, Waende nach der Kamera (raumlicht.gd)
		raumlicht = Raumlicht.baue(self, info, netz)
		add_child(raumlicht)
	else: baue_lampen()
	baue_leben()
	if karte.id == "inn":   # Gasthaus-Katze (gasthausleben.gd)
		gasthaus = Gasthausleben.baue(karte, held)
		add_child(gasthaus)
	insel_ohne = insel_liste
	bereit = true
	effekte_neu()
	Messung.schritt("Lampen, Leben, Effekte")

# 814: Effekte der Szene 1 nach DorfEffekte.an (Grafikstufe 698, Testmenue); aus: unser Rauch und die Lichtinseln wie vorher
func effekte_neu() -> void:
	var soll := DorfEffekte.aktiv() and DorfEffekte.fuer(karte.id)
	if soll and effekte == null:
		effekte = DorfEffekte.new(self)
		add_child(effekte)
		effekte.nacht_k = nacht_jetzt
		effekte.baue()
	elif not soll and effekte:
		effekte.queue_free()
		effekte = null
		for r in rauch: r.visible = true
		inseln_setzen(insel_ohne)

## 814: eine Lichtinsel dazu (Boden, Gras, Wasser malen sie selbst, BODEN_SCHICHT)
func insel_dazu(i: Vector4) -> void:
	var neu := insel_liste.duplicate()
	neu.append(i)
	inseln_setzen(neu.slice(0, 64))

func inseln_setzen(inseln: PackedVector4Array) -> void:
	insel_liste = inseln
	for m in [boden, halme, wasser, korn_mat] + schein_mat:
		if m:
			m.set_shader_parameter("inseln", inseln)
			m.set_shader_parameter("inseln_n", inseln.size())

# 1022 Kartenrand (Chef 12.11., 08:26; alt MapEdge, 27m; ersetzt 490 baue_dunkel, das nur den Waldboden abdunkelte und nur im Wald):
# hinter dem Waldring (dorf.py, sechs Reihen auf jeder Seite) laeuft alles ins Dunkel, Boden, Wasser, Baeume, im Dorf wie im Wald
# (toon, boden, wasser, halm: rand_licht, im Bild gemessen). Grundrisse haben keinen Rand (ringsum schwarz)
func rand_karte() -> Vector3:
	if info.get("innen", false): return Vector3.ZERO
	return Vector3(karte.breite * Karte.TS, karte.hoehe * Karte.TS, 1.0)

# 505c (Zu 505 (Rand)): Bodenmaske samt Rand (dorf.py <maske>-rand: Waldboden, gebogene Wege, Baeche), sonst die der Karte
func rand_maske(m: ShaderMaterial) -> void:
	var rk := int(info.get("rand_kacheln", 0)) if info else 0
	if rk > 0 and FileAccess.file_exists("res://daten/%s-rand.bild" % maske(karte.id).trim_suffix("-maske")):
		m.set_shader_parameter("maske", bild(maske(karte.id).trim_suffix("-maske") + "-rand"))
		m.set_shader_parameter("rand_m", rk * Karte.TS)
	else:
		m.set_shader_parameter("maske", bild(maske(karte.id)))
		m.set_shader_parameter("rand_m", 0.0)

## 4.3 (Chef 08.12., 22:41 über Sokrates: „Mondspur nur, wo Himmel ist“): Schalter je Gebiet in daten/wasser.json, fehlt er: an
static func mondspur(id: String) -> float:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://daten/wasser.json"))
	return 1.0 if (d as Dictionary)["mondspur"].get(id, true) else 0.0

# Blender-Datei je Karte; weitere Gebietskarten kommen nach der Bestandsliste (348.8)
static func datei(id: String) -> String:
	return {"village": "dorf"}.get(id, id)

# 490: Bodenmaske je Karte (dorf.py MASKE): das Dorf hat boden-maske, jede weitere <karte>-boden-maske
static func maske(id: String) -> String:
	return "boden-maske" if id == "village" else id + "-boden-maske"

# 574 (Laufprotokoll Build 257: „Condition "buffer_size == 0" is true“ = ein Bild aus leeren Bytes): nur laden, was es gibt
static func maske_bild(id: String) -> Image:
	var p := "res://daten/%s.bild" % maske(id)
	if not FileAccess.file_exists(p): return null
	var img := Image.new()
	return img if img.load_png_from_buffer(FileAccess.get_file_as_bytes(p)) == OK else null

static func lade_glb(p: String) -> Node3D:
	Vorlader.notiere(p, true)   # Samuel: was ein Ort liest, liest das nächste Mal das Hauptmenü nebenher (seit 14.12. nur die Bytes, vorlader.gd)
	var roh := Vorlader.roh(p)   # 14.12.: nebenher nur Bytes; glTF und Szene immer hier im Hauptfaden (vorlader.gd)
	if roh.is_empty(): roh = entschluessele(FileAccess.get_file_as_bytes(p), p)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_buffer(roh, "", state)
	if err != OK: push_error("glTF %s: %d" % [p, err])
	return doc.generate_scene(state) as Node3D

# 348.12i: gekaufte Modelle liegen verschluesselt im APK (tools/blender348/verschluesseln.sh: „BKV1“, IV, AES-256-CBC mit PKCS7)
# 431 (App-Größe): gzip-gepackte Modelle (godot.yml, Volksmodelle des Helden) packt entpacke nach dem Entschlüsseln aus
static func entschluessele(b: PackedByteArray, p: String) -> PackedByteArray:
	if b.size() < 36 or b.slice(0, 4).get_string_from_ascii() != "BKV1": return entpacke(b)
	if Schluessel.KAUF.length() != 64 or (b.size() - 20) % 16 != 0:
		push_error("verschluesselt, ohne Schluessel: %s" % p)
		return PackedByteArray()
	var aes := AESContext.new()
	aes.start(AESContext.MODE_CBC_DECRYPT, Schluessel.KAUF.hex_decode(), b.slice(4, 20))
	var d := aes.update(b.slice(20))
	aes.finish()
	var pad := d[d.size() - 1]
	if pad < 1 or pad > 16:
		push_error("falscher Schluessel: %s" % p)
		return PackedByteArray()
	return entpacke(d.slice(0, d.size() - pad))

static func entpacke(b: PackedByteArray) -> PackedByteArray:
	if b.size() < 2 or b[0] != 0x1f or b[1] != 0x8b: return b
	return b.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)

# 397 (Chef 28.10., 11:15: Ruhebewegungen wie im alten Spiel, mindestens drei): wer steht, spielt Stehen zwei- bis viermal, dann
# eine der anderen Ruhebewegungen (geruest.py RUHE, aus der UAL Pro) einmal, dann wieder Stehen; ohne die Kaufbewegungen nur Stehen.
# Gibt [Name, Dauer in s] der naechsten zurueck
# 592 (Chef 05.11., 22:0x: „592 so“): Stehen_3 (Idle_Tired, vornueber gebeugt) ist keine Ruhebewegung mehr, nur noch atemlos
# (held.gd ATEM_HALT); es bleiben Stehen und Umsehen
const RUHE := ["Stehen", "Stehen_2"]
# 1044 zurueck (Chef 13.11., 09:35): [liste] die Ruhebewegungen dieser Person (HeldFigur.ruhe_von), Stehen zuerst; ohne wie RUHE
static func ruhe_naechste(anim: AnimationPlayer, jetzt: String, z: RandomNumberGenerator, liste: Array = RUHE) -> Array:
	# 11.12.: eine Ruhe ohne eigene Bewegung (daten/ruhe.json „basis“, Garrick waermt die Haende) zaehlt, wenn ihre Basis da ist
	var da := liste.filter(func(n): return anim.has_animation(Leute.ruhe_anim(n)))
	if jetzt != "Stehen" or da.size() < 2: return ["Stehen", anim.get_animation("Stehen").length * z.randi_range(2, 4)]
	var n: String = da[z.randi_range(1, da.size() - 1)]
	return [n, Leute.ruhe_laenge(anim, n)]

# K1-144 (Chef 02.01., 12:03: „Ich kratze mich mal am Kopf … mit Waffe in der Hand macht gar keinen Sinn“): Stehen_2 führt die rechte Hand
# an den Kopf. UMSEHEN ist dasselbe Umsehen (Kopf, Rumpf, Beine), die Arme ab dem Schlüsselbein hängen wie im ersten Bild von Stehen (nur
# das, sonst liefe der Atem der UAL mit, atem_an). Danach neigte sich der Kopf 30 Grad schief in die Hand; ohne sie sah das aus wie ein
# steifer Hals, darum bleibt nur der Blick nach beiden Seiten (bis_s), dann weich zurück ins erste Bild (ruhe.json „umsehen“).
# Der Held sieht sich nur so um, die Leute meist (leute.gd stand_anim)
const KOPFGESTE := "Stehen_2"
const UMSEHEN := "Stehen_Umsehen"
# Geminis ruhige Stände (Chef 02.01., 12:28: „Gewichtsverlagerung … soll einfach nur ergänzen, was da ist“), auf die Füße von Stehen gesetzt
# (docs/gemini/ruhe/ruhe_bewegungen.py, Eigenbau); nur am Kaufkörper, die anderen Modelle ruhen anders
const RUHE_BEW := "res://figuren/ruhe-bewegungen.bin"
const GEWICHT := "Stehen_Gewicht"
const RUECKEN := "Stehen_Ruecken"   # Osric; mit etwas in der Hand nie
const WINKEN := "Ruhe_Winken"
const RUHE_HELD := ["Stehen", UMSEHEN, GEWICHT]
static var ruhe_vorlage: Node3D = null
static func ruhe_bewegungen_an(anim: AnimationPlayer, welche: Array) -> void:
	if anim == null or not anim.has_animation("Stehen"): return
	var steht := anim.get_animation("Stehen")
	var pfad := ""
	var dreht := {}        # Knochen, die in Stehen eine Drehspur haben
	var becken := 0.0      # Höhe des Beckens im Stehen: die Bewegung gilt am Maß der UAL
	for t in steht.get_track_count():
		if steht.track_get_type(t) == Animation.TYPE_ROTATION_3D: dreht[String(steht.track_get_path(t)).get_slice(":", 1)] = true
		if String(steht.track_get_path(t)).get_slice(":", 1) != "pelvis" or steht.track_get_type(t) != Animation.TYPE_POSITION_3D: continue
		pfad = String(steht.track_get_path(t)).get_slice(":", 0)
		becken = (steht.track_get_key_value(t, 0) as Vector3).length()
	if becken <= 0.0: return
	if ruhe_vorlage == null: ruhe_vorlage = lade_glb(RUHE_BEW)
	var quelle := finde(ruhe_vorlage, "AnimationPlayer") as AnimationPlayer
	var sk := finde(anim.get_parent(), "Skeleton3D") as Skeleton3D
	if sk == null: sk = finde(anim.get_parent().get_parent(), "Skeleton3D") as Skeleton3D
	var bein := 0.0        # Beinlänge dieser Figur und der UAL: so weit wandert das Becken, sonst rutschen die Füße
	var bein_ual := 0.0
	for n in ["calf_l", "foot_l"]:
		bein += sk.get_bone_rest(sk.find_bone(n)).origin.length()
		bein_ual += (ruhe_vorlage.find_child(n, true, false) as Node3D).position.length()
	for n: String in welche:
		if anim.has_animation(n): continue
		var a := quelle.get_animation(n).duplicate(true) as Animation
		a.loop_mode = Animation.LOOP_LINEAR
		for t in range(a.get_track_count() - 1, -1, -1):
			if a.track_get_type(t) == Animation.TYPE_ROTATION_3D and not dreht.has(String(a.track_get_path(t)).get_file()):
				a.remove_track(t)     # dreht in Stehen nicht mit (spine_01), sonst springt er beim Wechsel
				continue
			a.track_set_path(t, NodePath("%s:%s" % [pfad, String(a.track_get_path(t)).get_file()]))
			if a.track_get_type(t) != Animation.TYPE_POSITION_3D: continue
			var erst: Vector3 = a.track_get_key_value(t, 0)
			for i in a.track_get_key_count(t):
				a.track_set_key_value(t, i, erst * becken / erst.length() + (a.track_get_key_value(t, i) - erst) * bein / bein_ual)
		anim.get_animation_library("").add_animation(n, a)

static func umsehen_an(anim: AnimationPlayer, nur_kopf := false) -> void:
	if anim == null or not anim.has_animation("Stehen") or not anim.has_animation(KOPFGESTE) or anim.has_animation(UMSEHEN): return
	var sk := finde(anim.get_node(anim.root_node), "Skeleton3D") as Skeleton3D
	if sk == null or sk.find_bone("clavicle_l") < 0 or sk.find_bone("clavicle_r") < 0: return
	var schultern := [sk.find_bone("clavicle_l"), sk.find_bone("clavicle_r")]
	var hals := sk.find_bone("neck_01")     # nur_kopf: alles andere steht (am Stab, sein Fuß hüpfte mit)
	var steht := anim.get_animation("Stehen")
	var a := anim.get_animation(KOPFGESTE).duplicate(true) as Animation
	var u: Dictionary = Leute.ruhe_daten().get("umsehen", {})
	for t in a.get_track_count():
		if not u.is_empty(): _blick_zurueck(a, t, float(u["bis_s"]), float(u["zurueck_s"][0]), float(u["zurueck_s"][1]))
		var b := sk.find_bone(String(a.track_get_path(t)).get_slice(":", 1))
		while b >= 0 and b not in schultern and b != hals: b = sk.get_bone_parent(b)
		if b == hals or (b < 0 and not nur_kopf): continue
		var von := steht.find_track(a.track_get_path(t), a.track_get_type(t))
		if von < 0 or steht.track_get_key_count(von) == 0: continue
		while a.track_get_key_count(t) > 0: a.track_remove_key(t, a.track_get_key_count(t) - 1)
		a.track_insert_key(t, 0.0, steht.track_get_key_value(von, 0))
	anim.get_animation_library("").add_animation(UMSEHEN, a)

## Spur [t] läuft bis [bis] s, hält die Pose bis [von] und geht bis [nach] weich in ihr erstes Bild zurück
static func _blick_zurueck(a: Animation, t: int, bis: float, von: float, nach: float) -> void:
	var dreht := a.track_get_type(t) == Animation.TYPE_ROTATION_3D
	if (not dreht and a.track_get_type(t) != Animation.TYPE_POSITION_3D) or a.track_get_key_count(t) < 2: return
	var erst: Variant = a.track_get_key_value(t, 0)
	var ende: Variant = a.rotation_track_interpolate(t, bis) if dreht else a.position_track_interpolate(t, bis)
	while a.track_get_key_count(t) > 1 and a.track_get_key_time(t, a.track_get_key_count(t) - 1) >= bis: a.track_remove_key(t, a.track_get_key_count(t) - 1)
	a.track_insert_key(t, bis, ende)
	const STUFEN := 8
	for i in STUFEN + 1:
		var k := float(i) / STUFEN
		var w := smoothstep(0.0, 1.0, k)
		a.track_insert_key(t, lerpf(von, nach, k), (ende as Quaternion).slerp(erst, w) if dreht else (ende as Vector3).lerp(erst, w))

# 453.2 (Chef 01.11., 13:0x, Archiv 453.1: „aufs ganze Spiel übertragen … als ob die Leute halt wirklich leben“): Held und Leute atmen
# als eigene Schicht wie Held und Soeldner im Kampfort (kampf/atem.gd, Tuffy 453.1, dieselbe Datei): ruhig, je Figur eigener Takt und
# Versatz (seed), nach Anstrengung schneller und abklingend. Die Ruhe der UAL (Idle_Loop = Stehen) atmet selbst zweimal in 2,5 s und bei
# allen im selben Takt: in ATEM_RUHE bleibt darum ihr erstes Bild stehen (wie figur.gd _ohne_atem), nur die Schicht atmet; Stehen_2,
# Stehen_3 (Umsehen, Muede) bleiben. Ohne UAL-Geruest (Dorftiere, altes Modell) kein Atem, Rueckgabe null.
const ATEM_RUHE := ["Stehen", "Stehen_Fackel"]
static func atem_an(modell: Node3D, anim: AnimationPlayer, seed: int) -> Node:
	var sk := finde(modell, "Skeleton3D") as Skeleton3D
	if sk == null or anim == null or OS.get_environment("ATEM_ALT") != "": return null   # ATEM_ALT=1: wie vorher (Vergleich)
	for k in ["spine_02", "spine_03", "clavicle_l", "clavicle_r", "upperarm_l", "upperarm_r"]:
		if sk.find_bone(k) < 0: return null
	for n in ATEM_RUHE:
		if not anim.has_animation(n): continue
		var a := anim.get_animation(n)
		for t in a.get_track_count():
			var ty := a.track_get_type(t)
			if ty != Animation.TYPE_ROTATION_3D and ty != Animation.TYPE_POSITION_3D: continue
			while a.track_get_key_count(t) > 1: a.track_remove_key(t, a.track_get_key_count(t) - 1)
	var atem = load("res://kampf/atem.gd").new()
	atem.name = "Atem"
	atem.eigen(seed)
	sk.add_child(atem)
	# K1-131 (Chef 31.12.: „als würde er das Schwert nicht in der Hand halten“): erst atmen, dann greifen. Lief der Atem nach der
	# tragenden Hand (tragen.gd), hob er die Faust bis 4 cm von der Waffe weg
	for c in sk.get_children():
		if c is Tragen:
			sk.move_child(atem, c.get_index())
			break
	return atem

# 1167 (Archivprüfung Sokrates, 453.1 Chef 01.11.: „als ob die Leute halt wirklich leben“; 453a B 02.11.: „gilt für alle Vierbeiner“):
# Dorftiere (kauftier.py, ohne UAL-Gerüst) atmen als Schicht wie die Tiere im Kampf (kampf/atem_tier.gd, figur.gd _atem_an): Rücken aus
# den Knochen gesucht, Heben nach der Länge des Rückens, je Tier eigener Takt. Ohne erkennbaren Rücken null.
static func tier_atem_an(modell: Node3D, seed: int) -> Node:
	var sk := finde(modell, "Skeleton3D") as Skeleton3D
	var Tier = load("res://kampf/atem_tier.gd")
	if sk == null or not Tier.passt(sk) or OS.get_environment("ATEM_ALT") != "": return null
	var atem = Tier.new()
	atem.name = "Atem"
	atem.knochen_setzen(sk)
	if atem.halten_name != Tier.HALTEN: atem.groesse = -1.0
	atem.eigen(seed)
	sk.add_child(atem)
	return atem

# 348.6 (Helfer: Held stand nachts nach dem Rennen gegraetscht; Chef 18:20 „glitscht … und zuckt“): beim Laden verwirft Godot
# Spuren von Knochen, die in einer Bewegung ruhen (Stehen hat keine Beine); beim Wechsel blieben sie in der Pose der Bewegung
# davor stehen. Jede Bewegung bekommt fuer jeden fehlenden Knochen eine Spur mit der Ruhepose, dazu Schleife
static func bewegungen(anim: AnimationPlayer, schleifen: Array) -> void:
	var sk := finde(anim.get_parent(), "Skeleton3D") as Skeleton3D
	if sk == null: sk = finde(anim.get_parent().get_parent(), "Skeleton3D") as Skeleton3D
	for n in anim.get_animation_list():
		var a := anim.get_animation(n)
		if n in schleifen: a.loop_mode = Animation.LOOP_LINEAR
		if sk == null: continue
		var pfad := String(anim.get_node(anim.root_node).get_path_to(sk))
		var hat := {}
		for t in a.get_track_count():
			hat["%d:%s" % [a.track_get_type(t), String(a.track_get_path(t)).get_slice(":", 1)]] = true
		for b in sk.get_bone_count():
			var bn := sk.get_bone_name(b)
			var rest := sk.get_bone_rest(b)
			if not hat.has("%d:%s" % [Animation.TYPE_ROTATION_3D, bn]):
				var t := a.add_track(Animation.TYPE_ROTATION_3D)
				a.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
				a.rotation_track_insert_key(t, 0.0, rest.basis.get_rotation_quaternion())
			if not hat.has("%d:%s" % [Animation.TYPE_POSITION_3D, bn]):
				var t := a.add_track(Animation.TYPE_POSITION_3D)
				a.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
				a.position_track_insert_key(t, 0.0, rest.origin)

static func finde(n: Node, cls: String) -> Node:
	if n.get_class() == cls: return n
	for c in n.get_children():
		var r := finde(c, cls)
		if r: return r
	return null

static func bild(name: String) -> ImageTexture:
	if texcache.has(name): return texcache[name]
	var img := Image.new()
	var p := "res://daten/%s.bild" % name
	if not FileAccess.file_exists(p) or img.load_png_from_buffer(FileAccess.get_file_as_bytes(p)) != OK:   # 574: fehlt es, weiss statt Fehler
		push_warning("Gebiet.bild: %s fehlt" % p)
		img = Image.create(4, 4, false, Image.FORMAT_RGBA8); img.fill(Color.WHITE)
	if not img.has_mipmaps(): img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	texcache[name] = t
	return t

# 680 (Chef 08.11., 16:16: Wald -> Dorf -> Schenke immer zaeher, dann Absturz ohne Fehlerzeile): mip legte jedes Bild unter dem
# Bildobjekt des glTF ab, das bei jedem Laden neu ist, und hielt beide fuer immer fest; je Ortswechsel blieben Karte, Held und Leute
# im Speicher (sprung_680: je Runde Wald, Dorf, Schenke rund 105 MB mehr). Jetzt nur schwach gemerkt: dasselbe Bild in mehreren
# Materialien eines Ladens bleibt eins, mit dem Ort geht es
static var mipcache := {}   # Kennung des glTF-Bilds -> WeakRef auf das Bild mit Mipmaps (meist es selbst)

static func mip(t: Texture2D) -> Texture2D:
	# Bilder aus dem glTF bekommen Mipmaps (sonst flimmern Muster in der Ferne). Weg A (Bello 27.12., 17:09): in dasselbe Bild; ein
	# zweites daneben hielt das erste im Grafikspeicher fest (tests/bild_einmal.gd)
	if t == null: return null
	var id := t.get_instance_id()
	if mipcache.has(id):
		var alt = (mipcache[id] as WeakRef).get_ref()
		if alt: return alt
	var img := t.get_image()
	if img == null: return t
	if not t is ImageTexture and img.has_mipmaps() and not img.is_compressed(): return t     # K1-132: schon fertig eingelesen (Halter der Wandfackel), ein zweites läge nur doppelt im Speicher
	if img.is_compressed(): img.decompress()
	if not img.has_mipmaps(): img.generate_mipmaps()
	var r := t as ImageTexture
	if r: r.set_image(img)
	else: r = ImageTexture.create_from_image(img)
	mipcache[id] = weakref(r)
	return r

static func mip_aufraeumen() -> void:   # 680: Eintraege, deren Bild schon frei ist
	for id in mipcache.keys():
		if (mipcache[id] as WeakRef).get_ref() == null: mipcache.erase(id)

# 1155 (Chef 13.11., 15:12; 16.11., 13:49 „das Wasser, das ich entschieden habe, weder in der Höhle noch sonst irgendwo verwendet, noch im
# Bach, noch im Teich“): R10 Water Shader Kit, „Teich klar“ (623.6, Chef 08.11., 17:02) auf jeder Wasserflaeche (Dorfbach, Teich, Hoehle).
# Das Kit liegt nur im Bau (godot.yml, privat); fehlt es, bleibt unser Wasser. Sein Shader bekommt die Schablone 1 (keine Tusche auf dem
# Wasser, wie wasser.gdshader), den weichen Kartenrand und das Licht bei Nacht aus shader/wasser_kit.gdshaderinc
const KIT_SHADER := "res://addons/water_kit/shaders/lake.gdshader"
const KIT_VORGABE := "res://addons/water_kit/presets/lake/pond_clear.tres"
static var _kit: Shader
static var _kit_geprueft := false
static func kit_wasser() -> Shader:
	if _kit_geprueft: return _kit
	_kit_geprueft = true
	if not ResourceLoader.exists(KIT_SHADER) or not ResourceLoader.exists(KIT_VORGABE): return null
	var c := (load(KIT_SHADER) as Shader).code
	if not c.contains("void fragment()") or not c.contains("ALPHA = 1.0;"): return null   # andere Fassung des Kits: unser Wasser
	c = c.replace('#include "water_common.gdshaderinc"', '#include "res://addons/water_kit/shaders/water_common.gdshaderinc"\n#include "res://shader/wasser_kit.gdshaderinc"')
	var rm := c.find("render_mode")
	var ende := c.find(";", rm)
	c = c.substr(0, ende + 1) + "\nstencil_mode write, compare_always, 1;" + c.substr(ende + 1)
	# 1566: kit_sicht (Nebelkarte, nur Höhle) schwärzt Farbe, Licht und Glanz außer Sicht; rau, damit kein Spitzlicht bleibt
	c = c.replace("ALPHA = 1.0;", "float kit_rl = kit_rand(v_world, INV_VIEW_MATRIX) * kit_sicht(v_world);\n\tALBEDO *= mix(1.0, 0.5, night) * kit_rl;\n\tEMISSION = (EMISSION + ALBEDO * kit_selbst + kit_nacht(v_world, INV_VIEW_MATRIX, t)) * kit_rl;\n\tSPECULAR *= kit_rl;\n\tROUGHNESS = mix(1.0, ROUGHNESS, kit_rl);\n\tALPHA = 1.0;")
	_kit = Shader.new()
	_kit.code = c
	return _kit

static func kit_material(g: Gebiet) -> ShaderMaterial:
	var v := load(KIT_VORGABE) as ShaderMaterial
	var m := v.duplicate() as ShaderMaterial
	m.shader = kit_wasser()
	m.set_shader_parameter("rand_karte", g.rand_karte())
	g.rand_maske(m)   # Alpha: Wassertiefe (dorf.py), fuer die Lichtspur bei Nacht
	m.set_shader_parameter("karte", Vector2(g.karte.breite, g.karte.hoehe) * Karte.TS)
	if g.info.get("hoehle", false):   # 492 (alt MapCave POOL_S, POOL_D, GLINT: tief und schwarz, matter Glanz): dunkel wie unser Hoehlenteich;
		# Messlauf 1155: mit Glanz 2A3436 verschwand der Teich im Dunkel der Hoehle, darum matter Glanz (zwischen RIM und GLINT) und Eigenlicht 0,6 (mit GLINT und 1,0 glitzerte er hell)
		m.set_shader_parameter("shallow_color", Color.html("1E2A2C"))
		m.set_shader_parameter("deep_color", Color.html("06090A"))
		m.set_shader_parameter("reflection_color", Color.html("3E5A58"))
		m.set_shader_parameter("reflection_strength", 0.6)
		# 1566 (Chef 17.11., 14:50; t298.5 18.11., 14:31 „fail“: Teich leuchtet hell im Dunkeln, weit vom Pilzlicht): das Eigenlicht 0,6
		# leuchtete ohne jedes Licht und blieb unter dem Nebel sichtbar; jetzt nur vom Licht der Höhle beleuchtet wie Boden und Fels
		m.set_shader_parameter("kit_selbst", 0.0)
	return m

# Schablone (Stencil) fuer die Tusche wie Probe Build 12: 1 = Blueten (ohne Linie, sonst schwarze Kaefer) und Buesche (eigene Linie), 2 = Held (feinere Linie)
static var markiert := {}
## 4.3 (Chef 08.12.): Fels der Blutzahnhoehle mit R11-Fels (toon.gdshader FELS, Zahlen daten/hoehle_fels.json); fehlt das Paket, bleibt toon
static var _fels := {}
static var _fels_daten: Dictionary
static func fels(m: ShaderMaterial, teil: String) -> void:
	if _fels_daten.is_empty(): _fels_daten = JSON.parse_string(FileAccess.get_file_as_string("res://daten/hoehle_fels.json"))
	var tx: Dictionary = _fels_daten["texturen"]
	for k in tx:
		if not ResourceLoader.exists("res://addons/reeboo_surfaces/textures/%s.png" % tx[k]): return
	if not _fels.has(teil):
		var sh := Shader.new()
		sh.code = (m.shader as Shader).code.replace("shader_type spatial;", "shader_type spatial;\n#define FELS" + ("\n#define FELS_BODEN" if teil.ends_with("grund") else ""))
		_fels[teil] = sh
	m.shader = _fels[teil]
	for k in tx: m.set_shader_parameter(k, load("res://addons/reeboo_surfaces/textures/%s.png" % tx[k]))
	var d: Dictionary = _fels_daten[teil]
	for k in d: m.set_shader_parameter(k, d[k] if not d[k] is Array else (Vector2(d[k][0], d[k][1]) if d[k].size() == 2 else Color(d[k][0], d[k][1], d[k][2])))

static func toon_mark(k: int) -> Shader:
	if toon == null: toon = load("res://shader/toon.gdshader")
	if not markiert.has(k):
		var sh := Shader.new()
		sh.code = toon.code.replace("render_mode cull_disabled, specular_disabled;", "render_mode cull_disabled, specular_disabled;\nstencil_mode write, compare_always, %d;" % k)
		markiert[k] = sh
	return markiert[k]

## 1566 (Chef 17.11., 14:50, Bild Blutzahnhoehle: „Warum sehe ich da das Wasser durch, obwohl das ja nicht in meiner Sichtlinie ist?“):
## wasser.gdshader ist unbeleuchtet (draussen wie alt: Farbe fest, nachts gedimmt); in der dunklen Hoehle blieb der Teich darum hell,
## wo Boden und Fels ohne Licht schwarz sind, und hinter Waenden schimmerte er durch den Nebel (Deckung 0,92). Hier dieselbe Farbe,
## aber vom Licht der Hoehle beleuchtet (Feuer, Fackel, Pilze, Kristalle): ohne Licht dunkel wie der Boden ringsum
static var _wasser_hoehle: Shader = null
static func wasser_hoehle() -> Shader:
	if _wasser_hoehle == null:
		_wasser_hoehle = Shader.new()
		_wasser_hoehle.code = (load("res://shader/wasser.gdshader") as Shader).code.replace(
			"render_mode specular_disabled, unshaded;", "render_mode specular_disabled;")
	return _wasser_hoehle

# jedes Netz bekommt den Look der Probe; g (Gebiet) merkt sich Boden, Wasser, Glas und die Dorfmaterialien;
# mark = Schablone fuer alles (2 Held), sonst 1 fuer Blueten; aus sammelt die Materialien (Held: Aufhellung im Schatten)
static func male(n: Node, g: Gebiet = null, mark := 0, aus: Array = []) -> void:
	if toon == null: toon = load("res://shader/toon.gdshader")
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var nm := String(mi.name)
		var zk := zell_basis(nm) if g else ""
		# Rostock 24.12. (Build 332, Wald am A56): Kleines (dorf.py klein_teilen, tools/blender348/v3/schatten.json) wirft keinen Schatten
		if zk == "Dorf_Klein" or nm == "Dorf_Klein": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var zs := (zk + "|" + String(src.resource_name if src else "")) if zk != "" else ""
			if zs != "" and g.zell_mat.has(zs):
				mi.set_surface_override_material(i, g.zell_mat[zs])
				continue
			var m := ShaderMaterial.new()
			if g: m.set_shader_parameter("rand_karte", g.rand_karte())   # 1022: vor durchsicht (kette nimmt ihn mit)
			if g and nm.contains("Boden"):
				m.shader = load("res://shader/boden.gdshader")
				g.rand_maske(m)
				for k in ["gras", "erde", "pflaster"]: m.set_shader_parameter(k, bild(k))
				m.set_shader_parameter("karte", Vector2(g.karte.breite, g.karte.hoehe) * Karte.TS)
				g.boden = m
				mi.layers = BODEN_SCHICHT
			elif g and nm.contains("Wasser") and kit_wasser() != null:
				m = kit_material(g)
				m.set_shader_parameter("mondspur", mondspur(g.karte.id))
				g.wasser = m
			elif g and nm.contains("Wasser"):
				m.shader = load("res://shader/wasser.gdshader")
				g.rand_maske(m)   # Alpha: Wassertiefe (dorf.py)
				m.set_shader_parameter("karte", Vector2(g.karte.breite, g.karte.hoehe) * Karte.TS)
				m.set_shader_parameter("mondspur", mondspur(g.karte.id))
				g.wasser = m
				if g.info.get("hoehle", false):   # 1566: in der Hoehle vom Licht der Hoehle beleuchtet (siehe wasser_hoehle)
					m.shader = wasser_hoehle()
				if g.info.get("hoehle", false):   # 492 Abgleich (Pruefer 03.11.: Teich hell tuerkis, heller als ringsum, glaenzt): alt MapCave POOL_S, POOL_D, GLINT, tief und schwarz
					m.set_shader_parameter("rim", Color.html("1E2A2C"))
					m.set_shader_parameter("deep", Color.html("06090A"))
					m.set_shader_parameter("glint_c", Color.html("5E8A88"))
			else:
				var rn := String(src.resource_name) if src else ""
				var busch := rn.begins_with("laub_busch")   # Tusche im Zeichner (toon kontur), nicht als Bildschirmlinie
				var nadel := rn.begins_with("laub_nadel")   # Runde 10 (Helfer an Lauf 35: Fichten als schwarzer Scherenschnitt): feinere Linie wie der Held
				# Runde 11 (Chefrunde 25.10., 11:48: Tusche nach dem Licht fuer alle Objekte, auch Baeume): Laubkronen wie die Buesche
				var krone := rn.begins_with("laub") and not busch and not nadel
				m.shader = toon_mark(mark) if mark else (toon_mark(1) if rn.begins_with("bluete") or busch or krone else (toon_mark(2) if nadel else toon))
				if busch or krone:
					m.set_shader_parameter("kontur", 1.0)
					m.set_shader_parameter("licht_dir", Licht.richtung())
					Licht.nach_licht.append(m)
				if g and g.info.get("hoehle", false) and (nm.contains("Wand_") or nm.begins_with("Grund_")):
					fels(m, "grund" if nm.begins_with("Grund_") else "wand")
					# Boden wirft keinen Schatten (alle Lichter stehen darueber): spart die Schattendurchgaenge der Lichter fuer sein Relief
					if nm.begins_with("Grund_"):
						mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						g.ausgang_schein(m)
				aus.append(m)
				var tex: Texture2D = null
				if src is BaseMaterial3D: tex = (src as BaseMaterial3D).albedo_texture
				m.set_shader_parameter("tex", mip(tex) if tex else bild("weiss"))
				Relief.setze(m, tex)   # Ludwig 10.12.: Relief der Kaufmodelle (daten/relief.json)
				# 831: Blattkarten der Bausatz-Baeume (glTF MASK) wie dort ausgeschnitten, vor der Durchsicht (kette nimmt schnitt mit)
				if src is BaseMaterial3D and (src as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
					m.set_shader_parameter("schnitt", (src as BaseMaterial3D).alpha_scissor_threshold)
				if src and String(src.resource_name).begins_with("laub"):
					m.set_shader_parameter("sway", 0.0 if nm.begins_with("Randwald") else 1.0)   # 505c: aeussere Reihen ohne Wind
					if g and not busch: g.durchsicht(m, 2 if nadel else (1 if krone else 0))   # Busch kniehoch: keine Durchsicht (ersetzte sonst den Shader mit Schablone)
				elif g and src and String(src.resource_name).begins_with("rinde"):
					m.set_shader_parameter("cut_ab", 1.4)
					g.durchsicht(m)
				if g and nm.contains("Glas"): g.glas.append(m)
				if rn.begins_with("leucht"):   # 492 Hoehle: Kristalle violett, Leuchtpilze tuerkis (alt MapCave crystal, cap), Tag und Nacht
					m.set_shader_parameter("glow", 0.18)   # Lauf 1 (Pruefer: Kristalle weiss statt violett): 0,55 war zu viel; 492 Abgleich: Hoehle ×2,1 heller, 0,3 -> 0,18
					m.set_shader_parameter("glow_col", Vector3(0.69, 0.53, 1.0) if rn.contains("kristall") else Vector3(0.38, 0.91, 0.85))
				if rn.begins_with("glut"):   # 490 Glut im Lagerfeuer: leuchtet von selbst, nachts staerker (nacht())
					m.set_shader_parameter("glow", 0.6)
					m.set_shader_parameter("glow_col", Vector3(1.0, 0.45, 0.15))
					if g: g.glut.append(m)
			mi.set_surface_override_material(i, m)
			if zs != "": g.zell_mat[zs] = m
			if g and src and String(src.resource_name).begins_with("bluete"): g.blueten.append([mi, i, m])   # 1205 (gras_neu)
		# 492 Hoehle (Lauf 1, Pruefer: Ausgang und Lichtschacht ohne sichtbare Quelle): Ausblick und Spalt leuchten (Himmel_…), der
		# Lichtstrahl ist durchscheinend (Strahl_…); beide tags hell, nachts schwach (nacht())
		if g and (nm.begins_with("Himmel") or nm.begins_with("Strahl")):
			var sm := StandardMaterial3D.new()
			sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			sm.vertex_color_use_as_albedo = true
			if nm.begins_with("Strahl"):
				sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
				sm.cull_mode = BaseMaterial3D.CULL_DISABLED
				sm.albedo_color = Color(1, 1, 1, 0.05)
			mi.material_override = sm
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.himmel.append(sm)
	for c in n.get_children(): male(c, g, mark, aus)

## Höhlenausgang: der Steinboden wird mittags zum Ausgang hin heller (toon.gdshader ausgang, Zahlen aus hoehle.json über cave-info.json)
func ausgang_schein(m: ShaderMaterial) -> void:
	var a: Dictionary = info.get("ausgang_schein", {})
	if a.is_empty(): return
	var ts: float = info["kachel_m"]
	m.set_shader_parameter("ausgang", Vector3(a["ausgang"][0], a["ausgang"][1], a["ausgang"][2]))
	m.set_shader_parameter("ausgang_lauf", Vector3(float(a["ab"]) * ts, float(a["voll"]) * ts, a["seite"]))
	m.set_shader_parameter("ausgang_farbe", Vector3(a["farbe"][0], a["farbe"][1], a["farbe"][2]))
	ausgang_boden.append(m)

var ausgang_boden: Array[ShaderMaterial] = []
var nacht_jetzt := 0.0
func nacht(k: float) -> void:
	nacht_jetzt = k
	if effekte: effekte.nacht(k)
	if raumlicht: raumlicht.nacht(k)
	# 348.9: nachts wie alt geeicht (Laternen, Fenster, Lichtinseln am Boden kleiner; alt p90 46)
	# Nachtlicht (Chef 15.12., 21:50 „102“): Laternen und Fenster nach daten/nachtlicht.json (vorher 1,4, 3 m: Fenster ohne Licht)
	for o in lampen: o.light_energy = float(o.get_meta("kraft_nacht")) * k
	for s in fenster_lichter: s.light_energy = float(s.get_meta("kraft_nacht")) * k
	for m in glut: m.set_shader_parameter("glow", 1.0 if info.get("hoehle", false) else 0.35 + 0.65 * k)   # 492: in der Hoehle ist immer Nacht
	for m in ausgang_boden: m.set_shader_parameter("ausgang_hell", float(info["ausgang_schein"]["hell"]) * (1.0 - k))
	for m in himmel:   # 492: tags hell, nachts Mond (alt SKYLIGHT, CAVE_EXIT: When.SUN / When.MOON)
		var hell := lerpf(1.0, 0.18, k)
		if m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED: m.albedo_color = Color(hell, hell, hell * lerpf(1.0, 1.4, k))
		else: m.albedo_color = Color(1, 1, 1, lerpf(0.035, 0.01, k)); strahl_basis = m.albedo_color.a   # 492: Hoehle jetzt ×2,1 heller (licht.gd)
	for f in feuer: f["basis"] = 0.5 + 1.6 * k   # 490: Garricks Feuer, nachts die einzige warme Insel (LISTE-UMZUG-348 Stimmung)
	for m in glas:
		m.set_shader_parameter("glow", 0.5 * k)
		glanz_kette(m)
	if wasser: wasser.set_shader_parameter("night", k)
	if boden: boden.set_shader_parameter("night", k)
	if halme: halme.set_shader_parameter("night", k)
	if korn_mat: korn_mat.set_shader_parameter("night", k)
	for m in schein_mat: m.set_shader_parameter("night", k)
	for f in falter: (f["n"] as Node3D).visible = k < 0.5
	if gluehwuermchen: gluehwuermchen.nacht = k
	if teich: teich.nacht_k = k
	if gasthaus: gasthaus.nacht(k)
	for r in rauch: r.color = Color(0.70, 0.68, 0.65, 0.55).lerp(Color(0.31, 0.29, 0.28, 0.5), k)
	for f in feuer: feuer_farbe(f, k)

# Laub vor dem Helden, nach der Tusche (Prioritaet 1, 2 wie Rauch), sonst Tuschering an der Lochkante: erst nur Tiefe (vorderste
# Lage gewinnt), dann halbdurchsichtig nur diese Lage; sonst malt eine innere, verschattete Kugel oder der Stamm dunkle Keile.
# Laub und Rinde sind geschlossen: ohne Rueckseiten (nicht ins Innere angeschnittener Kronen sehen).
static var durch_shader := {}   # [Schablone, cull] -> drei Durchgaenge
# mark: Schablone wie toon_mark (2 = feinere Linie, Fichten), sonst ersetzte die Durchsicht sie
static func durch_shaders(mark: int, cull: String) -> Array:
	var key := [mark, cull]
	if not durch_shader.has(key):
		var basis := toon_mark(mark) if mark else toon
		var liste: Array[Shader] = []
		# DURCH malt jeden Bildpunkt nur einmal (Schablone 3), sonst dunkeln aufeinanderliegende Teile doppelt ab (Helfer: Vordach, Fensterrahmen)
		for art in [cull + ",", cull + ", depth_draw_always, blend_mix, unshaded,\n#define DURCH\n#define TIEFE\n", cull + ", depth_draw_never, blend_mix,\n#define DURCH\n#define EINMAL\n"]:
			var sh := Shader.new()
			var code := basis.code
			if art.contains("DURCH"): code = toon.code   # ohne die Schablone der Zeichnung (toon_mark), die gilt nur deckend
			sh.code = code.replace("render_mode cull_disabled,", "render_mode " + art)
			if art.contains("EINMAL"): sh.code = sh.code.replace("specular_disabled;", "specular_disabled;\nstencil_mode read, write, compare_not_equal, 3;")
			liste.append(sh)
		durch_shader[key] = liste
	return durch_shader[key]

# die beiden Durchgaenge nach der Tusche (TIEFE, DURCH) an m haengen; gibt den letzten zurueck
static func kette(m: ShaderMaterial, sh: Array) -> ShaderMaterial:
	var vor := m
	for i in [1, 2]:
		var d := ShaderMaterial.new()
		d.shader = sh[i]
		d.render_priority = i
		for k in ["tex", "sway", "cut_ab", "kontur", "licht_dir", "glow", "glow_col", "rand_karte", "schnitt"]:
			if m.get_shader_parameter(k) != null: d.set_shader_parameter(k, m.get_shader_parameter(k))
		if m.get_shader_parameter("kontur"): Licht.nach_licht.append(d)
		vor.next_pass = d
		vor = d
	return vor

# 1720 (Chef 03.12., 06:13: „Lösung 3 m bleibt“): Zahlen und Karten in daten/vordergrund.json; leer, wo der Vordergrund stehen bleibt
static var _vorn_daten := {}
static func vordergrund(id: String) -> Dictionary:
	if _vorn_daten.is_empty(): _vorn_daten = JSON.parse_string(FileAccess.get_file_as_string("res://daten/vordergrund.json"))
	return _vorn_daten if id in _vorn_daten["karten"] else {}

func durchsicht(m: ShaderMaterial, mark := 0) -> void:
	var v := vordergrund(karte.id)
	var sh := durch_shaders(mark, "cull_back")
	m.shader = sh[0]
	kette(m, sh)
	var x := m
	while x:
		x.set_shader_parameter("cut_on", 1.0)
		if String(karte.daten.get("art", "")) == "FOREST": x.set_shader_parameter("cut_weit", 1.3)   # 491 (353a): Held ganz zu sehen
		if not v.is_empty():
			x.set_shader_parameter("vorn", Vector2(v["umkreis"], v["weich"]))
			x.set_shader_parameter("vorn_ab", Vector2(v["ab"][0], v["ab"][1]))
			x.set_shader_parameter("vorn_krone", v["krone"])
		laub.append(x)
		x = x.next_pass as ShaderMaterial

# 1720: der Übergang zwischen Baum und frei ist beim Gehen und Drehen weich; steht der Held, wird er in „ruhe“ Sekunden scharf, damit
# kein Baum halb durchsichtig stehen bleibt (toon.gdshader vorn_scharf)
var vorn_scharf := 0.0
var _vorn_lage := []
func vorn_ruhe(held_pos: Vector3, zur: Vector3, dt: float) -> void:
	var v := vordergrund(karte.id)
	if v.is_empty(): return
	var steht: bool = not _vorn_lage.is_empty() and held_pos.is_equal_approx(_vorn_lage[0]) and zur.is_equal_approx(_vorn_lage[1])
	_vorn_lage = [held_pos, zur]
	var alt := vorn_scharf
	vorn_scharf = clampf(vorn_scharf + (-dt if steht else dt) / float(v["ruhe"]), float(v["scharf"]), 1.0)
	# auch die deckenden Zwillinge: der Baum weicht in jeder Zelle, ohne sie auf die Durchsicht mit ihren drei Durchgängen umzustellen.
	# Der freie Boden gilt um den Helden, nicht um den Gesprächspartner
	for m in zwilling.values(): m.set_shader_parameter("cut_pos", held_pos + Vector3(0, 0.9, 0))
	if vorn_scharf == alt: return
	for m in laub: m.set_shader_parameter("vorn_scharf", vorn_scharf)
	for m in zwilling.values(): m.set_shader_parameter("vorn_scharf", vorn_scharf)

# Cäsar 10.12. (Chef 10.12., 11:03: Knopf zum Sprechen da, Morwen nicht zu sehen; Kamera gedreht, Laub oder Huette davor): die Person
# in Sprechweite (spiel.gd person_nah) bekommt dieselbe Durchsicht wie der Held, Laub und Haus als Ganzes
var partner: Node3D = null
func nah(_an: bool, held_pos: Vector3, wer: Node3D = null) -> void:
	partner = wer
	for m in laub:
		m.set_shader_parameter("cut_pos", held_pos + Vector3(0, 0.9, 0))
		m.set_shader_parameter("cut2_on", 1.0 if wer else 0.0)
		if wer: m.set_shader_parameter("cut_pos2", wer.global_position + Vector3(0, 0.9, 0))
	var cam := kamera if kamera else get_viewport().get_camera_3d()
	if cam: vorn_ruhe(held_pos, cam.global_basis.z, get_process_delta_time())
	zellen_nah(held_pos, wer.global_position if wer else held_pos)

# 1484a: Name ohne Zelle („Dorf_Netz_Z3_-2“ -> „Dorf_Netz“), sonst leer
static func zell_basis(nm: String) -> String:
	if zell_muster == null:
		zell_muster = RegEx.new()
		zell_muster.compile("^(.+)_Z-?\\d+_-?\\d+$")
	var r := zell_muster.search(nm)
	return r.get_string(1) if r else ""

# 1484a: Zellen mit Durchsicht merken, jede Durchsicht bekommt einen deckenden Zwilling; erst alle deckend, nah() schaltet
func baue_zellen(n: Node) -> void:
	if n is MeshInstance3D and zell_basis(String(n.name)) != "":
		var mi := n as MeshInstance3D
		var durch: Array = []
		var deck: Array = []
		var mit := false
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i) as ShaderMaterial
			durch.append(m)
			if m and m in laub:
				mit = true
				if not zwilling.has(m):
					var d := m.duplicate() as ShaderMaterial
					d.next_pass = null
					d.set_shader_parameter("cut_on", 0.0)
					if d.get_shader_parameter("kontur"): Licht.nach_licht.append(d)
					zwilling[m] = d
				deck.append(zwilling[m])
			else: deck.append(m)
		if mit:
			var z := {"mi": mi, "box": mi.global_transform * mi.get_aabb(), "durch": durch, "deck": deck, "nah": true}
			zellen.append(z)
			zelle_setzen(z, false)
	for c in n.get_children(): baue_zellen(c)

func zelle_setzen(z: Dictionary, an: bool) -> void:
	if z["nah"] == an: return
	z["nah"] = an
	var mi: MeshInstance3D = z["mi"]
	var liste: Array = z["durch"] if an else z["deck"]
	for i in liste.size(): mi.set_surface_override_material(i, liste[i])

# 1484a: Durchsicht in den Zellen, die das Loch beruehren koennen: Strecke vom Helden (1,2 m dahinter) zur Kamera bis 25 m ueber ihm,
# Zelle um den Lochrand (toon.gdshader deck: 2 × cut_weit quer) und 0,5 m Spiel erweitert
const ZELL_RAND := 2.0 * 1.3 + 0.5
func zellen_nah(held_pos: Vector3, wer_pos := held_pos) -> void:
	if zellen.is_empty(): return
	var cam := kamera if kamera else get_viewport().get_camera_3d()
	if cam == null: return
	var zur := cam.global_transform.basis.z.normalized()   # vom Bild zur Kamera
	var strecken := []
	for p in [held_pos, wer_pos]:
		var mitte: Vector3 = p + Vector3(0, 0.9, 0)
		strecken.append([mitte - zur * 1.2, mitte + zur * (25.0 / maxf(zur.y, 0.2))])
	for z in zellen:
		var box := (z["box"] as AABB).grow(ZELL_RAND)
		zelle_setzen(z, box.intersects_segment(strecken[0][0], strecken[0][1]) != null or box.intersects_segment(strecken[1][0], strecken[1][1]) != null)

# ---------------------------------------------------------------- Durchsicht als Ganzes (DESIGN-STIL „Karte und Raeume“, alt WorldScreen.hides)
# Haus, Stand, Brunnen, Laterne, Schild: verdeckt das Ding den Oberkoerper des Helden (Strahlen von Huefte bis Kopf zur Kamera),
# wird es als Ganzes halb durchsichtig, weich in 0,3 s; was nur bis zur Huefte reicht (Bank, Theke, Fass), bleibt deckend.
const DURCH_SCHICHT := 1 << 19         # nur fuer die Strahlen; der Held geht nach Karte.begehbar, nicht nach Koerpern
const DURCH_A := 0.5                   # alt: zusammen halb (Test 0.1.576: 0,2 zu stark; 27e.1: 35 % zu schwach)

# 640: das Sonnenamulett (raum.py „Altar_Sonne“) liegt erst nach Kapitel 1 wieder auf dem Altar, bis dahin ist die Halterung leer
func altarsonne(da: bool) -> void:
	for n in find_children("Altar_Sonne", "", true, false): (n as Node3D).visible = da

# 530 (Chef 03.11., 23:40 „Schlagbaum öffnet sich nicht visuell“): der Balken ist zu oder steht offen aufrecht am Pfosten wie alt
# (MapTownIso.barrier open; dorf.py „Schlagbaum_zu_…“, „Schlagbaum_auf_…“); beim Laden und nach jeder neuen Flagge (spiel.gd flaggen_neu)
func schlagbaum(offen: bool) -> void:
	for n in find_children("Schlagbaum_*", "", true, false):
		var nm := String(n.name)
		if n is Node3D: (n as Node3D).visible = nm.begins_with("Schlagbaum_auf") == offen

# K1-123: Aufklappbare Truhendeckel (dorf.py kiste(), hoehle.py truhe() -> „Truhe_Deckel_<c>_<r>“, Ursprung am hinteren Scharnier).
# Winkel und Dauer aus daten/truhendeckel.json; Basis wird einmal gemerkt und lokal um X nach hinten gedreht (negativ).
static var _truhen_cfg := {}
var truhen_deckel := {}   # id -> {"node": Node3D, "basis_zu": Basis, "winkel_rad": float, "offen": bool, "tween": Tween}

static func truhen_daten() -> Dictionary:
	if _truhen_cfg.is_empty():
		var pfad := "res://daten/truhendeckel.json"
		if FileAccess.file_exists(pfad):
			var j = JSON.parse_string(FileAccess.get_file_as_string(pfad))
			if j is Dictionary: _truhen_cfg = j
	return _truhen_cfg

static func truhen_winkel_grad(id: String) -> float:
	var cfg := truhen_daten()
	var einzeln: Dictionary = cfg.get("winkel_je_truhe", {})
	return float(einzeln.get(id, cfg.get("offen_grad", 0.0)))

static func truhen_dauer_s() -> float:
	return float(truhen_daten().get("dauer_s", 0.0))

func _truhe_eintrag(k: Dictionary) -> Dictionary:
	var id := String(k.get("id", ""))
	if id == "": return {}
	if truhen_deckel.has(id) and is_instance_valid(truhen_deckel[id]["node"]):
		return truhen_deckel[id]
	var nm := "Truhe_Deckel_%d_%d" % [int(k["x"]), int(k["y"])]
	var n := find_child(nm, true, false) as Node3D
	if n == null: return {}
	var e := {"node": n, "basis_zu": n.basis, "winkel_rad": 0.0, "offen": false, "tween": null}
	truhen_deckel[id] = e
	return e

func truhen(flaggen: Dictionary) -> void:
	if karte == null: return
	for k in karte.daten.get("kisten", []):
		var id := String(k["id"])
		var offen := flaggen.has("kiste:" + id)
		var e := _truhe_eintrag(k)
		if e.is_empty(): continue
		if e["tween"] is Tween and (e["tween"] as Tween).is_valid(): (e["tween"] as Tween).kill()
		e["tween"] = null
		var ziel := -deg_to_rad(truhen_winkel_grad(id)) if offen else 0.0
		e["winkel_rad"] = ziel
		e["offen"] = offen
		(e["node"] as Node3D).basis = (e["basis_zu"] as Basis) * Basis(Vector3.RIGHT, ziel)

func truhe_oeffnen(id: String, sofort := false) -> void:
	if karte == null: return
	var k_dat := {}
	for k in karte.daten.get("kisten", []):
		if String(k["id"]) == id: k_dat = k; break
	if k_dat.is_empty(): return
	var e := _truhe_eintrag(k_dat)
	if e.is_empty(): return
	var ziel := -deg_to_rad(truhen_winkel_grad(id))
	if e["offen"] and is_equal_approx(float(e["winkel_rad"]), ziel): return
	if e["tween"] is Tween and (e["tween"] as Tween).is_valid(): (e["tween"] as Tween).kill()
	e["tween"] = null
	e["offen"] = true
	var n := e["node"] as Node3D
	var basis_zu := e["basis_zu"] as Basis
	var dauer := truhen_dauer_s()
	if sofort or dauer <= 0.0 or not is_inside_tree():
		e["winkel_rad"] = ziel
		n.basis = basis_zu * Basis(Vector3.RIGHT, ziel)
		return
	var start := float(e["winkel_rad"])
	var tw := create_tween()
	e["tween"] = tw
	tw.tween_method(func(w: float):
		if not is_instance_valid(n): return
		e["winkel_rad"] = w
		n.basis = basis_zu * Basis(Vector3.RIGHT, w)
	, start, ziel, dauer).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

# 29.3 der neue Aushang am Anschlagbrett wie alt (MapTownIso.noticeBoard fresh; dorf.py „Gruppe_brett_…_Zettel“): er hängt, solange
# etwas Ungelesenes am Brett ist (Auftraege.frisch); spiel.gd zettel_neu
func zettel(neu: bool) -> void:
	for n in find_children("Gruppe_brett_*_Zettel", "", true, false):
		if n is Node3D: (n as Node3D).visible = neu

func baue_gruppen(n: Node) -> void:
	if n is MeshInstance3D and String(n.name).begins_with("Gruppe_"):
		var mi := n as MeshInstance3D
		var key := String(mi.name).trim_suffix("_Glas").trim_suffix("_Zettel")   # der Zettel verblasst mit seinem Brett
		# 1423: hohe Felswand der Hoehle (hoehle.py „Gruppe_Wand_…“): halb durchsichtig deckte der dunkle Fels den Helden weiter; sie
		# oeffnet ein Loch um ihn wie das Laub im Wald (toon cut_*), nur solange sie ihn verdeckt
		if not gruppen.has(key): gruppen[key] = {"mats": [], "a": 1.0, "ziel": 1.0, "loch": key.contains("Wand_")}
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i) as ShaderMaterial
			# eigene Kette (Laub am Haus: Efeu, Blumenkasten) bleibt; sonst kommt sie erst beim Ausblenden dazu
			gruppen[key]["mats"].append({"m": m, "eigen": m.next_pass != null, "kette": null})
		if not String(mi.name).ends_with("_Glas") and not String(mi.name).ends_with("_Zettel"):   # der Zettel zählte sonst doppelt
			var body := StaticBody3D.new()
			body.collision_layer = DURCH_SCHICHT
			body.collision_mask = 0
			body.set_meta("gruppe", key)
			var cs := CollisionShape3D.new()
			cs.shape = mi.mesh.create_trimesh_shape()
			# 1423b (t296.1, Chef 17.11., 11:01: kein Loch, Held hinter der Wand): die Felswaende der Hoehle sind einseitig, ihre Rueckseite
			# zeigt zum Helden; der Strahl von der Brust zur Kamera traf sie nicht (nachgestellt an Gruppe_Wand_N_hoch_2, Kachel 2/11)
			(cs.shape as ConcavePolygonShape3D).backface_collision = true
			body.add_child(cs)
			mi.add_child(body)
	for c in n.get_children(): baue_gruppen(c)

func _physics_process(_dt: float) -> void:
	if held == null or kamera == null or gruppen.is_empty(): return
	var raum := get_world_3d().direct_space_state
	var zur := kamera.global_basis.z          # zur Kamera (sie blickt nach -z)
	var quer := kamera.global_basis.x
	var treffer := {}
	var koerper: Array = [held.global_position]
	if partner and is_instance_valid(partner): koerper.append(partner.global_position)   # Cäsar 10.12.: auch die Person in Sprechweite
	for fuss in koerper:
		var tr := {}
		_strahlen(raum, fuss, zur, quer, tr)
		for gk in tr: treffer[gk] = maxi(int(treffer.get(gk, 0)), int(tr[gk]))
	# erst ab 4 von 9 Strahlen: ein Pfahl vor dem Helden laesst ihn sichtbar und wird nicht zum grauen Schleier (Helfer an drehen, Laterne)
	for key in gruppen: gruppen[key]["ziel"] = DURCH_A if treffer.get(key, 0) >= 4 else 1.0

func _strahlen(raum: PhysicsDirectSpaceState3D, fuss: Vector3, zur: Vector3, quer: Vector3, treffer: Dictionary) -> void:
	for h in [1.05, 1.4, 1.7]:                # Huefte bis Kopf (Held 1,8 m)
		for s in [-0.12, 0.0, 0.12]:              # Rumpfbreite; 0,2 traf das Standdach neben dem Umhang (Helfer an drehen)
			var von: Vector3 = fuss + Vector3(0, h, 0) + quer * s
			var q := PhysicsRayQueryParameters3D.create(von, von + zur * 40.0, DURCH_SCHICHT)
			var aus: Array[RID] = []
			for k in 3:                       # bis drei Dinge hintereinander
				q.exclude = aus
				var r := raum.intersect_ray(q)
				if r.is_empty(): break
				var gk: String = (r["collider"] as Node).get_meta("gruppe")
				treffer[gk] = treffer.get(gk, 0) + 1
				aus.append(r["rid"])

func blende_gruppen(dt: float) -> void:
	for key in gruppen:
		var g: Dictionary = gruppen[key]
		var a: float = g["a"]
		var z: float = g["ziel"]
		var loch: bool = g.get("loch", false)
		if a == z and not (loch and a < 1.0): continue   # das Loch folgt dem Helden
		a = move_toward(a, z, dt / 0.3)
		g["a"] = a
		for e in g["mats"]:
			var m: ShaderMaterial = e["m"]
			if not e["eigen"]:
				if a < 1.0 and m.next_pass == null:
					if e["kette"] == null:             # der deckende Durchgang bleibt (toon kennt „weg“), Schablone auch
						kette(m, durch_shaders(0, "cull_disabled"))
						e["kette"] = m.next_pass
					else: m.next_pass = e["kette"]
					glanz_kette(m)
				elif a >= 1.0: m.next_pass = null
			var x := m
			while x:
				if loch:   # waechst weich mit a (cut_weit hoechstens 1, sonst rechnet toon die Deckkraft wie im Tiefen Wald)
					x.set_shader_parameter("cut_on", 1.0 if a < 1.0 else 0.0)
					x.set_shader_parameter("cut_weit", maxf(0.01, (1.0 - a) / (1.0 - DURCH_A)))
					if held: x.set_shader_parameter("cut_pos", held.global_position + Vector3(0, 0.9, 0))
				else:
					x.set_shader_parameter("weg", 1.0 if a < 1.0 else 0.0)
					x.set_shader_parameter("durch_a", a)
				x = x.next_pass as ShaderMaterial

# 608 (Chef 07.11., t268: „Pims Hütte am Tag, wenn sie transparent wird, … dann geht das Licht im Haus an“): die Durchgaenge der
# Durchsicht (kette) nahmen den Glanz der Fenster von dem Augenblick, als das Haus zum ersten Mal durchsichtig wurde; war das nachts,
# leuchteten sie am Tag weiter. Jetzt bekommt die Kette den Glanz des deckenden Durchgangs, beim Einhaengen und bei jedem Tageswechsel
static func glanz_kette(m: ShaderMaterial) -> void:
	var x := m.next_pass as ShaderMaterial
	while x:
		x.set_shader_parameter("glow", m.get_shader_parameter("glow"))
		x = x.next_pass as ShaderMaterial

# Blender (x, y Norden, z oben) -> Godot (x, y oben, z Sueden)
static func gpos(p: Array) -> Vector3:
	return Vector3(float(p[0]), float(p[2]), -float(p[1]))

const BODEN_SCHICHT := 2     # Boden nur im Licht der Sonne; Laternen und Fenster malen ihn selbst (boden.gdshader, inseln)
func baue_lampen() -> void:
	var inseln := PackedVector4Array()
	for l in info["lichter"]:
		var art: String = l["art"]
		if art == "feuer":   # 490 Lagerfeuer (dorf.py lagerfeuer): Licht flackert, Flammen und Rauch, Tag und Nacht
			var fq := gpos(l["pos"])
			inseln.append(Vector4(fq.x, fq.z, 3.2 * Karte.TS, float(nachtlicht()["lagerfeuer"]["schein"])))
			baue_feuer(fq)
			continue
		if art != "laterne" and art != "fenster": continue
		var q := gpos(l["pos"])
		if art == "fenster":   # wie MapLight WINDOW: vor dem Haus auf den Boden, Reichweite 1,6 Kacheln, Staerke 0,7
			inseln.append(Vector4(q.x, q.z + 0.5, 1.6 * Karte.TS, 0.7))
			tuschelicht(Vector3(q.x, maxf(q.y, 1.2), q.z + 0.3), 1.6 * Karte.TS, 0.6)   # 348.13b
			fensterlicht(q)
			continue
		inseln.append(Vector4(q.x, q.z, float(l.get("reich", 2.6)) * Karte.TS, float(l.get("kraft", 0.95))))   # LAMP (Bruecke 2,4/0,8; Kael 1,2/0,3)
		if l.get("kerze", false): continue   # Kaels Laterne: nur ein kleiner, matter Fleck, kein Laternenlicht
		var la: Dictionary = nachtlicht()["laterne"]
		var o := OmniLight3D.new()
		o.position = q
		o.omni_range = float(la["reich"])
		o.light_color = farbe(la["farbe"])
		o.omni_attenuation = float(la["abfall"])
		o.light_cull_mask = 0xFFFFF & ~BODEN_SCHICHT
		o.light_energy = 0.0
		o.set_meta("kraft_nacht", float(la["kraft"]))
		if bool(la["schatten"]):   # wie die Innenlichter: ab Mittel, Grafik.setze schaltet mit
			o.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID   # Würfelschatten löschen das Licht im Renderer mobile ganz (ladebild_probe)
			o.shadow_enabled = Grafik.innen_schatten()
			o.add_to_group("grafik_schatten")
		add_child(o)
		lampen.append(o)
		o.set_meta("reich", o.omni_range)   # 348.13b: Tusche nach der Laterne
		o.set_meta("kraft", 0.95)
		o.add_to_group("tuschelicht")
	inseln = inseln.slice(0, 64)
	for m in [boden, halme, wasser]:
		if m:
			m.set_shader_parameter("insel_kraft", float(nachtlicht()["insel_kraft"]))
			if m != wasser: insel_hell(m)
			m.set_shader_parameter("inseln", inseln)
			m.set_shader_parameter("inseln_n", inseln.size())
	insel_liste = inseln
	steg_schein()

## Bodenschein am Handy (Renderer mobile, shader/bodenschein.gdshaderinc): nur die Orte, die in nachtlicht.json „insel_handy“ stehen
func insel_handy() -> Array:
	return [] if RenderingServer.get_current_rendering_method() == "gl_compatibility" else nachtlicht()["insel_handy"].get(karte.id, [])

func insel_hell(m: ShaderMaterial) -> void:
	var a := insel_handy()
	if a.is_empty(): return
	m.set_shader_parameter("insel_hell", Vector3(a[0], a[1], a[2]))
	var u: Array = nachtlicht()["insel_ufer"]
	m.set_shader_parameter("insel_ufer", Vector2(u[0], u[1]))
	m.set_shader_parameter("insel_kraft", float(nachtlicht()["insel_kraft"]))   # Halme sonst mit der Vorgabe 0,6 dunkler als der Boden

func kit_schein() -> void:
	if insel_handy().is_empty(): return
	for g in kit_gras:
		var m := g.material_override as ShaderMaterial
		if schein_mat.has(m): continue
		m.shader = GrasBausatz.mit_schein(m.shader)
		schein_dazu(m)

func schein_dazu(m: ShaderMaterial) -> void:
	m.set_shader_parameter("inseln", insel_liste)
	m.set_shader_parameter("inseln_n", insel_liste.size())
	m.set_shader_parameter("night", boden.get_shader_parameter("night") if boden else null)
	insel_hell(m)
	schein_mat.append(m)

## Die Brücke ist ein eigenes Netz: ihre Bretter blieben unter der Laterne dunkel, der Boden daneben hell (nachtlicht.json „insel_stoffe“)
static var _steg: Shader
func steg_schein() -> void:
	if insel_handy().is_empty(): return
	var stoffe: Dictionary = nachtlicht()["insel_stoffe"].get(karte.id, {})
	for zs: String in zell_mat:
		var hoch = stoffe.get(zs.get_slice("|", 1))
		var m := zell_mat[zs] as ShaderMaterial
		if hoch == null or m == null or m.shader != toon: continue
		if _steg == null:
			_steg = Shader.new()
			_steg.code = toon.code.replace("void fragment() {", """#define ECKFARBE_DA
#include "res://shader/bodenschein.gdshaderinc"
uniform float insel_hoch = 0.0;
void fragment() {""").replace("	EMISSION = eckfarbe(glow_col * glow);\n", """	EMISSION = eckfarbe(glow_col * glow);
	if (night > 0.0 && wpos.y < insel_hoch && (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y > 0.8) {
		float insel_k = insel_naehe(wpos.xz);
		EMISSION += bodenschein(ALBEDO, insel_k, wpos.y) * insel_anteil(insel_k) / max(insel_hell.x, 0.001);
	}
""")
		m.shader = _steg
		m.set_shader_parameter("insel_hoch", float(hoch))
		schein_dazu(m)

## Nachtlicht (Chef 15.12., 21:50 „102“): Zahlen aus daten/nachtlicht.json
static var _nachtlicht := {}
static func nachtlicht() -> Dictionary:
	if _nachtlicht.is_empty(): _nachtlicht = JSON.parse_string(FileAccess.get_file_as_string("res://daten/nachtlicht.json"))
	return _nachtlicht

## Rauch und Flamme am Lagerfeuer, Zahlen fürs Handy (Renderer mobile) aus daten/nachtlicht.json „lagerfeuer“
static func feuer_farbe(f: Dictionary, k: float) -> void:
	var d: Dictionary = nachtlicht()["lagerfeuer"]
	var r: CPUParticles3D = f["rauch"]
	r.color = farbe(d["rauch_tag"]).lerp(farbe(d["rauch_nacht"]), k)
	r.color.a = lerpf(float(d["rauch_tag"][3]), float(d["rauch_nacht"][3]), k)
	var fl: CPUParticles3D = f["flammen"]
	fl.color = farbe(d["flamme_tag"]).lerp(farbe(d["flamme_nacht"]), k)

static func farbe(a: Array) -> Color: return Color(float(a[0]), float(a[1]), float(a[2]))

## Fenster: Spotlicht aus dem Fenster schräg vor das Haus (Fenster schauen nach Süden, wie die Insel q.z + 0,5); Spot statt
## Punktlicht, weil der Renderer mobile je Netz nur 8 Punktlichter rechnet (Laternen, Fackeln, Feuer), Spots zählen getrennt
func fensterlicht(q: Vector3) -> void:
	var f: Dictionary = nachtlicht()["fenster"]
	var s := SpotLight3D.new()
	var von := Vector3(q.x, maxf(q.y, float(f["hoehe"])), q.z + float(f["vor"]))
	var n := deg_to_rad(float(f["neigung"]))
	add_child(s)
	s.look_at_from_position(von, von + Vector3(0, -sin(n), cos(n)), Vector3.UP)
	s.spot_range = float(f["reich"])
	s.spot_angle = float(f["winkel"])
	s.spot_attenuation = float(f["abfall"])
	s.spot_angle_attenuation = float(f["winkel_abfall"])
	s.light_color = farbe(f["farbe"])
	s.light_cull_mask = 0xFFFFF & ~BODEN_SCHICHT   # den Boden malt die Insel
	s.shadow_enabled = false
	s.light_energy = 0.0
	s.set_meta("kraft_nacht", float(f["kraft"]))
	fenster_lichter.append(s)

# 348.13b: Ort eines Lichts ohne eigenes OmniLight3D (Fenster) fuer die Tusche (Kamera.tusche_lampen)
func tuschelicht(p: Vector3, reich: float, kraft: float) -> void:
	var o := Node3D.new()
	o.position = p
	o.set_meta("reich", reich)
	o.set_meta("kraft", kraft)
	o.add_to_group("tuschelicht")
	add_child(o)

# ---------------------------------------------------------------- Leben (WorldScreen.kt): Gras, Korn, Falter, Rauch, Gluehwuermchen
static func kreuz() -> ArrayMesh:
	# zwei gekreuzte Flaechen, 1 m breit und hoch, Fuss bei y = 0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a in [0.0, PI * 0.5]:
		var r := Vector3(cos(a), 0, sin(a)) * 0.5
		var q := [-r, r, r + Vector3.UP, -r + Vector3.UP]
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.UP); st.set_uv(uv[k]); st.add_vertex(q[k])
	return st.commit()

func baue_leben() -> void:
	var ts := Karte.TS
	var mimg := Gebiet.maske_bild(karte.id)
	if mimg == null: return   # 574: Grundrisse (Schenke, Laden, Aeltester, Tempel) haben keine Bodenmaske und kein Gras
	var rng := RandomNumberGenerator.new(); rng.seed = 348
	var xf: Array[Transform3D] = []; var cu: Array[Color] = []
	var kxf: Array[Transform3D] = []; var kcu: Array[Color] = []
	var art := PackedByteArray()   # 804: je Halm 0 Wiese, 1 hohes Gras, 2 Blumenwiese (GrasBausatz)
	var wald := String(karte.daten.get("art", "")) == "FOREST"
	for r in karte.hoehe:
		for c in karte.breite:
			var t := karte.zeichen(Vector2i(c, r))
			var n := 0
			var korn := t == "c"
			var hoch := t == "," and wald   # 490 hohes Gras (Tile.TALL_GRASS) im Wald: dichter und hoeher, dort lauern Ratten und Woelfe
			if t == "." or t == "f": n = 9
			elif hoch: n = 22
			elif t == "T": n = 5
			elif korn: n = 36
			for k in n:
				var x := (c + rng.randf()) * ts; var z := (r + rng.randf()) * ts
				if korn:   # Runde 11 (Urteil Chef 12:11: Gestruepwiese): gleichmaessig verteilt (6 x 6 je Kachel, verrueckt), aufrecht, fast gleich hoch
					x = (c + (k % 6 + rng.randf_range(0.15, 0.85)) / 6.0) * ts; z = (r + (k / 6 + rng.randf_range(0.15, 0.85)) / 6.0) * ts
				var px := mimg.get_pixel(clampi(int(x / ts * 16), 0, mimg.get_width() - 1), clampi(int(z / ts * 16), 0, mimg.get_height() - 1))
				if korn:
					if px.r < 0.5: continue   # Runde 6: Feldrand folgt der krummen Ackererde (dorf.py), nicht der Kachel
				elif px.r > 0.3 or px.g > 0.25 or px.a > 0.4: continue   # nicht auf Weg, Pflaster, Ufer und Wasser
				if korn:
					var h := rng.randf_range(0.95, 1.08) * (0.85 if px.r < 0.62 else 1.0)   # am Feldrand niedriger (alt: 0,85)
					var bk := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(0.62, h, 0.62))
					kxf.append(Transform3D(bk, Vector3(x, 0.0, z)))
					var gk := rng.randf_range(0.92, 1.08)
					kcu.append(Color(gk, gk, gk, 1))
					continue
				var s := rng.randf_range(0.16, 0.34) if not hoch else rng.randf_range(0.3, 0.5)
				var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * (rng.randf_range(0.75, 1.2) if not hoch else rng.randf_range(1.3, 1.8)), s))
				xf.append(Transform3D(b, Vector3(x, 0.0, z)))
				art.append(1 if hoch else (2 if t == "f" else 0))
				var g := rng.randf_range(0.85, 1.2) * (0.8 if hoch else 1.0)
				cu.append(Color(0.95 * g, 1.0 * g, 0.85 * g, 1))
	halme = halm_netz(xf, cu, "halme", 0.0)
	halm_mmi = letztes_netz
	korn_mat = halm_netz(kxf, kcu, "korn", 1.0)
	for t in xf: kit_stellen.append(t.origin)
	kit_art = art
	gras_neu()
	# Schmetterlinge an Blumen und Heu (weiss, gelb, orange, blau)
	var cols := [Color(0.97, 0.96, 0.92), Color(0.97, 0.88, 0.38), Color(0.94, 0.63, 0.25), Color(0.5, 0.72, 0.97)]
	var k := 0
	rng.seed = 349   # eigene Folge: Falter springen nicht, wenn sich das Gras aendert (Runde 6: weisser Falter im Gras)
	for l in info["lichter"]:
		if l["art"] != "blumen" and l["art"] != "heu": continue
		var n := Node3D.new()
		var wm := StandardMaterial3D.new()
		wm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		wm.cull_mode = BaseMaterial3D.CULL_DISABLED
		wm.albedo_color = cols[k % cols.size()]
		var wings: Array = []
		for sgn in [-1, 1]:
			var piv := Node3D.new()
			n.add_child(piv)
			var w := MeshInstance3D.new()
			var qm := QuadMesh.new(); qm.size = Vector2(0.055, 0.045)
			w.mesh = qm; w.material_override = wm
			w.rotation_degrees = Vector3(-90, 0, 0)
			w.position = Vector3(0.03 * sgn, 0, 0)
			piv.add_child(w)
			wings.append([piv, sgn])
		add_child(n)
		falter.append({"n": n, "w": wings, "c": gpos(l["pos"]), "ph": rng.randf() * TAU, "sp": rng.randf_range(0.6, 1.0), "r": rng.randf_range(0.6, 1.4)})
		k += 1
	for l in info["lichter"]:
		var at := gpos(l["pos"])
		if l["art"] == "rauch": rauch.append(baue_rauch(at))
		# 492 (Abgleich, alt WorldScreen 2192-2202, 2315-2380): Staub im Lichtstrahl, Sporen ueber den Leuchtpilzen, immer
		elif l["art"] == "staub": baue_schweben(at, Color(1.0, 0.97, 0.88), Vector3(0.3, 2.2, 0.3), 10, 0.025, 0.25)
		elif l["art"] == "sporen": baue_schweben(at, Color(0.38, 0.95, 0.88), Vector3(0.45, 0.35, 0.45), 6, 0.03, 0.5)
	if wald:   # 509 (Ulrich, neu auf main): Frösche und Libellen an den Teichen wie alt (PondLife.kt), Plätze aus dem Ufer der Maske
		teich = Teichleben.baue(karte, mimg, held)
		add_child(teich)
	if info.get("hoehle", false):   # 4.3: Funken, Staub, Nebel aus den Paketen (hoehleneffekte.gd)
		if _fels_daten.is_empty(): _fels_daten = JSON.parse_string(FileAccess.get_file_as_string("res://daten/hoehle_fels.json"))
		HoehlenEffekte.baue(self, info, _fels_daten)
	gluehwuermchen = Gluehwuermchen.new(karte)   # 514: statt Teilchen nur an den Blumenbeeten („blumen“)
	add_child(gluehwuermchen)
	BodenLeben.an(self)   # Wilhelm 11.12.: Boden und Kleintiere (bodenleben.gd, Chef 11.12., 11:02)

func baue_schweben(at: Vector3, farbe: Color, feld: Vector3, n: int, gross: float, hell: float) -> CPUParticles3D:
	var ff := CPUParticles3D.new()
	ff.amount = n; ff.lifetime = 5.0; ff.preprocess = 5.0
	ff.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; ff.emission_box_extents = feld
	ff.gravity = Vector3(0, -0.01, 0); ff.direction = Vector3(1, 0.2, 0.3); ff.spread = 180.0
	ff.initial_velocity_min = 0.01; ff.initial_velocity_max = 0.05
	var gr := Gradient.new(); var aus := farbe; aus.a = 0.0; var an := farbe; an.a = hell
	gr.set_color(0, aus); gr.add_point(0.5, an); gr.set_color(gr.get_point_count() - 1, aus)
	ff.color_ramp = gr
	var qm := QuadMesh.new(); qm.size = Vector2(gross, gross)
	qm.material = punkt_mat(true)
	ff.mesh = qm
	ff.position = at
	add_child(ff)
	return ff

func baue_rauch(at: Vector3) -> CPUParticles3D:
	var pr := CPUParticles3D.new()
	pr.amount = 24; pr.lifetime = 6.0; pr.preprocess = 6.0
	pr.direction = Vector3(0, 1, 0); pr.spread = 12.0
	pr.initial_velocity_min = 0.18; pr.initial_velocity_max = 0.3
	pr.gravity = Vector3(0.09, 0.03, 0.04)
	pr.scale_amount_min = 0.5; pr.scale_amount_max = 0.8
	var cv := Curve.new(); cv.add_point(Vector2(0, 0.35)); cv.add_point(Vector2(1, 1.6)); pr.scale_amount_curve = cv
	var gr := Gradient.new(); gr.set_color(0, Color(1, 1, 1, 0)); gr.add_point(0.3, Color(1, 1, 1, 0.4)); gr.set_color(gr.get_point_count() - 1, Color(1, 1, 1, 0))   # Fuss weich: Kaminrand bleibt sichtbar
	pr.color_ramp = gr
	var qm := QuadMesh.new(); qm.size = Vector2(0.45, 0.45)
	qm.material = punkt_mat(false)
	pr.mesh = qm
	pr.position = at + Vector3(0, 0.15, 0)
	add_child(pr)
	return pr

var letztes_netz: MultiMeshInstance3D
func halm_netz(xf: Array[Transform3D], cu: Array[Color], tex: String, korn: float) -> ShaderMaterial:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = kreuz()
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i]); mm.set_instance_custom_data(i, cu[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = korn_shader() if korn > 0.5 else load("res://shader/halm.gdshader")
	m.set_shader_parameter("tex", bild(tex))
	m.set_shader_parameter("korn", korn)
	m.set_shader_parameter("rand_karte", rand_karte())   # 1022: Halme hinter dem Rand ins Dunkel wie der Boden
	m.set_shader_parameter("inseln", insel_liste)
	m.set_shader_parameter("inseln_n", insel_liste.size())
	insel_hell(m)
	mmi.material_override = m
	mmi.layers = BODEN_SCHICHT   # Licht der Laternen wie der Boden aus den Inseln
	add_child(mmi)
	letztes_netz = mmi
	return m

# 612 (Chef 07.11., t268: „Im Weizenfeld wächst sehr viel Wackelgras durch“): Gras und Korn schrieben keine Tiefe (halm.gdshader,
# sonst Tusche an jedem Halm); das Gras der Wiese hinter dem Feld, in der Schraegsicht vom Korn verdeckt, malte sich je nach
# Reihenfolge ueber das Korn. Das Korn schreibt jetzt Tiefe (Gras dahinter faellt im Tiefentest weg, auch das Gras-Kit) und
# markiert Schablone 1 wie die Blueten: keine Tusche auf dem Korn, hinter dem Umriss ohnehin keine (tusche.gdshader hinten_ab)
static var _korn: Shader
static func korn_shader() -> Shader:
	if _korn == null:
		_korn = Shader.new()
		_korn.code = (load("res://shader/halm.gdshader") as Shader).code.replace("depth_draw_never;", "depth_draw_opaque;\nstencil_mode write, compare_always, 1;")
	return _korn

static var _punkt: ImageTexture
static func punkt_mat(leuchtet: bool) -> StandardMaterial3D:
	if _punkt == null:
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			for x in 32:
				var d := Vector2(x - 15.5, y - 15.5).length() / 16.0
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d, 0, 1) ** 1.6))
		_punkt = ImageTexture.create_from_image(img)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if leuchtet: sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sm.vertex_color_use_as_albedo = true
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.albedo_texture = _punkt
	sm.render_priority = 1   # nach der Tusche (kamera.gd, Prioritaet 0): sonst liegen Linien dahinter auf dem Rauch
	return sm

func _process(dt: float) -> void:
	zeit += dt
	if teich: teich.held = held
	if gasthaus: gasthaus.held = held
	blende_gruppen(dt)
	for m in himmel:
		if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: m.albedo_color.a = strahl_basis * (0.82 + 0.18 * sin(zeit / 1.4))
	for f in feuer:   # 490: Flackern wie MapLight FIRE (zwei Wellen und Rauschen)
		var o: OmniLight3D = f["licht"]
		o.light_energy = float(f["basis"]) * (0.85 + 0.1 * sin(zeit * 9.0) + 0.07 * sin(zeit * 23.0 + 1.3) + 0.05 * randf())
	for f in falter:
		var n: Node3D = f["n"]
		if not n.visible: continue
		var t: float = zeit * float(f["sp"]) + float(f["ph"])
		var r: float = f["r"]
		var c: Vector3 = f["c"]
		var p := c + Vector3(sin(t * 0.7) * r, 0.45 + 0.25 * sin(t * 2.3) + 0.1 * sin(t * 5.1), sin(t * 1.4) * r * 0.5)
		var v := p - n.position
		n.position = p
		if v.length() > 1e-4: n.rotation.y = atan2(v.x, v.z)
		var flap := sin(zeit * 26.0 + float(f["ph"])) * 1.1
		for w in f["w"]: (w[0] as Node3D).rotation.z = flap * float(w[1])

# ---------------------------------------------------------------- 490 Lagerfeuer und Heilkraeuter
func baue_feuer(at: Vector3) -> void:
	var d: Dictionary = nachtlicht()["lagerfeuer"]
	var o := OmniLight3D.new()   # leuchtet anders als die Laternen auch auf den Boden (BODEN_SCHICHT): im Renderer mobile ist die Insel allein zu schwach
	o.position = at + Vector3(0, 0.35, 0)
	o.omni_range = 4.5
	o.light_color = Color(1.0, 0.62, 0.3)
	o.omni_attenuation = 0.9
	o.shadow_enabled = false
	add_child(o)
	o.set_meta("reich", 3.2 * Karte.TS)
	o.set_meta("kraft", 1.0)
	o.add_to_group("tuschelicht")
	var fl := CPUParticles3D.new()   # Flammen: kurze, aufsteigende Funken in Orange bis Gelb, nach oben schmaler
	fl.amount = 26; fl.lifetime = 0.7; fl.preprocess = 1.0
	fl.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; fl.emission_box_extents = Vector3(float(d["flamme_breit"]), 0.03, float(d["flamme_breit"]))
	fl.direction = Vector3.UP; fl.spread = 14.0; fl.gravity = Vector3(0, 0.6, 0)
	fl.initial_velocity_min = float(d["flamme_tempo"][0]); fl.initial_velocity_max = float(d["flamme_tempo"][1])
	fl.scale_amount_min = 1.6; fl.scale_amount_max = 2.6
	var cv := Curve.new(); cv.add_point(Vector2(0, 1.0)); cv.add_point(Vector2(1, 0.15)); fl.scale_amount_curve = cv
	var gr := Gradient.new(); gr.set_color(0, Color(1.0, 0.85, 0.45, 0.9)); gr.add_point(0.4, Color(1.0, 0.5, 0.15, 0.8)); gr.set_color(gr.get_point_count() - 1, Color(0.6, 0.15, 0.05, 0))
	fl.color_ramp = gr
	var qm := QuadMesh.new(); qm.size = Vector2(float(d["flamme_gross"][0]), float(d["flamme_gross"][1]))
	qm.material = punkt_mat(true)
	fl.mesh = qm
	fl.position = Vector3(at.x, float(d["flamme_hoehe"]), at.z)
	add_child(fl)
	var r := baue_rauch(at + Vector3(0, 0.5, 0))
	rauch.append(r)
	feuer.append({"licht": o, "flammen": fl, "rauch": r, "basis": 1.0})

## Mainz 23.12.: wo das Kraut der Kachel t steht (etwas versetzt), auch ohne sein Netz (spiel.gd sammel_stand)
func kraut_lage(t: Vector2i) -> Vector3:
	var h := hash(t)
	return karte.kachel_pos(t) + Vector3(((h & 255) / 255.0 - 0.5) * 0.4, 0.0, (((h >> 8) & 255) / 255.0 - 0.5) * 0.4)

## die Heilkraeuter von heute (spiel.gd kraut_da): je Kachel ein Kraut, etwas versetzt und gedreht; gepflueckte verschwinden
func zeige_kraeuter(da: Array[Vector2i]) -> void:
	for t in kraeuter.keys():
		if not t in da:
			(kraeuter[t] as Node).queue_free()
			kraeuter.erase(t)
	if kraut_netz == null: return
	for t in da:
		if kraeuter.has(t): continue
		var m := kraut_netz.duplicate() as MeshInstance3D
		var h := hash(t)
		m.position = kraut_lage(t)
		m.rotation.y = ((h >> 16) & 255) / 255.0 * TAU
		add_child(m)
		kraeuter[t] = m

## K1-050: dezente kurzlebige Namensmarke beim Spaehen (Alegreya, gebrochenes Weiss, kein Bodenring, kein Leuchten)
func zeige_spaeh_marke(pos: Vector3, text: String, dauer_s: float = 3.0) -> Label3D:
	# Nebel (nebel.gd) malt schon mit RENDER_PRIORITY_MAX bei z=-0,9: wie leute.gd (ruf_zeichen) ueber sorting_offset > Kameradistanz davor ordnen
	var mache := func(farbe: Color, rand_px: int, vor: float) -> Label3D:
		var s := Label3D.new()
		s.text = text
		s.font = Stil.schrift()
		s.font_size = 56
		s.outline_size = rand_px
		s.pixel_size = 0.006
		s.modulate = farbe
		s.outline_modulate = farbe
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.no_depth_test = true
		s.shaded = false
		s.render_priority = Material.RENDER_PRIORITY_MAX
		s.outline_render_priority = Material.RENDER_PRIORITY_MAX
		s.sorting_offset = vor
		return s
	var lb: Label3D = mache.call(Color(Stil.TEXT.r, Stil.TEXT.g, Stil.TEXT.b, 1.0), 0, 1001.0)
	var rand: Label3D = mache.call(Color(0.06, 0.05, 0.04, 0.96), 14, 1000.0)
	lb.position = pos
	lb.add_child(rand)
	add_child(lb)
	spaeh_marken.append(lb)
	var halte := maxf(0.1, dauer_s * 0.65)
	var blende := maxf(0.1, dauer_s - halte)
	var tw := create_tween()
	tw.tween_interval(halte)
	tw.tween_property(lb, "modulate:a", 0.0, blende)
	tw.parallel().tween_property(rand, "modulate:a", 0.0, blende)
	tw.parallel().tween_property(rand, "outline_modulate:a", 0.0, blende)
	tw.finished.connect(func():
		spaeh_marken.erase(lb)
		if is_instance_valid(lb): lb.queue_free())
	return lb
