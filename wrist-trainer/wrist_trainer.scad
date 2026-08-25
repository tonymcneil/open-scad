// Cylindrical wrist strength trainer, parametric.
//
// Two coaxial handles are twisted against each other. Resistance comes from a
// pair of nylon washers squeezed face to face at the seam. The knob walks a
// captive nut along an M12 rod, compressing the spring and preloading the
// thread, which sets the clamp force:
//
//   knob -> spring -> tube -> bearing inner race -> balls -> outer race
//        -> handle B -> nylon washers -> handle A -> captive nut -> rod -> knob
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
part = "assembly";      // [assembly, handle_a, handle_b, knob, print, testfit]
show_hardware = true;
cutaway = false;        // half section
adjust = 0;             // 0 = spring free, 1 = spring solid, beyond = screw range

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
handle_a_len = 100;
handle_b_len = 100;
spigot_engage = 12;     // how deep handle B reaches into handle A
seam_gap = 2;           // visible gap between the two handles
flute_count = 12;
flute_depth = 1.2;

/* [Knob] */
knob_floor_t = 3;
knob_clearance = 5;     // gap left over the bearing when the spring is solid
plunger_engage = 5;     // plunger still in the bore at the loosest setting
knob_flute_count = 8;
knob_flute_depth = 1.5;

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
spring_pocket_d  = spring_od + 1;

washer_pocket_d = washer_od + slide_fit;
washer_stack    = washer_count * washer_t;
clutch_r        = 2 / 3 * (pow(washer_od / 2, 3) - pow(washer_id / 2, 3))
                        / (pow(washer_od / 2, 2) - pow(washer_id / 2, 2));
clutch_torque   = clutch_mu * spring_max_f * clutch_r / 1000;
target_force    = target_torque * 1000 / (clutch_mu * clutch_r);
target_rate     = target_force / spring_travel;

// The rod runs through the middle of the spring, so the wire can only be as
// thick as the annulus left over. That, not the cut length, is what caps the
// force. Smallest OD whose largest fitting wire reaches the target.
function fit_wire(od) = (od - rod_d - 0.2) / 2;
function fit_force(od) =
    spring_G * pow(fit_wire(od), 4) * spring_travel
    / (8 * pow(od - fit_wire(od), 3) * spring_active);
spring_od_needed = [for (od = [spring_od : 0.5 : 60]) if (fit_force(od) >= target_force) od][0];

// ------------------------------------------------------------ derived: handle A
spigot_od     = handle_od - 6.6;
counterbore_d = spigot_od + spigot_fit;
a_jam_h       = handle_a_nuts > 1 ? hex_h + 1 : 0;   // room to run the jam nut up
a_nut_bot     = a_jam_h;
a_nut_top     = a_nut_bot + hex_h + nut_fit;      // pocket ceiling, takes the pull
a_clutch_z    = handle_a_len - spigot_engage;
a_recess_z    = a_clutch_z - washer_lip;

// ------------------------------------------------------------ derived: handle B
// One bore does both jobs: the bearing drops through it to its seat, and the
// knob plunges into what is left above. That is what keeps the knob narrower
// than the handles without putting the spring on show.
b_bore_above = spring_travel + knob_clearance + plunger_engage;
b_bore_h     = bearing_w + b_bore_above;
b_bearing_z  = handle_b_len - b_bore_h;           // outer race shoulder
b_cone_h    = (shoulder_d - rod_hole) / 2;        // 45 degrees, self supporting
b_cone_bot  = b_bearing_z - b_cone_h;
b_flare_h   = 1.5 * (handle_od - spigot_od) / 2;  // steepest point is 45 degrees
// Wall left between a flute floor and the bearing bore. The ring above the
// shoulder carries no clamp load, so this only has to survive grip torque.
b_ring_wall = (handle_od - bearing_seat_d) / 2 - flute_depth;

