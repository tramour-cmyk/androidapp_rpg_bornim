#!/usr/bin/env python3
# Test zu logik.py: Skriptfehler im Protokoll von Godot machen den Kerntest rot. Ohne Godot: die Testzeilen sind kleine Befehle,
# die das Protokoll schreiben, wie Godot es unter user://logs tut. Aufruf: python3 tools/godot/logik_test.py
import contextlib, io, os, shutil, sys, tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import logik

LOG = 'P="$XDG_DATA_HOME/godot/app_userdata/Probe/logs"; mkdir -p "$P"; '
FEHLER = (r'printf "SCRIPT ERROR: Trying to assign value\n   at: _ready (res://skripte/probe.gd:91)\n'
          r'   GDScript backtrace (most recent call first):\n       [0] _ready (res://skripte/probe.gd:91)\n" >> "$P/godot.log"; ')
SAUBER = 'echo "Godot Engine" >> "$P/godot.log"; '
ERST = 'M="$GITHUB_WORKSPACE/%s"; if [ ! -e "$M" ]; then touch "$M"; %s fi; '   # nur beim ersten Lauf, nicht bei der Wiederholung

FAELLE = [
    # Name, Zeile der Liste, Befehl, Ende des Kerntests, Texte in der Ausgabe
    ('sauber', 'sauber', LOG + SAUBER + 'echo gut', 0, ['LOGIK 1 gut, 0 rot, 0 meldend rot']),
    ('Skriptfehler, Test endet mit 0', 'fehler', LOG + SAUBER + FEHLER + FEHLER + 'echo gut', 1,
     ['ROT fehler', '2-mal SCRIPT ERROR: Trying to assign value', 'res://skripte/probe.gd:91', 'LOGIK 0 gut, 1 rot']),
    ('Protokoll fehlt', 'ohne', 'echo gut', 1, ['ROT ohne', 'Protokoll fehlt', 'LOGIK 0 gut, 1 rot']),
    ('Zeile startet Godot auf diesem Zweig nicht', 'aus', 'echo "PRUEFLISTE1020 aus (Teamzweig main, 1122)"', 0, ['LOGIK 1 gut, 0 rot']),
    ('meldet nur', 'meldet fehler', LOG + FEHLER + 'echo gut', 0, ['MELDET fehler', 'probe.gd:91', 'LOGIK 0 gut, 0 rot, 1 meldend rot']),
    ('Skriptfehler nur im ersten Lauf', 'erst', LOG + SAUBER + ERST % ('a', FEHLER) + 'echo gut', 1, ['ROT erst', 'probe.gd:91']),
    ('erster Lauf rot mit Skriptfehler, zweiter grün', 'erstrot', LOG + SAUBER + ERST % ('b', FEHLER + 'exit 1;') + 'echo gut', 1,
     ['ROT erstrot', 'probe.gd:91']),
    ('erster Lauf rot ohne Skriptfehler, zweiter grün', 'wackelt', LOG + SAUBER + ERST % ('c', 'exit 1;') + 'echo gut', 0,
     ['WACKELIG wackelt', 'LOGIK 1 gut, 0 rot']),
    ('rot ohne Skriptfehler', 'rot', LOG + SAUBER + 'echo "FEHLER eins"; exit 1', 1, ['ROT rot (Exit 1', 'FEHLER eins']),
    ('Langläufer einzeln', 'ansage_946', LOG + FEHLER + 'echo gut', 1, ['ROT ansage_946', 'probe.gd:91']),
]


def kerntest(zeile, befehl):
    """logik.main() mit einer einzigen Testzeile; gibt Ende und Ausgabe zurück."""
    name = zeile.split()[-1]
    g = tempfile.mkdtemp(prefix='logiktest-')
    os.mkdir(os.path.join(g, 'tests'))
    open(os.path.join(g, 'tests', name + '.gd'), 'w').close()
    logik.G, logik.GODOT = g, os.path.join(g, 'tests', name + '.gd')
    logik.liste, logik.zeilen = lambda: [zeile], lambda: {name: befehl}
    logik.listen = logik.vorbereiten = lambda: None
    aus = io.TextIOWrapper(io.BytesIO(), encoding='utf-8')
    argv, sys.argv = sys.argv, ['logik.py']
    ende = 0
    try:
        with contextlib.redirect_stdout(aus):
            logik.main()
    except SystemExit as e:
        ende = e.code or 0
    finally:
        sys.argv = argv
        shutil.rmtree(g, ignore_errors=True)
    aus.flush()
    return ende, aus.buffer.getvalue().decode('utf-8')


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    rot = 0
    for was, zeile, befehl, soll, texte in FAELLE:
        ende, aus = kerntest(zeile, befehl)
        fehlt = [t for t in texte if t not in aus]
        if ende == soll and not fehlt:
            print('gut   ', was)
        else:
            rot += 1
            print('FEHLER %s: Ende %s statt %s, fehlt %s\n%s' % (was, ende, soll, fehlt, aus))
    print('LOGIKTEST %d Fehler' % rot)
    sys.exit(1 if rot else 0)


if __name__ == '__main__':
    main()
