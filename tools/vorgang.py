#!/usr/bin/env python3
"""Die eine Vorgangsliste lesen und schreiben (275, 275.2): gezielt statt ganze Listen lesen (Chef 27.10., 15:11).

Lesen:
  vorgang.py NR [NR …]                 je Nummer: Zeile der Liste (Felder, Grund), Archivzeile, Absätze „Zu NR“ und „Alt NR“ in den Vorräten,
                                       Einträge im Vorgangsarchiv, Chefsache-Dateien, Zeilen, die auf NR warten
  vorgang.py --rolle ROLLE [--startbar] [--alle] eigene Zeilen in Vorrangfolge, dann fremde, die auf ROLLE warten (statt den Vorrat zu lesen);
    Kür nur als Zahl, solange irgendwo Muss/Eilt startbar ist (2052), --alle zeigt sie
  vorgang.py pruefen                    Formprüfung der ganzen Liste (Exit 1 bei Fehlern)
Schreiben (Chef 27.10., 15:20: nur über dieses Werkzeug; danach committen und pushen):
  vorgang.py neu "Titel" "Bereich" KL "Besitzer" [--nr NR] [--oben]   neue Zeile (Stand startbar); ohne --nr die nächste freie Nummer
                                       aus ARBEIT-BETRIEB.md (zählt hoch; gilt erst, wenn der Zähler auf origin/main gepusht ist, 940); ans Ende der Zeilen des Besitzers (--oben: an den Anfang)
  vorgang.py stand NR "Stand"          Wort der Liste, dahinter nach Komma ein kurzer Zusatz; „gebaut“ nur mit „Geprüft an: <Link|Lauf|Commit>“
                                       (340.4); „wartet auf X[: …]“ setzt Wort „wartet“ und das Feld
  vorgang.py warte NR "X, Y" | –       Feld „wartet auf“: Nummer, Rolle, Datum TT.MM.[ HH:MM], t<Build> oder Chef[ <Datei>] (Automatik A)
  vorgang.py setze NR feld=wert …      titel, besitzer, kl, stand, warte, zweig, build, bereich
  vorgang.py klasse NR Krit|Jetzt|Eilt|M|K [--sitzung ROLLE]   M?-Entscheid (190.8); Stufe 2066: Krit vor Jetzt (nur Sokrates mit
                                       `--sitzung Sokrates` und „jetzt“ unter „## Chefworte“, auch für setze kl=Jetzt) vor Eilt
  vorgang.py rang NR oben|unten|vor NR2|nach NR2   Vorrang unter den Zeilen desselben Besitzers
  vorgang.py ordnen                    je Besitzer nach startbar.rang (2066: Krit, Jetzt, Eilt, Muss, M?, Kür, „nach Meilenstein“, dann Block), Folge innerhalb bleibt (1543; auch nach
                                       „klasse“ und in jedem Lauf von lauf.py --aufraeumen/--sperre)
  vorgang.py fertig NR                 Stand „erledigt“ (ins Archiv schiebt lauf.py --aufraeumen); nennt Absätze „Zu NR“
  vorgang.py greift NR LAUF            Diogenes nach „greift“ im Bereich B: „erledigt, greift Lauf N“ (724 A, 755)
  vorgang.py bautest NR LAUF           Diogenes bestätigt „ohne dich“ am Lauf der APK (Laufnachweis, grün): „erledigt, Bautest Lauf N“ (1128 A)
  vorgang.py build N --mit NR,NR …     Testbuild N trägt diese Vorgänge: Build N, Stand „zu testen“
  vorgang.py build N [--datei PFAD] [--probe]   Automatik B nach dem Test des Chefs: liest die Prüfliste ansehen/tN-….md (auch gelöscht,
                                       aus Git) mit Abschnitt „## Ergebnis“ („- N.k ✓“, „- N.k ✗ <Fund>“, „- Rest ✓“) oder Spalte „Chef“,
                                       dazu 👍/👎 des Chefs auf „tN.k:“-Meldungen für Punkte ohne Ergebnis (1217; „Rest ✓“ gilt danach);
                                       je Vorgang mit Build N: alle Punkte ✓ → erledigt; ein ✗ → startbar (schlägt jedes ✓ und den Zweig claude/build-N, 1230) mit dem Fund (Absatz „Zu NR, von Chef
                                       (Fund tN.k …)“ beim Besitzer); ohne Rückmeldung → „zu testen“ ohne Build, startbar für den Besitzer (1332);
                                       Handypunkt ohne Ergebnis → bleibt „zu testen“ mit Build N, Liste bleibt in ansehen/ (1277).
                                       Genannte Nummern ohne Build N bleiben unverändert (D80.1). Erst danach den Archiveintrag tN
                                       committen; sonst hält die Commit-Prüfung an.
  vorgang.py archivbereich [NR=Bereich …]   Bereichsfeld im Archiv (LISTE-VORGAENGE-ARCHIV.md): jedes ungültige nach
                                       bereiche.einordnen(), die genannten Nummern fest (686, D90.3); meldet, was „? unbekannt“ bleibt
Übergabe (1760, 1727 Gesamtbild 3.3 Fassung 2; Zeile in docs/vorgang/NR.md, gepusht wie der Zähler, Nachricht nur Wecker):
  vorgang.py uebergabe NR AN "was"     Zeile „offen“, dann WECKER-Zeilen (send_message „sieh in NR (Kennung)“ an die Sitzung aus der Besetzung)
                                       AN (1946): Arbeitsplaner, Disponent, Prüfer, Tester, Sokrates, Fachkraft oder ein Fachprofil
                                       (Regeln, Kampf, Figur, Kataloge, Welt, Klang, Oberfläche, Story, Technik, Werkzeug); alte Namen
                                       (Spike = Technik, Diogenes = Prüfer, Ford = Disponent …) nur bis zur Umschaltung
Build-Aufträge und Testmeldungen (1949): Nummer B<n> für Build n (B300, nie 300: das ist ein anderer Vorgang); auftrag, rueckmeldung,
  uebergabe nehmen B<n> ohne Zeile in der Vorgangsliste, Datei docs/vorgang/B<n>.md; Empfänger des Build-Auftrags: Technik
  vorgang.py annehmen KENNUNG [--frist MIN] · verlaengern KENNUNG [--frist MIN] · erledigt KENNUNG [SITZUNG: Pflicht bei „Fachkraft starten“, 2042] · freigeben (vor „Nachfolger:“)
  vorgang.py offen [AN] [--alle] [--sitzungen DATEI …]   offene Zeilen (höchstens 5 Zeilen Ausgabe ohne --alle, 2042 e); abgelaufene Frist eines ruhenden Halters wird wieder offen
                                       (Einzelheiten: tools/uebergabe.py)
  vorgang.py chefwort NR "Wortlaut" [--zeit "TT.MM., HH:MM"] [--sitzung ROLLE]   Chefwort wörtlich in docs/vorgang/NR.md und
                                       offene Zeile an den Arbeitsplaner (1762 Haken D; Einzelheiten: tools/chefwort.py)
  vorgang.py rueckmeldung NR "Text" [--sitzung ROLLE]   Rückmeldung wörtlich in docs/vorgang/NR.md; „steckt fest“, „Frage“,
                                       „wirkt nein“ → Zeile an Sokrates, „nein, Auftrag“ → Arbeitsplaner; Obergrenzen A, B → ruht, beim
                                       Chef (1763; Einzelheiten: tools/rueckmeldung.py)
Auftrag und Schließen (1739, Bauliste 1727 Gesamtbild 7.1; Einzelheiten: tools/auftrag.py):
  vorgang.py auftrag NR [--datei PFAD|- [--pruefen]]   ohne Datei den neuesten Auftrag (ohne Auftrag die Vorlage),
                                       fünf Lehren voll, Rest als Nummer; mit Datei prüfen (Felder, „Zurück“) und als „## Auftrag“
                                       in docs/vorgang/NR.md eintragen, ältere Fassungen und erledigte Rückmeldungen ins Archiv (gepusht); NR muss in
                                       der Liste oder im Archiv stehen, auch mit --pruefen (1944), oder B<n> sein (1949)
  vorgang.py schliessen NR "Grund"     Stand „erledigt“ wie fertig, Grund als Zeile „Geschlossen“ in docs/vorgang/NR.md
Lehrenbuch docs/LISTE-LEHREN.md (1739, Archiv „Lehrenbuch“ 21.11., 14:19; Einzelheiten: tools/lehren.py):
  vorgang.py lehre suche WORT …        freie Suche · lehre bereich NR  Lehren des Bereichs von NR nach Rangfolge
  vorgang.py lehre roh NR "Anlass" "Ursache und Satz"   rohe Zeile anhängen (sonst automatisch bei Rückmeldung und Schließen)
  vorgang.py lehre zuordnen R<n> L<n> | --neu "Stichworte" "Lehre" | --keine "Grund"   Wirkung „wirkt nein“/„nicht gefunden“
                                       an Sokrates
  vorgang.py --hilfe                   diese Hilfe
  --rolle ROLLE ist Pflicht, wo eine Nummer mehrfach steht (nur Pflege).
"""
import difflib, os, re, sys, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import startbar
import bereiche  # 651
import uebergabe  # 1760

DOCS = startbar.DOCS
ROLLEN = startbar.BESITZER

def text_liste():
    return startbar.lesen(startbar.LISTE)

def schreiben(name, text):
    open(os.path.join(DOCS, name), "w", encoding="utf-8").write(text)
    if name == startbar.LISTE: startbar.liste_merken(DOCS)
    startbar.neu_laden()

def finden(nr, rolle=None):
    zs = [d for d in startbar.vorgangsliste(text_liste()) if d["nr"] == nr and (not rolle or d["besitzer"].lower() == rolle.lower())]
    if not zs: sys.exit("vorgang.py: %s steht nicht in %s%s (neu: vorgang.py neu …)" % (nr, startbar.LISTE, (" bei " + rolle) if rolle else ""))
    if len(zs) > 1: sys.exit("vorgang.py: %s steht mehrfach (%s), nichts geschrieben; Aufruf mit --rolle" % (nr, ", ".join(d["besitzer"] for d in zs)))
    return zs[0]

def titel_fehler(titel):
    """2134: eine Regel mit dem Test (lauf.titel_fehler); Grund oder None."""
    import lauf
    return lauf.titel_fehler(titel)

