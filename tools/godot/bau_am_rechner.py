#!/usr/bin/env python3
# 562 (Jerry 08.11.): baut am Rechner, was der Bauserver (godot.yml) vor den Prüfschritten baut, mit den Kaufmodellen, damit
# Messungen wie wolf_mess_438, groesse_587, wenden_560 ohne Bauserverlauf laufen (Prüftreppe 1; kein Probelauf, kein Bild).
# Vorher einmal: add_repo bornim-kaufmodelle, nach /home/user/bornim-kaufmodelle klonen (die Anhänge holt dieses Skript),
# Blender als Modul legt umgebung() selbst an (2151): uv venv -p 3.13 ~/bl, bpy==5.2.3 numpy pillow, Verweis bl im Repo (ignoriert).
# Aufruf im Repo: python3 tools/godot/bau_am_rechner.py [--laden] [--cache] [Schritt-Anfang …]
#   ohne Schritte: Karten und Texte, private Schritte aus godot.yml (1970), CC0, Modelle, Held je Klasse, Kampfort (am Rechner mit 4 Kernen etwa 35 Minuten)
#   --cache (854): ohne Schritte erst Karten und Texte, die privaten Schritte (1970), dann je Block (figur, dorf, klassen, leute, kampf) die gebauten Modelle aus dem
#   Kaufrepo (kauf_cache.py, wenige Minuten); nur was fehlt --laden und Bau, danach ablegen, damit die nächste Sitzung nicht bei Null
#   anfängt
#   danach importiert es selbst (2206: Klassen der Fremd-Addons); dann die Tests wie im Prüfschritt
# Rohdateien bleiben in /home/user/bornim-kaufmodelle (nie in dieses Repo); godot/daten und godot/kampf/daten sind ignoriert.
import json, os, re, shutil, subprocess, sys, tempfile, urllib.request
import yaml

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAUF = os.environ.get('KAUF', '/home/user/bornim-kaufmodelle')
RT = os.environ.get('RUNNER_TEMP', '/home/user/rt')
# 854 (Tom 10.11., 14:55): „Leute bauen“ wie auf dem Bauserver vor „Kampfort bauen“ (daten/leute, daten/waffen; Kampfort liest
# daten/waffen, die Kaufschilde ersetzen dort shield und round_shield)
# 1970 (Emil 22.11. zu 1566: Bilder am Rechner zeigten still unser Wasser statt R10): eine Regel für alle privaten Schritte
# aus godot.yml („… privat)“: Gras-Kit, Effekte, Beams, Geschosse, Pfeil, Wasser …), in der Reihenfolge des Bauservers. Ausgelassen
# nur „Gekaufte Modelle (privat)“: das ist kauf_laden.sh mit gh, am Rechner laden() (--laden)
def privat():
    steps = yaml.safe_load(open(os.path.join(REPO, '.github/workflows/godot.yml'), encoding='utf-8'))['jobs']['apk']['steps']
    return [s['name'] for s in steps if 'privat' in s.get('name', '') and 'kauf_laden.sh' not in s.get('run', '')]

SCHRITTE = ['Karten und Texte'] + privat() + ['CC0-Pakete', 'Modelle bauen', 'Held je Klasse', 'Leute bauen', 'Kampfort bauen',
            'Held in den Kampfort']   # 1114

def laden():
    # Anhänge der Version stufe1 über die API (der Zugang kommt vom Proxy der Sitzung), dann entpacken wie kauf_laden.sh
    # Cäsar 12.12.: dazu die festen CC0-Pakete (Version cc0), die der Schritt „CC0-Pakete“ mit CC0_FEST auspackt
    for tag in ('stufe1', 'cc0'):
        _anhaenge(tag)
    # kauf_laden.sh entpackt nur (ohne gh: ein stilles gh im PATH, das keine Versionen meldet). Nur einmal: ein zweiter Lauf packt
    # auch die Zips in den ausgepackten Ordnern aus (Universal.Base.Characters.Source/Engine Projects/Godot), dann findet
    # held_klassen.py dort Haare ohne Bilder (ZeroDivisionError in bildfarbe)
    marke = os.path.join(KAUF, 'anhang', '.entpackt')
    if os.path.exists(marke):
        return
    leer = tempfile.mkdtemp()
    with open(os.path.join(leer, 'gh'), 'w') as f: f.write('#!/bin/sh\nexit 0\n')
    os.chmod(os.path.join(leer, 'gh'), 0o755)
    env = dict(os.environ, PATH=leer + ':' + os.environ['PATH'], GH_TOKEN='nur-entpacken')
    subprocess.run(['bash', 'tools/blender348/kauf_laden.sh', KAUF], cwd=REPO, env=env, check=True, stdout=subprocess.DEVNULL)
    open(marke, 'w').close()

