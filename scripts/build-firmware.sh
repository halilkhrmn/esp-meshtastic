#!/usr/bin/env bash
# Fetch the upstream Meshtastic firmware and build our custom diy-ra01h-devkit variant.
# Usage: ./scripts/build-firmware.sh [upstream_ref]
# Examples: ./scripts/build-firmware.sh develop
#           ./scripts/build-firmware.sh v2.7.26.54e0d8d
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_URL="${MESHTASTIC_FIRMWARE_URL:-https://github.com/meshtastic/firmware.git}"
REF="${1:-develop}"
ENV_NAME="diy-ra01h-devkit"
VARIANT_SRC="$ROOT/firmware/variants/esp32/diy/ra01h_devkit"
UPSTREAM_DIR="${MESHTASTIC_FIRMWARE_DIR:-$ROOT/.build/meshtastic-firmware}"

if [ -x "$ROOT/.venv/bin/pio" ]; then
  export PATH="$ROOT/.venv/bin:$PATH"
fi
if ! command -v pio >/dev/null 2>&1; then
  echo "Error: PlatformIO (pio) not found. Install with: python3 -m pip install -U platformio" >&2
  exit 1
fi

if [ ! -d "$UPSTREAM_DIR/.git" ]; then
  echo "==> Cloning upstream: $UPSTREAM_URL"
  mkdir -p "$(dirname "$UPSTREAM_DIR")"
  git clone "$UPSTREAM_URL" "$UPSTREAM_DIR"
fi

echo "==> Fetching upstream ref: $REF"
git -C "$UPSTREAM_DIR" fetch --tags --force origin "$REF"
git -C "$UPSTREAM_DIR" checkout --force --detach FETCH_HEAD
git -C "$UPSTREAM_DIR" submodule sync --recursive
git -C "$UPSTREAM_DIR" submodule update --init --recursive

echo "==> Overlaying custom variant: variants/esp32/diy/ra01h_devkit"
mkdir -p "$UPSTREAM_DIR/variants/esp32/diy/ra01h_devkit"
cp "$VARIANT_SRC/variant.h" "$VARIANT_SRC/platformio.ini" \
  "$UPSTREAM_DIR/variants/esp32/diy/ra01h_devkit/"

echo "==> Building: $ENV_NAME"
(cd "$UPSTREAM_DIR" && ./bin/build-esp32.sh "$ENV_NAME")

VERSION="$(cd "$UPSTREAM_DIR" && ./bin/buildinfo.py long)"
DIST="$ROOT/dist/$VERSION"
mkdir -p "$DIST"

for f in \
  "$UPSTREAM_DIR/release/firmware-$ENV_NAME-$VERSION.bin" \
  "$UPSTREAM_DIR/release/firmware-$ENV_NAME-$VERSION.factory.bin" \
  "$UPSTREAM_DIR/release/firmware-$ENV_NAME-$VERSION.mt.json" \
  "$UPSTREAM_DIR/release/littlefs-$ENV_NAME-$VERSION.bin"; do
  [ -f "$f" ] && cp "$f" "$DIST/"
done

cp "$UPSTREAM_DIR/bin/device-install.sh" "$UPSTREAM_DIR/bin/device-update.sh" "$DIST/"
chmod +x "$DIST/device-install.sh" "$DIST/device-update.sh"

rm -f "$DIST/SHA256SUMS"
(cd "$DIST" && sha256sum * > SHA256SUMS)

mkdir -p "$ROOT/dist"
printf '%s\n' "$VERSION" > "$ROOT/dist/version.txt"

echo "==> Done: $DIST"
ls -lh "$DIST"
