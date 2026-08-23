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

Three details drive most of the design:

**One bore in handle B does two jobs.** The bearing drops through it to its
seat, and the knob plunges into what is left above. A telescoping joint needs a
diameter difference somewhere, and taking it on the inside keeps the knob
*narrower* than the handles with the spring completely hidden.

**Each captive nut is pulled against its pocket**, so it has to be inserted
from the face the load does not come from. Handle A's nut loads upwards and
enters from the base. The knob's nut loads downwards and enters from the top,
through the hex socket that also forms the void the rod runs up into. That is
why neither part has a slot cut through a loaded wall.

**Neither handle is keyed to the rod except at handle A's nut.** The clutch
passes torque straight from one handle to the other; the rod only ever carries
tension.

## Bill of materials

| Item | Size | Qty |
| --- | --- | --- |
| Threaded rod | M12, cut to length below | 1 |
| Hex nut | M12, 19 AF x 10 | 3 |
| Deep groove bearing | 32 x 12 x 10, rubber sealed, 2.5 race wall | 1 |
| Steel tube | 16 OD x 13 ID, cut to length below | 1 |
| Nylon washer | 27.5 x 13.5 x 2.5 | 2 |
| Compression spring | 16 OD x 12 ID x 2 wire, 3 pitch, cut from 76 mm stock | 1 |
| Printed handle A, handle B, knob | | 1 each |

Three nuts: one captive in handle A, one jam nut under it, one captive in the
knob. Set `handle_a_nuts = 1` to drop the jam nut and use two.

An M12 bolt will not screw onto M12 threaded rod, so both ends are M12 nuts.
Use a nyloc in the knob. Nothing else stops the setting creeping if the plunger
drags on the bore. If your parts really are bolt heads, set `hex_af = 18` and
`hex_h = 7.5` and join the rod to them another way.

## Cut list

Read the current numbers off the console. With the defaults
(`handle_a_nuts = 2`, `tube_len = 10`):

- M12 rod: **218 mm**
- 16 mm tube: **10 mm**, one piece
- Spring: **21 mm**, 7 coils, leaving 55 mm of the 76 mm stock
- Overall length: **228.3 mm** at the loosest setting
- Handle A 40 x 100, handle B 40 x 100, knob 31.7 x 42.3

Cut the rod last, after the handles are printed and measured.

The design uses **one** bearing. The second one you have is a spare.

## The bearing seat, and why the inner race is unsupported

There is deliberately nothing under the inner race, and it must stay that way.
The clamp load goes:

```
tube -> inner race top face -> balls -> outer race -> printed seat
```

If the print reached under the inner race, the load would bypass the balls and
clamp the bearing solid. It would stop rotating and the tool would have no
clutch. The diagonal path through the balls is exactly how a deep groove
bearing takes axial load, and the model asserts that the seat clears the inner
race so a bad parameter cannot quietly break it.

The load is well inside what the bearing will take. A 6201 of this size has a
static rating around 3.1 kN, and the usual limit for pure axial load is about
half of that, so roughly 1.5 kN:

| Case | Axial load | Fraction of the limit |
| --- | --- | --- |
| This spring at solid | 67 N | 4 % |
| A 1.5 Nm build (see below) | 704 N | 47 % |

The printed seat is the part under real stress, not the bearing. It starts at
`race_outer_id + seal_clearance` (28 mm), just outside the seal, so it carries
2.0 mm of the 2.5 mm race face: about 193 mm2 of contact, and 3.6 MPa at 704 N.
That is far under the strength of PLA, and the margin is there for creep, which
is what actually limits plastic under a load left clamped for weeks.

If you ever want it properly optimal, a 51100 series thrust bearing is the
right part for pure axial load. It is not worth changing here: the deep groove
bearing also gives the radial support that keeps handle B running true, which a
thrust bearing does not.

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
have to come out of elastic stretch in the rod, on the order of 100 kN per
turn. In practice you would crack a handle rather than feel a heavier setting,
so treat spring solid as the end of the range. The knob is built to stop
`knob_clearance` (5 mm) above the bearing at that point, so the plunger never
lands on it.

To get a real strength-training range, the spring has to move outboard of the
rod. Set `target_torque` to what you want and the console tells you the rate
and the OD needed. For 1.5 Nm that is roughly a 100 N/mm spring at about
20.5 mm OD. Two ways to fit one:

