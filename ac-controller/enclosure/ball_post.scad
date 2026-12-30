// ball_post.scad — ball on a tapered post, screwed to the wall plate
//
// Separate from the plate so the socket cap can be threaded onto it: the
// cap's throat (sock_throat_d) passes the post and its foot but not the
// ball, so once the post is screwed down the cap is captive between the
// ball and the plate.
//
//        ●        ← ball (ball_d)
//        |        ← tapered post (post_clear exposed)
//       ▐█▌       ← D-shaped foot (spigot) — drops into the plate
//
// An M3 flat-head screw comes through the plate from the back and
// self-taps into the pilot hole up the post's axis. The flat on the foot
// stops the post turning while it is tightened.
//
// PRINT ORIENTATION: foot DOWN on the bed, ball up, with supports from the
//   build plate under the ball. They only touch the ball below the cap's
//   throat, so their marks never reach the clamping band. A brim helps —
//   the footprint is small. Set ball_fillet = true in params.scad to print
//   it with no supports at all, at the cost of some tilt.
//   Print it with 100% infill, or 6+ perimeters: the neck under the ball
//   carries the whole box's leverage.
// MATERIAL: PETG
//
// FRAME: same as base_plate — z = 0 is the back of the plate, +z points
//   away from the wall. The foot sits from plate_t − spigot_h to plate_t.

include <params.scad>

module ball_post() {
    // The post reaches up to where the sphere has narrowed to post_d_top,
    // so the two surfaces meet without a step or an undercut.
    post_top_z = ball_z_base - sqrt(pow(ball_r, 2) - pow(post_d_top/2, 2));
    // Point on the ball where its surface is at 45°; the fillet ends there
    r45  = ball_r * cos(45);
    z45  = ball_z_base - ball_r * sin(45);
    foot_z0 = plate_t - spigot_h;

    difference() {
        union() {
            // ── Foot: D-shaped spigot ─────────────────────────────
            // spigot_gap longer than the recess is deep, so its end face
            // bears on the recess floor and the shoulder clears the plate
            translate([0, 0, foot_z0])
                intersection() {
                    cylinder(h = spigot_h + spigot_gap + 0.01, d = post_d_base);
                    translate([-post_d_base, -post_d_base, -1])
                        cube([post_d_base + spigot_flat, 2*post_d_base,
                              spigot_h + 3]);
                }

            // ── Tapered post ──────────────────────────────────────
            translate([0, 0, plate_t + spigot_gap])
                cylinder(h = post_top_z - plate_t - spigot_gap + 0.01,
                         d1 = post_d_base, d2 = post_d_top);

            // ── Optional 45° fillet into the ball ─────────────────
            if (ball_fillet)
                translate([0, 0, z45 - (r45 - post_d_top/2)])
                    cylinder(h = r45 - post_d_top/2 + 0.01,
                             r1 = post_d_top/2, r2 = r45);

            // ── Ball ──────────────────────────────────────────────
            translate([0, 0, ball_z_base])
                sphere(r = ball_r);
        }

        // ── Pilot for the M3 screw, up the axis from the foot ─────
        translate([0, 0, foot_z0 - 0.1])
            cylinder(h = post_pilot_h + 0.1, d = post_pilot);
    }
}

ball_post();
