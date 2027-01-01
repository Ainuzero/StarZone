extends Node
## Autoload: memasang tampilan HD-2D di atas permukaan planet. Gameplay tetap 2D.
const View := preload("res://scripts/camera/hd2d_view.gd")

func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		get_tree().node_added.connect(_added)

func _added(n: Node) -> void:
	var s: Script = n.get_script()
	if s != null and s.resource_path == "res://scripts/planet/surface.gd":
		n.ready.connect(_attach.bind(n), CONNECT_ONE_SHOT)

func _attach(surface: Node) -> void:
	var v := View.new()
	v.surface = surface
	surface.add_child(v)
