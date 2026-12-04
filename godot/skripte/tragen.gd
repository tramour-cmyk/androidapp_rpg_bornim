class_name Tragen
extends SkeletonModifier3D
# 417 (Chef 31.10., 21:12: „Wenn wir unsere Waffen einfach tragen können. Beim Rennen. Und beim Gehen.“; 21:17 „wenn der Stab schwebt
# oder die Kriegsaxt schwebt, dann ist das nicht stimmig“; 21:27 „so machen, Tom soll mit Stab, Axt und Bogen anfangen“): die Waffe
# unterwegs in der Hand statt auf dem Ruecken, Tragart je Waffenklasse (Vorschlag Sokrates, ROLLE-BERATUNG „Tragart“):
#   stab:     langer Stab als Wanderstab in der rechten Faust, im Gehen steht sein Fuss am Boden und wird je Schritt umgesetzt
#             (wie Aldric, leute.gd richte_ding), im Rennen schraeg vorn in der Faust
#   schulter: Kriegsaxt, Speer geschultert: rechte Faust vor der Brust, der Schaft liegt auf der rechten Schulter, Kopf hinten, Blatt haengt
#   bogen:    Bogen in der linken Faust neben dem Bein, oben etwas nach aussen, der Ruecken des Bogens nach vorn
# Die UAL hat keine Tragebewegung: nach jeder Bewegung stellt dieser Knoten den tragenden Arm (zwei Knochen, Ellbogen nach hinten
# aussen) an ein Ziel vor der Brust, das mit der Brust geht; vom Armschwung der Bewegung bleibt SCHWUNG je Tragart. Die Waffe
# haengt nicht am Knochen, sondern wird danach an die Faust gestellt (Griff = Ursprung, Schaft +Y, waffen.py).

const ARTEN := {"quarterstaff": "stab", "staff": "stab", "greataxe": "schulter", "spear": "schulter", "shortbow": "bogen", "longbow": "bogen"}
# je Tragart: Seite; Faust gegen das Schultergelenk in Metern (aussen, vorn, oben; Brustrahmen); Anteil des Armschwungs (vorn-hinten)
const LAGE := {
	"stab": {"seite": "r", "faust": Vector3(0.10, 0.24, -0.34), "schwung": 0.25},
	"schulter": {"seite": "r", "faust": Vector3(0.06, 0.35, -0.12), "schwung": 0.12},
	"bogen": {"seite": "l", "faust": Vector3(0.10, 0.06, -0.43), "schwung": 0.45},
}
const STAB_VOR := 0.16        # m: so weit geht die Faust im Gehen ueber den stehenden Stabfuss hinaus, dann wird er umgesetzt
const STAB_SETZ := 0.24       # s: Umsetzen
const STAB_SETZ_VOR := 0.16   # m: so weit vor der Faust setzt er auf
const STAB_AUSSEN := 0.04     # m: Fuss des Stabs aussen von der Faust
# Axt: Griff in m unter dem Ursprung von waffen.py (Kopf 0,80 darueber). Runde 2 0,40 am Stielende (in der Mitte stiess das untere Ende
# in den Oberschenkel, Messung 417: 5 cm in 26 von 40 Bildern). Runde 3 (Chef 01.11., 11:32: „die Schwerkraft sorgt dafür, dass ... der
# Axtkopf nach unten geht ... ein bisschen weiter nach vorne ziehen, damit es gemütlicher zum Tragen ist"): die Axt weiter vorn gefasst,
# der Kopf naeher hinter der Schulter und tiefer; das Blatt haengt nach unten statt nach oben (axt_haengt)
const AXT_GRIFF := 0.15

var art := ""
var gang := ""                # 417 Runde 4: Paketbewegung (gang_von); leer: Tragart von Hand wie Runde 3
var seite := "r"
var waffe: Node3D             # top_level, wird je Bild gestellt
var modell: Node3D            # Wurzel der Figur (+Z vorn, +X links, wie heldfigur.gd)
var anim: AnimationPlayer
var griff := Vector3.ZERO     # Faust im Raum des Handknochens (heldfigur.gd faust)
var halt := {}                # 653: Maße des Gegenstands (Halt.gegenstand): Griff, Schaft, Schneide aus dem Modell statt Modellregel 4
var achse := Vector3.UP       # Kleinfinger- zu Zeigefingerknoechel im Raum des Handknochens
var unten := 0.0              # Stab: Laenge unter dem Ursprung
var mittel := 0.0             # gleitendes Mittel des Armschwungs (vorn-hinten), m
var stab_fuss := Vector3.INF  # Welt
var stab_von := Vector3.ZERO
var stab_nach := Vector3.ZERO
var stab_t := 1.0
var stab_lokal := Vector3.INF   # 1304: Fuss im Raum der Figur (im Stehen dreht er mit ihr)
var zuletzt := ""             # Bewegung und Stelle im letzten Bild: die Uhr ist die Bewegung (Spiel, Film mit seek)
var stelle := 0.0
var faust_welt := Vector3.ZERO   # fuer die Messung
var schaft_welt := Vector3.UP
var merken := false             # Messung (tests/tragen_417.gd): Posen aller Knochen am Ende jeder Aenderung, Skelettraum;
var posen: Array[Transform3D] = []   # ausserhalb der Aenderung liefert get_bone_global_pose die Pose ohne diesen Knoten
var faust_weite := 0.0          # m: Knoechel bis Mittelglieder quer zum Schaft (geschlossene Faust: etwa Schaftdicke plus Finger)
var fehl := 0.0                  # m: so weit liegt die Faust nach dem Stellen neben dem Ziel (Arm zu kurz)
var axt_griff := AXT_GRIFF        # Probe 417 Runde 3 (tragprobe.gd): Fassungen nebeneinander
var axt_haengt := true            # Blatt nach unten (Runde 3); false: Schneide oben wie Runde 2
var zwei_winkel := 0.0            # Messung: Grad zwischen Schaft durch beide Faeuste und der Achse der rechten Hand

static func art_von(base: String) -> String: return String(ARTEN.get(Staffel.art(base), ""))   # 458.3: Staffelform -> Art

# 417 Runde 4 (Chef 01.11., 12:21, Axt Runde 3 „schwebt“; 348.12c): Gehen und Rennen je Waffe aus den Protofactor-Paketen
# (waffengang.py, bewegungen.bin „Gehen_<gang>“, „Rennen_<gang>“). Die Bewegung fuehrt Arm und Hand; dieser Knoten stellt nur die Waffe
# in die Faust (Schaft laengs Kleinfinger-Zeigefinger der Hand, wie die Bewegung sie haelt). Stab bleibt beim Wanderstab (Runde 2 passt).
const GANG_ZWEI :=["greatsword", "greataxe", "maul", "halberd"]
const GANG_BOGEN := ["shortbow", "longbow", "light_crossbow"]
static func gang_von(base: String, schild: bool) -> String:
	base = Staffel.art(base)   # 458.3
	if base == "" or ARTEN.get(base, "") == "stab": return ""
	if base in GANG_BOGEN: return "bogen"
	if base in GANG_ZWEI or (base == "spear" and not schild): return "axt"
	return "schild" if schild else "einhand"

# 499 (Chef 03.11., 07:14, Drehteller: „da schwebt das Schild … und über dem Schild schwebt dann das Schwert“): die Waffe ist top_level
# und erbte den Massstab der Figur nicht; der Drehteller verkleinert sie (0,68: Stab 1,48-fach, 22 cm neben der Faust). Waffe und alle
# Abstaende in der Welt gehen mit dem Massstab der Figur (im Spiel 1)
func mass() -> float:
	return modell.global_basis.get_scale().y if modell and modell.is_inside_tree() else 1.0

