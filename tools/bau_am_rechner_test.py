#!/usr/bin/env python3
# 1970 (Emil 22.11., 17:43 zu 1566): bau_am_rechner.py --cache --laden muss die privaten Schritte aus godot.yml („… privat)“, etwa
# Wasser R10) ausführen wie der Bauserver, sonst zeigen Bilder am Rechner still unser Wasser statt des Kits. Prüft an einer Kopie
# (Skript, godot.yml, project.godot) mit einer Attrappe des Kits in KAUF statt echter Zip; Karten, CC0, Modelle werden nur gezählt.
import importlib.util, os, shutil, subprocess, sys, tempfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
t = tempfile.mkdtemp()
os.makedirs(os.path.join(t, 'tools/godot')); os.makedirs(os.path.join(t, '.github/workflows')); os.makedirs(os.path.join(t, 'godot/daten'))
shutil.copy(os.path.join(REPO, 'tools/godot/bau_am_rechner.py'), os.path.join(t, 'tools/godot/'))
shutil.copy(os.path.join(REPO, '.github/workflows/godot.yml'), os.path.join(t, '.github/workflows/'))
shutil.copy(os.path.join(REPO, 'godot/project.godot'), os.path.join(t, 'godot/'))
# kauf_cache.py pruefen: alle Blöcke Treffer (der Fall aus 1566: Modelle aus dem Cache, Kit fehlt)
with open(os.path.join(t, 'tools/godot/kauf_cache.py'), 'w') as f:
    f.write('import sys\nif sys.argv[1] == "pruefen":\n    open(sys.argv[3], "w").write("".join(k + "=treffer\\n" for k in '
            '["KAUF_ALLES", "KAUF_KLASSEN", "KAUF_LEUTE", "KAUF_KAMPF"]) + "KAUF_HOLEN=ja\\n")\n')
kauf = os.path.join(t, 'kauf'); kit = os.path.join(kauf, 'anhang/stufe1/Water_Shader_Kit_v1/addons/water_kit')
for p in ['shaders/lake.gdshader', 'shaders/water_common.gdshaderinc', 'presets/lake/pond_clear.tres'] + \
         ['textures/%s.png' % n for n in ['water_normal_a', 'water_normal_b', 'foam', 'caustics']]:
    os.makedirs(os.path.dirname(os.path.join(kit, p)), exist_ok=True); open(os.path.join(kit, p), 'w').write('attrappe')
os.environ.update(KAUF=kauf, RUNNER_TEMP=os.path.join(t, 'rt'))

spec = importlib.util.spec_from_file_location('bar', os.path.join(t, 'tools/godot/bau_am_rechner.py'))
bar = importlib.util.module_from_spec(spec); spec.loader.exec_module(bar)
echt, gelaufen, geladen = bar.schritte, [], []
def schritte(namen):
    gelaufen.extend(namen)
    echt([n for n in namen if 'privat' in n])   # nur die privaten wirklich, der Rest braucht Blender und Netz
bar.schritte = schritte
bar.laden = lambda: geladen.append(1)
real_run = subprocess.run
bar.subprocess.run = lambda a, **k: real_run(a, **k) if 'pruefen' in a or 'bash' in a[0] else subprocess.CompletedProcess(a, 0)

fehler = []
bar.cache(True)
wk = os.path.join(t, 'godot/addons/water_kit')
if not os.path.exists(os.path.join(wk, 'shaders/lake.gdshader')):
    fehler.append('--cache --laden: godot/addons/water_kit fehlt (Schritte: %s)' % gelaufen)
if not geladen:
    fehler.append('--cache --laden: Anhänge nicht geladen, obwohl alle Blöcke trafen (private Schritte brauchen stufe1)')
privat = [n for n in gelaufen if 'privat' in n]
if len(privat) != 7 or any('Gekaufte Modelle' in n for n in privat):
    fehler.append('--cache: erwartet 7 private Schritte ohne „Gekaufte Modelle“ (das ist laden()), gelaufen: %s' % privat)
# Lauf ohne Schritte: dieselben privaten Schritte in SCHRITTE
ohne = [n for n in getattr(bar, 'SCHRITTE', []) if 'privat' in n]
if ohne != privat:
    fehler.append('Lauf ohne Schritte: private Schritte %s statt %s' % (ohne, privat))
shutil.rmtree(t)
subprocess.run = real_run   # oben ersetzt (gilt für das ganze Modul subprocess)

