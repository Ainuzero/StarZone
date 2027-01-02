extends "res://scripts/camera/hd2d_cine.gd"
## HD-2D untuk interior & eksterior pesawat Apollo 01.
## Perbaikan utama:
## 1) Saat zoom-out ke eksterior (outside == true), _plane (lantai 2D + isi ruangan) ikut
##    disembunyikan penuh sehingga perabot/lantai tidak lagi menembus atap pesawat.
## 2) HullBody lama (balok putih-oranye, kaca biru, 3 silinder besar) dibungkus dalam _legacy_hull
##    dan disembunyikan saat FACETED_SHELL == true sehingga tidak lagi bertumpuk di bawah kulit StarClan.
## 3) Post-processing shader khusus luar angkasa (SHIP_CINE) agar lambung putih-abu retro-NASA
##    tetap tajam & netral tanpa overexposure kuning-oranye dari shader planet.

const FLAT := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_linear;
void fragment() {
	vec4 c = texture(tex, UV);
	if (c.a < 0.5) { discard; }
	ALBEDO = c.rgb;
}
"""

const SHIP_CINE := """
shader_type canvas_item;
uniform vec4 room;
uniform float inside;
void fragment() {
	vec2 unit = TEXTURE_PIXEL_SIZE / (TEXTURE_PIXEL_SIZE.y * 720.0);
	vec3 base = texture(TEXTURE, UV).rgb;
	vec3 around = (texture(TEXTURE, UV + vec2(unit.x, 0.0)).rgb + texture(TEXTURE, UV - vec2(unit.x, 0.0)).rgb
		+ texture(TEXTURE, UV + vec2(0.0, unit.y)).rgb + texture(TEXTURE, UV - vec2(0.0, unit.y)).rgb) * 0.25;
	// Sedikit penajaman agar garis panel pixel tetap garing
	vec3 c = base + (base - around) * 0.35;
	// Tint netral-dingin sangat ringan supaya putih retro-NASA tidak menguning
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, 1.04);
	c *= mix(vec3(0.95, 0.97, 1.04), vec3(1.00, 1.00, 1.01), smoothstep(0.18, 0.85, l));
	// Vignette ruang angkasa halus
	float v = distance(UV * vec2(1.0, 0.92), vec2(0.5, 0.48));
	c *= 1.0 - smoothstep(0.38, 0.88, v) * 0.38;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
