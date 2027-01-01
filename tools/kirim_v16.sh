#!/usr/bin/env bash
# Pasang dan push v1.6.0. Git meminta username + token; tidak disimpan di sini.
set -euo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
git clone --depth 1 -b main https://github.com/Ainuzero/StarZone.git "$WORK/repo"
cd "$WORK/repo"
while read -r sha f; do
  [ "$(git hash-object "$f")" = "$sha" ] || { echo "BERHENTI: $f sudah berubah sejak v1.5.0. Kirim pesan ini ke Claude."; exit 1; }
done <<'BASE'
d2ae93787d6b914acac023deddf5dd61292d81c4 scripts/planet/settlement.gd
90568e8cfdd17c709b55544c659f482ab9d8a85b scripts/planet/chunk_streamer.gd
549a3ca16beae5e0fb5f110d9119e47ca4a4c3dc .github/workflows/build-android.yml
BASE
(cd "$SRC" && tar cf - assets scripts tests tools docs HANDOFF-v1.6.0.md) | tar xf -
bash tools/patch_v16.sh
git add -A
git config user.name >/dev/null || git config user.name "Ainuzero"
git config user.email >/dev/null || git config user.email "Ainuzero@users.noreply.github.com"
git commit -m "v1.6.0: rumah modular bisa dimasuki, tajuk bakau dilengkapi"
git push origin main
echo "Selesai. Cek build: https://github.com/Ainuzero/StarZone/actions"