1. **Bigger coil spring**, around 20 to 22 mm OD with an ID over 12.5 mm. It
   will overhang the bearing's 17 mm inner race, so put a thick hardened washer
   between spring and bearing to carry the overhang. Raise `spring_od` and the
   pocket follows, but check the knob wall assert still passes.
2. **Belleville disc stack** around the rod. High force in little travel, which
   also makes the adjustment finer rather than coarser. Same washer note.

Neither changes the printed geometry beyond the spring parameters.

## The second nut in handle A

`handle_a_nuts = 2` puts a jam nut in a plain 26 mm counterbore below the
captive one. The counterbore is sized so a 19 mm socket reaches it: the hex
pocket holds the upper nut still while you tighten the lower one against it.

What it does and does not do:

- **Locking: redundant, but free.** The hex pocket already stops the nut
  turning, and the rod never rotates relative to handle A in use, so it cannot
  unscrew on its own. The jam nut is belt and braces, and it lets you set the
  rod depth positively instead of relying on threadlocker.
- **Balance: yes, it helps.** Everything heavy sits at the handle B end: the
  bearing, the spring, the knob and its nut. Counting half the rod to each
  side, that end is about 228 g against 176 g with a single nut. The jam nut
  adds 17 g at the far end of handle A and closes about a third of the gap.

Printed masses at 40 percent infill, for reference: handle A 70 g, handle B
64 g, knob 16 g, whole tool about 420 g including the 178 g rod.

## 3D printing

Written for a **0.4 mm nozzle in PLA+**, which is what the defaults assume.

### 1. Export the STLs

From the GUI, per part: open `wrist_trainer.scad`, set `part` in the
Customizer, press **F6** to render, then **File > Export > Export as STL**.
F5 is only a preview and will not export a solid mesh, so F6 first every time.

From the command line, which is faster and cannot be got wrong:

```sh
for p in handle_a handle_b knob; do
  openscad -o "$p.stl" -D "part=\"$p\"" wrist_trainer.scad
done
openscad -o testfit.stl -D 'part="testfit"' wrist_trainer.scad
```

`wrist_trainer.json` holds one Customizer set, `Defaults`, matching the
hardware as supplied. Load it with `-p wrist_trainer.json -P Defaults` or from
the Customizer panel to get back to a known state.

Every export prints the cut list to the console. Keep the numbers from the run
you actually printed, because the rod and tube lengths follow the parameters.

The STLs are in millimetres at 1:1. Do not scale anything in the slicer: every
fit in this model is an absolute clearance, so a 99 percent scale ruins them
all.

### 2. Print the fit coupons first

`part = "testfit"` gives three small coupons, about ten minutes and a few
grams, carrying the only fits that matter: a ring with handle B's bore, a stub
at the knob plunger diameter, and a puck with handle A's nut pocket. Print them
with the same filament, nozzle and settings you will use for the real parts,
then check:

| Check | Should feel like | If wrong |
| --- | --- | --- |
| Bearing into the ring | pushes in with thumb pressure, stays put when the ring is inverted | change `press_fit` |
| Stub into the ring | slides and turns freely, no rock or rattle | change `slide_fit` |
| Nut into the puck | drops in without force, cannot rotate | change `nut_fit` |

The stub and the bearing share that one bore, which is the whole reason the
coupons exist: the same hole has to hold a bearing firmly and let the knob
slide.

Both the bearing and the sliding knob share that one bore, so it is worth
getting right before committing to a 70 g print. Change the parameter and
re-export. Do not file the part: the coupon exists so the model carries the
correction, not your memory of it.

### 3. Orientation

`part = "print"` lays all three out correctly. Nothing needs support anywhere,
so turn support generation off.

| Part | On the bed | Why |
| --- | --- | --- |
| Handle A | base down, counterbore up | one small annular bridge over the nut pocket |
| Handle B | spigot down, bore up | no bridges or overhangs at all, and the clutch face is printed flat against the bed |
| Knob | top face down, spring pocket up | keeps the helical spring seat facing upwards so it needs no support |

Handle B's flare and internal cone are shaped so this orientation works. The
flare is a smoothstep blend from the spigot up to full diameter: it leaves both
cylinders tangentially, so there is no step or lip at either end, and its
steepest point is 45 degrees so it still prints unsupported.
Do not lay any part on its side: every bore would then need support, and the
32.1 mm bore would print oval.