func _init(a := "", w: Node3D = null, m: Node3D = null, f := {}) -> void:
	art = a; waffe = w; modell = m
	seite = String(LAGE.get(a, {}).get("seite", "r"))
	griff = f.get("griff", Vector3.ZERO); achse = f.get("achse", Vector3.UP)
	name = "Tragen"
	if waffe:
		for mi in waffe.find_children("*", "MeshInstance3D", true, false):
			unten = maxf(unten, -(mi as MeshInstance3D).get_aabb().position.y)

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or modell == null or (art == "" and gang == ""): return
	if gang == "schildarm":
		_schildarm(sk)
		return
	var iu := sk.find_bone("upperarm_" + seite)
	var il := sk.find_bone("lowerarm_" + seite)
	var ih := sk.find_bone("hand_" + seite)
	var ic := sk.find_bone("spine_03")
	if iu < 0 or il < 0 or ih < 0 or ic < 0: return
	var bew: String = anim.assigned_animation if anim else ""
	if gang == "kampf":
		_kampf(sk, ih)
		return
	if gang != "":
		_paket(sk, ih)
		return
	var pos: float = anim.current_animation_position if anim and bew != "" else 0.0
	var dt := 0.0
	if bew == zuletzt and anim and bew != "":
		dt = pos - stelle
		if dt < 0.0: dt += anim.get_animation(bew).length
		dt = clampf(dt, 0.0, 0.1)
	zuletzt = bew; stelle = pos
	var G := sk.global_transform
	var mi := G.affine_inverse() * modell.global_transform
	var vorn := (mi.basis * Vector3.BACK).normalized()
	var oben := (mi.basis * Vector3.UP).normalized()
	var links := (mi.basis * Vector3.RIGHT).normalized()
	# Brustrahmen: die halbe Drehung der Brust gegen die Ruhe (Neigung im Rennen, kaum das Mitdrehen im Schritt)
	var cr := sk.get_bone_global_rest(ic).basis.orthonormalized()
	var cp := sk.get_bone_global_pose(ic).basis.orthonormalized()
	var R := Basis(Quaternion.IDENTITY.slerp((cp * cr.inverse()).get_rotation_quaternion(), 0.5))
	var vc := (R * vorn).normalized()
	var oc := (R * oben).normalized()
	var ac := (R * (-links if seite == "r" else links)).normalized()
	var S := sk.get_bone_global_pose(iu).origin
	var lage: Dictionary = LAGE[art]
	var f: Vector3 = lage["faust"]
	# 1694 Teil 2: der Stab laeuft durch den Haltepunkt der Faust (vorher durch die Knoechellinie: Grundglieder 1,1 cm im Holz)
	griff = halt_punkt(sk, seite, griff_halb(sk, seite), true).origin
	# Armschwung der Bewegung: Faust vor/hinter der Schulter, ohne Mittel
	var hand_a := sk.get_bone_global_pose(ih) * griff
	var sw := (hand_a - S).dot(vorn)
	mittel = sw if dt == 0.0 else lerpf(mittel, sw, clampf(dt * 1.5, 0.0, 1.0))
	var P := S + ac * f.x + vc * f.y + oc * f.z + vorn * (sw - mittel) * float(lage["schwung"])
	# Schaft (Richtung der Waffe +Y) und Faust
	var d := oc
	var geht := bew.begins_with("Gehen")
	var rennt := bew.begins_with("Rennen")
	match art:
		"stab":
			if rennt:
				d = (oc + vc * 0.30 - ac * 0.08).normalized()   # unten etwas nach aussen (+0,06: 0,6 cm am Oberschenkel, +0,14: 5 cm im Becken); Pruefer 417: bei 0,45 „wie eine Lanze, eher Angriff als Tragen“
				stab_fuss = Vector3.INF
			else:
				d = _stab(G, P, vorn, ac, geht, dt)
		"schulter":
			var T := S + oc * 0.115 + ac * 0.03 - vc * 0.02   # oben auf der Schulter (0,10: Stiel 1,2 cm in der Schulter, Messung 417)
			d = (T - P).normalized()
		"bogen":
			# der Unterarm haengt senkrecht ueber der Faust: ein senkrechter Bogen liefe mit dem oberen Wurfarm durch ihn (Messung 417:
			# 4,8 cm im Unterarm); wie man ihn traegt: vorn oben, hinten unten, quer zum Unterarm
			d = (oc * 0.6 + vc * 0.8 + ac * 0.08).normalized()
			if rennt: d = (oc * 0.35 + vc * 0.94 + ac * 0.08).normalized()   # Messung 417: im Rennen schwingt der Unterarm vor, 5 cm im Bogen
	_arm(sk, iu, il, ih, P, d, vc, oc, ac)
	var mitte := _faust_zu(sk, ih, d)
	# Waffe an die Faust
	var hg := sk.get_bone_global_pose(ih)
	var pf := hg * griff
	faust_welt = G * pf
	fehl = pf.distance_to(P)
	if merken:
		posen.resize(sk.get_bone_count())
		for i in sk.get_bone_count(): posen[i] = sk.get_bone_global_pose(i)
	var dw := (G.basis * d).normalized()
	schaft_welt = dw
	if waffe == null: return
	var x: Vector3
	match art:
		"bogen": x = G.basis * -vc              # Ruecken des Bogens nach hinten, die Sehne vorn (hinten schnitt sie den Unterarm, Messung 417)
		"schulter": x = G.basis * (-oc if axt_haengt else oc)   # Blatt laengs des Koerpers: von der Seite als Blatt zu sehen (Pruefer 417:
		                                          # nach aussen sah man von der Seite nur die Kante, „wie ein Speer“); Runde 3 haengt es nach unten
		_: x = G.basis * ac                      # Schneide, Blatt nach aussen
	x = (x - dw * x.dot(dw)).normalized()
	var ms := mass()
	var o := G * mitte   # Mitte der geschlossenen Faust (Pruefer 417: an den Knoecheln lag die Hand nur auf)
	if art == "stab":
		if stab_fuss != Vector3.INF: o = stab_fuss + dw * unten * ms   # der Schaft laeuft durch die Faust, der Fuss steht
		else: o = G * mitte + dw * 0.18 * ms                           # im Rennen unter der Mitte gefasst
	elif art == "schulter": o = G * mitte + dw * axt_griff * ms
	_stelle(x, dw, o)

# 653 (Chef 10.11., 14:22 „653 passt“): die Waffe an ihren Platz, Lage = Ziel · Griffrahmen⁻¹ (Halt.lage): Ziel y = Schaft [dw],
# z = wohin Modell +X zeigt (Schneide, beim Bogen der Ruecken) [z], Ursprung am Griff [o] (Welt). Ohne Maße wie Modellregel 4
# (Griff = Ursprung, Schaft +Y)
func _stelle(z: Vector3, dw: Vector3, o: Vector3) -> void:
	var ms := mass()
	if halt.is_empty():
		waffe.global_basis = Basis(z, dw, z.cross(dw)).scaled(Vector3.ONE * ms)
		waffe.global_position = o
		return
	# z ist hier die Richtung von Modell +X (Schneide, beim Bogen der Ruecken, waffen.py); Halt nennt beim Bogen die Seite der Sehne
	# „vorn“: Griff und Schaft aus Halt, die Drehung um den Schaft wie Modellregel 4
	var m := halt.duplicate()
	m["vorn"] = Vector3.RIGHT
	# 1694 Teil 2: die Mitte des Griffs (nicht die Achse des Modells) in die Faust
	o -= (dw.cross(z) * mitte_ab.x + z * mitte_ab.y) * ms
	var ziel := Transform3D(Basis(dw.cross(z), dw, z).scaled(Vector3.ONE * ms), o)
	waffe.global_transform = ziel * Halt.griff_rahmen(m).affine_inverse()

# 417 Runde 5 (Pruefer 13:3x: Schwert durch Schild, Schild vor Brust und Gesicht, Bogen im Becken): die Waffe so in der Hand, wie die
# Hersteller der Pakete sie in ihren Unity-Prefabs an die Hand haengen (Messung 3f, griff417b.py, Lauf 41310719427), umgerechnet in den
# Rahmen der Hand: x Handgelenk -> Mittelfinger, y quer ueber die Knoechel (Kleinfinger -> Zeigefinger), z = x kreuz y; Laengen in
# Handlaengen (Handgelenk bis Mittelfinger). Den Rahmen gleicht zauber385.py zwischen Paket und Kaufkoerper ab, darum gilt die Lage hier.
# Befund: Zweihaender, Keule und Schwert liegen alle drei gleich, Achse (0,26, 0,96, 0,02), also laengs der Knoechel, etwas zu den Fingern
# geneigt; der Schaft laeuft 0,33 Handlaengen innen (Handflaeche) durch die Faust. Bogen links ebenso laengs der Knoechel; der Schild
# links liegt mit der Flaeche am Handruecken (Normale -z), Mitte am Handgelenk.
const GRIFF_ACHSE := Vector3(0.26, 0.96, 0.02)          # Waffe rechts, zur Spitze (Modell +Y)
const GRIFF_PUNKT := Vector3(0.99, -0.09, -0.33)        # Griff (Modell-Ursprung) rechts
const BOGEN_ACHSE := Vector3(-0.44, -0.90, 0.05)        # Bogen links, Wurfarme (Modell +Y)
const BOGEN_PUNKT := Vector3(0.99, -0.09, 0.33)         # links ist der Rahmen gespiegelt: innen ist +z
# 431 (stab_menue_1516: Jägerkind als Zwerg, Hand 0,147 m statt 0,113 m beim Menschen, Bogen 3,6 cm neben der Faustmitte): der Bogen
# liegt in der großen Hand so tief in der Handfläche wie beim Menschen (HAND_MENSCH), nicht tiefer; Menschen und kleinere Hände wie bisher
const HAND_MENSCH := 0.113
static var bogen_alt := false   # Vergleichsbild alt (tests/bogen_bild_431.gd): Lage vor 431
static func bogen_punkt(handlaenge: float) -> Vector3:
	var p := BOGEN_PUNKT
	if handlaenge > HAND_MENSCH and not bogen_alt: p.z *= HAND_MENSCH / handlaenge
	return p
const SCHILD_NORMALE := Vector3(0.22, -0.07, -0.97)     # Schild links, Vorderseite (Modell +Z)
const SCHILD_PUNKT := Vector3(-0.18, -0.06, -0.35)      # Fessel (Modell-Ursprung) am Handgelenk, am Handruecken
# 417 Runde 6 (Lauf 41322461393): Zweihaender im Rennen mit dem Stielende 4,9 cm in der linken Wade, die linke Faust 6,5 cm neben dem
# Schaft: die Bewegung fuehrt den Schaft mit beiden Haenden, die Achse der rechten Hand allein trifft die linke nicht. Der Schaft laeuft
# darum durch beide Faeuste (links wie der Bogen: innen +z), hoechstens ZWEI_HOECHST Grad von der Achse der rechten Hand.
const ZWEI_LINKS := Vector3(0.99, -0.09, 0.33)
const ZWEI_HOECHST := 30.0
# Lauf 41324326151: ganz durch beide Faeuste (Anteil 1) steht der Stiel steiler, das Ende in 11 von 15 Bildern zwischen den Beinen
# (vorher 3). Anteil der Drehung zur linken Faust und Verschieben der Axt laengs des Schafts zur Spitze (m: die Faeuste fassen naeher am
# Stielende), Fassungen in tests/tragen_pakete_417.gd. Lauf 41326853378: nur Anteil 1 mit 0,25 m ist frei (Rennen 0 von 15, Oberschenkel
# 0,1 cm) und haelt die linke Faust am Schaft (0,6 cm); Anteil 0,5 liess sie 5,4 cm daneben, 0,15 m stiess 4,9 cm in den Oberschenkel.
# Lauf 41328184986: 0,30 m mit mehr Luft (Rennen 3,0 cm, Gehen 8,5 cm), darum 0,30
var zwei_anteil := 1.0
var zwei_schieben := 0.30
# Schwert mit Schild: im Rennen fuehrt die Bewegung die rechte Faust 5 cm durch den rechten Oberschenkel; der Oberarm geht dafuer
# immer (auch im Gehen, damit beim Wechsel nichts springt) schwert_abspreiz Grad nach aussen. Lauf 41356789633 (Becken nach Beinlaenge):
# 9 Grad liess den Knauf im Rennen in 1 von 15 Bildern 4,9 cm in den rechten Oberschenkel; Lauf 41359533716: 12 Grad frei 6,0 cm,
# 15 Grad 7,0, 18 Grad 8,0 (Gehen ueberall frei, Schluesselbein 2,0-4,0). 15 fuer Luft bei kraeftiger Statur
var schwert_abspreiz := 15.0
# 417 Runde 5 (Lauf 41350556171): das entspannte Paketgehen WalkNormal2S&S fuehrt den linken Arm dicht am Koerper, der untere Schildrand
# lag in 5 von 15 Bildern bis 5 cm in Ruecken (spine_03) und linkem Oberschenkel. Der Schildarm geht darum immer (kein Sprung beim
# Wechsel) schild_abspreiz Grad nach aussen; Fassungen in tests/tragen_pakete_417.gd (SCHILD_FASSUNGEN). Lauf 41355090887 (Gehen):
# 0 Grad 5 von 15 Bildern bis -5,0 cm, 5 Grad 2 Bilder -4,9, 8 Grad frei 3,9 cm, 12 Grad frei 6,3 (Oberschenkel 9,1), 16 Grad 6,3;
# Rennen bei allen frei. 12 statt 8: Luft fuer kraeftige Statur (gemessen nur normal)
var schild_abspreiz := 12.0

