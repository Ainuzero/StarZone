extends CanvasLayer
class_name StarZoneMobileHUD

const Cozy := preload("res://scripts/ui/cozy.gd")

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
var _o2: ProgressBar
var _energy: ProgressBar
var _run := false
var _stick := Vector2.ZERO

func bind(player: StarZonePlayer) -> void:
 move_vector_changed.connect(player.set_mobile_vector)
 interact_pressed.connect(player.request_interaction)
 crouch_pressed.connect(func():
  _run = not _run
  player.move_speed = 190.0 if _run else 115.0
  crouch_button.modulate = Color("#ffb08a") if _run else Color.WHITE)

func set_status(energy: float, o2: float, info: String) -> void:
 _energy.value = energy
 _o2.value = o2
 _info.text = info

func _ready() -> void:
 interact_button.text = "AKSI"
 attack_button.text = "TAS"
 crouch_button.text = "LARI"
 _build_vitals()
 for d in [[interact_button, "aksi", "#ff9d7a", 42], [attack_button, "tas", "#8fd6b4", 22], [crouch_button, "lari", "#ffd166", 22]]:
  Cozy.skin(d[0], Color(d[2]), d[3])
  Cozy.icon(d[0], d[1], 32)
  d[0].icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
  d[0].vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
  d[0].custom_minimum_size = Vector2(84, 84) if d[0] == interact_button else Vector2(68, 68)
  d[0].add_theme_color_override("font_color", Cozy.INK)
 _info.position = Vector2(172, 14)
 _info.add_theme_font_size_override("font_size", 12)
 _info.add_theme_color_override("font_color", Cozy.INK)
 _info.add_theme_stylebox_override("normal", Cozy.box(Cozy.CREAM, 14, 4))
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
 joystick.draw_circle(center, 48.0, Cozy.NIGHT)
 joystick.draw_arc(center, 48.0, 0.0, TAU, 48, Color("#f2d9b1"), 3.0, true)
 for i in 4:
  joystick.draw_circle(center + Vector2.from_angle(i * PI * 0.5) * 37.0, 3.0, Color("#ffd166"))
 var knob := center + _stick * joystick.size.x * 0.30
 joystick.draw_circle(knob + Vector2(0, 3), 21.0, Cozy.INK)
 joystick.draw_circle(knob, 19.0, Color("#ff9d7a"))
 joystick.draw_circle(knob + Vector2(-6, -7), 5.0, Cozy.CREAM)
 joystick.draw_arc(knob, 25.0, 0.35, PI - 0.35, 20, Cozy.CREAM, 3.0, true)

func _build_vitals() -> void:
 var panel: Panel = $SafeRoot/StatusPanel
 panel.add_theme_stylebox_override("panel", Cozy.box(Cozy.NIGHT, 16, 4, Color("#f2d9b1")))
 panel.scale = Vector2.ONE
 panel.size = Vector2(154, 70)
 var list: VBoxContainer = $SafeRoot/StatusPanel/StatusMargin/Vitals
 list.add_theme_constant_override("separation", 3)
 for d in [["HP", "hp", "#ff7f7a"], ["O2", "o2", "#7cc6e8"], ["Energy", "energi", "#ffd166"]]:
  list.get_node(d[0]).visible = false
  var bar: ProgressBar = list.get_node(d[0] + "Bar")
  var row := HBoxContainer.new()
  var pic := TextureRect.new()
  pic.texture = load("res://assets/ui/cozy/%s.png" % d[1])
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  pic.custom_minimum_size = Vector2(16, 16)
  list.add_child(row)
  row.add_child(pic)
  list.remove_child(bar)
  row.add_child(bar)
  bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
  bar.custom_minimum_size = Vector2(0, 10)
  bar.add_theme_stylebox_override("fill", Cozy.box(Color(d[2]), 5, 2))
  bar.add_theme_stylebox_override("background", Cozy.box(Color("#241c30"), 5, 2))
  if d[0] == "O2": _o2 = bar
  if d[0] == "Energy": _energy = bar

func _press_feedback(button: Button) -> void:
 var tween := create_tween()
 button.scale = Vector2.ONE
 tween.tween_property(button, "scale", Vector2(0.92, 0.92), 0.05)
 tween.tween_property(button, "scale", Vector2.ONE, 0.10)
