// params.scad — shared parameters for the XIAO ESP32S3 Sense camera mount
// All dimensions in millimetres. Include this file in every part.
// See specs.md for rationale, print settings and modification guidance.
//
// ── ARRANGEMENT ─────────────────────────────────────────────────
//   The box is an open-backed shell. Its closed face ("aperture wall")
//   points at the AC unit and carries the camera, IR emitter and IR
//   receiver holes. The board goes in camera-first, so the lens and the IR
//   parts all look out of the same face and every solder joint stays
//   inside. The cover is a flat plate that closes the open side, carries
//   the ball socket, and pinches the board's flat back against seats on
//   the side walls.
//
//   The only cable leaving the box is USB-C (plus the antenna lead, if
//   you run the antenna outside).
//
// ── COORDINATE SYSTEM (box, cover, socket_cap) ──────────────────
//   z = 0   inner face of the aperture wall
//   +z      into the box, towards the cover and the ball
//   +y      USB-C end
//   x       across the board, between the two rows of castellated pins
//   x = y = 0 is the centre of the main PCB. The camera looks along −z.
//
//        −z  ← camera / IR emitter / IR receiver look this way
//   ┌──────────────────┐  z = −wall       aperture wall (outer face)
//   │ ▓LED ▓rx  ▓camera│  z = 0           aperture wall (inner face)
//   │           ▓▓▓▓▓▓ │                  camera sits over the USB end
//   │ ═══expansion═══  │                  Sense expansion board
//   │ ┌──────────────┐ │  z = seat_h      main PCB, component face
//   │ └──────────────┘ │  z = board_back  main PCB, flat back
//   │   wiring space   │
//   ├──────────────────┤  z = stand_top   cover plate, inner face
//   │      cover       │
//   └────────┬─────────┘  z = ball_cz     cover plate, outer face
//         ( ball )                        socket cavity is inside the plate
//        socket_cap
//
// The two base parts (ball_post, base_plate) use their own frame: z = 0 is
// the back of the wall plate, +z points away from the wall.

// ── BOARD: Seeed Studio XIAO ESP32S3 Sense ─────────────────────
// Measured from Seeed's STEP model (XIAO ESP32S3 Sense v24). Everything
// sits on one face of the main PCB: the USB-C receptacle, the BOOT/RESET
// buttons, the RF shield and the U.FL socket, with the Sense expansion
// board plugged on top and the camera folded over onto that, above the
// USB end. The other face (the "back") is flat apart from pads.
// mocks.scad carries the full component list in the model's own frame.
//
// Positions are from the centre of the main PCB, in box axes. Heights are
// measured from the PCB's back face towards the camera.
board_w  = 17.78;  // X: across the pin rows
board_l  = 20.95;  // Y: along the USB axis
pcb_t    =  1.25;  // main PCB thickness
stack_y0 = -10.78; // far end of the stack (the expansion board overhangs)
stack_y1 =  10.95; // USB end of the stack, not counting the receptacle
                   // (the camera body overhangs)
lens_h   = 13.96;  // lens tip above the back face
cam_x    =  0.64;  // lens axis
cam_y    =  6.95;
cam_body =  8.0;   // camera module body, square
cam_gap  =  1.0;   // lens tip → inner face of the aperture wall
cl       =  0.35;  // board clearance at the ends and against the posts
btn_in   =  2.16;  // BOOT/RESET buttons: inset from the long edges, USB end

// Castellated pins: 7 per long edge, pin 1 at the USB end. Pin 1 is D0 on
// one edge and 5V on the other; this project wires neither, so that's
// where the board gets clamped. Pins 2–4 (GND, 3V3, D2, D3) are wired.
pin_pitch = 2.54;
pin1_y    = 7.56;  // pin 1 centre; pin n is at pin1_y − (n−1)·pin_pitch
pin_pad_l = 1.53;  // pad length along the edge

// USB-C receptacle: mid-mount, so it's sunk into a slot in the PCB and its
// axis sits only just above the component face.
usb_w     =  8.94;
usb_h0    =  0.26;  // receptacle spans these heights above the back face
usb_h1    =  4.46;
usb_axis  =  2.36;
usb_mouth = 12.01;  // mouth, from the board centre (1.53 past the PCB end)
// The cable's plug overmold has to reach that mouth, so it passes into
// the wall. Measure your cable: most are 12 × 6.5, chunky ones 15 × 8.
plug_w   = 12.5;
plug_h   =  7.0;
plug_cl  =  0.4;
usb_open_w = plug_w + 2*plug_cl;   // 13.3
usb_open_h = plug_h + 2*plug_cl;   //  7.8
usb_cut_ch = 1.5;                  // chamfer on the outside of the opening

// U.FL antenna socket, on the component face near the far end, under the
// expansion board
ufl_x =  4.73;
ufl_y = -8.76;

