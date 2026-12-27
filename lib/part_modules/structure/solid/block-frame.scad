// block-frame-experimental.scad
// Hollow-frame approach: union of four global_chamfer_cube beams.
// Each beam is convex, avoiding the minkowski-on-non-convex problem
// that breaks a single hollow chamfered frame with holes.
//
// The four beams overlap at the corners — union() merges them
// cleanly, and all inner/outer edges retain their chamfer.

module block_frame(
    dimensions       = [3,3],
    do_nut_pockets   = true,
    nut_thickness    = global_default_nut_thickness,
    nut_width        = global_default_nut_width,
    nut_clearance    = global_default_nut_clearance,
    chamfer_depth    = global_default_chamfer_depth,
    hole_diameter    = global_default_hole_diameter,
    hole_faces       = 20,
    echo_parameters  = true,
    hole_pattern     = "sparse"
) {
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "block_frame: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("block_frame(dimensions=", dimensions, ", do_nut_pockets=", do_nut_pockets, ", nut_thickness=", nut_thickness, ", nut_width=", nut_width, ", nut_clearance=", nut_clearance, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
    body_width  = dimensions[0] * 10;
    body_length = dimensions[1] * 10;
    body_height = 10;  // h = 1, always 10mm tall
    frame_thickness = 10;  // beam width, always 10 mm
    t = frame_thickness;

    nut_circumscribed_diameter = nut_width / cos(30);
    nut_pocket_width = nut_width + nut_clearance;
    nut_pocket_thickness = nut_thickness + nut_clearance;
    pocket_bottom = 5 - nut_circumscribed_diameter / 2;
    nut_pockets = do_nut_pockets ? concat(
        [
            for (x = [5, body_width - 5])
            for (y = [10, body_length - 10])
                [[x - nut_pocket_width / 2, y - nut_pocket_thickness / 2, pocket_bottom],
                 [nut_pocket_width, nut_pocket_thickness, 9], 0]
        ],
        [
            for (x = [10, body_width - 10])
            for (y = [5, body_length - 5])
                [[x - nut_pocket_thickness / 2, y - nut_pocket_width / 2, pocket_bottom],
                 [nut_pocket_thickness, nut_pocket_width, 9], 0]
        ]
    ) : [];

    difference() {

        // ── Frame body: four chamfered beams ──────────────────
        union() {
            // Top beam (along X, near +Y edge)
            translate([0, body_length - t, 0])
            global_chamfer_cube([body_width, t, body_height], chamfer_depth);

            // Bottom beam (along X, near Y=0)
            global_chamfer_cube([body_width, t, body_height], chamfer_depth);

            // Right beam (along Y, near +X edge)
            translate([body_width - t, 0, 0])
            global_chamfer_cube([t, body_length, body_height], chamfer_depth);

            // Left beam (along Y, near X=0)
            global_chamfer_cube([t, body_length, body_height], chamfer_depth);
        }

        // ── Z-parallel holes ──────────────────────────────────
        // Near XZ plane (y = 5)
        for (i = [0 : dimensions[0] - 1]) {
            translate([5 + 10*i, 5, 0])
            cylinder(h = 30, d = hole_diameter, center = true, $fn = hole_faces);
        }

        // Across from XZ plane (y = body_length - 5)
        for (i = [0 : dimensions[0] - 1]) {
            translate([5 + 10*i, body_length - 5, 0])
            cylinder(h = 30, d = hole_diameter, center = true, $fn = hole_faces);
        }

        // Near YZ plane (x = 5)
        for (i = [0 : dimensions[1] - 3]) {
            translate([5, 15 + 10*i, 0])
            cylinder(h = 30, d = hole_diameter, center = true, $fn = hole_faces);
        }

        // Across from YZ plane (x = body_width - 5)
        for (i = [0 : dimensions[1] - 3]) {
            translate([body_width - 5, 15 + 10*i, 0])
            cylinder(h = 30, d = hole_diameter, center = true, $fn = hole_faces);
        }

        // ── Y-parallel cross holes ────────────────────────────
        for (i = [0 : dimensions[0] - 1]) {
            translate([5 + 10*i, 0, 5])
            rotate(90, [1, 0, 0])
            cylinder(h = body_length * 3, d = hole_diameter,
                     center = true, $fn = hole_faces);
        }

        // ── X-parallel cross holes ────────────────────────────
        for (i = [0 : dimensions[1] - 1]) {
            translate([0, 5 + 10*i, 5])
            rotate(90, [0, 1, 0])
            cylinder(h = body_width * 3, d = hole_diameter,
                     center = true, $fn = hole_faces);
        }

        if (hole_pattern == "dense") {
            for (i = [0 : 2 * dimensions[0] - 2])
                for (j = [0 : 2 * dimensions[1] - 2]) {
                    x = 5 + 5 * i;
                    y = 5 + 5 * j;
                    on_frame = body_width <= 20 || body_length <= 20 ||
                        x == 5 || x == body_width - 5 ||
                        y == 5 || y == body_length - 5;
                    if ((i % 2 != 0 || j % 2 != 0) && on_frame &&
                        solid_hole_clear_of_pockets([x, y, 0], [x, y, body_height], hole_diameter / 2, nut_pockets))
                    translate([x, y, 0])
                    cylinder(h = 30, d = hole_diameter, center = true, $fn = hole_faces);
                }

            for (i = [1 : 2 : 2 * dimensions[0] - 2]) {
                x = 5 + 5 * i;
                if (solid_hole_clear_of_pockets([x, 0, 5], [x, body_length, 5], hole_diameter / 2, nut_pockets))
                translate([x, 0, 5])
                rotate(90, [1, 0, 0])
                cylinder(h = body_length * 3, d = hole_diameter, center = true, $fn = hole_faces);
            }

            for (i = [1 : 2 : 2 * dimensions[1] - 2]) {
                y = 5 + 5 * i;
                if (solid_hole_clear_of_pockets([0, y, 5], [body_width, y, 5], hole_diameter / 2, nut_pockets))
                translate([0, y, 5])
                rotate(90, [0, 1, 0])
                cylinder(h = body_width * 3, d = hole_diameter, center = true, $fn = hole_faces);
            }
        }

        // ── Nut pockets ───────────────────────────────────────
        if (do_nut_pockets) {
            // Bottom edge, near +X
            translate([5 - nut_pocket_width/2, 10 - nut_pocket_thickness/2,
                       5 - nut_circumscribed_diameter/2])
            cube([nut_pocket_width, nut_pocket_thickness, 9]);

            // Bottom edge, far +X
            translate([5 - nut_pocket_width/2 + body_width - 10,
                       10 - nut_pocket_thickness/2,
                       5 - nut_circumscribed_diameter/2])
            cube([nut_pocket_width, nut_pocket_thickness, 9]);

            // Top edge, near +X
            translate([5 - nut_pocket_width/2,
                       10 - nut_pocket_thickness/2 + body_length - 20,
                       5 - nut_circumscribed_diameter/2])
            cube([nut_pocket_width, nut_pocket_thickness, 9]);

            // Top edge, far +X
            translate([5 - nut_pocket_width/2 + body_width - 10,
                       10 - nut_pocket_thickness/2 + body_length - 20,
                       5 - nut_circumscribed_diameter/2])
            cube([nut_pocket_width, nut_pocket_thickness, 9]);

            // Left edge, rotated 90°
            translate([0, 10, 0])
            rotate(90, [0, 0, -1]) {
                translate([5 - nut_pocket_width/2,
                           10 - nut_pocket_thickness/2,
                           5 - nut_circumscribed_diameter/2])
                cube([nut_pocket_width, nut_pocket_thickness, 9]);

                translate([5 - nut_pocket_width/2,
                           10 - nut_pocket_thickness/2 + body_width - 20,
                           5 - nut_circumscribed_diameter/2])
                cube([nut_pocket_width, nut_pocket_thickness, 9]);
            }

            // Right edge, rotated 90°
            translate([0, body_length, 0])
            rotate(90, [0, 0, -1]) {
                translate([5 - nut_pocket_width/2,
                           10 - nut_pocket_thickness/2,
                           5 - nut_circumscribed_diameter/2])
                cube([nut_pocket_width, nut_pocket_thickness, 9]);

                translate([5 - nut_pocket_width/2,
                           10 - nut_pocket_thickness/2 + body_width - 20,
                           5 - nut_circumscribed_diameter/2])
                cube([nut_pocket_width, nut_pocket_thickness, 9]);
            }
        }
    }
}
