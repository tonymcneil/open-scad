# Cylindrical wrist strength trainer

<img src="wrist_trainer.png" alt="Wrist trainer assembly and cutaway" width="300">

Left: the assembly. Right: a cutaway that shows the rod, the spring, the
bearing and the nuts.

A parametric OpenSCAD model. Two coaxial handles turn against each other. Two
nylon washers between them make the resistance. A knob on an M12 rod compresses
a spring, and the spring sets the clamp force.

To use the model:

1. Open `wrist_trainer.scad`.
2. Set `part` to `assembly`, `handle_a`, `handle_b`, `knob`, `print`, or
   `testfit`.
3. To see a half section, set `cutaway = true`.
4. To move the knob from loose to spring solid, set `adjust` from 0 to 1.

Each render writes the cut list to the console.

## How it works

The rod carries the load in tension. The load path is a closed loop:

```
knob -> spring -> tube -> bearing inner race -> balls -> outer race
     -> handle B -> nylon washers -> handle A -> captive nut -> rod -> knob
```

The bearing takes the clamp load, so only the nylon faces slide. Turn the knob
to increase the clamp force and the resistance.

## Parts

| Item | Size | Qty |
| --- | --- | --- |
| Threaded rod | M12 | 1 |
| Hex nut | M12, 19 AF x 10 | 3 |
| Deep groove bearing | 32 x 12 x 10, rubber sealed | 1 |
| Steel tube | 16 OD x 13 ID | 1 |
| Nylon washer | 27.5 x 13.5 x 2.5 | 2 |
| Compression spring | 16 OD x 12 ID x 2 wire, 3 pitch | 1 |
| Printed handle A, handle B, knob | | 1 each |

Use a nyloc nut in the knob, or the setting can change in use. The design uses
one bearing. The second bearing is a spare.

## Cut list

Read the current values from the console. With the default parameters:

- M12 rod: **218 mm**
- 16 mm tube: **10 mm**
- Spring: **21 mm**, 7 coils, from the 76 mm stock
- Overall length: **228.3 mm**
- Handle A 40 x 100, handle B 40 x 100, knob 31.7 x 42.3

Cut the rod last, after you print and measure the handles.

## Resistance

The maximum torque with this spring is near **0.13 Nm**. The rod passes through
the spring, so the wire can be only 1.9 mm thick. A different cut length does
not change this limit. Spring solid is the end of the range.

For more torque, set `target_torque`. The console then gives the spring rate
and the OD you need. A 1.5 Nm build needs near 100 N/mm at 20.5 mm OD, and a
hardened washer between the spring and the bearing.

## Print

For a 0.4 mm nozzle and PLA+.

### Export

```sh
for p in handle_a handle_b knob; do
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

`part = "print"` arranges the three parts. No part needs support.

| Part | On the bed |
| --- | --- |
| Handle A | base down, counterbore up |
| Handle B | spigot down, bore up |
| Knob | top face down, spring pocket up |

CAUTION: Do not print a part on its side. Every bore then needs support, and
the 32.1 mm bore prints oval.

Use a brim for the knob. Its first layer is only a ring.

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

The set needs near 150 g of filament: handle A 70 g, handle B 64 g, knob 16 g.

PLA+ creeps under a constant load. Loosen the knob when you do not use the
tool.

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
9. Put the third nut into the hex socket in the top of the knob.
10. Turn the knob down the rod until the spring starts to load.

## Tuning

- **Resistance**: turn the knob. Four turns give the full travel.
- **Preload**: `tube_len`. A longer tube gives more preload. You can cut a
  longer tube later without a new print. If you use a shorter tube, print the
  knob again.
- **Range**: `spring_cut_len`. More coils give more travel at a lower rate.
- **Feel**: one washer instead of two grabs harder and wears faster.
- **Grip**: `handle_od`, `handle_a_len`, `handle_b_len`, `flute_count`,
  `flute_depth`.
- **Jam nut**: `handle_a_nuts = 1` omits it. It adds 17 g at the base, which
  improves the balance.

The model asserts on parameter combinations that cannot be built. The render
then stops and gives the name of the assert.

## Limits

- Nothing must touch the bearing inner race from below. The load goes through
  the balls. The model asserts this.
- The torque values assume nylon on nylon at mu 0.2. Adjust by feel.
- The bearing sits on the thread crests of the rod. If you can make one, a
  smooth 12 mm section below the bearing is better.
- Do not use the tool as a lever.
