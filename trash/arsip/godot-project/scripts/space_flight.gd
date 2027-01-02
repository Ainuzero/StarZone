extends Node2D
class_name SpaceFlightScene

@export var max_speed: float = 240.0
@export var accel: float = 260.0
@export var turn_speed: float = 4.2

const TEX_SHIP := preload("res://assets/sliced/apollo01-exterior.png")

var _ship: Node2D
var _ship_sprite: Sprite2D
var _vel: Vector2 = Vector2.ZERO
var _autopilot_target: Vector2 = Vector2.ZERO
var _autopilot_name: String = ""
var _autopilot_active: bool = false
var _joy_dir: Vector2 = Vector2.ZERO
var _joy_idx: int = -1
var _joy_center := Vector2(108, 610)
var _joy_knob := Vector2.ZERO
var _joy_ctrl: Control
var _status_label: Label
var _map_panel: PanelContainer

const PLANETS := [
	{ "name": "Aethel Prime", "pos": Vector2(1450, -680), "color": Color("4ade80"), "r": 72.0 },
	{ "name": "Kharos IV", "pos": Vector2(-1200, 920), "color": Color("f59e0b"), "r": 84.0 },
	{ "name": "Nereia", "pos": Vector2(2150, 1180), "color": Color("60a5fa"), "r": 68.0 },
	{ "name": "Valkyra Frost", "pos": Vector2(-1900, -1100), "color": Color("c4b5fd"), "r": 78.0 },
]


func _ready() -> void:
	_build_space_world()
	_build_hud()


func _build_space_world() -> void:
	# Background starfield
	var bg := CanvasLayer.new()
	bg.layer = -10
	add_child(bg)
	var space_rect := ColorRect.new()
	space_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	space_rect.color = Color("050914")
	bg.add_child(space_rect)

	var stars := Node2D.new()
	add_child(stars)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4201
	for i in range(420):
		var dot := ColorRect.new()
		dot.size = Vector2(2, 2) if i % 5 == 0 else Vector2(1, 1)
		dot.position = Vector2(rng.randf_range(-3200, 3200), rng.randf_range(-2400, 2400))
		dot.color = Color(0.85, 0.92, 1.0, rng.randf_range(0.35, 0.95))
		stars.add_child(dot)

	for p in PLANETS:
		var planet := Node2D.new()
		planet.position = p["pos"]
		planet.set_meta("color", p["color"])
		planet.set_meta("radius", p["r"])
		planet.draw.connect(func() -> void:
			planet.draw_circle(Vector2.ZERO, p["r"], p["color"])
			planet.draw_arc(Vector2.ZERO, p["r"] + 10.0, 0, TAU, 48, Color(1, 1, 1, 0.25), 2.0)
		)
		add_child(planet)

	_ship = Node2D.new()
	add_child(_ship)
	_ship_sprite = Sprite2D.new()
	_ship_sprite.texture = TEX_SHIP
	_ship_sprite.scale = Vector2(0.55, 0.55)
	_ship.add_child(_ship_sprite)

	var cam := Camera2D.new()
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	_ship.add_child(cam)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 18
	top.offset_right = -18
	top.offset_top = 14
	top.add_theme_constant_override("separation", 10)
	hud.add_child(top)

	_status_label = Label.new()
	_status_label.text = "APOLLO 01 — MANUAL FLIGHT"
	top.add_child(_status_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)

	var btn_map := Button.new()
	btn_map.text = "PETA GALAKSI"
	btn_map.pressed.connect(func() -> void: _map_panel.visible = not _map_panel.visible)
	top.add_child(btn_map)

	var btn_enter := Button.new()
	btn_enter.text = "MASUK KOKPIT"
	btn_enter.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/Apollo01.tscn"))
	top.add_child(btn_enter)

	# Galaxy Auto-Pilot Panel
	_map_panel = PanelContainer.new()
	_map_panel.set_anchors_preset(Control.PRESET_CENTER)
	_map_panel.custom_minimum_size = Vector2(460, 260)
	_map_panel.visible = false
	hud.add_child(_map_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_map_panel.add_child(vbox)

	var title := Label.new()
	title.text = "Pilih Waypoint Auto-Pilot:"
	vbox.add_child(title)

	for p in PLANETS:
		var b := Button.new()
		b.text = "Auto-Pilot → %s" % p["name"]
		b.pressed.connect(func() -> void:
			_autopilot_target = p["pos"]
			_autopilot_name = p["name"]
			_autopilot_active = true
			_map_panel.visible = false
		)
		vbox.add_child(b)

	_joy_ctrl = Control.new()
	_joy_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_joy_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_ctrl.draw.connect(_draw_joy)
	hud.add_child(_joy_ctrl)


func _physics_process(delta: float) -> void:
	var input_vec := _joy_dir
	if input_vec.length() < 0.08:
		input_vec = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# Manual input cancels autopilot immediately
	if input_vec.length() > 0.12:
		_autopilot_active = false
		var desired := input_vec.normalized()
		_vel = _vel.move_toward(desired * max_speed, accel * delta)
		_ship.rotation = lerp_angle(_ship.rotation, desired.angle(), turn_speed * delta)
		_status_label.text = "APOLLO 01 — MANUAL FLIGHT"
	elif _autopilot_active:
		var to_target := _autopilot_target - _ship.position
		var dist := to_target.length()
		if dist < 95.0:
			_autopilot_active = false
			_vel = Vector2.ZERO
			_status_label.text = "TIBA DI ORBIT: %s" % _autopilot_name.to_upper()
		else:
			var dir := to_target.normalized()
			_ship.rotation = lerp_angle(_ship.rotation, dir.angle(), turn_speed * delta)
			_vel = _vel.move_toward(dir * max_speed, accel * delta)
			_status_label.text = "AUTO-PILOT → %s (%d m)" % [_autopilot_name.to_upper(), int(dist)]
	else:
		_vel = _vel.move_toward(Vector2.ZERO, accel * 0.45 * delta)

	_ship.position += _vel * delta


func _input(event: InputEvent) -> void:
	var vp := get_viewport().get_visible_rect().size
	_joy_center = Vector2(108, vp.y - 108)
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < vp.x * 0.45 and _joy_idx == -1:
			_joy_idx = event.index
			_update_joy(event.position)
		elif not event.pressed and event.index == _joy_idx:
			_joy_idx = -1
			_joy_knob = Vector2.ZERO
			_joy_dir = Vector2.ZERO
			_joy_ctrl.queue_redraw()
	elif event is InputEventScreenDrag and event.index == _joy_idx:
		_update_joy(event.position)


func _update_joy(pos: Vector2) -> void:
	var d := pos - _joy_center
	if d.length() > 64.0:
		d = d.normalized() * 64.0
	_joy_knob = d
	_joy_dir = d / 64.0 if d.length() > 8.0 else Vector2.ZERO
	_joy_ctrl.queue_redraw()


func _draw_joy() -> void:
	var vp := get_viewport().get_visible_rect().size
	_joy_center = Vector2(108, vp.y - 108)
	_joy_ctrl.draw_circle(_joy_center, 64.0, Color(0.06, 0.10, 0.18, 0.45))
	_joy_ctrl.draw_arc(_joy_center, 64.0, 0, TAU, 36, Color(0.34, 0.84, 1.0, 0.5), 2.0)
	_joy_ctrl.draw_circle(_joy_center + _joy_knob, 26.0, Color(0.34, 0.84, 1.0, 0.85))
