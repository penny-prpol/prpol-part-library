module flat_polygon_frame(
    vertices,
    plate_thickness,
    chamfer_depth,
    hole_diameter,
    hole_faces,
    do_holes,
    hole_pattern = "sparse",
    side_lengths = undef,
    spoke_center = undef
) {
    vertex_count = len(vertices);
    function edge_distance(point, start, end) =
        ((end[0] - start[0]) * (point[1] - start[1]) -
         (end[1] - start[1]) * (point[0] - start[0])) / norm(end - start);
    function grid_point_on_side(point) =
        let(distances = [for (index = [0 : vertex_count - 1])
            edge_distance(point, vertices[index], vertices[(index + 1) % vertex_count])])
        min(distances) >= -0.000001 &&
        min([for (distance = distances) abs(distance)]) <= 0.000001;

    assert(is_num(plate_thickness) && plate_thickness > 0 &&
           is_num(chamfer_depth) && chamfer_depth >= 0 &&
           2 * chamfer_depth < plate_thickness && 2 * chamfer_depth < 10 &&
           is_num(hole_diameter) && hole_diameter > 0 && hole_diameter < 10 - 2 * chamfer_depth &&
           is_num(hole_faces) && hole_faces >= 3 && floor(hole_faces) == hole_faces,
           "flat_polygon_frame: invalid plate, chamfer, or hole dimensions.");

    perimeter_holes = is_undef(side_lengths) ? [] : concat(
        vertices,
        [for (side = [0 : vertex_count - 1])
            if (side_lengths[side] > 2)
                for (index = [1 : side_lengths[side] - 2])
                    let(start = vertices[side],
                        end = vertices[(side + 1) % vertex_count])
                    start + 10 * index * (end - start) / norm(end - start)]
    );
    minimum_hole_spacing = max(5, hole_diameter + 0.2);

    module rounded_bar(start, end) {
        hull()
            for (point = [start, end])
                translate([point[0], point[1], 0])
                if (chamfer_depth > 0)
                    global_chamfer_cylinder(d = 10, h = plate_thickness,
                                            chamfer_depth = chamfer_depth);
                else
                    cylinder(d = 10, h = plate_thickness);
    }

    $fn = 30;
    difference() {
        union() {
            for (side = [0 : vertex_count - 1])
                rounded_bar(vertices[side], vertices[(side + 1) % vertex_count]);

            if (!is_undef(spoke_center))
                for (vertex = vertices)
                    rounded_bar(spoke_center, vertex);
        }

        if (do_holes) {
            if (is_undef(side_lengths)) {
                spacing = hole_pattern == "sparse" ? 10 : 5;
                max_x = max([for (vertex = vertices) vertex[0]]);
                max_y = max([for (vertex = vertices) vertex[1]]);
                for (x = [0 : spacing : max_x])
                    for (y = [0 : spacing : max_y])
                        if (grid_point_on_side([x, y]))
                            translate([x, y, -1])
                            cylinder(h = plate_thickness + 2, d = hole_diameter, $fn = hole_faces);
            } else {
                for (point = perimeter_holes)
                    translate([point[0], point[1], -1])
                    cylinder(h = plate_thickness + 2, d = hole_diameter, $fn = hole_faces);
            }

            if (!is_undef(spoke_center)) {
                assert(min([for (point = perimeter_holes) norm(point - spoke_center)]) >
                       hole_diameter + 0.2,
                       "flat_polygon_frame: center hole is too close to a perimeter hole.");
                translate([spoke_center[0], spoke_center[1], -1])
                cylinder(h = plate_thickness + 2, d = hole_diameter, $fn = hole_faces);

                for (side = [0 : vertex_count - 1]) {
                    direction = (vertices[side] - spoke_center) / norm(vertices[side] - spoke_center);
                    hole_count = floor((norm(vertices[side] - spoke_center) - minimum_hole_spacing) / 10);
                    if (hole_count >= 1)
                        for (index = [1 : hole_count]) {
                            point = spoke_center + 10 * index * direction;
                            perimeter_distance = min([for (existing = perimeter_holes)
                                norm(point - existing)]);
                            other_spoke_distance = min([for (other = [0 : vertex_count - 1])
                                if (other != side)
                                    norm(point - (spoke_center + 10 * index *
                                        (vertices[other] - spoke_center) /
                                        norm(vertices[other] - spoke_center)))]);
                            if (perimeter_distance >= minimum_hole_spacing - 0.000001 &&
                                other_spoke_distance >= minimum_hole_spacing - 0.000001)
                                translate([point[0], point[1], -1])
                                cylinder(h = plate_thickness + 2, d = hole_diameter, $fn = hole_faces);
                        }
                }
            }
        }
    }
}
