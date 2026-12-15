// assembly.scad — full assembly preview
//
// Visual check only; do not export this as an STL.
// show_mocks drops stand-ins for the board, camera, USB plug and IR parts
// into place; tilt swings the box on the ball; section cuts away the +X
// half; explode slides the base and cap away from the box.
// checks.scad / check.sh test the same things numerically.
//
// Run:  openscad assembly.scad

include <params.scad>
use <ball_post.scad>
use <base_plate.scad>
use <box.scad>
use <cover.scad>
use <socket_cap.scad>
use <mocks.scad>

show_mocks = true;
tilt    = 0;       // degrees of tilt on the ball, about X
explode = 0;       // mm; pulls the base and cap away from the box
section = false;   // cut away x > 0 to see inside
only    = "";      // draw just one item by name (render.sh uses this)

// Places a base-frame part so its ball centre sits in the socket
module on_ball(t = tilt) {
    translate([0, 0, ball_cz + explode])
        rotate([t, 0, 0])
            translate([0, 0, ball_z_base])
                rotate([180, 0, 0])
                    children();
}

// Colours the part and, in section view, cuts it in half. `name` lets
// render.sh export one item at a time.
module cut(name, c, a = 1) {
    if (only != "" && only != name) {}
    else if (section)
        difference() {
            color(c, a) children();
            color(c, a) translate([0, -100, -100]) cube(200);
        }
    else
        color(c, a) children();
}

// ── Box, cover and clamp ────────────────────────────────────────
cut("box", "DodgerBlue", 0.85) box();
cut("cover", "DeepSkyBlue", 0.60) cover();
cut("socket_cap", "LightSlateGray", 0.9) translate([0, 0, explode]) socket_cap();

// ── Bought parts ────────────────────────────────────────────────
if (show_mocks) {
    cut("board", "ForestGreen", 0.9) mock_board();
    cut("camera", "DimGray", 0.9) mock_camera();
    cut("usb_receptacle", "Silver", 0.9) mock_usb_receptacle();
    cut("usb_plug", "Black", 0.8) mock_usb_plug();
    cut("antenna_lead", "Gold", 0.9) { mock_ufl_plug(); mock_antenna_lead(); }
    cut("ir_led", "Plum", 0.9) mock_ir_led();
    cut("receiver", "Black", 0.9) mock_receiver();
}

// ── Base: ball-post and wall plate ──────────────────────────────
cut("ball_post", "SaddleBrown", 0.9) on_ball() ball_post();
cut("base_plate", "Peru", 0.9) on_ball() translate([0, 0, -explode]) base_plate();
