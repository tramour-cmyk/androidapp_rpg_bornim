# paare.py <figur> <log1> <log2> …: Paare je Stand nebeneinander (durchΣ), größte Unterschiede zuerst
import sys, json, re
fig = sys.argv[1]; S = []
for f in sys.argv[2:]:
    for l in open(f, errors='ignore'):
        if l.startswith('PASSFIGURSUMME ' + fig + ' '):
            S.append(json.loads(l.split(' ', 2)[2])['paare'])
def kurz(k): return re.sub(r'(Female|Male)_Peasant_', 'P_', k).replace('Teil_', '').replace('Female_Regular_001', 'Kopf').replace('RegularMale_001', 'Kopf')
ks = sorted(set(k for s in S for k in s), key=lambda k: -max(abs(s.get(k, 0) - S[0].get(k, 0)) for s in S))
for k in ks[:int(__import__('os').environ.get('N', '14'))]:
    print('%-34s' % kurz(k) + ''.join('%7d' % s.get(k, 0) for s in S))
print('%-34s' % 'SUMME' + ''.join('%7d' % sum(s.values()) for s in S))