The knob's first layer is only a ring about 300 mm2, so **give it a brim**. The
other two have full-diameter first layers and do not need one.

### 4. Slicer settings

| Setting | Value | Why this one |
| --- | --- | --- |
| Nozzle | 0.4 mm | assumed by the wall thicknesses |
| Layer height | 0.2 mm | 0.16 for the knob if you want the flutes crisper |
| Perimeters | 5 | about 2.2 mm of solid wall |
| Infill | 40 percent minimum, gyroid or cubic | see below |
| Top / bottom layers | 5 | the clutch faces are top and bottom surfaces |
| Nozzle temp | 210 to 225 C | PLA+ runs hotter than plain PLA |
| Bed | 60 C | |
| Cooling | full after the first few layers | helps the two annular bridges |
| Seam position | aligned, not random | random leaves bumps down the sliding bore |
| Supports | off | |
| Scaling | 100 percent | |

**Infill is structural here, not filler.** The handles are solid slugs apart
from their bores, and the clamp load runs straight down the middle of handle A
as compression. Raise infill rather than adding perimeters if you want it
stronger. 40 percent is a floor, not a target: 60 percent or more costs little
on parts this size and the tool feels better for the extra mass.

Slow external perimeters over handle B's bore section if your printer tends to
bulge, since that is the surface the knob slides on.

### 5. Material

PLA+ is a good choice and the stiffest of the easy options, which is what you
want for a clutch: any flex in the handles is felt as sponginess.

Its one real weakness here is **creep**. Any thermoplastic under a sustained
compressive load slowly deforms, and this tool is designed to sit clamped. Back
the knob off when you are not using it, and the setting stays repeatable for
much longer. It is also why the bearing seat is as wide as the seal allows.

Do not leave it in a hot car. PLA+ softens around 60 C and the clamp load will
drive the bearing seat into the plastic. Print in PETG or ABS instead if that
is a real risk, and expect to reprint the fit coupons: those materials shrink
differently and the bore fits will move.

About 150 g of filament for the set at 40 percent infill: handle A 70 g,
handle B 64 g, knob 16 g.

## Assembly

1. Drop a nut into the hex pocket in the base of handle A.
2. Screw the rod down the bore of handle A and into that nut until it is flush
   with the base.
3. Run the jam nut up the rod from the base and tighten it against the first
   with a 19 mm socket.
4. Lay the two nylon washers into the recess in the top of handle A.
5. Drop the bearing down handle B's bore onto its seat, then slide handle B
   down the rod until its spigot enters handle A and its tip meets the washers.
6. Drop the tube down the rod onto the bearing's inner race, then the spring on
   top of it.
7. Drop the third nut into the hex socket in the top of the knob, then wind the
   knob down the rod until the spring starts to load.

## Tuning

- Resistance: turn the knob. Four turns covers the full spring travel.
- Preload: `tube_len`. A longer tube means more preload at the same knob
  position. You can cut a longer one later without reprinting, since that only
  increases the clearance over the bearing. A shorter one eats into it, so
  reprint the knob if you go down.
- Range: `spring_cut_len`. More coils means more travel at a lower rate, and
  the same force ceiling.
- Feel: the clutch is nylon on nylon. One washer instead of two gives nylon on
  printed plastic, which grabs harder and wears faster.
- Knob size: `knob_clearance` and `plunger_engage` set how much of the knob is
  buried. The knob OD follows the bearing bore and is not free.
- Grip: `handle_od`, `handle_a_len`, `handle_b_len`, `flute_count`,
  `flute_depth`.

The model asserts on the combinations that would otherwise produce a part that
cannot be built, so if a parameter is pushed too far the render stops and says
which one.

## Known limits

- The clutch torque figures assume nylon on nylon at mu 0.2. Treat them as plus
  or minus 20 percent and calibrate by feel.
- The knob plunger rubs in handle B's bore while the tool is in use. There is
  no radial load there so the drag is small, but it is what could creep the
  setting. Use a nyloc in the knob.
- The bearing bore is 12 mm on a 12 mm threaded rod, so it rides on the thread
  crests. It works, but a smooth-turned 12 mm section under the bearing would
  be better if you have the means.
- One bearing plus the spigot register carries handle B. That is enough for
  hand loads. Do not use the tool as a lever.
