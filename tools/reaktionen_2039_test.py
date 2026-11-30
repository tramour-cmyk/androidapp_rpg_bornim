#!/usr/bin/env python3
"""2039 Teil 2 B: ein Tippen auf 👍/👎 unter Bild oder Film (callback_query) landet in reaktionen.tsv wie eine Reaktion (Vorgang, 👍/👎,
Kennung), wird bei Telegram beantwortet (answerCallbackQuery) und der Knopf zeigt die Wahl (editMessageReplyMarkup).
Ohne Netz. Aufruf: python3 tools/reaktionen_2039_test.py"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reaktionen as r

fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else zeige))

kennung = {"5100": ("2026-11-29 13:30", "1708", "Ulla")}
tippen = {"update_id": 900, "callback_query": {"id": "q1", "from": {"id": r.CHAT}, "data": "👍",
          "message": {"message_id": 5100, "date": 1795000000, "chat": {"id": r.CHAT}}}}
reaktion = {"update_id": 901, "message_reaction": {"chat": {"id": r.CHAT}, "message_id": 5100, "date": 1795000100,
            "new_reaction": [{"type": "emoji", "emoji": "👎"}]}}
fremd = {"update_id": 902, "callback_query": {"id": "q2", "from": {"id": 1}, "data": "👍",
         "message": {"message_id": 5100, "date": 1795000000, "chat": {"id": 1}}}}
z = r.zeilen_aus([tippen, reaktion, fremd], kennung)
soll("Tippen ergibt eine Zeile wie eine Reaktion", len(z) == 2 and z[0][2] == "reaktion" and z[0][3] == "👍" and z[0][4] == "5100", z)
soll("Tippen ist dem Vorgang zugeordnet", z and z[0][5:7] == ["1708", "Ulla"], z)
soll("Reaktion gilt weiter", len(z) == 2 and z[1][3] == "👎", z)
soll("fremder Chat zählt nicht", all(x[0] != "902" for x in z), z)
soll("Urteil aus Tippen wie aus Reaktion", r.urteil(z[0][3]) == "✓")

aufrufe = []
r.telegram = lambda m, **p: aufrufe.append((m, p)) or True
r.antworten([tippen, reaktion, fremd])
meth = [m for m, _ in aufrufe]
soll("answerCallbackQuery für das Tippen des Chefs", ("answerCallbackQuery", "q1") in [(m, p.get("callback_query_id")) for m, p in aufrufe], aufrufe)
soll("fremdes Tippen nur beantwortet, nicht umgefärbt", meth.count("editMessageReplyMarkup") == 1, aufrufe)
ed = next((p for m, p in aufrufe if m == "editMessageReplyMarkup"), {})
knopf = json.loads(ed.get("reply_markup", "{}")).get("inline_keyboard", [[]])[0]
soll("Knopf zeigt die Wahl (👍 ✓), 👎 bleibt wählbar", [k["text"] for k in knopf] == ["👍 ✓", "👎"] and [k["callback_data"] for k in knopf] == ["👍", "👎"], knopf)
soll("Knopf an der Meldung 5100", ed.get("message_id") == 5100 and ed.get("chat_id") == r.CHAT, ed)
# Fehler bei Telegram (Anfrage zu alt) hält das Ablegen nicht an
def kaputt(m, **p): raise RuntimeError("query is too old")
r.telegram = kaputt
try: r.antworten([tippen]); ok = True
except Exception as e: ok = False
soll("zu alte Anfrage: kein Abbruch", ok)
print("REAKTIONEN2039 %d Fehler" % fehl)
sys.exit(1 if fehl else 0)