# Rahmen der Hand im Skelettraum: Basis aus x, y, z je mal Handlaenge, Ursprung am Handgelenk (wie zauber385.py rahmen)
static func hand_rahmen(sk: Skeleton3D, s: String) -> Transform3D:
	var ih := sk.find_bone("hand_" + s); var im := sk.find_bone("middle_01_" + s)
	var ii := sk.find_bone("index_01_" + s); var ip := sk.find_bone("pinky_01_" + s)
	if ih < 0 or im < 0 or ii < 0 or ip < 0: return Transform3D()
	var h := sk.get_bone_global_pose(ih).origin
	var d := sk.get_bone_global_pose(im).origin - h
	var x := d.normalized()
	var z := x.cross(sk.get_bone_global_pose(ii).origin - sk.get_bone_global_pose(ip).origin).normalized()
	var y := z.cross(x)
	var l := d.length()
	return Transform3D(Basis(x * l, y * l, z * l), h)

# Waffe in die Faust: Y laengs der gemessenen Achse, X (Schneide, beim Bogen der Ruecken zum Ziel) zu den Fingern hin, quer zur Achse
func _paket(sk: Skeleton3D, ih: int) -> void:
	var G := sk.global_transform
	var R := hand_rahmen(sk, seite)
	var bogen := gang == "bogen"
	if gang == "schild": _abspreizen(sk, ih, schwert_abspreiz)
	R = hand_rahmen(sk, seite)
	# 1516 (Chef 17.11., 07:32: Stab des Zauberlehrlings im Hauptmenü 10 cm neben der Hand): GRIFF_* gelten rechts; links ist der Rahmen
	# gespiegelt (wie beim Bogen innen +z), sonst lief der Schaft am Handrücken statt durch die Faust
	var spiegel := Vector3(1, 1, -1) if seite == "l" else Vector3.ONE
	var hp := halt_punkt(sk, seite, griff_halb(sk, seite))   # 1694 D: fester Haltepunkt in der Faust
	var d := (R.basis * BOGEN_ACHSE).normalized() if bogen else hp.basis.y.normalized()
	if bogen:
		# 1694 Teil 2: der Bogen bleibt, wie die Hersteller ihn halten; die Hand dreht im Handgelenk, bis ihre Faust laengs des Griffs liegt
		# (vorher lag er 26 Grad schraeg zur Faust, Finger bis 2 cm in der Luft)
		var hy := hp.basis.y.normalized()
		_richte_hand(sk, seite, hy * signf(hy.dot(d)), d)
	zwei_winkel = 0.0
	var schieb := 0.0
	if gang == "axt" and seite == "r":
		# 1694 D (Auftrag 29.11., Zweihand): der Schaft laeuft durch die Mitte beider Faeuste (keine Grenze ZWEI_HOECHST, kein Schieben
		# um zwei_schieben); jede Hand dreht im Handgelenk, bis ihre Faust laengs des Schafts liegt; die untere Faust bleibt
		# ZWEI_RAND ueber dem Stielende (Halt „unten“), die Lage zum Koerper gibt die Bewegung
		# 2182 (Messung lage_2182: in „Stehen“ haengen die Faeuste 56 cm auseinander neben den Hueften, der Schaft lief quer durch
		# das Becken, 7 cm an dessen Knochen; „Gehen_axt“ fuehrt sie 18 cm auseinander): zwei Haende nur, wo die Bewegung beide
		# Faeuste an den Schaft fuehrt (Abstand unter ZWEI_NAH, weich bis ZWEI_FERN); sonst haelt ihn die rechte Faust allein
		# laengs ihrer Achse (wie main vor 1694 D mit ZWEI_HOECHST), die linke bleibt, wie die Bewegung sie fuehrt
		var rr := griff_halb(sk, "r"); var rl := griff_halb(sk, "l")
		var h0 := halt_punkt(sk, "r", rr)
		var hl0 := halt_punkt(sk, "l", rl)
		var lang := sk.get_bone_rest(sk.find_bone("middle_01_r")).origin.length()
		var nah := smoothstep(ZWEI_FERN * lang, ZWEI_NAH * lang, hl0.origin.distance_to(h0.origin))
		zwei_haende = nah > 0.5
		faust_fest(sk, "r", "zweihand", rr, h0.origin, h0.basis.y, faust_merk)
		if zwei_haende: faust_fest(sk, "l", "zweihand", rl, hl0.origin, hl0.basis.y, faust_merk)
		d = h0.basis.y.normalized()
		for _i in (ZWEI_SCHRITTE if nah > 0.0 else 0):
			var hr := halt_punkt(sk, "r", rr); var hl := halt_punkt(sk, "l", rl)
			var v := hl.origin - hr.origin
			if v.length() < 0.08: break
			d = v.normalized() * signf(v.dot(hr.basis.y))
			if nah < 1.0: d = h0.basis.y.normalized().slerp(d, nah).normalized()
			_richte_hand(sk, "r", hr.basis.y.normalized(), d)
			if zwei_haende: _richte_hand(sk, "l", halt_punkt(sk, "l", rl).basis.y.normalized() * signf(halt_punkt(sk, "l", rl).basis.y.dot(d)), d)
		var hr2 := halt_punkt(sk, "r", rr); var hl2 := halt_punkt(sk, "l", rl)
		var unten_l := minf(0.0, (hl2.origin - hr2.origin).dot(d))   # m, Lage der unteren Faust gegen die rechte laengs des Schafts
		var stiel := float(halt.get("unten", 0.0)) * mass()
		if not halt.is_empty() and zwei_haende: schieb = maxf(0.0, ZWEI_RAND * mass() - (stiel + unten_l))
		schieb = maxf(schieb, griff_frei(sk))   # 1694 Teil 2: Zweihaender, Zeigefinger nicht auf der Parierstange
		# 2182 (Messung: Grossaxt Stufe 1, der Stiel wird ab 11 cm unter dem Griffpunkt zur Wulst von 10 cm; „Gehen_axt“ fuehrt die
		# linke Faust 18 cm unter die rechte, sie lag auf der Wulst, Finger „fern“ und 1,4 cm im Holz): die Waffe so weit nach unten,
		# dass auch die untere Faust ganz am freien Griff liegt
		if zwei_haende and frei_unten > -INF:
			var kn := 0.5 * sk.get_bone_global_pose(sk.find_bone("index_01_l")).origin.distance_to(sk.get_bone_global_pose(sk.find_bone("pinky_01_l")).origin) * _mass_sk(sk)
			var kante := unten_l - kn - FAUST_RAND_UNTEN * lang * _mass_sk(sk)   # Unterkante der linken Faust gegen die rechte
			if kante - schieb < frei_unten: schieb = maxf(minf(schieb, schub_min), kante - frei_unten)
		zwei_winkel = 0.0
	if gang != "axt" or seite != "r": _faust_zu(sk, ih, d)
	R = hand_rahmen(sk, seite)
	# 1694 Teil 2: auch der Bogen sitzt am Haltepunkt (vorher bogen_punkt: Handflaeche 1,2 bis 3,1 cm daneben), Richtung wie bisher
	var p := halt_punkt(sk, seite, griff_halb(sk, seite)).origin
	var dw := (G.basis * d).normalized()
	schaft_welt = dw
	faust_welt = G * p
	if merken:
		posen.resize(sk.get_bone_count())
		for i in sk.get_bone_count(): posen[i] = sk.get_bone_global_pose(i)
	if waffe == null: return
	if griffart_von() == FEST and not faust_daten().is_empty():
		# 4.4.1 Weg 2: die Waffe liegt in der festen Faust, wie in Blender gestellt
		var T := faust_waffe(sk, seite)
		waffe.global_transform = G * T
		faust_welt = G * T.origin; schaft_welt = (G.basis * T.basis.y).normalized()
		return
	var x := (G.basis * R.basis.x).normalized()
	x = (x - dw * x.dot(dw)).normalized()
	if gang == "einhand" or gang == "schild": schieb += griff_frei(sk)
	_stelle(x, dw, G * p + dw * schieb)

# 1694 Teil 2 (Messung: Langschwert, Krummsäbel, Kurzschwert Zeigefinger 1,0 bis 1,8 cm „in der Luft“, er lag auf der Parierstange): die
# Faust liegt ganz am freien Griff; so weit (m, Welt) wird die Waffe laengs des Schafts geschoben. Halbe Faustbreite: halber Abstand der
# Knoechel von Zeige- und Kleinfinger und FAUST_RAND
const GRIFF_ENDE := 1.3
static func _median(a: Array) -> float:
	var b := a.duplicate(); b.sort()
	return float(b[b.size() / 2]) if not b.is_empty() else 0.0
const FAUST_RAND := 0.106     # Handlaengen zur Parierstange (Zeigefinger; Mensch 1,2 cm)
const FAUST_RAND_UNTEN := 0.035   # zum Knauf (Kleinfinger; Mensch 0,4 cm)
var schub_min := 0.0
var frei_unten := -INF   # m (Welt) gegen den Griffpunkt: dort endet der freie Griff nach unten (Knauf, Wulst, Stielende); von griff_frei
func griff_frei(sk: Skeleton3D) -> float:
	if halt.is_empty() or waffe == null: return 0.0
	griff_halb(sk, seite)   # misst den Griff einmal
	# Ende des Griffs: ab 3 cm breit, oder dicker als GRIFF_ENDE mal der Griff an der Faust (Knauf, Wulst)
	var r0 := _median(_halb.get(0, [FAUST_R]))
	var dick := func(c: int) -> bool: return _breit.has(c) or (_halb.has(c) and _median(_halb[c]) > GRIFF_ENDE * r0)
	var oben := 99; var unten := -99
	for c in range(1, 99):
		if dick.call(c) or not _halb.has(c): oben = c; break
	for c in range(-1, -99, -1):
		if dick.call(c) or not _halb.has(c): unten = c; break
	frei_unten = (unten + 0.5) * 0.01 * mass()
	var ii := sk.find_bone("index_01_" + seite); var ip := sk.find_bone("pinky_01_" + seite)
	if ii < 0 or ip < 0: return 0.0
	var halb := (0.5 * sk.get_bone_global_pose(ii).origin.distance_to(sk.get_bone_global_pose(ip).origin)) * _mass_sk(sk)
	var ms := mass()
	var lang := sk.get_bone_rest(sk.find_bone("middle_01_" + seite)).origin.length() * _mass_sk(sk)
	var ho := halb + FAUST_RAND * lang; var hu := halb + FAUST_RAND_UNTEN * lang
	var o := (oben - 0.5) * 0.01 * ms; var u := (unten + 0.5) * 0.01 * ms   # Welt, Griffmitte 0
	schub_min = ho - o   # 2182: weiter nach unten geschoben laege der Zeigefinger auf Parierstange oder Kopf
	if o < ho: return ho - o            # Zeigefinger von der Parierstange; ist der Griff zu kurz, ragt der Kleinfinger ueber den Knauf
	if u > -hu: return -hu - u
	return 0.0