def _anhaenge(tag):
    api = 'https://api.github.com/repos/tramour-cmyk/bornim-kaufmodelle/releases/tags/' + tag
    rel = json.load(urllib.request.urlopen(api))
    ziel = os.path.join(KAUF, 'anhang', tag); os.makedirs(ziel, exist_ok=True)
    for a in rel['assets']:
        p = os.path.join(ziel, a['name'])
        if os.path.exists(p) and os.path.getsize(p) == a['size']:
            continue
        for versuch in range(3):
            r = subprocess.run(['curl', '-sSL', '-o', p + '.part', '-H', 'Accept: application/octet-stream', a['url']])
            if r.returncode == 0 and os.path.getsize(p + '.part') == a['size']:
                os.replace(p + '.part', p); print('geladen', a['name'], flush=True); break
        else:
            print('FEHLT', a['name'], flush=True)

# 2151 (Fund Kampf 709, 30.11., 22:15: frische Sitzung, „bl/bin/python: No such file“): wie godot.yml „Blender als Python-Modul“
# (apt-Bibliotheken, bpy==5.2.3 numpy pillow, Python 3.13); am Rechner mit uv unter ~/bl (tools/pruef348/rechner.sh), Verweis bl im Repo
BIBLIOTHEKEN = {'libxi6': 'libXi.so.6', 'libxxf86vm1': 'libXxf86vm.so.1', 'libxfixes3': 'libXfixes.so.3', 'libxrender1': 'libXrender.so.1',
                'libgl1': 'libGL.so.1', 'libsm6': 'libSM.so.6', 'libxkbcommon0': 'libxkbcommon.so.0'}

def fehlende_bibliotheken():
    for lc in ('ldconfig', '/sbin/ldconfig'):
        try:
            da = subprocess.run([lc, '-p'], capture_output=True, text=True, check=True).stdout
            return [p for p, so in BIBLIOTHEKEN.items() if so not in da]
        except (OSError, subprocess.CalledProcessError):
            pass
    sys.exit('Blender-Umgebung: ldconfig fehlt, Bibliotheken nicht prüfbar (2151)')

def umgebung():
    bl = os.path.join(REPO, 'bl'); heim = os.path.join(os.path.expanduser('~'), 'bl'); py = os.path.join(heim, 'bin', 'python')
    if os.access(os.path.join(bl, 'bin', 'python'), os.X_OK):
        return
    if os.path.lexists(bl) and not os.path.islink(bl):
        sys.exit('Blender-Umgebung: %s ist da, aber ohne bin/python; von Hand prüfen (2151)' % bl)
    fehlt = fehlende_bibliotheken()
    if fehlt:
        sys.exit('Blender-Umgebung: Bibliotheken fehlen; erst: sudo apt-get install -y %s (2151)' % ' '.join(fehlt))
    if not os.access(py, os.X_OK):
        uv = shutil.which('uv') or os.path.expanduser('~/.local/bin/uv')
        if not os.access(uv, os.X_OK):
            sys.exit('Blender-Umgebung: uv fehlt (2151)')
        print('== UMGEBUNG Blender als Python-Modul unter', heim, flush=True)
        for a in (['venv', '-p', '3.13', heim], ['pip', 'install', '-p', py, 'bpy==5.2.3', 'numpy==2.5.5', 'pillow==13.0.0']):
            r = subprocess.run([uv] + a)
            if r.returncode:
                sys.exit('Blender-Umgebung: uv %s endet mit %d (2151)' % (' '.join(a), r.returncode))
    if os.path.islink(bl):
        os.remove(bl)
    os.symlink(heim, bl)

def schritte(namen):
    job = yaml.safe_load(open(os.path.join(REPO, '.github/workflows/godot.yml'), encoding='utf-8'))['jobs']['apk']
    steps = job['steps']
    env = dict(os.environ, RUNNER_TEMP=RT, GITHUB_WORKSPACE=REPO, KAUF=KAUF, GITHUB_ENV=os.devnull, GODOT='4.7.2')
    # Cäsar 13.12.: Rechenkerne wie auf dem Bauserver (OPENBLAS_* im Job apk), sonst baut der Held je Klasse am Rechner anders
    env.update({k: str(v) for k, v in (job.get('env') or {}).items() if k.startswith('OPENBLAS_')})
    os.makedirs(RT, exist_ok=True)
    for n in namen:
        st = [s for s in steps if s.get('name', '').startswith(n)]
        if not st:
            sys.exit('kein Schritt ' + n)
        if 'verschluessel' in st[0]['name'].lower():
            sys.exit('nicht am Rechner: ' + st[0]['name'] + ' (setzt einen Schlüssel in schluessel.gd und verschlüsselt die Daten)')
        print('== SCHRITT', st[0]['name'], flush=True)
        # 778: Ausdrücke des Bauservers (${{ github.event.inputs.kampf }} …) gibt es am Rechner nicht; leer wie ein Lauf ohne Eingaben
        run = re.sub(r'\$\{\{[^}]*\}\}', '', st[0]['run'])
        if 'bl/bin/python' in run:
            umgebung()
        r = subprocess.run(['bash', '-e', '-c', run], cwd=REPO, env=env)
        print('== ENDE', st[0]['name'], r.returncode, flush=True)
        if r.returncode:
            sys.exit(r.returncode)

