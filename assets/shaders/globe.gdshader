shader_type canvas_item;
// Bola planet pixel-art: tekstur ekuirektangular, awan berputar, batas siang-malam, rim Fresnel.
uniform sampler2D surface : filter_nearest, repeat_enable;
uniform sampler2D clouds : filter_linear, repeat_enable;
uniform vec2 center;        // x = bujur (radian), y = lintang layar (positif = selatan)
uniform float aspect = 1.78;
uniform float radius = 0.38;
uniform float fade = 0.0;
uniform vec3 air : source_color = vec3(0.45, 0.7, 1.0);

float star(vec2 p) { return step(0.996, fract(sin(dot(floor(p), vec2(12.9898, 78.233))) * 43758.5453)); }

void fragment() {
	vec2 uv = (floor(UV * vec2(aspect, 1.0) * 220.0) + 0.5) / 220.0;  // piksel besar
	vec2 p = (uv - vec2(aspect, 1.0) * 0.5) / radius;
	p.y = -p.y;
	float r = length(p);
	vec3 col = vec3(0.02, 0.03, 0.08) + vec3(star(uv * 220.0));
	vec3 sun = normalize(vec3(cos(TIME * 0.05) * 0.8, 0.35, 0.55 + 0.3 * sin(TIME * 0.05)));
	if (r < 1.0) {
		vec3 n = vec3(p, sqrt(1.0 - r * r));
		float tilt = -center.y;
		vec3 q = vec3(n.x, n.y * cos(tilt) + n.z * sin(tilt), -n.y * sin(tilt) + n.z * cos(tilt));
		float lat = asin(clamp(q.y, -1.0, 1.0));
		float lon = center.x + atan(q.x, q.z);
		vec2 st = vec2(fract(lon / TAU), 0.5 - lat / PI);
		col = texture(surface, st).rgb;
		float c = texture(clouds, st * vec2(3.0, 2.0) + vec2(TIME * 0.006, 0.0)).a;
		col = mix(col, vec3(0.96), smoothstep(0.25, 0.75, c) * 0.75);
		float day = smoothstep(-0.12, 0.28, dot(n, sun));
		col *= mix(0.16, 1.05, day);
		float fresnel = pow(1.0 - n.z, 2.5);
		col = mix(col, air, fresnel * (0.25 + 0.65 * day));
	} else {
		float glow = exp(-(r - 1.0) * 14.0);
		vec3 side = vec3(p / r, 0.25);
		col = mix(col, air, glow * (0.25 + 0.6 * smoothstep(-0.3, 0.6, dot(normalize(side), sun))));
	}
	COLOR = vec4(col, fade);
}
