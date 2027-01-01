extends SceneTree
## godot --headless --path . -s tests/test_planet_asset_bank.gd
func _init() -> void:
	var path := "res://assets/planet/planet_asset_bank.json"
	var file := FileAccess.open(path, FileAccess.READ)
	assert(file != null, "planet asset bank JSON must exist")
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	assert(parsed is Dictionary, "planet asset bank must parse")
	assert(parsed.camera.projection == "orthographic_2d")
	assert(parsed.camera.full_isometric == false)
	assert(parsed.camera.tile_px == 32)
	assert(parsed.biomes.size() == 8)
	for biome in parsed.biomes:
		assert(biome.runtime_status == "reference_only")
		assert(str(biome.source).ends_with(".jpg"))
	print("OK: planet asset bank metadata, 8 biomes, camera contract")
	quit()