// ── Z LAYOUT ───────────────────────────────────────────────────
wall       = 2.5;
board_back = cam_gap + lens_h;       // 14.96  main PCB back face
seat_h     = board_back - pcb_t;     // 13.71  its component face
wire_gap   = 2.0;                    // room behind the board for solder
                                     // joints on the castellations
stand_top  = board_back + wire_gap;  // 16.96  box rim = cover's inner face
pinch      = 0.15;                   // cover pad interference onto the board
usb_zc     = board_back - usb_axis;  // 12.60  USB axis

// ── CLAMP ZONE ─────────────────────────────────────────────────
// The expansion board covers the component face to within 0.5 mm of both
// long edges, except at the USB end. So the seats reach up there, either
// side of the buttons, and grip the edge over pin 1. The cover pads press
// the flat back directly opposite. Pin 2 (GND on one edge) ends at
// y = 5.78, so the zone starts clear of its solder joint.
clamp_y0  = 6.5;
clamp_y1  = 10.3;
seat_over = 1.4;    // how far the seats reach in from the edge; must stay
                    // under btn_in with room to spare
pad_over  = 1.4;    // how far the cover pads reach in, opposite the seats

// A back-stop on the cover at the far end stops the free end of the board
// lifting towards the cover. It stands off the back by stop_gap so it
// never fights the clamp.
stop_w   = 8.0;
stop_y0  = -10.0;
stop_y1  = -6.0;
stop_gap = 0.05;

// Gap between each long edge and the side wall. Wires soldered to the
// castellated pins run down through it to the IR parts in front of the board.
side_gap  = 1.5;

// ── COVER SCREW POSTS ──────────────────────────────────────────
// The XIAO has no mounting holes, so the screws pass beside the board, not
// through it: four posts sit in the side walls, bulging into the side gap
// just far enough to locate the board sideways.
stand_d     = 5.5;    // post diameter
stand_pilot = 2.5;    // pilot hole — M3 self-taps into PETG
stand_x     = board_w/2 + cl + stand_d/2;   // 11.99
stand_y     = 8.3;    // ± from centre; clear of the clamp-screw nuts

// ── CAVITY AND SHELL ───────────────────────────────────────────
ci_w  = board_w + 2*side_gap;            // 20.78
ci_y0 = stack_y0 - cl;                   // −11.13 far end wall
ci_y1 = stack_y1 + cl;                   //  11.30 USB end wall
cover_screw_d  = 3.3;   // M3 clearance
cover_cb_d     = 6.0;   // counterbore for the head, on the cover's outer face
cover_cb_h     = 3.0;
box_w = 2 * (stand_x + cover_cb_d/2 + 0.6);    // 31.18 — counterbores fit
box_l = 2 * (max(-ci_y0, ci_y1) + wall);       // 27.59 — symmetric about
                                               // the ball, so the far wall
                                               // is a touch thicker
// The four vertical corners of the box and cover, rounded to the same
// radius so the seam between them stays flush. The cover's screw
// counterbores sit close to those corners: past about 6 mm the wall
// between them drops under 0.5 mm, and check.sh's screw_edge test fails.
corner_r = 4.0;

// ── APERTURE WALL FEATURES ─────────────────────────────────────
// All three optical parts look out of this one face. The camera is over
// the USB end, so the IR parts share the far half, side by side, in the
// gap between the wall and the expansion board. Each sits in a shallow
// pocket so nothing stands proud of the floor.
cam_hole_d   =  9.0;   // aperture; the 6 mm lens barrel stops short of it
cam_flare    =  1.0;   // outer chamfer per side, widens the view cone

// IR emitter: through-hole LED pushed in from inside, dome out, flange in a
// shallow counterbore. 5.0 = T-5, 3.0 = T-1.
ir_led_d       = 5.0;
ir_led_cl      = 0.2;
ir_led_flange  = 5.8;  // T-5 flange; T-1 is 3.8
ir_led_cb_h    = 0.6;  // counterbore depth for the flange
ir_led_x       = -4.8;
ir_led_y       = -4.0;

// IR receiver: VS1838B, face down in a pocket in the floor, lens over a
// round window. Its legs leave the bottom edge of the face, parallel to
// it, so they run along the floor towards ±X and then bend up.
vs_w   = 5.8;    // face width  (across the legs)        → lies along Y
vs_h   = 7.4;    // face height (along the legs)         → lies along X
vs_d   = 3.0;    // body depth behind the face
vs_cl  = 0.2;
vs_pocket   = 0.8;   // pocket depth into the floor
vs_win_d    = 5.2;   // window for the lens dome
vs_win_off  = 0.6;   // lens offset from body centre, away from the legs
vs_leg_dir  = 1;     // legs point towards +X (1) or −X (−1)
vs_x   =  4.6;
vs_y   = -4.0;

