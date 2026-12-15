// checks.scad — interference tests, driven by check.sh
//
// Each test renders the intersection of two things that must not touch.
// An empty result means the test passed. check.sh runs them all:
//   openscad -D 'test="box_cover"' -o out.stl checks.scad
// prints "Current top level object is empty" when nothing collides.
//
// The `tilt_x` / `tilt_y` variables swing the base about the ball centre
// for the tilt tests.

include <params.scad>
use <ball_post.scad>
use <base_plate.scad>
use <box.scad>
use <cover.scad>
use <socket_cap.scad>
use <mocks.scad>

test   = "none";
tilt_x = 0;
tilt_y = 0;

module on_ball() {
    translate([0, 0, ball_cz])
        rotate([tilt_x, tilt_y, 0])
            translate([0, 0, ball_z_base])
                rotate([180, 0, 0])
                    children();
}

module printed() { box(); cover(); socket_cap(); }

// ── printed parts against each other ────────────────────────────
if (test == "box_cover")      intersection() { box(); cover(); }
if (test == "cover_cap")      intersection() { cover(); socket_cap(); }
if (test == "box_cap")        intersection() { box(); socket_cap(); }

// ── board and bought parts against the printed parts ────────────
// The board's back face is pulled in by `pinch` so the deliberate pad
// interference doesn't count; "pads_reach" checks that interference
// separately, and "seats_reach" checks that the seats meet the board at
// all (moved 0.05 mm towards the aperture wall, it must hit them).
if (test == "board")          intersection() { printed(); mock_board(pinch + 0.01); }
if (test == "pads_reach")     intersection() { cover(); mock_board(0); }
if (test == "seats_reach")
    intersection() { box(); translate([0, 0, -0.05]) mock_board(pinch + 0.01); }
if (test == "camera")         intersection() { printed(); mock_camera(); }
if (test == "usb_receptacle") intersection() { printed(); mock_usb_receptacle(); }
if (test == "usb_plug")       intersection() { printed(); mock_usb_plug(); }
if (test == "ir_led")         intersection() { printed(); mock_ir_led(); }
if (test == "receiver")       intersection() { printed(); mock_receiver(); }
if (test == "antenna_lead")
    intersection() { printed(); union() { mock_ufl_plug(); mock_antenna_lead(); } }
// The plug sits on its socket, so only the lead is tested against the board
if (test == "lead_board")     intersection() { mock_board(); mock_antenna_lead(); }
if (test == "led_camera")     intersection() { mock_ir_led(); mock_camera(); }
if (test == "rx_camera")      intersection() { mock_receiver(); mock_camera(); }
if (test == "ir_board")
    intersection() { union() { mock_ir_led(); mock_receiver(); } mock_board(); }

// ── base on the ball, at tilt_x / tilt_y ────────────────────────
if (test == "post_tilt")
    intersection() { printed(); on_ball() ball_post(); }
if (test == "plate_tilt")
    intersection() { printed(); on_ball() base_plate(); }

// ── the two base parts against each other, assembled ────────────
if (test == "post_plate")     intersection() { ball_post(); base_plate(); }
