#!/usr/bin/env python3
"""Zug-Haken; Anhalten bei Fragen im Antworttext abgeschaltet seit 822 (Chef 10.11., 07:10), er zählt nur noch. Früher Chefsache-Haken (63, 65.8; Nutzer 15.10., 16:3x: „nur ständig dafür sorgen, von mir gegebene Anweisungen
nachzukontrollieren“). Läuft als Stop-Haken für alle Rollen und tut bei jedem Fehler still nichts.

Enthält die letzte Antwort eine Frage oder Empfehlung an den Nutzer, hält der Haken den Zug einmal an und nennt die
Nummern: Jede muss auf „Chefsache“ stehen (Datei docs/chefsache/<ordner>/<nr>-….md), bevor der Zug endet.
383 (Chef 27.10., 17:53): beim zweiten Beenden prüft der Haken nach, statt durchzulassen: jede genannte Nummer braucht eine
Datei in docs/chefsache/, ohne Nummer muss seit dem Anhalten eine Chefsache-Datei angelegt oder geändert sein; sonst hält er
ein zweites Mal an. Ausweg für Fehlalarm: die Nachantwort enthält „Keine Chefsache: <Grund>“ (gezählt). Beim dritten Beenden
lässt er immer durch (keine Schleife); Spalte zweitstopp im Zähler: frei, ausnahme, gehalten, durch.
Erkennt auch Bitten ohne Fragezeichen und ohne „du“ (Ford 27.10., 19:06: „Brauche vom Chef: … Bitte von Hand archivieren“).

347 (Chef 24.10., 16:30): Stempelprüfung und Zähler im selben Haken, ein gemeinsames Anhalten (Gegenprüfung 347.1 B):
- Steht am Anfang der Antwort ein Stempel „[TT.MM., HH:MM]“ außerhalb von Nachricht des Nutzers minus 1 Minute bis
  Zugende plus 2 Minuten, zählt der Haken das nur (Spalte daneben_min). Er hält dafür nicht an: die Antwort ist schon
  angezeigt, eine Wiederholung zeigte dem Chef alles doppelt (Chef 24.10., 21:15).
- Zähler: je Zugende eine Zeile nach ~/.bornim-regeltreue.tsv (Container; nichts im Chat). Vor Übergabe oder Neustart
  schreibt die Sitzung die Summe nach docs/LISTE-REGELTREUE.md: `python3 tools/zug-haken.py --summe <Rolle> [Sitzung]`.
"""
import datetime
import json
import os
import re
import statistics
import sys
import zoneinfo

BERLIN = zoneinfo.ZoneInfo("Europe/Berlin")
ZAEHLER = os.environ.get("BORNIM_REGELTREUE") or os.path.expanduser("~/.bornim-regeltreue.tsv")
KOPF = "zeit\tsitzung\tkontext_token\twoerter\tentschuldigung\tstempel\tdaneben_min\tangehalten\tzweitstopp\ttexte_im_zug\tohne_kopf"
STAND = os.environ.get("BORNIM_HAKEN63") or os.path.expanduser("~/.bornim-haken63.json")  # 383: was beim ersten Anhalten fehlte
CHEFSACHE = os.environ.get("BORNIM_CHEFSACHE") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "chefsache")
STEMPEL = re.compile(r"^\W*(?:\*\*[^*\n]{1,40}\*\*)?\s*\[(\d{1,2})\.(\d{1,2})\.,? (\d{1,2}):(\d{2})\]")
ENTSCHULD = re.compile(r"entschuldig|verzeih|tut mir (so |sehr )?leid|\bsorry\b|mein fehler", re.IGNORECASE)

# Frage an den Nutzer: Satz endet mit „?“ (nicht in Code oder Links); Empfehlung oder Vorschlag in eigenen Worten
FRAGE = re.compile(r"\?\s*(\*\*)?\s*$", re.MULTILINE)
EMPFEHLUNG = re.compile(r"empfehl|empfiehl|vorschlag|schlage .{0,30}vor|würde ich|zu entscheiden", re.IGNORECASE)
# Testbitte (D8.5): auch „Anzusehen“ gehört auf Chefsache
TEST = re.compile(r"\b(ansehen|anschauen|schau|sieh|teste\w*|anhören|hör\w*|ausprobier\w*|probier\w*)\b", re.IGNORECASE)
# Empfehlung und Testbitte zählen nur, wenn sie den Nutzer ansprechen (D8.6: Berichte zitieren Empfehlungen)
ANSPRACHE = re.compile(r"\b(du|dir|dich|dein\w*)\b", re.IGNORECASE)
# Themennummern wie 68n, 72s.1, D3.13, 90a, 7.2
NUMMER = re.compile(r"\b(D?\d{1,3}[a-z]?(?:\.\d{1,2})?[a-z]?)\b")
FREI = re.compile(r"vorrat leer|weiter in .{0,80}: https://", re.IGNORECASE)
# 383: Bitte ohne Fragezeichen und ohne „du“ (Ford 19:06 „Brauche vom Chef: … Bitte von Hand archivieren oder den Satz … geben“)
BITTE = re.compile(r"\b(brauche|benötige)\b.{0,30}\b(chef|dir|euch)\b|\bvom chef\b|\bfür den chef\b|\bchef (muss|soll|möge)|"
                   r"(^|[.:!]\s+)bitte\b|\bfreigabe\b|\bfreigeben\b", re.IGNORECASE | re.MULTILINE)
