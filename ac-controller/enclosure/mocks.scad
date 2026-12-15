// mocks.scad — stand-ins for the bought parts, for previews and checks
//
// Not printed. assembly.scad draws these in place; checks.scad intersects
// them with the printed parts to catch collisions. All dimensions that are
// not in params.scad are rough envelopes, chosen on the generous side.

include <params.scad>

mock_usb_depth  = 7.4;   // USB-C receptacle length along Y
mock_lens_d     = 7.0;   // camera lens barrel
mock_lens_h     = 2.5;   // lens barrel length before the module body
mock_led_len    = 8.6;   // T-5: flange underside to dome tip
mock_flange_h   = 1.0;

// Main PCB + expansion board, as one block. `shrink` lowers its top face,
// e.g. by `pinch` to test fit without the deliberate interference.
module mock_board(shrink = 0) {
    translate([-board_w/2, -board_l/2, seat_h])
        cube([board_w, board_l, stack_h - shrink]);
}

// Camera module and lens, hanging off the expansion board towards −Z
module mock_camera() {
    translate([cam_hole_x, cam_hole_y, 0]) {
        translate([-cam_mod/2, -cam_mod/2, seat_h - cam_h + mock_lens_h])
            cube([cam_mod, cam_mod, cam_h - mock_lens_h]);
        translate([0, 0, seat_h - cam_h])
            cylinder(h = mock_lens_h + 0.01, d = mock_lens_d);
    }
}

module mock_usb_receptacle() {
    translate([-usb_w/2, board_l/2 + usb_over - mock_usb_depth, board_top])
        cube([usb_w, mock_usb_depth, usb_h]);
}

// Cable plug overmold, fully inserted: its face meets the receptacle mouth
module mock_usb_plug(len = 25) {
    translate([-plug_w/2, board_l/2 + usb_over, usb_zc - plug_h/2])
        cube([plug_w, len, plug_h]);
}

// IR LED: flange seated in its counterbore, dome out through the wall
module mock_ir_led() {
    translate([ir_led_x, ir_led_y, -ir_led_cb_h]) {
        cylinder(h = mock_flange_h, d = ir_led_flange);
        translate([0, 0, -(mock_led_len - mock_flange_h - ir_led_d/2)])
            cylinder(h = mock_led_len - mock_flange_h - ir_led_d/2 + 0.01,
                     d = ir_led_d);
        translate([0, 0, -(mock_led_len - mock_flange_h - ir_led_d/2)])
            sphere(d = ir_led_d);
    }
}

// VS1838B body, face down in its pocket (legs not modelled)
module mock_receiver() {
    translate([vs_x - vs_h/2, vs_y - vs_w/2, -vs_pocket])
        cube([vs_h, vs_w, vs_d]);
}