// ── ANTENNA LEAD ───────────────────────────────────────────────
// The XIAO ESP32S3 has no antenna on the board. Turn the U.FL plug so its
// lead points at the far end wall and it runs straight out through this
// slot, which is open to the rim so the lead drops in with the board.
ant_slot_w  = 2.0;                   // takes the 1.13 mm lead and its crimp
ant_slot_z0 = seat_h - 2.5;          // 11.21: U.FL plugs stand ≤ 2.5 tall

// ── COVER PLATE ────────────────────────────────────────────────
// Thick enough to hold the ball's upper hemisphere as a recess, which
// keeps its outer face flat — that face goes on the bed, so every
// feature on the inner face prints upwards without support.
cover_w = box_w;
cover_l = box_l;
cover_t = 10.0;
cover_z0 = stand_top;             // 16.96 inner face
cover_z1 = cover_z0 + cover_t;    // 26.96 outer face

// ── BALL AND SOCKET ────────────────────────────────────────────
// Two-piece clamp: the cover holds the upper hemisphere, socket_cap
// takes a band below the equator, two M3 screws pull them together.
// The cap is captive on the ball-post: it goes on over the post's foot
// before the post is screwed to the wall plate.
ball_d  = 15.0;
ball_r  = ball_d/2;
ball_cl = 0.15;
ball_cz = cover_z1;                     // ball centre = cover's outer face
sock_roof = cover_t - (ball_r + ball_cl);  // 2.35 material over the ball
sock_gap  = 1.6;    // parting gap; the screws preload against the ball
sock_od   = 21.0;   // socket cap body diameter
// Cap seat: the throat sets the tilt range. Bigger = more tilt, less grip.
// It must stay between the post's widest point and the ball.
sock_throat_d = 13.5;
sock_flare_d  = 20.0;
sock_flare_h  =  3.0;
// Clamp screws along ±X, over the side walls, clear of the USB opening
sock_screw_d  = 3.4;
sock_screw_dx = 11.0;
sock_lobe_d   = 8.6;   // cap lobe around each screw
sock_nut_af   = 5.6;   // press-fit pocket for an M3 nut (5.5 across flats)
sock_nut_depth = 4.6;  // pocket depth; the nut is pulled to the far end
sock_cb_d     = 6.4;   // counterbore for the screw head, in the cap
sock_cb_h     = 3.0;
// Where the cap ends up. Its seat runs from the face nearest the cover
// down to the throat, and the flare continues to the outer face.
sock_seat_h = sqrt(pow(ball_r + ball_cl, 2) - pow(sock_throat_d/2, 2))
              - sock_gap;
cap_h  = sock_seat_h + sock_flare_h;
cap_z0 = ball_cz + sock_gap;   // face nearest the cover
cap_z1 = cap_z0 + cap_h;       // outer (flared) face

// ── BASE: wall plate + separate ball-post ──────────────────────
// Plate and visible post geometry are unchanged from the one-piece base;
// the post now ends in a D-shaped spigot that drops into a matching recess
// in the plate, and an M3 flat-head screw from the back pulls it down.
plate_l  = 50.0;
plate_w  = 24.0;
plate_t  =  6.0;
mount_d     =  4.5;    // Spax #8 clearance
mount_cb_d  = 10.0;    // wafer-head recess on the front face
mount_cb_h  =  1.0;
mount_dx    = 17.0;
post_d_base = 12.0;    // post diameter at the plate — must pass the throat
post_d_top  =  7.0;    // post diameter where it meets the ball
post_clear  = 10.0;    // plate face → bottom of the ball
ball_z_base = plate_t + post_clear + ball_r;   // 23.5

// A 45° fillet where the post meets the ball lets ball_post print with no
// supports and stiffens the neck, but it stands outside the ball's radius
// and reaches the cap's throat sooner: about 28° of tilt instead of 34°.
ball_fillet = false;

spigot_h    = 2.0;     // depth the post's foot sinks into the plate
spigot_flat = 5.0;     // D-flat distance from the axis; stops it turning
spigot_cl   = 0.15;    // recess clearance per side
spigot_gap  = 0.1;     // post's shoulder stands this far off the plate, so
                       // the screw pulls the foot's whole end face down on
                       // the recess floor rather than the thin shoulder
post_pilot  = 2.5;     // M3 self-taps into the post
post_pilot_h = 13.0;   // pilot depth from the spigot's end face
csk_d       = 6.4;     // M3 flat-head countersink, back face of the plate
csk_hole_d  = 3.4;

// ── SHARED SHAPES ──────────────────────────────────────────────
// Outer outline of the box and cover: box_w × box_l with its vertical
// corners rounded by corner_r, extruded from z0 for h.
module shell_outline(z0, h, inset = 0) {
    translate([0, 0, z0])
        linear_extrude(h)
            offset(r = corner_r - inset) offset(delta = -corner_r)
                square([box_w, box_l], center = true);
}

// ── GLOBAL RENDER QUALITY ──────────────────────────────────────
$fn = 64;   // 32 for fast preview, 128 for final STL export
