extends RefCounted
## Ranjang 3D (6 sisi) untuk mode HD-2D, memakai BedModular3D.
const Bed := preload("res://scripts/furniture/bed_modular_3d.gd")
const WIDTH := 1.08

## across x along = tapak ranjang dalam satuan 3D; yaw 0 = kepala di utara, 90 = kepala di barat.
static func make(type: int, across: float, along: float, yaw: float) -> Node3D:
	var bed: Node3D = Bed.new()
	var k: float = across / WIDTH
	bed.set("bed_type", type)
	bed.set("hd2d_enabled", false)  # adegan HD-2D tanpa lampu 3D
	bed.set("use_pixel_variant", false)
	bed.set("bed_width", WIDTH)
	bed.set("bed_length", along / k)
	bed.scale = Vector3(k, minf(k, 1.5), k)
	bed.rotation_degrees.y = yaw
	return bed
