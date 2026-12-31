extends Control
## Tombol arah gaya stik konsol. Tekan sekali = geser sedikit; tahan = jalan terus, makin cepat.
signal nudge(dir: Vector2)
const DIRS := [Vector2.UP, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT]
const HOLD := 0.28  # detik sebelum gerak terus
var value := Vector2.ZERO  ## arah x kecepatan (px/detik), nol bila tidak ditahan
var _finger := -99
var _dir := -1
var _time := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(150, 150)
	size = custom_minimum_size
	add_to_group("no_pinch")

func press(i: int) -> void:
	_dir = i
	_time = 0.0
	queue_redraw()
	nudge.emit(DIRS[i])

func release() -> void:
	_dir = -1
	_finger = -99
	value = Vector2.ZERO
	queue_redraw()

func _process(delta: float) -> void:
	if _dir < 0:
		return
	if not is_visible_in_tree():
		release()
		return
	_time += delta
	value = DIRS[_dir] * lerpf(60.0, 320.0, clampf((_time - HOLD) / 1.4, 0.0, 1.0)) if _time >= HOLD else Vector2.ZERO

func _hit(at: Vector2) -> int:
	var p := at - size * 0.5
	if p.length() < 10.0 or p.length() > 80.0:
		return -1
	if absf(p.x) > absf(p.y):
		return 3 if p.x > 0 else 1
	return 2 if p.y > 0 else 0

## Sentuhan dibaca langsung supaya jari kedua juga berfungsi.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var touch := event is InputEventScreenTouch
	var mouse: bool = event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION and event.button_index == MOUSE_BUTTON_LEFT
	if not touch and not mouse:
		return
	var id: int = event.index if touch else -1
	if event.pressed:
		var i := _hit(event.position - global_position)
		if i >= 0 and _dir < 0:
			_finger = id
			press(i)
	elif id == _finger:
		release()

## Menahan klik emulasi agar tidak dianggap memilih benda di belakang tombol.
func _gui_input(_event: InputEvent) -> void:
	accept_event()

func _draw() -> void:
	var c := size * 0.5
	draw_circle(c, 74.0, Color("#3b2f4a99"))
	for i in 4:
		var d: Vector2 = DIRS[i]
		var n := Vector2(-d.y, d.x)
		var shape := PackedVector2Array([c + d * 68 + n * 22, c + d * 68 - n * 22, c + d * 30 - n * 22, c + d * 10, c + d * 30 + n * 22])
		draw_colored_polygon(shape, Color("#ff9d7a") if i == _dir else Color("#fff4dc"))
		shape.append(shape[0])
		draw_polyline(shape, Color("#3b2f4a"), 3.0, true)
		draw_colored_polygon(PackedVector2Array([c + d * 58, c + d * 42 + n * 11, c + d * 42 - n * 11]), Color("#3b2f4a"))
