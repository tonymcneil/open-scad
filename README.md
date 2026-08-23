# Cylindrical wrist strength trainer

Parametric OpenSCAD model. Two coaxial handles are twisted against each other.
Resistance comes from two nylon washers squeezed face to face at the seam. A
knob on the end of an M12 rod compresses a spring, and the spring sets the
clamp force.

Open `wrist_trainer.scad` and set `part` to `assembly`, `handle_a`, `handle_b`,
`knob` or `print`. Set `cutaway = true` to see any of them in half section, and
`adjust` from 0 to 1 to move the knob from loose to spring solid. Every render
prints the cut list and the force figures to the console.

## How it works

The force loop is closed and the rod carries it in tension:

```
knob -> spring -> tube -> bearing inner race -> balls -> outer race
     -> handle B -> nylon washers -> handle A -> captive nut -> rod -> knob
```

The bearing carries the clamp load as well as the radial load, so the only
faces that slide under load are the nylon ones. Turning the knob shortens the
spring, raises the clamp force on the washers, and raises the torque needed to
twist the handles apart.

Two details drive most of the design:

**The bearings drop in from the top face of handle B.** Their pocket is open at
that face, so neither handle needs to be a hollow tube. Both are solid slugs
with only a 12.4 mm rod bore through them.

**Each captive nut is pulled against its pocket**, so it has to be inserted
from the face the load does not come from. Handle A's nut loads upwards and
enters from the base. The knob's nut loads downwards and enters from the top,
through the hex socket that also forms the void the rod runs up into. That is
why neither part has a slot cut through a loaded wall, and why a hex is visible
at each end of the finished tool.

## Bill of materials

| Item | Size | Qty |
| --- | --- | --- |
| Threaded rod | M12, cut to length below | 1 |
| Hex nut | M12, 19 AF x 10 (see note) | 2 |
| Deep groove bearing | 32 x 12 x 10, rubber sealed | 2 |
| Steel tube | 16 OD x 13 ID, cut to length below | 1 |
| Compression spring | 16 OD x 12 ID x 2 wire, cut to length below | 1 |
| Nylon washer | 27.5 x 13.5 x 2.5 | 2 |
| Printed handle A, handle B, knob | | 1 each |

An M12 bolt will not screw onto M12 threaded rod, so both ends are M12 nuts.
Use nyloc nuts. Nothing else stops them undoing when the tool is twisted the
other way. If your parts really are bolt heads, set `hex_af = 18` and
`hex_h = 7.5` and join the rod to them another way.

## Cut list

Read the current numbers off the console. With the defaults:

- M12 rod: 234.6 mm
- 16 mm tube: 10 mm, one piece
- Spring: 21 mm, 7 coils
- Overall length: 248.9 mm at the loosest setting

Cut the rod last, after the handles are printed and measured.

## What the tube does

The tube is a shim, not a structural part. It sits between the top bearing's
inner race and the spring, gives the spring a hard steel seat, and holds it
clear of the rotating outer race. Its length is the calibration knob: cut it
longer for more preload at the same knob position, shorter for a shorter tool.
Change `tube_len` and the knob is re-derived to match, so print the knob after
you have settled on a tube length.

Only one piece is needed. The lower bearing is optional: its inner race is not
clamped so it carries no thrust, but it still rides on the rod and adds radial
support to handle B. Set `bearing_count = 1` to leave it out and lose 10 mm.

## Resistance, and the honest limit

With the spring you have, the tool tops out at about **0.12 to 0.14 Nm**. That
is a rehab or warm-up level, not strength training, which usually wants 1 to
3 Nm. The cause is geometric, not a matter of cutting the spring differently:

- Maximum force at solid height works out as `G d^4 (pitch - d) / (8 D^3)`,
  which has no coil count in it. Cutting the spring shorter raises the rate and
  cuts the travel by the same factor, so the ceiling does not move. For your
  spring that ceiling is about 58 N.
- The wire can only be as thick as the annulus the rod leaves behind. At 16 mm
  OD over a 12 mm rod that is 1.9 mm of wire, and force scales with the fourth
  power of it.

