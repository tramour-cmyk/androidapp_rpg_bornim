#!/usr/bin/env python3
"""2078 (Chef 29.11., 20:01, Votum A): PostToolUse-Haken für list_sessions, get_session und archive_session im Disponenten.

Der Disponent sieht statt des Roh-JSON höchstens eine Zeile je Sitzung; die volle Antwort liegt als Datei für lauf.py
(SEITE, wie „saved to <Pfad>“ von list_sessions, 2042 d). Weg: Feld `updatedMCPToolOutput` (code.claude.com/docs/en/hooks,
„PostToolUse decision control“, Seite vom 29.11.2026, 20:35 GMT; live geprüft 29.11., 23:27).

Ausgabe je Werkzeug:
  list_sessions:  SEITE <Pfad> | n Sitzungen, a archiviert (Datei nur als SEITE an lauf.py, nicht lesen; 2078)
                  SITZUNG …<6> | <Titel> | <Status> | <n Tsd.|->    (lauf.sitzung_zeilen, je lebende Sitzung)
                  # has_more: ja | after_id <last_id> | letzte created_at <…>     bzw. # has_more: nein
  get_session:    Kurzzeile (kosten.kurzzeilen) <id> | <Status> | updated_at | Titel | Kosten | created_at | used_tokens | voll: <Pfad> [| Frage: …]
  archive_session: ARCHIVIERT <Kurzzeile> bzw. bei anderer Antwort ihr Text auf einer Zeile (höchstens 300 Zeichen) | voll: <Pfad>
Nur in der Sitzung des Disponenten (neustart-haken.name, erste Nachricht); andere Rollen sehen alles. Antworten bis KURZ Byte,
Fehler und unbekannte Form bleiben unverändert (lieber zu viel als still das Falsche). Stets Exit 0.
Test: python3 tools/sitzung_haken_test.py"""
import importlib.util, json, os, re, sys

H = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, H)
ABLAGE = os.environ.get("BORNIM_SEITEN", "/tmp/bornim-seiten")
KURZ = 300  # Byte: kürzere Antworten (Fehler, „archived“) bleiben, wie sie sind
WERKZEUGE = ("list_sessions", "get_session", "archive_session")


def text_von(antwort):
    """Text der MCP-Antwort: Liste von Blöcken [{type: text, text}], Zeichenkette oder {content: [...]}; sonst None."""
    if isinstance(antwort, str): return antwort
    if isinstance(antwort, dict) and isinstance(antwort.get("content"), list): antwort = antwort["content"]
    if isinstance(antwort, list) and antwort and all(isinstance(b, dict) and b.get("type") == "text" for b in antwort):
        return "\n".join(str(b.get("text", "")) for b in antwort)
    return None


def ccr(text):
    """ccr-Objekt aus dem Text (auch im Rahmen <other-session …>), sonst None."""
    i = text.find('{"ccr"')
    if i < 0: return None
    try: o = json.JSONDecoder().raw_decode(text[i:])[0].get("ccr")
    except ValueError: return None
    return o if isinstance(o, dict) else None


def status(s):
    """Status wie lauf.sitzung_zeilen und kosten.kurzzeilen (working, blocked, need_input, failed, idle, archived)."""
    if s.get("session_status") == "SESSION_STATUS_ARCHIVED": return "archived"
    b = s.get("status_bucket", "") or ""
    pts = s.get("post_turn_summary") or s.get("external_metadata", {}).get("post_turn_summary") or {}
    if pts.get("status_category") == "need_input" or ("BLOCKED" in b and s.get("session_status") == "SESSION_STATUS_IDLE"): return "need_input"
    if "WORKING" in b: return "working"
    if "BLOCKED" in b: return "blocked"
    if "FAILED" in b: return "failed"
    return "working" if s.get("session_status") == "SESSION_STATUS_RUNNING" else "idle"


def eins(t, n=None):
    t = re.sub(r"\s+", " ", str(t or "")).replace("|", "/").strip()
    return t if n is None or len(t) <= n else t[:n - 1] + "…"


