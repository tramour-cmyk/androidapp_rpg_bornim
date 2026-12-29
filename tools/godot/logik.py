#!/usr/bin/env python3
# 882.2 (Umzug BRS Schritt 8): Kerntest = Godot-Logiksatz, ohne Kaufmodelle, am Rechner unter 2 Minuten (4 Kerne).
# Aufruf über tools/t logik [Muster]. Liste: godot/tests/logik.txt (eine Testdatei je Zeile, # Kommentar). Jede Zeile läuft mit
# genau dem Befehl und Prüfkriterium aus godot.yml „Skripte pruefen“ (eine Quelle; Zeilen mit „|| true“ sperren dort nicht und
# gehören nicht in die Liste). Vorher wie auf dem Bauserver „Karten und Texte“ und „Klang“, Import nur, wenn sich unter godot/
# etwas geändert hat. Jeder Test bekommt ein eigenes user:// (XDG_DATA_HOME), darum laufen sie nebeneinander.
# Der Rest (Messungen mit Kaufmodellen, Bilder, Filme) bleibt in godot.yml und 918.
import glob, os, re, shutil, signal, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
G = os.path.join(REPO, 'godot')
LISTE = os.path.join(G, 'tests', 'logik.txt')
GODOT = os.path.expanduser('~/godot/godot')
ZEIT = 120  # je Test höchstens (die langsamsten der Liste brauchen etwa 40 s)
EINZELN = {'ansage_946', 'dreh_2065', 'brs_kampf_478'}  # Langläufer einzeln (volle CPU, Grenzen unverändert)


def liste():
    return [z.split('#')[0].strip() for z in open(LISTE, encoding='utf-8') if z.split('#')[0].strip()]


def namen_und_meldende():
    """Zeile „meldet name“: läuft mit, wird bei Rot genannt, macht den Kerntest nicht rot (Chef 09.12., 09:06; PROJEKTPLAN 2.3,
    „Welche Tests main sperren“)."""
    namen, meldend = [], set()
    for z in liste():
        t = z.split()
        if t[0] == 'meldet' and len(t) == 2:
            meldend.add(t[1]); z = t[1]
        namen.append(z)
    return namen, meldend


def zeilen():
    """Befehl je Testdatei aus godot.yml „Skripte pruefen“; nebenher-Zeilen ausgepackt."""
    import yaml   # erst hier: pruefsatz.py nimmt skriptfehler() und braucht kein yaml
    st = yaml.safe_load(open(os.path.join(REPO, '.github/workflows/godot.yml'), encoding='utf-8'))['jobs']['apk']['steps']
    run = [s for s in st if s.get('name') == 'Skripte pruefen'][0]['run']
    aus = {}
    for z in run.splitlines():
        m = re.search(r'res://tests/([a-z0-9_]+)\.gd', z)
        if not m or '|| true' in z or m.group(1) in aus:
            continue
        n = re.match(r"nebenher \S+ '(.*)'\s*(#.*)?$", z)
        aus[m.group(1)] = n.group(1) if n else z
    return aus


def vorbereiten():
    r = subprocess.run([sys.executable, os.path.join(REPO, 'tools/godot/bau_am_rechner.py'), 'Karten und Texte', 'Klang'],
                       cwd=REPO, capture_output=True, text=True)
    if r.returncode:
        sys.exit('LOGIK: Vorbereitung rot (bau_am_rechner.py „Karten und Texte“, „Klang“)\n' + (r.stdout + r.stderr)[-1500:])
    marke = os.path.join(G, '.godot', 'logik-import')
    if os.path.exists(marke):
        neu = subprocess.run([shutil.which('find') or 'find', G, '-path', os.path.join(G, '.godot'), '-prune', '-o', '-newer', marke, '-type', 'f',
                              '-not', '-name', '*.log', '-print', '-quit'], capture_output=True, text=True).stdout.strip()
        if not neu:
            return
    r = subprocess.run([GODOT, '--headless', '--import', '--path', G], capture_output=True, text=True, timeout=600)
    open(marke, 'w').close()


def zeit(befehl):
    """1335 (wolf_mess_438 mit Kaufmodellen am Rechner 130–240 s, im Kerntest nach 120 s „Zeit“, allein wieder): je Test die Zeit,
    die ihm godot.yml gibt (timeout im Befehl), mindestens ZEIT; ohne Kaufmodelle enden solche Messungen sofort."""
    m = re.findall(r"\btimeout (\d+)", befehl)
    return max([ZEIT] + [int(x) for x in m])