const ZWEI_SCHRITTE := 8   # Ausrichten beider Haende (3 liess die linke Faust bis 1 cm neben dem Schaft)
const ZWEI_RAND := 0.05   # m: untere Faust (Mitte) so weit ueber dem Stielende
const ZWEI_NAH := 3.0     # Handlaengen (Mensch 34 cm): bis dahin fassen beide Faeuste den Schaft
const ZWEI_FERN := 4.0    # ab da die rechte allein (45 cm)
var zwei_haende := false  # 2182: beide Faeuste am Schaft (Messung faust_1694: die linke zaehlt nur dann)

# 2182 (Auftrag 02.12., Systemfrage): im Kampf dieselbe Faust wie unterwegs, eine Regel an einem Ort. Die Kampfbewegung fuehrt Arm und
# Hand, die Waffe haengt am Handknochen (kampf/figur.gd _hold, Drehung bleibt, wie sie dort steht); dieser Knoten legt die Finger um
# den Griff (faust_fest, gerechnet je Griffdicke) und setzt die Waffe an den Haltepunkt der Faust (halt_punkt) statt an die
# Knoechellinie. Vorher: Finger aus den gebauten Kampfbewegungen (kampf.py faust_R), fuer jede Waffe gleich
var _kampf_b := Basis()
var _kampf_da := false
var kampf_winkel := 0.0
static func fuer_kampf(w: Node3D, m: Node3D, s: String, ap: AnimationPlayer, base := "") -> Tragen:
	var t := Tragen.new("", w, m)
	t.gang = "kampf"; t.seite = s; t.anim = ap
	t.kampf_fest = base != "" and gang_von(base, false) == "einhand"   # 4.4.1 Weg 2: feste Faust nur für Einhandwaffen
	t.halt = {"griff": Vector3.ZERO, "achse": Vector3.UP, "vorn": Vector3.RIGHT}   # Modellregel 4 (waffen.py): Griff im Ursprung, Schaft +Y
	# 2182 Fassung 2: Staffelform (kampf/figur.gd _hold, Marke „staffel“): Knauf, Wulst und Parierstange aus den Massen der Form (653)
	var schl := String(w.get_parent().get_meta("staffel", "")) if w != null and w.get_parent() != null else ""
	var hg: Dictionary = Halt.gegenstand(schl) if schl != "" else {}
	for k in hg:
		if k not in ["griff", "achse", "vorn"]: t.halt[k] = hg[k]
	return t

# nach allen anderen Schichten der Kampffigur (Schuss, Ausholen kommen spaeter dazu)
func _process(_dt: float) -> void:
	if gang == "kampf" and get_parent() != null and get_index() != get_parent().get_child_count() - 1: get_parent().move_child(self, -1)

func _kampf(sk: Skeleton3D, ih: int) -> void:
	if waffe == null or not is_instance_valid(waffe): return
	if not _kampf_da: _kampf_b = waffe.transform.basis; _kampf_da = true
	_hieb_vorn(sk, ih)
	var r := griff_halb(sk, seite)
	var hl := halt_punkt(sk, seite, r, true)   # im Raum des Handknochens
	var hg := sk.get_bone_global_pose(ih)
	var ax := _kampf_b.y.normalized()
	kampf_winkel = rad_to_deg(acos(clampf(absf(ax.dot(hl.basis.y.normalized())), 0.0, 1.0)))   # Messung: Schaft gegen die Achse der Faust
	var p := hg * hl.origin
	var d := (hg.basis * ax).normalized()
	faust_fest(sk, seite, FEST if kampf_fest else "einhand", r, p, d, faust_merk)
	if kampf_fest and not faust_daten().is_empty():
		var T := faust_waffe(sk, seite)
		waffe.transform = sk.get_bone_global_pose(ih).affine_inverse() * T   # im Raum des Handknochens wie unten (die Halterung folgt ihm)
		faust_welt = sk.global_transform * T.origin; schaft_welt = (sk.global_basis * T.basis.y).normalized()
		return
	var ms := _mass_sk(sk)
	waffe.transform = Transform3D(_kampf_b, hl.origin + ax * (griff_frei(sk) / ms) - _kampf_b * Vector3(mitte_ab.y, 0.0, -mitte_ab.x))
	faust_welt = sk.global_transform * p
	schaft_welt = (sk.global_basis * d).normalized()
# 4.4.1 Anlauf 1 (Chef 04.12.: „dass die Klinge nach unten zeigt, dann kann ich nach unten im Boden stechen“): im Hieb zeigte die
# Klinge beim Aufschlag 38° unter die Waagerechte (Messung Langschwert, Kriegshammer). Das Handgelenk hebt sie bis HIEB_KLINGE über die
# Waagerechte, höchstens HIEB_GELENK Grad; nur in Bewegungen „Hieb…“ (Kampfstehen bleibt, Silhouette DESIGN-ABNAHME)
const HIEB_KLINGE := 5.0
const HIEB_GELENK := 50.0
func _hieb_vorn(sk: Skeleton3D, ih: int) -> void:
	if anim == null or not String(anim.assigned_animation).begins_with("Hieb") or OS.get_environment("HIEB_ALT") != "": return
	var d := (sk.get_bone_global_pose(ih).basis.orthonormalized() * _kampf_b.y).normalized()   # Skelettraum
	if kampf_fest and not faust_daten().is_empty(): d = faust_waffe(sk, seite).basis.y.normalized()   # 4.4.1 Weg 2: Klinge der festen Faust
	var gb := sk.global_basis.orthonormalized()
	var dw := (gb * d).normalized()
	var waag := Vector3(dw.x, 0.0, dw.z)
	if dw.y >= sin(deg_to_rad(HIEB_KLINGE)) or waag.length() < 0.2: return
	var ziel := (waag.normalized() * cos(deg_to_rad(HIEB_KLINGE)) + Vector3.UP * sin(deg_to_rad(HIEB_KLINGE))).normalized()
	var w := dw.angle_to(ziel)
	if w > deg_to_rad(HIEB_GELENK): ziel = dw.slerp(ziel, deg_to_rad(HIEB_GELENK) / w).normalized()
	_richte_hand(sk, seite, d, (gb.inverse() * ziel).normalized())

# Hand im Handgelenk so drehen, dass die Achse von (Skelettraum) auf nach zeigt
func _richte_hand(sk: Skeleton3D, s: String, von: Vector3, nach: Vector3) -> void:
	var ih := sk.find_bone("hand_" + s)
	var hb := sk.get_bone_global_pose(ih).basis.orthonormalized()
	var nb := _richte(hb, von, nach)
	var pb := sk.get_bone_global_pose(sk.get_bone_parent(ih)).basis.orthonormalized()
	sk.set_bone_pose_rotation(ih, (pb.inverse() * nb).get_rotation_quaternion())

# Oberarm um die Vorwaertsachse der Figur nach aussen, die Faust weg vom Bein (rechts schwert_abspreiz, links schild_abspreiz)
func _abspreizen(sk: Skeleton3D, ih: int, grad: float) -> void:
	var iu := sk.find_bone("upperarm_" + seite)
	if iu < 0 or modell == null: return
	var mi := sk.global_transform.affine_inverse() * modell.global_transform
	var vorn := (mi.basis * Vector3.BACK).normalized()
	var aussen := (mi.basis * (Vector3.LEFT if seite == "r" else Vector3.RIGHT)).normalized()
	var g := sk.get_bone_global_pose(iu)
	var r := sk.get_bone_global_pose(ih).origin - g.origin
	var w := deg_to_rad(grad) * signf(vorn.cross(r).dot(aussen))
	var nb := Basis(vorn, w) * g.basis.orthonormalized()
	var p := sk.get_bone_parent(iu)
	var pb := sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(iu, (pb.inverse() * nb).get_rotation_quaternion())

# Schild links am Handruecken (Messung 3f): Vorderseite SCHILD_NORMALE, oben quer ueber die Knoechel (Rahmen y), Fessel am Handgelenk
func _schildarm(sk: Skeleton3D) -> void:
	if schild_abspreiz != 0.0 and waffe != null: _abspreizen(sk, sk.find_bone("hand_l"), schild_abspreiz)
	if merken:
		posen.resize(sk.get_bone_count())
		for i in sk.get_bone_count(): posen[i] = sk.get_bone_global_pose(i)
	if waffe == null: return
	var G := sk.global_transform
	var R := hand_rahmen(sk, "l")
	var z := (G.basis * (R.basis * SCHILD_NORMALE)).normalized()
	var y := (G.basis * R.basis.y).normalized()
	y = (y - z * y.dot(z)).normalized()
	if halt.is_empty():
		waffe.global_basis = Basis(y.cross(z), y, z).scaled(Vector3.ONE * mass())
		waffe.global_position = G * (R * SCHILD_PUNKT)
	else:   # 653: Schild mit Oberkante [y] und Vorderseite [z] aus Halt (Fessel, oben, vorn je Modell)
		var ziel := Transform3D(Basis(y.cross(z), y, z).scaled(Vector3.ONE * mass()), G * (R * SCHILD_PUNKT))
		waffe.global_transform = ziel * Halt.griff_rahmen(halt).affine_inverse()
	faust_welt = G * R.origin; schaft_welt = y

