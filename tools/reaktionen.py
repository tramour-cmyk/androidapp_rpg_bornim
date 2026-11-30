#!/usr/bin/env python3
"""658 (Chef 08.11., 15:00): Reaktionen des Chefs auf Telegram-Meldungen auslesen.

  tools/reaktionen.py            holt neue Reaktionen, Nachrichten und Tippen auf 👍/👎 unter Bild und Film (callback_query, 2039; getUpdates), legt sie im Zweig „reaktionen“ ab
                                 (reaktionen.tsv), bestätigt dann bei Telegram und zeigt die der letzten 120 Minuten
  tools/reaktionen.py --minuten N   Zeitraum der Anzeige
  tools/reaktionen.py --still    nur holen und ablegen, nichts zeigen

Zuordnung: meldung.sh schreibt die Telegram-Kennung jeder Meldung als fünfte Spalte in meldungen.tsv (Zweig „meldungen“).
Eine Reaktion auf eine Meldung mit genau einem Vorgang ist eindeutig; mit mehreren steht „mehrdeutig“ dabei.
Bedeutung (Chef 15:00): 👍 = gebilligt, passt; ✅ = erledigt; 👎 = falsch (1217, Chef 13.11., 20:01).
Prüfpunkte (1217): eine Meldung „t<n>.<Punkt>: …“ (meldung.sh) ist ein Punkt der Prüfliste t<n>; 👍/👎 darauf liest
vorgang.py build <n> als ✓/✗ (pruefpunkte()); offen stehen sie je Build in einer Zeile, bis das Archiv „t<n> getestet“ trägt. Den Archiveintrag mit Wortlaut „👍 (Telegram, HH:MM)“
und „Nachricht <Kennung>“ schreibt jede Sitzung, die die Reaktion sieht (1228, Chef 13.11., 21:22: „jeder, der sieht, das erledigt“), dazu Datei
der Chefsache weg und Stand; steht die Kennung schon im Archiv, nichts (Commit-Prüfung hält doppelte an). Fords Stundenlauf zeigt sie als
URTEIL-Zeilen (offene_urteile()). Bis dahin zeigt notiz.sh die Reaktion als offen,
ohne Zeitgrenze (Sokrates 17:03: eine Anzeige allein trug 21 Minuten nichts ein). Das Werkzeug schreibt nichts nach docs/.
Ohne TELEGRAM_BOT_TOKEN oder ohne Netz: still nichts (notiz.sh ruft es bei jedem Aufruf).
"""
import datetime, json, os, subprocess, sys, tempfile, time, urllib.parse, urllib.request

CHAT = 8965432899
ZWEIG = "reaktionen"
REPO = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
try:
    from zoneinfo import ZoneInfo
    BERLIN = ZoneInfo("Europe/Berlin")
except Exception:
    BERLIN = datetime.timezone(datetime.timedelta(hours=1))


def git(*a, eingabe=None, env=None):
    return subprocess.run(["git", "-C", REPO] + list(a), input=eingabe, capture_output=True, text=True, timeout=60,
                          env=dict(os.environ, **(env or {})))


def zweig_lesen(zweig, datei, streng=False):
    """Eigene Referenz statt FETCH_HEAD: ein gleichzeitiger fetch (zweiter notiz.sh, Haken) überschreibt FETCH_HEAD,
    dann las meldungen_je_kennung nichts und die Reaktion blieb ohne Zuordnung (658, 👍 16:42 auf 2980)."""
    ref = "refs/bornim/" + zweig
    if git("fetch", "-q", "origin", "+refs/heads/%s:%s" % (zweig, ref)).returncode:
        if streng: raise RuntimeError("Zweig %s nicht geholt" % zweig)
        return None, ""
    kopf = git("rev-parse", ref).stdout.strip()
    r = git("show", "%s:%s" % (ref, datei))
    if streng and r.returncode: raise RuntimeError("%s fehlt in %s" % (datei, zweig))
    return kopf, r.stdout


def telegram(methode, **p):
    url = "https://api.telegram.org/bot%s/%s?%s" % (os.environ["TELEGRAM_BOT_TOKEN"], methode, urllib.parse.urlencode(p))
    with urllib.request.urlopen(url, timeout=20) as r:
        d = json.load(r)
    if not d.get("ok"): raise RuntimeError(str(d)[:200])
    return d["result"]


def meldungen_je_kennung(streng=False):
    _, roh = zweig_lesen("meldungen", "meldungen.tsv", streng)
    m = {}
    for l in roh.splitlines():
        t = l.split("\t")
        if len(t) >= 5 and t[4].strip(): m[t[4].strip()] = (t[0], t[1], t[2])
    return m


