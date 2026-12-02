import sys, json, re
from PIL import Image, ImageDraw, ImageFont
B='/tmp/claude-0/s/bild'; O='/tmp/claude-0/s/out'
arten=[('dagger','Dolch'),('shortsword','Kurzschwert'),('scimitar','Krummsäbel'),('handaxe','Handbeil'),('mace','Streitkolben'),('spear','Speer'),('longsword','Langschwert'),('battleaxe','Streitaxt'),('morningstar','Morgenstern'),('warhammer','Kriegshammer'),('greatsword','Großschwert'),('greataxe','Großaxt'),('maul','Zweihandhammer'),('halberd','Hellebarde'),('staff','Stab'),('shortbow','Kurzbogen'),('longbow','Langbogen'),('light_crossbow','Armbrust')]
F=lambda n: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', n)
TW,NH,SH,LH=133,96,142,22
import glob
def hpos(ordner,tag):
    for z in open(f'{B}/{ordner}.txt'):
        m=re.match(r'BILD1694 (\S+) Hand im Spielbild bei (\d+), (\d+)',z)
        if m and m.group(1)==tag: return int(m.group(2))//2,int(m.group(3))//2
def nah(p):
    ordner,datei=p.split('/')[-2:]; tag=datei.rsplit('-',1)[0]; x,y=hpos(ordner,tag)
    im=Image.open(p.replace('-vorn','-spiel')).convert('RGB'); w=TW//3; h=NH//3
    im=im.crop((x-w//2,y-h//2,x+w//2+1,y+h//2+1)).resize((TW,NH),Image.NEAREST)
    d=ImageDraw.Draw(im); d.ellipse((TW//2-22,NH//2-22,TW//2+22,NH//2+22),outline=(230,0,0),width=2); return im
def spiel(p):
    im=Image.open(p).convert('RGB'); return im.crop((0,200,540,800)).resize((TW,SH),Image.LANCZOS)
def kachel(ordner,a,name,stufe,commit,form):
    t=Image.new('RGB',(TW,NH+SH+LH),(20,20,20)); t.paste(nah(f'{B}/{ordner}/{a}-{stufe}-vorn.png'),(0,0)); t.paste(spiel(f'{B}/{ordner}/{a}-{stufe}-spiel.png'),(0,NH))
    d=ImageDraw.Draw(t); d.text((2,NH+SH),f'{name} St.{stufe}',fill=(255,255,255),font=F(10)); d.text((2,NH+SH+11),f'{form[:24]}',fill=(180,180,180),font=F(8)); return t
def blatt(ordner,titel,datei):
    st=json.load(open('/home/user/androidapp_rpg_bornim/godot/daten/waffen/staffel.json'))['waffen']
    W=6*TW+5; H=20+3*(NH+SH+LH)+2
    b=Image.new('RGB',(W,H),(0,0,0)); d=ImageDraw.Draw(b); d.text((3,3),titel,fill=(255,255,255),font=F(11))
    for i,(a,n) in enumerate(arten):
        k=kachel(ordner,a,n,st[a][0]['ab'],'',st[a][0]['datei'].split('_',1)[1]); b.paste(k,(1+(i%6)*(TW+1),20+(i//6)*(NH+SH+LH)))
    b.save(f'{O}/{datei}.webp',quality=int(sys.argv[2]) if len(sys.argv)>2 else 55,method=6); print(datei,b.size)
c=sys.argv[1]
blatt('Stehen',f'1694 Stehen, Held Mensch Mann, je Art erste Form; oben Hand im Spielbild 3x (rot), unten Spielkamera 540x1170 – {c}','1694-faust-stehen')
blatt('Gehen',f'1694 Gehen (bei 0,3 angehalten), sonst wie Stehen – {c}','1694-faust-gehen')
# Hieb: folgt
b=Image.new('RGB',(400,60),(0,0,0)); ImageDraw.Draw(b).text((5,20),'1694 Hieb: folgt (Kampfmodelle, Sokrates 02.12., 01:22)',fill=(255,255,255),font=F(12)); b.save(f'{O}/1694-faust-hieb.webp',quality=70)
# Vergleich alt/neu
vt=[('Langschwert 5 alt (0231d641b, gebilligt)',None),('Langschwert 5 neu',(f'{B}/ls5/longsword-5-vorn.png',f'{B}/ls5/longsword-5-spiel.png')),('Großaxt 1 alt (52a12e92a)',(f'{B}/alt/greataxe-1-vorn.png',f'{B}/alt/greataxe-1-spiel.png')),('Großaxt 1 neu',(f'{B}/Stehen/greataxe-1-vorn.png',f'{B}/Stehen/greataxe-1-spiel.png'))]
CW=195; b=Image.new('RGB',(4*CW+3,20+130+220+16),(0,0,0)); d=ImageDraw.Draw(b); d.text((3,3),f'1694 alt gegen neu, Stehen, gleiche Kamera – neu {c}',fill=(255,255,255),font=F(11))
alt=Image.open('/home/user/androidapp_rpg_bornim/docs/chefsache/bilder/1694-langschwert5-faust.webp').convert('RGB')
for i,(n,p) in enumerate(vt):
    x=i*(CW+1)
    if p is None:
        im=alt.copy(); im.thumbnail((CW,350)); b.paste(im,(x,20))
    else:
        o,dat=p[0].split('/')[-2:]; tg=dat.rsplit('-',1)[0]; hx,hy=hpos(o,tg)
        im=Image.open(p[1]).convert('RGB').crop((hx-32,hy-21,hx+33,hy+22)).resize((CW,130),Image.NEAREST); dd=ImageDraw.Draw(im); dd.ellipse((CW//2-30,65-30,CW//2+30,65+30),outline=(230,0,0),width=2); b.paste(im,(x,20))
        b.paste(Image.open(p[1]).convert('RGB').crop((0,250,540,850)).resize((CW,220)),(x,150))
    d.text((x+2,372),n,fill=(255,255,255),font=F(10))
b.save(f'{O}/1694-faust-altneu.webp',quality=70,method=6); print('altneu',b.size)
