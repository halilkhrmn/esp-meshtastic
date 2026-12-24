<p align="center">
  <img src="docs/images/node-working.jpg" alt="Working ESP32 + Ra-01H Meshtastic node with OLED" width="360">
</p>

<h1 align="center">ESP-Meshtastic — DIY LoRa Mesh Node</h1>

<p align="center">
  Custom ESP32 + Ai-Thinker Ra-01H + 0.96" OLED Meshtastic node<br>
  Custom PCB, pinout variant for Meshtastic firmware, prebuilt binaries and automated daily builds.
</p>

<p align="center">
  <a href="https://github.com/halilkhrmn/esp-meshtastic/actions/workflows/build-firmware.yml"><img src="https://github.com/halilkhrmn/esp-meshtastic/actions/workflows/build-firmware.yml/badge.svg" alt="Build custom firmware"></a>
  <img src="https://img.shields.io/badge/Meshtastic%20variant-diy--ra01h--devkit-blue" alt="Meshtastic variant">
  <img src="https://img.shields.io/badge/MCU-ESP32-informational" alt="ESP32">
  <img src="https://img.shields.io/badge/Radio-SX1276%20%2F%20Ra--01H-orange" alt="Ra-01H">
</p>

---

## Overview

This is a compact, home-made Meshtastic node built around off-the-shelf modules
on a custom carrier PCB. It runs the upstream **Meshtastic firmware** with a
small custom board variant (`diy-ra01h-devkit`) that only defines the pinout
and radio configuration for this board.

- **MCU:** 30-pin ESP32 DevKit (CH340C, USB-C)
- **Radio:** Ai-Thinker Ra-01H — SX1276, 803–930 MHz, up to 18 dBm
- **Display:** 0.96" SSD1306 I2C OLED
- **Button:** On-board BOOT button (GPIO0) used as the user button
- **Power:** USB-C; no battery/charging circuit on the schematic
- **Firmware:** Meshtastic `diy-ra01h-devkit` custom variant (tested on `v2.7.26.54e0d8d`)

The board shows up in the Meshtastic app as a custom ESP32 device and displays
the standard Meshtastic UI on its OLED.

## Roadmap

See [ROADMAP.md](ROADMAP.md) for the full list. Current snapshot:

- [x] Custom PCB, prototype assembly and pinout verification
- [x] Custom `diy-ra01h-devkit` Meshtastic variant + prebuilt firmware
- [x] Daily automated builds against upstream Meshtastic firmware
- [ ] Battery & power circuit (cell, charger/protection, 3.3 V supply, battery sense)
- [ ] Antenna (mount/install an antenna on the prepared antenna spot)
- [ ] 3D-printed enclosure (USB-C, OLED, button and antenna cutouts)
- [ ] Power switch / extra controls, power & range testing
- [ ] Rev 2 PCB and final BOM/assembly documentation

## Photo Gallery

| PCB | Assembled |
| :---: | :---: |
| <img src="docs/images/pcb-front.jpg" alt="Bare custom PCB front" width="380"> | <img src="docs/images/node-top.jpg" alt="Assembled node top view" width="380"> |

| Two nodes | PCB batch |
| :---: | :---: |
| <img src="docs/images/pair-nodes.jpg" alt="Two assembled Meshtastic nodes" width="380"> | <img src="docs/images/pcb-batch.jpg" alt="Batch of bare PCBs" width="380"> |

## Pinout

These pins match the Altium schematic/PCB netlist and are defined in
[`firmware/variants/esp32/diy/ra01h_devkit/variant.h`](firmware/variants/esp32/diy/ra01h_devkit/variant.h).

| Function | ESP32 GPIO | Notes |
| :--- | :---: | :--- |
| OLED SDA | 21 | I2C |
| OLED SCL | 22 | I2C |
| Ra-01H SCK | 18 | SPI |
| Ra-01H MISO | 19 | SPI |
| Ra-01H MOSI | 23 | SPI |
| Ra-01H NSS / CS | 5 | SPI chip select |
| Ra-01H RESET | 15 | |
| Ra-01H DIO0 / IRQ | 2 | Also drives the blue LED on the DevKit |
| Ra-01H DIO1 | 4 | |
| Ra-01H DIO2 | 16 | |
| User button | 0 | BOOT button, `INPUT_PULLUP`, active low |

Radio settings in the variant:

- `#define USE_RF95` (SX1276 driver)
- `#define RF95_MAX_POWER 17` — the module is rated for 18 dBm, but RadioLib only
  accepts 2–17 or 20 dBm on `PA_BOOST`, so the safe limit is 17 dBm.
- No GPS, battery divider, or other peripherals are defined.

Select the correct LoRa region (e.g. `EU_868` or `US_915`) in the Meshtastic app
for 803–930 MHz operation.

## Repository Structure

