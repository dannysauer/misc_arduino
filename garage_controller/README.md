# Garage automation controller, v1.9

This carrier board connects two Adafruit ESP32 Feather V2 modules to a garage's lights and door sensors. One Feather runs WLED and drives a 12 V RGBW strip. The other runs ESPHome, drives two 12 V white strips, and reads three door contacts.

The strips are the plain analog kind, so each one shows a single color at a time. The board only switches their return wires. The +12 V supply goes from the power supply through a fuse to the strip and never touches this board.

Nobody has built v1.9 yet. It passes KiCad's design checks, but treat the first board as a prototype.

![Top view of the bare board: Feather positions on the left, LiPo area in the center, drivers and MOSFETs on the right](board_top.png)

## Connections

| Connector | Wire to |
| --- | --- |
| J1 | ATX +5 V on pin 1, then three grounds |
| J2 | Door contacts: D1, GND, D2, GND, D3, GND |
| J3 | RGBW strip returns: W, B, G, R |
| J4, J5 | White strip 1 and 2 returns |

Pin 1 is the square pad on each connector.

The board can't switch the power supply on or off. It expects an ATX supply that's already running, for example one with PS_ON# (green) wired to ground.

## GPIO assignments

| Feather | Function | GPIO |
| --- | --- | ---: |
| U1, WLED | Red | 27 |
| U1, WLED | Green | 25 |
| U1, WLED | Blue | 26 |
| U1, WLED | White | 33 |
| U2, ESPHome | White strip 1 | 27 |
| U2, ESPHome | White strip 2 | 26 |
| U2, ESPHome | Door 1 | 34 |
| U2, ESPHome | Door 2 | 39 |
| U2, ESPHome | Door 3 | 36 |

LED outputs are active high. The door inputs have pull-ups on the board, so a closed contact reads low.

## Before you order boards

1. Open `garage_controller_final.kicad_pro` in KiCad 10 and run the design rules checker. Expect no errors and no unconnected items. The remaining warnings cover silkscreen overlaps and local footprint differences.
2. Compare your screw terminals with the 5.00 mm footprints, including body size and wire direction.
3. Order 2 oz copper. The white channel can carry about 6 A for two 16.4 ft strips, and the ground return carries every channel at once.

## Before you plug in USB

> **Warning:** Turn off the ATX supply before connecting USB-C to either Feather. D1 and D2 stop USB from feeding the ATX rail, but they don't stop the ATX rail from feeding a USB port.

After the first flash, over-the-air updates avoid the problem.

## More detail

- [Bill of materials](BOM.md)
- [Assembly notes](ASSEMBLY_NOTES.md), including MOSFET orientation and heat sinks
- [Design changes in v1.9 and v1.8](DRC_FIX_NOTES.md)
- [Powering sensors from U2's STEMMA QT connector](QWIIC_FIRMWARE_NOTE.md)
- [Cover plate text](COVER_PLATE_WARNING.txt)
- [DRC report](DRC_REPORT_v1.9.rpt) and [ERC report](ERC_REPORT_v1.9.rpt) from KiCad 10.0.9
