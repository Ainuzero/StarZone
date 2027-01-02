extends "res://scripts/camera/hd2d_ship.gd"
## Perabot rendah direbahkan di atas balok, dinding dan pintu jadi benda 3D.
const LOW := ["bed", "bunk", "dining", "briefing"]
const WALL_H := 1.5
var _doors := {}

func _build_button() -> void:
    super()
    (get_child(get_child_count() - 1).get_child(0) as Button).text = "HD v7"

func _update(n: Node, m: Node3D, feet: float, order: int, tint: Color) -> void:
    super(n, m, feet, order, tint)
    if not (n is Sprite2D) or n.texture == null:
        return
    var key: String = n.texture.resource_path.get_file().get_basename().get_slice("@", 0)
    if not LOW.has(key):
        return
    var s: Sprite3D = m as Sprite3D
    var size: Vector2 = n.texture.get_size() / U
    var c: Vector2 = n.global_transform * n.get_rect().get_center()
    s.rotation_degrees = Vector3(-90, 0, 0)
    s.scale = Vector3.ONE
    s.position = Vector3(c.x / U, 0.55, c.y / U)
    if s.get_child_count() == 0:
        _box(s, Vector3(size.x * 0.86, size.y * 0.86, 0.5), Vector3(0, 0, -0.28), Color(0.45, 0.50, 0.62))

func _raise_wall(wall: Sprite2D, seen: Dictionary) -> void:
    var id: int = wall.get_instance_id()
    seen[id] = true
    if _walls.has(id):
        return
    var size: Vector2 = wall.texture.get_size() / U
    var c: Vector2 = (wall.global_transform * wall.get_rect().get_center()) / U
    var holder := Node3D.new()
    holder.position = Vector3(c.x, 0, c.y)
    _root.add_child(holder)
    _walls[id] = holder
    var body := Color(0.52, 0.57, 0.68)
    var cap := Color(0.88, 0.90, 0.94)
    if size.x >= size.y:
        var south: float = size.y * 0.5 - 0.2
        _box(holder, Vector3(size.x, WALL_H, 0.35), Vector3(0, WALL_H * 0.5, south - 0.18), body)
        var face: Sprite3D = _sprite(wall.texture)
        face.flip_h = wall.flip_h
        face.scale.y = WALL_H / size.y
        face.position = Vector3(0, WALL_H * 0.5, south + 0.01)
        holder.add_child(face)
        _box(holder, Vector3(size.x, 0.08, 0.42), Vector3(0, WALL_H, south - 0.17), cap)
    else:
        _box(holder, Vector3(size.x, WALL_H, size.y), Vector3(0, WALL_H * 0.5, 0), body)
        _box(holder, Vector3(size.x + 0.08, 0.08, size.y), Vector3(0, WALL_H, 0), cap)

func _process(delta: float) -> void:
    super(delta)
    if not _active:
        return
    var ship: Node2D = surface.world
    var player: Node2D = ship.get_node_or_null("Player")
    var seen := {}
    for i: int in ship.nodes.size():
        var p: Dictionary = ship.parts[ship.layout[i][0]]
        if p.kind != "door" or player == null:
            continue
        var door: Node2D = ship.nodes[i]
        door.visibility_layer = 2
        var id: int = door.get_instance_id()
        seen[id] = true
        var wide: float = (float(p.h) if p.vertical else float(p.w)) / U
        if not _doors.has(id):
            var holder := Node3D.new()
            holder.position = Vector3(door.position.x / U, 0, door.position.y / U)
            holder.rotation_degrees.y = 90.0 if p.vertical else 0.0
            _root.add_child(holder)
            for side: float in [-1.0, 1.0]:
                _box(holder, Vector3(0.18, WALL_H + 0.2, 0.4), Vector3(side * wide * 0.5, (WALL_H + 0.2) * 0.5, 0), Color(0.30, 0.34, 0.46))
            for side: float in [-1.0, 1.0]:
                var leaf: MeshInstance3D = _box(holder, Vector3(wide * 0.5 - 0.09, WALL_H - 0.1, 0.16), Vector3(side * wide * 0.25, WALL_H * 0.5, 0), Color(0.62, 0.68, 0.80))
                leaf.set_meta("side", side)
                _box(leaf, Vector3(wide * 0.5 - 0.09, 0.12, 0.18), Vector3.ZERO, Color(0.92, 0.55, 0.22))
            _doors[id] = holder
        var open: bool = player.position.distance_to(door.position) < 72.0
        for leaf: Node in _doors[id].get_children():
            if leaf.has_meta("side"):
                var x: float = float(leaf.get_meta("side")) * wide * (0.68 if open else 0.25)
                leaf.position.x = move_toward(leaf.position.x, x, delta * 6.0)
    for id in _doors.keys():
        if not seen.has(id):
            _doors[id].queue_free()
            _doors.erase(id)
