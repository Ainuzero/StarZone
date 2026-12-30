extends Node2D
## Pintu geser: terbuka saat Ryu atau kru mendekat.
var width := 56.0
var vertical := false
var open := 0.0

func _process(delta: float) -> void:
	var near := false
	for n in get_parent().get_children():
		if (n is StarZonePlayer or n is Npc) and (n.position + Vector2(0, 14)).distance_to(position) < 60.0:
			near = true
	var next := move_toward(open, 1.0 if near else 0.0, delta * 4.0)
	if next != open:
		open = next
		queue_redraw()

func _draw() -> void:
	if vertical:
		draw_set_transform(Vector2.ZERO, PI / 2.0)
	var half := width * 0.5 * (1.0 - open * 0.92)
	for x in [-width * 0.5, width * 0.5 - half]:
		draw_rect(Rect2(x, -9, half, 18), Color("8d9ab0"))
		draw_rect(Rect2(x, -9, half, 18), Color("2d3646"), false, 2.0)
		draw_rect(Rect2(x + 2, -2, maxf(half - 4.0, 0.0), 3), Color("38bdf8") if open > 0.5 else Color("e07a24"))