def fehler_oder(d, alt=None):
    alle = set(startbar.VORG) | {x["nr"] for x in startbar.zeilen_liste()}
    f = startbar.pruefen_zeile(dict(d, zeile=startbar.zeile_text(d), spalten=len(startbar.SPALTEN_NEU if startbar.NEU else startbar.SPALTEN)), alle)
    # Chef nur mit Datei (275.2): beim Schreiben streng, beim Lesen erfüllt sie sich (Datei weg)
    for t in d["warte"]:
        if startbar.art(t) == "chef" and (alt is None or t not in alt["warte"]):
            teile = t.split(" ", 1)
            if not startbar.chef_datei(teile[1] if len(teile) > 1 else d["nr"]):
                f.append("„wartet auf %s“ ohne Datei in docs/chefsache/ (erst die Datei anlegen, 275.2)" % t)
    if f: sys.exit("vorgang.py: %s nicht geschrieben: %s" % (d["nr"], "; ".join(f)))

def ersetzen(alt, neu, wer=None):
    if startbar.NEU:  # 1893: Eilt ist Kl. der neuen Liste (nur Wort des Chefs); Block und Besitzer folgen dem Bereich; Build in die Vorgangsdatei
        if neu.get("kl") in startbar.VORRANG_KL:  # 2066: Krit, Jetzt, Eilt zählen als Muss, die Kl. bleibt in d["stufe"]
            if neu["kl"] == "Jetzt" and (alt.get("stufe") != "Jetzt" or not alt.get("eilt")): jetzt_pruefen(neu["nr"], wer)
            neu["stufe"] = neu["kl"]; neu["kl"] = "M"; neu["eilt"] = True
        elif neu.get("kl") != alt.get("kl"): neu["eilt"] = False; neu.pop("stufe", None)
        if neu.get("bereich") != alt.get("bereich") or not neu.get("block"):
            neu["block"] = startbar.block_von(neu["nr"], neu["bereich"])
        neu["besitzer"] = startbar.themenbloecke()[0].get(neu["block"], "Arbeitsplaner")
        if (neu.get("build") or "–") != (alt.get("build") or "–"): build_in_datei(neu["nr"], neu.get("build") or "–")
    neu["wort"] = startbar.wort_von(neu["stand"]); neu["zusatz"] = startbar.zusatz_von(neu["stand"])
    fehler_oder(neu, alt)
    L = text_liste().split("\n")
    if L[alt["i"]] != alt["zeile"]: sys.exit("vorgang.py: Liste hat sich beim Lesen geändert, nichts geschrieben")
    L[alt["i"]] = startbar.zeile_text(neu)
    schreiben(startbar.LISTE, "\n".join(L))

def build_in_datei(nr, build):
    """1893: Build der neuen Liste steht in docs/vorgang/NR.md als Zeile „- Build: <n>“ (letzte gilt; startbar.build_aus_datei)."""
    p = os.path.join(DOCS, "vorgang", "%s.md" % nr)
    try: t = open(p, encoding="utf-8").read()
    except OSError: t = "# %s\n\nVorgangsdatei (1727 Gesamtbild 0a). Übergaben schreibt nur `vorgang.py` (1760).\n" % nr
    if "## Build" not in t: t = t.rstrip("\n") + "\n\n## Build\n"
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "w", encoding="utf-8").write(t.rstrip("\n") + "\n- Build: %s\n" % build)

def warte_aus(text):
    t = text.strip()
    return [] if t in ("", "–", "-") else [x.strip() for x in t.split(",") if x.strip()]

GEPRUEFT = startbar.GEPRUEFT

def commit_nicht_gepusht(stand):
    """1400: der Commit hinter „Geprüft an:“ muss auf einem Zweig von origin liegen; ein Rebase danach ändert sonst die Kennung."""
    m = re.search(r"Geprüft an:?\s*`?([0-9a-f]{7,40})`?(?![\w/])", stand)
    if not m: return None
    def auf_origin():
        r = subprocess.run(["git", "-C", DOCS, "branch", "-r", "--contains", m.group(1)], capture_output=True, text=True, timeout=30)
        return r.returncode == 0 and r.stdout.strip() != ""
    try:
        if auf_origin(): return None
        subprocess.run(["git", "-C", DOCS, "fetch", "-q", "origin"], capture_output=True, timeout=60)
        return None if auf_origin() else m.group(1)
    except (OSError, subprocess.SubprocessError):
        return None   # ohne Netz nicht sperren

def stand_pruefen(stand, nr):
    w = startbar.wort_von(stand)
    if not w: sys.exit("vorgang.py: Stand muss mit einem Wort der Liste beginnen (%s)" % ", ".join(startbar.WORTE))
    if "|" in stand or "\n" in stand: sys.exit("vorgang.py: Stand ohne | und Zeilenumbruch")
    if w == "gebaut" and not GEPRUEFT.search(stand):  # 340.4 (Chef 02.11., 19:44, „340.2 ja“, B)
        sys.exit("vorgang.py: „gebaut“ braucht „Geprüft an: <Link, Lauf-Nummer oder Commit>“ im Stand (340.4)")
    if (fehlt := commit_nicht_gepusht(stand)):  # 1400 (D261.1): Kurzform vor einem Rebase nennt später einen Commit, den es nicht gibt
        sys.exit("vorgang.py: Commit %s steht auf keinem Zweig von origin; erst pushen (nie danach rebasen), dann „Geprüft an: <Commit>“ (1400)" % fehlt)
    if len(startbar.zusatz_von(stand)) > 120: sys.exit("vorgang.py: Zusatz über 120 Zeichen; Einzelheiten als „Zu %s“ in den Vorrat" % nr)
    return w

COMMIT_GEPRUEFT = re.compile(r"Geprüft an:?\s*`?([0-9a-f]{7,40})`?(?![\w/])")

def pruefer_bei_gebaut(nr, alt, neu, text=None):
    """2041 a (Chef 25.11., 20:48): Stand wird „gebaut“ mit Commit → sofort eine Zeile an den Prüfer (bisher fing liegt.py erst nach
    24 h, Fälle 1301, 1387, 1642, 1643); nicht, wenn der Stand schon „gebaut“ war oder eine Prüferzeile der Nummer offen ist. Kennung oder None."""
    if startbar.wort_von(neu) != "gebaut" or startbar.wort_von(alt or "") == "gebaut": return None
    m = COMMIT_GEPRUEFT.search(neu)
    if not m: return None
    if text is None:
        try: text = open(os.path.join(DOCS, "vorgang", nr + ".md"), encoding="utf-8").read()
        except OSError: text = ""
    if any(z["an"] == "Prüfer" and (uebergabe.ist_offen(z["z"]) or z["z"].startswith("angenommen")) for z in uebergabe.zeilen(text)): return None
    try: return uebergabe.uebergabe(nr, "Prüfer", "prüfen: Stand „gebaut“, Geprüft an %s (vorgang.py stand, 2041 a)" % m.group(1))
    except uebergabe.Fehler as e:
        print("WARNUNG Prüferzeile %s nicht angelegt: %s (2041 a; von Hand: vorgang.py uebergabe %s Prüfer „prüfen: …“)" % (nr, e, nr)); return None

def stand_setzen(nr, stand, rolle=None):
    d = finden(nr, rolle)
    n = dict(d)
    m = re.match(r"\s*wartet auf\s+(.+?)(?::\s*(.*))?$", stand)
    if m and not startbar.art(m.group(1).split(",")[0].strip()) is None:  # alte Gewohnheit „wartet auf 625: …“
        n["warte"] = warte_aus(m.group(1)); stand = "wartet" + ((", " + m.group(2)) if m.group(2) else "")
    if stand_pruefen(stand, nr) == "erledigt" and (sp := rest_sperre(nr, d)):   # 1153
        sys.exit("vorgang.py: " + sp)
    n["stand"] = stand
    ersetzen(d, n)
    print("vorgang.py: %s (%s) Stand „%s“%s" % (nr, d["besitzer"], stand, (", wartet auf " + ", ".join(n["warte"])) if n["warte"] else ""))
    if stand_pruefen(stand, nr) == "erledigt": uebergaben_schliessen(nr, "Vorgang %s erledigt (vorgang.py stand)" % nr)  # 2012 (4)
    pruefer_bei_gebaut(nr, d["stand"], stand)  # 2041 a

def warte_setzen(nr, feld, rolle=None):
    d = finden(nr, rolle)
    n = dict(d, warte=warte_aus(feld))
    ersetzen(d, n)
    print("vorgang.py: %s (%s) wartet auf %s" % (nr, d["besitzer"], ", ".join(n["warte"]) or "–"))

FELDER = {"titel": "titel", "besitzer": "besitzer", "kl": "kl", "klasse": "kl", "stand": "stand", "warte": "warte", "wartet": "warte",
          "zweig": "zweig", "build": "build", "bereich": "bereich"}

def setzen(nr, paare, rolle=None, wer=None):
    d = finden(nr, rolle); n = dict(d)
    for p in paare:
        k, _, v = p.partition("=")
        if k not in FELDER: sys.exit("vorgang.py: Feld „%s“ unbekannt (%s)" % (k, ", ".join(sorted(set(FELDER)))))
        k = FELDER[k]
        if k == "besitzer" and startbar.NEU: sys.exit("vorgang.py: neue Liste (1727): Besitzer folgt dem Bereich (Block, Fachprofil); `vorgang.py setze %s bereich=<Bereich>`" % nr)
        if k == "warte": n[k] = warte_aus(v)
        elif k == "stand":
            if stand_pruefen(v, nr) == "erledigt" and (sp := rest_sperre(nr, d)): sys.exit("vorgang.py: " + sp)   # 1153
            n[k] = v
        elif k == "build": n[k] = v.lstrip("t") or "–"
        elif k == "kl": n["eilt"] = False; n.pop("stufe", None); n[k] = v.strip() or "–"  # 2066: kl=M nimmt Krit, Jetzt, Eilt weg
        elif k == "titel" and (tf := titel_fehler(v)) and not titel_fehler(d["titel"]): sys.exit("vorgang.py: " + tf)  # 2134: guter Titel wird nicht schlecht (alter schlechter bleibt änderbar, Marke 827 A; pruefen meldet ihn)
        elif k == "bereich" and not bereiche.gueltig(v): sys.exit("vorgang.py: Bereich aus der festen Liste (651), Vorschlag „%s“:\n%s" % (bereiche.einordnen(v), bereiche.liste_text()))
        else: n[k] = v.strip() or "–"
    if n["besitzer"] != d["besitzer"]:  # neuer Besitzer: Zeile ans Ende seiner Zeilen
        ersetzen(d, n, wer); rang(nr, "unten", None, n["besitzer"])
    else:
        ersetzen(d, n, wer)
    print("vorgang.py: %s gesetzt: %s" % (nr, ", ".join(paare)))
    if n["stand"] != d["stand"] and stand_pruefen(n["stand"], nr) == "erledigt": uebergaben_schliessen(nr, "Vorgang %s erledigt (vorgang.py setze)" % nr)  # 2012 (4)
    pruefer_bei_gebaut(nr, d["stand"], n["stand"])  # 2041 a

