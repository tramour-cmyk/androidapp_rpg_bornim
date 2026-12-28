// Höhlenkampf (Stuttgart 28.12.): die Platten des Felspakets wirken auf der großen, hellen Kampfwand wie Pflaster. Darum Fugen
// verzogen und nur stellenweise, zweite, kleinere Lage gedreht darüber, dazu große helle und dunkle Bereiche. Zahlen daten/hoehle_fels.json
uniform sampler2D fels_tex : hint_default_white, filter_linear_mipmap, repeat_enable;      // rock_rgba: r Platte, g Fugen (dunkel), a Korn
uniform sampler2D fels_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D fels_rausch : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float fels_mass = 8.0;         // Meter je Bild
uniform float fels_tiefe = 1.0;        // Stärke der Neigung
uniform float fels_hohl = 0.4;         // Fugen so viel dunkler
uniform float fels_flecken = 0.0;      // Fugen nur stellenweise, 0: überall
uniform float nass = 0.0;              // Wand unten feucht dunkel bis so viele Meter
uniform float fels_bild = 0.0;         // Anteil des gemalten Bilds am Grundton, 0: nur sein Mittel
uniform float fels_verzug = 0.0;       // Fugen so viele Meter verzogen
uniform float fels_verzug_mass = 3.0;  // Meter je Bild des Verzugs
uniform float fels_lage = 1.0;         // über 1: Platten breiter als hoch
uniform float fels_ton = 0.0;          // jede Platte etwas heller oder dunkler
uniform float fels_fein = 0.0;         // Anteil der zweiten Lage
uniform float fels_fein_mass = 1.0;
uniform float fels_gross = 0.0;        // helle und dunkle Bereiche
uniform float fels_gross_mass = 12.0;
vec3 drei_w(vec3 n) { vec3 w = pow(abs(n), vec3(6.0)); return w / max(w.x + w.y + w.z, 1e-4); }
vec4 fels_lies(sampler2D t, vec2 u, vec2 dx, vec2 dy, float mass) { return textureGrad(t, u / mass, dx / mass, dy / mass); }
// eine Seite: xy Neigung in der Fläche, z Helligkeit; u in Metern, dx und dy seine Ableitungen
vec3 fels_seite(vec2 u, vec2 dx, vec2 dy) {
	vec4 g = fels_lies(fels_rausch, u, dx, dy, fels_gross_mass);
	u += (fels_lies(fels_rausch, u, dx, dy, fels_verzug_mass).rg - 0.5) * fels_verzug;
	vec2 l = vec2(1.0, fels_lage);
	u *= l; dx *= l; dy *= l;
	const mat2 DREH = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	vec2 v = DREH * u, vx = DREH * dx, vy = DREH * dy;
	vec4 r1 = fels_lies(fels_tex, u, dx, dy, fels_mass), r2 = fels_lies(fels_tex, v, vx, vy, fels_fein_mass);
	float da1 = mix(1.0, smoothstep(0.4, 0.62, g.b), fels_flecken), da2 = fels_fein * smoothstep(0.42, 0.62, g.g);
	float f = 1.0 + fels_ton * (r1.r - 0.8 + (r2.r - 0.8) * fels_fein);
	f *= 1.0 - fels_hohl * (1.0 - smoothstep(0.2, 0.55, r1.g)) * da1;
	f *= 1.0 - fels_hohl * (1.0 - smoothstep(0.2, 0.55, r2.g)) * da2;
	f *= (0.85 + 0.3 * r1.a) * (1.0 + fels_gross * (g.r - 0.5) * 2.0);
	vec2 n = (fels_lies(fels_nrm, u, dx, dy, fels_mass).xy * 2.0 - 1.0) * da1 + ((fels_lies(fels_nrm, v, vx, vy, fels_fein_mass).xy * 2.0 - 1.0) * DREH) * da2;
	return vec3(n * fels_tiefe, f);
}
vec2 fels_uv(vec3 p, int s) { return s == 0 ? vec2(p.z, -p.y) : (s == 1 ? vec2(p.x, -p.z) : vec2(p.x, -p.y)); }
vec3 fels_neigung(vec3 e, int s) { return s == 0 ? vec3(0.0, e.y, e.x) : (s == 1 ? vec3(e.x, 0.0, e.y) : vec3(e.x, e.y, 0.0)); }
void fels_kampf(inout vec3 farbe, inout vec3 normale, vec3 ort, mat4 sicht, mat4 inv_sicht) {
	vec3 wn = normalize((inv_sicht * vec4(normale, 0.0)).xyz), dx = dFdx(ort), dy = dFdy(ort);
#ifdef FELS_BODEN
	vec3 e = fels_seite(ort.xz, dx.xz, dy.xz), n = vec3(e.x, 0.0, e.y);     // Boden: nur von oben
	float f = e.z;
#else
	vec3 w = drei_w(wn);
	int s = (w.x >= w.y && w.x >= w.z) ? 0 : (w.y >= w.z ? 1 : 2);     // stärkste Seite
	int z = s == 0 ? (w.y >= w.z ? 1 : 2) : (s == 1 ? (w.x >= w.z ? 0 : 2) : (w.x >= w.y ? 0 : 1));     // zweitstärkste
	vec3 e = fels_seite(fels_uv(ort, s), fels_uv(dx, s), fels_uv(dy, s)), n = fels_neigung(e, s);
	float f = e.z, m = smoothstep(0.02, 0.5, w[z] / (w[s] + w[z])) * 0.5;
	if (m > 0.0) {     // nur an Kanten und Rundungen: weich in die zweite Seite, sonst steht dort eine Naht
		e = fels_seite(fels_uv(ort, z), fels_uv(dx, z), fels_uv(dy, z));
		n = mix(n, fels_neigung(e, z), m);
		f = mix(f, e.z, m);
	}
#endif
	farbe *= f * (1.0 - 0.35 * (1.0 - smoothstep(0.0, max(nass, 0.001), ort.y)) * step(0.001, nass) * (1.0 - abs(wn.y)));
	normale = normalize((sicht * vec4(normalize(wn + n), 0.0)).xyz);
}
