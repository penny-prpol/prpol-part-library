module regular_polygon(
    sides = 6,
    side_length = 4,
    plate_thickness = 2.5,
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    do_holes = true,
    echo_parameters = true,
    spokes = false
) {
    assert(is_num(sides) && sides >= 3 && floor(sides) == sides,
           "regular_polygon: sides must be an integer of at least 3.");
    assert(is_num(side_length) && side_length >= 2 && floor(side_length) == side_length,
           "regular_polygon: side_length must be an integer of at least 2.");

    edge_length = 10 * (side_length - 1);
    radius = edge_length / (2 * sin(180 / sides));
    center = [edge_length / 2, radius * cos(180 / sides)];
    vertices = [
        for (index = [0 : sides - 1])
            let(angle = -90 - 180 / sides + index * 360 / sides)
            center + radius * [cos(angle), sin(angle)]
    ];

    if (echo_parameters)
        echo(str("regular_polygon(sides=", sides,
                 ", side_length=", side_length,
                 ", plate_thickness=", plate_thickness,
                 ", chamfer_depth=", chamfer_depth,
                 ", hole_diameter=", hole_diameter,
                 ", hole_faces=", hole_faces,
                 ", do_holes=", do_holes,
                 ", spokes=", spokes, ")"));

    flat_polygon_frame(
        vertices = vertices,
        plate_thickness = plate_thickness,
        chamfer_depth = chamfer_depth,
        hole_diameter = hole_diameter,
        hole_faces = hole_faces,
        do_holes = do_holes,
        side_lengths = [for (index = [0 : sides - 1]) side_length],
        spoke_center = spokes ? center : undef
    );
}
