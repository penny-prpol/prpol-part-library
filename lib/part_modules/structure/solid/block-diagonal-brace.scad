module block_diagonal_brace(
    length = 4,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    chamfer_depth = global_default_chamfer_depth,
    echo_parameters = true
) {
    diagonal_unit = 10 * sqrt(2);
    end_spacing = length * diagonal_unit;
    first_hole = diagonal_unit / 2;
    end_hole_offset = 5 / sqrt(2);
    section_width = 10;
    section_height = 10;
    screw_counterbore_diameter = 6.5;
    screw_bearing_depth = 3;

    assert(is_num(length) && length >= 2 && floor(length) == length,
           "block_diagonal_brace: length must be an integer of at least 2.");
    assert(is_num(chamfer_depth) && chamfer_depth >= 0 && chamfer_depth < section_width / 2 &&
           is_num(hole_diameter) && hole_diameter > 0 &&
           hole_diameter < section_width - 2 * chamfer_depth &&
           hole_diameter < screw_counterbore_diameter &&
           is_num(hole_faces) && hole_faces >= 3 && floor(hole_faces) == hole_faces,
           "block_diagonal_brace: invalid chamfer or hole dimensions.");

    if (echo_parameters)
        echo(str("block_diagonal_brace(length=", length,
                 ", hole_diameter=", hole_diameter,
                 ", hole_faces=", hole_faces,
                 ", chamfer_depth=", chamfer_depth, ")"));

    module chamfered_profile() {
        if (chamfer_depth == 0) {
            linear_extrude(height = section_height)
            children();
        } else {
            hull() {
                linear_extrude(height = 0.01)
                offset(delta = -chamfer_depth)
                children();

                translate([0, 0, chamfer_depth])
                linear_extrude(height = section_height - 2 * chamfer_depth)
                children();

                translate([0, 0, section_height - 0.01])
                linear_extrude(height = 0.01)
                offset(delta = -chamfer_depth)
                children();
            }
        }
    }

    difference() {
        union() {
            chamfered_profile()
            translate([section_width / 2, -section_width / 2])
            square([end_spacing - section_width, section_width]);

            for (end = [0, 1])
                translate([end * end_spacing, 0, 0])
                scale([end == 0 ? 1 : -1, 1, 1])
                chamfered_profile()
                polygon([
                    [0, 0],
                    [diagonal_unit / 2, -diagonal_unit / 2],
                    [section_width + 2, -section_width / 2],
                    [section_width + 2, section_width / 2],
                    [section_width / 2, section_width / 2]
                ]);
        }

        for (index = [0 : length - 1])
            translate([first_hole + index * diagonal_unit, 0, section_height / 2]) {
                cylinder(h = section_height + 2, d = hole_diameter, center = true, $fn = hole_faces);
                if (index > 0 && index < length - 1)
                    rotate(90, [1, 0, 0])
                    cylinder(h = 2 * section_width + 2, d = hole_diameter, center = true, $fn = hole_faces);
            }

        for (end = [0, 1])
            translate([end * end_spacing + (end == 0 ? end_hole_offset : -end_hole_offset),
                       -end_hole_offset, section_height / 2])
            rotate(end == 0 ? 45 : 135, [0, 0, 1]) {
                rotate(90, [0, 1, 0])
                cylinder(h = 3 * section_width, d = hole_diameter, center = true, $fn = hole_faces);

                translate([screw_bearing_depth, 0, 0])
                rotate(90, [0, 1, 0])
                cylinder(h = 3 * section_width, d = screw_counterbore_diameter, $fn = hole_faces);
            }
    }
}
