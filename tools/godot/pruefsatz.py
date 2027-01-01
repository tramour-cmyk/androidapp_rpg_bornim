#!/usr/bin/env python3
# 1268.2 (1268 A, Chef 15.11., 10:51: „alle schnellen Tests in einem Godot-Prozess, Ziel halbe Dauer“): „Skripte pruefen“ in godot.yml
# brauchte 2152 s (Lauf 491, 236 Godot-Aufrufe nacheinander; Messung Tom). Ein gemeinsamer Godot-Prozess hieße alle 370 Tests umbauen
# (jeder ist ein eigener SceneTree mit quit()); dasselbe Ziel erreicht der Bauserver mit seinen Kernen: die einfachen Testzeilen laufen
# nebeneinander, wie am Rechner im Logiksatz (logik.py, 155 Tests in 2,5 min).
# Kaufmann (Chef 09.12., 18:59): der Schritt brauchte 75–93 min, weil bis zu 17 Godot-Prozesse auf 4 Kernen liefen (Pruefsatz, Reihe,
# 13 Messungen „nebenher“, die erst nach dreh_1072 starteten). Jetzt teilt die Matrix des Jobs apk die Tests auf Bauserver auf
# (TEIL=apk: nur Stufe „start“; TEIL=1..TEILE: je ein Teil der Tests), und auch „nebenher“ und Schleifen über einen Test laufen im Satz.
# Aufruf als erste Zeile des Schritts: [ -n "$PRUEFSATZ" ] || exec env PRUEFSATZ=1 python3 tools/godot/pruefsatz.py "$0"
#  - liest das Skript des Schritts ($0), eine Quelle wie bisher (logik.py liest dieselben Zeilen);
#  - Einheiten des Satzes sind Zeilen zwischen „STUFE=test“ und „909: auf die Messungen nebenher warten“:
#    „einfach“ = genau ein Test ([VAR=wert …] timeout …), ohne „|| true“, ohne Shell-Variablen des Skripts (ROT, NEBEN, B …);
#    „Schleife“ = for v in a b c; do <einfacher Test mit $v>; done, je Wert eine Einheit (die Falle ERR meldete schon je Wert);
#    „nebenher“ = nebenher <name> '<Befehl>', der Befehl ist die Einheit (vorher im Hintergrund ohne Grenze der Kerne);
#  - das übrige Skript läuft unverändert der Reihe nach (bash), die Einheiten stehen dort als „:“; die Einheiten laufen mit so vielen
#    Kernen, wie der Bauserver hat, ab „STUFE=test“ (Import und Vorprüfung fertig), je Test eigenes user:// (XDG_DATA_HOME);
#  - TEIL/TEILE: Einheiten nach gemessener Dauer (tools/godot/pruefsatz_dauer.json, sonst halbe Zeitgrenze) auf die Teile verteilt,
#    gleich in jedem Teil gerechnet; die Reihe (übrige Testzeilen ab „STUFE=test“) läuft nur in Teil 1, in den anderen steht sie als „:“;
#  - Nachlauf (Rostock 27.12.): die Zeilen zwischen „909“ und „918: Ende“ laufen allein, wenn alles andere fertig ist (freier Prozessor),
#    nur in Teil 2 (vorher Teil 1, der damit 15 min länger brauchte als die übrigen); seine Dauer zählt mal KERNE zur Last des Teils;
#  - rot nebeneinander: einmal allein wiederholt; grün allein heißt WACKELIG (genannt, nicht rot), rot allein geht nach rot.txt wie
#    eine rote Zeile („test tests/x.gd: …“, ::error::918); Tests aus tools/godot/meldend.txt werden nicht wiederholt;
#  - Skriptfehler (Bello 29.12.): nach jeder Testzeile wird Godots Protokoll gelesen (logik.py skriptfehler, dieselbe Prüfung wie im
#    Kerntest); steht dort einer oder fehlt es, ist die Zeile rot, ohne Wiederholung. Einheiten haben dafür ihr eigenes user://, die
#    übrigen Testzeilen (Stufe „start“, Reihe, Nachlauf) teilen sich user:// und bekommen je Zeile --log-file. Zeilen mit „|| true“
#    bleiben geduldet;
#  - vor der Warteschleife „909“ wartet das Skript, bis alle fertig sind, und zeigt je Einheit Ausgabe und Dauer (PRUEFSATZ …).
# Weitere Aufrufe: --meldend rot.txt (Zeilen der Tests aus meldend.txt nur nennen, nicht rot), --dauer <Log> … (pruefsatz_dauer.json neu,
# je Test der Median der genannten Logs)
import fnmatch, json, os, re, shlex, shutil, signal, statistics, subprocess, sys, tempfile, time, threading
from concurrent.futures import ThreadPoolExecutor

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
from logik import skriptfehler

