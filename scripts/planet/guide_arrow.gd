extends Node2D
## Panah kuning di sekitar pemain yang menunjuk tujuan; hilang bila sudah dekat.
var direction := Vector2.ZERO

func _draw() -> void:
	if direction.length() < 220.0:
		return
	var d := direction.normalized()
	var tip := Vector2(0, 8) + d * 48.0
	var side := d.orthogonal() * 7.0
	var shape := PackedVector2Array([tip + d * 12.0, tip - side, tip + side])
	draw_colored_polygon(shape, Color("#ffd166"))
	draw_polyline(shape + PackedVector2Array([shape[0]]), Color("#3a2c4a"), 2.0)
