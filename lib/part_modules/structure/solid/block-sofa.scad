module block_sofa(
    dimensions = [3, 3, 3],
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    echo_parameters = true,
    hole_pattern = "sparse"
) {
    body = dimensions * 10;
    solid_shaped_block(
        "block_sofa", dimensions, [2, 3, 2],
        [[[10, 10, 10], [body[0] - 9, body[1] - 20, body[2] - 9]]],
        chamfer_depth, hole_diameter, hole_faces, echo_parameters, hole_pattern
    );
}
