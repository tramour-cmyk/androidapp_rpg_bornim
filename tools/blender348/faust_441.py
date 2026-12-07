# 4.4.1 Weg 2 (Chef 04.12.2026: Fotos „Vier Finger schließen sich von einer Seite um den Griff. Der Daumen kommt von der Gegenseite …“;
# Anlauf 2 „es sieht jetzt mal nach einem Griff aus. Ja, bitte.“): die feste Faust einmal in Blender gestellt, Langschwert Stufe 1 am Bauern.
# Finger: jedes Glied der Reihe nach so gedreht, dass sein Ende außen am Griff liegt (Kreis um die Griffachse, Drehsinn von der Handfläche
# über die Knöchel), längs der Achse zusammengezogen (eng); Daumen von der Gegenseite auf Höhe des Zeigefingers. Ausgabe faust_<tag>.json
# (Punkte im Rahmen der Hand, Handlängen) für godot/daten/faust_einhand.json; dazu drei Bilder.
# Aufruf: ORDNER=<mit held.glb (daten/held_BAUER_M.bin) und schwert.glb (daten/waffen/longsword_anker_sword.bin)> bl/bin/python -I
#   faust_441.py -- '{"tag":"e0.75","rr":0.026,"rd":0.03,"daumen":[0.0,0],"eng":0.75}'
# Bogen links (4.4.1, 05.12.): Griff 3,2 cm, seine Mitte 1,97 cm vor dem Ursprung (+X, Rücken); die linke Hand nimmt die Faust gespiegelt:
#   '{"tag":"bogen","rg":0.016,"rr":0.0305,"rd":0.0345,"daumen":[0.0,0],"eng":0.75,"waffe":"bogen.glb","mitte_griff":0.0,"versatz":0.0045,"quer":0.0197}'
# Schild (4.4.1, 05.12.; Stange 15 cm unter der Mitte 06.12.): Griffstange 3 cm (kaufschild.py griffstange), ihre Mitte 7,3 cm hinter dem Ursprung (5,7 cm hinter dem gewölbten Brett), das Brett am Handrücken:
#   '{"tag":"schild","rg":0.015,"rr":0.0295,"rd":0.0335,"daumen":[0.0,0],"eng":0.75,"waffe":"schild.glb","mitte_griff":-0.15,"versatz":0.004,"tief":0.0727,"kipp":25}'
# Stab (4.4.1, 05.12.): dickerer Schaft, die Waffe in WAFFE (Datei im ORDNER), Ursprung des Modells in der Mitte des Schafts:
#   '{"tag":"stab","rg":0.0175,"rr":0.032,"rd":0.036,"daumen":[0.0,0],"eng":0.75,"waffe":"stab.glb","mitte_griff":0.0,"versatz":0.006}'
import bpy, sys, math, json, os
from mathutils import Vector, Matrix, Quaternion
S = os.environ["ORDNER"]
A = json.loads(sys.argv[sys.argv.index("--")+1]) if "--" in sys.argv else {}
PHI = A.get("phi", 160.0); HAUT = A.get("haut", 0.008); DZIEL = A.get("daumen", [0.5, 0.006]); TAG = A.get("tag", "x")
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=S + "/held.glb")
H = next(o for o in bpy.data.objects if o.type == "ARMATURE")
W = H.matrix_world
P = lambda n: W @ H.pose.bones[n].head
h, m, i, k = P("hand_r"), P("middle_01_r"), P("index_01_r"), P("pinky_01_r")
lh = (m - h).length
x = (m - h).normalized(); y = (i - k); y = (y - x * y.dot(x)).normalized(); z = x.cross(y)
R = Matrix((x, y, z)).transposed()
# Griff wie die Pakete ihn in die Hand legen (tragen.gd GRIFF_PUNKT/GRIFF_ACHSE), Mitte des Griffs an der Faust
gp = h + R @ (Vector((0.99, -0.09, -0.33)) * lh) - z * A.get("versatz", 0.0)   # dickerer Schaft: Achse um so viel weiter von der Handflaeche
ga = (R @ Vector((0.26, 0.96, 0.02))).normalized()
RG = A.get("rg", 0.0115)   # Griffhalbmesser Langschwert Stufe 1 (Ecken am Griff 1,1 cm)
# Schwert: Griff von -0,062 bis 0,041; die Faust mittig auf den freien Griff
mitte_griff = A.get("mitte_griff", -0.01)
vor = list(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=S + "/" + A.get("waffe", "schwert.glb"))
sw = [o for o in bpy.data.objects if o not in vor and o.parent is None]
# Faustmitte (Knöchel) laengs der Achse: Mittel der Knöchel
kn = (i + k) * 0.5
t_kn = (kn - gp).dot(ga)
sx = (R @ Vector((1, 0, 0))); sx = (sx - ga * sx.dot(ga)).normalized()
B = Matrix((sx, ga.cross(sx) * -1, ga)).transposed()
ursprung = gp + ga * (t_kn - mitte_griff) - sx * A.get("quer", 0.0)   # Bogen: Mitte des Griffs liegt im Modell bei +X (waffen.py at(0))
# Schild: die Griffstange steht [tief] hinter dem Ursprung (Modell +Y in Blender); um die Stange gewendet liegt das Brett am Handrücken
wende = A.get("wende", -1.0 if A.get("tief", 0.0) > 0.0 else 1.0)   # 1: Handfläche zum Brett (Unterarm am Schild)
if wende < 0: B = Matrix.Rotation(math.pi, 3, ga) @ B
ursprung += ga.cross(sx) * A.get("tief", 0.0) * wende
if A.get("kipp", 0.0):   # Schild: um die Stange gekippt, das Brett zum Handgelenk hin weiter weg (Unterarm frei)
    Rk = Matrix.Rotation(math.radians(A["kipp"]), 3, ga); B = Rk @ B; ursprung = gp + Rk @ (ursprung - gp)
