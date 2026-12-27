# (10) Chef 20.12. („Ja, der Stich ist super“): setzt in ein fertiges Goblin-Modell (goblin_gestalt.py) den engen Stich „Stich“, für den
# Goblin zwischen zwei Kumpeln. Quelle ist der gekaufte Stich P1_AttackB aus kampf-bewegungen.glb (held_kampf.py, gleiches Gerüst), bis zum
# Aufschlag und dieselben Bilder wieder zurück. Welche Bewegung, bis zu welchem Bild und für welche Ausrüstung steht in stich.json
# Aufruf: python stich_einsetzen.py -- <ein.glb> <aus.glb> <kampf-bewegungen.glb> <Ausrüstung>
import bpy,json,math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from glbquat import quat_stetig
from mathutils import Quaternion,Vector
ein,aus,q,kit=sys.argv[sys.argv.index('--')+1:]
for p in (ein,q):
    if open(p,'rb').read(4)!=b'glTF': sys.exit('kein glb: '+p)
R=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'stich.json'),encoding='utf-8'))
Z,Q,BIS,ZURUECK=R['name'],R['quelle'],R['bis_bild'][kit],R['zurueck_tempo']
# 24 FPS wie goblin_gestalt.py: sonst kuerzt der 30-FPS-Export krumme Loop-Enden (z. B. 0,75s/0,917s -> 22,5/27,5 -> 22/27)
# und reisst die gerade geschlossenen Naehte von Zurueck/Rennen wieder auf; Stich-Dauer bleibt ueber 24/30 gleich.
FPS=24
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; sc.render.fps=FPS
def imp(p):
    a=set(bpy.data.objects); b=set(bpy.data.actions); bpy.ops.import_scene.gltf(filepath=p)
    return [o for o in bpy.data.objects if o not in a],[x for x in bpy.data.actions if x not in b]
obs,acts=imp(ein); ARM=next(o for o in obs if o.type=='ARMATURE')
for o in [o for o in obs if o.name.startswith('Icosphere')]: bpy.data.objects.remove(o)
def binde(o,a):
    if not o.animation_data: o.animation_data_create()
    o.animation_data.action=a
    if len(a.slots): o.animation_data.action_slot=a.slots[0]
for t in list(ARM.animation_data.nla_tracks): ARM.animation_data.nla_tracks.remove(t)
namen={a:a.name.split('.')[0] for a in acts}
h=next(a for a in acts if namen[a]=='Hieb'); binde(ARM,h); sc.frame_set(int(h.frame_range[0]))
faust={pb.name:pb.rotation_quaternion.copy() for pb in ARM.pose.bones if pb.name.startswith('hand_') and len(pb.name)>6}
reihen=[b.name for b in ARM.data.bones]; eltern={b.name:(b.parent.name if b.parent else None) for b in ARM.data.bones}
r_uns={b.name:b.matrix_local.to_quaternion() for b in ARM.data.bones}
o2,a2=imp(q); UA=next(o for o in o2 if o.type=='ARMATURE'); r_ual={b.name:b.matrix_local.to_quaternion() for b in UA.data.bones}
hp=UA.data.bones['pelvis'].head_local.copy(); mass=ARM.data.bones['thigh_l'].head_local.z/UA.data.bones['thigh_l'].head_local.z
if True:
    z_,q_=Z,Q; src=next(a for a in a2 if a.name.split('.')[0]==q_); z=bpy.data.actions.new(z_); z.use_fake_user=True; namen[z]=z_
    f0=float(src.frame_range[0]); y0=None; w=[]; sk=FPS/30.0
    for pb in ARM.pose.bones: pb.rotation_mode='QUATERNION'
    # Hin- und Rueckweg erst als ganze Liste in Zielzeit sammeln, dann Halbkugel-stetig und LINEAR setzen (keine Flips/Overshoots).
    proben=[]
    for f in range(BIS+1):
        sf=f0+f*sk
        proben.append((f*sk,sf))
        if f<BIS: proben.append(((BIS+(BIS-f)/ZURUECK)*sk,sf))
    proben.sort(key=lambda x:x[0])
    prev_q={}
    for zf,sf in proben:
        binde(UA,src); fi=math.floor(sf); sc.frame_set(fi,subframe=sf-fi); D={}; ARM.animation_data.action=z
        for b in reihen:
            pu=UA.pose.bones.get(b); e=eltern[b]
            D[b]=(pu.matrix.to_quaternion()@r_ual[b].inverted()) if pu else (D[e] if e else Quaternion())
        for b in reihen:
            dp=D[eltern[b]] if eltern[b] else Quaternion(); pb=ARM.pose.bones[b]
            qn=(faust.get(b) or (r_uns[b].inverted()@(dp.inverted()@D[b])@r_uns[b])).copy()
            if b in prev_q and qn.dot(prev_q[b])<0.0: qn.negate()
            prev_q[b]=qn.copy(); pb.rotation_quaternion=qn; pb.keyframe_insert('rotation_quaternion',frame=zf)
            if b=='pelvis':
                d=UA.pose.bones['pelvis'].matrix.translation-hp
                if y0 is None: y0=d.y
                if zf<=BIS*sk+1e-6: w.append(round(-(d.y-y0)*mass,2))
                pb.location=r_uns[b].inverted()@(d*mass); pb.keyframe_insert('location',frame=zf)
    for la in z.layers:
        for st in la.strips:
            for cb in st.channelbags:
                for fc in cb.fcurves:
                    for kp in fc.keyframe_points: kp.interpolation='LINEAR'
    print('BECKEN',z_,'Weg vor',w)
for o in o2: bpy.data.objects.remove(o)
for a in a2: bpy.data.actions.remove(a)
for a,n in namen.items(): a.name=n
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=aus,export_format='GLB',export_animations=True,export_animation_mode='ACTIONS',export_skins=True,export_apply=False,export_yup=True,export_image_format='AUTO',export_vertex_color='ACTIVE',export_all_vertex_colors=False)
quat_stetig(aus)
print('FERTIG',len(namen))
