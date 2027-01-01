shader_type canvas_item;

// Sinar cahaya miring dari atas layar. Lembut, bergerak pelan, memudar ke bawah.
uniform float strength : hint_range(0.0, 1.0) = 0.2;
uniform float slant = 0.35;

float hash(float x) {
	return fract(sin(x * 91.7) * 437.5);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float x = uv.x + uv.y * slant;
	float beams = 0.0;
	for (int i = 0; i < 5; i++) {
		float fi = float(i);
		float c = fract(x * 2.0 + hash(fi) * 3.0 + TIME * 0.01 * (fi + 1.0));
		float w = 0.04 + hash(fi + 7.0) * 0.05;
		beams += smoothstep(w, 0.0, abs(c - 0.5)) * (0.4 + hash(fi + 3.0) * 0.6);
	}
	float fade = smoothstep(0.0, 0.9, uv.y) * (1.0 - smoothstep(0.85, 1.0, uv.y));
	COLOR = vec4(1.0, 0.93, 0.72, clamp(beams, 0.0, 1.0) * fade * strength);
}
