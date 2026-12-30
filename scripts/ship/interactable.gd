extends Area2D
class_name ShipInteractable

@export var display_name := "Interactable"
@export var accent := Color("#38BDF8")
var highlighted := false
signal used

func _ready() -> void:
 add_to_group("interactable")
 collision_layer = 2
 collision_mask = 0
 queue_redraw()

func set_highlighted(value: bool) -> void:
 highlighted = value
 queue_redraw()

func interact(actor: Node2D) -> void:
 used.emit()
 print("Star Zone interaction: ", display_name)
 var label := get_node_or_null("Label") as Label
 if label: label.modulate = Color("#F59E0B")

func _draw() -> void:
 # Cincin lantai sebagai penanda interaksi.
 draw_set_transform(Vector2(0, 14), 0.0, Vector2(1.0, 0.4))
 draw_arc(Vector2.ZERO, 26.0, 0.0, TAU, 40, Color("#F59E0B") if highlighted else Color(accent, 0.6), 3.0 if highlighted else 1.5)
