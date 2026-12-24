// Custom PCB: 30-pin ESP32 DevKit (CH340C) + Ai-Thinker Ra-01H (SX1276, 803-930 MHz) + 0.96" I2C OLED
// Pins taken from the board's Altium schematic and PCB netlist.

// OLED
#define I2C_SDA 21
#define I2C_SCL 22

// The BOOT button on the DevKit is the only button available
#define BUTTON_PIN 0
#define BUTTON_NEED_PULLUP

// Do not copy these from DIY V1, they collide with the radio on this board:
//   LED_POWER 2 (DIO0), EXT_PWR_DETECT 4 (DIO1), GPS_TX_PIN 15 (RESET)
// There is no battery divider (BATTERY_PIN) and no GPS on this board either.

// Ra-01H
#define USE_RF95
#define LORA_SCK 18
#define LORA_MISO 19
#define LORA_MOSI 23
#define LORA_CS 5
#define LORA_RESET 15
#define LORA_DIO0 2 // IRQ, also drives the blue LED on the DevKit
#define LORA_DIO1 4
#define LORA_DIO2 16

// The module is rated for 18 dBm. RadioLib only accepts 2-17 or 20 dBm on PA_BOOST, so stop at 17.
#define RF95_MAX_POWER 17
