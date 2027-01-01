extends Camera2D
class_name ZoomCamera
## Zoom cubit / tombol / roda mouse. Kamera mengikuti induk, lalu bergeser ke tengah peta saat menjauh.

const NORMAL := 1.25
const CLOSEST := 2.25
const TILT_Y := 56.0  ## mode planet: kamera lebih jauh ke bawah pemain, kesan kedalaman 3/4 (proyeksi tetap 2D)

var map_size := Vector2(2576, 1104)
var out_factor := 0.65  # batas zoom out = fit_zoom() * out_factor
var free := false  ## dunia tanpa tepi (planet): kamera selalu mengikuti induk
var target_zoom := NORMAL
var speed := 10.0
var _zoom := NORMAL
var _pos := Vector2.ZERO
var _touches := {}
var _buttons: Array[Button] = []

func _ready() -> void:
	top_level = true
	position_smoothing_enabled = false
	limit_left = -1000000
	limit_top = -1000000
	limit_right = 1000000
	limit_bottom = 1000000
	zoom = Vector2.ONE * _zoom
	_build_buttons()
	snap()

func setup(size: Vector2, factor: float) -> void:
	map_size = size
	out_factor = factor
	snap()

## Zoom saat seluruh peta pas di layar.
func fit_zoom() -> float:
	var v := get_viewport_rect().size
	return minf(v.x / map_size.x, v.y / map_size.y)

func min_zoom() -> float:
	return fit_zoom() * out_factor

## 0 = zoom normal, 1 = paling jauh.
func altitude() -> float:
	return clampf(log(NORMAL / _zoom) / log(NORMAL / min_zoom()), 0.0, 1.0)

func set_zoom_target(z: float) -> void:
	target_zoom = clampf(z, min_zoom(), CLOSEST)
	speed = 10.0

## Mulai dari jauh lalu turun perlahan (pendaratan).
func descend() -> void:
	_zoom = min_zoom()
	zoom = Vector2.ONE * _zoom
	target_zoom = NORMAL
	speed = 2.2
	snap()

func snap() -> void:
	_pos = _goal()
	global_position = _pos

func _goal() -> Vector2:
	var parent := get_parent() as Node2D
	var p := parent.global_position
	# Framing sinematik: kamera sedikit memimpin arah gerak (lead) agar terasa 3/4 top-down.
	var body := parent as CharacterBody2D
	if body and body.velocity.length() > 1.0:
		p += body.velocity.normalized() * 26.0
	if free:
		p.y += TILT_Y
		return p
	var view := get_viewport_rect().size / _zoom
	var mid := map_size * 0.5
	for axis in 2:
		if view[axis] >= map_size[axis]:
			p[axis] = mid[axis]
		else:
			p[axis] = clampf(p[axis], view[axis] * 0.5, map_size[axis] - view[axis] * 0.5)
	var fit := fit_zoom()
	var w := clampf((NORMAL * 0.5 - _zoom) / maxf(NORMAL * 0.5 - fit, 0.01), 0.0, 1.0)
	return p.lerp(mid, w)

func _process(delta: float) -> void:
	var body := get_parent() as CharacterBody2D
	# Berjalan saat sangat jauh: kembali ke zoom normal supaya Ryu terlihat.
	if body and body.is_physics_processing() and body.velocity.length() > 1.0 and target_zoom < fit_zoom() * 0.9:
		set_zoom_target(NORMAL)
	_zoom = exp(lerpf(log(_zoom), log(target_zoom), 1.0 - exp(-delta * speed)))
	zoom = Vector2.ONE * _zoom
	_pos = _pos.lerp(_goal(), 1.0 - exp(-delta * 7.0))
	global_position = _pos

func _blocked() -> bool:
	return get_tree().get_first_node_in_group("modal") != null

func _on_hud(at: Vector2) -> bool:
	for c in get_tree().get_nodes_in_group("no_pinch"):
		if (c as Control).is_visible_in_tree() and (c as Control).get_global_rect().has_point(at):
			return true
	return false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed:
			_touches.erase(event.index)
		elif not _blocked():
			if not _on_hud(event.position):
				_touches[event.index] = event.position
			elif event.index > 0:
				for b in _buttons:
					if b.get_global_rect().has_point(event.position):
						b.pressed.emit()
	elif event is InputEventScreenDrag and _touches.has(event.index):
		var before := _spread()
		_touches[event.index] = event.position
		var after := _spread()
		if _touches.size() == 2 and before > 8.0 and not _blocked():
			set_zoom_target(target_zoom * after / before)
	elif event is InputEventMouseButton and event.pressed and not _blocked():
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom_target(target_zoom * 1.15)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom_target(target_zoom / 1.15)

func _spread() -> float:
	if _touches.size() != 2:
		return 0.0
	var p: Array = _touches.values()
	return (p[0] as Vector2).distance_to(p[1])

## Tombol LIHAT: normal -> seluruh peta -> paling jauh -> normal.
func cycle_view() -> void:
	var fit := fit_zoom()
	if target_zoom > fit * 1.05:
		set_zoom_target(fit)
	elif target_zoom > fit * 0.9:
		set_zoom_target(min_zoom())
	else:
		set_zoom_target(NORMAL)

func _build_buttons() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	box.offset_left = -58.0
	box.offset_right = -10.0
	box.offset_top = 56.0
	layer.add_child(box)
	for def in [["+", func(): set_zoom_target(target_zoom * 1.3)], ["−", func(): set_zoom_target(target_zoom / 1.3)], ["LIHAT", cycle_view]]:
		var b := Button.new()
		b.text = def[0]
		b.custom_minimum_size = Vector2(48, 40)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 12)
		b.pressed.connect(def[1])
		b.add_to_group("no_pinch")
		if def[0] == "LIHAT":
			b.text = ""
			preload("res://scripts/ui/cozy.gd").icon(b, "lihat", 26)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(b)
		_buttons.append(b)
