class_name Npc
extends Area2D
## NPC di kapal: berkeliaran, berhenti saat didekati, bisa diajak bicara.

signal talked(npc: Npc)

var data: Dictionary
var walkable: Callable
var highlighted := false
var _sprite := AnimatedSprite2D.new()
var _target := Vector2.ZERO
var _wait := 1.0
var _dir := "down"

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 2
	collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 20.0
	add_child(shape)
	var sheet := NpcGenerator.build_sheet(data)
	var frames := SpriteFrames.new()
	var dirs := ["up", "left", "down", "right"]
	for row in 4:
		for kind in ["idle", "walk"]:
			var anim: String = kind + "_" + dirs[row]
			frames.add_animation(anim)
			frames.set_animation_speed(anim, 8.0)
			for col in (range(1, 9) if kind == "walk" else range(0, 1)):
				var f := AtlasTexture.new()
				f.atlas = sheet
				f.region = Rect2(col * 64, row * 64, 64, 64)
				frames.add_frame(anim, f)
	_sprite.sprite_frames = frames
	_sprite.position = Vector2(0, -12)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	var label := Label.new()
	label.text = data.name
	label.position = Vector2(-40, -52)
	label.size = Vector2(80, 14)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color("#071321"))
	add_child(label)
	_sprite.play("idle_down")
	_target = position

func _physics_process(delta: float) -> void:
	_wait -= delta
	if highlighted or _wait > 0.0:
		_sprite.play("idle_" + _dir)
		return
	var step := position.move_toward(_target, 40.0 * delta)
	if position.distance_to(_target) < 2.0 or not walkable.call(step + Vector2(0, 14)):
		_wait = randf_range(1.5, 4.0)
		var axis: Vector2 = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN].pick_random()
		_target = position + axis * randf_range(30.0, 110.0)
		return
	var v := step - position
	_dir = ("right" if v.x > 0 else "left") if absf(v.x) > absf(v.y) else ("down" if v.y > 0 else "up")
	position = step
	_sprite.play("walk_" + _dir)

func set_highlighted(value: bool) -> void:
	highlighted = value
	queue_redraw()

func interact(actor: Node2D) -> void:
	var v := actor.position - position
	_dir = ("right" if v.x > 0 else "left") if absf(v.x) > absf(v.y) else ("down" if v.y > 0 else "up")
	talked.emit(self)

func _draw() -> void:
	draw_set_transform(Vector2(0, 16), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.4))
	if highlighted:
		draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 32, Color("#F59E0B"), 2.0)
