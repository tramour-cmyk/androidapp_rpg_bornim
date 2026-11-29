# 2046 Beleg: Testausgabe vorher/nachher (Nachlieferung zu 2046-Ü5, Prüfer Wanda 26.11., 11:56)

Am Rechner mit Kaufmodellen (`python3 tools/godot/bau_am_rechner.py --cache --laden`, Kaufrepo stufe1), je Test genau der Befehl aus `.github/workflows/godot.yml` „Skripte pruefen“ (:705 stehen_973, :720 biss_1284 mit SEED 7, 9, 13, :727 tausch_1041), gefiltert mit dem grep von dort. Vorher = a8bbc2abf (Zweig nach Merge main, vor 2046), nachher = 711f2be7f (Spitze). Lauf 26.11., 11:58–12:01.

## biss_1284, vorher

```
SCRIPT ERROR: Invalid assignment of property or key 'biss_verdeckt' with value of type 'bool' on a base object of type 'Node3D (figur.gd)'.
SCRIPT ERROR: Invalid access to property or key 'biss_verdeckt' on a base object of type 'Node3D (figur.gd)'.
SCRIPT ERROR: Invalid access to property or key 'biss_verdeckt' on a base object of type 'Node3D (figur.gd)'.
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, Treffer (Bild 99): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Gehen", "Stehen", "Lefzen", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefze
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 272): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Der Angriff von Riesenratte 3 geht an Ansgar vorbei.
BISS1284 FEHLER RATS/FIGHTER wolf2 an hero, daneben (Bild 593): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Ausweichen links", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Ausweichen links", "Stehen", "Gehen", "Stehen", "Lef
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, Treffer (Bild 873): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 1 trifft Ansgar: 1 Schaden.
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 1032): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Lefzen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen"] – Der Angriff von Riesenratte 3 geht an Ansgar vor
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, Treffer (Bild 1473): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 1 trifft Ansgar:
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 1627): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Lefzen"] – Riesenratte 3 verfehlt Ansg
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, Treffer (Bild 2087): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Ausweichen", "Stehen"] – Riesenratte 1 trifft Ans
BISS1284 FEHLER RATS/FIGHTER wolf2 an hero, Treffer (Bild 1252): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Ausweichen links", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Riesenr
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 2241): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Tod", ""] – Riesenratte 3 zielt auf Ansgar, doch daneben.
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, Treffer (Bild 2672): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Tod", ""] – Riesenratte 1 trifft Ansgar: 1 Schad
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, Treffer (Bild 99): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen"] – Riesenratte 1 landet 
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, daneben (Bild 269): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen"] – Der Angriff von Riesenratte 3 geht an Osgar vorbei.
BISS1284 FEHLER RATS/CLERIC wolf2 an merc, daneben (Bild 622): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Ausweichen links", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen"] –
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, Treffer (Bild 856): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 1 trifft Osgar: 2 
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, daneben (Bild 1010): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Der Angriff von Riesenratte 3
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, Treffer (Bild 1591): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 1 trifft Osgar: 2
BISS1284 FEHLER RATS/CLERIC wolf2 an merc, daneben (Bild 1268): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Tod", ""] – Riesenratte 2 zielt auf Brakka, doch daneben.
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, daneben (Bild 1745): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Tod", ""] – Der Angriff von Riesenratte 3 geht an
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, Treffer (Bild 2208): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Tod", ""] – Riesenratte 1 landet einen Treffer be
BISS1284 20 Angriffe, 20 Fehler
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 99): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Gehen", "Stehen", "Lefzen", "Treffer", "Stehen", "Lefzen"] – Rie
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, daneben (Bild 308): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Gehen", "Stehen", "Rennen", "St
BISS1284 FEHLER RATS/FIGHTER wolf2 an hero, Treffer (Bild 483): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 2 trifft Ansgar: 
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 864): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 3 verfehlt Ansgar.
BISS1284 FEHLER RATS/FIGHTER wolf2 an hero, daneben (Bild 1235): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Ausweichen links", "Stehen", "Lefzen", "Stehen"] – Riesenratte 2 verf
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 1642): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Lefzen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Ausweichen zurück", "Stehen"] – Riesenratte 3 verfehlt Ans
BISS1284 FEHLER RATS/FIGHTER wolf2 an hero, daneben (Bild 1796): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Ausweichen links", "Stehen", "Lefzen", "Stehen"] – Riesenratte 2 ziel
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, Treffer (Bild 2107): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Ausweichen links", "Stehen"] – Riesenratte 3 landet einen T
BISS1284 FEHLER RATS/FIGHTER wolf2 an hero, Treffer (Bild 2276): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Lefzen", "Stehen"] – Riesenratte 2 erwischt Ansg
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, daneben (Bild 1071): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Der Angriff von Riesenratte 1 geht an Ansgar vorbei.
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 2633): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Der Angriff von Riesenratte 3 geht an Ansgar vorbei.
BISS1284 FEHLER RATS/FIGHTER wolf2 an hero, daneben (Bild 2787): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Riesenratte 2 zielt auf Ansgar, doch daneben.
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, daneben (Bild 99): OHNE BISS, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Rennen", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen"] – Riesenratte 3 zielt auf O
BISS1284 FEHLER RATS/CLERIC wolf2 an merc, Treffer (Bild 573): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 2 erwisc
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, daneben (Bild 233): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Lefzen", "Tod", ""] – Der Angriff von Riesenratte 
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, daneben (Bild 905): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Riesenratte 3 verfehlt Osgar.
BISS1284 FEHLER RATS/CLERIC wolf2 an merc, Treffer (Bild 1296): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Tod", ""] – Riesenratte 2 trifft Brakka: 1 Schade
BISS1284 17 Angriffe, 17 Fehler
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, daneben (Bild 99): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Der Angriff von Riesenratte 1 
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, Treffer (Bild 641): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Ausweichen links", "Stehen"] – Riesenratte 3 erwischt Ansgar: 2 Schaden.
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, daneben (Bild 898): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 1 zielt auf Ansgar, doch daneben.
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, Treffer (Bild 1271): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Ausweichen links", "Stehen"] – Riesenratte 3 landet einen Treffer bei An
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, Treffer (Bild 1428): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Ausweichen links", "Stehen", "Lefzen"] – Riesenratte 1 trifft Ansgar:
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, Treffer (Bild 1893): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen"] – Riesenratte 1 landet einen Treffer bei Ansgar: 
BISS1284 FEHLER RATS/FIGHTER wolf2 an hero, daneben (Bild 477): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Tod", ""] –
BISS1284 FEHLER RATS/FIGHTER wolf3 an hero, daneben (Bild 1737): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Lefzen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Tod", ""] – Riesenratte 3 verfehlt Ansgar.
BISS1284 FEHLER RATS/FIGHTER wolf1 an hero, Treffer (Bild 2310): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Riesenratte 1 trifft Ansgar: 1 Schaden.
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, Treffer (Bild 99): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 1 erwischt Osgar: 2
BISS1284 FEHLER RATS/CLERIC wolf2 an merc, Treffer (Bild 486): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Lefzen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Treffer", "Stehen", "Lefzen"] – Riesenratte 2 trifft Brakka: 
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, daneben (Bild 786): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Lefzen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen"] – Riesenratte 1 zielt auf Osgar, doch dane
BISS1284 FEHLER RATS/CLERIC wolf2 an merc, Treffer (Bild 1200): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Ausweichen links", "Stehen", "Ausweichen links"] – Riesenrat
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, daneben (Bild 1354): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Lefzen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen"] – Riesenratte 1 verfehlt Osgar.
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, Treffer (Bild 1853): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Lefzen", "Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Treffer", "Stehen"] – Riesenratte 1 landet einen T
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, Treffer (Bild 652): OHNE BISS, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Riesenratte 3 landet einen Treffer bei Osgar: 2 Scha
BISS1284 FEHLER RATS/CLERIC wolf2 an merc, Treffer (Bild 1686): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Ausweichen links", "Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Riesenratte 2 trifft Brakka: 1 Schaden.
BISS1284 FEHLER RATS/CLERIC wolf1 an hero, Treffer (Bild 2236): Biss, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Riesenratte 1 trifft Osgar: 2 Schaden.
BISS1284 18 Angriffe, 18 Fehler
… SCRIPT ERROR insgesamt 1217 Zeilen
```

