module arbitrary_triangle(
    side_lengths = [3, 4, 5],
    plate_thickness = 2.5,
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    do_holes = true,
    echo_parameters = true
) {
    assert(is_list(side_lengths) && len(side_lengths) == 3,
           "arbitrary_triangle: side_lengths must contain three integers of at least 2.");
    for (side = side_lengths)
        assert(is_num(side) && side >= 2 && floor(side) == side,
               "arbitrary_triangle: side_lengths must contain three integers of at least 2.");
    assert(side_lengths[0] + side_lengths[1] - 1 > side_lengths[2] &&
           side_lengths[1] + side_lengths[2] - 1 > side_lengths[0] &&
           side_lengths[2] + side_lengths[0] - 1 > side_lengths[1],
           "arbitrary_triangle: end-hole distances must form a nondegenerate triangle.");

    base = 10 * (side_lengths[0] - 1);
    right_side = 10 * (side_lengths[1] - 1);
    left_side = 10 * (side_lengths[2] - 1);
    apex_x = (base * base + left_side * left_side - right_side * right_side) / (2 * base);
    apex_y = sqrt(left_side * left_side - apex_x * apex_x);

    if (echo_parameters)
        echo(str("arbitrary_triangle(side_lengths=", side_lengths,
                 ", plate_thickness=", plate_thickness,
                 ", chamfer_depth=", chamfer_depth,
                 ", hole_diameter=", hole_diameter,
                 ", hole_faces=", hole_faces,
                 ", do_holes=", do_holes, ")"));

    flat_polygon_frame(
        vertices = [[0, 0], [base, 0], [apex_x, apex_y]],
        plate_thickness = plate_thickness,
        chamfer_depth = chamfer_depth,
        hole_diameter = hole_diameter,
        hole_faces = hole_faces,
        do_holes = do_holes,
        side_lengths = side_lengths
    );
}
