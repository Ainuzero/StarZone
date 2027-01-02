@tool
extends Node3D
## Procedural paper-craft hull skin.
## The interior deck outline is the single source of truth. Roof and side walls
## are generated from that same perimeter, preventing exterior/interior drift.

@export_file("*.json") var layout_file := "res://spaceship_skin/config/ship_footprint.json"
@export var generate_on_ready := false
@export_tool_button("Rebuild paper-craft hull") var rebuild_button = rebuild_hull

func _ready() -> void:
    if Engine.is_editor_hint() and generate_on_ready:
        rebuild_hull()

func rebuild_hull() -> void:
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(layout_file))
    if typeof(parsed) != TYPE_DICTIONARY:
        push_error("Cannot read ship footprint JSON: " + layout_file)
        return
    var points: PackedVector2Array = []
    for p in parsed.get("deck_outline", []):
        points.append(Vector2(float(p[0]), float(p[1])))
    if points.size() < 3:
        push_error("deck_outline needs at least 3 points")
        return
    if _has_self_intersection(points):
        push_error("deck_outline self-intersects. Fix polygon before generating skin.")
        return

    var roof_y := float(parsed.get("roof_height", 1.5))
    var keel_y := -float(parsed.get("keel_drop", 1.0))
    var panel_len := maxf(0.25, float(parsed.get("panel_length", 2.0)))
    var seam_gap := clampf(float(parsed.get("seam_gap", 0.03)), 0.0, 0.2)
    var tex_paths: Dictionary = parsed.get("texture_paths", {})

    for child in get_children():
        if child.name.begins_with("Generated_"):
            child.queue_free()

    var top_tex := _load_texture(str(tex_paths.get("top", "")))
    var side_tex := _load_texture(str(tex_paths.get("side", "")))
    var bottom_tex := _load_texture(str(tex_paths.get("bottom", "")))

    _make_roof(points, roof_y, top_tex)
    _make_side_skin(points, roof_y, keel_y, panel_len, seam_gap, side_tex)
    _make_bottom(points, keel_y, bottom_tex)

    print("Paper-craft hull rebuilt from ", points.size(), " footprint vertices.")

func _load_texture(path: String) -> Texture2D:
    if path.is_empty() or not ResourceLoader.exists(path):
        return null
    return load(path) as Texture2D

func _material(tex: Texture2D, color := Color.WHITE) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    if tex:
        m.albedo_texture = tex
    m.roughness = 0.82
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    # Tanpa bayangan: warna kulit tetap sama dengan sprite 2D di malam hari.
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
    return m

func _make_roof(poly: PackedVector2Array, y: float, tex: Texture2D) -> void:
    var indices := Geometry2D.triangulate_polygon(poly)
    if indices.is_empty():
        push_error("Triangulation failed for deck outline.")
        return
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for idx in indices:
        var p: Vector2 = poly[idx]
        st.set_uv(Vector2(p.x * 0.12, p.y * 0.12))
        st.add_vertex(Vector3(p.x, y, p.y))
    st.generate_normals()
    var mi := MeshInstance3D.new()
    mi.name = "Generated_RoofSkin"
    mi.mesh = st.commit()
    mi.material_override = _material(tex)
    add_child(mi)
    mi.owner = get_tree().edited_scene_root

func _make_side_skin(poly: PackedVector2Array, top_y: float, bottom_y: float, panel_len: float, seam_gap: float, tex: Texture2D) -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var panel_index := 0
    for i in range(poly.size()):
        var a: Vector2 = poly[i]
        var b: Vector2 = poly[(i + 1) % poly.size()]
        var edge := b - a
        var length := edge.length()
        var count := maxi(1, int(ceil(length / panel_len)))
        for j in range(count):
            var t0 := float(j) / count
            var t1 := float(j + 1) / count
            var inset := seam_gap / maxf(length, 0.001)
            var q0 := a.lerp(b, t0 + (inset if j > 0 else 0.0))
            var q1 := a.lerp(b, t1 - (inset if j < count - 1 else 0.0))
            _add_quad(st, Vector3(q0.x, top_y, q0.y), Vector3(q1.x, top_y, q1.y),
                Vector3(q1.x, bottom_y, q1.y), Vector3(q0.x, bottom_y, q0.y),
                Vector2(0,0), Vector2(1,0), Vector2(1,1), Vector2(0,1))
            panel_index += 1
    st.generate_normals()
    var mi := MeshInstance3D.new()
    mi.name = "Generated_SidePanels_%03d" % panel_index
    mi.mesh = st.commit()
    mi.material_override = _material(tex)
    add_child(mi)
    mi.owner = get_tree().edited_scene_root

func _make_bottom(poly: PackedVector2Array, y: float, tex: Texture2D) -> void:
    var indices := Geometry2D.triangulate_polygon(poly)
    if indices.is_empty(): return
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for k in range(indices.size() - 1, -1, -1):
        var p: Vector2 = poly[indices[k]]
        st.set_uv(Vector2(p.x * 0.12, p.y * 0.12))
        st.add_vertex(Vector3(p.x, y, p.y))
    st.generate_normals()
    var mi := MeshInstance3D.new()
    mi.name = "Generated_KeelSkin"
    mi.mesh = st.commit()
    mi.material_override = _material(tex)
    add_child(mi)
    mi.owner = get_tree().edited_scene_root

func _add_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
        ua: Vector2, ub: Vector2, uc: Vector2, ud: Vector2) -> void:
    st.set_uv(ua); st.add_vertex(a)
    st.set_uv(ub); st.add_vertex(b)
    st.set_uv(uc); st.add_vertex(c)
    st.set_uv(ua); st.add_vertex(a)
    st.set_uv(uc); st.add_vertex(c)
    st.set_uv(ud); st.add_vertex(d)

func _has_self_intersection(poly: PackedVector2Array) -> bool:
    var n := poly.size()
    for i in range(n):
        var a1 := poly[i]
        var a2 := poly[(i + 1) % n]
        for j in range(i + 1, n):
            if j == i or j == (i + 1) % n or (j + 1) % n == i:
                continue
            var b1 := poly[j]
            var b2 := poly[(j + 1) % n]
            if Geometry2D.segment_intersects_segment(a1, a2, b1, b2) != null:
                return true
    return false