## biss_1284, nachher

```
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, daneben (Bild 269): Biss, Lücke der Zähne 0.78 m (Körper 0.78, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Rennen", "Biss", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Lefzen"] – Der Angriff von Riesenratte 3 geht an Osgar vorbei.
BISS1284 20 Angriffe, 1 Fehler
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, daneben (Bild 99): OHNE BISS, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Rennen", "Gehen", "Stehen", "Lefzen", "Stehen", "Lefzen"] – Riesenratte 3 zielt auf O
BISS1284 17 Angriffe, 1 Fehler
BISS1284 FEHLER RATS/CLERIC wolf3 an hero, Treffer (Bild 652): OHNE BISS, Lücke der Zähne inf m (Körper inf, Schild inf), verdeckt 0 %, Bewegungen ["Stehen", "Ausweichen zurück", "Stehen", "Lefzen", "Stehen", "Lefzen", "Stehen", "Tod", ""] – Riesenratte 3 landet einen Treffer bei Osgar: 2 Scha
BISS1284 18 Angriffe, 1 Fehler
```

## tausch_1041, vorher

```
hero: los Bild 57, an Bild 78 (0.73 s), Weg 1.50 m, 2.05 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
merc: los Bild 3, an Bild 199 (6.57 s), Weg 1.03 m, 0.16 m/s, Tempo höchstens 1.57-fach der Schritte, Knick höchstens 112°
FEHLER merc geht eckig (Knick 112°)
FEHLER nicht zugleich los (54 Bilder auseinander)
FEHLER nicht zugleich an (121 Bilder auseinander)
FEHLER Tempo ungleich (2.05 gegen 0.16 m/s)
Abstand Held–Söldner kleinster 0.56 m
FEHLER zu nah (unter 0.60 m)
TAUSCH1041 5 Fehler
```

## tausch_1041, nachher

```
hero: los Bild 57, an Bild 78 (0.73 s), Weg 1.50 m, 2.05 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
merc: los Bild 3, an Bild 199 (6.57 s), Weg 1.03 m, 0.16 m/s, Tempo höchstens 1.57-fach der Schritte, Knick höchstens 0°
Abstand Held–Söldner kleinster 0.56 m
FEHLER zu nah (unter 0.60 m)
TAUSCH1041 1 Fehler
```

