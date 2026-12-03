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

## 2046 Ankunft (Lena, Kampf, 29.11., 23:08–23:24; Auftrag 13:48 nach Chef 13:40)

Zweig claude/kampf-2046-fenster nach Merge origin/claude/kampf-2071-arena 792476e9d (vorlaufend). Geändert nur godot/tests/dreh_1072.gd: geprüft wird jede Ankunft nach einem Weg (unter RUHE, kein Tween, nicht unterwegs(); auch nach Angriff), ab 1 s bis zum nächsten Weg/Angriff jedes Bild Rumpf höchstens DREH_MAX (30°) zum Gegner (Ziel der Ansage, sonst nächster Feind); ausgenommen Flucht (flieht), bedroht (900), Fledermaus (wie dreh_2065). Rücken/quer/Dreh je Ansage nur Auskunft (Zeile „  Ansage …“). DREH_MAX, RUHE, Seeds unverändert.

Systemfrage: dreh_1072 maß vorher nur das Wolfsrudel (GEGNER=WOLVES, 1 Probekampf, 1 Art). dreh_2065 misst 23 Probekämpfe (Probe.FOES), aber nur nachgestellt am Gegner, nicht die Ankunft nach einem Weg; deckt also nicht dasselbe. dreh_1072 nimmt jetzt dieselbe Liste: 23 Probekämpfe; mit Ankunft gemessen 17 Arten (monster id: wolf, dire_wolf, giant_rat, goblin, goblin_archer, goblin_shaman, hobgoblin_captain, kobold, bugbear, boar, giant_centipede, stirge, ochre_jelly, giant_spider, skeleton, zombie, ghoul); BATS/FLEDERMAUS ausgenommen (Rumpf zur Kamera).

### vorher (alter dreh_1072 an 792476e9d), ohne Kaufmodelle, Befehl godot.yml:699
```
DREH1072 Flanke: 0 Fehler bei 8 Stellungen
exit F 0
DREH1072 Seed 7: 12 Fehler bei 30 Ansagen am eigenen Platz; 9 Bisse ohne Platz am Gegner (nur Auskunft)
exit 7 12
DREH1072 Seed 9: 1 Fehler bei 25 Ansagen am eigenen Platz; 4 Bisse ohne Platz am Gegner (nur Auskunft)
exit 9 1
```

### nachher, ohne Kaufmodelle (alle 23 Probekämpfe, SEKUNDEN=90, DURCHGAENGE=2; 149 s und 160 s am Rechner)
```
DREH1072 Seed 7: 52 Fehler bei 326 Ankünften (17 Arten in 23 Probekämpfen); 437 Ansagen, 18 Bisse ohne Platz am Gegner (nur Auskunft)
exit 52
Fehler je Probekampf/Art:
 2 GOBLINS goblin; 6 GRABHUNDE ghoul; 2 GRAK hobgoblin_captain; 2 GRIMM dire_wolf; 7 GRIMM wolf; 3 KOBOLDS kobold; 3 RATS giant_rat; 1 SHAMANS goblin_shaman; 2 SKELETONS skeleton; 2 SLUGS ochre_jelly; 1 SPIDER giant_spider; 4 SPIDER wolf; 8 WIEDERGAENGER3 zombie; 9 WOLVES wolf;
DREH1072 Seed 9: 29 Fehler bei 320 Ankünften (16 Arten in 23 Probekämpfen); 432 Ansagen, 15 Bisse ohne Platz am Gegner (nur Auskunft)
exit 29
Fehler je Probekampf/Art:
 2 GOBLINS goblin; 1 GRABHUNDE ghoul; 1 GRAK goblin; 3 GRAK hobgoblin_captain; 1 GRIMM dire_wolf; 6 GRIMM wolf; 1 KOBOLDS kobold; 2 RATS giant_rat; 3 RUDEL wolf; 3 SHAMANS goblin_shaman; 2 SKELETONS skeleton; 1 SLUGS ochre_jelly; 2 WIEDERGAENGER3 zombie; 1 WOLVES wolf;
FEHLER 1072 nicht zurückgedreht: WOLVES wolf1 (wolf) angekommen Bild 265 (8.8 s), bis Bild 786 (Weg): 491 Bilder gemessen, Rumpf höchstens 44° neben hero (Bild 728)
FEHLER 1072 nicht zurückgedreht: WOLVES wolf3 (wolf) angekommen Bild 434 (14.5 s), bis Bild 922 (Weg): 458 Bilder gemessen, Rumpf höchstens 40° neben hero (Bild 728)
FEHLER 1072 nicht zurückgedreht: WOLVES wolf1 (wolf) angekommen Bild 816 (27.2 s), bis Bild 1416 (Weg): 570 Bilder gemessen, Rumpf höchstens 40° neben hero (Bild 1279)
```

