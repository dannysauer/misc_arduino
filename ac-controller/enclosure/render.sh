#!/usr/bin/env bash
# render.sh — export the printable parts to STL, or refresh the preview PNGs
#
# Usage:
#   ./render.sh              # all parts → stl/
#   ./render.sh cover        # one part by name
#   ./render.sh previews     # PNGs → preview/ (uses xvfb-run if there is
#                            # no display, e.g. in a container)
#
# The STLs come from print.scad, so each one sits on the bed in its print
# orientation. They're exported at $fn = 128, twice the preview setting in
# params.scad; set FN to change that (FN=64 ./render.sh for a quick look).
# stl/ is committed. The repo's pre-commit hook runs this whenever a .scad
# file changes; without the hook, re-run it by hand after any change to the
# geometry, so the files match the source.
#
# Requires OpenSCAD 2021.01 or later, and python3.
# Install: sudo apt install openscad   (Debian/Ubuntu; add xvfb for previews)
#          sudo dnf install openscad   (Fedora)
#          brew install openscad       (macOS)
#
# Run ./check.sh after any geometry change.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"
PARTS="ball_post base_plate box cover socket_cap"
FN="${FN:-128}"

if ! command -v openscad >/dev/null; then
    echo "render.sh needs openscad on the PATH (install notes at the top of" >&2
    echo "this script). To commit without regenerating the STLs, run:" >&2
    echo "  SKIP=render-stls git commit ..." >&2
    exit 1
fi

# OpenSCAD writes the same triangles in a different order on each run.
# Sorting them gives the same bytes for the same geometry, so git (and the
# pre-commit hook) only sees a change when the part really changed. Each
# triangle's corners are rotated, not reordered, to keep its winding.
canonical_stl() {
    python3 - "$1" <<'PY'
import struct, sys
path = sys.argv[1]
data = open(path, "rb").read()
n = struct.unpack_from("<I", data, 80)[0]
tris = []
for i in range(n):
    f = struct.unpack_from("<12f", data, 84 + i * 50)
    normal, v = f[:3], [f[3:6], f[6:9], f[9:12]]
    k = v.index(min(v))
    tris.append((tuple(v[k:] + v[:k]), normal))
tris.sort()
with open(path, "wb") as out:
    out.write(data[:80] + struct.pack("<I", n))
    for v, normal in tris:
        out.write(struct.pack("<12fH", *normal, *v[0], *v[1], *v[2], 0))
PY
}

render() {
    mkdir -p stl
    echo "Rendering $1 ..."
    openscad --export-format binstl -o "stl/$1.stl" \
        -D "part=\"$1\"" -D "\$fn=$FN" print.scad
    canonical_stl "stl/$1.stl"
    echo "  → stl/$1.stl"
}

# png NAME SOURCE CAMERA [extra openscad args...]
#   CAMERA is rx,ry,rz (degrees); the view is fitted to the model.
png() {
    local name="$1" src="$2" rot="$3"; shift 3
    local run=(openscad)
    if [ -z "${DISPLAY:-}" ] && command -v xvfb-run >/dev/null; then
        run=(xvfb-run -a openscad)
    fi
    # Extra args go first: a bare --render swallows the next word as its
    # value, which must not be the file name.
    if "${run[@]}" "$@" -o "preview/$name.png" --imgsize=1200,900 \
        --camera=0,0,0,"$rot",0 --viewall --autocenter \
        --colorscheme=Tomorrow "$src" >"preview/.$name.log" 2>&1; then
        echo "  → preview/$name.png"; rm -f "preview/.$name.log"
    else
        echo "  $name FAILED:"; tail -5 "preview/.$name.log"; return 1
    fi
}

# Cut-away of the assembly. Preview mode paints every cut face one colour,
# so each item is cut to an STL first and the scene only imports and
# colours them.
section_png() {
    local tmp item col pair
    tmp="$(mktemp -d)"
    : > "$tmp/scene.scad"
    for pair in box:DodgerBlue cover:DeepSkyBlue socket_cap:LightSlateGray \
                board:ForestGreen camera:DimGray usb_receptacle:Silver \
                usb_plug:#444444 antenna_lead:Gold ir_led:Plum receiver:#222222 \
                ball_post:SaddleBrown base_plate:Peru; do
        item="${pair%%:*}"; col="${pair##*:}"
        # An item lying wholly in the cut-away half exports nothing, and
        # openscad fails on an empty export: leave it out of the scene.
        if openscad --export-format binstl -o "$tmp/$item.stl" \
            -D section=true -D "only=\"$item\"" assembly.scad >/dev/null 2>&1
        then
            echo "color(\"$col\") import(\"$tmp/$item.stl\");" >> "$tmp/scene.scad"
        fi
    done
    png assembly_section "$tmp/scene.scad" 90,0,90
    rm -rf "$tmp"
}

previews() {
    mkdir -p preview
    echo "Rendering previews ..."
    # Single parts are rendered (--render) for crisp edges
    png ball_post       ball_post.scad  70,0,30   --render
    png base_plate      base_plate.scad 55,0,20   --render
    png base_plate_back base_plate.scad 125,0,20  --render
    png box             box.scad        55,0,25   --render
    png box_front       box.scad        130,0,20  --render
    png cover           cover.scad      55,0,25   --render
    png cover_inside    cover.scad      130,0,25  --render
    png socket_cap      socket_cap.scad 55,0,25   --render
    # Assemblies use preview mode so colours and transparency survive
    png assembly          assembly.scad 70,0,35
    png assembly_tilted   assembly.scad 80,0,60   -D tilt=25
    png assembly_exploded assembly.scad 75,0,40   -D explode=25
    section_png
}

case "${1:-all}" in
    all)      for p in $PARTS; do render "$p"; done
              echo "Done. STL files in stl/" ;;
    previews) previews ;;
    *)        if [[ " $PARTS " == *" $1 "* ]]; then render "$1"
              else echo "Unknown part: $1"
                   echo "Valid: $PARTS all previews"; exit 1; fi ;;
esac
