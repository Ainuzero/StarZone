shader_type canvas_item;

// Kabut atmosfer HD-2.5D: lembut, bergerak lambat, menebal saat malam.
// Memakai SCREEN_UV: UV pada ColorRect tidak berisi koordinat layar.
uniform float night : hint_range(0.0, 1.0) = 0.0;
uniform vec4 fog_color : source_color = vec4(0.45, 0.60, 0.78, 0.10);
uniform float wave_speed = 0.02;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv = SCREEN_UV * vec2(4.0, 2.25);
	float t = TIME * wave_speed;
	float n = noise(uv + vec2(t, t * 0.4)) * 0.6 + noise(uv * 2.0 - vec2(t * 0.7, 0.0)) * 0.4;
	// Kabut lebih pekat dekat tepi bawah layar (kesan kedalaman)
	float depth = smoothstep(0.25, 1.0, SCREEN_UV.y);
	float density = (0.09 + night * 0.20) * (0.55 + n * 0.8) * (0.55 + depth * 0.6);
	vec3 c = mix(fog_color.rgb, vec3(0.16, 0.20, 0.32), night);
	COLOR = vec4(c, density);
}
