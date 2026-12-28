extends Area2D
class_name ShipInteractable

@export var display_name := "Interactable"
@export var accent := Color("#38BDF8")
var highlighted := false

func _ready() -> void:
 add_to_group("interactable")
 collision_layer = 2
 collision_mask = 0
 queue_redraw()

func set_highlighted(value: bool) -> void:
 highlighted = value
 queue_redraw()

func interact(actor: Node2D) -> void:
 print("Star Zone interaction: ", display_name)
 var action := "open_stand"
 if display_name.contains("Med-Pod"):
  action = "sleep"
 if actor.has_method("play_action"):
  actor.play_action(action, 1.0)
 var label := get_node_or_null("Label") as Label
 if label: label.text = display_name + " — OK"

func _draw() -> void:
 var tint := Color("#F59E0B") if highlighted else accent
 draw_rect(Rect2(-14, -14, 28, 28), Color("#101F30"))
 draw_rect(Rect2(-14, -14, 28, 28), tint, false, 2.0)
 if display_name.contains("Cockpit"):
  draw_rect(Rect2(-10, -8, 20, 12), Color("#38BDF8"))
  draw_rect(Rect2(-7, -5, 14, 6), Color("#071321"))
  draw_circle(Vector2(0, 9), 2.0, Color("#F59E0B"))
 elif display_name.contains("Med-Pod"):
  draw_rect(Rect2(-11, -7, 22, 14), Color("#DCE6F0"))
  draw_rect(Rect2(-8, -5, 7, 5), Color("#38BDF8"))
  draw_line(Vector2(-12, 9), Vector2(12, 9), tint, 2.0)
 else:
  draw_rect(Rect2(-9, -11, 18, 22), Color("#26394D"))
  draw_line(Vector2(-5, -8), Vector2(-5, 8), tint, 2.0)
  draw_circle(Vector2(4, 0), 1.5, Color("#F59E0B"))