DAUER = os.path.join(HIER, "pruefsatz_dauer.json")
MELDEND = os.path.join(HIER, "meldend.txt")
UMGEBUNG = {"GITHUB_WORKSPACE", "RUNNER_TEMP", "HOME"}
ZEILE = re.compile(r"^(set -o pipefail; )?([A-Z_][A-Z0-9_]*=\S+ )*timeout \d+ ")
SCHLEIFE = re.compile(r"^(set -o pipefail; )?for ([a-z]\w*) in ([^;]+); do (.+); done$")
TEST = re.compile(r"res://tests/([a-z0-9_]+)\.gd")
VORN = "STUFE=test"
HINTEN = "909: auf die Messungen nebenher warten"
ENDE = "918: Ende"
GERUEST = ("NEBEN=", "nebenher() {", "while read pid n;")   # Zeilen der Reihe, die jeder Teil braucht
REIHE = "_reihe"
NACHLAUF = "_nachlauf"
GODOT = "~/godot/godot "
KERNE = 4   # Bauserver: im Nachlauf arbeitet nur ein Prozess, er belegt also so viele Plätze


def teil_nachlauf(anzahl: int) -> str:
    return "2" if anzahl > 1 else "1"


def variablen(befehl: str) -> set:
    return set(re.findall(r"\$\{?([A-Za-z_]\w*)", befehl))


def einfach(z: str) -> bool:
    s = z.strip()
    if not TEST.search(s) or s.startswith("nebenher") or "|| true" in s:
        return False
    befehl = s.split("   #")[0]
    if variablen(befehl) - UMGEBUNG:
        return False
    return ZEILE.match(s) is not None


def einheiten(z: str):
    """[(Name, Befehl)] einer Zeile, leer wenn sie in der Reihe bleibt."""
    s = z.strip()
    befehl = s.split("   #")[0].strip()
    if einfach(s):
        return [(TEST.search(s).group(1), s)]
    m = SCHLEIFE.match(befehl)
    if m and "|| true" not in befehl and len(TEST.findall(befehl)) == 1:
        v, werte, rumpf = m.group(2), m.group(3).split(), m.group(4)
        if not variablen(rumpf) - UMGEBUNG - {v} and ZEILE.match(rumpf.replace("FLANKE=$([ $%s = F ] && echo 1) " % v, "")):
            name = TEST.search(rumpf).group(1)
            return [("%s[%s]" % (name, w), "%s=%s; %s" % (v, shlex.quote(w), rumpf)) for w in werte]
    if befehl.startswith("nebenher "):
        try:
            teile = shlex.split(befehl)
        except ValueError:
            return []
        eigene = set(re.findall(r"(?:^|[;&|\s])([A-Za-z_]\w*)=", teile[2])) if len(teile) == 3 else set()   # im Befehl gesetzt
        if len(teile) == 3 and not variablen(teile[2]) - UMGEBUNG - eigene:
            return [(teile[1], teile[2])]
    return []


def dauer_schaetzen(name: str, befehl: str, d: dict) -> float:
    if name in d:
        return d[name]
    return int(re.search(r"timeout (\d+)", befehl).group(1)) / 2


def verteilen(satz, teile: int, d: dict):
    """Teil je Einheit (1..teile): längste zuerst auf den Teil mit der kleinsten Last; Teil 1 trägt die Reihe, Teil 2 den Nachlauf."""
    last = [0.0] * teile
    last[0] = d.get(REIHE, 0)
    last[int(teil_nachlauf(teile)) - 1] += d.get(NACHLAUF, 0) * KERNE
    teil = {}
    for s in sorted(satz, key=lambda s: (-dauer_schaetzen(s[1], s[2], d), s[0])):
        k = min(range(teile), key=lambda i: (last[i], i))
        last[k] += dauer_schaetzen(s[1], s[2], d)
        teil[s[0]] = k + 1
    return teil