def kurzzeile(s, pfad):
    """Kurzzeile nach kosten.kurzzeilen (lauf.py liest sie als SEITE), dazu „voll: <Pfad>“ und die offene Frage, falls da."""
    m = s.get("external_metadata") or {}
    k = (m.get("usage") or {}).get("cost_usd")
    tk = (s.get("context_usage") or m.get("context_usage") or {}).get("used_tokens")
    pts = dict(m.get("post_turn_summary") or {}, **(s.get("post_turn_summary") or {}))
    z = " | ".join([s.get("id", "?"), status(s), s.get("updated_at", "-"), eins(s.get("title"), 90) or "-",
                    "%.2f" % k if isinstance(k, (int, float)) else "-", s.get("created_at", "-"), str(tk) if tk else "-", "voll: " + pfad])
    if pts.get("needs_action"): z += " | Frage: " + eins(pts["needs_action"], 200)
    return z


def ablegen(text, eingabe, werkzeug):
    os.makedirs(ABLAGE, exist_ok=True)
    tid = "".join(c for c in str(eingabe.get("tool_use_id") or "x") if c.isalnum() or c in "_-")[-40:]
    p = os.path.join(ABLAGE, "%s-%s.txt" % (werkzeug, tid))
    with open(p, "w", encoding="utf-8") as f: f.write(text)
    return p


def kurzform(eingabe):
    """Ersatztext (eine Zeile je Sitzung) oder None (Antwort bleibt)."""
    name = str(eingabe.get("tool_name") or "")
    w = next((x for x in WERKZEUGE if name.endswith("__" + x)), None)
    if not w: return None
    text = text_von(eingabe.get("tool_response"))
    if text is None or len(text.encode()) <= KURZ: return None
    c = ccr(text)
    if w == "list_sessions":
        if c is None or not isinstance(c.get("data"), list): return None
        p = ablegen(text, eingabe, w)
        import lauf
        daten = c["data"]
        arch = sum(1 for s in daten if s.get("session_status") == "SESSION_STATUS_ARCHIVED")
        aus = ["SEITE %s | %d Sitzungen, %d archiviert (Datei nur als SEITE an lauf.py, nicht lesen; 2078)" % (p, len(daten), arch)]
        aus += lauf.sitzung_zeilen(daten)
        if c.get("has_more"):
            aus.append("# has_more: ja | after_id %s | letzte created_at %s" % (c.get("last_id") or (daten[-1].get("id") if daten else "-"),
                                                                              daten[-1].get("created_at", "-") if daten else "-"))
        else: aus.append("# has_more: nein")
        return "\n".join(aus)
    p = ablegen(text, eingabe, w)
    if c is not None and c.get("id"): return ("ARCHIVIERT " if w == "archive_session" else "") + kurzzeile(c, p)
    if w == "archive_session": return "ARCHIVIERT? %s | voll: %s" % (eins(text, 300), p)
    return None


def disponent(eingabe):
    """Ist die Sitzung der Disponent? Erkennung wie neustart-haken (erste Nachricht, je Sitzung zwischengespeichert)."""
    try:
        spec = importlib.util.spec_from_file_location("neustart_haken", os.path.join(H, "neustart-haken.py"))
        nh = importlib.util.module_from_spec(spec); spec.loader.exec_module(nh)
        sitzung = "".join(c for c in str(eingabe.get("session_id") or "x") if c.isalnum() or c == "-")[:64]
        return nh.name(eingabe.get("transcript_path"), sitzung).startswith("Disponent")
    except Exception:
        return False


def antwort(eingabe, alle=False):
    """JSON für Claude Code oder None. alle=True nur für Tests (ohne Prüfung auf den Disponenten)."""
    if not (alle or disponent(eingabe)): return None
    try: k = kurzform(eingabe)
    except Exception: return None
    if k is None: return None
    return {"hookSpecificOutput": {"hookEventName": "PostToolUse", "updatedMCPToolOutput": [{"type": "text", "text": k}]}}


def main():
    try: eingabe = json.load(sys.stdin)
    except ValueError: return
    a = antwort(eingabe)
    if a: print(json.dumps(a, ensure_ascii=False))


if __name__ == "__main__":
    main()
