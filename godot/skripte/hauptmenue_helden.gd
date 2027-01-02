class_name HauptmenueHelden
extends Control
# 867 (Chef 10.11., 13:48: „die 4 Figuren, die ich da sehe, sind ja noch aus Kotlin. Gehört überarbeitet. Da müssen aktuell die
# Helden hin, die wir haben“): die vier Helden des Hauptmenues aus den Figuren des Spiels (HeldFigur.baue wie Erschaffung und Drehteller)
# statt des alten Bilds (assets/menu/hauptmenue.jpg). Aufstellung wie dort: Kaempferin, Magier, Zwerg, Klerikerin, jetzt nach BRS als
# Herkunft mit ihrer Startausruestung; in wahrer Groesse (B7) nebeneinander, die aeusseren zur Mitte gewandt, im warmen Lichtkegel auf
# Schwarz. Ein Standbild: nach wenigen Bildern zeichnet der Teller nicht mehr (wie Drehteller dreht=false). Ohne Modelle (am Rechner) leer.

const DP := AktionsKnopf.DP
# 867 (Chef 12.11., 21:55 „867 Haltungen A“; 21:40 „pro Char eine andere Haltung, in der Waffe und Schild gesehen werden“): je Held eine
# eigene ruhige Stehhaltung mit der Waffe in der Hand (haltung: Datei daten/menue-<haltung>.bin aus den Protofactor-Saetzen, godot.yml
# „Hauptmenübild (867)“; leer: „Stehen“ der UAL mit dem Wanderstab aufgestuetzt, tragen.gd stab), die aeusseren 35 Grad zur Mitte, die
# inneren 25, der Kopf zum Spieler (kopf: Anteil der Drehung, den Hals und Kopf zurueckdrehen)
const HELDEN := [
	# Sokrates 23:13 (Vorlage 3 „nicht so“): Klosterschuelerin stand fast frontal -> aussen 35 Grad, der Kopf dreht weniger zurueck;
	# Zauberlehrling hielt den Stab am ausgestreckten Arm -> Arm 22 Grad an den Koerper (arm)
	# Sokrates 13.11., 00:25 („B mit Mitte“, Vorlage 4: Schwert und Schild der Wachsoldatin von vorn nur Kanten; die inneren standen
	# frontal in einer Reihe): Wachsoldatin stuetzt beide Haende auf das Schwert, die Spitze am Boden (stuetzen, Muster 292.3), der
	# Schild lehnt mit der Flaeche zum Spieler an ihrem Bein; die inneren 25 Grad zur Mitte (12 Grad waren gegen die Blickrichtung der
	# Kamera nur 7, aussen 35 Grad sind 20: jetzt alle vier etwa 20 Grad, im Bogen), der Kopf zurueck bis etwa 5 Grad vor dem Spieler
	# Sokrates 13.11., 02:06 („867, Vorlage 5 B“): die Faeuste auf dem Knauf reicht die gekaufte Figur nicht (Arm 0,515 m, Knauf
	# 0,54 bis 0,58 m von der Schulter; am Rechner nachgestellt, auch mit dem Griff naeher am Koerper und tiefer gefasst nicht) ->
	# Ersatz wie entschieden: Schwert gesenkt in der rechten Hand (senken, HandSenken), Schild am linken Arm, Flaeche schraeg zum Spieler;
	# Sokrates 03:14 (Vorlage 6 passt): der Schild lag nah am Zauberlehrling -> 8 cm weiter nach aussen (x -1,40)
	# 1417 (Chef 16.11., 12:37/12:38: Schild „an mehreren Stellen eingekerbt … als ob der Stoff, der dahinter liegt, einen Teil des
	# Schildes überdeckt“): der Arm hing in „Stehen“ am Bein, Rock über dem linken Oberschenkel bis 6,2 cm durch den Schild
	# (tests/schild_menue_1417.gd); der Schildarm 25 Grad abgespreizt, Fläche weiter schräg zum Spieler (60 Grad): 1,9 cm frei
	# 1675 (Chef 18.11., 15:57: „sieht halt jetzt aus, als würde … das Schild irgendwie neben ihr schweben … wieder so in die Grundhaltung
	# vor den Körper … dass das Schild sichtbar ist und nichts durchscheint“): Arm wieder am Bein wie vor 1417 (Abspreizen 0), der Stoff
	# in der Schildfläche hinter den Schild (stoff_hinter_schild, StoffHinterSchild, toon.gdshader schild_schieben)
	{"herkunft": "Wachsoldat", "volk": "Mensch", "geschlecht": "w", "x": -1.40, "dreh": 35.0, "haltung": "", "kopf": 0.4, "senken": true, "stoff_hinter_schild": true},
	{"herkunft": "Zauberlehrling", "volk": "Mensch", "geschlecht": "m", "x": -0.44, "dreh": 25.0, "haltung": "zauberer", "kopf": 0.6, "arm": 22.0},
	{"herkunft": "Jägerkind", "volk": "Zwerg", "geschlecht": "m", "x": 0.44, "dreh": -25.0, "haltung": "bogen", "kopf": 0.6},
	{"herkunft": "Klosterschüler", "volk": "Elf", "geschlecht": "w", "x": 1.32, "dreh": -35.0, "haltung": "", "kopf": 0.4},
]
# Schein: Mitte (0,5/0,86) im Bild, Halbachsen waagrecht 0,5, nach oben 0,86, nach unten 0,14; warm in der Mitte, aussen schwarz
const SCHEIN := """shader_type canvas_item;
uniform vec3 farbe : source_color = vec3(0.30, 0.20, 0.10);
void fragment() {
	vec2 d = UV - vec2(0.5, 0.86);
	d.x /= 0.5;
	d.y /= (d.y < 0.0) ? 0.86 : 0.14;
	float r = length(d);
	COLOR = vec4(farbe * (1.0 - smoothstep(0.0, 1.0, r)), 1.0);
}
"""
const BILD_HOEHE := 2.3        # Meter, die das Bild hoch zeigt (Stab, Hut), Fuesse unten mit Rand
var _v: SubViewport
var _bilder := 0
var figuren: Array[Node3D] = []