def mit_protokoll(z: str, ordner: str) -> str:
    """Testzeile außerhalb des Satzes: Godot schreibt sein Protokoll nach ordner, danach prüft --protokoll es. Der Aufruf steht in
    derselben Zeile, damit die Falle ERR die richtige Zeile nennt; „|| true“ bleibt geduldet."""
    s = z.strip()
    if s.startswith(("#", ":")) or not TEST.search(s) or GODOT not in s or "|| true" in s:
        return z
    befehl, trenner, rest = z.partition("   #")
    befehl = befehl.rstrip().replace(GODOT, GODOT + "--log-file %s/logs/godot.log " % ordner, 1)
    pruefung = "; %s %s --protokoll %s $?" % (shlex.quote(sys.executable.replace("\\", "/")),
                                             shlex.quote(os.path.join(HIER, "pruefsatz.py").replace("\\", "/")), ordner)
    sonst = '; else echo "'   # „if Zweig …; then <Test>; else echo "… aus (Teamzweig …)"; fi“: prüfen nur, wenn Godot lief
    vorn, mitte, hinten = befehl.partition(sonst)
    return vorn + pruefung + mitte + hinten + trenner + rest


def teile(text: str, teil: str = "", anzahl: int = 1):
    """(Skript für bash, [(Schlüssel, Name, Befehl)], Ordner). Schlüssel = (Zeilennummer im Original, Nr. in der Zeile)."""
    z = text.split("\n")
    a = next(i for i, l in enumerate(z) if l.strip() == VORN)
    b = next(i for i, l in enumerate(z) if HINTEN in l)
    e = next((i for i, l in enumerate(z) if ENDE in l and i > b), len(z))
    los = os.path.join(os.environ.get("GITHUB_WORKSPACE", tempfile.gettempdir()), "pruefsatz").replace("\\", "/")   # am Windows-Rechner; steht so im Skript für bash
    satz = []
    for i in range(a + 1, b):
        ein = einheiten(z[i])
        for j, (name, befehl) in enumerate(ein):
            satz.append(((i + 1, j), name, befehl))
        if ein:
            z[i] = re.match(r"\s*", z[i]).group(0) + ":   # pruefsatz " + ", ".join(n for n, _ in ein)
    if teil:
        d = json.load(open(DAUER, encoding="utf-8")) if os.path.exists(DAUER) else {}
        verteilung = verteilen(satz, anzahl, d) if teil != "apk" else {}
        satz = [s for s in satz if str(verteilung.get(s[0])) == teil]
        for i in range(a + 1, e):   # die Reihe nur in Teil 1, der Nachlauf nur in Teil 2
            if teil != ("1" if i < b else teil_nachlauf(anzahl)):
                s = z[i].strip()
                if s and not s.startswith("#") and not s.startswith(":") and not s.startswith(GERUEST) and HINTEN not in s:
                    z[i] = re.match(r"\s*", z[i]).group(0) + ":   # pruefsatz %s" % ("Reihe in Teil 1" if i < b else "Nachlauf in Teil " + teil_nachlauf(anzahl))
    z = [mit_protokoll(l, "%s/protokoll/%d" % (los, i + 1)) for i, l in enumerate(z)]
    ein = re.match(r"\s*", z[a]).group(0)
    z[a] += "; touch %s/los" % los
    z[b] = (ein + 'echo "PRUEFSATZ Reihe bis hier nach $SECONDS s"; while [ ! -e %s/fertig ]; do sleep 2; done; cat %s/ausgabe.txt\n'
            % (los, los) + z[b])
    if e < len(z):
        z[b] += "\n" + ein + "NACHLAUF=$SECONDS"
        z[e] = ein + 'echo "PRUEFSATZ Nachlauf $((SECONDS-NACHLAUF)) s"\n' + z[e]
    return "\n".join(z), satz, los


def meldende():
    if not os.path.exists(MELDEND):
        return []
    return [l.split("#")[0].strip() for l in open(MELDEND, encoding="utf-8") if l.split("#")[0].strip()]


