# BrainBoard

![ESP32-S3](https://img.shields.io/badge/ESP32--S3-WROOM--1-005f73?style=for-the-badge&logo=espressif) ![Altium](https://img.shields.io/badge/Altium-Designer-a5915f?style=for-the-badge&logo=altiumdesigner) ![Status](https://img.shields.io/badge/Status-In%20Development-orange?style=for-the-badge)

The BrainBoard is the robot's high-level controller. It runs the strategy, reads the sensors, and sends commands to the [ControlBoard](../ControlBoard/), which drives the motors and actuators.

## Features

- **MCU**: ESP32-S3-WROOM-1 (Wi-Fi + BLE)
- **Power input**: 2S battery (via the ControlBoard connector) or USB-C, selected automatically by a TPS2121 power mux
- **Power rails**:
  - 5 V: TPS63070 buck-boost (works across the full 2S battery range)
  - 3.3 V: ADM7172 low-noise LDO
- **USB-C**: native USB for programming and debugging, with ESD protection (USBLC6-2P6)
- **LED strip output**: 3.3 V to 5 V level shifter for addressable LEDs
- **Status LEDs**: show the active power source
- **Buttons**: RESET (EN) and BOOT (GPIO0)

## Connectors

| Ref | Function | Pinout |
|-----|----------|--------|
| J4 | USB-C | Power + USB data |
| J5 | ControlBoard link (SPI) | CLK, CS, HANDSHAKE, MISO, MOSI, VBAT, GND |
| J3 | LiDAR (UART) | +5 V, TX, RX, GND |
| J2 | Debug UART0 | 3.3 V, RX, TX, GND |
| J1 | Addressable LED strip | +5 V, DATA, GND |

J1, J2, J3 and J5 are JST XH (2.5 mm) headers.

## Repository content

- `PamisBrainBoard/`: Altium Designer project (schematics, PCB, libraries)
- `Order_files_PamisBrainBoard/`: manufacturing files

## Manufacturing (JLCPCB)

The files ready to order are in [`Order_files_PamisBrainBoard/`](Order_files_PamisBrainBoard/):

| File | Content |
|------|---------|
| `Project Outputs for PamisBrainBoard.zip` | Gerber and drill files |
| `Bill of Materials JLC-PamisBrainBoard(Variant of PamisBrainBoard JLC).xlsx` | BOM (JLC variant) with LCSC part numbers |
| `CPL_JLC.csv` | Pick and place with JLCPCB rotations |

To regenerate `CPL_JLC.csv` after running `Job1.OutJob`, run the rotation script in Altium:
**File → Run Script → Browse → `PamisBrainBoard/JLC_CPL.PrjScr` → `MakeJlcCpl`**.
It writes `CPL_JLC.csv` to `Project Outputs for PamisBrainBoard/Pick Place/` with the JLCPCB rotation offsets applied (U3/U4/U5 +270°, Q1/U2/J5 +180°, resistors +90°).

## Related

- [`../ControlBoard/`](../ControlBoard/): motor control, actuators, and power electronics
- [`../README.md`](../README.md): repository overview

## Status

In development.
