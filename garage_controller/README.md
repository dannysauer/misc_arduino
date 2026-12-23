# Garage Automation Controller — v1.8 Through-Hole Routing Fix

This revision is the fabrication-check candidate requested after the v1.7 draft review.

## Intentional simplifications

- The carrier no longer duplicates STEMMA QT / Qwiic connectors. Use the ESPHome Feather U2 onboard connector directly.
- The Feather V2 switches power to its onboard QT connector under firmware control. If a sensor is detected but remains unpowered in ESPHome, verify that the board-specific NeoPixel/I2C power control is driven high.
- The two USB service jumpers were removed. D1 and D2 remain as Schottky feeds from ATX +5 V to each Feather VBUS, which blocks USB from back-feeding the ATX rail when the PSU is off. **Power off the ATX supply before connecting either Feather USB-C port.**
- All carrier-board electrical components are through-hole. The Feather modules themselves contain factory-assembled SMD parts.

## Routing corrections

- Moved the LiPo zip-tie slots next to the battery body, outside both Feather and driver footprints.
- Re-fanned every Feather signal away from its header row before traveling laterally.
- Rebuilt the door-input routes so no track runs along or across adjacent Feather header pads.
- Reoriented the input pull-down resistors so their signal pads line up with the TC4427A input pins.
- Reduced TO-220 pad diameter from 2.4 mm to 2.0 mm on 2.54 mm pitch.
- Added 1.5 mm drain necks before widening the switched-return traces to 3.0 mm.
- Moved F1 left of J1 so the +5 V input route cannot cross the three J1 ground pads.
- Routed the high-current source returns into a dedicated 3 mm B.Cu trunk.
- Right-edge terminal footprints are native vertical-pad footprints with the housing and `WIRE OUT ->` marking pointing outside the board.

## Refill and native DRC

1. Open `garage_controller_final.kicad_pro` in KiCad 10.0.3.
2. Press **B** to refill both GND zones.
3. Save the project.
4. Run **Inspect → Design Rules Checker** with errors and warnings included.
5. Inspect the right-edge terminal footprints on F.Fab/F.SilkS and confirm the `WIRE OUT ->` side faces outside the board. The custom terminal footprints intentionally have no 3D models.
6. Confirm the exact drill, pitch, body size, and wire-entry geometry against the screw terminals you own.
7. Send the resulting DRC report back for the next pass.

The included custom report is a geometry/connectivity screen, not a replacement for KiCad DRC.