def jetzt_pruefen(nr, wer=None):
    """2066 (Chef 27.11., 22:08): Kl. „Jetzt“ nur auf ausdrückliches „jetzt erledigen“ des Chefs, Sokrates setzt mit Wortlaut: ohne
    „jetzt“ im Abschnitt „## Chefworte“ von docs/vorgang/NR.md oder ohne `--sitzung Sokrates` bricht das Setzen ab (2066-Ü9,
    Sokrates 28.11., 22:05; Prüfer setzte 22:04 Jetzt ohne Abbruch)."""
    if (wer or "").capitalize() != "Sokrates":
        sys.exit("vorgang.py: Kl. „Jetzt“ für %s setzt nur Sokrates (`--sitzung Sokrates`), nicht %s (2066)" % (nr, wer or "ohne --sitzung"))
    try: t = open(os.path.join(DOCS, "vorgang", "%s.md" % nr), encoding="utf-8").read()
    except OSError: t = ""
    if not re.search(r"\bjetzt\b", uebergabe.abschnitt(t, "Chefworte"), re.I):
        sys.exit("vorgang.py: Kl. „Jetzt“ für %s nur mit Wortlaut des Chefs („jetzt“) unter „## Chefworte“ in docs/vorgang/%s.md (`vorgang.py chefwort`, Sokrates; 2066)" % (nr, nr))

def klasse(nr, kl, rolle=None, wer=None):
    if kl not in ("M", "K") + startbar.VORRANG_KL: sys.exit("vorgang.py: Klasse %s, M oder K (2066)" % ", ".join(startbar.VORRANG_KL))
    setzen(nr, ["kl=" + kl], rolle, wer)
    n = ordnen()
    if n: print("vorgang.py: %d Zeilen nach Klasse geordnet (1543)" % n)

def muss_vorn(text):
    """1543 (Chef 17.11., 10:46: „viele Muss im Kampf … warum Jerry Kürvorgänge in den Top 20 hat ohne Ende“): je Besitzer nach dem
    Schlüssel startbar.rang (2066: Krit, Jetzt, Eilt, Muss, M?, Kür, „nach Meilenstein“, gleiche Stufe nach Block); innerhalb bleibt die
    Folge (stabil), jede Zeile bleibt auf einem Platz ihres Besitzers. Unbekannte Kl.: Zeilen dieses Besitzers bleiben, WARNUNG-LAUT.
    Gibt (neuer Text, Zahl der verschobenen Zeilen) zurück."""
    L = text.split("\n"); zs = startbar.vorgangsliste(text); neu = list(L); folge = startbar.blockfolge()
    for b in dict.fromkeys(d["besitzer"] for d in zs):
        eigen = [d for d in zs if d["besitzer"] == b]
        try: reihe = sorted(eigen, key=lambda d: startbar.rang(d, folge=folge))
        except startbar.UnbekannteKlasse as e:
            print("WARNUNG-LAUT vorgang.py ordnen: %s; Zeilen von %s nicht geordnet" % (e, b)); continue
        for i, d in zip([d["i"] for d in eigen], reihe): neu[i] = d["zeile"]
    gleich = sum(m.size for m in difflib.SequenceMatcher(None, L, neu, autojunk=False).get_matching_blocks())
    return "\n".join(neu), len(L) - gleich  # 2066-Ü9 c: verschobene Zeilen wie git diff, nicht Plätze mit anderer Zeile (192 statt 18)

def ordnen():
    t, n = muss_vorn(text_liste())
    if n: schreiben(startbar.LISTE, t)
    return n

# 1143 (Perikles, Vorschlag Sokrates 13.11., 14:38; Fund des Chefs 1141): 596 ging „erledigt“, obwohl sein Commit sagte „Goblins …
# kippen steif, das braucht einen Bau mit Bild“; den Rest fand der Chef eine Woche später wieder. Nennt der letzte Commit der
# Nummer („<Nr>: …“ auf irgendeinem Zweig) oder die Übergabe im Vorrat des Besitzers einen Rest, hält fertig an, bis es einen
# Folgevorgang gibt (offene Unternummer <Nr>.x oder eine Zeile, die „aus <Nr>“ oder „(<Nr>)“ nennt) oder der Commit den Grund sagt
# („Kein Folgevorgang, weil: …“).
# 1237: seit jeder Code-Commit zählt, weckten „späterer“, „späterem“ (1137.2, 1237 selbst) und „<andere Nr> noch nicht im Build“
# (1180) Fehlalarme; „später“ nur als ganzes Wort, „noch nicht im Build/auf main“ ist ein Stand, kein Rest
REST = re.compile(r"noch nicht(?! (?:hat|haben|kennt|gibt|liegt|da ist|im Build|auf main))|braucht noch|später\b|braucht einen Bau|^Offen( in [\w.]+)?:|\bRest:", re.I | re.M)

# 1175 (D207.1 Diogenes): nur der jüngste Commit der Nummer verdeckte den Rest, sobald ein Notizcommit wie „1143: in Arbeit bei
# Spike“ (nur docs/) danach kam. Gelesen wird jetzt der jüngste Commit der Nummer, der mehr als Notizen ändert (Code, Werkzeuge,
# Abläufe); gibt es keinen, der jüngste überhaupt.
NOTIZ = re.compile(r"^(docs/|CHANGELOG\.md$|CLAUDE\.md$)")

# 1237 (D228.1, Diogenes): DOCS (bornim-main) kennt nur main, meldungen, reaktionen; Baucommits auf claude/build-<n> und den
# Teamzweigen liegen im Code-Klon daneben (androidapp_rpg_bornim, BORNIM_CODE), darum beide lesen
def _repos():
    haupt = os.path.dirname(os.path.dirname(os.path.abspath(DOCS)))
    out = [DOCS]
    for c in [os.environ.get("BORNIM_CODE", ""), os.path.join(haupt, "androidapp_rpg_bornim")]:
        if c and os.path.isdir(os.path.join(c, ".git")) and os.path.realpath(c) != os.path.realpath(os.path.dirname(os.path.abspath(DOCS))):
            out.append(c)
    return out

def _commits(nr):
    """[(Kurzhash, „<Kurzhash>\n<Nachricht>“, Dateien)] der Commits mit der Nummer vorn im Betreff, neueste zuerst, ohne Doppelte."""
    stuecke, gesehen = [], set()
    for repo in _repos():
        try:
            r = subprocess.run(["git", "-C", repo, "log", "--all", "-n", "40", "-E", "--format=%x1e%h%x1d%ct%n%B%x1f", "--name-only",
                                "--grep", "^" + nr.replace(".", "\\.") + "([:, ]|$)"], capture_output=True, text=True, timeout=30).stdout
        except (OSError, subprocess.SubprocessError):
            continue
        for teil in r.split("\x1e")[1:]:
            text, _, namen = teil.partition("\x1f")
            kopf, _, rest = text.partition("\n")
            h, _, zeit = kopf.partition("\x1d")
            betreff = (rest.split("\n") + [""])[0]
            if h in gesehen or not re.match(re.escape(nr) + r"([:, ]|$)", betreff):   # nur Commits mit der Nummer vorn im Betreff
                continue
            gesehen.add(h)
            stuecke.append((int(zeit or 0), h, (h + "\n" + rest).strip("\n"), [n for n in namen.split("\n") if n.strip()]))
    stuecke.sort(key=lambda x: -x[0])
    return [(h, t, d) for _, h, t, d in stuecke]

def bau_commits(nr):
    """Alle Commits der Nummer, die mehr als Notizen ändern (1237: ein späterer ohne Rest verdeckt den früheren mit Rest nicht)."""
    return [t for _, t, d in _commits(nr) if any(not NOTIZ.match(n) for n in d)]

def bau_commit(nr):
    """„<Kurzhash>\n<Nachricht>“ des maßgeblichen Commits der Nummer (1175), "" ohne Commit."""
    alle = _commits(nr)
    if not alle:
        return ""
    code = bau_commits(nr)
    return code[0] if code else alle[0][1]

# 1240 (D230.1, Diogenes): „Kein Folgevorgang, weil:“ hob nur den eigenen Commit auf; ein Rest in einem älteren Code-Commit
# sperrte für immer (1237 durch ein Zitat). Jetzt gilt der Grund für seinen Commit und alle älteren der Nummer, auch als reiner
# Notizcommit; Reste in jüngeren Commits zählen weiter. Nur am Zeilenanfang (nach „<Nr>: “), nie als Zitat „„Kein …““.
KEIN_FOLGE = re.compile(r"^(?:[\w.]+: )?Kein Folgevorgang, weil:[ \t]*[^\s…]", re.M)

def rest_offen(nr, d=None):
    """[(Quelle, Satz)] der Reste ohne Folgevorgang, leer = fertig darf."""
    funde = []
    alle = _commits(nr)
    code = {t for t in bau_commits(nr)}
    for _, r, _ in alle:   # neueste zuerst
        kopf, _, text = r.partition("\n")
        if KEIN_FOLGE.search(text):
            break   # 1240: Grund deckt diesen und alle älteren Commits
        if code and r not in code:   # 1237: jeder Code-Commit der Nummer; ohne Code-Commit nur der jüngste
            continue
        for z in text.splitlines():
            z = re.sub(r"\[[\w.]+\]", "", z)   # Textmarken wie [954.1.spaeter] (Spike 15:05: Fehlalarm in 1015, 1017)
            if REST.search(z) and not z.startswith(("Co-Authored-By", "Claude-Session")):
                funde.append(("Commit " + kopf.strip(), z.strip()[:160]))
        if not code:
            break
    d = d or finden(nr)
    vorrat = startbar.lesen(startbar.VORRAT.get(d["besitzer"], ""))
    for z in vorrat.splitlines():
        if z.startswith("**Übergabe") and re.search(r"(?<![\w.])" + re.escape(nr) + r"(?![\w]|\.\d)", z):
            for satz in re.split(r"(?<=[.;])\s+", z):
                if re.search(r"(?<![\w.])" + re.escape(nr) + r"(?![\w]|\.\d)", satz) and REST.search(satz):
                    funde.append(("Übergabe " + d["besitzer"], satz.strip()[:160]))
    if not funde:
        return []
    folge = [x for x in startbar.zeilen_liste() if x["nr"] != nr and x["wort"] not in ("erledigt", "verworfen") and
             (x["nr"].startswith(nr + ".") or re.search(r"\baus " + re.escape(nr) + r"(?![\w.]|\.\d)|\(" + re.escape(nr) + r"[,;)]", x["titel"]))]
    return [] if folge else funde

