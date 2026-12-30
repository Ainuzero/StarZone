extends Node2D
## Awan dan atmosfer yang muncul saat kamera planet menjauh.

const HAZE := """
shader_type canvas_item;
uniform float t = 0.0;
uniform float aspect = 1.78;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float r = length(p);
	float radius = mix(1.6, 0.49, smoothstep(0.55, 1.0, t));
	vec3 sky = vec3(0.45, 0.70, 1.0);
	float space = smoothstep(radius - 0.004, radius + 0.004, r);
	float rim = smoothstep(radius - 0.16, radius, r) * (1.0 - space);
	float glow = exp(-max(r - radius, 0.0) * 22.0) * space;
	vec3 col = mix(sky, vec3(0.02, 0.05, 0.10), space * (1.0 - glow));
	float a = max(space, t * 0.16 + rim * 0.75 * smoothstep(0.5, 0.9, t));
	COLOR = vec4(col, a);
}
"""

var camera: ZoomCamera
var _layers: Array[Sprite2D] = []
var _haze := ColorRect.new()
var _time := 0.0

func _ready() -> void:
	z_index = 200
	for scale_factor in [3.0, 5.0]:
		var s := Sprite2D.new()
		s.texture = preload("res://assets/env/clouds.png")
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, 9000.0 / scale_factor, 8000.0 / scale_factor)
		s.scale = Vector2.ONE * scale_factor
		s.position = Vector2(640, 480)
		add_child(s)
		_layers.append(s)
	var canvas := CanvasLayer.new()
	canvas.layer = 1
	add_child(canvas)
	_haze.set_anchors_preset(Control.PRESET_FULL_RECT)
	_haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = HAZE
	var material_ := ShaderMaterial.new()
	material_.shader = shader
	_haze.material = material_
	canvas.add_child(_haze)

func _process(delta: float) -> void:
	_time += delta
	var t := camera.altitude()
	for i in _layers.size():
		var s := _layers[i]
		s.region_rect.position = Vector2(_time * (7.0 + 5.0 * i), _time * 2.0 + 170.0 * i)
		s.modulate.a = smoothstep(0.3 + 0.2 * i, 0.75 + 0.2 * i, t) * (0.9 - 0.3 * i)
	var v := get_viewport_rect().size
	var m := _haze.material as ShaderMaterial
	m.set_shader_parameter("t", t)
	m.set_shader_parameter("aspect", v.x / v.y)
