# Hand-assembly notes

1. Solder axial resistors and D1/D2 first. Observe the diode bands.
2. Install the three DIP sockets and the small leaded ceramic capacitors.
3. Install C4, F1, terminal blocks, and Feather sockets/headers.
4. Install Q1–Q6 last. Their metal tabs are drains and must not share an uninsulated conductive heatsink.
5. Power off the ATX supply before connecting either Feather USB-C port.
6. Use the ESPHome Feather U2 onboard STEMMA QT / Qwiic connector directly. Its power rail is firmware-controlled; verify it is enabled in the ESPHome configuration if attached sensors remain unpowered.
7. Bring up one LED channel at a time from a current-limited supply.
8. Verify MOSFET, terminal, PCB-trace, and wire temperature at maximum expected load.
9. Use foam and non-metallic zip ties around the LiPo; do not cinch or crease the pouch.
10. Ground pads use solid plane connections to avoid starved-thermal DRC findings. Use a temperature-controlled iron with adequate thermal capacity and allow the joint to heat fully.
