extends Node2D

@onready var player: StarZonePlayer = $ShipInterior/Player
@onready var hud: StarZoneMobileHUD = $MobileHUD

func _ready() -> void:
 hud.move_vector_changed.connect(player.set_mobile_vector)
 hud.interact_pressed.connect(player.request_interaction)
 hud.attack_pressed.connect(_on_attack)
 hud.crouch_pressed.connect(_on_crouch)

func _on_attack() -> void:
 player.play_action("unarmed_combo", 0.65)

func _on_crouch() -> void:
 player.set_posture("crouch")

func _unhandled_key_input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo:
  if event.keycode == KEY_ESCAPE or event.keycode == KEY_BACK:
   get_viewport().set_input_as_handled()
   get_tree().quit()
