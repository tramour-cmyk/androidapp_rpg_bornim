shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Blutend (BLEED) — dezenter, stark zerfaserter dunkler Bodenschleier / angetrocknete Eisenrot-Lache.
// Keine glänzende Pfütze, keine harte Ovalkante, 100 % matt.
uniform float fade = 1.0;
uniform float spread = 1.0;
uniform float intensity = 1.0;
uniform vec3 color_outer : source_color = vec3(0.06, 0.010, 0.010);
uniform vec3 color_inner : source_color = vec3(0.28, 0.024, 0.020);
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
	return 0.54 * noise2(p) + 0.30 * noise2(p * 2.13 + vec2(3.7, 1.9)) + 0.16 * noise2(p * 4.41 + vec2(7.1, 4.3));
}

void fragment() {
	vec2 d = (UV * 2.0 - 1.0) / max(spread, 0.25);
	float r = length(d);
	if (r > 1.0) discard;

	float n = fbm(d * 2.4 + vec2(seed_offset, seed_offset * 0.7));
	float n2 = fbm(d * 4.8 + vec2(-seed_offset * 0.5, TIME * 0.08));
	float rw = r + (n - 0.5) * 0.58 + (n2 - 0.5) * 0.20;

	float stain = (1.0 - smoothstep(0.24, 0.88, rw)) * smoothstep(0.18, 0.74, n * 0.62 + n2 * 0.38 + (1.0 - r) * 0.25);
	float alpha = clamp(stain * 0.84 * intensity * fade, 0.0, 0.78);
	if (alpha < 0.005) discard;

	float core = smoothstep(0.32, 0.78, (1.0 - rw) * 0.7 + n * 0.35);
	ALBEDO = mix(color_outer, color_inner, core);
	ALPHA = alpha;
}