### Gegenprobe grün: FLANKE=1 ohne Kaufwolf (Ankünfte mit Rumpf zum Gegner)
```
  wolf1 +30° neben der Achse: Rumpf 0° neben dem Helden (steht nach 2.0 s, Rand 0.22 m)
  wolf1 -30° neben der Achse: Rumpf 23° neben dem Helden (steht nach 2.0 s, Rand 2.99 m)
  Ankunft WOLVES wolf1 (wolf) angekommen Bild 62 (2.1 s), bis Bild 121 (Weg): 29 Bilder gemessen, Rumpf höchstens 23° neben hero (Bild 92)
  wolf1 +60° neben der Achse: Rumpf 0° neben dem Helden (steht nach 2.0 s, Rand 1.76 m)
  Ankunft WOLVES wolf1 (wolf) angekommen Bild 122 (4.1 s), bis Bild 181 (Weg): 29 Bilder gemessen, Rumpf höchstens 0° neben hero (Bild 152)
  Ankunft WOLVES wolf1 (wolf) angekommen Bild 182 (6.1 s), bis Bild 235 (Weg): 23 Bilder gemessen, Rumpf höchstens 0° neben hero (Bild 212)
  wolf1 -60° neben der Achse: Rumpf 0° neben dem Helden (steht nach 2.8 s, Rand 1.63 m)
  wolf1 +90° neben der Achse: Rumpf 0° neben dem Helden (steht nach 2.0 s, Rand 1.93 m)
  Ankunft WOLVES wolf1 (wolf) angekommen Bild 267 (8.9 s), bis Bild 326 (Weg): 29 Bilder gemessen, Rumpf höchstens 0° neben hero (Bild 297)
  wolf1 -90° neben der Achse: Rumpf 0° neben dem Helden (steht nach 2.0 s, Rand 1.93 m)
  Ankunft WOLVES wolf1 (wolf) angekommen Bild 327 (10.9 s), bis Bild 386 (Weg): 29 Bilder gemessen, Rumpf höchstens 0° neben hero (Bild 357)
  wolf1 +120° neben der Achse: Rumpf 0° neben dem Helden (steht nach 2.0 s, Rand 1.76 m)
  Ankunft WOLVES wolf1 (wolf) angekommen Bild 387 (12.9 s), bis Bild 446 (Weg): 29 Bilder gemessen, Rumpf höchstens 0° neben hero (Bild 417)
  wolf1 -120° neben der Achse: Rumpf 0° neben dem Helden (steht nach 2.0 s, Rand 1.76 m)
  Ankunft WOLVES wolf1 (wolf) angekommen Bild 447 (14.9 s), bis Bild 505 (Ende): 29 Bilder gemessen, Rumpf höchstens 0° neben hero (Bild 477)
DREH1072 Flanke: 0 Fehler bei 8 Stellungen, 8 Ankünfte
```