## 867: gibt es die Figuren des Spiels (gekauft, im Bau)? Sonst zeigt das Hauptmenue das alte Bild
static func da() -> bool:
	return FileAccess.file_exists("res://daten/bewegungen.bin") and not (HeldFigur.lade_info().get("trachten", {}) as Dictionary).is_empty()

var feuer := false   # 292.4: die vier am Lagerfeuer (HauptmenueFeuer), lebendig statt Standbild

func _init(breite_dp := 330.0, hoehe_dp := -1.0) -> void:
	custom_minimum_size = Vector2(breite_dp, breite_dp * 0.625 if hoehe_dp <= 0.0 else hoehe_dp) * DP   # Seitenverhaeltnis des alten Bilds (600 x 375)
	feuer = hoehe_dp > 0.0 and HauptmenueFeuer.an()
	# 867 (Chef 12.11., 20:01: „mit einem vernünftigen Licht“; Vorlage 18:00: der Schein endete unten und seitlich mit harter Kante):
	# Schein als Ellipse um die Fuesse, nach allen Seiten weich ins Schwarz (kein Rand des Bilds sichtbar)
	var licht := ColorRect.new()
	var sh := Shader.new()
	sh.code = SCHEIN
	var sm := ShaderMaterial.new()
	sm.shader = sh
	licht.material = sm
	licht.color = Color(0, 0, 0)
	licht.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	licht.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(licht)
	var c := SubViewportContainer.new()
	c.stretch = true
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	var v := SubViewport.new()
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	c.add_child(v)
	_v = v
	var welt := WorldEnvironment.new()
	welt.environment = Environment.new()
	welt.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	welt.environment.ambient_light_color = Color(0.5, 0.44, 0.38)
	v.add_child(welt)
	var sonne := DirectionalLight3D.new()   # warm von vorn oben wie der Lichtkegel
	sonne.light_color = Color(1.0, 0.9, 0.76)
	sonne.rotation_degrees = Vector3(-38, -18, 0)
	v.add_child(sonne)
	# 867 (Chef 20:01; 292.3 „Gesichter erkennbar“): Lampe vorn oben, wie der Lichtkegel von oben, hellt die Gesichter auf; das dunkle
	# Gesicht des Zauberlehrlings lag in der ersten Vorlage fast ganz im Schatten
	var lampe := OmniLight3D.new()
	lampe.light_color = Color(1.0, 0.86, 0.66)
	lampe.light_energy = 1.6
	lampe.omni_range = 6.0
	lampe.omni_attenuation = 1.2
	lampe.position = Vector3(0, 2.5, 2.2)
	v.add_child(lampe)
	var kam := Camera3D.new()
	kam.fov = 26.0
	kam.position = Vector3(0, BILD_HOEHE / 2.0 - 0.08, BILD_HOEHE / 2.0 / tan(deg_to_rad(kam.fov) / 2.0))
	v.add_child(kam)
	for h in HELDEN:
		var w := wahl(h)
		var mats := []
		var m: Node3D = HeldFigur.baue(w, mats)
		if m == null: continue
		var trg := Node3D.new()
		trg.position = Vector3(float(h["x"]), 0, 0)
		trg.rotation.y = deg_to_rad(float(h["dreh"]))
		v.add_child(trg)
		trg.add_child(m)
		for mt in mats:
			(mt as ShaderMaterial).set_shader_parameter("metall", 1.0)
			(mt as ShaderMaterial).set_shader_parameter("licht_dir", Basis.from_euler(sonne.rotation).z)
		var anim := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
		var stuetzt := bool(h.get("stuetzen", false))
		var hl := haltung(m, w, String(h["haltung"]), float(h.get("arm", 0.0)), not stuetzt) if anim else ""
		if anim and hl == "":
			Gebiet.bewegungen(anim, ["Stehen"])
			hl = "Stehen" if anim.has_animation("Stehen") else ""
		if hl != "":
			anim.play(hl)
			anim.seek(anim.get_animation(hl).length * (0.15 + 0.2 * figuren.size()), true)   # nicht im Gleichtakt (C3)
		var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		if sk and anim and bool(h.get("senken", false)) and hl != "":
			var hs := HandSenken.new()
			hs.name = "HandSenken"
			sk.add_child(hs)   # vor den Tragen: die Waffe folgt der gesenkten Hand
			var hd := HandSenken.new()
			hd.name = "SchildDrehen"; hd.seite = "l"; hd.um_unterarm = true; hd.grad = float(h.get("schild_dreh", 60.0))
			sk.add_child(hd)
			waffen_in_die_hand(m, sk, anim, w.get("ausruestung", {}), hl, "r", float(h.get("schild_abspreiz", 0.0)))
			if bool(h.get("stoff_hinter_schild", false)):
				for tc in sk.get_children():
					if tc is Tragen and (tc as Tragen).gang == "schildarm" and (tc as Tragen).waffe:
						var shs := StoffHinterSchild.new(sk, (tc as Tragen).waffe, mats)
						shs.name = "StoffHinterSchild"
						m.add_child(shs)
		if sk and stuetzt:
			var st := schwert_stuetzen(m, sk, w.get("ausruestung", {}))
			st.kamera = kam.position   # die Welt des Bilds beginnt am Ursprung

		if sk and float(h.get("kopf", 0.0)) > 0.0:
			var kd := KopfDrehen.new()
			kd.grad = -float(h["dreh"]) * float(h["kopf"])
			sk.add_child(kd)
		trg.set_meta("haltung", hl)
		figuren.append(trg)
	if feuer:
		HauptmenueFeuer.richte(self, v, sm)
		add_child(HauptmenueFeuer.rand_weich())

