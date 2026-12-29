# Bestand (Inventur)

Vorgang 377.1, Stand 27.10., 14:36. Hier steht nur, was wir **besitzen**: gekauft oder heruntergeladen und abgelegt (privates Repo, Zweig) oder laut Prüfung heruntergeladen. Suchergebnisse und Kaufkandidaten stehen in `LISTE-QUELLEN.md`, nicht hier.

- **Vor jedem Eigenbau hier nachsehen** (Regel „Bestand zuerst“, `ROLLE-ENTWICKLUNG.md`, 377).
- Wer hochlädt oder herunterlädt, trägt im selben Schritt hier ein (Teil, Datei, Ort, Lizenz, Format).
- **Privat** = privates Repo `tramour-cmyk/bornim-kaufmodelle`, Version `stufe1`, Anhänge (Zugang `add_repo`, Abruf `gh api …/releases/assets/<id>` mit `Accept: application/octet-stream`; alles auf einmal: `tools/blender348/kauf_laden.sh` im Zweig `claude/tom-348-fundament`). Ins öffentliche Repo nur CC0 und Lizenzen, die die Weitergabe erlauben (etwa OFL, MIT); sonst nur privat (1727b).
- **itch** = frei bei quaternius.itch.io, nicht abgelegt; Abruf wie `tools/blender348/v3/cc0_laden.sh`.
- Mit Skelett nur glTF/GLB verwenden, nie FBX (Herstellerhinweis Quaternius, Maßfehler).

## Bewegungen

### Menschen: Quaternius Universal Animation Library (UAL1, Gerüst 65 Knochen wie unsere Leute)

| Fassung | Datei (Asset-Id) | Ort | Lizenz | Format |
|---|---|---|---|---|
| Pro, 120 Bewegungen | `Universal.Animation.Library.Pro.zip` (678371987) → `Unreal-Godot/UAL1.glb`, `UAL1_RM.glb` (mit Wurzelweg) | privat | CC0 (`License.txt`) | GLB, FBX (Unity) |
| Standard, 43 (Teilmenge von Pro) | `…Standard.zip` (678372635) → `UAL1_Standard.glb`; auch itch | privat, itch | CC0 | GLB, FBX |
| Source | `…Source.zip` (678371339): `UAL1.blend`, `UAL1(_RM).glb`, `root_motion_toggle.py` | privat | CC0 | .blend, GLB |

Namen aus `UAL1.glb` (Pro); `_Loop` weggelassen; **fett** = auch in Standard.

| Gruppe | Bewegungen |
|---|---|
| Stehen | **Idle**, **Idle_Talking**, **Idle_Torch**, Idle_LookAround, Idle_Tired, Idle_Paper/Rock/Scissors, Turn90_L/R, **A_TPose** |
| Sitzen, Hocken | **Sitting_Enter/Exit/Idle/Talking**, Sitting_Idle02/03, Sitting_Nodding; GroundSit_Enter/Idle/Exit; **Crouch_Idle**, **Crouch_Fwd**, Crouch_Enter/Exit, Crouch_Bwd(_L/_R), Crouch_Fwd_L/R, Crouch_Left/Right |
| Fortbewegung | **Walk**, **Walk_Formal**, **Jog_Fwd**, Jog_Fwd_L/R/LeanL/LeanR, Jog_Bwd(_L/_R), Jog_Left/Right; **Sprint**, Sprint_Enter/Exit; **Jump_Start/Loop/Land**, BackFlip, **Roll** (Salto); Crawl_Enter/Idle/Fwd/Bwd/Left/Right/Exit; Climb_Enter/Idle/Up/Down/Left/Right/Exit, ClimbLedge; **Swim_Idle**, **Swim_Fwd**; **Push**, Push_Enter/Exit |
| Kampf | **Sword_Idle**, **Sword_Attack**, Sword_Attack_Standing, Sword_Enter/Exit; **Punch_Jab**, **Punch_Cross**, Kick, PunchKick_Enter/Exit; Dodge_Left/Right; **Spell_Simple_Enter/Idle/Shoot/Exit**, Spell_Double_Enter/Idle/Shoot/Exit |
| Treffer, Tod | **Hit_Chest**, **Hit_Head**, Hit_Stomach, Hit_Shoulder_L/R; **Death01**, Death02 |
| Alltag, Gesten | **Interact**, **PickUp_Table**, PickUp_Kneeling, **Fixing_Kneeling**, Drink, Counter_Enter/Idle/Show/Give/Angry/Exit (Theke), Celebration, Crying, **Dance** |
| Unbrauchbar | **Pistol_Idle/Aim_Up/Neutral/Down/Shoot/Reload**, **Driving** |

**Fehlt** (Tom 27.10.): Stich, Schildabwehr, gehaltenes Ausholen; je Waffe nur ein Angriff.

**In Gebrauch** (4.3 Leute am Markt, Chef am Film abgenommen 07./08.12.; `UAL1.glb` Pro, CC0, `License.txt` geprüft 07.12.; Namen `held_klassen.py` BEWEGUNGEN, Tätigkeiten `karten.json` „taetigkeiten“): Counter_Show (Tresen_Zeigen: Bram am Stand), PickUp_Table (Tisch_Heben: Bram), PickUp_Kneeling (Aufheben: Pim hebt den Reifen auf); dazu die schon gebauten Idle_Talking (Gesten: Bram, Liska), Idle_LookAround (Stehen_2: Pim, Liska, Gwenna) und Jog_Fwd (Rennen: Pim mit dem Reifen). Reifen und Stock sind Eigenbau (`reifen.gd`).

**In Gebrauch** (W9 Garrick am Feuer, Ulrich 11.12.; Build 320.6 ✓ Chef 11.12., 18:51, Ja zu main 21:46; `UAL1.glb` Pro, CC0; Namen `held_klassen.py` BEWEGUNGEN, Folgen `daten/ruhe.json`): Crouch_Enter (Hocken_rein), Crouch_Exit (Hocken_raus); dazu die schon gebauten Crouch_Idle (Hocken), GroundSit (Bodensitz), Turn90_L/R (Drehen_L/R beim Spähen), Drink (Ruhe_Trinken), Interact (Ruhe_Greifen). Stock, Glut und Becher sind Eigenbau (`feuerhaende.gd`).

**In Gebrauch** (Trinken des Helden, Samuel 14./15.12.; Build 329.1 ✓ Chef 15.12., 11:16, auf `main` bis 4ff757f0; `UAL1.glb` Pro, CC0; Name `held_klassen.py` BEWEGUNGEN): Drink (Ruhe_Trinken) jetzt auch am Helden, in Welt (`held.gd` trinke) und Kampf (`figur.gd` trinke). Flasche und Korken sind Eigenbau (`feuerhaende.gd` _flasche, Zahlen `daten/trinken.json`).

**Essen des Helden** (Chef 28.12., 21:08: „Ja, Essbewegung bauen lassen und als Film zeigen“; Film noch nicht abgenommen): Eigenbau über Stehen und Hocken (`feuerhaende.gd` „essen“, `held.gd` iss, Zahlen `daten/ruhe.json` essen_*), Fleisch aus dem Braten. `Consume` (UAL2, CC0) am Bild verworfen: die leere linke Hand geht kurz vors Kinn, nur im Stehen.

**Fackelarm des Helden** (Bello 29.12., 11:15; noch nicht abgenommen): Eigenbau über Stehen, Gehen, Rennen und Trinken (`fackelarm.gd`, Zahlen `daten/fackelarm.json`), Faust aus `daten/faust_bogen.json`; Test `fackelarm`.

### Menschen: Quaternius Universal Animation Library 2 (UAL2, gekauft 16.11., 09:41; geprüft 1386, Spike 16.11.)

| Datei (Asset-Id) | Ort | Lizenz | Format |
|---|---|---|---|
| `Universal.Animation.Library.2.Source.zip` (754088289, 53 MB) → `Unreal-Godot/UAL2.glb`, `UAL2_RM.glb` (mit Wurzelweg), `Unity/UAL2(_RM).fbx`, `UAL2.blend`, `root_motion_toggle.py`, `Female Mannequin/…/Mannequin_F.glb` (Frauenkörper ohne Bewegungen) | privat | CC0 (`License.txt` im Paket, 16.11.) | GLB, .blend, FBX |

Gerüst: dieselben 65 Knochen wie UAL1, **Ruhelage gleich UAL1** (Drehung 0,0°, Längen gleich): geht überall, wo UAL1 geht, ohne neue Zuordnung. Probe auf Regular Mann und Frau (Grundkörper Volk Mensch) wie `HeldFigur.bewegungen`: Füße am Boden, Hände und Kopf ohne Verdrehung. Godot kürzt beim Import `_Loop` weg. 134 Bewegungen (Namen aus `UAL2_RM.glb`, `_Loop` weggelassen):

