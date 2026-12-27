shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

// Brennend (BURN) — kleine, sparliche gedaempfte Glutfunken, abgeleitet von vfx_funken_v2.gdshader.
uniform float brightness = 1.18;
uniform float deckung = 0.84;
uniform float fade = 1.0;

void vertex() {
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * sx,
		INV_VIEW_MATRIX[1] * sy,
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = length(d);
	if (r > 1.0) discard;
	float soft = exp(-r * r * 5.2) * (1.0 - smoothstep(0.62, 1.0, r));
	float hot = exp(-r * r * 14.0);
	vec3 col = mix(COLOR.rgb, vec3(0.95, 0.74, 0.34), hot * 0.65);
	float a = soft * COLOR.a * fade;
	if (a < 0.005) discard;
	ALBEDO = col * brightness * a;
	ALPHA = a * deckung;
}