"""

const PLAN := Vector2(2576, 1104)
const HullBody := preload("res://scripts/camera/hd2d_body.gd")
const Faceted := preload("res://scripts/camera/hd2d_starclan.gd")
const FACETED_SHELL := true

var _walls := {}
var _active := false
var _faceted: Node3D
var _legacy_hull: Node3D
var _skirt: Node3D
var _stars: Node3D
const ROOF_Y := 2.05
const FACETED_ROOF := 1.62  ## sedikit di atas puncak atap StarClan (2.38 * 0.62 + 0.14 = 1.6156)
var _clip_frame := 0
var _clip_dirty := false
var _exterior: Array = []  ## node selalu tampil (selain isi interior)
var _shell: Sprite3D   ## lambung luar 2D fallback

func _shader(code: String, mat: ShaderMaterial) -> void:
	var used: String = code
	if code == GROUND:
		used = FLAT
	elif code == POST:
		used = SHIP_CINE
	super(used, mat)

func _build_env() -> void:
	super()
	_legacy_hull = Node3D.new()
	_legacy_hull.name = "LegacyHull"
	_root.add_child(_legacy_hull)
	HullBody.build(self, _legacy_hull)
	_skirt = HullBody.skirt(self, _root)
	_stars = Node3D.new()
	_stars.name = "StarField"
	_root.add_child(_stars)
	for child: Node in _root.get_children():
		if child is WorldEnvironment:
			var env: Environment = (child as WorldEnvironment).environment
			env.background_color = Color(0.025, 0.028, 0.065)
			env.fog_enabled = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i: int in 220:
		var at := Vector3(rng.randf_range(-30.0, 110.0), -6.0, rng.randf_range(-30.0, 60.0))
		_box(_stars, Vector3.ONE * rng.randf_range(0.05, 0.14), at, Color(0.80, 0.85, 1.0))
	_exterior = [_legacy_hull, _skirt, _stars]

func _apply(value: bool) -> void:
	on = value
	_switch(on)

func _switch(value: bool) -> void:
	_active = value
	_screen.visible = value
	var mode: int = SubViewport.UPDATE_ALWAYS if value else SubViewport.UPDATE_DISABLED
	_ground.render_target_update_mode = mode
	_view.render_target_update_mode = mode
	for child: Node in surface.world.get_children():
		# lapisan efek 2D lama dimatikan saat HD agar tidak dobel
		if child is CanvasLayer and (child as CanvasLayer).layer >= 0:
			(child as CanvasLayer).visible = not value
		elif child is CanvasItem and not value:
			(child as CanvasItem).visibility_layer = 1

func _enter_tree() -> void:
	add_to_group("hd_ship")

## Titik layar -> titik denah di lantai (untuk editor kapal).
func screen_to_plan(at: Vector2) -> Vector2:
	var p: Vector2 = at / get_viewport().get_visible_rect().size * Vector2(_view.size)
	var from: Vector3 = _cam.project_ray_origin(p)
	var dir: Vector3 = _cam.project_ray_normal(p)
	var hit: Vector3 = from - dir * (from.y / dir.y)
	return Vector2(hit.x, hit.z) * U

## Titik denah pada ketinggian tertentu -> titik layar.
func plan_to_screen(at: Vector2, height := 0.0) -> Vector2:
	var p: Vector2 = _cam.unproject_position(Vector3(at.x / U, height, at.y / U))
	return p / Vector2(_view.size) * get_viewport().get_visible_rect().size

func _process(_delta: float) -> void:
	var ship: Node2D = surface.world
	var player: Node2D = ship.get_node_or_null("Player")
	if player == null:
		return
	var want: bool = on
	if want != _active:
		_switch(want)
	if not want:
		return
	var screen := Vector2(get_window().size)
	var size := Vector2i(screen * minf(1.0, 1080.0 / maxf(screen.y, 1.0)))
	if _view.size != size:
		_view.size = size
	if _ground.size != Vector2i(PLAN):
		_ground.size = Vector2i(PLAN)
		_ground.canvas_transform = Transform2D.IDENTITY
		_plane.position = Vector3(PLAN.x * 0.5 / U, 0, PLAN.y * 0.5 / U)
		(_plane.mesh as PlaneMesh).size = PLAN / U
	var camera: Camera2D = player.camera
	var centre: Vector2 = player.global_position / U
	var distance: float = DIST * clampf(ZoomCamera.NORMAL / camera.zoom.x, 0.6, PULL_MAX)
	var a: float = deg_to_rad(PITCH)
	_cam.position = Vector3(centre.x, 0.8, centre.y - 2.0) + Vector3(0, sin(a), cos(a)) * distance
	_post.set_shader_parameter("inside", 0.0)
	_sync_shell(ship._hull)
	var tint := Color(0.92, 0.93, 1.0)
	var seen := {}
	var walls_seen := {}
	for top: Node in ship.get_children():
		if top == surface or not top is Node2D or top == ship._hull:
			continue
		if top is PointLight2D:
			_mirror_group(top, tint, seen, 0.0)
		elif top is Sprite2D and (top as Sprite2D).z_index == -2:
			(top as Sprite2D).visibility_layer = 2
			_raise_wall(top as Sprite2D, walls_seen)
		elif (top as Node2D).z_index == 0:
			(top as Node2D).visibility_layer = 2
			_mirror_group(top, tint, seen, 0.0)
			if top is Sprite2D and _mirrors.has(top.get_instance_id()):
				_mirrors[top.get_instance_id()].flip_v = (top as Sprite2D).flip_v
	for id in _mirrors.keys():
		if not seen.has(id):
			_mirrors[id].queue_free()
			_mirrors.erase(id)
	for id in _walls.keys():
		if not walls_seen.has(id):
			_walls[id].queue_free()
			_walls.erase(id)

## Lambung luar tampil saat kamera dijauhkan. Interior & lantai 2D dimatikan total agar tidak tembus.
func _sync_shell(hull: Sprite2D) -> void:
	hull.visibility_layer = 2
	if _shell == null:
		_shell = _sprite(hull.texture)
		_shell.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		_shell.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		_shell.rotation_degrees.x = -90
		_shell.render_priority = 10
		_root.add_child(_shell)
	var outside: bool = hull.modulate.a > 0.35
	if FACETED_SHELL:
		if _faceted == null:
			_faceted = Faceted.build(_root)
		_faceted.visible = outside
	_shell.visible = hull.modulate.a > 0.01 and not FACETED_SHELL
	_shell.modulate.a = hull.modulate.a
	_shell.pixel_size = hull.scale.x / U
	_shell.position = Vector3(hull.position.x / U, 2.0, hull.position.y / U)
	# Sembunyikan HullBody lama & skirt saat kulit StarClan aktif
	if _legacy_hull != null:
		_legacy_hull.visible = outside and not FACETED_SHELL
	if _skirt != null:
		_skirt.visible = outside and not FACETED_SHELL
	# KUNCI: Sembunyikan _plane (lantai 2D + seluruh gambar interior) saat tampilan luar!
	if _plane != null:
		_plane.visible = not outside
	if _interior != null:
		_interior.visible = not outside
	# Sembunyikan seluruh perabot/dinding/pintu/karakter 3D yang berada di _root
	for child: Node in _root.get_children():
		if child == _shell or child == _skirt or child == _faceted or child == _legacy_hull or child == _stars:
			continue
		if child is Camera3D or child is WorldEnvironment or child == _far:
			continue
		if child is Node3D:
			(child as Node3D).visible = not outside
	_roof_clip(outside)

## Jaring pengaman tambahan: pastikan tidak ada node interior tersisa saat outside == true.
func _roof_clip(outside: bool) -> void:
	if not outside and _clip_dirty == false:
		return
	_clip_frame += 1
	if outside and _clip_frame % 6 != 0:
		return
	_clip_dirty = outside
	var stack: Array = [self]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		if not (n is Node3D) or n is Camera3D or n is WorldEnvironment:
			continue
		var node := n as Node3D
		if node == _skirt or node == _shell or node == _faceted or node == _legacy_hull or node == _stars or _is_exterior(node):
			continue
		if outside:
			var top: float = node.global_position.y
			if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
				top += (node as MeshInstance3D).get_aabb().end.y
			elif node is Sprite3D and (node as Sprite3D).texture != null:
				top += (node as Sprite3D).texture.get_height() * (node as Sprite3D).pixel_size
			var roof: float = FACETED_ROOF if FACETED_SHELL else ROOF_Y
			if top > roof and node.visible:
				node.visible = false
				node.set_meta("roof_hidden", true)
		elif node.has_meta("roof_hidden"):
			node.visible = true
			node.remove_meta("roof_hidden")

func _is_exterior(node: Node) -> bool:
	var n: Node = node
	while n != null:
		if n in _exterior or n == _skirt or n == _faceted or n == _legacy_hull or n == _stars:
			return true
		n = n.get_parent()
	return false

## Dinding: gambar denah ditumpuk ke atas sehingga punya tinggi.
func _raise_wall(wall: Sprite2D, seen: Dictionary) -> void:
	var id: int = wall.get_instance_id()
	seen[id] = true
	if not _walls.has(id):
		var holder := Node3D.new()
		for i: int in 12:
			var s := _sprite(wall.texture)
			s.flip_h = wall.flip_h
			s.flip_v = wall.flip_v
			s.rotation_degrees.x = -90
			s.position.y = 0.02 + i * 0.07
			var shade: float = 1.0 if i == 11 else 0.45 + i * 0.025
			s.modulate = Color(shade, shade, shade * 1.06)
			holder.add_child(s)
		_root.add_child(holder)
		_walls[id] = holder
	var centre: Vector2 = wall.global_transform * wall.get_rect().get_center()
	_walls[id].position = Vector3(centre.x / U, 0, centre.y / U)
