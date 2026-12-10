// Cylindrical wrist strength trainer, parametric.
//
// Two coaxial handles are twisted against each other. Resistance comes from a
// pair of nylon washers squeezed face to face at the seam. The knob walks a
// captive nut along an M12 rod, compressing the spring and then a TPU ring,
// which sets the clamp force:
//
//   knob -> TPU ring -> plate -> steel ring -> spring -> tube -> bearing inner race
//        -> balls -> outer race -> handle B -> nylon washers -> handle A
//        -> captive nut -> rod -> knob
//
// The steel spring covers only the light end of the range: it is solid at
// about 0.14 Nm. Above that the TPU ring is the spring. It is much stiffer and
// has a hard stop, so the heavy settings stay springy instead of rigid.
//
// The bearings sit in a pocket open at the top face of handle B, so they drop
// in from outside and both handles stay solid slugs. The bearing carries the
// clamp load as well as the radial load, so the only sliding faces under load
// are the nylon ones.
//
// Each captive nut is pulled against its pocket, so it has to go in from the
// face the load does not come from: handle A's nut loads upwards and enters
// from the base, the knob's nut loads downwards and enters from the top.
// Both end up visible and captured, which is why neither part needs a side
// slot cut through a loaded wall.
//
// All dimensions in mm.

/* [View] */
part = "assembly";      // [assembly, handle_a, handle_b, knob, plate, tpu_ring, print, testfit]
show_hardware = true;
cutaway = false;        // half section
adjust = 0;             // 0 = spring free, 1 = spring solid, 2 = TPU ring at its stop

// The next three groups are the hardware as supplied and measured. Change them
// only if the part itself changes. One bearing is used; a second is not fitted.
/* [Bearing] */
bearing_od = 32;        // rubber sealed precision bearing, 32 x 12 x 10
bearing_id = 12;
bearing_w = 10;
bearing_wall = 2.5;     // race ring wall, sets which race the shoulder touches
seal_clearance = 1;     // keeps the printed seat off the rubber seal

/* [Rod, tube, spring] */
rod_d = 12;             // M12 threaded rod
rod_pitch = 1.75;       // M12 coarse, used to quote adjustment in turns
tube_od = 16;           // steel tube, 1.5 wall. Cut to length as the preload shim
tube_id = 13;
tube_len = 10;          // longer = more preload at the same knob position
spring_od = 16;
spring_id = 12;
spring_wire_d = 2;
spring_pitch = 3;
spring_stock_len = 76;  // length as bought, the cut comes out of this
spring_cut_len = 21;    // what to cut from it
spring_hand = 1;        // 1 = right hand wound, -1 = left hand
spring_G = 79300;       // N/mm2, music wire, for the force estimate only
spring_ends = 1;        // coils lost to the ends. 1 for a plain cut end

/* [Clutch and nuts] */
washer_od = 27.5;       // nylon washers, 27.5 x 13.5 x 2.5
washer_id = 13.5;
washer_t = 2.5;
washer_count = 2;
washer_lip = 1;         // recess depth in each handle, must be under washer_t
clutch_mu = 0.2;        // nylon on nylon, estimate only
target_torque = 1.5;    // Nm you want at the top of the range, see the echo
hex_af = 19;            // M12 nut across flats
hex_h = 10;             // M12 nut height
handle_a_nuts = 2;      // 2 puts a jam nut under the captive one, see README
socket_bore = 26;       // counterbore that lets a 19 mm socket reach the jam nut

/* [Handles] */
handle_od = 40;
// Grip length: the full width part of a handle, from its outer end to where it
// narrows at the seam or at the knob. Both handles follow it.
handle_len = 100;
handle_a_len = 0;       // 0 = handle_len. Set it to give handle A its own grip length
handle_b_len = 0;       // 0 = handle_len. Set it to give handle B its own grip length
spigot_engage = 12;     // how deep handle B reaches into handle A
seam_gap = 2;           // visible gap between the two handles
flute_count = 12;
flute_depth = 1.2;

