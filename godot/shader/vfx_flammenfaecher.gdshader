shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

// Derselbe blend_premul_alpha-Mischmodus & dieselbe Bornim-Glutpalette wie vfx_glutstrahl_v3.gdshader (376213f7f9),
// abgestimmt auf den breiten 6-Schichten-Kegel des Flammenfaechers (innen -> aussen gezeichnet).

uniform float progress = 0.5;       // 0..1 ueber Zauberdauer (ca. 0.9 s)
uniform float arrive_share = 0.22;  // Kegel steht voll bei 0.22
uniform float flame_end = 0.72;     // Kegel loest sich ab ~0.40 von den Haenden her auf
// Alle folgenden Werte kommen aus regeln/vfx_zauber.json (burning_hands.shader), gesetzt in kampf/vfx_zauber.gd
uniform vec3 farbe_kern;
uniform vec3 farbe_mantel;
uniform vec3 farbe_saum;
uniform float kern_breite;
uniform float kern_deckung;
uniform float saum_ab;
uniform float staerke;
uniform float deckung;

varying float v_u;      // 0 = Haende, 1 = Kegel-Ende
varying float v_v;      // -1 .. +1 quer zur Faecherbreite
varying float v_layer;  // 0 = innerer Kern, ~0.92 = aeussere Zungen

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	v += 0.55 * noise2(p);
	v += 0.30 * noise2(p * 2.13 + vec2(5.2, 1.3));
	v += 0.15 * noise2(p * 4.31 + vec2(2.7, 8.1));
	return v;
}

void vertex() {
	v_u = UV.x;
	v_v = UV.y * 2.0 - 1.0;
	v_layer = COLOR.r;

	// Identische Kegel-Bewegung wie zuvor (bleibt eindeutig breiter Kegel)
	float env = smoothstep(0.0, 0.22, v_u);
	float t = TIME * 13.0 + v_layer * 4.3;
	float lift = pow(v_u, 1.45) * 0.20 * (0.35 + 0.65 * v_layer);
	float flutter = sin(v_u * 9.0 - t + v_v * 3.8) * 0.065 * env;
	VERTEX.y += lift + flutter * 0.75;
	VERTEX.z += cos(v_u * 7.5 - t * 1.15) * 0.055 * env;
}

void fragment() {
	float front = clamp(progress / max(arrive_share, 0.01), 0.0, 1.0);
	float back = clamp((progress - flame_end * 0.55) / (flame_end * 0.45), 0.0, 1.0);

	float front_mask = 1.0 - smoothstep(front - 0.14, front + 0.02, v_u);
	float back_mask = smoothstep(back - 0.06, back + 0.12, v_u);
	float fade_out = 1.0 - smoothstep(0.68, 1.0, progress);

	// Organisch geschwungene, breite Flammenzungen (keine 3 getrennten Strahlen)
	float flow = TIME * 4.4 + v_layer * 2.1;
	float wave_v = v_v + sin(v_u * 7.0 - flow * 0.9 + v_layer * 3.2) * 0.20;
	vec2 n_uv = vec2(v_u * 4.0 - flow, wave_v * 4.0 + v_layer * 2.3);
	float n = fbm(n_uv);
	float n_fine = fbm(n_uv * 2.6 + vec2(-flow * 0.90, 3.7));

	// Ausgefranste Seitenraender & sauber auslaufende Zungenspitzen (keine harte Mesh-Kante am Ziel)
	float edge_dist = abs(wave_v + (n - 0.5) * 0.26);
	float tongue_reach = 0.50 + 0.52 * n + 0.26 * n_fine;
	float lateral = 1.0 - smoothstep(tongue_reach * 0.30, tongue_reach, edge_dist);
	float tip_lick = 1.0 - smoothstep(0.36 + 0.44 * n + 0.16 * n_fine, 0.96, v_u);
	float base_soft = smoothstep(0.0, 0.025, v_u);

	float shape = lateral * tip_lick * base_soft * front_mask * back_mask * fade_out;
	// Kraeftigere FBM-Taeler erhalten feurige Tiefe & Durchsicht statt glatter Flaeche
	float raw_wisp = n * 0.60 + n_fine * 0.40 + (1.0 - clamp(edge_dist, 0.0, 1.0)) * 0.18;
	float wisps = smoothstep(0.34, 0.86, raw_wisp);
	float density = shape * wisps;

	// Glut statt Milch: bewegter Goldkern nur tief im Inneren nahe der Hand (kein gerader Strich!),
	// glutoranger Mantel als Kegelvolumen, tiefroter Saum an Zungenraendern, Spitzen & dunkleren FBM-Taelern.
	float core_dist = abs(wave_v + (n - 0.5) * 0.38);
	float core_zone = 1.0 - smoothstep(kern_breite * 0.28, kern_breite, core_dist);
	float core_along = 1.0 - smoothstep(0.06, 0.68, v_u);
	float core_layer = 1.0 - v_layer * 0.85;
	float kern = core_zone * core_along * core_layer * shape * smoothstep(0.30, 0.78, n * 0.62 + n_fine * 0.38 + 0.14);

	float edge_ratio = edge_dist / max(tongue_reach, 0.0001);
	float valley_red = (1.0 - wisps) * 0.65;
	float saum = clamp(
		smoothstep(saum_ab, 1.0, edge_ratio)
		+ smoothstep(0.36, 0.92, v_u) * 0.68
		+ v_layer * 0.36
		+ valley_red,
		0.0,
		1.0
	);
	vec3 col = mix(farbe_mantel, farbe_saum, clamp(saum + (0.48 - n) * 0.55, 0.0, 1.0));
	col = mix(col, farbe_kern, kern * (0.76 + 0.24 * n_fine));

	// Innere Schichten dichter, aeussere luftiger (da das Kegel-Mesh innen -> aussen gezeichnet wird)
	float layer_alpha = mix(0.44, 0.22, v_layer);
	float alpha = clamp(density * layer_alpha * 1.48 * staerke + kern * kern_deckung, 0.0, 0.92);

	// deckung 0 = rein aufhellend (wie frueher blend_add), 1 = deckend: so bleibt die Glutfarbe auch vor hellem Grund satt
	ALBEDO = col * alpha;
	ALPHA = alpha * deckung;
}
