// cover.scad — flat back plate carrying the ball socket
//
// Closes the open side of the box, bolts into the four posts, and presses
// the board's flat back down onto the seats with two pads at the USB end.
// A third, wider pad at the far end stands just clear of the board and
// stops that end lifting. The ball socket is a recess in the plate's
// thickness rather than a boss standing proud of it, which keeps the
// outer face flat.
//
// PRINT ORIENTATION: outer face (socket side) DOWN on the bed.
//   No supports. Everything on the inner face — pads, nut pockets — points
//   up. The socket cavity narrows as it rises, so it self-supports like a
//   dome; only its small apex and the screw counterbores bridge.
// MATERIAL: PETG

include <params.scad>

// How far the USB plug overmold (with clearance) stands above the box rim.
// Zero or less with the default plug: the cover just closes the opening.
usb_notch_h = usb_zc + usb_open_h/2 - cover_z0;

module cover() {
    difference() {
        union() {
            // ── Plate ─────────────────────────────────────────────
            // Same rounded outline as the box, so the seam is flush
            shell_outline(cover_z0, cover_t);

            // ── Clamp pads ────────────────────────────────────────
            // One per long edge, directly opposite the seats. Each
            // overlaps the board by pad_over and reaches pinch past its
            // back face, so bolting the cover down squeezes the edge onto
            // its seat.
            for (sx = [-1, 1])
                translate([sx > 0 ? board_w/2 - pad_over : -board_w/2 - 0.1,
                           clamp_y0,
                           board_back - pinch])
                    cube([pad_over + 0.1, clamp_y1 - clamp_y0,
                          cover_z0 - board_back + pinch + 0.01]);

            // ── Back-stop ─────────────────────────────────────────
            translate([-stop_w/2, stop_y0, board_back + stop_gap])
                cube([stop_w, stop_y1 - stop_y0,
                      cover_z0 - board_back - stop_gap + 0.01]);
        }

        // ── Ball socket ───────────────────────────────────────────
        // Centred on the outer face, so the plate holds exactly the
        // upper hemisphere and sock_roof of material above it.
        translate([0, 0, ball_cz])
            sphere(r = ball_r + ball_cl);

        // ── Cover screws ──────────────────────────────────────────
        for (sx = [-1, 1])
            for (sy = [-1, 1])
                translate([sx * stand_x, sy * stand_y, cover_z0 - 1]) {
                    cylinder(h = cover_t + 2, d = cover_screw_d);
                    translate([0, 0, cover_t + 1 - cover_cb_h])
                        cylinder(h = cover_cb_h + 1, d = cover_cb_d);
                }

        // ── Clamp screws + captive nuts ───────────────────────────
        // The nut presses into a pocket on the inner face; running the
        // screw in from the cap pulls it to the far end of the pocket,
        // where it is fully engaged. The box rim closes most of the
        // pocket's mouth once the cover is on, so the nut can't drop out.
        for (sx = [-1, 1])
            translate([sx * sock_screw_dx, 0, cover_z0 - 0.1]) {
                cylinder(h = cover_t + 0.2, d = sock_screw_d);
                cylinder(h = sock_nut_depth + 0.1,
                         d = sock_nut_af / cos(30), $fn = 6);
            }

        // ── USB notch ─────────────────────────────────────────────
        // Only if a tall plug overmold stands above the box rim
        if (usb_notch_h > 0)
            translate([-usb_open_w/2, ci_y1 - 0.5, cover_z0 - 0.1])
                cube([usb_open_w, cover_l, usb_notch_h + 0.1]);
    }
}

cover();