/* [Knob] */
knob_floor_t = 3;
knob_clearance = 5;     // gap left over the bearing at the tightest setting
plunger_engage = 5;     // plunger still in the bore at the loosest setting
knob_grip_d = 52;       // lobed grip, wider than the handles for leverage
knob_grip_h = 10;       // least height of the lobed grip
knob_lobe_count = 6;
knob_lobe_depth = 5;    // depth of the scallops between the lobes
knob_neck = 4;          // neck left above handle B at the tightest setting

/* [TPU ring] */
// The ring sits in the knob, over a printed plate and a steel ring cut from the
// 16 mm tube. Print the ring in TPU 95A and the plate in the handle filament.
tpu_h = 10;             // free height of the TPU ring. Taller is softer
tpu_stop = 2;           // squeeze at which the plate meets the stop
tpu_gap = 0.75;         // room each side for the ring to bulge as it squeezes
tpu_e = 25;             // MPa, solid printed TPU 95A in compression, estimate only
plate_t = 4;            // spreads the load from the steel ring over the TPU ring
ring_t = 3;             // steel ring, cut from the 16 mm tube

/* [Fit] */
slide_fit = 0.4;        // printed bore over a clearance part
press_fit = 0.1;        // printed bore over a pressed part
nut_fit = 0.3;
spigot_fit = 0.5;       // handle B spigot in handle A, a cover not a bearing

/* [Quality] */
$fa = 2;
$fs = 0.5;

// ------------------------------------------------------------ derived: hardware
rod_hole       = rod_d + slide_fit;
race_inner_od  = bearing_id + 2 * bearing_wall;
race_outer_id  = bearing_od - 2 * bearing_wall;
// As far in as the seal allows, so the seat carries as much of the outer race
// face as it can. It must never reach the inner race: that would bypass the
// balls and clamp the bearing solid.
shoulder_d     = race_outer_id + seal_clearance;
bearing_seat_d = bearing_od + press_fit;

spring_coils     = floor(spring_cut_len / spring_pitch);
spring_solid_len = spring_coils * spring_wire_d;
spring_travel    = spring_cut_len - spring_solid_len;
spring_mean_d    = spring_od - spring_wire_d;
spring_active    = max(1, spring_coils - spring_ends);
spring_rate      = spring_G * pow(spring_wire_d, 4)
                   / (8 * pow(spring_mean_d, 3) * spring_active);
spring_max_f     = spring_rate * spring_travel;
// Independent of how long the spring is cut: rate rises as travel falls.
spring_ceiling   = spring_G * pow(spring_wire_d, 4) * (spring_pitch - spring_wire_d)
                   / (8 * pow(spring_mean_d, 3));

washer_pocket_d = washer_od + slide_fit;
washer_stack    = washer_count * washer_t;
clutch_r        = 2 / 3 * (pow(washer_od / 2, 3) - pow(washer_id / 2, 3))
                        / (pow(washer_od / 2, 2) - pow(washer_id / 2, 2));
clutch_torque   = clutch_mu * spring_max_f * clutch_r / 1000;
target_force    = target_torque * 1000 / (clutch_mu * clutch_r);

// ------------------------------------------------------------ derived: grips
a_grip = handle_a_len > 0 ? handle_a_len : handle_len;
b_grip = handle_b_len > 0 ? handle_b_len : handle_len;

// ------------------------------------------------------------ derived: handle A
// Handle A is full width from its base to the seam, so all of it is grip.
a_len         = a_grip;
spigot_od     = handle_od - 6.6;
counterbore_d = spigot_od + spigot_fit;
a_jam_h       = handle_a_nuts > 1 ? hex_h + 1 : 0;   // room to run the jam nut up
a_nut_bot     = a_jam_h;
a_nut_top     = a_nut_bot + hex_h + nut_fit;      // pocket ceiling, takes the pull
a_clutch_z    = a_len - spigot_engage;
a_recess_z    = a_clutch_z - washer_lip;