def zeit(sek):
    return datetime.datetime.fromtimestamp(sek, BERLIN).strftime("%Y-%m-%d %H:%M")


def zeilen_aus(updates, kennung):
    aus = []
    for u in updates:
        r = u.get("message_reaction"); n = u.get("message"); q = u.get("callback_query")
        if q and ((q.get("message") or {}).get("chat") or {}).get("id") == CHAT and q.get("data") in KNOEPFE:
            # 2039 Teil 2 B: Tippen auf 👍/👎 unter Bild oder Film = Reaktion (Zeit: Abholung, Telegram nennt keine Tippzeit)
            mid = str(q["message"].get("message_id"))
            wann, nrn, name = kennung.get(mid, ("", "", ""))
            aus.append([str(u["update_id"]), zeit(time.time()), "reaktion", q["data"], mid, nrn, name, wann])
        elif r and r.get("chat", {}).get("id") == CHAT:
            emo = "".join(x.get("emoji", "?") for x in r.get("new_reaction", [])) or "(zurückgenommen)"
            mid = str(r.get("message_id"))
            wann, nrn, name = kennung.get(mid, ("", "", ""))
            aus.append([str(u["update_id"]), zeit(r.get("date", 0)), "reaktion", emo, mid, nrn, name, wann])
        elif n and n.get("chat", {}).get("id") == CHAT:
            text = (n.get("text") or n.get("caption") or "(ohne Text)").replace("\t", " ").replace("\n", " ")[:300]
            bezug = n.get("reply_to_message", {}).get("message_id")
            wann, nrn, name = kennung.get(str(bezug), ("", "", "")) if bezug else ("", "", "")
            aus.append([str(u["update_id"]), zeit(n.get("date", 0)), "nachricht", text, str(bezug or ""), nrn, name, wann])
    return aus


KNOEPFE = ("👍", "👎")   # 2039: callback_data der Schaltflächen aus meldung.sh


def knopfleiste(wahl=None):
    """2039: Schaltflächen 👍 👎; die gewählte trägt „ ✓“, beide bleiben wählbar (umentscheiden)."""
    return json.dumps({"inline_keyboard": [[{"text": k + (" ✓" if k == wahl else ""), "callback_data": k} for k in KNOEPFE]]})


def antworten(updates):
    """2039: jedes Tippen beantworten (answerCallbackQuery, sonst dreht der Knopf beim Chef weiter); beim Chef zeigt der Knopf die Wahl
    (editMessageReplyMarkup). Fehler (Anfrage zu alt, Nachricht weg) halten nichts an."""
    for u in updates:
        q = u.get("callback_query")
        if not q: continue
        m = q.get("message") or {}
        chef = (m.get("chat") or {}).get("id") == CHAT and q.get("data") in KNOEPFE
        try: telegram("answerCallbackQuery", callback_query_id=q.get("id"), text=("%s gezählt" % q["data"]) if chef else "")
        except Exception: pass
        if chef and m.get("message_id"):
            try: telegram("editMessageReplyMarkup", chat_id=CHAT, message_id=m["message_id"], reply_markup=knopfleiste(q["data"]))
            except Exception: pass


def ablegen(neu):
    """Hängt neue Zeilen (nach update_id eindeutig) an reaktionen.tsv im Zweig an; True, wenn abgelegt."""
    for versuch in range(3):
        kopf, alt = zweig_lesen(ZWEIG, "reaktionen.tsv")
        da = {l.split("\t")[0] for l in alt.splitlines() if l}
        dazu = [z for z in neu if z[0] not in da]
        if not dazu: return True
        text = "".join(l + "\n" for l in alt.splitlines()[-3000:]) + "".join("\t".join(z) + "\n" for z in dazu)
        blob = git("hash-object", "-w", "--stdin", eingabe=text).stdout.strip()
        idx = tempfile.mktemp()
        try:
            env = {"GIT_INDEX_FILE": idx}
            git("update-index", "--add", "--cacheinfo", "100644,%s,reaktionen.tsv" % blob, env=env)
            baum = git("write-tree", env=env).stdout.strip()
        finally:
            if os.path.exists(idx): os.remove(idx)
        neu_c = git("commit-tree", baum, *(["-p", kopf] if kopf else []), "-m", "Reaktionen %d" % len(dazu)).stdout.strip()
        if git("push", "-q", "origin", "%s:refs/heads/%s" % (neu_c, ZWEIG)).returncode == 0: return True
        time.sleep(versuch + 1)
    return False