### Mit Kaufmodellen, nur WOLVES, an 792476e9d: alt / neu
```
[alt F]
DREH1072 Flanke: 0 Fehler bei 8 Stellungen
[alt 7]
DREH1072 Seed 7: 0 Fehler bei 23 Ansagen am eigenen Platz; 1 Bisse ohne Platz am Gegner (nur Auskunft)
[alt 9]
FEHLER 1072 Dreh: wolf1 18.2–41.8 s an hero, 708 Bilder: Rücken höchstens 50° (Bild 1060), quer höchstens 0.00 m (Bild -1), am Gegner stehend 655 Bilder, Rumpf höchstens 50° neben dem Ziel (Bild 1061)
FEHLER 1072 Rücken: wolf3 54.8–75.8 s an hero, 631 Bilder: Rücken höchstens 97° (Bild 1974), quer höchstens 0.00 m (Bild -1), am Gegner stehend 481 Bilder, Rumpf höchstens 1° neben dem Ziel (Bild 2089)
DREH1072 Seed 9: 2 Fehler bei 23 Ansagen am eigenen Platz; 1 Bisse ohne Platz am Gegner (nur Auskunft)
[dreh_1072 F]
DREH1072 Flanke: 0 Fehler bei 8 Stellungen, 11 Ankünfte
[dreh_1072 7]
DREH1072 Seed 7: 0 Fehler bei 37 Ankünften (1 Arten in 1 Probekämpfen); 23 Ansagen, 1 Bisse ohne Platz am Gegner (nur Auskunft)
[dreh_1072 9]
FEHLER 1072 nicht zurückgedreht: WOLVES wolf1 (wolf) angekommen Bild 1061 (35.4 s), bis Bild 1253 (Weg): 162 Bilder gemessen, Rumpf höchstens 50° neben hero (Bild 1091)
DREH1072 Seed 9: 1 Fehler bei 33 Ankünften (1 Arten in 1 Probekämpfen); 23 Ansagen, 1 Bisse ohne Platz am Gegner (nur Auskunft)
```
Der Fall des Chefs (wolf3 Seed 9 Bild 1922, Seed 7 Bild 2345, Lauf 603 an d59fecc1b) tritt an 792476e9d nicht mehr auf: wolf3 steht nach jeder Ankunft mit 0–1° zum Helden (Spielcode 2071). Darum Gegenprobe rot am Spielcode von d59fecc1b.

### Gegenprobe rot: Spielcode figur.gd, kampfort.gd, arena.gd von d59fecc1b (nur am Rechner, zurückgesetzt), Kaufmodelle, WOLVES
```
[alt 7]
FEHLER 1072 Rücken: wolf3 76.9–90.0 s an hero, 395 Bilder: Rücken höchstens 121° (Bild 2480), quer höchstens 0.00 m (Bild -1), am Gegner stehend 365 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 2480)
FEHLER 1072 Dreh: wolf3 76.9–90.0 s an hero, 395 Bilder: Rücken höchstens 121° (Bild 2480), quer höchstens 0.00 m (Bild -1), am Gegner stehend 365 Bilder, Rumpf höchstens 121° neben dem Ziel (Bild 2480)
DREH1072 Seed 7: 2 Fehler bei 22 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
[alt 9]
FEHLER 1072 Rücken: wolf3 69.5–90.0 s an hero, 617 Bilder: Rücken höchstens 105° (Bild 2367), quer höchstens 0.00 m (Bild -1), am Gegner stehend 451 Bilder, Rumpf höchstens 1° neben dem Ziel (Bild 2555)
FEHLER 1072 Rücken: wolf3 58.9–78.8 s an hero, 596 Bilder: Rücken höchstens 123° (Bild 1974), quer höchstens 0.00 m (Bild -1), am Gegner stehend 464 Bilder, Rumpf höchstens 108° neben dem Ziel (Bild 1976)
FEHLER 1072 Dreh: wolf3 58.9–78.8 s an hero, 596 Bilder: Rücken höchstens 123° (Bild 1974), quer höchstens 0.00 m (Bild -1), am Gegner stehend 464 Bilder, Rumpf höchstens 108° neben dem Ziel (Bild 1976)
DREH1072 Seed 9: 3 Fehler bei 21 Ansagen am eigenen Platz; 0 Bisse ohne Platz am Gegner (nur Auskunft)
[dreh_1072 7]
FEHLER 1072 nicht zurückgedreht: WOLVES wolf3 (wolf) angekommen Bild 2324 (77.5 s), bis Bild 2700 (Ende): 265 Bilder gemessen, Rumpf höchstens 121° neben hero (Bild 2561), 82 Bilder bedroht
DREH1072 Seed 7: 1 Fehler bei 34 Ankünften (1 Arten in 1 Probekämpfen); 22 Ansagen, 0 Bisse ohne Platz am Gegner (nur Auskunft)
[dreh_1072 9]
FEHLER 1072 nicht zurückgedreht: WOLVES wolf3 (wolf) angekommen Bild 1976 (65.9 s), bis Bild 2033 (Weg): 27 Bilder gemessen, Rumpf höchstens 108° neben hero (Bild 2006)
DREH1072 Seed 9: 1 Fehler bei 37 Ankünften (1 Arten in 1 Probekämpfen); 21 Ansagen, 0 Bisse ohne Platz am Gegner (nur Auskunft)
```
Bildnummern am Rechner weichen von Lauf 603 ab (Seed 7: 2480 statt 2345; Seed 9: 1974/1976 statt 1985/1922), Fall gleich: wolf3 am Helden 121° bzw. 108°. Seed 9 wolf3 69,5–90 s (alt „Rücken“ 105° im Weg, stehend 1°) ist neu kein Fehler: Weg frei.