def rest_sperre(nr, d=None):
    """1143, 1153 (D205.4): Meldung, wenn nr wegen eines Rests ohne Folgevorgang nicht erledigt werden darf, sonst None. Gilt für
    fertig, greift, bautest, stand/setze mit „erledigt“ und die Testauswertung build N."""
    rest = rest_offen(nr, d)
    if not rest or os.environ.get("VORGANG_REST_OK") == nr:
        return None
    return ("%s nicht erledigt (1143): Rest ohne Folgevorgang – %s. Erst `vorgang.py neu \"… (aus %s)\" …` anlegen "
            "oder einen Commit „%s: Kein Folgevorgang, weil: …“ schreiben (deckt auch alle älteren, 1240)." % (nr, "; ".join("%s: „%s“" % f for f in rest), nr, nr))

def uebergaben_schliessen(nr, grund):
    """2012 (4): ein erledigter Vorgang schließt alle offenen Übergabezeilen genau seiner Nummer (uebergabe.schliessen_nr; erst nach der
    rest_sperre aufrufen). Lokal nachsehen, ob es etwas gibt (sonst ohne Netz); Schreibfehler: laute Warnung mit dem Befehl, kein Abbruch."""
    try: lokal = open(os.path.join(DOCS, "vorgang", nr + ".md"), encoding="utf-8").read()
    except OSError: lokal = ""
    if lokal and not uebergabe.schliessen_text(lokal, nr)[1]: return []
    try: ks = uebergabe.schliessen_nr(nr, None, grund)
    except uebergabe.Fehler as e:
        print("WARNUNG Übergaben %s nicht geschlossen: %s (2012; von Hand: python3 -c \"import sys; sys.path.insert(0, 'tools'); import uebergabe; "
              "print(uebergabe.schliessen_nr('%s', None, 'Vorgang erledigt'))\")" % (nr, e, nr)); return []
    if ks: print("vorgang.py: Übergaben geschlossen: %s (2012)" % ", ".join(ks))
    return ks

def fertig(nr, rolle=None):
    d = finden(nr, rolle)
    sperre = rest_sperre(nr, d)
    if sperre:
        print("vorgang.py: " + sperre)
        sys.exit(1)
    ersetzen(d, dict(d, stand="erledigt", warte=[]))
    wer = [x for x in startbar.zeilen_liste() if nr in x["warte"]]
    for x in wer:  # 1739 (Bauliste 7.1): „wartet auf“ leeren bei Lieferung
        y = finden(x["nr"], x["besitzer"])
        ersetzen(y, dict(y, warte=[w for w in y["warte"] if w != nr]))
    zu = [l[:60] for l in startbar.lesen(startbar.VORRAT.get(d["besitzer"], "")).splitlines() if re.match(r"- \*\*Zu " + re.escape(nr) + r"\b", l)]
    print("vorgang.py: %s erledigt (%s)%s%s" % (nr, d["besitzer"], ("; „wartet auf %s“ geleert bei: " % nr + ", ".join("%s (%s)" % (x["nr"], x["besitzer"]) for x in wer)) if wer else "",
                                            ("; Absätze noch da: " + " | ".join(zu)) if zu else ""))
    uebergaben_schliessen(nr, "Vorgang %s erledigt (vorgang.py fertig)" % nr)
    try:  # 1688: Zeilen „Zu NR, bis erledigt“ als Übergabe „streichen: …“ an den Disponenten (nur bei Fund, sonst ohne Netz)
        import streichen
        if streichen.funde(nr): streichen.melden(nr)
    except Exception as e:
        print("WARNUNG Streichzeilen zu %s nicht gemeldet: %s (1688; von Hand: streichen.py melden %s)" % (nr, str(e)[:160], nr))

def greift(nr, lauf, rolle=None):
    """755 (D101.1, 724 A): Diogenes schließt einen Vorgang im Bereich B mit seinem „greift“ selbst ab, im Commit des Laufs;
    greift er nicht, bleibt die Zeile und die Lücke wird ein eigener Vorgang, auf den sie wartet (`warte NR NEU`)."""
    d = finden(nr, rolle)
    if not d.get("bereich", "").startswith("B "):
        # 1188 (d): 866, 896 waren Werkzeug unter „E Technik“, „greift“ prallte ab und die Zeile blieb offen
        print("vorgang.py: %s ist nicht im Bereich B; „greift“ gilt nur für Werkzeug und Abläufe (724 A). Ist es Werkzeug oder Ablauf, "
              "Vorgang an den Besitzer: Bereich auf B setzen (`vorgang.py setze %s bereich=B Werkzeuge`), dann greift; sonst wartet er auf den Test." % (nr, nr)); sys.exit(1)
    fertig(nr, rolle)
    d = finden(nr, rolle)
    ersetzen(d, dict(d, stand="erledigt, greift Lauf %s" % re.sub(r"^\s*Lauf\s*", "", lauf).strip()))

def bautest(nr, lauf, rolle=None):
    """1128.2 (1128 A, Chef 13.11., 13:36): Diogenes bestätigt einen Punkt „ohne dich“ am Lauf der APK: Test steht dort ohne `|| true`,
    ohne continue-on-error und ohne Bedingung (`tools/laufnachweis.py`) und war grün. Dann zählt er nicht mehr in die Sperre 620.1 B."""
    d = finden(nr, rolle)
    if not (d["wort"] == "gebaut" or d["wort"].startswith("zu")):
        print("vorgang.py: %s steht auf „%s“; „bautest“ gilt nur für gebaute oder zu testende Vorgänge" % (nr, d["stand"])); sys.exit(1)
    fertig(nr, rolle)
    d = finden(nr, rolle)
    ersetzen(d, dict(d, stand="erledigt, Bautest Lauf %s" % re.sub(r"^\s*Lauf\s*", "", lauf).strip(), warte=[w for w in d.get("warte") or [] if w != "Diogenes"]))

def gruppe(L, besitzer):
    """Zeilenindizes der Zeilen eines Besitzers und Einfügestelle für einen neuen Besitzer (Reihenfolge wie die Liste)."""
    zs = startbar.vorgangsliste("\n".join(L))
    eigen = [d["i"] for d in zs if d["besitzer"] == besitzer]
    if eigen: return eigen, eigen[-1] + 1
    reihe = ["Tom", "Jerry", "Homer", "Perikles", "Diogenes", "Sokrates", "Ford", "Ideen"]
    k = reihe.index(besitzer) if besitzer in reihe else len(reihe)
    vor = [d["i"] for d in zs if d["besitzer"] in reihe[:k]]
    return [], (max(vor) + 1) if vor else (min(d["i"] for d in zs) if zs else len(L))

def rang(nr, wie, ziel=None, rolle=None):
    d = finden(nr, rolle)
    L = text_liste().split("\n")
    zeile = L.pop(d["i"])
    eigen, ende = gruppe(L, d["besitzer"])
    if wie == "oben": pos = eigen[0] if eigen else ende
    elif wie == "unten": pos = ende
    elif wie in ("vor", "nach"):
        z = [x for x in startbar.vorgangsliste("\n".join(L)) if x["nr"] == ziel and x["besitzer"] == d["besitzer"]]
        if not z: sys.exit("vorgang.py: %s ist keine Zeile von %s" % (ziel, d["besitzer"]))
        pos = z[0]["i"] + (1 if wie == "nach" else 0)
    else: sys.exit("vorgang.py: rang NR oben|unten|vor NR2|nach NR2")
    L.insert(pos, zeile)
    schreiben(startbar.LISTE, "\n".join(L))
    print("vorgang.py: %s (%s) %s%s" % (nr, d["besitzer"], wie, (" " + ziel) if ziel else ""))

_FERN = {}

def _fern(datei):
    """880 (D135.2): Stand von origin/main frisch geholt (einmal je Aufruf), damit zwei Sitzungen nicht dieselbe Nummer ziehen,
    wenn eine noch nicht zusammengeführt hat. Ohne Netz: leer."""
    if "_geholt" not in _FERN:
        _FERN["_geholt"] = True
        try: subprocess.run(["git", "-C", DOCS, "fetch", "-q", "origin", "main"], timeout=20, capture_output=True)
        except Exception: pass
    if datei not in _FERN:
        try: _FERN[datei] = subprocess.run(["git", "-C", DOCS, "show", "origin/main:docs/" + datei], capture_output=True, text=True, timeout=10).stdout
        except Exception: _FERN[datei] = ""
    return _FERN[datei]

def fern_zaehler():
    m = re.search(r"\*\*Nächste freie Vorgangsnummer: (\d+)\*\*", _fern("ARBEIT-BETRIEB.md"))
    return [int(m.group(1))] if m else []

def fern_nummern():
    return set(re.findall(r"(?m)^\| (\d+) \|", _fern(startbar.LISTE)))

def _git(*a, env=None, eingabe=None):
    p = subprocess.run(["git", "-C", DOCS] + list(a), capture_output=True, text=True, timeout=30, env=env, input=eingabe)
    return p.returncode, p.stdout.strip(), p.stderr