def archiv_text():
    try:
        with open(os.path.join(REPO, "docs", "VORGANGSARCHIV.md"), encoding="utf-8") as f: return f.read()
    except OSError: return ""


PUNKT = __import__("re").compile(r"t(\d+)\.(\d+[a-z]?(?:\.\d+[a-z]?)*)$")


def urteil(emo):
    """1217: 👎 falsch vor 👍 passt; sonst None (❤, ✅ und andere zählen nicht als Prüfergebnis)."""
    return "✗" if "👎" in emo else "✓" if "👍" in emo else None


def pruefpunkte(n):
    """1217: {„284.2a“: (✓|✗, Nachricht, Zeit)} aus der jüngsten Reaktion je Meldung „t<n>.<Punkt>:“; mehrere Meldungen zu einem
    Punkt: ein 👎 auf irgendeine macht ihn falsch. Ohne Netz oder Zweig: {}."""
    try:
        _, alt = zweig_lesen(ZWEIG, "reaktionen.tsv")
        kennung = meldungen_je_kennung()
    except Exception:
        return {}
    letzte = {}
    for z in (l.split("\t") for l in alt.splitlines() if l):
        if len(z) >= 8 and z[2] == "reaktion": letzte[z[4]] = z
    aus = {}
    for mid, z in sorted(letzte.items(), key=lambda kv: kv[1][1]):
        m = PUNKT.match(kennung.get(mid, ("", "", ""))[1])
        e = urteil(z[3])
        if not m or int(m.group(1)) != int(n) or not e: continue
        k = "%s.%s" % (m.group(1), m.group(2))
        if k not in aus or e == "✗" or aus[k][0] != "✗": aus[k] = (e, mid, z[1])
    return aus


def nachricht_im_archiv(mid, archiv):
    """1316: „Nachricht 4201, 4200“, „Nachrichten 4146, 4147 und 4133“, „Telegram 4218“: jede Kennung der Liste gilt."""
    import re
    for m in re.finditer(r"(?:Nachricht(?:en)?|Telegram)\s+(\d+(?:\s*(?:,|und|\+)\s*\d+)*)", archiv):
        if mid in re.findall(r"\d+", m.group(1)): return True
    return False


def build_im_archiv(n, archiv):
    """1316: fetter Kopf mit „getestet“ nennt den Build: „**t287 getestet**“, „**t286, t287 getestet**“, „**t286 getestet, t287 getestet**“."""
    import re
    return any(re.search(r"(?<![\w.])t%s\b" % re.escape(n), k) for k in re.findall(r"\*\*([^*]*getestet[^*]*)\*\*", archiv))


def offen_liste():
    """(offen, zeilen, kennung): offen bleibt ein 👍/✅/👎 auf eine zugeordnete Meldung, bis ein Archiveintrag „Nachricht <Kennung>“
    nennt (Prüfpunkte: bis „t<n> getestet“), ohne Zeitgrenze."""
    import re
    _, alt = zweig_lesen(ZWEIG, "reaktionen.tsv")
    kennung = meldungen_je_kennung()
    archiv = archiv_text()
    zeilen = [l.split("\t") for l in alt.splitlines() if l]
    zeilen = [z for z in zeilen if len(z) >= 8]
    letzte = {}
    for z in zeilen:
        if z[2] == "reaktion": letzte[z[4]] = z
    offen = []
    for mid, z in letzte.items():
        if mid not in kennung or z[3] == "(zurückgenommen)": continue
        if nachricht_im_archiv(mid, archiv): continue   # 1316: auch Kennungslisten
        m = PUNKT.match(kennung[mid][1])
        if m and build_im_archiv(m.group(1), archiv): continue   # 1217: Build ausgewertet; 1316: auch Buildlisten
        offen.append(z)
    return offen, zeilen, kennung


def ohne_wort(z, zeilen):
    """1301 (Chef 15.11., 16:54: „vielleicht kommt ja jemand auch auf die Idee noch zu fragen, was an 760 falsch war“): ein 👎 auf eine
    Meldung ohne Prüfpunkt, nach dem binnen 15 Minuten keine Nachricht des Chefs kam (als Antwort darauf oder ohne Bezug)."""
    if "👎" not in z[3]: return False
    bis = (datetime.datetime.strptime(z[1], "%Y-%m-%d %H:%M") + datetime.timedelta(minutes=15)).strftime("%Y-%m-%d %H:%M")
    return not any(n[2] == "nachricht" and z[1] <= n[1] <= bis and n[4] in ("", z[4]) for n in zeilen)


