extends RefCounted
## Merakit pod pendarat dari potongan assets/pod/. Moncong menghadap kanan.

const PARTS := {
	"nose": ["nose_apollo", "nose_jet", "nose_shuttle", "nose_kargo"],
	"body": ["body_kompak", "body_medik", "body_mesin", "body_habitat"],
	"wing": ["", "wing_garis", "wing_delta", "wing_pendek", "wing_lebar"],
	"thr": ["thr_tunggal", "thr_ganda", "thr_triple", "thr_mikro"],
	"acc": ["", "acc_antena", "acc_jendela", "acc_tangga", "acc_pipa", "acc_lampu"],
}
const PAINT := {"putih": "ffffff", "merah": "ff9c95", "biru": "9fc6ff", "emas": "ffd98a", "hijau": "a9e6b0", "gelap": "8b93a5"}
const DEFAULT := {"nose": "nose_shuttle", "body": "body_kompak", "wing": "wing_garis", "thr": "thr_ganda", "acc": "acc_antena", "paint": "putih"}

static func current() -> Dictionary:
	var d := DEFAULT.duplicate()
	d.merge(GameState.data.get("pod", {}), true)
	return d

static func _tex(part: String) -> Texture2D:
	return load("res://assets/pod/%s.png" % part)

static func _add(root: Node2D, part: String, at: Vector2, s: float, flip := false) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = _tex(part)
	sprite.position = at
	sprite.scale = Vector2.ONE * s
	sprite.flip_v = flip
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	root.add_child(sprite)

## Hasil: {node, rect (seluruh pod), hull_height} dalam piksel potongan asli, pusat di (0,0).
static func build(cfg: Dictionary) -> Dictionary:
	var root := Node2D.new()
	root.modulate = Color(PAINT.get(cfg.paint, "ffffff") as String)
	var body := _tex(cfg.body).get_size()
	var nose := _tex(cfg.nose).get_size()
	var thr := _tex(cfg.thr).get_size()
	var ns := body.y / nose.y * 1.08
	var ts := minf(1.0, body.y * 0.9 / thr.y)
	var left := -body.x * 0.5 - thr.x * ts + 14.0
	var right := body.x * 0.5 + nose.x * ns - 10.0
	var half_h := body.y * 0.5 * 1.08
	if cfg.wing != "":
		var wing := _tex(cfg.wing).get_size()
		var ws := minf(1.0, body.x * 0.95 / wing.x)
		var y := body.y * 0.5 + wing.y * ws * 0.5 - 14.0
		_add(root, cfg.wing, Vector2(-body.x * 0.08, -y), ws)
		_add(root, cfg.wing, Vector2(-body.x * 0.08, y), ws, true)
		half_h = maxf(half_h, y + wing.y * ws * 0.5)
	_add(root, cfg.thr, Vector2(-body.x * 0.5 - thr.x * ts * 0.5 + 14.0, 0), ts)
	_add(root, cfg.nose, Vector2(body.x * 0.5 + nose.x * ns * 0.5 - 10.0, 0), ns)
	_add(root, cfg.body, Vector2.ZERO, 1.0)
	if cfg.acc != "":
		_add(root, cfg.acc, Vector2.ZERO, minf(1.0, body.x * 0.5 / _tex(cfg.acc).get_size().x))
	return {"node": root, "rect": Rect2(left, -half_h, right - left, half_h * 2.0), "hull_height": body.y}
