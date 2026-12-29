#!/usr/bin/env python3
# Test zu pruefsatz.py: Skriptfehler im Protokoll von Godot machen den vollen Satz rot, in jeder Art von Zeile (eigene Einheit, Stufe
# „start“, Reihe, Nachlauf). Statt Godot läuft ein kleines Skript, das wie Godot ein Protokoll schreibt (user://logs oder --log-file).
# Aufruf: python3 tools/godot/pruefsatz_test.py
import os, re, shutil, subprocess, sys, tempfile

HIER = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/")

GODOT = r'''#!/bin/bash
# Ersatz: der Name des Tests sagt, was geschieht
log=; test=; vor=
for a in "$@"; do [ "$vor" = --log-file ] && log=$a; case $a in res://tests/*) test=${a#res://tests/};; esac; vor=$a; done
[ -n "$log" ] || log=$XDG_DATA_HOME/godot/app_userdata/Probe/logs/godot.log
echo "$test" >> "$GITHUB_WORKSPACE/starts.txt"
schreibe() { mkdir -p "$(dirname "$log")"; printf "$1" >> "$log"; }
case $test in stumm*) echo gut; exit 0;; esac
schreibe "Godot Engine\n"
case $test in
  fehler*|dreh_9*) schreibe "SCRIPT ERROR: Trying to assign value\n   at: _ready (res://skripte/probe.gd:91)\n";;
  erst*) [ "$(grep -c "^$test" "$GITHUB_WORKSPACE/starts.txt")" -gt 1 ] || schreibe "SCRIPT ERROR: Nur einmal\n   at: _ready (res://skripte/probe.gd:7)\n";;
  wackelt*) [ "$(grep -c "^$test" "$GITHUB_WORKSPACE/starts.txt")" -gt 1 ] || exit 1;;
  rot*) echo "FEHLER eins"; exit 1;;
esac
echo gut
'''

# Aufbau wie „Skripte pruefen“ in godot.yml
SCHRITT = r'''set +e
ROT=$GITHUB_WORKSPACE/rot.txt; : > $ROT; STUFE=start
trap 'z=$(sed -n "${LINENO}p" "$0"); t=$(echo "$z" | grep -oE "tests/[a-z0-9_]+\.gd" | head -1); echo "$STUFE ${t:-Zeile $LINENO}: ${z:0:160}" >> $ROT; echo "::error::918 rot ($STUFE) ${t:-Zeile $LINENO}"' ERR
cd godot
@start@
STUFE=test
NEBEN=$GITHUB_WORKSPACE/nebenher; mkdir -p $NEBEN; : > $NEBEN/pids
@satz@
# 909: auf die Messungen nebenher warten
@nachlauf@
# 918: Ende
@python@ @hier@/pruefsatz.py --meldend $ROT
if [ -s $ROT ]; then echo "ROT: $(wc -l < $ROT) Zeilen"; exit 1; fi
echo "ROT: keine"
'''


def zeile(test):
    return 'set -o pipefail; timeout 60 ~/godot/godot --headless --path . -s res://tests/%s.gd 2>&1 | grep -E "gut|FEHLER"   # Probe' % test


def bedingt(test, zweig):
    return ('if [[ "$GITHUB_REF_NAME" == %s ]]; then %s; else echo "PROBE aus (Teamzweig $GITHUB_REF_NAME, 1122)"; fi   # Probe'
            % (zweig, zeile(test).split('   #')[0]))


