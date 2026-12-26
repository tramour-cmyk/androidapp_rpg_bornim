shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Verlangsamt (SLOW) — schwerer, zaeher, tiefschiefer-/rauchgrauer Bodennebel um Fuesse & Pfoten.
// KEIN helles Eisblau, KEINE Schneeflocken! Geringe Saettigung (< 0.12), wirkt bremsend/klebend.
uniform float fade = 1.0;
uniform float intensity = 1.0;
uniform float max_alpha = 0.88;
uniform vec3 color_outer : source_color = vec3(0.075, 0.082, 0.095);  // schweres Nass-Schiefergrau
uniform vec3 color_mid : source_color = vec3(0.19, 0.21, 0.235);      // dichter Rauch-Schiefer
uniform vec3 color_inner : source_color = vec3(0.36, 0.38, 0.40);     // gedaempftes Bleigrau (0 Cyan/Eisblau!)
uniform float seed_offset = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float fbm(vec2 p) {
	return 0.55 * noise2(p) + 0.30 * noise2(p * 2.13 + vec2(5.2, 1.3)) + 0.15 * noise2(p * 4.31 + vec2(2.7, 8.1));
}

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = length(d);
	if (r > 1.0) discard;

	// Sehr langsame, zaehe Bewegung — wirkt schwer und klebend
	float t = TIME * 0.18 + seed_offset;
	vec2 flow_uv = d * 2.1 + vec2(cos(t * 0.6) * 0.22 + seed_offset, sin(t * 0.5) * 0.18 - t * 0.25);
	float n = fbm(flow_uv);
	float n2 = fbm(d * 3.8 + vec2(-t * 0.20, t * 0.16 + seed_offset));

	float rw = r + (n - 0.5) * 0.52 + (n2 - 0.5) * 0.24;
	float body = exp(-rw * rw * 1.95) * (1.0 - smoothstep(0.46, 0.99, rw));
	float wisps = smoothstep(0.18, 0.72, n * 0.58 + n2 * 0.42 + (1.0 - r) * 0.28);

	float alpha = clamp(body * wisps * 0.92 * intensity * fade, 0.0, max_alpha);
	if (alpha < 0.004) discard;

	float ridge = smoothstep(0.28, 0.78, n * 0.62 + n2 * 0.38);
	vec3 col = mix(color_outer, color_mid, ridge);
	col = mix(col, color_inner, smoothstep(0.56, 0.92, ridge) * (1.0 - smoothstep(0.25, 0.92, rw)) * 0.78);
	ALBEDO = col;
	ALPHA = alpha;
}
