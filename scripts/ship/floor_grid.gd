extends Node2D

func _draw() -> void:
 var grid := Color(0.12, 0.22, 0.32, 0.72)
 for x in range(16, 640, 32):
  draw_line(Vector2(x, 16), Vector2(x, 344), grid, 1.0)
 for y in range(16, 360, 32):
  draw_line(Vector2(16, y), Vector2(624, y), grid, 1.0)
 draw_rect(Rect2(30, 30, 270, 300), Color(0.05, 0.11, 0.17, 0.45), false, 2.0)
 draw_rect(Rect2(330, 30, 280, 300), Color(0.05, 0.11, 0.17, 0.45), false, 2.0)
 draw_line(Vector2(300, 180), Vector2(330, 180), Color("#38BDF8"), 3.0)