def zaehler_pushen(zeile, nr, besitzer):
    """940 (Tom 11.11., 13:13: 934, 935 doppelt): die Nummer gilt erst, wenn der Zähler auf origin/main steht. Ein Commit nur mit der
    Zählerzeile, gebaut auf origin/main ohne Index und Arbeitskopie (commit-tree), wird gepusht. „gültig“; „abgewiesen“ (ein anderer
    war schneller: neu holen); „aus“ (kein Netz, nicht auf main, BORNIM_OHNE_ZAEHLERPUSH=1: alter Weg, Mischkonflikt als Warnung)."""
    if os.environ.get("BORNIM_OHNE_ZAEHLERPUSH"): return "aus"
    try:
        if _git("rev-parse", "--abbrev-ref", "HEAD")[1] != "main": return "aus"
        _fern("ARBEIT-BETRIEB.md")  # holt origin/main einmal je Versuch
        rc, basis, _ = _git("rev-parse", "origin/main")
        rc2, alt, _ = _git("show", "origin/main:docs/ARBEIT-BETRIEB.md")
        mm = re.search(r"\*\*Nächste freie Vorgangsnummer: (\d+)\*\*( \(zuletzt [^)]*\))?", alt) if rc == rc2 == 0 else None
        if not mm or int(mm.group(1)) > int(nr): return "abgewiesen" if mm else "aus"
        rc, blob, _ = _git("hash-object", "-w", "--stdin", eingabe=alt.replace(mm.group(0), zeile, 1) + "\n")
        import tempfile
        with tempfile.TemporaryDirectory() as t:
            env = dict(os.environ, GIT_INDEX_FILE=os.path.join(t, "index"))
            _git("read-tree", basis, env=env)
            _git("update-index", "--cacheinfo", "100644,%s,docs/ARBEIT-BETRIEB.md" % blob, env=env)
            rc, baum, _ = _git("write-tree", env=env)
        # Systemzeilen aus dem letzten eigenen Commit dieser Kopie (Reflog „commit“), sonst ohne
        _, log, _ = _git("log", "-g", "-n", "200", "--format=%H%x1f%gs", "HEAD")
        eigen = next((l.split("\x1f")[0] for l in log.splitlines() if "\x1f" in l and l.split("\x1f")[1].startswith("commit")), None)
        # 957 (D172.1): frische Sitzung ohne eigenen Commit: Co-Authored-By aus dem jüngsten Commit auf origin/main, der eine trägt;
        # Claude-Session aus CLAUDE_CODE_REMOTE_SESSION_ID (cse_… = session_…)
        _, text, _ = _git("log", "-1", "--format=%B", eigen) if eigen else (0, "", "")
        if "Co-Authored-By:" not in text: _, text2, _ = _git("log", "-30", "--format=%B", "origin/main"); text += "\n" + text2
        co = next((l for l in text.splitlines() if l.startswith("Co-Authored-By:")), None)
        sid = os.environ.get("CLAUDE_CODE_REMOTE_SESSION_ID", "")
        cs = ("Claude-Session: https://claude.ai/code/session_" + sid[4:]) if sid.startswith("cse_") else \
            next((l for l in (_git("log", "-1", "--format=%B", eigen)[1] if eigen else "").splitlines() if l.startswith("Claude-Session:")), None)
        anhang = "\n".join(x for x in (co, cs) if x)
        rc, neu_c, _ = _git("commit-tree", baum, "-p", basis, "-m", "Zähler: %s vergeben (%s, 940)" % (nr, besitzer) + ("\n\n" + anhang if anhang else ""))
        if rc or not neu_c: return "aus"
        rc, _, err = _git("push", "-q", "origin", "%s:refs/heads/main" % neu_c)
        if rc == 0: return "gültig"
        return "abgewiesen" if re.search(r"rejected|fetch first|non-fast-forward|stale info", err) else "aus"
    except Exception:
        return "aus"

# 1604 Leerlauf-Warnung „Spike/Tuffy ohne Muss“ fällt (1871 Stilllegung C; Disponent teilt jeden Auftrag zu, G:130, G:498).

ARCHIV = "LISTE-VORGAENGE-ARCHIV.md"

def wieder_offen(nr):
    """1798 (Kern Arbeitsplaner, Rückläufer zu archivierter Nummer): Titel der archivierten Nummer, sonst None. Nur lesen: Liste und
    Archiv ändert auftrag.eintragen mit wieder_texte im selben Commit wie den Auftrag, gepusht (1899)."""
    for z in startbar.lesen(ARCHIV).split("\n"):
        f = [x.strip() for x in z.split("|")]
        if z.startswith("| ") and len(f) > 8 and f[1] == nr: return f[2]
    return None

def wieder_texte(nr, liste, archiv):
    """1798, 1899 (D339.1): Zeile nr aus dem Archivtext zurück in den Listentext, Stand „startbar“ (Kl. wie archiviert, „–“ → K); alte Liste:
    Besitzer aus Spalte Vorrat (keine Rolle → Perikles), neue: Fachprofil des Blocks. (Liste, Archiv, Besitzer) oder None, wenn die Nummer
    nicht im Archiv steht."""
    A = archiv.split("\n")
    for i, z in enumerate(A):
        f = [x.strip() for x in z.split("|")]
        if not (z.startswith("| ") and len(f) > 8 and f[1] == nr): continue
        titel, bereich, kl, kosten, vorrat = f[2], f[3], f[4], f[5], f[6]
        besitzer = {"Team Tom": "Tom", "Team Jerry": "Jerry", "Tuffy": "Jerry"}.get(vorrat, vorrat)
        if besitzer not in ROLLEN: besitzer = "Perikles"
        d = dict(nr=nr, titel=titel, besitzer=besitzer, kl=kl if kl in ("M", "K", "M?") else "K", stand="startbar", warte=[], zweig="–",
                 build="–", bereich=bereich, kosten=(kosten.split(";")[0].strip() or "–"), wort="startbar", zusatz="")
        startbar.vorgangsliste(liste)  # NEU folgt der gelesenen Liste
        if startbar.NEU:
            d["block"] = startbar.block_von(nr, bereich); d["besitzer"] = startbar.themenbloecke()[0].get(d["block"], "Arbeitsplaner")
            d["runde"] = "0"; d["sitzung"] = "–"
        L = liste.split("\n")
        _, ende = gruppe(L, d["besitzer"])
        L.insert(ende, startbar.zeile_text(d))
        del A[i]
        return "\n".join(L), "\n".join(A), d["besitzer"]
    return None

def neu(titel, bereich, kl, besitzer, nr=None, oben=False):
    """275 Stufe 2, 275.2: neue Zeile (Stand startbar, Kosten –); ohne --nr die nächste freie Nummer aus ARBEIT-BETRIEB.md, die hochzählt."""
    if kl not in ("M", "K", "M?"): sys.exit("vorgang.py: Klasse M, K oder M?")
    if not bereiche.gueltig(bereich): sys.exit("vorgang.py: Bereich aus der festen Liste (651), Vorschlag „%s“:\n%s" % (bereiche.einordnen(bereich), bereiche.liste_text()))
    besitzer = {"Team Tom": "Tom", "Team Jerry": "Jerry", "Tuffy": "Jerry"}.get(besitzer.strip(), besitzer.strip())
    if besitzer not in ROLLEN: sys.exit("vorgang.py: Besitzer eine Rolle: " + ", ".join(ROLLEN))
    if any(c in titel for c in "|\n"): sys.exit("vorgang.py: Titel ohne | und Zeilenumbruch")
    if (tf := titel_fehler(titel)): sys.exit("vorgang.py: " + tf)  # 2134
    if nr and (nr in startbar.VORG or any(d["nr"] == nr for d in startbar.zeilen_liste())): sys.exit("vorgang.py: %s gibt es schon" % nr)
    d = dict(nr=nr or "?", titel=titel.strip(), besitzer=besitzer, kl=kl, stand="startbar", warte=[], zweig="–", build="–", bereich=bereich.strip(), kosten="–")
    if startbar.NEU:  # 1893: neue Liste ohne Besitzer; Besitzer = Fachprofil des Blocks aus dem Bereich
        d["block"] = startbar.block_von(d["nr"], d["bereich"]); d["besitzer"] = startbar.themenbloecke()[0].get(d["block"], "Arbeitsplaner")
        d["runde"] = "0"; d["sitzung"] = "–"; besitzer = d["besitzer"]
    d["wort"] = "startbar"; d["zusatz"] = ""
    fehler_oder(d)
    if not nr:
        b = startbar.lesen("ARBEIT-BETRIEB.md")
        m = re.search(r"\*\*Nächste freie Vorgangsnummer: (\d+)\*\*( \(zuletzt [^)]*\))?", b)
        if not m: sys.exit("vorgang.py: Zähler in ARBEIT-BETRIEB.md nicht gefunden")
        import secrets, time
        for versuch in range(6):
            nr = str(max([int(m.group(1))] + fern_zaehler())); d["nr"] = nr  # 880: nie unter dem Zähler auf origin/main
            while nr in startbar.VORG or any(d2["nr"] == nr for d2 in startbar.zeilen_liste()) or nr in fern_nummern():
                nr = str(int(nr) + 1); d["nr"] = nr
            # 653 doppelt: zwei Sitzungen zogen dieselbe Nummer, die gleiche Zählerzeile mischte git still.
            # Die Marke macht jede Ziehung verschieden, gleichzeitiges Ziehen wird ein Mischkonflikt.
            marke = " (zuletzt %s %s %s %s)" % (nr, besitzer, time.strftime("%d.%m. %H:%M:%S"), secrets.token_hex(2))
            zeile = "**Nächste freie Vorgangsnummer: %d**%s" % (int(nr) + 1, marke)
            r = zaehler_pushen(zeile, nr, besitzer)
            if r != "abgewiesen": break
            _FERN.clear()  # ein anderer war schneller: frisch holen, nächste Nummer
        else: sys.exit("vorgang.py: Zähler sechsmal abgewiesen (origin/main bewegt sich zu schnell); nichts angelegt, gleich noch einmal")
        if r != "gültig": schreiben("ARBEIT-BETRIEB.md", b.replace(m.group(0), zeile, 1))
        # gültig: der Zähler steht auf origin/main; die eigene Kopie holt ihn beim nächsten pull ohne Konflikt (Zeile hier unverändert)
    L = text_liste().split("\n")
    eigen, ende = gruppe(L, besitzer)
    L.insert(eigen[0] if oben and eigen else ende, startbar.zeile_text(d))
    schreiben(startbar.LISTE, "\n".join(L))
    wohin = "in docs/vorgang/%s.md (Vorräte fallen, 1871)" % nr if startbar.NEU else "als „Zu %s“ in den Vorrat" % nr
    print("vorgang.py: %s angelegt (%s, %s, %s); Einzelheiten %s, dann pushen, dann die Nummer nennen" % (nr, bereich, kl, besitzer, wohin))
    if not titel.startswith(SYSTEM): waechter(nr, titel, bereich)
    return nr