## stehen_973, vorher

```
  WOLVES Seed 1: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 2: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 3: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 4: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 1: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 2: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 3: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 4: Tod ja, 1 Bilder mit Bewegung ohne Grund bei 44.0 s: gob2 rückt 0.49 m ohne neuen Platz ((1, 0)), Meldung <null> von gob3: Goblin 3 zielt auf Ansgar, doch daneben.
STEHEN973 1
```

## stehen_973, nachher

```
  WOLVES Seed 1: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 2: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 3: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 4: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 1: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 2: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 3: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 4: Tod ja, 0 Bilder mit Bewegung ohne Grund 
STEHEN973 0
```

## stehen_973, nachher an 3659d4e41 (Nachbesserung zu 2046-Ü10: ein Seitschritt je Zug)

```
  WOLVES Seed 1: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 2: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 3: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 4: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 1: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 2: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 3: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 4: Tod ja, 0 Bilder mit Bewegung ohne Grund 
STEHEN973 0
```

## stehen_973, nachher an 55feee192 (Hinweis 2046-Ü14: leerer actor kein neuer Zug)

```
  WOLVES Seed 1: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 2: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 3: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  WOLVES Seed 4: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 1: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 2: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 3: Tod ja, 0 Bilder mit Bewegung ohne Grund 
  GOBLINS Seed 4: Tod ja, 0 Bilder mit Bewegung ohne Grund 
STEHEN973 0
```

## Nachlieferung zu 2046-Ü25 und 2064-Ü2 (Ingo, Kampf, 28.11., 22:43–22:44)

Am Rechner mit Kaufmodellen (`bau_am_rechner.py --cache --laden`, alle 5 Blöcke Treffer im Kaufcache), Befehle und grep aus `.github/workflows/godot.yml` :718 (ausholen_1000) und :771 (ausweichen_546). Zweig `claude/moritz-1589.2` an e91fcc7c1; main an d41bb908f (Arbeitskopie mit denselben gebauten Kaufmodellen).

### ausholen_1000, Zweig e91fcc7c1, 28.11., 22:43

```
gut Ansagen 4, Schläge daraus 2
gut von der Ansage bis zum Schlag immer ausgeholt (0 Bilder ohne)
gut Axt oben: rechte Faust über dem Kopf in 857 von 857 Bildern mit ganzer Haltung
gut Axt in der rechten Faust: höchstens 0.053 m von ihrer Lage in der Faust (43.20 s Stehen, Haltung 0.57)
gut linke Faust am Stiel bei ganzer Haltung: höchstens 0.050 m daneben
gut auf dem Weg zum Ziel ausgeholt: 32 Bilder
gut Hieb beginnt oben: erste Stelle in „Hieb“ [0.34330317381889, 0.3181220736751]
gut aus dem Tritt: Axt nach 0,6 s unten (0 Bilder noch oben)
gut nach dem Schlag ohne neue Ansage keine Haltung (0 Bilder)
AUSHOLEN1000 gut
exit 0
```

### ausweichen_546, Zweig e91fcc7c1, 28.11., 22:43

```
AUSWEICHEN_546 Kampf wartet nach 5.8 s
ok     wolf1: Satz 1.31 m in 0.37 s (3.59 m/s, Drehung bis 0° je Bild), danach 0.01 m bewegt, 1.32 m vom Platz
ok     wolf2: Satz 1.31 m in 0.37 s (3.59 m/s, Drehung bis 0° je Bild), danach 0.01 m bewegt, 1.32 m vom Platz
FEHLER wolf3: Satz 0.00 m in -1.00 s (0.00 m/s, Drehung bis 0° je Bild), danach 0.00 m bewegt, 0.00 m vom Platz
AUSWEICHEN_546 1 Fehler
exit 1
```

### ausweichen_546, main d41bb908f, 28.11., 22:44

```
AUSWEICHEN_546 Kampf wartet nach 13.8 s
ok     wolf1: Satz 1.31 m in 0.37 s (3.59 m/s, Drehung bis 0° je Bild), danach 0.01 m bewegt, 1.32 m vom Platz
ok     wolf2: Satz 1.31 m in 0.37 s (3.59 m/s, Drehung bis 0° je Bild), danach 0.01 m bewegt, 1.32 m vom Platz
ok     wolf3: Satz 1.31 m in 0.37 s (3.59 m/s, Drehung bis 0° je Bild), danach 0.01 m bewegt, 1.32 m vom Platz
AUSWEICHEN_546 0 Fehler
exit 0
```

Fund (nicht behoben, Spielcode 1589.4): am Zweig springt wolf3 nicht aus (Satz 0,00 m), an main ja.

### Gegenprobe ausholen_1000 (lokal, nicht committet)

`godot/kampf/figur.gd:2802` in `_hieb` beim Losgehen `ausholen(false)` (Grak löst auf dem Weg die Haltung); dazu lokal eine Zählzeile im Fenster Würfelzeile bis Hieb:

```
gut Ansagen 4, Schläge daraus 2
FEHLER von der Ansage bis zum Schlag immer ausgeholt (17 Bilder ohne)
gut Axt oben: rechte Faust über dem Kopf in 840 von 840 Bildern mit ganzer Haltung
gut Axt in der rechten Faust: höchstens 0.053 m von ihrer Lage in der Faust (43.20 s Stehen, Haltung 0.57)
gut linke Faust am Stiel bei ganzer Haltung: höchstens 0.050 m daneben
gut auf dem Weg zum Ziel ausgeholt: 15 Bilder
FEHLER Hieb beginnt oben: erste Stelle in „Hieb“ [0.34330317381889, 0.0]
gut aus dem Tritt: Axt nach 0,6 s unten (0 Bilder noch oben)
gut nach dem Schlag ohne neue Ansage keine Haltung (0 Bilder)
ZAEHL Fenster Würfelzeile bis Hieb: 32 Bilder, davon ohne Haltung 17
AUSHOLEN1000 FALSCH 2
exit 1
```

Ohne Eingriff, gleiche Zählzeile: `ZAEHL Fenster Würfelzeile bis Hieb: 32 Bilder, davon ohne Haltung 0`, AUSHOLEN1000 gut. Derselbe Eingriff mit dem Test von 767fc8794: `gut von der Ansage bis zum Schlag immer ausgeholt (0 Bilder ohne)`, AUSHOLEN1000 FALSCH 1 (nur über „Hieb beginnt oben“): die Lücke vor e91fcc7c1.

## 2046 A (Paula, Kampf, 29.11., 11:24–11:56): drei Tests im ganzen Fenster, Gegenprobe je Test

Basis claude/kampf-2071-arena 8e11b8510 (Sokrates 29.11., 11:22), Zweig claude/kampf-2046-fenster. Vorher = Test an 8e11b8510, nachher = 22be6ea3b (tausch_1041), 75431488a (dreh_1072), d59fecc1b (stehen_973); Befehle wie `godot.yml` :699, :706, :728. Mit Kaufmodellen: `bau_am_rechner.py --cache --laden` (Kaufrepo 0010f9a). Ohne: Daten nur „Karten und Texte“, „Klang“ wie `setup-session.sh --warm`. Gegenprobe: Spielcode am Rechner gebrochen, nicht committet, danach `git checkout kampf/figur.gd` (`git diff 8e11b8510 -- godot/kampf godot/regeln` leer).

### Liste aus Feld 2 (`git log d346e889e..d3c8600e9 -- godot/tests`, von 2046 angepasst)

| Test | Regel, Quelle | Fenster | deckt ganz |
|---|---|---|---|
| ausholen_1000 | 1000, F5 | Würfelzeile bis Hieb, jedes Bild (e91fcc7c1) | ja (Fritz 23:23) |
| biss_1284 | 1284, DESIGN-GEGNER.md 11.3 | jedes Bild des Bisses; 2046 nahm nur den Zugriff auf entfallenes biss_verdeckt heraus (6431969db, 711f2be7f), Fenster unverändert | ja |
| tausch_1041 | DESIGN-GEGNER.md 5 Platztausch | vorher 200 Bilder, jetzt Befehl bis beide an home | jetzt ja |
| dreh_1072 | DESIGN-GEGNER.md 5, F7 | vorher ein Bild je Ansage, jetzt jedes Bild Ansage bis Angriff | jetzt ja |
| stehen_973 | DESIGN-GEGNER.md 5 Seitschritt | vorher jeder Eigene, jetzt nur der Vordere im Weg | jetzt ja |
| wege_15894 | 1589.4 | 2046 nur Zeile in logik.txt (7a825cd50); Testcode von 1589.4 (2f2a21fb0, d34b3fce9), nicht von 2046 angepasst | – |

Kein vierter Test mit „nein“.