// ------------------------------------------------------------ derived: handle B
b_z          = a_recess_z + washer_stack - washer_lip;   // handle B tip face
spigot_len   = a_len + seam_gap - b_z;
b_flare_h    = 1.5 * (handle_od - spigot_od) / 2; // steepest point is 45 degrees
// The spigot and the flare sit in the seam, so the grip starts above them.
b_grip_z     = spigot_len + b_flare_h;
b_len        = b_grip_z + b_grip;
// One bore does both jobs: the bearing drops through it to its seat, and the
// knob plunges into what is left above. That is what hides the spring.
b_bore_above = spring_travel + tpu_stop + knob_clearance + plunger_engage;
b_bore_h     = bearing_w + b_bore_above;
b_bearing_z  = b_len - b_bore_h;                  // outer race shoulder
b_cone_h    = (shoulder_d - rod_hole) / 2;        // 45 degrees, self supporting
b_cone_bot  = b_bearing_z - b_cone_h;
// Wall left between a flute floor and the bearing bore. The ring above the
// shoulder carries no clamp load, so this only has to survive grip torque.
b_ring_wall = (handle_od - bearing_seat_d) / 2 - flute_depth;

// ------------------------------------------------------------ derived: assembly
b_top_z       = b_z + b_len;
bearing_bot_z = b_z + b_bearing_z;
tube_bot_z    = bearing_bot_z + bearing_w;        // sits on the inner race
spring_bot_z  = tube_bot_z + tube_len;
spring_top_free = spring_bot_z + spring_cut_len;

// ------------------------------------------------------------ derived: knob
// Full travel is the spring to solid and then the TPU ring to its stop. The
// stack in the knob is sized to leave knob_clearance over the bearing there.
full_travel   = spring_travel + tpu_stop;
knob_od       = bearing_seat_d - slide_fit;       // plunger, and the neck above it
// One plain bore from the plunger end to the ceiling, so nothing in it
// overhangs when the knob prints top face down. It leaves a 2.1 mm plunger wall.
knob_bore_d   = knob_od - 4.2;
// Spring top at the tightest setting, in knob coordinates. The steel ring,
// plate and TPU ring stack on it up to the ceiling of the bore.
knob_seat_z   = tube_len + spring_solid_len - knob_clearance - tpu_stop;
knob_ceil_z   = knob_seat_z + ring_t + plate_t + tpu_h;
knob_nut_z    = knob_ceil_z + knob_floor_t;
knob_void_h   = full_travel + 3;                  // rod runs up past the nut
knob_insert   = full_travel + plunger_engage;     // deepest the plunger ever goes

// A boss hangs from the ceiling inside the TPU ring. It centres the ring, keeps
// it off the rod thread, and stops the plate once the ring is squeezed by
// tpu_stop. Past that point the stack is rigid again.
boss_od  = rod_hole + 3.6;
boss_h   = tpu_h - tpu_stop;
tpu_id   = boss_od + 2 * tpu_gap;
tpu_od   = knob_bore_d - 2 * tpu_gap;
plate_od = knob_bore_d - 1;                       // printed part in a printed bore
plate_id = rod_d + 1;
tpu_area = PI / 4 * (pow(tpu_od, 2) - pow(tpu_id, 2));
tpu_rate = tpu_e * tpu_area / tpu_h;              // N/mm, estimate only
stop_force  = tpu_rate * tpu_stop;
stop_torque = clutch_mu * stop_force * clutch_r / 1000;
// Above handle B the knob keeps the plunger width as a neck, then flares out to
// the lobed grip. The neck is measured at the tightest setting, so the grip
// never comes nearer the hand on handle B than that.
knob_flare_z  = knob_insert + knob_neck;
knob_flare_h  = 1.5 * (knob_grip_d - knob_od) / 2;   // steepest point is 45 degrees
knob_grip_z   = knob_flare_z + knob_flare_h;
knob_len      = max(knob_nut_z + hex_h + nut_fit + knob_void_h,
                    knob_grip_z + knob_grip_h);
// Scallops take half the rim, the lobes the other half.
knob_scallop_r = (pow(PI * knob_grip_d / knob_lobe_count / 4, 2) + pow(knob_lobe_depth, 2))
                 / (2 * knob_lobe_depth);

knob_z0        = spring_top_free - knob_seat_z;     // loosest
spring_comp    = min(max(adjust, 0), 1) * spring_travel;
tpu_comp       = min(max(adjust - 1, 0), 1) * tpu_stop;
spring_len_now = spring_cut_len - spring_comp;
tpu_h_now      = tpu_h - tpu_comp;
knob_z         = knob_z0 - spring_comp - tpu_comp;
ring_bot_z     = spring_bot_z + spring_len_now;
plate_bot_z    = ring_bot_z + ring_t;
tpu_bot_z      = plate_bot_z + plate_t;

