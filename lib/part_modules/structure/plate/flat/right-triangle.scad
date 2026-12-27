module right_triangle(
    dimensions = [3, 3],
    plate_thickness = 2.5,
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    do_holes = true,
    echo_parameters = true,
    hole_pattern = "sparse"
) {
    assert(is_list(dimensions) && len(dimensions) == 2,
           "right_triangle: dimensions must contain two integers of at least 2.");
    for (dimension = dimensions)
        assert(is_num(dimension) && dimension >= 2 && floor(dimension) == dimension,
               "right_triangle: dimensions must contain two integers of at least 2.");
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
           "right_triangle: hole_pattern must be \"sparse\" or \"dense\".");

    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("right_triangle(dimensions=", dimensions,
                 ", plate_thickness=", plate_thickness,
                 ", chamfer_depth=", chamfer_depth,
                 ", hole_diameter=", hole_diameter,
                 ", hole_faces=", hole_faces,
                 ", do_holes=", do_holes,
                 ", hole_pattern=", hole_pattern, ")"));
    }

    flat_polygon_frame(
        vertices = [[0, 0], [10 * (dimensions[0] - 1), 0],
                    [0, 10 * (dimensions[1] - 1)]],
        plate_thickness = plate_thickness,
        chamfer_depth = chamfer_depth,
        hole_diameter = hole_diameter,
        hole_faces = hole_faces,
        do_holes = do_holes,
        hole_pattern = hole_pattern
    );
}
