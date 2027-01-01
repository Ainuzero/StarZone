shader_type canvas_item;
// Riak air: pita cahaya bergerak pelan pada ubin air dan laut dalam.
// Atlas medan 16x117 ubin; satu siklus pita = beberapa ubin.
uniform float strength = 0.08;
uniform float speed = 1.6;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 t = vec2(UV.x * 16.0, UV.y * 117.0);
	float w = sin(t.x * 2.4 + t.y * 3.1 + TIME * speed) * 0.6
		+ sin(t.x * -1.3 + t.y * 4.7 - TIME * speed * 0.7) * 0.4;
	float k = 1.0 + w * strength;
	c.rgb = c.rgb * k + vec3(0.05, 0.09, 0.10) * max(w, 0.0);
	COLOR = c;
}