## 867: die Haltung n aus daten/menue-<n>.bin (Protofactor-Satz auf dem Geruest der UAL, zauber385.py) auf die Figur m wie
## HeldFigur.bewegungen (nur Drehungen, Becken im Verhaeltnis der Beckenhoehe); die Waffe in die Faust wie die Paketbewegungen
## (tragen.gd _paket), der Schild an den linken Arm (schildarm); ohne Datei leer (dann „Stehen“)
static func haltung(m: Node3D, w: Dictionary, n: String, arm := 0.0, waffen := true) -> String:
	var datei := "res://daten/menue-%s.bin" % n
	if n == "" or not FileAccess.file_exists(datei): return ""
	var sc := Gebiet.lade_glb(datei)
	if sc == null: return ""
	var ap0 := Gebiet.finde(sc, "AnimationPlayer") as AnimationPlayer
	var sk0 := Gebiet.finde(sc, "Skeleton3D") as Skeleton3D
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	if ap0 == null or sk0 == null or ap == null or sk == null or ap0.get_animation_list().is_empty():
		sc.free(); return ""
	var f := sk.get_bone_rest(sk.find_bone("pelvis")).origin.length() / maxf(0.01, sk0.get_bone_rest(sk0.find_bone("pelvis")).origin.length())
	var namen := Array(ap0.get_animation_list()).filter(func(x): return String(x) != "RESET")
	var wahl_ := namen.filter(func(x): return String(x).contains("Menue_"))
	if namen.is_empty():
		sc.free(); return ""
	var an := ap0.get_animation(wahl_[0] if not wahl_.is_empty() else namen[0]).duplicate(true) as Animation
	sc.free()
	var pfad := String(m.get_path_to(sk)) if sk.is_inside_tree() else str(HeldFigur._pfad(m, sk))
	for t in range(an.get_track_count() - 1, -1, -1):
		var bn := String(an.track_get_path(t)).get_slice(":", 1)
		an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
		var ty := an.track_get_type(t)
		if ty == Animation.TYPE_SCALE_3D or (ty == Animation.TYPE_POSITION_3D and bn not in ["pelvis", "root"]) or sk.find_bone(bn) < 0:
			an.remove_track(t)
		elif ty == Animation.TYPE_POSITION_3D:
			for i in an.track_get_key_count(t): an.track_set_key_value(t, i, an.track_get_key_value(t, i) * f)
	an.loop_mode = Animation.LOOP_LINEAR
	var lib := AnimationLibrary.new()
	lib.add_animation(n, an)
	ap.add_animation_library("menue", lib)
	var name_ := "menue/" + n
	if arm > 0.0:   # vor die Waffen: die Waffe folgt der angezogenen Faust
		var an_ := ArmAnziehen.new()
		an_.grad = arm
		an_.seite = hoehere_hand(sk, ap, name_)
		sk.add_child(an_)
	if waffen: waffen_in_die_hand(m, sk, ap, w.get("ausruestung", {}), name_)
	return name_

## 867 (Sokrates 13.11., 00:25 „B mit Mitte“; Muster 292.3 „stützt beide Hände auf das Schwert“): die Waffe senkrecht vor der Figur, die
## Spitze am Boden, beide Faeuste uebereinander am Griff (SchwertStuetzen); der Schild lehnt am Bein, die Flaeche zum
## Spieler, links neben ihr. Was bewaffne() auf den Ruecken gestellt hat, weg. Im Bestand gibt es keine solche Haltung (Protokoll „Hauptmenübild (867)“:
## alle Idle-Bewegungen der Protofactor-Saetze): die Beine aus der Haltung, die Arme gestellt
static func schwert_stuetzen(m: Node3D, sk: Skeleton3D, aus: Dictionary) -> SchwertStuetzen:
	var neben = aus.get("OFF_HAND")
	var schild := HeldFigur._modell(neben) if neben is Dictionary and String(Beute.grundform(String(neben.get("base", ""))).get("art", "")) == "SHIELD" else ""
	var waffe := HeldFigur._modell(aus.get("MAIN_HAND"))
	for alt in sk.find_children("Ruecken*", "", false, false): alt.free()
	for alt in m.get_children():
		if String(alt.name).contains("Getragen"): alt.free()
	for alt in sk.get_children():
		if alt is Tragen: alt.free()
	var st := SchwertStuetzen.new()
	st.modell = m
	st.faeuste = {"r": HeldFigur.faust(sk, "r"), "l": HeldFigur.faust(sk, "l")}
	for p in [[waffe, "waffe"], [schild, "schild"]]:
		if String(p[0]) == "": continue
		var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % p[0])
		if d == null: continue
		d.name = "Getragen"
		d.top_level = true
		m.add_child(d)
		Gebiet.male(d, null, 2, [])
		if p[1] == "waffe":
			st.waffe = d; st.halt = Halt.gegenstand(String(p[0]))
		else:
			st.schild = d; st.schild_halt = Halt.gegenstand(String(p[0]))
	sk.add_child(st)
	print("MENU867 Stuetzen: Waffe %s, Schild %s" % [waffe, schild])
	return st

