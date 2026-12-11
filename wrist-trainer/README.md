# Cylindrical wrist strength trainer

<img src="wrist_trainer.png" alt="Wrist trainer assembly and cutaway" width="300">

Left: the assembly. Right: a cutaway that shows the rod, the spring, the TPU
ring, the bearing and the nuts. Handle A is black, handle B is gray and the
knob is red.
To make the picture again, run `./picture.sh`. It needs Python 3 with Pillow.

A parametric OpenSCAD model. Two coaxial handles turn against each other. Two
nylon washers between them make the resistance. A knob on an M12 rod compresses
a steel spring and then a TPU ring, and these set the clamp force.

To use the model:

1. Open `wrist_trainer.scad`.
2. Set `part` to `assembly`, `handle_a`, `handle_b`, `knob`, `plate`,
   `tpu_ring`, `print`, or `testfit`.
3. To see a half section, set `cutaway = true`.
4. To move the knob, set `adjust`. 0 is loose, 1 is spring solid, and 2 is the
   TPU ring at its stop.

Each render writes the cut list to the console.

## How it works

The rod carries the load in tension. The load path is a closed loop:

```
knob -> TPU ring -> plate -> steel ring -> spring -> tube -> bearing inner race
     -> balls -> outer race -> handle B -> nylon washers -> handle A
     -> captive nut -> rod -> knob
```

The bearing takes the clamp load, so only the nylon faces slide. Turn the knob
to increase the clamp force and the resistance.

