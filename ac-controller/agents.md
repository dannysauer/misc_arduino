# Agent Notes — AC Controller

Hints, assumptions, and context for future agents working on this project.

## Hardware

**Main board**: Seeed Studio XIAO ESP32S3 Sense

- Product page: <https://www.seeedstudio.com/XIAO-ESP32S3-Sense-p-5639.html>
- Wiki / pinout: <https://wiki.seeedstudio.com/xiao_esp32s3_getting_started/>
- Camera pins: <https://wiki.seeedstudio.com/xiao_esp32s3_camera_usage/>
- ESP32-S3R8 chip, 8 MB PSRAM (octal), 8 MB Flash, OV2640 camera, PDM mic
- No built-in IR LED — IR LED is external hardware wired to GPIO4 (D3)
- VS1838B IR receiver wired to GPIO3 (D2)
- User-accessible GPIOs on headers: D0–D10 = GPIO1–GPIO9, GPIO43, GPIO44

**AC unit**: Brand/model unknown. IR protocol unknown.

- IR codes must be learned via the VS1838B receiver and the ESPHome log
- After identifying the brand, check
  <https://esphome.io/components/climate/climate_ir.html> for a native
  protocol; if supported, replace raw button entities with a `climate` entity
  for a cleaner HA integration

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
  dummy 32-byte base64 key in). Last checked valid on ESPHome 2026.11.3,
  with one warning: it recommends OTA `encryption` over the `password` the
  config uses. Never compiled here: that needs the ESP-IDF toolchain download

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
- Board dimensions come from Seeed's STEP model (XIAO ESP32S3 Sense v24),
  which the user uploaded. Everything is on one face of the main PCB: USB-C
  (mid-mount), BOOT/RESET, shield, U.FL, and the expansion board stacked on
  top with the camera folded over the USB end. The other face (the "back")
  is flat. Main PCB 17.78 × 20.95 × 1.25; lens tip 13.96 above the back;
  lens axis (0.64, 6.95) from the PCB centre
- The board mounts camera-first facing the aperture wall, so the optics look
  out and every solder joint stays inside. The cover presses the flat back
- The XIAO has no mounting holes, and the expansion board covers the
  component face to within 0.5 mm of both long edges except at the USB end.
  So the clamp is there: two seat columns from the floor meet the long-edge
  strips over pin 1 (D0 / 5V, both unwired), outboard of the buttons, and two
  cover pads press the back opposite them (`pinch` = 0.15 mm). A back-stop on
  the cover at the far end stands 0.05 mm off the back. Cover screws go into
  posts in the side walls, beside the board
- The USB plug's overmold must reach into the end wall, so the opening is
  sized for the overmold (`plug_w`/`plug_h`). It's open to the rim; the cover
  only notches itself if the plug stands taller than the rim
- The U.FL socket is near the far end, under the expansion board. A slot in
  the far end wall, open to the rim, lets the antenna lead run straight out
- IR LED and VS1838B sit side by side in shallow pockets in the far half of
  the aperture wall; the camera takes the USB half. The VS1838B's legs leave
  the bottom of its face, so it lies face down with its legs along the floor
- No microSD card: in the model an inserted card overhangs the USB end by
  3.1 mm and would hit the end wall
- All parametric OpenSCAD; **all** dimensions live in `params.scad`. It also
  holds `shell_outline()`, the rounded outline (`corner_r`) that the box and
  cover share so their seam stays flush. Only the vertical corners are
  rounded: the cover's screw counterbores are 0.6 mm from the side faces
- `mocks.scad` builds the board from the STEP parts' bounding boxes, kept in
  the STEP frame and moved into the box by `from_step()`. They were checked
  to enclose every surface point of the real model (card excluded).
  `checks.scad` + `check.sh` intersect the mocks with the printed parts,
  count shells, sweep the tilt range and print the captivity numbers. **Run
  `./check.sh` after any geometry change.** Zero-volume overlaps count as
  touching, not collisions; `pads_reach` and `seats_reach` must overlap
- Full details in [enclosure/specs.md](enclosure/specs.md)
- Render STLs: `cd enclosure && ./render.sh`; previews: `./render.sh previews`
  (uses `xvfb-run` when there's no display). STLs go to `enclosure/stl/` and
  **are committed**, marked `linguist-generated` in the root
  `.gitattributes`. They come from `print.scad` at `$fn = 128`, laid on z = 0
  in print orientation (cover and cap flipped), with triangles sorted so
  the same geometry gives the same bytes. The `render-stls` pre-commit hook
  (root `.pre-commit-config.yaml`) re-runs `render.sh` when a `.scad` file
  changes; pre-commit.ci skips it (no OpenSCAD there). If you commit without
  the hook, re-run `./render.sh` and commit the STLs with the change. PNGs go
  to `enclosure/preview/` and no hook regenerates them
- Run `pre-commit run --all-files` before pushing: CI runs the same hooks
  (whitespace, YAML syntax, markdownlint, shellcheck) on the whole repo
- `-D` overrides work on values from the included `params.scad` (e.g.
  `-D '$fn=128'`, `-D corner_r=6`), since `include` is textual and the
  command-line assignment comes last
- OpenSCAD here is 2021.01 from apt. Two traps: a bare `--render` swallows
  the next argument, so put it before `-o` and the file name; and preview
  mode paints every cut face one colour, which is why the section preview is
  built from separately cut STLs
- The container is ephemeral — apt packages don't survive between sessions.
  Reinstall with `sudo apt-get update && sudo apt-get install -y openscad
  xvfb`, and check the exit status rather than grepping the output, which
  once hid a "command not found"
- Seeed's site isn't reachable from the cloud sandbox. The STEP model came in
  as an upload and isn't in the repo (it's large and Seeed's). To inspect it
  again, read it with OpenCascade (`pip install cadquery-ocp` in a venv; walk
  the XCAF tree with `TDF_ChildIterator`, since this OCP build has no
  `TDF_LabelSequence`)

## Known TODOs

- [ ] Fill in IR raw codes after learning session (in `ac-controller.yaml`)
- [ ] Calibrate LED_REGIONS pixel coordinates (in `ac_display_reader.py`)
- [ ] Compile and flash the firmware once (config validates; never compiled)
- [ ] Test-print enclosure and adjust `cl` (fit clearance) if board is tight
- [ ] Check the real camera's position against `lens_h`, `cam_x`, `cam_y`.
      It hangs on a folded flex, so it may not sit exactly where Seeed's
      model puts it
- [ ] Check the socket grips firmly once printed; if it slips under load,
      reduce `sock_throat_d` for more wrap around the ball (keep it above
      `post_d_base`, or the cap can't be fitted)
- [ ] Check the board doesn't rock in the clamp; it's held at the USB end
      only, with a back-stop at the far end
- [ ] Measure the USB cable's overmold and the VS1838B against `plug_*` and
      `vs_*`
