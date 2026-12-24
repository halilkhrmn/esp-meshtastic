# Roadmap

Planned work for the ESP-Meshtastic DIY node. Items are updated as the hardware
and firmware evolve.

## Done

- [x] Custom carrier PCB design (SMD + THT projects in Altium Designer)
- [x] Prototype assembly: 30-pin ESP32 DevKit + Ra-01H + 0.96" OLED
- [x] Bring-up and pin verification from the schematic/PCB netlist
- [x] Custom Meshtastic variant: `diy-ra01h-devkit`
- [x] First working Meshtastic node with OLED UI
- [x] Prebuilt firmware binaries and reproducible build script
- [x] Automated daily build workflow against upstream Meshtastic firmware

## Next

- [ ] **Battery & power circuit** — add a Li-ion/LiPo cell, charging/protection
      circuit (e.g. TP4056 module) and stable 3.3 V supply for the ESP32 and
      Ra-01H, plus a battery voltage divider so Meshtastic can report battery
      level.
- [ ] **Antenna** — antenna pad/placement is ready on the PCB; add and tune the
      antenna for the target band (868/915 MHz).
- [ ] **3D-printed enclosure** — design a compact case with cutouts for USB-C,
      OLED window, BOOT button and antenna, plus mounting points.
- [ ] **Power switch / user controls** — consider an accessible power switch and
      any extra button(s) needed for daily use.
- [ ] **Power and RF testing** — measure battery life, current draw and real
      world range; verify BT/Wi-Fi coexistence behaviour.
- [ ] **Rev 2 PCB** — fix any prototype issues and integrate battery, charger,
      power switch and antenna connector directly on the board.
- [ ] **Final documentation** — final BOM, assembly notes and usage guide.

## Ideas / Later

- [ ] Larger battery option and optimized low-power configuration
- [ ] External antenna connector (U.FL/IPEX or SMA)
- [ ] Custom front panel / labels
- [ ] Multiple-node field test and range comparison