def meldet(name: str) -> bool:
    name = name.split("[")[0]
    return any(fnmatch.fnmatchcase(name, m) for m in meldende())


def lauf(name: str, befehl: str, cwd: str):
    d = tempfile.mkdtemp(prefix="pruefsatz-")
    env = dict(os.environ, XDG_DATA_HOME=d, APPDATA=d)   # user:// liegt am Windows-Rechner unter APPDATA (wie in logik.py)
    env.pop("PRUEFSATZ", None)
    t = time.time()
    p = subprocess.Popen(["bash", "-c", "set -o pipefail; " + befehl], cwd=cwd, env=env, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, start_new_session=True)
    m = re.findall(r"\btimeout (\d+)", befehl)
    grenze = max([1800] + [int(x) + 60 for x in m])
    try:
        out, _ = p.communicate(timeout=grenze); rc = p.returncode
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL); out, _ = p.communicate(); rc = 124
    befund = skriptfehler(d, rc, out)
    shutil.rmtree(d, ignore_errors=True)
    return rc or int(bool(befund)), time.time() - t, out, befund


def satz_laufen(satz, los: str, cwd: str, rot: str):
    try:
        _satz(satz, los, cwd, rot)
    except Exception as e:   # nie hängen lassen: das Skript wartet auf „fertig“
        with open(rot, "a") as f:
            f.write("test pruefsatz.py: %r\n" % e)
        with open(os.path.join(los, "ausgabe.txt"), "a") as f:
            f.write("::error::918 rot (test) pruefsatz.py %r\n" % e)
        open(os.path.join(los, "fertig"), "w").close()


def _satz(satz, los: str, cwd: str, rot: str):
    while not os.path.exists(os.path.join(los, "los")):
        time.sleep(1)
    t0 = time.time()
    d = json.load(open(DAUER, encoding="utf-8")) if os.path.exists(DAUER) else {}
    # die längsten zuerst, damit die Kerne am Ende gleich voll sind
    folge = sorted(satz, key=lambda s: -dauer_schaetzen(s[1], s[2], d))
    erg = {}
    with ThreadPoolExecutor(os.cpu_count() or 2) as ex:
        for s, r in zip(folge, ex.map(lambda s: lauf(s[1], s[2], cwd), folge)):
            erg[s[0]] = r
    nebeneinander = time.time() - t0
    zeilen = []
    for nr, name, befehl in satz:   # Ausgabe in der Reihenfolge des Skripts
        rc, s, out, befund = erg[nr]
        if rc != 0 and not befund and not meldet(name):
            rc2, s2, out2, befund = lauf(name, befehl, cwd)
            if rc2 == 0:
                zeilen.append("WACKELIG %s (nebeneinander Exit %s nach %.0f s, allein grün nach %.0f s)" % (name, rc, s, s2))   # K1-058: zeigt, ob die Zeitgrenze riss
                zeilen += ["   rot war: " + z[:300] for z in out.splitlines() if z.strip()][-8:]     # sonst fehlt die Ursache im Protokoll
            rc, s, out = rc2, s2, out2
        if rc != 0:
            with open(rot, "a") as f:
                f.write("test tests/%s.gd: %s\n" % (name.split("[")[0], befehl[:160]))
            zeilen.append("::error::918 rot (test) tests/%s.gd" % name.split("[")[0])
        zeilen.append("── PRUEFSATZ %s Exit %s nach %.0f s" % (name, rc, s))
        zeilen.extend(out.rstrip("\n").split("\n") if out.strip() else [])
        zeilen.extend(z for b in befund for z in b.split("\n"))
    zeilen.append("PRUEFSATZ %d Tests nebeneinander in %.0f s (%d Kerne), Wiederholungen bis %.0f s" %
                  (len(satz), nebeneinander, os.cpu_count() or 2, time.time() - t0))
    with open(os.path.join(los, "ausgabe.txt"), "w") as f:
        f.write("\n".join(zeilen) + "\n")
    open(os.path.join(los, "fertig"), "w").close()


