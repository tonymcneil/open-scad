// Tapered lamp shade for spiral vase mode printing, with surface patterns.
//
// The model is a solid body. Slice it in spiral vase mode with 0 bottom
// layers: the slicer prints one wall along the outer surface and leaves the
// top and bottom open. The inside of that wall sits on the frame diameters,
// so the shade slides down over an existing lamp shade frame.
//
// A pattern only moves the surface outward, so the wall never cuts into the
// frame. The pattern fades out at the top and bottom edges, so both edges are
// round. The plain band at the bottom edge is for the glue joint.
//
// Change any parameter below, in the OpenSCAD Customizer, or from the
// command line with -D, for example:
//
//   openscad -o lamp_shade.stl lamp_shade.scad
//   openscad -D 'pattern="drape"' -D seed=7 -o drape.stl lamp_shade.scad
//   openscad -D bottom_diameter=200 -D height=250 -o tall.stl lamp_shade.scad

/* [Size] */

// Diameter at the bottom edge (mm)
bottom_diameter = 180;

// Diameter at the top edge (mm)
top_diameter = 155;

// Vertical height from the bottom edge to the top edge (mm)
height = 220;

// Which surface the diameters measure. "inner" makes the inside of the printed wall match a frame of these diameters.
diameter_reference = "inner"; // [inner, outer]

// Extra gap between the frame and the inside of the wall, per side (mm). Used only when diameter_reference is "inner".
fit_clearance = 0; // [0:0.1:2]

/* [Wall] */

// Line width of the vase mode wall in your slicer (mm). The outer surface sits this far outside the frame.
wall_thickness = 0.4; // [0.2:0.05:1.2]

/* [Pattern] */

// Surface pattern. See README.md for a description of each one.
pattern = "ripples"; // [none, ripples, drape, twist, quilted]

// Depth of the pattern, measured outward from the plain shade (mm)
amplitude = 3; // [0:0.5:10]

// Natural variation. 0 gives a regular pattern. Higher values make the pattern wander and change depth.
randomness = 0.5; // [0:0.05:1]

// Change it to get a different random variation
seed = 1; // [0:1:999]

// Number of folds, ribs or bumps around the shade (drape, twist, quilted)
around_count = 16; // [3:1:60]

// Vertical distance from one crest to the next (ripples, quilted) (mm)
wave_length = 30; // [10:1:100]

// Rotation of the ribs from the bottom edge to the top edge (twist) (degrees)
twist = 90; // [-360:5:360]

// Height of the plain band at the bottom edge, for the glue joint (mm)
plain_bottom = 8; // [0:1:50]

// Height of the plain band at the top edge (mm)
plain_top = 0; // [0:1:50]

// Height over which the pattern fades in from each plain band (mm)
blend_length = 20; // [1:1:80]

/* [Quality] */

// Number of segments around the circumference. Higher values give a smoother surface.
facets = 360; // [64:8:1024]

// Vertical distance between mesh rows (mm). Smaller values give a smoother pattern and a larger file.
row_step = 2; // [0.5:0.5:10]

// The console gives a warning if the wall leans more than this from vertical (degrees)
max_overhang = 35; // [10:1:60]

/* [Hidden] */

// Radius of the outer surface of the plain shade at the bottom (b) and top (t).
base_r_b = diameter_reference == "inner"
         ? bottom_diameter / 2 + fit_clearance + wall_thickness
         : bottom_diameter / 2;
base_r_t = diameter_reference == "inner"
         ? top_diameter / 2 + fit_clearance + wall_thickness
         : top_diameter / 2;

assert(diameter_reference == "inner" || diameter_reference == "outer",
       "diameter_reference must be \"inner\" or \"outer\"");
assert(len([for (p = ["none", "ripples", "drape", "twist", "quilted"]) if (p == pattern) p]) == 1,
       "pattern must be none, ripples, drape, twist or quilted");
assert(wall_thickness > 0, "wall_thickness must be greater than 0");
assert(height > 0, "height must be greater than 0");
assert(base_r_b - wall_thickness > 0 && base_r_t - wall_thickness > 0,
       "diameters are too small for this wall thickness");
assert(amplitude >= 0, "amplitude must be 0 or more");
assert(randomness >= 0 && randomness <= 1, "randomness must be from 0 to 1");
assert(wave_length > 0 && blend_length > 0 && row_step > 0, "lengths must be greater than 0");
assert(facets >= 3, "facets must be 3 or more");
assert(pattern == "none" || plain_bottom + plain_top + 2 * blend_length <= height,
       "plain bands and blends are taller than the shade");

