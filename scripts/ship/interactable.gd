extends Area2D
class_name ShipInteractable

@export var display_name := "Interactable"
@export var accent := Color("#38BDF8")
var highlighted := false

func _ready() -> void:
 add_to_group("interactable")
 collision_layer = 0
 collision_mask = 1
 queue_redraw()

func set_highlighted(value: bool) -> void:
 highlighted = value
 queue_redraw()

func interact(_actor: Node2D) -> void:
 print("Star Zone interaction: ", display_name)
 var label := get_node_or_null("Label") as Label
 if label: label.text = display_name + " — OK"

func _draw() -> void:
 var tint := Color("#F59E0B") if highlighted else accent
 draw_rect(Rect2(-14, -14, 28, 28), Color("#101F30"))
 draw_rect(Rect2(-14, -14, 28, 28), tint, false, 2.0)
 draw_rect(Rect2(-7, -7, 14, 14), tint)
