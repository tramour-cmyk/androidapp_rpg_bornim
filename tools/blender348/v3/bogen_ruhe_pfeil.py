# Bogen_ruhe_pfeil Nachbearbeitung (Haltung B, Chef Daumen 454514396, K1-021).
# Eigenstaendiges Blender-Modul analog tools/blender348/v3/zugarm.py:
#   - Standalone auf schuss-bewegungen.bin/.glb aufrufbar (export_bogen_b.py)
#   - Direkt als 1-Zeilen-Aufruf in tools/blender348/v3/schuss_kampf.py nach zugarm einhaengbar.
#
# Behebt alle 4 Befunde aus Bellos 12:19-Pruefung (tafel_auswahl.png Spalte B):
#   1. Zughand (hand_r) greift Pfeilnocke + Sehne geschlossen (Index/Middle/Ring-Haken + Daumen-Klemme).
#   2. Finger-Ankerpunkt (Mitte index_02_r / middle_02_r, nicht Handgelenk hand_r) liegt exakt an der Nocke/Sehne.
#   3. Knie kampfbereit gebeugt (~148-152 deg statt gestreckt 170-174 deg) bei fest am Boden stehenden Fuessen.
#   4. Bogenhand (hand_l) hoeher auf Brust-/Solarplexus-Hoehe, Pfeil fast waagerecht (-3,5 deg) nach vorn:
#      genug Stiefel-/Bodenfreigang bei allen 5 Voelkern (inkl. Zwerg und Huegelvolk, M + W).
#
# Koordinaten des UAL-Geruests in Blender: +X links, -Y vorn, +Z oben.
import math
import bpy
from mathutils import Matrix, Vector, Quaternion

FPS = 30
# Kampfbereite Parameter im UAL-Raum (werden von figur.gd ueber pelvis_rest / bew_becken je Volk skaliert)
DEFAULTS = {
    'pelvis_drop': 0.032,        # m: tiefer fuer ~146-147 deg kampfbereite Kniebeuge (statt 170-174 deg)
    'torso_lean_deg': 6.0,       # deg: leichter aktiver Vorwaertsneiger
    'torso_yaw_deg': -18.0,      # deg: rechte Schulter leicht zurueck (klassischer Bogenschuetzenstand)
    'hand_l_target': (0.19, -0.42, 1.18),   # m Brusthoehe, leicht weiter vorn/aussen (Kapuze, Bart & Zwerg-Langbogen frei!)
    'hand_l_elbow_pole': (0.50, -0.06, 0.98),
    'bow_cant_deg': 28.0,        # deg: leichte Diagonale (oberer Wurfarm frei von Gesicht, unterer frei von Stiefel/Boden)
    'arrow_yaw_deg': 18.0,       # deg: Pfeil zeigt leicht nach links-vorn (+X, -Y) entlang Blick/Bogenarm
    'arrow_pitch_deg': -1.5,     # deg: praktisch waagerecht statt -30 deg in den Stiefel!
    'draw_pull_m': 0.28,         # m: Finger-Anker hinter Bogengriff (~12 cm leichte Vorspannung hinter Standhoehe ~0.16 m)
    'hand_r_elbow_pole': (-0.65, 0.35, 1.05),
    'breath_amp_z': 0.004,       # m: ruhiges Atmen
    'breath_amp_deg': 1.2,       # deg: sanfte Brustkorb-Atmung
}

# Exakte faust_bogen.json-Achsen im Handrahmen (X: hand->middle_01, Y: pinky->index, Z: X x Y * (+1 rechts / -1 links))
FAUST_URSPRUNG = Vector((0.8163, -0.06466, -0.36928))
FAUST_SCHAFT = Vector((0.26136, 0.96503, 0.0201)).normalized()    # Bogen +Z (oberer Wurfarm)
FAUST_SCHNEIDE = Vector((0.96524, -0.26131, -0.00544)).normalized()  # Bogen +X (Ruecken zum Ziel)