# 2151 (Fund Kampf 709, 30.11., 22:15): in einer frischen Sitzung fehlt bl/bin/python; vor dem ersten Schritt, der es aufruft,
# legt das Werkzeug die Umgebung an wie godot.yml („Blender als Python-Modul“: bpy==5.2.3 numpy pillow, Python 3.13), mit uv
# unter ~/bl und Verweis bl im Repo. Attrappen: godot.yml mit zwei Schritten, uv als Skript, HOME in einem Wegwerfordner.
def fall(name, ok, info=''):
    print(('gut  ' if ok else 'FEHL ') + name + ('' if ok else '  ' + str(info)[-300:]))
    if not ok: fehler.append('2151 ' + name)
t = tempfile.mkdtemp(); home = os.path.join(t, 'home'); werk = os.path.join(t, 'werk'); log = os.path.join(t, 'uv.log')
for d in (home, werk, os.path.join(t, 'tools/godot'), os.path.join(t, '.github/workflows')): os.makedirs(d, exist_ok=True)
shutil.copy(os.path.join(REPO, 'tools/godot/bau_am_rechner.py'), os.path.join(t, 'tools/godot/'))
open(os.path.join(t, '.github/workflows/godot.yml'), 'w').write(
    'jobs:\n  apk:\n    steps:\n      - name: Ohne Blender\n        run: echo ohne\n'
    '      - name: Modelle bauen (Attrappe)\n        run: bl/bin/python -c "print(1)"\n')
uv = os.path.join(werk, 'uv')
open(uv, 'w').write('#!/bin/sh\necho "$@" >> %s\nif [ "$1" = venv ]; then mkdir -p "$4/bin"; printf \'#!/bin/sh\\nexit 0\\n\' > "$4/bin/python"; chmod +x "$4/bin/python"; fi\n' % log)
os.chmod(uv, 0o755)
alt_env = dict(os.environ)
os.environ.update(HOME=home, PATH=werk + ':' + os.environ['PATH'], RUNNER_TEMP=os.path.join(t, 'rt'))
spec = importlib.util.spec_from_file_location('bar2151', os.path.join(t, 'tools/godot/bau_am_rechner.py'))
bar = importlib.util.module_from_spec(spec); spec.loader.exec_module(bar)
bar.fehlende_bibliotheken = lambda: []
def lauf(namen):
    try: bar.schritte(namen); return 0
    except SystemExit as e: return e.code
def uvlog():
    return open(log).read().splitlines() if os.path.exists(log) else []
bl = os.path.join(t, 'bl')
fall('(a) Schritt ohne bl/bin/python: kein uv, kein Verweis', lauf(['Ohne Blender']) == 0 and not uvlog() and not os.path.lexists(bl), uvlog())
rc = lauf(['Modelle bauen'])
fall('(b) bl und ~/bl fehlen: Schritt läuft durch', rc == 0, rc)
fall('(b) uv venv -p 3.13 ~/bl, dann bpy==5.2.3 numpy pillow', uvlog() == ['venv -p 3.13 %s/bl' % home,
     'pip install -p %s/bl/bin/python bpy==5.2.3 numpy pillow' % home], uvlog())
fall('(b) Verweis bl zeigt auf ~/bl', os.path.islink(bl) and os.path.realpath(bl) == os.path.realpath(os.path.join(home, 'bl')))
n = len(uvlog()); rc = lauf(['Modelle bauen'])
fall('(c) zweiter Aufruf ohne neue Installation', rc == 0 and len(uvlog()) == n, (rc, uvlog()))
os.path.lexists(bl) and os.remove(bl); rc = lauf(['Modelle bauen'])
fall('(d) ~/bl da, Verweis fehlt: nur Verweis, kein uv', rc == 0 and len(uvlog()) == n and os.path.islink(bl), (rc, uvlog()))
os.path.lexists(bl) and os.remove(bl); shutil.rmtree(os.path.join(home, 'bl'), ignore_errors=True); bar.fehlende_bibliotheken = lambda: ['libxi6', 'libgl1']
import io, contextlib
fe = io.StringIO()
with contextlib.redirect_stderr(fe): rc = lauf(['Modelle bauen'])
fall('(e) apt-Bibliotheken fehlen: Halt mit Befehl, kein uv', rc not in (0, None) and 'apt-get install -y libxi6 libgl1' in str(rc) + fe.getvalue()
     and len(uvlog()) == n, (rc, fe.getvalue()))
os.environ.clear(); os.environ.update(alt_env)
shutil.rmtree(t)
print('\n'.join(fehler) or 'bau_am_rechner_test: grün (7 private Schritte, R10 in addons/water_kit; 2151 fünf Fälle bl)')
sys.exit(1 if fehler else 0)
