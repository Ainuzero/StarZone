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
