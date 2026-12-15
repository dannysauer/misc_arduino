# Agent Notes — AC Controller

Hints, assumptions, and context for future agents working on this project.

## Hardware

**Main board**: Seeed Studio XIAO ESP32S3 Sense
- Product page: https://www.seeedstudio.com/XIAO-ESP32S3-Sense-p-5639.html
- Wiki / pinout: https://wiki.seeedstudio.com/xiao_esp32s3_getting_started/
- Camera pins: https://wiki.seeedstudio.com/xiao_esp32s3_camera_usage/
- ESP32-S3R8 chip, 8 MB PSRAM (octal), 8 MB Flash, OV2640 camera, PDM mic
- No built-in IR LED — IR LED is external hardware wired to GPIO4 (D3)
- VS1838B IR receiver wired to GPIO3 (D2)
- User-accessible GPIOs on headers: D0–D10 = GPIO1–GPIO9, GPIO43, GPIO44

**AC unit**: Brand/model unknown. IR protocol unknown.
- IR codes must be learned via the VS1838B receiver and the ESPHome log
- After identifying the brand, check https://esphome.io/components/climate/climate_ir.html
  for a native protocol; if supported, replace raw button entities with a
  `climate` entity for a cleaner HA integration

**Power control**: A Z-wave smart outlet already in Home Assistant controls AC
power and tracks consumption. ESPHome does not interact with it. HA template
sensors use `sensor.ac_outlet_power` to gate all display-state readings
(if power ≈ 0 W, AC is off; suppress LED/temperature sensor values).
Adjust the entity ID to match the actual Z-wave outlet entity.

## ESPHome Firmware (`ac-controller.yaml`)

- Board target: `seeed_xiao_esp32s3`, framework `esp-idf`
- Camera at 800×600 / 5 fps; MJPEG stream on `:8080`, snapshot on `:8081`
- IR TX: `remote_transmitter` on GPIO4. Until codes are learned, each button
  only logs a message; its `transmit_raw` block is commented out, because
  ESPHome rejects an empty `code:` list
- IR RX: `remote_receiver` on GPIO3 with `dump: all`; set `logger: INFO`
  once learning is complete to reduce log noise. GPIO3 is a strapping pin;
  `ignore_strapping_warning` is set with the reason in a comment
- Microphone: PDM, clock on GPIO42 (`i2s_lrclk_pin` on the `i2s_audio` bus),
  data on GPIO41 (`i2s_din_pin` on the microphone — it belongs there, not on
  the bus)
- Voice assistant: `use_wake_word: true` plus `start_continuous` when HA
  connects, so wake-word detection runs in HA (openWakeWord). Without a start
  trigger it never listens. `micro_wake_word` is the on-device alternative
- Status LED: amber user LED GPIO21 (active-low), id `status_light` —
  `status_led` is reserved, because it's an integration name
- Camera SCCB bus is a dedicated `i2c:` block (`cam_i2c`); the old
  `i2c_pins:` form is deprecated
- Secrets: copy `secrets.yaml.template` → `secrets.yaml` (gitignored)
- Validate with `esphome config ac-controller.yaml` (needs a `secrets.yaml`;
  the template's API key placeholder isn't valid base64, so put a real or
  dummy 32-byte base64 key in). Last checked clean, no warnings, on ESPHome
  2026.11.3. Never compiled here: that needs the ESP-IDF toolchain download

## Display Reading (`ac_display_reader.py.template`)

- Copy to `/config/scripts/ac_display_reader.py` on the HA host
- Install deps: `apk add py3-pillow ssocr` (HA OS via SSH add-on)
- All `LED_REGIONS` coordinates are `(0, 0, 0, 0)` **placeholders** — must be
  calibrated after physically mounting the XIAO
- Calibration workflow: grab snapshot → open in GIMP → note pixel bounding
  boxes of each LED → paste into script → run `--debug` to tune `THRESHOLD`
- Temperature uses `ssocr`; set `SSOCR_PATH = None` to disable and use HA's
  `image_processing.seven_segments` instead
- HA wiring: `sensor.ac_display_state` (command_line, JSON) → template
  sensors in `ha-notes.yaml`

## HA Configuration (`ha-notes.yaml`)

- Contains sensor, template, and binary_sensor YAML blocks to paste into
  `configuration.yaml` (or split config files)