| Gruppe | Bewegungen |
|---|---|
| Stehen | Idle_FoldArms (Arme verschränkt), Idle_Lantern (Laterne), Idle_No, Yes (Nicken), Idle_Rail/Idle_Rail_Call (an Geländer lehnen, rufen), Surprise, Idle_TalkingPhone (unbrauchbar), Turn180_L/R |
| Alltag | Fish_Cast, Fish_Cast_Idle, Fish_OH_Idle, Fish_Reel, Fish_Reel_Failed (Angeln); Farm_Harvest, Farm_PlantSeed, Farm_ScatteringSeeds, Farm_Watering, Farm_PickingTree; Chest_Open; Mining, TreeChopping; Walk_Carry (Tragen); Consume, Bandage; IdleToLay, LayToIdle (Hinlegen, Aufstehen) |
| Gehen | Walk_Fwd/Bwd/L/R und schräg (8 Richtungen) |
| Schwert | Sword_Light_A–D, Sword_Regular_A–C, Sword_Heavy_A–D (je mit _Rec), Sword_Light/Regular/Heavy_Combo, Sword_Block, Sword_Dash, Sword_UpperCut, Sword_GroundPound, Sword_Aerial_A/B/Combo/Idle |
| Schild | Idle_Shield, Idle_Shield_Break, Shield_Dash, Shield_OneShot, Sprint_Shield |
| Faust, Wurf, Bogen | Melee_Combo, Melee_Hook, Melee_Knee, Melee_Uppercut (je _Rec); OverhandThrow; Bow_Notch, Bow_Aim_Up/Neutral/Down, Bow_Shoot, Bow_RapidShoot |
| Treffer, Fallen | Hit_Knockback (Zurückstoßen bis zum Boden), KipUp (Aufspringen), LiftAir, LiftAir_Idle, LiftAir_Hit_L/R, LiftAir_Fall, LiftAir_Fall_Air, LiftAir_Fall_Impact (hochgeschleudert, Aufprall) |
| Untote | Zombie_Idle, Zombie_Walk und Zombie_Run je 8 Richtungen, Zombie_Bite, Zombie_Scratch, Zombie_Spawn (aus dem Boden), MonsterTransformation |
| Klettern, Springen | ClimbUp_1m/2m, StepUp, SafetyVault, GetOffWall_2m, DoubleJump, JogToFlip, NinjaJump_*, Slide_*, WallRun_* |

**Vom Chef vorgemerkt** (16.11., zu 1416: „die wir sicherlich grundsätzlich für was auch immer gut brauchen können“): OverhandThrow (Werfen), Chest_Open (Truhe öffnen), Farm_Harvest und Farm_PlantSeed (Pflücken), Surprise, Yes (Daumen hoch), Idle_No, Idle_FoldArms, LayToIdle (Aufstehen), IdleToLay (Hinlegen), Turn180_L/R aus `UAL2_RM.glb` mit Wurzelweg (Drehen auf der Stelle, 1406). Vor jeder neuen Geste oder Handlung hier zuerst.

**Fehlt:** Winken im Stehen (1416: alle 134 Bewegungen als Blätter durchgesehen und Handhöhe gemessen, UAL1 ebenso ohne); nächstes: Idle_Rail_Call, am Geländer, Hand neben dem Kopf, kleines Winken oder Rufen; schmaler ruhiger Stand: die Stehhaltungen stehen so breit wie UAL1 Idle (Fußabstand 3,0 × Abstand der Hüftgelenke, gemessen), lösen 1044 allein nicht.

**In Gebrauch** (4.3 Leute am Markt, Chef am Film abgenommen 08.12.; `UAL2.glb`, CC0, `License.txt` geprüft 07.12.; Namen `held_klassen.py` UAL2_ALLTAG, Tätigkeiten `karten.json` „taetigkeiten“): Idle_FoldArms (Arme_Verschraenkt: Bram neben dem Stand, Gwenna am Brunnen), Yes (Ja_Nicken: Liska), Idle_No (Kopf_Nein: Gwenna).

**In Gebrauch** ((9) 170 Dolch von oben, Oldenburg 16.12.; Chef 16.12., 19:33 👍 zum Film, auf `main`; `UAL2.glb`, CC0; gebaut von `tools/blender348/v3/dolch_kampf.py` zu `daten/dolch-bewegungen.bin`): Sword_Heavy_D als „Dolch_oben“, Stich des Dolchs gegen flache Ziele (`werte.json` arena.vorstoss.hieb.nur_niedrig). Seit 196 (Neuss, Chef 17.12., 22:07 👍, `main` `e4e336e4`) auch Hieb des Langschwerts gegen flache Ziele (`werte.json` arena.vorstoss.hieb.nur_niedrig_waffen).

### Menschen: Protofactor Animset Wizard (385, gekauft 27.10., 21:10)

| Datei (Asset-Id) | Ort | Lizenz | Format |
|---|---|---|---|
| `ANIMSET.WIZARD.unitypackage` (682733782, 170 MB) | privat | Unity Asset Store EULA | Unity-Paket (tar.gz, ohne Unity entpackbar); 105 FBX: `Humanoid@<Bewegung>Wizard.fbx`, dazu `SK_Protof-Actor.fbx` (Körper), `Protof-Actor@WizardAnimset.fbx` (alle in einer Datei), `SM_WizardStaffProp.fbx` (Zauberstab) |

Bewegungserfassung (Motion Capture), Unity „Mecanim Humanoid“. Gerüst `SK_Protof-Actor` nach 3ds-Max-Biped-Art (Pelvis, Spine/Spine1/Spine2, Neck, Head, Clavicle, UpperArm, Forearm, Hand, Finger0–42, Thigh, Calf, Foot, Toe0; aus den Knochennamen gelesen 27.10.): auf unsere Körper (UAL-Gerüst, 65 Knochen) über Zuordnung je Knochen in Godot übertragbar, **geprüft: geht** (385, Chef 28.10., 11:09). Ausgelesen aus den Dateinamen 27.10., 21:1x; „(+RM)“ = zusätzlich mit Wurzelweg.

| Gruppe | Bewegungen |
|---|---|
| Stehen | Idle, IdleLookAround |
| Zaubern | CastSpell1 bis CastSpell14 (14 verschiedene) |
| Fortbewegung | Walk Forward/Backwards/Left/Right und schräg (8 Richtungen), Run ebenso, RunFast, Sprint (alle +RM) |
| Hocken | CrouchIdle, CrouchIdleLookAround, Crouch in 8 Richtungen (+RM) |
| Ausweichen | DodgeLeft, DodgeRight (+RM) |
| Treffer | GetHit Front/Back/Left/Right je Light und Heavy, dazu FrontLight2, BackLight2 (Heavy +RM) |
| Tod, Liegen, Aufstehen | Death Front/Back/Left/Right; Dead Front/Back/Left/Right (liegend); GetBackUp Front/Back/Left/Right |

### Menschen: fünf weitere Protofactor-Animsets (348.12c, gekauft 01.11., 12:1x)

Release `stufe1` im Kaufrepo: `ANIMSET.SWORD.SHIELD.unitypackage` (698119529), `ANIMSET.1.HANDED.MELEE.WEAPON.unitypackage` (698112571), `ANIMSET.2.HANDED.MELEE.WEAPON.unitypackage` (698114703), `ANIMSET.BOW.ARROW.unitypackage` (698122458), `ANIMSET.INJURED.unitypackage` (698117572); privat; Unity Asset Store EULA wie Wizard. Gleiches Gerüst `SK_Protof-Actor` wie Wizard, Übertragung also wie 385. Je Paket eine Waffe als Form (`SM_…Prop`). Ausgelesen aus den Dateinamen 01.11. (Sokrates); „_RM“-Fassungen mit Wurzelweg nicht mitgezählt.

| Paket | Bewegungen (ohne _RM) |
|---|---|
| Sword & Shield | Stehen (Atmen, Umsehen, Kampfhaltung, Bereitmachen); **Gehen und Rennen mit Schwert und Schild** in 8 Richtungen, WalkNormal 1/2, RunNormal, RunFast; Hocken 8 Richtungen; Schwerthieb 1–3, Kombos 3/4 Schläge, Schild+Schwert-Kombos 1–3, **Schildstoß 1–3**, Tritt 1/2; **Abwehr leicht/mittel 1–2/schwer 1–2, Parade hoch 1–2/tief/links/rechts**; Treffer leicht/schwer je 4 Richtungen; Tod, Liegen, **Aufstehen** je 4 Richtungen; Waffen ziehen/wegstecken 1–2; Spott 1–3 |
| 1 Handed Melee | Stehen, Umsehen, Kampfhaltung, **Abwehr gehalten**, „abgewehrt“; **Gehen mit Waffe gehalten (Hold)**, Gehen in Kampfhaltung 8 Richtungen, **Rennen mit Waffe (Hold), Sprint (Hold)**, Rennen 8 Richtungen; Hocken 8 Richtungen; Angriff A–D (auch vorwärts), Kombos; Treffer leicht/schwer je 4; Tod, Liegen, Aufstehen je 4; Sprung, Fallen, Landen leicht/mittel/schwer; Waffe ziehen/wegstecken |
| 2 Handed Melee | Stehen (Atmen, Umsehen, Kampfhaltung A–C, Abwehr gehalten), Hocken mit Umsehen; **Gehen und Rennen normal mit großer Waffe**, Gehen/Rennen in Kampfhaltung 8 Richtungen, Sprint; Angriff A–G, Kombos 2/3, Sprungangriff; **Parade vorn/links/rechts**, Ausweichen vor/zurück; Treffer leicht/schwer je 4; Tod, Liegen, Aufstehen je 4; Sprung, Fallen, Landen; Waffe ziehen/wegstecken; Spott A/B |
| Bow & Arrow | Stehen mit Bogen, gespannt, ohne Bogen, Umsehen; **Gehen und Rennen mit Bogen** (WalkBow, RunBow, RunFastBow, SprintBow), Gehen/Rennen gespannt und zielend 8 Richtungen; Hocken mit Bogen; Pfeil ziehen, Bogen ziehen, **Schießen** (Anfang, Ende, ganz), auch hockend; Treffer leicht/schwer gespannt und zielend je 4; Tod, Liegen, Aufstehen je 4. **Beigepackt: ganzes Bazooka-Set** (171 Dateien, für uns unbrauchbar) |
| Injured | je 7 Arten (A–G): **in die Knie gehen**, verletzt knien, verletzt stehen, **verletzt gehen**, verletzt rennen, verletzt hinsetzen, verletzt sitzen, **vom Sitzen aufstehen** |