# Wanderstab: Fuss am Boden (Welt), im Gehen umgesetzt, wenn die Faust STAB_VOR darueber hinaus ist; Ergebnis Richtung im Skelettraum
func _stab(G: Transform3D, P: Vector3, vorn: Vector3, ac: Vector3, geht: bool, dt: float) -> Vector3:
	var pw := G * P
	var vw := (G.basis * vorn).normalized(); vw.y = 0; vw = vw.normalized()
	var aw := (G.basis * ac); aw.y = 0; aw = aw.normalized()
	var boden := modell.global_position.y
	var ms := mass()   # 499: Masse in Metern der Figur (Drehteller verkleinert sie)
	var ruhe := Vector3(pw.x, boden, pw.z) + (aw * STAB_AUSSEN + vw * 0.03) * ms
	# Pruefer 417 Runde 2 (im Film fehlte der Stab im Gehen): nach einem Sprung der Figur (Ortswechsel, Probe) stand der Fuss am alten
	# Ort, die Faust kam nie mehr ueber ihn hinaus; weiter als einen Meter weg setzt er neu an
	# 1304 (Chef 15.11., 17:13, Ausrüstung: „der Stab … zuckt ständig rauf runter, 10, 15 cm“): im Stehen dreht der Fuss mit der Figur
	# (Drehteller, Wenden auf der Stelle); in der Welt fest blieb er zurück, nach 5 cm setzte der Stab mit Hub neu an, im Teller ohne Ende
	if not geht and stab_t >= 1.0 and stab_lokal != Vector3.INF and stab_fuss != Vector3.INF:
		stab_fuss = modell.global_transform * stab_lokal
	if stab_fuss == Vector3.INF or Vector2(stab_fuss.x - ruhe.x, stab_fuss.z - ruhe.z).length() > 1.0 * ms:
		stab_fuss = ruhe; stab_nach = ruhe; stab_t = 1.0
	if stab_t >= 1.0:
		var neu := Vector3.INF
		if geht and (pw - stab_fuss).dot(vw) > STAB_VOR * ms: neu = ruhe + vw * STAB_SETZ_VOR * ms
		elif not geht and stab_fuss.distance_to(ruhe) > 0.05 * ms: neu = ruhe
		if neu != Vector3.INF:
			stab_von = stab_fuss; stab_nach = neu; stab_t = 0.0
	if stab_t < 1.0:
		if geht: stab_nach = ruhe + vw * STAB_SETZ_VOR * ms
		else: stab_nach = ruhe   # 1304: das Ziel dreht mit, sonst liegt der Fuss nach dem Setzen wieder daneben
		stab_t = minf(1.0, stab_t + dt / STAB_SETZ)
		stab_fuss = stab_von.lerp(stab_nach, smoothstep(0.0, 1.0, stab_t)) + Vector3.UP * 0.07 * ms * sin(PI * stab_t)
	stab_lokal = modell.global_transform.affine_inverse() * stab_fuss
	var y := pw - stab_fuss
	y.y = maxf(y.y, 0.5 * ms)
	return (G.basis.inverse() * y.normalized()).normalized()

# Zwei Knochen: Oberarm und Unterarm so, dass die Faust (griff) auf P liegt und Kleinfinger-Zeigefinger laengs d; Ellbogen nach
# hinten aussen unten. Zweimal, weil die Handlage den Handgelenkpunkt verschiebt.
func _arm(sk: Skeleton3D, iu: int, il: int, ih: int, P: Vector3, d: Vector3, vc: Vector3, oc: Vector3, ac: Vector3) -> void:
	var l1 := sk.get_bone_rest(il).origin.length()
	var l2 := sk.get_bone_rest(ih).origin.length()
	var pol := (-vc * 0.6 + ac * 0.5 - oc * 0.4).normalized()
	for _i in 2:
		var hb := sk.get_bone_global_pose(ih).basis.orthonormalized()
		var hz := _richte(hb, (hb * achse).normalized(), d)   # Hand gedreht, bis die Faust laengs des Schafts liegt
		var W := P - hz * griff
		var A := sk.get_bone_global_pose(iu).origin
		var dv := W - A
		var dist := clampf(dv.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.995)
		var dir := dv.normalized()
		var ca := clampf((l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist), -1.0, 1.0)
		var q := (pol - dir * pol.dot(dir))
		q = q.normalized() if q.length() > 1e-4 else oc.cross(dir).normalized()
		var E := A + dir * (l1 * ca) + q * (l1 * sqrt(maxf(0.0, 1.0 - ca * ca)))
		_zeige(sk, iu, il, E)
		_zeige(sk, il, ih, A + dir * dist)
		var hp := sk.get_bone_global_pose(sk.get_bone_parent(ih)).basis.orthonormalized()
		hb = sk.get_bone_global_pose(ih).basis.orthonormalized()
		hz = _richte(hb, (hb * achse).normalized(), d)
		sk.set_bone_pose_rotation(ih, (hp.inverse() * hz).get_rotation_quaternion())

# 1694 D (Chef 29.11., 17:40, Telegram 5174: „feste Faust je Griffart, Waffe an festem Haltepunkt“): die Finger nicht mehr je Bild um
# den Schaft geprobt (FAUST_BEUGE, Beugerichtung je Finger, 610), sondern eine feste Faust je Griffart: jedes Glied von der Ruhe aus um
# dieselbe Achse (Kleinfinger -> Zeigefinger der Halterung, Halt.halterung) zur Handflaeche gebeugt, Grad je Glied als Konstante; der
# Daumen ebenso zur Handflaeche, gegen die Finger. Die Waffe sitzt am festen Haltepunkt halt_punkt (Halterung, FAUST_INNEN zur Handflaeche).
# Vorbild: Kinemation Character Animation System, „Attach Hand“ (Griffpose je Waffe/Art und Zielpunkt der Hand,
# kinemation.gitbook.io/character-animation-system-docs/fps-addon/modifiers/attach-hand, gelesen 29.11.2026)
const FINGER := ["index", "middle", "ring", "pinky"]
const FAUST := {   # Grad je Glied: Finger [Grund, Mittel, End], Daumen [01, 02, 03]
	"einhand": {"finger": [55.0, 75.0, 35.0], "daumen": [-20.0, 45.0, 35.0]},
	"zweihand": {"finger": [55.0, 75.0, 35.0], "daumen": [-20.0, 45.0, 35.0]},
	"stab": {"finger": [55.0, 75.0, 35.0], "daumen": [-20.0, 45.0, 35.0]},
}
const FAUST_INNEN := 0.25   # Haltepunkt: so viele Handlaengen von der Knoechellinie zur Handflaeche (am Netz: Handflaeche am Stiel 3,8 cm)
const FAUST_ZURUECK := 0.15 # und so viele zum Handgelenk (Stiel in der Handflaeche, nicht unter den Mittelgliedern)
var griffart := "einhand"
var faust_merk := {}        # 1694 Teil 2: gerechnete Faust je Seite und Griffdicke (faust_fest)
var _halb := {}             # Abstaende der Ecken zur Mitte des Griffs (m, Modell) je Zentimeter laengs der Achse
var _mitte := {}            # Mitte des Griffs (x, z im Griffrahmen, m, Modell) je Zentimeter
var _breit := {}            # Zentimeter, in denen der Gegenstand breiter als 3 cm ist
var mitte_ab := Vector2.ZERO   # Mitte des Griffs an der Faust: um so viel wird die Waffe verschoben, damit er durch die Faust laeuft
var halb_fest := -1.0       # Messung: Halbmesser von Hand (m, Welt); < 0: aus dem Modell
var beuge_wahl := {}        # 610: bleibt leer (keine Probe mehr), fuer finger_610 und hauptmenue_helden
var wahl_wechsel := 0
func griffart_von() -> String:
	if gang == "axt": return "zweihand"
	if art == "stab": return "stab"
	if (gang == "einhand" or gang == "schild") and art == "": return FEST   # 4.4.1 Weg 2
	return "einhand"

# 1694 Teil 2: Halbmesser des Griffs (m, Welt) dort, wo die Faust der Seite [s] ihn fasst, aus den Ecken des Modells (Mittel des Abstands
# zur Achse im Zentimeter um die Stelle, nur Ecken naeher als 4 cm: Klinge, Blatt und Sehne zaehlen nicht)
func griff_halb(sk: Skeleton3D, s: String) -> float:
	if halb_fest >= 0.0: return halb_fest
	if waffe == null or halt.is_empty(): return -1.0
	if _halb.is_empty():
		# 2182: im Rahmen, in dem _stelle die Waffe stellt (vorn = +X). Bogen und Armbrust nennen die Sehne „vorn“ (-X): im Rahmen
		# von Halt stand die Mitte des Griffs gespiegelt, _stelle schob den Griff um das Doppelte aus der Faust
		var hm := halt.duplicate(); hm["vorn"] = Vector3.RIGHT
		var gi := Halt.griff_rahmen(hm).affine_inverse()
		var summe := {}
		var weit := {}   # Schnittpunkte 3 bis 10 cm neben der Achse je Zentimeter
		for mi in waffe.find_children("*", "MeshInstance3D", true, false) + ([waffe] if waffe is MeshInstance3D else []):
			var me := (mi as MeshInstance3D).mesh
			if me == null: continue
			var tr := gi * HeldFigur.im_raum(waffe, mi)
			for su in me.get_surface_count():
				# Schnitt der Dreiecke mit der Ebene je Zentimeter (wie SchaftMess: die Staffel hat Ecken oft nur an den Enden des Stiels)
				var ar := me.surface_get_arrays(su)
				var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
				var ix = ar[Mesh.ARRAY_INDEX]
				var mit_ix: bool = ix != null and ix.size() > 0
				var n: int = ix.size() if mit_ix else vs.size()
				for t in range(0, n - 2, 3):
					var e: Array[Vector3] = []
					for k in 3: e.append(tr * vs[ix[t + k] if mit_ix else t + k])
					var y0 := minf(e[0].y, minf(e[1].y, e[2].y)); var y1 := maxf(e[0].y, maxf(e[1].y, e[2].y))
					for c in range(int(ceil(y0 * 100.0)), int(floor(y1 * 100.0)) + 1):
						var y := c * 0.01
						for k in 3:
							var u := e[k]; var w := e[(k + 1) % 3]
							if (u.y - y) * (w.y - y) > 0.0 or is_equal_approx(u.y, w.y): continue
							var q := u.lerp(w, (y - u.y) / (w.y - u.y))
							if Vector2(q.x, q.z).length() > 0.03:
								_breit[c] = true   # Parierstange, Knauf, Blatt
								if Vector2(q.x, q.z).length() <= 0.10:
									if not weit.has(c): weit[c] = []
									weit[c].append(Vector2(q.x, q.z))
								continue
							if not summe.has(c): summe[c] = []
							summe[c].append(Vector2(q.x, q.z))
		# 2182 (Messung schnitt_2182: Zauberstab ab Stufe 8 am Griff 7,5 x 7,9 cm, Mitte 3,9 cm neben der Achse; als „Knauf“ blieb der
		# Griff leer, die Faust lag um die leere Achse): ist der Gegenstand rund um den Griffpunkt (±4 cm) ueberall breiter als 3 cm,
		# ist das der Schaft selbst: Mitte und Halbmesser aus dem ganzen Querschnitt (bis 10 cm), die Hand liegt offen um ihn
		var dicker_griff := true
		for c in range(-4, 5):
			if not weit.has(c): dicker_griff = false
		if dicker_griff:
			for c in weit:
				var alle: Array = weit[c] + summe.get(c, [])
				var lo2 := Vector2(INF, INF); var hi2 := -lo2
				for v in alle: lo2 = lo2.min(v); hi2 = hi2.max(v)
				if maxf(hi2.x - lo2.x, hi2.y - lo2.y) <= 0.10:
					summe[c] = alle
					_breit.erase(c)
		# je Zentimeter: Mitte des Querschnitts (Kasten der Ecken; der Griff liegt nicht immer auf der Achse des Modells) und Abstaende
		for c in summe:
			var lo := Vector2(INF, INF); var hi := -lo
			for v in summe[c]: lo = lo.min(v); hi = hi.max(v)
			var m := (lo + hi) * 0.5
			_halb[c] = summe[c].map(func(v): return (v - m).length())
			_mitte[c] = m
		if _halb.is_empty(): _halb[0] = [FAUST_R]; _mitte[0] = Vector2.ZERO
	# Stelle der Faust laengs des Griffs (Modell, cm): rechte Faust am Griff, linke (Zweihand) gegen die rechte
	var c := 0
	if s != seite or gang == "axt":
		var G := Halt.griff_rahmen(halt).affine_inverse() * waffe.global_transform.affine_inverse() * sk.global_transform
		c = int(round((G * halt_punkt(sk, s, FAUST_R).origin).y * 100.0))
	# Median der Ecken in den fuenf Zentimetern um die Stelle (die Faust ist 8 cm breit; Parierstange und Knauf heben das Mittel)
	var w := []
	var mm := Vector2.ZERO; var n := 0
	for k in _halb:
		if absi(int(k) - c) <= 2: w.append_array(_halb[k]); mm += _mitte[k]; n += 1
	if w.is_empty():
		var best := 0; var bd := 1 << 20
		for k in _halb:
			if absi(int(k) - c) < bd: bd = absi(int(k) - c); best = int(k)
		w = _halb[best]; mm = _mitte[best]; n = 1
	if s == seite: mitte_ab = mm / n
	w.sort()
	return float(w[int(w.size() * HALB_ANTEIL)]) * mass()

