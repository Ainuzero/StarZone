shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
void fragment() {
	vec2 uv = SCREEN_UV;
	float tilt = smoothstep(0.28, 0.5, abs(uv.y - 0.52));
	vec3 c = textureLod(screen_tex, uv, tilt * 1.6).rgb;
	vec3 glow = textureLod(screen_tex, uv, 3.5).rgb;
	c += max(glow - vec3(0.45), vec3(0.0)) * 0.6;
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.25);
	float v = smoothstep(0.85, 0.3, distance(uv, vec2(0.5)));
	COLOR = vec4(c * mix(0.55, 1.0, v), 1.0);
}
