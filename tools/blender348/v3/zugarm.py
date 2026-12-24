# t332.9 Punkt 4 (Chef 24.12.; Auftrag Bello 24.12.: „Zugarm ab dem Lösen bis zum Einschlag an der Wange halten, dann senken“):
# In der gekauften Schussbewegung (Bow & Arrow, ShootArrowAllInOne) steigt die Zughand nach dem Lösen über den Kopf (1,53 m beim
# Lösen, 1,73 m eine halbe Sekunde später), während der Pfeil noch fliegt. halten() hält die Knochen des Zugarms vom Lösen bis
# bis_s in ihrer Haltung beim Lösen und blendet bis frei_s in das gekaufte Senken: in dieser Zeit läuft das gekaufte Senken von
# senken_s bis frei_s gerafft ab (die gekaufte Hand ist bis senken_s noch über dem Kopf). Bogenarm, Rumpf, Finger und die Länge
# der Bewegung bleiben. Zeiten: godot/regeln/schuss_held.json (los_s, zugarm_halten_bis_s, zugarm_senken_s, zugarm_frei_s).
import bpy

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
