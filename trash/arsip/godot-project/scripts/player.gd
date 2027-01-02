extends CharacterBody2D
class_name PlayerMC

signal outfit_changed(is_eva: bool)

@export var walk_speed: float = 112.0
@export var run_speed: float = 175.0
@export var mc_name: String = "Ryu"

const TEX_CASUAL := preload("res://assets/sprites/ryu-casual.png")
const TEX_EVA := preload("res://assets/sprites/ryu-eva.png")

@onready var sprite: Sprite2D = $Sprite2D

var is_eva: bool = false
var touch_dir: Vector2 = Vector2.ZERO
var touch_sprint: bool = false
var facing: int = 3 # 0: up, 1: left, 2: down, 3: right (matches LPC rows)
var anim_time: float = 0.0
var movement_locked: bool = false


func _ready() -> void:
	sprite.texture = TEX_CASUAL
	sprite.hframes = 9
	sprite.vframes = 8
	sprite.offset = Vector2(0, -22)


func set_touch_move(dir: Vector2) -> void:
	touch_dir = dir


func set_touch_sprint(active: bool) -> void:
	touch_sprint = active


func toggle_eva_suit() -> bool:
	is_eva = not is_eva
	sprite.texture = TEX_EVA if is_eva else TEX_CASUAL
	outfit_changed.emit(is_eva)
	return is_eva


func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity = Vector2.ZERO
		_update_animation(false, false, delta)
		return

	var input_vec := touch_dir
	if input_vec.length() < 0.08:
		input_vec = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	var moving := input_vec.length() > 0.08
	var sprinting := touch_sprint or Input.is_action_pressed("sprint")

	if moving:
		var norm := input_vec.normalized()
		var speed := run_speed if sprinting else walk_speed
		velocity = norm * speed
		if absf(norm.x) > absf(norm.y):
			facing = 3 if norm.x > 0.0 else 1
		else:
			facing = 2 if norm.y > 0.0 else 0
	else:
		velocity = Vector2.ZERO

	move_and_slide()
	_update_animation(moving, sprinting, delta)


func _update_animation(moving: bool, sprinting: bool, delta: float) -> void:
	if moving:
		anim_time += delta * (13.0 if sprinting else 9.0)
		var col := int(anim_time) % 9
		sprite.frame = facing * 9 + col
	else:
		anim_time += delta * 2.2
		var col := int(anim_time) % 2
		sprite.frame = (4 + facing) * 9 + col
