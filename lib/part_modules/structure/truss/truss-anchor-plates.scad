// Anchor plates use the standard 100 mm truss spacing and rest on z = 0.
module two_hub_anchor_plate(
    plate_thickness = 20 * tan(22.5) / sqrt(2),
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    hole_pattern = "sparse",
    echo_parameters = true
) {
    _truss_anchor_plate(1, "two_hub_anchor_plate", plate_thickness,
                        chamfer_depth, hole_diameter, hole_faces,
                        hole_pattern, echo_parameters);
}

module four_hub_anchor_plate(
    plate_thickness = 20 * tan(22.5) / sqrt(2),
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    hole_pattern = "sparse",
    echo_parameters = true
) {
    _truss_anchor_plate(2, "four_hub_anchor_plate", plate_thickness,
                        chamfer_depth, hole_diameter, hole_faces,
                        hole_pattern, echo_parameters);
}

module _truss_anchor_plate(
    hub_rows, name, plate_thickness, chamfer_depth, hole_diameter, hole_faces,
    hole_pattern, echo_parameters
) {
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
           str(name, ": hole_pattern must be \"sparse\" or \"dense\"."));
    spacing = hole_pattern == "sparse" ? 10 : 5;
    assert(plate_thickness > 0 && chamfer_depth >= 0 &&
           2 * chamfer_depth < plate_thickness,
           str(name, ": chamfer_depth must be nonnegative and less than half the plate thickness."));
    assert(hole_diameter > 0 && hole_diameter < spacing && hole_faces >= 3,
           str(name, ": hole_diameter must be positive and smaller than the grid spacing, and hole_faces must be at least 3."));

    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str(name, "(plate_thickness=", plate_thickness,
                 ", chamfer_depth=", chamfer_depth,
                 ", hole_diameter=", hole_diameter,
                 ", hole_faces=", hole_faces,
                 ", hole_pattern=", hole_pattern, ")"));
    }

    width = 120;
    length = (hub_rows - 1) * 100 + 20;
    hub_centers = [for (x = [10, 110], y = [0 : hub_rows - 1])
                   [x, 10 + y * 100]];
    radius = hole_diameter / 2;
    hole_columns = (width - 10) / spacing + 1;
    hole_rows = (length - 10) / spacing + 1;

    union() {
        difference() {
            if (chamfer_depth == 0)
                cube([width, length, plate_thickness]);
            else
                global_chamfer_cube([width, length, plate_thickness], chamfer_depth);

            for (i = [0 : hole_columns - 1], j = [0 : hole_rows - 1]) {
                x = 5 + spacing * i;
                y = 5 + spacing * j;
                // Keep the entire hole clear of each hub's 20 mm envelope.
                overlaps_hub = len([for (center = hub_centers)
                    if (abs(x - center[0]) < 10 + radius &&
                        abs(y - center[1]) < 10 + radius) center]) > 0;
                if (!overlaps_hub)
                    translate([x, y, 0])
                    cylinder(h = plate_thickness * 3, d = hole_diameter,
                             center = true, $fn = hole_faces);
            }
        }

        for (center = hub_centers)
            translate([center[0], center[1], 10])
            truss_canon(generate_hub = true, omit_lower_pockets = true,
                        echo_parameters = false);
    }
}
