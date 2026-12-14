# Vergleich zweier Protokolle von passform_mess.gd: Summe, tiefer, Paare (groesste zuerst). Aufruf: python3 paare.py <aus.txt> <neu.txt>
import sys, json
def lies(p):
    for z in open(p, errors='replace'):
        if z.startswith('PASSFIGURSUMME '):
            t = z.split(' ', 2); yield t[1], json.loads(t[2])
A = dict(lies(sys.argv[1])); B = dict(lies(sys.argv[2]))
for f in A:
    a, b = A[f], B.get(f)
    if not b: continue
    print(f, {k: (a[k], b[k]) for k in a if k != 'paare' and not isinstance(a[k], dict) and a[k] != b.get(k)})
    P = sorted(set(a['paare']) | set(b['paare']), key=lambda k: -max(a['paare'].get(k, 0), b['paare'].get(k, 0)))
    for k in P[:int(sys.argv[3]) if len(sys.argv) > 3 else 14]: print('  %-55s %6d -> %6d' % (k, a['paare'].get(k, 0), b['paare'].get(k, 0)))
