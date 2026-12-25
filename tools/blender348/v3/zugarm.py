# t332.9 Punkt 4 (Chef 24.12.; Auftrag Bello 24.12.: „Zugarm ab dem Lösen bis zum Einschlag an der Wange halten, dann senken“):
# In der gekauften Schussbewegung (Bow & Arrow, ShootArrowAllInOne) steigt die Zughand nach dem Lösen über den Kopf (1,53 m beim
# Lösen, 1,73 m eine halbe Sekunde später), während der Pfeil noch fliegt. halten() hält die Knochen des Zugarms vom Lösen bis
# bis_s in ihrer Haltung beim Lösen und blendet bis frei_s in das gekaufte Senken: in dieser Zeit läuft das gekaufte Senken von
# senken_s bis frei_s gerafft ab (die gekaufte Hand ist bis senken_s noch über dem Kopf). Bogenarm, Rumpf, Finger und die Länge
# der Bewegung bleiben. Zeiten: godot/regeln/schuss_held.json (los_s, zugarm_halten_bis_s, zugarm_senken_s, zugarm_frei_s).
import math
import bpy
from mathutils import Matrix, Vector

KNOCHEN = ('clavicle_r', 'upperarm_r', 'lowerarm_r', 'hand_r')


def halten(arm, name, los_s, bis_s, senken_s, frei_s, fps=30):
    """haelt in der Bewegung [name] den Zugarm von [arm]; gibt die Zahl der gesetzten Bilder zurueck"""
    a = bpy.data.actions.get(name)
    kn = [k for k in KNOCHEN if k in arm.pose.bones]
    if a is None or len(kn) != len(KNOCHEN) or not (los_s < bis_s < frei_s and los_s < senken_s < frei_s):
        return 0
    ad = arm.animation_data_create()
    ad.action = a
    if getattr(a, 'slots', None) and hasattr(ad, 'action_slot'): ad.action_slot = a.slots[0]
    scn = bpy.context.scene
    f0 = int(round(a.frame_range[0]))
    fl, fb, fs, ff = (f0 + int(round(s * fps)) for s in (los_s, bis_s, senken_s, frei_s))
    ff = min(ff, int(round(a.frame_range[1])))
    alt = {}
    for f in range(fl, ff + 1):
        scn.frame_set(f)
        alt[f] = {k: arm.pose.bones[k].rotation_quaternion.copy() for k in kn}
    for f in range(fl + 1, ff):
        x = 0.0 if f <= fb else (f - fb) / float(ff - fb)
        w = x * x * (3.0 - 2.0 * x)
        g = fs + (ff - fs) * x     # Stelle im gekauften Senken
        g0 = min(int(g), ff - 1)
        for k in kn:
            q0 = alt[fl][k]
            qa, qb = alt[g0][k], alt[g0 + 1][k].copy()
            if qa.dot(qb) < 0.0: qb.negate()
            q1 = qa.slerp(qb, g - g0)
            if q0.dot(q1) < 0.0: q1.negate()
            pb = arm.pose.bones[k]
            pb.rotation_quaternion = q0.slerp(q1, w)
            pb.keyframe_insert('rotation_quaternion', frame=f)
    return ff - fl - 1


# Bello 25.12.: „Zughand vor Schulter und Kinn statt an der Wange“. Gemessen: im vollen Auszug und beim Lösen liegt die Fingerwurzel
# der Zughand 19 cm seitlich neben dem Kopfknochen und 10 cm darunter (vor der Schulter), nach dem Lösen 25 cm seitlich. anker() rückt die Hand an den
# Kieferwinkel: Ziel der Fingerwurzel vom Kopfknochen aus vor (zum Bogen), seitlich (zur Zughand) und höher (Werte der Regel;
# im Spiel liegt die Hand am Körper des Helden etwa 4 cm tiefer als hier gerechnet).
# Der Weg dorthin wächst von ab_s bis voll_s, bleibt bis bis_s und geht bis frei_s zurück; Oberarm und Unterarm folgen
# (zwei Glieder, der Ellbogen bleibt in seiner Ebene), die Hand behält ihre Drehung. Nach halten() aufrufen.
ARM = ('upperarm_r', 'lowerarm_r', 'hand_r')
KOPF, BOGENHAND, FINGER = 'Head', 'hand_l', 'middle_01_r'


