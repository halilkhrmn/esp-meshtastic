# Firmware

This repository does not vendor the full Meshtastic firmware. It keeps only the
custom board variant and tested build outputs:

- `variants/esp32/diy/ra01h_devkit/variant.h` — custom pin definitions
- `variants/esp32/diy/ra01h_devkit/platformio.ini` — `diy-ra01h-devkit` environment
- `prebuilt/v2.7.26.54e0d8d/` — prebuilt firmware for this board

The upstream source is pulled from `meshtastic/firmware` on every build, and
this variant is copied over it. See the root `README.md` for daily automated
builds and usage instructions.
