# 348.7 (Jerry): Goblin aus dem Mensch-Grundmodell (Modellregel 4, Arbeitsteilung 2): v3/held3.py baut Körper, Hände und
# Gelenke (schlank, kahl, Haut der Art), dieses Skript macht daraus den Goblin wie Doll.kt (108 cm, 4,2 Köpfe, Beine 0,42,
# Arme 1,16, Hände und Füße 1,3, Kopf nach Doll.goblinHead/goblinFace, barfuß, Lendentuch), legt die Ausrüstung der drei
# Kits aus MonsterKit.kt an (Wams, Fell, Kappe, Helm; Waffen als eigene .glb, Modellregel 4) und lässt v3/rig.py Skelett,
# Gewichte und Bewegungen machen.
# Aufruf: OUT=<ordner> [ART=goblin|goblin_archer] [KIT=…] python -I goblin.py  ->  <OUT>/<art>-<kit>.glb, <art>-info.json
# (Goblin-Späher: ART=goblin_archer, Kits kapuze|kappe|fell nach LISTE-FIGUREN „Goblin-Späher“, Kurzbogen links)
# (python = Blender als Modul wie im Workflow; held3.py und rig.py laufen je Kit in <OUT>/_goblin-<kit>/ mit eigener leute.json)
import os, sys, json, shutil, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glbquat import quat_stetig

HERE = os.path.dirname(os.path.abspath(__file__))
V3 = os.environ.get('V3', os.path.join(HERE, 'v3'))
# 348.12 (Chef 26.10., 11:33): Probe Goblin aufs CC0-Gerüst (v3/geruest.py, Tom): GERUEST=cc0 nimmt Knochen und Bewegungen aus
# Quaternius' Universal Animation Library; Stehen aus Sword_Idle (kampfbereit statt Lauer), Gehen aus Crouch_Fwd_Loop (geduckt)
GERUEST = os.environ.get('GERUEST', 'eigen')
CC0_RUHE, CC0_GEH = os.environ.get('CC0_RUHE', 'Sword_Idle'), os.environ.get('CC0_GEH', 'Crouch_Fwd_Loop')
CC0_HIEB = os.environ.get('CC0_HIEB', '')     # Runde 3: Goblin_Hieb aus ual_lauer.py
OUT = os.environ.get('OUT', os.path.join(HERE, 'out'))

# Kits wie MonsterKits "goblin" (Saat 0, 4, 8: Kit = Saat mod 3, Haut = Saat / 3 mod 4, Größe MonsterKits.size 0,91–1,09)
KITS = {
    # Krummsäbel, Rundschild, Lederwams, Fell (crude, pelt)
    # Runde 6 (Prüfer Runde 5: Schild-Goblin steht aufrecht; Diogenes: Helm-Goblin 110–115 % statt höchstens 109 %; der zweite
    # grünlicher als die anderen): vor = Rumpf weiter vorgebeugt (Grad), Helm-Goblin kleiner, Haut des zweiten weniger grün
    # Runde 2 (Prüfer Runde 1: heller und gelber als alt, alle drei gleich): dunkler, weniger gelb, deutlicher verschieden
    # Runde 5c (Prüfer 5b: mittleres Oliv, nicht dunkel; der zweite zu grün): alle dunkler, Abstand im Farbton kleiner
    # Runde 5 (Prüfer Runde 4: Farben einheitlicher als alt, das Dunkelgrün des zweiten fehlt; Liste 348.11 b: schlank, mittel,
    # kräftig): Haut im Farbton verschieden wie Doll 0x5E6838/0x4E5C32/0x6C683C, aber dunkler (Leitbild: nie heller als alt)
    'leder': dict(haut=0x363E24, wams=True, fell=True, kopf=None, groesse=1.0, statur='mittel', vor=14, waffen=['scimitar-rost', 'round_shield-grob']),
    # Handbeil, Lederwams, Lederkappe, Fell
    'kappe': dict(haut=0x363A26, wams=True, fell=True, kopf='kappe', groesse=0.95, statur='schlank', vor=8, waffen=['handaxe-rost']),
    # Krummsäbel und Dolch, Helm, nackter Oberkörper
    'helm': dict(haut=0x423E26, wams=False, fell=False, kopf='helm', groesse=1.01, statur='kraeftig', vor=8, arm_l='(78, 55, 20)', waffen=['scimitar-rost', 'dagger-rost']),
}
# 348.7 Goblin-Späher (MonsterKits goblin_archer, Liste „Goblin-Späher“): Körper und Kopf wie der Goblin, drei Kits am Umriss
# verschieden: Lederwams und Kapuze; Lederkappe und Fellumhang; Lederwams und Fellumhang; Kurzbogen in der linken Hand
SPAEHER = {
    'kapuze': dict(haut=0x3A4026, wams=True, fell=False, kopf='kapuze', groesse=0.97, statur='schlank', waffen=['', 'shortbow'], wams_rgb=0x4A3626),
    # Runde 3c (Diogenes 3a, 3b: Gesichtshaut der Mitte 27–39 % satter als alt): stumpfer
    'kappe': dict(haut=0x363A2C, wams=False, fell=True, kopf='kappe', groesse=1.0, statur='mittel', waffen=['', 'shortbow']),
    'fell': dict(haut=0x3E3C26, wams=True, fell=True, kopf=None, groesse=1.04, statur='kraeftig', waffen=['', 'shortbow'], wams_rgb=0x4A3626),
}
# 348.7 Goblin-Schamane (MonsterKits goblin_shaman, Liste „Goblin-Schamane“): Körper und Kopf wie der Goblin, gehörnter
# Tierschädel als Kappe, Gesicht wie ein Totenschädel bemalt (Augenhöhlen rußschwarz, Blutstreifen über die Nase), Knochenkette,
# Augen grün glühend; drei Kits am Umriss verschieden: rußschwarze Robe; Fellumhang; beides. Stab mit Schädel in der rechten Hand
SCHAMANE = {
    # Runde 2 (aufrecht, Tierschädel mit Hörnern bis 127 cm, Liste 98–118): kleiner, mit den Hörnern 108–116 cm
    # Runde 1b (Prüfer 1a: Robe dunkelbraungrau, nicht rußschwarz): schwärzer
    'robe': dict(haut=0x363E24, wams=True, fell=False, robe=True, kopf='schaedel', groesse=0.88, statur='schlank', waffen=['', 'staff-schamane'], wams_rgb=0x120E0C),
    'fell': dict(haut=0x323C24, wams=False, fell=True, robe=False, kopf='schaedel', groesse=0.92, statur='mittel', waffen=['', 'staff-schamane']),
    'beides': dict(haut=0x423E26, wams=True, fell=True, robe=True, kopf='schaedel', groesse=0.94, statur='kraeftig', waffen=['', 'staff-schamane'], wams_rgb=0x120E0C),
}
# 348.7 Kobold (MonsterKits kobold, Liste „Kobold“): 72–88 cm, Kopf wie ein kleiner Drache (Doll.koboldHead: lange Schnauze,
# offener Kiefer mit Nadelzähnen, zwei Hörner nach hinten, Kragen hinter dem Kiefer, Stachelkamm, Schlitzaugen gedämpft orange),
# dicker Schwanz bis zum Boden, Schuppen rostrot, ocker, ziegel- oder umbrabraun mit hellem Bauch; tiefer geduckt als der Goblin.
# Kits: Speer und Lederkappe; Speer und Schild aus Brettern; Dolch und Fellumhang. Farben dunkler als Doll (Leitbild: nie heller)
# Runde 1d (Prüfer 1c: Rot links satter und heller als alt, Mitte khaki heller als alt): dunkler, weniger satt
# Runde 2 (Sokrates, billigen/3487-kobold-r1 (d): Mitte rostbraun statt khaki, heller als alt): Mitte ziegelbraun, dunkler
KOBOLD = {
    'kappe': dict(haut=0x342018, bauch=0x5C4434, wams=False, fell=False, kopf='kappe', groesse=0.95, statur='mittel', waffen=['spear-rost', '']),
    'schild': dict(haut=0x382614, bauch=0x584634, wams=False, fell=False, kopf=None, groesse=0.9, statur='schlank', waffen=['spear-rost', 'round_shield-grob']),
    'fell': dict(haut=0x2E2018, bauch=0x544436, wams=False, fell=True, kopf=None, groesse=0.98, statur='kraeftig', waffen=['dagger-kobold', '']),
    # Runde 3 (Prüfer 2c: Haut von 3 grauer als 1 und 2; Dolch wie eine Gabel): Umbra wärmer, eigenes Schlachtmesser (waffen.py)
    # Runde 3b (Prüfer 3a: heller und oranger als alt; gemessen im Spielbild ohne Tusche: neu Helligkeit 77–88, Farbton 24–36°,
    # alt 48–62, 9–19°): Schuppen und Bauch dunkler und röter
    # Runde 3c (Prüfer 3b: alle drei gleiches Karmin, kein heller Bauch): rostrot, dunkles Ocker, Umbra (Liste) bei gleicher
    # Helligkeit; der Bauch heller und weiter um die Flanken
    # Runde 3d (Prüfer 3c: Kit 1 gesättigter als alt, 0,59 zu 0,23–0,27): Rostrot gedämpft (Sättigung 0,70 → 0,45)
    # Runde 3e (Prüfer 3d: rosa-mauve, heller als alt 0,40 zu 0,31): dunkler, weniger Blau
}
# 348.12 Grak (Archiv 27.10., 17:57: Grak aufs CC0-Gerüst; MonsterKits hobgoblin_captain, Liste „Grak“, Doll HOBGOBLIN): 186 cm,
# 7,2 Köpfe, Hände 1,08; Kopf nach Doll.hobgoblinHead/Face (breit und flach, schwere Stirn, platte Nase, spitze Ohren, lange
# Hauer, kahl bis auf den Kriegerzopf, bernsteinfarbene Augen, schwarze Kriegsbemalung über den Augen, Narbe); dunkelroter
# Steppmantel (Doll coatMat), dunkle Hose, schwarze Stiefel, Halbplatte mit Schulterstücken, roter Hauptmannsumhang, kein Helm;
# Großaxt in beiden Händen. Haut dunkler als Doll 0x8A3E28 (Leitbild: nie heller als alt)
# Kobold-Entwürfe ohne Echse (Chef 10.12., 13:35 über Sokrates: keine D&D-Bezüge, erst sehen): ENTWURF=sage|moos baut auf
# demselben Körper mit denselben Kits, Waffen und Bewegungen einen anderen Kopf, andere Haut und Kleidung; ohne ENTWURF wie bisher
# sage: verwilderter Hausgeist, hager, graue runzlige Haut, altes Gesicht, verfilzter Bart, zerlumpter Bauernkittel
# moos: Moosmann, dürr wie Reisig, Haut wie Rinde, Moos und Flechten am Leib, glanzlose Augen
ENTWURF = os.environ.get('ENTWURF', '')
KOBOLD_SAGE = {
    'kappe': dict(haut=0x5E5544, wams=True, wams_rgb=0x2A241E, fell=False, kopf=None, groesse=0.95, statur='schlank', waffen=['spear-rost', '']),
    'schild': dict(haut=0x565040, wams=True, wams_rgb=0x2C3026, fell=False, kopf=None, groesse=0.9, statur='schlank', waffen=['spear-rost', 'round_shield-grob']),
    'fell': dict(haut=0x625846, wams=True, wams_rgb=0x3A261C, fell=False, kopf=None, groesse=0.98, statur='mittel', waffen=['dagger-kobold', '']),
}
KOBOLD_MOOS = {
    'kappe': dict(haut=0x33291F, wams=False, fell=True, kopf=None, groesse=0.95, statur='schlank', waffen=['spear-rost', '']),
    'schild': dict(haut=0x382E20, wams=False, fell=True, kopf=None, groesse=0.9, statur='schlank', waffen=['spear-rost', 'round_shield-grob']),
    'fell': dict(haut=0x2F281F, wams=False, fell=True, kopf=None, groesse=0.98, statur='schlank', waffen=['dagger-kobold', '']),
}
GRAK_KIT = {
    # Runde 2 (Prüfer r1: der Steppmantel rostorange statt dunkelrot): Rot zum Karmin hin (Farbton 5° → 348°, gleiche Helligkeit)
    'hauptmann': dict(haut=0x6A3220, wams=True, wams_rgb=0x4A1620, fell=False, kopf=None, groesse=1.0, statur='kraeftig', vor=0,
                      waffen=['greataxe-grak', ''], umhang='5A1612', hose='2A2622', aermel='4A1620'),
}
ART = os.environ.get('ART', 'goblin')
ARTEN = {'goblin': KITS, 'goblin_archer': SPAEHER, 'goblin_shaman': SCHAMANE, 'kobold': {'sage': KOBOLD_SAGE, 'moos': KOBOLD_MOOS}.get(ENTWURF, KOBOLD), 'hobgoblin_captain': GRAK_KIT}
KOB = ART == 'kobold'
ECHSE, SAGE, MOOS = KOB and not ENTWURF, KOB and ENTWURF == 'sage', KOB and ENTWURF == 'moos'
GRAK = ART == 'hobgoblin_captain'
# Kobold-Unterkiefer (Doll-Kopfraum y, z): Gelenk unter dem Auge, Richtung 28° unter der Waagerechten
KG, KR = (-0.12, 0.0), (-0.34, 0.94)   # Runde 1e (Prüfer 1d: Grinsen wie ein Joker): 20° statt 28°
H_GOB = 80.0 if KOB else (186.0 if GRAK else 108.0)     # Doll: goblin -> 108 cm, kobold -> 80 cm, hobgoblin -> 186 cm
HEADS = float(os.environ.get('KKOEPFE', '3.6')) if KOB and ENTWURF else 3.2 if KOB else (7.2 if GRAK else 4.2)        # Kopflängen wie Doll (Runde 4, Chef 21:12: Kopf 1:1 nach der Vorlage; Runde 2/3 hatten 3,6)
# Kobold Runde 2 (Sokrates (a): Kopf nicht groß, Beine nicht kurz, nackte dürre Menschenkörper): Kopf 1/3,2 statt 1/3,7,
# Beine 0,5 statt 0,62, Rumpf um 1,25 kräftiger (held3 BW), das Lendentuch zurück (Abschnitt 5)
# Gang (rig.py): flink, geduckt, die langen Arme schwingen (FoeArt: „stooped and springing“)
GANG = dict(takt=24, schritt=1.0, knie=1.3, arm=1.3, vor=10)


# Lauer (in rig.py eingesetzt; dort: PB, rot_world, rot_world2, X, Y, Zx). Vorbeugen = +X am Rumpf, Bein und Arm nach vorn = −X,
# Y: + nach rechts (rechts ist x < 0). Der Rumpf neigt 40° (Runde 3, Prüfer Runde 2: „kaum vorgebeugt“), die Arme gleichen das
# aus und heben die Unterarme vor die Brust (freie Hand nicht mehr auf Schritthöhe).
LAUER = '''
def pose_lauer(ph):
    br = math.sin(2 * math.pi * ph)
    for s, sd in (('R', 1), ('L', -1)):
        PB['hip%s-thigh%s' % (s, s)].rotation_quaternion = rot_world2('hip%s-thigh%s' % (s, s), [(X, -(40 + 1.5 * br)), (Y, sd * 9)])
        PB['knee%s-calf%s' % (s, s)].rotation_quaternion = rot_world('knee%s-calf%s' % (s, s), X, 68 + 3 * br)
        for b in ('ankle%s-heel%s' % (s, s), 'ankle%s-ball%s' % (s, s)):
            PB[b].rotation_quaternion = rot_world(b, X, -(28 + 1.5 * br))
        up, el, sp = (75, 85, 14) if s == 'R' else ARM_L
        PB['sh%s-up%s' % (s, s)].rotation_quaternion = rot_world2('sh%s-up%s' % (s, s), [(X, -(up + 2 * br)), (Y, sd * sp)])
        PB['el%s-fo%s' % (s, s)].rotation_quaternion = rot_world('el%s-fo%s' % (s, s), X, -el)
    PB['pelvis-waist'].rotation_quaternion = rot_world('pelvis-waist', X, 28 + VOR + 0.6 * br)
    PB['belly-chest'].rotation_quaternion = rot_world('belly-chest', X, 12 + 1.2 * br)
    PB['chestTop-neck'].rotation_quaternion = rot_world('chestTop-neck', X, -16)
    PB['neck-neckTop'].rotation_quaternion = rot_world2('neck-neckTop', [(X, -20 - 0.8 * br), (Zx, 4 * math.sin(2 * math.pi * ph))])
'''