if A.get("dreh", 0.0):   # Schild: in seiner Ebene um die Stange gedreht, der Unterarm läuft quer (Chef 06.12.: „parallel zum Boden“)
    ny_ = (B @ Vector((0, 1, 0))).normalized()
    Rd = Matrix.Rotation(math.radians(A["dreh"]), 3, ny_); B = Rd @ B; ursprung = gp + Rd @ (ursprung - gp)
for o in sw: o.matrix_world = Matrix.Translation(ursprung) @ B.to_4x4()
def zum_griff(p):
    t = (p - gp).dot(ga); return gp + ga * t, t
# Richtung zur Handflaeche vom Griff aus
innen = -z
def leer(name, p):
    e = bpy.data.objects.new(name, None); bpy.context.scene.collection.objects.link(e); e.location = p; return e
bpy.context.view_layer.objects.active = H
bpy.ops.object.mode_set(mode="POSE")
c0, _ = zum_griff(h); pd0 = h - c0; pd0 = (pd0 - ga * pd0.dot(ga)).normalized(); q0 = ga.cross(pd0)
kd0 = (kn - zum_griff(kn)[0]); vorz = 1.0 if kd0.dot(q0) > 0 else -1.0   # Drehsinn: von der Handflaeche ueber die Knoechel weiter
def polar(p):
    c, t = zum_griff(p); v = p - c; return math.atan2(v.dot(q0), v.dot(pd0)) * vorz, v.length, t
def punkt(w, r, t): return gp + ga * t + (pd0 * math.cos(w * vorz) + q0 * math.sin(w * vorz)) * r
RR = A.get("rr", RG + HAUT)
def richte(pb, ziel):
    pb.rotation_mode = "QUATERNION"
    bpy.context.view_layer.update()
    kopf = W @ pb.head; ende = W @ pb.tail
    d = (ende - kopf).normalized(); n = (ziel - kopf).normalized()
    q = d.rotation_difference(n)
    Mw = W @ pb.matrix
    neu = Matrix.Translation(kopf) @ q.to_matrix().to_4x4() @ Matrix.Translation(-kopf) @ Mw
    pb.matrix = W.inverted() @ neu
    bpy.context.view_layer.update()
ENG = A.get("eng", 1.0); t_mitte = sum(polar(P("%s_01_r" % f))[2] for f in ("index", "middle", "ring", "pinky")) / 4
for f in ("index", "middle", "ring", "pinky"):
    t_f = t_mitte + (polar(P("%s_01_r" % f))[2] - t_mitte) * ENG
    for g in ("01", "02", "03"):
        pb = H.pose.bones["%s_%s_r" % (f, g)]
        bpy.context.view_layer.update()
        kopf = W @ pb.head; L = pb.length * W.to_scale()[0]
        wh, rh, th = polar(kopf)
        best = None
        for j in range(1, 721):   # erster Punkt auf dem Kreis (Haut am Griff) in Drehrichtung, der so weit vom Kopf ist wie das Glied lang
            w = wh + math.radians(j * 0.5)
            pz = punkt(w, RR, t_f)
            if (pz - kopf).length >= L: best = pz; break
        if best is None: best = punkt(wh + math.radians(90), RR, t_f)
        richte(pb, best)
