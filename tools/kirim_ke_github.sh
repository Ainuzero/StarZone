#!/usr/bin/env bash
# Kirim perubahan v0.3.0 ke Ainuzero/StarZone. Git akan meminta username dan token; token tidak disimpan di sini.
set -euo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
git clone --depth 1 -b main https://github.com/Ainuzero/StarZone.git "$WORK/repo"
cd "$WORK/repo"
# Berhenti bila berkas di repo sudah berubah sejak v0.2.0, supaya tidak tertimpa.
conflict=0
while read -r base f; do
  [ -f "$f" ] || continue
  cmp -s "$f" "$SRC/$f" && continue
  if [ "$base" = "-" ] || [ "$(sha256sum "$f" | cut -d' ' -f1)" != "$base" ]; then echo "BEDA: $f"; conflict=1; fi
done < "$SRC/tools/v03_berkas.txt"
[ "$conflict" = 0 ] || { echo "Dibatalkan: repo berbeda dari basis v0.2.0. Berikan daftar di atas ke agent."; exit 1; }
while read -r _ f; do mkdir -p "$(dirname "$f")"; cp "$SRC/$f" "$f"; git add -f "$f"; done < "$SRC/tools/v03_berkas.txt"
mkdir -p tools; cp "$SRC/tools/v03_berkas.txt" "$SRC/tools/kirim_ke_github.sh" tools/
git add -f tools/v03_berkas.txt tools/kirim_ke_github.sh
git config user.name >/dev/null || git config user.name "Ainuzero"
git config user.email >/dev/null || git config user.email "Ainuzero@users.noreply.github.com"
git commit -m "v0.3.0: zoom, ruang kebun, lemari, rakit pod"
git push origin main
echo "Selesai. Pantau build: https://github.com/Ainuzero/StarZone/actions"
