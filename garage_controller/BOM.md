# Assembly BOM — v1.9 Through-Hole

| References | Qty | Value / function | Package / notes |
|---|---:|---|---|
| U1, U2 | 2 | Adafruit ESP32 Feather V2 w.FL, 8 MB flash + 2 MB PSRAM | Feather headers/sockets |
| U3–U5 | 3 | TC4427A dual non-inverting MOSFET driver | **PDIP-8**, 7.62 mm row; sockets recommended |
| Q1–Q6 | 6 | CSD18511KCS | TO-220, pin 1 G / 2 D-tab / 3 S |
| HS1–HS6 | 6 | Heat sink for Q1–Q6 | Optional, not on the schematic; see the assembly notes for clearance |
| R1–R6 | 6 | 22 Ω | Axial, 1/4 W, 5.08 mm pitch |
| R7–R18, R22–R24 | 15 | 10 kΩ | Axial, 1/4 W, 5.08 mm pitch |
| R19–R21 | 3 | 1 kΩ | Axial, 1/4 W, 5.08 mm pitch |
| C1–C3 | 3 | 1 µF leaded ceramic / monolithic | 2.54 mm pitch, driver bypass |
| C4 | 1 | 100 µF, ≥10 V | Radial electrolytic, 8 mm body / 5 mm pitch |
| C5–C7 | 3 | 100 nF ceramic | Through-hole disc, 2.54 mm pitch |
| D1, D2 | 2 | 1N5819 | DO-41 axial, 10.16 mm pitch |
| F1 | 1 | Resettable PTC, about 1.5 A hold | 5.08 mm pitch; bridge only if externally fused |
| J1 | 1 | 4-position 5.00 mm terminal | +5 V, GND, GND, GND; wire entry toward bottom |
| J2 | 1 | 6-position 5.00 mm terminal | D1, GND, D2, GND, D3, GND; wire entry toward top |
| J3 | 1 | 4-position 5.00 mm terminal | W, B, G, R switched returns; wire entry toward right |
| J4, J5 | 2 | 1-position 5.00 mm terminal | White-strip returns; wire entry toward right |
| BT1 | 1 | LiPo mechanical area | 30.5 × 50 mm with four 3 × 8 mm routed slots |
| MH1–MH4 | 4 | M3 mounting holes | 3.2 mm NPTH |

No carrier-board SMD footprints are used. Use U2's onboard STEMMA QT / Qwiic connector.