# Haltepunkt im Skelettraum: Ursprung Mitte der Faust, y = Achse (Kleinfinger -> Zeigefinger), x zur Handflaeche.
# 1694 Teil 2 (Messung 833e2c180: Griffe 1,7 bis 4,9 cm, die Handflaeche lag bei duennen Griffen bis 1,5 cm daneben): die Mitte liegt einen
# Griffhalbmesser [r] (m, Welt) vor der Handflaeche, nicht fest bei FAUST_R; r < 0: wie bisher
static func halt_punkt(sk: Skeleton3D, s: String, r := -1.0, lokal := false) -> Transform3D:
	var hl := Halt.halterung(sk, "faust_" + s)
	var ih := sk.find_bone("hand_" + s); var im := sk.find_bone("middle_01_" + s)
	if hl.is_empty() or ih < 0 or im < 0: return Transform3D()
	var l: Transform3D = hl["lage"]
	var y := l.basis.y.normalized()
	var innen := y.cross(l.basis.z.normalized()) * (1.0 if s == "r" else -1.0)   # zur Handflaeche (rechts wie GRIFF_PUNKT -z)
	var lang := sk.get_bone_rest(im).origin.length()
	var tief := FAUST_INNEN * lang
	if r >= 0.0:
		# Sokrates 02.12., (a): aus dem Netz des Koerpers: die Achse so nah an der Handflaeche, dass keine Ecke der Handflaeche (Raum der
		# Faust) im Griff liegt; Ecke (h, u): h Tiefe zur Handflaeche, u zum Handgelenk, die Achse liegt bei u = FAUST_ZURUECK
		var rr := r / _mass_sk(sk)
		var zz := FAUST_ZURUECK * lang
		var fl: Array = haut_netz(sk, s).get("flaeche", [])
		if not fl.is_empty():
			tief = -INF
			for e in fl:
				var du: float = (e as Vector2).y - zz
				if absf(du) < rr: tief = maxf(tief, (e as Vector2).x + sqrt(rr * rr - du * du))
			tief += FAUST_HAND * lang
	var t := Transform3D(Basis(innen, y, innen.cross(y)), l.origin + innen * tief - l.basis.z.normalized() * FAUST_ZURUECK * lang)
	return sk.get_bone_global_pose(ih) * t if not lokal else t

# Massstab Skelettraum -> Welt (Griffe sind in Welt gemessen)
static func _mass_sk(sk: Skeleton3D) -> float:
	return maxf(0.001, sk.global_basis.get_scale().y)

const HALB_ANTEIL := 0.3   # Halbmesser: dieser Anteil der Eckabstaende (Ringe und Wicklung am Stiel heben den Median)
const FAUST_HAND := -0.072   # Handlaengen: Achse so viel naeher (an Mensch, Elf, Zwerg, Halbling gleich: Handflaeche sonst 0,5-1,0 cm vom Griff)
const FAUST_R := 0.019       # m: Griffhalbmesser, fuer den FAUST_INNEN gilt (Stiel 3,8 cm)
# 1694 Teil 2: Haut je Glied (Knochenlinie bis Oberflaeche) in Handlaengen: Finger [Grund, Mittel, End], Daumen [01, 02, 03]
const HAUT := {"finger": [0.085, 0.075, 0.065], "daumen": [0.10, 0.10, 0.08], "ring": [0.03, 0.02, 0.065],
	"pinky": [0.12, 0.075, 0.065]}   # Ring- und Zeigefinger am Netz duenner, Kleinfinger dicker (Messung faust_1694)
const DAUMEN_01 := -45.0     # Grad: Daumen-Grundglied (-20 wie die feste Faust liess den Daumen an duennen Griffen 1,9 cm in der Luft)
const BEUGE_GRUND := 85.0    # Grad: Grundglied hoechstens (100 am Dolch: Haut am Knoechel 1,2 cm im Griff)
const BEUGE_MAX := 110.0     # Grad je Glied hoechstens
const BEUGE_MIN := -30.0     # und hoechstens so weit gestreckt (Daumen am dicken Griff)

# feste Faust je Griffart (1694 D) um einen Griff vom Halbmesser r: einmal je Seite und Dicke gerechnet (faust_rechnen), danach je Bild nur
# gesetzt; r < 0: die Konstanten aus FAUST wie bisher
static func faust_fest(sk: Skeleton3D, s: String, ga: String, r := -1.0, p := Vector3.ZERO, d := Vector3.ZERO, merk := {}) -> void:
	if ga == FEST and faust_feste(sk, s): return
	if r < 0.0 or d == Vector3.ZERO:
		_faust_konst(sk, s, ga)
		return
	var k := "%s %.3f" % [s, r]
	if not merk.has(k): merk[k] = faust_rechnen(sk, s, r, p, d)
	var q: Dictionary = merk[k]
	for i in q: sk.set_bone_pose_rotation(int(i), q[i])

# 1694 Teil 2: jedes Glied von der Ruhe aus um die Knoechelachse (Daumen: quer zu ihm, zur Handflaeche) gebeugt, bis seine Haut am Griff
# liegt (Abstand Knochenlinie zur Griffachse = r + Haut); erreicht es den Griff nicht, bis BEUGE_MAX. Griff: Achse durch p, Richtung d
# (Skelettraum). Ergebnis: Drehung je Knochen (Index -> Quaternion im Raum des Elternknochens), unabhaengig von der Lage der Hand
# 1694 Teil 2 (Sokrates 02.12., 01:22, (a)): Haut je Glied aus dem Netz des Körpers, nicht je Volk eingemessen. Je Fingerknochen der Seite
# [s]: Abstand der Knochenlinie (Ruhelage) zur Haut auf der Seite der Handflaeche (Ecken, deren staerkstes Gewicht dieser Knochen ist;
# 90. Perzentil, Skelettraum); dazu „hand“: wie weit die Haut der Handflaeche vor der Knoechellinie liegt. Einmal je Skelett
static var _haut_netz := {}
static func haut_netz(sk: Skeleton3D, s: String) -> Dictionary:
	var key := "%d %s" % [sk.get_instance_id(), s]
	if _haut_netz.has(key): return _haut_netz[key]
	var aus := {}
	var ih := sk.find_bone("hand_" + s)
	var hl := Halt.halterung(sk, "faust_" + s)
	if ih < 0 or hl.is_empty(): return aus
	var hr := sk.get_bone_global_rest(ih)
	var l: Transform3D = hl["lage"]
	var y := (hr.basis * l.basis.y).normalized()
	var innen := (y.cross(hr.basis * l.basis.z)).normalized() * (1.0 if s == "r" else -1.0)
	var k0 := hr * l.origin
	var zum_arm := -(hr.basis * l.basis.z).normalized()
	var lang := sk.get_bone_rest(sk.find_bone("middle_01_" + s)).origin.length()
	var spann := 0.5 * sk.get_bone_global_rest(sk.find_bone("index_01_" + s)).origin.distance_to(sk.get_bone_global_rest(sk.find_bone("pinky_01_" + s)).origin)
	var knochen := {}   # Index -> [Anfang, Ende] (Ruhe, Skelettraum)
	for f in FINGER + ["thumb"]:
		for g in ["_01_", "_02_", "_03_"]:
			var i := sk.find_bone(f + g + s)
			if i < 0: continue
			var a := sk.get_bone_global_rest(i).origin
			var kinder := sk.get_bone_children(i)
			var b := sk.get_bone_global_rest(kinder[0]).origin if kinder.size() > 0 else a + (a - sk.get_bone_global_rest(sk.get_bone_parent(i)).origin) * 0.8
			knochen[i] = [a, b]
	var tiefe := {}   # Index -> [Werte]
	var hand := []
	for mi in sk.find_children("*", "MeshInstance3D", true, false):
		var m3 := mi as MeshInstance3D
		if m3.mesh == null or m3.skin == null or not m3.visible: continue
		var tr := sk.global_transform.affine_inverse() * m3.global_transform
		var bind := {}
		for k in m3.skin.get_bind_count():
			var nm := m3.skin.get_bind_name(k)
			bind[k] = sk.find_bone(nm) if nm != "" else m3.skin.get_bind_bone(k)
		for su in m3.mesh.get_surface_count():
			var ar := m3.mesh.surface_get_arrays(su)
			var pos = ar[Mesh.ARRAY_VERTEX]; var kn = ar[Mesh.ARRAY_BONES]; var gw = ar[Mesh.ARRAY_WEIGHTS]
			if pos == null or kn == null or gw == null or pos.size() == 0: continue
			var je: int = kn.size() / pos.size()
			for vi in pos.size():
				var best := -1; var bw := 0.0
				for k in je:
					if gw[vi * je + k] > bw: bw = gw[vi * je + k]; best = int(kn[vi * je + k])
				var b: int = bind.get(best, -1)
				var v: Vector3 = tr * pos[vi]
				if knochen.has(b):
					var e: Array = knochen[b]
					var ab: Vector3 = e[1] - e[0]
					var t: float = (v - e[0]).dot(ab) / maxf(1e-8, ab.length_squared())
					if t < 0.25 or t > 0.85: continue   # nur das Glied, nicht die Falten an den Gelenken
					var q: Vector3 = v - (e[0] + ab * t)
					if not tiefe.has(b): tiefe[b] = []
					tiefe[b].append(q.dot(innen))
				elif b == ih:
					# nur die Handflaeche unter der Faust: zwischen Zeige- und Kleinfingerknoechel, bis eine halbe Handlaenge zum Handgelenk
					var w := v - k0
					if absf(w.dot(y)) < spann and w.dot(zum_arm) > -0.1 * lang and w.dot(zum_arm) < 0.6 * lang: hand.append(Vector2(w.dot(innen), w.dot(zum_arm)))
	for b in tiefe:
		var w: Array = tiefe[b]; w.sort()
		aus[b] = float(w[int(w.size() * 0.9)])
	aus["flaeche"] = hand
	_haut_netz[key] = aus
	return aus