**In Gebrauch** (438a Hinfallen und Aufstehen, Theodor 11.12., `tools/blender348/v3/sturz_kampf.py`; Auftrag Chef 10.12., 22:18; auf Zweig `claude/project-thread-qed38c`, Abnahme offen): aus Sword & Shield DeathFront, DeathBack, DeathRight, DeathLeft und GetBackUpFront, GetBackUpBack, GetBackUpRight, GetBackUpLeft (im Kampf gespielt: Front, Back, Right), IdleCombat zum Angleichen.

**In Gebrauch** ((10) Parade ohne Schild, Konstantin 15.12.; Chef 15.12., 18:18 „Ja, zu 89 gerne mit kleinerem Blitz“, 19:46 „der Film passt“; auf `main` bace2dedb5; `tools/blender348/v3/held_kampf.py` Block PARADE): aus 1 Handed Melee IdleBlock (P1_IdleBlock; Blocked bricht beim Einlesen ab und wird übersprungen), aus 2 Handed Melee ParryFront, ParryLeft, ParryRight, Blocked, IdleBlock (P2_…), im Kampf `figur.gd` `parade_liste`/`pariert`.

**In Gebrauch** ((9) 175 C Stabschläge, Paderborn 17.12.; Chef 17.12., 08:15 „beides genau als Abwechslung“, Film 👍 08:57; `tools/blender348/v3/stab_kampf.py` zu `daten/stab-bewegungen.bin`, gekauft (kauf.txt)): aus 2 Handed Melee AttackAForward2HandMelee als „Stab_vor“ und JumpAttack2HandMelee als „Stab_sprung“, Griff `godot/regeln/stab.json`.

**In Gebrauch** ((10) 2b Gegner parieren, Ulm 17.12.; Chef 17.12., 13:04 „Gegnerparaden mit dem Schild und so. Passt. Deutlich besser als der erste Versuch.“; Zuordnung `godot/regeln/parade_gegner.json`, geladen in `figur.gd` `_paraden_laden`): dieselben P1_/P2_ (1/2 Handed Melee) und aus Sword & Shield BlockMedium1, BlockLight, BlockMedium2 (SS_…) jetzt auch an Goblin, Kobold, Grak, Krogg und Schamane (UAL-Gerüst, nur Drehungen ohne Wurzel und Becken); beim Skelett ShieldBlock aus dem Skeleton Knight (schon als „Abwehr“ gebaut).

**In Gebrauch** ((7) Teil B, Schuss für Held und Gefährten mit Bogen, Quintus 14.12., `tools/blender348/v3/schuss_kampf.py`, `godot/kampf/schuss_held.gd`, `godot/regeln/schuss_held.json`; auf `main` seit 15.12., Abnahme Chef 14.12., 22:16 „43, dass das mal eine schöne Animation passt.“): aus Bow & Arrow ShootArrowAllInOne (im Kampf gespielt als „Schuss_ganz“); mit übertragen, noch nicht gespielt: DrawArrow, DrawBow, ShootArrowStart, ShootArrowEnd. Schon vorher in Gebrauch aus Bow & Arrow: WalkBow, RunFastBow (`waffengang.py`).

**In Gebrauch** ((5a) Durchbruch, Befreien und Flucht, Ludwig 14.12.; abgenommen am Film, Chef 14.12., 17:08 und 17:09; `werte.json` arena.durchbruch ram_bewegung, `figur.gd` rammen, kann_rennen): aus Sword & Shield SS_ShieldAttack1 (Schildstoß als Ramme beim Durchbruch) und SS_RunForward (Held rennt bei Flucht und Befreien).

### Was wir mit Bewegungen abdecken (Stand 27.10., 21:1x; Nachtrag 01.11.: Schwert, Schildabwehr, Bogen, Gehen mit Waffe, Aufstehen jetzt aus den fünf Paketen oben)

| Bedarf | Quelle im Bestand | Lücke |
|---|---|---|
| Leute im Dorf: Stehen, Gehen, Reden, Sitzen, Theke, Trinken, Arbeiten | UAL | Gesten (Hüfte, Arme verschränkt), Frauen-Gang |
| Rast, Lagerfeuer | UAL (GroundSit) | Feuer anzünden, Schlafen |
| Held Schwert | UAL (ein Angriff) | Stich, Schildabwehr, gehaltenes Ausholen, mehrere Angriffe |
| Held Zauber (Magier, Kleriker), Goblin-Schamane | Wizard (14 Zauber; Übertragung auf den Kaufkörper geht seit 385, 28.10., `zauber385.py`), UAL (Spell_Simple, Spell_Double) | – |
| Bogen (Späher, Waldläufer) | – | ganz |
| Ausweichen, Treffer, Tod beim Menschen | Wizard (je Richtung), UAL (Hit, Death, Dodge) | – (Wizard ungeprüft) |
| Ratte | Protofactor Ratte (18) | – |
| Wolf, Wildschwein, Bär, Hirsch, Kaninchen u. a. | Janpec (je etwa 5–9) | Ausweichen, Treffer je Richtung |
| Hundertfüßer | MadeCG (6) | – |
| Goblins (Krieger, Späher, Schamane) | Kaufkörper (Quaternius) mit UAL Pro und UAL2, je Kit eigene Bewegungen (`goblin_gestalt.py` `ARTEN`) | Schuss des Spähers rechnet `schuss.gd` |
| Kobold | Kaufkörper (Quaternius) mit UAL Pro und UAL2, je Kit eigene Bewegungen (`kobold_gestalt.py` `KITS`) | Speerstoß beidhändig |

### Tiere und Monster (Bewegungen je Tier unten)

| Paket | Datei (Asset-Id) | Ort | Lizenz | Format |
|---|---|---|---|---|
| Protofactor Riesenratte | `GIANT.RAT.RAW.FILES.rar` (678372860), `GiantRat.4.14.rar` (678370352, Unreal), `GIANT_RAT_ASSET.rar` (678371040, enthält `GIANT_RAT_PACKAGE.unitypackage`) | privat | Protofactor EULA | FBX je Bewegung, Unreal, Unity; RAR (Entpacken: `unar`) |
| Janpec Animal Pack Deluxe | `Animal.pack.deluxe.unitypackage` (678515204, 324 MB) | privat | Unity Asset Store EULA | Unity-Paket (tar.gz, ohne Unity entpackbar, `kauf_laden.sh`); FBX: `Models/<Tier>_Rig.fbx`, je Bewegung `Animations/<Tier>_<Bew>.fbx` |
| MadeCG Hundertfüßer | `low.poly.animated.centipede.zip` (678369839) | privat | RenderHub Extended Use | innen je Zip: FBX, OBJ, .blend, Maya, 3ds Max, Unreal, Unity; je Bewegung eine Datei (`fbx/walk.FBX` …), Netz `skin` |
| Animated3D Leopard-Mischwesen (Leopard Hybrid A2, RenderHub) | `leopard.hybrid-a2.zip` (685443057, 768 MB) | privat | RenderHub Extended Use (Volltext geprüft 10.11.: kommerziell, Spiele, unbefristet, ohne Nennung, nicht weitergeben) | innen je Zip: `Blender.zip` (.blend 3.6), `FbxBlender`/`FbxUnity`/`FbxUE5` (ein FBX, alle Bewegungen), `FbxC4D`/`Fbx3DSmax`/`FbxMaya` (je Bewegung eine Datei), `Iclone8_CC4`; `Textures_A2.zip` (PNG 4096: diffuse, normal, height, ao, opacity); Film `Leopard_Hybrid_A12.mp4` |
| Protofactor Darkness Spider (Riesenspinne; 348.12c, Chef 03.11.) | `DARKNESS.SPIDER.RAW.FILES.rar` (705921551), `ARANEAE_TENEBRAE_ASSET.1.rar` (705921043, enthält `DARKNESS_SPIDER_PACKAGE.unitypackage`) | privat | Protofactor EULA | FBX je Bewegung, Texturen jpg (Albedo, AO, Gloss, Illum, Roughness, Spec, Metalness), DAE |
| Protofactor Skeleton Knight (Skelett) | `SKELETON.KNIGHT.RAW.FILES.rar` (705918842), `SKELETON_KNIGHT_ASSET.1.rar` (705919870, Unity) | privat | Protofactor EULA | FBX je Bewegung, Körper `SK_SkeletonKnight.FBX`, lose Knochen `SM_SkeletonBones.FBX`; Texturen je Teil: Einhandschwert, Zweihandschwert, Brustpanzer, Helm, Schild |
| Protofactor Barghest (Grabhund) | `BARGHEST.RAW.FILES.1.rar` (705910673), `BARGHEST_ASSET.rar` (705912873, Unity) | privat | Protofactor EULA | FBX je Bewegung; Netze einzeln `BARGHEST_BODY`, `_MANE`, `_TAIL` und `_AllMeshes`; Texturen jpg, Haar tga mit Transparenz |
| Protofactor Giant Slug (Säureschnecke) | `GIANT.SLUG.RAW.FILES.1.rar` (705921911), `GIANT_SLUG_ASSET.rar` (705909168, Unity) | privat | Protofactor EULA | FBX je Bewegung (Netz in `GiantSlug@AllAnimations.FBX`), Texturen `T_GiantSlug_*` jpg (mit Emissive) |
| wernerkurt Evil Undead (Wiedergänger; RenderHub) | `evil.undead.zip` (705936368, 264 MB) | privat | RenderHub Extended Use | innen je Zip: `Animations.zip` (FBX und Maya je Bewegung), `Base mesh.zip` (FBX, OBJ, Maya), `Textures.zip` (TGA 4096: Albedo, Normal, AO, Metallic, Roughness, drei Emissive), Unity, Unreal |
| Game Ready Studios Mobile Leeches Collection (Riesenegel; RenderHub) | `mobile.leeches.collection.zip` (705923279, 691 MB) | privat | RenderHub Extended Use | `MobileLeeches_FBX.zip`: vier Formen `SK_MobileLeech_01`–`04`, Bewegungen `Anims/` (auch `Anims/Unity/`), Texturen PNG (7 Häute: 01; 02–04 je Skin1, Skin2); Unreal 4.18, Unity |

