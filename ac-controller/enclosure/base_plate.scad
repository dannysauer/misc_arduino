// base_plate.scad — wall plate for the ball-post
//
// Follows the RAM-mount pattern: a rectangular plate with rounded ends and
// a screw hole near each end. The ball-post is a separate part: its
// D-shaped foot drops into the recess in the middle of the front face,
// and an M3 flat-head screw through the centre hole, driven from the back,
// pulls it down. Fit the post (with the socket cap already on it) BEFORE
// screwing the plate to the wall — the centre screw goes in from behind.
//
//          ┌─D─┐            ← recess for the post's foot (front face)
//   ○──────┴─▽─┴──────○     ← plate; ▽ = countersunk M3 from the back
//
// PRINT ORIENTATION: back face DOWN on the bed. No supports: the recess
//   and the Spax counterbores open upwards, and the countersink narrows as
//   it rises.
// MATERIAL: PETG

include <params.scad>

module plate_outline() {
    hull()
        for (sx = [-1, 1])
            translate([sx * (plate_l/2 - plate_w/2), 0, 0])
                cylinder(h=plate_t, d=plate_w);
}

module base_plate() {
    rec_d = post_d_base + 2*spigot_cl;
    rec_h = spigot_h;   // the foot is spigot_gap longer than this
    csk_h = (csk_d - csk_hole_d) / 2;  // 90° countersink

    difference() {
        plate_outline();

        // ── Mounting holes (Spax #8 wafer head) ───────────────────
        // Counterbore recesses the head so it cannot foul the socket
        // when the mount is tilted hard over.
        for (sx = [-1, 1])
            translate([sx * mount_dx, 0, 0]) {
                translate([0, 0, -1])
                    cylinder(h=plate_t + 2, d=mount_d);
                translate([0, 0, plate_t - mount_cb_h])
                    cylinder(h=mount_cb_h + 1, d=mount_cb_d);
            }

        // ── Recess for the post's D-shaped foot ───────────────────
        translate([0, 0, plate_t - rec_h])
            intersection() {
                cylinder(h = rec_h + 1, d = rec_d);
                translate([-rec_d, -rec_d, -1])
                    cube([rec_d + spigot_flat + spigot_cl, 2*rec_d, rec_h + 3]);
            }

        // ── Centre screw: clearance hole + countersink at the back ─
        translate([0, 0, -1])
            cylinder(h = plate_t + 2, d = csk_hole_d);
        translate([0, 0, -0.01])
            cylinder(h = csk_h + 0.01, d1 = csk_d, d2 = csk_hole_d);
    }
}

base_plate();
