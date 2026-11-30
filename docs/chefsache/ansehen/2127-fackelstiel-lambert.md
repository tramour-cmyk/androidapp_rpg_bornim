# 2127 · Fackelstiel in der Sonne zu dunkel: Holz wieder braun · Technik · 30.11., 16:46
Thea · 30.11., 16:46 · E Technik · Sokrates 16:15 (2127-Ü7): Behebung bauen, Bild alt gegen neu an den Chef

[Bild von 30.11., 16:45](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/30-1645-2127-Thea.webp) (eingetragen von meldung.sh, Thea)

Kurz: Der Holzstiel der Fackel (und der Ersatzpfeil im Kampf, nur ohne Kaufpfeil) bekam im Handy-Renderer am Rechner kein Sonnenlicht und war fast schwarz. Neu wird er wie alles andere beleuchtet. Haar, Kleidung, Leder und Weltflächen nutzen unseren Shader und sind nicht betroffen.

Geprüft an: Zweig claude/technik-2127-dunkel, Behebung 6b55fd1a21 (Stand im Bild 961ddfe510), Bild docs/chefsache/bilder/2127-lambert-alt-neu.webp; Test dunkel_2127 im Renderer mobile 84 Fälle: alt 7 Fehler, neu 2 (beide: Blau unter der warmen Fackel, natürlich)

**Ansehen:** Links alt (main), rechts neu, Renderer mobile, Zauberlehrling von hinten mit Fackel in der Mittagssonne. Gelb vergrößert: der Stiel ist rechts unten heller, das Holz braun statt fast schwarz. Blau: das Haar, in beiden gleich. Alles außer dem Stiel ist Punkt für Punkt gleich. Offen: ob dein A56 den Fehler zeigt; dort sähe neu gleich aus.

**Ja** (👍): Zweig darf nach main. **Nein** (👎): mit einem Wort warum.