The steel spring gives the light end of the range. When the spring is solid,
the TPU ring becomes the spring for the heavy end. The TPU ring sits in the
knob, around a boss. When the ring is squeezed by `tpu_stop`, the plate touches
the boss. That is the stop. See [Resistance](#resistance).

## Grip length

`handle_len` sets the grip length of the two handles. The grip length is the
full width part of a handle. On handle A, it goes from the base to the seam. On
handle B, it goes from the seam to the knob. The narrow parts at the seam are
not in the grip length, thus the two handles give the same grip.

To give one handle a different grip length, set `handle_a_len` or
`handle_b_len`. The value 0 makes that handle use `handle_len`.

## Knob

The knob has a lobed grip that is wider than the handles. The lobes give more
torque when you tighten or loosen the knob. Between handle B and the lobed grip,
the knob has a narrow neck and then a flare, the same shape as the seam between
the handles. The neck keeps the lobed grip away from the hand on handle B.

`knob_neck` sets the length of the neck at the tightest setting. At the loosest
setting, the neck is longer by the adjustment travel.

The bore of the knob holds the top of the spring, the steel ring, the plate and
the TPU ring.

## Parts

| Item | Size | Qty |
| --- | --- | --- |
| Threaded rod | M12 | 1 |
| Hex nut | M12, 19 AF x 10 | 3 |
| Deep groove bearing | 32 x 12 x 10, rubber sealed | 1 |
| Steel tube | 16 OD x 13 ID | 1 tube and 1 ring |
| Nylon washer | 27.5 x 13.5 x 2.5 | 2 |
| Compression spring | 16 OD x 12 ID x 2 wire, 3 pitch | 1 |
| Printed handle A, handle B, knob, plate | PLA+ | 1 each |
| Printed TPU ring | TPU 95A | 1 |

Use a nyloc nut in the knob. Its nylon ring makes the nut stiff to turn, so
that the setting does not change in use. It does not lock the knob: you can
turn the knob by hand to change the setting. The design uses one bearing. The
second bearing is a spare.

## Cut list

Read the current values from the console. With the default parameters:

- M12 rod: **249 mm**
- 16 mm tube: **10 mm** tube and a **3 mm** ring
- Spring: **21 mm**, 7 coils, from the 76 mm stock
- Overall length: **261.3 mm**
- Grip length: **100 mm** on each handle
- Handle A 40 x 100, handle B 40 x 116, knob 52 x 59.3
- Plate 26.5 x 4, TPU ring 26 OD x 17.5 ID x 10

Cut the rod last, after you print and measure the handles.

Cut the steel ring from the tube stock with a hacksaw or a pipe cutter. File
the two faces flat and parallel, and remove the burrs.

## Resistance

The knob has two ranges:

| Range | Knob turns | Torque | Spring |
| --- | --- | --- | --- |
| Light | 4 | 0 to near 0.14 Nm | steel spring, until it is solid |
| Heavy | near 1.1 more | near 0.14 to 3 Nm | TPU ring, until the stop |

When the steel spring becomes solid, the knob suddenly becomes firmer. That is
the start of the heavy range. Near half a turn more gives 1.5 Nm. At the stop,
the knob suddenly becomes hard.

CAUTION: Do not turn the knob past the stop. Past the stop, the parts are rigid
and the clamp force increases very quickly. The bearing takes all of it.

The steel spring cannot give more than 0.14 Nm. The rod passes through the
spring, so the wire can be only 1.9 mm thick. A different cut length does not
change this limit.

The heavy range values are estimates. They use `tpu_e = 25` MPa for solid
printed TPU 95A. TPU from different brands can be much softer or stiffer. Set
`target_torque`, and the console gives the knob turns past spring solid for
that torque.

## Print

For a 0.4 mm nozzle and PLA+.

### Export

```sh
for p in handle_a handle_b knob plate tpu_ring; do
  openscad -o "$p.stl" -D "part=\"$p\"" wrist_trainer.scad
done
openscad -o testfit.stl -D 'part="testfit"' wrist_trainer.scad
```

In the GUI, press F6 before you export. F5 is a preview and does not export a
solid mesh.

CAUTION: Do not scale the model in the slicer. Every fit is an absolute
clearance, and a scale of 99 percent makes them all wrong.

### Fit coupons

Print `part = "testfit"` first. It takes ten minutes and gives three coupons.

| Fit | Correct result | If wrong |
| --- | --- | --- |
| Bearing in the ring | enters with thumb pressure, stays in when inverted | `press_fit` |
| Stub in the ring | slides and turns freely, no rock | `slide_fit` |
| Nut in the puck | enters without force, cannot turn | `nut_fit` |

Change the parameter and export again. Do not file the part.

### Orientation

`part = "print"` arranges the four PLA+ parts. Print the TPU ring as a
separate job. No part needs support.

| Part | On the bed |
| --- | --- |
| Handle A | base down, counterbore up |
| Handle B | spigot down, bore up |
| Knob | top face down, bore up |
| Plate | flat |
| TPU ring | flat |

CAUTION: Do not print a part on its side. Every bore then needs support, and
the 32.1 mm bore prints oval.

The knob prints on its lobed grip, thus it does not need a brim.

### Settings

| Setting | Value |
| --- | --- |
| Layer height | 0.2 mm |
| Perimeters | 5 |
| Infill | 40 percent minimum, gyroid or cubic |
| Top and bottom layers | 5 |
| Nozzle | 210 to 225 C |
| Bed | 60 C |
| Seam position | aligned, not random |
| Supports | off |

The handles are solid except for their bores, so infill carries the clamp load.
Increase the infill, not the perimeter count.

Print the plate at 100 percent infill. It is thin, and it must not bend.

At 40 percent infill, the PLA+ parts need near 190 g of filament: handle A
70 g, handle B 75 g, knob 42 g, plate 1 g. At 100 percent infill, they need
near 310 g.

### TPU ring

| Setting | Value |
| --- | --- |
| Filament | TPU 95A, dried at 50 C for 4 to 6 hours |
| Layer height | 0.2 mm |
| Perimeters | 10, so that the ring is only perimeters |
| Infill | 100 percent, concentric |
| Top and bottom fill | concentric |
| Nozzle | 220 to 230 C, or the value for your filament |
| Bed | 40 to 50 C |
| Speed | 15 to 25 mm/s, first layer 10 mm/s |
| Retraction | 0.5 to 1 mm with direct drive, off with a Bowden tube |
| Flow | 100 to 105 percent, with no gaps between lines |
| Fan | 30 to 50 percent |
| Supports, brim | off |

Print the ring solid. Do not use a low infill to make it softer:

- The ring wall is only 4.25 mm wide. A pattern such as gyroid needs more space
  to make a regular cell. In the ring, a low infill makes random gaps, and the
  stiffness changes from one print to the next.
- Under a constant load, thin infill walls creep and keep a permanent set much
  faster than solid TPU.
- The estimates in the console are for a solid ring.

For a softer ring, increase `tpu_h`. See [Tuning](#tuning).

CAUTION: TPU can bond too strongly to a smooth PEI sheet and tear its surface.
Put glue stick on a smooth sheet before you print. A textured sheet does not
need it.

The TPU ring needs near 4 g of TPU.

PLA+ and TPU creep under a constant load. Loosen the knob when you do not use
the tool.

CAUTION: Do not leave the tool in a hot car. PLA+ becomes soft near 60 C, and
the clamp load pushes the bearing seat into the plastic.

## Assembly

1. Put a nut into the hex pocket in the base of handle A.
2. Turn the rod down handle A and into that nut, until it is flush with the
   base.
3. Turn the jam nut up the rod. Tighten it against the first nut with a 19 mm
   socket.
4. Put the two nylon washers into the recess in the top of handle A.
5. Put the bearing down the bore of handle B, onto its seat.
6. Slide handle B down the rod, until its tip touches the washers.
7. Put the tube down the rod, onto the inner race of the bearing.
8. Put the spring onto the tube.
9. Put the steel ring onto the spring.
10. Put the plate onto the steel ring.
11. Put the TPU ring onto the plate.
12. Put the third nut into the hex socket in the top of the knob.
13. Lower the knob over the stack, so that the boss in the knob goes into the
    TPU ring.
14. Turn the knob down the rod until the spring starts to load.

## Tuning

- **Resistance**: turn the knob. Four turns give the light range, and near 1.1
  turns more give the heavy range.
- **Heavy range**: `tpu_h`. A taller TPU ring is softer, so the same torque
  needs more turns. A taller ring also makes the knob and the rod longer. Read
  the new rod length from the console. `tpu_stop` sets the stop. The model
  asserts if it is more than 30 percent of `tpu_h`.
- **Preload**: `tube_len`. A longer tube gives more preload. You can cut a
  longer tube later without a new print. If you use a shorter tube, print the
  knob again.
- **Range**: `spring_cut_len`. More coils give more travel at a lower rate.
- **Feel**: one washer instead of two grabs harder and wears faster.
- **Grip**: `handle_od`, `handle_len`, `flute_count`, `flute_depth`. See
  [Grip length](#grip-length).
- **Knob**: `knob_grip_d`, `knob_grip_h`, `knob_lobe_count`, `knob_lobe_depth`,
  `knob_neck`. See [Knob](#knob).
- **Jam nut**: `handle_a_nuts = 1` omits it. It adds 17 g at the base, which
  improves the balance.

The model asserts on parameter combinations that cannot be built. The render
then stops and gives the name of the assert.

## Limits

- Nothing must touch the bearing inner race from below. The load goes through
  the balls. The model asserts this.
- The torque values assume nylon on nylon at mu 0.2, and solid TPU 95A at
  25 MPa. Adjust by feel.
- The bearing sits on the thread crests of the rod. If you can make one, a
  smooth 12 mm section below the bearing is better.
- Do not use the tool as a lever.
