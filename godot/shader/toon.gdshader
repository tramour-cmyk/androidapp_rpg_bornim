// Drei Lichtstufen (hell, halb, Schatten = nur Umgebung); Farbe = gemalte Textur (tex.py) mal Toenung aus den Eckfarben.
shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float glow = 0.0;
uniform float fill = 0.0;          // Held: Mindesthelligkeit im Schatten
uniform float lampen_grenze = 0.0;   // Höhle als Karte (hoehlenlicht.gd figur_grenze): bremst helle Flächen unter einer Lampe, kleiner = dunkler, 0 = aus
uniform float sway = 0.0;          // Laub: im Wind wiegen
uniform float cut_on = 0.0;        // Durchsicht (DESIGN-STIL „Karte und Räume“, 353a): Laub vor dem Helden weich ausblenden
uniform vec3 cut_pos = vec3(0.0);  // Brust des Helden
// Cäsar 10.12. (Chef 10.12., 11:03: Knopf zum Sprechen da, Morwen nicht zu sehen): zweites Loch um die Person in Sprechweite
uniform float cut2_on = 0.0;
uniform vec3 cut_pos2 = vec3(0.0);
uniform float cut_weit = 1.0;      // 491 (353a, Tiefer Wald: Held halb unter Laub): Loch weiter und freier (Wald 1,3, Dorf 1)
uniform float cut_ab = 0.0;        // Rinde: erst ab dieser Hoehe (Stamm in der Krone), Laub: ganz
// 1720 (Chef 18.11., 23:14; 03.12., 06:13 „Lösung 3 m bleibt“): Bäume, die zwischen Kamera und Held den Boden um ihn verdecken, weichen
// als Ganzes, je Baum nach seinem Standort (UV2, dorf.py je_baum). Zahlen daten/vordergrund.json
uniform vec4 vorn = vec4(0.0);         // Umkreis (0 aus), Höhe von cut_pos über dem Boden, weicher Übergang, 1 = am Bildpunkt statt je Baum
uniform vec2 vorn_ab = vec2(0.0, 1.0); // der Stamm steht so weit vor dem Helden: ab hier weicht der Baum, ab hier ganz
uniform float vorn_krone = 1.0;        // Halbmesser einer Krone
const float BAUM_NULL = 500.0, BAUM_TEIL = 1000.0;   // wie dorf.py
uniform vec2 vorn_rausch = vec2(0.0, 1.0);   // Rand unregelmäßig: Stärke, Größe der Flecken
uniform sampler2D vorn_nebel : filter_linear, repeat_disable, hint_default_black;   // Nebelkarte (nebel.gd), nur gelesen
uniform vec4 vorn_nebel_m = vec4(0.0); // ihre Größe in Metern und Kacheln, 0 = ohne
varying flat float v_vorn;             // so weit weicht dieser Baum (0 bis 1)
uniform float weg = 0.0;           // Durchsicht als Ganzes (gebiet.gd, Gruppe: Haus, Stand, Laterne verdeckt den Helden): deckend aus, nur DURCH
uniform float durch_a = 0.5;       // dabei Deckkraft (alt WorldScreen: zusammen halb)
uniform vec3 glow_col : source_color = vec3(1.0, 0.72, 0.38);          // Glas: nachts leuchtend
uniform float kontur = 0.0;        // Busch: Tusche im Zeichner nach dem Licht, Schattenseite kraeftig, Lichtseite keine (Chef 25.10., 10:16)
uniform vec3 licht_dir = vec3(0.0, 1.0, 0.0);   // zur Sonne, Welt (Licht.richtung)
uniform vec3 ink : source_color = vec3(0.07, 0.05, 0.04);              // wie tusche.gdshader
// 348.6 Glanz (Helfer: Kettenhemd fern wie Filz, Helm wie Wollmuetze): nur am Helden (held.gd), Metall aus der Deckkraft der Eckfarben
// (rig.py: 1 matt, 0,5 Kette, 0 blankes Eisen); Glanzpunkt nach Licht und Blick, hart abgestuft wie die Lichtstufen
uniform float metall = 0.0;
uniform float glanz_eisen = 0.45;   // Helm (Helfer blind 3 von 3: 0,45 vor 0,9 Plastikfleck, vor 0,2 Muetze)
uniform float glanz_kette = 0.5;
uniform float kette_lampe = 1.0;   // 348.6 Kette nachts (held.gd): Metall unter Lampe und Fackel, Anteil Streulicht
uniform float kette_umgebung = 1.0;   // dazu Anteil der Umgebung an der Kette (nachts 0,7)
uniform float rueckseite = 0.0;    // 376.1 Halszacken (Helfer 22:3x: Innenseite des Kettenkragens): 1 Rueckseiten magenta (Messen), 2 Rueckseiten im Schatten ohne fill
// 2131 (Fund Karla 2121: Bram, grauer Saum der Hemd-Innenseite am Hals): Innenseiten der Kleidung (Rueckseiten) liegen im Schatten des
// eigenen Koerpers, von der Sonne abgewandt, und zeigten den Stoff grau; mit 1 Licht wie eine Flaeche zur Kamera, ohne Schatten (Stofffarbe,
// wie Epic TwoSidedSign: Rueckseite eigens faerben). heldfigur.gd baue setzt es an Held und Leuten
uniform float innen_hell = 0.0;
uniform float kette_aus = 0.0;     // nur zum Messen (376.1 Halszacken): Kette (Eckfarbe alpha 0,25-0,7) so viele Meter laengs der Normale hinaus
uniform vec3 toenung = vec3(1.0);   // 376.1 Held: Haut und Haar getoent (heldfigur.gd): Zielton linear
uniform float toen_hell = 0.0;     // > 0: Helligkeit des Bildes am Zielton (Bildhelligkeit / toen_hell), sonst Faktor toenung
uniform vec3 toen_bild = vec3(1.0); // 376.1 Haut (Chef 28.10., 23:0x „klinisch tot“): Bildfarbe am Zielton (linear); toen_farbe davon
uniform float toen_farbe = 0.0;    // Anteil der eigenen Farbschwankung des Bildes (Wangen, Lippen roeter) um den Zielton
uniform float vorrang = 0.0;       // 463: Umhang (UV2.x > 0,5, held_klassen.py vorrang_marke) so viele Meter zur Kamera; gewinnt die Tiefe gegen den Aermel
uniform float rueck = 0.0;         // 463: Rueckseiten (Normale von der Kamera weg) so viele Meter laengs des Blickstrahls zurueck; Lagen in Falten
uniform float nach = 0.0;          // 463: Aermel (UV2.y > 0,5, held_klassen.py vorrang_marke) so viele Meter zurueck; verlieren gegen Umhang und Kette
uniform float teil = 0.0;          // nur zum Messen (held.gd --teilfarbe): Eisen gruen, Kette rot, Haut (rig.py TEILMASKE) blau, Rest schwarz
// 1022 (Chef 12.11., 08:26; 20:07 „sanfter Übergang und dann dunkel“; alt MapEdge.fade, 27m „super“): hinter dem Kartenrand laeuft
// alles weich ins Schwarz, Boden, Wasser, Halme und alles darauf gleich (gebiet.gd rand_karte). Gemessen im Bild, nicht am Boden: alt war
// der Boden im Bild unverkuerzt (eine Kachel tief = eine Kachel hoch), bei 30 Grad Blick ist eine Kachel in Blickrichtung nur halb so
// hoch; 3,4 Bodenkacheln Verlauf waren am Gerät 1,6 Kacheln Bildhoehe (Build 280, Bilder 17:59: harte Kante). Darum zaehlt der Abstand
// hinter dem Rand so, wie er im Bild erscheint (quer zum Blick voll, laengs halb), hell bis RAND_HELL, schwarz nach RAND_WEICH mehr;
// Bildbreite 7,8 Kacheln (kamera.gd FERN)
const float RAND_HELL = 1.5;    // Kacheln im Bild hinter dem Rand voll hell (alt 2 von 6,75 Bildbreite)
const float RAND_WEICH = 4.0;   // Kacheln im Bild bis schwarz (alt 3,4); in Blickrichtung 11 Bodenkacheln, Boden und Wasser reichen 12 (dorf.py AUS)
uniform vec3 rand_karte = vec3(0.0);   // Breite, Hoehe der Karte in Metern, an (1); aus: ueberall hell (Held, Leute, Kampfort)
float rand_licht(vec3 w, mat4 iv) {
	if (rand_karte.z < 0.5) return 1.0;
	float ox = max(max(-w.x, w.x - rand_karte.x), 0.0) * length(vec2(iv[0].x, iv[1].x));   // Weltachse x im Bild (rechts, oben)
	float oz = max(max(-w.z, w.z - rand_karte.y), 0.0) * length(vec2(iv[0].z, iv[1].z));   // Ecke rund (mit max hell als Keil)
	float u = clamp(1.0 - (length(vec2(ox, oz)) / 1.16 - RAND_HELL) / RAND_WEICH, 0.0, 1.0);
	// alt nahm den Bildpunkt (sRGB) mal f; hier ist die Farbe linear, mal f sah bis kurz vor schwarz fast hell aus und fiel dann ab
	return pow(u * u * (3.0 - 2.0 * u), 2.2);
}
// 1022 (Chef 12.11., 13:41 „1022 ja“: Sueden und Osten liefen als harte schwarze Wand mit gezackter Kronenkante): ein Baum
// hinter dem Rand zur Kamera hin verdeckt hellen Boden weiter innen; sein Dunkel richtet sich darum nach dem Bodenpunkt, den er im
// Bild verdeckt (Strahl der Kamera, orthogonal: entlang der Blickrichtung, bis zur Hoehe 0), nicht nach seinem eigenen Ort. So
// schliesst jede Krone im Bild nahtlos an den Boden an, auf allen vier Seiten und bei jedem Gieren der Kamera
vec3 rand_boden(vec3 w, vec3 blick) {
	if (w.y <= 0.0 || blick.y > -0.05) return w;
	return w + blick * (w.y / -blick.y);
}
uniform float schnitt = 0.0;       // 831 Blattkarten der Bausatz-Baeume (glTF MASK): Bildpunkte unter dieser Deckkraft des Bildes weg, auch im Schatten
uniform float schild_an = 0.0;      // 1675: Stoff hinter den gehaltenen Schild (nur Hauptmenue, Wachsoldatin)
uniform mat4 schild_welt = mat4(1.0);   // Welt -> Schild
uniform sampler2D schild_feld : filter_nearest;   // je Zelle r Rueckseite, g Vorderseite (Schild z), b belegt
uniform vec3 schild_raster = vec3(0.0, 0.0, 0.02);   // Ursprung x, y und Zelle (Schild)
uniform float schild_rand = 0.012;  // so weit hinter die Rueckseite (Schild)
uniform float schild_vorn = 0.05;   // auch Stoff bis so weit vor der Vorderseite (StoffHinterSchild VORN)
vec3 schild_schieben(vec3 v, mat4 mm) {
	vec3 q = (schild_welt * (mm * vec4(v, 1.0))).xyz;
	ivec2 n = textureSize(schild_feld, 0);
	ivec2 k = ivec2(floor((q.xy - schild_raster.xy) / schild_raster.z));
	if (k.x < 0 || k.y < 0 || k.x >= n.x || k.y >= n.y) return v;
	vec4 f = texelFetch(schild_feld, k, 0);
	if (f.b < 0.5 || q.z <= f.r - schild_rand || q.z > f.g + schild_vorn) return v;
	q.z = f.r - schild_rand;
	return (inverse(mm) * (inverse(schild_welt) * vec4(q, 1.0))).xyz;
}
#ifdef FELS
// 4.3 Blutzahnhoehle (Chef 08.12., 19:5x: „bessere Strukturen … aus den Effektpaketen“): Fels aus R11 Stylized Surface Shaders
// (rock_rgba, rock_normal, noise_rgba) als Zusatzschicht, ohne UV ueber Weltlage (dreiseitig). Licht und Tusche bleiben toon.
// rock_rgba: a Hoehe, g Hohlraum (dunkel unter 0,25), b Kante (hell). Moos auf Flaechen nach oben, Naesse an der Wand unten
uniform sampler2D fels_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D fels_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D fels_rausch : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float fels_mass = 1.4;      // Meter je Bild
uniform float fels_tiefe = 1.0;     // Staerke der Normalen
uniform float fels_hohl = 0.5;      // Hohlraeume so viel dunkler
uniform float fels_kante = 0.25;    // Kanten so viel heller
uniform float moos = 0.0;           // Anteil der Flaechen nach oben mit Moos
uniform vec3 moos_farbe : source_color = vec3(0.16, 0.18, 0.09);
uniform float nass = 0.0;
#ifdef FELS_BODEN
// Höhlenausgang: mittags hellt das Tageslicht den Steinboden zum Ausgang hin auf (gebiet.gd nacht(), Zahlen cave-info.json „ausgang_schein“)
uniform float ausgang_hell = 0.0;
uniform vec3 ausgang = vec3(0.0);        // Mitte x, Kartenrand z, halbe Breite in Metern
uniform vec3 ausgang_lauf = vec3(0.0, 1.0, 0.0);   // ab, voll: Meter hinter dem Rand; seite: Anteil der halben Breite, ab dem es ausläuft
uniform vec3 ausgang_farbe = vec3(1.0);
#endif
uniform float fels_flecken = 0.0; // Struktur nur fleckweise (Rauschen), sonst ueberall gleich wie Pflaster           // Wand unten feucht dunkel bis so viele Meter
vec3 drei_w(vec3 n) { vec3 w = pow(abs(n), vec3(6.0)); return w / max(w.x + w.y + w.z, 1e-4); }
// Handy (4.3 Messung): nur die staerkste der drei Seiten lesen (1 statt 3 Lesungen); bei Schaerfe 6 deckt sie fast ueberall allein
vec2 drei_uv(vec3 p, vec3 w) { return (w.x >= w.y && w.x >= w.z) ? vec2(p.z, -p.y) : (w.y >= w.z ? vec2(p.x, -p.z) : vec2(p.x, -p.y)); }
vec4 drei(sampler2D t, vec3 p, vec3 w) { return texture(t, drei_uv(p, w)); }
vec3 drei_n(vec3 p, vec3 n, vec3 w) {   // Normalenkarte der staerksten Seite, Whiteout-Mischung
	vec3 t = texture(fels_nrm, drei_uv(p, w)).xyz * 2.0 - 1.0;
	t.xy *= fels_tiefe;
	if (w.x >= w.y && w.x >= w.z) return normalize(vec3(abs(t.z) * n.x, t.y + n.y, t.x + n.z));
	if (w.y >= w.z) return normalize(vec3(t.x + n.x, abs(t.z) * n.y, t.y + n.z));
	return normalize(vec3(t.x + n.x, t.y + n.y, abs(t.z) * n.z));
}
#endif
// Ludwig 10.12. (Chef 10.12., 14:53): Relief der Kaufmodelle (Haut, Stoff, Fell) als Zusatz, nur die Normale für das Stufenlicht,
// kein Glanz (Signatur); Bild und Tiefe je Farbbild aus daten/relief.json (skripte/relief.gd), 0 = aus
uniform sampler2D relief : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float relief_tiefe = 0.0;
uniform float relief_schatten = 0.0;   // Flanken, die sich vom Licht wegneigen, so viel dunkler (nur dunkler, nie heller: kein Licht ohne Quelle)
uniform float relief_kante = 0.2;      // ab dieser Neigung gegen die glatte Fläche voll dunkel, weiche Stufe
varying vec3 v_glatt;                  // Normale ohne Relief (fragment -> light)
varying vec3 wpos;
varying float v_eisen;
varying float v_kette;
varying float v_hinten;
varying float v_innen;
void vertex() {
	if (kette_aus > 0.0 && COLOR.a >= 0.25 && COLOR.a < 0.7) VERTEX += NORMAL * kette_aus;
	// 1675 (Chef 18.11., 15:57: Schild vor dem Koerper, nichts scheint durch; Quelle godotshaders.com „Depth adjustment for Clipping
	// protection“, 03.01.2024: Stoff im Ecken-Shader gegen das Durchstossen verschoben): Stoff, der in der Flaeche des gehaltenen Schilds
	// liegt, hinter dessen Rueckseite (Feld je 2 cm: Rueckseite, Vorderseite, belegt; hauptmenue_helden.gd StoffHinterSchild)
	if (schild_an > 0.0) VERTEX = schild_schieben(VERTEX, MODEL_MATRIX);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_vorn = 0.0;
	if (cut_on > 0.5 && vorn.x > 0.0 && UV2.x > 0.0) {
		vec3 zur = MAIN_CAM_INV_VIEW_MATRIX[2].xyz;
		vec2 hin = normalize(zur.xz), b = vec2(mod(UV2.x, BAUM_TEIL), UV2.y) - vec2(BAUM_NULL) - cut_pos.xz;
		float vor = dot(b, hin);
		v_vorn = smoothstep(vorn_ab.x, vorn_ab.y, vor);
		if (vorn.w < 0.5) {   // je Baum: verdeckt er mit Krone oder Stamm Boden im Umkreis?
			vec2 rest = vec2(max(abs(dot(b, vec2(-hin.y, hin.x))) - vorn_krone, 0.0), max(vor - floor(UV2.x / BAUM_TEIL) * 0.1 * length(zur.xz) / zur.y, 0.0));
			v_vorn *= 1.0 - smoothstep(vorn.x, vorn.x + vorn.z, length(rest));
		}
	}
	if (sway > 0.0) {
		float h = clamp((wpos.y - 1.6) / 2.5, 0.0, 1.0);
		float t = TIME * 1.3 + wpos.x * 0.35 + wpos.z * 0.27;
		vec3 d = vec3(sin(t) + 0.4 * sin(t * 2.7), 0.0, cos(t * 0.8) * 0.6) * 0.045 * h * sway;
		VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
	}
	// 518 (Build 248, Chef 20:47: Dorf ohne Haeuser): schreibt der Shader POSITION irgendwo, nimmt Godot es fuer jede Ecke; ungeschrieben
	// fielen alle Ecken auf einen Punkt (Haeuser, Baeume, Haar, Waffe unsichtbar, nur Tusche und Schatten blieben). Darum immer setzen,
	// zuletzt (nach dem Wiegen), ohne Versatz genau wie Godot selbst
	vec4 vv = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (rueck > 0.0 || (nach > 0.0 && UV2.y > 0.5) || (vorrang > 0.0 && UV2.x > 0.5)) {   // laengs des Blickstrahls: Lage im Bild bleibt, nur die Tiefe
		vec3 blick = PROJECTION_MATRIX[3][3] > 0.5 ? vec3(0.0, 0.0, -1.0) : normalize(vv.xyz);   // Dorf orthogonal (kamera.gd), Kampfort perspektivisch
		if (vorrang > 0.0 && UV2.x > 0.5) vv.xyz -= blick * vorrang;
		// 463 (pruef_flecken RUECK): Innenseite einer Lage verliert gegen eine Vorderseite bis rueck dahinter; Vorderseiten bleiben
		if (rueck > 0.0) vv.xyz += blick * rueck * smoothstep(0.0, 0.2, dot(normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), blick));
		if (nach > 0.0 && UV2.y > 0.5) vv.xyz += blick * nach;
	}
	POSITION = PROJECTION_MATRIX * vv;
}
// 1289 (Chef 15.11., 12:34 und 13:39, Höhle am Handy im Renderer mobile „total hell … Sichtachsen sind weg“): die Eckfarben (COLOR,
// aus dem glTF) kommen in mobile so an, wie sie gespeichert sind (sRGB), in Compatibility schon linear. Am Rechner nachgestellt
// (lavapipe, Blutzahnhöhle, Gang): Felswände in mobile hellgrau (Bildmittel 17 gegen 6), mit Umrechnung 6 wie Compatibility.
// Alles, was der Chef abgenommen hat, kam aus Compatibility; darum rechnet mobile hier um, Compatibility bleibt unverändert.
// Ebenso das Leuchten (EMISSION): Kristalle in mobile weiß statt violett, mit derselben Umrechnung wie Compatibility (gemessen).
vec3 eckfarbe(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c;
#else
	return mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
#endif
}
// der Boden, den dieser Punkt längs der Sehachse verdeckt: Abstand zum Helden; hinter dem Helden zählt nur quer, damit Spitzen mitgehen
float vorn_weit(vec3 w, vec3 zur) {
	vec2 hin = normalize(zur.xz);
	vec2 b = w.xz - cut_pos.xz - zur.xz * ((w.y - cut_pos.y + vorn.y) / zur.y);
	vec2 q = b / vorn_rausch.y;
	float k = sin(q.x * 1.9 + 1.3 * sin(q.y * 1.7)) * sin(q.y * 2.3 + 1.1 * sin(q.x * 1.3)) + 0.5 * sin(q.x * 5.1 + 2.0 * sin(q.y * 3.7)) * sin(q.y * 4.3);
	return length(vec2(dot(b, vec2(-hin.y, hin.x)), max(dot(b, hin), 0.0))) + vorn_rausch.x * k;
}
// wie dunkel der Nebel die Stelle malt (nebel.gdshader, dieselbe Zeltmischung)
float vorn_dunkel(vec3 w) {
	if (vorn_nebel_m.x <= 0.0) return 0.0;
	vec2 st = 0.5 / vorn_nebel_m.zw, c = clamp(w.xz / vorn_nebel_m.xy, vec2(0.0), vec2(1.0));
	float a = 0.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++)
		a += (i == 0 ? 2.0 : 1.0) * (j == 0 ? 2.0 : 1.0) * texture(vorn_nebel, clamp(c + vec2(float(i), float(j)) * st, vec2(0.0), vec2(1.0))).r;
	a /= 16.0;
	return a > 0.95 ? a : a * 0.92;
}
void fragment() {
	// Laub zwischen Kamera und Held: innen fast frei, nach aussen weich dicht. Der deckende Durchgang laesst das Loch aus (Schatten bleibt),
	// die Durchgaenge TIEFE und DURCH (gebiet.gd, nach der Tusche) malen es halbdurchsichtig, je Bildpunkt nur die vorderste Lage, und decken
	// ueber den Lochrand hinaus deckend, damit die Tusche an der Lochkante (beidseitig) verschwindet.
	float durch = 0.0, loch = 0.0, deck = 0.0, frei = 0.0;
	if (cut_on > 0.5 && wpos.y > cut_ab) {
		for (int i = 0; i < 2; i++) {
			if (i == 1 && cut2_on < 0.5) break;
			vec3 d = wpos - (i == 0 ? cut_pos : cut_pos2);
			float along = dot(d, CAMERA_DIRECTION_WORLD);   // > 0: zur Kamera hin (nachgestellt 25.10.)
			float side = length(d - CAMERA_DIRECTION_WORLD * along);
			// weich nur ueber den Abstand quer zur Blickachse; die Tiefe (along) weit gestaffelt, sonst harte Kante, wo die Krone sich wegkruemmt
			durch = max(durch, (1.0 - smoothstep(0.7 * cut_weit, 1.6 * cut_weit, side)) * smoothstep(-0.9, 0.3, along) * smoothstep(cut_ab, cut_ab + 0.8, wpos.y));
			loch = max(loch, step(side, 1.65 * cut_weit) * step(-0.95, along));
			deck = max(deck, step(side, 2.0 * cut_weit) * step(-1.15, along));
		}
	}
	// 1720: Kronen und Stämme vor dem Helden stehen auf Kacheln außer Sicht; der Nebel (nebel.gdshader) malt nach der vordersten Fläche und
	// deckte so den hellen Boden dahinter schwarz ab. Der deckende Durchgang lässt sie aus, DURCH malt sie so dunkel wie der Nebel und
	// nimmt sie weich weg. Der Schatten bleibt
	if (v_vorn > 0.0) {
		frei = v_vorn;
		if (vorn.w > 0.5) frei *= 1.0 - smoothstep(vorn.x, vorn.x + vorn.z, vorn_weit(wpos, CAMERA_DIRECTION_WORLD));
		if (frei > 0.0) { loch = 1.0; deck = 1.0; }
	}
	if (weg > 0.5) { loch = 1.0; deck = 1.0; }
#ifdef DURCH
	if (deck < 0.5 || frei >= 1.0) discard;   // 1720: ganz frei, auch keine Tiefe
#ifdef TIEFE
	ALPHA = 0.0;
#else
	ALPHA = min(weg > 0.5 ? durch_a : 1.0 - (cut_weit > 1.0 ? 0.95 : 0.85) * durch, 1.0 - frei);
#endif
#else
	if (loch > 0.5 && !IN_SHADOW_PASS) discard;
#endif
	vec4 bild_px = texture(tex, UV);
	if (schnitt > 0.0 && bild_px.a < schnitt) discard;
	ALBEDO = bild_px.rgb * eckfarbe(COLOR.rgb);
	if (toen_hell > 0.0) {   // 376.1: Zeichnung des Bildes, Farbe des Tons, dazu ein Teil der Farbschwankung des Bildes (toen_farbe)
		float hl = dot(ALBEDO, vec3(0.2126, 0.7152, 0.0722));
		vec3 rel = (ALBEDO / max(hl, 0.001)) / max(toen_bild / toen_hell, vec3(0.001));
		// 431c B1 (Pruefer Lauf 41439148830: Waesche ausgebleicht): nur hautfarbene Stellen toenen. Graue Waesche liegt weit vom
		// Farbton des Bezugs (rel etwa 0,5/1,3/2,5, Abstand 1,6), Lippen und Wangen nah (Abstand unter 0,4); dazwischen weich
		float haut = (toen_farbe > 0.0) ? 1.0 - smoothstep(0.6, 1.0, length(rel - vec3(1.0))) : 1.0;
		ALBEDO = mix(ALBEDO, toenung * hl / toen_hell * mix(vec3(1.0), rel, toen_farbe), haut);
	}
	else ALBEDO *= toenung;
#ifdef FELS
	{
		vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), w = drei_w(wn), p = wpos / fels_mass;
#ifdef FELS_BODEN
		vec4 r = texture(fels_tex, p.xz);   // Boden: nur von oben (2 statt 6 Lesungen)
#else
		vec4 r = drei(fels_tex, p, w);
#endif
		float f = (0.85 + 0.3 * r.a) * mix(1.0 - fels_hohl, 1.0, smoothstep(0.25, 0.55, r.g)) + fels_kante * smoothstep(0.15, 0.6, r.b);
		vec4 rs = texture(fels_rausch, wpos.xz / 0.9);
		float fl = mix(1.0, smoothstep(0.35, 0.75, texture(fels_rausch, wpos.xz / 5.0 + wpos.y * 0.13).b), fels_flecken);
		f = mix(1.0, f, fl);
#ifdef FELS_BODEN
		vec3 tn = texture(fels_nrm, p.xz).xyz * 2.0 - 1.0;
		vec3 n2 = normalize(mix(wn, normalize(vec3(tn.x * fels_tiefe + wn.x, abs(tn.z) * wn.y, tn.y * fels_tiefe + wn.z)), fl));
#else
		vec3 n2 = normalize(mix(wn, drei_n(p, wn, w), fl));
#endif
		float m = moos * smoothstep(0.55, 0.75, n2.y * 0.6 + rs.r * 0.45 - r.b * 0.15);
		ALBEDO = mix(ALBEDO * f, moos_farbe * (0.7 + 0.6 * rs.a), m);
		ALBEDO *= 1.0 - 0.35 * (1.0 - smoothstep(0.0, nass, wpos.y)) * step(0.001, nass) * (1.0 - abs(wn.y)) * smoothstep(0.3, 0.6, rs.g);
		NORMAL = normalize((VIEW_MATRIX * vec4(mix(n2, wn, m * 0.5), 0.0)).xyz);
	}
