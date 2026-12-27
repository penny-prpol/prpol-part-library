module block_cee(
    dimensions = [3, 3, 3],
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    echo_parameters = true,
    hole_pattern = "sparse",
    do_nut_pockets = true,
    nut_thickness = global_default_nut_thickness,
    nut_width = global_default_nut_width,
    nut_clearance = global_default_nut_clearance
) {
    assert(!do_nut_pockets ||
        (is_list(dimensions) && len(dimensions) == 3 &&
         is_num(dimensions[1]) && dimensions[1] >= 2),
        "block_cee: nut pockets require at least two units of Y depth.");

    body = dimensions * 10;
    pocket_y_positions = solid_end_pocket_positions(body[1]);
    pocket_holes = do_nut_pockets ? concat(
        [
            for (y = pocket_y_positions)
            for (i = [0 : dimensions[0] - 1])
                [[5 + 10 * i, y, 5], 2, 0]
        ],
        [
            for (y = pocket_y_positions)
            for (j = [1 : dimensions[2] - 1])
            for (x = [0, body[0]])
                [[x == 0 ? 5 : body[0] - 5, y, 5 + 10 * j], 0, x]
        ]
    ) : [];
    nut_pockets = solid_end_nut_pockets(pocket_holes, 1, nut_thickness, nut_width, nut_clearance);

    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("block_cee(dimensions=", dimensions, ", chamfer_depth=", chamfer_depth,
            ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces,
            ", hole_pattern=", hole_pattern, ", do_nut_pockets=", do_nut_pockets,
            ", nut_thickness=", nut_thickness, ", nut_width=", nut_width,
            ", nut_clearance=", nut_clearance, ")"));
    }

    solid_shaped_block(
        "block_cee", dimensions, [3, 1, 2],
        [[[10, -1, 10], [body[0] - 20, body[1] + 2, body[2] - 9]]],
        chamfer_depth, hole_diameter, hole_faces, false, hole_pattern, nut_pockets
    );
}