## 867: beide Faeuste uebereinander am Griff der senkrecht vor der Figur stehenden Waffe (Spitze am Boden), der Schild lehnt am Bein.
## Arme mit den zwei Knochen von Tragen (_arm, Ellbogen nach hinten aussen), Finger um den Griff (_faust_zu); fehl_r, fehl_l: so weit
## liegt die Faust neben ihrem Ziel (m, Arm zu kurz), spitze_hoehe: Spitze ueber dem Boden (m); fuer den Pruefschritt
class SchwertStuetzen extends Tragen:
	const VOR := 0.24          # m: Griff vor der Mitte zwischen den Schultern
	const SPITZE_VOR := 0.10   # m: die Spitze steht weiter vorn als der Griff, das Schwert lehnt zur Figur
	# m ueber dem Griff (Ursprung des Modells, Halt) zum Knauf hin: die rechte Faust um den Knauf, die linke darauf. Tiefer am Griff
	# reichen die Arme nicht (stuetzen_867 an der UAL: Schulter 1,40 m, Arm 0,55 m und Faust 0,11 m; am Griff 0,07 fehlten 13 cm)
	const FAUST_AUF := {"r": 0.12, "l": 0.20}
	const REICHWEITE := 0.97   # Anteil des gestreckten Arms; reicht er nicht, ruecken Griff und Spitze zur Schulter hin
	const NAH := 0.012         # m: so weit darf eine Faust nach dem Stellen neben ihrem Ziel liegen
	# Schild links neben der Figur (zur Mitte des Bilds): rechts aussen laege er aus dem Bild (Wachsoldatin bei x -1,32, der Rand des
	# Bilds bei etwa -1,74, der Schild 0,6 m breit); die Flaeche zum Spieler, oben zum Bein hin geneigt, lehnt an
	# stuetzen_867 --proben an der UAL: 0,34/0,10/15 Grad lag 2 cm am Oberschenkel, 0,38/0,18 im Unterschenkel; 0,42/0,10/10 Grad
	# 9 cm vom Unterschenkelknochen (Schild an der Wade), im Menue bis x -0,67 (der Zauberlehrling ab etwa -0,69)
	var schild_seite := 0.42
	var schild_vor := 0.10
	var schild_neig := 10.0
	var schild: Node3D
	var schild_halt := {}
	var faeuste := {}               # Seite -> HeldFigur.faust
	var zum_spieler := Vector3.BACK # Welt: Kamera; die Flaeche des Schilds zeigt dahin (HauptmenueHelden setzt die Lage der Kamera)
	var kamera := Vector3.INF
	var wahlen := {"r": {}, "l": {}}   # Beugerichtung der Finger je Hand (Tragen.beuge_wahl gilt fuer eine Hand)
	var fehl_r := 0.0
	var fehl_l := 0.0
	var spitze_hoehe := 0.0
	var gerueckt := 0
	var protokoll := false

	# wie Tragen._arm, aber die Hand fest gedreht: Kleinfinger -> Zeigefinger laengs d (zum Knauf), Handgelenk -> Knoechel waagrecht von
	# der Schulter weg (die Finger umfassen den Griff von vorn, das Handgelenk liegt dahinter). Mit der kleinsten Drehung von _arm lag
	# das Handgelenk an der UAL hinter dem Griff und die Faust 4 bis 7 cm neben dem Ziel (stuetzen_867)
	func _arm_stuetzen(sk: Skeleton3D, iu: int, il: int, ih: int, P: Vector3, d: Vector3, vc: Vector3, oc: Vector3, ac: Vector3) -> void:
		var A := sk.get_bone_global_pose(iu).origin
		var weg := P - A
		weg -= d * weg.dot(d)
		var kd := weg.normalized() if weg.length() > 1e-3 else vc
		var a := achse.normalized()
		var g := griff - a * griff.dot(a)
		if g.length() < 1e-4: return
		g = g.normalized()
		var hand := Basis(a, g, a.cross(g))
		var welt := Basis(d, kd, d.cross(kd))
		var Hd := welt * hand.inverse()
		var W := P - Hd * griff
		var l1 := sk.get_bone_rest(il).origin.length()
		var l2 := sk.get_bone_rest(ih).origin.length()
		var pol := (-vc * 0.6 + ac * 0.5 - oc * 0.4).normalized()
		var dv := W - A
		var dist := clampf(dv.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.995)
		var dir := dv.normalized()
		var ca := clampf((l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist), -1.0, 1.0)
		var q := pol - dir * pol.dot(dir)
		q = q.normalized() if q.length() > 1e-4 else oc.cross(dir).normalized()
		var E := A + dir * (l1 * ca) + q * (l1 * sqrt(maxf(0.0, 1.0 - ca * ca)))
		_zeige(sk, iu, il, E)
		_zeige(sk, il, ih, A + dir * dist)
		var hp := sk.get_bone_global_pose(il).basis.orthonormalized()
		sk.set_bone_pose_rotation(ih, (hp.inverse() * Hd.orthonormalized()).get_rotation_quaternion())

	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null or modell == null or faeuste.size() < 2: return
		var G := sk.global_transform
		var Gi := G.affine_inverse()
		var ms := mass()
		var fuss := modell.global_position
		var vorn_w := modell.global_basis.z; vorn_w.y = 0.0; vorn_w = vorn_w.normalized()
		var links_w := modell.global_basis.x; links_w.y = 0.0; links_w = links_w.normalized()
		var kn := {}
		var S := {}
		var reich := {}
		for s in ["r", "l"]:
			kn[s] = [sk.find_bone("upperarm_" + s), sk.find_bone("lowerarm_" + s), sk.find_bone("hand_" + s)]
			if (kn[s] as Array).min() < 0 or (faeuste[s] as Dictionary).is_empty(): return
			S[s] = G * sk.get_bone_global_pose(kn[s][0]).origin
			var l1 := (G.basis * sk.get_bone_rest(kn[s][1]).origin).length()
			var l2 := (G.basis * sk.get_bone_rest(kn[s][2]).origin).length()
			reich[s] = (l1 + l2) * REICHWEITE + 0.5 * (G.basis * (faeuste[s]["griff"] as Vector3)).length()
		# vorn nach den Schultern (die Haltung dreht die Brust gegen die Fuesse)
		var quer: Vector3 = S["l"] - S["r"]; quer.y = 0.0
		var fwd := quer.cross(Vector3.UP).normalized() if quer.length() > 0.01 else vorn_w
		if fwd.dot(vorn_w) < 0.0: fwd = -fwd
		var mitte_s: Vector3 = (S["l"] + S["r"]) * 0.5
		var basis_ := Vector3(mitte_s.x, fuss.y, mitte_s.z) + fwd * VOR * ms
		var L := float(halt.get("laenge", 0.75)) * ms
		var sv := SPITZE_VOR * ms
		var griff_w := Vector3.ZERO
		var dw := Vector3.DOWN
		gerueckt = 0
		for k in 12:
			griff_w = basis_ + Vector3.UP * sqrt(maxf(0.0, L * L - sv * sv))
			dw = (basis_ + fwd * sv - griff_w).normalized()   # zur Spitze, nach unten
			var weit := ""
			for s in ["r", "l"]:
				if (S[s] as Vector3).distance_to(griff_w - dw * float(FAUST_AUF[s]) * ms) > float(reich[s]): weit = s
			if weit == "": break
			var sh: Vector3 = S[weit]
			basis_ = basis_.lerp(Vector3(sh.x, fuss.y, sh.z), 0.1)
			gerueckt += 1
		var vc := (Gi.basis * fwd).normalized()
		var oc := (Gi.basis * Vector3.UP).normalized()
		var lc := (Gi.basis * quer.normalized()).normalized()
		# stellen, messen; liegt eine Faust mehr als NAH neben dem Ziel (Arm zu kurz), ruecken Griff und Spitze zu ihrer Schulter
		for runde in 10:
			var dk := (Gi.basis * -dw).normalized()   # Kleinfinger -> Zeigefinger zum Knauf: die Klinge verlaesst die Faust unten
			for s in ["r", "l"]:
				var f: Dictionary = faeuste[s]
				seite = s; griff = f["griff"]; achse = f["achse"]
				beuge_wahl = wahlen[s]
				var ziel_w: Vector3 = griff_w - dw * float(FAUST_AUF[s]) * ms
				_arm_stuetzen(sk, kn[s][0], kn[s][1], kn[s][2], Gi * ziel_w, dk, vc, oc, -lc if s == "r" else lc)
				_faust_zu(sk, kn[s][2], dk)
				var ist := G * (sk.get_bone_global_pose(kn[s][2]) * griff)
				if s == "r": fehl_r = ist.distance_to(ziel_w)
				else: fehl_l = ist.distance_to(ziel_w)
			if protokoll: print("STUETZEN runde %d fehl r %.3f l %.3f, Schulter-Ziel r %.3f l %.3f, reich r %.3f l %.3f" % [runde, fehl_r, fehl_l, (S["r"] as Vector3).distance_to(griff_w - dw * float(FAUST_AUF["r"]) * ms), (S["l"] as Vector3).distance_to(griff_w - dw * float(FAUST_AUF["l"]) * ms), reich["r"], reich["l"]])
			if maxf(fehl_r, fehl_l) <= NAH * ms: break
			var sh: Vector3 = S["r" if fehl_r > fehl_l else "l"]
			var weg := Vector3(sh.x, fuss.y, sh.z) - basis_
			basis_ += weg.normalized() * minf(weg.length() * 0.5, maxf(fehl_r, fehl_l) * 2.0)
			griff_w = basis_ + Vector3.UP * sqrt(maxf(0.0, L * L - sv * sv))
			dw = (basis_ + fwd * sv - griff_w).normalized()
			gerueckt += 1
		if waffe:
			_stelle(quer.normalized(), dw, griff_w)   # Schneide zur Seite, die Flaeche der Klinge nach vorn
			spitze_hoehe = (griff_w + dw * L).y - fuss.y
		if schild:
			var nw := deg_to_rad(schild_neig)
			var auf := (Vector3.UP * cos(nw) - links_w * sin(nw)).normalized()   # links neben der Figur: oben nach rechts, zum Bein
			var unten_ := float(schild_halt.get("unten", 0.28)) * ms
			var mitte := fuss + links_w * schild_seite * ms + vorn_w * schild_vor * ms + auf * (unten_ + 0.01 * ms)
			var zs := (kamera - mitte) if kamera != Vector3.INF else zum_spieler
			zs.y = 0.0
			var fl := zs - auf * zs.dot(auf)
			fl = fl.normalized() if fl.length() > 1e-3 else vorn_w
			var ziel := Transform3D(Basis(auf.cross(fl), auf, fl).scaled(Vector3.ONE * ms), mitte)
			schild.global_transform = ziel * (Halt.griff_rahmen(schild_halt).affine_inverse() if not schild_halt.is_empty() else Transform3D.IDENTITY)

