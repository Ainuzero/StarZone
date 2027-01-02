extends "res://scripts/camera/hd2d_ship.gd"
## Perabot rendah direbahkan di atas balok, dinding dan pintu jadi benda 3D.
const LOW := ["dining", "briefing"]
const BEDS := ["bed", "bunk"]
const WALL_H := 1.5
var _doors := {}

func _update(n: Node, m: Node3D, feet: float, order: int, tint: Color) -> void:
    super(n, m, feet, order, tint)
    if not (n is Sprite2D) or n.texture == null:
        return
    var file: String = n.texture.resource_path.get_file().get_basename()
    var key: String = file.get_slice("@", 0)
    if BEDS.has(key):
        _ship_bed(n, m as Sprite3D, key, int(file.get_slice("@", 1)) if "@" in file else 0)
        return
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

## Ranjang pesawat: model spaceship 3D; ranjang kru = dua buah. view 0..3 = arah putaran di editor.
func _ship_bed(n: Sprite2D, s: Sprite3D, key: String, view: int) -> void:
    var size: Vector2 = n.texture.get_size() / U
    var box: Rect2 = n.global_transform * n.get_rect()
    var sideways: bool = view % 2 == 1
    var along: float = size.x * 0.92 if sideways else size.y * 0.64  # sisakan ruang untuk sandaran di depan dinding
    var across: float = size.y * 0.82 if sideways else size.x * 0.94
    var south: float = box.end.y / U
    s.texture = null
    s.rotation_degrees = Vector3.ZERO
    s.scale = Vector3.ONE
    s.position = Vector3(box.get_center().x / U, 0.02, south - (across if sideways else along) * 0.5)
    var yaw: float = [0.0, 90.0, 180.0, -90.0][view]
    if n.flip_h and sideways:
        yaw = -yaw
    if n.flip_v and not sideways:
        yaw += 180.0
    var tag: String = "%s:%d:%d" % [key, view, int(yaw)]
    if s.get_meta("bed", "") == tag:
        return
    s.set_meta("bed", tag)
    for child: Node in s.get_children():
        child.queue_free()
    var count: int = 2 if key == "bunk" else 1
    for i: int in count:
        var bed: Node3D = BedRig.make(0, across / count * 0.96, along, yaw)
        var shift: float = (i - (count - 1) * 0.5) * across / count
        bed.position = Vector3(0, 0, shift) if sideways else Vector3(shift, 0, 0)
        s.add_child(bed)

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
            _doors[id] = _make_door(door, p, wide)
        var open: bool = player.position.distance_to(door.position) < 72.0
        for leaf: Node in _doors[id].get_children():
            if leaf.has_meta("side"):
                var x: float = float(leaf.get_meta("side")) * wide * (0.68 if open else 0.25)
                leaf.position.x = move_toward(leaf.position.x, x, delta * 6.0)
    for id in _doors.keys():
        if not seen.has(id):
            _doors[id].queue_free()
            _doors.erase(id)

## Pintu dibuat sebidang dan setebal dinding, dengan kusen dan ambang atas sewarna dinding.
func _make_door(door: Node2D, p: Dictionary, wide: float) -> Node3D:
    var body := Color(0.52, 0.57, 0.68)
    var cap := Color(0.88, 0.90, 0.94)
    var holder := Node3D.new()
    var z: float = door.position.y / U
    var thick := 0.35
    if p.vertical:
        thick = float(p.w) / U + 0.04
        thick = maxf(thick, 0.5)
    else:
        # Sama dengan pusat balok dinding melintang di _raise_wall.
        z += float(p.h) / U * 0.5 - 0.38
    holder.position = Vector3(door.position.x / U, 0, z)
    holder.rotation_degrees.y = 90.0 if p.vertical else 0.0
    _root.add_child(holder)
    var head := 0.34
    for side: float in [-1.0, 1.0]:
        _box(holder, Vector3(0.14, WALL_H, thick + 0.04), Vector3(side * (wide * 0.5 - 0.05), WALL_H * 0.5, 0), body)
    _box(holder, Vector3(wide, head, thick), Vector3(0, WALL_H - head * 0.5, 0), body)
    _box(holder, Vector3(wide + 0.02, 0.08, thick + 0.07), Vector3(0, WALL_H, 0.01), cap)
    if not p.vertical:
        # Bagian atas tekstur dinding diteruskan melintasi ambang pintu.
        var tex: Texture2D = load("res://assets/ship/parts/h_lobi_103.png")
        var face: Sprite3D = _sprite(tex)
        face.region_enabled = true
        face.region_rect = Rect2(0, 0, tex.get_width(), tex.get_height() * head / WALL_H)
        face.scale = Vector3(wide * U / tex.get_width(), WALL_H / (tex.get_height() / U), 1.0)
        face.position = Vector3(0, WALL_H - head * 0.5, thick * 0.5 + 0.015)
        holder.add_child(face)
    var leaf_h: float = WALL_H - head
    var leaf_w: float = wide * 0.5 - 0.06
    for side: float in [-1.0, 1.0]:
        var leaf: MeshInstance3D = _box(holder, Vector3(leaf_w, leaf_h, 0.12), Vector3(side * wide * 0.25, leaf_h * 0.5, 0), Color(0.66, 0.72, 0.83))
        leaf.set_meta("side", side)
        _box(leaf, Vector3(leaf_w, 0.1, 0.14), Vector3(0, -0.1, 0), Color(0.92, 0.55, 0.22))
        _box(leaf, Vector3(0.05, leaf_h, 0.14), Vector3(-side * leaf_w * 0.5, 0, 0), Color(0.34, 0.39, 0.52))
    return holder
