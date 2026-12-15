// box.scad — open-backed shell that holds the board and the optics
//
// The closed face (the "aperture wall", at −Z) points at the AC unit and
// carries the camera, IR emitter and IR receiver holes. The board goes in
// camera-first and rests on two seats at its USB end, one per long edge;
// the cover plate bolts into four posts and presses the board's flat back
// down onto them.
//
// The XIAO has no mounting holes, so the screws run beside the board:
// the posts sit in the side walls and bulge into the cavity just far
// enough to locate the board sideways. Between them, a gap along each
// long edge lets wires from the castellated pins drop down to the IR
// parts in front of the board.
//
// PRINT ORIENTATION: aperture wall DOWN on the bed, cavity opening up.
//   No supports. The optical holes print against the bed, which gives the
//   cleanest edges on the face that matters.
// MATERIAL: PETG

include <params.scad>

// One cover-screw post, merged into the side wall. sx, sy ∈ {−1, +1}.
module post(sx, sy) {
    translate([sx * stand_x, sy * stand_y, 0])
        cylinder(h=stand_top, d=stand_d);
    // Fill the nook between the post and the end wall so no thin slot is
    // left in the corner
    x0 = board_w/2 + cl;
    y_end = sy > 0 ? ci_y1 : ci_y0;
    translate([sx > 0 ? x0 : -ci_w/2, min(sy * stand_y, y_end), 0])
        cube([ci_w/2 - x0, abs(y_end - sy * stand_y), stand_top]);
}

// Seat under one long edge of the board, at the USB end. sx ∈ {−1, +1}.
// A column from the floor up to the PCB's component face, either side of
// the camera and outboard of the buttons.
module seat(sx) {
    x0 = board_w/2 - seat_over;
    translate([sx > 0 ? x0 : -ci_w/2, clamp_y0, 0])
        cube([ci_w/2 - x0, clamp_y1 - clamp_y0, seat_h]);
}

module box() {
    difference() {
        union() {
            difference() {
                // ── Shell ─────────────────────────────────────────
                translate([-box_w/2, -box_l/2, -wall])
                    cube([box_w, box_l, wall + stand_top]);
                // ── Cavity ────────────────────────────────────────
                translate([-ci_w/2, ci_y0, 0])
                    cube([ci_w, ci_y1 - ci_y0, stand_top + 1]);
            }
            for (sx = [-1, 1]) {
                seat(sx);
                for (sy = [-1, 1]) post(sx, sy);
            }
        }

        // ── Cover-screw pilot holes ───────────────────────────────
        for (sx = [-1, 1]) for (sy = [-1, 1])
            translate([sx * stand_x, sy * stand_y, -0.1])
                cylinder(h = stand_top + 0.2, d = stand_pilot);

        // ── Camera aperture ───────────────────────────────────────
        // Straight bore with a flared mouth, so the view cone clears the
        // wall even if the camera doesn't sit quite where the model says.
        translate([cam_x, cam_y, -wall - 0.1])
            cylinder(h = wall + 0.2, d = cam_hole_d);
        translate([cam_x, cam_y, -wall - 0.01])
            cylinder(h = cam_flare + 0.01,
                     d1 = cam_hole_d + 2*cam_flare, d2 = cam_hole_d);

        // ── IR emitter ────────────────────────────────────────────
        // Pushed in from inside, dome out; the flange sits in a shallow
        // counterbore so it can't wander while the glue sets.
        translate([ir_led_x, ir_led_y, -wall - 0.1])
            cylinder(h = wall + 0.2, d = ir_led_d + 2*ir_led_cl);
        translate([ir_led_x, ir_led_y, -ir_led_cb_h])
            cylinder(h = ir_led_cb_h + 0.1, d = ir_led_flange + 2*ir_led_cl);

        // ── IR receiver ───────────────────────────────────────────
        // Pocket for the body, face down, legs pointing along ±X ...
        translate([vs_x - (vs_h + 2*vs_cl)/2,
                   vs_y - (vs_w + 2*vs_cl)/2,
                   -vs_pocket])
            cube([vs_h + 2*vs_cl, vs_w + 2*vs_cl, vs_pocket + 0.1]);
        // ... and a round window for its lens, chamfered outside
        translate([vs_x - vs_leg_dir * vs_win_off, vs_y, -wall - 0.1]) {
            cylinder(h = wall + 0.2, d = vs_win_d);
            cylinder(h = 0.6, d1 = vs_win_d + 1.2, d2 = vs_win_d);
        }

        // ── USB-C opening (+Y wall) ───────────────────────────────
        // Sized for the cable's plug overmold, which has to pass into the
        // wall to reach the receptacle. Open to the rim, so the cover
        // closes it (cover.scad notches itself if the plug stands taller
        // than the rim).
        usb_z0 = usb_zc - usb_open_h/2;
        translate([-usb_open_w/2, ci_y1 - 0.1, usb_z0])
            cube([usb_open_w, box_l/2 - ci_y1 + 0.2, stand_top]);
        // Chamfered mouth, so the plug finds the opening by feel
        hull() {
            translate([-usb_open_w/2 - usb_cut_ch, box_l/2, usb_z0 - usb_cut_ch])
                cube([usb_open_w + 2*usb_cut_ch, 0.01, stand_top]);
            translate([-usb_open_w/2, box_l/2 - usb_cut_ch, usb_z0])
                cube([usb_open_w, 0.01, stand_top]);
        }

        // ── Antenna slot (−Y wall) ────────────────────────────────
        // In line with the U.FL socket, open to the rim
        translate([ufl_x - ant_slot_w/2, -box_l/2 - 0.1, ant_slot_z0])
            cube([ant_slot_w, box_l/2 + ci_y0 + 0.2, stand_top]);
    }
}

box();
