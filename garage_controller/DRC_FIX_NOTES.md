# v1.8 DRC and routing changes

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
