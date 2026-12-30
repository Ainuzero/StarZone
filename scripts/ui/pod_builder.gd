extends "res://scripts/ui/option_panel.gd"

const Pod := preload("res://scripts/pod/pod.gd")
const NAMES := {
	"": "Tanpa", "nose_apollo": "Apollo", "nose_jet": "Jet", "nose_shuttle": "Shuttle", "nose_kargo": "Kargo",
	"body_kompak": "Kompak", "body_medik": "Medik", "body_mesin": "Mesin", "body_habitat": "Habitat",
	"wing_garis": "Garis", "wing_delta": "Delta", "wing_pendek": "Pendek", "wing_lebar": "Lebar",
	"thr_tunggal": "Tunggal", "thr_ganda": "Ganda", "thr_triple": "Tripel", "thr_mikro": "Mikro",
	"acc_antena": "Antena", "acc_jendela": "Jendela", "acc_tangga": "Tangga", "acc_pipa": "Pipa", "acc_lampu": "Lampu",
}

func start(target: Node) -> void:
	player = target
	build("Rakit Pod", [
		["nose", "Kokpit", Pod.PARTS.nose], ["body", "Badan", Pod.PARTS.body], ["wing", "Sayap", Pod.PARTS.wing],
		["thr", "Pendorong", Pod.PARTS.thr], ["acc", "Aksesori", Pod.PARTS.acc], ["paint", "Cat", Pod.PAINT.keys()],
	], Pod.current())
	preview.resized.connect(refresh)

func pretty(value: String) -> String:
	return NAMES.get(value, value.capitalize())

func refresh() -> void:
	for c in preview.get_children():
		c.queue_free()
	if preview.size.x < 1.0 or preview.size.y < 1.0:
		return
	var pod := Pod.build(config)
	var node: Node2D = pod.node
	var rect: Rect2 = pod.rect
	var s := minf(preview.size.x / rect.size.x, preview.size.y / rect.size.y) * 0.92
	node.scale = Vector2.ONE * s
	node.position = preview.size * 0.5 - rect.get_center() * s
	preview.add_child(node)
