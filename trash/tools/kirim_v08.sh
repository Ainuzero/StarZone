#!/usr/bin/env bash
# Pasang dan push v0.8.0. Git meminta username + token; tidak disimpan di sini.
set -euo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
git clone --depth 1 -b main https://github.com/Ainuzero/StarZone.git "$WORK/repo"
cd "$WORK/repo"
while read -r sha f; do
  [ "$(git hash-object "$f")" = "$sha" ] || { echo "BERHENTI: $f sudah berubah sejak v0.7.0. Kirim pesan ini ke Claude."; exit 1; }
done <<'BASE'
2138b4cd70715b589f77d6462a01d10389b7c300 scripts/ui/ship_editor.gd
726c17f0bf67aef506d921c34a95131392c3b193 scripts/ship/ship.gd
145974c197af14ffe0b6ac294b6bf5845ae527d7 scripts/main.gd
0611dc2610085c0a377bd4ad8b3d699c039a951f scripts/planet/surface.gd
3a8dcaa125c6bafa08eac2c1e9f79124bce40bba .github/workflows/build-android.yml
BASE
(cd "$SRC" && tar cf - scripts assets tests tools docs HANDOFF-v0.8.0.md) | tar xf -
bash tools/patch_v08.sh
git add -A
git config user.name >/dev/null || git config user.name "Ainuzero"
git config user.email >/dev/null || git config user.email "Ainuzero@users.noreply.github.com"
git commit -m "v0.8.0: joystick dan magnet editor, peta semesta, sinematik terbang, aset planet"
git push origin main
echo "Selesai. Cek build: https://github.com/Ainuzero/StarZone/actions"
