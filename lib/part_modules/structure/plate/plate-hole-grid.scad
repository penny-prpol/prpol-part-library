module plate_hole_grid(
    dimensions,
    body_dimensions,
    hole_diameter,
    hole_faces,
    hole_pattern,
    offset = [0, 0, 0],
    faces = [true, true, true],
    rotate_xz_holes = false,
    wall_spacing = undef
){
    spacing = hole_pattern == "sparse" ? 10 : 5;
    counts = [for (dimension = dimensions) (dimension * 10 - 10) / spacing + 1];

    function clear_of_wall(position, axis) =
        is_undef(wall_spacing) || position % wall_spacing[axis] != 0;

    if (faces[0])
    for (i = [0 : counts[0] - 1])
        for (j = [0 : counts[1] - 1]) {
            x = 5 + spacing * i;
            y = 5 + spacing * j;
            if (clear_of_wall(x, 0) && clear_of_wall(y, 1))
            translate([offset[0] + x, offset[1] + y, 0])
            cylinder(h = body_dimensions[2] * 3, d = hole_diameter, center = true, $fn = hole_faces);
        }

    if (faces[1])
    for (i = [0 : counts[0] - 1])
        for (k = [0 : counts[2] - 1]) {
            x = 5 + spacing * i;
            z = 5 + spacing * k;
            if (clear_of_wall(x, 0))
            translate([offset[0] + x, 0, offset[2] + z])
            rotate(90, [1, 0, 0])
            rotate(rotate_xz_holes ? 90 : 0)
            cylinder(h = body_dimensions[1] * 3, d = hole_diameter, center = true, $fn = hole_faces);
        }

    if (faces[2])
    for (j = [0 : counts[1] - 1])
        for (k = [0 : counts[2] - 1]) {
            y = 5 + spacing * j;
            z = 5 + spacing * k;
            if (clear_of_wall(y, 1))
            translate([0, offset[1] + y, offset[2] + z])
            rotate(90, [0, 1, 0])
            cylinder(h = body_dimensions[0] * 3, d = hole_diameter, center = true, $fn = hole_faces);
        }
}
