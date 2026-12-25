shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

uniform float progress = 0.5;       // 0..1 ueber Zauberdauer
uniform float arrive_share = 0.22;  // Front erreicht Ziel bei 0.22
uniform float seed_offset = 0.0;
// Alle folgenden Werte kommen aus regeln/vfx_zauber.json (rays.zeitverlauf und rays.shader), gesetzt in kampf/vfx_zauber.gd
uniform float tail_start;
uniform float tail_len;
uniform float fade_start;
uniform vec3 farbe_kern;
uniform vec3 farbe_mantel;
uniform vec3 farbe_saum;
uniform float kern_breite;
uniform float kern_deckung;
uniform float saum_ab;
uniform float staerke;
uniform float deckung;

varying float v_u;
varying float v_v;
varying float v_layer;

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
	v_v = UV.y * 2.0 - 1.0; // -1 .. +1 quer zum Strahl
	v_layer = COLOR.r;

	// Organisches Flackern + leichter thermischer Auftrieb entlang des Strahls (am Hand-Ansatz fest verankert)
	float env = smoothstep(0.0, 0.10, v_u) * (1.0 - smoothstep(0.90, 1.0, v_u) * 0.35);
	float t = TIME * 16.0 + v_layer * 4.7 + seed_offset;
	float lift = pow(v_u, 1.35) * 0.11 * (0.25 + 0.75 * v_layer);
	float flutter_y = sin(v_u * 10.5 - t + v_v * 3.4) * 0.048 + sin(v_u * 21.0 - t * 1.4) * 0.020;
	float flutter_z = cos(v_u * 8.5 - t * 1.15 + v_layer * 2.5) * 0.042;
	VERTEX.y += lift + flutter_y * env;
	VERTEX.z += flutter_z * env;
}

void fragment() {
	float front = clamp(progress / max(arrive_share, 0.01), 0.0, 1.0);
	float tail = clamp((progress - tail_start) / max(tail_len, 0.0001), 0.0, 1.0);

	// Schneller gerichteter Glut-Fluss + kraeftigere geschwungene FBM-Feuerzungen
	float flow = TIME * 8.2 + v_layer * 2.3 + seed_offset;
	float wave_v = v_v + sin(v_u * 9.5 - flow * 1.15 + v_layer * 3.4) * 0.30 * smoothstep(0.0, 0.05, v_u);
	vec2 n_uv = vec2(v_u * 5.6 - flow, wave_v * 3.9 + v_layer * 2.7);
	float n = fbm(n_uv);
	float n_fine = fbm(n_uv * 2.6 + vec2(-flow * 1.05, 4.1));

	// Ausgefranste Front- & Schweifspitzen statt gerader Schnittkanten
	float head_mask = 1.0 - smoothstep(front - 0.16 + (n - 0.5) * 0.14, front + 0.03 + (n - 0.5) * 0.16, v_u);
	float tail_mask = smoothstep(tail - 0.10 - (n - 0.5) * 0.12, tail + 0.08 + (n - 0.5) * 0.14, v_u);

	// Ausgefranste Zungenkontur, direkt am Handknochen entspringend
	float edge_dist = abs(wave_v + (n - 0.5) * 0.34);
	float tongue_reach = mix(0.56, 0.38, v_layer) + 0.60 * n + 0.30 * n_fine;
	float lateral = 1.0 - smoothstep(tongue_reach * 0.24, tongue_reach, edge_dist);
	float base_soft = smoothstep(0.0, 0.008, v_u);
	float tip_soft = 1.0 - smoothstep(0.92, 1.0, v_u) * 0.15;

	float fade_out = 1.0 - smoothstep(fade_start, 1.0, progress);
	float shape = lateral * base_soft * tip_soft * head_mask * tail_mask * fade_out;
	float wisps = smoothstep(0.28, 0.82, n * 0.58 + n_fine * 0.42 + (1.0 - edge_dist) * 0.20);
	float density = shape * wisps;

	// Glut statt Milch: heller Kern nur in der Mitte des Bands, kraeftiger Mantel, roter Saum an der ausgefransten Kante
	float kern = (1.0 - smoothstep(kern_breite * 0.35, kern_breite, edge_dist)) * shape;
	float saum = smoothstep(saum_ab, 1.0, edge_dist / max(tongue_reach, 0.0001));
	vec3 col = mix(farbe_mantel, farbe_saum, clamp(saum + (0.5 - n) * 0.5, 0.0, 1.0));
	col = mix(col, farbe_kern, kern * (0.7 + 0.3 * n_fine));

	float layer_alpha = mix(0.41, 0.23, v_layer);
	float alpha = clamp(density * layer_alpha * 1.28 * staerke + kern * kern_deckung, 0.0, 1.0);

	// deckung 0 = rein aufhellend (wie frueher blend_add), 1 = deckend: so bleibt die Glutfarbe auch vor hellem Grund satt
	ALBEDO = col * alpha;
	ALPHA = alpha * deckung;
}
