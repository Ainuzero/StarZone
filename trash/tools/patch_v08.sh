#!/usr/bin/env bash
# Ubahan kecil pada main.gd, surface.gd, dan workflow. Berhenti bila jangkarnya tidak ditemukan.
set -euo pipefail
need() { grep -qF -- "$1" "$2" || { echo "Jangkar tidak ada di $2: $1"; exit 1; }; }
M=scripts/main.gd; S=scripts/planet/surface.gd; W=.github/workflows/build-android.yml
need '	"Cockpit Console":' $M; need 'func show_scan() -> void:' $M; need 'func set_course(planet_seed: int) -> void:' $M
need '	_scatter()' $S; need 'tests/test_v03.gd' $W

# main.gd: pemindai lama diganti peta semesta + penerbangan.
awk '
/^const PlanetGen :=/ { print; print "const GalaxyMap := preload(\"res://scripts/ui/galaxy_map.gd\")\nconst Flight := preload(\"res://scripts/ui/flight.gd\")"; next }
/^func show_scan\(\) -> void:/ {
  print "func show_scan() -> void:\n\tvar map := GalaxyMap.new()\n\tmap.player = player\n\tmap.travel.connect(fly)\n\tadd_child(map)\n"
  print "func fly(dest: Dictionary) -> void:\n\tvar f := Flight.new()\n\tf.dest = dest\n\tf.player = player\n\tf.finished.connect(arrive.bind(dest))\n\tadd_child(f)\n"
  print "func arrive(dest: Dictionary) -> void:\n\tGameState.data[\"loc\"] = dest.path.slice(0, 3)\n\tGameState.data[\"planet_name\"] = dest.name\n\tGameState.data.planet = dest.seed\n\tGameState.data.mined = []\n\tGameState.save_game()\n\tdialog.open(\"Auto-Pilot\", \"Tiba di atmosfer %s. Pakai baju EVA, lalu ke Airlock.\" % dest.name)\n"
  skip = 1; next }
/^func set_course\(/ { skip = 0; print; print "\tGameState.data[\"planet_name\"] = \"\""; next }
!skip { print }
' $M > $M.new && mv $M.new $M
sed -i 's/var p := PlanetGen.make(int(d.planet))$/var p := PlanetGen.make(int(d.planet))\n\t\tif str(d.get("planet_name", "")) != "":\n\t\t\tp.name = d.planet_name/' $M

# surface.gd: nama planet dari peta + pohon/batu besar bila asetnya ada.
sed -i 's/^\tplanet = PlanetGen.make(int(GameState.data.planet))$/&\n\tif str(GameState.data.get("planet_name", "")) != "":\n\t\tplanet.name = GameState.data.planet_name/' $S
sed -i 's/^\t_scatter()$/&\n\t_decorate()/' $S
cat >> $S <<'GD'

## Hiasan bioma, selalu sama untuk planet yang sama.
func _decorate() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(planet.seed) + 999
	for i in 40:
		var at := Vector2(r.randf_range(50, SIZE.x - 50), r.randf_range(120, SIZE.y - 30)).round()
		var path := "res://assets/env/deco_%s_%d.png" % [planet.biome, r.randi() % 4]
		if at.distance_to(LANDER) < 220.0 or not ResourceLoader.exists(path):
			continue
		if world.get_children().any(func(n): return n is Node2D and n.position.distance_to(at) < 66.0):
			continue
		_prop(path, at)
		blocks.append(Rect2(at + Vector2(-14, -14), Vector2(28, 16)))
GD

grep -qF 'tests/test_v08.gd' $W || sed -i 's|^\(\s*\).*tests/test_v03.gd$|&\n\1echo "== tests/test_v08.gd"; timeout -k 10 300 godot --headless --path . -s tests/test_v08.gd|' $W
echo "Patch v0.8.0 terpasang."
