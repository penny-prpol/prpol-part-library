// In Revision

module shell_sofa(dimensions=[3,3,3], plate_thickness=2.5, chamfer_depth=global_default_chamfer_depth,hole_diameter=global_default_hole_diameter,hole_faces=20,echo_parameters=true,
    hole_pattern="sparse"){
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "shell_sofa: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("shell_sofa(dimensions=", dimensions, ", plate_thickness=", plate_thickness, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
    
    bodyWidth = dimensions[0] * 10 + plate_thickness;
    bodyLength = dimensions[1] * 10 + plate_thickness * 2;
    bodyHeight = dimensions[2] * 10 + plate_thickness;
    bodyDims = [bodyWidth,bodyLength,bodyHeight];


    difference(){
        global_chamfer_cube(dimensions=bodyDims,chamfer_depth=chamfer_depth);
        translate([plate_thickness,plate_thickness,plate_thickness]){
            cube([dimensions[0]*11,dimensions[1]*10,dimensions[2]*11]);
        }
        
        plate_hole_grid(
            dimensions = dimensions,
            body_dimensions = bodyDims,
            hole_diameter = hole_diameter,
            hole_faces = hole_faces,
            hole_pattern = hole_pattern,
            faces = [true, true, true],
            offset = [plate_thickness, plate_thickness, plate_thickness]
        );

    }
}


