// Schein der Laternen und Fenster auf Boden und Gras bei Nacht (boden.gdshader, halm.gdshader, Gras des Kits über grasbausatz.gd)
// 348.6 (Befund 2): Lichtinseln wie MapLight.add (Laterne Reichweite 2,6 Kacheln, Fenster 1,6; Abfall steiler als exp(-2 (d/r)^2), am Rechner
// gegen alt gemessen); hier statt Lampen, weil der Mobile-Renderer je Netz nur 8 Lampen nimmt. x, z, Reichweite, Staerke
uniform vec4 inseln[64];
uniform int inseln_n = 0;
uniform float night = 0.0;
uniform vec3 insel_farbe : source_color = vec3(1.0, 0.66, 0.3);   // Lauf 14: wirkte kalt, gruenlich
uniform float insel_kraft = 0.6;   // 348.9 nachts wie alt
// Bodenschein am Handy (Chef 07.12.: „Laternen nachts ohne Lichtkreis“; Zahlen daten/nachtlicht.json „insel_handy“): eckfarbe drückt das
// schwache Leuchten auf ein Viertel und macht es rosa. insel_hell: Anteil ohne diese Umrechnung, ab welcher und voll ab welcher Nähe zum
// Licht; darunter bleibt jeder Bildpunkt, wie er war
uniform vec3 insel_hell = vec3(0.0, 0.0, 1.0);
uniform vec2 insel_ufer = vec2(-2.0, -1.0);   // Flussbett: unter der ersten Höhe (Meter) wie bisher, ab der zweiten im Schein; sonst schimmert es durch das Wasser
// 1289: Leuchten (EMISSION) wie im Renderer Compatibility, in dem alles abgenommen wurde (dort wirkt es wie sRGB, in mobile linear,
// gemessen an den Kristallen der Blutzahnhöhle: ohne Umrechnung in mobile etwa achtmal so hell)
#ifndef ECKFARBE_DA   // toon.gdshader bringt sie mit (gebiet.gd steg_schein)
vec3 eckfarbe(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c;
#else
	return mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
#endif
}
#endif
float insel_naehe(vec2 p) {
	float k = 0.0;
	for (int i = 0; i < inseln_n; i++) {
		vec2 d = (p - inseln[i].xy) / inseln[i].z;
		k += inseln[i].w * exp(-3.5 * dot(d, d));
	}
	return k;
}
float insel_anteil(float k) {
	return insel_hell.x * smoothstep(insel_hell.y, insel_hell.z, k);
}
vec3 bodenschein(vec3 farbe, float k, float hoehe) {
	vec3 c = (farbe + vec3(0.05, 0.03, 0.008)) * insel_farbe * min(k, 1.6) * insel_kraft * night;   // etwas eigenes Warm, sonst nur Gruen aufgehellt
	return mix(eckfarbe(c), c, insel_anteil(k) * smoothstep(insel_ufer.x, insel_ufer.y, hoehe));
}