### tausch_1041 mit Kaufmodellen, vorher
```
hero: los Bild 49, an Bild 70 (0.73 s), Weg 1.50 m, 2.05 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
merc: los Bild 3, an Bild 144 (4.73 s), Weg 2.29 m, 0.48 m/s, Tempo höchstens 1.57-fach der Schritte, Knick höchstens 0°
Abstand Held–Söldner kleinster 0.60 m
TAUSCH1041 0 Fehler
exit 0
```
### tausch_1041 mit Kaufmodellen, nachher
```
FEHLER zugleich ab Bild 49: Held (-0.932464, 0.0, -12.64412), Söldner (-1.104736, 0.0, -11.09368)
hero: los Bild 49, an Bild 70 (0.73 s), Weg 1.50 m, 2.05 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
merc: los Bild 3, an Bild 144 (4.73 s), Weg 2.29 m, 0.48 m/s, Tempo höchstens 1.57-fach der Schritte, Knick höchstens 0°
beide an: Bild 144 (4.80 s); zugleich 7 Bilder; hinterer im Weg des vorderen 0 Bilder, kleinster Abstand zur Strecke 0.63 m
FEHLER nicht nacheinander (7 Bilder beide unterwegs)
Abstand Held–Söldner kleinster 0.60 m
TAUSCH1041 1 Fehler
exit 1
```
### tausch_1041 ohne Kaufmodelle, nachher (Ersatzheld ohne Gehbewegung gleitet, schon vorher rot: 3 Fehler)
```
FEHLER zugleich ab Bild 1: Held (-0.909669, 0.0, -12.6836), Söldner (-1.634113, 0.0, -11.42883)
FEHLER im Weg ab Bild 1: Söldner 0.00 m neben der Strecke des Helden ((-0.909669, 0.0, -12.6836) -> (-1.646891, 0.0, -11.40669))
hero: los Bild 1, an Bild 12 (0.40 s), Weg 1.50 m, 3.75 m/s, Tempo höchstens inf-fach der Schritte, Knick höchstens 0°
FEHLER hero gleitet
merc: los Bild 1, an Bild 12 (0.40 s), Weg 1.50 m, 3.75 m/s, Tempo höchstens inf-fach der Schritte, Knick höchstens 0°
FEHLER merc gleitet
beide an: Bild 12 (0.40 s); zugleich 12 Bilder; hinterer im Weg des vorderen 7 Bilder, kleinster Abstand zur Strecke 0.00 m
FEHLER nicht nacheinander (12 Bilder beide unterwegs)
FEHLER hinterer wartet nicht seitlich (7 Bilder)
Abstand Held–Söldner kleinster 0.00 m
FEHLER zu nah (unter 0.60 m)
TAUSCH1041 5 Fehler
exit 1
```
### tausch_1041 Gegenprobe A1: `1676:	if false and not _strecke_frei(position, home) and n < WARTE_MAX * 2:` (beide gehen zugleich), neu / alt
```
FEHLER zugleich ab Bild 1: Held (-0.932464, 0.0, -12.64412), Söldner (-1.635335, 0.0, -11.42671)
hero: los Bild 1, an Bild 22 (0.73 s), Weg 1.50 m, 2.05 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
merc: los Bild 1, an Bild 65 (2.17 s), Weg 1.50 m, 0.69 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
beide an: Bild 65 (2.17 s); zugleich 22 Bilder; hinterer im Weg des vorderen 0 Bilder, kleinster Abstand zur Strecke inf m
FEHLER nicht nacheinander (22 Bilder beide unterwegs)
Abstand Held–Söldner kleinster 0.01 m
FEHLER zu nah (unter 0.60 m)
TAUSCH1041 2 Fehler
exit 1
--- alt
hero: los Bild 1, an Bild 22 (0.73 s), Weg 1.50 m, 2.05 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
merc: los Bild 1, an Bild 65 (2.17 s), Weg 1.50 m, 0.69 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
Abstand Held–Söldner kleinster 0.01 m
FEHLER zu nah (unter 0.60 m)
TAUSCH1041 1 Fehler
exit 1
```
### tausch_1041 Gegenprobe A2: `1677:		if false and n == 0 and not rueck:` (der hintere tritt nicht zur Seite)
```
FEHLER zugleich ab Bild 129: Held (-0.932464, 0.0, -12.64412), Söldner (-1.635335, 0.0, -11.42671)
FEHLER im Weg ab Bild 129: Söldner 0.00 m neben der Strecke des Helden ((-0.932464, 0.0, -12.64412) -> (-1.646891, 0.0, -11.40669))
hero: los Bild 129, an Bild 150 (0.73 s), Weg 1.50 m, 2.05 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
merc: los Bild 129, an Bild 193 (2.17 s), Weg 1.50 m, 0.69 m/s, Tempo höchstens 1.00-fach der Schritte, Knick höchstens 0°
beide an: Bild 193 (6.43 s); zugleich 22 Bilder; hinterer im Weg des vorderen 22 Bilder, kleinster Abstand zur Strecke 0.00 m
FEHLER nicht nacheinander (22 Bilder beide unterwegs)
FEHLER hinterer wartet nicht seitlich (22 Bilder)
Abstand Held–Söldner kleinster 0.01 m
FEHLER zu nah (unter 0.60 m)
TAUSCH1041 3 Fehler
exit 1
```