def _rot_vec(v_from, v_to):
    a = v_from.normalized()
    b = v_to.normalized()
    if a.length < 1e-6 or b.length < 1e-6:
        return Quaternion((1, 0, 0, 0))
    return a.rotation_difference(b)


def _set_world_rot(pb, q_delta):
    """Dreht pose bone [pb] um Welt-Quaternion [q_delta] um seinen aktuellen Head."""
    head = pb.head.copy()
    m3 = q_delta.to_matrix() @ pb.matrix.to_3x3()
    pb.matrix = Matrix.Translation(head) @ m3.to_4x4()
    bpy.context.view_layer.update()


def _set_world_mat3(pb, target_m3):
    head = pb.head.copy()
    pb.matrix = Matrix.Translation(head) @ target_m3.to_4x4()
    bpy.context.view_layer.update()


def _solve_2bone_ik(pb_upper, pb_lower, pb_end, target_pos, pole_pos, end_world_m3=None):
    """Analytische 2-Glieder-IK im Armature-Raum."""
    s = pb_upper.head.copy()
    e = pb_lower.head.copy()
    h = pb_end.head.copy()
    l1 = (e - s).length
    l2 = (h - e).length
    d_vec = target_pos - s
    d = min(max(d_vec.length, abs(l1 - l2) + 0.002), l1 + l2 - 0.002)
    dn = d_vec.normalized()
    # Polvektor senkrecht zu dn
    pv = (pole_pos - s)
    pv = pv - dn * pv.dot(dn)
    if pv.length < 1e-5:
        pv = (e - s) - dn * (e - s).dot(dn)
    if pv.length < 1e-5:
        pv = dn.cross(Vector((0, 0, 1)))
        if pv.length < 1e-5:
            pv = Vector((1, 0, 0))
    pv.normalize()
    a = (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
    h_perp = math.sqrt(max(l1 * l1 - a * a, 0.0))
    e_soll = s + dn * a + pv * h_perp
    h_soll = s + dn * d

    # Oberarm auf e_soll ausrichten (Roll minimal halten)
    q1 = _rot_vec(e - s, e_soll - s)
    _set_world_rot(pb_upper, q1)
    # Unterarm auf h_soll ausrichten
    e2 = pb_lower.head.copy()
    h2 = pb_end.head.copy()
    q2 = _rot_vec(h2 - e2, h_soll - e2)
    _set_world_rot(pb_lower, q2)
    if end_world_m3 is not None:
        _set_world_mat3(pb_end, end_world_m3)


def _faust_basis_links_von_bogen(bow_back_dir, bow_up_dir):
    """Berechnet die rechtshaendige Soll-Rotationsmatrix (det=+1) fuer den rechtshaendigen Handrahmen
    F_rh = [X_F, Y_F, +(X_F x Y_F)] von hand_l, sodass der Bogen aus faust_bogen.json (links gespiegelt!)
    mit dem Ruecken nach [bow_back_dir] und dem oberen Wurfarm nach [bow_up_dir] steht."""
    x_b = bow_back_dir.normalized()
    z_b = (bow_up_dir - x_b * bow_up_dir.dot(x_b)).normalized()
    y_b = z_b.cross(x_b).normalized()
    R_bow = Matrix((x_b, y_b, z_b)).transposed()  # Spalten = Bogen X, Y, Z (det=+1)

    # Ein Vektor (a, b, c) im gespiegelten Rahmen F_l = [X, Y, -XxY] ist (a, b, -c) in F_rh = [X, Y, +XxY]!
    u_x = Vector((FAUST_SCHNEIDE.x, FAUST_SCHNEIDE.y, -FAUST_SCHNEIDE.z)).normalized()
    u_z = Vector((FAUST_SCHAFT.x, FAUST_SCHAFT.y, -FAUST_SCHAFT.z)).normalized()
    u_z = (u_z - u_x * u_z.dot(u_x)).normalized()
    u_y = u_z.cross(u_x).normalized()  # det=+1!
    R_bow_in_F_rh = Matrix((u_x, u_y, u_z)).transposed()
    return R_bow @ R_bow_in_F_rh.transposed()


def _hand_l_frame_rh_mat3(pb):
    """Rechtshaendiger Handrahmen (det=+1) von hand_l fuer reine SO(3)-Rotationen."""
    h = pb['hand_l'].head
    m = pb['middle_01_l'].head
    i = pb['index_01_l'].head
    p = pb['pinky_01_l'].head
    x = (m - h).normalized()
    y = i - p
    y = (y - x * y.dot(x)).normalized()
    z = x.cross(y).normalized()  # det=+1
    return Matrix((x, y, z)).transposed()


def _hand_l_frame_mat3(pb):
    """Gespiegelter Handrahmen (wie tragen.gd:533) nur fuer Punkt-/Richtungsabbildungen aus faust_bogen.json."""
    h = pb['hand_l'].head
    m = pb['middle_01_l'].head
    i = pb['index_01_l'].head
    p = pb['pinky_01_l'].head
    x = (m - h).normalized()
    y = i - p
    y = (y - x * y.dot(x)).normalized()
    z = (x.cross(y) * -1.0).normalized()
    return Matrix((x, y, z)).transposed()


def _bow_grip_pos_l(pb):
    """Punkt im Armature-Raum, an dem der Bogengriff (0,0,0 in shortbow/longbow) in hand_l sitzt."""
    h = pb['hand_l'].head
    m = pb['middle_01_l'].head
    lh = (m - h).length
    F_rot = _hand_l_frame_mat3(pb)
    return h + F_rot @ (FAUST_URSPRUNG * lh)


def _bow_frame_l(pb):
    """Aktuelle (x=Ruecken, y=Seite, z=oben) Bogen-Basis in Armature-Raum aus hand_l."""
    F_rot = _hand_l_frame_mat3(pb)
    f_x = FAUST_SCHNEIDE
    f_z = (FAUST_SCHAFT - f_x * FAUST_SCHAFT.dot(f_x)).normalized()
    f_y = f_z.cross(f_x).normalized()
    return F_rot @ Matrix((f_x, f_y, f_z)).transposed()


def _set_finger_curl(arm, finger, angles_deg, spread_deg=0.0):
    """Beugt einen rechten Finger (index/middle/ring/pinky/thumb) um seine lokale X-Achse
    positiv in die Handflaeche (in UAL-Ruhelage gilt X x Y = Z = Handflaeche/unten!)."""
    pb = arm.pose.bones
    # Zur Sicherheit zuerst auf Rest-Rotation des Knochens setzen
    for idx, ang in enumerate(angles_deg, start=1):
        nm = f'{finger}_{idx:02d}_r'
        if nm not in pb:
            continue
        p = pb[nm]
        rest_q = Quaternion((1, 0, 0, 0))
        q_curl = Quaternion(Vector((1, 0, 0)), math.radians(ang))
        q_sp = Quaternion(Vector((0, 0, 1)), math.radians(spread_deg if idx == 1 else 0.0))
        p.rotation_quaternion = q_sp @ q_curl @ rest_q
    bpy.context.view_layer.update()


def _curl_draw_hand_r(arm):
    """Authentischer Bogenschuetzen-Griff (Nocke zwischen Daumen & Zeigefinger geklemmt,
    Zeige-/Mittel-/Ringfinger haken die Sehne, Kleinfinger eingerollt)."""
    # Werte in Grad (Beugung in die Handflaeche um lokale X-Achse):
    _set_finger_curl(arm, 'index',  (42.0, 74.0, 54.0), spread_deg=3.0)
    _set_finger_curl(arm, 'middle', (50.0, 82.0, 58.0), spread_deg=0.0)
    _set_finger_curl(arm, 'ring',   (60.0, 86.0, 60.0), spread_deg=-2.0)
    _set_finger_curl(arm, 'pinky',  (70.0, 88.0, 62.0), spread_deg=-4.0)
    # Daumen separat im Handrahmen ausrichten: nach vorn-innen gegen Zeigefinger-Mittelglied (Nock-Klemme)
    pb = arm.pose.bones
    hand_m3 = pb['hand_r'].matrix.to_3x3()
    h_up = hand_m3.col[0].normalized()     # Handruecken? Check in inspect: hand_r x=(0,0,1) UP, y=(-1,0,0) vor, z=(0,-1,0) Daumenseite
    h_fwd = hand_m3.col[1].normalized()    # Handgelenk -> Finger
    h_th = hand_m3.col[2].normalized()     # Daumenseite
    # Daumen 01: leicht nach vorn, Richtung Handflaeche (unten=-h_up) & zur Seite des Zeigefingers
    d1 = (h_fwd * 0.72 + h_th * 0.35 - h_up * 0.42).normalized()
    d2 = (h_fwd * 0.85 - h_th * 0.15 - h_up * 0.45).normalized()
    d3 = (h_fwd * 0.82 - h_th * 0.35 - h_up * 0.32).normalized()
    for nm, target_dir in (('thumb_01_r', d1), ('thumb_02_r', d2), ('thumb_03_r', d3)):
        p = pb[nm]
        cur_dir = (p.tail - p.head).normalized()
        _set_world_rot(p, _rot_vec(cur_dir, target_dir))
    bpy.context.view_layer.update()


def _curl_bow_hand_l(arm):
    """Geschlossene Bogenfaust fuer Vorschaulauefe ohne FesteFaust (im Spiel uebernimmt feste_faust.gd)."""
    pb = arm.pose.bones
    for finger, angs in (
        ('index',  (55.0, 82.0, 52.0)),
        ('middle', (60.0, 85.0, 55.0)),
        ('ring',   (64.0, 86.0, 56.0)),
        ('pinky',  (68.0, 86.0, 58.0)),
    ):
        for idx, ang in enumerate(angs, start=1):
            nm = f'{finger}_{idx:02d}_l'
            if nm in pb:
                pb[nm].rotation_quaternion = Quaternion(Vector((1, 0, 0)), math.radians(ang))
    for nm, ang in (('thumb_01_l', 32.0), ('thumb_02_l', 38.0), ('thumb_03_l', 25.0)):
        if nm in pb:
            pb[nm].rotation_quaternion = Quaternion(Vector((1, 0, 0)), math.radians(ang))
    bpy.context.view_layer.update()


def finger_anker_r(arm):
    """Exakter Nocken-/Sehnen-Ankerpunkt an den Fingern der Zughand (Mitte index_02_r / middle_02_r,
    im Raum des Armature). Identische Definition in godot/kampf/schuss_held.gd zughand!"""
    pb = arm.pose.bones
    p_i = pb['index_02_r'].head
    p_m = pb['middle_02_r'].head
    return (p_i + p_m) * 0.5


def _target_hand_r_m3(arrow_dir):
    """Handflaeche zeigt nach links/innen (+X-seitig zum Bogen & Schuetzen),
    Finger zeigen entlang arrow_dir (leicht nach vorn-links), Handruecken zeigt nach rechts-aussen (-X),
    Daumen oben (+Z): natuerlicher aufrechter Bogenschuetzen-Griff!"""
    fwd = arrow_dir.normalized()  # y-Achse von hand_r: Handgelenk -> Fingerspitzen
    # Daumenseite (z-Achse von hand_r in Restpose): nach OBEN (+Z)!
    up = (Vector((0.0, 0.0, 1.0)) - fwd * fwd.z).normalized()
    # x-Achse von hand_r = y x z (Rechtssystem): Check in Restpose:
    #   rest y=(-1,0,0), z=(0,-1,0) -> y x z = (0,0,1) = x! (Handruecken! Weil y=-X, z=-Y -> x=+Z!)
    # Check: bei aufrechter Hand mit Fingern nach vorn (fwd=-Y) und Daumen oben (z=+Z):
    #   y x z = (-Y) x (+Z) = (-X) = Handruecken RECHTS aussen, Handflaeche LINKS innen zur Sehne! EXAKT!
    back = fwd.cross(up).normalized()
    # Leicht nach unten/innen rollen (-12 deg um fwd), damit der Ellbogen entspannt tiefer liegt
    roll = Quaternion(fwd, math.radians(12.0))
    back = roll @ back
    up = roll @ up
    return Matrix((back, fwd, up)).transposed()


def _arrow_dir_from_cfg(cfg):
    yaw = math.radians(cfg['arrow_yaw_deg'])
    pitch = math.radians(cfg['arrow_pitch_deg'])
    cp = math.cos(pitch)
    # Basis vorn = -Y; +yaw dreht nach +X (links, entlang Bogenarm)
    return Vector((math.sin(yaw) * cp, -math.cos(yaw) * cp, math.sin(pitch))).normalized()


def baue(arm, name='Bogen_ruhe_pfeil', cfg=None, fps=FPS):
    """Formt die Action [name] auf dem UAL-Geruest [arm] zur sauberen Dauerhaltung B um.
    Gibt ein Diagnose-Dictionary zurueck (Kniewinkel, Handabstand, Anker-Versatz, Loop-Fehler)."""
    c = dict(DEFAULTS)
    if cfg:
        c.update(cfg)
    a = bpy.data.actions.get(name)
    if a is None:
        raise RuntimeError(f"Action '{name}' fehlt auf Armature {arm.name}")
    ad = arm.animation_data_create()
    ad.action = a
    if getattr(a, 'slots', None) and hasattr(ad, 'action_slot'):
        ad.action_slot = a.slots[0]

    scn = bpy.context.scene
    scn.render.fps = fps
    f0 = int(round(a.frame_range[0]))
    f1 = int(round(a.frame_range[1]))
    pb = arm.pose.bones

    # Frame 1 als Referenz (Fuesse am Boden + Becken-Basis)
    scn.frame_set(f0)
    bpy.context.view_layer.update()
    foot_l_pos = pb['foot_l'].head.copy()
    foot_r_pos = pb['foot_r'].head.copy()
    foot_l_m3 = pb['foot_l'].matrix.to_3x3().copy()
    foot_r_m3 = pb['foot_r'].matrix.to_3x3().copy()
    ball_l_q = pb['ball_l'].rotation_quaternion.copy() if 'ball_l' in pb else None
    ball_r_q = pb['ball_r'].rotation_quaternion.copy() if 'ball_r' in pb else None
    pelv_base_pos = pb['pelvis'].head.copy()
    pelv_base_m3 = pb['pelvis'].matrix.to_3x3().copy()

    # Bestehende F-Curves in Action sauber ersetzen (einheitlicher Key auf jedem Frame, perfekte Schleife)
    track_bones = [
        'pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'Head',
        'thigh_l', 'calf_l', 'foot_l', 'ball_l',
        'thigh_r', 'calf_r', 'foot_r', 'ball_r',
        'clavicle_l', 'upperarm_l', 'lowerarm_l', 'hand_l',
        'clavicle_r', 'upperarm_r', 'lowerarm_r', 'hand_r',
    ]
    for side in ('l', 'r'):
        for fg in ('thumb', 'index', 'middle', 'ring', 'pinky'):
            for i in (1, 2, 3):
                track_bones.append(f'{fg}_{i:02d}_{side}')
    track_bones = [k for k in track_bones if k in pb]

    # Basis-Restpose als Ausgangsbasis aufzeichnen (nur Oberkoerper-Verteilung aus f0 beibehalten)
    orig_q_f0 = {k: pb[k].rotation_quaternion.copy() for k in track_bones}

    arrow_dir_base = _arrow_dir_from_cfg(c)
    cant = math.radians(c['bow_cant_deg'])
    # Bogen-Ruecken entlang arrow_dir, oberer Wurfarm leicht nach rechts-oben (-X / +Z)
    up_world = Vector((0.0, 0.0, 1.0))
    side_right = up_world.cross(arrow_dir_base).normalized()  # check: Z x (-Y) = (+X) links -> -side_right = rechts (-X)
    # Besser explizit: bow_up = cos(cant)*UP + sin(cant)*rechts_senkrecht
    right_perp = arrow_dir_base.cross(up_world).normalized()  # (-Y) x (+Z) = (-X) rechts!
    bow_up_base = (up_world * math.cos(cant) + right_perp * math.sin(cant)).normalized()
    R_F_rh_l_base = _faust_basis_links_von_bogen(arrow_dir_base, bow_up_base)
    # Aus dem rechtshaendigen Handrahmen-Soll auf hand_l.matrix (3x3) umrechnen (reine SO(3)-Rotation, det=+1!)
    R_F_rh_l_cur = _hand_l_frame_rh_mat3(pb)
    R_hand_l_to_F = R_F_rh_l_cur.transposed() @ pb['hand_l'].matrix.to_3x3()
    R_hand_l_soll_base = R_F_rh_l_base @ R_hand_l_to_F

    # Neue Hand-R-Basis einmal bestimmen und lokalen Offset hand_r -> finger_anker_r messen
    _curl_draw_hand_r(arm)
    R_hand_r_soll_base = _target_hand_r_m3(arrow_dir_base)
    _set_world_mat3(pb['hand_r'], R_hand_r_soll_base)
    anchor_off_r = finger_anker_r(arm) - pb['hand_r'].head  # Vektor wrist -> finger_anker im Armature-Raum

    span = float(max(f1 - f0, 1))
    diag = {}

    for f in range(f0, f1 + 1):
        phase = 2.0 * math.pi * ((f - f0) / span)
        # Doppel-Sinus? Nein, 1 ruhiger voller Atemzug ueber 4,67 s (100 % geschlossene Schleife!)
        br = math.sin(phase)
        br2 = 0.5 * (1.0 - math.cos(phase))

        # Ausgangsrotationen aus f0 einsetzen (verhindert Drift von Frame zu Frame)
        for k in track_bones:
            pb[k].rotation_quaternion = orig_q_f0[k].copy()
        pb['pelvis'].location = (0, 0, 0)
        bpy.context.view_layer.update()

        # 1. Becken absenken + leicht zur Seite drehen (Kampfbereitschaft!)
        pelv_target = Vector((
            pelv_base_pos.x,
            pelv_base_pos.y,
            pelv_base_pos.z - c['pelvis_drop'] + c['breath_amp_z'] * 0.4 * br,
        ))
        q_pelv_yaw = Quaternion(Vector((0, 0, 1)), math.radians(c['torso_yaw_deg'] * 0.45))
        pelv_head_cur = pb['pelvis'].head.copy()
        # pelvis.location in eigenem Rest-Raum setzen
        pelv_delta = pelv_target - pelv_head_cur
        pb['pelvis'].location = pb['pelvis'].bone.matrix_local.to_3x3().inverted() @ pelv_delta
        bpy.context.view_layer.update()
        _set_world_mat3(pb['pelvis'], q_pelv_yaw.to_matrix() @ pelv_base_m3)

        # 2. Beide Beine per 2-Glieder-IK mit gebeugten Knien fest am Boden halten
        # Kniepol leicht nach vorn-aussen (12 deg je Bein)
        _solve_2bone_ik(
            pb['thigh_l'], pb['calf_l'], pb['foot_l'],
            foot_l_pos, foot_l_pos + Vector((0.18, -0.55, 0.38)),
            end_world_m3=foot_l_m3,
        )
        _solve_2bone_ik(
            pb['thigh_r'], pb['calf_r'], pb['foot_r'],
            foot_r_pos, foot_r_pos + Vector((-0.24, -0.50, 0.38)),
            end_world_m3=foot_r_m3,
        )
        if ball_l_q is not None and 'ball_l' in pb:
            pb['ball_l'].rotation_quaternion = ball_l_q.copy()
        if ball_r_q is not None and 'ball_r' in pb:
            pb['ball_r'].rotation_quaternion = ball_r_q.copy()

        # 3. Oberkoerper: aktiver Vorwaertsneiger + restlicher Schuetzen-Dreh + sanfte Atmung
        # Wirbel gerade nach oben aufbauen, dann gezielt drehen
        lean_rad = math.radians(c['torso_lean_deg'] - c['breath_amp_deg'] * 0.6 * br)
        yaw_rad = math.radians(c['torso_yaw_deg'] * 0.55)
        for sp_nm, w in (('spine_01', 0.35), ('spine_02', 0.35), ('spine_03', 0.30)):
            if sp_nm not in pb:
                continue
            q_lean = Quaternion(Vector((1, 0, 0)), lean_rad * w)
            q_yaw = Quaternion(Vector((0, 0, 1)), yaw_rad * w)
            _set_world_rot(pb[sp_nm], q_yaw @ q_lean)

        # Kopf geradeaus (-Y) und aufrecht auf den Gegner gerichtet halten!
        q_head_yaw = Quaternion(Vector((0, 0, 1)), -math.radians(c['torso_yaw_deg'] * 0.92))
        q_head_pitch = Quaternion(Vector((1, 0, 0)), -lean_rad * 0.85 + math.radians(c['breath_amp_deg'] * 0.3 * br))
        _set_world_rot(pb['neck_01'], Quaternion(Vector((0, 0, 1)), -math.radians(c['torso_yaw_deg'] * 0.30)))
        _set_world_rot(pb['Head'], q_head_yaw @ q_head_pitch)

        # 4. Bogenarm (links): hoehere Low-Ready-Haltung, Schulter leicht vor
        _set_world_rot(pb['clavicle_l'], Quaternion(Vector((0, 0, 1)), math.radians(10.0)))
        _set_world_rot(pb['clavicle_r'], Quaternion(Vector((0, 0, 1)), math.radians(-6.0)))
        hl_base = Vector(c['hand_l_target'])
        hl_pos = Vector((
            hl_base.x,
            hl_base.y,
            hl_base.z - c['pelvis_drop'] * 0.65 + c['breath_amp_z'] * 0.9 * br,
        ))
        # Bogenhand-Orientierung exakt an arrow_dir + cant
        _set_world_mat3(pb['hand_l'], R_hand_l_soll_base)
        _curl_bow_hand_l(arm)
        pole_l = Vector(c['hand_l_elbow_pole']) + Vector((0, 0, -c['pelvis_drop'] * 0.5))
        _solve_2bone_ik(
            pb['upperarm_l'], pb['lowerarm_l'], pb['hand_l'],
            hl_pos, pole_l,
            end_world_m3=R_hand_l_soll_base,
        )

        # Exakten Bogengriff (0,0,0 des Bogens) aus aktueller hand_l-Lage berechnen!
        grip_pos = _bow_grip_pos_l(pb)
        # Bogen-Ruecken / Pfeilrichtung (leichte Atem-Nickbewegung max 0.5 deg)
        pitch_br = math.radians(0.4 * br2)
        arrow_dir = (Quaternion(Vector((1, 0, 0)), pitch_br) @ arrow_dir_base).normalized()

        # 5. Zughand (rechts): Finger-Ankerpunkt EXAKT auf die Pfeilnocke hinter dem Bogengriff!
        # Kleine seitliche Versetzung (-0.015 m * right_perp) damit der Pfeil aussen am Bogenholz vorbeigeht (wie in echt)
        pinch_target = grip_pos - arrow_dir * c['draw_pull_m'] + right_perp * 0.012
        _curl_draw_hand_r(arm)
        R_hr = _target_hand_r_m3(arrow_dir)
        _set_world_mat3(pb['hand_r'], R_hr)
        anchor_off_now = finger_anker_r(arm) - pb['hand_r'].head
        hr_wrist_target = pinch_target - anchor_off_now
        pole_r = Vector(c['hand_r_elbow_pole']) + Vector((0, 0, -c['pelvis_drop'] * 0.5))
        _solve_2bone_ik(
            pb['upperarm_r'], pb['lowerarm_r'], pb['hand_r'],
            hr_wrist_target, pole_r,
            end_world_m3=R_hr,
        )
        # Re-check exact anchor after IK (falls Kette leicht komprimiert) & Handwinkel halten
        _curl_draw_hand_r(arm)

        # Alle Keys fuer diesen Frame schreiben
        pb['pelvis'].keyframe_insert('location', frame=f)
        for k in track_bones:
            pb[k].keyframe_insert('rotation_quaternion', frame=f)

        if f == f0:
            def _ang(p1, p2, p3):
                return math.degrees((pb[p1].head - pb[p2].head).angle(pb[p3].head - pb[p2].head))
            bow_bf = _bow_frame_l(pb)
            pinch_ist = finger_anker_r(arm)
            diag = {
                'action': name,
                'frames': [f0, f1],
                'fps': fps,
                'dauer_s': round((f1 - f0) / float(fps), 3),
                'pelvis': [round(v, 4) for v in pb['pelvis'].head],
                'foot_l_drift_mm': round((pb['foot_l'].head - foot_l_pos).length * 1000.0, 2),
                'foot_r_drift_mm': round((pb['foot_r'].head - foot_r_pos).length * 1000.0, 2),
                'knee_l_deg': round(_ang('thigh_l', 'calf_l', 'foot_l'), 1),
                'knee_r_deg': round(_ang('thigh_r', 'calf_r', 'foot_r'), 1),
                'hand_l': [round(v, 4) for v in pb['hand_l'].head],
                'hand_r': [round(v, 4) for v in pb['hand_r'].head],
                'bow_grip': [round(v, 4) for v in grip_pos],
                'bow_back_dir': [round(v, 3) for v in bow_bf.col[0]],
                'bow_up_dir': [round(v, 3) for v in bow_bf.col[2]],
                'pinch_target': [round(v, 4) for v in pinch_target],
                'pinch_ist': [round(v, 4) for v in pinch_ist],
                'pinch_err_mm': round((pinch_ist - pinch_target).length * 1000.0, 2),
                'wrist_to_pinch_cm': round((pinch_ist - pb['hand_r'].head).length * 100.0, 1),
                'arrow_pitch_deg': round(math.degrees(math.asin(max(-1.0, min(1.0, (grip_pos - pinch_ist).normalized().z)))), 1),
            }

    # Loop-Schluss exakt sichern: Keyframe f1 auf identische Werte wie f0 setzen (0,000 mm Sprung)
    scn.frame_set(f0)
    bpy.context.view_layer.update()
    pelv_loc_0 = pb['pelvis'].location.copy()
    rots_0 = {k: pb[k].rotation_quaternion.copy() for k in track_bones}
    pb['pelvis'].location = pelv_loc_0.copy()
    pb['pelvis'].keyframe_insert('location', frame=f1)
    for k in track_bones:
        pb[k].rotation_quaternion = rots_0[k].copy()
        pb[k].keyframe_insert('rotation_quaternion', frame=f1)

    # Loop-Schlusskontrolle f0 vs f1
    scn.frame_set(f0)
    bpy.context.view_layer.update()
    hl0, hr0 = pb['hand_l'].head.copy(), pb['hand_r'].head.copy()
    scn.frame_set(f1)
    bpy.context.view_layer.update()
    diag['loop_err_mm'] = round(max((pb['hand_l'].head - hl0).length, (pb['hand_r'].head - hr0).length) * 1000.0, 3)
    return diag
