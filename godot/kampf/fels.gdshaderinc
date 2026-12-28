// Fels im Höhlenkampf (Stuttgart 28.12., Bello 19:42): die Platten des Felspakets wirken auf der großen, hellen Kampfwand wie Pflaster.
// Darum Fugen verzogen und nur stellenweise, dazu unverzogenes Korn, sonst wirkt es wie Marmor. Zahlen daten/hoehle_fels.json.
// Bildzugriffe: Wand 5, nur an Kanten und Rundungen 9, Boden 3 (samt gemaltem Bild)
uniform sampler2D fels_tex : hint_default_white, filter_linear_mipmap, repeat_enable;      // rock_rgba: r Platte, g Fugen (dunkel), a feines Korn
uniform sampler2D fels_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D fels_rausch : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float fels_mass = 5.0;         // Meter je Bild
uniform float fels_versatz = 0.0;     // Muster je Ort so viele Meter verschoben (kampf_versatz)
uniform float fels_lage = 1.0;         // über 1: Platten breiter als hoch
uniform float fels_tiefe = 1.0;        // Neigung an den Fugen
uniform float fels_hohl = 0.5;         // Fugen so viel dunkler
uniform float fels_fuge = 0.5;         // Breite der Fugen, klein: scharf
uniform float fels_ton = 0.0;          // jede Platte etwas heller oder dunkler
uniform vec2 fels_flecken = vec2(0.0, 0.01);     // Fugen nur, wo das Rauschen darüber liegt (ab, voll)
uniform float fels_verzug = 0.0;       // Fugen so viele Meter verzogen
uniform float fels_gross = 0.0;        // helle und dunkle Bereiche
uniform float fels_gross_mass = 6.0;   // Meter je Bild von Verzug, Flecken und Bereichen
uniform float fels_korn = 0.0;         // Korn: Helligkeit
uniform float fels_rau = 0.0;          // Korn: Neigung
uniform float fels_korn_mass = 1.0;
uniform float fels_klein = 1.0;        // kleine Stücke (COLOR.a 0, hoehlenlicht.gd): Muster so viel kleiner
uniform float fels_klein_korn = 0.0;   // und ihr Korn
uniform float nass = 0.0;              // Wand unten feucht dunkel bis so viele Meter
vec4 fels_lies(sampler2D t, vec2 u, vec2 dx, vec2 dy, float mass) { return textureGrad(t, u / mass, dx / mass, dy / mass); }
// eine Seite: xy Neigung in der Fläche, z Helligkeit; u in Metern, dx und dy seine Ableitungen
vec3 fels_seite(vec2 u, vec2 dx, vec2 dy, float korn) {
	u += fels_versatz;
	vec4 g = fels_lies(fels_rausch, u, dx, dy, fels_gross_mass);
	vec2 l = vec2(1.0, fels_lage), v = (u + (g.rg - 0.5) * fels_verzug) * l;
	vec4 r = fels_lies(fels_tex, v, dx * l, dy * l, fels_mass);
	float da = smoothstep(fels_flecken.x, fels_flecken.y, g.b);
	float f = (1.0 + fels_ton * (r.r - 0.8)) * (1.0 - fels_hohl * (1.0 - smoothstep(0.0, fels_fuge, r.g)) * da) * (1.0 + fels_gross * (g.a - 0.5) * 2.0);
#ifdef FELS_BODEN
	return vec3(0.0, 0.0, f);     // das Korn steckt im gemalten Bild
#else
	vec4 k = fels_lies(fels_rausch, u, dx, dy, fels_korn_mass);
	vec2 n = (fels_lies(fels_nrm, v, dx * l, dy * l, fels_mass).xy * 2.0 - 1.0) * fels_tiefe * da + (k.rg - 0.5) * fels_rau;
	return vec3(n, f * (1.0 + korn * (k.a + r.a - 1.0)));
#endif
}
#ifdef FELS_BODEN
void fels_kampf(inout vec3 farbe, inout vec3 normale, vec3 ort, float klein, mat4 sicht, mat4 inv_sicht) {     // nur von oben
	farbe *= fels_seite(ort.xz, dFdx(ort.xz), dFdy(ort.xz), 0.0).z;
}
#else
vec2 fels_uv(vec3 p, int s) { return s == 0 ? vec2(p.z, -p.y) : (s == 1 ? vec2(p.x, -p.z) : vec2(p.x, -p.y)); }
vec3 fels_neigung(vec3 e, int s) { return s == 0 ? vec3(0.0, e.y, e.x) : (s == 1 ? vec3(e.x, 0.0, e.y) : vec3(e.x, e.y, 0.0)); }
void fels_kampf(inout vec3 farbe, inout vec3 normale, vec3 ort, float klein, mat4 sicht, mat4 inv_sicht) {
	vec3 wn = normalize((inv_sicht * vec4(normale, 0.0)).xyz);
	vec3 p = ort * mix(1.0, fels_klein, klein), dx = dFdx(p), dy = dFdy(p);
	vec3 w = pow(abs(mix(wn, normalize(cross(dx, dy) + vec3(0.0, 1e-9, 0.0)), klein)), vec3(6.0));     // Brocken: die echte Fläche, ihre Normalen sind geglättet und zögen Schlieren
	int s = (w.x >= w.y && w.x >= w.z) ? 0 : (w.y >= w.z ? 1 : 2);     // stärkste Seite
	int z = s == 0 ? (w.y >= w.z ? 1 : 2) : (s == 1 ? (w.x >= w.z ? 0 : 2) : (w.x >= w.y ? 0 : 1));     // zweitstärkste
	float korn = mix(fels_korn, fels_klein_korn, klein);
	vec3 e = fels_seite(fels_uv(p, s), fels_uv(dx, s), fels_uv(dy, s), korn), n = fels_neigung(e, s);
	float f = e.z, m = smoothstep(0.1, 0.5, w[z] / (w[s] + w[z])) * 0.5;
	if (m > 0.0) {     // nur an Kanten und Rundungen: weich in die zweite Seite, sonst steht dort eine Naht
		e = fels_seite(fels_uv(p, z), fels_uv(dx, z), fels_uv(dy, z), korn);
		n = mix(n, fels_neigung(e, z), m);
		f = mix(f, e.z, m);
	}
	farbe *= f * (1.0 - 0.35 * (1.0 - smoothstep(0.0, max(nass, 0.001), ort.y)) * step(0.001, nass) * (1.0 - abs(wn.y)));
	normale = normalize((sicht * vec4(normalize(wn + n), 0.0)).xyz);
}
#endif
