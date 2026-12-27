// One 100 mm truss unit, with the bottom hub centers at Z = 0.
module flower_pot(
    hub_clearance = 0,
    tray_gap = 0.2,
    pot_wall_thickness = 3,
    pot_floor_thickness = 3,
    tray_wall_thickness = 3,
    tray_floor_thickness = 3,
    tray_wall_height = 13,
    support_height = 10,
    protrusion = 20,
    drain_hole_diameter = 5,
    drain_hole_spacing = 30,
    chamfer_depth = global_default_chamfer_depth,
    assembled = false,
    echo_parameters = true,
    generate_measuring_cup = false
){
    hub_width = 20;
    hub_chamfer = 5.857;
    hub_spacing = 100;
    hub_octagon_side_length = hub_width * tan(22.5);
    corner_cut = hub_octagon_side_length / sqrt(2);
    side_strut_envelope = corner_cut;
    edge_inset = (hub_width - hub_chamfer + sqrt(2) * hub_clearance - corner_cut) / 2;
    upper_width = hub_spacing - 2 * edge_inset;
    tray_width = hub_spacing - 2 * (side_strut_envelope + 0.3);
    tray_inner_width = tray_width - 2 * tray_wall_thickness;
    tray_height = tray_floor_thickness + tray_wall_height;
    pot_bottom_z = tray_floor_thickness + support_height;
    pot_height = hub_spacing + protrusion - pot_bottom_z;
    taper_height = hub_spacing - hub_width - pot_bottom_z;
    mating_height = hub_spacing - hub_width / 2 - pot_bottom_z
                    - (hub_width / 2 - hub_chamfer);
    nesting_height = tray_height - pot_bottom_z;

    assert(hub_clearance >= 0 && tray_gap > 0 &&
           pot_wall_thickness > 0 && pot_floor_thickness > 0 &&
           tray_wall_thickness > 0 && tray_floor_thickness > 0 &&
           support_height > 0 && tray_wall_height > support_height &&
           protrusion >= 0 && drain_hole_diameter > 0 &&
           drain_hole_spacing >= drain_hole_diameter,
           "flower_pot: hub_clearance must be nonnegative; other clearances, thicknesses, supports and drainage dimensions must be positive, and the tray must be taller than its supports.");
    assert(chamfer_depth >= 0 && chamfer_depth < tray_wall_thickness &&
           2 * chamfer_depth < tray_height &&
           edge_inset > 0 && upper_width >= tray_width &&
           taper_height > nesting_height && taper_height > pot_floor_thickness &&
           mating_height > taper_height && pot_height > mating_height,
           "flower_pot: dimensions leave insufficient space for the truss, tray, or chamfers.");

    // At the tray rim, the tapered pot is tray_gap inside the tray on each side.
    bottom_width = (tray_inner_width - 2 * tray_gap -
                    tray_width * nesting_height / taper_height) /
                   (1 - nesting_height / taper_height);
    growth_per_height = (tray_width - bottom_width) / taper_height;
    inner_floor_width = bottom_width + growth_per_height * pot_floor_thickness
                        - 2 * pot_wall_thickness;
    inner_neck_width = tray_width - 2 * pot_wall_thickness;
    inner_upper_width = upper_width - 2 * pot_wall_thickness;
    inner_corner_cut = corner_cut - (2 - sqrt(2)) * pot_wall_thickness;
    support_bearing = min(2, pot_wall_thickness);
    lower_cavity_width = bottom_width - 2 * support_bearing;
    assert(bottom_width > 2 * pot_wall_thickness &&
           inner_floor_width >= drain_hole_diameter && lower_cavity_width >= drain_hole_diameter &&
           tray_width > bottom_width && inner_corner_cut > 0 &&
           2 * corner_cut < bottom_width && 2 * inner_corner_cut < inner_floor_width,
           "flower_pot: the pot is too small for its walls or drainage holes.");

    drain_span = min(inner_floor_width - drain_hole_diameter,
                     inner_floor_width - inner_corner_cut - drain_hole_diameter / sqrt(2),
                     lower_cavity_width - drain_hole_diameter);
    drain_count = floor(drain_span / drain_hole_spacing) + 1;

    // Exclude the whole pot cross-section, including its holes and interior.
    tray_water_volume = lower_cavity_width * lower_cavity_width * support_height +
        nesting_height * (tray_inner_width * tray_inner_width -
                          bottom_width * bottom_width + 2 * corner_cut * corner_cut) -
        bottom_width * growth_per_height * pow(nesting_height, 2) -
        pow(growth_per_height, 2) * pow(nesting_height, 3) / 3;
    cup_volume = tray_water_volume * 0.95;
    cup_inner_diameter = 40;
    cup_wall = 2.4;
    cup_sides = 64;
    cup_area = cup_sides / 2 * pow(cup_inner_diameter / 2, 2) * sin(360 / cup_sides);
    cup_inner_height = cup_volume / cup_area;
    cup_outer_diameter = cup_inner_diameter + 2 * cup_wall;

    if (echo_parameters) {
        echo(str("flower_pot(hub_clearance=", hub_clearance,
                 ", tray_gap=", tray_gap, ", pot_wall_thickness=", pot_wall_thickness,
                 ", pot_floor_thickness=", pot_floor_thickness,
                 ", tray_wall_thickness=", tray_wall_thickness,
                 ", tray_floor_thickness=", tray_floor_thickness,
                 ", tray_wall_height=", tray_wall_height, ", support_height=", support_height,
                 ", protrusion=", protrusion, ", drain_hole_diameter=", drain_hole_diameter,
                 ", drain_hole_spacing=", drain_hole_spacing, ", chamfer_depth=", chamfer_depth,
                 ", assembled=", assembled,
                 ", generate_measuring_cup=", generate_measuring_cup, ")"));
        if (generate_measuring_cup)
            echo(str("  measuring cup capacity: ", cup_volume / 1000,
                     " mL (95% of modeled tray volume outside the pot)"));
    }

    module pot_profile(levels) {
        corner_count = 8;
        function corners(level) = let(w = level[0] / 2, c = level[2])
            [
                [-w+c,-w], [w-c,-w], [w,-w+c], [w,w-c],
                [w-c,w], [-w+c,w], [-w,w-c], [-w,-w+c]
            ];
        points = [
            for (level = levels)
            for (corner = corners(level))
                [corner[0], corner[1], level[1]]
        ];
        faces = concat(
            [[for (corner = [0 : corner_count - 1]) corner]],
            [
                for (layer = [0 : len(levels) - 2])
                for (corner = [0 : corner_count - 1])
                    [corner_count * layer + corner, corner_count * (layer + 1) + corner,
                     corner_count * (layer + 1) + (corner + 1) % corner_count,
                     corner_count * layer + (corner + 1) % corner_count]
            ],
            [[for (corner = [corner_count - 1 : -1 : 0])
                corner_count * (len(levels) - 1) + corner]]
        );
        polyhedron(points = points, faces = faces, convexity = 4);
    }

    module pot_shape() {
        difference() {
            pot_profile([
                [bottom_width, 0, corner_cut],
                [tray_width, taper_height, corner_cut],
                [upper_width, mating_height, corner_cut],
                [upper_width, pot_height, corner_cut]
            ]);

            pot_profile([
                [inner_floor_width, pot_floor_thickness, inner_corner_cut],
                [inner_neck_width, taper_height, inner_corner_cut],
                [inner_upper_width, mating_height, inner_corner_cut],
                [inner_upper_width, pot_height + 1, inner_corner_cut]
            ]);

            for (i = [0 : drain_count - 1])
                for (j = [0 : drain_count - 1])
                    translate([
                        (i - (drain_count - 1) / 2) * drain_hole_spacing,
                        (j - (drain_count - 1) / 2) * drain_hole_spacing,
                        -1
                    ])
                    cylinder(h = pot_floor_thickness + 2, d = drain_hole_diameter, $fn = 20);
        }
    }

    module tray_shape() {
        difference() {
            if (chamfer_depth > 0) {
                intersection() {
                    translate([-tray_width / 2, -tray_width / 2, -chamfer_depth])
                    global_chamfer_cube(
                        [tray_width, tray_width, tray_height + chamfer_depth],
                        chamfer_depth
                    );

                    translate([-tray_width / 2 - 1, -tray_width / 2 - 1, 0])
                    cube([tray_width + 2, tray_width + 2, tray_height + 1]);
                }
            } else {
                translate([-tray_width / 2, -tray_width / 2, 0])
                cube([tray_width, tray_width, tray_height]);
            }

            translate([-lower_cavity_width / 2, -lower_cavity_width / 2, tray_floor_thickness])
            cube([lower_cavity_width, lower_cavity_width, support_height + 0.1]);

            translate([-tray_inner_width / 2, -tray_inner_width / 2, pot_bottom_z])
            cube([tray_inner_width, tray_inner_width, tray_wall_height - support_height + 1]);
        }
    }

    if (assembled) {
        tray_shape();
        translate([0, 0, pot_bottom_z]) pot_shape();
    } else {
        pot_shape();
        translate([(upper_width + tray_width) / 2 + 10, 0, 0]) tray_shape();
    }

    if (generate_measuring_cup) {
        translate([upper_width / 2 + 10 + cup_outer_diameter / 2 +
                   (assembled ? 0 : tray_width + 10), 0, 0])
        difference() {
            cylinder(h = cup_wall + cup_inner_height, d = cup_outer_diameter, $fn = cup_sides);
            translate([0, 0, cup_wall])
            cylinder(h = cup_inner_height + 1, d = cup_inner_diameter, $fn = cup_sides);
        }
    }
}
