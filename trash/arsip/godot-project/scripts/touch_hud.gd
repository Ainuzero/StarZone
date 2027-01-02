extends CanvasLayer
class_name TouchHUD

signal move_vector_changed(dir: Vector2)
signal sprint_toggled(active: bool)
signal interact_pressed

var _joy_center := Vector2(105, 610)
var _joy_radius := 64.0
var _joy_knob := Vector2.ZERO
var _joy_touch_idx: int = -1
var _sprint_active: bool = false

var _name_label: Label
var _outfit_label: Label
var _room_label: Label
var _dialog_panel: PanelContainer
var _dialog_speaker: Label
var _dialog_text: Label
var _interact_btn: Button
var _sprint_btn: Button
var _joy_draw_ctrl: Control


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	# Top HUD bar
	var top_bar := HBoxContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 18
	top_bar.offset_right = -18
	top_bar.offset_top = 14
	top_bar.add_theme_constant_override("separation", 12)
	add_child(top_bar)

	var left_panel := _make_pill()
	top_bar.add_child(left_panel)
	var left_box := HBoxContainer.new()
	left_box.add_theme_constant_override("separation", 10)
	left_panel.add_child(left_box)

	_name_label = Label.new()
	_name_label.text = "Ryu"
	left_box.add_child(_name_label)

	_outfit_label = Label.new()
	_outfit_label.text = "[KASUAL]"
	_outfit_label.modulate = Color(0.34, 0.84, 1.0)
	left_box.add_child(_outfit_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	var room_panel := _make_pill()
	top_bar.add_child(room_panel)
	_room_label = Label.new()
	_room_label.text = "Kokpit Apollo 01"
	_room_label.modulate = Color(0.95, 0.72, 0.30)
	room_panel.add_child(_room_label)

	# Virtual Joystick Draw Layer (bottom-left)
	_joy_draw_ctrl = Control.new()
	_joy_draw_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_joy_draw_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_draw_ctrl.draw.connect(_on_draw_joystick)
	add_child(_joy_draw_ctrl)

	# Action Pad (bottom-right)
	var pad := VBoxContainer.new()
	pad.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	pad.offset_left = -220
	pad.offset_top = -170
	pad.offset_right = -22
	pad.offset_bottom = -22
	pad.alignment = BoxContainer.ALIGNMENT_END
	pad.add_theme_constant_override("separation", 10)
	add_child(pad)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 12)
	pad.add_child(row)

	_sprint_btn = Button.new()
	_sprint_btn.text = "LARI"
	_sprint_btn.custom_minimum_size = Vector2(72, 72)
	_sprint_btn.pressed.connect(func() -> void:
		_sprint_active = not _sprint_active
		_sprint_btn.modulate = Color(0.34, 0.84, 1.0) if _sprint_active else Color.WHITE
		sprint_toggled.emit(_sprint_active)
	)
	row.add_child(_sprint_btn)

	_interact_btn = Button.new()
	_interact_btn.text = "AKSI"
	_interact_btn.custom_minimum_size = Vector2(92, 92)
	_interact_btn.disabled = true
	_interact_btn.pressed.connect(func() -> void: interact_pressed.emit())
	row.add_child(_interact_btn)

	# Dialogue Box (bottom-center)
	_dialog_panel = _make_pill()
	_dialog_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dialog_panel.offset_left = 220
	_dialog_panel.offset_right = -240
	_dialog_panel.offset_top = -126
	_dialog_panel.offset_bottom = -20
	_dialog_panel.visible = false
	add_child(_dialog_panel)

	var dbox := VBoxContainer.new()
	_dialog_panel.add_child(dbox)
	_dialog_speaker = Label.new()
	_dialog_speaker.modulate = Color(0.95, 0.72, 0.30)
	dbox.add_child(_dialog_speaker)
	_dialog_text = Label.new()
	_dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dbox.add_child(_dialog_text)


func _make_pill() -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.08, 0.14, 0.88)
	sb.border_color = Color(0.83, 0.64, 0.30, 0.7)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(10)
	p.add_theme_stylebox_override("panel", sb)
	return p


func set_player_info(mc_name: String, is_eva: bool, room_name: String) -> void:
	_name_label.text = mc_name
	_outfit_label.text = "[EVA SUIT]" if is_eva else "[KASUAL]"
	_outfit_label.modulate = Color(0.95, 0.72, 0.30) if is_eva else Color(0.34, 0.84, 1.0)
	_room_label.text = room_name


func set_interact_prompt(label_text: String) -> void:
	if label_text.is_empty():
		_interact_btn.text = "AKSI"
		_interact_btn.disabled = true
	else:
		_interact_btn.text = label_text
		_interact_btn.disabled = false


func show_dialog(speaker: String, body: String) -> void:
	_dialog_speaker.text = speaker
	_dialog_text.text = body
	_dialog_panel.visible = true


func hide_dialog() -> void:
	_dialog_panel.visible = false


func is_dialog_visible() -> bool:
	return _dialog_panel.visible


func _input(event: InputEvent) -> void:
	var vp_size := get_viewport().get_visible_rect().size
	_joy_center = Vector2(108, vp_size.y - 108)

	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < vp_size.x * 0.45 and _joy_touch_idx == -1:
			_joy_touch_idx = event.index
			_update_joystick(event.position)
		elif not event.pressed and event.index == _joy_touch_idx:
			_joy_touch_idx = -1
			_joy_knob = Vector2.ZERO
			_joy_draw_ctrl.queue_redraw()
			move_vector_changed.emit(Vector2.ZERO)
		elif event.pressed and _dialog_panel.visible and _dialog_panel.get_global_rect().has_point(event.position):
			hide_dialog()
	elif event is InputEventScreenDrag and event.index == _joy_touch_idx:
		_update_joystick(event.position)


func _update_joystick(pos: Vector2) -> void:
	var delta := pos - _joy_center
	if delta.length() > _joy_radius:
		delta = delta.normalized() * _joy_radius
	_joy_knob = delta
	_joy_draw_ctrl.queue_redraw()
	move_vector_changed.emit(delta / _joy_radius if delta.length() > 8.0 else Vector2.ZERO)


func _on_draw_joystick() -> void:
	var vp_size := get_viewport().get_visible_rect().size
	_joy_center = Vector2(108, vp_size.y - 108)
	_joy_draw_ctrl.draw_circle(_joy_center, _joy_radius, Color(0.06, 0.10, 0.18, 0.45))
	_joy_draw_ctrl.draw_arc(_joy_center, _joy_radius, 0, TAU, 36, Color(0.60, 0.72, 0.88, 0.45), 2.0)
	_joy_draw_ctrl.draw_circle(_joy_center + _joy_knob, 26.0, Color(0.95, 0.72, 0.30, 0.85))
