# Emil: Grundstand am Rechner (Cäsars grüner Stand über Bertas hol.py), ohne ablegen
set -x
cd /home/user/androidapp_rpg_bornim
export OPENBLAS_CORETYPE=Haswell OPENBLAS_NUM_THREADS=1
python3 - <<'PY'
import sys; sys.path.insert(0,'tools/godot'); import bau_am_rechner as b
b.schritte(['Karten und Texte','CC0-Pakete'])
PY
python3 docs/entwurf/berta/hol.py || exit 1
python3 - <<'PY'
import sys; sys.path.insert(0,'tools/godot'); import bau_am_rechner as b
b.schritte(b.privat()); b.umgebung(); b.importieren()
PY
echo BASIS_FERTIG