# 654 (Chef 08.11., 14:42): Wiederholungswächter. Teilt ein neuer Vorgang ein Stichwort mit zwei oder mehr früheren
# (offen oder im Archiv), legt das Werkzeug eine Zeile „Systemlösung?“ für Sokrates an (Systemrunde montags), je Stichwort eine offene.
SYSTEM = "Systemlösung?"
STICHWORTE = ["Schild", "Waffe", "Bogen", "Axt", "Klinge", "Griff", "Pfote", "Haar", "Kapuze", "Umhang",
              "Fackel", "Schrift", "Kasten", "Fenster", "Knopf", "Menü", "Kamera", "Licht", "Schatten", "Nebel",
              "Wetter", "Wasser", "Teich", "Tür", "Treppe", "Ebene", "Karte", "Kollision", "Drehung", "Parade", "Klang", "Musik",
              "Speichern", "Probebild", "Film"]
# 788 (654 A, Chef 09.11., 17:46): Allerweltswörter legen keine Zeile an. Schwert und Zwischensequenz sind gestrichen
# (763, 707: keine Systemfrage), Halt und Rüstung (654.1, Systemrunde 16.11.: 1350, 1354 Fehltreffer; Waffenhalt deckt Griff); Wörter mit schon entschiedenem Querschnitt verweisen nur auf ihn (Systemrunde 09.11.).
QUERSCHNITT = {"Menü": "785", "Knopf": "785", "Fenster": "785", "Kasten": "785", "Schrift": "785",
               "Klang": "786", "Musik": "786",
               "Licht": "620.4", "Schatten": "620.4", "Fackel": "620.4", "Kamera": "620.4", "Karte": "620.4",
               "Schild": "644", "Waffe": "644", "Film": "511", "Probebild": "511"}

# 793 (D116.1): Wortanfänge, die ein anderes Wort sind (Beispiel Halt/Haltung, Halt gestrichen 654.1)
NICHT = {}

def waechter_funde(nr, titel, laut=True):
    """654: [(Stichwort, frühere Nummern)], für die waechter() eine Zeile „Systemlösung?“ anlegen würde; ändert nichts (1887)."""
    def hat(t, w): return re.search(r"(?<![\w])" + w + NICHT.get(w, ""), t, re.I) is not None  # Wortanfang, auch Zusammensetzungen (Schildhöhe)
    titel_alle = []
    for name in (startbar.LISTE, "LISTE-VORGAENGE-ARCHIV.md"):
        for m in re.finditer(r"(?m)^\| ([^|\s]+) \| ([^|]*) \|", startbar.lesen(name)):
            if m.group(1) not in (nr, "Nr.") and not m.group(2).startswith(SYSTEM): titel_alle.append((m.group(1), m.group(2)))
    offen = " ".join(d["titel"] for d in startbar.zeilen_liste() if d["titel"].startswith(SYSTEM))
    aus = []
    for w in STICHWORTE:
        if not hat(titel, w): continue
        frueher = [n for n, t in titel_alle if hat(t, w)]
        if len(frueher) < 2: continue
        if w in QUERSCHNITT:
            if laut: print("vorgang.py: Stichwort „%s“ schon in %d Vorgängen; gehört zum Querschnitt %s (654 A), keine neue Zeile" % (w, len(frueher), QUERSCHNITT[w]))
            continue
        if re.search(re.escape(SYSTEM) + " " + w + r"\b", offen):
            if laut: print("vorgang.py: Stichwort „%s“ schon in %d Vorgängen, Zeile „%s %s“ für Sokrates offen (654)" % (w, len(frueher), SYSTEM, w))
            continue
        offen += " %s %s" % (SYSTEM, w)
        aus.append((w, frueher))
    return aus


def waechter_titel(w, frueher, nr):
    zeige = ", ".join(frueher[-5:]) + (" …" if len(frueher) > 5 else "")
    return "%s %s: %d frühere Vorgänge (%s), neu %s; einmal grundsätzlich lösen? (654)" % (SYSTEM, w, len(frueher), zeige, nr)


def waechter(nr, titel, bereich):
    for w, frueher in waechter_funde(nr, titel):
        n2 = neu(waechter_titel(w, frueher, nr), bereich, "K", "Sokrates")
        print("vorgang.py: Wiederholung „%s“ → %s für Sokrates (654); vor dem Bauen die Systemfrage" % (w, n2))

# ---------------------------------------------------------------- Automatik B

def git(*a):
    return subprocess.run(["git", "-C", DOCS] + list(a), capture_output=True, text=True).stdout

def pruefliste(n, datei=None):
    """(Pfad, Text) der Prüfliste tN; gelöscht: letzter Stand aus Git."""
    if datei:
        p = datei if os.path.isabs(datei) else os.path.join(os.getcwd(), datei)
        return p, open(p, encoding="utf-8").read()
    d = os.path.join(DOCS, "chefsache", "ansehen")
    for f in sorted(os.listdir(d)) if os.path.isdir(d) else []:
        if f.startswith("t%s-" % n) and f.endswith(".md"): return os.path.join(d, f), open(os.path.join(d, f), encoding="utf-8").read()
    h = git("log", "-1", "--diff-filter=D", "--format=%H", "--", ":(glob)chefsache/ansehen/t%s-*.md" % n).strip()
    if h:
        f = git("show", "--name-only", "--format=", h, "--", ":(glob)chefsache/ansehen/t%s-*.md" % n).split()
        if f: return "git:%s^:%s" % (h[:9], f[0]), git("show", "%s^:%s" % (h, f[0]))
    sys.exit("vorgang.py: keine Prüfliste t%s in docs/chefsache/ansehen/ (auch nicht in Git); --datei PFAD" % n)

def nummern(zelle):
    aus = []
    for teil in re.split(r"[,;]\s*", re.sub(r"\*\*|`", "", zelle)):
        m = re.fullmatch(r"\s*(\d+)\s*[–-]\s*(\d+)\s*", teil)
        if m and 0 < int(m.group(2)) - int(m.group(1)) <= 20: aus += [str(x) for x in range(int(m.group(1)), int(m.group(2)) + 1)]
        elif re.fullmatch(r"\s*D?\d+[a-z0-9.]*\s*", teil): aus.append(teil.strip())
    return aus

def ergebnisse(n, text, telegram=False):
    """{Testnummer: (Vorgänge, Ergebnis ✓|✗|None, Fund)}; telegram: 👍/👎 vor „Rest“ (1217)."""
    punkte = {}
    for kopf, zs in startbar.tabellen(text):
        if "Nr." not in kopf: continue
        i_nr = kopf.index("Nr."); i_chef = kopf.index("Chef") if "Chef" in kopf else None
        for _, t in zs:
            m0 = re.match(r"(%s\.\d+[a-z]?)(?![0-9a-z.])\s*(.*)" % n, t[0])  # 775: auch „269.1 ✓“, „269.3 ✗ → 663“ (t269)
            if not m0: continue
            erg = fund = None
            if m0.group(2)[:1] in ("✓", "✗"): erg, fund = m0.group(2)[0], m0.group(2)[1:].strip(" →") or None
            if i_chef is not None and i_chef < len(t) and t[i_chef].strip():
                c = t[i_chef].strip(); erg = "✓" if c.startswith("✓") else "✗" if c.startswith("✗") else None; fund = c[1:].strip()
            punkte[m0.group(1)] = [nummern(t[i_nr]) if i_nr < len(t) else [], erg, fund]
    rest = None
    teil = re.split(r"(?m)^## Ergebnis[^\n]*\n", text)
    if len(teil) > 1:
        for z in re.split(r"(?m)^## ", teil[1])[0].splitlines():
            m = re.match(r"\s*-\s*(\S+)\s*(✓|✗)\s*(.*)", z)
            if not m: continue
            k, e, f = m.groups()
            if k.lower() == "rest": rest = e; continue
            if k in punkte: punkte[k][1:] = [e, f.strip(" :–-")]
            else: punkte.setdefault("Nr " + k, [[k], e, f.strip(" :–-")])
    if telegram: telegram_ergebnisse(n, text, punkte)
    if rest:
        for k, v in punkte.items():
            if v[1] is None: v[1] = rest
    return punkte

def build_mit(n, nrs):
    for nr in nrs:
        d = finden(nr)
        ersetzen(d, dict(d, build=n, stand="zu testen" if d["wort"] in ("gebaut", "startbar", "in Arbeit", "zu testen") else d["stand"]))
        print("vorgang.py: %s (%s) Build %s, „%s“" % (nr, d["besitzer"], n, finden(nr)["stand"]))

def zu_absatz(besitzer, nr, kopf, text):
    datei = startbar.VORRAT.get(besitzer)
    if not datei: return
    t = startbar.lesen(datei).rstrip("\n")
    zeile = "- **Zu %s, von Chef (%s):** %s" % (nr, kopf, text)  # D80.2: Absender Chef; geht als fremder Hinweis durch (commit-pruefung 400)
    if zeile in t: return
    m = re.search(r"(?m)^## Einzelheiten\s*\n", t)
    if m: t = t[:m.end()] + "\n" + zeile + "\n" + t[m.end():]
    else: t += "\n\n" + zeile
    schreiben(datei, t + "\n")

def arten(n, text):
    """{Testnummer: Art} aus der Spalte „Art“ (Handy, Bild, Film, ohne dich …)."""
    aus = {}
    for kopf, zs in startbar.tabellen(text):
        if "Art" not in kopf: continue
        i = kopf.index("Art")
        for _, t in zs:
            m0 = re.match(r"(%s\.\d+[a-z]?)(?![0-9a-z.])" % n, t[0])
            if m0 and i < len(t): aus[m0.group(1)] = re.sub(r"\*\*|`", "", t[i]).strip()
    return aus

def ohne_dich(art_text):
    """1500: Art „ohne dich“ (Diogenes bestätigt am Lauf), auch mit Zusatz in Klammern."""
    return bool(re.match(r"ohne dich\b", art_text.strip().lower()))

