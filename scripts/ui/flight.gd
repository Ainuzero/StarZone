extends CanvasLayer
## Sinematik: mesin menyala, melaju, melewati tujuan, lalu mendekati atmosfer planet.
signal finished

const Universe := preload("res://scripts/space/universe.gd")
const Body := preload("res://scripts/space/body.gd")
const HULL := preload("res://assets/ship/apollo01_exterior.png")
const IGNITE := 3.0
const LEG := 2.2
const APPROACH := 6.0

var dest: Dictionary
var player: StarZonePlayer
var _legs: Array = []  # [{kind, seed, biome, name}]
var _view := Control.new()
var _bodies := Control.new()
var _ship := Control.new()
var _caption := Label.new()
var _stars: Array[Vector3] = []
var _t := 0.0
var _leg := -1
var _body: Control
var _done := false

func _ready() -> void:
	layer = 8
	var from := Universe.current()
	var to: Array = dest.path
	var changed := false
	for level in 3:
		var sub := to.slice(0, level + 1)
		changed = changed or int(from[level]) != int(sub[level])
		if changed:
			var info: Dictionary = Universe.children(to.slice(0, level))[int(sub[level])]
			_legs.append({"kind": level, "seed": info.seed, "biome": "", "name": info.name})
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.add_to_group("modal")
	add_child(_view)
	var size := get_viewport().get_visible_rect().size
	var r := RandomNumberGenerator.new()
	for i in 110:
		_stars.append(Vector3(r.randf() * size.x, r.randf() * size.y, r.randf_range(0.3, 1.0)))
	var bg := Control.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.draw.connect(func():
		bg.draw_rect(Rect2(Vector2.ZERO, size), Color("#070b1c"))
		var streak := 1.0 + _speed() * 60.0
		for s in _stars:
			bg.draw_line(Vector2(s.x, s.y), Vector2(s.x + streak * s.z, s.y), Color(1, 1, 1, s.z), 1.0 + s.z))
	_view.add_child(bg)
	_view.add_child(_bodies)
	_ship.draw.connect(_draw_ship)
	_view.add_child(_ship)
	for y in [0.0, size.y - 34.0]:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.position = Vector2(0, y)
		bar.size = Vector2(size.x, 34)
		_view.add_child(bar)
	_caption.position = Vector2(12, size.y - 27)
	_caption.add_theme_font_size_override("font_size", 13)
	_view.add_child(_caption)
	var skip_button := Button.new()
	skip_button.text = "Lewati"
	skip_button.position = Vector2(size.x - 86, size.y - 32)
	skip_button.custom_minimum_size = Vector2(78, 30)
	skip_button.pressed.connect(skip)
	_view.add_child(skip_button)
	if player:
		player.set_physics_process(false)

func _cruise_end() -> float:
	return IGNITE + LEG * _legs.size()

func _speed() -> float:
	if _t < IGNITE:
		return 0.02 * _t / IGNITE
	if _t < _cruise_end():
		return clampf((_t - IGNITE) * 1.5, 0.02, 1.0)
	return lerpf(0.6, 0.02, clampf((_t - _cruise_end()) / 2.5, 0.0, 1.0))

func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	var size := get_viewport().get_visible_rect().size
	for i in _stars.size():
		var s := _stars[i]
		s.x = fposmod(s.x - delta * _speed() * 900.0 * s.z, size.x)
		_stars[i] = s
	var leg := -1
	if _t >= IGNITE:
		leg = mini(int((_t - IGNITE) / LEG), _legs.size())
	if leg != _leg:
		_leg = leg
		_next_body()
	if _t < IGNITE:
		_caption.text = "Menyalakan mesin..." if _t > 0.8 else "Auto-pilot aktif"
	elif leg < _legs.size():
		var k := (_t - IGNITE - leg * LEG) / LEG
		_caption.text = "Melintasi " + _legs[leg].name
		var w: float = 60.0 + 200.0 * k
		_body.size = Vector2(w, w)
		_body.position = Vector2(lerpf(size.x, -w, k), size.y * 0.3 - w * 0.5)
	else:
		var k := smoothstep(0.0, 1.0, clampf((_t - _cruise_end()) / APPROACH, 0.0, 1.0))
		_caption.text = "Mendekati atmosfer " + dest.name if k > 0.45 else dest.name + " terlihat"
		var w := lerpf(24.0, size.y * 1.35, k * k)
		_body.size = Vector2(w, w)
		_body.position = Vector2(size.x * lerpf(0.82, 0.92, k) - w * 0.5, size.y * 0.5 - w * 0.5)
		if _t > _cruise_end() + APPROACH + 1.2:
			skip()
	_view.get_child(0).queue_redraw()
	_ship.queue_redraw()

func _next_body() -> void:
	if _leg < 0:
		return
	for c in _bodies.get_children():
		c.queue_free()
	if _leg < _legs.size():
		var l: Dictionary = _legs[_leg]
		_body = Body.make(int(l.kind), int(l.seed), 60.0, l.biome)
	else:
		_body = Body.make(3, int(dest.seed), 24.0, dest.biome)
	_body.position = Vector2(4000, 0)
	_bodies.add_child(_body)

func _draw_ship() -> void:
	var size := get_viewport().get_visible_rect().size
	var near := clampf((_t - _cruise_end()) / APPROACH, 0.0, 1.0)
	var w := size.x * lerpf(0.55, 0.28, near)
	var h := w * HULL.get_height() / HULL.get_width()
	var at := Vector2(size.x * lerpf(0.46, 0.34, near) - w * 0.5, size.y * 0.52 - h * 0.5)
	if _t > 1.0 and _t < IGNITE + 0.6:  # getaran mesin
		at += Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
	var power := clampf((_t - 0.8) / 1.6, 0.0, 1.0) * (1.0 - near * 0.7)
	if power > 0.0:
		for f in [0.39, 0.50, 0.62]:
			var n := at + Vector2(w * 0.01, h * f)
			var length := w * 0.26 * power * randf_range(0.85, 1.15)
			var half := h * 0.04
			_ship.draw_colored_polygon(PackedVector2Array([n + Vector2(0, -half), n + Vector2(-length, 0), n + Vector2(0, half)]), Color("#ff8a3d"))
			_ship.draw_colored_polygon(PackedVector2Array([n + Vector2(0, -half * 0.5), n + Vector2(-length * 0.55, 0), n + Vector2(0, half * 0.5)]), Color("#fff1b8"))
	_ship.draw_texture_rect(HULL, Rect2(at, Vector2(w, h)), false)

func skip() -> void:
	if _done:
		return
	_done = true
	_view.remove_from_group("modal")
	if player:
		player.set_physics_process(true)
	finished.emit()
	queue_free()