def _weich(x):
    x = min(max(x, 0.0), 1.0)
    return x * x * (3.0 - 2.0 * x)


def anker(arm, name, los_s, ab_s, voll_s, bis_s, frei_s, vor_m, seite_m, hoch_m, fps=30):
    """rueckt in der Bewegung [name] die Zughand an den Kieferwinkel; gibt [Bilder, weitester Weg der Hand in m] zurueck"""
    a = bpy.data.actions.get(name)
    pb = arm.pose.bones
    if a is None or any(k not in pb for k in ARM + (KOPF, BOGENHAND, FINGER)) or not (ab_s < voll_s <= los_s < bis_s < frei_s):
        return [0, 0.0]
    ad = arm.animation_data_create()
    ad.action = a
    if getattr(a, 'slots', None) and hasattr(ad, 'action_slot'): ad.action_slot = a.slots[0]
    scn = bpy.context.scene
    f0 = int(round(a.frame_range[0]))
    fa, fv, fl, fb, ff = (f0 + int(round(s * fps)) for s in (ab_s, voll_s, los_s, bis_s, frei_s))
    ff = min(ff, int(round(a.frame_range[1])))
    hoch = (arm.matrix_world.inverted().to_3x3() @ Vector((0.0, 0.0, 1.0))).normalized()
    weit = 0.0
    for f in range(fa + 1, ff):
        w = _weich((f - fa) / float(fv - fa)) if f < fv else (1.0 if f <= fb else 1.0 - _weich((f - fb) / float(ff - fb)))
        scn.frame_set(f)
        bpy.context.view_layer.update()
        kopf = pb[KOPF].head.copy()     # Ziel je Bild neu: Kopf, Bogenhand und Zughand bewegen sich um das Lösen
        vor = pb[BOGENHAND].head - kopf
        vor = (vor - hoch * vor.dot(hoch)).normalized()
        seite = pb[ARM[0]].head - kopf
        seite = (seite - hoch * seite.dot(hoch) - vor * seite.dot(vor)).normalized()
        weg = kopf + vor * vor_m + seite * seite_m + hoch * hoch_m - pb[FINGER].head
        weit = max(weit, weg.length * w)
        ob, un, ha = (pb[k] for k in ARM)
        s, e, h = ob.head.copy(), un.head.copy(), ha.head.copy()
        hand_dreh = ha.matrix.to_3x3()
        la, lb = (e - s).length, (h - e).length
        zu = h + weg * w - s
        d = min(max(zu.length, abs(la - lb) + 0.001), la + lb - 0.001)
        n = zu.normalized()
        x = (la * la - lb * lb + d * d) / (2.0 * d)
        quer = (e - s) - n * (e - s).dot(n)
        if quer.length < 0.0001:
            continue
        e2 = s + n * x + quer.normalized() * math.sqrt(max(la * la - x * x, 0.0))
        h2 = s + n * d
        ob.matrix = Matrix.Translation(s) @ ((e - s).rotation_difference(e2 - s).to_matrix() @ ob.matrix.to_3x3()).to_4x4()
        bpy.context.view_layer.update()
        e3, h3 = un.head.copy(), ha.head.copy()
        un.matrix = Matrix.Translation(e3) @ ((h3 - e3).rotation_difference(h2 - e3).to_matrix() @ un.matrix.to_3x3()).to_4x4()
        bpy.context.view_layer.update()
        ha.matrix = Matrix.Translation(ha.head.copy()) @ hand_dreh.to_4x4()
        bpy.context.view_layer.update()
        for k in ARM:
            pb[k].keyframe_insert('rotation_quaternion', frame=f)
    return [ff - fa - 1, weit]