AUSNAHME = re.compile(r"keine chefsache:\s*\S", re.IGNORECASE)


def letzter_text(pfad):
    text = ""
    with open(pfad, encoding="utf-8", errors="replace") as f:
        for zeile in f:
            if '"assistant"' not in zeile:
                continue
            try:
                d = json.loads(zeile)
            except ValueError:
                continue
            if d.get("type") != "assistant" or d.get("isSidechain"):
                continue
            teile = [c.get("text", "") for c in (d.get("message") or {}).get("content") or []
                     if isinstance(c, dict) and c.get("type") == "text"]
            if any(t.strip() for t in teile):
                text = "\n".join(teile)
    return text


def protokoll(pfad):
    """Zeit der letzten Nachricht des Nutzers (keine Werkzeugergebnisse) und Kontextgröße der letzten Antwort."""
    frage, ctx = None, 0
    with open(pfad, encoding="utf-8", errors="replace") as f:
        for zeile in f:
            try:
                d = json.loads(zeile)
            except ValueError:
                continue
            if d.get("isSidechain"):
                continue
            m = d.get("message") or {}
            if d.get("type") == "user" and not d.get("isMeta") and not d.get("isCompactSummary"):
                c = m.get("content")
                if isinstance(c, str) or (isinstance(c, list) and c and not any(isinstance(x, dict) and x.get("type") == "tool_result" for x in c)):
                    try:
                        frage = datetime.datetime.fromisoformat(d["timestamp"].replace("Z", "+00:00")).astimezone(BERLIN)
                    except (KeyError, ValueError):
                        pass
            elif d.get("type") == "assistant" and m.get("usage"):
                u = m["usage"]
                ctx = sum(int(u.get(k) or 0) for k in ("input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens")) or ctx
    return frage, ctx


KOPF_NAME = re.compile(r"^\W*\*\*[^*\n]{1,40}\*\*\s*\[\d{1,2}\.\d{1,2}\.,? \d{1,2}:\d{2}\]")  # 462.1 (D59.2): Name und Zeit


def texte_im_zug(pfad):
    """462.1 (D59.1): (Texte des Zugs seit der letzten Nachricht des Nutzers, davon ohne Kopf „**Name** [Zeit]“);
    zählt auch Zwischenmeldungen, nicht nur die letzte."""
    texte = []
    with open(pfad, encoding="utf-8", errors="replace") as f:
        for zeile in f:
            try:
                d = json.loads(zeile)
            except ValueError:
                continue
            if d.get("isSidechain"):
                continue
            c = (d.get("message") or {}).get("content")
            if d.get("type") == "user" and not d.get("isMeta") and (isinstance(c, str) or (
                    isinstance(c, list) and c and not any(isinstance(x, dict) and x.get("type") == "tool_result" for x in c))):
                texte = []
            elif d.get("type") == "assistant" and isinstance(c, list):
                t = "\n".join(x.get("text", "") for x in c if isinstance(x, dict) and x.get("type") == "text").strip()
                if t:
                    texte.append(t)
    return len(texte), sum(1 for t in texte if not KOPF_NAME.match(t))


# 1732 (Chef 19.11., 21:25 „wieso muss ich dir jedes Mal sagen, hey, bitte lass das mal gegenprüfen?“): Antwort von Sokrates mit
# „Votum“ ohne Zeile „Gegengeprüft:“ hält einmal an. Muster wie Ausgabe-Prüfungen anderer (Stop-Haken mit decision block, z. B.
# Antwort-Linter; Guardrails „output rails“: Antwort prüfen, bei Mangel nachfordern); beim zweiten Beenden durch (keine Schleife).
SOKRATES_KOPF = re.compile(r"^\W*\*\*Sokrates\*\*\s*\[")
VOTUM = re.compile(r"\bVotum\b")
GEGENGEPRUEFT = re.compile(r"(?m)^[\W_]*Gegengepr(?:ü|ue)ft\b[^\n]*:")


