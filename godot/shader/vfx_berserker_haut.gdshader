shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_premul_alpha, fog_disabled;

// Berserkertrank — tiefe, gedaempfte Glut-Adern an Schultern/Brust (Mass Flammenfaecher-Glut, KEIN Neonrot!).
uniform float fade = 1.0;
uniform float staerke = 1.0;
uniform float norm_scale = 1.0;
uniform float body_h = 1.78;
uniform vec3 fig_origin = vec3(0.0);
uniform vec3 farbe_saum = vec3(0.20, 0.014, 0.004);  // tief verkohltes Dunkelrot
uniform vec3 farbe_glut = vec3(0.74, 0.125, 0.014);  // tiefe Glut wie vfx_flammenfaecher
uniform vec3 farbe_kern = vec3(0.88, 0.39, 0.06);    // scharfer sparsamer Glutader-Kern

varying vec3 v_loc;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(
			mix(hash31(i + vec3(0,0,0)), hash31(i + vec3(1,0,0)), f.x),
			mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x),
			f.y
		),
		mix(
			mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
			mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x),
			f.y
		),
		f.z
	);
}

float fbm3(vec3 p) {
	return 0.56 * noise3(p) + 0.29 * noise3(p * 2.13 + vec3(3.1, 1.7, 5.2)) + 0.15 * noise3(p * 4.21 + vec3(6.3, 2.9, 1.1));
}

void vertex() {
	VERTEX += NORMAL * (0.004 * fade);
	v_loc = VERTEX * norm_scale;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float rim = pow(1.0 - abs(dot(n, v)), 1.65);

	float h_world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y - fig_origin.y;
	float h_norm = clamp(h_world / max(body_h, 0.3), 0.0, 1.2);
	// Streng auf Schultern, Brust & Oberarme beschraenkt (0.50..0.94 — Rock/Beine & Scheitel frei!)
	float chest_mask = smoothstep(0.49, 0.62, h_norm) * (1.0 - smoothstep(0.85, 0.95, h_norm));

	// Scharfe, duenne, dunkelglut-pulsierende Adern (kein breiter Pfirsich-Fleck!)
	float pulse = 0.74 + 0.26 * pow(0.5 + 0.5 * sin(TIME * 4.6 + h_norm * 2.2), 1.6);
	vec3 p = v_loc * 11.2 + vec3(0.0, -TIME * 0.20, 0.0);
	float r1 = 1.0 - abs(fbm3(p) * 2.0 - 1.0);
	float r2 = 1.0 - abs(fbm3(p * 1.9 + vec3(4.2, 2.1, -1.3)) * 2.0 - 1.0);
	float vein = pow(max(r1 * 0.58 + r2 * 0.42, 0.0), 6.2);
	float ember_edge = smoothstep(0.62, 0.94, r1) * rim * 0.72;

	float intensity = (vein * 2.10 + ember_edge * 0.78) * chest_mask * pulse * staerke * fade;
	float alpha = clamp(intensity * 0.92, 0.0, 0.84);
	if (alpha < 0.008) discard;

	vec3 col = mix(farbe_saum, farbe_glut, smoothstep(0.14, 0.64, vein + ember_edge * 0.42));
	col = mix(col, farbe_kern, smoothstep(0.68, 0.96, vein) * 0.82);
	ALBEDO = col * alpha;
	ALPHA = alpha;
}