#endif
	if (kontur > 0.0) {
		float rim = 1.0 - abs(dot(NORMAL, VIEW));
		float sch = 1.0 - smoothstep(-0.2, 0.35, dot(normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), licht_dir));
		float w = mix(0.88, 0.62, sch);   // im Schatten breiter; Helfer Runde 9: schwarze Keile in den Naehten zwischen den Ballen -> schmaler, nur halb deckend
		ALBEDO = mix(ALBEDO, ink, smoothstep(w, w + 0.1, rim) * smoothstep(0.2, 0.7, sch) * 0.6 * kontur);
	}
	v_eisen = metall * (1.0 - smoothstep(0.15, 0.35, COLOR.a));
	v_kette = metall * smoothstep(0.15, 0.35, COLOR.a) * (1.0 - smoothstep(0.65, 0.85, COLOR.a));
	AO = mix(1.0, kette_umgebung, v_kette);
	v_glatt = NORMAL;
	if (relief_tiefe > 0.0) {
		vec3 rn = texture(relief, UV).rgb * 2.0 - 1.0;
		NORMAL = normalize(TANGENT * rn.x * relief_tiefe + BINORMAL * rn.y * relief_tiefe + NORMAL * max(rn.z, 0.05));
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;      // kein Glanz aus der Umgebung (sonst Plastik)
	METALLIC = 0.0;
	EMISSION = eckfarbe(glow_col * glow);
#ifdef FELS_BODEN
	EMISSION += ALBEDO * ausgang_farbe * ausgang_hell * smoothstep(ausgang_lauf.x, ausgang_lauf.y, wpos.z - ausgang.y)
		* (1.0 - smoothstep(ausgang_lauf.z, 1.0, abs(wpos.x - ausgang.x) / max(ausgang.z, 0.001)));
#endif
	float rl = rand_licht(rand_boden(wpos, -INV_VIEW_MATRIX[2].xyz), INV_VIEW_MATRIX);
	ALBEDO *= rl; EMISSION *= rl;
#ifdef DURCH
	if (frei > 0.0) { float hell = 1.0 - vorn_dunkel(wpos); ALBEDO *= hell; EMISSION *= hell; }
#endif
	v_hinten = (rueckseite > 1.5 && !FRONT_FACING) ? 1.0 : 0.0;
	v_innen = (innen_hell > 0.5 && !FRONT_FACING) ? 1.0 : 0.0;
	// 2131 Ü3 (Bild 20:59, ba7c4e7ebf: grau blieb): die umgedrehte Normale der Innenseite zeigt am Kragen nach unten-vorn, weg von der
	// Sonne (Dorf mittags zur Sonne -0,17/0,86/0,49, dazu fast senkrecht); die Innenseite bekommt darum Licht wie eine Flaeche zur Kamera
	if (v_innen > 0.5) NORMAL = VIEW;
	if (rueckseite > 0.5 && rueckseite < 1.5 && !FRONT_FACING) {
		ALBEDO = vec3(0.0);
		EMISSION = vec3(1.0, 0.0, 1.0);
	}
	if (teil > 0.5) {
		ALBEDO = vec3(0.0);
		EMISSION = COLOR.a < 0.25 ? vec3(0.0, 1.0, 0.0) : (COLOR.a < 0.7 ? vec3(1.0, 0.0, 0.0) : (COLOR.a < 0.95 ? vec3(0.0, 0.0, 1.0) : vec3(0.0)));
	}
}
void light() {
	// Relief hellt nie auf (Prüfer 10.12.): die Lichtstufen rechnen mit der glatten Normale, das Relief dunkelt nur ab
	float ndl = clamp(dot(relief_tiefe > 0.0 ? v_glatt : NORMAL, LIGHT), 0.0, 1.0);
	float l = ndl * mix(ATTENUATION, 1.0, LIGHT_IS_DIRECTIONAL ? v_innen : 0.0);   // 2131: Innenseite ohne Schatten der Sonne
	float b;
	if (LIGHT_IS_DIRECTIONAL) b = smoothstep(0.38, 0.5, l) * 0.45 + smoothstep(0.04, 0.12, l) * 0.55;   // Sonne, Mond: drei Stufen, weiche Kante
	else b = ndl * smoothstep(0.0, 1.0, ATTENUATION) * mix(1.0, kette_lampe, v_kette + v_eisen);              // Lampen, Fackel: weicher Schein
	if (LIGHT_IS_DIRECTIONAL) b = max(b, fill * (1.0 - v_hinten));   // 376.1: die Innenseite eines Kragens bleibt im Schatten
	if (relief_tiefe > 0.0 && relief_schatten > 0.0) b *= 1.0 - relief_schatten * smoothstep(0.0, relief_kante, dot(v_glatt, LIGHT) - dot(NORMAL, LIGHT));
	if (lampen_grenze > 0.0 && !LIGHT_IS_DIRECTIONAL) {   // helle Flächen gebremst, dunkle behalten ihr Licht; die Neigung zum Licht bleibt
		vec3 h = ALBEDO * LIGHT_COLOR / PI * smoothstep(0.0, 1.0, ATTENUATION);
		b /= 1.0 + max(h.r, max(h.g, h.b)) / lampen_grenze;
	}
	DIFFUSE_LIGHT += b * LIGHT_COLOR / PI;
	if (v_eisen + v_kette > 0.0) {
		float nh = clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0);
		// Runde 2 (Helfer blind: weisser, ausgebrannter Fleck wie Plastik, Kragen wie Waesche): Glanz in der Farbe des Metalls, schmaler
		float s = smoothstep(0.88, 0.93, nh) * glanz_eisen * v_eisen + smoothstep(0.8, 0.92, nh) * glanz_kette * v_kette;
		vec3 lc = LIGHT_COLOR / max(1.0, max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)));   // Fackel nah: nicht ausbrennen
		SPECULAR_LIGHT += s * min(ndl * ATTENUATION, 1.0) * lc * ALBEDO;
	}
}