- Update Z-wave entity IDs: `switch.ac_outlet` and `sensor.ac_outlet_power`
- Frigate/go2rtc config is in commented-out blocks at the bottom (low priority)

## Enclosure (`enclosure/`)

- 5 printed parts: `base_plate` (wall plate), `ball_post` (ball on a post,
  screwed to the plate from behind), `box` (open-backed shell; its closed face
  carries the camera, IR emitter and IR receiver holes), `cover` (flat back
  plate with the ball socket), `socket_cap` (ball clamp)
- The ball-post is separate from the plate so the socket cap can be threaded
  on over the post's foot; after that the cap is captive. The invariant is
  `post_d_base < sock_throat_d < ball_d` — `check.sh` prints it
- The board mounts camera-side-down facing the aperture wall, so the optics
  look out and every solder joint stays inside. Only external cable is USB-C
- Board orientation: 17.8 mm across the pin rows (the USB-C edge, X) by 21 mm
  along the USB axis (Y). An earlier revision had these swapped
- The XIAO has no mounting holes. It's pinched by its two long castellated
  edges between seats on the side walls and two pads on the cover
  (`pinch` = 0.15 mm interference), over pins 5–6 only. The corners are
  avoided on purpose: BOOT/RESET are believed to sit beside the USB-C and the
  U.FL socket at the far end. Cover screws go into posts in the side walls,
  beside the board
- The USB plug's overmold must reach into the end wall, so the opening is
  sized for the overmold (`plug_w`/`plug_h`) and the cover has a notch above it
- IR LED and VS1838B sit in shallow pockets in the aperture wall, either side
  of the camera along Y. The VS1838B's legs leave the bottom of its face, so
  it lies face down with its legs along the floor
- All parametric OpenSCAD; **all** dimensions live in `params.scad`. Values
  marked `VERIFY` are estimates — see "Before you print" in specs.md
- `mocks.scad` holds envelopes for the bought parts; `checks.scad` +
  `check.sh` intersect them with the printed parts, count shells, sweep the
  tilt range and print the captivity numbers. **Run `./check.sh` after any
  geometry change.** Zero-volume overlaps count as touching, not collisions
- Full details in [enclosure/specs.md](enclosure/specs.md)
- Render STLs: `cd enclosure && ./render.sh`; previews: `./render.sh previews`
  (uses `xvfb-run` when there's no display). STLs go to `enclosure/stl/`
  (gitignored); PNGs to `enclosure/preview/`
- OpenSCAD here is 2021.01 from apt. Two traps: a bare `--render` swallows
  the next argument, so put it before `-o` and the file name; and preview
  mode paints every cut face one colour, which is why the section preview is
  built from separately cut STLs
- The container is ephemeral — apt packages don't survive between sessions.
  Reinstall with `sudo apt-get update && sudo apt-get install -y openscad
  xvfb`, and check the exit status rather than grepping the output, which
  once hid a "command not found"
- Seeed's site (wiki, product page, DXF drawings) isn't reachable from the
  cloud sandbox, so board dimensions came from memory. If network access to
  `files.seeedstudio.com` is ever added, check the parameters against the
  XIAO ESP32S3 Sense DXF

## Known TODOs

- [ ] Fill in IR raw codes after learning session (in `ac-controller.yaml`)
- [ ] Calibrate LED_REGIONS pixel coordinates (in `ac_display_reader.py`)
- [ ] Compile and flash the firmware once (config validates; never compiled)
- [ ] Test-print enclosure and adjust `cl` (fit clearance) if board is tight
- [ ] Verify `stack_h` (6.0 mm) and `cam_h` (9.0 mm) against the real board —
      these were estimated, and they set the box height and whether the pads
      reach the board. Seeed's listed 15 mm total suggests they're high
- [ ] Confirm `cam_hole_x` / `cam_hole_y` sit over the actual lens (currently
      assumes the camera is centred on the board; depends on how the flex
      cable is folded)
- [ ] Check the socket grips firmly once printed; if it slips under load,
      reduce `sock_throat_d` for more wrap around the ball (keep it above
      `post_d_base`, or the cap can't be fitted)
- [ ] Confirm the clamp stretch (`clamp_y0`..`clamp_y1`) is bare PCB on both
      faces, and that BOOT/RESET/U.FL really are where the design assumes
- [ ] Decide where the U.FL antenna goes (inside costs range; outside needs a
      slot)
- [ ] Measure the USB cable's overmold and the VS1838B against `plug_*` and
      `vs_*`
