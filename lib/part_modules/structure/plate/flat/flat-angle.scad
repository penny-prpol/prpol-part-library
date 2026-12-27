// Final Review

module flat_angle(
    angle=60,
    length1=5,
    length2=5,
    plate_thickness=2.5,
    hole_diameter= global_default_hole_diameter,
    chamfer_depth = global_default_chamfer_depth,
    hole_faces=20,
    echo_parameters = true,
    hole_pattern = "sparse"
)
{
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "flat_angle: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("flat_angle(angle=", angle, ", length1=", length1, ", length2=", length2, ", plate_thickness=", plate_thickness, ", hole_diameter=", hole_diameter, ", chamfer_depth=", chamfer_depth, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
    // L-shaped flat bracket with holes along the length
    // angle: the angle between the two arms (in degrees)
    // length1: length of the first arm (in units)
    // length2: length of the second arm (in units)
    $fn = 30;
    hole_spacing = hole_pattern == "sparse" ? 10 : 5;

    difference(){
        union(){
            hull(){
                //center cylinder
                global_chamfer_cylinder(d = 10, h = plate_thickness, chamfer_depth = chamfer_depth);

                //x axis end cylinder
                translate([(length1 - 1) * 10, 0 , 0])
                global_chamfer_cylinder(d = 10, h = plate_thickness, chamfer_depth = chamfer_depth);
            }
            hull(){
                //center cylinder
                global_chamfer_cylinder(d = 10, h = plate_thickness, chamfer_depth = chamfer_depth);

                //radially placed end cylinder
                translate(
                    [(length2 - 1) * 10 * cos(angle),
                    (length2 - 1) * 10 * sin(angle),
                    0]
                )
                global_chamfer_cylinder(d = 10, h = plate_thickness, chamfer_depth = chamfer_depth);
            }
        }
        //center hole
        translate([0,0, -1 * plate_thickness]) 
        cylinder(d =  hole_diameter, h = plate_thickness * 3, $fn = hole_faces);

        //holes along x axis
        if (length1 > 1)
        for(i = [1 : (length1 - 1) * 10 / hole_spacing]){
            translate([hole_spacing * i, 0 , -1 * plate_thickness])
            cylinder(d =  hole_diameter, h = plate_thickness * 3, $fn = hole_faces);
        }

        //holes along radial arm
        if (length2 > 1)
        for(i = [1 : (length2 - 1) * 10 / hole_spacing]){
            translate(
                [hole_spacing * i * cos(angle),
                hole_spacing * i * sin(angle),
                -1 * plate_thickness]
            )
            cylinder(d =  hole_diameter, h = plate_thickness * 3, $fn = hole_faces);

        }
        
    }
    
}
