extends "res://scripts/camera/hd2d_cine.gd"
## HD-2D untuk interior pesawat. `surface` = proxy; `surface.world` = node ShipInterior.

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
const PLAN := Vector2(2576, 1104)
const HullBody := preload("res://scripts/camera/hd2d_body.gd")
const Faceted := preload("res://scripts/camera/hd2d_starclan.gd")
const FACETED_SHELL := true

var _walls := {}
var _active := false
var _faceted: Node3D
var _skirt: Node3D
const ROOF_Y := 2.05
const FACETED_ROOF := 1.52  ## atap kulit faceted (YB_TOP 2.58 * YK 0.72)
var _clip_frame := 0
var _clip_dirty := false
var _exterior: Array = []  ## node lambung yang selalu tampil (dibuat sebelum perabot)
var _shell: Sprite3D   ## lambung luar, tampil saat dijauhkan

func _shader(code: String, mat: ShaderMaterial) -> void:
	var used: String = code
	if code == GROUND:
		used = FLAT
	super(used, mat)

func _build_env() -> void:
	super()
	HullBody.build(self, _root)
	_skirt = HullBody.skirt(self, _root)
	_exterior = _root.get_children()
	for child: Node in _root.get_children():
		if child is WorldEnvironment:
			var env: Environment = (child as WorldEnvironment).environment
			env.background_color = Color(0.03, 0.03, 0.08)
			env.fog_enabled = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i: int in 220:
		var at := Vector3(rng.randf_range(-30.0, 110.0), -6.0, rng.randf_range(-30.0, 60.0))
		_box(_root, Vector3.ONE * rng.randf_range(0.05, 0.14), at, Color(0.80, 0.85, 1.0))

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

## Lambung luar direbahkan di atas ruangan dan memudar masuk seperti versi 2D.
func _sync_shell(hull: Sprite2D) -> void:
	hull.visibility_layer = 2
	if _shell == null:
		_shell = _sprite(hull.texture)
		_shell.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		_shell.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		_shell.rotation_degrees.x = -90
		_shell.render_priority = 10
		_root.add_child(_shell)
	# Kulit faceted masih dalam uji (FACETED_SHELL = false: pakai lambung 2D yang sudah bagus).
	if FACETED_SHELL:
		if _faceted == null:
			_faceted = Faceted.build(_root)
		_faceted.visible = hull.modulate.a > 0.01
	_shell.visible = hull.modulate.a > 0.01 and not FACETED_SHELL
	_shell.modulate.a = hull.modulate.a
	_shell.pixel_size = hull.scale.x / U
	_shell.position = Vector3(hull.position.x / U, 2.0, hull.position.y / U)
	# Di luar: atap dan dinding penutup tampil, perabot 3D disembunyikan agar tidak menembus atap.
	var outside: bool = hull.modulate.a > 0.5
	_skirt.visible = outside and not FACETED_SHELL
	for child: Node in _root.get_children():
		if child == _shell or child == _skirt or child == _faceted or child in _exterior:
			continue
		if child is Node3D and not child.has_meta("roof_hidden"):
			(child as Node3D).visible = not outside
	_roof_clip(outside)

## Benda 3D yang puncaknya di atas atap (ROOF_Y) disembunyikan saat kapal dijauhkan.
## Ditelusuri dari seluruh tampilan, karena perabot tertanam di banyak induk.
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
		if node == _skirt or node == _shell or node == _faceted or _is_exterior(node):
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
		if n in _exterior or n == _skirt:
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
