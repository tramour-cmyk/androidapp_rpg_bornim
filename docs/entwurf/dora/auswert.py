#!/usr/bin/env python3
# Dora 13.12.: Auswertung der Messläufe (passform_mess.gd) je Stand: python3 auswert.py <logordner> [<logordner> …]
# Je Figur: durchΣ (43 Bewegungen), davon ohne Rennen und nur Rennen, Kette/Kleid durch Umhang, tiefer Σ, Zug max, Rückenschild
# (größte Zahl Ecken im Schild und Tiefe; Rennen getrennt).
import json, sys, glob, re, os

def lies(d):
    aus = {}
    for f in sorted(glob.glob(os.path.join(d, '*.log'))):
        herk = os.path.basename(f).split('_')[0]
        for l in open(f, errors='ignore'):
            if l.startswith('PASS ') and ': durch' in l:
                m = re.match(r'PASS (\S+) (\S+): durch (\d+), tiefer (\d+)', l)
                fig, bew, du, ti = m.group(1), m.group(2), int(m.group(3)), int(m.group(4))
                e = aus.setdefault((herk, fig), {'bew': {}, 'schild': {}})
                e['bew'][bew] = (du, ti)
                s = re.search(r'RueckenSchild\S* innen (\d+) tief ([\d.]+) cm', l)
                if s: e['schild'][bew] = (int(s.group(1)), float(s.group(2)))
            elif l.startswith('PASSFIGURSUMME '):
                _, fig, js = l.split(' ', 2)
                aus.setdefault((herk, fig), {'bew': {}, 'schild': {}})['summe'] = json.loads(js)
    return aus

def zeile(e):
    s = e.get('summe', {})
    b = e['bew']
    renn = sum(v[0] for k, v in b.items() if k.startswith('Rennen'))
    ohne = sum(v[0] for k, v in b.items() if not k.startswith('Rennen'))
    um = sum(n for k, n in s.get('paare', {}).items() if re.search(r'(KETTE|Kleid_CHEST)', k.split(' > ')[0]) and re.search(r'(UMHANG|CLOAK)', k.split(' > ')[1]))
    sch = e['schild']
    sr = max([v for k, v in sch.items() if k.startswith('Rennen')] or [(0, 0.0)])
    so = max([v for k, v in sch.items() if not k.startswith('Rennen')] or [(0, 0.0)])
    return {'durch': s.get('durch_sum', ohne + renn), 'ohne_rennen': ohne, 'rennen': renn, 'kette_umhang': um,
            'tiefer': sum(v[1] for v in b.values()), 'zug': s.get('zug_max', 0), 'bew': len(b),
            'schild_rennen': sr, 'schild_sonst': so}

if __name__ == '__main__':
    stände = [lies(d) for d in sys.argv[1:]]
    namen = [os.path.basename(d.rstrip('/')) for d in sys.argv[1:]]
    alle = sorted(set(k for s in stände for k in s))
    print('%-30s' % 'Figur' + ''.join(' | %-44s' % n for n in namen))
    print('%-30s' % '' + ''.join(' | %6s %6s %6s %6s %6s %s' % ('durch', 'oRenn', 'Renn', 'KetUm', 'tiefer', 'Schild R/sonst') for _ in namen))
    for k in alle:
        z = '%-30s' % (k[0] + ':' + k[1])
        for s in stände:
            if k not in s: z += ' | %-44s' % '-'; continue
            r = zeile(s[k])
            z += ' | %6d %6d %6d %6d %6d %d/%.1f %d/%.1f' % (r['durch'], r['ohne_rennen'], r['rennen'], r['kette_umhang'], r['tiefer'],
                                                   r['schild_rennen'][0], r['schild_rennen'][1], r['schild_sonst'][0], r['schild_sonst'][1])
        print(z)
    if os.environ.get('JSON'):
        json.dump({n: {'%s:%s' % k: zeile(v) for k, v in s.items()} for n, s in zip(namen, stände)}, open(os.environ['JSON'], 'w'))