## 1675: der Stoff (alle Netze der Figur, mats aus HeldFigur.baue), der in der Flaeche des gehaltenen Schilds liegt, im Ecken-Shader
## hinter dessen Rueckseite (toon.gdshader schild_schieben). Feld im Raum des Schilds je ZELLE: Rueckseite (kleinstes z), Vorderseite,
## belegt, aus der ganzen Flaeche jedes Dreiecks (nicht nur den Ecken); je Zelle nach dem Umkreis (UMKREIS), damit Dreiecke des Rocks nicht durch den gebogenen Rand reichen. Die Lage des Schilds nach jedem
## Stellen des Skeletts (skeleton_updated, nach Tragen), sonst hinkte sie ein Bild nach
class StoffHinterSchild extends Node:
	const ZELLE := 0.02
	const RAND := 0.012
	const UMKREIS := 2
	const VORN := 0.05       # m: auch Stoff so weit vor der Vorderseite (1675-Ü4: 0,3 aus bab336c9a ohne messbare Wirkung, zurueck)
	var schild: Node3D
	var mats: Array = []
	var feld := {}            # Vector2i -> Vector2(Rueckseite, Vorderseite)
	var ursprung := Vector2i.ZERO
	var _sk: Skeleton3D
	func _init(sk: Skeleton3D, s: Node3D, ms: Array) -> void:
		_sk = sk
		schild = s
		mats = ms
	func _ready() -> void:   # erst im Baum: das Hauptmenue baut die Figuren, bevor es selbst im Baum haengt
		var s := schild
		var inv := s.global_transform.affine_inverse()
		var roh := {}
		for mi in s.find_children("*", "MeshInstance3D", true, false) + ([s] if s is MeshInstance3D else []):
			var t := inv * (mi as MeshInstance3D).global_transform
			var me := (mi as MeshInstance3D).mesh
			# 1675-Ü4 (Pruefer 23.11., 12:11; schild_menue_1417 _sicht): nicht nur die Ecken, die ganze Flaeche jedes Dreiecks, je
			# halbe Zelle ein Punkt; aus den Ecken allein blieben Zellen grosser Flaechen leer, der Stoff dort unverschoben (graue Spitze)
			for i in me.get_surface_count():
				var ar := me.surface_get_arrays(i)
				var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
				var idx = ar[Mesh.ARRAY_INDEX]
				var n: int = (idx.size() if idx != null else vs.size()) / 3
				for d in n:
					var a: Vector3 = t * vs[idx[d * 3] if idx != null else d * 3]
					var b: Vector3 = t * vs[idx[d * 3 + 1] if idx != null else d * 3 + 1]
					var c: Vector3 = t * vs[idx[d * 3 + 2] if idx != null else d * 3 + 2]
					var st := maxi(1, ceili(maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) / (ZELLE * 0.5)))
					for u in st + 1:
						for w in st + 1 - u:
							var q: Vector3 = a + (b - a) * (float(u) / st) + (c - a) * (float(w) / st)
							var k := Vector2i(floori(q.x / ZELLE), floori(q.y / ZELLE))
							var e: Vector2 = roh.get(k, Vector2(INF, -INF))
							roh[k] = Vector2(minf(e.x, q.z), maxf(e.y, q.z))
		# je Zelle die tiefste Rueckseite und hoechste Vorderseite im Umkreis von UMKREIS Zellen (auch daneben): der Rand des Schilds
		# biegt sich zum Koerper, Dreiecke des Rocks (4 bis 5 cm) ueberspannen ihn sonst
		feld = {}
		for k in roh:
			for dx in range(-UMKREIS, UMKREIS + 1):
				for dy in range(-UMKREIS, UMKREIS + 1):
					var e: Vector2 = feld.get(k + Vector2i(dx, dy), Vector2(INF, -INF))
					feld[k + Vector2i(dx, dy)] = Vector2(minf(e.x, roh[k].x), maxf(e.y, roh[k].y))
		if feld.is_empty(): return
		var lo := Vector2i(1 << 30, 1 << 30); var hi := -lo
		for k in feld:
			lo = Vector2i(mini(lo.x, k.x), mini(lo.y, k.y)); hi = Vector2i(maxi(hi.x, k.x), maxi(hi.y, k.y))
		ursprung = lo
		var img := Image.create(hi.x - lo.x + 1, hi.y - lo.y + 1, false, Image.FORMAT_RGBAF)
		img.fill(Color(0, 0, 0, 0))
		for k in feld: img.set_pixel(k.x - lo.x, k.y - lo.y, Color(feld[k].x, feld[k].y, 1.0, 1.0))
		var tex := ImageTexture.create_from_image(img)
		for mt in mats:
			(mt as ShaderMaterial).set_shader_parameter("schild_an", 1.0)
			(mt as ShaderMaterial).set_shader_parameter("schild_feld", tex)
			(mt as ShaderMaterial).set_shader_parameter("schild_raster", Vector3(lo.x * ZELLE, lo.y * ZELLE, ZELLE))
			(mt as ShaderMaterial).set_shader_parameter("schild_rand", RAND)
			(mt as ShaderMaterial).set_shader_parameter("schild_vorn", VORN)
		_sk.skeleton_updated.connect(_lage)
		_lage()
	func _lage() -> void:
		var t := Projection(schild.global_transform.affine_inverse())
		for mt in mats: (mt as ShaderMaterial).set_shader_parameter("schild_welt", t)
	## wie toon.gdshader schild_schieben: p (Welt) -> gezeichnete Lage (Welt); fuer die Messung (tests/schild_menue_1417.gd)
	func schiebe(p: Vector3) -> Vector3:
		var g := schild.global_transform
		var q := g.affine_inverse() * p
		var k := Vector2i(floori(q.x / ZELLE), floori(q.y / ZELLE))
		if not feld.has(k): return p
		var f: Vector2 = feld[k]
		if q.z <= f.x - RAND or q.z > f.y + VORN: return p
		q.z = f.x - RAND
		return g * q