```text
.
├── docs/images/                        # Showcase photos
├── firmware/
│   ├── variants/esp32/diy/ra01h_devkit/ # Custom Meshtastic board variant
│   │   ├── variant.h
│   │   └── platformio.ini
│   └── prebuilt/v2.7.26.54e0d8d/       # Prebuilt binaries for this board
├── hardware/
│   ├── README.md
│   └── altium/Meshtastic/              # Altium Designer project + libraries + outputs
├── scripts/build-firmware.sh           # Local upstream build script
└── .github/workflows/build-firmware.yml # Daily upstream build + release
```

## Flashing Prebuilt Firmware

The tested build is in
[`firmware/prebuilt/v2.7.26.54e0d8d/`](firmware/prebuilt/v2.7.26.54e0d8d/):

| File | Purpose |
| :--- | :--- |
| `firmware-diy-ra01h-devkit-*.factory.bin` | Full merged flash image (bootloader + partition table + app) — flash at `0x0` |
| `firmware-diy-ra01h-devkit-*.bin` | Application image for OTA updates / `0x10000` |
| `littlefs-diy-ra01h-devkit-*.bin` | LittleFS filesystem image at `0x300000` |
| `firmware-diy-ra01h-devkit-*.mt.json` | Meshtastic firmware manifest |
| `device-install.sh` / `device-update.sh` | Upstream esptool helper scripts |

### First install (USB-C)

Using esptool (v4 or v5):

```bash
esptool --chip esp32 --port /dev/ttyUSB0 --baud 921600 \
  write-flash 0x0 \
  firmware/prebuilt/v2.7.26.54e0d8d/firmware-diy-ra01h-devkit-2.7.26.54e0d8d.factory.bin
```

Or with the upstream helper script (requires `jq`):

```bash
./firmware/prebuilt/v2.7.26.54e0d8d/device-install.sh \
  -p /dev/ttyUSB0 \
  -f firmware/prebuilt/v2.7.26.54e0d8d/firmware-diy-ra01h-devkit-2.7.26.54e0d8d.factory.bin
```

### OTA update

After the node is running Meshtastic, send the application binary
(`firmware-diy-ra01h-devkit-*.bin`) through the Meshtastic app's OTA update
screen or the Meshtastic web flasher. Keep the node on USB power during updates.

## Building from Source

Requirements: Git, Python 3, PlatformIO (`pip install -U platformio`).

### Automated build script

```bash
./scripts/build-firmware.sh develop             # latest upstream develop
./scripts/build-firmware.sh v2.7.26.54e0d8d     # specific upstream tag
```

The script clones/fetches `meshtastic/firmware` into `.build/meshtastic-firmware`,
copies the custom variant into `variants/esp32/diy/ra01h_devkit/`, builds the
`diy-ra01h-devkit` environment and writes the output to `dist/<version>/`.

### Manual build

```bash
git clone --recursive https://github.com/meshtastic/firmware.git upstream
mkdir -p upstream/variants/esp32/diy/ra01h_devkit
cp firmware/variants/esp32/diy/ra01h_devkit/* upstream/variants/esp32/diy/ra01h_devkit/
cd upstream
pio run -e diy-ra01h-devkit
```

Build artifacts are written to `.pio/build/diy-ra01h-devkit/`.

## Automatic Upstream Updates

Because only the board variant differs from upstream, this repository does not
vendor the whole Meshtastic firmware. Instead,
[`.github/workflows/build-firmware.yml`](.github/workflows/build-firmware.yml)
runs:

- **Daily** at 04:00 UTC
- **On push** when the variant or build script changes
- **Manually** via *Actions → Build custom firmware → Run workflow*

The workflow fetches the chosen `meshtastic/firmware` ref (default: `develop`),
overlays the custom variant, builds it and publishes a GitHub Release named
`diy-<version>` with the binaries attached. If a release for that version
already exists, publishing is skipped. To build a specific stable/tag version,
run the workflow manually and set `upstream_ref` (for example
`v2.7.26.54e0d8d`).

If an upstream change breaks compilation, the workflow fails and GitHub sends
the usual failure notification; no upstream merge conflicts are possible
because the variant is overlaid at build time.

## Hardware Design Files

The drawing files are an **Altium Designer** project located in
[`hardware/altium/Meshtastic/`](hardware/altium/Meshtastic/). Open
`Meshtastic.PrjPcb` in Altium Designer. The project includes:

- Schematic: `Meshtastic.SchDoc`
- SMD PCB: `Meshtastic.PcbDoc`
- THT PCB alternative: `Meshtastic_THT.PcbDoc`
- Production outputs (Gerber/Excellon): `Project Outputs for Meshtastic/`
- Symbol/footprint/3D libraries: `Library/`

See [`hardware/README.md`](hardware/README.md) for details.

## License

The firmware variant and prebuilt binaries are based on
[Meshtastic firmware](https://github.com/meshtastic/firmware), licensed under
GPL-3.0. See [`LICENSE`](LICENSE). Hardware design files are provided as-is for
this project.