### dreh_1072 mit Kaufmodellen, vorher (F, 7, 9)
```
DREH1072 Flanke: 0 Fehler bei 8 Stellungen
exit 0
FEHLER 1072 Dreh: wolf3 77.9 s: Rumpf 121° neben hero (am Gegner, Rand 2.65 m)
DREH1072 Seed 7: 1 Fehler bei 22 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 1
DREH1072 Seed 9: 0 Fehler bei 21 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 0
```
### dreh_1072 mit Kaufmodellen, nachher (F, 7, 9)
```
DREH1072 Flanke: 0 Fehler bei 8 Stellungen
exit 0
FEHLER 1072 Rücken: wolf3 76.9–90.0 s an hero, 395 Bilder: Rücken höchstens 121° (Bild 2480), quer höchstens 0.00 m (Bild -1), am Gegner stehend 365 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 2480)
FEHLER 1072 Dreh: wolf3 76.9–90.0 s an hero, 395 Bilder: Rücken höchstens 121° (Bild 2480), quer höchstens 0.00 m (Bild -1), am Gegner stehend 365 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 2480)
DREH1072 Seed 7: 2 Fehler bei 22 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 2
FEHLER 1072 Rücken: wolf3 69.5–90.0 s an hero, 617 Bilder: Rücken höchstens 105° (Bild 2367), quer höchstens 0.00 m (Bild -1), am Gegner stehend 451 Bilder, Rumpf höchstens 1° neben dem Ziel (Bild 2555)
FEHLER 1072 Rücken: wolf3 58.9–78.8 s an hero, 596 Bilder: Rücken höchstens 123° (Bild 1974), quer höchstens 0.00 m (Bild -1), am Gegner stehend 464 Bilder, Rumpf höchstens 108° neben dem Ziel (Bild 1976)
FEHLER 1072 Dreh: wolf3 58.9–78.8 s an hero, 596 Bilder: Rücken höchstens 123° (Bild 1974), quer höchstens 0.00 m (Bild -1), am Gegner stehend 464 Bilder, Rumpf höchstens 108° neben dem Ziel (Bild 1976)
DREH1072 Seed 9: 3 Fehler bei 21 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 3
```
Seed 9, Bilder mit Rücken über 90° (Messlauf mit Zeile je Bild): 1959–2034 wolf3 rennt heim (gang heim, Rennen, 5,4 m/s) 104°, steht danach in Hocke 108°, Rand 2,63 m; 2068–2085 rennt heim 97°; 2357–2368 rennt heim 91–105°.
### dreh_1072 ohne Kaufmodelle, vorher / nachher
```
FEHLER 1072 Dreh: wolf1 +30° neben der Achse: Rumpf 60° neben dem Helden (steht nach 2.0 s, Rand 1.65 m)
FEHLER 1072 Dreh: wolf1 -30° neben der Achse: Rumpf 120° neben dem Helden (steht nach 2.0 s, Rand 1.65 m)
FEHLER 1072 Dreh: wolf1 -90° neben der Achse: Rumpf 125° neben dem Helden (steht nach 2.0 s, Rand 1.46 m)
FEHLER 1072 Dreh: wolf1 -120° neben der Achse: Rumpf 95° neben dem Helden (steht nach 2.0 s, Rand 1.46 m)
DREH1072 Flanke: 4 Fehler bei 8 Stellungen
exit 4
FEHLER 1072 Dreh: wolf1 1.0 s: Rumpf 82° neben hero (am Gegner, Rand 1.65 m)
FEHLER 1072 Dreh: wolf3 1.1 s: Rumpf 121° neben hero (am Gegner, Rand 1.52 m)
FEHLER 1072 Dreh: wolf1 1.0 s: Rumpf 82° neben hero (am Gegner, Rand 1.65 m)
FEHLER 1072 Dreh: wolf3 1.1 s: Rumpf 121° neben hero (am Gegner, Rand 1.52 m)
DREH1072 Seed 7: 4 Fehler bei 29 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 4
FEHLER 1072 Dreh: wolf1 1.0 s: Rumpf 82° neben hero (am Gegner, Rand 1.65 m)
FEHLER 1072 Dreh: wolf3 1.1 s: Rumpf 121° neben hero (am Gegner, Rand 1.52 m)
FEHLER 1072 Dreh: wolf1 1.0 s: Rumpf 82° neben hero (am Gegner, Rand 1.65 m)
FEHLER 1072 Dreh: wolf3 1.1 s: Rumpf 121° neben hero (am Gegner, Rand 1.52 m)
DREH1072 Seed 9: 4 Fehler bei 25 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 4
--- nachher
FEHLER 1072 Dreh: wolf1 +30° neben der Achse: Rumpf 60° neben dem Helden (steht nach 2.0 s, Rand 1.65 m)
FEHLER 1072 Dreh: wolf1 -30° neben der Achse: Rumpf 120° neben dem Helden (steht nach 2.0 s, Rand 1.65 m)
FEHLER 1072 Dreh: wolf1 -90° neben der Achse: Rumpf 125° neben dem Helden (steht nach 2.0 s, Rand 1.46 m)
FEHLER 1072 Dreh: wolf1 -120° neben der Achse: Rumpf 95° neben dem Helden (steht nach 2.0 s, Rand 1.46 m)
DREH1072 Flanke: 4 Fehler bei 8 Stellungen
exit 4
FEHLER 1072 Dreh: wolf1 0.0–7.8 s an hero, 234 Bilder: Rücken höchstens 82° (Bild 9), quer höchstens 0.00 m (Bild -1), am Gegner stehend 204 Bilder, Rumpf höchstens 82° neben dem Ziel (Bild 31)
FEHLER 1072 Rücken: wolf3 0.0–12.4 s an hero, 370 Bilder: Rücken höchstens 121° (Bild 9), quer höchstens 0.00 m (Bild -1), am Gegner stehend 340 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 31)
FEHLER 1072 Dreh: wolf3 0.0–12.4 s an hero, 370 Bilder: Rücken höchstens 121° (Bild 9), quer höchstens 0.00 m (Bild -1), am Gegner stehend 340 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 31)
FEHLER 1072 Dreh: wolf1 0.0–14.8 s an hero, 444 Bilder: Rücken höchstens 82° (Bild 8), quer höchstens 0.00 m (Bild -1), am Gegner stehend 414 Bilder, Rumpf höchstens 82° neben dem Ziel (Bild 31)
FEHLER 1072 Rücken: wolf3 0.0–24.5 s an hero, 733 Bilder: Rücken höchstens 136° (Bild 597), quer höchstens 0.00 m (Bild -1), am Gegner stehend 703 Bilder, Rumpf höchstens 136° neben dem Ziel (Bild 597)
FEHLER 1072 Dreh: wolf3 0.0–24.5 s an hero, 733 Bilder: Rücken höchstens 136° (Bild 597), quer höchstens 0.00 m (Bild -1), am Gegner stehend 703 Bilder, Rumpf höchstens 136° neben dem Ziel (Bild 597)
DREH1072 Seed 7: 6 Fehler bei 30 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 6
FEHLER 1072 Rücken: wolf3 0.0–7.8 s an hero, 234 Bilder: Rücken höchstens 121° (Bild 9), quer höchstens 0.00 m (Bild -1), am Gegner stehend 204 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 31)
FEHLER 1072 Dreh: wolf3 0.0–7.8 s an hero, 234 Bilder: Rücken höchstens 121° (Bild 9), quer höchstens 0.00 m (Bild -1), am Gegner stehend 204 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 31)
FEHLER 1072 Dreh: wolf1 0.0–12.4 s an hero, 370 Bilder: Rücken höchstens 82° (Bild 9), quer höchstens 0.00 m (Bild -1), am Gegner stehend 340 Bilder, Rumpf höchstens 82° neben dem Ziel (Bild 31)
FEHLER 1072 Dreh: wolf1 0.0–14.8 s an hero, 444 Bilder: Rücken höchstens 82° (Bild 8), quer höchstens 0.00 m (Bild -1), am Gegner stehend 414 Bilder, Rumpf höchstens 82° neben dem Ziel (Bild 31)
FEHLER 1072 Rücken: wolf3 0.0–24.5 s an hero, 733 Bilder: Rücken höchstens 136° (Bild 597), quer höchstens 0.00 m (Bild -1), am Gegner stehend 703 Bilder, Rumpf höchstens 136° neben dem Ziel (Bild 597)
FEHLER 1072 Dreh: wolf3 0.0–24.5 s an hero, 733 Bilder: Rücken höchstens 136° (Bild 597), quer höchstens 0.00 m (Bild -1), am Gegner stehend 703 Bilder, Rumpf höchstens 136° neben dem Ziel (Bild 597)
DREH1072 Seed 9: 6 Fehler bei 25 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 6
```
### dreh_1072 Gegenprobe C: figur.gd:1851 `var t := 0.0` statt `_turn(…)` in _gerade (nicht zum Weg drehen), Seed 7, neu / alt
```
FEHLER 1072 quer: wolf3 76.9–90.0 s an hero, 395 Bilder: Rücken höchstens 55° (Bild 2315), quer höchstens 0.73 m (Bild 2314), am Gegner stehend 351 Bilder, Rumpf höchstens 0° neben dem Ziel (Bild 2542)
FEHLER 1072 quer: wolf1 46.2–64.1 s an hero, 537 Bilder: Rücken höchstens 15° (Bild 1651), quer höchstens 0.87 m (Bild 1735), am Gegner stehend 438 Bilder, Rumpf höchstens 0° neben dem Ziel (Bild 1490)
DREH1072 Seed 7: 2 Fehler bei 23 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 2
--- alt
DREH1072 Seed 7: 0 Fehler bei 22 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
exit 0
```