## 867: Waffe und Schild wie in der Haltung gehalten: was bewaffne() auf den Ruecken oder als Wanderstab gestellt hat, weg; die Waffe in
## die Hand, die in der Haltung hoeher steht (Stab des Zauberers), der Bogen links, der Schild an den linken Arm
static func waffen_in_die_hand(m: Node3D, sk: Skeleton3D, ap: AnimationPlayer, aus: Dictionary, bew: String, seite_fest := "", schild_abspreiz := 0.0) -> void:
	var neben = aus.get("OFF_HAND")
	var schild := HeldFigur._modell(neben) if neben is Dictionary and String(Beute.grundform(String(neben.get("base", ""))).get("art", "")) == "SHIELD" else ""
	var waffe := HeldFigur._modell(aus.get("MAIN_HAND"))
	for alt in sk.find_children("Ruecken*", "", false, false): alt.free()
	for alt in m.get_children():
		if String(alt.name).contains("Getragen"): alt.free()
	for alt in sk.get_children():
		if alt is Tragen: alt.free()
	var bogen := waffe in Tragen.GANG_BOGEN
	var armbrust := Tragen.art_von(waffe) == "armbrust"   # K1-045: beide Hände an der Waffe wie in der Welt (tragen.gd _armbrust)
	var seite := "r" if armbrust else "l" if bogen else (seite_fest if seite_fest != "" else hoehere_hand(sk, ap, bew))
	var paare := []
	if waffe != "": paare.append([waffe, "" if armbrust else "bogen" if bogen else "einhand", seite])
	if schild != "": paare.append([schild, "schildarm", "l"])
	for p in paare:
		var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % p[0])
		if d == null: continue
		d.name = "Getragen"
		d.top_level = true
		m.add_child(d)
		Gebiet.male(d, null, 2, [])
		var t := Tragen.new("armbrust" if String(p[1]) == "" else "", d, m, HeldFigur.faust(sk, String(p[2])))
		t.halt = Halt.gegenstand(String(p[0]))
		t.gang = String(p[1]); t.seite = String(p[2]); t.anim = ap
		t.stange = String(p[0]) in Tragen.SCHILD_STANGE   # 4.4.1
		t.schild_abspreiz = schild_abspreiz; t.schwert_abspreiz = 0.0   # die Haltung fuehrt den Arm (1417: ausser dem Schildarm in „Stehen“)
		sk.add_child(t)
	print("MENU867 Haltung %s: Waffe %s in %s, Schild %s" % [bew, waffe, seite, schild])

