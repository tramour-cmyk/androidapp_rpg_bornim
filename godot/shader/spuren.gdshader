// W4 Spuren (Quelle 10.12., skripte/wetter.gd): Fußabdruck und Blutlache flach auf dem Boden, je Spur ein Viereck einer MultiMesh.
// INSTANCE_CUSTOM: r Art (0 Fuß, 1 Blut), g Deckung, b wie trocken das Blut ist (0 frisch, 1 alt), a Form (0..1).
// Multipliziert den Boden darunter (Farbe 1 = unverändert): Schlamm und Blut dunkeln ihn nur ab, im Licht wie im Dunkel, nie heller
// als er (Signatur), kein Glanz; frisch und nass dunkler, verblassend heller.
shader_type spatial;
render_mode blend_mul, unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec4 fuss_farbe : source_color = vec4(0.16, 0.12, 0.08, 1.0);
uniform vec4 blut_frisch : source_color = vec4(0.32, 0.02, 0.02, 1.0);
uniform vec4 blut_alt : source_color = vec4(0.2, 0.08, 0.05, 1.0);

varying vec4 d;

void vertex() {
	d = INSTANCE_CUSTOM;
}

float ellipse(vec2 q, vec2 c, vec2 r, float weich) {
	return 1.0 - smoothstep(1.0 - weich, 1.0, length((q - c) / r));
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;   // x quer, y längs (Spitze bei -1, Ferse bei +1)
	float a;
	vec3 farbe;
	if (d.r < 0.5) {
		// Stiefel: Ballen und Sohle, abgesetzte Ferse, Querrillen; innen tiefer (dunkler) als am Rand
		float sohle = ellipse(q, vec2(0.04, -0.3), vec2(0.8, 0.66), 0.25);
		float ferse = ellipse(q, vec2(0.0, 0.66), vec2(0.62, 0.3), 0.3);
		float rille = 0.72 + 0.28 * smoothstep(0.35, 0.65, abs(fract(q.y * 4.5) * 2.0 - 1.0));
		a = max(sohle * rille, ferse);
		farbe = fuss_farbe.rgb;
	} else {
		// Lache: unregelmäßiger Rand nach der Form, ein paar Tropfen daneben; frisch dunkelrot, trocknet braun
		float r = length(q);
		float w = atan(q.y, q.x);
		float s = d.a * 6.2832;
		float rand = 0.62 + 0.1 * sin(w * 3.0 + s) + 0.07 * sin(w * 5.0 + s * 2.3) + 0.04 * sin(w * 11.0 + s * 4.1);
		a = 1.0 - smoothstep(rand - 0.06, rand, r);
		for (int i = 0; i < 4; i++) {
			float wi = s + float(i) * 1.9;
			vec2 c = vec2(cos(wi), sin(wi)) * (0.72 + 0.08 * float(i));
			a = max(a, ellipse(q, c, vec2(0.07 + 0.02 * float(i % 2)), 0.4));
		}
		a *= 0.95 + 0.05 * smoothstep(rand, 0.0, r);   // Chef 10.12., 20:07 („eher orange“): innen fast deckend, sonst schimmert brauner Weg durch
		farbe = mix(blut_frisch.rgb, blut_alt.rgb, d.b);
	}
	ALBEDO = mix(vec3(1.0), farbe, clamp(a * d.g, 0.0, 1.0));
	ALPHA = 1.0;
}
