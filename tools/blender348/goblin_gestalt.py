# Goblins auf gekauftem Körper, nach der Methode Kobold (kobold_gestalt.py, Kaufmann 10.12.; Chef 10.12., 16:29 „1 ja“, 16:49
# „in der grafischen Überarbeitung von Goblin … Fable … Und dass das mit den Animationen auch läuft“; 16:04 „die sollen vor allem
# nicht alle gleich ausschauen … Uniformität ist schlecht. Lebendig.“; 17:06 „Gleichtakt wollen wir definitiv nicht“).
# Alles aus dem Bestand (LISTE-BESTAND, CC0 1.0; Quaternius, der Stab des Schamanen von Avramania und Omie): Trachtenteile aus Modular Character Outfits Fantasy (Source: Ranger,
# Peasant, Knight, Wizard gemischt), Kopf und Hals Regular_Male_FullBody, Haare aus Universal Base Characters, Bewegungen aus der
# Universal Animation Library 1 (Pro) und 2. Eigen sind Maße und Farben (Kopfform v3/kopf.py, lange Ohren, Anteile, Haltung,
# Haut grün in drei Tönen, Tracht zu dunklem Leder und Lumpen gefärbt, Augen gelb mit Schlitz) und zwei kleine Hauer wie bei Grak.
# Waffen aus waffen.py in der Faust der gekauften Bewegungen.
# Aufruf: OUT=<ordner> CC0=<cc0> KAUF=<kaufpakete> WAFFEN=<ordner mit scimitar-rost.glb …> ART=goblin KIT=leder|kappe|helm python -I goblin_gestalt.py
#         -> <OUT>/<art>-<kit>.glb, <art>-<kit>-info.json
import bpy, bmesh, os, sys, json, math
import numpy as np
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'v3'))
import kopf as K
from glbquat import quat_stetig

OUT = os.environ.get('OUT', os.path.expanduser('~/gob'))
CC0 = os.environ.get('CC0', os.path.expanduser('~/cc0'))
KAUF = os.environ.get('KAUF', '/home/user/bornim-kaufmodelle')
WAFFEN = os.environ.get('WAFFEN', os.path.expanduser('~/waffen'))
KIT = os.environ.get('KIT', 'kappe')
TEX = int(os.environ.get('TEX', '1024'))
os.makedirs(os.path.join(OUT, 'tex'), exist_ok=True)


def zahl(name, vorgabe):
    return float(os.environ.get(name, vorgabe))


ART = os.environ.get('ART', 'goblin')
# je Kit: Größe (m), Waffen, Teile der Tracht (Netze aus All_Male.gltf), Farbe je Teil (Anfang des Netznamens -> Farbe, auf die das
# gekaufte Bild gezogen wird), Haar, Statur (dick: Rumpf quer; bein; kopf; arm), Haltung (beug), Haut, Kopfform, Bewegungen, Takt
ARTEN = {'goblin': {
    # Säbel und Schild: der Schläger der Horde, breit, Irokesenkamm, Lederwams mit Stachelschulter
    'leder': dict(h=1.10, r='scimitar-rost', l='round_shield-grob',
                  teile=['Male_Ranger_Body', 'Male_Ranger_Body_Belt_1', 'Male_Ranger_Arms', 'Male_Ranger_Arms_Bracer', 'Male_Peasant_Legs',
                         'Male_Ranger_Feet_Boots', 'Male_Knight_Acc_Pauldron_Spike'],
                  farbe={'Male_Ranger': 0x3A2A1C, 'Male_Peasant': 0x24221E, 'Male_Knight': 0x34363A},
                  haare=['Hair_Mohawk'], haarfarbe=0x181410, dick=1.15, bein=0.55, kopf=1.5, arm=1.15, beug='5,7,7,-6,-12',
                  haut=0x4A5A34, form=dict(breite=0.10, kiefer=0.22, nase=0.45, kinn=0.010, laenge=0.10), ohr=0.115, hauer=1.0, takt=1.0,
                  bew={'Stehen': 'Idle_Shield_Loop', 'Gehen': 'Walk_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                       'Hieb': 'Sword_Regular_A', 'Hieb2': 'Sword_Light_C', 'Hieb3': 'Sword_Regular_C', 'Abwehr': 'Sword_Block',
                       'Ausweichen': 'Jog_Right_Loop', 'Ausweichen links': 'Jog_Left_Loop', 'Treffer': 'Hit_Shoulder_L',
                       'Treffer2': 'Hit_Stomach', 'Tod': 'Death01', 'Tod2': 'Death02', 'Tod3': 'Death01', 'Tod4': 'Death02'}, tod_dreh={'Tod3': 90, 'Tod4': 90}),
    # Handbeil: der Kleine, Hagere mit der Kapuze, lauert tief, hackt von oben
    'kappe': dict(h=1.00, r='handaxe-rost', l='',
                  teile=['Male_Peasant_Body', 'Male_Peasant_Arms', 'Male_Ranger_Legs', 'Male_Peasant_Feet', 'Male_Ranger_Head_Hood',
                         'Male_Knight_Acc_Scarf'],
                  farbe={'Male_Peasant': 0x2C2A20, 'Male_Ranger_Legs': 0x30241A, 'Male_Ranger_Head': 0x2A1E18, 'Male_Knight': 0x3C1C16},
                  haare=[], haarfarbe=0x181410, dick=1.0, bein=0.52, kopf=1.6, arm=1.2, beug='6,8,8,-10,-16',
                  haut=0x4A5C46, form=dict(nase=0.85, hoecker=0.016, kinn=0.016, laenge=0.26, breite=-0.06, ohren=0.3), ohr=0.12, hauer=0.6, takt=0.9,
                  bew={'Stehen': 'Zombie_Idle_Loop', 'Gehen': 'Crouch_Fwd_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                       'Hieb': 'Sword_Attack', 'Hieb2': 'Sword_Light_B', 'Hieb3': 'Sword_UpperCut', 'Abwehr': 'Dodge_Left',
                       'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Head',
                       'Treffer2': 'Hit_Shoulder_R', 'Tod': 'Death02', 'Tod2': 'Death01', 'Tod3': 'Death02', 'Tod4': 'Death01'}, tod_dreh={'Tod3': -90, 'Tod4': -90}),
    # zwei Klingen: der Lange mit dem Hörnerhelm, sehnig, schnell, Stoffwams mit Schulterstück
    'helm': dict(h=1.18, r='scimitar-rost', l='dagger-rost',
                 teile=['Male_Knight_Body_Cloth', 'Male_Peasant_Arms', 'Male_Ranger_Legs', 'Male_Ranger_Feet_Boots', 'Male_Knight_Head_Horns',
                        'Male_Ranger_Acc_Pauldron'],
                 farbe={'Male_Knight_Body': 0x3A2420, 'Male_Knight_Head': 0x3A3A3C, 'Male_Peasant': 0x2A2A24, 'Male_Ranger': 0x2E2418},
                 haare=[], haarfarbe=0x181410, dick=1.05, bein=0.60, kopf=1.45, arm=1.2, beug='3,5,5,-8,-14',
                 haut=0x5E6238, form=dict(nase=0.6, kinn=0.02, laenge=0.18, kiefer=0.08, brauen=0.014), ohr=0.105, hauer=0.8, takt=0.82,
                 bew={'Stehen': 'Sword_Idle', 'Gehen': 'Zombie_Walk_Fwd_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                      'Hieb': 'Sword_Attack_Standing', 'Hieb2': 'Sword_Regular_B', 'Hieb3': 'Sword_Dash', 'Abwehr': 'Sword_Block',
                      'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Chest',
                      'Treffer2': 'Hit_Head', 'Tod': 'Death01', 'Tod2': 'Death02', 'Tod3': 'Death02', 'Tod4': 'Death01'}, tod_dreh={'Tod3': 90, 'Tod4': 90}),
},
 # Späher: Kurzbogen links, die rechte Hand zieht die Sehne (gekaufte Bogenbewegungen der UAL2); leichter, hagerer als die Krieger
 'goblin_archer': {
    # der Lauerer mit der Kapuze: hager, lang, sieht sich um
    'kapuze': dict(h=1.08, r='', l='shortbow',
                   teile=['Male_Ranger_Body', 'Male_Ranger_Arms', 'Male_Ranger_Arms_Bracer', 'Male_Ranger_Legs', 'Male_Peasant_Feet',
                          'Male_Ranger_Head_Hood'],
                   farbe={'Male_Ranger_Body': 0x34301E, 'Male_Ranger_Arms': 0x2E2416, 'Male_Ranger_Legs': 0x2A2620,
                          'Male_Ranger_Head': 0x2E2C1C, 'Male_Peasant': 0x2A2018},
                   haare=[], haarfarbe=0x181410, dick=0.95, bein=0.60, kopf=1.5, arm=1.2, beug='4,6,6,-8,-12',
                   haut=0x566038, form=dict(nase=0.8, hoecker=0.012, kinn=0.014, laenge=0.22, breite=-0.04, ohren=0.3), ohr=0.12, hauer=0.5,
                   takt=1.0,
                   bew={'Stehen': 'Idle_LookAround_Loop', 'Gehen': 'Crouch_Fwd_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                        'Spannen': 'Bow_Notch', 'Zielen': 'Bow_Aim_Neutral', 'Schuss': 'Bow_Shoot', 'Hieb': 'Kick', 'Abwehr': 'Dodge_Left',
                        'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Chest',
                        'Treffer2': 'Hit_Shoulder_L', 'Tod': 'Death02', 'Tod2': 'Death01', 'Tod3': 'Death02', 'Tod4': 'Death01'}, tod_dreh={'Tod3': -90, 'Tod4': -90}),
    # der Kleine mit dem Zopf: barhäuptig, flink, schießt schnell hintereinander
    'kappe': dict(h=0.98, r='', l='shortbow',
                  teile=['Male_Peasant_Body', 'Male_Ranger_Arms', 'Male_Peasant_Legs', 'Male_Ranger_Feet_Boots', 'Male_Knight_Acc_Scarf'],
                  farbe={'Male_Peasant_Body': 0x3A2C1E, 'Male_Ranger_Arms': 0x2A2218, 'Male_Peasant_Legs': 0x26241E,
                         'Male_Ranger_Feet': 0x241C14, 'Male_Knight': 0x40201A},
                  haare=['Hair_Ponytail_2'], haarfarbe=0x14100C, dick=1.0, bein=0.52, kopf=1.6, arm=1.15, beug='4,5,5,-16,-24',
                  haut=0x4A5A34, form=dict(breite=0.06, kiefer=0.14, nase=0.5, kinn=0.012, laenge=0.12), ohr=0.12, hauer=0.8, takt=0.85,
                  bew={'Stehen': 'Bow_Aim_Down', 'Gehen': 'Walk_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                       'Spannen': 'Bow_Notch', 'Zielen': 'Bow_Aim_Neutral', 'Schuss': 'Bow_RapidShoot_Loop', 'Hieb': 'Melee_Knee+Melee_Knee_Rec',
                       'Abwehr': 'Dodge_Right', 'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Head',
                       'Treffer2': 'Hit_Stomach', 'Tod': 'Death01', 'Tod2': 'Death02', 'Tod3': 'Death01', 'Tod4': 'Death02'}, tod_dreh={'Tod3': 90, 'Tod4': 90}),
    # der Alte mit dem Kamm: breit, Schulterstück, zielt lange
    'fell': dict(h=1.14, r='', l='shortbow',
                 teile=['Male_Knight_Body_Cloth', 'Male_Peasant_Arms', 'Male_Ranger_Legs', 'Male_Ranger_Feet_Boots', 'Male_Ranger_Acc_Pauldron',
                        'Male_Ranger_Body_Belt_1'],
                 farbe={'Male_Knight_Body': 0x2E2A1E, 'Male_Peasant': 0x2A261E, 'Male_Ranger_Legs': 0x30241A, 'Male_Ranger': 0x34281A},
                 haare=['Hair_Mohawk'], haarfarbe=0x2A1A12, dick=1.1, bein=0.58, kopf=1.45, arm=1.2, beug='3,5,5,-6,-10',
                 haut=0x5E6238, form=dict(nase=0.6, kinn=0.02, laenge=0.16, kiefer=0.16, brauen=0.012), ohr=0.11, hauer=1.0, takt=1.12,
                 bew={'Stehen': 'Idle_Loop', 'Gehen': 'Zombie_Walk_Fwd_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                      'Spannen': 'Bow_Notch', 'Zielen': 'Bow_Aim_Neutral', 'Schuss': 'Bow_Shoot', 'Hieb': 'Melee_Hook+Melee_Hook_Rec',
                      'Abwehr': 'Dodge_Left', 'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Shoulder_R',
                      'Treffer2': 'Hit_Chest', 'Tod': 'Death02', 'Tod2': 'Death01', 'Tod3': 'Death01', 'Tod4': 'Death02'}, tod_dreh={'Tod3': -90, 'Tod4': -90}),
 },
 # Schamane: Stab mit Schädel links (Chef 26.10.: Hände getauscht), die Rechte zaubert (gekaufte Zaubergesten der UAL1); Augen grün
 'goblin_shaman': {
    # die rußschwarze Robe: hager, steht mit erhobener Hand
    'robe': dict(h=1.04, r='', l='staff-schamane', auge=0x40D020, stab=dict(schaft='omie', lang=1.25, dunkel=0.45), stabarm_aus=40,
                 teile=['Male_Wizard_Body', 'Male_Wizard_Arms', 'Male_Wizard_Legs', 'Male_Wizard_Feet', 'Male_Wizard_Body_Belt',
                        'Male_Ranger_Head_Hood'],
                 farbe={'Male_Wizard': 0x1E1C1A, 'Male_Ranger_Head': 0x221C18},
                 haare=[], haarfarbe=0x181410, dick=0.92, bein=0.56, kopf=1.55, arm=1.25, beug='6,8,8,-10,-16',
                 haut=0x4A5C46, form=dict(nase=0.9, hoecker=0.018, kinn=0.018, laenge=0.28, breite=-0.08, ohren=0.3), ohr=0.12, hauer=0.4,
                 takt=1.1,
                 bew={'Stehen': 'Idle_Loop', 'Gehen': 'Walk_Formal_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                      'Zauber': 'Spell_Simple_Enter+Spell_Simple_Shoot+Spell_Simple_Exit',
                      'Zauber2': 'Spell_Double_Enter+Spell_Double_Shoot_Loop+Spell_Double_Shoot_Loop+Spell_Double_Exit',
                      'Hieb': 'Shield_Dash', 'Hieb2': 'Zombie_Scratch', 'Abwehr': 'Dodge_Left', 'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left',
                      'Treffer': 'Hit_Chest', 'Treffer2': 'Hit_Head', 'Tod': 'Death01', 'Tod2': 'Death02', 'Tod3': 'Death01', 'Tod4': 'Death02'}, tod_dreh={'Tod3': 90, 'Tod4': 90}),
    # der Wilde mit dem langen Haar (Zotteln lasen sich aus der Spielkamera als Klumpen): breit, Löwenschulter als Trophäe, tief gebückt
    'fell': dict(h=1.10, r='', l='staff-schamane', auge=0x40D020, stab=dict(schaft='avra', lang=1.15, dick=1.5, schaedel='Skull', schaedel_f=0.75, dunkel=0.5), stabarm_aus=50,
                 teile=['Male_Peasant_Body', 'Male_Wizard_Arms', 'Male_Peasant_Legs', 'Male_Peasant_Feet', 'Male_Noble_Acc_Pauldron_Lion',
                        'Male_Knight_Acc_Scarf'],
                 farbe={'Male_Peasant': 0x2A241C, 'Male_Wizard': 0x221E1A, 'Male_Noble': 0x4A4032, 'Male_Knight': 0x3C1C16},
                 haare=['Hair_Long'], haarfarbe=0x3A342C, dick=1.12, bein=0.54, kopf=1.5, arm=1.2, beug='2,3,3,-18,-26',
                 haut=0x5A5E3A, form=dict(breite=0.08, kiefer=0.18, nase=0.55, kinn=0.012, laenge=0.12), ohr=0.115, hauer=0.9, takt=0.95,
                 bew={'Stehen': 'Zombie_Idle_Loop', 'Gehen': 'Zombie_Walk_Fwd_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                      'Zauber': 'Spell_Double_Enter+Spell_Double_Shoot_Loop+Spell_Double_Shoot_Loop+Spell_Double_Exit',
                      'Zauber2': 'Spell_Simple_Enter+Spell_Simple_Shoot+Spell_Simple_Exit',
                      'Hieb': 'Shield_Dash', 'Hieb2': 'Melee_Hook+Melee_Hook_Rec', 'Abwehr': 'Dodge_Right', 'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left',
                      'Treffer': 'Hit_Stomach', 'Treffer2': 'Hit_Shoulder_L', 'Tod': 'Death02', 'Tod2': 'Death01', 'Tod3': 'Death02', 'Tod4': 'Death01'}, tod_dreh={'Tod3': -90, 'Tod4': -90}),
    # der Gehörnte: Robe, Hörnerhaube ohne Visier, Schal; der Größte der drei
    'beides': dict(h=1.16, r='', l='staff-schamane', auge=0x40D020, stab=dict(schaft='avra', lang=1.6, dick=1.5, schaedel='Skull_Top', schaedel_f=0.9, neig=25, dunkel=0.4), stabarm_aus=30,
                   teile=['Male_Wizard_Body', 'Male_Wizard_Arms', 'Male_Wizard_Legs', 'Male_Ranger_Feet_Boots', 'Male_Knight_Head_Horns',
                          'Male_Knight_Acc_Scarf'],
                   farbe={'Male_Wizard': 0x2A1C1A, 'Male_Ranger': 0x221A14, 'Male_Knight_Head': 0x3A3A3C, 'Male_Knight_Acc': 0x1E1C1A},
                   haare=[], haarfarbe=0x181410, dick=1.0, bein=0.60, kopf=1.45, arm=1.2, beug='3,5,5,-6,-12',
                   haut=0x5E6238, form=dict(nase=0.6, kinn=0.02, laenge=0.18, kiefer=0.08, brauen=0.014), ohr=0.105, hauer=0.7, takt=1.2,
                   bew={'Stehen': 'Spell_Simple_Idle_Loop', 'Gehen': 'Walk_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                        'Zauber': 'Spell_Simple_Enter+Spell_Simple_Shoot+Spell_Simple_Shoot+Spell_Simple_Exit',
                        'Zauber2': 'Spell_Double_Enter+Spell_Double_Idle_Loop+Spell_Double_Exit',
                        'Hieb': 'Shield_Dash', 'Hieb2': 'Kick', 'Abwehr': 'Dodge_Left', 'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left',
                        'Treffer': 'Hit_Shoulder_R', 'Treffer2': 'Hit_Chest', 'Tod': 'Death01', 'Tod2': 'Death02', 'Tod3': 'Death02', 'Tod4': 'Death01'}, tod_dreh={'Tod3': 90, 'Tod4': 90}),
 }}