## Figuren (Menschen, Kleidung)

Alles Quaternius, CC0 (`License_Source.txt`/`License_Standard.txt` geprüft), Gerüst 65 Knochen, ohne Bewegungen (UAL dazu). Source-Fassung enthält alles der Standard-Fassung.

| Teil | Datei (Asset-Id), Pfad im Zip | Ort | Format |
|---|---|---|---|
| Grundkörper Regular, Teen, Superhero je Male/Female; `_FullBody`, `_UpperBody`, `_OnlyHead` (Superhero ohne OnlyHead) | `Universal.Base.Characters.Source.zip` (681384045) → `Base Characters/Exports/Godot - UE/` | privat | glTF; .blend je Körper |
| Haare: Balding, Beard, Bob, Buns, Buzzed(Female), Dreads, Long, LongDreads, Mohawk, Moustache, MuttonChops, Ponytail(_2), SimpleParted, SlickBack; Augenbrauen Regular, Female, Thick, Teen; je auch `_Teen` | dasselbe Zip → `Hairstyles/Rigged to Head Bone/glTF (Godot -Unreal)/Male|Female/` (auch `Origin at 0`) | privat | glTF; .blend |
| Standardfassung (nur Superhero-Körper, 6 Haare) | `Universal.Base.Characters.Standard.zip` (681382172) | privat, itch | glTF, FBX |
| Ganze Trachten: Knight, Knight_Cloth, Noble, Peasant, Ranger, Wizard je Male/Female; `All_Male`, `All_Female` | `Modular.Character.Outfits.-.Fantasy.Source.zip` (681373666) → `Exports/glTF (Godot-Unreal)/Outfits/` | privat | glTF; `All_Male/Female.blend` |
| Einzelteile je Tracht: Arms, Body, Legs, Feet; Knight: Body_Armor/Cloth, Head_Armet, Head_Horns, Pauldron(s)_Round/Spike, Scarf; Noble: Head_Crown, Gorget, Pauldron(_Lion); Ranger: Head_Hood, Pauldron(s), Feet_Boots | dasselbe Zip → `…/Modular Parts/` | privat | glTF |
| Standardfassung (nur Peasant, Ranger) | `Modular.Character.Outfits.-.Fantasy.Standard.zip` (681370524) | privat, itch | glTF, FBX |

**In Gebrauch** (Kleider des Helden aus dem Kaufpaket, Aachen 15.12.; Chef 15.12., 17:16 „86 und 87 ja“, Namen 19:53/19:56/19:58 (92, 94), Bild 👍 21:15 auf Telegram; Wams mit Löwenschulter gestrichen, Chef 21:46 „95 ja“; `held_klassen.py` SCHRANK_TEILE, Farbfassungen `schrank_farben.json`, Katalog `tools/gegenstaende/gegenstaende.json`): Noble Body (Wams), Noble Arms (Stulpenärmel), Noble Legs und Feet (Reithose), Wizard Body (Magierjacke), Wizard Arms (Weite Ärmel), Wizard Legs und Feet (Gelehrtenhose; Pilgerhose mit `T_Wizard_2_BaseColor`); Farbfassungen `T_Peasant_2/3_BaseColor` (Schmiedehemd, Wanderhemd), `T_Ranger_2/3_BaseColor` (Kettenbeinlinge, Nietenleder) und die übrigen Fassungen 2/3 von Peasant, Ranger, Noble, Wizard im Kleiderschrank (Vielfalt je Gegenstand, nicht Seltenheit).

**In Gebrauch** (Kobold, Kaufmann 10.12., `kobold_gestalt.py`; Chef 10.12., 14:53 „Zu 1 ja“, Filme gebilligt 17:46 und 17:47): Tracht Male_Peasant (Arms, Body, Legs, Feet), Male_Ranger_Head_Hood (Kapuze, Kit kappe); Kopf und Hals aus Regular_Male_FullBody; Hair_Beard, Hair_Moustache, Hair_MuttonChops, Hair_Balding, Eyebrows_Thick; UAL Pro (`UAL1.glb`, Wurzelweg `UAL1_RM.glb`) Sword_Idle, Idle_Shield_Loop, Zombie_Idle_Loop, Walk_Loop, Walk_Formal_Loop, Crouch_Fwd_Loop, Jog_Fwd/Bwd/Right/Left_Loop, Sword_Attack, Sword_Attack_Standing, Sword_Block, Dodge_Right/Left, Hit_Chest, Hit_Stomach, Zombie_Scratch, Death01, Death02; UAL2 (`UAL2.glb`) Sword_Dash „Hieb“ der Speerträger, Sword_Regular_A, Sword_Light_B/C, Sword_UpperCut (Chef 10.12., 20:16: Hit_Knockback, Shield_OneShot, Hit_Head und Hit_Shoulder nicht; welche Bewegung aus welcher der beiden Bibliotheken kommt, steht je Kit in `KITS` `bew`; der Bau sucht beide ab)

**In Gebrauch** (Goblins, Otto 10.12., `goblin_gestalt.py`; Chef 10.12., 16:29 „1 ja“, Bilder und Filme gebilligt 19:26, 19:49, 20:09, 21:49): Trachtenteile aus `All_Male.gltf` (Ranger, Peasant, Knight, Wizard, Noble gemischt: Body, Arms, Legs, Feet, Kapuze, Hörnerhelm ohne Visier, Schulterstücke, Gürtel, Armschienen, Schal); Kopf und Hals aus Regular_Male_FullBody; Hair_Mohawk, Hair_Long, Hair_Ponytail_2; UAL Pro (`UAL1.glb`, Wurzelweg `UAL1_RM.glb`) und UAL2 (`UAL2.glb`): Sword_Idle, Idle_Loop, Idle_LookAround_Loop, Idle_Shield_Loop, Zombie_Idle_Loop, Spell_Simple_Idle_Loop, Walk_Loop, Walk_Formal_Loop, Crouch_Fwd_Loop, Zombie_Walk_Fwd_Loop, Jog_Fwd/Bwd/Left/Right_Loop, Sword_Attack, Sword_Attack_Standing, Sword_Regular_A/B/C, Sword_Light_B/C, Sword_UpperCut, Sword_Dash, Shield_Dash, Zombie_Scratch, Sword_Block, Dodge_Left/Right, Hit_Chest, Hit_Stomach, Death01, Death02, Bow_Notch, Bow_Aim, Bow_Shoot, Spell_* (welche Bewegung je Kit, steht in `ARTEN` `bew`; Chef 20:16: Hit_Knockback, Shield_OneShot, Hit_Head und Hit_Shoulder nicht). Stab des Schamanen: Schaft Avramania `mdvl_weapons_staff_01.glb` oder Omie `sm_staff_magic.obj` (mit `sm_staff_magic_Mat_StaffMagic_BaseColor.tga`), Schädel `Skull.gltf`, `Skull_Top.gltf` aus Fantasy Props MegaKit Source; alle CC0.

**In Gebrauch** (494 Krogg, Jerry 03.11., `krogg_gestalt.py`): Superhero_Male_FullBody (Körper, Hände, Gerüst; Kopf weg), Textur T_Superhero_Male_Dark; UAL Standard Idle_Loop „Stehen“, Sword_Idle (Waffenarm), Walk_Loop, Hit_Chest, Sword_Attack; UAL Pro Sword_Attack_Standing „Hieb“, Death02 „Tod“, Jog_Fwd/Bwd/Right/Left_Loop

**In Gebrauch** (348.12 Grak, Jerry 28.10., `grak_gestalt.py`, Abruf `cc0_laden.sh`): Superhero_Male_FullBody (nur Kopf, Hals, Brustansatz), Male_Ranger ohne Kapuze (Pauldron gespiegelt), Texturen T_Superhero_Male_Dark, T_Regular_Male_Dark_BaseColor, T_Ranger_BaseColor, T_Eye_Brown (umgefärbt); UAL Standard Idle_Loop „Stehen“, Walk_Loop „Gehen“, Hit_Chest „Treffer“; UAL Pro Death02 „Tod“, Jog_Fwd_Loop „Rennen“, Jog_Bwd_Loop „Zurück“, Jog_Right/Left_Loop „Ausweichen“ (9 Bilder), Weg am Boden aus `UAL1_RM.glb` (`UAL=`; 29.10.).