bpy.context.view_layer.update()
# Daumen: von der Gegenseite um den Griff (Drehsinn gegen die Finger), auf der Höhe des Zeigefingers, außen über Zeige- und Mittelfinger
RD = A.get("rd", 0.03)
t_zeig = polar(W @ ((H.pose.bones["index_02_r"].head + H.pose.bones["index_02_r"].tail) * 0.5))[2] + DZIEL[0]
for g in ("01", "02", "03"):
    pb = H.pose.bones["thumb_%s_r" % g]
    bpy.context.view_layer.update()
    kopf = W @ pb.head; L = pb.length * W.to_scale()[0]
    wh, rh, th = polar(kopf)
    best = None; fehl = 1e9
    for j in range(1, 541):
        w = wh - math.radians(j * 0.5)
        pz = punkt(w, RD, t_zeig)
        d = abs((pz - kopf).length - L)
        if (pz - kopf).length >= L: best = pz; break
        if d < fehl: fehl = d; best = pz
    richte(pb, best)
e = leer("ziel_daumen", W @ H.pose.bones["thumb_03_r"].tail)
# Pose festhalten: Drehungen je Fingerknochen (Raum des Eltern, wie Godot set_bone_pose_rotation), Constraints anwenden
pose = {}
for f in ("thumb", "index", "middle", "ring", "pinky"):
    for g in ("01", "02", "03"):
        n = "%s_%s_r" % (f, g); b = H.pose.bones[n]
        Mp = b.parent.matrix if b.parent else Matrix()
        rest = (b.parent.bone.matrix_local.inverted() @ b.bone.matrix_local) if b.parent else b.bone.matrix_local
        loc = rest.inverted() @ Mp.inverted() @ b.matrix
        pose[n] = list(loc.to_quaternion())
sp = W @ H.pose.bones["thumb_03_r"].tail; print("SPITZE daumen: Ziel %.1f cm" % ((sp - bpy.data.objects["ziel_daumen"].location).length * 100))
for f in ("index", "middle", "ring", "pinky"):
    for g in ("01", "02", "03"):
        b = H.pose.bones["%s_%s_r" % (f, g)]; mp = W @ ((b.head + b.tail) * 0.5); c, _ = zum_griff(mp)
        print("GLIED %s_%s Achse %.1f cm" % (f, g, (mp - c).length * 100))
c0, _ = zum_griff(h); pd0 = h - c0; pd0 = (pd0 - ga * pd0.dot(ga)).normalized(); q0 = ga.cross(pd0)
def winkel(p):
    c, _ = zum_griff(p); v = p - c; return math.degrees(math.atan2(v.dot(q0), v.dot(pd0)))
for n in ("index_01_r", "index_02_r", "index_03_r"):
    b = H.pose.bones[n]; print("WINKEL %s Kopf %.0f Ende %.0f" % (n, winkel(W @ b.head), winkel(W @ b.tail)))
b = H.pose.bones["thumb_01_r"]; print("WINKEL Daumen Ansatz %.0f Abstand %.1f cm" % (winkel(W @ b.head), (W @ b.head - zum_griff(W @ b.head)[0]).length * 100))
for n in ("thumb_01_r", "thumb_02_r", "thumb_03_r", "index_02_r", "middle_02_r"):
    b = H.pose.bones[n]; w_, r_, t_ = polar(W @ b.tail); print("LAGE %s Ende: Winkel %.0f Abstand %.1f cm laengs %.1f cm" % (n, math.degrees(w_), r_ * 100, t_ * 100))
for f in ("index", "middle", "ring", "pinky"):
    b = H.pose.bones["%s_02_r" % f]; print("REIHE %s Mittelglied laengs %.1f cm" % (f, polar(W @ ((b.head + b.tail) * 0.5))[2] * 100))
