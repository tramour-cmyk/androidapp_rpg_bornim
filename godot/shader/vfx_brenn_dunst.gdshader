shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

// Brennend (BURN) — dezenter Russ-/Asch-Bodenschatten mit warmem Glutrest (0 OmniLight3D, 0 Ringkante).
uniform float fade = 1.0;
uniform float intensity = 0.78;
uniform vec3 color_outer : source_color = vec3(0.06, 0.045, 0.035);
uniform vec3 color_inner : source_color = vec3(0.42, 0.13, 0.03);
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

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = length(d);
	if (r > 1.0) discard;
	float t = TIME * 1.1 + seed_offset;
	float n = 0.62 * noise2(d * 2.6 + vec2(t * 0.3, -t * 0.25)) + 0.38 * noise2(d * 5.1 - vec2(t * 0.4, seed_offset));
	float rw = r + (n - 0.5) * 0.48;
	float body = exp(-rw * rw * 2.8) * (1.0 - smoothstep(0.42, 0.96, rw));
	float flick = 0.80 + 0.20 * sin(TIME * 9.7 + seed_offset * 3.1);
	float alpha = clamp(body * (0.48 + 0.52 * n) * intensity * flick * fade, 0.0, 0.56);
	if (alpha < 0.004) discard;
	float ember = smoothstep(0.32, 0.78, (1.0 - r) * 0.65 + n * 0.45);
	ALBEDO = mix(color_outer, color_inner, ember * 0.72);
	ALPHA = alpha;
}
