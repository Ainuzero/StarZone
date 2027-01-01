extends Node2D
## Memuat hanya petak di sekitar pemain. Data petak disimpan dengan cache LRU,
## petak baru dibangun bertahap (anggaran per frame) supaya tidak patah-patah.
const Data := preload("res://scripts/planet/planet_data.gd")
const Crown := preload("res://scripts/planet/crown.gd")
const PIXELS := Data.CHUNK * Data.TILE
const CACHE_MAX := 120
const PER_FRAME := 2

signal prop_used(prop: Dictionary, node: Node, spot: Node)

var data: Data
var world: Node2D            ## induk y-sort untuk benda
var cache := {}              ## Vector2i(petak terbungkus) -> data; urutan = LRU
var loaded := {}             ## Vector2i(petak tanpa bungkus) -> {nodes, blocks}
var _queue: Array[Vector2i] = []
var _layers: Array[TileMapLayer] = []  ## satu per peringkat medan, bergeser setengah ubin
var _planks := TileMapLayer.new()
var _road := TileMapLayer.new()
const EXTRA := ["tambang", "rel_gerobak", "dermaga", "perahu", "riak", "ikan", "capung"]
var _blocks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/env/pack/props.json"))
var _sway := ShaderMaterial.new()
const SWAYING := ["pohon", "cemara", "semak", "palem", "bakau", "gelagah", "ilalang", "bunga", "rumput", "pakis"]

func _ready() -> void:
	z_index = -10
	_sway.shader = preload("res://assets/shaders/sway.gdshader")
	var source := TileSetAtlasSource.new()
	source.texture = load("res://assets/env/pack/terrain_%s.png" % data.biome)
	source.texture_region_size = Vector2i(32, 32)
	for y in 135:
		for x in 16:
			if x > 0 or y == 0:
				source.create_tile(Vector2i(x, y))
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(32, 32)
	tiles.add_source(source, 0)
	for rank in 10:
		var layer := TileMapLayer.new() if rank < 9 else _planks
		layer.tile_set = tiles
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(layer)
		if rank < 9:
			layer.position = Vector2(-16, -16)
			_layers.append(layer)
		if rank == 8:  # jalan di atas medan, di bawah papan jembatan
			_road.tile_set = tiles
			_road.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_road.position = Vector2(-16, -16)
			add_child(_road)

static func chunk_of(p: Vector2) -> Vector2i:
	return Vector2i((p / PIXELS).floor())

func chunk_data(c: Vector2i) -> Dictionary:
	var key := Vector2i(posmod(c.x, Data.W / Data.CHUNK), c.y)
	var d: Dictionary = cache.get(key, {})
	if d.is_empty():
		d = data.chunk(key.x, key.y)
	cache.erase(key)
	cache[key] = d
	while cache.size() > CACHE_MAX:
		cache.erase(cache.keys()[0])
	return d

## Dipanggil tiap frame. view = ukuran dunia yang terlihat. now = muat semuanya sekarang.
func update(center: Vector2, view: Vector2, now := false) -> void:
	var c := chunk_of(center)
	var rx := clampi(ceili(view.x * 0.5 / PIXELS), 1, 3)
	var ry := clampi(ceili(view.y * 0.5 / PIXELS), 1, 2)
	for k in loaded.keys():
		if absi(k.x - c.x) > rx + 1 or absi(k.y - c.y) > ry + 1:
			_unload(k)
	_queue.clear()
	for y in range(c.y - ry, c.y + ry + 1):
		for x in range(c.x - rx, c.x + rx + 1):
			if not loaded.has(Vector2i(x, y)):
				_queue.append(Vector2i(x, y))
	_queue.sort_custom(func(a, b): return (a - c).length_squared() < (b - c).length_squared())
	for i in (_queue.size() if now else mini(PER_FRAME, _queue.size())):
		_load(_queue[i])

