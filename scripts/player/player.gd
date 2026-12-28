extends CharacterBody2D
class_name StarZonePlayer

signal interaction_requested
signal target_changed(target: Node2D)

@export var move_speed := 115.0
@export var room_bounds := Rect2(16, 16, 608, 328)

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var weapon_socket: Marker2D = $WeaponSocket
@onready var detector: Area2D = $InteractionDetector
@onready var camera: Camera2D = $Camera2D

var facing := Vector2.DOWN
var mobile_vector := Vector2.ZERO
var current_target: Node2D
var posture := "stand"
var action_lock_remaining := 0.0

const CORE_ANIMS := ["idle_down","idle_up","idle_left","idle_right","walk_down","walk_up","walk_left","walk_right","crouch","jump","roll","open_stand","open_crouch"]
const LIFE_ANIMS := ["sit","sit_cross_legged","eat_stand","eat_sit","crawl","prone","sleep","faint","dead"]
const COMBAT_ANIMS := ["unarmed_punch","unarmed_kick","unarmed_block","unarmed_combo","katana_slash_up","katana_slash_side","katana_thrust","katana_block","katana_combo","gun_aim","gun_shoot","gun_reload"]

func _ready() -> void:
 _ensure_animation_slots()
 detector.area_entered.connect(_on_area_entered)
 detector.area_exited.connect(_on_area_exited)
 camera.position_smoothing_enabled = true
 camera.position_smoothing_speed = 7.0
 _update_weapon_socket()

func _physics_process(delta: float) -> void:
 action_lock_remaining = maxf(0.0, action_lock_remaining - delta)
 if Input.is_action_just_pressed("interact"): request_interaction()
 if Input.is_action_just_pressed("attack"): play_action("unarmed_combo", 0.65)
 if Input.is_action_just_pressed("crouch"): set_posture("crouch")
 var keyboard := Input.get_vector("move_left", "move_right", "move_up", "move_down")
 var input_vector := (keyboard + mobile_vector).limit_length()
 velocity = input_vector * move_speed
 if input_vector.length_squared() > 0.01:
  facing = _cardinal(input_vector)
  posture = "stand"
 move_and_slide()
 global_position.x = clampf(global_position.x, room_bounds.position.x, room_bounds.end.x)
 global_position.y = clampf(global_position.y, room_bounds.position.y, room_bounds.end.y)
 _update_weapon_socket()
 if action_lock_remaining <= 0.0:
  _update_animation(input_vector)
 queue_redraw()

func set_mobile_vector(value: Vector2) -> void:
 mobile_vector = value.limit_length()

func _cardinal(v: Vector2) -> Vector2:
 if absf(v.x) > absf(v.y):
  return Vector2.RIGHT if v.x > 0 else Vector2.LEFT
 return Vector2.DOWN if v.y > 0 else Vector2.UP

func _update_animation(v: Vector2) -> void:
 var dir := "down"
 if facing == Vector2.UP: dir = "up"
 elif facing == Vector2.LEFT: dir = "left"
 elif facing == Vector2.RIGHT: dir = "right"
 var anim := ("walk_" if v.length_squared() > 0.01 else "idle_") + dir
 if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim) and sprite.sprite_frames.get_frame_count(anim) > 0:
  if sprite.animation != anim: sprite.play(anim)
 else:
  sprite.stop()

func _ensure_animation_slots() -> void:
 if sprite.sprite_frames == null: sprite.sprite_frames = SpriteFrames.new()
 for anim in CORE_ANIMS + LIFE_ANIMS + COMBAT_ANIMS:
  if not sprite.sprite_frames.has_animation(anim):
   sprite.sprite_frames.add_animation(anim)
  sprite.sprite_frames.set_animation_speed(anim, 8.0)
 sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func play_action(animation_name: String, duration: float = 0.7) -> void:
 posture = animation_name
 action_lock_remaining = duration
 if sprite.sprite_frames and sprite.sprite_frames.has_animation(animation_name) and sprite.sprite_frames.get_frame_count(animation_name) > 0:
  sprite.play(animation_name)

func _update_weapon_socket() -> void:
 weapon_socket.position = facing * 13.0 + Vector2(0, -2)
 weapon_socket.rotation = facing.angle()

func request_interaction() -> void:
 if is_instance_valid(current_target) and current_target.has_method("interact"):
  current_target.interact(self)
 else:
  interaction_requested.emit()

func set_posture(next_posture: String) -> void:
 play_action(next_posture, 1.0)

func _on_area_entered(area: Area2D) -> void:
 if area.is_in_group("interactable"):
  current_target = area
  target_changed.emit(area)
  if area.has_method("set_highlighted"): area.set_highlighted(true)

func _on_area_exited(area: Area2D) -> void:
 if area == current_target:
  if area.has_method("set_highlighted"): area.set_highlighted(false)
  current_target = null
  target_changed.emit(null)

func _draw() -> void:
 # Procedural stand-in until the 48x48 animation atlas is imported.
 draw_rect(Rect2(-8, -2, 16, 13), Color("#F1F5F9"))
 draw_rect(Rect2(-9, -1, 18, 14), Color("#172536"), false, 1.0)
 draw_rect(Rect2(-7, -17, 14, 13), Color("#F1F5F9"))
 draw_rect(Rect2(-8, -18, 16, 14), Color("#172536"), false, 1.0)
 draw_rect(Rect2(-7, -19, 14, 4), Color("#202A39"))
 draw_rect(Rect2(-6, -5, 12, 3), Color("#DC2626"))
 draw_rect(Rect2(-3, -2, 6, 3), Color("#F59E0B"))
 draw_rect(Rect2(-7, 11, 5, 6), Color("#334155"))
 draw_rect(Rect2(2, 11, 5, 6), Color("#334155"))