rod_bottom = 0;                                   // flush with handle A's base
rod_len    = knob_z0 + knob_nut_z + hex_h - rod_bottom;
overall    = knob_z + knob_len;

// These are the ones that silently produce an unbuildable print if a parameter
// is pushed too far, so fail loudly instead.
assert(washer_lip < washer_t, "washer_lip must be less than washer_t");
assert(spring_cut_len <= spring_stock_len, "spring cut is longer than the stock");
assert(knob_bore_d > tube_od + 2, "knob bore must clear the tube");
assert(b_cone_bot > washer_lip + 2, "handle B too short for the bearing pocket");
assert(spigot_len > seam_gap, "handle B spigot does not reach into handle A");
assert(knob_void_h > full_travel + 2, "knob void must clear the rod at the tightest setting");
assert(knob_clearance > 0, "knob plunger must stay clear of the bearing");
assert(knob_seat_z >= 3, "spring pocket too shallow: raise tube_len");
assert(shoulder_d > race_inner_od, "seat must clear the inner race or it clamps the balls");
assert(shoulder_d < bearing_od, "seat must land on the outer race");
assert(b_ring_wall >= 2, "handle B wall too thin: reduce flute_depth or raise handle_od");
assert(knob_grip_d - 2 * knob_lobe_depth > knob_od + 4,
       "knob lobes too deep: they reach the neck");
assert(knob_neck >= 0, "knob grip would sit on handle B");
assert(tpu_stop <= 0.3 * tpu_h, "TPU ring squeezed too far: lower tpu_stop or raise tpu_h");
assert(tpu_od - tpu_id >= 6, "TPU ring wall too thin");
assert(boss_h >= 2, "TPU stop boss too short");

// ------------------------------------------------------------ helpers
function r2(x) = round(x * 100) / 100;

module hex_prism(af, h) {
    cylinder(d = af / cos(30), h = h, $fn = 6);
}

// Chamfer each end independently. An end that meets another surface takes 0,
// so the two do not leave a step where they join.
module chamfered_cyl(d, h, c1 = 1, c2 = 1) {
    hull() {
        cylinder(d = d - 2 * c1, h = 0.01);
        translate([0, 0, c1]) cylinder(d = d, h = h - c1 - c2);
        translate([0, 0, h - 0.01]) cylinder(d = d - 2 * c2, h = 0.01);
    }
}

// Blends one diameter into another with a smoothstep profile. Its slope is zero
// at both ends, so it leaves each cylinder tangentially with no visible break,
// and peaks at 45 degrees in the middle so it still prints unsupported.
function flare_r(d1, d2, t) = (d1 + (d2 - d1) * t * t * (3 - 2 * t)) / 2;
module smooth_flare(d1, d2, h, steps = 48) {
    rotate_extrude() polygon(concat(
        [[0, 0]],
        [for (i = [0 : steps]) [flare_r(d1, d2, i / steps), h * i / steps]],
        [[0, h]]));
}

module flutes(z0, z1, r_out, n, depth) {
    cutter_r = depth * 2;
    for (i = [0 : n - 1])
        rotate([0, 0, i * 360 / n])
            translate([r_out + cutter_r - depth, 0, z0])
                cylinder(r = cutter_r, h = z1 - z0);
}

// ------------------------------------------------------------ printed parts

// Drive handle. Nut enters from the base and is pulled up onto the pocket
// ceiling, so everything above it is a solid column in compression.
module handle_a() {
    difference() {
        chamfered_cyl(handle_od, a_len);

        flutes(8, a_clutch_z - 2, handle_od / 2, flute_count, flute_depth);

        // jam nut sits in a plain bore so it can be turned up against the
        // captive one, which the hex pocket holds still
        if (handle_a_nuts > 1)
            translate([0, 0, -0.01]) cylinder(d = socket_bore, h = a_jam_h + 0.01);
        translate([0, 0, a_nut_bot]) hex_prism(hex_af + nut_fit, hex_h + nut_fit);
        translate([0, 0, a_nut_bot - 0.01])
            cylinder(d1 = hex_af + nut_fit + 2, d2 = hex_af + nut_fit, h = 1);

        translate([0, 0, a_nut_top - 0.01])
            cylinder(d = rod_hole, h = a_recess_z - a_nut_top + 0.02);

        translate([0, 0, a_recess_z]) cylinder(d = washer_pocket_d, h = washer_lip + 0.01);
        translate([0, 0, a_clutch_z]) cylinder(d = counterbore_d, h = spigot_engage + 1);
        translate([0, 0, a_len - 1])
            cylinder(d1 = counterbore_d, d2 = counterbore_d + 2, h = 1.01);
    }
}