static func faust_rechnen(sk: Skeleton3D, s: String, r: float, p: Vector3, d: Vector3) -> Dictionary:
	var hn := haut_netz(sk, s)   # Haut je Glied aus dem Netz; HAUT nur, wo das Netz den Knochen nicht kennt
	var aus := {}
	var ih := sk.find_bone("hand_" + s); var im := sk.find_bone("middle_01_" + s)
	var hl := Halt.halterung(sk, "faust_" + s)
	if ih < 0 or im < 0 or hl.is_empty(): return aus
	var ms := _mass_sk(sk)
	var lang := sk.get_bone_rest(im).origin.length()
	var rr := r / ms
	d = d.normalized()
	var hb := sk.get_bone_global_pose(ih).basis.orthonormalized()
	var l: Transform3D = hl["lage"]
	var y := (hb * l.basis.y).normalized()
	var innen := (y.cross(hb * l.basis.z)).normalized() * (1.0 if s == "r" else -1.0)
	var hind := []
	for f in FINGER + ["thumb"]:
		var kette: Array[int] = []
		for g in ["_01_", "_02_", "_03_"]:
			var i := sk.find_bone(f + g + s)
			if i >= 0: kette.append(i)
		if kette.is_empty(): continue
		for i in kette: sk.set_bone_pose_rotation(i, sk.get_bone_rest(i).basis.get_rotation_quaternion())
		var haut: Array = HAUT["daumen" if f == "thumb" else (f if HAUT.has(f) else "finger")]
		var a := y
		var daumen: bool = f == "thumb"
		if daumen:
			# 2182 Fassung 2 (Chef 03.12., 10:06: „die Finger von der einen Seite um den Gegenstand und der Daumen umschliesst es von
			# der anderen Seite. Der Daumen ist nicht auf der Rest-Vierfingerseite“): der Daumen laeuft quer zum Schaft, nicht laengs.
			# Er zeigt vom Ballen zur Handflaeche hin am Griff vorbei und beugt sich um die Achse des Griffs gegen den Drehsinn der
			# Finger, bis seine Haut am Griff oder auf den Fingern liegt (duenne Griffe: die Finger reichen herum, der Daumen liegt
			# auf ihnen; dicke: er liegt am Holz, die Faust muss nicht schliessen). DAUMEN_SCHRAEG: die Spitze laeuft dabei zum
			# Mittelfinger hin (weg von der Parierstange). Vorher: Grundglied fest -45 Grad, die Glieder zur Handflaeche gebeugt,
			# der Daumen lag laengs auf dem Schaft neben dem Zeigefinger
			var vor := sk.get_bone_global_pose(im).origin - sk.get_bone_global_pose(ih).origin
			vor = (vor - d * vor.dot(d) - innen * vor.dot(innen)).normalized()
			var dz := d * signf(d.dot(y))   # zum Zeigefinger
			var w := deg_to_rad(DAUMEN_SCHRAEG)
			var vor2 := (vor * cos(w) - dz * sin(w)).normalized()
			a = innen.cross(vor2).normalized()
			var von := (sk.get_bone_global_pose(kette[1]).origin - sk.get_bone_global_pose(kette[0]).origin).normalized()
			var g0 := sk.get_bone_global_pose(kette[0])
			var nb := _richte(g0.basis.orthonormalized(), von, innen)
			var pb := sk.get_bone_global_pose(sk.get_bone_parent(kette[0])).basis.orthonormalized()
			sk.set_bone_pose_rotation(kette[0], (pb.inverse() * nb).get_rotation_quaternion())
			# 4.4.1 Anlauf 1 (Chef 04.12.: „Wo ist denn der Daumen hin?“; Messung: Grundglied blieb am Anschlag DAUMEN_ZU, Spitze 4-6 cm
			# vom Griff): der Daumen wird gerichtet statt gebeugt. Ziel der Spitze: quer über dem Griff auf den Mittelgliedern von Zeige- und
			# Mittelfinger, auf der anderen Seite des Griffs als die Handfläche, wie der Mensch zufasst (Finger von der einen, Daumen von der
			# anderen Seite)
			if OS.get_environment("DAUMEN_ALT") == "":
				# Anlauf 2 (Chef 04.12.: „Man legt den Daumen oben außen an … mit dem Zeigefinger ab auf der Höhe“; Anlauf 1 zielte zwischen
				# Zeige- und Mittelfinger, zum Kleinfinger verschoben: Daumen zwischen Mittel- und Ringfinger): Ziel Mitte des Zeigefinger-Mittelglieds
				var mg := (sk.get_bone_global_pose(sk.find_bone("index_02_" + s)).origin + sk.get_bone_global_pose(sk.find_bone("index_03_" + s)).origin) * 0.5
				var am := p + d * d.dot(mg - p)
				var rad := mg - am
				var ziel := am + rad.normalized() * (rad.length() + 0.35 * float(haut[0]) * lang) - dz * DAUMEN_ZURUECK * lang
				var b0 := sk.get_bone_global_pose(kette[0])
				var spitze := _glied_ende(sk, kette, kette.size() - 1)
				var nb2 := _richte(b0.basis.orthonormalized(), spitze - b0.origin, ziel - b0.origin)
				sk.set_bone_pose_rotation(kette[0], (pb.inverse() * nb2).get_rotation_quaternion())
				for i in kette: aus[i] = sk.get_bone_pose_rotation(i)
				continue
		elif a.cross(sk.get_bone_global_pose(kette[-1]).origin - sk.get_bone_global_pose(kette[0]).origin).dot(innen) < 0.0:
			a = -a
		for k in kette.size():
			var hk := float(hn.get(kette[k], float(haut[mini(k, haut.size() - 1)]) * lang))
			var soll := rr + hk
			var lo := BEUGE_MIN; var hi := BEUGE_MAX if k > 0 else BEUGE_GRUND
			if daumen:
				lo = DAUMEN_AUF if k == 0 else -10.0
				hi = DAUMEN_ZU if k == 0 else 90.0
			var q0 := sk.get_bone_pose_rotation(kette[k])
			_beuge(sk, kette[k], a, lo)
			var frei := _glied_frei(sk, kette, k, p, d, soll, hk, hind if daumen and k > 0 else [])
			sk.set_bone_pose_rotation(kette[k], q0)
			if frei:
				for _n in 12:
					var m := (lo + hi) * 0.5
					sk.set_bone_pose_rotation(kette[k], q0)
					_beuge(sk, kette[k], a, m)
					if _glied_frei(sk, kette, k, p, d, soll, hk, hind if daumen and k > 0 else []): lo = m
					else: hi = m
			sk.set_bone_pose_rotation(kette[k], q0)
			_beuge(sk, kette[k], a, hi if frei else lo)
		for i in kette: aus[i] = sk.get_bone_pose_rotation(i)
		if not daumen:   # Hindernis fuer den Daumen: die gelegten Glieder der Finger (Linie und Haut)
			for k in kette.size():
				var e := _glied_ende(sk, kette, k)
				hind.append([sk.get_bone_global_pose(kette[k]).origin, e, float(hn.get(kette[k], float(haut[mini(k, haut.size() - 1)]) * lang))])
	return aus

const DAUMEN_SCHRAEG := 20.0   # Grad: so schraeg zur Querebene des Schafts laeuft der Daumen (Spitze zum Mittelfinger)
const DAUMEN_AUF := -60.0      # Grad: Grundglied hoechstens so weit zurueck (dicker Schaft)
const DAUMEN_ZU := 45.0        # und so weit um den Griff
const DAUMEN_ZURUECK := 0.0    # 4.4.1 Anlauf 2: Spitze auf Höhe des Zeigefingers (Anlauf 1: 0,15 lag zwischen Mittel- und Ringfinger)

# Ende des Glieds k (naechster Knochen; beim letzten 0,8 der vorigen Laenge weiter, wie _glied_abstand)
static func _glied_ende(sk: Skeleton3D, kette: Array[int], k: int) -> Vector3:
	var a := sk.get_bone_global_pose(kette[k]).origin
	if k + 1 < kette.size(): return sk.get_bone_global_pose(kette[k + 1]).origin
	var vor := sk.get_bone_global_pose(kette[k - 1]).origin if k > 0 else a
	return a + sk.get_bone_global_pose(kette[k]).basis.y.normalized() * maxf(0.012, 0.8 * a.distance_to(vor))