def cache(mit_laden):
    # 854 Kennung je Block: wie godot.yml; pruefen setzt KAUF_<BLOCK>, KAUF_FIGUR_BAUEN, KAUF_ALLES, KAUF_HOLEN, die Schritte und
    # ihre Teile richten sich danach (am Rechner gelten die Bedingungen „if:“ der Schritte nicht, darum hier)
    kc = [sys.executable, os.path.join(REPO, 'tools/godot/kauf_cache.py')]
    os.environ.update(RUNNER_TEMP=RT, KAUF=KAUF)
    if mit_laden:   # Cäsar 12.12.: vor „CC0-Pakete“, der die festen CC0-Pakete aus anhang/cc0 nimmt
        laden()
    schritte(['Karten und Texte', 'CC0-Pakete'])
    e = os.path.join(RT, 'kauf_env'); os.makedirs(RT, exist_ok=True); open(e, 'w').close()
    subprocess.run(kc + ['pruefen', '--env', e], cwd=REPO)
    os.environ.update(dict(z.strip().split('=', 1) for z in open(e) if '=' in z))
    # 1970: die privaten Schritte brauchen die Anhänge (stufe1) auch, wenn alle Blöcke trafen; laden() holt nur, was fehlt
    if mit_laden:
        laden()
    schritte(privat())
    if os.environ['KAUF_ALLES'] != 'treffer':
        schritte(['Modelle bauen'])
    if os.environ['KAUF_KLASSEN'] != 'treffer':
        schritte(['Held je Klasse'])
    # Leute vor dem Holen (wie auf dem Bauserver): seit 1115 Block leute, der Schritt baut nur ohne Treffer (KAUF_LEUTE) und legt
    # leute.json immer hin; holen bringt danach die Leute aus dem Cache und ersetzt die Kaufschilde
    schritte(['Leute bauen'])
    if os.environ['KAUF_HOLEN'] == 'ja':
        subprocess.run(kc + ['holen'], cwd=REPO, check=True)
    if os.environ['KAUF_KAMPF'] != 'treffer':
        schritte(['Kampfort bauen'])
    schritte(['Held in den Kampfort'])   # 1114: nach dem Block kampf, auch wenn er traf
    if os.environ['KAUF_ALLES'] != 'treffer':
        subprocess.run(kc + ['ablegen'], cwd=REPO, check=True)

# 1702 (Sokrates 18.11., 20:59: vier Läufe zu 1655, zuletzt mit alter Fassung am Rechner): Stand, zu dem die Modelle gebaut oder geholt
# wurden, im Git-Verzeichnis der Arbeitskopie; probelauf.py hält einen Bildlauf an, wenn sich seither die Bauskripte geändert haben
def stempel():
    d = subprocess.run(['git', 'rev-parse', '--git-dir'], cwd=REPO, capture_output=True, text=True).stdout.strip()
    c = subprocess.run(['git', 'rev-parse', 'HEAD'], cwd=REPO, capture_output=True, text=True).stdout.strip()
    if d and c:
        with open(os.path.join(REPO, d, 'bornim-modellstand'), 'w') as f:
            f.write(c + '\n')

# 2206: die Bauschritte kopieren Fremd-Addons mit class_name (reeboo_*) nach godot/addons; Godot kennt deren Klassen nur über
# .godot/global_script_class_cache.cfg, das erst --import schreibt (der Bauserver tut es in „Skripte pruefen“). Der Starthaken
# importiert vor dem Bau; ohne neuen Import danach Parse-Fehler „TrailStyle“ in reeboo_trails/trail_3d.gd, keine Klingenspur
def importieren():
    g = os.path.expanduser('~/godot/godot')
    if not os.path.exists(g):
        print('== IMPORT übersprungen: kein', g, flush=True); return
    print('== SCHRITT Import (2206)', flush=True)
    r = subprocess.run([g, '--headless', '--import', '--path', 'godot'], cwd=REPO, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print('== ENDE Import (2206)', r.returncode, flush=True)
    if r.returncode:
        sys.exit(r.returncode)

if __name__ == '__main__':
    args = sys.argv[1:]
    mit_laden = '--laden' in args
    if mit_laden:
        args.remove('--laden')
    if '--cache' in args and not [a for a in args if a != '--cache']:
        cache(mit_laden); stempel(); importieren(); sys.exit(0)
    if '--cache' in args:
        sys.exit('--cache nur ohne Schritte')
    if mit_laden:
        laden()
    schritte(args or SCHRITTE)
    if not args: stempel()
    importieren()