## 867 (Sokrates 02:06): die Waffenhand nach der Bewegung um grad Grad abgesenkt (um die Schulterachse), die Klinge zeigt schraeg zum
## Boden statt nach vorn; vor Tragen im Skelett, damit die Waffe der Hand folgt
class HandSenken extends SkeletonModifier3D:
	var seite := "r"
	var grad := 65.0
	var um_unterarm := false   # links: die Schildhand um den Unterarm, die Flaeche des Schilds schraeg zum Spieler
	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null: return
		var ih := sk.find_bone("hand_" + seite)
		var il := sk.find_bone("lowerarm_" + seite)
		var ul := sk.find_bone("upperarm_l"); var ur := sk.find_bone("upperarm_r")
		if ih < 0 or il < 0 or ul < 0 or ur < 0: return
		var quer := sk.get_bone_global_pose(ul).origin - sk.get_bone_global_pose(ur).origin
		if um_unterarm: quer = sk.get_bone_global_pose(ih).origin - sk.get_bone_global_pose(il).origin   # Hand um den Unterarm gedreht
		if quer.length() < 1e-4: return
		var r := Basis(quer.normalized(), deg_to_rad(grad))
		var g := sk.get_bone_global_pose(ih).basis.orthonormalized()
		var pa := sk.get_bone_global_pose(il).basis.orthonormalized()
		sk.set_bone_pose_rotation(ih, (pa.inverse() * (r * g)).get_rotation_quaternion())

