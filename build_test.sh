#!/usr/bin/env bash
# Bangun APK "Star Zone Test" (nama berkas = test, BUKAN debug) dari proyek Godot 4.8 ini.
#
# Butuh:
#   - Godot 4.8 CLI. Set GODOT_BIN=/path/to/godot jika tidak ada di PATH.
#     (Unduh: https://github.com/godotengine/godot/releases/tag/4.8-stable)
#   - Template export Android di ~/.local/share/godot/export_templates/4.8.stable/
#     (Godot_v4.8-stable_export_templates.tpz, ekstrak ke folder tersebut).
#   - Android SDK + cmdline-tools (gradle, apksigner) -- install via android_sdk_install.
#
# Pemakaian:
#   ./build_test.sh                        # hanya build -> build/StarZoneTest-test.apk
#   INSTALL=1 ./build_test.sh              # build + pasang ke HP via adb
#   GODOT_BIN=/opt/godot INSTALL=1 ./build_test.sh
set -euo pipefail

APP="Star Zone Test"
PKG="com.ainuzero.starzonetest"
APK_OUT="${APK_OUT:-build/StarZoneTest-test.apk}"
GODOT_BIN="${GODOT_BIN:-}"
EXPORT_PRESET="Android"

if [ -z "$GODOT_BIN" ]; then
  for c in godot godot4 godot4.8; do
    if command -v "$c" >/dev/null 2>&1; then GODOT_BIN="$c"; break; fi
  done
fi

if [ -z "$GODOT_BIN" ] || ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "ERROR: Godot 4.8 CLI tidak ditemukan. Set GODOT_BIN=/path/to/godot."
  echo "Unduh: https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.arm64.zip"
  exit 2
fi

mkdir -p build
echo "== Export APK (test): $APP =="
if ! "$GODOT_BIN" --headless --path . --export-debug "$EXPORT_PRESET" "$APK_OUT"; then
  echo "ERROR: export gagal. Cek: (1) preset '$EXPORT_PRESET' ada di export_presets.cfg,"
  echo "       (2) template Android terpasang di ~/.local/share/godot/export_templates/4.8.stable/"
  exit 3
fi

# Pastikan nama berkas APK mengandung "test", bukan "debug".
if [[ "$APK_OUT" == *debug* ]]; then
  APK_TEST="$(echo "$APK_OUT" | sed 's/-debug/-test/')"
  mv -f "$APK_OUT" "$APK_TEST"
  APK_OUT="$APK_TEST"
fi

echo "OK: $APK_OUT"

if [ "${INSTALL:-0}" = "1" ]; then
  if command -v adb >/dev/null 2>&1; then
    adb install -r "$APK_OUT" && \
    adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 && \
    echo "Terpasang & dibuka: $APP ($PKG)"
  else
    echo "adb tidak ada. Pasang manual $APK_OUT ke HP (izinkan sumber tidak dikenal), lalu buka '$APP'."
  fi
fi