def handy_offen(n, text, punkte=None):
    """1277 (Chef 15.11., 11:07 „Wie kann der einfach verschwinden?“, t286 nach 👍 auf 286.1–.5 gelöscht): Handypunkte ohne Ergebnis;
    solange einer offen ist, bleibt die Prüfliste in ansehen/ und seine Vorgänge bleiben „zu testen“ mit Build n."""
    punkte = punkte if punkte is not None else ergebnisse(n, text, telegram=True)
    a = arten(n, text)
    return sorted((k for k, v in punkte.items() if a.get(k, "").lower().startswith("handy") and v[1] is None),
                  key=lambda k: [int(x) if x.isdigit() else x for x in re.findall(r"\d+|[a-z]", k)])

def falsch_spalte(n, text):
    """1217: {Testnummer: Text der Spalte „Falsch“} für den Fund aus einem 👎."""
    aus = {}
    for kopf, zs in startbar.tabellen(text):
        if "Falsch" not in kopf: continue
        i = kopf.index("Falsch")
        for _, t in zs:
            m0 = re.match(r"(%s\.\d+[a-z]?)(?![0-9a-z.])" % n, t[0])
            if m0 and i < len(t): aus[m0.group(1)] = re.sub(r"\*\*|`", "", t[i]).strip()
    return aus

def telegram_ergebnisse(n, text, punkte):
    """1217 (Chef 13.11., 20:01: „Däumchen hoch …, wenn es passt … Däumchen runter“): 👍/👎 auf „t<n>.<Punkt>:“-Meldungen als ✓/✗
    der Punkte ohne Ergebnis; ein Ergebnis im Abschnitt „## Ergebnis“ oder in der Spalte „Chef“ geht vor."""
    try:
        import reaktionen
        tg = reaktionen.pruefpunkte(n)
    except Exception as e:
        print("vorgang.py: Telegram nicht gelesen (%s), nur die Prüfliste" % str(e)[:80]); return
    fs = falsch_spalte(n, text)
    for k, (e, mid, wann) in sorted(tg.items()):
        if k not in punkte or punkte[k][1] is not None: continue
        wo = "%s auf Telegram, %s, Nachricht %s" % ("👎" if e == "✗" else "👍", wann[11:], mid)
        punkte[k][1:] = [e, ("nicht bestanden (%s); Zeile „Falsch“: %s; was der Chef dazu schrieb, geht vor" % (wo, fs.get(k) or "ohne Text")) if e == "✗" else wo]
        print("vorgang.py: %s %s aus Telegram (Nachricht %s)" % (k, e, mid))

def build_abschluss(n, datei=None, probe=False):
    pfad, text = pruefliste(n, datei)
    punkte = ergebnisse(n, text, telegram=True)
    if not any(v[1] for v in punkte.values()):
        sys.exit("vorgang.py: Prüfliste %s ohne Ergebnis (Abschnitt „## Ergebnis“ mit „- %s.k ✓|✗ <Fund>“ und „- Rest ✓“, oder Spalte „Chef“)" % (pfad, n))
    je = {}
    for k, (nrs, e, f) in punkte.items():
        for nr in nrs: je.setdefault(nr, []).append((k, e, f))
    zs = startbar.vorgangsliste(text_liste())
    # D80.1: nur die Vorgänge des Builds (Feld Build = N, eingetragen mit build N --mit); in der Prüfliste genannte Nummern ohne Build N
    # bleiben, wie sie sind (Hinweis unten), sonst fielen startbare Zeilen anderer Arbeit aus der Rechnung
    betroffen = [d for d in zs if d.get("build") == str(n) and d["wort"] != "erledigt"]
    # 1220 (D222.1: 👎 auf 284.7c, 284.7p trafen 709 nicht, 15 Punkte ohne Build 284): ein genannter Vorgang „gebaut“ oder „zu testen“
    # ohne Build-Nummer wartet auf genau diesen Test und zählt mit; andere (startbar, in Arbeit, anderer Build) bleiben wie in D80.1
    nach = [d for d in zs if d["nr"] in je and not re.fullmatch(r"\d+", str(d.get("build") or "")) and d["wort"] in ("gebaut", "zu testen")
            and d not in betroffen]
    if nach: print("%s nachgezogen in Build %s (gebaut/zu testen ohne Build, 1220): %s" % ("PROBE" if probe else "BUILD", n, ", ".join(d["nr"] for d in nach)))
    betroffen += nach
    fremd = sorted({d["nr"] for d in zs if d["nr"] in je and d not in betroffen and d["wort"] != "erledigt"})
    if not betroffen: sys.exit("vorgang.py: kein Vorgang mit Build %s in der Liste; erst vorgang.py build %s --mit <Nr,…>%s" % (n, n, ("; in der Prüfliste genannt: " + ", ".join(fremd)) if fremd else ""))
    offen_h = handy_offen(n, text, punkte)
    arten_n = arten(n, text)
    aus = []
    for d in betroffen:
        p = je.get(d["nr"], [])
        durch = [x for x in p if x[1] == "✗"]
        # 1230 (t284: 1022 trug den Zweig claude/build-284, ging trotz „284.2 ✗“ als Sammelbuild „getestet“ ins Archiv): ein ✗ schlägt
        # jedes ✓ derselben Nummer und auch die Sammelbuild-Regel; erledigt heißt dann nie, Rückläufer statt Wiedereröffnen
        if durch:
            neu_d = dict(d, stand="startbar, Fund " + ", ".join("t" + x[0] for x in durch), build="–", titel=startbar.rueck_marke(d["titel"], n)); was = "startbar (✗ %s)" % ", ".join(x[0] for x in durch)
        elif not p and d.get("zweig") == "claude/build-%s" % n and any(v[1] for v in punkte.values()):  # der Sammelbuild selbst (ohne eigene Punkte): getestet
            neu_d = dict(d, stand="erledigt, t%s getestet" % n, warte=[], build=str(n)); was = "erledigt (Sammelbuild)"
        elif p and all(x[1] == "✓" for x in p):
            neu_d = dict(d, stand="erledigt, t%s bestanden" % n, warte=[], build=str(n)); was = "erledigt"
        elif any(x[0] in offen_h for x in p):  # 1277: Handypunkt ohne Ergebnis, der Chef testet noch
            neu_d = d; was = "zu testen (Handy offen: %s)" % ", ".join(x[0] for x in p if x[0] in offen_h)
        elif p and all(ohne_dich(arten_n.get(x[0], "")) for x in p if x[1] is None):
            # 1500 (Chef 16.11., 22:42 „wie kann von 292 noch was offen sein?“): ein offener „ohne dich“-Punkt liegt bei Diogenes
            # (Bautest am Lauf), nicht beim Chef; der Stand sagt das, Diogenes sieht die Zeile über das Feld „wartet auf“
            neu_d = dict(d, stand="zu testen, Bautest Diogenes t%s" % n, build="–", warte=[w for w in d.get("warte") or [] if w != "Diogenes"] + ["Diogenes"])
            was = "zu testen (Bautest Diogenes)"
        else:
            neu_d = dict(d, stand="zu testen, ohne Rückmeldung t%s" % n, build="–"); was = "zu testen (keine Rückmeldung)"
        aus.append((d, neu_d, durch, was))
    # 1153 (D205.4: 596 ging über die Testauswertung t268 zu, obwohl sein Commit einen Rest nannte): wer bestanden hat, aber einen
    # Rest ohne Folgevorgang trägt, hält die Auswertung an (der Sammelbuild selbst nicht), bevor etwas geschrieben wird
    sperren = [sp for d, neu_d, _, _ in aus if neu_d["stand"].startswith("erledigt, t%s bestanden" % n) and (sp := rest_sperre(d["nr"], d))]
    for d, neu_d, durch, was in aus:
        print("%s %s (%s): %s" % ("PROBE" if probe else "BUILD", d["nr"], d["besitzer"], was))
    if sperren and not probe:
        sys.exit("vorgang.py build %s: nichts geschrieben – %s" % (n, " | ".join(sperren)))
    for sp in (sperren if probe else []): print("PROBE gesperrt: " + sp)
    if fremd: print("%s genannt, nicht in Build %s, bleibt: %s" % ("PROBE" if probe else "BUILD", n, ", ".join(fremd)))
    if offen_h: print("%s Handy ohne Ergebnis: %s – Prüfliste bleibt in ansehen/, kein Archiveintrag t%s bis dahin (1277)" % ("PROBE" if probe else "BUILD", ", ".join(offen_h), n))
    if probe: return
    for d, neu_d, durch, was in aus:
        if neu_d is d: continue
        alt = finden(d["nr"], d["besitzer"] if d["nr"] in startbar.SONDER else None)
        ersetzen(alt, neu_d)
        for k, e, f in durch:
            zu_absatz(d["besitzer"], d["nr"], "Fund t%s, Test Build %s, Automatik B" % (k, n), f or "✗ ohne Text, Prüfpunkt %s" % k)
            if f: waechter(d["nr"], f, d["bereich"])  # 1739 (7.1, F3): Wächter prüft auch jeden Fund des Chefs
        # 1445 (Chef 16.11., 14:36): eine Anmerkung bei „Passt“ („- n.k ✓ <Anmerkung>“) geht als Absatz an den Besitzer, nie verloren
        for k, e, f in [x for x in je.get(d["nr"], []) if x[1] == "✓" and x[2] and not x[2].startswith("👍")]:
            zu_absatz(d["besitzer"], d["nr"], "Anmerkung t%s (✓), Test Build %s, Automatik B" % (k, n), f)
    ohne = sorted(nr for nr in je if not any(d["nr"] == nr for d in zs))
    print("vorgang.py build %s: %d Vorgänge (%s); Prüfliste %s%s%s" % (n, len(aus), ", ".join("%s %s" % (d["nr"], w.split()[0]) for d, _, _, w in aus), os.path.relpath(pfad, os.path.dirname(DOCS)) if not pfad.startswith("git:") else pfad,
                                                          ("; ohne Listenzeile: " + ", ".join(ohne)) if ohne else "",
                                                          ("; genannt, aber nicht in Build %s (unverändert; gehört eine dazu: build %s --mit, dann erneut): %s" % (n, n, ", ".join(fremd))) if fremd else ""))

# ---------------------------------------------------------------- Lesen