### tools/t logik ohne Kaufmodelle (Worktree ohne Kaufdaten), vorher 792476e9d / nachher
```
    WEGE15894 19 Kämpfe, 13 Rudeltiere geprüft (hinten 43-mal, weicht 0 Bilder), { "durch": 0, "quer": 2, "heran": 0, "ruecken": 0, "stur": 0, "1526": 0, "hinten": 34, "weicht": 0 }, 5 FEHLER
LOGIK 194 gut, 1 rot (218 s)
    WEGE15894 19 Kämpfe, 13 Rudeltiere geprüft (hinten 43-mal, weicht 0 Bilder), { "durch": 0, "quer": 2, "heran": 0, "ruecken": 0, "stur": 0, "1526": 0, "hinten": 34, "weicht": 0 }, 5 FEHLER
LOGIK 194 gut, 1 rot (210 s)
```
Gleich; wege_15894 schon vorher rot (Fund außerhalb des Auftrags). dreh_1072 steht nicht in logik.txt.

### Beleglauf 608 (46317718608) an b17ea1c154 (Zweigspitze), bild=nein, mit Kaufmodellen: rot, dreh_1072 an der Zeitgrenze

Schritt „Skripte pruefen“ rot (ROT: 11 Zeilen). dreh_1072: Flanke 22:38:12 fertig; Seed 7 bis 22:44:52 (400 s, timeout, abgebrochen nach KROGG Durchgang 1, 13 von 23 Probekämpfen), Seed 9 bis 22:51:32 (400 s, abgebrochen nach SKELETONS, 21 von 23; WIEDERGAENGER3, GRABHUNDE fehlen). Keine Schlusszeile DREH1072 je Seed. Am Bauserver etwa 2,5-mal langsamer als am Rechner (150–160 s). Zeilen wörtlich (Zeitstempel weg):
```
DREH1072 Flanke: 0 Fehler bei 8 Stellungen, 11 Ankünfte
Durchgang 1 WOLVES: 9 Bisse, 1 danach zurück in die Aufstellung, 24 Ankünfte
Durchgang 2 WOLVES: 8 Bisse, 0 danach zurück in die Aufstellung, 13 Ankünfte
Durchgang 1 RUDEL: 1 Bisse, 0 danach zurück in die Aufstellung, 5 Ankünfte
Durchgang 2 RUDEL: 1 Bisse, 0 danach zurück in die Aufstellung, 4 Ankünfte
Durchgang 1 GRAK: 0 Bisse, 0 danach zurück in die Aufstellung, 8 Ankünfte
Durchgang 2 GRAK: 0 Bisse, 0 danach zurück in die Aufstellung, 7 Ankünfte
Durchgang 1 SPIDER: 2 Bisse, 0 danach zurück in die Aufstellung, 8 Ankünfte
Durchgang 2 SPIDER: 1 Bisse, 0 danach zurück in die Aufstellung, 13 Ankünfte
Durchgang 1 SCOUT: 0 Bisse, 0 danach zurück in die Aufstellung, 2 Ankünfte
Durchgang 2 SCOUT: 0 Bisse, 0 danach zurück in die Aufstellung, 1 Ankünfte
FEHLER 1072 nicht zurückgedreht: RATS wolf1 (giant_rat) angekommen Bild 1594 (53.1 s), bis Bild 2188 (Weg): 564 Bilder gemessen, Rumpf höchstens 92° neben hero (Bild 1979)
Durchgang 1 RATS: 10 Bisse, 1 danach zurück in die Aufstellung, 22 Ankünfte
Durchgang 2 RATS: 4 Bisse, 0 danach zurück in die Aufstellung, 7 Ankünfte
Durchgang 1 BATS: 15 Bisse, 4 danach zurück in die Aufstellung, 0 Ankünfte
Durchgang 2 BATS: 15 Bisse, 3 danach zurück in die Aufstellung, 0 Ankünfte
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 158 (5.3 s), bis Bild 882 (Weg): 694 Bilder gemessen, Rumpf höchstens 58° neben hero (Bild 188)
Durchgang 1 GRIMM: 5 Bisse, 1 danach zurück in die Aufstellung, 15 Ankünfte
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 2634 (87.8 s), bis Bild 2700 (Ende): 37 Bilder gemessen, Rumpf höchstens 51° neben hero (Bild 2664)
Durchgang 2 GRIMM: 6 Bisse, 0 danach zurück in die Aufstellung, 14 Ankünfte
Durchgang 1 GOBLINS: 0 Bisse, 0 danach zurück in die Aufstellung, 7 Ankünfte
Durchgang 2 GOBLINS: 0 Bisse, 0 danach zurück in die Aufstellung, 9 Ankünfte
Durchgang 1 SCOUTS: 0 Bisse, 0 danach zurück in die Aufstellung, 0 Ankünfte
Durchgang 2 SCOUTS: 0 Bisse, 0 danach zurück in die Aufstellung, 0 Ankünfte
Durchgang 1 SHAMANS: 0 Bisse, 0 danach zurück in die Aufstellung, 17 Ankünfte
Durchgang 2 SHAMANS: 0 Bisse, 0 danach zurück in die Aufstellung, 6 Ankünfte
Durchgang 1 KOBOLDS: 0 Bisse, 0 danach zurück in die Aufstellung, 36 Ankünfte
Durchgang 2 KOBOLDS: 0 Bisse, 0 danach zurück in die Aufstellung, 13 Ankünfte
Durchgang 1 BOARS: 0 Bisse, 0 danach zurück in die Aufstellung, 2 Ankünfte
Durchgang 2 BOARS: 0 Bisse, 0 danach zurück in die Aufstellung, 1 Ankünfte
Durchgang 1 CENTIPEDES: 0 Bisse, 0 danach zurück in die Aufstellung, 4 Ankünfte
Durchgang 2 CENTIPEDES: 0 Bisse, 0 danach zurück in die Aufstellung, 2 Ankünfte
Durchgang 1 KROGG: 0 Bisse, 0 danach zurück in die Aufstellung, 4 Ankünfte
##[error]918 rot (test) tests/dreh_1072.gd
FEHLER 1072 nicht zurückgedreht: WOLVES wolf1 (wolf) angekommen Bild 1041 (34.7 s), bis Bild 1233 (Weg): 162 Bilder gemessen, Rumpf höchstens 49° neben hero (Bild 1071)
Durchgang 1 WOLVES: 9 Bisse, 1 danach zurück in die Aufstellung, 18 Ankünfte
Durchgang 2 WOLVES: 7 Bisse, 0 danach zurück in die Aufstellung, 14 Ankünfte
FEHLER 1072 nicht zurückgedreht: RUDEL cub1 (wolf) angekommen Bild 33 (1.1 s), bis Bild 1306 (aus dem Kampf): 1206 Bilder gemessen, Rumpf höchstens 47° neben hero (Bild 116), 37 Bilder bedroht
FEHLER 1072 nicht zurückgedreht: RUDEL cub2 (wolf) angekommen Bild 811 (27.0 s), bis Bild 1575 (aus dem Kampf): 697 Bilder gemessen, Rumpf höchstens 52° neben hero (Bild 1275), 37 Bilder bedroht
Durchgang 1 RUDEL: 2 Bisse, 0 danach zurück in die Aufstellung, 8 Ankünfte
Durchgang 2 RUDEL: 2 Bisse, 0 danach zurück in die Aufstellung, 10 Ankünfte
Durchgang 1 GRAK: 0 Bisse, 0 danach zurück in die Aufstellung, 7 Ankünfte
Durchgang 2 GRAK: 0 Bisse, 0 danach zurück in die Aufstellung, 6 Ankünfte
Durchgang 1 SPIDER: 2 Bisse, 0 danach zurück in die Aufstellung, 10 Ankünfte
Durchgang 2 SPIDER: 1 Bisse, 0 danach zurück in die Aufstellung, 10 Ankünfte
Durchgang 1 SCOUT: 0 Bisse, 0 danach zurück in die Aufstellung, 1 Ankünfte
Durchgang 2 SCOUT: 0 Bisse, 0 danach zurück in die Aufstellung, 1 Ankünfte
FEHLER 1072 nicht zurückgedreht: RATS wolf2 (giant_rat) angekommen Bild 2411 (80.4 s), bis Bild 2700 (Ende): 88 Bilder gemessen, Rumpf höchstens 34° neben hero (Bild 2696), 172 Bilder bedroht
FEHLER 1072 nicht zurückgedreht: RATS wolf3 (giant_rat) angekommen Bild 2525 (84.2 s), bis Bild 2700 (Ende): 146 Bilder gemessen, Rumpf höchstens 121° neben hero (Bild 2634)
Durchgang 1 RATS: 10 Bisse, 2 danach zurück in die Aufstellung, 20 Ankünfte
Durchgang 2 RATS: 10 Bisse, 0 danach zurück in die Aufstellung, 19 Ankünfte
Durchgang 1 BATS: 15 Bisse, 5 danach zurück in die Aufstellung, 0 Ankünfte
Durchgang 2 BATS: 16 Bisse, 4 danach zurück in die Aufstellung, 0 Ankünfte
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 174 (5.8 s), bis Bild 998 (Weg): 794 Bilder gemessen, Rumpf höchstens 58° neben hero (Bild 204)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf2 (wolf) angekommen Bild 2407 (80.2 s), bis Bild 2700 (Ende): 264 Bilder gemessen, Rumpf höchstens 74° neben hero (Bild 2700)
Durchgang 1 GRIMM: 4 Bisse, 2 danach zurück in die Aufstellung, 13 Ankünfte
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 465 (15.5 s), bis Bild 1777 (Weg): 1282 Bilder gemessen, Rumpf höchstens 121° neben hero (Bild 670)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 1919 (64.0 s), bis Bild 2700 (Ende): 752 Bilder gemessen, Rumpf höchstens 119° neben hero (Bild 2121)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf2 (wolf) angekommen Bild 1661 (55.4 s), bis Bild 2700 (Ende): 950 Bilder gemessen, Rumpf höchstens 100° neben hero (Bild 2110)
Durchgang 2 GRIMM: 4 Bisse, 0 danach zurück in die Aufstellung, 13 Ankünfte
Durchgang 1 GOBLINS: 0 Bisse, 0 danach zurück in die Aufstellung, 10 Ankünfte
Durchgang 2 GOBLINS: 0 Bisse, 0 danach zurück in die Aufstellung, 6 Ankünfte
Durchgang 1 SCOUTS: 0 Bisse, 0 danach zurück in die Aufstellung, 0 Ankünfte
Durchgang 2 SCOUTS: 0 Bisse, 0 danach zurück in die Aufstellung, 0 Ankünfte
FEHLER 1072 nicht zurückgedreht: SHAMANS gob3 (goblin_shaman) angekommen Bild 2543 (84.8 s), bis Bild 2700 (Ende): 108 Bilder gemessen, Rumpf höchstens 36° neben merc (Bild 2585), 3 Bilder bedroht
Durchgang 1 SHAMANS: 0 Bisse, 0 danach zurück in die Aufstellung, 14 Ankünfte
Durchgang 2 SHAMANS: 0 Bisse, 0 danach zurück in die Aufstellung, 10 Ankünfte
Durchgang 1 KOBOLDS: 0 Bisse, 0 danach zurück in die Aufstellung, 19 Ankünfte
Durchgang 2 KOBOLDS: 0 Bisse, 0 danach zurück in die Aufstellung, 12 Ankünfte
FEHLER 1072 nicht zurückgedreht: BOARS boar (boar) angekommen Bild 190 (6.3 s), bis Bild 511 (Weg): 208 Bilder gemessen, Rumpf höchstens 31° neben hero (Bild 423), 83 Bilder bedroht
Durchgang 1 BOARS: 0 Bisse, 0 danach zurück in die Aufstellung, 3 Ankünfte
Durchgang 2 BOARS: 0 Bisse, 0 danach zurück in die Aufstellung, 3 Ankünfte
Durchgang 1 CENTIPEDES: 0 Bisse, 0 danach zurück in die Aufstellung, 1 Ankünfte
Durchgang 2 CENTIPEDES: 0 Bisse, 0 danach zurück in die Aufstellung, 4 Ankünfte
Durchgang 1 KROGG: 0 Bisse, 0 danach zurück in die Aufstellung, 5 Ankünfte
Durchgang 2 KROGG: 0 Bisse, 0 danach zurück in die Aufstellung, 9 Ankünfte
Durchgang 1 LEECHES: 0 Bisse, 0 danach zurück in die Aufstellung, 1 Ankünfte
Durchgang 2 LEECHES: 0 Bisse, 0 danach zurück in die Aufstellung, 2 Ankünfte
Durchgang 1 SLUGS: 0 Bisse, 0 danach zurück in die Aufstellung, 5 Ankünfte
FEHLER 1072 nicht zurückgedreht: SLUGS slug (ochre_jelly) angekommen Bild 687 (22.9 s), bis Bild 1291 (Weg): 516 Bilder gemessen, Rumpf höchstens 81° neben hero (Bild 950), 58 Bilder bedroht
Durchgang 2 SLUGS: 0 Bisse, 0 danach zurück in die Aufstellung, 7 Ankünfte
Durchgang 1 RATTE: 0 Bisse, 0 danach zurück in die Aufstellung, 1 Ankünfte
Durchgang 2 RATTE: 0 Bisse, 0 danach zurück in die Aufstellung, 4 Ankünfte
Durchgang 1 FLEDERMAUS: 0 Bisse, 0 danach zurück in die Aufstellung, 0 Ankünfte
Durchgang 2 FLEDERMAUS: 0 Bisse, 0 danach zurück in die Aufstellung, 0 Ankünfte
Durchgang 1 SPINNE: 0 Bisse, 0 danach zurück in die Aufstellung, 10 Ankünfte
Durchgang 2 SPINNE: 0 Bisse, 0 danach zurück in die Aufstellung, 4 Ankünfte
Durchgang 1 SKELETONS: 0 Bisse, 0 danach zurück in die Aufstellung, 13 Ankünfte
Durchgang 2 SKELETONS: 0 Bisse, 0 danach zurück in die Aufstellung, 11 Ankünfte
##[error]918 rot (test) tests/dreh_1072.gd
```
16 Fehler „nicht zurückgedreht“ (Seed 7, bis zum Abbruch: RATS giant_rat 92°, GRIMM wolf 58°/51°; Seed 9: WOLVES wolf1 49°, RUDEL cub1 47°/cub2 52°, RATS 34°/121°, GRIMM wolf1 58°/121°/119°, wolf2 74°/100°, SHAMANS gob3 36°, BOARS 31°, SLUGS 81°); Fall des Chefs (wolf3 WOLVES) nicht dabei. Übrige Rote im Lauf (reihe_1305, dreh_2065, wolf_mess_438, biss_2071, wege_15894) nicht von 2046 geändert.

