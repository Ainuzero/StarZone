shader_type canvas_item;

// Penataan warna HD-2.5D: vignette di tepi layar dan tint senja ungu di bagian atas.
uniform float dusk : hint_range(0.0, 1.0) = 0.0;
uniform float vignette : hint_range(0.0, 1.0) = 0.4;

void fragment() {
	vec2 d = (SCREEN_UV - vec2(0.5)) * vec2(1.2, 1.0);
	float v = smoothstep(0.35, 0.75, length(d));
	vec3 tint = mix(vec3(0.20, 0.12, 0.35), vec3(0.05, 0.03, 0.12), SCREEN_UV.y);
	float alpha = clamp(dusk * 0.22 * (1.0 - SCREEN_UV.y * 0.5) + v * vignette, 0.0, 0.85);
	COLOR = vec4(tint, alpha);
}
