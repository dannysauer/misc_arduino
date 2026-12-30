#!/usr/bin/env bash
# check.sh — geometry checks for the enclosure
#
# 1. Exports every printable part the way render.sh does (from print.scad)
#    and counts its connected shells. Each part must be exactly one shell:
#    a second shell is a piece floating loose inside the model (an earlier
#    lid shipped with exactly that). Each must also sit on z = 0, which
#    shows print.scad laid it down on the face it's meant to print on.
# 2. Runs the interference tests in checks.scad. Each must come out empty
#    or zero-volume: parts that rest on each other (cover on the box rim,
#    board on its seats, LED flange in its counterbore) share a face, and
#    that is contact, not a collision. "pads_reach" and "seats_reach" are
#    the exceptions: the cover pads are meant to bite into the board by
#    `pinch`, and the seats must meet it, so both must show real overlap.
# 3. Sweeps the ball joint to find how far it tilts before the post or the
#    plate touches anything.
# 4. Prints the numbers that decide whether the socket cap is captive.
#
# Usage:  ./check.sh          (takes several minutes)
# Needs:  openscad, python3

set -uo pipefail
cd "$(dirname "$0")" || exit 1
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0

# Small STL helper: `stl.py shells|volume|zmin FILE`
cat > "$TMP/stl.py" <<'PY'
import struct, sys
mode, path = sys.argv[1], sys.argv[2]
data = open(path, "rb").read()
n = struct.unpack_from("<I", data, 80)[0]
tris = [[struct.unpack_from("<3f", data, 84 + i * 50 + 12 + 12 * k)
         for k in range(3)] for i in range(n)]
if mode == "zmin":
    z = min(p[2] for t in tris for p in t)
    print(f"{0.0 if abs(z) < 5e-4 else z:.3f}")   # no "-0.000"
elif mode == "volume":
    v = 0.0
    for a, b, c in tris:
        v += (a[0] * (b[1] * c[2] - c[1] * b[2])
              - b[0] * (a[1] * c[2] - c[1] * a[2])
              + c[0] * (a[1] * b[2] - b[1] * a[2])) / 6
    print(f"{abs(v):.3f}")
else:
    parent = {}
    def find(a):
        while parent.setdefault(a, a) != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a
    for t in tris:
        vs = [tuple(round(c, 3) for c in p) for p in t]
        r = find(vs[0])
        for v in vs[1:]:
            parent[find(v)] = r
    print(len({find(v) for v in list(parent)}))
PY

# Renders checks.scad with the given -D settings and prints "empty",
# "touching" (shared faces only) or "HIT <volume>".
probe() {
    local log="$TMP/probe.log" stl="$TMP/probe.stl" v
    rm -f "$stl"
    openscad --export-format binstl -o "$stl" "$@" checks.scad >"$log" 2>&1
    if grep -q "Current top level object is empty" "$log"; then
        echo empty
    elif [ -f "$stl" ]; then
        v=$(python3 "$TMP/stl.py" volume "$stl")
        if python3 -c "import sys; sys.exit(0 if $v < 0.001 else 1)"; then
            echo touching
        else
            echo "HIT ${v}mm³"
        fi
    else
        echo ERROR; cat "$log" >&2
    fi
}

echo "── Printed parts (each must be 1 shell, sitting on z = 0) ──"
for part in ball_post base_plate box cover socket_cap; do
    if ! openscad --export-format binstl -o "$TMP/$part.stl" \
            -D "part=\"$part\"" print.scad >"$TMP/$part.log" 2>&1; then
        echo "  $part: RENDER FAILED"; cat "$TMP/$part.log"; fail=1; continue
    fi
    n=$(python3 "$TMP/stl.py" shells "$TMP/$part.stl")
    z=$(python3 "$TMP/stl.py" zmin "$TMP/$part.stl")
    msg="$n shell(s), lowest point z = $z"
    if [ "$n" = 1 ] && [ "$z" = "0.000" ]; then echo "  $part: $msg"
    else echo "  $part: $msg  ← FAIL"; fail=1; fi
done

echo "── Interference (must be clear, or touching only) ──"
for t in box_cover cover_cap box_cap board camera usb_receptacle usb_plug \
         antenna_lead lead_board ir_led receiver led_camera rx_camera ir_board \
         screw_edge post_plate post_tilt plate_tilt; do
    r=$(probe -D "test=\"$t\"")
    case "$r" in
        empty)    echo "  $t: clear" ;;
        touching) echo "  $t: touching (shared face only)" ;;
        *)        echo "  $t: $r  ← FAIL"; fail=1 ;;
    esac
done
r=$(probe -D 'test="pads_reach"')
case "$r" in
    HIT*) echo "  pads_reach: pads bite the board by ${r#HIT } (as intended)" ;;
    *)    echo "  pads_reach: $r — pads don't reach the board  ← FAIL"; fail=1 ;;
esac
r=$(probe -D 'test="seats_reach"')
case "$r" in
    HIT*) echo "  seats_reach: the board lands on the seats" ;;
    *)    echo "  seats_reach: $r — the seats don't meet the board  ← FAIL"; fail=1 ;;
esac

echo "── Tilt range (first angle where the base hits anything) ──"
for axis in x y; do
    prev=0
    for t in 10 15 20 22 24 26 28 30 32 34 36 40 45; do
        p=$(probe -D 'test="post_tilt"'  -D "tilt_$axis=$t")
        q=$(probe -D 'test="plate_tilt"' -D "tilt_$axis=$t")
        if [ "${p%% *}" = HIT ] || [ "${q%% *}" = HIT ]; then
            echo "  about $axis: clear to ${prev}°, hits at ${t}° (post: $p; plate: $q)"
            break
        fi
        prev=$t
        [ "$t" = 45 ] && echo "  about $axis: clear to 45°"
    done
done

echo "── Socket cap captivity ──"
cat > "$TMP/cap.scad" <<SCAD
include <$(pwd)/params.scad>
seat_open = 2 * sqrt(pow(ball_r + ball_cl, 2) - pow(sock_gap, 2));
echo(str("post (widest) ", post_d_base, " < throat ", sock_throat_d,
         " < ball ", ball_d, "; seat opening ", seat_open, " < ball"));
echo(captive = post_d_base < sock_throat_d && sock_throat_d < ball_d
               && seat_open < ball_d);
cube(1);
SCAD
openscad -o "$TMP/cap.stl" "$TMP/cap.scad" 2>&1 | sed -n 's/^ECHO: /  /p' | tr -d '"'

echo
if [ "$fail" = 0 ]; then echo "All checks passed."; else echo "Some checks FAILED."; fi
exit $fail