**In Gebrauch** (2.13 Relief im Figuren-Shader, Ludwig 10.12.; Chef 10.12., 21:21 „Ja zu main“; `godot/daten/relief.json`, `tools/godot/relief_bilder.py`): die Normalbilder (nur diese, auf 512 verkleinert, als Zusatz in `toon.gdshader`, kein Glanz) aus Quaternius Universal Base Characters (Regular und Superhero, Male und Female; Haar 1 und 2 aus „Normals Unity - Godot“), Quaternius Modular Character Outfits Fantasy (Peasant, Ranger, Knight, Noble), Janpec Animal Pack Deluxe (Wolf, Wildschwein), Protofactor Skeleton Knight (Körper, Helm, Schild, Einhandschwert), Darkness Spider, Barghest (Körper, Haar), Giant Rat, Giant Slug, wernerkurt Evil Undead, Mobile Leeches Collection (Leech 02 Skin2).

## Tiere und Monster

**Janpec Braunbär** (privat, siehe oben; im Einsatz 494 Krogg, `krogg_gestalt.py`: nur Kopf mit Ohren und Kiefer aus `Models/Bear_Rig.fbx`, Farbbild `Textures/brown_bear_col4_unity.tga`): Idle, Walk, Run, Attack, Eat, Die; Netz 2.361 Ecken, Kopf 1.259.

**Protofactor Riesenratte** (privat, siehe oben; im Einsatz Probe 348.12f, `kaufratte.py`): Idle, Walk, Run, Taunt, DodgeLeft/Right/Backwards, JumpBite, GetHitFront/Left/Right, Death; Walk, Run, Dodge*, JumpBite auch `_RM`; dazu `GIANT_RAT@AllAnimations.FBX`. Texturen Fell (tga, png).

