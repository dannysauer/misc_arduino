# Design changes

## v1.9

KiCad's own checks found 50 shorts and 38 missing connections in v1.8. The custom checker used for v1.8 had missed them.

- Rotated 29 parts by 180 degrees. They had been placed with the wrong rotation direction, which swapped their pads and caused every short and missing connection.
- Moved the tab to the correct side of the TO-220 outline. The v1.8 silkscreen would have led you to swap gate and source on all six MOSFETs. DRC can't detect that kind of error.
- Moved the schematic labels onto the pins they belong to. The schematic now matches the board.
- Removed isolated scraps of copper from the ground zones.
- Replaced the custom check reports and previews with KiCad's DRC and ERC reports and a board render.

The traces didn't move, and no parts or part values changed.

## v1.8

The supplied v1.6 KiCad DRC report had 155 violations caused mainly by wrong pad/orientation assumptions in the earlier SOIC/TO-220 output section. The unreleased v1.7 through-hole draft removed those parts but its custom checker still found Feather-row crossings, misplaced battery slots, close bypass-cap routing, and I2C breakout routes that were no longer needed.

v1.8 addresses those root causes rather than suppressing rules:

- zero carrier SMD pads;
- no carrier Qwiic/I2C connector or I2C routing;
- no USB service jumpers;
- corrected nearby battery slots;
- explicit fanout away from every used Feather pad;
- corrected TC4427A input pull-down orientation;
- corrected TO-220 pad spacing and drain neck-down;
- outward-facing right-edge terminal bodies;
- separated +5 V and ground routing at J1/F1;
- dedicated high-current ground trunk;
- two clean GND-zone outlines ready for refill.
