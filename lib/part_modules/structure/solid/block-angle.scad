// Final Review
// Block Angle — Solid right-angle bracket for structural corners
// 
// A robust L-shaped bracket with two rectangular arm extrusions at a
// configurable angle. Optional hole patterns for bolting, optional
// chamfers for smoothness, and nut pockets on the radial bolt axes.
//
// Use: Structural corner piece, connecting two parts at a specified angle
// Examples: 
//   - Corner brace in truss towers
//   - Chassis corner mount for robots
//   - Internal structural support

module block_angle(
    length1 = 5,
    length2 = 5,
    angle = 45,
    height = 1,
    hole_diameter = global_default_hole_diameter,
    chamfer_depth = global_default_chamfer_depth,
    do_nut_pockets = true,
    nut_thickness=global_default_nut_thickness,
    nut_width=global_default_nut_width,
    nut_clearance=global_default_nut_clearance,
    echo_parameters = true,
    hole_pattern = "sparse"
){
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "block_angle: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("block_angle(length1=", length1, ", length2=", length2, ", angle=", angle, ", height=", height, ", hole_diameter=", hole_diameter, ", chamfer_depth=", chamfer_depth, ", do_nut_pockets=", do_nut_pockets, ", nut_thickness=", nut_thickness, ", nut_width=", nut_width, ", nut_clearance=", nut_clearance, ", hole_pattern=", hole_pattern, ")"));
    }
    $fn = 30;
    body_height = height * 10;

    nut_circumscribed_diameter = nut_width / cos(30);
    nut_pocket_width = nut_thickness + nut_clearance;
    nut_pocket_length = nut_width + nut_clearance;
    nut_pocket_height = 5 + nut_circumscribed_diameter/2 + 1;
    nut_pockets = do_nut_pockets ? concat(
        [
            for (j = [0 : height - 1])
                [[(length1 - 1.5) * 10 - nut_pocket_width / 2,
                  -6, 5 + 10 * j - nut_pocket_length / 2],
                 [nut_pocket_width, nut_pocket_height, nut_pocket_length], 0]
        ],
        [
            for (j = [0 : height - 1])
                [[(length2 - 1.5) * 10 - nut_pocket_width / 2,
                  6 - nut_pocket_height, 5 + 10 * j - nut_pocket_length / 2],
                 [nut_pocket_width, nut_pocket_height, nut_pocket_length], angle]
        ]
    ) : [];

    difference(){
        union(){
            hull(){
                global_chamfer_cylinder(d = 10, h = body_height, chamfer_depth = chamfer_depth);

                translate([(length1 - 1)*10 - 5, -5, 0])
                global_chamfer_cube([10, 10, body_height], chamfer_depth = chamfer_depth);
            }
            rotate(angle)
            hull(){
                global_chamfer_cylinder(d = 10, h = body_height, chamfer_depth = chamfer_depth);

                translate([(length2 - 1)*10 - 5, -5, 0])
                global_chamfer_cube([10, 10, body_height], chamfer_depth = chamfer_depth);
            }
        }
        //center hole
        translate([0,0, -1]) 
        cylinder(d =  hole_diameter, h = body_height + 2);

        //holes along x axis
        for(i = [1 : length1 - 1]){
            translate([10 * i, 0 , -1])
            cylinder(d =  hole_diameter, h = body_height + 2);
        }

        // vertical holes along radial arm
        for(i = [1 : length2 - 1]){
            translate(
                [10 * i * cos(angle),
                10 * i * sin(angle),
                -1]
            )
            cylinder(d =  hole_diameter, h = body_height + 2);

        }

        for(j = [0 : height - 1]){
            translate([0,0,5 + 10*j])
            rotate(90,[1,0,0])
            for(i = [1 : length1 - 1]){
                translate([10 * i, 0 , 0])
                cylinder(d =  hole_diameter, h = 10 + 0.1, center = true);
            }
        }
        
        rotate(angle)
        for(j = [0 : height - 1]){
            translate([0,0,5 + 10*j])
            rotate(90,[1,0,0])
            for(i = [1 : length2 - 1]){
                translate([10 * i, 0 , 0])
                cylinder(d =  hole_diameter, h = 10 + 0.1, center = true);
            }
        }

        // radial holes along arm 1 (X direction)
        for(j = [0 : height - 1]){
            translate([-0.05, 0, 5 + 10*j])
            rotate([0, 90, 0])
            cylinder(d = hole_diameter, h = length1 * 10 + 0.1);
        }

        // radial holes along arm 2
        rotate(angle)
        for(j = [0 : height - 1]){
            translate([-0.05, 0, 5 + 10*j])
            rotate([0, 90, 0])
            cylinder(d = hole_diameter, h = length2 * 10 + 0.1);
        }

        if (hole_pattern == "dense") {
            for (arm = [0 : 1]) {
                arm_length = arm == 0 ? length1 : length2;
                arm_angle = arm == 0 ? 0 : angle;

                for (i = [0 : 2 * (arm_length - 1)]) {
                    x = 5 * i;
                    if (i % 2 != 0 &&
                        solid_hole_clear_of_pockets(
                            solid_rotate_point([x, 0, -1], arm_angle),
                            solid_rotate_point([x, 0, body_height + 1], arm_angle),
                            hole_diameter / 2, nut_pockets))
                    rotate(arm_angle)
                    translate([x, 0, -1])
                    cylinder(d = hole_diameter, h = body_height + 2);

                    for (j = [0 : 2 * height - 2]) {
                        z = 5 + 5 * j;
                        if ((i % 2 != 0 || j % 2 != 0) &&
                            solid_hole_clear_of_pockets(
                                solid_rotate_point([x, -5.05, z], arm_angle),
                                solid_rotate_point([x, 5.05, z], arm_angle),
                                hole_diameter / 2, nut_pockets))
                        rotate(arm_angle)
                        translate([x, 0, z])
                        rotate(90, [1, 0, 0])
                        cylinder(d = hole_diameter, h = 10.1, center = true);
                    }
                }

                for (j = [1 : 2 : 2 * height - 2]) {
                    z = 5 + 5 * j;
                    if (solid_hole_clear_of_pockets(
                        solid_rotate_point([-0.05, 0, z], arm_angle),
                        solid_rotate_point([arm_length * 10 + 0.05, 0, z], arm_angle),
                        hole_diameter / 2, nut_pockets))
                    rotate(arm_angle)
                    translate([-0.05, 0, z])
                    rotate([0, 90, 0])
                    cylinder(d = hole_diameter, h = arm_length * 10 + 0.1);
                }
            }
        }

        // nut pockets at ends of radial arms
        if(do_nut_pockets){
            // arm 1 nut pockets (opening -Y / leftward)
            for(j = [0 : height - 1]){
                translate([(length1-1.5)*10 - nut_pocket_width/2,
                            -5 - 1,
                            5 + 10*j - nut_pocket_length/2])
                cube([nut_pocket_width, nut_pocket_height, nut_pocket_length]);
            }

            // arm 2 nut pockets (opening +Y / rightward in arm's local frame)
            rotate(angle)
            for(j = [0 : height - 1]){
                translate([(length2-1.5)*10 - nut_pocket_width/2,
                            5 - nut_pocket_height + 1,
                            5 + 10*j - nut_pocket_length/2])
                cube([nut_pocket_width, nut_pocket_height, nut_pocket_length]);
            }
        }
    }
}

