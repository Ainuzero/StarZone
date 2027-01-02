extends RefCounted
## Bentuk 3D untuk badan kapal. Koordinat = piksel denah apollo01_shell.
const HULL := [Vector2(172,365), Vector2(214,324), Vector2(588,324), Vector2(588,169), Vector2(629,128),
    Vector2(1819,128), Vector2(1860,169), Vector2(1860,315), Vector2(2244,300), Vector2(2390,292),
    Vector2(2519,437), Vector2(2519,665), Vector2(2390,808), Vector2(2244,805), Vector2(2136,789),
    Vector2(1860,789), Vector2(1860,933), Vector2(1819,976), Vector2(629,976), Vector2(588,933),
    Vector2(588,782), Vector2(214,782), Vector2(172,743)]
const NOSE := [Vector2(2244,300), Vector2(2390,292), Vector2(2519,437), Vector2(2519,665), Vector2(2390,808), Vector2(2244,805)]

static func at(p: Vector2, y: float) -> Vector3:
    return Vector3(p.x / 32.0, y, p.y / 32.0)

static func bar(view: Node, root: Node3D, a: Vector3, b: Vector3, thick: float, color: Color) -> void:
    var m: MeshInstance3D = view._box(root, Vector3(thick, thick, a.distance_to(b)), (a + b) * 0.5, color)
    m.look_at_from_position(m.position, b, Vector3.UP)

## Dinding tegak di sekeliling lambung dari lantai sampai atap (y 2.0). Menutup celah
## yang membuat interior terlihat dari samping. Dibuat sebagai holder sendiri agar
## hanya tampil saat kapal dijauhkan (di luar).
static func skirt(view: Node, root: Node3D) -> Node3D:
    var holder := Node3D.new()
    holder.name = "Skirt"
    root.add_child(holder)
    for i: int in HULL.size():
        var a: Vector2 = HULL[i]
        var b: Vector2 = HULL[(i + 1) % HULL.size()]
        var light: float = 0.6 + 0.2 * maxf(0.0, (b - a).normalized().orthogonal().y * -1.0)
        view._face(holder, null, [at(a, 0.0), at(b, 0.0), at(b, 2.12), at(a, 2.12)], Color(light * 0.9, light * 0.94, light))
        view._face(holder, null, [at(a, 0.0), at(b, 0.0), at(b, 0.35), at(a, 0.35)], Color(0.85, 0.45, 0.2))
    return holder

static func build(view: Node, root: Node3D) -> void:
    for i: int in HULL.size():
        var a: Vector2 = HULL[i]
        var b: Vector2 = HULL[(i + 1) % HULL.size()]
        var light: float = 0.55 + 0.25 * maxf(0.0, (b - a).normalized().orthogonal().y * -1.0)
        var side := Color(light * 0.85, light * 0.92, light)
        view._face(root, null, [at(a, -0.02), at(b, -0.02), at(b, -1.8), at(a, -1.8)], side)
        view._face(root, null, [at(a, -0.5), at(b, -0.5), at(b, -0.75), at(a, -0.75)], Color(0.85, 0.45, 0.2))
    var middle := Vector2(2330, 550)
    var frame := Color(0.5, 0.56, 0.66)
    for i: int in NOSE.size() - 1:
        var a: Vector2 = NOSE[i]
        var b: Vector2 = NOSE[i + 1]
        var ta: Vector3 = at(a.lerp(middle, 0.3), 2.0)
        var tb: Vector3 = at(b.lerp(middle, 0.3), 2.0)
        view._face(root, null, [at(a, 0.0), at(b, 0.0), tb, ta], Color(0.35, 0.65, 0.95, 0.22))
        bar(view, root, ta, tb, 0.18, frame)
        bar(view, root, at(a, 0.0), ta, 0.18, frame)
        bar(view, root, at(a, 0.05), at(b, 0.05), 0.3, frame)
    bar(view, root, at(NOSE[5], 0.0), at(NOSE[5].lerp(middle, 0.3), 2.0), 0.18, frame)
    for y: float in [463.0, 554.0, 644.0]:
        var c := CylinderMesh.new()
        c.top_radius = 0.65
        c.bottom_radius = 1.25
        c.height = 3.6
        var n: MeshInstance3D = view._mesh(root, c, view._material(null, Color(0.36, 0.39, 0.46)), at(Vector2(110, y), 0.3))
        n.rotation_degrees.z = -90.0
        view._glow(root, at(Vector2(40, y), 0.3), 3.2, Color(0.35, 0.7, 1.0, 0.7))
