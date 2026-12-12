import sys,re,glob,collections
# Summe der gemeldeten Lagenpaare (je Bewegung die drei größten) je Figur
for f in sorted(glob.glob(sys.argv[1])):
    S=collections.defaultdict(collections.Counter)
    for l in open(f,errors='ignore'):
        m=re.match(r'PASS (\S+) (\S+): durch (\d+), Zug (\d+) \| ([^|]*)',l)
        if not m: continue
        for p in m.group(5).split(','):
            if ':' in p:
                a,b=p.rsplit(':',1); a=re.sub(r'#\d+','',a.strip()); S[m.group(1)][a]+=int(b)
    for fig,c in S.items():
        print(fig,'; '.join('%s %d'%(k,v) for k,v in c.most_common(int(sys.argv[2]) if len(sys.argv)>2 else 6)))
