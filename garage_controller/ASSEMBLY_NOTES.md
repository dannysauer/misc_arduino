# Hand-assembly notes

1. Solder axial resistors and D1/D2 first. Observe the diode bands.
2. Install the three DIP sockets and the small leaded ceramic capacitors.
3. Install C4, F1, terminal blocks, and Feather sockets/headers.
4. Install Q1–Q6 last, standing upright. Face each metal tab toward J3–J5, with the gate in the square pad nearest the J2 edge. Turning one around swaps its gate and source.
   - The tabs are live drains. If two or more share a heat sink, insulate every tab and its screw.
   - There's about 8.8 mm between the tab face and the terminal blocks, and about 2.7 mm between neighboring MOSFET outlines. Check your heat sinks against both.
   - At 6 A, conduction loss is about 0.15 W, so heat sinks add margin here but shouldn't be essential.
5. Power off the ATX supply before connecting either Feather USB-C port.
6. Use the ESPHome Feather U2 onboard STEMMA QT / Qwiic connector directly. Its power rail is firmware-controlled; verify it is enabled in the ESPHome configuration if attached sensors remain unpowered.
7. Bring up one LED channel at a time from a current-limited supply.
8. Verify MOSFET, terminal, PCB-trace, and wire temperature at maximum expected load.
9. Use foam and non-metallic zip ties around the LiPo; do not cinch or crease the pouch.
10. Ground pads use solid plane connections to avoid starved-thermal DRC findings. Use a temperature-controlled iron with adequate thermal capacity and allow the joint to heat fully.