// Rotating handle. Bearing pocket is open at the top face so the bearings drop
// straight in, which is what lets the rest of the part stay solid.
module handle_b() {
    difference() {
        union() {
            chamfered_cyl(spigot_od, spigot_len, 0.8, 0);
            // flare clears handle A's rim before it reaches full width, so the
            // part prints spigot down with no overhang anywhere
            translate([0, 0, spigot_len])
                smooth_flare(spigot_od, handle_od, b_flare_h);
            translate([0, 0, b_grip_z])
                chamfered_cyl(handle_od, b_grip, 0, 1);
        }

        // runs past the bearing shoulder to the top face: everything above the
        // shoulder is an unloaded sleeve around the knob
        flutes(b_grip_z + 2, b_len - 3, handle_od / 2, flute_count, flute_depth);

        translate([0, 0, -0.01]) cylinder(d = washer_pocket_d, h = washer_lip + 0.01);
        translate([0, 0, washer_lip - 0.01])
            cylinder(d = rod_hole, h = b_cone_bot - washer_lip + 0.02);
        translate([0, 0, b_cone_bot])
            cylinder(d1 = rod_hole, d2 = shoulder_d, h = b_cone_h);
        translate([0, 0, b_bearing_z]) cylinder(d = bearing_seat_d, h = b_bore_h + 1);
        translate([0, 0, b_len - 0.8])
            cylinder(d1 = bearing_seat_d, d2 = bearing_seat_d + 1.6, h = 0.81);
    }
}

// Lobed grip outline, turned half a lobe so that the section plane runs
// through a lobe and the section shows the full width of the grip.
module knob_lobes_2d() {
    round_r = 2;                                  // softens each lobe edge
    offset(r = round_r) offset(delta = -round_r) difference() {
        circle(d = knob_grip_d);
        for (i = [0 : knob_lobe_count - 1])
            rotate(i * 360 / knob_lobe_count + 180 / knob_lobe_count)
                translate([knob_grip_d / 2 + knob_scallop_r - knob_lobe_depth, 0])
                    circle(r = knob_scallop_r);
    }
}

// Tension knob. The plunger slides in handle B's bore and hides the spring.
// Above handle B the knob necks in and then flares out to a lobed grip wider
// than the handles, the same shape as the seam between the handles. The lobes
// give the hand a lever, and the neck keeps them clear of the hand on handle B.
//
// The bore holds the top of the spring, the steel ring, the plate and the TPU
// ring. The TPU ring pushes on the ceiling of the bore, around the stop boss.
//
// The hex socket runs to the top face: the nut drops in from there onto the
// floor it loads, and the bore above it is the void the rod runs up into as
// the knob is wound down.
module knob() {
    difference() {
        union() {
            difference() {
                // The envelope is a little wider than the lobes, so the lobes
                // set the outline and the scallops fade out down the flare.
                intersection() {
                    union() {
                        chamfered_cyl(knob_od, knob_flare_z, 1, 0);
                        translate([0, 0, knob_flare_z])
                            smooth_flare(knob_od, knob_grip_d + 1, knob_flare_h);
                        translate([0, 0, knob_grip_z])
                            chamfered_cyl(knob_grip_d + 1, knob_len - knob_grip_z, 0, 2);
                    }
                    translate([0, 0, -1])
                        linear_extrude(knob_len + 2, convexity = 4) knob_lobes_2d();
                }
                translate([0, 0, -0.01]) cylinder(d = knob_bore_d, h = knob_ceil_z + 0.01);
            }
            translate([0, 0, knob_ceil_z - boss_h])
                chamfered_cyl(boss_od, boss_h + 0.01, 0.5, 0);
        }

        translate([0, 0, knob_ceil_z - boss_h - 0.01])
            cylinder(d = rod_hole, h = boss_h + knob_floor_t + 0.02);
        translate([0, 0, knob_nut_z])
            hex_prism(hex_af + nut_fit, knob_len - knob_nut_z + 1);
    }
}