def treiber():
    py = sys.executable
    KITS = ARTEN[ART]
    os.makedirs(OUT, exist_ok=True)
    kits = [os.environ['KIT']] if os.environ.get('KIT') else list(KITS)
    info = {}
    for kit in kits:
        k = KITS[kit]
        T = os.path.join(OUT, '_%s-%s' % (ART, kit))
        shutil.rmtree(T, ignore_errors=True); os.makedirs(T)
        for f in ('held3.py', 'rig.py') + (('geruest.py',) if GERUEST == 'cc0' else ()):
            shutil.copy(os.path.join(V3, f), T)
        # Cäsar 12.12. (Teil B): held3.py holt die UV-Kugeln aus uvkugel.py neben sich
        shutil.copy(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'uvkugel.py'), T)
        if GERUEST == 'cc0':
            # 348.12 Runde 2 (Chef 16:21 „cc0 nochmal“; Prüfer Runde 1: aufrecht, X-Beine, Arme hängen): die Ruhe der Leute zieht Arme
            # und Beine zu unserer Ruhelage zurück und richtet den Rumpf auf; der Goblin behält Spreizung und Vorneigung der Quelle
            gp = os.path.join(T, 'geruest.py'); g = open(gp).read()
            a_ = "STEHEN = dict(gerade=True, eng_arm=0.65, eng_bein=0.55, vor=0.35, schulter=0.3)"
            assert g.count(a_) == 1, 'geruest.py: STEHEN nicht gefunden'
            g = g.replace(a_, "STEHEN = dict(eng_arm=%s, eng_bein=%s, vor=%s, schulter=0.3)" % (
                os.environ.get('CC0_ENG_ARM', '0'), os.environ.get('CC0_ENG_BEIN', '0'), os.environ.get('CC0_VOR', '1.0')))
            # Runde 3 (Chef 20:29 „cc0 Gehen nachbessern“): der Gang (ual_lauer.py Goblin_Pirsch_Loop) trägt den Oberkörper der Lauer;
            # die Leute-Werte des Gehens (Rumpf halb aufgerichtet, Arme zur Ruhe) zögen ihn wieder auseinander; Hieb (Goblin_Hieb)
            # wie das Stehen
            if GRAK:
                # Runde 2c (Prüfer Probe 2: beim Aufschlag ein rotes Dreieck quer vor der Brust): der Umhang nahm auf der Unterlage bis
                # 10 cm unter der Schulter Armgewichte und zog mit dem Arm nach vorn; bei Grak nur über der Schulter
                a_ = "TEILM.get('TEIL_schale', Z0), UM_NAH, UM_ARM)"
                assert g.count(a_) == 1, 'geruest.py: Umhang geändert'
                g = g.replace(a_, "TEILM.get('TEIL_schale', Z0), UM_NAH, -0.06)")
            if KOB:
                # Runde 2b (Prüfer Probe 1: beim Hieb zieht das Fell mit dem Arm): gemessen nahm das Lendentuch 6–7 % Unterarm (die Hand
                # hängt in der Ruhelage an der Hüfte) und verzog sich im Hieb um 19–22 cm; Lendentuch, Wams, Gürtel ohne Armgewichte
                a_ = "    M /= np.maximum(M.sum(1, keepdims=True), 1e-9)\n"
                assert g.count(a_) == 1, 'geruest.py: Glätten geändert'
                g = g.replace(a_, a_ + "    if 'teil' in me.attributes and os.path.exists(OUT + '/teile.json'):\n"
                              "        tn_ = json.load(open(OUT + '/teile.json')); tl_ = np.zeros(len(me.vertices), np.int32); me.attributes['teil'].data.foreach_get('value', tl_)\n"
                              "        lo_ = np.isin(tl_, [tn_.index(x) for x in ('loin', 'tabard', 'belt') if x in tn_])\n"
                              "        am_ = np.array([n.startswith(('upperarm', 'lowerarm', 'hand')) for n in NG])\n"
                              "        M[np.ix_(lo_, am_)] = 0.0; M[lo_ & (M.sum(1) < 1e-6), gi['pelvis']] = 1.0\n"
                              "        M /= np.maximum(M.sum(1, keepdims=True), 1e-9); print('KOBOLD LENDENTUCH ohne Arm', int(lo_.sum()))\n")
            a_ = "GEHEN = dict(eng_arm=0.45, vor=0.5, schulter=0.3)"
            assert g.count(a_) == 1, 'geruest.py: GEHEN nicht gefunden'
            g = g.replace(a_, "GEHEN = dict(eng_arm=0, vor=1.0, schulter=0.3)")
            a_ = "('Gehen', LP.get('geh', 'Walk_Loop'), dict(GEHEN, takt=takt, schritt=schritt, mitschwung=mit))]"
            assert g.count(a_) == 1, 'geruest.py: leute_liste geändert'
            g = g.replace(a_, a_ + " + ([('Hieb', LP['hieb'], STEHEN)] if LP.get('hieb') else [])")
            # Runde 3 (Prüfer Probe r3a: Grak beim Aufschlag rotes Dreieck und graue Sichel quer vor der Brust, Kobolde schwarze Keile mit
            # dem Arm; gemessen im fertigen Gerüst: nach dem Glätten trägt eine Ecke bis 11 Knochen, 470 Ecken über 4, an der linken Brust
            # 10 % rechter Unterarm; das GLB und Godot nehmen je Ecke nur die 4 größten, bis 9 cm anders als in Blender): vor der Ausgabe
            # Armgewichte nur, wo die Ecke nahe am Arm liegt (ARM_NAH m vom Glied in der Ruhelage; der Umhang nie: 22 Ecken an der
            # Schulter nahmen den Oberarm, beim Ausholen ein roter Zacken über der Schulter), dann die 4 größten, auf 1
            a_ = "    # ---------------------------------------------------------------- Ausgabe in Metern (Modellregel 1)\n"
            assert g.count(a_) == 1, 'geruest.py: Ausgabe geändert'
            g = g.replace(a_, "    ARM_NAH = {'upperarm': 0.11, 'lowerarm': 0.10, 'hand': 0.10}\n"
                          "    um_ = np.zeros(len(held.data.vertices), bool)\n"
                          "    if 'teil' in held.data.attributes and os.path.exists(OUT + '/teile.json'):\n"
                          "        tn_ = json.load(open(OUT + '/teile.json')); tl_ = np.zeros(len(held.data.vertices), np.int32)\n"
                          "        held.data.attributes['teil'].data.foreach_get('value', tl_); um_ = np.isin(tl_, [tn_.index(x) for x in ('cloak',) if x in tn_])\n"
                          "    gn_ = {gr.index: gr.name for gr in held.vertex_groups}; seg_ = {}\n"
                          "    for b_ in sk.data.bones:\n"
                          "        seg_[b_.name] = (np.array(tuple(sk.matrix_world @ b_.head_local)), np.array(tuple(sk.matrix_world @ b_.tail_local)))\n"
                          "    def abst_(p_, n_):\n"
                          "        h_, t_ = seg_[n_]; d_ = t_ - h_; s_ = min(1.0, max(0.0, float(np.dot(p_ - h_, d_) / max(np.dot(d_, d_), 1e-9))))\n"
                          "        return float(np.linalg.norm(p_ - (h_ + s_ * d_)))\n"
                          "    n_arm = n_vier = 0\n"
                          "    for v_ in held.data.vertices:\n"
                          "        p_ = np.array(tuple(held.matrix_world @ v_.co)); ws_ = []\n"
                          "        for e_ in v_.groups:\n"
                          "            nm_ = gn_[e_.group]; r_ = next((r for k_, r in ARM_NAH.items() if nm_.startswith(k_)), None)\n"
                          "            if e_.weight > 1e-4 and nm_ in seg_ and r_ is not None and (um_[v_.index] or abst_(p_, nm_) > r_): n_arm += 1; continue\n"
                          "            ws_.append((e_.weight, e_.group))\n"
                          "        ws_.sort(reverse=True); n_vier += len(ws_) > 4; ws_ = ws_[:4] or [(1.0, max(v_.groups, key=lambda e: e.weight).group)]\n"
                          "        s_ = sum(w for w, _ in ws_)\n"
                          "        for gi_ in [e.group for e in v_.groups]: held.vertex_groups[gn_[gi_]].remove([v_.index])\n"
                          "        for w_, gi_ in ws_: held.vertex_groups[gn_[gi_]].add([v_.index], w_ / s_, 'REPLACE')\n"
                          "    print('GEWICHTE fern vom Arm weg %d, Ecken über 4 Knochen %d (jetzt 4)' % (n_arm, n_vier))\n" + a_)
            if GRAK:   # Grak Runde 2 (Prüfer r1: Axt in keiner Hand): Arme nach der Übertragung auf seinem Gerüst an die Axt (grak_arme.py)
                shutil.copy(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'grak_arme.py'), T)
                a_ = "        res = posen(Gs, opt.get('gerade', False), fk, korr, boden, **ka)\n"
                assert g.count(a_) == 1, 'geruest.py: posen mit boden geändert'
                g = g.replace(a_, a_ + "        import grak_arme\n        res = grak_arme.arme(name, Gs, res, dict(RM=RM, RU=RU, k=k, INFO=INFO, PAR=PAR, "
                              "lies=lies, A=bpy.data.actions, ruhe=LP.get('ruhe'), alt=alt, J=J, GRIFF_R=GRIFF_R))\n")
            open(gp, 'w').write(g)
        # Runde 2 (Prüfer Runde 1: „steif aufrecht, Arme hängen“): Stehen als Lauer wie FoeArt (Goblin: lean +0,35, crouch +4,
        # Kopf gehoben), die Waffen vor dem Körper wie HeroFigure.READY; rig.py bleibt Toms, die Kopie im Arbeitsordner bekommt sie
        rp = os.path.join(T, 'rig.py'); src = open(rp).read()
        alt = "bake_action('Stehen', 90, pose_idle)"
        assert src.count(alt) == 1, 'rig.py: Stehen nicht gefunden'
        # Späher: der Bogenarm hängt schräg vor dem Körper, der Unterarm nach vorn (Bogen in Ruhe, Dress.bow: aufrecht, oben zum Gegner)
        # Runde 1b (Prüfer 1a: Bogen ein Strich vor dem Bein): Arm weiter zur Seite, Unterarm höher, der Bogen steht neben dem Bein
        # Runde 1c (Prüfer 1b: Arm angewinkelt an der Hüfte, Bogen weiter über dem Bein): Arm gestreckt schräg nach außen unten
        # Runde 2 (Prüfer 1: Faust im unteren Drittel, Bogen bis auf Fußhöhe): Unterarm angehoben, die Faust auf Hüfthöhe
        # Runde 3 (Sokrates statt Chef, 362; Prüfer 2: der Bogen hängt vor dem Bein): der Arm weiter zur Seite
        # Runde 3b (Prüfer 3a: die Faust 38 cm vor dem Körper, der Bogen vor dem Bein): der Arm hängt seitlich, der Unterarm
        # nur wenig vor, die Faust neben der Hüfte
        # Runde 4 (Sokrates statt Chef, 362; Prüfer, Diogenes 3c: der obere Wurfarm liegt auf Unterarm und Ellbogen): im Probebild
        # nachgestellt (probe.gd „Bogen …“): der Unterarm stieg von der Faust senkrecht zum Ellbogen, jeder Bogen lag darauf.
        # Unterarm waagerecht nach vorn (5, 90, 50) machte den Arm frei, aber der Bogen musste dafür 33° schräg über die Brust
        # (Prüfer 4a: „wie ein geschulterter Stock“); jetzt der Arm gestreckt schräg nach außen unten, die Faust 41 cm neben
        # der Mitte, so steigt der Arm von der Faust nach innen und der fast senkrechte Bogen steht außen frei
        arm_l = '(0, 5, 45)' if ART == 'goblin_archer' else k.get('arm_l', '(70, 95, 14)')
        # Runde 6b (Prüfer 6a: der Dolch liegt quer über der Brust, Spitze zur eigenen Schulter): Dolcharm gestreckter vor
        # Runde 6c (Prüfer 6b: (40, 50, 30) hing der Dolch am Bein): Oberarm vor, Unterarm weniger angewinkelt
        arm_r = '(75, 85, 14)'
        if KOB and not k['waffen'][1]:
            # Runde 3c (Prüfer 3b: bei 1 und 3 eine leere Faust vor dem Schritt): der freie Arm hängt zur Seite ab, der Unterarm
            # wenig vor, die Hand eine offene Kralle neben der Hüfte (unten CU)
            arm_l = '(25, 45, 50)'
            # Runde 3d (Prüfer 3c: der freie Arm stützt sich auf den Boden, Gorilla-Arm, ein neues Dreibein): Oberarm vor, der
            # Unterarm hoch, die Kralle seitlich vor der Brust
            arm_l = '(45, 85, 35)'
            arm_l = '(60, 100, 40)'   # Runde 3e (Prüfer 3d: bei 1 hängt die Hand zwischen den Knien fast bis zum Boden)
        if ART == 'goblin_shaman':
            # Schamane: die freie linke Hand zum Gegner vorgestreckt, der Arm fast gestreckt; die rechte hält den Stab seitlich vor
            # dem Körper aufgestellt (Unterarm nach vorn, die Faust neben der Hüfte, der Stab steht neben dem Bein)
            # Runde 1b (Prüfer 1a: freie Hand hängt vor dem Schritt; Faust am Stab „wie Antippen“): Arm über die Waagerechte, Hand
            # auf Brusthöhe zum Gegner; Stabhand höher und näher am Körper
            # Runde 1c (Prüfer 1b: Hand noch auf Bauchhöhe, Faust am Stab auf Hüfthöhe nicht lesbar): Arm schräg nach oben gestreckt,
            # Stabhand auf Brusthöhe
            # Runde 2 (Sokrates statt Chef, 362; Diogenes 1: stark gebückt, alt aufrecht; freie Hand am Körper): aufrecht, Knie nur
            # leicht gebeugt; der Arm hebt die Hand bis in Kopfhöhe (die Winkel zählen am Rumpf, der jetzt kaum noch vorneigt)
            # Runde 2b (Prüfer 2a: die Hand klebt am Kopf und liest sich als Ohr oder Horn): Arm nach vorn zum Gegner gestreckt,
            # die Hand vor dem Kopf
            # Runde 2c (Prüfer 2b: liest sich als verschränkter Arm vor der Brust; nach vorn verkürzt der Arm im Bild): schräg
            # nach vorn oben und zur Seite (über der Waagerechten dreht die Spreizung nach innen, darum negativ), die Hand vor und
            # neben dem Kopf, so steht sie im Umriss
            # Runde 3 (Sokrates, billigen/3487-schamane-r2 (b): freie Hand vor dem Körper zum Gegner, gekrümmte Finger; nachgestellt:
            # die Hand stand 0,35 m vor, 0,99 m hoch neben dem Kopf, im Umriss als Ohr oder Horn): der Arm fast waagerecht nach
            # vorn, die Kralle vor der Brust
            # Runde 3b (Prüfer 3a: (80, 25, 0) lag die Hand vor der Brust am Körper, zum Gegner verkürzt): gestreckter und zur Seite
            # Nachgestellt: die Spreizung dreht um die Weltachse Y (vorn–hinten) nach dem Heben; am waagerecht vorgestreckten Arm ist
            # das eine Drehung um den Arm selbst (seitlich 0,16 → 0,18 m bei 0° → 32°). Zur Seite schwenkt er um die Hochachse (Zx)
            # Runde 3d (Prüfer 3c: die Hand liest sich als herabhängend; die Kampfkamera schaut von oben, was zu ihr hin vorsteht,
            # rückt am Schirm nach unten): der Arm über die Waagerechte, die Hand über Schulterhöhe weit neben dem Kopf
            # Runde 3e (Prüfer 3d: erhoben wie Winken, „drei winkende Goblins“, komisch): zurück auf 3c (frei neben dem Körper);
            # zu den Helden zeigt sie nie, sie stehen auf der Seite der Stabhand
            # Runde 4 (Chef 26.10., 11:29: „Hände tauschen“): Stab links, die freie rechte Hand steht am Schirm auf der Seite der
            # Helden; beide Arme gespiegelt (der Schwenk um die Hochachse mit umgekehrtem Vorzeichen)
            # Runde 4b (Prüfer 4a: der Stab steht mittig vor dem Körper, der Schädel vor dem Gesicht; die freie Hand ein Fäustling
            # am steifen Zeigearm): die Kampfkamera schaut von vorn links (gob1: 36° von der Blickrichtung zur Stabseite), am Schirm
            # zählt seitlich × 0,83 − vor × 0,56; die Stabhand (seitlich 0,21, vor 0,24) stand so 4 cm neben der Mitte, gespiegelt
            # rechts waren es 30 cm. Jetzt der Stabarm hängend zur Seite, der Unterarm nur wenig vor; der freie Arm im Ellbogen
            # gebeugt, die Finger offener
            # Runde 4c (Prüfer 4b: Stab seitlich, Gesicht frei, aber der Schädel am Stab steht dicht neben dem Kopf wie ein zweiter):
            # der Stabarm um die Hochachse 30° nach außen geschwenkt (am Schirm 30 cm neben der Mitte wie rechts in Runde 3; mehr
            # Spreizung hob nur die Hand); den freien Arm nicht weiter beugen, der Unterarm stiege sonst wie in 3d zum Winken
            arm_l, arm_r = '(10, 40, 40)', '(80, 30, 0)'
        lauer = LAUER
        if ART == 'goblin_shaman':
            # Runde 2c (Prüfer 2a, 2b: die Beine stoßen vorn durch die Robe): Knie fast gestreckt
            for a_, b_ in (('-(40 + 1.5 * br)', '-(7 + 1.5 * br)'), ('68 + 3 * br', '12 + 3 * br'), ('-(28 + 1.5 * br)', '-(5 + 1.5 * br)'),
                           ('28 + VOR + 0.6 * br', '6 + VOR + 0.6 * br'), ('12 + 1.2 * br', '4 + 1.2 * br'), ("X, -16)", "X, -4)"),
                           ('-20 - 0.8 * br', '-8 - 0.8 * br')):
                assert lauer.count(a_) == 1, a_; lauer = lauer.replace(a_, b_)
            a_ = "[(X, -(up + 2 * br)), (Y, sd * sp)]"
            assert lauer.count(a_) == 1, a_
            lauer = lauer.replace(a_, "[(X, -(up + 2 * br)), (Y, sd * sp), (Zx, -38 if s == 'R' else 30)]")
        if KOB:
            # Kobold (FoeArt: „skulks lower still, snout forward“, lean +0,45 statt +0,35, crouch +5 statt +4): tiefer in den
            # Knien, Rumpf weiter vor, der Hals hebt den Kopf, damit die Schnauze nach vorn zeigt
            # Runde 3d (Prüfer 3c: Hals senkrecht, Schnauze bei 1 gereckt): der Hals hob sich um 32° gegen den Rumpf und stand
            # aufrecht; jetzt KHALS (Vorgabe 16°), der Hals ragt schräg nach vorn, der Kopf liegt davor (KNICK gleicht aus)
            # Sage r6 (Chef 10.12., 14:25: „keinen zweiten Klumpen“): tief geduckt ballt sich die Gestalt in Spielgröße zum Klumpen;
            # der Kobold der Sage steht gebückt wie ein Alter, Kopf und Bart frei über dem Kittel
            hk_ = ('-(26 + 1.5 * br)', '44 + 3 * br', '-(18 + 1.5 * br)', '16 + VOR + 0.6 * br') if SAGE else ('-(50 + 1.5 * br)', '84 + 3 * br', '-(34 + 1.5 * br)', '36 + VOR + 0.6 * br')
            for a_, b_ in (('-(40 + 1.5 * br)', hk_[0]), ('68 + 3 * br', hk_[1]), ('-(28 + 1.5 * br)', hk_[2]),
                           ('28 + VOR + 0.6 * br', hk_[3]), ("X, -16)", "X, -KHALS)"), ('-20 - 0.8 * br', '-30 - 0.8 * br')):
                # Runde 1c (Prüfer 1b: Schnauze hängt vor der Brust): der Hals hebt den Kopf, bis die Schnauze waagerecht steht
                assert lauer.count(a_) == 1, a_; lauer = lauer.replace(a_, b_)
            # Runde 2 (Sokrates (b): Schnauze im Profil): nachgestellt (probe.gd „Schnauze …“) stand die Schnauze 27–34° zum Blick
            # der Kamera, der Kobold sieht fast zu ihr hin und die Schnauze verkürzt sich; Hals und Kopf drehen KDREH zur Seite
            for a_, b_ in (("rot_world('chestTop-neck', X, -KHALS)", "rot_world2('chestTop-neck', [(X, -KHALS), (Zx, KDREH * 0.4)])"), ("(Zx, 4 * math.sin(2 * math.pi * ph))", "(Zx, KDREH * 0.6 + 4 * math.sin(2 * math.pi * ph))")):
                assert lauer.count(a_) == 1, a_; lauer = lauer.replace(a_, b_)
            # Der Rumpf ist vorgeneigt, die Drehung um seine Hochachse hob die Schnauze (nachgestellt: −14° waagerecht ohne, −36° mit
            # 75° Drehung); der Hals senkt den Kopf um KNICK zurück
            a_ = '-30 - 0.8 * br'
            assert lauer.count(a_) == 1, a_; lauer = lauer.replace(a_, '-30 + KNICK - 0.8 * br')
            lauer = lauer.replace('KDREH', os.environ.get('KDREH', '-75' if ECHSE else '-25')).replace('KNICK', os.environ.get('KNICK', '22' if ECHSE else '-10' if SAGE else '-30')).replace('KHALS', os.environ.get('KHALS', '16'))
        src = src.replace(alt, lauer.replace('ARM_L', arm_l).replace('(75, 85, 14)', arm_r).replace('VOR', str(k.get('vor', 0))) + "bake_action('Stehen', 90, pose_lauer)")
        # Schamane: Augen glühen grün (Eckfarbe mit Alpha 0, toon.gdshader glut); rig.py setzt die Eckfarben sonst alle auf Weiß
        a3 = "    c = np.ones(len(me.vertices) * 4, np.float32); ca.data.foreach_set('color', c)\n"
        assert src.count(a3) == 1, 'rig.py: Eckfarben geändert'
        a4 = "elif n.startswith(('clasp', 'sun')):"
        assert src.count(a4) == 1, 'rig.py: Gewichte geändert'
        # Schamane: die Kette hängt fest an der Brust. Späher Runde 2 (Prüfer 1: schwarze Fransen schweben an Hand und Hüfte):
        # die Zotten am Saum nahmen das nächste Gelenk, oft den Oberarm, und flogen mit dem Arm mit; jetzt fest an der Brust wie
        # Köcher und Fellkragen
        # Späher Runde 2b (Prüfer 2a: am vorgestreckten Arm ragt ein gestreiftes Gebilde ins Leere): das Fell nahm am Arm den
        # Oberarm und zog sich mit ihm in die Länge; beim Späher hängt es fest an der Brust
        # Schamane Runde 2c (Prüfer 2a, 2b: Striche links am Stab, Fleck an der Hüfte): das Fell nahm den Oberarm und zog sich mit
        # der erhobenen Hand; fest an der Brust wie beim Späher
        fest = "'clasp', 'sun', 'kette', 'fell_zotte', 'koecher', 'fellkragen'" + (", 'fell'" if ART in ('goblin_archer', 'goblin_shaman', 'kobold') else '')
        src = src.replace(a4, "elif n.startswith((%s)):" % fest)
        a9 = "    if o.name.startswith('eye'): o.vertex_groups.new(name='fest')"
        assert src.count(a9) == 1, 'rig.py: fest geändert'
        if ART == 'goblin_shaman':   # Runde 3: der bemalte Kopf (2400 Dreiecke, Zähne) bleibt ganz, siehe Abschnitt 4
            src = src.replace(a9, "    if o.name.startswith(('eye', 'head')): o.vertex_groups.new(name='fest')")
        a8 = "    elif n == 'handR': RIGID[n] = 'foR-wrR'\n"
        if GERUEST == 'cc0':   # 348.12: Toms rig.py (e457d6d8b) hängt Hand und Handgelenk zusammen an HANDR
            a8 = "    elif n in ('handR', 'wristR'): RIGID[n] = 'HANDR' if GERUEST == 'cc0' else 'foR-wrR'"
        assert src.count(a8) == 1, 'rig.py: Hände geändert'
        if KOB:
            src = src.replace(a9, "    if o.name.startswith(('eye', 'head_zahn', 'head_horn', 'head_maul', 'head_kamm', 'head_kragen', 'head_bart', 'head_zweig', 'head_moos')): o.vertex_groups.new(name='fest')")
            # Kobold: der Schwanz hängt starr am Becken (pelvis-hipR hängt an der Wurzel, nicht am Rumpf, der sich vorbeugt)
            # Runde 2b (Prüfer Probe 1: Schwanz im Spiel waagerecht): seit b252a3de2 stand diese Zeile unter „if GRAK“, der Schwanz
            # des Kobolds nahm die nächsten Glieder (Oberschenkel); wieder beim Kobold
            src = src.replace(a8, "    elif n.startswith('schwanz'): RIGID[n] = 'pelvis-hipR'\n" + a8)
        if GRAK:
            src = src.replace(a9, "    if o.name.startswith(('eye', 'head_zahn', 'schulter')): o.vertex_groups.new(name='fest')")
            # Runde 2b (Prüfer Probe 1: beim Aufschlag das linke Schulterstück als Halbmond vor der Brust): gemessen nahm jede Ecke
            # die nächsten Glieder (Oberarm 45 %, Rumpf 36 %, Schlüsselbein 19 %), im Hieb verbog sich das Stück um bis zu 10 cm;
            # jetzt starr am Oberarm (wie ein festgeschnallter Schulterschutz)
            src = src.replace(a8, "    elif n.startswith('schulter'): RIGID[n] = 'upR-elR' if np.mean([(o.matrix_world @ v.co).x for v in o.data.vertices]) < 0 else 'upL-elL'\n" + a8)
            # Runde 2c (Prüfer Probe 2: beim Aufschlag eine graue Sichel quer vor der Brust): die Halbplatte nahm an den Schultern
            # Schlüsselbein und Oberarm (zusammen 27 %), am Hals trug sie aus dem Kettenhemd die Beschriftung „Unterarm“ (seg) und
            # verzog sich im Hieb um bis zu 72 cm; jetzt nur Rumpf, ohne die Beschriftung
            a7g = "    D = np.stack([seg_dist(V, *b.split('-')) for b in BONES], 1)\n    b0 = np.argmin(D, 1)\n"
            assert src.count(a7g) == 1, 'rig.py: Gewichte geändert'
            src = src.replace(a7g, "    D = np.stack([seg_dist(V, *b.split('-')) for b in BONES], 1)\n"
                              "    if o.name.startswith('platte'):\n"
                              "        D[:, [i_ for i_, b_ in enumerate(BONES) if b_.startswith(('sh', 'up', 'el', 'fo', 'chestTop-sh'))]] = 1e9\n"
                              "        if 'seg' in me.attributes: me.attributes.remove(me.attributes['seg'])\n"
                              "    b0 = np.argmin(D, 1)\n")
        if ART in ('goblin_archer', 'goblin_shaman', 'kobold'):
            # Späher Runde 3b, Schamane Runde 2b (Prüfer: an der freien Hand ragt ein schwarz gestreifter Kamm ins Leere, an der
            # Stabhand Striche über den Stab, an der Hüfte ein losgelöster Fleck): in der Ruhelage hängen die Unterarme neben der
            # Hüfte, Lendentuch, Gürtel, Robe und Wams nahmen dort Unterarm-Gewichte und zogen sich mit der Hand in die Länge;
            # sie folgen jetzt nur Rumpf und Beinen (das Wams am Oberarm weiter dem Oberarm)
            a7 = "    D = np.stack([seg_dist(V, *b.split('-')) for b in BONES], 1)\n    b0 = np.argmin(D, 1)\n"
            assert src.count(a7) == 1, 'rig.py: Gewichte geändert'
            src = src.replace(a7, "    D = np.stack([seg_dist(V, *b.split('-')) for b in BONES], 1)\n"
                              "    if o.name.startswith(('loin', 'belt', 'robe', 'tabard', 'chain')):\n"
                              "        D[:, [i_ for i_, b_ in enumerate(BONES) if b_.startswith(('el', 'fo') if o.name.startswith('chain') else ('up', 'el', 'fo'))]] = 1e9\n"
                              "    b0 = np.argmin(D, 1)\n")
        if ART == 'goblin_shaman':
            # Runde 1c (Prüfer 1a, 1b: Robe „steht als eckige Pappplatte ab“): in der Lauer folgte sie zu 60 % den vorgestreckten
            # Oberschenkeln; jetzt hängt sie mehr
            # Runde 2 (Prüfer, Diogenes 1: Robe vorn offen, eckige Stufe): aufrecht hängt sie fast frei
            a5 = "'robe': 0.6,"
            assert src.count(a5) == 1, 'rig.py: CLOTH geändert'
            # Runde 2b (Prüfer 2a: die Beine stoßen vorn durch die Robe): wieder etwas mehr mit den Oberschenkeln
            src = src.replace(a5, "'robe': 0.4,")
        if ART == 'goblin_shaman':
            src = src.replace(a3, a3 + "    if o.name.startswith('eye'):\n"
                              "        g_ = [0.10, 0.75, 0.04, 0.0] if o.name.startswith('eye_pupille') else [0.04, 0.5, 0.02, 0.0]\n"
                              "        ca.data.foreach_set('color', np.tile(np.array(g_, np.float32), len(me.vertices)))\n")
        # Bild 1 jeder späteren Bewegung trug die Haltung von Gehen (ground() wertet die Spur Gehen aus, solange die neue Bewegung
        # noch keinen Schlüssel hat; in Godot: Stehen zuckt alle 3 s); beim Backen die fertigen Spuren stumm, danach wieder an
        a2 = "    rig.animation_data_create(); rig.animation_data.action = act\n"
        b2 = "    tr = rig.animation_data.nla_tracks.new(); tr.name = name; tr.strips.new(name, 1, act)\n"
        if GERUEST != 'cc0':   # CC0: geruest.py backt die Bewegungen selbst
            assert src.count(a2) == 1 and src.count(b2) == 1, 'rig.py: bake_action geändert'
            src = src.replace(a2, a2 + "    for t_ in rig.animation_data.nla_tracks: t_.mute = True\n")
            src = src.replace(b2, "    for t_ in rig.animation_data.nla_tracks: t_.mute = False\n" + b2)
        open(rp, 'w').write(src)
        if ART in ('goblin_shaman', 'goblin_archer', 'kobold', 'hobgoblin_captain'):
            # Kobold: beide Hände als Faust wie der Späher (Speer oder Dolch rechts, Schild oder nichts links)
            # Runde 2 (Prüfer 1: keine gekrümmten Finger, keine Faust um den Stab): rechts (Stab) eine Faust, links eine Kralle
            # Späher Runde 3 (Sokrates statt Chef, 362; Prüfer 2: an der freien Hand ragt ein gestreiftes Gebilde ins Leere, die
            # gespreizten Finger): beide Hände als Faust, die linke um den Bogen
            # Runde 3c (Diogenes 3b: an der erhobenen Faust ein stachliger Rand): Finger enger eingerollt
            # Schamane Runde 3d (Prüfer 3c: die Hand eher Faust als Kralle): Finger weniger eingerollt
            # Schamane Runde 4 (Hände getauscht): links die Faust um den Stab, rechts die Kralle
            cu = "{1: (8, 22, 20), -1: (55, 70, 55)}" if ART == 'goblin_shaman' else "{1: (74, 90, 72), -1: (62, 78, 60)}"
            if KOB and not k['waffen'][1]: cu = "{1: (74, 90, 72), -1: (22, 38, 34)}"   # Runde 3c: links eine Kralle statt Faust
            if GRAK: cu = "{1: (74, 90, 72), -1: (74, 90, 72)}"   # Grak: beide Fäuste um den Stiel der Axt
            hp = os.path.join(T, 'held3.py'); h3 = open(hp).read()
            a6 = "((L * 0.46, 10), (L * 0.30, 20), (L * 0.24, 16))"
            if GERUEST == 'cc0':   # 348.12: Toms held3.py (e457d6d8b) wählt Faust oder offene Hand selbst
                a6 = "((L * 0.46, 34), (L * 0.30, 52), (L * 0.24, 40)) if faust else ((L * 0.46, 22), (L * 0.30, 34), (L * 0.24, 22))"
            assert h3.count(a6) == 1, 'held3.py: Finger geändert'
            h3 = h3.replace(a6, "((L * 0.46, CU[sg][0]), (L * 0.30, CU[sg][1]), (L * 0.24, CU[sg][2]))")
            h3 = h3.replace("def hand(wrist, fore, sg):", "CU = " + cu + "\ndef hand(wrist, fore, sg):", 1)
            if ECHSE:   # Runde 2 (Sokrates (a): Rumpf kräftiger): Umfang wie held3 BW, je Statur um 1,25 mehr
                a10 = "FEM = FG['sex'] == 'w'\n"
                assert h3.count(a10) == 1, 'held3.py: Statur geändert'
                h3 = h3.replace(a10, "BW *= 1.25\n" + a10)
            open(hp, 'w').write(h3)
        fig = ART + '_' + kit
        # held3.py: Abweichung vom Helden (Felder wie leute.json); Kleidung entfernt nachher dieses Skript
        json.dump({fig: dict(sex='m', statur=k['statur'], haut='%06X' % k['haut'], haar='24201C', kopf='glatze', hemd='kittel',
                             rock='robe' if k.get('robe') else 'keiner', tabard='6A4A32', sleeve=k.get('aermel', '4E4232'), pants=k.get('hose', '4E4232'), groesse=1.0,
                             beine=0.5 if KOB else (1.0 if GRAK else 0.82), gebeugt=4 if ART == 'goblin_shaman' else (float(os.environ.get('KBEUG', '12')) if SAGE else 20 if KOB else (0 if GRAK else 16)),
                             gang=dict(takt=32, schritt=1.0, knie=1.0, arm=0.6, vor=0) if GRAK else GANG,
                             # Grak Runde 2 (Prüfer r1: Kopf gesenkt): Blick 6° über die Waagerechte statt 3° darunter (geruest.py KOPF, kopfhaltung)
                             **(dict(umhang=k['umhang'], traegt=True, kopfhaltung=[-26, 0, 0]) if GRAK else {}),
                             # Kobold Runde 2 (Prüfer r1: Schnauze 30–35° nach unten): Blick 11° über die Waagerechte; geruest.py drehte
                             # den Kopf zur Mitte zurück (kopf_grad 41°), die Schnauze steht wieder 30° seitlich wie ual_lauer.py KOPF_DREH
                             **(dict(kopfhaltung=[-40, -30, 0]) if KOB and GERUEST == 'cc0' else {}),
                             **(dict(ruhe=CC0_RUHE, geh=CC0_GEH, hieb=CC0_HIEB) if GERUEST == 'cc0' else {}))},
                  open(os.path.join(T, 'leute.json'), 'w'))
        env = dict(os.environ, OUT=T, FIGUR=fig, GOBLIN=kit, ATLAS='1024', GERUEST=GERUEST)   # Modellregel 6: höchstens 1024 px
        for step in ([os.path.join(T, 'held3.py')], [os.path.abspath(__file__), '--nach'], [os.path.join(T, 'rig.py')]):
            r = subprocess.run([py, '-I'] + step, env=env, capture_output=True, text=True)
            log = r.stdout + r.stderr
            open(os.path.join(T, os.path.basename(step[0]) + '.log'), 'w').write(log)
            if r.returncode != 0 or ('rig.py' in step[0] and 'GLB OK' not in log):
                print(log[-4000:]); sys.exit('%s %s: %s fehlgeschlagen' % (ART, kit, os.path.basename(step[0])))
            for line in log.splitlines():
                if line.startswith(('GOBLIN', 'DREIECKE', 'NETZ', 'ANIM', 'GLB')): print(kit, line)
        shutil.copy(os.path.join(T, 'held.glb'), os.path.join(OUT, '%s-%s.glb' % (ART, kit)))
        quat_stetig(os.path.join(OUT, '%s-%s.glb' % (ART, kit)))
        hi = json.load(open(os.path.join(T, 'held-info.json')))
        gi = json.load(open(os.path.join(T, 'goblin-masse.json')))
        info[kit] = dict(hi, **gi, waffen=k['waffen'])
    json.dump(info, open(os.path.join(OUT, '%s-info.json' % ART), 'w'), indent=1)
    print('GOBLIN FERTIG', ART, list(info))


