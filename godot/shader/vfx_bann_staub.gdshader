shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

// Bannschild — spaerliche feine Gold-/Bernstein-Staubkoerner, ruhig aufsteigend (keine Comic-Sterne!).
uniform float fade = 1.0;
uniform float deckung = 0.88;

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
	float core = exp(-r * r * 5.2) * (1.0 - smoothstep(0.45, 1.0, r));
	float alpha = core * COLOR.a * fade * deckung;
	if (alpha < 0.006) discard;
	ALBEDO = COLOR.rgb * alpha;
	ALPHA = alpha;
}
