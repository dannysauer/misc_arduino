# Enclosure specifications

An adjustable camera mount for the **Seeed Studio XIAO ESP32S3 Sense**, aimed at
an AC unit's display panel. The camera, IR emitter and IR receiver all look out
of one face, and the only cable leaving the box is USB-C.

## Parts

| File | Part | Rough print time |
|---|---|---|
| `base_plate.scad` | Wall plate, screws to the wall | ~45 min |
| `ball_post.scad` | Ball on a tapered post, screws to the plate | ~30 min |
| `box.scad` | Open-backed shell, optics in the front face | ~1.5 h |
| `cover.scad` | Flat back plate carrying the ball socket | ~1 h |
| `socket_cap.scad` | Ball clamp, bolts to the cover | ~15 min |

The rest of the directory supports those five:

| File | Purpose |
|---|---|
| `params.scad` | Every dimension. Change numbers here, never in the part files. |
| `assembly.scad` | Preview only, never export it. Set `tilt`, `explode` or `section = true` to look around. |
| `mocks.scad` | Stand-ins for the board, camera, USB plug and IR parts |
| `checks.scad`, `check.sh` | Collision tests and shell counts — run `./check.sh` after any change |
| `render.sh` | Exports STLs, or refreshes `preview/*.png` |

## How it works

The box is a shell that's open at the back. Its closed face points at the AC
unit and carries all three optical holes. The board goes in **camera side
facing that face**, so the lens and the IR parts look out through it and every
solder joint stays inside. The cover closes the back, carries the ball socket,
and pinches the board.

```
     −Z  ← camera, IR emitter and IR receiver all look this way
   ┌──────────────────────┐   aperture wall: 3 holes, nothing else
   │ ▓LED   ▓cam    ▓rx   │   IR parts sit in pockets either side of the lens
   │        gap           │
   │ ┌────────────────┐   │   board, camera side down, resting by its long
   │ │     board      │══╪══ edges on seats; USB plug passes into the wall
   │ └────────────────┘   │
   │    wiring space      │
   ├──────────────────────┤   cover plate, 4 × M3 into posts in the side walls
   │        cover         │   ball socket is recessed into its thickness
   └──────────┬───────────┘
          ( ball )             socket_cap, 2 × M3, captive on the post
              │
           ▐ post ▌            ball_post
        ┌────┴─────┐
        │  plate   │           base_plate: M3 from behind into the post,
        └──────────┘           2 × Spax #8 into the wall
```

