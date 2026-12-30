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

var _info := Label.new()
var _run := false
var _stick := Vector2.ZERO

func bind(player: StarZonePlayer) -> void:
 move_vector_changed.connect(player.set_mobile_vector)
 interact_pressed.connect(player.request_interaction)
 crouch_pressed.connect(func():
  _run = not _run
  player.move_speed = 190.0 if _run else 115.0
  crouch_button.modulate = Color("#F59E0B") if _run else Color.WHITE)

func set_status(energy: float, o2: float, info: String) -> void:
 $SafeRoot/StatusPanel/StatusMargin/Vitals/EnergyBar.value = energy
 $SafeRoot/StatusPanel/StatusMargin/Vitals/O2Bar.value = o2
 _info.text = info

func _ready() -> void:
 interact_button.text = "AKSI"
 attack_button.text = "TAS"
 crouch_button.text = "LARI"
 for bar in [["HPBar", "#ef4444"], ["O2Bar", "#38bdf8"], ["EnergyBar", "#f59e0b"]]:
  var fill := StyleBoxFlat.new()
  fill.bg_color = Color(bar[1])
  fill.set_corner_radius_all(3)
  get_node("SafeRoot/StatusPanel/StatusMargin/Vitals/" + bar[0]).add_theme_stylebox_override("fill", fill)
  var bg := StyleBoxFlat.new()
  bg.bg_color = Color(0.09, 0.13, 0.18, 0.9)
  bg.set_corner_radius_all(3)
  get_node("SafeRoot/StatusPanel/StatusMargin/Vitals/" + bar[0]).add_theme_stylebox_override("background", bg)
 _info.position = Vector2(150, 12)
 _info.add_theme_font_size_override("font_size", 12)
 _info.add_theme_constant_override("outline_size", 4)
 _info.add_theme_color_override("font_outline_color", Color("#071321"))
 _info.add_theme_color_override("font_color", Color("#C7E6FF"))
 safe_root.add_child(_info)
 for c in [joystick, interact_button, attack_button, crouch_button]:
  c.add_to_group("no_pinch")
 _apply_safe_area()
 get_viewport().size_changed.connect(_apply_safe_area)
 interact_button.pressed.connect(func(): interact_pressed.emit(); _press_feedback(interact_button))
 attack_button.pressed.connect(func(): attack_pressed.emit(); _press_feedback(attack_button))
 crouch_button.pressed.connect(func(): crouch_pressed.emit(); _press_feedback(crouch_button))
 joystick.gui_input.connect(_on_joystick_input)
 joystick.draw.connect(_draw_joystick)
 joystick.queue_redraw()

# Button hanya membaca jari pertama; jari kedua dst. ditangani di sini.
func _input(event: InputEvent) -> void:
 if get_tree().get_first_node_in_group("modal"): return
 if event is InputEventScreenTouch and event.pressed and event.index > 0:
  for b in [interact_button, attack_button, crouch_button]:
   if b.get_global_rect().has_point(event.position):
    b.pressed.emit()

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
  if not event.pressed:
   _stick = Vector2.ZERO
   joystick.queue_redraw()
   move_vector_changed.emit(Vector2.ZERO)
 elif event is InputEventScreenDrag:
  var drag_event := event as InputEventScreenDrag
  var center: Vector2 = joystick.size * 0.5
  var vector: Vector2 = (drag_event.position - center) / maxf(joystick.size.x * 0.36, 1.0)
  _stick = vector.limit_length()
  joystick.queue_redraw()
  move_vector_changed.emit(_stick)

func _draw_joystick() -> void:
 var center := joystick.size * 0.5
 # Lingkaran dasar teal gelap + cincin cyan (gaya panel 1127674)
 joystick.draw_circle(center, 47.0, Color(0.02, 0.05, 0.08, 0.70))
 joystick.draw_arc(center, 47.0, 0.0, TAU, 40, Color(0.16, 0.45, 0.60, 0.9), 2.0)
 joystick.draw_arc(center, 40.0, 0.0, TAU, 40, Color(0.10, 0.28, 0.38, 0.8), 1.5)
 # Bidik silang tipis
 for a in [0.0, PI * 0.5]:
  var d := Vector2(cos(a), sin(a)) * 38.0
  joystick.draw_line(center - d, center + d, Color(0.16, 0.45, 0.60, 0.35), 1.0)
 # Posisi knob mengikuti input
 var knob := center + _stick * joystick.size.x * 0.30
 joystick.draw_circle(knob, 19.0, Color(0.05, 0.12, 0.18, 0.95))
 joystick.draw_arc(knob, 19.0, 0.0, TAU, 32, Color(0.30, 0.85, 1.0, 0.95), 2.5)
 joystick.draw_circle(knob, 7.0, Color(0.22, 0.74, 0.97, 0.85))

func _press_feedback(button: Button) -> void:
 var tween := create_tween()
 button.scale = Vector2.ONE
 tween.tween_property(button, "scale", Vector2(0.92, 0.92), 0.05)
 tween.tween_property(button, "scale", Vector2.ONE, 0.10)
