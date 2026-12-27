// In Revision

module shell_vee(dimensions=[3,3,3], plate_thickness=2.5, chamfer_depth=global_default_chamfer_depth,hole_diameter=global_default_hole_diameter,hole_faces=20,echo_parameters=true,
    hole_pattern="sparse"){
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "shell_vee: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("shell_vee(dimensions=", dimensions, ", plate_thickness=", plate_thickness, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
    bodyWidth = dimensions[0] * 10 + plate_thickness;
    bodyLength = dimensions[1] * 10;
    bodyHeight = dimensions[2] * 10 + plate_thickness;
    bodyDims = [bodyWidth,bodyLength,bodyHeight];

    difference(){
        //starting body is a chamfered cube
        global_chamfer_cube(dimensions = bodyDims,chamfer_depth = chamfer_depth);
        //a cutting cube creates the vee shape
        translate([plate_thickness,-10,plate_thickness]){
            //cutting cube is bigger than absolutely necessary to ensure proper rendering
            cube([dimensions[0]*11,dimensions[1]*20,dimensions[2]*11]);
        }
        plate_hole_grid(
            dimensions = dimensions,
            body_dimensions = bodyDims,
            hole_diameter = hole_diameter,
            hole_faces = hole_faces,
            hole_pattern = hole_pattern,
            faces = [true, false, true],
            offset = [plate_thickness, 0, plate_thickness]
        );

    }
}

