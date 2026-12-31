extends Control
## Joystick kecil untuk menggeser benda tanpa menutupinya dengan jempol.
var value := Vector2.ZERO
var _held := false

func _init() -> void:
	custom_minimum_size = Vector2(110, 110)
	size = custom_minimum_size
	add_to_group("no_pinch")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		_held = event.pressed
		_aim(event.position if _held else size * 0.5)
		accept_event()
	elif _held and (event is InputEventScreenDrag or event is InputEventMouseMotion):
		_aim(event.position)
		accept_event()

func _aim(at: Vector2) -> void:
	value = ((at - size * 0.5) / 40.0).limit_length(1.0)
	queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	draw_circle(c, 52.0, Color("#3b2f4acc"))
	draw_arc(c, 52.0, 0.0, TAU, 32, Color("#f2d9b1"), 2.0)
	draw_circle(c + value * 30.0, 20.0, Color("#fff4dc"))