def protokoll_pruefen(ordner: str, rc: int) -> int:
    """Nach einer Testzeile außerhalb des Satzes: Skriptfehler nennen. Ende 1 nur, wenn die Zeile selbst grün war (sonst steht sie
    schon in rot.txt)."""
    befund = skriptfehler(ordner, rc, "")
    for b in befund:
        print(b)
    return 1 if befund and rc == 0 else 0


def nur_melden(pfad: str) -> int:
    """Zeilen der Stufe „test“ zu Tests aus meldend.txt aus rot.txt nehmen und als Warnung nennen (Stufe „start“ sperrt immer)."""
    if not os.path.exists(pfad):
        return 0
    bleibt = []
    for z in open(pfad, encoding="utf-8").read().splitlines():
        m = re.match(r"test tests/([a-z0-9_]+)\.gd", z)
        if m and meldet(m.group(1)):
            print("::warning::MELDET tests/%s.gd (rot, sperrt nicht: tools/godot/meldend.txt)" % m.group(1))
        else:
            bleibt.append(z)
    open(pfad, "w", encoding="utf-8").write("".join(z + "\n" for z in bleibt))
    return 0


def dauer_aus_logs(logs) -> int:
    """pruefsatz_dauer.json aus Logs von Läufen (gh api …/jobs/<id>/logs) neu schreiben, je Test der Median der Logs."""
    d = json.load(open(DAUER, encoding="utf-8")) if os.path.exists(DAUER) else {}
    neu = {}
    for log in logs:
        text = open(log, encoding="utf-8", errors="replace").read()
        for name, s in re.findall(r"── PRUEFSATZ (\S+) Exit \d+ nach (\d+) s", text):
            neu.setdefault(name, []).append(int(s))
        for name, s in re.findall(r"NEBENHER (\S+) Ende \d+ nach (\d+) s", text):
            neu.setdefault(name, []).append(int(s))
        if re.search(r"PRUEFSATZ Teil \S+ von \d+: .*Reihe hier", text):   # nur der Teil mit der Reihe
            for s in re.findall(r"PRUEFSATZ Reihe bis hier nach (\d+) s", text):
                neu.setdefault(REIHE, []).append(int(s))
        m = re.search(r"PRUEFSATZ Teil (\S+) von (\d+): ", text)
        if m and m.group(1) in ("alle", teil_nachlauf(int(m.group(2)))):   # nur der Teil mit dem Nachlauf
            for s in re.findall(r"PRUEFSATZ Nachlauf (\d+) s", text):
                neu.setdefault(NACHLAUF, []).append(int(s))
    d.update({n: round(statistics.median(w)) for n, w in neu.items()})
    open(DAUER, "w", encoding="utf-8").write(json.dumps(dict(sorted(d.items())), indent=0, ensure_ascii=False) + "\n")
    print("pruefsatz_dauer.json: %d Einträge" % len(d))
    return 0


def main():
    if sys.argv[1] == "--meldend":
        sys.exit(nur_melden(sys.argv[2]))
    if sys.argv[1] == "--protokoll":
        sys.exit(protokoll_pruefen(sys.argv[2], int(sys.argv[3])))
    if sys.argv[1] == "--dauer":
        sys.exit(dauer_aus_logs(sys.argv[2:]))
    quelle = sys.argv[1]
    teil, anzahl = os.environ.get("TEIL", ""), int(os.environ.get("TEILE", "1") or 1)
    skript, satz, los = teile(open(quelle, encoding="utf-8").read(), teil, anzahl)
    shutil.rmtree(los, ignore_errors=True)
    os.makedirs(los)
    neu = os.path.join(los, "skript.sh")
    open(neu, "w", encoding="utf-8").write(skript)
    cwd = os.path.join(os.getcwd(), "godot")
    rot = os.path.join(os.environ.get("GITHUB_WORKSPACE", os.getcwd()), "rot.txt")
    print("PRUEFSATZ Teil %s von %d: %d Einheiten nebeneinander, Reihe %s" %
          (teil or "alle", anzahl, len(satz), "hier" if teil in ("", "1") else "in Teil 1"), flush=True)
    th = threading.Thread(target=satz_laufen, args=(satz, los, cwd, rot), daemon=True)
    th.start()
    rc = subprocess.run(["bash", "-e", neu]).returncode
    sys.exit(rc)


if __name__ == "__main__":
    main()
