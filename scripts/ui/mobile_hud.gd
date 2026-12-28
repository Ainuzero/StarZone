extends CanvasLayer
class_name StarZoneMobileHUD

signal move_vector_changed(value: Vector2)
signal interact_pressed
signal attack_pressed
signal crouch_pressed

@onready var safe_root: Control = $SafeRoot
@onready var joystick: Control = $SafeRoot/BottomRow/Joystick
@onready var interact_button: Button = $SafeRoot/BottomRow/ActionButtons/Interact
@onready var attack_button: Button = $SafeRoot/BottomRow/ActionButtons/Attack
@onready var crouch_button: Button = $SafeRoot/BottomRow/ActionButtons/Crouch

func _ready() -> void:
 _apply_safe_area()
 get_viewport().size_changed.connect(_apply_safe_area)
 interact_button.pressed.connect(func(): interact_pressed.emit(); _press_feedback(interact_button))
 attack_button.pressed.connect(func(): attack_pressed.emit(); _press_feedback(attack_button))
 crouch_button.pressed.connect(func(): crouch_pressed.emit(); _press_feedback(crouch_button))
 joystick.gui_input.connect(_on_joystick_input)
 joystick.draw.connect(_draw_joystick)
 joystick.queue_redraw()

func _apply_safe_area() -> void:
 var safe := DisplayServer.get_display_safe_area()
 var screen := DisplayServer.screen_get_size()
 if safe.size.x > 0 and screen.x > 0:
  var sx := get_viewport().get_visible_rect().size.x / float(screen.x)
  var sy := get_viewport().get_visible_rect().size.y / float(screen.y)
  safe_root.offset_left = float(safe.position.x) * sx
  safe_root.offset_top = float(safe.position.y) * sy
  safe_root.offset_right = -float(screen.x - safe.end.x) * sx
  safe_root.offset_bottom = -float(screen.y - safe.end.y) * sy

func _on_joystick_input(event: InputEvent) -> void:
 if event is InputEventScreenTouch:
  if not event.pressed: move_vector_changed.emit(Vector2.ZERO)
 elif event is InputEventScreenDrag:
  var drag_event := event as InputEventScreenDrag
  var center: Vector2 = joystick.size * 0.5
  var vector: Vector2 = (drag_event.position - center) / maxf(joystick.size.x * 0.36, 1.0)
  move_vector_changed.emit(vector.limit_length())

func _draw_joystick() -> void:
 var center := joystick.size * 0.5
 joystick.draw_circle(center, 39.0, Color(0.05, 0.10, 0.17, 0.72))
 joystick.draw_arc(center, 39.0, 0, TAU, 32, Color("#64748B"), 2.0)
 joystick.draw_circle(center, 17.0, Color(0.22, 0.74, 0.97, 0.65))

func _press_feedback(button: Button) -> void:
 var tween := create_tween()
 button.scale = Vector2.ONE
 tween.tween_property(button, "scale", Vector2(0.92, 0.92), 0.05)
 tween.tween_property(button, "scale", Vector2.ONE, 0.10)
