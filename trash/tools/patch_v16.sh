#!/usr/bin/env bash
set -euo pipefail
C=scripts/planet/chunk_streamer.gd; W=.github/workflows/build-android.yml
grep -q 's\.texture = load(path)$' $C || { echo "Jangkar tidak ada di $C"; exit 1; }
grep -q 'tests/test_v14.gd' $W || { echo "Jangkar tidak ada di $W"; exit 1; }
sed -i 's/^const PIXELS :=/const Crown := preload("res:\/\/scripts\/planet\/crown.gd")\n&/' $C
sed -i 's/^\ts\.texture = load(path)$/\ts.texture = Crown.fixed(path) if path.ends_with("bakau.png") or path.ends_with("pohon_raksasa.png") else load(path)/' $C
grep -q 'tests/test_v16.gd' $W || sed -i 's|^\(\s*\).*tests/test_v14.gd$|&\n\1echo "== tests/test_v16.gd"; timeout -k 10 300 godot --headless --path . -s tests/test_v16.gd|' $W
echo "Patch v1.6.0 terpasang."