def skriptfehler(d, rc, out):
    """Bello 29.12.: Godot endet auch nach einem Skriptfehler mit 0, und die Testzeilen filtern ihn oft weg. Er steht aber im Protokoll,
    das Godot je Lauf nach user://logs schreibt (project.godot, file_logging). Gibt je Stelle Anzahl, Meldung und Aufrufkette; leer
    heißt sauber. Fehlt das Protokoll nach grünem Ende, ist das auch ein Befund, sonst würde die Prüfung unbemerkt blind;
    außer die Zeile in godot.yml startet Godot auf diesem Zweig gar nicht und sagt das („aus (Teamzweig …)“, pruefliste_1020)."""
    protokolle = glob.glob(os.path.join(d, '**', 'logs', '*.log'), recursive=True)
    if not protokolle:
        return ['Protokoll fehlt (user://logs): Skriptfehler nicht prüfbar'] if rc == 0 and 'aus (Teamzweig' not in out else []
    funde = {}
    for p in protokolle:
        z = open(p, encoding='utf-8', errors='replace').read().splitlines()
        for i, kopf in enumerate(z):
            if not re.match(r'(USER )?SCRIPT ERROR:', kopf):
                continue
            kette = []
            for w in z[i + 1:]:
                if not w.startswith('   '):
                    break
                kette.append(w)
            funde.setdefault('\n'.join([kopf] + kette), []).append(p)
    return ['%d-mal %s' % (len(v), k) for k, v in funde.items()]


PROTOKOLL = {}   # Test -> letzte Zeilen des Godot-Protokolls seines letzten Laufs mit Exit ungleich 0


def protokoll_ende(d, zeilen=15):
    """Letzte Zeilen des Protokolls unter user://logs: die Testzeile filtert mit grep, ein früh abgebrochener Lauf sagt sonst nichts."""
    aus = []
    for p in glob.glob(os.path.join(d, '**', 'logs', '*.log'), recursive=True):
        aus += open(p, encoding='utf-8', errors='replace').read().strip().splitlines()[-zeilen:]
    return aus


def lauf(name, befehl, ablage):
    d = tempfile.mkdtemp(prefix='logik-')
    # user:// liegt am Windows-Rechner unter APPDATA. KERNTEST: Tests, die gebaute Modelle brauchen, dürfen nur hier überspringen
    # (verpasst_ansage, urteil_leiste); am Bauserver nach dem Bau ist das Fehlen ein Fehler
    env = dict(os.environ, XDG_DATA_HOME=d, APPDATA=d, GITHUB_WORKSPACE=ablage, KERNTEST='1')
    t = time.time()
    p = subprocess.Popen(['bash', '-c', 'set -o pipefail; ' + befehl], cwd=G, env=env, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, encoding='utf-8', errors='replace', start_new_session=True)
    try:
        out, _ = p.communicate(timeout=zeit(befehl)); rc = p.returncode
    except subprocess.TimeoutExpired:
        if os.name == 'nt':   # Windows-Rechner: keine Prozessgruppen. taskkill trifft die Git-Shell, ihre Kinder halten die Leitung
            subprocess.run(['taskkill', '/F', '/T', '/PID', str(p.pid)], capture_output=True)   # offen, bis ihr eigenes timeout sie beendet
            try:
                out, _ = p.communicate(timeout=5)
            except subprocess.TimeoutExpired:
                out = ''
        else:
            os.killpg(p.pid, signal.SIGKILL); out, _ = p.communicate()
        rc = 'Zeit'
    befund = skriptfehler(d, rc, out)
    if rc != 0:
        PROTOKOLL[name] = protokoll_ende(d)
    shutil.rmtree(d, ignore_errors=True)
    return name, 'Skriptfehler' if rc == 0 and befund else rc, time.time() - t, out, befund


# Bello 25.12.: die erzeugten Seiten unter docs/ müssen zu ihrer Quelle passen (dieselben Aufrufe wie godot.yml „Daten pruefen“)
LISTEN = (['tools/gegenstaende.py', '--pruefen'], ['tools/regelwerte.py', '--pruefen'],
          ['tools/figuren.py', '--pruefen', 'docs/LISTE-FIGUREN.md'], ['tools/inhalt.py'])


def listen():
    rot = []
    for b in LISTEN:
        r = subprocess.run([sys.executable] + b, cwd=REPO, capture_output=True, text=True, encoding='utf-8', errors='replace')
        if r.returncode != 0:
            rot.append('%s (Exit %s): %s' % (' '.join(b), r.returncode, (r.stdout + r.stderr).strip().splitlines()[-1:] or ''))
    if rot:
        sys.exit('LOGIK: erzeugte Liste passt nicht zur Quelle, neu erzeugen und mit committen:\n    ' + '\n    '.join(rot))