### Beleglauf 609 (46323126558) an 76a14b241c (Zweigspitze), bild=nein, mit Kaufmodellen, timeout 1100 s (Sokrates 30.11., 00:22): dreh_1072 vollständig, rot = Spielfehler

Laufzeit am Bauserver: Flanke bis 23:42:22, Seed 7 bis 23:57:48 (926 s von 1100), Seed 9 bis 00:09:00 (672 s). Alle 23 Probekämpfe je Seed fertig. Zeilen wörtlich (ohne Zeitstempel):
```
DREH1072 Flanke: 0 Fehler bei 8 Stellungen, 11 Ankünfte
FEHLER 1072 nicht zurückgedreht: RATS wolf1 (giant_rat) angekommen Bild 1594 (53.1 s), bis Bild 2188 (Weg): 564 Bilder gemessen, Rumpf höchstens 92° neben hero (Bild 1979)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 158 (5.3 s), bis Bild 882 (Weg): 694 Bilder gemessen, Rumpf höchstens 58° neben hero (Bild 188)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 2634 (87.8 s), bis Bild 2700 (Ende): 37 Bilder gemessen, Rumpf höchstens 51° neben hero (Bild 2664)
FEHLER 1072 nicht zurückgedreht: SLUGS slug (ochre_jelly) angekommen Bild 284 (9.5 s), bis Bild 750 (Weg): 370 Bilder gemessen, Rumpf höchstens 98° neben hero (Bild 557), 66 Bilder bedroht
FEHLER 1072 nicht zurückgedreht: SLUGS slug (ochre_jelly) angekommen Bild 807 (26.9 s), bis Bild 1364 (Weg): 527 Bilder gemessen, Rumpf höchstens 141° neben hero (Bild 1139)
DREH1072 Seed 7: 5 Fehler bei 357 Ankünften (16 Arten in 23 Probekämpfen); 382 Ansagen, 10 Bisse ohne Platz am Gegner (nur Auskunft)
FEHLER 1072 nicht zurückgedreht: WOLVES wolf1 (wolf) angekommen Bild 1041 (34.7 s), bis Bild 1233 (Weg): 162 Bilder gemessen, Rumpf höchstens 49° neben hero (Bild 1071)
FEHLER 1072 nicht zurückgedreht: RUDEL cub1 (wolf) angekommen Bild 33 (1.1 s), bis Bild 1306 (aus dem Kampf): 1206 Bilder gemessen, Rumpf höchstens 47° neben hero (Bild 116), 37 Bilder bedroht
FEHLER 1072 nicht zurückgedreht: RUDEL cub2 (wolf) angekommen Bild 811 (27.0 s), bis Bild 1575 (aus dem Kampf): 697 Bilder gemessen, Rumpf höchstens 52° neben hero (Bild 1275), 37 Bilder bedroht
FEHLER 1072 nicht zurückgedreht: RATS wolf2 (giant_rat) angekommen Bild 2411 (80.4 s), bis Bild 2700 (Ende): 88 Bilder gemessen, Rumpf höchstens 34° neben hero (Bild 2696), 172 Bilder bedroht
FEHLER 1072 nicht zurückgedreht: RATS wolf3 (giant_rat) angekommen Bild 2525 (84.2 s), bis Bild 2700 (Ende): 146 Bilder gemessen, Rumpf höchstens 121° neben hero (Bild 2634)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 174 (5.8 s), bis Bild 998 (Weg): 794 Bilder gemessen, Rumpf höchstens 58° neben hero (Bild 204)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf2 (wolf) angekommen Bild 2407 (80.2 s), bis Bild 2700 (Ende): 264 Bilder gemessen, Rumpf höchstens 74° neben hero (Bild 2700)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 465 (15.5 s), bis Bild 1777 (Weg): 1282 Bilder gemessen, Rumpf höchstens 121° neben hero (Bild 670)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf1 (wolf) angekommen Bild 1919 (64.0 s), bis Bild 2700 (Ende): 752 Bilder gemessen, Rumpf höchstens 119° neben hero (Bild 2121)
FEHLER 1072 nicht zurückgedreht: GRIMM wolf2 (wolf) angekommen Bild 1661 (55.4 s), bis Bild 2700 (Ende): 950 Bilder gemessen, Rumpf höchstens 100° neben hero (Bild 2110)
FEHLER 1072 nicht zurückgedreht: SHAMANS gob3 (goblin_shaman) angekommen Bild 2543 (84.8 s), bis Bild 2700 (Ende): 108 Bilder gemessen, Rumpf höchstens 36° neben merc (Bild 2585), 3 Bilder bedroht
FEHLER 1072 nicht zurückgedreht: BOARS boar (boar) angekommen Bild 190 (6.3 s), bis Bild 511 (Weg): 208 Bilder gemessen, Rumpf höchstens 31° neben hero (Bild 423), 83 Bilder bedroht
FEHLER 1072 nicht zurückgedreht: SLUGS slug (ochre_jelly) angekommen Bild 687 (22.9 s), bis Bild 1291 (Weg): 516 Bilder gemessen, Rumpf höchstens 81° neben hero (Bild 950), 58 Bilder bedroht
DREH1072 Seed 9: 13 Fehler bei 358 Ankünften (16 Arten in 23 Probekämpfen); 382 Ansagen, 14 Bisse ohne Platz am Gegner (nur Auskunft)
```
Seed 7: 5 Fehler bei 357 Ankünften, Seed 9: 13 bei 358, je 16 Arten. Rot geht als Prüftest an 2065 (Ratte, Grimmzahn mit Wölfen, Schnecke, Jungwölfe, Wolfsrudel wolf1 49°, Schamane, Keiler). Fall des Chefs (wolf3 WOLVES) nicht dabei: an der 2071-Spitze behoben. Übrige Rote (reihe_1305, biss_1284, dreh_2065, wolf_mess_438, biss_2071, wege_15894) nicht von 2046 geändert.