// ------------------------------------------------------------ derived: assembly
b_z           = a_recess_z + washer_stack - washer_lip;   // handle B tip face
spigot_len    = handle_a_len + seam_gap - b_z;
b_top_z       = b_z + handle_b_len;
bearing_bot_z = b_z + b_bearing_z;
tube_bot_z    = bearing_bot_z + bearing_w;        // sits on the inner race
spring_bot_z  = tube_bot_z + tube_len;
spring_top_free = spring_bot_z + spring_cut_len;

// The solid spring is the real end of travel, so the pocket is sized to leave
// knob_clearance over the bearing at that point. Nothing else stops the knob.
knob_od       = bearing_seat_d - slide_fit;
knob_recess_h = tube_len + spring_solid_len - knob_clearance;
knob_nut_z    = knob_recess_h + knob_floor_t;
knob_void_h   = spring_travel + 3;                // rod runs up past the nut
knob_len      = knob_nut_z + hex_h + nut_fit + knob_void_h;
knob_insert   = spring_travel + plunger_engage;   // deepest the plunger ever goes

knob_z0        = spring_top_free - knob_recess_h;   // loosest
spring_len_now = spring_cut_len - adjust * spring_travel;
knob_z         = knob_z0 - adjust * spring_travel;

rod_bottom = 0;                                   // flush with handle A's base
rod_len    = knob_z0 + knob_nut_z + hex_h - rod_bottom;
overall    = knob_z + knob_len;

// These are the ones that silently produce an unbuildable print if a parameter
// is pushed too far, so fail loudly instead.
assert(washer_lip < washer_t, "washer_lip must be less than washer_t");
assert(spring_cut_len <= spring_stock_len, "spring cut is longer than the stock");
assert(spring_pocket_d > tube_od, "spring pocket must clear the tube");
assert(b_cone_bot > washer_lip + 2, "handle B too short for the bearing pocket");
assert(spigot_len > seam_gap, "handle B spigot does not reach into handle A");
assert(knob_void_h > spring_travel + 2, "knob void must clear the rod at solid");
assert(knob_clearance > 0, "knob plunger must stay clear of the bearing");
assert(knob_recess_h >= 3, "spring pocket too shallow: raise tube_len");
assert(shoulder_d > race_inner_od, "seat must clear the inner race or it clamps the balls");
assert(shoulder_d < bearing_od, "seat must land on the outer race");
assert(spring_pocket_d < knob_od - 4, "knob wall too thin around the spring");
assert(b_ring_wall >= 2, "handle B wall too thin: reduce flute_depth or raise handle_od");

// ------------------------------------------------------------ helpers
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

// One turn of helical ledge so a cut spring end beds down square.
module spring_ramp(id, od, rise, hand, steps = 36) {
    for (i = [0 : steps - 1])
        rotate([0, 0, hand * i * 360 / steps])
            rotate_extrude(angle = 360 / steps + 0.5)
                translate([id / 2, 0])
                    square([(od - id) / 2, max(0.05, rise * (i + 1) / steps)]);
}

// ------------------------------------------------------------ printed parts

// Drive handle. Nut enters from the base and is pulled up onto the pocket
// ceiling, so everything above it is a solid column in compression.
module handle_a() {
    difference() {
        chamfered_cyl(handle_od, handle_a_len);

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
        translate([0, 0, handle_a_len - 1])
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
            translate([0, 0, spigot_len + b_flare_h])
                chamfered_cyl(handle_od, handle_b_len - spigot_len - b_flare_h, 0, 1);
        }

        // runs past the bearing shoulder to the top face: everything above the
        // shoulder is an unloaded sleeve around the knob
        flutes(spigot_len + b_flare_h + 2, handle_b_len - 3,
               handle_od / 2, flute_count, flute_depth);

        translate([0, 0, -0.01]) cylinder(d = washer_pocket_d, h = washer_lip + 0.01);
        translate([0, 0, washer_lip - 0.01])
            cylinder(d = rod_hole, h = b_cone_bot - washer_lip + 0.02);
        translate([0, 0, b_cone_bot])
            cylinder(d1 = rod_hole, d2 = shoulder_d, h = b_cone_h);
        translate([0, 0, b_bearing_z]) cylinder(d = bearing_seat_d, h = b_bore_h + 1);
        translate([0, 0, handle_b_len - 0.8])
            cylinder(d1 = bearing_seat_d, d2 = bearing_seat_d + 1.6, h = 0.81);
    }
}

