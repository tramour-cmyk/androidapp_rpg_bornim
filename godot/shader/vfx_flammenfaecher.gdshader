shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;

uniform float progress = 0.5;       // 0..1 ueber Zauberdauer (ca. 0.9 s)
uniform float arrive_share = 0.22;  // Kegel steht voll bei 0.22
uniform float flame_end = 0.72;     // Kegel loest sich ab ~0.42 von den Haenden her auf

varying float v_u;      // 0 = Haende, 1 = Kegel-Ende
varying float v_v;      // -1 .. +1 quer zur Faecherbreite
varying float v_layer;  // 0 = innerer Kern, 1 = aeussere Zungen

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

	// Flammen steigen leicht nach vorn-oben auf (bleiben am Goblin-Ziel statt drueberweg)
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

	// Organisch geschwungene Flammenzungen statt glatter Streifen
	float flow = TIME * 4.4 + v_layer * 2.1;
	float wave_v = v_v + sin(v_u * 7.0 - flow * 0.9 + v_layer * 3.2) * 0.18;
	vec2 n_uv = vec2(v_u * 3.6 - flow, wave_v * 3.8 + v_layer * 2.3);
	float n = fbm(n_uv);
	float n_fine = fbm(n_uv * 2.5 + vec2(-flow * 0.85, 3.7));

	// Schmale Zungen-Konturen am Seitenrand & an der Flammenspitze
	float edge_dist = abs(wave_v);
	float tongue_reach = 0.52 + 0.54 * n + 0.24 * n_fine;
	float lateral = 1.0 - smoothstep(tongue_reach * 0.35, tongue_reach, edge_dist);
	float tip_lick = 1.0 - smoothstep(0.54 + 0.42 * n, 1.0, v_u);
	float base_soft = smoothstep(0.0, 0.025, v_u);

	float shape = lateral * tip_lick * base_soft * front_mask * back_mask * fade_out;
	float wisps = smoothstep(0.26, 0.78, n * 0.65 + n_fine * 0.35 + (1.0 - edge_dist) * 0.22);
	float density = shape * wisps;

	// Satte Bornim-Glut: weniger Weiss nahe Hand, viel Feuerorange & dunkles Glutrot aussen
	float heat = clamp((1.0 - v_u * 0.78) * (1.0 - edge_dist * 0.68) * (1.0 - v_layer * 0.48) + (n - 0.46) * 0.48, 0.0, 1.0);
	vec3 c_hot = vec3(1.0, 0.84, 0.38) * 1.08;
	vec3 c_mid = vec3(1.0, 0.38, 0.06) * 0.98;
	vec3 c_tip = vec3(0.75, 0.12, 0.02) * 0.84;

	vec3 col = mix(c_tip, c_mid, smoothstep(0.14, 0.52, heat));
	col = mix(col, c_hot, smoothstep(0.60, 0.94, heat));

	float layer_alpha = mix(0.44, 0.25, v_layer);
	float alpha = clamp(density * layer_alpha * 1.38, 0.0, 1.0);

	ALBEDO = col * alpha;
	ALPHA = alpha;
}