func _load(c: Vector2i) -> void:
	var d := chunk_data(c)
	var from := c * Data.CHUNK
	for i in range(0, d.cells.size(), 3):
		var at: Vector2i = from + Vector2i(d.cells[i] % Data.CHUNK, d.cells[i] / Data.CHUNK)
		var code: int = d.cells[i + 1]
		var row: int = code * 9 + posmod(at.y, 3) * 3 + posmod(at.x, 3)
		_layers[code if code < 9 else code - 6].set_cell(at, 0, Vector2i(d.cells[i + 2], row))
	for i in range(0, d.roads.size(), 3):
		var at: Vector2i = from + Vector2i(d.roads[i] % Data.CHUNK, d.roads[i] / Data.CHUNK)
		# baris 13 = jalan tanah, 14 = jalan batu (batu menang bila bertemu)
		_road.set_cell(at, 0, Vector2i(d.roads[i + 1], (12 + d.roads[i + 2]) * 9 + posmod(at.y, 3) * 3 + posmod(at.x, 3)))
	for i in d.tiles.size():
		if d.tiles[i] == Data.JEMBATAN:
			_planks.set_cell(from + Vector2i(i % Data.CHUNK, i / Data.CHUNK), 0, Vector2i.ZERO)
	var entry := {"nodes": [], "blocks": []}
	for prop in d.props:
		if prop.id in GameState.data.mined:
			continue
		var feet: Vector2 = Vector2((from + prop.at) * Data.TILE) + Vector2(16, 20) + prop.jitter
		var asset: String = prop.name
		var path := "res://assets/env/pack/%s.png" % asset
		var block: float = _blocks.get(asset, 0)
		if asset in EXTRA:
			path = "res://assets/env/extra/%s.png" % asset
		if asset.begins_with("@"):  # pohon hiasan bawaan planet
			path = "res://assets/env/deco_%s_%s.png" % [data.biome, asset.substr(1)]
			block = 26
		elif asset == "":
			path = "res://assets/env/%s_%s.png" % [prop.kind, data.biome]
			block = 48 if prop.kind == "rock" else 0
		var s := sprite(path, feet)
		entry.nodes.append(s)
		s.flip_h = prop.flip and asset != "plang"
		if SWAYING.any(func(k): return asset.begins_with(k) or asset.begins_with("@")):
			s.material = _sway
		if prop.kind == "decal":
			s.z_index = -5
			continue
		if prop.kind in ["crystal", "plant"]:
			var a := spot(prop.kind, feet)
			entry.nodes.append(a)
			a.used.connect(func(): prop_used.emit(prop, s, a))
		elif block > 0.0:
			var tall := clampf(block * 0.4, 12.0, 44.0)
			entry.blocks.append(Rect2(feet + Vector2(-block * 0.5, -tall), Vector2(block, tall)))
	loaded[c] = entry

func _unload(c: Vector2i) -> void:
	var from := c * Data.CHUNK
	for y in Data.CHUNK:
		for x in Data.CHUNK:
			for layer in _layers:
				layer.erase_cell(from + Vector2i(x, y))
			_planks.erase_cell(from + Vector2i(x, y))
			_road.erase_cell(from + Vector2i(x, y))
	for n in loaded[c].nodes:
		if is_instance_valid(n):
			n.queue_free()
	loaded.erase(c)

func sprite(path: String, feet: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Crown.fixed(path) if path.ends_with("bakau.png") or path.ends_with("pohon_raksasa.png") else load(path)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.offset = Vector2(0, -s.texture.get_height() * 0.5)
	s.position = feet
	world.add_child(s)
	return s

func spot(id: String, feet: Vector2) -> ShipInteractable:
	var a := ShipInteractable.new()
	a.display_name = id
	a.position = feet + Vector2(0, -10)
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 20.0
	a.add_child(shape)
	world.add_child(a)
	return a

func is_walkable(p: Vector2) -> bool:
	var t := Vector2i((p / Data.TILE).floor())
	if not Data.passable(data.tile(t.x, t.y)):
		return false
	var c := chunk_of(p)
	for y in range(c.y - 1, c.y + 2):
		for x in range(c.x - 1, c.x + 2):
			for b in loaded.get(Vector2i(x, y), {}).get("blocks", []):
				if b.has_point(p):
					return false
	return true
