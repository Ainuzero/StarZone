extends "res://scripts/camera/hd2d_view.gd"
## Revisi: tanpa langit/latar, filter sinematik, pod berdiri seperti roket, isi rumah bersih.
const Pod := preload("res://scripts/pod/pod.gd")
const SPAN := 2048.0

# Tanah diteruskan sampai atas layar; bagian yang belum dimuat diisi dari petak terdekat.
const FILL := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_linear;
void fragment() {
	vec4 c = texture(tex, UV);
	for (int i = 1; i <= 4; i++) {
		if (c.a < 0.5) { c = texture(tex, UV + vec2(0.0, 0.11 * float(i))); }
	}
	if (c.a < 0.5) { c = texture(tex, mix(UV, vec2(0.5, 0.62), 0.6)); }
	if (c.a < 0.5) { discard; }
	ALBEDO = c.rgb;
}
"""

const CINE := """
shader_type canvas_item;
uniform vec4 room;
uniform float inside;
void fragment() {
	vec2 unit = TEXTURE_PIXEL_SIZE / (TEXTURE_PIXEL_SIZE.y * 720.0);
	vec2 d = max(max(room.xy - UV, UV - room.zw), vec2(0.0));
	float outside = smoothstep(0.0, 0.05, length(d)) * inside;
	float tilt = smoothstep(0.16, 0.48, abs(UV.y - 0.57)) * (1.0 - inside);
	float blur = mix(tilt * 6.0, 9.0, outside);
	vec3 base = texture(TEXTURE, UV).rgb;
	vec3 soft = vec3(0.0);
	vec3 bloom = vec3(0.0);
	for (int i = 0; i < 20; i++) {
		float r = sqrt((float(i) + 0.5) / 20.0);
		float a = float(i) * 2.39996;
		vec2 o = vec2(cos(a), sin(a)) * r * unit;
		soft += texture(TEXTURE, UV + o * blur).rgb;
		bloom += max(texture(TEXTURE, UV + o * 22.0).rgb - vec3(0.60), vec3(0.0));
	}
	soft /= 20.0;
	vec3 around = (texture(TEXTURE, UV + vec2(unit.x, 0.0)).rgb + texture(TEXTURE, UV - vec2(unit.x, 0.0)).rgb
		+ texture(TEXTURE, UV + vec2(0.0, unit.y)).rgb + texture(TEXTURE, UV - vec2(0.0, unit.y)).rgb) * 0.25;
	vec3 c = mix(base + (base - around) * 0.55, soft, clamp(blur, 0.0, 1.0)) + bloom / 20.0 * vec3(1.9, 1.5, 1.1);
	// kabut hangat di kejauhan
	c = mix(c, vec3(0.86, 0.66, 0.52), (1.0 - smoothstep(0.0, 0.42, UV.y)) * 0.28 * (1.0 - inside));
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, 1.10);
	// bayangan kebiruan, sorotan jingga (gaya film)
	c *= mix(vec3(0.84, 0.96, 1.10), vec3(1.14, 1.02, 0.85), smoothstep(0.10, 0.70, l));
	// kurva S lembut dan hitam sedikit terangkat
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.35) * 0.97 + 0.018;
	float v = distance(UV * vec2(1.0, 0.9), vec2(0.5, 0.47));
	c *= 1.0 - smoothstep(0.30, 0.78, v) * 0.55;
	c += (fract(sin(dot(UV + fract(TIME), vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 0.022;
	c = mix(c, c * vec3(1.10, 1.03, 0.94), inside * (1.0 - outside));
	c = mix(c, c * vec3(0.20, 0.20, 0.30), outside);
	COLOR = vec4(c, 1.0);
}
"""

var _rocket := Node3D.new()
var _rocket_of := 0
var _env: Environment

func _shader(code: String, mat: ShaderMaterial) -> void:
	var used: String = code
	if code == GROUND:
		used = FILL
	elif code == POST:
		used = CINE
	super(used, mat)

func _build_backdrop() -> void:
	_root.add_child(_far)
	for i: int in 3:
		_far.add_child(Node3D.new())
	_root.add_child(_rocket)

func _build_env() -> void:
	super()
	for child: Node in _root.get_children():
		if child is WorldEnvironment:
			var env: Environment = (child as WorldEnvironment).environment
			_env = env
			env.background_mode = Environment.BG_COLOR
			env.background_color = Color(0.36, 0.34, 0.24)
			env.fog_light_color = Color(0.62, 0.50, 0.42)
			env.fog_depth_begin = 32.0
			env.fog_depth_end = 80.0

func _process(delta: float) -> void:
	super(delta)
	if not on or surface.player == null:
		return
	var c: Vector2 = surface.player.global_position
	# Saat dijauhkan, tanah dan kabut ikut membesar supaya tetap HD.
	var pull: float = clampf(ZoomCamera.NORMAL / surface.player.camera.zoom.x, 1.0, PULL_MAX)
	var span: float = SPAN * (1.0 if pull <= 1.0 else pull * 1.15)
	var centre: Vector2 = c + Vector2(0, -260 * pull)
	var k: float = GROUND_PX / span
	_env.fog_depth_begin = 32.0 * pull
	_env.fog_depth_end = 80.0 * pull
	_ground.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, Vector2(GROUND_PX, GROUND_PX) * 0.5 - centre * k)
	_plane.position = Vector3(centre.x / U, 0, centre.y / U)
	(_plane.mesh as PlaneMesh).size = Vector2(span, span) / U
	_sync_rocket()

## Pod dirakit ulang di viewport sendiri, diputar 90 derajat: moncong ke atas.
func _sync_rocket() -> void:
	if surface._pod == null:
		_rocket.visible = false
		return
	_rocket.visible = _inside == null
	var lander: Vector2 = surface.LANDER
	_rocket.position = Vector3(lander.x / U, 0, lander.y / U)
	var id: int = surface._pod.get_instance_id()
	if id == _rocket_of:
		return
	_rocket_of = id
	for child: Node in _rocket.get_children():
		child.queue_free()
	var built: Dictionary = Pod.build(Pod.current())
	var rect: Rect2 = built.rect
	var vp := SubViewport.new()
	vp.size = Vector2i(Vector2(rect.size.y, rect.size.x) * 1.1)
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_rocket.add_child(vp)
	var ship: Node2D = built.node
	ship.rotation = -PI / 2.0
	ship.position = Vector2(vp.size) * 0.5 - rect.get_center().rotated(-PI / 2.0)
	vp.add_child(ship)
	var unit: float = 240.0 / rect.size.x / U
	var body := _sprite(vp.get_texture())
	body.pixel_size = unit
	body.position = Vector3(0, rect.size.x * unit * 0.5 + 0.45, 0)
	_rocket.add_child(body)
	# landasan luncur dan penyangga
	_box(_rocket, Vector3(4.2, 0.18, 2.6), Vector3(0, 0.09, -0.2), Color(0.24, 0.23, 0.28))
	_box(_rocket, Vector3(3.4, 0.14, 2.0), Vector3(0, 0.25, -0.2), Color(0.38, 0.36, 0.40))
	for sx: float in [-1.5, 1.5]:
		_box(_rocket, Vector3(0.22, 1.9, 0.22), Vector3(sx, 1.1, -0.4), Color(0.55, 0.30, 0.18))
	_glow(_rocket, Vector3(0, 0.4, 0.8), 5.0, Color(1.0, 0.55, 0.22, 0.35), true)

func _collect(n: Node, out: Array) -> void:
	if n == surface._pod:
		return
	super(n, out)

## Saat di dalam rumah, benda luar di sekitar ruangan disembunyikan.
func _mirror_group(top: Node, tint: Color, seen: Dictionary, edge: float) -> void:
	super(top, tint, seen, edge - 200.0)
	if _inside == null or top == surface.player or not top is Node2D:
		return
	var own: Variant = _inside.get("_floor_nodes")
	if own == null:
		own = _inside.get("_parts")
	if own != null and own.has(top):
		return
	var room_at: Vector2 = _inside.at
	if (top as Node2D).global_position.distance_to(room_at + Vector2(0, -72)) > 260.0:
		return
	var items := []
	_collect(top, items)
	for n: Node in items:
		if _mirrors.has(n.get_instance_id()):
			_mirrors[n.get_instance_id()].visible = false
