# Lamp shade

<img src="lamp_shade.png" alt="Lamp shade with the default corrugated pattern" width="320">

The default shade, with the `corrugated` pattern.

A tapered, open tube lamp shade for spiral vase mode printing, with optional surface patterns. The shade slides down over a lamp shade frame. You then glue it to the metal ring of the frame.

The model is a solid body. In spiral vase mode, the slicer prints one wall along the outer surface. The inside of that wall is equal to the frame diameters.

The default dimensions are:

| Parameter | Value |
| --- | --- |
| Bottom diameter (inner) | 180 mm |
| Top diameter (inner) | 155 mm |
| Height (vertical) | 220 mm |
| Wall thickness | 0.4 mm |

## Files

- `lamp_shade.scad`: the parametric model.
- `lamp_shade.png`: the picture at the top of this README.

The repository does not keep STL files. Make them with the commands below.

## Make an STL

```sh
openscad -o lamp_shade.stl lamp_shade.scad
```

To change a parameter, use `-D`:

```sh
openscad -D 'pattern="drape"' -D seed=7 -o drape.stl lamp_shade.scad
openscad -D bottom_diameter=200 -D top_diameter=170 -D height=250 -o custom.stl lamp_shade.scad
```

You can also open `lamp_shade.scad` in OpenSCAD and use the Customizer panel (Window > Customizer). Press F6 before you export.

Each render writes these values to the console:

- The inner diameters at the top and bottom edges.
- The largest outer diameter.
- The steepest angle of the wall from vertical. If this angle is more than `max_overhang`, the console also gives a warning.

## Patterns

A pattern moves the surface outward from the plain shade, by 0 to `amplitude` (`corrugated`: by 0 to 2 × `corrugation_height`). It never moves the surface inward, so the wall does not touch the frame between the rings. The pattern fades out at the top and bottom edges, so both edges are round. At the bottom edge there is a plain band. Glue this band to the frame ring.

| `pattern` | Description | Parameters that apply |
| --- | --- | --- |
| `none` | Plain smooth cone. | |
| `ripples` | Horizontal waves, one above the other, from the bottom to the top. | `wave_length` |
| `drape` | Vertical folds, as in hanging fabric. | `around_count` |
| `twist` | Ribs that turn around the shade from the bottom to the top. | `around_count`, `twist` |
| `quilted` | A diamond pattern of bumps and dimples. | `around_count`, `wave_length` |
| `corrugated` | Small vertical waves near each other, with a slight spiral from the bottom to the top. Each crest and each trough has a random size. This is the default. | `corrugation_height`, `corrugation_spacing`, `corrugation_twist` |

These parameters apply to all patterns:

| Parameter | Default | Description |
| --- | --- | --- |
| `amplitude` | `3` | Depth of the pattern, in mm. Not for `corrugated`. |
| `randomness` | `0.5` | Natural variation, from 0 to 1. With 0, the pattern is regular. With a higher value, the pattern moves up, down and around, and its depth changes. For `corrugated`, each crest and each trough also gets a random size, from (1 - `randomness`) × `corrugation_height` to `corrugation_height`. |
| `seed` | `1` | Number for the random variation. Each number gives a different shade. The same number always gives the same shade. |
| `plain_bottom` | `8` | Height of the plain band at the bottom edge, in mm. |
| `plain_top` | `0` | Height of the plain band at the top edge, in mm. |
| `blend_length` | `20` | Height in which the pattern fades in from each plain band, in mm. |

To get a different variation of the same pattern, change only `seed`.

### Corrugated pattern

| Parameter | Default | Description |
| --- | --- | --- |
| `corrugation_height` | `2` | Largest height of a crest above the middle of the waves, and largest depth of a trough below it, in mm. |
| `corrugation_spacing` | `5` | Distance from one crest to the next, around the shade at half height, in mm. |
| `corrugation_twist` | `30` | Rotation of the crests from the bottom edge to the top edge, in degrees. A negative value turns the crests in the opposite direction. |

The middle of the waves is `corrugation_height` outside the plain shade. Thus the deepest trough touches the plain shade, and the highest crest is 2 × `corrugation_height` outside it. With the default values, the surface goes from 2 mm above to 2 mm below the middle of the waves.

A whole number of waves goes around the shade, so the distance from crest to crest is a little larger at the bottom and smaller at the top. The console shows the number of waves and the distance at each edge. With the default values, there are 106 waves, 5.4 mm apart at the bottom and 4.6 mm apart at the top.

Each crest and each trough has its own random size. The size also changes slowly along the length of the crest.

## Other parameters

| Parameter | Default | Description |
| --- | --- | --- |
| `bottom_diameter` | `180` | Diameter at the bottom edge, in mm. |
| `top_diameter` | `155` | Diameter at the top edge, in mm. |
| `height` | `220` | Vertical height from the bottom edge to the top edge, in mm. |
| `diameter_reference` | `"inner"` | The surface that the diameters measure. With `"inner"`, the inside of the printed wall is equal to the frame diameters. With `"outer"`, the plain outer surface is equal to the diameters. |
| `fit_clearance` | `0` | Gap between the frame and the inside of the wall, per side, in mm. Only for `"inner"`. |
| `wall_thickness` | `0.4` | Line width of the vase mode wall in your slicer, in mm. |
| `around_count` | `16` | Number of folds, ribs or bumps around the shade. |
| `wave_length` | `30` | Vertical distance from one crest to the next, in mm. |
| `twist` | `90` | Rotation of the ribs from the bottom edge to the top edge, in degrees. |
| `facets` | `360` | Number of segments around the circumference. For `corrugated`, the number of segments is a multiple of the number of waves, and is not less than `facets`. |
| `segments_per_wave` | `12` | Smallest number of segments in each wave, for `corrugated`. A larger value gives smoother crests and a larger file. |
| `row_step` | `2` | Vertical distance between mesh rows, in mm. A smaller value gives a smoother pattern and a larger file. |
| `max_overhang` | `35` | Wall angle from vertical, in degrees, above which the console gives a warning. |

## Slicer settings

| Setting | Value |
| --- | --- |
| Spiral vase mode | On ("Spiral vase" in PrusaSlicer, "Spiralize Outer Contour" in Cura) |
| Bottom layers | 0. The shade has no bottom. |
| Wall (external perimeter) line width | Equal to `wall_thickness` |
| Elephant foot compensation | 0. If you do not set it to 0, the first layer is smaller than the frame. |
| Brim | Outer brim only, for bed adhesion. Remove it after the print. |
| Supports | Off |

If you use a different line width, set `wall_thickness` to the same value and make the STL again. The inside of the wall then stays equal to the frame diameters.

CAUTION: Do not scale the model in the slicer. Scaling changes the inner diameters, and the shade then does not fit the frame.

## Limits

- In vase mode, each layer must sit on the layer below. Keep the steepest wall angle below 35 degrees. A larger `amplitude` or `randomness`, or a shorter `wave_length`, makes the wall steeper. For `corrugated`, a larger `corrugation_twist` or `corrugation_height`, or a smaller `corrugation_spacing`, makes the wall steeper.
- With the `corrugated` pattern, the wall in each layer is approximately 1.5 to 2 times as long as a plain wall. Thus the print takes longer.
- The top and bottom edges must be flat. Vase mode cannot print a wavy edge.