**OGA „Vampire Bat (Animated)“** (frei, rubberduck, CC0 laut https://opengameart.org/content/vampire-bat-animated, geprüft 03.11.; Texturen CC0 von yughues; nicht im Repository, der Ablauf lädt `animated_vampire_bat.zip`, sha256 2670593426d1…a148; 510): `bat_v5.blend` (4004 Punkte), `bat_tex.jpg`, `bat_tex_n.jpg`, Frostvariante `frost_bat_tex.jpg`, Rohdaten `raw/`, HDRI. Bewegungen laut Auftrag Bat_Idle, Bat_Flying, Bat_Attack, Bat_Die (Liste im Log von `oga_fledermaus.py`, Zeilen AKTION).

**MadeCG Hundertfüßer** (privat): idle, walk, alert, attack, hit, die (6).

**Kauf 348.12c** (Chef 03.11., hochgeladen 15:32–15:40; Inventur Sokrates 15:4x aus den Dateinamen; Dreiecke laut Anbieter, am Modell messen; ohne `_RM` und `AllAnimations` gezählt; je Paket `Animation List.txt`):
- **Riesenspinne** (Darkness Spider, 6.200 Dreiecke): idleNormal, idleThreat, idleLookAroundNormal/Threat, crawlNormal, crawlThreat, Bite, Bite3HitCombo, crawlBiteThreat, jumpBiteNormal/Threat, throwSpiderWebNormal/Threat (Netzwurf), crawlThrowSpiderWebThreat, deathNormal, deathThreat (16). Treffer fehlt.
- **Skelett** (Skeleton Knight, 10.600 Dreiecke): je Einhand und Zweihand Idle, Walk, WalkCombat, Run, StrafeL/R, Attack1–3, 2hitCombo, 3hitCombo (alle auch „Forward“), GetHit, Death (je 17); dazu ComeOutOfTheGround (Einhand, Zweihand je A, B; Auftauchen aus dem Boden), IdleProtected, ShieldBlock (42). Schwert, Zweihänder, Brustpanzer, Helm, Schild als eigene Teile; `SM_SkeletonBones` (Knochenhaufen).
- **Grabhund** (Barghest, 19.200 Dreiecke): idleBreathe, idleLookAround, idleAggressive, walk, run, runBite, biteNormal/Aggressive, jumpBiteNormal/Aggressive, getHitNormal/Aggressive, deathNormal/Aggressive (14). Mähne und Schwanz eigene Netze (beim Ausdünnen einzeln).
- **Säureschnecke** (Giant Slug, 11.240 Dreiecke): IdleBreathe, IdleLookAround, CrawlForward, CrawlForwardTurnLeft/Right, Turn90Left/Right, SpittersAttack (Spucken), SpittersAttackForward, CrawlForwardTurnLeft/RightSpittersAttack, TongueAttackStraight, TongueAttackLeftRight, Turn90Left/RightTongueAttack, GetHitFront/Left/Right, Death (19).
- **Wiedergänger** (Evil Undead, 13.350 Dreiecke): idle1–5, walk1–5, walkback, run1–2, strafeleft/right, turn180, crawl (Kriechen), standup (Aufstehen), rage1–2 (Brüllen), attack1–6, gethit1–4, death1–4 (34).
- **Riesenegel** (Mobile Leeches, 800 Dreiecke laut Anbieter): vier Formen, sieben Häute; Idle_01–03, Move, AttackEat_01/02, Gethit, Gethit2, Death, Death2 (10).

**Animated3D Leopard-Mischwesen** (privat, Chef 28.10., 16:38; Idee Gegner ab Kapitel 2, `LISTE-IDEEN.md`): Atk1, Atk2, Idle1, Idle2, Jump, Run, Walk, Walkback (8, 60 fps, laut Herstellerblatt); Treffer und Tod fehlen. 22.848 Punkte, 20.820 Flächen (Regel höchstens 6000, ausdünnen).

**Janpec Animal Pack Deluxe** (privat, 25 Tierarten, 36 Fertigteile mit Farbvarianten; FBX, Namen aus Dateinamen):

| Tier | Bewegungen |
|---|---|
| Wolf | IdleA/B/C, Walk, Run, Attack, Eat, Howl, Die |
| Wildschwein (WildBoar) | Idle, Walk, Run, Attack, Eat, Die |
| Braunbär (Bear) | Idle, Walk, Run, Attack, Eat, Die |
| Rind (Cattle; Kuh, Stier) | Idle, Walk, Run, Attack, Eat, Die |
| Ziege (Goat) | Idle, Idle02, Walk, Run, Attack, Eat, Die |
| Steinbock (Ibex) | Idle, Walk, Run, Attack, Eat, Die |
| Hirsch (Deer; Hirsch, Hirschkuh) | Idle, Walk, Run, Eat, Die |
| Huhn (Chicken, 3 Farben) | Idle, Walk, Run, Eat, Die |
| Gans (swan_goose) | idle, walk, run, eat, die |
| Hausschwein (iron_age_pig, 2) | idle, walk, eat, die |
| Wildkaninchen (WildRabbit, 2) | Idle, Walk, Run, Eat, Die |
| Ratte (rat) | idle, walk, die (kein Angriff) |
| Frosch (common_frog, 3) | idle, walk, run, die |
| Feuersalamander | Idle, Walk, Run, Die |
| Viper | Idle, Glide, FastGlide, Hissing, Attack, Sleep, Die |
| Skorpion (2 Arten) | Idle, Walk, Run, Attack, Die |
| Krokodil | Idle, Walk, Run, Bite, Die |
| Krabbe | idle, walk, run, die |
| Schnecke | idle, walk, die |
| Schmetterling | fly_cycle |
| Hecht, Barsch, Lachs (2) | swim, fastswim |
| Weißer Hai | swim, fastswim, attack |
| Krake (2) | walk, run, die |

Fehlt im Paket: Hund, Katze, Pferd, Schaf, Vögel außer Huhn und Gans.

**In Gebrauch** (509 Teichleben im Flüsterwald, Ulrich 13.12.; Abnahme des Chefs offen; `tools/blender348/kauftier.py` TIER=frosch, im Spiel `godot/skripte/teichleben.gd`, `daten/dorftiere/kauf_frosch-<haut>.bin`): Frosch `Models/common_frog_rig_exp.FBX` mit den drei Häuten `common_frog_col_unity`, `common_frog_col_v2_unity`, `common_frog_col_v3_unity` (gruen, braun, dunkel; entsättigt, dunkler); Bewegungen idle „Stehen“, walk „Gehen“ (Schwimmen), run „Rennen“ (Sprung), die „Tod“ (gebaut, nicht genutzt). Atem am Skelett über die Knochen Bone005/Bone006/Bone007 (`godot/daten/atem_tiere.json`, Dietrich 14.12., main 06439ffa).

## Dinge, Möbel, Waffen

**RenderHub „Medieval Market Asset Pack“** (MagicCGIStudios), `medieval.market.asset.pack.zip` (681425039), privat, RenderHub Extended Use; nur `Medieval_Market_Asset_Pack.blend` (Blender 2.79, 233 MB, Texturen eingebettet), keine Einzeldateien. **In Gebrauch** (966, Abnahme des Chefs offen): ein Stück aus `Meat_Hanging_Frame_1` als Fleisch am Stock beim Braten, nur die Form ohne das Foto darauf (`tools/blender348/bratfleisch.py`, `daten/dinge/bratfleisch.bin`). Objektnamen aus der Datei:

| Gruppe | Objekte |
|---|---|
| Brunnen | Well |
| Marktstände | Canopy_Black/Blue/Red/Yellow_White (4) |
| Wagen | Hay_Cart_1/2, Hay_Wagon_1, Barrel_Wagon_1 |
| Fässer | Wooden_Barrel (8), Metal_Barrel (10), Barrel_Stand_1–4 |
| Kisten mit Ware | Box_Of_Apples/Carrots/Oranges/Potatoes/Tomatoes (10) |
| Körbe | Wicker_Basket_1–10, _Barley/_Grain/_Oats/_Pulse, Bread_Wicker_Basket (2) |
| Tische | Meieval_Table_1–4; Table_Of_Bottles/Bread/Cheese/DinnerWare/Meat |
| Gefäße | Clay_Pot_1–6, Large_Jug_Copper/Gold/Silver |
| Sonst | Meat_Hanging_Frame_1/2, Log_Pile_1/2, Straw_Bails (9) |

**Waffen und Schilde (348.12h, hochgeladen 29.10., 11:0x; Inventur Sokrates 11:09)**, alle privat in `bornim-kaufmodelle` (Version stufe1); Lizenzen auf den Seiten `LISTE-QUELLEN.md` „Ausrüstung genau“:

| Paket | Datei | Lizenz | Modelle | Dreiecke | Texturen | Godot |
|---|---|---|---|---|---|---|
| Omie „3D Medieval Weapon Pack“ (gekauft 1,99 $) | `Medieval.Weapon.Pack.Godot.zip` | CC0 (Seite) | 20 | 644–1.764, Mitte 1.321 | je 3 TGA 1024² (Farbe, Normal, ORM), Glanz aus Metallkanal, keine Emission | fertig (4.7, obj, tres) |
| dasselbe für Unity | `MedievalLowPolyPBR…unitypackage` | – | gleiche 20 (md5 gleich) | – | gleiche | nein, entbehrlich |
| Anker „Low Poly Medieval Weapons“ | `Low.Poly.Medieval.Weapons.zip` | CC0 (Seite) | 62 | 54–5.272, Mitte 393 | keine, nur Grundfarben | nein (FBX) |
| Avramania „Weapons & Shields“ frei | `Weapons_Shields_Free.zip` | CC0 (Datei) | 19 | 166–1.156, Mitte 544 | 1 Palette 256² | glb |
| PolyMech „Low Poly Shields“ | `Shields.zip` | CC0 (Seite) | 9 Schilde | 72–428 | 1 PNG 1024² (Lionheart), Pfad absolut | nein (FBX, blend) |

- **Omie:** Langschwert, Kurzschwert, Krummsäbel, Dolch; Handaxt, Streitaxt, große Axt; Speer, Hellebarde, Dreizack; Streitkolben, Kriegshammer, Kriegspicke, Flegel; Bogen, Armbrust; Zauberstab („Staff Magic“, ein Stück, ohne Kugel); Rund-, Kite-, Faustschild.
- **Anker:** 8 Schwerter (Claymore, Zweihänder, Falchion, Messer …), Dolch, 4 Äxte (mit Bardiche), 5 Stangenwaffen (Lanze, Wurfspeer …), 7 Schlagwaffen (Morgenstern-Keule, Zweihandhammer …), Lang- und Reiterbogen, Armbrust, Pfeil, Bolzen, Köcher; Zauberbuch offen und zu, Schriftrolle, 6 Tränke; Schilde A–F; Heugabel, Sense, Sichel, Besen, Laute, Krug; 9 Belagerungsgeräte (über 3.000 Dreiecke). Kein Stab.
- **In Gebrauch:** Anker `Maces/Spiked Mace.fbx` (265 Flächen, zwei Grundfarben) als Kroggs Morgenstern (494, `krogg_gestalt.py`, auf 0,92 m, Eisen mit Blutflecken); Omie `exported_meshes/Spear/sm_spear.obj` (824 Dreiecke, CC0, Textur `sm_spear_Mat_Spear_BaseColor.tga` gealtert/rostig) als Speer des Skeletts, Kit 3 (Paket B, `kaufskelett.py`, auf 1,75 m; ersetzt Anker `Spears/Spear.fbx`, Fallback bleibt).
- **Avramania:** Schwert, Kurzschwert, Holzschwert, Dolch, Messer, Handaxt, Speer, Streitkolben, Kurzbogen, Armbrust, Pfeil, Bolzen, Köcher, Stab; Rund-, Faust-, Übungsschild; Scheide, Waffenständer.
- **PolyMech:** Kite, vier runde (Holz, Metallrand, offen), Holz mit Metallrahmen, zwei lange (Eisen, Löwenherz), Löwenherz klein.
- **Überschneidung:** Dolch, Streitkolben, Bogen, Armbrust, Schwert, Handaxt, Speer, Rundschild in drei Paketen. Nur Omie: Dreizack, Kriegspicke, Krummsäbel; nur Anker: Bücher, Tränke, Belagerung, Werkzeug.

## Bauteile (Häuser, Natur, Dungeon)

Quaternius, itch, CC0 (`License_Standard.txt`), glTF/FBX/OBJ; laut 376 heruntergeladen und geprüft, nicht abgelegt. Teile aus der Dateiliste vom 27.10.

**Medieval Village MegaKit [Standard]** (Chef 12:42: nur Probehaus, Tom):

| Gruppe | Teile |
|---|---|
| Wände | Wall_Plaster_ und Wall_UnevenBrick_: Straight(_Base/_L/_R), Door_Flat/Round(/RoundInset), Window_Thin_Round, Window_Wide_Flat/Round; Wall_Plaster_WoodGrid (Fachwerk), Wall_Arch, Wall_BottomCover |
| Ecken | Corner_Exterior(Wide)_Brick/Wood, _TopDown/_TopOnly, Corner_Interior_Big/Small |
| Türen, Fenster | Door_1/2/4/8_Flat/Round, DoorFrame_Flat/Round_Brick/WoodDark; Window_Thin/Wide_Flat/Round, Window_Roof_Thin/Wide; WindowShutters_Thin/Wide_Flat/Round_Open/Closed |
| Böden | Floor_Brick/RedBrick/UnevenBrick/WoodDark/WoodLight, _Half, _OverhangCorner; HoleCover_* (5) |
| Dächer | Roof_RoundTiles_4x/6x/8x, Roof_RoundTile_2x(1_Long), Roof_Dormer_RoundTile, Roof_Tower_RoundTiles, Roof_Modular_RoundTiles, Roof_Wooden_2x/2x1_* (7), Roof_Front_Brick4/6/8(_Half_L/R), Roof_Log, Roof_Support, Roof_FrontSupports |
| Vorkragung | Overhang_Plaster_ und Overhang_UnevenBrick_: Corner(_Front), Long, Short, Side_Long/Short_L/R, Roof(Incline) |
| Treppen, Balkone | Stair_Interior_Rails/Simple/Solid/SolidExtended; Stairs_Exterior_* (13); Balcony_Cross/Simple_Corner/Straight |
| Kram | Prop_Chimney, Prop_Crate, Prop_Wagon, Prop_Vine (6), Prop_Brick (4), Prop_Support, Prop_WoodenFence_Single/Extension, Prop_MetalFence_Simple/Ornament, Prop_ExteriorBorder_Corner/Straight |

**Stylized Nature MegaKit [Standard]** (Chef: Felsen, Kiesel, Pilze, Farn ja; Bäume nein, für DeadTree 3 und 5 sowie Pine 5 überholt durch 831, siehe unten): Rock_Medium (3), Pebble_Round (5)/_Square (6), RockPath_Round/Square_Small/Thin/Wide; Mushroom_Common, Mushroom_Laetiporus; Fern, Clover (2), Plant (2), Plant_1_Big, Plant_7_Big, Bush_Common(_Flowers), Grass_Common/Wispy_Short/Tall, Flower_3/4_Single/Group, Petal (5); Bäume: CommonTree, DeadTree, Pine, TwistedTree je 5; nicht verwenden außer DeadTree 3 und 5 und Pine 5 (831; Laubbaum und Verdreht bleiben nein). Lizenzdatei oben im Paket. **In Gebrauch** (831, Chef 11.11., 16:19: „831 wie Sokrates“ und 12.11., 08:07: „831 passt“, `docs/VORGANGSARCHIV.md:1432`, `:1381`; Bau `tools/blender348/v3/dorf.py:1518` `KIT_BAUM`, Auswahl `:1600–1601`; nachgetragen 22.12. nach Fund Dresden): DeadTree_3, DeadTree_5 (abgestorben), Pine_5 (Kiefer) zwischen unseren Bäumen im Flüsterwald und Tiefen Flüsterwald. Für das Moor in Kapitel 2 vorgesehen: dieselben abgestorbenen Bäume (C8, Chef 22.12., 15:23). **In Gebrauch** (348.6, `dorf.py` `dinge_mehr`, Tom 28.10.): Rock_Medium 1–3, Mushroom_Common im Dorf; aus dem Dorfbausatz Prop_Crate neben den Fässern. **In Gebrauch** (4.3 Blutzahnhöhle, Chef abgenommen 08.12.; `tools/blender348/v3/hoehle.json`, Bau `hoehle.py`, im Spiel `cave.bin`): Pebble_Round_1–5, Pebble_Square_1–4 (Kiesel), Rock_Medium_1–3 (Fels in den Ecken).

**Fantasy Props MegaKit [Standard]** (Quaternius, itch `fantasy-props-megakit`, CC0, `License_Standard.txt` geprüft 28.10.; `cc0_laden.sh`, im Bau `godot.yml`), glTF mit vier Bildern (Trim Furniture, Metal, Cloth, Props, 2048 px): Anvil(_Log), Axe_Bronze, Bag, Banner_1/2(_Cloth), Barrel(_Apples, _Holder), Bed_Twin1/2, Bench, BookGroup_Medium/Small 1–3, BookStand, Book_5/7, Book_Simplified_Single, Book_Stack_1/2, Bookcase_2, Bottle_1, Bucket_Metal/Wooden_1, Cabinet, Cage_Small, CandleStick(_Stand, _Triple), Candle_1/2, Carrot, Cauldron, Chain_Coil, Chair_1, Chalice, Chandelier, Chest_Wood, Coin(_Pile, _Pile_2), Crate_Metal/Wooden, Dummy, FarmCrate_Apple/Carrot/Empty, Key_Gold/Metal, Lantern_Wall, Mug, Nightstand_Shelf, Peg_Rack, Pickaxe_Bronze, Pot_1(_Lid), Potion_1/2/4, Pouch_Large, Rope_1–3, Scroll_1/2, Shelf_Arch/Simple/Small_Bottles, Shield_Wooden, SmallBottle(s_1), Stall_Cart_Empty, Stall_Empty, Stool, Sword_Bronze, Table_Fork/Knife/Large/Plate/Spoon, Torch_Metal, Vase_2/4, Vase_Rubble_Medium, WeaponStand, Whetstone, Workbench(_Drawers). **In Gebrauch** (399.5, `raum.py`, Tom 28.10.): Einrichtung der vier Grundrisse; dazu aus dem Dorfbausatz die Wand-, Fenster- und Türteile innen wie außen. Shield_Wooden: Rundschild des Klerikers (406, `waffen.py`, Jerry 29.10.), eigene Bemalung.

**In Gebrauch** (4.3 Marktplatz, 07.12., Chef abgenommen mit Build 309; Fassung [Standard], CC0, `License_Standard.txt`; Aufbau `tools/blender348/v3/markt.json`, Bau `dorf.py` `markt_stand`, im Spiel `dorf.bin`, Dorf Kacheln 14–15/12 Obst, 20–21/12 Tuch, 12–13/16 Kräuter): Stall_Empty, Stall_Cart_Empty, Table_Large, FarmCrate_Apple, FarmCrate_Carrot, FarmCrate_Empty, Barrel_Apples, Crate_Wooden, Bag, Bucket_Wooden_1, Stool, Vase_4, Pot_1. Ware (Rüben, Lauch, Ballen, Knäuel, Kräuterbündel, Pilze) und Giebeldach des Tuchstands sind Eigenbau.

**Fantasy Props MegaKit [Source]** (gekauft 16.11., 09:41; geprüft 1395, Spike 16.11.): `Fantasy.Props.MegaKit.Source.zip` (754089066, 573 MB), privat, CC0 (`License_Source.txt` im Paket). Inhalt: 211 Teile je als `Exports/glTF/`, `Exports/glTF (Godot)/` (mit Kollision `-convcolonly`), FBX, OBJ; `Blends/FantasyProps_AllModels.blend`, `Chest_Wood.blend`, `Chest_Legendary.blend`; Bilder in `Blends/`, dazu **abgenutzte Fassungen** `T_Trim_Furniture/Metal/Props_Worn_*` und `T_Runes`, `T_Page_*`; `Engine Projects/Godot.zip` (Godot 4.3, Hersteller-Shader). **Mehr als die freie Fassung** (96 Teile, Namensvergleich mit der Liste oben), je Ort:
- Schmiede: Stall_Blacksmith, Sign_Blacksmith, Bellows, Hammer_Rack, Hammer_Small/Medium/Large (Bronze, Stahl), Workbench_Vice, Shelf_Sword, Sword_Steel, Axe_Steel, Axe_Double (Bronze, Stahl), Dagger (Bronze, Stahl), Shield_Metal, Sign_Armory(_2)
- Markt, Wirtshaus: Stall_Potions, Stall_Vegetables_Full, Sign_Food, Sign_Potions, Sign_Pub, FarmCrate_GreenApples/Leek/Oranges/Radish, Leek, Radish, Pan_1/2, Pot_2_Lid, Barrel_Dark, Wagon
- Häuser: Bed_Double(2), Bed_Bunk(2), Bed_Twin3, Dresser_1, Desk, Nightstand_Drawer, Rug_1, Rug_Round, Ladder, Bench_MetalSides, Chandelier_Large, BookGroup_Large_1–3, Book_Open, Page_Single, Page_Stack_Small/Large, Parchment, Shelf_Small, SmallBottles_2, Bucket_Wooden_2, Pouch_Small, Banner_Vertical_1/2, Banner_SmallTriangles (kurz, mittel, lang)
- Feld: Hoe, Shovel, Pickaxe_Steel (Bronze, Stahl)
- Höhle, Lager, Rast: Skull, Skull_Top, Cage_Large, Runes, Vase_Rubble_Small/Large, FirePit, CampfireTripod, Chest_Legendary
- Gold (darf glänzen): Chalice_Golden, Coin_Low
- Beschläge für Eigenbau (Truhen, Türen): Parts_Hinge (kurz, mittel, lang, Verbinder), Parts_Handle (sieben Formen), Parts_Corner_90, Parts_Chain_Straight

**In Gebrauch** (4.3 Blutzahnhöhle, Goblinlager, Chef abgenommen 08.12.; aus der [Source]-Fassung, Kaufrepo `stufe1`, im Bau über `kauf_laden.sh`; `tools/blender348/v3/hoehle.json`, Bau `hoehle.py`, im Spiel `cave.bin`): Barrel_Dark, Bag_2, Bucket_Wooden_2, Skull, Skull_Top, Vase_Rubble_Small; dazu Axe_Bronze, Chain_Coil, Pickaxe_Bronze, Rope_1 (auch in [Standard]).

**In Gebrauch** (4.3 Nachtstücke, Ulrich 09.12., abgenommen: Nachtnebel Chef 👍 10.12., 06:02; main Chef 10.12., 06:05 „1 ja“; auf main cb344353a7; [Source]-Fassung aus dem Kaufrepo `stufe1`; Aufbau `tools/blender348/v3/markt.json` „dreibein“, Bau `dorf.py` `lagerfeuer`, im Spiel `forest.bin`, `deep_forest.bin`): CampfireTripod (Dreibein mit Kessel an Garricks und Morwens Feuer, Holz und Eisen in unseren Stoffen).

Ebenfalls geprüft, **nicht verwenden** (Chef 27.10., 12:42 „nein“): 150 Lowpoly Nature Models; Lowpoly Modular Dungeon Pack (höchstens Fackel, Gitter, Truhe als Rohform nach dem Meilenstein).

Dungeon: kein fremder Bausatz im Bestand.

## Effekte

| Paket | Datei | Ort | Lizenz | Inhalt |
|---|---|---|---|---|
| Beams & Lasers VFX Free Sample v1.0 (reeboolabs, gratis; 415, geladen 02.11.) | `anhang/beams/Beams_Lasers_VFX_Godot_Free_Sample.zip` | privat | eigene (`LICENSE.txt`): im Spiel kommerziell, Dateien nie weitergeben; Maskottchen „Oho“ nie ins Spiel | Godot-Addon `reeboo_beams` (Knoten ReebooBeam3D/2D, 11 Shader): Blauer Laser, Feuerstrom, Blitzbogen, je 3D und 2D; im Bau nach `godot/addons/` (godot.yml) |
| REEBOO Stylized VFX Free Sample v1.5 (REEBOO Labs, gratis; 572, hochgeladen Chef 04.11., 20:26) | `REEBOO_Stylized_VFX_Free_Sample_v1.5.zip`, Asset 710646298 (55 KB) | privat (`stufe1`) | eigene (`addons/reeboo_vfx/LICENSE.txt`): unbefristet, kommerziell in eigenen Spielen, ändern erlaubt, im fertigen Spiel immer erlaubt, Nennung nicht Pflicht; Dateien nie weitergeben, auch nicht geändert; passt zu 348.12c | Addon `reeboo_vfx` (Knoten `VFXEffect`, Shader `vfx_slash`, `vfx_add`, `vfx_particle`), 3 Effekte: Hit Spark (Trefferfunken), Slash (Hiebbogen), Pickup Sparkle (Aufheben); Godot 4.4+, Demo auf 4.7; volles Paket 25 Effekte (u. a. Feuerball, Blitzschlag, Heilung, Stufenaufstieg, Schild, Giftwolke, Eisstoß, Lagerfeuer, Brennen, Teleport, Schattenstoß) `reebo0.itch.io/stylized-vfx-godot`, Pack 2 mit 61 Effekten 20 $ |
| Stylized Status Effects VFX Free Sample v1.0 (REEBOO Labs, gratis; 572, hochgeladen Chef 04.11., 20:26) | `Stylized_Status_Effects_VFX_Free_Sample_v1.0.zip`, Asset 710646328 (67 KB) | privat (`stufe1`) | eigene (`LICENSE.txt`), gleicher Wortlaut wie oben, gilt ausdrücklich auch für das Gratisstück | Addon `reeboo_vfx` (gleicher Kern `vfx_effect.gd`, eigene Shader `vfx_status_*`), 3 Effekte: armor_up (Rüstungsplatten kreisen, dauernd), poisoned (Giftblasen, Gas, Tropfen, dauernd), buff_gain (goldene Pfeile, Lichtsäule, einmalig); GPU-Partikel und Shader, Zeichen ohne Bilder; Forward+, Mobile, Compatibility; Glow empfohlen, nicht nötig; Größe für 1,8 m; volles Paket 23 Effekte 6,99 $ `reebo0.itch.io/status-effects-vfx-godot` |
| Neun Gratisproben REEBOO Labs (623, geladen Sokrates 07.11., 20:2x): Surface Shaders v1.0.1 (4 Shader), Weather FX v1.0 (6 Presets), Combat VFX Mega v1.0, Stylized Projectiles v1.0 (2 Elemente), Weapon Trails v1.0 (4 Presets), Water Kit (3 Presets), VFX Pack 3 v1.0 (4 Effekte), Character Shaders v1.0, Grass & Wind v1.0.1 | `anhang/reeboo/<seite>-free-sample.zip` (9 Dateien, zusammen 12,3 MB) | privat, Zweig `claude/brave-faraday-9mxupv` (ed7b0b7), `LIZENZ.md` dort | eigene je Paket (`LICENSE.txt` gelesen): weltweit, dauerhaft, kommerziell, ändern erlaubt, Nennung keine Pflicht, nicht weitergeben, Maskottchen nie | Matrix und Links `LISTE-QUELLEN.md` R1–R11; Zuordnung `LISTE-EFFEKTE.md` |
| **Gekauft 09.11. (623), sieben REEBOO-Pakete:** Combat VFX Mega v1.2.1, Stylized Projectiles v1.0, Status Effects VFX v1.0, Weather FX v1.0, Grass & Wind Kit v1.0.1, Water Shader Kit v1.0.1, Stylized Surface Shaders v1.0.2 | `Godot_Combat_VFX_Mega_Pack_v1.2.1.zip` (726432934), `Stylized_Projectiles_VFX_Godot_v1.0.zip` (726433080), `Stylized_Status_Effects_VFX_v1.0.zip` (726432897), `Godot_Weather_FX_v1.0.zip` (726433012), `Godot_Grass_Wind_Kit_v1.0.1.zip` (726432823), `Godot_Water_Shader_Kit_v1.0.1.zip` (726432657), `Godot_Stylized_Surface_Shaders_v1.0.2.zip` (726433021) | privat (`stufe1`), `LIZENZ.md` dort (960a560) | eigene je Paket (`LICENSE.txt` gelesen 09.11.): dauerhaft, kommerziell, im exportierten Spiel erlaubt, ändern erlaubt, Nennung keine Pflicht, Dateien nie weitergeben; Maskottchen „Oho“ (demo/oho, Combat Mega, Surface) nie ins Spiel; Hashfunktionen von David Hoskins (Grass, Water, Surface) unter MIT: Hinweis bei den Lizenzen im Spiel | Vollfassungen; Einbau 623.2 (Jerry), Zuordnung `LISTE-EFFEKTE.md`. **In Gebrauch** (4.3 Blutzahnhöhle, Chef 08.12.): Surface Shaders, Bilder `rock_rgba`, `rock_normal`, `noise_rgba` im Fels der Höhle (`toon.gdshader` FELS, `daten/hoehle_fels.json`). **In Gebrauch** (4.3 Nachtstücke, Ulrich 09.12., abgenommen: Nachtnebel Chef 👍 10.12., 06:02; main Chef 10.12., 06:05 „1 ja“; auf main cb344353a7): Weather FX `mist.gdshader` (über `KampfEffekte.nebel`, mit eigener Ortsmaske) als Nachtnebel in Flüsterwald und Tiefem Flüsterwald (`dorfeffekte.gd`, `daten/nachtstuecke.json`). **In Gebrauch** (W3/W4 Wetter und Spuren, Quelle 10./11.12.; Testbuild 318 Chef 11.12., 10:52: 318.1–318.7 ✓; main nach Vorab-Ja Chef 10.12., 22:16): Weather FX `rain.gdshader` (Regen), `ripples.gdshader` (Ringe auf Wasser), `layers_3d/splash.gd` (Spritzer), `layers_3d/lightning.gd` (Wetterleuchten, Fassung A), `bolt.gdshader` (Strahl, in Fassung A ohne Bild, bleibt für B/C), `layers_3d/wfx_field_3d.gd`; alles in `skripte/wetter.gd`, Zahlen `daten/wetter.json`, kopiert in `godot.yml` „Effekt-Pakete“ | **In Gebrauch** (Waffenspuren und Treffereffekte, Ignaz 15./16.12.; Vorauswahl Chef 15.12., 15:10 „zu allen 3 Ja … bis auf den Kreuzschnitt“, Goldspur und Stich Chef 16.12., 06:44 „ich folge deinem Rat“, 👍 Telegram 5814; Zweig `claude/project-thread-pjoas6`; Zahlen `tools/sim444/werte.json` „fx“, Code `kampf/treffer_fx.gd`): Combat Mega hit_parry_sparks, hit_armor_clang, hit_critical, hit_heavy_smash, hit_stab (Stich nur beim Hinterhalt), projectile_fireball, projectile_fire_bolt (Zauber Glutkugel, Funkenpfeil); Weapon Trails holy_edge als Goldspur (nur epische und göttliche Waffen). Paket Combat Mega wird jetzt immer in den Bau kopiert (`godot.yml`).
| **Gekauft 09.11., 21:05 (623), drei REEBOO-Pakete, hochgeladen Chef 21:07, Inventur Sokrates 21:08:** R3 Weapon & Motion Trails v1.0 (25 Spuren, eigener Knoten `Trail3D`/`Trail2D`, kein Plugin), R4 Stylized VFX Pack 3 v1.0 (24 Effekte, nicht in Pack 1/2), R7 Stylized VFX v2.0 = Pack 2 (61 Effekte, enthält Pack 1) | `Weapon_Motion_Trails_Godot_v1.0.zip` (728804359, 83 KB), `Stylized_VFX_Pack_3_Godot_v1.0.zip` (728804211, 136 KB), `REEBOO_Stylized_VFX_v2.0.zip` (728804275, 251 KB) | privat (`stufe1`) | eigene je Paket (`LICENSE.txt` gelesen 21:08), Wortlaut wie oben: dauerhaft, kommerziell, im exportierten Spiel erlaubt, ändern erlaubt, keine Nennungspflicht, Dateien nie weitergeben; kein „Oho“ in den drei Paketen | Godot 4.4+; R3, R4 alle drei Renderer, **R7 nur Forward+ und Mobile** (wir: Mobile; Ausweichen auf OpenGL bei Geräten ohne Vulkan ungeprüft); Android bei keinem getestet. Unbrauchbar (Science-Fiction, bunt): R3 bullet_tracer, anime_slash, rainbow_ribbon, skid_marks, speed_lines, rocket_smoke; R4 plasma_bolt, plasma_impact, emp_blast, black_hole, firework, confetti_burst; R7 laser_beam, bullet_impact, muzzle_flash, rocket_trail, coin_burst, checkpoint_beacon. Zuordnung `LISTE-EFFEKTE.md`. **In Gebrauch** (4.3 Blutzahnhöhle, Chef 08.12.): R7 campfire (nur Lage Embers, Funken) und dust_motes (nur Motes, Staub) am Feuer, ohne ihre Lichter (`hoehleneffekte.gd`, Zahlen `daten/hoehle_fels.json` „effekte“). **In Gebrauch** (4.3 Nachtstücke, Ulrich 09.12., abgenommen: Nachtnebel Chef 👍 10.12., 06:02; main Chef 10.12., 06:05 „1 ja“; auf main cb344353a7; `dorfeffekte.gd`, Zahlen `daten/nachtstuecke.json`): R7 campfire (nur Embers) an Garricks und Morwens Feuer; R4 spirit_wisps (ohne Light und Motes, kalt umgefärbt, drei Arten) als Irrlichter im Tiefen Flüsterwald. **In Gebrauch** (292.4 Hauptmenü am Lagerfeuer, Berta 10.12., Chef 👍 12:21, Nachricht 5523; auf main `c0a704f9`; `hauptmenue_feuer.gd`, Zahlen `daten/hauptmenue.json` „feuer“): R7 campfire (Lagen Flames, Glow, Embers; ohne Smoke und ohne sein Light) im Hauptmenü |

## Eigenbau im Zweig (nicht fremd)

`godot/tiere/ratte.glb`, `wildschwein.glb`, `wolf.glb` (in `claude/tom-348-fundament` und Folgezweigen; Jerry, eigenes Skelett): Ratte Stehen, Gehen, Hocke, Biss, Sprung, Lefzen, Drohen, Ausweichen, Treffer, Tod; Wildschwein Stehen, Gehen, Ansturm, Hauer, Scharren(R), Schnauben, Drohen, Hocke, Ausweichen, Treffer, Tod; Wolf Stehen, Gehen, Biss, Sprung, Heulen, Lefzen, Scharren(R), Hocke, Ausweichen, Treffer, Tod. Sonst liegt in keinem Zweig ein GLB, glTF, FBX oder .blend.

## Unklar, ob vorhanden

| Teil | Befund |
|---|---|
| Kenney Survival Kit | Dreiecke laut `LISTE-QUELLEN.md` „aus den OBJ gezählt“; nirgends abgelegt |
| RenderHub „Asset Pack Vol 10 – Modular Dungeon Interior“ (JuanChee, 7 $) | Chef „checken“, Votum offen; nicht im privaten Repo, Kauf nicht belegt |
