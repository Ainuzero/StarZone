extends Node
## Autoload: memasang tampilan HD-2D di planet dan interior pesawat. Gameplay tetap 2D.
const View := preload("res://scripts/camera/hd2d_cine.gd")
const ShipView := preload("res://scripts/camera/hd2d_ship3d.gd")

## Pengganti `surface` untuk kapal.
class Proxy extends Node2D:
	var world: Node2D
	var player: Node2D
	var _pod: Node2D

func _enter_tree() -> void:
	if DisplayServer.get_name() != "headless":
		get_tree().node_added.connect(_added)

func _added(n: Node) -> void:
	var s: Script = n.get_script()
	if s == null:
		return
	if s.resource_path == "res://scripts/planet/surface.gd":
		n.ready.connect(_attach.bind(n), CONNECT_ONE_SHOT)
	elif s.resource_path == "res://scripts/ship/ship.gd":
		n.ready.connect(_attach_ship.bind(n), CONNECT_ONE_SHOT)

func _attach(surface: Node) -> void:
	var v := View.new()
	v.surface = surface
	surface.add_child(v)

func _attach_ship(ship: Node2D) -> void:
	var proxy := Proxy.new()
	proxy.world = ship
	var v := ShipView.new()
	v.surface = proxy
	proxy.add_child(v)
	ship.add_child.call_deferred(proxy)