### stehen_973 mit Kaufmodellen, vorher / nachher
```
STEHEN973 0
exit 0
--- nachher
STEHEN973 0 (Seitschritt eines Vorderen erlaubt: 1)
exit 0
```
### stehen_973 ohne Kaufmodelle, vorher / nachher (GOBLINS Seed 4 schon vorher rot, 1,76 m, kein Seitschritt)
```
  GOBLINS Seed 4: Tod ja, 1 Bilder mit Bewegung ohne Grund bei 17.8 s: gob3 rückt 1.76 m ohne neuen Platz ((0, 1)), Meldung <null> von hero: Ansgar trifft Goblin 3: 14 Schaden.
STEHEN973 1
exit 1
--- nachher
  GOBLINS Seed 4: Tod ja, 1 Bilder mit Bewegung ohne Grund bei 17.8 s: gob3 rückt 1.76 m ohne neuen Platz ((0, 1)), Meldung <null> von hero: Ansgar trifft Goblin 3: 14 Schaden.
STEHEN973 1 (Seitschritt eines Vorderen erlaubt: 0)
exit 1
```
### stehen_973 Gegenprobe B2: `1935:		var p := Vector2(0.4, 0.0) + c if Arena.strecke_frei(a, b, weg_laenge(), umriss_r(), [ok], zk) else Arena.beiseite(a, b, weg_laenge()…` (wer nicht im Weg steht, tritt 0,4 m beiseite), neu / alt
```
  WOLVES Seed 1: Tod ja, 1 Bilder mit Bewegung ohne Grund bei 46.4 s: wolf3 rückt 0.40 m ohne neuen Platz ((1, 0)), Meldung <null> von wolf1: Wolf 1 reißt an Ansgar: 2 Schaden.
  WOLVES Seed 2: Tod ja, 1 Bilder mit Bewegung ohne Grund bei 50.3 s: wolf1 rückt 0.40 m ohne neuen Platz ((1, 0)), Meldung <null> von wolf2: Wolf 2 beißt Ansgar: 3 Schaden.
  WOLVES Seed 3: Tod ja, 2 Bilder mit Bewegung ohne Grund bei 34.8 s: wolf3 rückt 0.40 m ohne neuen Platz ((1, 0)), Meldung <null> von wolf1: Wolf 1 schnappt nach Ansgar und verfehlt.
  WOLVES Seed 4: Tod ja, 1 Bilder mit Bewegung ohne Grund bei 16.6 s: wolf3 rückt 0.40 m ohne neuen Platz ((1, 0)), Meldung <null> von wolf1: Wolf 1 beißt daneben.
  GOBLINS Seed 1: Tod ja, 2 Bilder mit Bewegung ohne Grund bei 40.3 s: gob2 rückt 0.40 m ohne neuen Platz ((0, 1)), Meldung <null> von gob3: Goblin 3 trifft Ansgar: 2 Schaden.
  GOBLINS Seed 3: Tod ja, 1 Bilder mit Bewegung ohne Grund bei 39.0 s: gob3 rückt 0.40 m ohne neuen Platz ((1, 0)), Meldung <null> von gob1: Goblin 1 erwischt Hilde: 3 Schaden.
  GOBLINS Seed 4: Tod ja, 4 Bilder mit Bewegung ohne Grund bei 16.1 s: gob3 rückt 0.40 m ohne neuen Platz ((1, 0)), Meldung <null> von gob2: Goblin 2 verfehlt Ansgar.
STEHEN973 7 (Seitschritt eines Vorderen erlaubt: 6)
exit 1
--- alt
  GOBLINS Seed 4: Tod ja, 1 Bilder mit Bewegung ohne Grund bei 18.5 s: gob3 rückt 0.40 m ohne neuen Platz ((1, 0)), Meldung <null> von gob2: Goblin 2 verfehlt Ansgar.
STEHEN973 1
exit 1
```
(Gegenprobe B1, nur `continue` nach strecke_frei weg, figur.gd:1935: neu und alt 0, Arena.beiseite gibt für freien Weg den eigenen Platz zurück; darum B2.)