KITS = ARTEN[ART][KIT]
HAUT = KITS['haut']
HAAR = KITS['haarfarbe']
AUGE = KITS.get('auge', 0xE0B020)                       # gelb; Schamane grün
ZAHN = 0xC8BC98
FORM = dict(K.FORMEN['kantig'])
FORM.update(nase=0.5, hoecker=0.010, nasenbreite=0.45, spitze=0.008, ohren=1.3, brauen=0.006,
            augen_gross=zahl('KAUGE', 0.9), augen_schmal=0.0, augen_tief=0.004, bdick=0.6, bwinkel=0.002)
FORM.update(KITS['form'])
if not KITS['ohr']: FORM['ohren'] = 0.0     # unter dem Helm
BEIN_L, BEIN_D, RUMPF, KOPF_F, HAND_F, DICK, ARM_F = KITS['bein'], 0.9 * KITS['dick'], 0.88, KITS['kopf'], 1.3, KITS['dick'], KITS['arm']
BEUGE = [float(x) for x in KITS['beug'].split(',')]     # spine_01..03, neck_01, Head
QUELLEN = []


def lin(h):
    c = [((h >> s) & 255) / 255.0 for s in (16, 8, 0)]
    return np.array([x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c])


def srgb(h):
    return np.array([((h >> s) & 255) / 255.0 for s in (16, 8, 0)])


def finde(name, in_pfad=''):
    for wurzel in (KAUF, CC0):
        for wo, _, fs in sorted(os.walk(wurzel)):
            if name in fs and in_pfad.replace('/', os.sep) in wo: return os.path.join(wo, name)
    raise SystemExit('fehlt im Bestand: ' + name)


def importiere(pfad):
    vorher = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=pfad)
    neu = [o for o in bpy.data.objects if o not in vorher]
    for o in list(neu):     # der glTF-Import bringt eine Kugel ohne Material mit (Quaternius-Exporte)
        if o.type == 'MESH' and o.name.startswith('Icosphere'):
            neu.remove(o); bpy.data.objects.remove(o)
    QUELLEN.append(os.path.basename(pfad))
    return neu


welt, setze, glatt = K._welt, K._zurueck, K._glatt


def gewicht_feld(o, namen):
    idx = {o.vertex_groups[n].index: n for n in namen if n in o.vertex_groups}
    w = np.zeros(len(o.data.vertices))
    for v in o.data.vertices:
        for g in v.groups:
            if g.group in idx: w[v.index] += g.weight
    return w


def an_ruestung(o, arm):
    mw = o.matrix_world.copy()
    o.parent = arm; o.parent_type = 'OBJECT'
    o.matrix_world = mw
    mod = next((m for m in o.modifiers if m.type == 'ARMATURE'), None) or o.modifiers.new('Armature', 'ARMATURE')
    mod.object = arm


# ---------------------------------------------------------------- (1) Tracht und Gerüst: Teile aus allen Männertrachten gemischt
bpy.ops.wm.read_factory_settings(use_empty=True)
teile = importiere(finde('All_Male.gltf', 'Outfits'))
ARM = next(o for o in teile if o.type == 'ARMATURE'); ARM.name = 'Goblin'
T = {}
for o in teile:
    if o.type != 'MESH': continue
    if o.name.split('.')[0] in KITS['teile'] and o.name.split('.')[0] not in T: T[o.name.split('.')[0]] = o
    else: bpy.data.objects.remove(o)
fehlt = [t for t in KITS['teile'] if t not in T]
assert not fehlt, fehlt

# Lumpen-Ausfransschleife entfernt (26.12., Paket A): 2-Runden-Vertex-Loeschen am unteren _Body-Saum erzeugte Durchblick-Loecher in der Taille,
# weil Regular_Male_FullBody unter z < 1.30 geloescht ist (s. u.) und Kits ohne Guertel dadurch offen klafften.

# ---------------------------------------------------------------- (2) Kopf und Hals der Kauffigur, Haar
kt = importiere(finde('Regular_Male_FullBody.gltf'))
KOPF = next(o for o in kt if o.type == 'MESH' and o.name.startswith('Regular'))
AUGEN = next(o for o in kt if o.type == 'MESH' and o.name.startswith('Eyes'))
for o in kt:
    if o not in (KOPF, AUGEN): bpy.data.objects.remove(o)
HAARE = []
for n in KITS['haare'] + ([] if os.environ.get('BRAUEN', '0') == '0' else ['Eyebrows_Thick']):     # ohne Brauenhaar: der Wulst reicht, die Augen bleiben von oben sichtbar
    ht = importiere(finde(n + '.gltf', 'Rigged to Head Bone'))
    h = next(o for o in ht if o.type == 'MESH')
    for o in ht:
        if o is not h: bpy.data.objects.remove(o)
    HAARE.append(h)
AMKOPF = [o for n, o in T.items() if '_Head_' in n]     # Kapuze, Helm: gehen mit der Kopfform mit
for o in [KOPF, AUGEN] + HAARE:
    an_ruestung(o, ARM)
# wie Grak: Kopf, Hals und Brustansatz behalten; was die Tracht deckt, fällt weg, was durchstäche, rückt 4 mm unter den Stoff
V = welt(KOPF)
w_kh = gewicht_feld(KOPF, ('Head', 'neck_01'))
stoff_v, stoff_f = [], []
for o in [o for n, o in T.items() if '_Body' in n or '_Arms' in n]:
    W_ = welt(o); n0 = len(stoff_v); stoff_v += [Vector(v) for v in W_]
    stoff_f += [tuple(n0 + i for i in p_.vertices) for p_ in o.data.polygons]
STOFF = BVHTree.FromPolygons(stoff_v, stoff_f)
weg = (V[:, 2] < 1.30) | (np.abs(V[:, 0]) > 0.20)
for i in np.nonzero(~weg & (w_kh < 0.6))[0]:
    p_ = Vector(V[i]); achse = Vector((0.0, 0.03, p_.z))
    r_ = p_ - achse; r_.z = 0.0
    if r_.length < 1e-4: continue
    loc, nor, _, dist = STOFF.find_nearest(p_)
    if loc is not None and (p_ - loc).dot(nor) > -0.004 and dist < 0.03:
        V[i] = loc - nor * 0.004
        p_ = Vector(V[i])
    treffer = STOFF.ray_cast(p_ + r_.normalized() * 0.001, r_.normalized(), 0.06)
    if treffer[0] is not None and p_.z < 1.60: weg[i] = True
setze(KOPF, V)
bm = bmesh.new(); bm.from_mesh(KOPF.data); bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(weg)[0]], context='VERTS')
bm.to_mesh(KOPF.data); bm.free()
KOPF.name = 'Goblin_Kopf'

# ---------------------------------------------------------------- (3) Kopfform: breiter Kiefer, Hakennase, lange Ohren zur Seite
P = K.forme([KOPF, AUGEN] + HAARE + AMKOPF, FORM, haut=KOPF)
# Ohren lang und spitz nach außen hinten: der äußere Teil des Ohrs wird zur Seite gezogen und läuft spitz zu
V = welt(KOPF); x, y, z = V[:, 0], V[:, 1], V[:, 2]
SPITZ = zahl('KSPITZ', KITS['ohr'])
for s in (1.0, -1.0):
    seite = x * s
    hoch = (z > P['augen_z'] - 0.05) & (z < P['augen_z'] + 0.06)
    aussen = float(seite[hoch].max())
    ohr = glatt(aussen - 0.030, aussen - 0.016, seite) * hoch
    if not (ohr > 0.5).any(): continue
    zm, ym = float(z[ohr > 0.5].mean()), float(y[ohr > 0.5].mean())
    t = glatt(aussen - 0.022, aussen, seite) * ohr
    V[:, 0] += s * SPITZ * t ** 1.3
    V[:, 2] = np.where(t > 0, zm + (z - zm) * (1 - 0.6 * t) + 0.55 * SPITZ * t, V[:, 2])
    V[:, 1] = np.where(t > 0, ym + (y - ym) * (1 - 0.5 * t) + 0.45 * SPITZ * t, V[:, 1])
setze(KOPF, V)
P = K.merkpunkte(KOPF, AUGEN)

