# python tools/messung_schleichen/tabelle.py <datei.v> …: Quote je Volk, Spielweise und Punkten (Ausgabe von lauf.sh)
import sys
R=[l.split() for n in sys.argv[1:] for l in open(n,encoding='utf-8',errors='replace')]
def q(r): return '%3.0f (n %d, Zeit aus %d)'%(100*sum(x[8]=='1' for x in r)/len(r),len(r),100*sum(x[8]=='0' for x in r)/len(r)) if r else '-'
for vh in dict.fromkeys((x[1],x[2]) for x in R):
    for w in ('klug','stur','trippel','vorn'):
        a=[x for x in R if (x[1],x[2])==vh and x[5]==w]
        if not a: continue
        P=sorted({int(x[3]) for x in a})
        print(*vh,w,' | '.join('%d: %s'%(p,q([x for x in a if int(x[3])==p])) for p in P))
        if w=='vorn':
            for t,k in (('blickt ihm bei 3 Feldern noch entgegen',lambda x:0<=int(x[10])<=60),('hat sich weggedreht',lambda x:int(x[10])>60)): print('     ',t,' | '.join('%d: %s'%(p,q([x for x in a if int(x[3])==p and k(x)])) for p in P))
        else:
            for h,t in ((1,'steht schon dahinter'),(0,'sonst')): print('     ',t,' | '.join('%d: %s'%(p,q([x for x in a if int(x[3])==p and int(x[6])==h])) for p in P))