# Glied k frei: weiter als soll von der Achse des Griffs und (Daumen) seine Haut [hk] nicht in der Haut eines Hindernisses [a, b, Haut]
static func _glied_frei(sk: Skeleton3D, kette: Array[int], k: int, p: Vector3, d: Vector3, soll: float, hk: float, hind: Array) -> bool:
	if _glied_abstand(sk, kette, k, p, d) <= soll: return false
	if hind.is_empty(): return true
	var a := sk.get_bone_global_pose(kette[k]).origin
	var b := _glied_ende(sk, kette, k)
	for h in hind:
		var ha: Vector3 = h[0]; var hb: Vector3 = h[1]
		for n in range(2, 6):
			var q := a.lerp(b, n / 5.0)
			var t := clampf((q - ha).dot(hb - ha) / maxf(1e-9, (hb - ha).length_squared()), 0.0, 1.0)
			if q.distance_to(ha.lerp(hb, t)) <= hk + float(h[2]): return false
	return true

# kleinster Abstand des Glieds k (Knochen bis naechster, beim letzten 0,8 der vorigen Laenge weiter) zur Achse durch p, Richtung d
static func _glied_abstand(sk: Skeleton3D, kette: Array[int], k: int, p: Vector3, d: Vector3) -> float:
	var a := sk.get_bone_global_pose(kette[k]).origin
	var b: Vector3
	if k + 1 < kette.size(): b = sk.get_bone_global_pose(kette[k + 1]).origin
	else:
		var vor := sk.get_bone_global_pose(kette[k - 1]).origin if k > 0 else a
		var tip_y := sk.get_bone_global_pose(kette[k]).basis.y.normalized()
		b = a + tip_y * maxf(0.012, 0.8 * a.distance_to(vor))
	var best := INF
	for n in range(2, 6):   # ohne den Anfang: den legt das vorige Glied fest
		var q := a.lerp(b, n / 5.0) - p
		best = minf(best, (q - d * q.dot(d)).length())
	return best

# 4.4.1 Weg 2 (Chef 04.12.2026, Anlauf 2: „es sieht jetzt mal nach einem Griff aus. Ja, bitte.“): die Einhandfaust ist fest, einmal in
# Blender gestellt (tools/blender348/faust_441.py, Langschwert Stufe 1). Die Datei nennt je Fingerglied, wo sein Ende liegt, im Rahmen der
# Hand (Handgelenk, Mittelfinger-, Zeige- und Kleinfingerknöchel; Handlängen), dazu die Lage der Waffe. Nichts wird am Griff gesucht.
const FAUST_DATEI := "res://daten/faust_einhand.json"
const FEST := "einhand_fest"   # Griffart der festen Faust: nur Einhandwaffen (gang_von „einhand“, „schild“), nicht Stab, Bogen, Zweihand
static var _faust_d = null
var kampf_fest := false   # im Kampf: Einhandwaffe in der festen Faust (fuer_kampf)
static func faust_daten() -> Dictionary:
	if _faust_d == null:
		_faust_d = {}
		if FileAccess.file_exists(FAUST_DATEI):
			var j = JSON.parse_string(FileAccess.get_file_as_string(FAUST_DATEI))
			if j is Dictionary: _faust_d = j
	return _faust_d

# Rahmen der Hand im Skelettraum, Achsen in Handlängen; links gespiegelt (die Datei gilt rechts)
static func faust_rahmen(sk: Skeleton3D, s: String) -> Transform3D:
	var P := func(n: String) -> Vector3: return sk.get_bone_global_pose(sk.find_bone(n + "_" + s)).origin
	var h: Vector3 = P.call("hand"); var m: Vector3 = P.call("middle_01")
	var lh := (m - h).length()
	var x := (m - h).normalized()
	var y: Vector3 = P.call("index_01") - P.call("pinky_01"); y = (y - x * y.dot(x)).normalized()
	var z := x.cross(y) * (1.0 if s == "r" else -1.0)
	return Transform3D(Basis(x * lh, y * lh, z * lh), h)

static func _v(a: Array) -> Vector3: return Vector3(float(a[0]), float(a[1]), float(a[2]))

static func faust_feste(sk: Skeleton3D, s: String) -> bool:
	var d := faust_daten()
	if d.is_empty() or sk.find_bone("hand_" + s) < 0: return false
	var F := faust_rahmen(sk, s)
	var glieder: Array = d["glieder"]
	var blatt := {}   # Endglied: Richtung im Raum des Knochens wie die Ruhelage zum Elternknochen (so setzt Blender das Ende)
	for g in glieder:
		var i := sk.find_bone(String(g["knochen"]) + "_" + s)
		if i < 0: return false
		sk.set_bone_pose_rotation(i, sk.get_bone_rest(i).basis.get_rotation_quaternion())
	for g in glieder:
		var i := sk.find_bone(String(g["knochen"]) + "_" + s)
		if sk.get_bone_children(i).is_empty():
			var pi := sk.get_bone_parent(i)
			blatt[i] = sk.get_bone_global_pose(i).basis.orthonormalized().inverse() * (sk.get_bone_global_pose(i).origin - sk.get_bone_global_pose(pi).origin)
	for g in glieder:
		var i := sk.find_bone(String(g["knochen"]) + "_" + s)
		var gp := sk.get_bone_global_pose(i)
		var ende: Vector3 = gp.origin + gp.basis.orthonormalized() * blatt[i] if blatt.has(i) else sk.get_bone_global_pose(sk.get_bone_children(i)[0]).origin
		var nb := _richte(gp.basis.orthonormalized(), ende - gp.origin, F * _v(g["ende"]) - gp.origin)
		var pi := sk.get_bone_parent(i)
		var pb := sk.get_bone_global_pose(pi).basis.orthonormalized() if pi >= 0 else Basis.IDENTITY
		sk.set_bone_pose_rotation(i, (pb.inverse() * nb).get_rotation_quaternion())
	return true

# Lage der Waffe in der festen Faust (Skelettraum, Größe der Waffe im Verhältnis zur Hand wie in Blender)
static func faust_waffe(sk: Skeleton3D, s: String) -> Transform3D:
	var d := faust_daten()
	var F := faust_rahmen(sk, s)
	var ms := F.basis.x.length() / float(d.get("handlaenge", 0.113))
	var y := (F.basis * _v(d["waffe_schaft"])).normalized()
	var x := (F.basis * _v(d["waffe_schneide"])).normalized()
	x = (x - y * x.dot(y)).normalized()
	return Transform3D(Basis(x, y, x.cross(y)).scaled(Vector3.ONE * ms), F * _v(d["waffe_ursprung"]))

static func _faust_konst(sk: Skeleton3D, s: String, ga: String) -> void:
	var ih := sk.find_bone("hand_" + s)
	var hl := Halt.halterung(sk, "faust_" + s)
	if ih < 0 or hl.is_empty(): return
	var werte: Dictionary = FAUST.get(ga, FAUST["einhand"])
	var hb := sk.get_bone_global_pose(ih).basis.orthonormalized()
	var l: Transform3D = hl["lage"]
	var y := (hb * l.basis.y).normalized()
	var innen := (y.cross(hb * l.basis.z)).normalized() * (1.0 if s == "r" else -1.0)
	for f in FINGER + ["thumb"]:
		var kette: Array[int] = []
		for g in ["_01_", "_02_", "_03_"]:
			var i := sk.find_bone(f + g + s)
			if i >= 0: kette.append(i)
		if kette.is_empty(): continue
		for i in kette: sk.set_bone_pose_rotation(i, sk.get_bone_rest(i).basis.get_rotation_quaternion())
		var grad: Array = werte["daumen" if f == "thumb" else "finger"]
		var a := y
		if f == "thumb":   # Daumen: um die Achse quer zu ihm und zur Handflaeche, Spitze zur Handflaeche (gegen die Finger)
			var lauf := sk.get_bone_global_pose(kette[-1]).origin - sk.get_bone_global_pose(kette[0]).origin
			a = lauf.cross(innen).normalized()
		elif a.cross(sk.get_bone_global_pose(kette[-1]).origin - sk.get_bone_global_pose(kette[0]).origin).dot(innen) < 0.0:
			a = -a
		for k in kette.size(): _beuge(sk, kette[k], a, float(grad[mini(k, grad.size() - 1)]))

# bleibt fuer Aufrufer (hauptmenue_helden.gd, Stab, Bogen): feste Faust, Ergebnis die Mitte der Faust im Skelettraum
func _faust_zu(sk: Skeleton3D, ih: int, d: Vector3) -> Vector3:
	var r := griff_halb(sk, seite)
	var p := halt_punkt(sk, seite, r).origin
	faust_fest(sk, seite, griffart_von(), r, p, d, faust_merk)
	p = halt_punkt(sk, seite, r).origin
	var k := sk.get_bone_global_pose(ih) * griff
	faust_weite = (p - k).length()
	return k + (p - k) - d * (p - k).dot(d)

# 610: Richtung zur Handflaeche (Skelettraum): vom Handknochen zum Daumenansatz, quer zum Finger; ZERO ohne Daumen
func _handflaeche(sk: Skeleton3D, ih: int, finger: int) -> Vector3:
	var di := sk.find_bone("thumb_01_" + seite)
	if di < 0: return Vector3.ZERO
	var h := sk.get_bone_global_pose(ih).origin
	var lang := (sk.get_bone_global_pose(finger).origin - h).normalized()
	var q := sk.get_bone_global_pose(di).origin - h
	q -= lang * q.dot(lang)
	return q.normalized() if q.length() > 0.001 else Vector3.ZERO

# Knochen i um die Achse a (Skelettraum) um w Grad drehen, Kinder folgen
static func _beuge(sk: Skeleton3D, i: int, a: Vector3, w: float) -> void:
	var g := sk.get_bone_global_pose(i)
	var nb := Basis(a.normalized(), deg_to_rad(w)) * g.basis.orthonormalized()
	var p := sk.get_bone_parent(i)
	var pb := sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(i, (pb.inverse() * nb).get_rotation_quaternion())

# kleinste Drehung von b, die den Vektor von (Bild von b) auf nach dreht
static func _richte(b: Basis, von: Vector3, nach: Vector3) -> Basis:
	var ax := von.cross(nach)
	var w := atan2(ax.length(), von.dot(nach))
	if ax.length() < 1e-6: return b
	return Basis(ax.normalized(), w) * b

# Knochen i so drehen, dass sein Kind k (Ursprung) auf Z zeigt
static func _zeige(sk: Skeleton3D, i: int, k: int, Z: Vector3) -> void:
	var g := sk.get_bone_global_pose(i)
	var von := (sk.get_bone_global_pose(k).origin - g.origin).normalized()
	var nach := (Z - g.origin).normalized()
	var nb := _richte(g.basis.orthonormalized(), von, nach)
	var p := sk.get_bone_parent(i)
	var pb := sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(i, (pb.inverse() * nb).get_rotation_quaternion())
