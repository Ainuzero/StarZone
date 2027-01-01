extends Node2D
## Memuat hanya petak di sekitar pemain. Data petak disimpan dengan cache LRU,
## petak baru dibangun bertahap (anggaran per frame) supaya tidak patah-patah.
const Data := preload("res://scripts/planet/planet_data.gd")
const PIXELS := Data.CHUNK * Data.TILE
const CACHE_MAX := 120
const PER_FRAME := 2

signal prop_used(prop: Dictionary, node: Node, spot: Node)

var data: Data
var world: Node2D            ## induk y-sort untuk benda
var cache := {}              ## Vector2i(petak terbungkus) -> data; urutan = LRU
var loaded := {}             ## Vector2i(petak tanpa bungkus) -> {nodes, blocks}
var _queue: Array[Vector2i] = []
var _map := TileMapLayer.new()

var _edges := TileMapLayer.new()
var _blocks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/env/pack/props.json"))

func _ready() -> void:
	z_index = -10
	_map.tile_set = _tileset("res://assets/env/pack/tiles_%s.png" % data.biome)
	_edges.tile_set = _tileset("res://assets/env/pack/edges_%s.png" % data.biome)
	for layer in [_map, _edges]:
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(layer)

## Atlas ubin 32 px dari tools/import_biomes.py.
func _tileset(path: String) -> TileSet:
	var source := TileSetAtlasSource.new()
	source.texture = load(path)
	source.texture_region_size = Vector2i(32, 32)
	var grid := Vector2i(source.texture.get_size()) / 32
	for y in grid.y:
		for x in grid.x:
			source.create_tile(Vector2i(x, y))
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(32, 32)
	tiles.add_source(source, 0)
	return tiles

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
	for y in Data.CHUNK:
		for x in Data.CHUNK:
			var variant := absi((posmod(from.x + x, Data.W) * 7 + (from.y + y) * 13) % 4)
			_map.set_cell(from + Vector2i(x, y), 0, Vector2i(variant, d.tiles[y * Data.CHUNK + x]))
			var e: int = d.edges[y * Data.CHUNK + x]
			if e >= 0:
				_edges.set_cell(from + Vector2i(x, y), 0, Vector2i(e % 16, e / 16))
	var entry := {"nodes": [], "blocks": []}
	for prop in d.props:
		if prop.id in GameState.data.mined:
			continue
		var feet := Vector2((from + prop.at) * Data.TILE) + Vector2(16, 20)
		var asset: String = prop.name
		var path := "res://assets/env/pack/%s.png" % asset
		var block: float = _blocks.get(asset, 0)
		if asset.begins_with("@"):  # pohon hiasan bawaan planet
			path = "res://assets/env/deco_%s_%s.png" % [data.biome, asset.substr(1)]
			block = 26
		elif asset == "":
			path = "res://assets/env/%s_%s.png" % [prop.kind, data.biome]
			block = 48 if prop.kind == "rock" else 0
		var s := sprite(path, feet)
		entry.nodes.append(s)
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
			_map.erase_cell(from + Vector2i(x, y))
			_edges.erase_cell(from + Vector2i(x, y))
	for n in loaded[c].nodes:
		if is_instance_valid(n):
			n.queue_free()
	loaded.erase(c)

func sprite(path: String, feet: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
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
