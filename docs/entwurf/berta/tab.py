import json,sys,re,glob,collections
rows=[]
for f in sorted(glob.glob(sys.argv[1])):
    for l in open(f,errors='ignore'):
        if l.startswith('PASSFIGURSUMME '):
            _,name,js=l.split(' ',2); d=json.loads(js); rows.append((f.split('/')[-1][:-4],name,d))
print('%-34s %5s %6s %-16s %5s %-14s | Schild innen/tief/Bew.innen/Spalt | Waffe innen/tief/Bew'%('Figur','Höhe','durchΣ','max bei','Zug','bei'))
for f,n,d in rows:
    s=d['starr']; sh=next((v for k,v in s.items() if 'Ruecken' in k),None); wf=next((v for k,v in s.items() if 'Getragen' in k),None)
    print('%-34s %5.2f %6d %3d %-12s %5d %-14s | %s | %s'%(f.split('_')[0]+':'+n,d['hoehe'],d['durch_sum'],d['durch_max'],d['durch_bew'][:12],d['zug_max'],d['zug_bew'][:14],
      '%4d %4.1f %2d/%d %4.1f %s'%(sh['innen_max'],sh['tief_max'],sh['bew_innen'],d['bew'],sh['spalt_max'],sh['spalt_bew']) if sh else '-',
      '%4d %4.1f %2d'%(wf['innen_max'],wf['tief_max'],wf['bew_innen']) if wf else '-'))