// Spreads the load from the steel ring over the whole TPU ring. Print it in the
// handle filament, solid.
module plate() {
    difference() {
        chamfered_cyl(plate_od, plate_t, 0.4, 0.4);
        translate([0, 0, -0.01]) cylinder(d = plate_id, h = plate_t + 0.02);
    }
}

// The spring for the heavy end of the range. Print it in TPU 95A, solid.
module tpu_ring() {
    difference() {
        chamfered_cyl(tpu_od, tpu_h, 0.5, 0.5);
        translate([0, 0, -0.01]) cylinder(d = tpu_id, h = tpu_h + 0.02);
    }
}

// ------------------------------------------------------------ hardware mock
module tube_mock(len, od, id) {
    difference() {
        cylinder(d = od, h = len);
        translate([0, 0, -0.5]) cylinder(d = id, h = len + 1);
    }
}

module bearing_mock() {
    tube_mock(bearing_w, bearing_od, race_outer_id);
    tube_mock(bearing_w, race_inner_od, bearing_id);
    translate([0, 0, 0.6])
        tube_mock(bearing_w - 1.2, race_outer_id - 0.2, race_inner_od + 0.2);
}

module coil_spring(len, od, wire, pitch, hand = 1) {
    steps = 12;
    turns = len / pitch;
    r = (od - wire) / 2;
    for (i = [0 : turns * steps - 1])
        hull() for (j = [i, i + 1])
            translate([r * cos(hand * j * 360 / steps), r * sin(hand * j * 360 / steps),
                       wire / 2 + (len - wire) * j / (turns * steps)])
                sphere(d = wire, $fn = 8);
}

module nut_mock() {
    difference() {
        hex_prism(hex_af, hex_h);
        translate([0, 0, -0.5]) cylinder(d = rod_d - 1.6, h = hex_h + 1);
    }
}

// Colour goes outside cut(), otherwise the section render flattens it. Each
// colour has its own cut() layer, see there.
module hardware() {
    color("#d6dbe0") cut(3) translate([0, 0, rod_bottom]) cylinder(d = rod_d, h = rod_len);

    color("#d9a83c") cut(4) translate([0, 0, a_nut_bot + nut_fit]) nut_mock();
    if (handle_a_nuts > 1)
        color("#d9a83c") cut(4) translate([0, 0, a_jam_h - hex_h]) nut_mock();
    color("#d9a83c") cut(4) translate([0, 0, knob_z + knob_nut_z]) nut_mock();

    color("#f3efe2") cut(5) translate([0, 0, a_recess_z])
        tube_mock(washer_stack, washer_od, washer_id);

    color("#7fa7d6") cut(6) translate([0, 0, bearing_bot_z]) bearing_mock();

    color("#4f7f9a") cut(7) translate([0, 0, tube_bot_z])
        tube_mock(tube_len, tube_od, tube_id);
    color("#4f7f9a") cut(7) translate([0, 0, ring_bot_z])
        tube_mock(ring_t, tube_od, tube_id);

    color("#3c4650") cut(8) translate([0, 0, spring_bot_z])
        coil_spring(spring_len_now, spring_od, spring_wire_d, spring_pitch, spring_hand);
}

// ------------------------------------------------------------ views
// Half section. The preview colours every cut face that lies on one plane with
// the last part it draws, so each colour gets its own plane, layer * 0.02 mm
// along. That is far too small to see.
module cut(layer = 0) {
    w = 2 * max(knob_grip_d, handle_od);
    if (cutaway) difference() {
        children();
        translate([-w / 2, layer * 0.02, -1]) cube([w, w, overall + 2]);
    } else children();
}

module assembly() {
    color("#2e2e30") cut(0) handle_a();
    color("#9a9ca0") cut(1) translate([0, 0, b_z]) handle_b();
    color("#c62f2f") cut(2) translate([0, 0, knob_z]) knob();
    color("#8e6bbf") cut(9) translate([0, 0, plate_bot_z]) plate();
    color("#2fb39a") cut(10) translate([0, 0, tpu_bot_z])
        resize([0, 0, tpu_h_now]) tpu_ring();
    if (show_hardware) hardware();
}