**The board is held by its two long edges.** The XIAO has no mounting holes,
so seats on the side walls support the castellated edges from below, and two
pads on the cover press down on the same stretch from above. That stretch sits
over pins D4/D5 and D8/D9, which this project doesn't use. The corners are left
alone on purpose. As far as I know, BOOT and RESET sit beside the USB-C
receptacle and the U.FL antenna socket sits at the far end, and a pad pressing
with 0.15 mm of interference (`pinch`) would hold a button down or crush the
socket. Item 4 under [Before you print](#before-you-print) covers checking it.

The cover screws run beside the board into posts in the side walls. Between the
posts, a 1.5 mm gap runs along each long edge, so wires soldered to the
castellated pins can drop straight down to the IR parts in front of the board.

**The USB plug reaches into the wall.** The receptacle's mouth sits inside the
end wall's thickness, so the opening is sized for the cable's overmold (13.3 ×
7.8 mm), not just the connector, and the cover has a matching notch above it.

**The socket cap is captive on the post.** The cap's throat (13.5 mm) passes
the post and its foot (12 mm at the widest) but not the ball (15 mm). It has to
go on over the post's foot before the post is screwed to the plate. From then
on it can slide along the post, but it can't come off.

## Before you print

Several board dimensions are estimates; Seeed's drawings weren't reachable when
this was designed. A wrong number here means a reprint, so check each one with
calipers first. The parameters are all in `params.scad` and marked `VERIFY`.

1. **`stack_h`** (6.0 mm): from the expansion board's outer face to the main
   PCB's top face, not counting the USB receptacle. Too big and the pads miss
   the board; too small and the cover won't close.
2. **`cam_h`** (9.0 mm): from the expansion board's face to the tip of the lens.
   This sets the box depth. If I remember Seeed's listing right, the assembled
   Sense is 15 mm thick, but `stack_h + cam_h + usb_h` here comes to 18.2 mm,
   so I suspect at least one of the two is high. Measure both.
3. **`cam_hole_x`, `cam_hole_y`**: where the lens sits relative to the board's
   centre. The default assumes it's centred.
4. **The clamp stretch.** On both faces of the board, look at the outer 1 mm of
   each long edge between pins 5 and 6 (counting from the USB end). The seats
   and pads land there, so it needs to be bare PCB or castellations. Move
   `clamp_y0` / `clamp_y1` if something is in the way.
5. **`plug_w`, `plug_h`**: your USB-C cable's overmold. Most are about 12 × 6.5
   mm; chunky ones run 15 × 8.
6. **VS1838B**: `vs_w`, `vs_h`, `vs_d` and `vs_win_off` (how far the lens dome
   sits from the body's centre, away from the legs). These came from typical
   values, not the datasheet.

> [!NOTE]
> The XIAO ESP32S3 has no antenna on the board. It needs the U.FL antenna that
> ships with it, and the enclosure doesn't have a spot for it yet. Stuck to the
> inside of the cover or a side wall it'll work, but it sits a few millimetres
> from the board's ground plane, which costs range. If WiFi is marginal, run it
> out through a slot and stick it to the outside.

## Assembly order

1. Press an M3 nut into each of the two hex pockets on the cover's inner face.
   Run an M3 × 12 screw in from the outside to pull each nut to the far end of
   its pocket, then back the screw out.
2. Push the IR LED into its hole from **inside** the box, dome out, flange in
   the counterbore. Lay the VS1838B face down in its pocket, lens over the
   round window, legs pointing towards +X (`vs_leg_dir`). Glue both.
3. Solder short leads from the LED (through its resistor) to D3 / GPIO4, and
   from the receiver to D2 / GPIO3, 3V3 and GND. Run them up the side gaps.
4. Lower the board in, camera first, until its long edges sit on the seats.
   The lens ends up just behind the aperture, and the USB receptacle lines up
   with the opening in the end wall.
5. Put the cover on and run in four M3 × 16 screws.
6. Thread the socket cap onto the ball-post from the foot end, flared side
   facing the foot, and slide it up until the ball sits in its seat.
7. Drop the post's D-shaped foot into the recess in the plate's front face.
   From the back, run the M3 × 16 flat-head screw through the countersunk hole
   and into the post. The flat on the foot stops the post turning while you
   tighten it.
8. Screw the plate to the wall with two Spax #8 screws. Slide the cap up
   against the ball first if it's in the way of the screwdriver.
9. Hold the box against the ball, bring the cap up, and run the two M3 × 12
   screws through the cap into the nuts in the cover. Snug, not tight.
10. Aim at the display, then tighten the two clamp screws.

> [!WARNING]
> Use M3 × 12 for the clamp screws, not longer. A longer screw pokes out of the
> cover's inner face, right where the board's wires run.

To take the box down, undo the two clamp screws. The cap stays on the post.

## Print settings (PETG)

| Setting | Value |
|---|---|
| Material | PETG |
| Layer height | 0.2 mm |
| Infill | 30% gyroid; 100% for `ball_post` |
| Walls | 4 perimeters; 6 for `ball_post` |
| Top/bottom layers | 5 |
| Bed / nozzle | 70–80 °C / 230–240 °C |

| Part | Orientation | Supports |
|---|---|---|
| `base_plate` | back face down | no |
| `ball_post` | foot down, ball up, with a brim | **yes**, under the ball |
| `box` | aperture wall down | no |
| `cover` | outer (socket) face down | no |
| `socket_cap` | wide flared face down | no |

Only the ball needs support, and only where it overhangs the post. Those
supports touch the ball below the cap's throat, so the marks they leave never
reach the band the cap clamps on. Setting `ball_fillet = true` adds a 45°
fillet under the ball, which removes the supports and stiffens the neck, but
it hits the cap's throat sooner and trims the tilt range by about 6°.

The ball-post gets extra infill and walls because its neck takes all the
leverage from the box.

## Hardware BOM

| Qty | Item | Where |
|---|---|---|
| 2 | Spax #8 × 1.5″ wafer-head screws | plate → wall |
| 1 | M3 × 16 flat-head (countersunk) screw | plate → ball-post, from behind |
| 4 | M3 × 16 screws, socket or pan head | cover → posts (self-tapping into PETG) |
| 2 | M3 × 12 screws, socket head | socket cap → cover |
| 2 | M3 hex nuts | pressed into the cover's inner face |
| 1 | IR LED, T-5 (5 mm), 940 nm, plus series resistor | aperture wall |
| 1 | VS1838B IR receiver | aperture wall |
| — | ~60 mm hookup wire | all internal |

The cover screws and the post screw self-tap into 2.5 mm pilot holes. If a
post in the box strips, drill it out to 4.2 mm and glue in a nut.

## Coordinate system

For the box, cover and cap: `z = 0` is the inner face of the aperture wall,
`+z` runs into the box towards the cover and the ball, `+y` is the USB-C end,
and `x` runs across the board between the two rows of pins. The camera looks
along `−z`.

| Plane | z | What |
|---|---|---|
| `−wall` | −2.5 | outer face of the aperture wall |
| `0` | 0 | inner face; IR parts sit in pockets just below it |
| `seat_h` | 10.0 | board's camera-side face (`cam_h + cam_gap`) |
| `board_top` | 16.0 | board's wiring-side face |
| `stand_top` | 20.0 | box rim = cover's inner face |
| `ball_cz` | 30.0 | cover's outer face = ball centre |

The two base parts have their own frame: `z = 0` is the back of the plate and
`+z` points away from the wall. `assembly.scad` flips them onto the ball.

## Key dimensions

| Parameter | Default | Notes |
|---|---|---|
| `board_w` × `board_l` | 17.8 × 21.0 mm | across the pin rows × along the USB axis |
| `stack_h` | 6.0 mm | **verify** — expansion-board face → main-PCB top face |
| `cam_h` | 9.0 mm | **verify** — lens tip above the expansion board; sets the box depth |
| `clamp_y0` … `clamp_y1` | −6.8 … −2.6 mm | where the seats and pads grip the long edges |
| `side_gap` | 1.5 mm | wire passage along each long edge |
| `pinch` | 0.15 mm | cover-pad interference onto the board |
| `wire_gap` | 4.0 mm | room over the wiring side; must exceed `usb_h` |
| `plug_w` × `plug_h` | 12.5 × 7.0 mm | USB cable overmold; the opening adds `plug_cl` |
| `box_w` × `box_l` | 31.2 × 26.7 mm | outer footprint; 22.5 mm deep |
| `cam_hole_d` | 9.0 mm | aperture, flared outside by `cam_flare` |
| `ir_led_d` | 5.0 mm | **T-5. Set 3.0 (and `ir_led_flange` 3.8) for a T-1.** |
| `vs_w` × `vs_h` × `vs_d` | 5.8 × 7.4 × 3.0 mm | VS1838B body |
| `cover_t` | 10.0 mm | thick enough to hold the ball's upper hemisphere |
| `ball_d` | 15.0 mm | the post, socket and cap all follow it |
| `post_d_base` | 12.0 mm | widest part of the post; must stay under `sock_throat_d` |
| `sock_throat_d` | 13.5 mm | **bigger = more tilt, less grip; must stay under `ball_d`** |

The ball tilts at least 25° in any direction before the post meets the cap's
throat, plus free rotation about the post. `check.sh` reports the exact
figure.

## Modification guide

**Different camera height**: `cam_h` sets the gap between the aperture wall
and the board, and so the box depth. The lens can poke into the aperture, so a
lens that's a little longer than `cam_h` still fits; the camera module's body
is what must not reach the wall.

**Different board**: `board_w`, `board_l`, `stack_h`, then check the clamp
stretch against what's on the new board's edges.

**Board rattles, or the cover won't seat**: raise or lower `pinch`. If the
board rattles badly, `stack_h` is probably wrong.

**Different IR LED package**: `ir_led_d` and `ir_led_flange`.

**Move the IR parts**: `ir_led_x/y` and `vs_x/y`. Run `./check.sh` afterwards;
it tests both against the camera, the walls and the seats.

**More tilt**: raise `sock_throat_d` or lower `post_d_top`, then check the cap
still wraps enough of the ball to grip. Keep `post_d_base` under the throat or
the cap can't be fitted.

## Rendering and checking

```bash
cd enclosure/
./render.sh              # all parts → stl/
./render.sh cover        # one part
./render.sh previews     # refresh preview/*.png (uses xvfb-run if there's no display)
./check.sh               # shell counts, collisions, tilt range, cap captivity
```

`check.sh` takes several minutes. It should end with `All checks passed.`; any
line marked `← FAIL` names the parts that collide or the part with a loose
piece. "Touching" is expected where parts rest on each other — the cover on
the rim, the board on its seats.

Set `$fn = 128` before the final export. The cover and the socket cap are
modelled where they sit in the assembly, tens of millimetres along +Z; slicers
drop them onto the bed.
