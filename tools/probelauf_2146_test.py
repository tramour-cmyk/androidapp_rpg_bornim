#!/usr/bin/env python3
"""2146: probelauf.stand_abweichung (1702) hält nicht an, wenn godot/project.godot nur die Änderung trägt, die der Bau der
Kaufmodelle selbst schreibt (Gras-Kit aus godot.yml: Autoload GrassWind, [shader_globals] gw_*); jede weitere Änderung hält an.
Fälle (Auftrag 2146, Umsetzen 2): (a) nur Gras-Kit → None; (b) Gras-Kit plus eine Zeile → „1702: …“; (c) geänderte .gd → „1702: …“.
Aufruf: python3 tools/probelauf_2146_test.py (Exit 0 grün, 1 rot)."""
import os, shutil, subprocess, sys, tempfile

HIER = os.path.dirname(os.path.abspath(__file__))
WURZEL = os.path.dirname(HIER)
sys.path.insert(0, HIER)
import probelauf

PROJEKT = '[application]\n\nconfig/name="Bornim"\n\n[autoload]\n\nSpiel="*res://skripte/spiel.gd"\n\n[rendering]\n\nx=1\n'
# Was der Schritt „Gras-Kit (804, privat)“ in godot.yml schreibt, hier bewusst als eigener Text: der Test prüft die Ableitung
GRAS = PROJEKT.replace('[autoload]\n', '[autoload]\n\nGrassWind="*res://addons/grass_wind_kit/wind/grass_wind.gd"\n', 1) + \
    '\n[shader_globals]\n\n' + ''.join('%s={\n"type": "vec4",\n"value": Vector4(0, 0, 0, 0)\n}\n' % n for n in
                                        ['gw_push_0', 'gw_push_1', 'gw_push_2', 'gw_push_3', 'gw_wind', 'gw_wind_time'])


def g(*a, cwd):
    subprocess.run(["git", *a], cwd=cwd, check=True, capture_output=True)


def repo():
    d = tempfile.mkdtemp()
    os.makedirs(os.path.join(d, "godot/skripte")); os.makedirs(os.path.join(d, ".github/workflows"))
    shutil.copy(os.path.join(WURZEL, ".github/workflows/godot.yml"), os.path.join(d, ".github/workflows/godot.yml"))
    open(os.path.join(d, "godot/project.godot"), "w").write(PROJEKT)
    open(os.path.join(d, "godot/skripte/spiel.gd"), "w").write("extends Node\n")
    g("init", "-q", "-b", "main", cwd=d); g("-c", "user.name=t", "-c", "user.email=t@t", "add", "-A", cwd=d)
    g("-c", "user.name=t", "-c", "user.email=t@t", "commit", "-qm", "a", cwd=d)
    return d


fehler = 0
def pruefe(name, ist, soll_none):
    global fehler
    ok = (ist is None) if soll_none else (ist is not None and ist.startswith("1702:"))
    print(("OK  " if ok else "FEHL") + " " + name + ": " + repr(ist))
    fehler += not ok

d = repo()
pruefe("(0) sauber", probelauf.stand_abweichung(d), True)
open(os.path.join(d, "godot/project.godot"), "w").write(GRAS)
pruefe("(a) nur Gras-Kit in project.godot", probelauf.stand_abweichung(d), True)
open(os.path.join(d, "godot/project.godot"), "w").write(GRAS + "\n[extra]\n\ny=2\n")
pruefe("(b) Gras-Kit plus eine Zeile", probelauf.stand_abweichung(d), False)
open(os.path.join(d, "godot/project.godot"), "w").write(PROJEKT.replace("x=1", "x=2"))
pruefe("(b2) andere Zeile ohne Gras-Kit", probelauf.stand_abweichung(d), False)
open(os.path.join(d, "godot/project.godot"), "w").write(GRAS)
open(os.path.join(d, "godot/skripte/spiel.gd"), "w").write("extends Node\nvar x = 1\n")
r = probelauf.stand_abweichung(d)
pruefe("(c) geänderte .gd", r, False)
if r and "project.godot" in r:
    print("FEHL (c) nennt project.godot als nicht committet: " + r); fehler += 1
# (d) Hinweis Prüfer 2146 (20:12): die Regel kommt aus godot.yml am Stand HEAD, nicht aus der Arbeitskopie; eine lokal geänderte
# godot.yml darf keine weitere Zeile frei machen
y = os.path.join(d, ".github/workflows/godot.yml")
yml = open(y).read()
assert "open(p, 'w').write(s)" in yml
open(y, "w").write(yml.replace("open(p, 'w').write(s)", "s += '[extra]\\n'\n          open(p, 'w').write(s)", 1))
open(os.path.join(d, "godot/skripte/spiel.gd"), "w").write("extends Node\n")
open(os.path.join(d, "godot/project.godot"), "w").write(GRAS + "[extra]\n")
pruefe("(d) lokal geänderte godot.yml", probelauf.stand_abweichung(d), False)
shutil.rmtree(d)
print("PROBELAUF2146 %d Fehler" % fehler)
sys.exit(1 if fehler else 0)