## die Hand, die in der Haltung (Mitte der Bewegung) hoeher steht: r oder l
static func hoehere_hand(sk: Skeleton3D, ap: AnimationPlayer, bew: String) -> String:
	var an := ap.get_animation(bew)
	var y := {"l": 0.0, "r": 0.0}
	for s_ in y:
		var i := sk.find_bone("hand_" + s_)
		if i < 0: continue
		# Weltlage aus den Spuren der Kette bis zur Wurzel, Bild in der Mitte
		var t := Transform3D.IDENTITY
		var b := i
		var kette := []
		while b >= 0:
			kette.push_front(b); b = sk.get_bone_parent(b)
		for k in kette:
			var r := sk.get_bone_rest(k)
			var tr := an.find_track(NodePath("%s:%s" % [String(an.track_get_path(0)).get_slice(":", 0), sk.get_bone_name(k)]), Animation.TYPE_ROTATION_3D)
			if tr >= 0: r.basis = Basis(an.rotation_track_interpolate(tr, an.length * 0.5))
			t = t * r
		y[s_] = t.origin.y
	return "r" if y["r"] >= y["l"] else "l"

## 867 (Sokrates 23:13: Stab am ausgestreckten Arm wirkt steif): Oberarm der Seite um grad zum Koerper hin, um die Vorwaertsachse
## der Figur (vor den Waffen gestellt, die Waffe folgt der Faust)
class ArmAnziehen extends SkeletonModifier3D:
	var grad := 0.0
	var seite := "l"
	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null: return
		var i := sk.find_bone("upperarm_" + seite)
		if i < 0: return
		var vorn := (sk.global_basis.inverse() * (sk.get_parent_node_3d().global_basis * Vector3.BACK)).normalized() if sk.is_inside_tree() and sk.get_parent_node_3d() else Vector3.BACK
		# linke Seite der Figur ist +X: der linke Arm kommt mit negativer Drehung um vorn (+Z) herunter, der rechte mit positiver
		var w := deg_to_rad(grad) * (-1.0 if seite == "l" else 1.0)
		var g := sk.get_bone_global_pose(i)
		var n := Basis(vorn, w) * g.basis.orthonormalized()
		var p := sk.get_bone_global_pose(sk.get_bone_parent(i))
		sk.set_bone_pose_rotation(i, (p.basis.orthonormalized().inverse() * n).get_rotation_quaternion())

## 867: Hals und Kopf um die Hochachse der Figur zum Spieler (grad, zu gleichen Teilen auf neck_01, neck_02, Head)
class KopfDrehen extends SkeletonModifier3D:
	var grad := 0.0
	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null or absf(grad) < 0.1: return
		var kette := ["neck_01", "neck_02", "Head"].map(func(n): return sk.find_bone(n)).filter(func(i): return i >= 0)
		if kette.is_empty(): return
		var oben := (sk.global_basis.inverse() * Vector3.UP).normalized() if sk.is_inside_tree() else Vector3.UP   # Hochachse der Welt im Skelettraum
		for i in kette:
			var g := sk.get_bone_global_pose(i)
			var n := Basis(oben, deg_to_rad(grad / kette.size())) * g.basis.orthonormalized()
			var p := sk.get_bone_global_pose(sk.get_bone_parent(i))
			sk.set_bone_pose_rotation(i, (p.basis.orthonormalized().inverse() * n).get_rotation_quaternion())

## die Wahl eines Helden wie in der Erschaffung (erschaffung_brs.gd wahl_jetzt): Herkunft, Volk, Aussehen, Startausruestung
static func wahl(h: Dictionary) -> Dictionary:
	var b := BrsHeld.neu(String(h["volk"]), String(h["herkunft"]))
	b.ausstatten()
	var g := String(h["geschlecht"])   # Haarfarbe der Herkunft nach dem Volk (HeldFigur.vorgabe, baue mit volk)
	var a := {"geschlecht": g}
	# Frisur, Bart, Haar- und Hautfarbe der Herkunft wie in der Erschaffung (HeldFigur.vorgabe); 867 Chef 18:23: mit derselben ersten
	# Frisur fuer alle Maenner sahen Zauberlehrling und Jaegerkind aus „wie Brüder“
	var bt := HeldFigur.baerte(g)
	if g == "m" and String(h["volk"]) == "Zwerg" and bt.size() > 1: a["bart"] = bt[1]
	return {"herkunft": String(h["herkunft"]), "volk": HeldFigur.volk_modell(String(h["volk"])), "aussehen": a, "ausruestung": b.ausruestung}

func _process(_dt: float) -> void:
	if _v and _bilder < 8 and not feuer:   # Standbild: erst zeichnen, wenn Groesse und Haltung stehen, dann aus
		_bilder += 1
		if _bilder == 8: _v.render_target_update_mode = SubViewport.UPDATE_DISABLED
