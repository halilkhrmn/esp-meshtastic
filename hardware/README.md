# Hardware / PCB

`altium/Meshtastic/` contains the Altium Designer project for the custom
Meshtastic LoRa node board.

- `Meshtastic.PrjPcb` — Altium Designer project
- `Meshtastic.SchDoc` — schematic
- `Meshtastic.PcbDoc` — SMD PCB
- `Meshtastic_THT.PcbDoc` — THT PCB alternative
- `Project Outputs for Meshtastic/` — Gerber / production outputs
- `Library/` — symbol, footprint and 3D model libraries

## Main components

- 30-pin ESP32 DevKit (CH340C, USB-C)
- Ai-Thinker Ra-01H — SX1276, 803–930 MHz, 18 dBm maximum
- 0.96" SSD1306 I2C OLED
- C1–C4 decoupling capacitors