# Helm: das Visier weg, damit das Gesicht zu sehen ist (Chef: jeder Goblin eigene Gestalt; ein gesichtsloser Helm liest sich als Ritter)
for o in AMKOPF:
    if 'Horns' not in o.name and 'Armet' not in o.name: continue
    W_ = welt(o)
    vorn = (W_[:, 1] < P['augen_y'] + zahl('VISIER_Y', 0.035)) & (W_[:, 2] < P['augen_z'] + zahl('VISIER_O', 0.035)) & (np.abs(W_[:, 0]) < P['augen_x'] + zahl('VISIER_X', 0.03))
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(vorn)[0]], context='VERTS')
    bm.to_mesh(o.data); bm.free()
    print('VISIER %s: %d Ecken weg' % (o.name, int(vorn.sum())))

def rohr(punkte, radien, n=8):
    verts, faces = [], []
    for i, (p, r) in enumerate(zip(punkte, radien)):
        d = (punkte[min(i + 1, len(punkte) - 1)] - punkte[max(i - 1, 0)]).normalized()
        a = d.orthogonal().normalized(); b = d.cross(a).normalized()
        for k in range(n):
            ang = 2 * math.pi * k / n
            verts.append(p + (a * math.cos(ang) + b * math.sin(ang)) * r)
    for i in range(len(punkte) - 1):
        for k in range(n):
            faces.append((i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k))
    return verts, faces


# Hauer wie bei Grak (grak_gestalt.py), kleiner: aus dem Unterkiefer an den Mundwinkeln vor der Oberlippe nach oben
HAUER = []
V = welt(KOPF); x, y, z = V[:, 0], V[:, 1], V[:, 2]
for s in (-1, 1):
    g = KITS['hauer'] * (1.0 if s > 0 else 0.8)     # ungleich lang
    m_ = (np.abs(x - s * 0.022) < 0.006) & (np.abs(z - (P['mund_z'] - 0.008)) < 0.007) & (y < P['mitte'][1])
    yb = float(y[m_].min()) + 0.006 if m_.any() else P['kinn_y'] + 0.006
    b = Vector((s * 0.021, yb, P['mund_z'] - 0.012))
    pts = [b + Vector((s * 0.003 * t_ ** 1.5, -0.016 * math.sin(t_ * math.pi / 2), 0.046 * g * t_)) for t_ in np.linspace(0, 1, 6)]
    vs, fs = rohr(pts, [0.0064, 0.0062, 0.0054, 0.0042, 0.0026, 0.0004])
    me = bpy.data.meshes.new('Goblin_Hauer'); me.from_pydata([tuple(v) for v in vs], [], fs); me.update()
    o = bpy.data.objects.new('Goblin_Hauer_%s' % ('l' if s > 0 else 'r'), me); bpy.context.scene.collection.objects.link(o)
    o.vertex_groups.new(name='Head').add(range(len(vs)), 1.0, 'REPLACE')
    for p_ in me.polygons: p_.use_smooth = True
    an_ruestung(o, ARM); HAUER.append(o)


# ---------------------------------------------------------------- (4) Farben: die gekauften Bilder umfärben (Struktur bleibt)
def farbknoten(mat):
    for n_ in mat.node_tree.nodes:
        if n_.type == 'TEX_IMAGE' and n_.image and not any(k in n_.image.name for k in ('Normal', 'Rough', 'ORM')):
            return n_


def lade(bild, kante):
    if not bild.filepath:     # im GLB eingebettet: erst ablegen
        bild.filepath_raw = os.path.join(OUT, 'tex', bild.name + '.png'); bild.file_format = 'PNG'; bild.save()
    im = Image.open(bpy.path.abspath(bild.filepath)).convert('RGB')
    if im.size[0] != kante: im = im.resize((kante, kante), Image.LANCZOS)
    return np.asarray(im, dtype=np.float32) / 255.0


def speichere(a, name):
    p = os.path.join(OUT, 'tex', name)
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(p)
    return p


def auf_farbe(a, ziel, kontrast=1.0, rest=0.0):
    # Helligkeit des gekauften Bilds (Falten, Nähte, Poren, Strähnen) mal Zielfarbe; rest: Anteil der alten Farbe, der bleibt
    lum = a.mean(2)
    med = float(np.median(lum[lum > 0.08])) if (lum > 0.08).any() else 0.5
    f = np.clip(lum / med, 0.15, 2.2) ** kontrast
    b = srgb(ziel)[None, None, :] * f[..., None]
    if rest: b = b * (1 - rest) + a * (srgb(ziel).mean() / max(med, 1e-3)) * rest
    return b


def schmutz(b, staerke, saat, ton=(0.55, 0.50, 0.38)):
    # Dreck und Flecken: grobes und feines Rauschen dunkelt das Bild fleckig ab und zieht es ins Erdige (Lumpen, ungewaschen)
    rs = np.random.RandomState(saat); Hh, Ww = b.shape[:2]
    n = np.zeros((Hh, Ww), np.float32)
    for k, g in ((6, 0.5), (14, 0.3), (40, 0.2)):
        im = Image.fromarray((rs.rand(k, k) * 255).astype(np.uint8)).resize((Ww, Hh), Image.BICUBIC)
        n += g * np.asarray(im, dtype=np.float32) / 255.0
    n = np.clip((n - 0.35) / 0.4, 0, 1) ** 1.5
    return b * (1 - staerke * n[..., None]) * (1 - 0.5 * staerke * n[..., None] * (1 - np.array(ton))[None, None, :])


def faerbe_haut(a):
    b = schmutz(auf_farbe(a, HAUT, 1.25), 0.45, 3)
    lum = a.mean(2); med = float(np.median(lum[lum > 0.08]))
    b[..., 2] *= np.clip(0.92 + 0.2 * (lum / med - 1), 0.75, 1.1)     # Tiefen wärmer, Lichter kälter
    return b


def faerbe_tracht(a):
    # Lumpen: Stoff und Leder dunkel und stumpf, die eigene Farbe der Teile bleibt zu einem Drittel (Leder bleibt von Stoff verschieden)
    return a


def faerbe_auge(a):
    # Iris bernstein, Augapfel gelblich trüb, Pupille ein senkrechter Schlitz (Entwurf A)
    Hh, Ww = a.shape[:2]
    mx, mn = a.max(2), a.min(2)
    s = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    iris = np.clip((s - 0.15) / 0.15, 0, 1)
    dunkel = (a.mean(2) < 0.08) & (iris < 0.5)     # Pupille
    b = a * np.array([0.85, 0.62, 0.22])
    ir = srgb(AUGE)[None, None, :] * np.clip(a.mean(2, keepdims=True) / 0.30, 0.4, 1.5)
    b = b * (1 - iris[..., None]) + ir * iris[..., None]
    # Pupillen suchen (zusammenhängende dunkle Flecken) und durch Schlitze ersetzen
    from PIL import ImageChops
    mk = Image.fromarray((dunkel * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))
    lab = np.asarray(mk) > 0
    gesehen = np.zeros_like(lab)
    bild = Image.fromarray((np.clip(b, 0, 1) * 255).astype(np.uint8)); dr = ImageDraw.Draw(bild)
    for yy, xx in zip(*np.nonzero(lab)):
        if gesehen[yy, xx]: continue
        st = [(yy, xx)]; gesehen[yy, xx] = True; pts = []
        while st:
            cy, cx = st.pop(); pts.append((cy, cx))
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < Hh and 0 <= nx < Ww and lab[ny, nx] and not gesehen[ny, nx]:
                    gesehen[ny, nx] = True; st.append((ny, nx))
        if len(pts) < 20: continue
        pa = np.array(pts); cy, cx = pa.mean(0); r = math.sqrt(len(pts) / math.pi)
        if r > Ww * 0.2: continue
        dr.ellipse([cx - r * 1.25, cy - r * 1.25, cx + r * 1.25, cy + r * 1.25], fill=tuple(int(c * 255) for c in srgb(AUGE) * 0.9))
        dr.ellipse([cx - r * 0.38, cy - r * 1.2, cx + r * 0.38, cy + r * 1.2], fill=(10, 7, 5))
        print('AUGE Pupille bei %d,%d Radius %.1f' % (cx, cy, r))
    return np.asarray(bild, dtype=np.float32) / 255.0


NEU = {}     # (altes Material, Art) -> neues Material


def umfaerben(o, i, art, fn, kante=TEX):
    m = o.data.materials[i]
    if (m.name, art) not in NEU:
        m2 = m.copy(); m2.name = 'Goblin_' + art
        kn = farbknoten(m2)
        kn.image = bpy.data.images.load(speichere(fn(lade(kn.image, kante)), '%s_%s_%s.png' % (ART, art, KIT)), check_existing=True)
        NEU[(m.name, art)] = m2
    o.data.materials[i] = NEU[(m.name, art)]



def farbe_von(name):
    for k in sorted(KITS['farbe'], key=len, reverse=True):
        if name.startswith(k): return KITS['farbe'][k]
    raise SystemExit('keine Farbe für ' + name)


for o in [KOPF] + list(T.values()):
    for i, m in enumerate(o.data.materials):
        if m is None: continue
        if m.name.startswith('MI_Regular'): umfaerben(o, i, 'haut', faerbe_haut)
        else:
            z_ = farbe_von(o.name); eisen = z_ in (0x34363A, 0x3A3A3C)
            umfaerben(o, i, 'tracht_%06x' % z_, (lambda a, z_=z_, eisen=eisen: schmutz(schmutz(auf_farbe(a, z_, 0.6 if eisen else 0.5, 0.0 if eisen else 0.2), 0.85, 7), 0.5, 23, ton=(0.35, 0.3, 0.25))))
umfaerben(AUGEN, 0, 'auge', faerbe_auge, 256)
for h in HAARE:
    for i in range(len(h.data.materials)):     # Zotteln haben zwei Bilder
        umfaerben(h, i, 'haar', lambda a: schmutz(auf_farbe(a, HAAR, 1.4), 0.25, 11), 512)
