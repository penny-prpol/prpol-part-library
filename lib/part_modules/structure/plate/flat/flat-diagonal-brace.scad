module flat_diagonal_brace(
    length = 4,
    plate_thickness = 2.5,
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    echo_parameters = true
) {
    diagonal_unit = 10 * sqrt(2);
    brace_width = 10;

    assert(is_num(length) && length >= 2 && floor(length) == length,
           "flat_diagonal_brace: length must be an integer of at least 2.");
    assert(is_num(plate_thickness) && plate_thickness > 0 &&
           is_num(chamfer_depth) && chamfer_depth >= 0 &&
           2 * chamfer_depth < plate_thickness && 2 * chamfer_depth < brace_width &&
           is_num(hole_diameter) && hole_diameter > 0 &&
           hole_diameter < brace_width - 2 * chamfer_depth &&
           is_num(hole_faces) && hole_faces >= 3 && floor(hole_faces) == hole_faces,
           "flat_diagonal_brace: invalid plate, chamfer, or hole dimensions.");

    if (echo_parameters)
        echo(str("flat_diagonal_brace(length=", length,
                 ", plate_thickness=", plate_thickness,
                 ", chamfer_depth=", chamfer_depth,
                 ", hole_diameter=", hole_diameter,
                 ", hole_faces=", hole_faces, ")"));

    $fn = 30;
    difference() {
        hull()
            for (end = [0, length - 1])
                translate([end * diagonal_unit, 0, 0])
                if (chamfer_depth > 0)
                    global_chamfer_cylinder(d = brace_width, h = plate_thickness,
                                            chamfer_depth = chamfer_depth);
                else
                    cylinder(d = brace_width, h = plate_thickness);

        for (index = [0 : length - 1])
            translate([index * diagonal_unit, 0, -1])
            cylinder(h = plate_thickness + 2, d = hole_diameter, $fn = hole_faces);
    }
}
