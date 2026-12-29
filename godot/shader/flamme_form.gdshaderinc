// Form der Flamme (Tropfen, Züngeln): flamme.gdshader leuchtet damit, flamme_deckung.gdshader dunkelt dahinter ab, beide im selben Takt
uniform float glanz = 0.0;
uniform float hoehe = 0.22;          // Kegelhoehe (CylinderMesh, Mitte im Ursprung)
uniform float saat = 0.0;
varying float h;
void vertex() {
	if (glanz > 0.5) {
		// Billboard: Flaeche zur Kamera, Groesse aus der Modellmatrix
		float s = length(MODEL_MATRIX[0].xyz);
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
		VERTEX *= s;
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	} else {
		h = clamp(VERTEX.y / hoehe + 0.5, 0.0, 1.0);
		float t = TIME * 9.0 + saat;
		// Tropfen: breiteste Stelle bei einem Drittel, nach oben spitz ausgezogen
		VERTEX.xz *= mix(1.0, 0.08, smoothstep(0.35, 1.0, h));
		VERTEX.y += 0.25 * hoehe * smoothstep(0.5, 1.0, h);
		// Zuengeln: oben stark, unten ruhig; zwei Wellen gegeneinander
		VERTEX.x += h * h * 0.025 * (sin(t + h * 7.0) + 0.6 * sin(t * 1.7 - h * 11.0));
		VERTEX.z += h * h * 0.02 * sin(t * 1.3 + h * 5.0 + 1.7);
		VERTEX.y *= 1.0 + 0.18 * sin(t * 1.9) * sin(t * 0.7);
		// Rand wellig: drei Lappen wandern um die Flamme, oben am staerksten
		float ang = atan(VERTEX.z, VERTEX.x);
		VERTEX.xz *= 1.0 + 0.35 * h * sin(3.0 * ang + t * 1.4);
	}
}
