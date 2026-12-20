shader_type spatial;
render_mode cull_disabled, diffuse_toon, specular_disabled;

// Einfach austauschbare Stoff-Textur (1 PNG tauschen = neuer Look/Farbe!)
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
// Optionaler Farb-Multiplikator zum schnellen Umfaerben ohne neue Bilddatei
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// Bornim Kurz-Signatur: Tuschelinie auf Lichtseite duenn, auf Schattenseite kraeftig
uniform vec4 ink_color : source_color = vec4(0.025, 0.028, 0.042, 1.0);
uniform vec4 cold_shadow : source_color = vec4(0.055, 0.070, 0.115, 1.0);
uniform float rim_light_width : hint_range(0.05, 0.45) = 0.16;
uniform float rim_shadow_width : hint_range(0.15, 0.65) = 0.36;

void fragment() {
	vec3 tex_col = texture(albedo_tex, UV).rgb * tint.rgb;
	ALBEDO = tex_col;
	ROUGHNESS = 1.0;   // Wolle & Leder: 100 % matt (nur Gold/Feuer/Magie glaenzen!)
	METALLIC = 0.0;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(-0.08, 0.22, ndl);
	float att = clamp(ATTENUATION, 0.0, 1.0);
	float light_amt = lit * att;

	// Gestuftes Tusche-Licht: warm aus sichtbarer Quelle, kaltes Blauschwarz im Schatten
	vec3 warm_contrib = ALBEDO * LIGHT_COLOR * light_amt * 1.15;
	vec3 shadow_contrib = mix(cold_shadow.rgb, ALBEDO * 0.42, 0.65) * (1.0 - light_amt);

	// Mitgezeichnete Tuschelinie: Lichtseite duenn, Schattenseite kraeftig
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim_w = mix(rim_shadow_width, rim_light_width, light_amt);
	float edge = 1.0 - smoothstep(rim_w * 0.45, rim_w, ndv);

	vec3 final_col = mix(shadow_contrib + warm_contrib, ink_color.rgb, edge * mix(0.92, 0.55, light_amt));
	DIFFUSE_LIGHT += final_col;
}