# Name, Stelle im Schritt, Zeile, Ende, Texte in der Ausgabe, Zeilen in rot.txt, Starts des Tests
FEHLER = ['1-mal SCRIPT ERROR: Trying to assign value', 'res://skripte/probe.gd:91']
FAELLE = [
    ('Einheit sauber', 'satz', zeile('sauber'), 0, ['ROT: keine'], 0, 1),
    ('Einheit mit Skriptfehler', 'satz', zeile('fehler'), 1, FEHLER + ['::error::918 rot (test) tests/fehler.gd'], 1, 1),
    ('Einheit ohne Protokoll', 'satz', zeile('stumm'), 1, ['Protokoll fehlt'], 1, 1),
    ('Einheit, Skriptfehler nur im ersten Lauf', 'satz', zeile('erst'), 1, ['Nur einmal', 'probe.gd:7'], 1, 1),
    ('Einheit rot ohne Skriptfehler, Wiederholung grün', 'satz', zeile('wackelt'), 0, ['WACKELIG wackelt', 'ROT: keine'], 0, 2),
    ('Einheit meldet nur', 'satz', zeile('dreh_9'), 0, FEHLER + ['MELDET tests/dreh_9.gd', 'ROT: keine'], 0, 1),
    ('nebenher mit Skriptfehler', 'satz', "nebenher fehler_n '%s'" % zeile('fehler_n').split('   #')[0], 1, FEHLER, 1, 1),
    ('Stufe start sauber', 'start', zeile('sauber'), 0, ['ROT: keine'], 0, 1),
    ('Stufe start mit Skriptfehler', 'start', zeile('fehler'), 1, FEHLER + ['::error::918 rot (start) tests/fehler.gd'], 1, 1),
    ('Nachlauf sauber', 'nachlauf', zeile('sauber'), 0, ['ROT: keine'], 0, 1),
    ('Nachlauf mit Skriptfehler', 'nachlauf', zeile('fehler'), 1, FEHLER + ['::error::918 rot (test) tests/fehler.gd'], 1, 1),
    ('Nachlauf ohne Protokoll', 'nachlauf', zeile('stumm'), 1, ['Protokoll fehlt'], 1, 1),
    ('Nachlauf meldet nur', 'nachlauf', zeile('dreh_9'), 0, FEHLER + ['MELDET tests/dreh_9.gd'], 0, 1),
    ('Nachlauf rot ohne Skriptfehler, nur eine Zeile', 'nachlauf', zeile('rot'), 1, ['FEHLER eins'], 1, 1),
    ('Zeile startet Godot auf diesem Zweig nicht', 'satz', bedingt('fehler', 'claude/build-*'), 0, ['PROBE aus (Teamzweig main', 'ROT: keine'], 0, 0),
    ('bedingte Zeile startet Godot, Skriptfehler', 'satz', bedingt('fehler', 'main'), 1, FEHLER, 1, 1),
    ('geduldete Zeile (|| true) bleibt geduldet', 'satz', zeile('fehler').split('   #')[0] + ' || true', 0, ['ROT: keine'], 0, 1),
]


def schritt(stelle, z):
    w = tempfile.mkdtemp(prefix='pruefsatztest-').replace('\\', '/')
    os.makedirs(w + '/godot'); os.makedirs(w + '/heim/godot')
    with open(w + '/heim/godot/godot', 'w', encoding='utf-8', newline='\n') as f:
        f.write(GODOT)
    os.chmod(w + '/heim/godot/godot', 0o755)
    s = SCHRITT.replace('@hier@', HIER).replace('@python@', '"%s"' % sys.executable.replace('\\', '/'))
    for k in ('start', 'satz', 'nachlauf'):
        s = s.replace('@%s@' % k, z if k == stelle else ':')
    with open(w + '/schritt.sh', 'w', encoding='utf-8', newline='\n') as f:
        f.write(s)
    env = dict(os.environ, HOME=w + '/heim', GITHUB_WORKSPACE=w, XDG_DATA_HOME=w + '/daten', GITHUB_REF_NAME='main', PRUEFSATZ='1',
               PYTHONUTF8='1', TEIL='', TEILE='1')
    r = subprocess.run([sys.executable, HIER + '/pruefsatz.py', w + '/schritt.sh'], cwd=w, env=env, stdout=subprocess.PIPE,
                       stderr=subprocess.STDOUT, text=True, encoding='utf-8', errors='replace', timeout=120)
    lies = lambda n: open(w + n, encoding='utf-8').read().splitlines() if os.path.exists(w + n) else []
    starts = len(lies('/starts.txt'))
    rote = len(re.findall(r'::error::918 rot', r.stdout))
    shutil.rmtree(w, ignore_errors=True)
    return r.returncode, r.stdout, rote, starts


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    fehler = 0
    for was, stelle, z, soll, texte, rot, starts in FAELLE:
        ende, aus, rote, gestartet = schritt(stelle, z)
        fehlt = [t for t in texte if t not in aus]
        meldend = 'meldet nur' in was   # rot genannt, dann von --meldend herausgenommen
        if ende == soll and not fehlt and rote == (1 if meldend else rot) and gestartet == starts:
            print('gut   ', was)
        else:
            fehler += 1
            print('FEHLER %s: Ende %s statt %s, rote Zeilen %d, Starts %d statt %d, fehlt %s\n%s' %
                  (was, ende, soll, rote, gestartet, starts, fehlt, aus))
    print('PRUEFSATZTEST %d Fehler' % fehler)
    sys.exit(1 if fehler else 0)


if __name__ == '__main__':
    main()
