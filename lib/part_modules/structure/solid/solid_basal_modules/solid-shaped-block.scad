module solid_shaped_block(
    name,
    dimensions,
    minimum_dimensions,
    cutouts,
    chamfer_depth,
    hole_diameter,
    hole_faces,
    echo_parameters,
    hole_pattern,
    nut_pockets = []
) {
    assert(len(dimensions) == 3 &&
        len([for (dimension = dimensions)
            if (is_num(dimension) && dimension == floor(dimension) && dimension > 0) 1]) == 3,
        str(name, ": dimensions must contain three positive integers."));
    assert(len([for (axis = [0 : 2])
        if (dimensions[axis] >= minimum_dimensions[axis]) 1]) == 3,
        str(name, ": dimensions must be at least ", minimum_dimensions, "."));
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        str(name, ": hole_pattern must be \"sparse\" or \"dense\"."));

    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str(name, "(dimensions=", dimensions, ", chamfer_depth=", chamfer_depth,
            ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces,
            ", hole_pattern=", hole_pattern, ")"));
    }

    difference() {
        block(
            dimensions = dimensions,
            do_nut_pockets = false,
            chamfer_depth = chamfer_depth,
            hole_diameter = hole_diameter,
            hole_faces = hole_faces,
            echo_parameters = false,
            hole_pattern = hole_pattern,
            _hole_clearance_pockets = nut_pockets
        );
        for (cutout = cutouts)
            translate(cutout[0])
            cube(cutout[1]);
        for (pocket = nut_pockets)
            rotate([0, 0, pocket[2]])
            translate(pocket[0])
            cube(pocket[1]);
    }
}