There is also no usable range past spring solid. Once the coils touch, the
spring is a steel spacer and the knob cannot descend at all. Another turn would
have to come out of elastic stretch in the rod, which is on the order of 100 kN
per turn. In practice you would crack a handle rather than feel a heavier
setting, so treat spring solid as the end of the range. The knob is built with
`knob_clearance` (5 mm) still under its shoulder at that point, so it never
lands on handle B and never rubs.

To get a real strength-training range, the spring has to move outboard of the
rod. Set `target_torque` to what you want and the console tells you the rate
and the OD needed. For 1.5 Nm that is roughly a 100 N/mm spring at about
20.5 mm OD. Two ways to fit one:

1. **Bigger coil spring**, around 20 to 22 mm OD with an ID over 12.5 mm. It
   will overhang the bearing's 17 mm inner race, so put a thick hardened washer
   between spring and bearing to carry the overhang. Raise `spring_od` and the
   pocket follows.
2. **Belleville disc stack** around the rod. High force in little travel, which
   also makes the adjustment finer rather than coarser. Same washer note.

Neither changes the printed geometry beyond the spring parameters.

## Printing

| Part | Orientation | Notes |
| --- | --- | --- |
| Handle A | base on the bed, counterbore up | one small annular bridge over the nut pocket |
| Handle B | spigot on the bed, bearing pocket up | no bridges, no overhangs, clutch face flat on the bed |
| Knob | top face on the bed, skirt up | one small annular bridge over the nut pocket |

`part = "print"` lays all three out in these orientations.

Suggested settings: 0.2 mm layers, 5 perimeters, 40 percent infill or more.
The handles are solid apart from the rod bore, so infill is what carries the
clamp load: raise it rather than adding walls. PETG or ABS if the clutch warms
up in use. PLA is fine to start with and is stiffer.

The wall left under a flute is `handle_od / 2 - flute_depth` less the bore, so
there is no thin section anywhere except the bearing seat, which keeps 3.95 mm.

Handle A's clutch face is printed as a bridge over the rod bore. If it comes
out uneven, face it flat with sandpaper on a sheet of glass before assembly.
Handle B's matching face is printed against the bed and needs nothing.

The bearing seat is modelled at bearing OD plus `press_fit` (0.1 mm). Print a
short test ring first if your printer runs tight or loose and change
`press_fit` rather than filing the part.

## Assembly

1. Drop a nut into the hex pocket in the base of handle A. It stays put once
   the rod is in.
2. Screw the rod down the bore of handle A and into that nut until it is flush
   with the base. Use a nyloc nut or threadlocker.
3. Lay the two nylon washers into the recess in the top of handle A.
4. Press the bearings into the pocket in the top of handle B, then slide handle
   B down the rod until its spigot enters handle A and its tip meets the
   washers.
5. Drop the tube down the rod onto the top bearing's inner race, then the
   spring on top of it.
6. Drop the second nut into the hex socket in the top of the knob, then wind
   the knob down the rod until the spring starts to load.

## Tuning

- Resistance: turn the knob. Four turns covers the full spring travel.
- Preload: `tube_len`, as above.
- Range: `spring_cut_len`. More coils means more travel at a lower rate, and
  the same force ceiling.
- Feel: the clutch is nylon on nylon. One washer instead of two gives nylon on
  printed plastic, which grabs harder and wears faster.
- Grip: `handle_od`, `handle_a_len`, `handle_b_len`, `flute_count`,
  `flute_depth`.
- Seam: `seam_gap` sets the air gap before handle B's flare starts.

The model asserts on the combinations that would otherwise produce a part that
cannot be built, so if a parameter is pushed too far the render stops and says
which one.

## Known limits

- The clutch torque figures assume nylon on nylon at mu 0.2. Treat them as plus
  or minus 20 percent and calibrate by feel.
- The bearing bore is 12 mm on a 12 mm threaded rod, so it rides on the thread
  crests. It works, but a smooth-turned 12 mm section under the bearings would
  be better if you have the means.
- One bearing pair plus the spigot register carries handle B. That is enough
  for hand loads. Do not use the tool as a lever.