# Hauer: Zahnfarbe als Eckfarbe auf weißem Bild
mz = bpy.data.materials.new('Goblin_Zahn'); mz.use_nodes = True
tz = mz.node_tree.nodes.new('ShaderNodeTexImage')
tz.image = bpy.data.images.load(speichere(np.ones((8, 8, 3), np.float32) * srgb(ZAHN)[None, None, :], 'zahn.png'), check_existing=True)
mz.node_tree.links.new(tz.outputs['Color'], mz.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
for o in HAUER:
    o.data.materials.append(mz); o.data.uv_layers.new()
# nur das Farbbild ins Spiel (der Toon-Shader liest keine Normalen, Rauheit, ORM)
def entferne_zusatzbilder():
    for m in bpy.data.materials:
        if not m.node_tree: continue
        for n_ in list(m.node_tree.nodes):
            if n_.type == 'TEX_IMAGE' and n_.image and any(k in n_.image.name for k in ('Normal', 'Rough', 'ORM')):
                m.node_tree.nodes.remove(n_)


entferne_zusatzbilder()
for o in [o for o in bpy.data.objects if o.type == 'MESH']:
    ca = o.data.color_attributes.get('Col') or o.data.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for d in ca.data: d.color = (1.0, 1.0, 1.0, 0.0 if o is AUGEN else 1.0)     # Augen glimmen (Eckfarbe mit Alpha 0, wie beim Schamanen)

# ---------------------------------------------------------------- (5) Anteile und Haltung: als Pose stellen, dann zur Ruhelage machen
bpy.context.view_layer.objects.active = ARM
PB = ARM.pose.bones
for s in 'lr':
    ARM.data.bones['foot_' + s].inherit_scale = 'NONE'
    PB['thigh_' + s].scale = (BEIN_D, BEIN_L, BEIN_D)
    PB['clavicle_' + s].scale = (1 / RUMPF,) * 3
    PB['upperarm_' + s].scale = (1.0, ARM_F, 1.0)
    PB['hand_' + s].scale = (HAND_F / ARM_F ** 0.5,) * 3
PB['spine_01'].scale = (RUMPF * DICK, RUMPF, RUMPF * DICK)
PB['Head'].scale = (KOPF_F / RUMPF,) * 3
bpy.context.view_layer.update()


def drehe(b, achse, grad):     # Knochen b um eine Weltachse an seinem Kopf
    pb = PB[b]; h = pb.matrix.translation.copy()
    pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(math.radians(grad), 4, achse) @ Matrix.Translation(-h) @ pb.matrix
    bpy.context.view_layer.update()


for b, g in zip(('spine_01', 'spine_02', 'spine_03', 'neck_01', 'Head'), BEUGE):
    drehe(b, 'X', g)
dg = bpy.context.evaluated_depsgraph_get()
for o in [o for o in bpy.data.objects if o.type == 'MESH']:
    e = o.evaluated_get(dg)
    co = np.empty(len(e.data.vertices) * 3); e.data.vertices.foreach_get('co', co)
    assert len(e.data.vertices) == len(o.data.vertices), o.name
    o.data.vertices.foreach_set('co', co); o.data.update()
bpy.ops.object.mode_set(mode='POSE')
bpy.ops.pose.armature_apply(selected=False)
bpy.ops.object.mode_set(mode='OBJECT')
for s in 'lr': ARM.data.bones['foot_' + s].inherit_scale = 'FULL'



def grenzen():
    zs = [welt(o)[:, 2] for o in bpy.data.objects if o.type == 'MESH' and not o.name.startswith('Waffe')]
    return min(float(z_.min()) for z_ in zs), max(float(z_.max()) for z_ in zs)


z0, z1 = grenzen()
s_ = KITS['h'] / (z1 - z0)
ARM.scale = (s_, s_, s_); ARM.location.z = -z0 * s_
bpy.context.view_layer.update()
bpy.ops.object.select_all(action='DESELECT')
for o in bpy.data.objects: o.select_set(True)
bpy.context.view_layer.objects.active = ARM
bpy.ops.object.transform_apply(location=True, rotation=False, scale=True)
print('MASS %.2f m, Kopf %.2f m, Faktor %.3f' % (grenzen()[1], (P['oben'] - P['kinn_z']) * KOPF_F * s_, s_))

# Wurzel aufrecht (Kopf nach oben): so ist ihre Ruhelage im Spiel ohne Drehung, und tod_1141 liest an ihr ab, wie weit der
# Sterbende am Ende gekippt ist (wie bei goblin.py)
bpy.context.view_layer.objects.active = ARM
bpy.ops.object.mode_set(mode='EDIT')
_eb = ARM.data.edit_bones['root']; _l = max(_eb.length, 0.05); _eb.tail = _eb.head + Vector((0.0, 0.0, _l)); _eb.roll = 0.0
bpy.ops.object.mode_set(mode='OBJECT')

# ---------------------------------------------------------------- (6) Bewegungen aus der gekauften Bibliothek auf unser Gerüst
ual = importiere(finde('UAL1.glb', 'Library.Pro'))
UA = next(o for o in ual if o.type == 'ARMATURE')
for o in importiere(finde('UAL2.glb')): bpy.data.objects.remove(o)
reihen = [b.name for b in ARM.data.bones]
eltern = {b.name: (b.parent.name if b.parent else None) for b in ARM.data.bones}
r_uns = {b.name: b.matrix_local.to_quaternion() for b in ARM.data.bones}
r_ual = {b.name: b.matrix_local.to_quaternion() for b in UA.data.bones}
becken_ual = UA.data.bones['pelvis'].head_local.copy()
# Beckenweg im Maß der Beine (die Füße bleiben am Boden): Höhe des Hüftgelenks über der Sohle gegen die Bibliothek
mass = ARM.data.bones['thigh_l'].head_local.z / UA.data.bones['thigh_l'].head_local.z
ARM.animation_data_create()
for pb in ARM.pose.bones: pb.rotation_mode = 'QUATERNION'
sc = bpy.context.scene
FPS = sc.render.fps / sc.render.fps_base


def binde(o, a):
    o.animation_data.action = a
    if len(getattr(a, 'slots', [])):
        o.animation_data.action_slot = a.slots[0]


FAUST_R = {}     # Finger der rechten Hand in der Schwerthaltung (Griff): in jeder Bewegung so, die Waffe bleibt in der Faust


STAB_D = {}     # Schamane: linker Arm in der Haltung, die den Stab aufrecht trägt (s. u.)
LOOP_CLIPS = ('Stehen', 'Gehen', 'Rennen', 'Zurück')


def _fcurves_linear(act):
    for la in act.layers:
        for st in la.strips:
            for cb in st.channelbags:
                for fc in cb.fcurves:
                    for kp in fc.keyframe_points:
                        kp.interpolation = 'LINEAR'


def uebertrage(q_name, z_name, bis=None, takt=1.0):     # q_name „A+B+C“: mehrere gekaufte Bewegungen hintereinander
    z = bpy.data.actions.new(z_name); z.use_fake_user = True
    is_loop = (z_name in LOOP_CLIPS) and ('+' not in q_name) and (not bis)
    bilder = []
    for nr_, q_ in enumerate(q_name.split('+')):     # ab der zweiten ohne ihr erstes Bild (gleich dem letzten der vorigen)
        b0, b1 = [int(round(v)) for v in bpy.data.actions[q_].frame_range]
        bilder += [(q_, f) for f in range(b0 + (1 if nr_ else 0), b1 + 1)]
    if bis: bilder = bilder[:bis + 1]
    n_out = int(round((len(bilder) - 1) * takt))
    prev_q = {}
    if is_loop:
        # Exakte Quellspanne [b0_ex, b1_ex] auf ganze Zielbilder 0..n_out legen: sonst schneidet int(round(22.4))=22 die
        # letzten 0,4 Bilder von Jog_Bwd_Loop/Jog_Fwd_Loop ab (20,9-40,2° Zurueck-Naht, 6,0-13,9° Rennen-Naht).
        act_q = bpy.data.actions[q_name]
        b0_ex, b1_ex = float(act_q.frame_range[0]), float(act_q.frame_range[1])
        binde(UA, act_q)
        D_first = None
        loc_first = None
        for k_ in range(n_out + 1):
            ARM.animation_data.action = z
            if k_ == n_out and D_first is not None:
                D = D_first
                loc_p = loc_first
            else:
                f_ex = b0_ex + (b1_ex - b0_ex) * (k_ / max(n_out, 1))
                fi = math.floor(f_ex)
                sc.frame_set(fi, subframe=f_ex - fi)
                D = {}
                for b in reihen:
                    pu = UA.pose.bones.get(b)
                    D[b] = (pu.matrix.to_quaternion() @ r_ual[b].inverted()) if pu else Quaternion()
                if STAB_D and not (z_name.startswith(('Tod', 'Zauber')) or z_name == 'Hieb'): D.update(STAB_D)
                loc_p = r_uns['pelvis'].inverted() @ ((UA.pose.bones['pelvis'].matrix.translation - becken_ual) * mass)
                if k_ == 0:
                    D_first = {bk: bv.copy() for bk, bv in D.items()}
                    loc_first = loc_p.copy()
            for b in reihen:
                pb = ARM.pose.bones[b]
                dp = D[eltern[b]] if eltern[b] else Quaternion()
                qn = (FAUST_R.get(b) or (r_uns[b].inverted() @ (dp.inverted() @ D[b]) @ r_uns[b])).copy()
                if b in prev_q and qn.dot(prev_q[b]) < 0.0:
                    qn.negate()
                prev_q[b] = qn.copy()
                pb.rotation_quaternion = qn
                pb.keyframe_insert('rotation_quaternion', frame=k_)
                if b == 'pelvis':
                    pb.location = loc_p
                    pb.keyframe_insert('location', frame=k_)
        _fcurves_linear(z)
        return z, n_out
    a0 = 0; jetzt = None
    for i_, (q_, f_) in enumerate(bilder):
        if q_ != jetzt: binde(UA, bpy.data.actions[q_]); jetzt = q_
        ARM.animation_data.action = z
        f = i_
        sc.frame_set(f_)
        D = {}
        for b in reihen:
            pu = UA.pose.bones.get(b)
            D[b] = (pu.matrix.to_quaternion() @ r_ual[b].inverted()) if pu else Quaternion()
        if STAB_D and not (z_name.startswith(('Tod', 'Zauber')) or z_name == 'Hieb'): D.update(STAB_D)     # der Stabarm steht in jeder Bewegung gleich im Raum
        for b in reihen:
            pb = ARM.pose.bones[b]
            dp = D[eltern[b]] if eltern[b] else Quaternion()
            qn = (FAUST_R.get(b) or (r_uns[b].inverted() @ (dp.inverted() @ D[b]) @ r_uns[b])).copy()
            # Quaternion-Halbkugel stetig halten: ohne Vorzeichen-Abgleich interpoliert Blender bei krummem takt (z. B. 1.2 beim
            # Schamanen) durch (0,0,0,0), was 180°-Einzelbildsprünge (144° bei 24->30 fps) erzeugt!
            if b in prev_q and qn.dot(prev_q[b]) < 0.0:
                qn.negate()
            prev_q[b] = qn.copy()
            pb.rotation_quaternion = qn
            pb.keyframe_insert('rotation_quaternion', frame=(f - a0) * takt)
            if b == 'pelvis':
                d_ = UA.pose.bones['pelvis'].matrix.translation - becken_ual
                pb.location = r_uns[b].inverted() @ (d_ * mass)
                pb.keyframe_insert('location', frame=(f - a0) * takt)
    _fcurves_linear(z)
    return z, n_out


# Chef 10.12., 20:16 zu Marthas Sichtung: „Tot geschleudert passt ja nicht so wirklich, weil so viel Kraft haben wir nicht“ (Hit_Knockback
# nicht als Tod), Schildstoß „unspektakulär“: vier Tode wie beim Kobold (vornüber, rücklings, zur Seite gedreht: tod_dreh, tod_1141), Hieb2 mit Schild ein schneller Stich
# Chef 14:46: mehrere Varianten für Angriff, Verteidigung, Sterben. Namen wie figur.gd sie kennt (Hieb, Treffer, Tod, Tod2,
# Ausweichen …); weitere Varianten (Hieb2, Hieb3, Abwehr, Treffer2) liegen bereit, figur.gd spielt sie erst nach Abstimmung
# Chef 10.12., 17:06: „Uniformität … Gleichtakt wollen wir definitiv nicht“: je Kit eigene Quellen (KITS bew) und eigener Takt
ZU = tuple((q_, z_) for z_, q_ in KITS['bew'].items())
KURZ = {'Jog_Right_Loop': 9, 'Jog_Left_Loop': 9}     # Schritt zur Seite: die ersten Bilder (wie Grak)
TAKT = KITS['takt']
griff_a, _ = uebertrage('Sword_Idle', 'Griff')
sc.frame_set(0)
for pb in ARM.pose.bones:     # Schamane: die Rechte bleibt offen (zaubern); Späher: geschlossen, sie zieht die Sehne
    if (KITS['r'] or KITS['l'] == 'shortbow') and pb.name.endswith('_r') and pb.name.split('_')[0] in ('thumb', 'index', 'middle', 'ring', 'pinky'):
        FAUST_R[pb.name] = pb.rotation_quaternion.copy()
if KITS['l']:     # linke Faust aus der gekauften Schildhaltung (Dolch, Schild, Bogen bleiben in der Hand)
    gl_a, _ = uebertrage('Idle_Shield_Loop', 'GriffL')
    sc.frame_set(0)
    for pb in ARM.pose.bones:
        if pb.name.endswith('_l') and pb.name.split('_')[0] in ('thumb', 'index', 'middle', 'ring', 'pinky'):
            FAUST_R[pb.name] = pb.rotation_quaternion.copy()
    bpy.data.actions.remove(gl_a)
# Chef 10.12., 20:46 zum Schamanenfilm: „weil die den Zauberstab … nicht richtig halten … das passt einfach nicht“. Der Stab hing starr
# an der Hand eines Arms, der jede Bewegung mitmachte (hängend, schwingend). Jetzt trägt der linke Arm den Stab in allen Bewegungen
# außer dem Sterben in einer festen Haltung aus der Bibliothek (Vorgabe Schildhaltung: Unterarm gehoben, Faust aufrecht), im Raum
# gleich, was auch der Rumpf tut: der Stab steht aufrecht in der geschlossenen Faust
if KITS['l'] == 'staff-schamane':
    binde(UA, bpy.data.actions[KITS.get('stabarm', 'Idle_Shield_Loop')]); sc.frame_set(int(KITS.get('stabarm_bild', 0)))
    for b in ('upperarm_l', 'lowerarm_l', 'hand_l'):
        STAB_D[b] = (Quaternion((0, 0, 1), math.radians(KITS.get('stabarm_aus', 35))) @ UA.pose.bones[b].matrix.to_quaternion()
                     @ r_ual[b].inverted())     # der Arm etwas nach außen: der Stab steht neben dem Körper, nicht vor dem Gesicht
    griff_a, _ = uebertrage('Sword_Idle', 'Griff')
BEWEGT = {z_: uebertrage(q_, z_, KURZ.get(q_), TAKT) for q_, z_ in ZU}
WEG = {}
alt_ = set(bpy.data.actions)
rm_ = importiere(finde('UAL1_RM.glb', 'Library.Pro'))
RA = next(o for o in rm_ if o.type == 'ARMATURE')
neu_ = {a_.name.split('.')[0]: a_ for a_ in bpy.data.actions if a_ not in alt_}
for q_, z_ in ZU:
    if z_ not in ('Gehen', 'Rennen', 'Zurück', 'Ausweichen', 'Ausweichen links') or q_ not in neu_: continue
    binde(RA, neu_[q_])
    a0, a1 = [int(round(v)) for v in neu_[q_].frame_range]
    if KURZ.get(q_): a1 = min(a1, a0 + KURZ[q_])
    roh = []
    sc.frame_set(a0); w0 = (RA.matrix_world @ RA.pose.bones['root'].matrix).translation.copy()
    WEG[z_] = []
    for f in range(a0, a1 + 1):
        sc.frame_set(f); w_ = (RA.matrix_world @ RA.pose.bones['root'].matrix).translation - w0
        roh.append([w_.x * mass, -w_.y * mass])
    roh = np.array(roh); n_ = BEWEGT[z_][1]     # auf die Bilder im eigenen Takt umrechnen
    t_ = np.linspace(0, len(roh) - 1, n_ + 1)
    WEG[z_] = [[round(float(np.interp(t, range(len(roh)), roh[:, 0])), 4), round(float(np.interp(t, range(len(roh)), roh[:, 1])), 4)] for t in t_]
    print('WEG %s aus %s: %d Bilder, Ende %.2f m seitlich, %.2f m vor' % (z_, q_, len(WEG[z_]), WEG[z_][-1][0], WEG[z_][-1][1]))
# Gänge ohne Wurzelweg in der Bibliothek (UAL2, z. B. Zombie_Walk): Weg aus dem Schritt gemessen, je Umlauf zweimal die Spanne,
# die ein Fuß am Ort vor und zurück läuft, gleichmäßig über die Bilder
for z_ in ('Gehen', 'Rennen', 'Zurück'):
    if z_ in WEG or z_ not in BEWEGT: continue
    ARM.animation_data.action = BEWEGT[z_][0]; n_ = BEWEGT[z_][1]; ys = []
    for f in range(n_ + 1):
        sc.frame_set(f); bpy.context.view_layer.update(); ys.append((ARM.matrix_world @ ARM.pose.bones['foot_l'].matrix).translation.y)
    weit = 2.0 * (max(ys) - min(ys)) * (-1.0 if z_ == 'Zurück' else 1.0)
    WEG[z_] = [[0.0, round(weit * f / n_, 4)] for f in range(n_ + 1)]
    print('WEG %s gemessen am Fuß: %d Bilder, %.2f m vor' % (z_, n_ + 1, weit))
# Gehtempo im Spiel (alte Goblins: 1,85 m/s mit tempo bis 2,2, aus goblin-info.json gerechnet): die Bewegung läuft im Spiel um
# „tempo“ schneller (figur.gd _mps), höchstens 2,2 wie bisher, damit schleppende Gänge nicht hasten
SPIEL = 1.5 * 0.88
v_ = math.hypot(*WEG['Gehen'][-1]) / (BEWEGT['Gehen'][1] / FPS) * SPIEL
# Untergrenze 1,3 m/s: unter 1,2 m/s gilt eine Figur im Kampfort als langsam (kampfort.gd LANGSAM_MPS) und bekäme die Nahaufstellung
# der Wiedergänger (anmarsch_506_1 rot bei den geduckten Gängen: 0,95 bis 1,03 m/s); Goblins sind in den Regeln nicht langsam
GANG_MIN = 1.3
TEMPO = {'Gehen': round(max(GANG_MIN / v_, min(2.2, max(1.0, KITS.get('gang', 1.85) / v_))), 2)}
print('TEMPO Gehen %.2f (ohne %.2f m/s im Spiel, Ziel %.2f)' % (TEMPO['Gehen'], v_, KITS.get('gang', 1.85)))
for o in rm_ + ual: bpy.data.objects.remove(o)
for a_ in list(bpy.data.actions):
    if a_.name not in BEWEGT and a_ is not griff_a: bpy.data.actions.remove(a_)
# Boden (Chef 10.12., 17:06: „Der Kobold tot nach vorne … da versinken die Kobolde etwas in der Erde“): der Beckenweg der Bibliothek
# ist auf die kurzen Beine verkleinert, Rumpf und Kopf sind aber dicker als dort; im Liegen lag der Körper darum unter dem Boden.
# Je Bild der tiefste Punkt aller Netze; liegt er unter dem Boden, hebt das Becken den Körper um so viel (über die Bilder geglättet)
NETZE = [o for o in bpy.data.objects if o.type == 'MESH']


def tiefster():
    dg_ = bpy.context.evaluated_depsgraph_get(); zmin = 9.0
    for o in NETZE:
        e_ = o.evaluated_get(dg_); co = np.empty(len(e_.data.vertices) * 3); e_.data.vertices.foreach_get('co', co)
        M = np.array(e_.matrix_world)
        zmin = min(zmin, float((co.reshape(-1, 3) @ M[2, :3] + M[2, 3]).min()))
    return zmin


pbk = ARM.pose.bones['pelvis']
for z_, (a_, n_) in BEWEGT.items():
    ARM.animation_data.action = a_
    tief = []
    for f in range(n_ + 1):
        sc.frame_set(f); bpy.context.view_layer.update(); tief.append(tiefster())
    heb = np.maximum(0.0, -np.array(tief))
    if heb.max() < 0.004: continue
    # glätten: nie weniger heben als nötig (laufendes Maximum über ±2 Bilder, dann Mittel über ±2)
    if z_ in LOOP_CLIPS and len(heb) > 1:
        # Loop-Clip: zirkular glaetten und Endbild == Startbild erzwingen, damit keine Becken-Z-Naht entsteht
        per = heb[:-1]
        m_len = len(per)
        mx = np.array([max(per[(i + d) % m_len] for d in range(-2, 3)) for i in range(m_len)])
        gl_p = np.array([sum(mx[(i + d) % m_len] for d in range(-2, 3)) / 5.0 for i in range(m_len)])
        gl_p = np.maximum(gl_p, per)
        gl = np.append(gl_p, gl_p[0])
    else:
        mx = np.array([heb[max(0, i - 2):i + 3].max() for i in range(len(heb))])
        gl = np.array([mx[max(0, i - 2):i + 3].mean() for i in range(len(mx))])
        gl = np.maximum(gl, heb)
    for f in range(n_ + 1):
        sc.frame_set(f)
        pbk.location = pbk.location + r_uns['pelvis'].inverted() @ Vector((0.0, 0.0, float(gl[f])))
        pbk.keyframe_insert('location', frame=f)
    sc.frame_set(n_); bpy.context.view_layer.update()
    print('BODEN %s: tiefster Punkt %.3f m, gehoben bis %.3f m, danach am Ende %.3f m' % (z_, min(tief), gl.max(), tiefster()))
# Sterben in Fallrichtung: figur.gd (_tod_zur_richtung) wählt die Sterbebewegung, deren Wurzel am Ende in die Richtung des Stoßes
# gekippt ist (Goblins: „die Wurzel kippt“). Die gekauften Tode kippen das Becken, die Wurzel bleibt stehen; darum kippt hier die
# Wurzel mit zum Kopf hin und das Becken gleicht es aus: das Bild bleibt dasselbe, das Spiel kennt die Richtung.
pbr = ARM.pose.bones['root']; pbr.rotation_mode = 'QUATERNION'
AWi = ARM.matrix_world.inverted()
for z_, (a_, n_) in BEWEGT.items():
    if not z_.startswith('Tod'): continue
    ARM.animation_data.action = a_
    sc.frame_set(n_); bpy.context.view_layer.update()
    dreh_ = math.radians(KITS.get('tod_dreh', {}).get(z_, 0.0))     # seitlich fallen: der Sterbende dreht sich im Fallen weg
    kopf_ = Matrix.Rotation(dreh_, 4, 'Z') @ (ARM.matrix_world @ ARM.pose.bones['Head'].matrix).translation
    hin = Vector((kopf_.x, kopf_.y, 0.0))
    if hin.length < 0.1: continue
    hin.normalize(); achse_ = Vector((0, 0, 1)).cross(hin)
    R0 = ARM.matrix_world @ ARM.data.bones['root'].matrix_local
    prev_qr = None
    prev_qp = None
    for f in range(n_ + 1):
        sc.frame_set(f); bpy.context.view_layer.update()
        g_ = f / max(n_, 1); g_ = g_ * g_ * (3 - 2 * g_)
        Mb = Matrix.Rotation(dreh_ * g_, 4, 'Z') @ (ARM.matrix_world @ pbk.matrix)
        pbr.matrix = AWi @ (Matrix.Translation(R0.translation) @ Matrix.Rotation(math.radians(80.0) * g_, 4, achse_)
                            @ Matrix.Translation(-R0.translation) @ R0)     # um den eigenen Kopf der Wurzel: sie bleibt am Ort
        bpy.context.view_layer.update()
        pbk.matrix = AWi @ Mb; bpy.context.view_layer.update()
        if prev_qr is not None and pbr.rotation_quaternion.dot(prev_qr) < 0.0:
            pbr.rotation_quaternion.negate()
        prev_qr = pbr.rotation_quaternion.copy()
        if prev_qp is not None and pbk.rotation_quaternion.dot(prev_qp) < 0.0:
            pbk.rotation_quaternion.negate()
        prev_qp = pbk.rotation_quaternion.copy()
        pbr.keyframe_insert('rotation_quaternion', frame=f)
        pbk.keyframe_insert('rotation_quaternion', frame=f); pbk.keyframe_insert('location', frame=f)
    _fcurves_linear(a_)
    print('TOD RICHTUNG %s: Wurzel kippt nach (%.2f, %.2f)' % (z_, hin.x, hin.y))
pbr.rotation_quaternion = Quaternion(); pbr.location = (0.0, 0.0, 0.0)
for z_, (a_, n_) in BEWEGT.items():     # alle anderen Bewegungen stellen die Wurzel wieder auf
    if z_.startswith('Tod'): continue
    ARM.animation_data.action = a_
    for f in (0, n_): pbr.keyframe_insert('rotation_quaternion', frame=f)
ARM.animation_data.action = BEWEGT['Stehen'][0]
sc.frame_set(0); bpy.context.view_layer.update()

# ---------------------------------------------------------------- (7) Waffe in die Faust (Chef 14:44: „wie er die Waffen hält, das
# kann so gar nicht sein“): die gekauften Schwertbewegungen schließen die Faust um einen Griff. Griffmitte = Mitte zwischen den
# Grundgelenken und den mittleren Gliedern der vier Finger, Achse der Waffe = vom kleinen Finger zum Zeigefinger (Klinge am Daumen),
# gemessen in „Stehen“, Bild 0; die Waffe hängt am Handknochen und geht jede Bewegung mit
def faust(s):
    kn = lambda n: ARM.matrix_world @ PB['%s_%s' % (n, s)].head
    mitte = sum((kn(f + g) for f in ('index', 'middle', 'ring', 'pinky') for g in ('_01', '_03')), Vector()) / 8
    achse = ((kn('index_01') + kn('index_03')) - (kn('pinky_01') + kn('pinky_03'))).normalized()
    return mitte, achse


# Stab des Schamanen aus gekauften Teilen (Sokrates 10.12., 20:01 am Probebild: der Eigenbau-Schädel „hell, rundlich, spielzeughaft“):
# Schaft von Avramania („Weapons & Shields“, CC0) oder Omie („Staff Magic“, CC0), Schädel aus dem Fantasy Props MegaKit (Quaternius,
# CC0, wie im Goblinlager); je Kit eigene Länge und eigener Kopf, die Bilder dunkel und fleckig gezogen. Fuß am Ursprung, längs +Z
def stab_kauf(plan):
    if plan['schaft'] == 'omie':
        ordner = os.path.dirname(finde('sm_staff_magic.obj'))
        vor = set(bpy.data.objects); bpy.ops.wm.obj_import(filepath=os.path.join(ordner, 'sm_staff_magic.obj'))
        st = next(o for o in bpy.data.objects if o not in vor and o.type == 'MESH'); QUELLEN.append('sm_staff_magic.obj')
        m = bpy.data.materials.new('Stab_Omie'); m.use_nodes = True
        ti = m.node_tree.nodes.new('ShaderNodeTexImage')
        ti.image = bpy.data.images.load(os.path.join(ordner, 'sm_staff_magic_Mat_StaffMagic_BaseColor.tga'))
        m.node_tree.links.new(ti.outputs['Color'], m.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
        st.data.materials.clear(); st.data.materials.append(m)
    else:
        neu = importiere(finde('mdvl_weapons_staff_01.glb'))
        st = next(o for o in neu if o.type == 'MESH')
        for o in neu:
            if o is not st: bpy.data.objects.remove(o)
    teile = [st]
    bpy.context.view_layer.update()
    z = [(st.matrix_world @ v.co).z for v in st.data.vertices]; f = plan['lang'] / (max(z) - min(z))
    st.matrix_world = Matrix.Diagonal((f * plan.get('dick', 1.0), f * plan.get('dick', 1.0), f, 1.0)) @ Matrix.Translation((0, 0, -min(z))) @ st.matrix_world
    if plan.get('schaedel'):
        neu = importiere(finde(plan['schaedel'] + '.gltf', 'Exports/glTF'))
        sk = next(o for o in neu if o.type == 'MESH')
        for o in neu:
            if o is not sk: bpy.data.objects.remove(o)
        g = plan.get('schaedel_f', 0.8)     # Gesicht (−Y) nach +X zum Gegner, etwas gesenkt, auf der Spitze
        sk.matrix_world = (Matrix.Translation((0, 0, plan['lang'] - 0.03)) @ Matrix.Rotation(math.radians(90), 4, 'Z')
                           @ Matrix.Rotation(math.radians(plan.get('neig', 12)), 4, 'X') @ Matrix.Scale(g, 4))
        teile.append(sk)
    for o in teile:
        for i in range(len(o.data.materials)):
            ton_ = np.array((0.50, 0.44, 0.33), np.float32) if o is not st else np.float32(plan.get('dunkel', 0.5))     # Knochen alt und gelbbraun
            umfaerben(o, i, 'stab_' + o.name[:5], lambda a, ton_=ton_: schmutz(schmutz(a * ton_, 0.6, 31), 0.4, 5, ton=(0.3, 0.26, 0.2)), 512)
        for ca in list(o.data.color_attributes): o.data.color_attributes.remove(ca)
    bpy.ops.object.select_all(action='DESELECT')
    for o in teile: o.select_set(True)
    bpy.context.view_layer.objects.active = st
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if len(teile) > 1: bpy.ops.object.join()
    entferne_zusatzbilder()     # auch nachtraeglich importierte Stab-/Schaedel-Karten (z. B. T_Trim_Props_Normal/ORM) entfernen
    ca = st.data.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for d in ca.data: d.color = (1, 1, 1, 1)
    st.data.color_attributes.active_color = ca; st.data.color_attributes.render_color_index = st.data.color_attributes.find('Col')
    return st


def waffe(kennung, s, name, groesse=1.0, schild=False, auf=False):     # auf: Achse senkrecht (Bogen im Zielen, Stab im Stehen)
    if kennung == 'staff-schamane' and KITS.get('stab'):
        w = stab_kauf(KITS['stab'])
    else:
        ws = importiere(os.path.join(WAFFEN, kennung + '.glb')); QUELLEN.pop()
        w = next(o for o in ws if o.type == 'MESH')
        for o in ws:
            if o is not w: bpy.data.objects.remove(o)
    w.name = name
    mitte, achse = faust(s)
    print('FAUST %s: Achse von selbst %s' % (s, tuple(round(c, 2) for c in achse)))
    if auf: achse = Vector((0.0, 0.0, 1.0))
    hand = (ARM.matrix_world @ PB['hand_' + s].matrix)
    if schild:     # Brett vor dem Unterarm: Fläche (−Y der Waffe) vom Körper weg, oben bleibt oben
        ua = (ARM.matrix_world @ PB['lowerarm_' + s].matrix)
        aus = Vector((1 if s == 'l' else -1, -0.6, 0)).normalized()
        zz = Vector((0, 0, 1)); xx = aus.cross(zz).normalized(); zz = xx.cross(aus).normalized()
        M = Matrix.Translation(mitte + aus * 0.03) @ Matrix((xx, -aus, zz)).transposed().to_4x4()
    else:
        vor = Vector((0, -1, 0)); xx = (vor - achse * vor.dot(achse))
        xx = xx.normalized() if xx.length > 1e-3 else achse.orthogonal().normalized()
        M = Matrix.Translation(mitte) @ Matrix((xx, achse.cross(xx), achse)).transposed().to_4x4()
    M = M @ Matrix.Scale(groesse, 4)
    w.parent = ARM; w.parent_type = 'BONE'; w.parent_bone = 'hand_' + s
    bpy.context.view_layer.update()
    w.matrix_world = M
    if kennung == 'staff-schamane':     # der Stab steht mit dem Fuß am Boden, die Faust fasst, wo sie ist
        bpy.context.view_layer.update()
        w.matrix_world = Matrix.Translation((0, 0, 0.05 - min((w.matrix_world @ v.co).z for v in w.data.vertices))) @ w.matrix_world
    if kennung == 'staff-schamane' and KITS.get('stab'): return w     # gekaufter Stab: eigene Bilder
    # Eckfarbe der Waffe („Color“, waffen.py) als „Col“ auf weißem Bild, wie der Shader liest
    me = w.data
    alt = me.color_attributes.get('Color')
    if alt is not None: alt.name = 'Col'
    me.color_attributes.active_color = me.color_attributes['Col']; me.color_attributes.render_color_index = me.color_attributes.find('Col')
    mat = bpy.data.materials.new('Goblin_' + name); mat.use_nodes = True
    ti = mat.node_tree.nodes.new('ShaderNodeTexImage')
    ti.image = bpy.data.images.load(speichere(np.ones((8, 8, 3), np.float32), 'weiss.png'), check_existing=True)
    mat.node_tree.links.new(ti.outputs['Color'], mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
    me.materials.clear(); me.materials.append(mat)
    if not me.uv_layers: me.uv_layers.new()
    print('WAFFE %s Hand %s: Griff %.3f m vom Handgelenk, Achse %s' % (kennung, s, (mitte - hand.translation).length,
                                                                    tuple(round(c, 2) for c in achse)))
    return w


ARM.animation_data.action = griff_a
sc.frame_set(0); bpy.context.view_layer.update()
klein = KITS['h'] / 1.08 * 0.80     # Waffen der Goblins gegen die Menschenwaffen verkleinert (figur.gd Runde 3)
WR = waffe(KITS['r'], 'r', 'Waffe', klein) if KITS['r'] else None
# links: der Schild heißt nicht „Waffe…“ (figur.gd zählt sonst den Schild als Klinge), Bogen und Stab ebenso
# der Stab ist die Waffe des Schamanen (hieb_844 misst an ihm den Stoß); der Dolch der Nebenhand zählt nicht als Klinge
# Bogen heißt „Schild“ wie beim alten Späher: figur.gd cast_point nimmt ihn als Abflugpunkt des Pfeils (Chef 10.12., 22:13: der Pfeil
# flog rechts unten los), schuss.gd richtet ihn beim Zielen auf
L_NAME = {'round_shield-grob': 'Schild', 'shortbow': 'Schild', 'staff-schamane': 'Waffe', 'dagger-rost': 'Nebenhand'}
if KITS['l'] == 'shortbow':     # der Bogen steht im Zielen senkrecht, der Rücken zum Gegner; in der Ruhe hängt er mit der Hand
    ARM.animation_data.action = BEWEGT['Zielen'][0]; sc.frame_set(BEWEGT['Zielen'][1] // 2); bpy.context.view_layer.update()
elif KITS['l'] == 'staff-schamane':
    ARM.animation_data.action = BEWEGT['Stehen'][0]; sc.frame_set(0); bpy.context.view_layer.update()
if KITS['l']: WL = waffe(KITS['l'], 'l', L_NAME.get(KITS['l'], 'Waffe_L'), 1.0 if KITS['l'] == 'staff-schamane' else klein,
                         schild='shield' in KITS['l'], auf=KITS['l'] in ('shortbow', 'staff-schamane'))

# Zaubern mit dem Stab: die Zaubergesten der Bibliothek strecken den linken Arm, der den Stab trägt. Je weiter die Faust vor der
# Schulter ist, desto weiter neigt das Handgelenk die Stabspitze zum Gegner (figur.gd: der Zauber verlässt die Stabspitze)
if KITS['l'] == 'staff-schamane':
    for z_, (a_, n_) in BEWEGT.items():
        if not (z_.startswith('Zauber') or z_ == 'Hieb'): continue     # im Hieb stößt der Arm den Stab vor (Schildstoß der Bibliothek)
        ARM.animation_data.action = a_; weit = 0.0; prev_qh = None
        for f in range(n_ + 1):
            sc.frame_set(f); bpy.context.view_layer.update()
            pb = PB['hand_l']; M0 = ARM.matrix_world @ pb.matrix; hw = M0.translation.copy()
            sch = (ARM.matrix_world @ PB['upperarm_l'].matrix).translation
            arm_ = (ARM.matrix_world @ PB['lowerarm_l'].matrix).translation
            lang_ = (arm_ - sch).length + (hw - arm_).length
            e_ = min(1.0, max(0.0, ((sch.y - hw.y) / lang_ - 0.25) / 0.5)); weit = max(weit, e_)
            ziel = Vector((0, 0, 1)).lerp(Vector((0, -0.75, 0.66)) if z_ != 'Hieb' else Vector((0, -0.45, 0.9)), e_).normalized()
            ax = (WL.matrix_world.to_3x3() @ Vector((0, 0, 1))).normalized()
            q = ax.rotation_difference(ziel)
            pb.matrix = ARM.matrix_world.inverted() @ (Matrix.Translation(hw) @ q.to_matrix().to_4x4() @ Matrix.Translation(-hw) @ M0)
            if prev_qh is not None and pb.rotation_quaternion.dot(prev_qh) < 0.0:
                pb.rotation_quaternion.negate()
            prev_qh = pb.rotation_quaternion.copy()
            bpy.context.view_layer.update(); pb.keyframe_insert('rotation_quaternion', frame=f)
        _fcurves_linear(a_)
        print('STAB %s: Spitze bis %.0f %% zum Gegner geneigt' % (z_, weit * 100))
    ARM.animation_data.action = BEWEGT['Stehen'][0]; sc.frame_set(0); bpy.context.view_layer.update()

# Sehne des Bogens (Chef 10.12., 20:46: „dass die … den Bogen spannen, aber faktisch die Sehne halt vom Bogen nicht gespannt wird“):
# die gerade Sehne des Bogens (waffen.py: ein Vierkant zwischen den Spitzen) fällt weg; eine neue aus zwei Stücken hängt mit den
# Enden an der Bogenhand und mit der Mitte an einem eigenen Knochen „sehne“. Der folgt im Spannen, Zielen und bis zum Lösen den
# Fingern der Zughand und schnellt dann zurück. Nur mit SEHNE=1: tod_ragdoll_1215 zählt die Sehne als Haut, und der Bogen des
# Liegenden steckt im Boden (6 Fehler am 10.12.); der Chef nahm die gerade Sehne um 20:49 hin („dann ist es so“)
if KITS['l'] == 'shortbow' and os.environ.get('SEHNE') == '1':
    Wm = WL.matrix_world.copy(); gk = Wm.to_scale().x
    co = [v.co.copy() for v in WL.data.vertices]
    xs = min(c.x for c in co if abs(abs(c.z) - max(abs(k.z) for k in co)) < 1e-4)     # die Sehne reicht am weitesten nach oben und unten
    alt_s = [i for i, c in enumerate(co) if abs(c.x - xs) < 0.0047 and abs(c.y) < 0.0047]
    oben = max(co[i].z for i in alt_s); unten = min(co[i].z for i in alt_s); xm = sum(co[i].x for i in alt_s) / len(alt_s)
    bm = bmesh.new(); bm.from_mesh(WL.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in alt_s], context='VERTS'); bm.to_mesh(WL.data); bm.free()
    ARM.animation_data.action = BEWEGT['Stehen'][0]; sc.frame_set(0); bpy.context.view_layer.update()
    A2R = ARM.data.bones['hand_l'].matrix_local @ PB['hand_l'].matrix.inverted() @ ARM.matrix_world.inverted()     # Welt -> Ruhelage
    Wm = WL.matrix_world.copy()
    pts = [A2R @ (Wm @ Vector((xm, 0, z_))) for z_ in (unten, 0.0, oben)]
    bpy.context.view_layer.objects.active = ARM; bpy.ops.object.mode_set(mode='EDIT')
    eb = ARM.data.edit_bones.new('sehne'); eb.head = pts[1]; eb.tail = pts[1] + Vector((0, 0, 0.04)); eb.parent = ARM.data.edit_bones['hand_l']
    bpy.ops.object.mode_set(mode='OBJECT')
    PB = ARM.pose.bones; PB['sehne'].rotation_mode = 'QUATERNION'
    d_ = 0.004 * gk / 0.8; verts = []; faces = []
    for p_ in pts:
        verts += [p_ + Vector((dx, dy, 0)) for dx, dy in ((-d_, -d_), (d_, -d_), (d_, d_), (-d_, d_))]
    for k_ in (0, 4):
        faces += [(k_ + j, k_ + (j + 1) % 4, k_ + 4 + (j + 1) % 4, k_ + 4 + j) for j in range(4)]
    me = bpy.data.meshes.new('Sehne'); me.from_pydata(verts, [], faces); me.update()
    SE = bpy.data.objects.new('Sehne', me); bpy.context.scene.collection.objects.link(SE)
    for gn, idx in (('hand_l', [0, 1, 2, 3, 8, 9, 10, 11]), ('sehne', [4, 5, 6, 7])):
        SE.vertex_groups.new(name=gn).add(idx, 1.0, 'REPLACE')
    SE.parent = ARM; SE.modifiers.new('Armature', 'ARMATURE').object = ARM
    me.uv_layers.new(); ca = me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for d in ca.data: d.color = (0.16, 0.14, 0.10, 1.0)     # Darm, dunkel
    me.materials.append(WL.data.materials[0])
    for z_, (a_, n_) in BEWEGT.items():
        q_ = KITS['bew'][z_]
        if not q_.startswith('Bow_'): continue
        ARM.animation_data.action = a_; fest = q_.startswith('Bow_Aim'); los = None
        for f in range(n_ + 1):
            sc.frame_set(f); bpy.context.view_layer.update()
            pb = PB['sehne']; pb.location = (0, 0, 0); bpy.context.view_layer.update()
            ruhe = (ARM.matrix_world @ pb.matrix).translation.copy()
            zug = sum(((ARM.matrix_world @ PB[n].matrix).translation for n in ('index_02_r', 'middle_02_r')), Vector()) / 2
            ab = (zug - ruhe).length
            if q_ == 'Bow_Notch' and not fest and ab < 0.10: fest = True     # die Hand greift die Sehne
            if q_.startswith('Bow_Shoot') or q_.startswith('Bow_Rapid'):     # gezogen, bis die Hand sich von der Wange löst
                if f == 0: fest = True; ab0 = ab
                elif fest and (ab < ab0 * 0.8 or ab > ab0 * 1.25 or f > n_ * 0.4): fest = False; los = f
            ziel = zug if fest and ab < 0.75 * (oben - unten) * gk else ruhe
            if los is not None and f - los < 2: ziel = ruhe.lerp(zug, 0.3 * (1 - (f - los) / 2))
            M = ARM.matrix_world @ pb.matrix; M.translation = ziel
            pb.matrix = ARM.matrix_world.inverted() @ M; bpy.context.view_layer.update()
            pb.keyframe_insert('location', frame=f)
        print('SEHNE %s (%s): gelöst bei Bild %s von %d' % (z_, q_, los, n_))
    for z_, (a_, n_) in BEWEGT.items():     # in allen anderen Bewegungen ruht die Sehne
        if KITS['bew'][z_].startswith('Bow_'): continue
        ARM.animation_data.action = a_; PB['sehne'].location = (0, 0, 0)
        for f in (0, n_): PB['sehne'].keyframe_insert('location', frame=f)
    ARM.animation_data.action = BEWEGT['Stehen'][0]; sc.frame_set(0); bpy.context.view_layer.update()

# ---------------------------------------------------------------- (7b) Waffe über dem Boden und nicht durch den eigenen Körper
# (Test hieb_844: die Waffe bleibt im ganzen Hieb über dem Boden und geht nicht durch den Körper). Die gekauften Hiebe sind für ein
# Schwert am aufrechten Mann gemacht; der Speer ist länger, der Kobold kürzer und dicker. Gemessen wie figur.gd (_hieb_bahn, koerper):
# die Waffe als Strecke längs ihrer längsten Achse, der Körper als Kapseln von Gelenk zu Gelenk (Dicke nach dem Namen), ohne Arme
# und Hände. Wo die Waffe anstößt, dreht das Handgelenk sie so wenig wie nötig weg (über die Bilder geglättet).
TIER_DICKE = (('tongue', .015), ('jaw', .04), ('ear', .02), ('tail', .04), ('pfote', .04), ('knee', .04), ('ankle', .035), ('leg', .05),
              ('spine', .16), ('root', .16), ('neck', .11), ('kopf', .1), ('hals', .11), ('head', .08),
              ('thumb', .012), ('index', .012), ('middle', .012), ('ring', .012), ('pinky', .012), ('finger', .012), ('ball', .035), ('leaf', .012))
ZIEL_DICKE = (('spine', .15), ('chest', .14), ('belly', .14), ('waist', .13), ('pelvis', .15), ('body', .15), ('torso', .15),
              ('abdomen', .15), ('thorax', .12), ('neck', .08), ('head', .1), ('thigh', .08), ('upperarm', .06), ('upl', .05), ('upr', .05))
FINGER = ('thumb', 'index', 'middle', 'ring', 'pinky')


def spielname(n):     # Finger heißen im Spiel „hand_…“: figur.gd nimmt Arme und Hände nach dem Namen aus dem Körper aus
    return 'hand_' + n if n.split('_')[0] in FINGER else n


def kapseln_spiel():     # exakt wie figur.gd kapseln()/koerper() ohne Arme und Finger (_arm_oder_finger)
    out = []
    for b_ in ARM.data.bones:
        if b_.parent is None: continue
        nl = spielname(b_.name).lower()
        if 'arm' in nl or 'hand' in nl or any(f in nl for f in FINGER): continue
        r = next((d for k, d in TIER_DICKE if k in nl), .05)
        if r <= .051: r = next((d for k, d in ZIEL_DICKE if k in nl), r)
        if r < .03: continue
        out.append((b_.name, b_.parent.name, r))
    return out


def waffen_kapseln(obj):     # exakt wie figur.gd _mesh_strecken (samt Radien von Schaft und breitem Kopf/Ornament)
    pts = np.array([list(v.co) for v in obj.data.vertices], float)
    if len(pts) == 0:
        return []
    mn = pts.min(0); mx = pts.max(0); sp = mx - mn
    kurz, breit, ax = [int(i) for i in np.argsort(sp)]
    y_min, y_max = float(mn[ax]), float(mx[ax]); span = max(y_max - y_min, 0.001)
    nb = 10; bins = [[np.inf, -np.inf, np.inf, -np.inf, 0] for _ in range(nb)]
    for v in pts:
        bi = min(max(int((v[ax] - y_min) / span * nb), 0), nb - 1)
        b = bins[bi]
        b[0] = min(b[0], float(v[breit])); b[1] = max(b[1], float(v[breit]))
        b[2] = min(b[2], float(v[kurz])); b[3] = max(b[3], float(v[kurz])); b[4] += 1
    def mk(bx0, by0, bz0, bx1, by1, bz1, r):
        a = np.zeros(3); b = np.zeros(3)
        a[breit], a[ax], a[kurz] = bx0, by0, bz0
        b[breit], b[ax], b[kurz] = bx1, by1, bz1
        return (Vector(a), Vector(b), float(r))
    out = []
    max_w = float(sp[breit]); blatt_ab = 0.06
    if max_w <= 0.12:
        prev = None
        for s_i in range(4):
            yf = y_min + span * s_i / 3.0
            b = bins[min(max(int((yf - y_min) / span * nb), 0), nb - 1)]
            if b[4] == 0: continue
            cur = [0.5 * (b[0] + b[1]), yf, 0.5 * (b[2] + b[3])]
            r = min(max(0.5 * (b[1] - b[0]), 0.008), 0.035)
            if prev is not None: out.append(mk(prev[0], prev[1], prev[2], cur[0], cur[1], cur[2], r))
            prev = cur
    else:
        zm = 0.5 * float(mn[kurz] + mx[kurz]); schaft_r = 0.02
        out.append(mk(0.0, y_min, zm, 0.0, y_max, zm, schaft_r))
        kopf = []; peak_x, peak_y = -np.inf, y_min; dorn_x, dorn_y = np.inf, y_min
        for i, b in enumerate(bins):
            if b[4] == 0: continue
            yc = y_min + span * (i + 0.5) / nb
            if b[1] > blatt_ab:
                kopf.append((b[1], yc, min(max(0.25 * (b[3] - b[2]), 0.005), 0.015)))
                if b[1] > peak_x: peak_x, peak_y = b[1], yc
            if b[0] < -blatt_ab and b[0] < dorn_x:
                dorn_x, dorn_y = b[0], yc
        for i in range(len(kopf) - 1):
            p0, p1 = kopf[i], kopf[i + 1]
            out.append(mk(p0[0], p0[1], zm, p1[0], p1[1], zm, max(p0[2], p1[2])))
        if peak_x > blatt_ab: out.append(mk(schaft_r, peak_y, zm, peak_x, peak_y, zm, 0.01))
        if dorn_x < -blatt_ab: out.append(mk(-schaft_r, dorn_y, zm, dorn_x, dorn_y, zm, 0.008))
    if not out:
        out.append(mk(0.0, y_min, 0.0, 0.0, y_max, 0.0, 0.015))
    return out


# Stab des Schamanen: Ursprung des Netzes an die Spitze (figur.gd cast_point lässt den Zauber am Ursprung des Netzes „Waffe“ los),
# VOR waffen_kapseln/WAFFE FREI setzen, damit _mesh_strecken in Godot exakt dieselben lokalen Koordinaten sieht
if KITS['l'] == 'staff-schamane':
    ARM.animation_data.action = BEWEGT['Stehen'][0]; sc.frame_set(0); bpy.context.view_layer.update()
    _wp = [WL.matrix_world @ v.co for v in WL.data.vertices]; _top = max(p.z for p in _wp)
    _sp = [v.co for v, p in zip(WL.data.vertices, _wp) if p.z > _top - 0.03]
    _m = sum(_sp, Vector()) / len(_sp)
    _mw = WL.matrix_world.copy()
    WL.data.transform(Matrix.Translation(-_m)); WL.data.update()
    WL.matrix_world = _mw @ Matrix.Translation(_m)
    bpy.context.view_layer.update()
    print('STAB Ursprung an der Spitze: %.2f m über dem Boden' % WL.matrix_world.translation.z)

KAPS = kapseln_spiel()
WOBJ = WR or WL
WKAPS = waffen_kapseln(WOBJ) if WOBJ else []
_bb = np.array([list(c) for c in WOBJ.bound_box]); _ax = int(np.argmax(_bb.max(0) - _bb.min(0)))
_m = (_bb.max(0) + _bb.min(0)) / 2; _e0 = _m.copy(); _e1 = _m.copy(); _e0[_ax] = _bb[:, _ax].min(); _e1[_ax] = _bb[:, _ax].max()
W_ENDEN = (Vector(_e0), Vector(_e1))
RAND_B, RAND_K = (0.06, 0.008) if WR else (0.035, 0.025)     # Stab des Schamanen samt Kopf-/Schaft-Radius über Boden und vor Körper


def strecken_abstand(p1, q1, p2, q2):
    d1 = q1 - p1; d2 = q2 - p2; r = p1 - p2; a = d1 @ d1; e = d2 @ d2; f = d2 @ r
    if a < 1e-12 and e < 1e-12: return float(np.linalg.norm(r))
    if a < 1e-12: s_ = 0.0; t = min(max(f / e, 0), 1)
    else:
        c = d1 @ r
        if e < 1e-12: t = 0.0; s_ = min(max(-c / a, 0), 1)
        else:
            b_ = d1 @ d2; den = a * e - b_ * b_
            s_ = min(max((b_ * f - c * e) / den, 0), 1) if den > 1e-12 else 0.0
            t = (b_ * s_ + f) / e
            if t < 0: t = 0.0; s_ = min(max(-c / a, 0), 1)
            elif t > 1: t = 1.0; s_ = min(max((b_ - c) / a, 0), 1)
    return float(np.linalg.norm(p1 + d1 * s_ - p2 - d2 * t))


def waffe_frei(wsegs, kaps, koerper=True):     # kleinster Überstand über alle Waffenkapseln [a, b, wr]: Boden und Körper (>= 0 heißt frei)
    frei = INF = 999.0
    for a, b, wr in wsegs:
        frei = min(frei, min(a[2], b[2]) - wr - RAND_B)
        if koerper:
            for p, q, r in kaps: frei = min(frei, strecken_abstand(a, b, p, q) - wr - r - RAND_K)
    return frei


def waffen_drehen(wsegs, hw, R):
    return [(hw + R @ (a - hw), hw + R @ (b - hw), wr) for a, b, wr in wsegs]


def waffen_welt(obj):
    Mw = obj.matrix_world
    return [(np.array(Mw @ p), np.array(Mw @ q), wr) for p, q, wr in WKAPS]


def dreh(achse, w):
    return np.array(Matrix.Rotation(w, 3, Vector(achse)))


_gitter = sorted(((i, j) for i in range(-16, 17) for j in range(-16, 17)), key=lambda ij: ij[0] ** 2 + ij[1] ** 2)
WH = 'hand_r' if WR else 'hand_l'     # Schamane: der Stab links, nur im Hieb geprüft (sonst steht er fest)
for z_, (a_, n_) in (BEWEGT.items() if WR else ([('Hieb', BEWEGT['Hieb'])] if KITS['l'] == 'staff-schamane' else ())):
    koerper_ = z_.startswith('Hieb') or z_ == 'Abwehr'
    is_loop = z_ in LOOP_CLIPS
    is_tod = z_.startswith('Tod')
    ARM.animation_data.action = a_
    lage = []; wahl = []; M0s = []; q0s = []
    _m_p_hi = []
    for f in range(n_ + 1):
        sc.frame_set(f); bpy.context.view_layer.update()
        M0s.append((ARM.matrix_world @ PB[WH].matrix).copy())
        q0s.append(PB[WH].rotation_quaternion.copy())
        hw = np.array(M0s[-1].translation)
        a = np.array(WOBJ.matrix_world @ W_ENDEN[0]); b = np.array(WOBJ.matrix_world @ W_ENDEN[1])
        wsegs = waffen_welt(WOBJ)
        kaps = [(np.array(ARM.matrix_world @ PB[p_].head), np.array(ARM.matrix_world @ PB[c_].head), r) for c_, p_, r in KAPS]
        d = (b - a) / np.linalg.norm(b - a); u = np.cross(d, (0, 0, 1.0))
        u = u / np.linalg.norm(u) if np.linalg.norm(u) > 1e-4 else np.array((1.0, 0, 0)); v = np.cross(d, u)
        lage.append((hw, wsegs, kaps, u, v))
        if os.environ.get('WAFFE_LOG') and koerper_:
            eng = sorted((min(strecken_abstand(wa, wb, p, q) - wr - r for wa, wb, wr in wsegs), KAPS[i][0]) for i, (p, q, r) in enumerate(kaps))[:2]
            bz = min(min(wa[2], wb[2]) - wr for wa, wb, wr in wsegs)
            print('  KN %s %d: %s' % (z_, f, ' '.join('%s z %.3f' % (n, (ARM.matrix_world @ PB[n].matrix).translation.z) for n in ('root', 'pelvis', 'foot_r', 'foot_l', 'hand_r', 'Head'))))
            print('  WL %s %d: Boden %.3f, eng %s a %s b %s' % (z_, f, bz, [(round(e[0], 3), e[1]) for e in eng], np.round(a, 2), np.round(b, 2)))
        gef = (0, 0)
        if waffe_frei(wsegs, kaps, koerper_) < 0:
            # Zeitlich stetige Wahl (nur fuer Klingen/WR; Stab des Schamanen nutzt kleinste Abweichung, damit Hieb-Reichweite 1,61 m bleibt):
            # nicht unabhaengig bei (0,0) neu suchen, sondern nahe an der vorigen Drehung bleiben.
            prev_ij = wahl[-1] if (wahl and wahl[-1] is not None) else (0, 0)
            w_prev = 0.9 if (WR and f > 0) else 0.0
            gef = None
            best_score = 1e18
            hits = 0
            for i, j in _gitter[1:]:
                R = dreh(u, math.radians(5 * i)) @ dreh(v, math.radians(5 * j))
                if waffe_frei(waffen_drehen(wsegs, hw, R), kaps, koerper_) >= 0:
                    sc_ = math.hypot(i, j) + w_prev * math.hypot(i - prev_ij[0], j - prev_ij[1])
                    if sc_ < best_score:
                        best_score = sc_; gef = (i, j)
                    hits += 1
                    if hits >= 24 or (not WR) or (f == 0 and hits >= 1):
                        break
        wahl.append(gef)
    if all(w == (0, 0) for w in wahl): continue
    # Alte gebrochene Takt-Kurven des Handknochens entfernen und nur ganze Bilder (0..n_) schreiben, weil export_scene.gltf auf ganze
    # Bilder (24 FPS) abtastet und Zwischenbilder bei 0.25 verwirft
    _dp = 'pose.bones["%s"].rotation_quaternion' % WH
    for la in a_.layers:
        for st in la.strips:
            for cb in st.channelbags:
                for fc in [fc for fc in cb.fcurves if fc.data_path == _dp]: cb.fcurves.remove(fc)
    fest = sum(w is None for w in wahl)
    roh = np.array([w if w is not None else (0, 0) for w in wahl], float) * 5
    if is_loop and len(roh) > 1:
        # Loop-Clips zirkular glaetten und Endbild exakt auf Startbild legen (schliesst goblin-kappe Stehen-Naht).
        rp = roh[:-1]; m_len = len(rp)
        gl_p = np.array([np.mean([rp[(i + d) % m_len] for d in range(-2, 3)], axis=0) for i in range(m_len)])
        gl = np.vstack([gl_p, gl_p[0]])
    else:
        gl = np.array([roh[max(0, i - 2):i + 3].mean(0) for i in range(len(roh))])
    # Rueckwaerts- und Vorwaerts-Begrenzung der Winkel-Aenderung auf nicht-kritische Tod-Clips bzw. weiche Anhebung im Hieb:
    # wenn gl[f] nur knapp anstoesst, nicht abrupt zu roh[f] springen, sondern schrittweise mit benachbarten Bildern anheben.
    rest = 0; prev_q = None
    for f in range(n_ + 1):
        hw, wsegs, kaps, u, v = lage[f]
        if is_loop and f == n_:
            w = gl[0]
            R = dreh(u, math.radians(w[0])) @ dreh(v, math.radians(w[1]))
        else:
            w = gl[f]
            R = dreh(u, math.radians(w[0])) @ dreh(v, math.radians(w[1]))
            if wahl[f] is not None and waffe_frei(waffen_drehen(wsegs, hw, R), kaps, koerper_) < 0:
                if is_tod:
                    # Sanft zum Zielwinkel ziehen statt Einzelbild-Pop auf dem Boden
                    w = 0.5 * gl[f] + 0.5 * roh[f]
                else:
                    w = roh[f]
                R = dreh(u, math.radians(w[0])) @ dreh(v, math.radians(w[1]))
        sc.frame_set(f); bpy.context.view_layer.update()
        pb = PB[WH]
        Mn = Matrix.Translation(Vector(hw)) @ Matrix(R).to_4x4() @ Matrix.Translation(-Vector(hw)) @ M0s[f]
        pb.matrix = ARM.matrix_world.inverted() @ Mn
        if prev_q is not None and pb.rotation_quaternion.dot(prev_q) < 0: pb.rotation_quaternion.negate()
        prev_q = pb.rotation_quaternion.copy()
        pb.keyframe_insert('rotation_quaternion', frame=f)
        bpy.context.view_layer.update()
    _fcs = sorted([fc for la in a_.layers for st in la.strips for cb in st.channelbags for fc in cb.fcurves if fc.data_path == _dp], key=lambda c: c.array_index)
    for fc in _fcs:
        for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
    sc.frame_set(0); bpy.context.view_layer.update()
    _m_wrel = (ARM.matrix_world @ PB[WH].matrix).inverted() @ WOBJ.matrix_world
    _qs = [Quaternion([_fcs[c].keyframe_points[fi].co.y for c in range(4)]) for fi in range(n_ + 1)]
    if is_loop and n_ > 0:
        qf = _qs[0].copy()
        if qf.dot(_qs[n_ - 1]) < 0.0: qf.negate()
        _qs[n_] = qf
    _sub = {}
    for stp in range(n_ * 4 + 1):
        hf = stp * 0.25
        sc.frame_set(int(hf), subframe=hf - int(hf)); bpy.context.view_layer.update()
        _mh = ARM.matrix_world @ PB[WH].matrix
        _qr = PB[WH].rotation_quaternion.to_matrix().to_4x4().inverted()
        _kaps = [(np.array(ARM.matrix_world @ PB[p_].head), np.array(ARM.matrix_world @ PB[c_].head), r) for c_, p_, r in KAPS]
        _sub[stp] = (_mh @ _qr, _kaps)
    def _span_fast(fa, fb):
        m_f = 999.0
        for stp in range(fa * 4, fb * 4 + 1):
            fi0 = min(stp // 4, n_); s = (stp % 4) * 0.25
            if s == 0.0 or fi0 >= n_:
                qi = _qs[fi0]
            else:
                qi = _qs[fi0].slerp(_qs[fi0 + 1], s)
            _mp, _kaps = _sub[stp]
            Mw = _mp @ qi.to_matrix().to_4x4() @ _m_wrel
            wsegs = [(np.array(Mw @ p), np.array(Mw @ q), wr) for p, q, wr in WKAPS]
            fr = waffe_frei(wsegs, _kaps, koerper_)
            if fr < m_f: m_f = fr
        return m_f
    # Zwischenbilder in 0.25-Schritten nur über die ganzen Schlüsselbilder beheben (kein Versinken zwischen 24-FPS-Schlüsselbildern).
    # Nicht fuer Tod (dort wuerde die freie Korrektur die am Boden liegende Waffe um 100-144° pro Bild herumschleudern) und mit
    # minimalem Sprung zu den Nachbarbildern; bei Loop-Clips bleibt Endbild == Startbild.
    if not is_tod:
        max_sub_jump = math.radians(38.0) if (is_loop or not koerper_) else math.radians(75.0)
        for _ in range(4):
            if _span_fast(0, n_) >= -0.002: break
            for step in range(n_ * 4 + 1):
                if step % 4 == 0: continue
                if _span_fast(step // 4, min(n_, step // 4 + 1)) >= -0.002: continue
                hf = step * 0.25
                for fi in sorted({int(round(hf)), int(hf), min(n_, int(hf) + 1)}, key=lambda k: abs(k - hf)):
                    if is_loop and fi == n_: continue
                    fa, fb = max(0, fi - 1), min(n_, fi + 1)
                    q0 = _qs[fi].copy()
                    hw, wsegs, kaps, u, v = lage[fi]
                    best_fr, best_q = _span_fast(fa, fb), q0
                    best_cost = 1e18
                    _mp_fi = _sub[fi * 4][0]
                    q_prev_ref = _qs[fi - 1] if fi > 0 else (_qs[n_ - 1] if is_loop else (_qs[1] if n_ > 0 else q0))
                    q_next_ref = _qs[fi + 1] if fi < n_ else (_qs[1] if is_loop else q_prev_ref)
                    found_clean = False
                    for i, j in _gitter[1:]:
                        R = dreh(u, math.radians(5 * i)) @ dreh(v, math.radians(5 * j))
                        if waffe_frei(waffen_drehen(wsegs, hw, R), kaps, koerper_) < 0: continue
                        Mn = Matrix.Translation(Vector(hw)) @ Matrix(R).to_4x4() @ Matrix.Translation(-Vector(hw)) @ M0s[fi]
                        qn = (_mp_fi.inverted() @ Mn).to_quaternion()
                        if qn.dot(q_prev_ref) < 0: qn = -qn
                        j_prev = 2.0 * math.acos(min(1.0, abs(qn.dot(q_prev_ref))))
                        j_next = 2.0 * math.acos(min(1.0, abs(qn.dot(q_next_ref))))
                        jump_max = max(j_prev, j_next)
                        if jump_max > max_sub_jump: continue
                        _qs[fi] = qn
                        if is_loop and fi == 0: _qs[n_] = qn
                        fr = _span_fast(fa, fb)
                        if fr >= -0.002:
                            cost = jump_max + 0.2 * math.hypot(i, j) * math.radians(5.0)
                            if cost < best_cost:
                                best_cost, best_fr, best_q, found_clean = cost, fr, qn, True
                        elif not found_clean and fr > best_fr:
                            best_fr, best_q = fr, qn
                    _qs[fi] = best_q
                    if is_loop and fi == 0:
                        qf = _qs[0].copy()
                        if qf.dot(_qs[n_ - 1]) < 0.0: qf.negate()
                        _qs[n_] = qf
                    if found_clean: break
    # Vorzeichen der finalen Spur stetig ausrichten + Nachbar-Spikes im Tod-Clip daempfen (keine 100-144°-Zuckung der liegenden Waffe)
    if is_tod and n_ >= 3:
        for _ in range(3):
            changed = False
            q_new = [q.copy() for q in _qs]
            for fi in range(1, n_):
                qa, qb, qc = _qs[fi - 1], _qs[fi], _qs[fi + 1]
                ang_a = math.degrees(2.0 * math.acos(min(1.0, abs(qb.dot(qa)))))
                ang_c = math.degrees(2.0 * math.acos(min(1.0, abs(qb.dot(qc)))))
                if ang_a > 55.0 or ang_c > 55.0:
                    qm = qa.slerp(qc, 0.5)
                    q_new[fi] = qb.slerp(qm, 0.55)
                    changed = True
            _qs = q_new
            if not changed: break
    for fi in range(1, n_ + 1):
        if _qs[fi].dot(_qs[fi - 1]) < 0.0:
            _qs[fi] = -_qs[fi]
    for fi in range(n_ + 1):
        for c in range(4):
            _fcs[c].keyframe_points[fi].co.y = _qs[fi][c]
    for fc in _fcs: fc.update()
    for step in range(n_ * 4 + 1):
        hf = step * 0.25
        sc.frame_set(int(hf), subframe=hf - int(hf)); bpy.context.view_layer.update()
        kaps = [(np.array(ARM.matrix_world @ PB[p_].head), np.array(ARM.matrix_world @ PB[c_].head), r) for c_, p_, r in KAPS]
        if waffe_frei(waffen_welt(WOBJ), kaps, koerper_) < -0.002:
            rest += 1
    print('WAFFE FREI %s: %d von %d Bildern gedreht (bis %.0f Grad), %d ohne Lösung, %d danach noch im Weg' % (
        z_, int((np.abs(roh).sum(1) > 0).sum()), n_ + 1, float(np.abs(roh).max()), fest, rest))

bpy.data.actions.remove(griff_a)
# Aufschlag des Hiebs fürs Spiel (wie Grak: Abstand m, Zeit s, Drehung Grad, Höhe m): der Hinschlag, das erste Bild, in dem die
# Spitze der Waffe ein örtliches Höchstmaß ihrer Weite vor dem Goblin erreicht, das mindestens 90 % der größten Weite ist (Regel
# wie krogg_gestalt.py, Offenbach 18.12.; Chef 18.12., 07:57 „Der trifft beim Rückschlag und nicht beim Hinschlag“). Rendsburg
# 18.12.: vorher galt das Bild der größten Weite überhaupt; es kann im Rückschwung liegen
ARM.animation_data.action = BEWEGT['Hieb'][0]
spur_h = []
for f in range(BEWEGT['Hieb'][1] + 1):
    sc.frame_set(f); bpy.context.view_layer.update()
    WX = WR or (WL if KITS['l'] == 'staff-schamane' else None)
    bf = (-float('inf'), f, Vector())
    for w_ in ([WX.matrix_world @ v.co for v in WX.data.vertices] if WX else     # ohne Waffe: Faust und Fuß (Haken, Tritt)
               [(ARM.matrix_world @ PB[n_].matrix).translation for n_ in ('hand_r', 'ball_r', 'foot_r') if n_ in PB]):
        if -w_.y > bf[0]: bf = (-w_.y, f, w_.copy())
    spur_h.append(bf)
weit_h = max(e[0] for e in spur_h)
best = None
for i, e in enumerate(spur_h):
    if e[0] >= 0.9 * weit_h and e[0] >= (spur_h[i + 1][0] if i + 1 < len(spur_h) else -float('inf')):
        best = e
        break
print('HIEB Spur (Bild: Weite m) %s; größte %.2f m bei %.2f s' % (' '.join('%d:%.2f' % (e[1], e[0]) for e in spur_h),
      weit_h, max(spur_h, key=lambda e: e[0])[1] / FPS))
HIEB = [round(math.hypot(best[2].x, best[2].y), 3), round(best[1] / FPS, 3), round(-math.degrees(math.atan2(best[2].x, -best[2].y)), 1),
        round(best[2].z, 2)]
print('HIEB Spitze %.2f m vor dem Ursprung nach %.2f s, %.2f m hoch' % (HIEB[0], HIEB[1], HIEB[3]))
ARM.animation_data.action = BEWEGT['Stehen'][0]
sc.frame_set(0); bpy.context.view_layer.update()

# ---------------------------------------------------------------- (8) Ausgabe
drei = 0
for o in bpy.data.objects:
    if o.type == 'MESH':
        o.data.calc_loop_triangles(); drei += len(o.data.loop_triangles)
info = {'waffen': [], 'geruest': 'cc0', 'groesse_cm': round(grenzen()[1] * 100, 1), 'fps': FPS, 'weg': WEG, 'tempo': TEMPO, 'hieb': HIEB,
        'dreiecke': drei, 'quellen': sorted(set(QUELLEN)), 'lizenz': 'Quaternius; Stab des Schamanen Avramania, Omie und Quaternius; alle CC0 1.0 (Lizenzdatei je Paket)'}
for z_, (a_, n_) in BEWEGT.items():
    info[z_ + '_s'] = round(n_ / FPS, 3)
for b_ in ARM.data.bones:     # Finger als „hand_…“ (spielname): figur.gd zählt sie sonst als Körper, durch den die Waffe geht
    alt_n, neu_n = b_.name, spielname(b_.name)
    if alt_n == neu_n: continue
    b_.name = neu_n     # Blender zieht nur die Kurven der zugewiesenen Bewegung nach: die anderen von Hand
    for a_ in bpy.data.actions:
        for fc in [fc for la in a_.layers for st in la.strips for cb in st.channelbags for fc in cb.fcurves]:
            if fc.data_path.startswith('pose.bones["%s"]' % alt_n):
                fc.data_path = fc.data_path.replace('pose.bones["%s"]' % alt_n, 'pose.bones["%s"]' % neu_n)
                if fc.group and fc.group.name == alt_n: fc.group.name = neu_n
bpy.ops.object.select_all(action='SELECT')
glb_pfad = os.path.join(OUT, '%s-%s.glb' % (ART, KIT))
bpy.ops.export_scene.gltf(filepath=glb_pfad, export_format='GLB', export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_apply=False, export_yup=True,
                          export_image_format='AUTO', export_vertex_color='ACTIVE', export_all_vertex_colors=False)
quat_stetig(glb_pfad)
if os.environ.get('BLEND'): bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, '%s-%s.blend' % (ART, KIT)))
with open(os.path.join(OUT, '%s-%s-info.json' % (ART, KIT)), 'w', encoding='utf-8') as _f:
    json.dump(info, _f, indent=1, ensure_ascii=False)
print('FERTIG', KIT, json.dumps({k: v for k, v in info.items() if k != 'weg'}, ensure_ascii=False))
