# Auswertung der Ausgangsmatrix (passform_mess.gd, alle Figuren): je Tracht/Volk/G durch und tiefer fuer schlank, normal, kraeftig,
# dazu je Paar der Zuwachs kraeftig gegen normal, summiert ueber alle Figuren. Aufruf: python3 matrix.py <ordner>
import sys, json, glob, os, re, collections
O = sys.argv[1]; Z = collections.Counter(); S = collections.Counter(); N = collections.Counter(); tot = collections.Counter()
def kurz(k): return re.sub(r'(Fe)?[Mm]ale_|_00\d|_\d$', '', k)
for p in sorted(glob.glob(O + '/*_*_*.txt')):
    F = {}
    for z in open(p, errors='replace'):
        if z.startswith('PASSFIGURSUMME '):
            t = z.split(' ', 2); F[t[1].rsplit('_', 1)[1]] = json.loads(t[2])
    if len(F) < 3: print(os.path.basename(p), 'UNVOLLSTAENDIG', list(F)); continue
    s, n, k = F['schlank'], F['normal'], F['kraeftig']
    print('%-26s durch %5d %5d %5d   tiefer %6d %6d %6d' % (os.path.basename(p)[:-4], s['durch_sum'], n['durch_sum'], k['durch_sum'], s['tief_sum'], n['tief_sum'], k['tief_sum']))
    for a, d in (('schlank', s), ('normal', n), ('kraeftig', k)): tot[a] += d['durch_sum']; tot[a + '_t'] += d['tief_sum']
    for q in set(n['paare']) | set(k['paare']) | set(s['paare']):
        Z[kurz(q)] += k['paare'].get(q, 0) - n['paare'].get(q, 0); S[kurz(q)] += s['paare'].get(q, 0) - n['paare'].get(q, 0); N[kurz(q)] += n['paare'].get(q, 0)
print('SUMME', dict(tot))
print('Paare: normal | kraeftig minus normal | schlank minus normal')
for q, v in sorted(N.items(), key=lambda x: -x[1])[:22]: print('  %-42s %6d %+6d %+6d' % (q, v, Z[q], S[q]))
