// Boden wie MapGround.kt: Gras, Erde (Wege, Hoefe, kahle Stellen), Pflaster nach der Maske (16 px je Kachel),
// Feinheit aus gemalten Texturen in Weltgroesse; zwei versetzte Gras-Lagen gegen sichtbare Wiederholung.
shader_type spatial;
render_mode specular_disabled;
uniform sampler2D maske : filter_linear, repeat_disable;
uniform sampler2D gras : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D erde : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pflaster : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 karte = vec2(41.76, 37.12);   // Kartengroesse in Metern
uniform float rand_m = 0.0;                 // 505c: so viele Meter reicht die Maske ueber den Kartenrand (<maske>-rand)
// 348.6 (Befund 2): Lichtinseln nachts wie MapLight.add (Laterne Reichweite 2,6 Kacheln, Fenster 1,6; Abfall steiler als exp(-2 (d/r)^2), am Rechner gegen alt gemessen);
// hier statt Lampen, weil der Mobile-Renderer je Netz nur 8 Lampen nimmt (Kirchenlaternen blieben dunkel). x, z, Reichweite, Staerke
uniform vec4 inseln[64];
uniform int inseln_n = 0;
uniform float night = 0.0;
uniform vec3 insel_farbe : source_color = vec3(1.0, 0.66, 0.3);   // Lauf 14: wirkte kalt, gruenlich
uniform float insel_kraft = 0.6;   // 348.9 nachts wie alt
// Wilhelm 11.12. (Probe A, bodenleben.gd): altes Laub, Nadeln, Zweige (waldstreu.bild) und Moos fleckweise auf der Wiese, dichter im
// Schatten der Kronen (Maske b); 0: wie bisher
uniform sampler2D streu : source_color, filter_linear_mipmap, repeat_enable;   // Build 319.5: ohne anisotrop (am Handy teuer)
uniform sampler2D streu_rausch : filter_linear_mipmap, repeat_enable;   // gebackene Flecken (tools/godot/streu_rausch.py): r Laub, g Moos, b fein
uniform float streu_rausch_m = 16.0;
uniform float streu_k = 0.0;
uniform float streu_wald = 0.0;    // Grenze verschoben: Wald mehr Streu, Dorf weniger
uniform float moos_k = 0.0;
uniform vec3 moos_farbe : source_color = vec3(0.16, 0.19, 0.07);
uniform float streu_m = 1.7;       // Meter je Bild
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
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y);
}
// 1289: Leuchten (EMISSION) wie im Renderer Compatibility, in dem alles abgenommen wurde (dort wirkt es wie sRGB, in mobile linear,
// gemessen an den Kristallen der Blutzahnhöhle: ohne Umrechnung in mobile etwa achtmal so hell)
vec3 eckfarbe(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c;
#else
	return mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
#endif
}
void fragment() {
	vec4 m = texture(maske, (wpos.xz + rand_m) / (karte + 2.0 * rand_m));   // 505c: Maske reicht rand_m ueber den Rand (dorf.py RAND_E)
	// 1022 (Chef: „Weg offen bis an den Bildrand“): die Maske setzt die Randkachel fort, der Boden draussen im Schatten wie unter Baeumen
	if (rand_karte.z > 0.5) {
		float aus = max(max(-wpos.x, wpos.x - karte.x), max(-wpos.z, wpos.z - karte.y)) / 1.16;
		// 1022 (Chef 13.11., 10:15, Fund t282.5: „warum endet der Weg jetzt und wird eine Feldwiese?“): der Weg laeuft gerade weiter
		// durch den Wald (dorf.py BIEG 0, kein Baum auf ihm) und vergeht erst im Dunkel (RAND_WEIT 11), nicht mehr ab 1 Kachel
		float zu = smoothstep(10.0, 12.0, aus + (vnoise(wpos.xz * 0.7) - 0.5) * 1.2);
		m.r *= 1.0 - zu; m.g *= 1.0 - zu;
		m.b = max(m.b, 0.6 * smoothstep(0.5, 3.0, aus));
	}
	vec2 p = wpos.xz;
	float nz = vnoise(p * 0.35) * 0.65 + vnoise(p * 1.1) * 0.35;
	vec3 g = mix(texture(gras, p / 2.32).rgb, texture(gras, vec2(p.y, -p.x) / 3.07 + 0.37).rgb, smoothstep(0.35, 0.65, nz));
	g *= 0.9 + 0.2 * vnoise(p * 0.18);
	vec3 e = texture(erde, p / 2.32 + 0.11).rgb;
	vec3 c = texture(pflaster, p / 1.16).rgb;
	float el = dot(e, vec3(0.33));
	float earth = smoothstep(0.42, 0.62, m.r + (el - 0.38) * 0.6 + (nz - 0.5) * 0.12);
	float verge = smoothstep(0.08, 0.4, m.r) * (1.0 - earth);                   // plattgetretener Rand am Weg
	vec3 col = mix(g * (1.0 - 0.22 * verge) + vec3(0.03, 0.02, 0.0) * verge, e, earth);
	if (streu_k > 0.0) {
		float unter = smoothstep(0.05, 0.45, m.b);
		vec3 rs = texture(streu_rausch, p / streu_rausch_m).rgb;   // Build 319.5: Flecken gebacken statt sechsmal Rauschen je Bildpunkt
		float sn = rs.r;   // Chef 11.12., 11:02: Flecken feiner
		float s = smoothstep(0.44, 0.74, sn + unter * 0.3 + streu_wald) * streu_k * (1.0 - 0.7 * earth) * (1.0 - verge * 0.5);
		col = mix(col, texture(streu, p / streu_m).rgb, s);
		float mn = rs.g;
		float mo = smoothstep(0.54, 0.8, mn + unter * 0.15) * moos_k * (1.0 - earth) * (1.0 - s * 0.6);
		col = mix(col, moos_farbe * (0.6 + 0.6 * rs.b) * (1.0 - 0.35 * m.b), mo);
	}
	float cl = dot(c, vec3(0.33));
	float cob = smoothstep(0.42, 0.58, m.g + (cl - 0.3) * 0.5);
	col = mix(col, c, cob);
	col *= 1.0 - m.b * 0.42;
	float rl = rand_licht(wpos, INV_VIEW_MATRIX);
	col *= rl;
	ALBEDO = col;
	if (night > 0.0) {
		float k = 0.0;
		for (int i = 0; i < inseln_n; i++) {
			vec2 d = (wpos.xz - inseln[i].xy) / inseln[i].z;
			k += inseln[i].w * exp(-3.5 * dot(d, d));
		}
		EMISSION = eckfarbe((col + vec3(0.05, 0.03, 0.008)) * insel_farbe * min(k, 1.6) * insel_kraft * night);   // etwas eigenes Warm, sonst nur Gruen aufgehellt
	}
	ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0;
}
void light() {
	float ndl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float l = ndl * ATTENUATION;
	float b;
	if (LIGHT_IS_DIRECTIONAL) b = smoothstep(0.38, 0.5, l) * 0.45 + smoothstep(0.04, 0.12, l) * 0.55;
	else b = ndl * smoothstep(0.0, 1.0, ATTENUATION);
	DIFFUSE_LIGHT += b * LIGHT_COLOR / PI;
}