def offen_an_sokrates(t):
    """2198 (Chef 👍 02.12., 21:26, Nachricht 5367): Antwort von Sokrates, solange uebergabe.py offen Sokrates eine Zeile zeigt
    (lokal, ohne Netz): Grund zum Anhalten mit den Zeilen; sonst und bei jedem Fehler None. Muster 2139 (gepusht-haken.py)."""
    if not t or not SOKRATES_KOPF.match(t.lstrip()):
        return None
    try:
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        import uebergabe
        z = uebergabe.offen_lokal("Sokrates")
    except Exception:
        return None
    if not z:
        return None
    return ("2198: offene Übergabe an Sokrates (%s%s). Erst annehmen und bearbeiten (`vorgang.py offen Sokrates`), dann noch einmal beenden."
            % ("; ".join("%s %s" % (k, w[:80]) for k, w in z[:5]), " …" if len(z) > 5 else ""))


SCHARF = os.path.join(os.path.dirname(os.path.abspath(__file__)), "1727-SCHARF")


def votum_ohne_gegenpruefung(t, scharf=None):
    """Grund zum Anhalten oder None (1732). 1943 (Chef 22.11., 10:39: Gegenprüfen nur für den Umbau 1727): schweigt, sobald
    tools/1727-SCHARF steht."""
    if (os.path.isfile(SCHARF) if scharf is None else scharf):
        return None
    if not t or not SOKRATES_KOPF.match(t.lstrip()):
        return None
    ohne = re.sub(r"```.*?```|`[^`\n]*`|„[^“\n]*“", " ", t, flags=re.S)  # Code und Zitate („Votum“ als Wort im Zitat) zählen nicht
    if not VOTUM.search(ohne) or GEGENGEPRUEFT.search(t):
        return None
    return ("1732 (Chef 19.11., 21:25): Votum ohne Zeile „Gegengeprüft: <Datei>“. Vorschlag erst an einen frischen Prüfer "
            "(gegen Repo und ganzen Entwurf), dann im Chat „Gegengeprüft: <Datei>“ und dein Wort je Befund nachsenden "
            "(ROLLE-BERATUNG-START.md). Kein Vorschlag, der etwas festlegt: einmal „Gegengeprüft: entfällt, <Grund>“.")


