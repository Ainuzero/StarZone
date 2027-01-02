extends Node2D
## Lapisan jauh: peta resolusi rendah (bawah), awan (tengah), bola orbit (atas).
const Data := preload("res://scripts/planet/planet_data.gd")
const MAP := Vector2i(256, 160)   # peta sekitar: 1 piksel = 2 ubin
const GLOBE := Vector2i(384, 192)
const STEP := 2

signal zoom_tier_changed(tier: String)

var data: Data
var camera: ZoomCamera
var tier := ""
var _near := Sprite2D.new()
var _near_image := Image.create_empty(MAP.x, MAP.y, false, Image.FORMAT_RGBA8)
var _near_row := 0
var _near_at := Vector2i.ZERO
var _globe_image := Image.create_empty(GLOBE.x, GLOBE.y, false, Image.FORMAT_RGBA8)
var _globe_texture: ImageTexture
var _globe_row := 0
var _clouds: Array[Sprite2D] = []
var _globe := ColorRect.new()

func _ready() -> void:
	_near.z_index = -20
	_near.centered = true
	_near.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_near.scale = Vector2.ONE * STEP * Data.TILE
	_near_image.fill(data.color(Data.TANAH))
	_near.texture = ImageTexture.create_from_image(_near_image)
	add_child(_near)
	_rebake(data.origin)
	var cloud_texture: Texture2D = preload("res://assets/env/clouds.png")
	for i in 2:
		var s := Sprite2D.new()
		s.texture = cloud_texture
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.region_enabled = true
		s.scale = Vector2.ONE * (3.0 + 2.0 * i)
		s.z_index = 150 + i
		add_child(s)
		_clouds.append(s)
	_globe_image.fill(data.color(Data.AIR))
	_globe_texture = ImageTexture.create_from_image(_globe_image)
	var m := ShaderMaterial.new()
	m.shader = preload("res://assets/shaders/globe.gdshader")
	m.set_shader_parameter("surface", _globe_texture)
	m.set_shader_parameter("clouds", cloud_texture)
	if data.biome == "gurun":
		m.set_shader_parameter("air", Color(0.95, 0.66, 0.45))
	_globe.material = m
	_globe.set_anchors_preset(Control.PRESET_FULL_RECT)
	_globe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	layer.add_child(_globe)

func _rebake(at: Vector2i) -> void:
	_near_at = at
	_near_row = 0

func _bake() -> void:
	if _near_row < MAP.y:
		for y in range(_near_row, mini(_near_row + 8, MAP.y)):
			for x in MAP.x:
				_near_image.set_pixel(x, y, data.color(data.tile(_near_at.x + (x - MAP.x / 2) * STEP, _near_at.y + (y - MAP.y / 2) * STEP)))
		_near_row += 8
		(_near.texture as ImageTexture).update(_near_image)
		if _near_row >= MAP.y:
			_near.position = Vector2(_near_at * Data.TILE)
	elif _globe_row < GLOBE.y:
		for y in range(_globe_row, mini(_globe_row + 6, GLOBE.y)):
			var ty := int((float(y) + 0.5) / GLOBE.y * Data.H) - Data.H / 2
			for x in GLOBE.x:
				var tx := int(float(x) / GLOBE.x * Data.W)
				var t := data.tile(tx, ty) if absi(ty) <= Data.LIMIT else -1
				_globe_image.set_pixel(x, y, data.color(t) if t >= 0 else Color("#e8f2fb"))
		_globe_row += 6
		_globe_texture.update(_globe_image)

static func tier_for(zoom: float) -> String:
	return "surface" if zoom >= 0.45 else ("atmosphere" if zoom >= 0.14 else "orbit")

func _process(_delta: float) -> void:
	_bake()
	var z := camera.zoom.x
	var now := tier_for(z)
	if now != tier:
		tier = now
		zoom_tier_changed.emit(tier)
	var here := Vector2i((camera.global_position / Data.TILE).floor())
	if _near_row >= MAP.y and (Vector2(here - _near_at).abs().x > 80 or Vector2(here - _near_at).abs().y > 50):
		_rebake(here)
	if _near.position == Vector2.ZERO:
		_near.position = Vector2(data.origin * Data.TILE)
	var view := get_viewport_rect().size / z
	var t := Time.get_ticks_msec() * 0.001
	for i in _clouds.size():
		var s := _clouds[i]
		var span := view * 3.5 / s.scale.x + Vector2(64, 64)  # lebih lebar dari layar: kamera HD melihat lebih luas
		s.position = camera.global_position
		s.region_rect = Rect2(camera.global_position / s.scale.x - span * 0.5 + Vector2(t * (7.0 + 5.0 * i), 170.0 * i), span)
		s.modulate.a = smoothstep(0.55 - 0.2 * i, 0.2 - 0.05 * i, z) * (0.75 - 0.25 * i)
	var m := _globe.material as ShaderMaterial
	var fade := smoothstep(0.15, 0.09, z)
	_globe.visible = fade > 0.0
	var v := get_viewport_rect().size
	m.set_shader_parameter("fade", fade)
	m.set_shader_parameter("aspect", v.x / v.y)
	m.set_shader_parameter("radius", clampf(0.42 * pow(0.06 / z, 0.35), 0.3, 0.46))
	m.set_shader_parameter("center", Vector2(fposmod(float(here.x), Data.W) / Data.W * TAU, float(here.y) / Data.H * PI))