def main():
    for s in (sys.stdout, sys.stderr):
        s.reconfigure(encoding='utf-8')   # am Windows-Rechner sonst cp1252 (Umlaute der Meldungen)
    if not os.path.isfile(GODOT):
        sys.exit('LOGIK: Godot fehlt (~/godot/godot); tools/setup-session.sh holt es')
    muster = sys.argv[1] if len(sys.argv) > 1 else ''
    alle, meldend = namen_und_meldende()
    namen = [n for n in alle if muster in n]
    befehle = zeilen()
    # 1557 (Läufe 537, 539: einschlag_6011 rot nach 0 s, die Testdatei war mit 601.1 zurückgenommen, die Zeile in godot.yml nicht):
    # jeder Test, den der Prüfschritt ruft, muss als Datei da sein
    weg = sorted(n for n in befehle if not os.path.isfile(os.path.join(G, 'tests', n + '.gd')))
    if weg:
        sys.exit('LOGIK: godot.yml „Skripte pruefen“ ruft Tests ohne Datei (zurückgenommen? Zeile mit entfernen): '
                 + ', '.join(weg))
    fehlt = [n for n in namen if n not in befehle]
    if fehlt:
        sys.exit('LOGIK: nicht (sperrend) im Prüfschritt von godot.yml: ' + ', '.join(fehlt))
    if not namen:
        sys.exit('LOGIK: kein Test passt zu „%s“' % muster)
    if not muster:
        listen()
    t0 = time.time()
    vorbereiten()
    vor = set(os.listdir(G))
    ablage = tempfile.mkdtemp(prefix='logik-ablage-')
    parallel = [n for n in namen if n not in EINZELN]
    einzeln = [n for n in namen if n in EINZELN]
    with ThreadPoolExecutor(os.cpu_count() or 2) as ex:
        res = list(ex.map(lambda n: lauf(n, befehle[n], ablage), parallel))
    # Unter Last nebeneinander kann ein zeitkritischer Test kippen (13.11.: eingebung_840 zweimal im ersten Lauf nach dem
    # Klonen); rote einmal allein wiederholen, grün allein heißt „wackelig“ (genannt, nicht rot; auf dem Bauserver laufen sie einzeln)
    rot = []
    for r in res:
        if r[1] == 0:
            continue
        if r[4]:   # ein Skriptfehler bleibt rot, auch wenn die Wiederholung sauber liefe
            rot.append(r)
            continue
        erst = PROTOKOLL.get(r[0], [])   # vor der Wiederholung sichern
        r2 = lauf(r[0], befehle[r[0]], ablage)
        if r2[1] == 0:
            print('WACKELIG %s (nebeneinander Exit %s, allein grün)' % (r[0], r[1]))
            # Bello 29.12. (spinne_biss): ohne die Ausgabe des roten Laufs war die Ursache nicht mehr zu finden
            z = r[3].strip().splitlines()
            print('    erster Lauf, %.0f s, Testzeilen %d:' % (r[2], len(z)))
            print('\n'.join('    ' + x for x in [x for x in z[:-12] if 'FALSCH' in x or 'FEHLER' in x][:20] + z[-12:]))
            print('    Godot-Protokoll, Ende:')
            print('\n'.join('    ' + x for x in erst or ['(keins)']))
        else:
            rot.append(r2)
    einzeln_res = [lauf(n, befehle[n], ablage) for n in einzeln]
    rot.extend(r for r in einzeln_res if r[1] != 0)
    for f in set(os.listdir(G)) - vor:  # Protokolle der Testzeilen (tee x.log) nicht im Arbeitsordner lassen
        if f.endswith('.log'):
            os.remove(os.path.join(G, f))
    shutil.rmtree(ablage, ignore_errors=True)
    gemeldet = [r for r in rot if r[0] in meldend]
    rot = [r for r in rot if r[0] not in meldend]
    for name, rc, s, out, befund in gemeldet + rot:
        print('%s %s (Exit %s, %.0f s):' % ('MELDET' if name in meldend else 'ROT', name, rc, s))
        # Bello 28.12. (Lauf 52351459210): die rote Zeile stand vor den letzten zwölf und fehlte; Zeilen mit FEHLER immer nennen
        zeilen_aus = out.strip().splitlines()
        print('\n'.join('    ' + z for z in [z for z in zeilen_aus[:-12] if 'FEHLER' in z or 'SCRIPT ERROR' in z][:20] + zeilen_aus[-12:]))
        print(''.join('    ' + z + '\n' for b in befund for z in b.splitlines()), end='')
    gesamt = len(res) + len(einzeln_res)
    print('LOGIK %d gut, %d rot, %d meldend rot (%.0f s)' % (gesamt - len(rot) - len(gemeldet), len(rot), len(gemeldet),
                                                          time.time() - t0))
    sys.exit(1 if rot else 0)


if __name__ == '__main__':
    main()