print("WINKEL Daumenziel %.0f" % winkel(bpy.data.objects["ziel_daumen"].location))
# wie tests/stab_menue_1516.gd misst: Mitte aus Handknochen, ersten und zweiten Fingergliedern, Abstand zur Griffachse
pm = [W @ H.pose.bones["hand_r"].head] + [W @ H.pose.bones["%s_%s_r" % (f, g)].head for g in ("01", "02") for f in ("index", "middle", "ring", "pinky")]
mm = sum(pm, Vector()) / len(pm); print("MITTE1516 %.1f cm" % ((mm - zum_griff(mm)[0]).length * 100))
if A.get("tief", 0.0) > 0.0:   # Schild: wie weit jedes Glied und die Hand hinter der Rückseite des Bretts liegen (Brett bei 0,6 cm)
    ny = (sw[0].matrix_world.to_3x3() @ Vector((0, 1, 0))).normalized(); o0 = sw[0].matrix_world.translation
    for n in ("hand_r", "index_01_r", "middle_01_r", "pinky_01_r", "index_03_r", "middle_03_r", "thumb_03_r"):
        b = H.pose.bones[n]; print("BRETT %s Kopf %.1f Ende %.1f cm" % (n, (W @ b.head - o0).dot(ny) * 100, (W @ b.tail - o0).dot(ny) * 100))
    Mi = sw[0].matrix_world.inverted()
    for n in ("upperarm_r", "lowerarm_r", "hand_r"):   # im Raum des Schilds (Blender: X quer, Y hinter dem Brett, Z oben), cm
        b = H.pose.bones[n]; k = Mi @ (W @ b.head); e = Mi @ (W @ b.tail)
        print("SCHILDRAUM %s Kopf (%.1f %.1f %.1f) Ende (%.1f %.1f %.1f)" % (n, k.x * 100, k.y * 100, k.z * 100, e.x * 100, e.y * 100, e.z * 100))
json.dump(pose, open("%s/pose_%s.json" % (S, TAG), "w"), indent=1)
# Datei fürs Spiel: Punkte im Rahmen der Hand (x Handgelenk -> Mittelfinger-Knöchel, y quer zum Zeigefinger, z = x kreuz y; Ursprung
# Handgelenk; Einheit Handlänge), unabhängig von den Knochenachsen in Blender und Godot
Ri = R.inverted()
def rahmen(p): return [round(v, 5) for v in (Ri @ (p - h)) / lh]
def richtung(d): return [round(v, 5) for v in (Ri @ d).normalized()]
glieder = []
for f in ("index", "middle", "ring", "pinky", "thumb"):
    for g in ("01", "02", "03"):
        b = H.pose.bones["%s_%s_r" % (f, g)]
        glieder.append({"knochen": "%s_%s" % (f, g), "ende": rahmen(W @ b.tail)})
o = sw[0].matrix_world
spiel = {"quelle": "tools/blender348/faust_441.py (Chef 04.12.2026 „es sieht jetzt mal nach einem Griff aus. Ja, bitte.“)",
         "glieder": glieder, "waffe_ursprung": rahmen(o.translation), "waffe_schaft": richtung(o.to_3x3() @ Vector((0, 0, 1))),
         "waffe_schneide": richtung(o.to_3x3() @ Vector((1, 0, 0))), "griff_halbmesser": RG, "handlaenge": round(lh, 5), "griff_quer": A.get("quer", 0.0)}
json.dump(spiel, open("%s/faust_%s.json" % (S, TAG), "w"), indent=1)
bpy.ops.object.mode_set(mode="OBJECT")
# Ansicht: Hand und Schwert, Rest der Figur bleibt (wird abgeschnitten)
sc = bpy.context.scene
sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; sc.cycles.samples = 24
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.48, 0.45, 1); sc.world.node_tree.nodes["Background"].inputs[1].default_value = 1.5
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 3; sc.collection.objects.link(sun)
sc.render.resolution_x = 500; sc.render.resolution_y = 560
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 85
for o in bpy.data.objects:
    if o.type == "MESH" and o not in sw and not any(w in o.name for w in ("HAND", "Arms")): o.hide_render = True
mf = sum((W @ ((H.pose.bones["%s_02_r" % f].head + H.pose.bones["%s_02_r" % f].tail) * 0.5) for f in ("index", "middle", "ring", "pinky")), Vector()) / 4
c, _ = zum_griff(mf); df = (mf - c); df = (df - ga * df.dot(ga)).normalized()
c2, _ = zum_griff(kn); db = (kn - c2); db = (db - ga * db.dot(ga)).normalized()
mitte = c + ga * 0.0
dd = (punkt(math.radians(-100), 1.0, 0.0) - gp).normalized()
blicke = [("1_finger", df + ga * 0.15), ("2_oben", ga * 0.9 + dd * 0.6), ("3_daumen", ga.cross(df) + ga * 0.15)]
for name, r in blicke:
    r = r.normalized(); up = ga if abs(r.dot(ga)) < 0.85 else x
    xx = up.cross(r).normalized(); yy = r.cross(xx)
    cam.matrix_world = Matrix.Translation(mitte + r * 0.4) @ Matrix((xx, yy, r)).transposed().to_4x4()
    sun.matrix_world = cam.matrix_world @ Matrix.Rotation(0.5, 4, "X")
    sc.render.filepath = "%s/f_%s_%s.png" % (S, TAG, name)
    bpy.ops.render.render(write_still=True)
print("FAUST OK", TAG)
