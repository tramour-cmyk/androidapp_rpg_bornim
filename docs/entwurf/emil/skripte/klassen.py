# klassen.py <figur> <log> …: Durchstiche je Stückpaar (ungeordnet) und Anteil
import sys, json, re
fig = sys.argv[1]
def kl(n):
    if 'Peasant' in n: return 'Hemd/Hose'
    if 'KETTE' in n or 'Kleid_CHEST' in n: return 'Kette'
    if 'UMHANG' in n or 'CLOAK' in n: return 'Umhang'
    if 'HOOD' in n: return 'Kapuze'
    if 'Regular' in n or 'Leib' in n: return 'Haut'
    if 'Kleid_LEGS' in n: return 'Hose'
    return 'Stiefel' if 'Feet' in n or 'Boots' in n else n
T = []
for f in sys.argv[2:]:
    for l in open(f, errors='ignore'):
        if l.startswith('PASSFIGURSUMME ' + fig + ' '):
            d = {}
            for k, v in json.loads(l.split(' ', 2)[2])['paare'].items():
                a, b = [kl(x) for x in k.split(' > ')]
                key = ' × '.join(sorted([a, b])); d[key] = d.get(key, 0) + v
            T.append(d)
ks = sorted(set(k for d in T for k in d), key=lambda k: -max(d.get(k, 0) for d in T))
for k in ks: print('%-24s' % k + ''.join('%7d %3d%%' % (d.get(k, 0), round(100 * d.get(k, 0) / max(sum(d.values()), 1))) for d in T))
print('%-24s' % 'SUMME' + ''.join('%7d     ' % sum(d.values()) for d in T))