// Two coupons carrying only the fits that matter, so they can be checked in
// ten minutes rather than after a three hour print.
module test_fit() {
    difference() {                                    // handle B's bore
        chamfered_cyl(handle_od, 12);
        translate([0, 0, -0.01]) cylinder(d = bearing_seat_d, h = 12.02);
    }
    translate([handle_od + 6, 0, 0])                  // knob plunger, to try in it
        chamfered_cyl(knob_od, 10);
    translate([handle_od + knob_od + 12, 0, 0]) difference() {   // handle A's nut pocket
        chamfered_cyl(hex_af + 9, hex_h + nut_fit + 2);
        translate([0, 0, -0.01]) hex_prism(hex_af + nut_fit, hex_h + nut_fit + 0.01);
        translate([0, 0, -0.01])
            cylinder(d1 = hex_af + nut_fit + 2, d2 = hex_af + nut_fit, h = 1);
        translate([0, 0, -0.01]) cylinder(d = rod_hole, h = hex_h + nut_fit + 2.02);
    }
}

module print_layout() {
    gap = handle_od + 8;
    handle_a();
    translate([gap, 0, 0]) handle_b();
    knob_x = gap + (handle_od + knob_grip_d) / 2 + 8;
    translate([knob_x, 0, knob_len]) rotate([180, 0, 0]) knob();
    translate([knob_x + (knob_grip_d + plate_od) / 2 + 8, 0, 0]) plate();
}

if (part == "assembly")      assembly();
else if (part == "handle_a") cut() handle_a();
else if (part == "handle_b") cut() handle_b();
else if (part == "knob")     cut() knob();
else if (part == "plate")    plate();
else if (part == "tpu_ring") tpu_ring();
else if (part == "print")    print_layout();
else if (part == "testfit")  test_fit();

// ------------------------------------------------------------ cut list
echo(str("CUT  M12 rod         : ", rod_len, " mm"));
echo(str("CUT  16 mm tube      : ", tube_len, " mm tube and a ", ring_t, " mm ring"));
echo(str("CUT  spring          : ", spring_cut_len, " mm, ", spring_coils,
         " coils, leaving ", spring_stock_len - spring_cut_len, " mm of stock"));
echo("---");
echo(str("adjustment travel    : ", spring_travel, " mm = ",
         spring_travel / rod_pitch, " turns, solid at ", spring_solid_len, " mm"));
echo(str("spring rate          : ", spring_rate, " N/mm, ", spring_max_f, " N at solid"));
echo(str("clutch torque        : ", clutch_torque, " Nm at solid"));
echo(str("this spring cannot pass ", spring_ceiling,
         " N at any cut length, so ", clutch_mu * spring_ceiling * clutch_r / 1000,
         " Nm is the ceiling"));
echo(str("TPU ring             : ", tpu_od, " x ", tpu_id, " x ", tpu_h, " mm, near ",
         round(tpu_rate), " N/mm (estimate)"));
echo(str("TPU stop             : ", tpu_stop, " mm = ", r2(tpu_stop / rod_pitch),
         " turns past spring solid, near ", round(stop_force), " N and ",
         r2(stop_torque), " Nm (estimate)"));
echo(str("for ", target_torque, " Nm you need ", round(target_force), " N: ",
         target_force <= spring_max_f
             ? "inside the spring range"
             : target_force <= stop_force
                 ? str("near ", r2((target_force - spring_max_f) / tpu_rate / rod_pitch),
                       " turns past spring solid")
                 : "past the TPU stop, lower target_torque or raise tpu_stop"));
echo(str("knob clearance       : ", knob_clearance, " mm left at the tightest setting"));
echo(str("overall length       : ", overall, " mm at adjust=", adjust));
echo(str("grip A / B           : ", a_grip, " / ", b_grip, " mm"));
echo(str("handle A / B / knob  : ", handle_od, "x", a_len, " / ",
         handle_od, "x", b_len, " / ", knob_grip_d, "x", knob_len, " mm"));
