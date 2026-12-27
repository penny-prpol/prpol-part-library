

module twist_rivet(){
    business_length = 8.2;
    bracket_plate_thickness = 10;
    shank_diameter = 5.7;
    cap_width = 10;
    cap_height = 6;
    cap_chamfer_depth = global_default_chamfer_depth;
    // overall length of the shank section, business end included
    shank_length = 3  + bracket_plate_thickness;
    cap_thickness = shank_diameter / 2 + min(shank_diameter / 2, 1.5);
    cap_dimensions = [cap_width, cap_thickness, cap_height];
    assert(is_num(cap_width) && cap_width > 0 &&
           is_num(shank_diameter) && shank_diameter > 0 &&
           is_num(cap_height) && cap_height > 0 &&
           is_num(cap_chamfer_depth) && cap_chamfer_depth >= 0 &&
           2 * cap_chamfer_depth < min(cap_width, cap_height),
           "twist_rivet: cap dimensions must be positive and chamfer depth must be less than half the cap width and height.");

    union(){
        difference(){
            union(){
            // business end: the end of a leg strut, sliced to length
                intersection(){
                    truss_canon(generate_leg_strut = true, echo_parameters = false);

                    //overcut below the tip to avoid coplanar face ghosting
                    translate([0, 0, (business_length - 1) / 2])
                    cube([50, 50, business_length + 1], center = true);
                }

                // shank: 5.7 mm cylindrical section through the bracket region
                translate([0, 0, business_length])
                cylinder(d = shank_diameter, h = shank_length - business_length, $fn = 40);
            }

            translate([-100,1.5,-100])
            cube([200,200,200]);
        }

        if (cap_chamfer_depth == 0)
            translate([-cap_width / 2, -shank_diameter / 2, shank_length])
            cube(cap_dimensions);
        else
            translate([-cap_width / 2, -shank_diameter / 2 + cap_thickness, shank_length])
            rotate([90, 0, 0])
            linear_extrude(height = cap_thickness)
            polygon([
                [cap_chamfer_depth, 0],
                [cap_width - cap_chamfer_depth, 0],
                [cap_width, cap_chamfer_depth],
                [cap_width, cap_height - cap_chamfer_depth],
                [cap_width - cap_chamfer_depth, cap_height],
                [cap_chamfer_depth, cap_height],
                [0, cap_height - cap_chamfer_depth],
                [0, cap_chamfer_depth]
            ]);
    }
}