# Cäsar 12.12. (Teil B): UV-Kugeln nur aus uvkugel.py (feste Flaechenreihenfolge, Blender 5.2 ordnet sie je Lauf anders)
def _uvk():
    import importlib.util as u, os
    for d in (os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.dirname(os.path.abspath(__file__)))):
        p = os.path.join(d, 'uvkugel.py')
        if os.path.exists(p): s = u.spec_from_file_location('uvkugel', p); m = u.module_from_spec(s); s.loader.exec_module(m); return m
    raise SystemExit('uvkugel.py fehlt neben ' + __file__)


# ---------------------------------------------------------------- Nachbearbeitung in Blender (aus dem Treiber mit --nach)
def nach():
    import bpy, bmesh, math
    UVK = _uvk()
    import numpy as np
    from mathutils import Vector, Matrix
    from mathutils import noise
    T = os.environ['OUT']; kit = os.environ['GOBLIN']; K = ARTEN[ART][kit]
    bpy.ops.wm.open_mainfile(filepath=T + '/held3.blend')
    G = json.load(open(T + '/gelenke.json'))
    J = {k: [Vector(v[0]), list(v[1])] for k, v in G['J'].items()}
    E = [tuple(e) for e in G['E']]
    scn = bpy.context.scene
    root = next(o for o in bpy.data.objects if o.type == 'EMPTY')
    meshes = lambda: [o for o in bpy.data.objects if o.type == 'MESH']

    def hx(c): return ((c >> 16) & 255, (c >> 8) & 255, c & 255)
    def lin(c, k=1.0):
        def f(v):
            v = min(1.0, v / 255.0 * k)
            return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
        r, g, b = hx(c); return (f(r), f(g), f(b), 1.0)
    def mixh(a, b, t):
        A, B = hx(a), hx(b); r = [int(round(A[i] + (B[i] - A[i]) * t)) for i in range(3)]
        return (r[0] << 16) | (r[1] << 8) | r[2]

    # ---- Material wie held3.make_mat, soweit rig.py es braucht: Emission „M_albedo“ an „M_out“ (gebacken), Körnung, Flecken
    def mat(name, rgb, grain=0.15, blot=0.3, ink=False, scar=None, streak=None, rust=None, glanz=None, kalk=None, russ=None):
        m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial'); out.name = 'M_out'
        em = nt.nodes.new('ShaderNodeEmission'); em.name = 'M_albedo'
        def noise_(scale, src='Object', detail=3.0):
            n = nt.nodes.new('ShaderNodeTexNoise')
            n.inputs['Scale'].default_value = scale; n.inputs['Detail'].default_value = detail
            if src == 'World':
                g = nt.nodes.new('ShaderNodeNewGeometry'); nt.links.new(g.outputs['Position'], n.inputs['Vector'])
            else:
                tc = nt.nodes.new('ShaderNodeTexCoord'); nt.links.new(tc.outputs[src], n.inputs['Vector'])
            return n.outputs['Fac']
        def mul_col(col, fac_socket, lo, hi):
            mr = nt.nodes.new('ShaderNodeMapRange'); mr.inputs['To Min'].default_value = lo; mr.inputs['To Max'].default_value = hi
            nt.links.new(fac_socket, mr.inputs['Value'])
            vm = nt.nodes.new('ShaderNodeVectorMath'); vm.operation = 'SCALE'
            nt.links.new(col, vm.inputs[0]); nt.links.new(mr.outputs[0], vm.inputs['Scale']); return vm.outputs[0]
        c = nt.nodes.new('ShaderNodeRGB'); c.outputs[0].default_value = lin(rgb); col = c.outputs[0]
        if grain: col = mul_col(col, noise_(0.55, detail=4.0), 1 - 0.8 * grain, 1 + 0.8 * grain)
        if blot: col = mul_col(col, noise_(0.06, 'World', 2.0), 1 - 0.5 * blot, 1 + 0.5 * blot)
        if streak:   # Fell: Strähnen längs (hell und dunkel wie Dress.furMantle)
            tc = nt.nodes.new('ShaderNodeTexCoord'); w = nt.nodes.new('ShaderNodeTexWave'); w.wave_type = 'BANDS'
            w.bands_direction = 'Z'; w.inputs['Scale'].default_value = streak; w.inputs['Distortion'].default_value = 8.0
            w.inputs['Detail'].default_value = 4.0; nt.links.new(tc.outputs['Object'], w.inputs['Vector'])
            col = mul_col(col, w.outputs['Fac'], 0.7, 1.45)
        rgba_ = lambda socks, n: next(x for x in socks if x.name == n and x.type == 'RGBA')
        if rust:   # Runde 6 (Helm): Rostflecken (Farbe, Anteil) in einer zweiten Farbe, harte Ränder wie abgeplatzt
            mr = nt.nodes.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = 0.62 - 0.2 * rust[1]
            mr.inputs['From Max'].default_value = 0.68 - 0.2 * rust[1]
            nt.links.new(noise_(0.6, 'World', 5.0), mr.inputs['Value'])
            mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'
            nt.links.new(mr.outputs[0], mx.inputs['Factor']); nt.links.new(col, rgba_(mx.inputs, 'A'))
            rgba_(mx.inputs, 'B').default_value = lin(rust[0]); col = rgba_(mx.outputs, 'Result')
        if glanz:   # Runde 6 (Helm „wie eine Mütze“): Glanz oben, wo die Sonne steht (Normale nach oben), als helle Kappe gebacken
            g = nt.nodes.new('ShaderNodeNewGeometry'); sp = nt.nodes.new('ShaderNodeSeparateXYZ')
            nt.links.new(g.outputs['Normal'], sp.inputs[0])
            mr = nt.nodes.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = 0.55; mr.inputs['From Max'].default_value = 0.9
            mr.inputs['To Max'].default_value = 0.45; nt.links.new(sp.outputs['Z'], mr.inputs['Value'])
            mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'
            nt.links.new(mr.outputs[0], mx.inputs['Factor']); nt.links.new(col, rgba_(mx.inputs, 'A'))
            rgba_(mx.inputs, 'B').default_value = lin(glanz); col = rgba_(mx.outputs, 'Result')
        if kalk:   # Schamane: Gesicht mit Asche und Kalk bemalt (Attribut „kalk“), unter dem Blut
            a = nt.nodes.new('ShaderNodeAttribute'); a.attribute_name = 'kalk'
            mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'
            rgba = lambda socks, n: next(x for x in socks if x.name == n and x.type == 'RGBA')
            nt.links.new(a.outputs['Fac'], mx.inputs['Factor']); nt.links.new(col, rgba(mx.inputs, 'A'))
            rgba(mx.inputs, 'B').default_value = lin(kalk); col = rgba(mx.outputs, 'Result')
            col = mul_col(col, noise_(0.9, 'Object', 5.0), 0.78, 1.0)   # Runde 3b: Kalk schmutzig, ungleich aufgetragen
        if russ:   # Schamane Runde 3: Augenhöhlen mit Ruß geschwärzt (Attribut „russ“), eigene Farbe statt Tusche (die dunkelt nur
            # auf 15 % des Untergrunds ab, auf dem Kalk blieb ein Grau)
            a = nt.nodes.new('ShaderNodeAttribute'); a.attribute_name = 'russ'
            mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'
            nt.links.new(a.outputs['Fac'], mx.inputs['Factor']); nt.links.new(col, rgba_(mx.inputs, 'A'))
            rgba_(mx.inputs, 'B').default_value = lin(russ); col = rgba_(mx.outputs, 'Result')
        if scar:   # Narbe (Attribut „narbe“): blasser
            a = nt.nodes.new('ShaderNodeAttribute'); a.attribute_name = 'narbe'
            mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'
            rgba = lambda socks, n: next(x for x in socks if x.name == n and x.type == 'RGBA')
            nt.links.new(a.outputs['Fac'], mx.inputs['Factor']); nt.links.new(col, rgba(mx.inputs, 'A'))
            rgba(mx.inputs, 'B').default_value = lin(scar); col = rgba(mx.outputs, 'Result')
        nt.links.new(col, em.inputs['Color'])
        if ink:   # rig.py dunkelt mit dem Attribut „ink“ ab (Mundlinie, Augenhöhle)
            a = nt.nodes.new('ShaderNodeAttribute'); a.attribute_name = 'ink'
        nt.links.new(em.outputs[0], out.inputs['Surface'])
        return m

    SKIN = K['haut']
    M = {
        'haut': bpy.data.materials['skin'],
        # Schamane: statt der Narbe ein Streifen altes Blut von der Stirn über die Nase (Doll.shamanPaint 0x5A1410)
        # Schamane Runde 2 (Prüfer, Diogenes 1: Gesicht grün, nicht als Totenschädel bemalt): Kalk und Asche, gedämpft (nie heller als alt)
        'gesicht': mat('gface', SKIN, grain=0.3 if KOB else 0.14, blot=0.7 if KOB else 0.35,   # Kobold Runde 3 (Prüfer 2c: Schuppen einfarbig): fleckiger
                        ink=True, scar=0x5A1410 if ART == 'goblin_shaman' else mixh(SKIN, 0x8A7060, 0.5),
                       # Schamane Runde 3 (Sokrates, billigen/3487-schamane-r2: „ganz hell“; nachgestellt: 60 % zu 0x9A9282 gab Oliv):
                       # Kalk als Knochenfarbe selbst, die Augenhöhlen rußschwarz wie Doll (soot 78 % zu 0x080604)
                       # Runde 3b (Prüfer 3a: kreideweiß, das Hellste im Bild, „Maske“): gebrochen grau-beige wie der Schädel am Stab
                       # Runde 3d (Prüfer 3c: im Kampfbild noch fast weiß, RGB um 240): Grau-Ocker
                       kalk=0x6A6252 if ART == 'goblin_shaman' else None, russ=0x0E0A08 if ART == 'goblin_shaman' else None),
                       # Runde 6 (Diogenes r5: Narbe unsichtbar): blasser
        # Schamane: Augen brennen grün (Dress.glowColour 0x9CE85A, shamanPaint 0x9CF050, Kern 0xF0FFD0)
        'auge': mat('geye', 0x7CD040 if ART == 'goblin_shaman' else (0xC88A26 if GRAK else 0xE8B828), grain=0, blot=0),   # Grak: Bernstein (Doll 0xE0A030)
        'pupille': mat('gpupil', 0xD8FFA8 if ART == 'goblin_shaman' else 0x1A0C04, grain=0, blot=0),
        # Schamane Runde 3d (Prüfer 3c: gelbe Zackenreihe am Kinn wie Gekritzel): dunkler, wie alter Knochen
        'zahn': mat('gzahn', 0x6E6248 if ART == 'goblin_shaman' else 0xA89450, grain=0.25, blot=0.3),    # Runde 4: „Zähne weiß“, gelber wie Doll 0x9A8A58/0xC8B880
        'haar': mat('ghaar', 0x24201C, grain=0.22, blot=0.2),
        'lappen': mat('glappen', 0x56442E if KOB else 0x4E4232, grain=0.25, blot=0.5),   # Kobold Runde 1c (Prüfer 1b: Lappen hell, eckig)
        # Kobold Runde 3c (Prüfer 3b: Lendentuch nicht erkennbar; das Braun verschwamm mit den Schuppen): graues Sackleinen,
        # im Farbton fern der Schuppen, nicht heller
        # Kobold Runde 3 (Diogenes r2c (a): Lendentuch nicht bei allen erkennbar, 0x3A3026 glich den Schuppen): gelbgraues Leinen
        'fell': mat('gfell', 0x281C16 if KOB else 0x2E2620, grain=0.7, blot=0.3, streak=0.9),   # Kobold Runde 3 (Prüfer 2c: Fell grau): warmbraun
        # Kobold Runde 3b (Prüfer 3a: Umhang wie Haut; gemessen am Rumpf von 3 RGB 92 60 36, oranger als die Schuppen): dunkles Umbra
        'leder': mat('gleder', 0x6A4A32, grain=0.07, blot=0.6),
        # Runde 2 (Prüfer Runde 1: Kappe hautfarben, Helm wie Stoff): Kappe dunkles Leder, Helm Eisengrau mit Rostflecken
        'kappe': mat('gkappe', 0x3E2A1C, grain=0.1, blot=0.5),
        # Runde 5 (Prüfer Runde 4: Helm grau statt braun wie alt): altes Eisen braun und fleckig wie Dress.metal rusty 0x6A5444
        # Runde 5b (Prüfer 5a: braunrosa, nicht mehr Metall, gleicht der Kappe): dunkles Eisen mit braunen Rostflecken
        # Runde 5c (Prüfer 5b: Rand rosa wie ein Pilzsaum): Rand dunkles Rostbraun
        # Runde 6 (Prüfer Runde 5: Helm mittelgrau wie eine Mütze, Rand wie eine Naht): dunkleres Eisen mit Glanz oben und
        # abgeplatzten Rostflecken, Rand und Nieten in Rost
        # Runde 6b (Prüfer 6a: Helm fast weiß, der hellste Fleck): Glanz schwächer, Eisen dunkler
        # Runde 6c (Prüfer 6b: Rostflecken „wie Tarnmuster“): weniger und kleiner
        'rost': mat('grost', 0x201E1C, grain=0.35, blot=0.8, rust=(0x4A3020, 0.2), glanz=0x4A4640),
        'rostrand': mat('grostrand', 0x4A2E1C, grain=0.5, blot=0.9, rust=(0x2A2420, 0.4)),
    }
    HAUT2 = None
    if SAGE:   # graue, fleckige Altershaut; Augen blass und matt (nur Gold, Feuer, Magie glänzen); Bart und Haar schmutzig grau
        fl_ = mixh(SKIN, 0x3A342C, 0.55)
        M['gesicht'] = mat('sgesicht', SKIN, grain=0.25, blot=0.3, ink=True, scar=fl_, rust=(fl_, 0.08))
        HAUT2 = mat('shaut', SKIN, grain=0.25, blot=0.3, rust=(fl_, 0.08))   # r5 (Nahbild r4: Flecken wie Stein): nur wenige Altersflecken
        M['auge'] = mat('sauge', 0x8A6A28, grain=0, blot=0); M['pupille'] = mat('spupille', 0x0C0806, grain=0, blot=0)
        M['haar'] = mat('sbart', 0x7A7462, grain=0.5, blot=0.5, streak=0.9)
    if MOOS:   # Rinde mit Längsrillen, Moos in Flecken; im Gesicht helle Flechte, die Augen dunkel und stumpf
        M['gesicht'] = mat('mgesicht', mixh(SKIN, 0x7A6248, 0.45), grain=0.5, blot=0.5, ink=True, streak=0.9, rust=(0x7C8064, 0.12))
        HAUT2 = mat('mhaut', SKIN, grain=0.5, blot=0.6, streak=0.9, rust=(0x35441E, 0.3))
        M['auge'] = mat('mauge', 0x12100C, grain=0, blot=0); M['pupille'] = mat('mpupille', 0x12100C, grain=0, blot=0)
        M['zweig'] = mat('mzweig', 0x2C2218, grain=0.4, blot=0.4)
        M['moos'] = mat('mmoos', 0x35441E, grain=0.8, blot=0.6)
        M['fell'] = mat('mmoosfell', 0x232E14, grain=0.8, blot=0.6, streak=0.9)
    # Wams: der Kittel aus held3 (Material „tabard“) wird Leder, roh
    # Späher Runde 1c (Prüfer 1b: Schultern rosa-beige, heller als alt): Wams dunkler
    # 348.12 Prüflauf WDIAG=1: Wams rein rot (Helfer 2g: beige Fläche an Bauch, Hüfte, Hals; Wams oder Haut?)
    # Runde 2g (Helfer: beige Fläche an Bauch und Hüfte, siebenmal so groß wie eigen; WDIAG zeigt: das Wams): in der Hocke liegt
    # es schräg zum Licht und wird am Schirm #c5996e statt #9b7956; beim CC0-Gerüst dunkler (CC0_WAMS)
    for nm, rgb in (('tabard', 0xFF0000 if os.environ.get('WDIAG') else K.get('wams_rgb', 0x6A4A32)),):
        if nm in bpy.data.materials:
            f = float(os.environ.get('CC0_WAMS', '0.65')) if GERUEST == 'cc0' and not os.environ.get('WDIAG') else 1.0
            for n in bpy.data.materials[nm].node_tree.nodes:
                if n.type == 'RGB': n.outputs[0].default_value = lin(rgb, f)
    # Grak Runde 2 (Prüfer r1: die Füße hell wie nackt): Stiefel und Stulpen schwarz wie Doll (bisher dunkles Leder 0x3E2C22 aus held3)
    # Runde 3 (Prüfer Probe r3a: Stiefel am Schirm 71/62/50, heller als die Hose 44/40/35; im Atlas 42/36/31): noch dunkler
    for nm, rgb in ((('boots', 0x0C0A09), ('cuff', 0x12100F)) if GRAK else ()):
        if nm in bpy.data.materials:
            for n in bpy.data.materials[nm].node_tree.nodes:
                if n.type == 'RGB': n.outputs[0].default_value = lin(rgb)
    # Runde 2b (Prüfer Probe 1: Füße sandbeige trotz schwarzer Stiefel): gemessen im Atlas (194 Flächen unter 22 cm) #72583E statt
    # schwarz; held3.finish legt Schlamm #7A6448 bis 20–75 cm über Stiefel, Stulpen und Hose. Bei Grak der Schlamm dunkel
    for nm in (('boots', 'cuff', 'pants') if GRAK else ()):
        if nm in bpy.data.materials:
            for n in bpy.data.materials[nm].node_tree.nodes:
                if n.type == 'MIX' and not n.inputs['B'].links and abs(n.inputs['B'].default_value[0] - lin(0x7A6448)[0]) < 1e-3:
                    # Runde 3 (Atlas: Stiefel 42/36/31 = dieser Schlamm, er deckt sie ganz): Stiefel und Stulpen fast schwarz, Hose wie bisher
                    n.inputs['B'].default_value = lin(0x2C2620 if nm == 'pants' else 0x100E0C)

    def world_apply(objs, fn):
        """fn(Nx3 Weltpunkte) -> Nx3; auf die Ecken der Objekte anwenden (wie held3.deform)."""
        bpy.context.view_layer.update()
        for o in objs:
            mw = np.array(o.matrix_world); me = o.data
            co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
            W = co @ mw[:3, :3].T + mw[:3, 3]; W = fn(W)
            co = (W - mw[:3, 3]) @ np.linalg.inv(mw[:3, :3]).T
            me.vertices.foreach_set('co', co.ravel()); me.update()

    def seg_dist(V, a, b):
        A, ra = np.array(J[a][0]), J[a][1][0]; B, rb = np.array(J[b][0]), J[b][1][0]
        ab = B - A; t = np.clip(((V - A) @ ab) / max(ab @ ab, 1e-9), 0, 1)
        return np.linalg.norm(V - (A + t[:, None] * ab), axis=1) - (ra + (rb - ra) * t)

    # ---- 1. Menschliches weg: Kopf, Augen, Lider, Ohren, Haar, Ärmel, Hose, Stiefel, Gürtel (der Goblin geht barfuß, halb nackt)
    for o in list(meshes()):
        if o.name.startswith(('head', 'eye', 'lid', 'ear', 'hair', 'helm', 'nasal', 'beard') + (() if GRAK else ('sleeves', 'pants', 'boots', 'cuff', 'buckle'))):
            # Schamane Runde 2 (Diogenes 1: alt reicht die Robe bis zu den Füßen, mit Gürtel und Schnalle): Schnalle bleibt
            if o.name.startswith('buckle') and K.get('robe'):
                # Runde 2c (Prüfer 2a, 2b: blauweiße Schnalle, eine fremde Farbe): Knochen statt Metall
                o.data.materials.clear(); o.data.materials.append(mat('gschnalle', 0x6A6252, grain=0.4, blot=0.6)); continue
            bpy.data.objects.remove(o)
    if not K['wams'] and 'chain' in bpy.data.objects:
        bpy.data.objects.remove(bpy.data.objects['chain'])
    body = bpy.data.objects['body']
    for p in body.data.polygons: p.material_index = 0       # Haut überall (held3: unter der Kleidung dunkles Tuch)
    if HAUT2:
        for o in meshes():
            for i_, m_ in enumerate(o.data.materials):
                if m_ is not None and m_.name == 'skin': o.data.materials[i_] = HAUT2
        M['haut'] = HAUT2

    # ---- 2. Maße wie Doll (goblin): Arme 1,16, Hände 1,3, Füße 1,3; Ziel in Zentimetern, am Ende auf H_GOB skaliert
    ARM = 1.08 if KOB else 1.16
    # Runde 6 (Prüfer Runde 5: Hände und Füße nicht groß): 1,5 statt 1,3 wie Doll
    HAND = FUSS = 1.75   # Runde 6b (Prüfer 6a: mit 1,5 noch gleich): 1,75
    if GRAK: ARM, HAND, FUSS = 1.0, 1.15 * 1.08, 1.0     # Doll hobgoblin: Arme 1,0, Hände 1,08 (zur Leute-Hand 1,15), Stiefel bleiben
    if KOB:   # Doll kobold: Hände 1,2, Füße 1,45 (Goblin 1,3 und 1,3), im selben Verhältnis vergrößert wie beim Goblin
        HAND, FUSS = 1.75 * 1.2 / 1.3, 1.75 * 1.45 / 1.3
        # Runde 1b (Prüfer 1a: Hände und Füße nicht groß, Beine lang und dünn, Kopf klein): größer, Beine kürzer, Kopf 1/3,7
        HAND, FUSS = 2.1, 2.5
        HAND = 2.5   # Runde 1c (Prüfer 1b: Hände klein)
        HAND = 3.1   # Runde 3 (Diogenes r2c (a): Hände klein, Faust kaum erkennbar)
        FUSS = 1.95  # Runde 3c (Prüfer 3b: „Clownsfüße“, mit dem Schwanz ein Känguru-Dreibein): kleiner
        if ENTWURF: HAND, FUSS = 1.9, 1.6   # Entwurf r2 (Nahbild r1: Hände wie Felsbrocken)
    for s in 'RL':
        sh = J['sh' + s][0].copy()
        arm_bones = [('sh' + s, 'up' + s), ('up' + s, 'el' + s), ('el' + s, 'fo' + s), ('fo' + s, 'wr' + s)]
        all_b = [(a, b) for a, b in E if a != 'chestTop' or b in ('shR', 'shL')]
        def arm_fn(V, sh=sh, arm_bones=arm_bones, all_b=all_b):
            D = np.stack([seg_dist(V, a, b) for a, b in all_b], 1)
            near = np.argmin(D, 1)
            isarm = np.isin(near, [all_b.index(b) for b in arm_bones])
            # weich ab der Schulter: unter der Schulter wächst der Abstand nach unten um ARM
            dz = np.clip(sh.z - V[:, 2], 0, None)
            V = V.copy(); V[isarm, 2] = V[isarm, 2] - dz[isarm] * (ARM - 1)
            return V
        objs = [o for o in meshes() if o.name in ('body', 'chain')]
        world_apply(objs, arm_fn)
        wr_old = J['wr' + s][0].copy()
        for k_ in ('up', 'el', 'fo', 'wr'):
            p = J[k_ + s][0]; J[k_ + s][0] = Vector((p.x, p.y, p.z - max(0.0, sh.z - p.z) * (ARM - 1)))
        d = J['wr' + s][0] - wr_old
        hand = bpy.data.objects['hand' + s]
        HK = HAND / 1.15                                    # held3 macht Leute-Hände 1,15
        w_ = J['wr' + s][0]
        world_apply([hand], lambda V, d=d, w_=w_: (V + np.array(d) - np.array(w_)) * HK + np.array(w_))
        # Füße: länger und breiter um 1,3 (um das Fußgelenk), Zehen mit
        an = J['ankle' + s][0].copy()
        foot_b = [('ankle' + s, 'heel' + s), ('ankle' + s, 'ball' + s), ('ball' + s, 'toe' + s)]
        def foot_fn(V, an=an, foot_b=foot_b):
            D = np.stack([seg_dist(V, a, b) for a, b in E], 1); near = np.argmin(D, 1)
            isf = np.isin(near, [E.index(b) for b in foot_b]) & (V[:, 2] < an.z + 3)
            V = V.copy(); A = np.array(an)
            V[isf, :2] = A[:2] + (V[isf, :2] - A[:2]) * FUSS
            return V
        world_apply([body], foot_fn)
        for k_ in ('heel', 'ball', 'toe'):
            p = J[k_ + s][0]; J[k_ + s][0] = Vector((an.x + (p.x - an.x) * FUSS, an.y + (p.y - an.y) * FUSS, p.z))

    # ---- 3. Maßstab: Schulter des Goblins bei 0,734 der Größe (Doll: chinY − 0,033 H), Kopf 1/4,2 der Größe
    Hg = H_GOB * K['groesse']
    sh_z = J['shR'][0].z
    F = (0.75 if KOB else (0.81 if GRAK else 0.734)) * Hg / sh_z     # Zentimeter je Einheit jetzt → Goblin (Kobold: kurzer Hals, Doll neckK 0,55; Grak wie ein Mensch)
    k = Hg / HEADS / F                       # Kopflänge in heutigen Einheiten
    nt_ = J['neckTop'][0]
    C = Vector((nt_.x, nt_.y - 0.1 * k, nt_.z + 0.40 * k))     # Kopfmitte (Doll headC), etwas vor dem Hals
    def D(x, y, z):   # Doll-Kopfraum (rechts, hoch, vorn) in Vielfachen von k -> Blender (der Goblin blickt nach −Y)
        return C + Vector((-x * k, -z * k, y * k))

    # ---- 4. Kopf nach Doll.goblinHead: breiter flacher Schädel, vorgeschobener Kiefer, tiefe Braue, lange Hakennase
    parts = []
    def ell(c, r):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=4, radius=1.0)
        for v in bm.verts: v.co = D(c[0] + v.co.x * r[0], c[1] + v.co.z * r[1], c[2] - v.co.y * r[2])
        me = bpy.data.meshes.new('gk'); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new('gk', me); scn.collection.objects.link(o); parts.append(o)
    def cone(a, b, ra, rb, n=8):
        for i in range(n + 1):
            t = i / n; c = [a[j] + (b[j] - a[j]) * t for j in range(3)]; r = ra + (rb - ra) * t
            ell(c, (r, r, r))
    # Runde 5 (Chef 23:33: kein Klon der Vorlage, düster und erwachsen; Prüfer Runde 4: hohe glatte Kuppel „wie Dobbi“, kein
    # Brauenwulst, Kiefer schmal ohne Unterbiss): Schädel flach und nach vorn geschoben, schwerer Wulst, breiter Unterkiefer vor
    def ell_lang(c, rx, rl, rd, along):
        """Ellipsoid in Doll-Kopfraum: Breite rx, Länge rl entlang along (y, z), Dicke rd quer dazu (wie Doll tilted)."""
        ay, az = along; n_ = math.hypot(ay, az); ay, az = ay / n_, az / n_
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=4, radius=1.0)
        for v in bm.verts:
            l_, d_ = v.co.y * rl, v.co.z * rd
            v.co = D(c[0] + v.co.x * rx, c[1] + l_ * ay + d_ * az, c[2] + l_ * az - d_ * ay)
        me = bpy.data.meshes.new('gk'); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new('gk', me); scn.collection.objects.link(o); parts.append(o)
    if SAGE:
        # altes, hageres Gesicht: hoher schmaler Schädel, Wangenknochen, eingefallene Wangen, langes spitzes Kinn, Hakennase
        ell((0.0, 0.08, -0.03), (0.33, 0.37, 0.39))
        for sd in (-1, 1): ell((sd * 0.2, -0.04, 0.2), (0.11, 0.07, 0.11))
        ell((0.0, -0.2, 0.12), (0.25, 0.22, 0.27))
        ell((0.0, -0.4, 0.24), (0.13, 0.11, 0.13))
        ell((0.0, 0.1, 0.31), (0.33, 0.075, 0.13))
        cone((0.0, 0.06, 0.4), (0.0, -0.07, 0.62), 0.08, 0.065)
        cone((0.0, -0.07, 0.62), (0.0, -0.2, 0.56), 0.065, 0.03, n=6)
        cone((0.0, -0.6, -0.2), (0.0, -0.1, -0.1), 0.17, 0.16)
    elif MOOS:
        # wie ein Aststumpf: hoher schmaler Schädel, oben abgebrochen, schmaler Kiefer, Rindenwulst über tiefen Augenhöhlen, Astknoten als Nase
        ell((0.0, 0.1, -0.03), (0.3, 0.42, 0.35))
        cone((0.0, 0.32, -0.06), (0.05, 0.6, -0.14), 0.22, 0.13, n=6)
        ell((0.0, -0.24, 0.1), (0.21, 0.26, 0.24))
        ell((0.0, 0.1, 0.3), (0.31, 0.065, 0.11))
        cone((0.0, 0.03, 0.36), (0.0, -0.1, 0.52), 0.065, 0.04, n=6)
        cone((0.0, -0.6, -0.2), (0.0, -0.1, -0.1), 0.13, 0.13)
    elif KOB:
        # Doll.koboldHead: kleiner runder Schädel, lange schmale Schnauze, am Ende etwas nach unten, der Kiefer offen darunter
        # Runde 1e (Prüfer 1d: runde Schädeldecke wie ein kahler Menschenkopf, von vorn ein hohes schmales Gesicht): flacher,
        # breiter Schädel, die Stirn läuft als Keil in die Schnauze (Echse), Augenwülste seitlich
        # Runde 3d (Prüfer 3c: Ratte oder Hyäne, runder Höcker oben am Kopf wie ein Ohr): Schädel flacher (Oberkante 0,25 statt
        # 0,30), die Schuppen über den Augen flache Leisten entlang der Schnauze statt runder Buckel über dem Scheitel
        ell((0.0, 0.08, -0.1), (0.3, 0.17, 0.34))
        ell_lang((0.0, 0.08, 0.12), 0.2, 0.3, 0.12, (0.12, 1.0))
        # Runde 1c (Prüfer 1b: Schnauze hängt wie ein Rüssel vor der Brust, kein Hals, Kopf schwebt über dem Rumpf): Schnauze
        # waagerecht nach vorn, ein kräftiger Hals vom Nacken unter den Schädel
        ell_lang((0.0, 0.02, 0.38), 0.15, 0.42, 0.11, (0.1, 1.0))
        cone((0.0, -0.6, -0.24), (0.0, -0.06, -0.12), 0.23, 0.2)   # Runde 1d (Prüfer 1c: dünn wie eine Giraffe)
        # Runde 1b (Prüfer 1a: „Hunde- oder Pferdekopf“, Kiefer, Zähne, Kragen, Kamm nicht zu sehen): Kiefer weiter offen, Kragen
        # und Kamm größer, Zähne und Hörner dicker (das Netz wird auf 6000 Dreiecke gebracht, Feines verschwindet)
        # Runde 1c (Prüfer 1b: Unterkiefer klappt steil weg, Kragen und Hörner verschmelzen zu zwei Fuchsohren): Kiefer 28° offen
        # vom Gelenk unter dem Auge (KG, KR), Kragenzacken flach nach hinten unten, der obere (wie ein Ohr) entfällt
        ell_lang((0.0, KG[0] + 0.35 * KR[0] + 0.03 * KR[1], KG[1] + 0.35 * KR[1] - 0.03 * KR[0]), 0.12, 0.36, 0.06, KR)
        for sd in (-1, 1):
            # Runde 3b (Prüfer 3a: das Auge ein Funke im Mundwinkel): Auge und Schuppe darüber höher und weiter zurück
            # Runde 3c (Prüfer 3b: Auge rund im Mundwinkel): Auge hoch an der Schädelwurzel, die Schuppe darüber mit
            ell_lang((sd * 0.15, 0.2, 0.1), 0.06, 0.17, 0.045, (0.2, 1.0))         # schwere Schuppen über den Augen (Leiste)
            # Runde 3 (Diogenes r2c (c): zwei schwarze Zacken am Hinterkopf wie ein zweiter Rachen; Prüfer 2c: Kragen fehlt): die
            # Zacken entfallen, der Kragen ist ein Fächer aus Haut zwischen Stacheln (Abschnitt 4k)
    elif GRAK:
        # Doll.hobgoblinHead: Schädel, kräftiger Kiefer, breite platte Nase, schwere Stirn
        ell((0.0, 0.06, -0.03), (0.37, 0.45, 0.43))
        ell((0.0, -0.2, 0.08), (0.32, 0.27, 0.32))
        ell((0.0, -0.08, 0.38), (0.1, 0.1, 0.07))
        ell((0.0, 0.1, 0.3), (0.31, 0.08, 0.13))
    else:
        ell((0.0, 0.02, 0.0), (0.4, 0.3, 0.42))            # Schädel flach, hinten tief
        ell((0.0, -0.18, 0.12), (0.38, 0.24, 0.32))        # Wangen und breiter Kiefer
        ell((0.0, -0.32, 0.26), (0.32, 0.13, 0.22))        # Unterkiefer vor dem Oberkiefer (Unterbiss)
        # Schamane Runde 3 (nachgestellt: Augen im Schatten der Braue): Wulst flacher und weniger weit vor
        ell((0.0, 0.1, 0.3) if ART == 'goblin_shaman' else (0.0, 0.09, 0.34), (0.36, 0.07, 0.1) if ART == 'goblin_shaman' else (0.36, 0.09, 0.14))   # Brauenwulst
        # Runde 4 (Chef 21:12, Vorlage Doll.goblinHead 1:1; Runde 2/3 lasen sich als Rüssel): lange Nase, an der Spitze nach unten
        # Runde 5 (Prüfer Runde 4: Nase ohne Haken): Rücken gerade vor, dann deutlich nach unten zum Haken über der Lippe
        cone((0.0, 0.04, 0.42), (0.0, -0.1, 0.68), 0.085, 0.06)
        cone((0.0, -0.1, 0.68), (0.0, -0.17, 0.7), 0.06, 0.05, n=4)
        cone((0.0, -0.17, 0.7), (0.0, -0.25, 0.6), 0.05, 0.025)
    bpy.ops.object.select_all(action='DESELECT')
    for o in parts: o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join()
    head = bpy.context.active_object; head.name = 'head'
    rm = head.modifiers.new('vox', 'REMESH'); rm.mode = 'VOXEL'; rm.voxel_size = 0.012 * k
    # Runde 4 (Prüfer: kein Brauenwulst, Nase ohne Absatz ins Kinn, Kiefer spitz): weniger glätten, sonst verschwimmen die Teile
    sm = head.modifiers.new('glatt', 'SMOOTH'); sm.factor = 0.5; sm.iterations = 2
    bpy.ops.object.modifier_apply(modifier='vox'); bpy.ops.object.modifier_apply(modifier='glatt')
    if ART == 'goblin_shaman':
        # Runde 3 (nachgestellt, frontal NAH=gob1 NAHVORN=0: mit vollem Netz liegt der Blutstreifen senkrecht auf der Nase, nach dem
        # Abbau auf 6000 Dreiecke in rig.py schräg zur linken Flanke, gezackt): rig.py baut nach dem Backen ab und verschiebt dabei
        # die Bildkoordinaten. Der Kopf wird darum schon hier auf sein Maß gebracht, erst danach bemalt, und bleibt in rig.py ganz
        drei_ = sum(len(p.vertices) - 2 for p in head.data.polygons)
        dc = head.modifiers.new('dc', 'DECIMATE'); dc.ratio = min(1.0, 2400 / drei_); dc.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier='dc')
    # Haut: Runzeln und Warzen (Höhe entlang der Normale), Mund als Kerbe
    hv = head.data
    bm = bmesh.new(); bm.from_mesh(hv); bm.normal_update()
    inv = lambda p: ((-(p.x - C.x)) / k, (p.z - C.z) / k, (-(p.y - C.y)) / k)     # Blender -> Doll-Kopfraum
    INK = []; SCAR = []; KALK = []; RUSS = []
    for v in bm.verts:
        x, y, z = inv(v.co)
        if SAGE:
            front = max(0.0, min(1.0, (z - 0.12) / 0.12))
            wr = 0.012 * math.sin(y * 55.0) * max(0.0, min(1.0, (y - 0.12) / 0.05)) * front              # Stirnfalten
            falt = 0.008 * math.sin((y + abs(x) * 0.8) * 70.0) * front * max(0.0, min(1.0, (0.08 - y) / 0.1))   # Falten an Wange und Hals
            cheek = sum(math.exp(-(((x - sd * 0.2) / 0.09) ** 2 + ((y + 0.17) / 0.1) ** 2)) for sd in (-1, 1)) * front
            mouth = math.exp(-((y - (-0.27 - 0.1 * (x / 0.2) ** 2)) / 0.03) ** 4) * max(0.0, 1 - (abs(x) / 0.2) ** 4) * front
            sock = sum(math.exp(-(((x - sd * 0.16) / 0.09) ** 2 + ((y + 0.005) / 0.055) ** 2)) for sd in (-1, 1)) * front
            v.co = v.co + v.normal * (k * (wr + falt - 0.05 * cheek - 0.04 * mouth - 0.025 * sock))
            INK.append(min(1.0, 1.2 * mouth + 1.4 * sock + 0.4 * cheek + 30.0 * max(0.0, -wr - falt))); SCAR.append(0.0); continue
        if MOOS:
            front = max(0.0, min(1.0, (z - 0.12) / 0.12))
            rille = math.sin(x * 38.0 + 3.0 * noise.noise(v.co * (3.0 / k)))                                 # Längsrillen der Rinde
            knot = max(0.0, noise.noise(v.co * (5.0 / k)))
            mouth = math.exp(-((y - (-0.27 + 0.03 * math.sin(x * 40.0))) / 0.025) ** 4) * max(0.0, 1 - (abs(x) / 0.17) ** 4) * front   # Riss
            sock = sum(math.exp(-(((x - sd * 0.15) / 0.085) ** 2 + ((y + 0.005) / 0.07) ** 2)) for sd in (-1, 1)) * front
            v.co = v.co + v.normal * (k * (0.03 * rille + 0.02 * knot - 0.07 * sock - 0.05 * mouth))
            INK.append(min(1.0, 1.3 * mouth + 1.3 * sock + 0.8 * max(0.0, -rille))); SCAR.append(0.0); continue
        if KOB:
            # Schuppen: flache Buckel (Zellen aus dem Rauschen), Nüstern an der Schnauzenspitze, dunkler Rand am Maul (koboldFace)
            sc = 0.008 * max(0.0, noise.noise(v.co * (14.0 / k)) + 0.15)
            v.co = v.co + v.normal * (k * sc)
            nos = sum(math.exp(-(((x - sd * 0.05) / 0.03) ** 2 + ((y - 0.05) / 0.03) ** 2 + ((z - 0.76) / 0.05) ** 2)) for sd in (-1, 1))
            lip = math.exp(-((y + 0.1) / 0.025) ** 2) * max(0.0, min(1.0, (z - 0.25) / 0.05)) * (1 if abs(x) < 0.13 else 0)
            INK.append(min(1.0, 1.4 * nos + 0.7 * lip)); SCAR.append(0.0); continue
        front = max(0.0, min(1.0, (z - 0.15) / 0.12))
        if GRAK:
            # Doll.hobgoblinFace: schmaler grimmiger Mund (Lippen über den Zähnen zurückgezogen), schwarze Kriegsbemalung als Band
            # über beide Augen von (±0,05; 0,06) nach (±0,32; −0,06), Narbe die Wange hinab von (0,2; 0,12) nach (0,26; −0,22)
            mouth = math.exp(-((y + 0.27) / 0.03) ** 4) * max(0.0, 1 - (abs(x) / 0.14) ** 4) * front
            v.co = v.co + v.normal * (k * (0.004 * max(0.0, noise.noise(v.co * (5.0 / k))) - 0.03 * mouth))
            ax_ = abs(x); t = max(0.0, min(1.0, (ax_ - 0.05) / 0.27)); paint = math.exp(-((y - (0.06 - 0.12 * t)) / 0.045) ** 4) * (1 if 0.03 < ax_ < 0.36 else 0)
            sock = sum(math.exp(-(((x - sd * 0.15) / 0.08) ** 2 + ((y - 0.0) / 0.05) ** 2)) for sd in (-1, 1)) * front
            INK.append(min(1.0, 1.2 * mouth + 1.0 * paint * front + 0.5 * sock))
            ax, ay, bx, by = 0.2, 0.12, 0.26, -0.22
            t = max(0.0, min(1.0, ((x - ax) * (bx - ax) + (y - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2)))
            SCAR.append(math.exp(-(math.hypot(x - (ax + t * (bx - ax)), y - (ay + t * (by - ay))) / 0.016) ** 2) * front)
            continue
        # Runzeln quer über die Stirn, Warzen
        wr = 0.006 * math.sin(y * 60.0) * max(0.0, min(1.0, (y - 0.12) / 0.05)) * front
        wart = 0.012 * max(0.0, noise.noise(v.co * (6.0 / k)) - 0.45) * 4.0
        # Mund: breite grimmige Kerbe (Doll goblinFace: Linie bei y −0,28, Breite ±0,2)
        # Runde 6 (Sokrates 00:5x: Maul als Fratze, die in Spielgröße liest; Prüfer Runde 5: gefletschtes Maul nicht lesbar):
        # offen und breiter, die Winkel tief nach unten gezogen, tiefer eingekerbt; darin zwei Reihen Zähne
        # Runde 6b (Prüfer 6a: in Spielgröße ein Fleck von 3–5 Bildpunkten): noch breiter und höher
        yc = -0.285 - 0.08 * (x / 0.26) ** 2
        mouth = math.exp(-((y - yc) / 0.05) ** 4) * max(0.0, 1 - (abs(x) / 0.28) ** 4) * front
        v.co = v.co + v.normal * (k * (wr + wart - 0.06 * mouth))
        # Tusche: Mundlinie, Schatten der tiefen Augenhöhlen unter der Braue
        sock = sum(math.exp(-(((x - sd * 0.17) / 0.1) ** 2 + ((y - 0.01) / 0.06) ** 2)) for sd in (-1, 1)) * front
        if ART == 'goblin_shaman':
            # Totenschädel (Doll.shamanPaint): Augenhöhlen rußschwarz, am Rand zerfranst, ein Lauf über die Wange hinab; der
            # Blutstreifen von der Braue über den Nasenrücken
            # Runde 3 (Sokrates, billigen/3487-schamane-r2; nachgestellt in der Nahaufnahme NAH=gob1): die Höhlen (je 0,15 × 0,11,
            # Faktor 2,2) flossen in der Mitte zu einem Balken zusammen (bei x = 0 noch 70 % Tusche); jetzt zwei runde Höhlen mit
            # hartem Rand als eigene Farbe (Attribut „russ“), dazwischen Kalk; der Streifen endete an der Nasenwurzel (y −0,02) und
            # lag damit nur auf der Stirn, jetzt bis zum Haken; die gemalten Zahnstriche über dem Mund („Gekritzel“) entfallen
            rs = 0.0
            for sd in (-1, 1):
                rag = 1.0 + 0.16 * math.sin(x * 47.0 + y * 29.0 + sd * 2.0)
                # Runde 3b (Prüfer 3a: der Ring um das Auge zu dünn, der Lauf zum Hauer liest sich als Gekritzel): größer, ohne Lauf
                d2 = ((x - sd * 0.16) / 0.112) ** 2 + ((y + 0.005) / 0.098) ** 2
                rs = max(rs, max(0.0, min(1.0, (rag - d2) * 9.0)))   # Runde 3d (Prüfer 3c: verwischt): härterer Rand
            rs *= front; sock = 0.0
            blood = math.exp(-(x / 0.04) ** 4) * max(0.0, min(1.0, (0.22 - y) / 0.03)) * max(0.0, min(1.0, (y + 0.13) / 0.03)) * front
            rag2 = 1.0 + 0.12 * math.sin(x * 31.0 + y * 17.0)
            # Runde 3b (Prüfer 3a: Maske mit Kante zu Grün an Wange und Schläfe; gelbe Hauer auf Weiß am Kinn als Gekritzel): breiter
            # bis zu den Schläfen, weicher Rand, unten nur bis zur Oberlippe, Kinn und Kiefer bleiben dunkel
            KALK.append(front * max(0.0, min(1.0, (1.0 - ((x / 0.42) ** 2 + ((y + 0.02) / 0.3) ** 2) * rag2 ** -2) * 2.5))
                        * max(0.0, min(1.0, (y + 0.21) / 0.05)))
            RUSS.append(rs)
        INK.append(min(1.0, 1.2 * mouth + (1.0 if ART == 'goblin_shaman' else 0.8) * sock))   # Runde 5: Augen im Schatten der Braue (Prüfer Runde 4)
        if ART == 'goblin_shaman':
            SCAR.append(min(1.0, 1.4 * blood)); continue
        # alte Narbe schräg über das linke Auge (Doll: von (−0,2; 0,16) nach (−0,1; −0,12))
        ax, ay, bx, by = -0.2, 0.16, -0.1, -0.12
        t = max(0.0, min(1.0, ((x - ax) * (bx - ax) + (y - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2)))
        dd = math.hypot(x - (ax + t * (bx - ax)), y - (ay + t * (by - ay)))
        SCAR.append(math.exp(-(dd / 0.018) ** 2) * front)
    bm.to_mesh(hv); bm.free()
    for nm, vals in (('ink', INK), ('narbe', SCAR)) + ((('kalk', KALK), ('russ', RUSS)) if KALK else ()):
        a = hv.attributes.new(nm, 'FLOAT', 'POINT'); a.data.foreach_set('value', vals)
    hv.materials.append(M['gesicht'])
    for p in hv.polygons: p.use_smooth = True
    head.parent = root; head.matrix_parent_inverse = root.matrix_world.inverted()

    def mesh_from(name, verts, faces, m, parent=True):
        me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts], [], faces); me.update()
        o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
        for p in me.polygons: p.use_smooth = True
        if parent: o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        return o

    # Ohren: weit zur Seite und nach oben hinten zur Spitze (Doll), flach wie ein Blatt, zum Gesicht hin gewölbt
    # (rund wie bei Doll lasen sie sich in 3D als Hörner: Ratte, Prüfer Runde 6)
    # Runde 2 (Prüfer Runde 1: „dünn wie Hörner mit dunklen Spitzen“): breite Lappen wie ein Blatt, fast waagerecht, die Spitze
    # hängt etwas, stumpf statt nadelspitz (die Tusche machte die dünne Spitze schwarz), Kerben oben und unten
    # Runde 4 (Chef 21:12, Vorlage 1:1; Runde 2/3 hängend „wie Dobbi“): Mittellinie und Breite wie Doll, seitlich hoch und
    # spitz nach hinten: Ansatz (0,36; −0,02; −0,04), Knick (0,62; 0,12; −0,12), Spitze (0,98; 0,32; −0,22), halbe Breite 0,12 → 0,07 → 0,012
    for sd in (-1, 1):
        # Runde 5 (Prüfer Runde 4: stabdünn, ohne Blattfläche, hinteres wie ein Fühler; Diogenes: waagerecht): breites Blatt,
        # steiler hoch und weiter nach hinten
        # Runde 5b (Prüfer 5a: „wie Hörner oder Fühler“, steil nach oben): flacher zur Seite, Spitze nach hinten
        # Runde 6 (Prüfer Runde 5: das ferne Ohr steht steil, beide wie Fühler): fast waagerecht zur Seite, Spitze kaum höher
        # Runde 6b (Prüfer 6a: das ferne Ohr steht in der Aufsicht weiter steil): die Spitze hängt etwas
        P0, P1, P2 = (0.36, -0.04, -0.06), (0.66, -0.01, -0.2), (1.0, -0.04, -0.34)
        W0, W1 = 0.17, 0.13
        if SAGE: P0, P1, P2 = (0.32, -0.02, -0.04), (0.46, -0.03, -0.1), (0.6, -0.1, -0.16); W0, W1 = 0.1, 0.07   # klein, hängend
        if GRAK:   # Doll hobgoblin: spitz, zurückgesetzt, kleiner als beim Goblin, Spitze nach hinten oben
            P0, P1, P2 = (0.33, -0.02, -0.04), (0.45, 0.05, -0.12), (0.6, 0.14, -0.22); W0, W1 = 0.1, 0.07
        n_u, n_v = 14, 7
        V_ = []; F_ = []
        for i in range(n_u + 1):
            t = i / n_u
            if t <= 0.42:
                u = t / 0.42; A_, B_, ra, rb = P0, P1, W0, W1
            else:
                u = (t - 0.42) / 0.58; A_, B_, ra, rb = P1, P2, W1, 0.015
            cx = sd * (A_[0] + (B_[0] - A_[0]) * u); cy = A_[1] + (B_[1] - A_[1]) * u; cz = A_[2] + (B_[2] - A_[2]) * u
            w = ra + (rb - ra) * u
            for j in range(n_v + 1):
                s_ = j / n_v * 2 - 1                       # über die Breite: unten (−1) bis oben (+1)
                cup = 0.04 * (1 - s_ * s_) * (1 - 0.7 * t)   # Mulde zur Vorderseite
                nick = 0.02 * (1 if (i == 9 and s_ < -0.6) else 0)   # eine Kerbe unten
                V_.append(D(cx, cy + s_ * w * 0.85 + nick, cz + s_ * w * 0.35 + cup))
        for i in range(n_u):
            for j in range(n_v):
                a = i * (n_v + 1) + j; F_.append((a, a + 1, a + n_v + 2, a + n_v + 1) if sd > 0 else (a, a + n_v + 1, a + n_v + 2, a + 1))
        e = mesh_from('ear', V_, F_, M['haut'])
        so = e.modifiers.new('so', 'SOLIDIFY'); so.thickness = 0.05 * k; so.offset = 0
        sb = e.modifiers.new('sb', 'SUBSURF'); sb.levels = 1
        bpy.context.view_layer.objects.active = e
        for md in list(e.modifiers): bpy.ops.object.modifier_apply(modifier=md.name)
    # zwei untere Hauer über der Oberlippe, eine Reihe schiefer gelber Zähne im Mundspalt
    def tooth(a, b, ra, rb, name='head_zahn'):
        bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=8, radius1=ra * k, radius2=rb * k, depth=1.0)
        A, B = D(*a), D(*b); d = B - A
        q = d.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
        M4 = Matrix.Translation((A + B) / 2) @ q @ Matrix.Diagonal((1, 1, d.length, 1))
        for v in bm.verts: v.co = M4 @ v.co
        me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(M['zahn'])
        o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
    for sd in (-1, 1):
        # Doll: zwei untere Hauer über der Oberlippe; dort (z 0,33–0,37) lägen sie im 3D-Kiefer, darum vor die Lippe gesetzt
        # Runde 5 (Prüfer Runde 4: nur einer sichtbar und zu klein): zwei kräftige Hauer aus dem vorgeschobenen Unterkiefer,
        # leicht nach außen, über die Oberlippe bis neben die Nase
        # Runde 5b (Prüfer 5a: nur einer am Kinn sichtbar): der Unterkiefer reicht bis z 0,48, darum davor
        if GRAK:   # Doll: lange Hauer aus dem Unterbiss bis über die Oberlippe
            tooth((sd * 0.14, -0.33, 0.33), (sd * 0.19, -0.05, 0.4), 0.05, 0.012); continue
        tooth((sd * 0.16, -0.38, 0.5), (sd * 0.22, -0.08, 0.55), 0.06, 0.014)
    # Runde 6 (Fratze): untere Reihe länger und dicker, dazu eine obere Reihe nach unten, schief und lückig
    for t_ in (() if GRAK else range(-3, 4)):
        if t_ in (-3, 3): continue
        yc_ = -0.285 - 0.08 * (t_ * 0.06 / 0.26) ** 2
        tooth((t_ * 0.06, yc_ - 0.055, 0.46), (t_ * 0.06 + 0.008 * t_, yc_ + 0.01, 0.5), 0.04, 0.014)
    for t_ in (() if GRAK else (-2.5, -1.4, -0.5, 0.6, 1.5, 2.4)):
        yc_ = -0.285 - 0.08 * (t_ * 0.06 / 0.26) ** 2
        tooth((t_ * 0.06, yc_ + 0.05, 0.47), (t_ * 0.06 - 0.006 * t_, yc_ - 0.01 - 0.006 * (abs(t_) % 1), 0.5), 0.034, 0.012)
    # Augen: schmal, gelb, tief unter der Braue, mit dunklem Schlitz (Doll goblinFace: Strich von (0,1; −0,01) nach (0,22; 0),
    # außen etwas höher; Runde 4: Runde 2/3 hatten runde Punktaugen, „drollig“)
    for sd in (-1, 1):
        bm = bmesh.new(); UVK.uvkugel(bm, u_segments=16, v_segments=10, radius=1.0)
        # Schamane Runde 3 (nachgestellt: grüne Schlitze 1–3 px tief unter der Braue): größer und weiter vorn, mitten in der Höhle
        ey, ez = (0.032, 0.385) if ART == 'goblin_shaman' else ((0.02, 0.37) if GRAK else (0.016, 0.36))
        if ENTWURF: ey, ez = (0.022 if SAGE else 0.02), (0.345 if SAGE else 0.3)   # Entwurf r3 (Nahbild r2: Augen als flache Scheiben vor dem Gesicht): in der Höhle
        for v in bm.verts: v.co = D(sd * 0.16 + v.co.x * (0.078 if SAGE else 0.065), -0.01 + v.co.z * ey + 0.083 * 0.065 * v.co.x * sd, ez - v.co.y * 0.035)
        me = bpy.data.meshes.new('eye'); bm.to_mesh(me); bm.free()
        eo = bpy.data.objects.new('eye', me); scn.collection.objects.link(eo); me.materials.append(M['auge'])
        eo.parent = root; eo.matrix_parent_inverse = root.matrix_world.inverted()
        for p in me.polygons: p.use_smooth = True
        bm = bmesh.new(); UVK.uvkugel(bm, u_segments=8, v_segments=6, radius=1.0)
        pr = (0.022, 0.024, 0.413) if ART == 'goblin_shaman' else ((0.012, 0.016, 0.396) if GRAK else (0.012, 0.015, 0.387))
        if ENTWURF: pr = (0.013, 0.03, ez + 0.028) if SAGE else (0.014, 0.016, ez + 0.027)
        for v in bm.verts: v.co = D(sd * 0.15 + v.co.x * pr[0], -0.011 + v.co.z * pr[1], pr[2] - v.co.y * 0.012)
        me = bpy.data.meshes.new('eye_pupille'); bm.to_mesh(me); bm.free()
        po = bpy.data.objects.new('eye_pupille', me); scn.collection.objects.link(po); me.materials.append(M['pupille'])
        po.parent = root; po.matrix_parent_inverse = root.matrix_world.inverted()
    # ein paar strähnige Haare oben auf dem Schädel (Doll: „a few lank strands“)
    # Runde 5c (Prüfer 5b: Strähne sticht durch die Kappe): nur ohne Kopfbedeckung
    if GRAK:
        # Kriegerzopf (Doll): Knoten am Scheitel, der Zopf fällt über den Hinterkopf auf den Nacken; sonst kahl
        parts = []
        ell((0.0, 0.47, -0.2), (0.11, 0.09, 0.11))
        cone((0.0, 0.47, -0.2), (0.0, 0.3, -0.42), 0.08, 0.07, n=6)
        cone((0.0, 0.3, -0.42), (0.0, -0.3, -0.52), 0.07, 0.045, n=10)
        bpy.ops.object.select_all(action='DESELECT')
        for o in parts: o.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join()
        zo = bpy.context.active_object; zo.name = 'hair_zopf'
        rm = zo.modifiers.new('vox', 'REMESH'); rm.mode = 'VOXEL'; rm.voxel_size = 0.02 * k
        bpy.ops.object.modifier_apply(modifier='vox')
        zo.data.materials.append(M['haar'])
        for p in zo.data.polygons: p.use_smooth = True
        zo.parent = root; zo.matrix_parent_inverse = root.matrix_world.inverted()
    for i, (ox, oz) in enumerate(((0.0, -0.1), (0.07, -0.05), (-0.06, -0.14)) if not K['kopf'] and not GRAK and not ENTWURF else ()):
        # Runde 5b (Prüfer 5a: schwebte über dem flachen Schädel): auf die Kopfhaut, Oberkante y 0,32, hinten abfallend
        pts = [D(ox + 0.02 * t, 0.315 - 0.14 * t * t, oz - 0.3 * t) for t in (0.0, 0.25, 0.5, 0.75, 1.0)]
        V_ = []; F_ = []
        for j, p in enumerate(pts):
            w = 0.028 * k * (1 - 0.8 * j / 4)
            V_ += [p + Vector((w, 0, 0)), p + Vector((-w, 0, 0))]
        for j in range(len(pts) - 1): F_.append((2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2))
        hs = mesh_from('hair_straehne', V_, F_, M['haar'])
        so = hs.modifiers.new('so', 'SOLIDIFY'); so.thickness = 0.012 * k; so.offset = 0
        bpy.context.view_layer.objects.active = hs; bpy.ops.object.modifier_apply(modifier='so')

    if KOB and ENTWURF:
        # ---- 4e. Entwürfe: keine Hauer und Zähne; sage: Bart, Brauen, strähniges Haar um die Glatze; moos: tote Zweige, Moospolster
        for o in [o for o in meshes() if o.name.startswith(('head_zahn',) + (('ear',) if MOOS else ()))]:
            bpy.data.objects.remove(o)
        def klump(name, m, vox, rauh):
            bpy.ops.object.select_all(action='DESELECT')
            for o in parts: o.select_set(True)
            bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join()
            o = bpy.context.active_object; o.name = name
            rm = o.modifiers.new('vox', 'REMESH'); rm.mode = 'VOXEL'; rm.voxel_size = vox * k
            bpy.ops.object.modifier_apply(modifier='vox')
            bm = bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
            for v in bm.verts: v.co = v.co + v.normal * (k * rauh * noise.noise(v.co * (9.0 / k)))
            bm.to_mesh(o.data); bm.free()
            o.data.materials.append(m)
            for p in o.data.polygons: p.use_smooth = True
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        sa = {'kappe': 0, 'schild': 1, 'fell': 2}.get(kit, 0)   # je Kit etwas anders (drei Varianten)
        if SAGE:
            parts = []
            bl = (1.0, 0.75, 1.15)[sa]                           # Bartlänge
            ell((0.0, -0.33, 0.27), (0.2, 0.12, 0.14))                                           # Ansatz an Kinn und Kiefer
            for x_, l_, z_, r_ in ((0.0, 0.8, 0.3, 0.085), (-0.1, 0.55, 0.27, 0.07), (0.11, 0.66, 0.26, 0.07), (-0.19, 0.36, 0.2, 0.055), (0.2, 0.44, 0.19, 0.055)):
                cone((x_, -0.33, z_), (x_ * 1.25 + 0.03 * math.sin(x_ * 40.0), -0.33 - l_ * bl, z_ - 0.04), r_, 0.02)   # verfilzte Strähnen, ungleich lang
            for sd in (-1, 1):
                cone((sd * 0.05, -0.2, 0.45), (sd * 0.21, -0.43, 0.36), 0.05, 0.03, n=5)        # hängender Schnurrbart
                ell((sd * 0.16, 0.115, 0.41), (0.11, 0.035, 0.045))                                # buschige Brauen
                cone((sd * 0.31, 0.12, 0.0), (sd * 0.37, -0.45, -0.05), 0.09, 0.035)             # Strähnen über den Ohren
                cone((sd * 0.2, 0.2, -0.3), (sd * 0.27, -0.5, -0.32), 0.12, 0.04)
            if sa != 1: cone((0.0, 0.25, -0.38), (0.0, -0.55, -0.42), 0.17, 0.06)                 # Nacken, die Glatze bleibt frei; Variante 2 fast kahl
            if sa == 2:                                                                           # Variante 3: dünne Strähnen quer über den Schädel
                for x_ in (-0.14, 0.0, 0.15): cone((x_, 0.44, 0.1), (x_ * 1.6, 0.3, -0.36), 0.04, 0.03, n=6)
            klump('head_bart', M['haar'], 0.025, 0.02)
        if MOOS:
            parts = []
            zw = (((0.08, 0.5, -0.08), (0.3, 0.98, -0.26), 0.055, 0.028), ((0.2, 0.74, -0.17), (0.46, 0.88, -0.1), 0.032, 0.016),
                  ((-0.1, 0.5, -0.1), (-0.3, 0.86, -0.3), 0.05, 0.024), ((-0.22, 0.7, -0.22), (-0.2, 1.0, -0.4), 0.028, 0.014),
                  ((0.0, 0.55, 0.02), (0.03, 0.72, 0.1), 0.035, 0.02))
            for a_, b_, ra, rb in (zw if sa == 0 else zw[2:] if sa == 1 else zw[:2] + zw[4:]): cone(a_, tuple(a_[i_] + (b_[i_] - a_[i_]) * 1.25 for i_ in range(3)), ra * 1.4, rb * 1.4, n=6)
            klump('head_zweig', M['zweig'], 0.014, 0.004)
            parts = []
            ell((-0.18, 0.4, -0.1), (0.21, 0.1, 0.23)); ell((0.15, 0.3, -0.25), (0.19, 0.12, 0.19))
            ell(((0.29, -0.3, 0.29)[sa], -0.08, -0.08), (0.08, 0.2, 0.16))
            klump('head_moos', M['moos'], 0.025, 0.03)
    if ECHSE:
        # ---- 4k. Kobold: statt Ohren, Hauern, Goblinaugen und Strähnen (oben für den Goblin gebaut) Doll.koboldHead/koboldFace
        for o in [o for o in meshes() if o.name.startswith(('ear', 'head_zahn', 'eye', 'hair_straehne'))]:
            bpy.data.objects.remove(o)
        # Runde 1b (Prüfer 1a: Kamm „grüner Büschel, Irokesenschnitt“): Knochen grauer, weniger oliv
        M['horn'] = mat('khorn', 0x4A4034, grain=0.3, blot=0.25)     # vergilbter Knochen (Doll tuskMat), dunkler (Runde 2b)
        M['kamm'] = mat('kkamm', mixh(SKIN, 0x000000, 0.35), grain=0.3, blot=0.3)   # Runde 2b: Kamm aus Schuppen, nicht Horn
        M['horn'] = mat('khorn', 0x3E3428, grain=0.3, blot=0.25)   # Runde 3 (Diogenes r2c (c): Hörner die hellste Stelle): dunkler
        M['horn'] = mat('khorn', 0x2C2218, grain=0.35, blot=0.3)   # Runde 3c (Prüfer 3b: grauer Fleck): dunkles, warmes Horn
        M['kamm'] = mat('kkamm', mixh(SKIN, 0x3E3428, 0.5), grain=0.3, blot=0.3)   # Runde 3: Kamm zwischen Schuppe und Horn
        if os.environ.get('KDIAG'):   # Prüflauf: Teile des Kopfs in reinen Farben (Horn rot, Kamm grün, Zahn blau, Auge gelb)
            for n_, c_ in (('horn', 0xFF0000), ('kamm', 0x00FF00), ('auge', 0xFFFF00)):
                M[n_] = mat('kd' + n_, c_, grain=0, blot=0)
        M['maul'] = mat('kmaul', 0x200A08, grain=0, blot=0)          # das nasse dunkle Maul (Doll mawMat)
        M['auge'] = mat('kauge', 0x9A5A1C, grain=0, blot=0)          # gedämpft orange, nicht grell (Liste 348.11 b: matt)
        M['auge'] = mat('kauge', 0x56300E, grain=0, blot=0)          # Runde 3d/3e (Prüfer 3c: RGB 254/187/65; 3d: noch kräftig)
        M['pupille'] = mat('kpupille', 0x100804, grain=0, blot=0)
        def kteil(name, c, r, m, along=None, seg=(12, 8)):
            bm = bmesh.new(); UVK.uvkugel(bm, u_segments=seg[0], v_segments=seg[1], radius=1.0)
            ay, az = along if along else (0.0, 1.0); n_ = math.hypot(ay, az); ay, az = ay / n_, az / n_
            for v in bm.verts:
                l_, d_ = -v.co.y * r[2], v.co.z * r[1]
                v.co = D(c[0] + v.co.x * r[0], c[1] + l_ * ay + d_ * az, c[2] + l_ * az - d_ * ay)
            me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
            o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
            for p in me.polygons: p.use_smooth = True
            return o
        def kkegel(name, a, b, ra, rb, m, seg=8):
            bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=ra * k, radius2=rb * k, depth=1.0)
            A, B = D(*a), D(*b); d = B - A
            q = d.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
            M4 = Matrix.Translation((A + B) / 2) @ q @ Matrix.Diagonal((1, 1, d.length, 1))
            for v in bm.verts: v.co = M4 @ v.co
            me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
            o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
            for p in me.polygons: p.use_smooth = True
        # das Maul zwischen Schnauze und Kiefer, dunkel
        kteil('head_maul', (0.0, -0.17, 0.34), (0.1, 0.07, 0.3), M['maul'], (-0.25, 1.0))
        # Nadelzähne: oben und unten je fünf auf jeder Seite (Doll: oben von y −0,1 nach −0,2, unten von −0,28 nach oben)
        # Runde 1c (Prüfer 1b: die unteren Zähne schweben unter dem Kiefer, Zähne wie Sabberstriche): oben an der Unterseite der
        # Schnauze nach unten, unten auf der Oberkante des Kiefers (KG, KR) nach oben, beide Reihen ins Maul
        M['zahn'] = mat('kzahn', 0x6A5C48, grain=0.2, blot=0.3)   # Runde 1e (Prüfer 1d: Zähne der hellste Fleck, ein Grinsen)
        if os.environ.get('KDIAG'): M['zahn'] = mat('kdzahn', 0x0000FF, grain=0, blot=0)
        up_ = (KR[1], -KR[0])     # senkrecht zum Kiefer, nach oben
        for sd in (-1, 1):
            # Runde 3e (Prüfer 3d: wenige dicke Dreiecke statt Nadelzähnen): sieben je Reihe, dünner
            for t in range(7):
                z_ = 0.32 + 0.064 * t; x_ = sd * (0.1 - 0.0086 * t)
                kkegel('head_zahn', (x_, -0.06, z_), (x_, -0.17, z_ + 0.01), 0.02, 0.004, M['zahn'], 5)
                s_ = 0.3 + 0.057 * t; xl = sd * (0.085 - 0.007 * t)
                by, bz = KG[0] + s_ * KR[0] + 0.04 * up_[0], KG[1] + s_ * KR[1] + 0.04 * up_[1]
                kkegel('head_zahn', (xl, by, bz), (xl, by + 0.1 * up_[0], bz + 0.1 * up_[1]), 0.018, 0.004, M['zahn'], 5)
            # Runde 1c (Prüfer 1b: Hörner stehen wie Ohren auf): flach am Schädel entlang nach hinten, die Spitzen nach unten
            # Runde 1d (Prüfer 1c: kurz, seitlich hinter dem Kopf, noch wie Ohren): länger, enger, schräg nach hinten unten
            # Runde 2 (Sokrates (c): Hörner seitlich sichtbar; nah am Scheitel verschwanden sie hinter dem Schädel und lasen
            # sich als Ohr): Runde 2a weiter außen (Prüfer 2a: die Wurzel seitlich am Kopf ein heller grauer Fleck wie ein Ohr oder
            # Verband, nach hinten mit dem Kamm verschmolzen); jetzt vom hinteren Scheitel lang nach hinten und leicht nach oben
            # über den Umriss hinaus, dunkler, der Kamm in Schuppenfarbe darunter den Nacken hinab
            # Runde 2c (Prüfer 2b: „dünne ausgefranste Strähnen wie Haar“, der graue Fleck blieb; nachgestellt mit Prüffarben
            # KDIAG=1: der Fleck ist die Wurzel des Horns, das dünne Horn verschwindet ganz unter der Tusche, nur die Wurzel
            # schaut heraus): Hörner dick (Wurzel 0,13 statt 0,07), kürzer, so bleibt die Hornfarbe innerhalb der Linie sichtbar
            # Runde 3 (Diogenes r2c (c): Hörner dick, die hellste Stelle, als V wie Fledermausohren): enger beieinander, flach
            # nach hinten, zur Spitze aufwärts gebogen (Drachenhorn), dunkler
            # Runde 3b (Prüfer 3a: Hörner Flecken im Umriss, die dünne Spitze ein dunkles V am Hinterkopf aus Tusche): zur Spitze
            # stärker aufwärts über den Umriss von Nacken und Rücken, die Spitze kürzer und stumpfer
            # Runde 3c (Prüfer 3b: Hörner im Spielbild ein grauer Fleck, am Hinterkopf ein Tusche-V): das V bildeten die
            # aufwärts gebogenen Hörner mit dem Kamm, der den Nacken hinabläuft; jetzt lang und flach nach hinten über den
            # Hinterkopf hinaus, zur Spitze leicht hängend, dunkles Horn statt Grau
            # Runde 3d (Prüfer 3c: die Hörner ein Balken quer über dem Hinterkopf, bei 1 unter der Kappe): die beiden liefen
            # dicht nebeneinander (x 0,11–0,16) und verschmolzen von schräg oben zu einem Stück; jetzt von den Schläfen weit
            # auseinander nach hinten außen und etwas hinauf, so steht jedes für sich neben dem Hals und ragt aus der Kappe
            # Runde 3e (Prüfer 3d: steil nach oben, liest sich als Ohren): flach nach hinten, zur Spitze etwas fallend
            kkegel('head_horn', (sd * 0.14, 0.18, -0.12), (sd * 0.25, 0.19, -0.4), 0.085, 0.06, M['horn'], 10)
            kkegel('head_horn', (sd * 0.25, 0.19, -0.4), (sd * 0.33, 0.16, -0.64), 0.06, 0.04, M['horn'], 10)
            kkegel('head_horn', (sd * 0.33, 0.16, -0.64), (sd * 0.37, 0.11, -0.82), 0.04, 0.02, M['horn'], 10)
        # Stachelkamm über den Scheitel und den Nacken hinab (Runde 1c: niedriger, von hinten ein Strahlenkranz)
        # Runde 2 (Sokrates (c): Kamm niedriger, wirkte mit der Tusche wie Haare): halb so hoch, flacher nach hinten
        # Runde 3 (Diogenes r2c (c): Kamm nicht zu sehen): Platten statt Stacheln, breit an der Wurzel, zwischen den Hörnern
        # über den Nacken hinab, in der Farbe der Hörner
        # Runde 3d (Prüfer 3c: Kappe ein zotteliger Klumpen wie eine Perücke): die vorderen Platten stachen durch die Kappe
        # Runde 3e (Prüfer 3d: statt Stachelkamm ein Haarbüschel; die dünnen Kegel lasen sich mit der Tusche als Haar): flache
        # dreieckige Platten längs der Mittellinie, breit an der Wurzel
        for t in range(2 if K['kopf'] == 'kappe' else 0, 5):
            ry_, rz_ = 0.24 - 0.13 * t, -0.04 - 0.14 * t; L_ = 0.15 - 0.015 * t; B_ = 0.13 - 0.01 * t
            V_ = [D(-0.022, ry_, rz_ + B_ / 2), D(-0.022, ry_, rz_ - B_ / 2), D(0.0, ry_ + L_, rz_ - B_ * 0.7),
                  D(0.022, ry_, rz_ + B_ / 2), D(0.022, ry_, rz_ - B_ / 2)]
            me = bpy.data.meshes.new('head_kamm'); me.from_pydata([tuple(v) for v in V_], [], [(0, 1, 2), (4, 3, 2), (0, 3, 4, 1), (1, 4, 2), (3, 0, 2)])
            o = bpy.data.objects.new('head_kamm', me); scn.collection.objects.link(o); me.materials.append(M['kamm'])
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        # Kragen hinter dem Kiefer (Runde 3, Liste „Kragen hinter dem Kiefer“): je Seite ein Fächer aus fünf Stacheln mit Haut
        # dazwischen, schräg nach hinten und außen; die Haut heller als die Schuppen (Bauchfarbe), die Stacheln wie der Kamm
        M['kragen'] = mat('kkragen', mixh(K['bauch'], SKIN, 0.35), grain=0.3, blot=0.4)
        if os.environ.get('KDIAG'): M['kragen'] = mat('kdkragen', 0xFF00FF, grain=0, blot=0)   # Runde 3: Kragen magenta
        for sd in (-1, 1):
            # Runde 3c (Prüfer 3b: der Kragen liegt vorn an der Kehle wie ein Bart): der Fächer sitzt hinter dem Kiefergelenk
            # (KG) und spreizt nur nach hinten und oben, kein Stachel zeigt mehr unter den Kiefer
            c0 = (sd * 0.19, -0.03, -0.2); V_ = [D(*c0)]; R_ = []
            for i in range(9):
                # Runde 3d (Prüfer 3c: Kragen winzig): Stacheln länger, der Fächer breiter
                a = math.radians(-20 + 100 * i / 8); ln = 0.5 if i % 2 == 0 else 0.42
                dx, dy, dz = sd * 0.7, math.sin(a), -math.cos(a); n_ = math.sqrt(dx * dx + dy * dy + dz * dz)
                P_ = (c0[0] + ln * dx / n_, c0[1] + ln * dy / n_, c0[2] + ln * dz / n_); V_.append(D(*P_))
                if i % 2 == 0: R_.append(P_)
            me = bpy.data.meshes.new('head_kragen'); me.from_pydata([tuple(v) for v in V_], [], [(0, i, i + 1) for i in range(1, 9)])
            o = bpy.data.objects.new('head_kragen', me); scn.collection.objects.link(o); me.materials.append(M['kragen'])
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
            so = o.modifiers.new('so', 'SOLIDIFY'); so.thickness = 0.045 * k; so.offset = 0
            bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='so')
            # Runde 3e (Prüfer 3d: hinter dem Kiefer nur Zotteln wie eine Mähne): ohne die dünnen Stacheln, nur der Hautfächer
            for P_ in ():
                kkegel('head_kamm', c0, (P_[0] + sd * 0.02, P_[1] + 0.02 * (P_[1] - c0[1]), P_[2] - 0.04), 0.03, 0.005, M['kamm'], 5)
        # Schlitzaugen seitlich an der Schnauzenwurzel unter der Schuppe (koboldFace: Strich von (0,13; 0,07; 0,24) nach
        # (0,21; 0,07; 0,17)); auf die Haut gesetzt: nächster Punkt des Kopfs, ein wenig hinaus
        bpy.context.view_layer.update()
        HV = np.array([head.matrix_world @ v.co for v in head.data.vertices])
        HN = np.array([(head.matrix_world.to_3x3() @ v.normal).normalized() for v in head.data.vertices])
        for sd in (-1, 1):
            want = np.array(D(sd * 0.19, 0.19, 0.06)); i_ = int(np.argmin(np.linalg.norm(HV - want, axis=1)))   # Runde 3c: höher, weiter zurück
            # Runde 3d (Prüfer 3c: gekrümmter Schlitz wie ein Grinsen, tief am Mundwinkel): oben an der Schnauzenwurzel unter
            # der Leiste (wie Echse und Krokodil), kürzer, waagerecht entlang der Schnauze, ragt etwas aus der Haut (das flache
            # Auge sank an der gewölbten Wange zur Hälfte ein, der sichtbare Rest bog sich)
            want = np.array(D(sd * 0.16, 0.17, 0.16)); i_ = int(np.argmin(np.linalg.norm(HV - want, axis=1)))
            P_, N_ = Vector(HV[i_]), Vector(HN[i_])
            a_ = (D(sd * 0.22, 0.15, 0.04) - D(sd * 0.14, 0.14, 0.16)).normalized()     # Längsrichtung des Auges
            a_ = (D(0, 0.17, 0.0) - D(0, 0.15, 0.2)).normalized(); a_ = (a_ - N_ * a_.dot(N_)).normalized()
            # Runde 3 (Prüfer 2c: nur ein oranger Punkt, kein Schlitz): Auge länger und höher, die Pupille ein breiterer senkrechter Schlitz
            # Runde 3c (Prüfer 3b: Auge rund): flacher Schlitz
            for nm, rr, mm, off in (('eye', (0.085, 0.032, 0.03), M['auge'], 0.012), ('eye_pupille', (0.006, 0.03, 0.016), M['pupille'], 0.032)):
                bm = bmesh.new(); UVK.uvkugel(bm, u_segments=12, v_segments=8, radius=1.0)
                up_ = N_.cross(a_).normalized()
                for v in bm.verts:
                    v.co = P_ + N_ * (off * k) + a_ * (v.co.x * rr[0] * k) + up_ * (v.co.z * rr[1] * k) + N_ * (v.co.y * rr[2] * k)
                me = bpy.data.meshes.new(nm); bm.to_mesh(me); bm.free()
                o = bpy.data.objects.new(nm, me); scn.collection.objects.link(o); me.materials.append(mm)
                o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
                for p in me.polygons: p.use_smooth = True

    # Kopfbedeckung: Schale über dem Schädel (Doll: leather_cap 0,05 k, helmet 0,07 k mit Nasal und Rand)
    def kalotte(name, off, edge_y, tilt, m, thick, glatt=0):
        bm = bmesh.new(); bm.from_mesh(hv)
        kill = [f for f in bm.faces if not all(inv(v.co)[1] > edge_y + tilt * inv(v.co)[2] for v in f.verts)]
        bmesh.ops.delete(bm, geom=kill, context='FACES'); bm.normal_update()
        for v in bm.verts: v.co = v.co + v.normal * off * k
        me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
        for a in list(me.attributes):
            if a.name in ('ink', 'narbe'): me.attributes.remove(a)
        o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
        o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        for p in me.polygons: p.use_smooth = True
        if glatt:   # Kobold Runde 3c: die Schale glatt (Leder, nicht die Buckel der Schuppen)
            sm_ = o.modifiers.new('glatt', 'SMOOTH'); sm_.factor = 1.0; sm_.iterations = glatt
            bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='glatt')
        so = o.modifiers.new('so', 'SOLIDIFY'); so.thickness = thick * k; so.offset = -1
        bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='so')
        return o
    # Runde 5b: der Schädel ist flacher (Oberkante 0,32 statt 0,48), die Ränder tiefer; der Helm reicht weiter herab als die
    # Kappe und steht dicker ab wie Doll (0,07 k, Rand 0,1 k), sonst glichen sich beide (Prüfer 5a)
    if K['kopf'] == 'kapuze':
        # Späher (Dress hood): Stoffschale 0,09 k über dem Schädel, vorn offen ums Gesicht (Braue und Augen im Schatten der Kante),
        # Ohren durch Schlitze, ein weicher Zipfel hinten (Umriss: Kapuze, nicht Kappe) und ein Kragen bis auf die Schultern
        # Runde 1b (Prüfer 1a: „enge Haube“, Kragen rosa-beige heller als alt): weiter, vorn tiefer übers Gesicht, dunkler
        M['kapuze'] = mat('gkapuze', 0x3A3028, grain=0.12, blot=0.5)
        bm = bmesh.new(); bm.from_mesh(hv)
        kill = [f for f in bm.faces if not all((inv(v.co)[2] < 0.16 or inv(v.co)[1] > 0.16) and inv(v.co)[1] > -0.34 for v in f.verts)]
        bmesh.ops.delete(bm, geom=kill, context='FACES'); bm.normal_update()
        for v in bm.verts:
            x_, y_, z_ = inv(v.co)
            # weit wie Stoff, oben vorn als Rand über der Braue vorgezogen
            v.co = v.co + v.normal * 0.14 * k + D(0, 0, 0.08 * max(0.0, min(1.0, (y_ - 0.1) / 0.15)) * max(0.0, z_)) - D(0, 0, 0)
        # Runde 2 (Prüfer 1: die Ohren stechen durch die Kapuze): Schlitze, wo die Ohren den Stoff kreuzen
        bpy.context.view_layer.update()
        EV = np.array([o.matrix_world @ v.co for o in bpy.data.objects if o.name.startswith('ear') for v in o.data.vertices])
        HV = np.array([v.co for v in bm.verts]); bm.verts.ensure_lookup_table()
        dmin = np.array([np.min(np.linalg.norm(EV - h, axis=1)) for h in HV])
        kill = list({f for v in bm.verts if dmin[v.index] < 0.05 * k for f in v.link_faces})
        n_f = len(bm.faces)
        bmesh.ops.delete(bm, geom=kill, context='FACES'); bm.normal_update()
        print('GOBLIN Kapuze: Schlitze %d von %d Flächen' % (len(kill), n_f))
        me = bpy.data.meshes.new('hood'); bm.to_mesh(me); bm.free()
        for a in list(me.attributes):
            if a.name in ('ink', 'narbe'): me.attributes.remove(a)
        o = bpy.data.objects.new('hood', me); scn.collection.objects.link(o); me.materials.append(M['kapuze'])
        o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        for p in me.polygons: p.use_smooth = True
        so = o.modifiers.new('so', 'SOLIDIFY'); so.thickness = 0.035 * k; so.offset = -1
        bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='so')
        # Zipfel: vom Hinterkopf schräg nach unten hinten
        bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=10, radius1=0.3 * k, radius2=0.05 * k, depth=1.0)
        A, B = D(0.0, 0.14, -0.38), D(0.0, -0.45, -0.8); dv = B - A
        q = dv.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
        M4 = Matrix.Translation((A + B) / 2) @ q @ Matrix.Diagonal((1, 1, dv.length, 1))
        for v in bm.verts: v.co = M4 @ v.co
        me = bpy.data.meshes.new('hood_zipfel'); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new('hood_zipfel', me); scn.collection.objects.link(o); me.materials.append(M['kapuze'])
        o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        for p in me.polygons: p.use_smooth = True
        # Kragen: Schlauch vom Hals unter der Kapuze bis über die Schultern, vorn unter dem Kinn tiefer ausgeschnitten
        shm = (J['shR'][0] + J['shL'][0]) / 2
        rxb = abs(J['shR'][0].x - J['shL'][0].x) / 2 * 1.08; ryb = J['chestTop'][1][1] * 1.35
        n_a, n_t = 20, 6; V_ = []; F_ = []
        for i in range(n_t + 1):
            t = i / n_t
            for j in range(n_a):
                a = 2 * math.pi * j / n_a; fr = max(0.0, math.sin(a))         # fr = 1 vorn
                top = D(0.36 * math.cos(a), -0.3 - 0.2 * fr, -0.05 + 0.34 * math.sin(a))
                bot = Vector((shm.x - rxb * math.cos(a), shm.y - ryb * math.sin(a), shm.z - 0.04 * k - 0.12 * k * fr))
                p = top.lerp(bot, t)
                V_.append(p)
        ctr = [sum((V_[i * n_a + j] for j in range(n_a)), Vector()) / n_a for i in range(n_t + 1)]
        for i in range(n_t + 1):
            bulge = 1.0 + 0.1 * math.sin(math.pi * i / n_t)
            for j in range(n_a):
                V_[i * n_a + j] = ctr[i] + (V_[i * n_a + j] - ctr[i]) * bulge
        for i in range(n_t):
            for j in range(n_a):
                a0 = i * n_a + j; a1 = i * n_a + (j + 1) % n_a
                F_.append((a0, a1, a1 + n_a, a0 + n_a))
        kr = mesh_from('kragen', V_, F_, M['kapuze'])
        so = kr.modifiers.new('so', 'SOLIDIFY'); so.thickness = 0.03 * k; so.offset = 0
        bpy.context.view_layer.objects.active = kr; bpy.ops.object.modifier_apply(modifier='so')
    elif K['kopf'] == 'kappe':
        if KOB:   # Runde 1c (Prüfer 1b: Kappe unsichtbar, gleicht der rotbraunen Haut): dicker, steht ab, graubraunes Leder
            # Runde 3 (Prüfer 2c: Augen bei Figur 1 fehlen): Kante höher, die Augen frei
            # Runde 3c (Prüfer 3b: Kappe ein Klumpen, Auge darunter): eng und glatt am Schädel, vorn über den Augen hoch
            # ausgeschnitten, hinten tief; ein abgesetzter Rand in dunklerem Leder
            # Runde 3d (Prüfer 3c: zotteliger Klumpen wie eine Perücke; die Schale nahm die Schuppenbuckel und die Platten des
            # Kamms mit): Kante zum flacheren Schädel tiefer, stärker geglättet, Leder heller als das Horn (beide 0x2C2218)
            # 348.12 Runde 2b (Prüfer Probe 1: Kappe unsichtbar): gemessen lagen 43 % der Ecken der Kappe nach dem Glätten und dem
            # Abbau im Kopf oder auf ihm (im Mittel 0,5 cm außen); doppelt so weit vom Schädel
            kalotte('helm_kappe', 0.07, 0.19, 0.5, mat('kkappe', 0x3A2C20, grain=0.1, blot=0.4), 0.03, glatt=20)   # Runde 1d (Prüfer 1c: hellster Fleck im Bild)
            # Runde 3e (Prüfer 3d: quer liegende Rolle über dem Auge wie ein Verband): ohne abgesetzten Rand
        else:
            kalotte('helm_kappe', 0.035, 0.05, 0.35, M['kappe'], 0.03)
    elif K['kopf'] == 'helm':
        kalotte('helm', 0.07, -0.03, 0.3, M['rost'], 0.04)
        kalotte('helm_rand', 0.115, -0.03, 0.3, M['rostrand'], 0.045).data  # Rand: ein Ring (Runde 6: breiter, steht weiter ab)
        rnd = bpy.data.objects['helm_rand']
        bm = bmesh.new(); bm.from_mesh(rnd.data)
        kill = [f for f in bm.faces if not all(inv(v.co)[1] < -0.03 + 0.3 * inv(v.co)[2] + 0.09 for v in f.verts)]
        bmesh.ops.delete(bm, geom=kill, context='FACES'); bm.to_mesh(rnd.data)
        # Runde 6: Nieten rundum auf dem Rand, je die äußerste Ecke in 14 Winkeln
        RV = [(Vector(v.co), inv(v.co)) for v in bm.verts]; bm.free()
        for i in range(14):
            a0 = -math.pi + 2 * math.pi * i / 14
            sel = [(p, q) for p, q in RV if a0 <= math.atan2(q[0], q[2]) < a0 + 2 * math.pi / 14]
            if not sel: continue
            p, q = max(sel, key=lambda pq: pq[1][0] ** 2 + pq[1][2] ** 2)
            bmn = bmesh.new(); bmesh.ops.create_icosphere(bmn, subdivisions=1, radius=0.03 * k)
            for v in bmn.verts: v.co += p
            me = bpy.data.meshes.new('helm_niete'); bmn.to_mesh(me); bmn.free()
            o = bpy.data.objects.new('helm_niete', me); scn.collection.objects.link(o); me.materials.append(M['rostrand'])
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        # Nasal
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co = D(v.co.x * 0.07, -0.02 + v.co.z * 0.24, 0.47 + v.co.y * 0.04)
        me = bpy.data.meshes.new('helm_nasal'); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new('helm_nasal', me); scn.collection.objects.link(o); me.materials.append(M['rostrand'])
        o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()

    if K['kopf'] == 'schaedel':
        # Schamane (Dress.fetishes): Schädel eines gehörnten Tiers als Kappe, die Schnauze über der Braue, Hörner nach außen und
        # hinten geschwungen; die Hirnschale liegt auf dem flachen Goblinschädel (Oberkante 0,32), darum tiefer als bei Doll
        # Runde 1b (Prüfer 1a: „grellweiße Maske, niedliches Kuhschädel-Kostüm“, Gesicht verdeckt): Knochen schmutzig grau, der
        # Schädel weiter hinten und flacher, die Schnauze endet über der Braue, keine Punktaugen; die Hörner tragen den Umriss
        # Runde 1c (Prüfer 1b: „grauer Klumpen oder Mütze“): Schnauze länger, aber höher (über der Braue), mit Zahnreihe und dunkler
        # Nasenöffnung, Augenhöhlen länglich; Hörner dicker; Knochen etwas heller als 1b
        # Runde 2 (Sokrates statt Chef, 362; Prüfer 1: zu weiß, „Halloween-Kuhmaske“; Diogenes 1: nur kleine Kappe, Hörner wie
        # ein zweites Paar Ohren): grau, größer und länger über den ganzen Oberkopf, kleinere Augenhöhlen, Hörner höher wie alt
        # Runde 2b (Prüfer 2a: im Kampfbild weiß, die Hörner wie Hasen- oder Eselsohren; alt geweihartig): Knochen dunkler, die
        # Hörner weiter zur Seite geschwungen, mit einer Sprosse nach oben
        M['knochen'] = mat('gknochen', 0x56524A, grain=0.45, blot=0.9)
        M['horn'] = mat('ghorn', 0x4A4034, grain=0.25, blot=0.4)
        M['hoehle'] = mat('ghoehle', 0x140C0A, grain=0, blot=0)
        def teil(name, c, r, m, seg=(14, 9)):
            bm = bmesh.new(); UVK.uvkugel(bm, u_segments=seg[0], v_segments=seg[1], radius=1.0)
            for v in bm.verts: v.co = D(c[0] + v.co.x * r[0], c[1] + v.co.z * r[1], c[2] - v.co.y * r[2])
            me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
            o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
            for p in me.polygons: p.use_smooth = True
        def kegel(name, a, b, ra, rb, m, seg=8):
            bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=ra * k, radius2=rb * k, depth=1.0)
            A, B = D(*a), D(*b); d = B - A
            q = d.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
            M4 = Matrix.Translation((A + B) / 2) @ q @ Matrix.Diagonal((1, 1, d.length, 1))
            for v in bm.verts: v.co = M4 @ v.co
            me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
            o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
            for p in me.polygons: p.use_smooth = True
        teil('helm_schaedel', (0.0, 0.3, -0.06), (0.46, 0.18, 0.5), M['knochen'], (16, 10))
        kegel('helm_schnauze', (0.0, 0.38, 0.14), (0.0, 0.4, 0.62), 0.16, 0.075, M['knochen'])
        teil('helm_nase', (0.0, 0.44, 0.6), (0.045, 0.022, 0.035), M['hoehle'], (8, 6))
        for sd in (-1, 1):
            teil('helm_hoehle', (sd * 0.14, 0.42, 0.24), (0.04, 0.03, 0.06), M['hoehle'], (8, 6))
            # Runde 2c (Prüfer 2b: Hörner wie Eselsohren, die Sprosse ein Stachelbüschel): gewunden wie beim Widder, erst nach
            # hinten zur Seite, dann neben dem Schädel nach unten und vorn; ohne Sprosse
            kegel('helm_horn', (sd * 0.24, 0.48, -0.04), (sd * 0.62, 0.58, -0.30), 0.13, 0.10, M['horn'])
            kegel('helm_horn', (sd * 0.62, 0.58, -0.30), (sd * 0.82, 0.38, -0.18), 0.10, 0.07, M['horn'])
            kegel('helm_horn', (sd * 0.82, 0.38, -0.18), (sd * 0.80, 0.22, 0.06), 0.07, 0.02, M['horn'])
            for t_ in (0.03, 0.07):   # Zähne an der Schnauze, nach unten
                kegel('helm_zahn', (sd * t_, 0.35, 0.56), (sd * t_, 0.27, 0.57), 0.02, 0.005, M['knochen'], 5)

    if KOB: M['lappen'] = mat('klappen', 0x4A463A, grain=0.3, blot=0.6)   # Runde 3c: graues Sackleinen (oben bei M)
    if SAGE: M['lappen'] = mat('slappen', mixh(K['wams_rgb'], 0x4A4438, 0.35), grain=0.3, blot=0.7)   # zerfranster Saum des Kittels
    if MOOS: M['lappen'] = mat('mlappen', 0x2E3018, grain=0.6, blot=0.6)   # Bast und Moos
    if KOB and os.environ.get('KDIAG'): M['lappen'] = mat('kdlappen', 0xFF8000, grain=0, blot=0)   # Runde 3: Lendentuch orange
    # ---- 5. Lendentuch: Band um die Hüfte und zwei zerfranste Lappen vorn und hinten (Doll: „a rag round its loins“)
    bpy.context.view_layer.update()
    BV = np.array([body.matrix_world @ v.co for v in body.data.vertices])
    hipz = J['hipR'][0].z; pel = J['pelvis'][0]
    band = (BV[:, 2] > hipz - 0.10 * k * 0 - 9.0) & (BV[:, 2] < hipz + 6.0)
    if SAGE: band = (BV[:, 2] > hipz + 3.0) & (BV[:, 2] < hipz + 8.0)
    near_trunk = np.minimum.reduce([seg_dist(BV, a, b) for a, b in (('pelvis', 'waist'), ('pelvis', 'hipR'), ('pelvis', 'hipL'), ('hipR', 'thighR'), ('hipL', 'thighL'))]) < 3.0
    mask = band & near_trunk & (not K.get('robe'))   # unter der Robe kein Lendentuch (stäche durch den Stoff)
    bm = bmesh.new(); bm.from_mesh(body.data); bm.verts.ensure_lookup_table()
    kill = [f for f in bm.faces if not all(mask[v.index] for v in f.verts)]
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    for v in bm.verts: v.co = v.co + v.normal * (float(os.environ.get('KSTRICK', '4.0')) if SAGE else 0.8)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')   # lose Ecken des Körpers (Runde 2: „Lende bis 62 cm“ waren nur sie)
    me = bpy.data.meshes.new('loin'); bm.to_mesh(me); bm.free()
    lo = bpy.data.objects.new('loin', me); scn.collection.objects.link(lo); me.materials.append(M['lappen'])
    lo.matrix_world = body.matrix_world.copy(); lo.parent = root; lo.matrix_parent_inverse = root.matrix_world.inverted()
    so = lo.modifiers.new('so', 'SOLIDIFY'); so.thickness = 0.5; so.offset = -1
    bpy.context.view_layer.objects.active = lo; bpy.ops.object.modifier_apply(modifier='so')
    for p in me.polygons: p.use_smooth = True
    if SAGE: me.materials[0] = mat('sstrick', 0x6E6044, grain=0.5, blot=0.4)   # Strick um den Kittel
    for side, nm in (() if K.get('robe') or GRAK else ((-1, 'tabard'), (1, 'tabard.001'))):     # rig.py: Stoff folgt den Oberschenkeln (CLOTH)
        # Lappen hängt vom Band bis knapp über die Knie, vorn (−Y) bzw. hinten (+Y), unten zerfranst
        yb = pel.y + side * (J['pelvis'][1][1] + 2.0)
        top = hipz + 4.0; bot = J['kneeR'][0].z + (J['hipR'][0].z - J['kneeR'][0].z) * ((0.45 if side < 0 else 0.35) if not KOB else -0.1)   # Kobold Runde 3 (Diogenes r2c (a): Lendentuch nicht erkennbar, Lappen 8 cm): bis unters Knie
        n_u, n_v = 6, 8; V_ = []; F_ = []
        for i in range(n_u + 1):
            for jj in range(n_v + 1):
                u = i / n_u * 2 - 1; t = jj / n_v
                hw = (7.5 if side < 0 else 9.0) * (1 - 0.25 * t) * (1.35 if KOB else 1.0)   # Kobold Runde 3c: breiter
                rag = (2.5 * (0.5 + 0.5 * math.sin(u * 9.0 + side))) * (t ** 6)
                z = top - (top - bot) * t + rag
                y = yb + side * (1.5 * t + 1.2 * (1 - u * u) * t)
                V_.append(Vector((u * hw, y, z)))
        for i in range(n_u):
            for jj in range(n_v):
                a = i * (n_v + 1) + jj; F_.append((a, a + n_v + 1, a + n_v + 2, a + 1))
        fl = mesh_from(nm, V_, F_, M['lappen'])
        so = fl.modifiers.new('so', 'SOLIDIFY'); so.thickness = 0.4; so.offset = 0
        bpy.context.view_layer.objects.active = fl; bpy.ops.object.modifier_apply(modifier='so')

    if K.get('robe') or GRAK:   # Grak trägt Hose und Steppmantel
        bpy.data.objects.remove(lo)
    if KOB:   # Runde 1e (Prüfer 1c, 1d: Stab quer durch den Rücken, Striche im Unterleib): Gürtel 48 cm breit bei 36 cm Rumpf, ragt
        # seitlich heraus; Lendenband reichte bis 64 cm (Hals 57); beide weg, die zwei Lappen bleiben
        # Runde 2 (Sokrates (a): ohne Lendentuch nackte Menschenkörper): das Band wieder, Höhe im Log „GOBLIN Lende“
        for o in [o for o in meshes() if o.name.split('.')[0] in ('belt',)]: bpy.data.objects.remove(o)

    # ---- 6. Fell über den Schultern (Dress.furMantle): Schale über Brust und Rücken bis 0,42 des Rumpfs, unten zerfranst
    if K['fell']:
        src = bpy.data.objects['chain'] if 'chain' in bpy.data.objects else body
        SV = np.array([src.matrix_world @ v.co for v in src.data.vertices])
        shz = J['shR'][0].z; trunk = shz - hipz
        ang = np.arctan2(SV[:, 0], SV[:, 1])
        edge = shz - 0.42 * trunk + 2.0 * np.sin(ang * 7.0) + 1.5 * np.sin(ang * 13.0 + 1.0)
        if KOB:   # Runde 3c (Prüfer 3b: Fellumhang ein Schwimmring um die Brust): ein Umhang, vorn nur über den Schultern,
            # hinten über den Rücken bis an die Hüfte (ang 0 = hinten, +Y), der Saum unregelmäßig
            edge = shz - trunk * (0.08 + 0.85 * (0.5 + 0.5 * np.cos(ang)) ** 1.5) + 2.5 * np.sin(ang * 7.0) + 2.0 * np.sin(ang * 13.0 + 1.0)
        armd = np.minimum.reduce([seg_dist(SV, 'el' + s, 'fo' + s) for s in 'RL'])
        m2 = (SV[:, 2] > edge) & (armd > 2.0) & (SV[:, 2] < J['neckTop'][0].z - 2.0)
        bm = bmesh.new(); bm.from_mesh(src.data); bm.verts.ensure_lookup_table()
        kill = [f for f in bm.faces if not all(m2[v.index] for v in f.verts)]
        bmesh.ops.delete(bm, geom=kill, context='FACES'); bm.normal_update()
        for v in bm.verts:
            v.co = v.co + v.normal * (1.6 + 0.8 * noise.noise(v.co * 0.4)) * (0.45 if MOOS else 1.0)
        me = bpy.data.meshes.new('fell'); bm.to_mesh(me); bm.free()
        fo = bpy.data.objects.new('fell', me); scn.collection.objects.link(fo); me.materials.append(M['fell'])
        fo.matrix_world = src.matrix_world.copy(); fo.parent = root; fo.matrix_parent_inverse = root.matrix_world.inverted()
        so = fo.modifiers.new('so', 'SOLIDIFY'); so.thickness = 1.2; so.offset = -1
        bpy.context.view_layer.objects.active = fo; bpy.ops.object.modifier_apply(modifier='so')
        for p in me.polygons: p.use_smooth = True
        if ART in ('goblin_archer', 'goblin_shaman', 'kobold'):
            # Runde 1b (Prüfer 1a: Fell „wie ein dunkler Pulli“): Zotten am unteren Saum in hellerem Fell (Dress furLight 0x4A3C30)
            # Kobold Runde 3c: Zotten am Saum des Umhangs, damit er als Fell liest
            M['fellhell'] = mat('gfellhell', 0x4E5A34 if MOOS else 0x3A2E24 if KOB else 0x4A3C30, grain=0.6, blot=0.3)
            bpy.context.view_layer.update()
            FV = np.array([fo.matrix_world @ v.co for v in fo.data.vertices]); c0 = FV.mean(0)
            ang = np.arctan2(FV[:, 0] - c0[0], FV[:, 1] - c0[1])
            for i in range(26):
                a0 = -math.pi + 2 * math.pi * i / 26; sel = np.where((ang >= a0) & (ang < a0 + 2 * math.pi / 26))[0]
                if len(sel) == 0: continue
                lo = sel[np.argmin(FV[sel, 2])]; P_ = Vector(FV[lo]); out = Vector((P_.x - c0[0], P_.y - c0[1], 0)).normalized()
                L_ = 6.0 + 4.0 * (0.5 + 0.5 * math.sin(i * 2.7))     # Runde 1c (Prüfer 1b: Zotten unsichtbar): länger, breiter
                bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=5, radius1=2.0, radius2=0.3, depth=1.0)
                A_, B_ = P_ + out * 0.4 + Vector((0, 0, 1.0)), P_ + out * 0.9 - Vector((0, 0, L_)); dv = B_ - A_
                q = dv.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
                M4 = Matrix.Translation((A_ + B_) / 2) @ q @ Matrix.Diagonal((1, 1, dv.length, 1))
                for v in bm.verts: v.co = M4 @ v.co
                me = bpy.data.meshes.new('fell_zotte'); bm.to_mesh(me); bm.free()
                o = bpy.data.objects.new('fell_zotte', me); scn.collection.objects.link(o); me.materials.append(M['fellhell'] if i % 2 else M['fell'])
                o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()

    # ---- 6g. Grak: Halbplatte (Brust und Rücken über dem Steppmantel, von der Taille bis unter den Hals) und gewölbte
    # Schulterstücke über den Oberarmen; dunkles Eisen mit Glanz (Doll half_plate)
    if GRAK:
        M['platte'] = mat('gplatte', 0x2E2C2A, grain=0.2, blot=0.5, glanz=0x5E5A54)
        shz = J['shR'][0].z; trunk = shz - hipz

        def schale(name, src, maske, ab, dick):
            V_ = np.array([src.matrix_world @ v.co for v in src.data.vertices]); m_ = maske(V_)
            bm = bmesh.new(); bm.from_mesh(src.data); bm.verts.ensure_lookup_table()
            bmesh.ops.delete(bm, geom=[f for f in bm.faces if not all(m_[v.index] for v in f.verts)], context='FACES')
            bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS'); bm.normal_update()
            for v in bm.verts: v.co = v.co + v.normal * ab
            me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
            o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(M['platte'])
            o.matrix_world = src.matrix_world.copy(); o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
            so = o.modifiers.new('so', 'SOLIDIFY'); so.thickness = dick; so.offset = -1
            bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='so')
            for p in me.polygons: p.use_smooth = True
            return o
        src = bpy.data.objects['chain'] if 'chain' in bpy.data.objects else body
        armd = lambda V_: np.minimum.reduce([seg_dist(V_, a_ + s_, b_ + s_) for s_ in 'RL' for a_, b_ in (('up', 'el'), ('el', 'fo'))])
        schale('platte', src, lambda V_: (V_[:, 2] > hipz + 0.28 * trunk) & (V_[:, 2] < J['neckTop'][0].z - 0.12 * trunk) & (armd(V_) > 3.5), 1.2, 0.8)
        # Runde 2 (Prüfer r1: die Füße hell wie nackt): unter den Stiefeln der Körper weg, damit keine Haut durch die dünne Schale sticht
        # Runde 2 (Prüfer r1: über der rechten Schulter zwei Kegel wie Hörner): held3 legte je 5 Ecken von Stiefel und Stulpe an Hals
        # und Schultern (z 144–159), dunkle Splitter dort; alles über dem Knie weg
        kz_ = min(J['kneeR'][0].z, J['kneeL'][0].z)
        for o_ in [o for o in meshes() if o.name.split('.')[0] in ('boots', 'cuff')]:
            bm = bmesh.new(); bm.from_mesh(o_.data); mw_ = o_.matrix_world
            weg_ = [v for v in bm.verts if (mw_ @ v.co).z > kz_]
            bmesh.ops.delete(bm, geom=weg_, context='VERTS'); bm.to_mesh(o_.data); bm.free()
            print('GOBLIN', o_.name, 'über dem Knie weg', len(weg_), 'Ecken')
        bo_ = [o for o in meshes() if o.name.split('.')[0] == 'boots']
        if bo_:
            bz_ = max(max((o_.matrix_world @ v.co).z for v in o_.data.vertices) for o_ in bo_) - 1.5
            bm = bmesh.new(); bm.from_mesh(body.data); mw_ = body.matrix_world
            weg_ = [f_ for f_ in bm.faces if all((mw_ @ v.co).z < bz_ for v in f_.verts)]
            bmesh.ops.delete(bm, geom=weg_, context='FACES'); bm.to_mesh(body.data); bm.free()
            print('GOBLIN Körper unter den Stiefeln weg', len(weg_), 'Flächen')
        # Runde 2 (Prüfer r1: über der rechten Schulter zwei graue Kegel wie Hörner): je Seite lagen zwei Schalen (aus Ärmel und
        # Kettenhemd, je 50 Ecken), der Abbau machte Kegel daraus. Jetzt je Seite ein gewölbtes Stück (Kuppel, nach außen geneigt) mit
        # einer Folgeschiene darunter, ganz (rig.py: Gruppe „fest“)
        for s_ in 'RL':
            up_ = J['up' + s_][0]; g_ = -1.0 if s_ == 'R' else 1.0     # rechts ist x < 0
            for nm_, rad, mitte, neig, ab in (('schulter', (0.19, 0.21, 0.16), (0.04, 0.0, 0.05), 28, -0.30),
                                              ('schulter_schiene', (0.20, 0.215, 0.10), (0.07, 0.0, -0.04), 40, -0.10)):
                bm = bmesh.new(); UVK.uvkugel(bm, u_segments=12, v_segments=8, radius=1.0)
                bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < ab], context='VERTS')
                if nm_ == 'schulter_schiene':     # nur ein Band: die Kappe oben weg
                    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z > 0.55], context='VERTS')
                R_ = Matrix.Rotation(math.radians(-g_ * neig), 3, 'Y')
                for v in bm.verts:
                    v.co = Vector(up_) + Vector((g_ * mitte[0] * trunk, mitte[1] * trunk, mitte[2] * trunk)) + R_ @ Vector(
                        (v.co.x * rad[0] * trunk, v.co.y * rad[1] * trunk, v.co.z * rad[2] * trunk))
                me = bpy.data.meshes.new(nm_); bm.to_mesh(me); bm.free()
                o = bpy.data.objects.new(nm_, me); scn.collection.objects.link(o); me.materials.append(M['platte'])
                o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
                so = o.modifiers.new('so', 'SOLIDIFY'); so.thickness = 0.8; so.offset = -1
                bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='so')
                for p in me.polygons: p.use_smooth = True

    # ---- 6a. Späher Runde 2 (Sokrates statt Chef, 362): Fellumhang mit breitem Kragen über den Schultern, damit das Fell den
    # Umriss ändert (Prüfer 1: „das Fell liest sich als Oberteil“); Köcher mit Pfeilen auf dem Rücken wie alt (Diogenes 1: fehlt)
    if ART == 'goblin_archer':
        shm = (J['shR'][0] + J['shL'][0]) / 2
        rxb = abs(J['shR'][0].x - J['shL'][0].x) / 2; ryb = J['chestTop'][1][1]
        shz = J['shR'][0].z; trunk = shz - hipz
        if K['fell']:
            n_a, n_t = 28, 4; V_ = []; F_ = []
            for i in range(n_t + 1):
                t = i / n_t
                for j in range(n_a):
                    a = 2 * math.pi * j / n_a
                    zack = 1.0 + t * (0.1 * math.sin(a * 7.0) + 0.06 * math.sin(a * 13.0 + 1.0))
                    rx = (0.42 + 1.05 * t) * rxb * zack; ry = (0.55 + 1.0 * t) * ryb * 1.25 * zack
                    z = shz + 0.2 * k - (0.3 * k) * t ** 1.4 + 0.03 * k * math.sin(a * 5.0) * t
                    V_.append(Vector((shm.x + rx * math.cos(a), shm.y + ry * math.sin(a), z)))
            for i in range(n_t):
                for j in range(n_a):
                    a0 = i * n_a + j; a1 = i * n_a + (j + 1) % n_a
                    F_.append((a0, a1, a1 + n_a, a0 + n_a))
            kr = mesh_from('fellkragen', V_, F_, M['fell'])
            so = kr.modifiers.new('so', 'SOLIDIFY'); so.thickness = 1.6; so.offset = 0
            bpy.context.view_layer.objects.active = kr; bpy.ops.object.modifier_apply(modifier='so')
            for j in range(0, n_a, 2):     # Zotten am Rand in hellerem Fell, damit der Kragen nicht als glatte Scheibe liest
                P_ = V_[n_t * n_a + j]; out = Vector((P_.x - shm.x, P_.y - shm.y, 0)).normalized()
                L_ = 3.0 + 2.5 * (0.5 + 0.5 * math.sin(j * 2.3))
                bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=5, radius1=1.6, radius2=0.3, depth=1.0)
                A_, B_ = P_ - out * 1.0, P_ + out * 1.2 - Vector((0, 0, L_)); dv = B_ - A_
                q = dv.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
                M4 = Matrix.Translation((A_ + B_) / 2) @ q @ Matrix.Diagonal((1, 1, dv.length, 1))
                for v in bm.verts: v.co = M4 @ v.co
                me = bpy.data.meshes.new('fellkragen_zotte'); bm.to_mesh(me); bm.free()
                o = bpy.data.objects.new('fellkragen_zotte', me); scn.collection.objects.link(o)
                me.materials.append(M['fellhell'] if (j // 2) % 2 else M['fell'])
                o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        # Köcher: schräg über den Rücken, die Öffnung über der rechten Schulter, darin Pfeile mit Federn
        M['koecher'] = mat('gkoecher', 0x3A2A1E, grain=0.1, blot=0.5)
        M['schaft'] = mat('gschaft', 0x5A4430, grain=0.1, blot=0.2)
        M['feder'] = mat('gfeder', 0x6A3424, grain=0.3, blot=0.3)
        yb = J['chestTop'][0].y + ryb * 1.15
        # Runde 2b (Prüfer 2a: von vorn kein Köcher, die Pfeile ein Stachelkamm hinter dem Kopf): schräger, die Öffnung neben der
        # rechten Schulter, der Boden neben der linken Hüfte, Federn rotbraun
        A_ = Vector((J['shR'][0].x * 1.05, yb + 0.12 * k, shz + 0.38 * k))
        B_ = Vector((J['shL'][0].x * 1.05, yb - 0.02 * k, hipz + 0.15 * trunk))
        def stab(name, a, b, ra, rb, m, seg=10):
            bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=ra, radius2=rb, depth=1.0)
            d = b - a; q = d.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
            M4 = Matrix.Translation((a + b) / 2) @ q @ Matrix.Diagonal((1, 1, d.length, 1))
            for v in bm.verts: v.co = M4 @ v.co
            me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
            o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
            for p in me.polygons: p.use_smooth = True
        stab('koecher', B_, A_, 0.11 * k, 0.15 * k, M['koecher'], 12)
        ax = (A_ - B_).normalized(); s1 = ax.cross(Vector((0, 1, 0))).normalized(); s2 = ax.cross(s1)
        for i, (u, w) in enumerate(((0.0, 0.0), (0.07, 0.03), (-0.06, 0.04), (0.03, -0.07), (-0.05, -0.05))):
            o_ = (s1 * u + s2 * w) * k; L_ = (0.42 + 0.06 * math.sin(i * 1.9)) * k
            a = A_ + o_ - ax * 0.1 * k; b = A_ + o_ + ax * L_
            stab('koecher_pfeil', a, b, 0.025 * k, 0.025 * k, M['schaft'], 5)
            stab('koecher_feder', b - ax * 0.2 * k, b + ax * 0.02 * k, 0.07 * k, 0.02 * k, M['feder'], 4)

    # ---- 6b. Schamane: Kette aus Knochen und Zähnen an einem Lederband um den Hals, ein kleiner Schädel vorn (Dress.fetishes);
    # auf die Oberfläche von Körper, Wams und Fell gelegt
    if ART == 'goblin_shaman':
        from mathutils.bvhtree import BVHTree
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        cov = [o for o in meshes() if o.name in ('body', 'chain', 'fell')]
        bm = bmesh.new()
        for o in cov:
            b2 = bmesh.new(); b2.from_object(o, dg); b2.transform(o.matrix_world)
            me_ = bpy.data.meshes.new('tmp'); b2.to_mesh(me_); b2.free(); bm.from_mesh(me_); bpy.data.meshes.remove(me_)
        tree = BVHTree.FromBMesh(bm); bm.free()
        M['band'] = mat('gband', 0x2A1E16, grain=0.2, blot=0.2)
        M['kn'] = mat('gkette', 0xA89C7C, grain=0.35, blot=0.5)
        shm = (J['shR'][0] + J['shL'][0]) / 2; shx = abs(J['shR'][0].x - J['shL'][0].x) / 2
        nz = shm.z + 0.02 * k
        def auf(x, z):   # Punkt auf der Vorderseite (−Y) bei Höhe z, von vorn eingeschossen
            hit = tree.ray_cast(Vector((x, shm.y - 60, z)), Vector((0, 1, 0)))
            return (hit[0] + hit[1] * 0.35 * 0.06 * k, hit[1]) if hit[0] else (None, None)
        def kugel(name, c, r, m, seg=(6, 4)):
            bm2 = bmesh.new(); UVK.uvkugel(bm2, u_segments=seg[0], v_segments=seg[1], radius=1.0)
            for v in bm2.verts: v.co = c + Vector((v.co.x * r[0], v.co.y * r[1], v.co.z * r[2]))
            me = bpy.data.meshes.new(name); bm2.to_mesh(me); bm2.free()
            o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        def spitz(name, a, b, ra, m):
            bm2 = bmesh.new(); bmesh.ops.create_cone(bm2, cap_ends=True, segments=5, radius1=ra, radius2=ra * 0.2, depth=1.0)
            d = b - a; q = d.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
            M4 = Matrix.Translation((a + b) / 2) @ q @ Matrix.Diagonal((1, 1, d.length, 1))
            for v in bm2.verts: v.co = M4 @ v.co
            me = bpy.data.meshes.new(name); bm2.to_mesh(me); bm2.free()
            o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); me.materials.append(m)
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
        # Runde 2 (Sokrates statt Chef, 362; Prüfer, Diogenes 1: nur ein heller Klecks unter dem Kinn): weniger, größere Knochen
        # mit Lücken dazwischen, abwechselnd Zahn und Röhrenknochen, der Schädel größer
        n_ = 10
        for t in range(n_ + 1):
            a = math.pi * (0.12 + 0.76 * t / n_)
            x = shm.x + math.cos(a) * shx * 0.62; z = nz - 0.32 * k * math.sin(a) ** 1.5
            P_, N_ = auf(x, z)
            if P_ is None: continue
            kugel('kette', P_, (0.035 * k,) * 3, M['band'])
            if 0 < t < n_:   # Knochen und Zähne hängen am Band (Runde 1b, Prüfer 1a: kaum zu sehen): größer
                if t % 2:
                    spitz('kette_zahn', P_ + N_ * 0.04 * k, P_ + N_ * 0.1 * k - Vector((0, 0, 0.3 * k)), 0.06 * k, M['kn'])
                else:   # Röhrenknochen mit Gelenkkopf unten
                    E_ = P_ + N_ * 0.08 * k - Vector((0, 0, 0.26 * k))
                    spitz('kette_zahn', P_ + N_ * 0.05 * k - Vector((0, 0, 0.02 * k)), E_, 0.045 * k, M['kn'])
                    kugel('kette', E_, (0.055 * k, 0.045 * k, 0.045 * k), M['kn'])
        P_, N_ = auf(shm.x, nz - 0.4 * k)
        if P_ is not None:   # der kleine Schädel vorn, zwei dunkle Höhlen
            kugel('kette_schaedel', P_ + N_ * 0.08 * k, (0.15 * k, 0.12 * k, 0.16 * k), M['kn'], (10, 7))
            for sd in (-1, 1):
                kugel('kette_hoehle', P_ + N_ * 0.2 * k + Vector((sd * 0.06 * k, 0, 0.02 * k)), (0.04 * k, 0.02 * k, 0.04 * k), M['band'])

    # ---- 6k. Kobold: heller Bauch (Doll: Brust und Bauch vorn, bias 0,12) und der dicke Schwanz bis auf den Boden
    if ECHSE:
        M['bauch'] = mat('kbauch', mixh(K['bauch'], 0x8A7A62, 0.3), grain=0.3, blot=0.35)
        if os.environ.get('KDIAG'): M['bauch'] = mat('kdbauch', 0xFFFFFF, grain=0, blot=0)   # Runde 3c: Bauch weiß
        body.data.materials.append(M['bauch']); bi_ = len(body.data.materials) - 1
        shz = J['shR'][0].z; cx = J['chest'][0].x; cy = J['chest'][0].y; shx = abs(J['shR'][0].x - J['shL'][0].x) / 2
        for p in body.data.polygons:
            c_ = body.matrix_world @ p.center
            # Runde 1c (Prüfer 1b: Bauch ein aufgeklebter Fleck auf der Brust): von der Hüfte bis unter den Hals, breiter
            # Runde 1d (1c: nur 21 Flächen gewählt, die Tiefe des Rumpfs passte nicht): nach der Richtung der Fläche, nach vorn
            n_ = body.matrix_world.to_3x3() @ p.normal
            # Runde 3 (Diogenes r2c, Prüfer 2c: kein heller Bauch): breiter und bis zur Kehle, heller (Liste „heller Bauch“)
            # Runde 3c (Prüfer 3b: kein heller Bauch; der Rumpf ist vorgebeugt, der Bauch zeigt zum Boden): weiter um die Flanken
            # und den Hals hinauf bis unter den Kiefer, wo die Kampfkamera hinsieht
            # Runde 3d (Prüfer 3c: der Bauch ein Querband über der Brust wie ein Bandeau, dazu ein Fleck im Schritt, mit dem Tuch
            # wie eine Windel): ein schmaler Streifen längs von der Kehle bis über den Nabel, an der Brust nur so breit wie der Hals
            # zur Hüfte hin breiter; der Schritt bleibt geschuppt
            wb = (0.42 + 0.2 * max(0.0, min(1.0, (shz - c_.z) / max(1.0, shz - hipz)))) * shx
            # Runde 3e (Prüfer 3d: nur eine helle Sichel oben auf der Brust wie eine Knochenkette): breiter, nur was nach vorn
            # zeigt, von der Kehle bis zum Unterbauch
            wb = 0.8 * shx
            if hipz + 3.0 < c_.z < J['neckTop'][0].z and abs(c_.x - cx) < wb and n_.y < -0.5 * n_.length:
                p.material_index = bi_
        # Doll: an der Wurzel hinter der Hüfte dick, nach unten und hinten geschwungen, das Ende liegt auf dem Boden
        # Runde 3 (Diogenes r2c (a): Schwanz nicht am Boden; Prüfer: gerader steifer Keil, bei 3 ein Strich hinter dem Bein wie ein
        # drittes Bein): nachgestellt im Stehen (held3-rig.blend, Bild 1 und 45) senkt die Hocke die ganze Figur um 0,066 der Höhe,
        # die Spitze stak 6,5 cm im Boden, das letzte Drittel verschwand unter dem Gras. Jetzt als Bogen: von der Wurzel erst nach
        # hinten, dann hinab, die hintere Hälfte liegt in der Hocke auf dem Boden und biegt zur Seite (Bezier, Mitte des
        # Querschnitts um seinen Halbmesser über dem Boden)
        h_ = Hg / F; pts = []; NS = 18
        RAD = lambda u: 0.08 * h_ * (1 - 0.85 * u) + 0.008 * h_
        # Runde 3c (Prüfer 3b: Schwanz ein gerader Keil, mit den großen Füßen ein Känguru-Dreibein): dick an der Wurzel, rasch
        # schlanker, eine lange dünne Spitze; der Teil am Boden schlängelt sich (S), die Spitze rollt sich ein
        RAD = lambda u: 0.078 * h_ * (1 - u) ** 1.6 + 0.009 * h_
        # Runde 3d (Prüfer 3c: dünner Schwanz wie bei einer Ratte; Liste „dicker Schwanz bis zum Boden“): dicker und erst im
        # letzten Drittel schlank
        RAD = lambda u: 0.1 * h_ * (1 - u) ** 1.1 + 0.014 * h_
        # Runde 3b (Prüfer 3a: im Spielbild waagerecht, Spitze 30–40 % der Höhe über dem Boden): nachgestellt (probe.gd „Schwanz …“)
        # liegt die Spitze auch in Godot auf (1–2 cm), zeigt aber von der Kamera weg: 30 cm nach hinten sind am Schirm 16 px
        # hinauf, 30 cm nach links (+x) 9 px hinab. Jetzt kurz nach hinten und hinab, dann links neben dem Fuß über den Boden
        # nach vorn, die Spitze am Schirm in Fußhöhe
        P0 = Vector((pel.x, pel.y + 0.07 * h_, hipz - 0.02 * h_)); P1 = Vector((pel.x + 0.02 * h_, pel.y + 0.26 * h_, hipz - 0.10 * h_))
        P2 = Vector((pel.x + 0.16 * h_, pel.y + 0.32 * h_, 0.0)); P3 = Vector((pel.x + 0.48 * h_, pel.y + 0.12 * h_, 0.0))
        for t in range(NS + 1):
            u = t / NS
            q = (1 - u) ** 3 * P0 + 3 * (1 - u) ** 2 * u * P1 + 3 * (1 - u) * u ** 2 * P2 + u ** 3 * P3
            w_ = max(0.0, (u - 0.4) / 0.6)
            # Runde 3e (Prüfer 3d: gerader starrer Keil wie eine Känguru-Stütze): das S am Boden kräftiger
            q = q + Vector((-0.12 * h_ * math.sin(math.pi * w_), 0.13 * h_ * math.sin(math.pi * w_ * 1.5) * w_, 0.0))
            q.z = max(q.z, 0.066 * h_ + RAD(u) + 0.004 * h_)
            pts.append(q)
        for t in range(len(pts) - 1):
            ra = RAD(t / NS); rb = RAD((t + 1) / NS)
            bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=12, radius1=ra, radius2=rb, depth=1.0)
            a, b = pts[t], pts[t + 1]; d = b - a
            q = d.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
            M4 = Matrix.Translation((a + b) / 2) @ q @ Matrix.Diagonal((1, 1, d.length * 1.15, 1))
            for v in bm.verts: v.co = M4 @ v.co
            me = bpy.data.meshes.new('schwanz'); bm.to_mesh(me); bm.free()
            o = bpy.data.objects.new('schwanz', me); scn.collection.objects.link(o)
            me.materials.append(mat('kdschwanz', 0x00FFFF, grain=0, blot=0) if os.environ.get('KDIAG') else M['gesicht'])   # Runde 3: Prüffarbe cyan
            o.parent = root; o.matrix_parent_inverse = root.matrix_world.inverted()
            for p in me.polygons: p.use_smooth = True
        # zu einem Stück verbinden und glätten (sonst Kanten zwischen den Kegeln)
        tl = [o for o in meshes() if o.name.startswith('schwanz')]
        bpy.ops.object.select_all(action='DESELECT')
        for o in tl: o.select_set(True)
        bpy.context.view_layer.objects.active = tl[0]; bpy.ops.object.join()
        sw = bpy.context.active_object; sw.name = 'schwanz'
        rm = sw.modifiers.new('vox', 'REMESH'); rm.mode = 'VOXEL'; rm.voxel_size = 0.006 * h_
        sm = sw.modifiers.new('glatt', 'SMOOTH'); sm.factor = 0.6; sm.iterations = 4
        bpy.ops.object.modifier_apply(modifier='vox'); bpy.ops.object.modifier_apply(modifier='glatt')
        dc = sw.modifiers.new('dc', 'DECIMATE'); dc.ratio = 0.35; bpy.ops.object.modifier_apply(modifier='dc')
        for p in sw.data.polygons: p.use_smooth = True

    # ---- 6z. Kobold Runde 1c (Prüfer 1b: Kopf liest sich als Fuchs, Kiefer und Zähne unsichtbar): rig.py bringt die ganze Figur
    # gleichmäßig auf 6000 Dreiecke (Modellregel 7); vorher Kopf 49k, Kappe 41k, Hände je 20k von 144k, der Kopf behielt 4 %.
    # Jetzt jedes Teil vorher auf sein Maß, Zähne, Hörner, Maul, Kamm und Augen bleiben ganz (rig.py: Gruppe „fest“)
    if KOB or GRAK:   # Grak: Kopf, Hände, Zopf ebenso auf ihr Maß, Kleidung und Platte zur Hälfte
        ZIEL = {'head': 2100 if ENTWURF else 1700, 'helm_kappe': 300, 'helm_kappe_rand': 200, 'handL': 700 if ENTWURF else 500, 'handR': 700 if ENTWURF else 500, 'body': 1200 if ENTWURF else 1500, 'schwanz': 300, 'head_bart': 600, 'head_zweig': 260, 'head_moos': 220}
        if GRAK:   # erster Bau: 36 600 Dreiecke vor dem Abbau (Umhang 11 800, Handgelenke je 7 600, Ohren je 1 900), der Kopf
            # bekäme beim gleichmäßigen Abbau auf 6000 nur 280; jetzt zusammen etwa 8000
            ZIEL = {'head': 1700, 'handL': 350, 'handR': 350, 'body': 1000, 'hair_zopf': 120, 'ear': 140, 'wristR': 120, 'wristL': 120,
                    'cloak': 600, 'platte': 450, 'schulter': 400, 'pants': 300, 'sleeves': 350, 'chain': 300, 'boots': 250, 'belt': 100,
                    'cuff': 60, 'clasp': 60}
        for o in list(meshes()):
            n_ = o.name.split('.')[0]
            drei = sum(len(p.vertices) - 2 for p in o.data.polygons)
            z_ = ZIEL.get(n_, drei // 2 if n_ in (('belt', 'loin', 'tabard', 'fell') + (('cloak', 'chain', 'sleeves', 'pants', 'boots', 'platte', 'schulter') if GRAK else ())) else drei)
            if drei > z_:
                dc = o.modifiers.new('dc', 'DECIMATE'); dc.ratio = z_ / drei; dc.use_collapse_triangulate = True
                bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='dc')
        print('GOBLIN Teile', sorted(((sum(len(p.vertices) - 2 for p in o.data.polygons), o.name) for o in meshes()), reverse=True)[:8])

    # ---- 7. Auf Goblingröße (Zentimeter wie held3; rig.py macht Meter daraus)
    bpy.context.view_layer.update()
    S_ = Matrix.Scale(F, 4)
    for o in [o for o in bpy.data.objects if o.parent is None]: o.matrix_world = S_ @ o.matrix_world
    J = {kk: [v[0] * F, [v[1][0] * F, v[1][1] * F]] for kk, v in J.items()}
    bpy.context.view_layer.update()
    top = max(max((o.matrix_world @ v.co).z for v in o.data.vertices) for o in meshes() if not o.name.startswith('ear'))
    json.dump({'J': {kk: [list(v[0]), list(v[1])] for kk, v in J.items()}, 'E': E}, open(T + '/gelenke.json', 'w'))
    # Griff für figur.gd (_hold): vom Unterarmgelenk bis zur Handmitte (held3: 3,6 cm hinter dem Handgelenk, Hände HAND) und
    # die halbe Handdicke nach innen (Held 2,4 cm), in Metern; CC0-Gerüst (348.12): Knochen hand_r beginnt am Handgelenk (griff_hand_m)
    grip = ((J['wrR'][0] - J['foR'][0]).length + 3.6 * HAND * F) / 100.0
    json.dump({'groesse_cm': round(top, 1), 'koerper_cm': round(Hg, 1), 'kopf_cm': round(k * F, 1), 'schulter_cm': round(J['shR'][0].z, 1),
               'griff_m': round(grip, 4), 'griff_hand_m': round(3.6 * HAND * F / 100.0, 4), 'handflaeche_m': round(2.4 * HAND * F / 100.0, 4)},
              open(T + '/goblin-masse.json', 'w'))
    bpy.ops.wm.save_as_mainfile(filepath=T + '/held3.blend')
    for o in meshes():
        if o.name.split('.')[0] in ('loin', 'tabard'):
            zs = [(o.matrix_world @ o.data.vertices[i].co).z for p in o.data.polygons for i in p.vertices]
            print('GOBLIN Lende %s %.1f–%.1f cm, Hals %.1f, Hüfte %.1f' % (o.name, min(zs), max(zs), J['neckTop'][0].z, J['hipR'][0].z))
    print('GOBLIN', kit, 'Groesse %.1f cm, Kopf %.1f cm, Schulter %.1f cm, Objekte %d' % (top, k * F, J['shR'][0].z, len(meshes())))


if __name__ == '__main__':
    nach() if '--nach' in sys.argv else treiber()