def treffer(nr):
    aus = []
    n = re.escape(nr)
    for d in startbar.zeilen_liste():
        if d["nr"] == nr:
            aus.append("Liste: " + d["zeile"])
            aus.append("  → %s" % (startbar.sperre(d) or "startbar"))
    for z in startbar.lesen("LISTE-VORGAENGE-ARCHIV.md").splitlines():
        if re.match(r"\| " + n + r" \|", z): aus.append("Archiv: " + z)
    for datei, rolle in startbar.ROLLEN + [("ARBEIT-BETRIEB.md", "Ford")]:
        for z in startbar.lesen(datei).splitlines():
            if re.match(r"- \*\*(Zu|Alt|Von [^*]*zu) " + n + r"\b", z): aus.append("%s (%s): %s" % ("Alt" if z.startswith("- **Alt") else "Zu", rolle, z[:600] + (" …" if len(z) > 600 else "")))
    for z in startbar.lesen("VORGANGSARCHIV.md").splitlines():
        if re.match(r"- \*\*" + n + r"[ ,.*:]", z): aus.append("Vorgangsarchiv: " + z[:600] + (" …" if len(z) > 600 else ""))
    pre = nr.replace(".", "").lower()
    for ordner in startbar.CHEF_ORDNER:
        d = os.path.join(DOCS, "chefsache", ordner)
        aus += ["Chefsache: %s/%s" % (ordner, f) for f in (sorted(os.listdir(d)) if os.path.isdir(d) else []) if f.lower().startswith(pre + "-")]
    for d in startbar.zeilen_liste():
        if nr in d["warte"]: aus.append("Wartet darauf: %s (%s, %s)" % (d["nr"], d["besitzer"], d["stand"]))
    return aus

def ansicht(rolle, nur_startbar=False, alle=False):
    zs = startbar.plan(rolle)
    ruht = 0 if alle else startbar.kuer_ruht()  # 2052: solange irgendwo Muss/Eilt startbar ist, Kür nur als Zahl
    p = startbar.pause(startbar.lesen(startbar.VORRAT.get(rolle, "")))
    print("%s: %d offen, %d Muss, %d startbar%s (Reihenfolge = Vorrang; „für X“: X wartet auf dich)" % (
        rolle, len(zs), sum(1 for z in zs if z[1] == "M"), sum(1 for z in zs if not z[4]), (", PAUSE bis " + p) if p else ""))
    kuer = 0
    for nr, kl, titel, d, g in zs:
        if nur_startbar and g: continue
        if ruht and kl not in ("M", "M?"): kuer += 1; continue
        print("%s | %s | %s%s | %s | %s" % (nr, kl, d["stand"][:60], (" | wartet auf " + ", ".join(d["warte"])) if d["warte"] else "",
                                         re.sub(r"\*\*|`", "", titel)[:110], g or "startbar"))
    if kuer: print("Kür: %d ruht, %d Muss/Eilt startbar (2052; `--alle` zeigt sie)" % (kuer, ruht))
    if rolle == "Sokrates":  # 1236: große Vorhaben vor dem ersten Code-Commit, gebündelt in der Chefrunde
        for d in startbar.zeilen_liste():
            if "Chef Gespräch" in startbar.offen_warte(d): print("GESPRÄCH %s (%s): %s" % (d["nr"], d["besitzer"], re.sub(r"\*\*|`", "", d["titel"])[:110]))
    gel = [x for x in startbar.loesen(False) if x[1] == rolle]
    for nr, wer, weg, st in gel: print("GELÖST %s: wartet auf %s erfüllt (setzt lauf.py)" % (nr, ", ".join(weg)))

def archivbereich(paare):
    """686: alte Bereichsnamen im Archiv berichtigen; feste Zuordnung je Nummer geht vor einordnen()."""
    fest = {}
    for p in paare:
        nr, _, b = p.partition("=")
        if not bereiche.gueltig(b.strip()): sys.exit("vorgang.py: %s ist kein gültiger Bereich (%s)" % (b, p))
        fest[nr.strip()] = b.strip()
    name = "LISTE-VORGAENGE-ARCHIV.md"
    aus, geaendert, unbekannt, gesehen = [], 0, [], set()
    for z in startbar.lesen(name).split("\n"):
        t = z.split(" | ")
        if z.startswith("| ") and len(t) >= 4 and t[0][2:].strip() not in ("Nr.",) and not z.startswith("|---"):
            nr, alt = t[0][2:].strip(), t[2].strip()
            neu_b = fest.get(nr) or (alt if bereiche.gueltig(alt) else bereiche.einordnen(alt))
            if nr in fest: gesehen.add(nr)
            if neu_b.startswith("?"): unbekannt.append(nr)
            elif neu_b != alt:
                t[2] = neu_b; z = " | ".join(t); geaendert += 1
        aus.append(z)
    schreiben(name, "\n".join(aus))
    fehlt = sorted(set(fest) - gesehen)
    print("vorgang.py archivbereich: %d Felder berichtigt%s%s" % (geaendert,
          ("; bleibt unbekannt: " + ", ".join(unbekannt)) if unbekannt else "", ("; nicht im Archiv: " + ", ".join(fehlt)) if fehlt else ""))

def haupt(a):
    rolle = None
    if "--rolle" in a:
        i = a.index("--rolle")
        if i + 1 >= len(a) or a[i + 1].capitalize() not in ROLLEN:
            sys.exit("vorgang.py: --rolle braucht eine von: " + ", ".join(ROLLEN))
        rolle = a[i + 1].capitalize(); del a[i:i + 2]
        rest = [x for x in a if x != "--alle"]  # 2052: --alle zeigt die Kür
        if not rest or rest == ["--startbar"]: return ansicht(rolle, bool(rest), "--alle" in a)
    if not a: print(__doc__); sys.exit(2)
    b = a[0]
    if b in ("--hilfe", "-h", "--help", "hilfe"):  # 1739 (Bauliste 7.1): fand „nichts“
        print(__doc__); return
    if b in ("auftrag", "schliessen"):  # 1739
        import auftrag; return auftrag.haupt(a, fertig=lambda nr: fertig(nr, rolle), wieder=wieder_offen)
    if b in uebergabe.BEFEHLE:  # 1760
        r = uebergabe.haupt(a); sys.exit(3 if r == "BELEGT" else 0)
    if b == "chefwort":  # 1762
        import chefwort; return chefwort.haupt(a)
    if b == "rueckmeldung":  # 1763
        import rueckmeldung; return rueckmeldung.haupt(a)
    if b == "lehre":  # 1739 Lehrenbuch
        import lehren; return lehren.haupt(a)
    if b == "pruefen":
        f = startbar.pruefen_liste()
        f += [(d["nr"], tf) for d in startbar.zeilen_liste() if not d["stand"].startswith("erledigt") and (tf := titel_fehler(d["titel"]))]  # 2134
        for nr, x in f: print("%s: %s" % (nr, x))
        print("vorgang.py pruefen: %s" % ("%d Fehler" % len(f) if f else "ohne Fehler")); sys.exit(1 if f else 0)
    if b == "archivbereich": return archivbereich(a[1:])
    wer = None
    if b in ("setze", "klasse") and "--sitzung" in a:  # 2066-Ü9: wer setzt (Kl. Jetzt nur Sokrates)
        i = a.index("--sitzung")
        if i + 1 >= len(a): sys.exit("vorgang.py: --sitzung braucht eine Rolle")
        wer = a[i + 1]; del a[i:i + 2]
    if b == "stand" and len(a) == 3: return stand_setzen(a[1], a[2], rolle)
    if b == "warte" and len(a) == 3: return warte_setzen(a[1], a[2], rolle)
    if b == "setze" and len(a) >= 3: return setzen(a[1], a[2:], rolle, wer)
    if b == "klasse" and len(a) == 3: return klasse(a[1], a[2], rolle, wer)
    if b == "fertig" and len(a) == 2: return fertig(a[1], rolle)
    if b == "greift" and len(a) == 3: return greift(a[1], a[2], rolle)
    if b == "bautest" and len(a) == 3: return bautest(a[1], a[2], rolle)
    if b == "ordnen" and len(a) == 1: return print("vorgang.py: %d Zeilen nach Klasse geordnet (1543)" % ordnen())
    if b == "rang" and len(a) in (3, 4): return rang(a[1], a[2], a[3] if len(a) == 4 else None, rolle)
    if b == "neu" and len(a) >= 5:
        nr = a[a.index("--nr") + 1] if "--nr" in a else None
        r = [x for k, x in enumerate(a[1:], 1) if x not in ("--nr", "--oben") and a[k - 1] != "--nr"]
        if len(r) == 4: return neu(r[0], r[1], r[2], r[3], nr, "--oben" in a)
    if b == "build" and len(a) >= 2:
        n = a[1].lstrip("t")
        if "--mit" in a:
            return build_mit(n, [x for x in re.split(r"[,\s]+", " ".join(a[a.index("--mit") + 1:])) if x])
        return build_abschluss(n, a[a.index("--datei") + 1] if "--datei" in a else None, "--probe" in a)
    if b in ("stand", "warte", "setze", "klasse", "fertig", "greift", "bautest", "rang", "neu", "build"): print(__doc__); sys.exit(2)
    for nr in a:
        print("== %s" % nr)
        print("\n".join(treffer(nr)) or "nichts gefunden")

SCHREIBT = ("stand", "warte", "setze", "klasse", "fertig", "schliessen", "rang", "ordnen", "neu", "build")

def liegt_melden(vorher):
    """891 (654, Chef 10.11., 17:15; 506 lag 16:43–17:00, Ford lief erst 16:59): neu startbares Muss nennen; läuft keine Sitzung
    der Rolle, meldet der Schreibende es Ford sofort wie einen Nachfolger („Start <Rolle> <Nr>, <Commit>“, LISTE-BETRIEB.md „Meldungen an Ford“)."""
    try:
        startbar.neu_laden()
        neu = sorted(startbar.startbares_muss() - vorher)
    except Exception: return
    for r, nr in neu:
        print("LIEGT %s (%s) ist jetzt startbar (891): nach dem Push `list_sessions`; läuft keine Sitzung %s (working) und ist es nicht deine "
              "Rolle, `send_message` an Ford „Start %s %s, <Commit>“" % (nr, r, r, r, nr))

if __name__ == "__main__":
    a = sys.argv[1:]
    schreibt = any(x in SCHREIBT for x in a[:1] + a[2:3])  # auch nach --rolle ROLLE vorn
    try: vorher = startbar.startbares_muss() if schreibt else None
    except Exception: vorher = None
    haupt(a)
    if vorher is not None: liegt_melden(vorher)