FRAGE = " – ohne Wort: im selben Zug nachfragen, was falsch ist (tools/meldung.sh --frage %s <Name> \"<Nr>: …?\"), Antwort mit in den Eintrag (1301)"


def offene_urteile():
    """1228: offene Urteile ohne Prüfpunkte als Text je Zeile, für Fords Stundenlauf (lauf.py URTEIL)."""
    offen, zeilen, kennung = offen_liste()
    aus = []
    for z in sorted(offen, key=lambda z: z[1]):
        mwann, nrn, name = kennung[z[4]]
        if PUNKT.match(nrn): continue
        sinn = "erledigt" if "✅" in z[3] else "falsch" if "👎" in z[3] else "gebilligt" if "👍" in z[3] else "Reaktion"
        aus.append("%s.%s., %s %s auf Meldung %s %s zu %s%s = %s, Nachricht %s" % (z[1][8:10], z[1][5:7], z[1][11:], z[3], name, mwann[11:], nrn,
                                                                         " (mehrdeutig)" if "," in nrn else "", sinn, z[4])
                   + (FRAGE % z[4] if ohne_wort(z, zeilen) else ""))
    return aus


def zeigen(minuten):
    """Zuordnung beim Zeigen aus meldungen.tsv (auch für früher ohne Zuordnung abgelegte Zeilen)."""
    offen, zeilen, kennung = offen_liste()
    grenze = (datetime.datetime.now(BERLIN) - datetime.timedelta(minutes=minuten)).strftime("%Y-%m-%d %H:%M")
    neu = [z for z in zeilen if z[1] >= grenze and z not in offen]
    if not offen and not neu: return

    def bezug(mid):
        if mid in kennung:
            mwann, nrn, name = kennung[mid]
            return "Meldung %s %s zu %s%s" % (name, mwann[11:], nrn, " (mehrdeutig)" if "," in nrn else "")
        return "Nachricht %s, ohne Zuordnung" % mid if mid else ""
    if offen:
        print("Telegram, offen (658, 1228: wer es sieht, trägt ins Vorgangsarchiv ein, mit „Nachricht <Kennung>“, Datei der Chefsache weg; dann ist es weg):")
        punkte = {}
        for z in sorted(offen, key=lambda z: z[1]):
            mwann, nrn, name = kennung[z[4]]
            m = PUNKT.match(nrn)
            if m:   # 1217: Prüfpunkte je Build und Absender in einer Zeile
                punkte.setdefault((name, m.group(1)), []).append("%s %s.%s" % (z[3], m.group(1), m.group(2)))
                continue
            sinn = "erledigt" if "✅" in z[3] else "falsch" if "👎" in z[3] else "gebilligt" if "👍" in z[3] else "Reaktion"
            tag = "%s.%s., %s" % (z[1][8:10], z[1][5:7], z[1][11:])
            print("  → %s: %s %s %s = %s, Nachricht %s%s" % (name, tag, z[3], bezug(z[4]), sinn, z[4],
                                                           FRAGE % z[4] if ohne_wort(z, zeilen) else ""))
        for (name, n), ps in sorted(punkte.items()):
            print("  → %s: Prüfliste t%s auf Telegram (👍 passt, 👎 falsch; vorgang.py build %s liest sie): %s" % (name, n, n, ", ".join(ps)))
    if neu:
        print("Telegram vom Chef (letzte %d Minuten; 👍 gebilligt, 👎 falsch, ✅ erledigt):" % minuten)
        for z in neu:
            if z[2] == "reaktion": print("  %s %s auf %s" % (z[1][11:], z[3], bezug(z[4])))
            else:
                b = bezug(z[4]) if z[4] else ""
                print("  %s „%s“%s" % (z[1][11:], z[3], (" (Antwort auf " + b + ")") if b else ""))


def main(a):
    minuten = 120
    if "--minuten" in a: minuten = int(a[a.index("--minuten") + 1])
    if os.environ.get("TELEGRAM_BOT_TOKEN"):
        try:
            ups = telegram("getUpdates", timeout=0, allowed_updates=json.dumps(["message", "message_reaction", "callback_query"]))
            if ups:
                if ablegen(zeilen_aus(ups, meldungen_je_kennung(streng=True))):
                    antworten(ups)
                    telegram("getUpdates", timeout=0, offset=max(u["update_id"] for u in ups) + 1, limit=1)
        except Exception as e:
            if "--still" not in a: print("reaktionen: nicht geholt (%s)" % str(e)[:120], file=sys.stderr)
    if "--still" not in a:
        try: zeigen(minuten)
        except Exception: pass


if __name__ == "__main__":
    main(sys.argv[1:])