// Tension knob. The hex socket runs to the top face: the nut drops in from
// there onto the floor it loads, and the bore above it is the void the rod
// runs up into as the knob is wound down.
module knob() {
    union() {
        difference() {
            chamfered_cyl(knob_od, knob_len);

            // only the part that never enters the bore is fluted, the rest has
            // to stay round to slide
            flutes(knob_insert + 2, knob_len - 3,
                   knob_od / 2, knob_flute_count, knob_flute_depth);

            translate([0, 0, -0.01])
                cylinder(d = spring_pocket_d, h = knob_recess_h + 0.01);
            translate([0, 0, knob_recess_h])
                cylinder(d = rod_hole, h = knob_floor_t + 0.02);
            translate([0, 0, knob_nut_z])
                hex_prism(hex_af + nut_fit, knob_len - knob_nut_z + 1);
        }

        translate([0, 0, knob_recess_h]) mirror([0, 0, 1])
            spring_ramp(rod_hole, spring_pocket_d, spring_pitch, -spring_hand);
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

// Colour goes outside cut(), otherwise the section render flattens it.
module hardware() {
    color("Silver") cut() translate([0, 0, rod_bottom]) cylinder(d = rod_d, h = rod_len);

    color("DarkSlateGray") cut() translate([0, 0, a_nut_bot + nut_fit]) nut_mock();
    if (handle_a_nuts > 1)
        color("DarkSlateGray") cut() translate([0, 0, a_jam_h - hex_h]) nut_mock();
    color("DarkSlateGray") cut() translate([0, 0, knob_z + knob_nut_z]) nut_mock();

    color("Ivory") cut() translate([0, 0, a_recess_z])
        tube_mock(washer_stack, washer_od, washer_id);

    color("Gainsboro") cut() translate([0, 0, bearing_bot_z]) bearing_mock();

    color("LightSteelBlue") cut() translate([0, 0, tube_bot_z])
        tube_mock(tube_len, tube_od, tube_id);

    color("DarkGray") cut() translate([0, 0, spring_bot_z])
        coil_spring(spring_len_now, spring_od, spring_wire_d, spring_pitch, spring_hand);
}

// ------------------------------------------------------------ views
module cut() {
    if (cutaway) difference() {
        children();
        translate([-knob_od, 0, -1]) cube([2 * knob_od, knob_od, overall + 2]);
    } else children();
}

module assembly() {
    color("SteelBlue")      cut() handle_a();
    color("LightSlateGray") cut() translate([0, 0, b_z]) handle_b();
    color("DarkSlateBlue")  cut() translate([0, 0, knob_z]) knob();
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
    translate([2 * gap, 0, knob_len]) rotate([180, 0, 0]) knob();
}

if (part == "assembly")      assembly();
else if (part == "handle_a") cut() handle_a();
else if (part == "handle_b") cut() handle_b();
else if (part == "knob")     cut() knob();
else if (part == "print")    print_layout();
else if (part == "testfit")  test_fit();

// ------------------------------------------------------------ cut list
echo(str("CUT  M12 rod         : ", rod_len, " mm"));
echo(str("CUT  16 mm tube      : ", tube_len, " mm, 1 piece"));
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
echo(str("for ", target_torque, " Nm you need ", target_force, " N = a ",
         target_rate, " N/mm spring over the same ", spring_travel, " mm"));
echo(str("no ", spring_od, " OD spring can do that: the rod leaves only ",
         fit_wire(spring_od), " mm of wire. Needs about ", spring_od_needed,
         " mm OD, which wants a thrust washer, see README"));
echo(str("knob clearance       : ", knob_clearance, " mm left at solid"));
echo(str("overall length       : ", overall, " mm at adjust=", adjust));
echo(str("handle A / B / knob  : ", handle_od, "x", handle_a_len, " / ",
         handle_od, "x", handle_b_len, " / ", knob_od, "x", knob_len, " mm"));
