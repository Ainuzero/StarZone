shader_type canvas_item;
// 0 supergugus, 1 galaksi, 2 bintang, 3 planet
uniform int kind = 0;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 tint2 : source_color = vec4(1.0);
uniform float seed = 0.0;

float rnd(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rnd(i), rnd(i + vec2(1.0, 0.0)), f.x), mix(rnd(i + vec2(0.0, 1.0)), rnd(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { return noise(p) * 0.55 + noise(p * 2.1) * 0.3 + noise(p * 4.3) * 0.15; }

void fragment() {
	vec2 uv = (floor(UV * 96.0) + 0.5) / 96.0;
	vec2 p = (uv - 0.5) * 2.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	vec4 c = vec4(0.0);
	if (kind == 0) {
		float cloud = fbm(p * 3.0 + seed) * smoothstep(1.0, 0.1, r);
		float dots = step(0.93, rnd(floor(p * 18.0) + seed)) * step(r, 0.85);
		c = vec4(mix(tint.rgb, tint2.rgb, fbm(p * 2.0 - seed)) + vec3(dots), clamp(cloud * 1.5 + dots, 0.0, 1.0));
	} else if (kind == 1) {
		float arm = 0.5 + 0.5 * cos(a * 2.0 - r * 10.0 + seed + TIME * 0.3);
		float v = smoothstep(1.0, 0.15, r) * (0.25 + arm * fbm(p * 5.0 + seed) * 1.4);
		float core = exp(-r * r * 22.0);
		c = vec4(mix(tint.rgb, vec3(1.0, 0.95, 0.8), core), clamp(v + core, 0.0, 1.0));
	} else if (kind == 2) {
		float g = fbm(p * 6.0 + seed + TIME * 0.15);
		if (r < 0.6) {
			c = vec4(mix(tint.rgb, tint2.rgb, smoothstep(0.35, 0.7, g)), 1.0);
		} else {
			c = vec4(tint.rgb, pow(clamp(1.0 - (r - 0.6) / 0.4, 0.0, 1.0), 2.0) * (0.5 + g * 0.5));
		}
	} else {
		if (r < 0.8) {
			vec2 q = p / 0.8;
			float z = sqrt(max(1.0 - dot(q, q), 0.0));
			float n = fbm(q / (z + 0.6) * 3.0 + seed);
			vec3 col = mix(tint.rgb, tint2.rgb, smoothstep(0.45, 0.6, n));
			float light = clamp(dot(vec3(q, z), normalize(vec3(-0.5, -0.6, 0.62))), 0.0, 1.0);
			c = vec4(col * (0.35 + light * 0.8), 1.0);
		} else {
			c = vec4(mix(tint.rgb, vec3(0.7, 0.85, 1.0), 0.6), clamp(1.0 - (r - 0.8) / 0.18, 0.0, 1.0) * 0.6);
		}
	}
	COLOR = c;
}