def stempel_pruefen(t, frage, jetzt):
    """(gefunden, Minuten daneben) für den Stempel am Anfang der Antwort; daneben 0 = in Ordnung."""
    m = STEMPEL.match(t.lstrip())
    if not m or frage is None:  # ohne Zeit der Nachricht nicht anhalten
        return 0, 0
    tag, mon, h, mi = (int(x) for x in m.groups())
    kandidaten = []
    for jahr in (jetzt.year - 1, jetzt.year, jetzt.year + 1):  # Jahreswechsel
        try:
            kandidaten.append(datetime.datetime(jahr, mon, tag, h, mi, tzinfo=BERLIN))
        except ValueError:
            pass
    if not kandidaten:
        return 1, 9999
    st = min(kandidaten, key=lambda x: abs((x - jetzt).total_seconds()))
    von = frage - datetime.timedelta(minutes=1)
    bis = jetzt + datetime.timedelta(minutes=2)
    if st < von:
        return 1, int((von - st).total_seconds() // 60) + 1
    if st > bis:
        return 1, int((st - bis).total_seconds() // 60) + 1
    return 1, 0


def zaehlen(werte):
    try:
        neu = not os.path.exists(ZAEHLER)
        with open(ZAEHLER, "a", encoding="utf-8") as f:
            if neu:
                f.write(KOPF + "\n")
            f.write("\t".join(str(w) for w in werte) + "\n")
    except OSError:
        pass


def summe(rolle, sitzung=None):
    """Eine Zeile für docs/LISTE-REGELTREUE.md: die genannte Sitzung, sonst die zuletzt gezählte."""
    try:
        zeilen = [z.rstrip("\n").split("\t") for z in open(ZAEHLER, encoding="utf-8")][1:]
    except OSError:
        print("keine Zählung in " + ZAEHLER)
        return
    je = {}
    for z in zeilen:
        if len(z) >= 8:
            je.setdefault(z[1], []).append(z)
    if not je:
        return
    sid = next((k for k in je if sitzung and k.startswith(sitzung)), None) or zeilen[-1][1]
    for sid, zz in [(sid, je[sid])]:
        zweit = [z[8] for z in zz if len(z) > 8 and z[8]]  # 383: Nachprüfung beim zweiten Beenden, keine eigenen Züge
        zz = [z for z in zz if not (len(z) > 8 and z[8])] or zz
        w = [int(z[3]) for z in zz]
        st = [z for z in zz if z[5] == "1"]
        mit = [z for z in zz if len(z) > 10 and z[9].isdigit() and z[10].isdigit()]  # D63.4: Spalten aus 462.1
        print("| %s | %s | %s | %d | %d | %d | %d | %d/%d | %d | %d/%d/%d | %s |" % (
            datetime.datetime.now(BERLIN).strftime("%d.%m., %H:%M"), rolle, sid[:12], len(zz), int(statistics.median(w)),
            max(w), sum(int(z[4]) for z in zz), sum(1 for z in st if z[6] != "0"), len(st), max(int(z[2]) for z in zz) // 1000,
            zweit.count("gehalten"), zweit.count("ausnahme"), zweit.count("durch"),
            "%d/%d" % (sum(int(z[10]) for z in mit), sum(int(z[9]) for z in mit)) if mit else "–"))


def main():
    try:
        e = json.load(sys.stdin)
        t = e.get("last_assistant_message") or letzter_text(e["transcript_path"])
        if e.get("stop_hook_active"):
            return  # 822: ohne Anhalten kein zweites Beenden
            grund, wort = zweitstopp(e, t)
            if wort:
                zaehlen([datetime.datetime.now(BERLIN).strftime("%Y-%m-%d %H:%M"), str(e.get("session_id", "?"))[:40], 0, 0, 0, 0, 0,
                         1 if grund else 0, wort])
            if grund:
                print(json.dumps({"decision": "block", "reason": grund}))
            return
        gruende = []
        try:
            jetzt = datetime.datetime.now(BERLIN)
            frage, ctx = protokoll(e["transcript_path"]) if e.get("transcript_path") else (None, 0)
            gef, daneben = stempel_pruefen(t or "", frage, jetzt)
            if not KOPF_NAME.match((t or "").lstrip()):
                gef = 0  # 462.1 (D59.2): Zeit ohne Name zählt nicht als Kopf
            try:
                zug = list(texte_im_zug(e["transcript_path"])) if e.get("transcript_path") else ["", ""]
            except OSError:
                zug = ["", ""]
            ohne_code = re.sub(r"```.*?```", " ", t or "", flags=re.S)
            werte = [jetzt.strftime("%Y-%m-%d %H:%M"), str(e.get("session_id", "?"))[:40], ctx, len(ohne_code.split()),
                     1 if ENTSCHULD.search(t or "") else 0, gef, daneben]
        except Exception:
            werte, zug = None, ["", ""]
        chef = None  # 822 (Chef 10.11., 07:10 „822 Haken abschalten“): Chefsache-Erkennung im Antworttext hält nicht mehr an; Zähler bleibt
        if chef:
            gruende.append(chef)
        if (vg := votum_ohne_gegenpruefung(t)):  # 1732
            gruende.append(vg)
        if (os_ := offen_an_sokrates(t)):  # 2198
            gruende.append(os_)
        st = stand_lesen()  # 383: Stand für die Nachprüfung beim zweiten Beenden; ohne Anhalten alten Stand löschen
        if chef:
            st[str(e.get("session_id", "?"))] = {"nummern": erkennen(t)[1], "zeit": datetime.datetime.now().timestamp()}
        else:
            st.pop(str(e.get("session_id", "?")), None)
        stand_schreiben(st)
        if werte:
            zaehlen(werte + [1 if gruende else 0, ""] + zug)
        if gruende:
            print(json.dumps({"decision": "block", "reason": " · ".join(gruende)}))
    except Exception:
        return


def erkennen(t):
    """(Bitte an den Nutzer erkannt, Nummern) für die Antwort t (63, 383)."""
    if not t or FREI.search(t):
        return False, []
    ohne = re.sub(r"`[^`]*`|\]\([^)]*\)|https?://\S+|\[\d{1,2}\.\d{1,2}\.,? ?\d{1,2}:\d{2}\]|\b\d+\.\d+\.\d+\b|\b\d{1,2}\.\d{1,2}\.", "", t)
    # Empfehlung und Testbitte nur, wenn derselbe Satz den Nutzer anspricht (ein „du“ irgendwo reichte nicht)
    saetze = re.split(r"(?<=[.!?:;])\s+|\n+| – ", ohne)
    bitte = any((EMPFEHLUNG.search(z) or TEST.search(z)) and ANSPRACHE.search(z) for z in saetze) or bool(BITTE.search(ohne))
    if not (FRAGE.search(ohne) or bitte):
        return False, []
    return True, sorted({n for n in NUMMER.findall(ohne) if re.search(r"[a-zA-Z.]", n)})


def chefsache(t):
    """Grund zum Anhalten, wenn die Antwort eine Frage oder Empfehlung an den Nutzer enthält (63), sonst None."""
    ja, nummern = erkennen(t)
    if not ja:
        return None
    liste = ", ".join(nummern[:12]) or "keine Nummer gefunden"
    return ("Chefsache-Haken (63): Deine Antwort enthält eine Frage, Bitte oder Empfehlung an den Nutzer (Nummern: "
                  + liste + "). Steht jede davon auf „Chefsache“ (Datei docs/chefsache/entscheiden/, ansehen/ oder tun/<nr>-….md) und hat eine "
                  "Zeile mit Nummer in der Vorgangsliste (`vorgang.py --rolle <Rolle>`, 275.2)? Gilt auch für Testbitten („Anzusehen“). Fehlt etwas: jetzt eintragen und pushen, ohne es im Chat zu erwähnen. Ohne "
                  "Nummer: erst Nummer vergeben. Beim zweiten Beenden prüft der Haken die Dateien nach (383). Ist es keine Frage an den Nutzer "
                  "oder nur eine Antwort auf seine Frage ohne Handlung für ihn (695: dann nur Telegram, keine Datei): "
                  "schreibe nur „Keine Chefsache: <Grund>“. Die Antwort nie wiederholen, der Chef hat sie schon.")


def chefdatei(nr):
    """Liegt zu nr (72s.1, 376.1) eine Datei docs/chefsache/<ordner>/<nr ohne Punkt>-….md?"""
    k = nr.replace(".", "").lower()
    try:
        for ordner in os.listdir(CHEFSACHE):
            d = os.path.join(CHEFSACHE, ordner)
            if os.path.isdir(d) and any(n.lower().endswith(".md") and n.lower().split("-")[0].removesuffix(".md") == k for n in os.listdir(d)):
                return True
    except OSError:
        return True  # ohne Chefsache-Ordner nie anhalten
    return False


def chefsache_neu_seit(t0):
    """Wurde seit t0 (Unix-Zeit) eine Datei in docs/chefsache/ angelegt oder geändert?"""
    try:
        for wurzel, _, dateien in os.walk(CHEFSACHE):
            if any(os.path.getmtime(os.path.join(wurzel, n)) >= t0 for n in dateien if n.endswith(".md")):
                return True
    except OSError:
        return True
    return False


def stand_lesen():
    try:
        return json.load(open(STAND, encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def stand_schreiben(d):
    try:
        json.dump(d, open(STAND, "w", encoding="utf-8"))
    except OSError:
        pass


def zweitstopp(e, t):
    """383: (Grund zum zweiten Anhalten oder None, Wort für die Zählspalte) beim Beenden nach einem Anhalten."""
    sid = str(e.get("session_id", "?"))
    st = stand_lesen()
    alt = st.get(sid)
    if not alt:
        return None, ""
    if alt.get("zweimal"):  # drittes Beenden: immer durch, keine Schleife
        st.pop(sid, None); stand_schreiben(st)
        return None, "durch"
    if AUSNAHME.search(t or ""):
        st.pop(sid, None); stand_schreiben(st)
        return None, "ausnahme"
    nummern = alt.get("nummern") or []
    fehlt = [n for n in nummern if not chefdatei(n)]
    if (nummern and not fehlt) or (not nummern and chefsache_neu_seit(alt.get("zeit", 0))):
        st.pop(sid, None); stand_schreiben(st)
        return None, "frei"
    alt["zweimal"] = True; st[sid] = alt; stand_schreiben(st)
    was = ("ohne Datei in docs/chefsache/: " + ", ".join(fehlt)) if nummern else "ohne Nummer, und seit dem Anhalten keine Chefsache-Datei angelegt"
    return ("Chefsache-Haken (63, nachgeprüft 383): Deine Bitte an den Chef steht noch nicht auf Chefsache (" + was + "). "
            "Der Chef sieht nur Telegram und die Chefsache, nicht diesen Chat (369). Datei anlegen (docs/chefsache/README.md), Zeile in der Vorgangsliste (`vorgang.py warte <Nr> Chef`), pushen. "
            "War es keine Bitte an den Chef oder nur eine Antwort auf seine Frage (695: Telegram, keine Datei): schreibe nur „Keine Chefsache: <Grund>“ (wird gezählt)."), "gehalten"


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "--summe":
        summe(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else None)
    else:
        main()