// Smooth step from 0 to 1 as x goes from 0 to 1.
function smoothstep(x) = x <= 0 ? 0 : x >= 1 ? 1 : x * x * (3 - 2 * x);

// 0 in the plain bands, 1 in the patterned middle, smooth between.
function envelope(z) =
    smoothstep((z - plain_bottom) / blend_length) *
    smoothstep((height - plain_top - z) / blend_length);

function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);

// Slow random waves for the natural variation. Each term is
// [waves around (whole number, so the surface closes), vertical wavelength, phase].
noise_count = 4;
function noise_terms(s) =
    let (r = rands(0, 1, 4 * noise_count, s))
    [for (k = [0 : noise_count - 1]) [
        1 + floor(r[4 * k] * 3),
        (r[4 * k + 1] < 0.5 ? -1 : 1) * height * (0.5 + r[4 * k + 2]),
        360 * r[4 * k + 3]
    ]];

// Smooth noise from -1 to 1 at angle a (degrees) and height z (mm).
function wobble(terms, a, z) =
    sin(180 * sum([for (t = terms) sin(t[0] * a + 360 * z / t[1] + t[2])]) / len(terms));

wander_terms = noise_terms(seed);
depth_terms = noise_terms(seed + 1000);

// The pattern shape, from -1 to 1.
function shape(a, z) =
    let (wander = 180 * randomness * wobble(wander_terms, a, z))
    pattern == "ripples" ? sin(360 * z / wave_length + wander)
  : pattern == "drape"   ? sin(around_count * a + wander)
  : pattern == "twist"   ? sin(around_count * (a + twist * z / height) + wander)
  : pattern == "quilted" ? sin(around_count * a + wander) * sin(360 * z / wave_length + wander)
  : 0;

// Lowers the pattern depth in some areas, from 1 - randomness to 1.
function depth_factor(a, z) = 1 - randomness * (1 + wobble(depth_terms, a, z)) / 2;

// Outward offset of the surface from the plain shade, from 0 to amplitude.
function offset(a, z) =
    pattern == "none" ? 0
  : amplitude * envelope(z) * depth_factor(a, z) * (1 + shape(a, z)) / 2;

function base_r(z) = base_r_b + (base_r_t - base_r_b) * z / height;

rows = pattern == "none" ? 1 : ceil(height / row_step);
dz = height / rows;

// Outer surface radius at each mesh row (k) and segment (i).
radii = [for (k = [0 : rows]) let (z = k * dz)
            [for (i = [0 : facets - 1]) base_r(z) + offset(360 * i / facets, z)]];

// In vase mode each layer must sit on the layer below, so check how far the
// wall leans from vertical in or out between rows.
steepest = max([for (k = [0 : rows - 1], i = [0 : facets - 1])
                    abs(radii[k + 1][i] - radii[k][i])]) / dz;
overhang = atan(steepest);
widest = max([for (row = radii) max(row)]);

echo(str("Inner diameter at the edges: bottom ", 2 * (base_r_b - wall_thickness),
         " mm, top ", 2 * (base_r_t - wall_thickness), " mm"));
echo(str("Largest outer diameter ", 2 * widest, " mm, height ", height, " mm"));
echo(str("Pattern ", pattern, ", steepest wall ", round(overhang * 10) / 10, " degrees from vertical"));
if (overhang > max_overhang)
    echo(str("WARNING: the wall leans ", round(overhang), " degrees, more than ", max_overhang,
             ". Decrease amplitude or randomness, or increase wave_length."));

module lamp_shade() {
    function idx(k, i) = k * facets + i % facets;

    points = [for (k = [0 : rows], i = [0 : facets - 1])
                  let (a = 360 * i / facets)
                  [radii[k][i] * cos(a), radii[k][i] * sin(a), k * dz]];

    faces = concat(
        [[for (i = [0 : facets - 1]) idx(0, i)]],
        [[for (i = [facets - 1 : -1 : 0]) idx(rows, i)]],
        [for (k = [0 : rows - 1], i = [0 : facets - 1]) each [
            [idx(k, i), idx(k + 1, i), idx(k + 1, i + 1)],
            [idx(k, i), idx(k + 1, i + 1), idx(k, i + 1)]
        ]]
    );

    polyhedron(points = points, faces = faces, convexity = 10);
}

lamp_shade();
