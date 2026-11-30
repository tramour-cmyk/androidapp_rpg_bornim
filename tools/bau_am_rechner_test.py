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
print('\n'.join(fehler) or 'bau_am_rechner_test: grün (7 private Schritte, R10 in addons/water_kit)')
sys.exit(1 if fehler else 0)
