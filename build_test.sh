#!/usr/bin/env bash
# Bangun APK DEBUG "Star Zone Test" dari proyek Godot 4 ini.
#
# Butuh:
#   - Godot 4.x (CLI). Set GODOT_BIN=/path/to/godot jika tidak ada di PATH.
#   - Template export Android (Editor > Manage Export Templates > Download and Install).
#   - Android SDK + cmdline-tools (untuk gradle/apksigner) -- atau install manual.
#
# Pemakaian:
#   ./build_test.sh                 # hanya build -> build/StarZoneTest-debug.apk
#   INSTALL=1 ./build_test.sh       # build + pasang ke HP via adb
#   GODOT_BIN=/opt/godot ./build_test.sh
set -euo pipefail

APP="Star Zone Test"
APK_OUT="${APK_OUT:-build/StarZoneTest-debug.apk}"
GODOT_BIN="${GODOT_BIN:-}"
if [ -z "$GODOT_BIN" ]; then
  for c in godot godot4 godot4.4; do
    if command -v "$c" >/dev/null 2>&1; then GODOT_BIN="$c"; break; fi
  done
fi

if [ -z "$GODOT_BIN" ] || ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "ERROR: Godot 4 tidak ditemukan. Set GODOT_BIN=/path/to/godot."
  exit 2
fi

mkdir -p build
echo "== Export APK (debug): $APP =="
if ! "$GODOT_BIN" --headless --path . --export-debug "Android" "$APK_OUT"; then
  echo "ERROR: export gagal. Cek: (1) preset 'Android' ada, (2) template Android terpasang."
  exit 3
fi

echo "OK: $APK_OUT"

if [ "${INSTALL:-0}" = "1" ]; then
  if command -v adb >/dev/null 2>&1; then
    adb install -r "$APK_OUT" && echo "Terpasang sebagai '$APP'."
  else
    echo "adb tidak ada: pasang manual $APK_OUT (izinkan sumber tidak dikenal)."
  fi
fi
