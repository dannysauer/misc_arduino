// mocks.scad — stand-ins for the bought parts, for previews and checks
//
// Not printed. assembly.scad draws these in place; checks.scad intersects
// them with the printed parts to catch collisions.
//
// The board is built from the bounding boxes of the parts in Seeed's STEP
// model (XIAO ESP32S3 Sense v24), copied in that model's own coordinates
// so they can be checked against it. from_step() moves them into the box.
// Each box is a little generous, never smaller than the real part.

include <params.scad>

// ── STEP frame → box frame ──────────────────────────────────────
// In the STEP model x runs along the USB axis (+ towards the USB end), y
// is the stacking direction (camera side +) and z runs across the board.
// The main PCB's centre is at (step_cx, ·, step_cz) and its back face at
// y = step_back.
step_cx   =  1.805;
step_cz   = -6.11;
step_back = -0.25;

module from_step() {
    multmatrix([[0,  0, -1, step_cz],
                [1,  0,  0, -step_cx],
                [0, -1,  0, board_back + step_back],
                [0,  0,  0, 1]])
        children();
}

// Axis-aligned block between two corners, in STEP coordinates
module blk(lo, hi) { translate(lo) cube(hi - lo); }

// ── The board ───────────────────────────────────────────────────
// Everything except the camera module and the USB receptacle, which have
// their own mocks. `shrink` pulls the PCB's back face in, e.g. by `pinch`
// to test the fit without the cover pads' deliberate interference.
module mock_board(shrink = 0) {
    from_step() {
        // main PCB
        blk([-8.67, -0.25 + shrink, -15.00], [12.28, 1.00, 2.78]);
        blk([ 5.91,  1.00,  -9.67], [ 6.91, 1.30, -2.57]);   // USB-C pins
        blk([-5.03,  0.30, -12.41], [ 5.57, 3.00,  0.19]);   // RF shield
        blk([ 9.16,  1.00, -12.84], [12.25, 1.73, -11.24]);  // BOOT/RESET
        blk([ 9.15,  1.00,  -0.99], [12.24, 1.73,   0.61]);
        blk([-8.45,  1.00, -12.39], [-5.45, 2.25,  -9.29]);  // U.FL socket
        blk([-8.41,  0.99,  -8.27], [-5.03, 3.93,   0.34]);  // board-to-board
        // Sense expansion board
        blk([-8.97,  3.93, -14.50], [ 5.70, 5.18,   2.28]);  // PCB
        blk([ 0.10,  5.12, -12.11], [ 5.62, 7.79,  -0.68]);  // microSD socket
        blk([-8.84,  5.17, -14.19], [-2.84, 7.63,   2.03]);  // camera FPC socket
        // camera flex, folded from its socket up to the module
        blk([-7.25,  5.50, -13.00], [-0.75, 5.90,  -0.50]);
        blk([-1.30,  5.50, -12.75], [-0.75, 8.30,  -0.75]);
        blk([-1.30,  7.70, -12.75], [ 4.79, 8.55,  -0.75]);
        blk([ 4.45,  7.70, -12.75], [ 4.79, 10.83, -0.75]);
    }
}

// Camera module: square body, round lens holder, lens barrel
module mock_camera() {
    from_step() {
        blk([4.75, 7.95, -10.75], [12.75, 10.15, -2.75]);
        translate([8.75, 10.15, -6.75]) rotate([-90, 0, 0]) {
            cylinder(h = 2.0 + 0.01, d = 7.9);
            translate([0, 0, 2.0]) cylinder(h = 1.56, d = 6.4);
        }
    }
}

module mock_usb_receptacle() {
    from_step() blk([6.51, 0.01, -10.59], [13.81, 4.21, -1.65]);
}

// Cable plug overmold, fully inserted: its face meets the receptacle mouth
module mock_usb_plug(len = 25) {
    translate([-plug_w/2, usb_mouth, usb_zc - plug_h/2])
        cube([plug_w, len, plug_h]);
}

// U.FL plug on its socket, lead turned towards the far end wall and run
// straight out through the antenna slot
mock_ufl_h    = 2.4;   // mated height above the component face
mock_lead_d   = 1.4;   // crimp ferrule; the lead itself is 1.13
mock_lead_z   = seat_h - 1.5;
mock_ufl_d    = 3.2;
module mock_ufl_plug() {
    translate([ufl_x, ufl_y, seat_h - mock_ufl_h])
        cylinder(h = mock_ufl_h, d = mock_ufl_d);
}
module mock_antenna_lead(len = 8) {
    y0 = ufl_y - mock_ufl_d/2;
    translate([ufl_x, y0, mock_lead_z])
        rotate([90, 0, 0])
            cylinder(h = y0 + box_l/2 + len, d = mock_lead_d);
}

// ── IR parts ────────────────────────────────────────────────────
mock_led_len    = 8.6;   // T-5: flange underside to dome tip
mock_flange_h   = 1.0;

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
