module block_tee(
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
    assert(dimensions[0] % 2 == 1, "block_tee: width must be odd.");
    assert(!do_nut_pockets ||
        (is_list(dimensions) && len(dimensions) == 3 &&
         is_num(dimensions[2]) && dimensions[2] >= 2),
        "block_tee: nut pockets require at least two units of Z depth.");

    body = dimensions * 10;
    stem_start = (body[0] - 10) / 2;
    stem_end = stem_start + 10;
    pocket_z_positions = solid_end_pocket_positions(body[2]);
    pocket_holes = do_nut_pockets ? concat(
        [
            for (z = pocket_z_positions)
            for (i = [0 : dimensions[0] - 1])
                [[5 + 10 * i, 5, z], 1, 0]
        ],
        [
            for (z = pocket_z_positions)
            for (j = [1 : dimensions[1] - 1])
                [[stem_start + 5, 5 + 10 * j, z], 0, stem_start]
        ]
    ) : [];
    nut_pockets = solid_end_nut_pockets(pocket_holes, 2, nut_thickness, nut_width, nut_clearance);

    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("block_tee(dimensions=", dimensions, ", chamfer_depth=", chamfer_depth,
            ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces,
            ", hole_pattern=", hole_pattern, ", do_nut_pockets=", do_nut_pockets,
            ", nut_thickness=", nut_thickness, ", nut_width=", nut_width,
            ", nut_clearance=", nut_clearance, ")"));
    }

    solid_shaped_block(
        "block_tee", dimensions, [3, 2, 1],
        [
            [[-1, 10, -1], [stem_start + 1, body[1] - 9, body[2] + 2]],
            [[stem_end, 10, -1], [body[0] - stem_end + 1, body[1] - 9, body[2] + 2]]
        ],
        chamfer_depth, hole_diameter, hole_faces, false, hole_pattern, nut_pockets
    );
}