### tools/t logik ohne Kaufmodelle, nachher
```
LOGIK 195 gut, 0 rot (176 s)
(176 s, fertig 29.11., 11:55)
```

### Beleglauf 603 (46254817786) an d59fecc1b, bild=nein, mit Kaufmodellen: rot, ROT 6 Zeilen
```
DREH1072 Flanke: 0 Fehler bei 8 Stellungen
FEHLER 1072 Rücken: wolf3 77.6–90.0 s an hero, 373 Bilder: Rücken höchstens 121° (Bild 2345), quer höchstens 0.00 m (Bild -1), am Gegner stehend 343 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 2358)
FEHLER 1072 Dreh: wolf3 77.6–90.0 s an hero, 373 Bilder: Rücken höchstens 121° (Bild 2345), quer höchstens 0.00 m (Bild -1), am Gegner stehend 343 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 2358)
DREH1072 Seed 7: 2 Fehler bei 22 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
FEHLER 1072 Rücken: wolf3 70.2–90.0 s an hero, 594 Bilder: Rücken höchstens 92° (Bild 2377), quer höchstens 0.00 m (Bild -1), am Gegner stehend 442 Bilder, Rumpf höchstens 1° neben dem Ziel (Bild 2556)
FEHLER 1072 Rücken: wolf3 57.1–77.3 s an hero, 605 Bilder: Rücken höchstens 179° (Bild 1985), quer höchstens 0.00 m (Bild -1), am Gegner stehend 472 Bilder, Rumpf höchstens 123° neben dem Ziel (Bild 1922)
FEHLER 1072 Dreh: wolf3 57.1–77.3 s an hero, 605 Bilder: Rücken höchstens 179° (Bild 1985), quer höchstens 0.00 m (Bild -1), am Gegner stehend 472 Bilder, Rumpf höchstens 123° neben dem Ziel (Bild 1922)
DREH1072 Seed 9: 3 Fehler bei 21 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
STEHEN973 0 (Seitschritt eines Vorderen erlaubt: 1)
FEHLER zugleich ab Bild 49: Held (-0.932464, 0.0, -12.64412), Söldner (-1.104736, 0.0, -11.09368)
FEHLER nicht nacheinander (7 Bilder beide unterwegs)
TAUSCH1041 1 Fehler
TAUSCH2071 0 Fehler bei 32 Fällen, kleinster Abstand 0.60 m
WEGE15894 19 Kämpfe, 13 Rudeltiere geprüft (hinten 33-mal, weicht 5 Bilder), { "durch": 0, "quer": 0, "heran": 0, "ruecken": 0, "stur": 0, "1526": 0, "hinten": 0, "weicht": 0 }, 0 Fehler
test tests/dreh_1072.gd: set -o pipefail; for s in F 7 9; do 
test tests/dreh_1072.gd: set -o pipefail; for s in F 7 9; do 
test tests/tausch_1041.gd: set -o pipefail; timeout 400 ~/god
test tests/dreh_2065.gd: nebenher, Ende 2
test tests/schild_406.gd: nebenher, Ende 124
test tests/wolf_mess_438.gd: nebenher, Ende 1
```
dreh_2065, schild_406 (Ende 124, Zeitgrenze), wolf_mess_438: nicht von 2046 geändert, Fund außerhalb des Auftrags.
