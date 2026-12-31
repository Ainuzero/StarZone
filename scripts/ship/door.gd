extends Node2D
## Pintu geser: terbuka saat Ryu atau kru mendekat. Gambar dari assets/ship/walls.
var theme := "lobi"
var kind := "geser"
var vertical := false
var open := 0.0
var _frame: Texture2D
var _leaves: Array[Texture2D] = []

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var dir := "res://assets/ship/walls/%s/" % theme
	if not vertical:
		_frame = load(dir + "kusen_datar_%s.png" % kind)
	for k in 4:
		_leaves.append(load(dir + "pintu_%s_%s_%d.png" % [kind, "tegak" if vertical else "datar", k]))

func _process(delta: float) -> void:
	var near := false
	for n in get_parent().get_children():
		if (n is StarZonePlayer or n is Npc) and (n.position + Vector2(0, 14)).distance_to(position) < (90.0 if kind == "besar" else 62.0):
			near = true
	var next := move_toward(open, 1.0 if near else 0.0, delta * 5.0)
	if next != open:
		open = next
		queue_redraw()

func _draw() -> void:
	var leaf := _leaves[roundi(open * 3.0)]
	if vertical:
		draw_texture(leaf, -leaf.get_size() * 0.5)
		return
	var at := -_frame.get_size() * 0.5
	draw_texture(_frame, at)
	draw_texture(leaf, at + Vector2(16, 22))
