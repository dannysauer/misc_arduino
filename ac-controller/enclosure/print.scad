// print.scad — one part at a time, laid on the bed the way it prints
//
// The part files model the box, cover and cap where they sit in the
// assembly, so two of them are upside down for printing. render.sh
// exports the STLs from here instead: each part sits on z = 0 in the
// orientation its file (and specs.md) gives, ready for a slicer as-is.
//
//   openscad -D 'part="cover"' -o cover.stl print.scad

include <params.scad>
use <ball_post.scad>
use <base_plate.scad>
use <box.scad>
use <cover.scad>
use <socket_cap.scad>

part = "box";

// back face down: already at z = 0 in its own frame
if (part == "base_plate") base_plate();

// foot down, ball up
if (part == "ball_post")
    translate([0, 0, -(plate_t - spigot_h)]) ball_post();

// aperture wall down
if (part == "box")
    translate([0, 0, wall]) box();

// outer (socket) face down
if (part == "cover")
    translate([0, 0, cover_z1]) rotate([180, 0, 0]) cover();

// wide flared face down
if (part == "socket_cap")
    translate([0, 0, cap_z1]) rotate([180, 0, 0]) socket_cap();
