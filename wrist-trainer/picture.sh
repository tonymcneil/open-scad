#!/usr/bin/env bash
# Makes wrist_trainer.png, the README picture: the assembly on the left and a
# half section on the right, on a white background.
#
# Needs openscad and python3 with Pillow. OpenSCAD exports the preview without
# anti-aliasing, so each view renders at three times the size and Pillow
# scales it down.
set -euo pipefail
cd "$(dirname "$0")"

scale=3            # render size over final size
px_per_mm=4        # final image
angle=205          # 180 looks straight at the cut face
tilt=78            # 90 is level

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# OpenSCAD writes every echo to stderr, so show its log only when it fails.
scad() {
    openscad "$@" wrist_trainer.scad 2>"$tmp/log" || { cat "$tmp/log" >&2; exit 1; }
}

scad -o "$tmp/model.echo"
overall=$(sed -n 's/.*overall length *: *\([0-9.]*\) mm.*/\1/p' "$tmp/model.echo")

# OpenSCAD's orthographic view shows a height of near 0.39 times the camera
# distance, with some margin here for the crop that follows.
height=$(python3 -c "print(round(($overall + 30) * $px_per_mm * $scale))")
dist=$(python3 -c "print(round(($overall + 30) / 0.39))")

for view in assembly section; do
    cutaway=false
    [ "$view" = section ] && cutaway=true
    scad -o "$tmp/$view.png" -D "cutaway=$cutaway" \
        --colorscheme=Tomorrow --projection=o \
        --imgsize="$((height / 2)),$height" \
        --camera="0,0,$(python3 -c "print($overall / 2)"),$tilt,0,$angle,$dist"
done

python3 - "$tmp" "$scale" <<'EOF'
import sys
from PIL import Image, ImageChops

tmp, scale = sys.argv[1], int(sys.argv[2])
background = (248, 248, 248)          # the Tomorrow colour scheme
white = (255, 255, 255)

def load(name):
    image = Image.open(f"{tmp}/{name}.png").convert("RGB")
    mask = ImageChops.difference(image, Image.new("RGB", image.size, background))
    mask = mask.convert("L").point(lambda v: 255 if v else 0)
    clean = Image.new("RGB", image.size, white)
    clean.paste(image, mask=mask)
    return clean, mask.getbbox()

views = [load(name) for name in ("assembly", "section")]
top = min(box[1] for _, box in views)
bottom = max(box[3] for _, box in views)
margin, gap = 12 * scale, 40 * scale
crops = [image.crop((box[0], top, box[2], bottom)) for image, box in views]

width = sum(c.width for c in crops) + gap + 2 * margin
height = bottom - top + 2 * margin
sheet = Image.new("RGB", (width, height), white)
x = margin
for crop in crops:
    sheet.paste(crop, (x, margin))
    x += crop.width + gap

sheet.resize((width // scale, height // scale), Image.LANCZOS).save("wrist_trainer.png")
EOF
echo "wrote wrist_trainer.png"
