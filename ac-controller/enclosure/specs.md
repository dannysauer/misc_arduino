# Enclosure specifications

An adjustable camera mount for the **Seeed Studio XIAO ESP32S3 Sense**, aimed at
an AC unit's display panel. The camera, IR emitter and IR receiver all look out
of one face. USB-C is the only cable leaving the box, plus the antenna lead if
you run the antenna outside.

## Parts

| File | Part | Rough print time |
|---|---|---|
| `base_plate.scad` | Wall plate, screws to the wall | ~45 min |
| `ball_post.scad` | Ball on a tapered post, screws to the plate | ~30 min |
| `box.scad` | Open-backed shell, optics in the front face | ~1.5 h |
| `cover.scad` | Flat back plate carrying the ball socket | ~1 h |
| `socket_cap.scad` | Ball clamp, bolts to the cover | ~15 min |

Ready-to-print STLs of all five are in `stl/`. Each one already sits on the
bed in its print orientation, so it goes into a slicer as-is. They're
generated from the defaults in `params.scad`, so check
[Before you print](#before-you-print) first. If one of those measurements is
different on your hardware, change it and run `./render.sh` to regenerate them.

The rest of the directory supports those five:

| File | Purpose |
|---|---|
| `params.scad` | Every dimension. Change numbers here, never in the part files. |
| `assembly.scad` | Preview only, never export it. Set `tilt`, `explode` or `section = true` to look around. |
| `mocks.scad` | Stand-ins for the board, camera, USB plug, antenna lead and IR parts |
| `checks.scad`, `check.sh` | Collision tests and shell counts — run `./check.sh` after any change |
| `print.scad` | Lays one part on the bed in its print orientation; `render.sh` exports the STLs from it |
| `render.sh` | Exports `stl/*.stl`, or refreshes `preview/*.png` |

## How it works

The box is a shell that's open at the back. Its closed face points at the AC
unit and carries all three optical holes. The board goes in **camera first**,
so the lens and the IR parts look out through that face and every solder joint
stays inside. The cover closes the back, carries the ball socket, and clamps
the board.

```text
     −Z  ← camera, IR emitter and IR receiver all look this way
   ┌──────────────────────┐   aperture wall: 3 holes, nothing else
   │ ▓LED ▓rx     ▓camera │   IR parts in pockets, camera over the USB end
   │ ═══expansion═══      │
   │ ┌────────────────┐   │   main PCB, resting on two seats at the USB end;
   │ └────────────────┘ ══╪══ USB plug passes into the wall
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

The board dimensions come from Seeed's STEP model of the XIAO ESP32S3 Sense.
That model settled something the earlier guesses got wrong: everything sits
on one face of the main PCB. The USB-C receptacle, the buttons and the U.FL
socket share that face with the expansion board, and the camera folds over on
top of it, above the USB end. The other face, the back, is flat apart from
pads. So the cover presses on the back directly, and the lens sits 7 mm off
centre towards the USB end.

**The board is clamped at its USB end.** The XIAO has no mounting holes, and
the expansion board covers the component face to within half a millimetre of
both long edges. The only bare strips are at the USB end, outboard of the BOOT
and RESET buttons. Two seats rise from the floor to meet those strips, and two
pads on the cover press the back directly opposite with 0.15 mm of
interference (`pinch`). The clamp lands on pin 1 of each edge, D0 and 5V,
neither of which this project wires. A wider pad at the far end stands 0.05 mm
off the back and stops that end lifting towards the cover.

The cover screws run beside the board into posts in the side walls. Between the
posts, a 1.5 mm gap runs along each long edge, so wires soldered to the
castellated pins can drop straight down to the IR parts in front of the board.
The IR parts share the far half of the front face, because the camera has the
USB half to itself.

**The USB plug reaches into the wall.** The receptacle's mouth sits inside the
end wall's thickness, so the opening is sized for the cable's overmold (13.3 ×
7.8 mm), not just the connector. It's open to the rim and the cover closes it.
If your plug stands taller than the rim, the cover grows a matching notch on
its own.

**The antenna lead leaves through the far wall.** The XIAO ESP32S3 has no
antenna on the board, and its U.FL socket sits near the far end, tucked under
the expansion board. A 2 mm slot in the far end wall lines up with it. Turn the
U.FL plug so the lead points at that wall, and it runs straight out. The slot
is open to the rim, so the lead drops into it as the board goes in. Stick the
antenna to the outside of the box: inside, it would sit a few millimetres from
the board's ground plane, which costs range.

**The socket cap is captive on the post.** The cap's throat (13.5 mm) passes
the post and its foot (12 mm at the widest) but not the ball (15 mm). It has to
go on over the post's foot before the post is screwed to the plate. From then
on it can slide along the post, but it can't come off.

## Before you print

The board numbers come from Seeed's model rather than a real board, so a few
things are still worth a minute with calipers.

1. **Where the camera actually sits.** In the model the lens tip is 13.96 mm
   above the main PCB's back face (`lens_h`), and the lens axis is 6.95 mm from
   the board's centre towards the USB end (`cam_y`) and 0.64 mm to one side
   (`cam_x`). The camera hangs on a folded flex cable, so a real one can sit a
   little differently. The 9 mm aperture leaves about 1.3 mm of slack around
   the 6.4 mm lens barrel. If the lens tip sits higher than the model says,
   raise `cam_gap` by the difference so the camera doesn't press on the wall.
2. **Leave the microSD slot empty.** In the model, an inserted card sticks out
   3.1 mm past the USB end, under the camera, and it would hit the end wall.
   This firmware doesn't use the card.
3. **`plug_w`, `plug_h`**: your USB-C cable's overmold. Most are about 12 × 6.5
   mm; chunky ones run 15 × 8.
4. **VS1838B**: `vs_w`, `vs_h`, `vs_d` and `vs_win_off` (how far the lens dome
   sits from the body's centre, away from the legs). These came from typical
   values, not the datasheet.

## Assembly order

1. Press an M3 nut into each of the two hex pockets on the cover's inner face.
   Run an M3 × 12 screw in from the outside to pull each nut to the far end of
   its pocket, then back the screw out.
2. Push the IR LED into its hole from **inside** the box, dome out, flange in
   the counterbore. Lay the VS1838B face down in its pocket, lens over the
   round window, legs pointing towards the nearer side wall (`vs_leg_dir`).
   Glue both.
3. Solder short leads from the LED (through its resistor) to D3 / GPIO4, and
   from the receiver to D2 / GPIO3, 3V3 and GND. Leave them long enough to
   reach the pins along the side gaps.
4. Plug the antenna into the U.FL socket and turn the plug so its lead points
   away from the USB end.
5. Solder the IR leads to the castellated pins, then lower the board in,
   camera first, with the antenna lead dropping into the slot in the far wall.
   The USB end comes to rest on the two seats, the lens ends up just behind
   the aperture, and the USB receptacle lines up with the opening in the end
   wall.
6. Put the cover on and run in four M3 × 16 screws.
7. Thread the socket cap onto the ball-post from the foot end, flared side
   facing the foot, and slide it up until the ball sits in its seat.
8. Drop the post's D-shaped foot into the recess in the plate's front face.
   From the back, run the M3 × 16 flat-head screw through the countersunk hole
   and into the post. The flat on the foot stops the post turning while you
   tighten it.
9. Screw the plate to the wall with two Spax #8 screws. Slide the cap up
   against the ball first if it's in the way of the screwdriver.
10. Hold the box against the ball, bring the cap up, and run the two M3 × 12
    screws through the cap into the nuts in the cover. Snug, not tight.
11. Aim at the display, then tighten the two clamp screws. Stick the antenna
    to the outside of the box.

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
| 1 | U.FL antenna (ships with the XIAO) | outside the box |
| — | ~60 mm hookup wire | all internal |

The cover screws and the post screw self-tap into 2.5 mm pilot holes. If a
post in the box strips, drill it out to 4.2 mm and glue in a nut.

## Coordinate system

For the box, cover and cap: `z = 0` is the inner face of the aperture wall,
`+z` runs into the box towards the cover and the ball, `+y` is the USB-C end,
and `x` runs across the board between the two rows of pins. `x = y = 0` is the
centre of the main PCB. The camera looks along `−z`.

| Plane | z | What |
|---|---|---|
| `−wall` | −2.5 | outer face of the aperture wall |
| `0` | 0 | inner face; IR parts sit in pockets just below it |
| — | 1.0 | lens tip (`cam_gap`) |
| `seat_h` | 13.71 | main PCB's component face, where the seats touch |
| `board_back` | 14.96 | main PCB's back face (`cam_gap + lens_h`) |
| `stand_top` | 16.96 | box rim = cover's inner face |
| `ball_cz` | 26.96 | cover's outer face = ball centre |

The two base parts have their own frame: `z = 0` is the back of the plate and
`+z` points away from the wall. `assembly.scad` flips them onto the ball.

`mocks.scad` keeps the board's parts in the STEP model's own coordinates, so
they can be compared with it line by line, and `from_step()` moves them into
the box frame.

## Key dimensions

| Parameter | Default | Notes |
|---|---|---|
| `board_w` × `board_l` | 17.78 × 20.95 mm | across the pin rows × along the USB axis |
| `pcb_t` | 1.25 mm | main PCB |
| `lens_h` | 13.96 mm | lens tip above the main PCB's back face; sets the box depth |
| `cam_x`, `cam_y` | 0.64, 6.95 mm | lens axis from the board's centre |
| `clamp_y0` … `clamp_y1` | 6.5 … 10.3 mm | where the seats and pads grip the long edges |
| `seat_over`, `pad_over` | 1.4 mm | how far they reach in; the buttons are 2.16 mm in |
| `side_gap` | 1.5 mm | wire passage along each long edge |
| `pinch` | 0.15 mm | cover-pad interference onto the board |
| `wire_gap` | 2.0 mm | room behind the board for solder joints |
| `plug_w` × `plug_h` | 12.5 × 7.0 mm | USB cable overmold; the opening adds `plug_cl` |
| `box_w` × `box_l` | 31.2 × 27.6 mm | outer footprint; 19.5 mm deep |
| `corner_r` | 4.0 mm | vertical corners of the box and cover, rounded together so the seam is flush |
| `cam_hole_d` | 9.0 mm | aperture, flared outside by `cam_flare` |
| `ir_led_d` | 5.0 mm | **T-5. Set 3.0 (and `ir_led_flange` 3.8) for a T-1.** |
| `vs_w` × `vs_h` × `vs_d` | 5.8 × 7.4 × 3.0 mm | VS1838B body |
| `ant_slot_w` | 2.0 mm | antenna lead slot in the far wall |
| `cover_t` | 10.0 mm | thick enough to hold the ball's upper hemisphere |
| `ball_d` | 15.0 mm | the post, socket and cap all follow it |
| `post_d_base` | 12.0 mm | widest part of the post; must stay under `sock_throat_d` |
| `sock_throat_d` | 13.5 mm | **bigger = more tilt, less grip; must stay under `ball_d`** |

The ball tilts 34° in any direction before the post meets the cap's throat
(`check.sh` measures it), plus free rotation about the post.

## Modification guide

**Camera sits higher or lower than the model**: change `lens_h` (or `cam_gap`
for more air in front of the lens). Everything behind the lens moves with it,
including the seats, the cover and the box depth.

**Different board**: replace the board section of `params.scad` and the blocks
in `mocks.scad`, then look for a new clamp stretch. The seats need bare PCB on
the component face, which on most stacked boards means the edges beyond the
add-on board.

**Board rattles, or the cover won't seat**: raise or lower `pinch`.

**Different IR LED package**: `ir_led_d` and `ir_led_flange`.

**Move the IR parts**: `ir_led_x/y` and `vs_x/y`. They have to stay in the
far half, below `y` ≈ 2.4. Past that, the camera comes to within a millimetre
of the floor and its flex cable to within 4 mm. Run `./check.sh` afterwards;
it tests both against the board, the camera, the walls and the seats.

**Rounder corners**: raise `corner_r`. Past about 6 mm, the wall between the
cover's screw counterbores and the corners drops under 0.5 mm, and `check.sh`'s
`screw_edge` test fails. Only the vertical corners are rounded: the counterbores
sit 0.6 mm from the side faces, so rounding the edges of the front face or the
cover's outer face would need a wider box.

**More tilt**: raise `sock_throat_d` or lower `post_d_top`, then check the cap
still wraps enough of the ball to grip. Keep `post_d_base` under the throat or
the cap can't be fitted.

## Rendering and checking

```bash
cd enclosure/
./render.sh              # all parts → stl/, laid out for printing
./render.sh cover        # one part
FN=64 ./render.sh        # quicker, coarser export (the default is $fn = 128)
./render.sh previews     # refresh preview/*.png (uses xvfb-run if there's no display)
./check.sh               # shell counts, bed contact, collisions, tilt range, cap captivity
```

The STLs in `stl/` are committed and marked as generated in the repo's
`.gitattributes`, so GitHub collapses them in diffs. With the repo's
pre-commit hooks installed (`pip install pre-commit`, then `pre-commit
install`), a commit that touches a `.scad` file re-runs `./render.sh`. If an
STL comes out different, the commit stops so you can stage it. pre-commit.ci
can't install OpenSCAD, so CI skips this hook. Without the hooks, re-run
`./render.sh` yourself after any change to the geometry.

`render.sh` sorts each STL's triangles after export. OpenSCAD writes them in a
different order every run, so without the sort every STL would look changed.
A different OpenSCAD version can still produce slightly different triangles,
which shows up as changed STLs the first time you commit with it.

`check.sh` takes several minutes. It should end with `All checks passed.`; any
line marked `← FAIL` names the parts that collide or the part with a loose
piece. "Touching" is expected where parts rest on each other, such as the
cover on the rim. Two tests must show overlap: `pads_reach` (the cover pads
bite the board) and `seats_reach` (the seats meet it).

The part files model each part where it sits in the assembly, which leaves the
cover and the socket cap upside down for printing. `print.scad` flips those
two and drops every part onto `z = 0`. `check.sh` exports the parts through it
too, and fails a part whose lowest point isn't on the bed.
